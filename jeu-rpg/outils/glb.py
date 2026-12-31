import json,struct,numpy as np
CT={5120:np.int8,5121:np.uint8,5122:np.int16,5123:np.uint16,5125:np.uint32,5126:np.float32}; NC={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}
def qmul(a,b):
    ax,ay,az,aw=np.moveaxis(a,-1,0); bx,by,bz,bw=np.moveaxis(b,-1,0)
    return np.stack([aw*bx+ax*bw+ay*bz-az*by,aw*by-ax*bz+ay*bw+az*bx,aw*bz+ax*by-ay*bx+az*bw,aw*bw-ax*bx-ay*by-az*bz],-1)
def qinv(a): return a*np.array([-1,-1,-1,1.])
def qrot(q,v): 
    u=q[...,:3]; w=q[...,3:]; t=2*np.cross(u,v); return v+w*t+np.cross(u,t)
def qnorm(q): return q/np.linalg.norm(q,axis=-1,keepdims=True)
def slerp(a,b,t):
    d=(a*b).sum(-1,keepdims=True); b=np.where(d<0,-b,b); d=np.abs(d); th=np.arccos(np.clip(d,-1,1)); s=np.sin(th)
    t=np.asarray(t)[...,None] if np.ndim(t) else t
    return qnorm(np.where(s<1e-4,a*(1-t)+b*t,(np.sin((1-t)*th)*a+np.sin(t*th)*b)/np.where(s<1e-4,1,s)))
def qbetween(a,b):
    a=a/np.linalg.norm(a); b=b/np.linalg.norm(b); d=a@b
    if d<-.9999: 
        x=np.cross(a,[1,0,0]); x=x if np.linalg.norm(x)>.1 else np.cross(a,[0,1,0]); x/=np.linalg.norm(x); return np.array([*x,0.])
    c=np.cross(a,b); return qnorm(np.array([*c,1+d]))
class G:
    def __init__(s,p):
        b=open(p,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; s.j=json.loads(b[20:20+n]); s.b=b[28+n:]; s.N=s.j['nodes']; s.par=[-1]*len(s.N)
        for i,x in enumerate(s.N):
            for c in x.get('children',[]): s.par[c]=i
        s.name={x.get('name',str(i)):i for i,x in enumerate(s.N)}
        s.T=np.array([x.get('translation',[0,0,0]) for x in s.N],float); s.R=np.array([x.get('rotation',[0,0,0,1]) for x in s.N],float); s.S=np.array([x.get('scale',[1,1,1]) for x in s.N],float)
        for i,x in enumerate(s.N):
            if 'matrix' in x:
                m=np.array(x['matrix']).reshape(4,4).T; s.T[i]=m[:3,3]; sc=np.linalg.norm(m[:3,:3],axis=0); s.S[i]=sc
                from scipy.spatial.transform import Rotation as Ro; s.R[i]=Ro.from_matrix(m[:3,:3]/sc).as_quat()
        o=[]; st=[i for i in range(len(s.N)) if s.par[i]<0]
        while st: i=st.pop(); o.append(i); st+=s.N[i].get('children',[])
        s.order=o
    def acc(s,i):
        a=s.j['accessors'][i]; v=s.j['bufferViews'][a['bufferView']]; t=CT[a['componentType']]; n=NC[a['type']]; off=v.get('byteOffset',0)+a.get('byteOffset',0)
        st=v.get('byteStride'); 
        if st and st!=n*np.dtype(t).itemsize:
            r=np.frombuffer(s.b,np.uint8,offset=off,count=st*(a['count']-1)+n*np.dtype(t).itemsize); idx=np.arange(a['count'])[:,None]*st+np.arange(n*np.dtype(t).itemsize); d=r[idx].copy().view(t).reshape(-1,n)
        else: d=np.frombuffer(s.b,t,offset=off,count=a['count']*n).reshape(-1,n)
        d=d.astype(float)
        if a.get('normalized'): d=np.maximum(d/np.iinfo(t).max,-1)
        return d
    def anims(s): return [a.get('name') for a in s.j.get('animations',[])]
    def sample(s,ai,fps=30):
        a=s.j['animations'][ai]; tm=max(s.acc(x['input']).max() for x in a['samplers']); t0=min(s.acc(x['input']).min() for x in a['samplers']); F=int(round((tm-t0)*fps))+1; ts=t0+np.arange(F)/fps
        T=np.repeat(s.T[None],F,0); R=np.repeat(s.R[None],F,0); S=np.repeat(s.S[None],F,0)
        for c in a['channels']:
            sm=a['samplers'][c['sampler']]; k=s.acc(sm['input'])[:,0]; v=s.acc(sm['output']); n=c['target'].get('node'); pth=c['target']['path']
            if sm.get('interpolation')=='CUBICSPLINE': v=v.reshape(len(k),3,-1)[:,1]
            i=np.clip(np.searchsorted(k,ts,side='right')-1,0,max(len(k)-2,0)); j=np.minimum(i+1,len(k)-1); d=np.where(k[j]>k[i],k[j]-k[i],1); f=np.clip((ts-k[i])/d,0,1)
            if sm.get('interpolation')=='STEP': f=f*0
            if pth=='rotation': R[:,n]=slerp(v[i],v[j],f)
            elif pth in('translation','scale'): (T if pth=='translation' else S)[:,n]=v[i]*(1-f[:,None])+v[j]*f[:,None]
        return T,R,S
    def glob(s,T,R,S):
        F=T.shape[0]; gT=np.zeros_like(T); gR=np.zeros_like(R); gS=np.ones_like(S)
        for i in s.order:
            p=s.par[i]
            if p<0: gT[:,i]=T[:,i]; gR[:,i]=R[:,i]; gS[:,i]=S[:,i]
            else: gT[:,i]=gT[:,p]+qrot(gR[:,p],T[:,i]*gS[:,p]); gR[:,i]=qmul(gR[:,p],R[:,i]); gS[:,i]=gS[:,p]*S[:,i]
        return gT,gR
    def rest(s): a=s.glob(s.T[None],s.R[None],s.S[None]); return a[0][0],a[1][0]
    def bindrest(s,sk=0):
        # pose de liaison via matrices inverses
        k=s.j['skins'][sk]; m=s.acc(k['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1); m=np.linalg.inv(m); from scipy.spatial.transform import Rotation as Ro
        T,R=s.rest(); T=T.copy();R=R.copy()
        for n,x in zip(k['joints'],m): sc=np.linalg.norm(x[:3,:3],axis=0); T[n]=x[:3,3]; R[n]=Ro.from_matrix(x[:3,:3]/sc).as_quat()
        return T,R
