# Architecte procédural : maillages texturés à l'échelle réelle + occlusion ambiante par sommet + boîtes de collision
import bpy,json,struct,math,random,numpy as np
from mathutils import Vector as V,Quaternion as Q,Matrix
from mathutils.bvhtree import BVHTree
UVS=dict(stone=2.6,castle=3.2,crypt=3.0,mossy=3.0,plaster=3.4,damaged=2.6,timber=1.6,planks=1.9,door=1.3,clay=2.6,slate=2.2,thatch=2.6,floor=2.8,cobble=2.6,metal=1.5,rust=1.5,bronze=1.6,cloth=1.4,cloth2=1.4,glass=1.,rock=3.,glow=1.,hay=1.6,face=1.,water=2.,gold=1.)
class K:
    def __init__(s,seed=1): s.M={}; s.col=[]; s.r=random.Random(seed); s.X=[(V((0,0,0)),Q())]; s.lights=[]; s.marks={}
    # --- transformations
    def push(s,p=(0,0,0),yaw=0,pitch=0,roll=0):
        P,R=s.X[-1]; q=Q((0,1,0),yaw)@Q((1,0,0),pitch)@Q((0,0,1),roll); s.X.append((P+R@V(p),R@q)); return s
    def pop(s): s.X.pop()
    def w(s,p): P,R=s.X[-1]; return P+R@V(p)
    def mark(s,n,p,yaw=0): f=s.X[-1][1]@V((math.sin(yaw),0,math.cos(yaw))); s.marks.setdefault(n,[]).append([*[round(x,3) for x in s.w(p)],round(math.atan2(f.x,f.z),3)])
    # --- faces
    def quad(s,m,a,b,c,d,uva=None,cell=1.4,sc=None):
        a,b,c,d=[V(x) for x in(a,b,c,d)]; u=(b-a); v=(d-a); lu=max(u.length,(c-d).length); lv=max(v.length,(c-b).length)
        if lu<1e-5 or lv<1e-5: return
        k=sc or UVS.get(m,2.); nu=max(1,round(lu/cell)); nv=max(1,round(lv/cell)); o=uva or (0,0); L=s.M.setdefault(m,[])
        G=[[(a.lerp(b,i/nu)).lerp(d.lerp(c,i/nu),j/nv) for i in range(nu+1)] for j in range(nv+1)]
        for j in range(nv):
            for i in range(nu):
                L.append(([s.w(G[j][i]),s.w(G[j][i+1]),s.w(G[j+1][i+1]),s.w(G[j+1][i])],[((o[0]+lu*x/nu)/k,(o[1]+lv*y/nv)/k) for x,y in((i,j),(i+1,j),(i+1,j+1),(i,j+1))]))
    def tri(s,m,a,b,c,uv=None):
        a,b,c=[V(x) for x in(a,b,c)]; k=UVS.get(m,2.); n=(b-a).cross(c-a); 
        if n.length<1e-7: return
        n.normalize(); x=(b-a).normalized(); y=n.cross(x); uv=uv or [(p.dot(x)/k,p.dot(y)/k) for p in(a,b,c)]; s.M.setdefault(m,[]).append(([s.w(a),s.w(b),s.w(c)],uv))
    def box(s,m,c,z,col=False,cell=1.4,faces='xXyYzZ',long=None,jit=True,yaw=0,pitch=0,roll=0):
        # boîte centrée c, dimensions z
        if yaw or pitch or roll: s.push(c,yaw,pitch,roll); s.box(m,(0,0,0),z,col,cell,faces,long,jit); s.pop(); return
        cx,cy,cz=c; hx,hy,hz=[q/2 for q in z]; o=(s.r.random()*3,s.r.random()*3) if jit else (0,0)
        P=lambda x,y,q:(cx+x*hx,cy+y*hy,cz+q*hz); L=long or ('x' if z[0]>=max(z[1],z[2]) else 'z' if z[2]>=z[1] else 'y')
        def f(a,b,c_,d,ax): # ax: axe du premier bord (u); si l'axe long est v on tourne l'uv
            if ax==L: s.quad(m,a,b,c_,d,o,cell)
            else: s.quad(m,b,c_,d,a,o,cell) if m in('timber','planks') else s.quad(m,a,b,c_,d,o,cell)
        if 'Z' in faces: f(P(-1,-1,1),P(1,-1,1),P(1,1,1),P(-1,1,1),'x')
        if 'z' in faces: f(P(1,-1,-1),P(-1,-1,-1),P(-1,1,-1),P(1,1,-1),'x')
        if 'X' in faces: f(P(1,-1,1),P(1,-1,-1),P(1,1,-1),P(1,1,1),'z')
        if 'x' in faces: f(P(-1,-1,-1),P(-1,-1,1),P(-1,1,1),P(-1,1,-1),'z')
        if 'Y' in faces: f(P(-1,1,1),P(1,1,1),P(1,1,-1),P(-1,1,-1),'x')
        if 'y' in faces: f(P(-1,-1,-1),P(1,-1,-1),P(1,-1,1),P(-1,-1,1),'x')
        if col: s.cbox(c,z)
    def cbox(s,c,z,yaw=0,pitch=0,roll=0):
        P,R=s.X[-1]; q=R@(Q((0,1,0),yaw)@Q((1,0,0),pitch)@Q((0,0,1),roll)); p=s.w(c); s.col.append([*[round(x,3) for x in(*p,*z)],*[round(x,4) for x in(q.x,q.y,q.z,q.w)]])
    def beam(s,m,a,b,t=.16,t2=None,col=False):
        a,b=V(a),V(b); d=b-a; l=d.length; q=V((0,0,1)).rotation_difference(d.normalized()); P,R=s.X[-1]; s.X.append((P+R@((a+b)/2),R@q)); s.box(m,(0,0,0),(t,t2 or t,l),col,cell=3.,faces='xXyY' if t<.15 else 'xXyYzZ'); s.X.pop()
    def cyl(s,m,c,r,h,n=12,r2=None,cap=True,col=False,smooth=True,cell=9.):
        r2=r if r2 is None else r2; cx,cy,cz=c; k=UVS.get(m,2.); L=s.M.setdefault(m,[]); circ=2*math.pi*max(r,r2); rep=max(1,round(circ/k)); nv=max(1,round(h/cell))
        for j in range(nv):
            t0,t1=j/nv,(j+1)/nv; ra,rb=r+(r2-r)*t0,r+(r2-r)*t1
            for i in range(n):
                a0,a1=i/n*2*math.pi,(i+1)/n*2*math.pi; p=lambda a,q,y:s.w((cx+math.sin(a)*q,cy+y*h,cz+math.cos(a)*q)); L.append(([p(a0,ra,t0),p(a1,ra,t0),p(a1,rb,t1),p(a0,rb,t1)],[(i/n*rep,t0*h/k),((i+1)/n*rep,t0*h/k),((i+1)/n*rep,t1*h/k),(i/n*rep,t1*h/k)],'s' if smooth else ''))
        if cap:
            for i in range(n):
                a0,a1=i/n*2*math.pi,(i+1)/n*2*math.pi
                if r2>.01: s.tri(m,(cx,cy+h,cz),(cx+math.sin(a0)*r2,cy+h,cz+math.cos(a0)*r2),(cx+math.sin(a1)*r2,cy+h,cz+math.cos(a1)*r2))
        if col: s.cbox((cx,cy+h/2,cz),(max(r,r2)*1.75,h,max(r,r2)*1.75))
    # --- mur le long de x, face avant +z, ouvertures (x0,x1,y0,y1)
    def wall(s,m,x0,x1,y0,y1,z,t,holes=(),mi=None,cell=1.3,col=True,ends=True,top=True):
        xs=sorted({x0,x1,*[h[0] for h in holes],*[h[1] for h in holes]}); ys=sorted({y0,y1,*[h[2] for h in holes],*[h[3] for h in holes]}); mi=mi or m; f,b=z+t/2,z-t/2
        inh=lambda x,y:any(h[0]<x<h[1] and h[2]<y<h[3] for h in holes)
        for xa,xb in zip(xs,xs[1:]):
            run=None
            for ya,yb in zip(ys,ys[1:]):
                if inh((xa+xb)/2,(ya+yb)/2): continue
                s.quad(m,(xa,ya,f),(xb,ya,f),(xb,yb,f),(xa,yb,f),(xa,ya),cell); s.quad(mi,(xb,ya,b),(xa,ya,b),(xa,yb,b),(xb,yb,b),(-xb,ya),cell)
                if col: s.cbox(((xa+xb)/2,(ya+yb)/2,z),(xb-xa,yb-ya,t))
        for a,b_,c,d in holes:
            if c>y0: s.quad(m,(a,c,f),(b_,c,f),(b_,c,b),(a,c,b))
            if d<y1: s.quad(m,(a,d,b),(b_,d,b),(b_,d,f),(a,d,f))
            s.quad(m,(a,c,b),(a,c,f),(a,d,f),(a,d,b)); s.quad(m,(b_,c,f),(b_,c,b),(b_,d,b),(b_,d,f))
        if ends: s.quad(m,(x0,y0,b),(x0,y0,f),(x0,y1,f),(x0,y1,b)); s.quad(m,(x1,y0,f),(x1,y0,b),(x1,y1,b),(x1,y1,f))
        if top: s.quad(m,(x0,y1,f),(x1,y1,f),(x1,y1,b),(x0,y1,b))
    def ruinwall(s,m,x0,x1,y0,h0,h1,z,t,holes=(),step=.42,mi=None):
        x=x0; h=s.r.uniform(h0,h1); 
        while x<x1-.01:
            xb=min(x1,x+step*s.r.uniform(.7,1.4)); 
            if x1-xb<.2: xb=x1
            h=min(h1,max(h0,h+s.r.uniform(-.65,.6))); mid=(x+xb)/2; y=y0
            hs=[q for q in holes if q[0]-.01<mid<q[1]+.01]; segs=[(y0,y0+h)]
            for q in hs:
                n=[]
                for a,b in segs:
                    if q[2]>a: n.append((a,min(b,q[2])))
                    if q[3]<b: n.append((q[3],b))
                segs=n
            for a,b in segs:
                if b-a>.05:
                    dz=s.r.uniform(-.02,.02); f,k=z+t/2+dz,z-t/2+dz; s.quad(m,(x,a,f),(xb,a,f),(xb,b,f),(x,b,f),(x,a)); s.quad(mi or m,(xb,a,k),(x,a,k),(x,b,k),(xb,b,k),(-xb,a)); s.quad(m,(x,b,f),(xb,b,f),(xb,b,k),(x,b,k)); s.quad(m,(x,a,k),(x,a,f),(x,b,f),(x,b,k)); s.quad(m,(xb,a,f),(xb,a,k),(xb,b,k),(xb,b,f)); s.cbox(((x+xb)/2,(a+b)/2,z),(xb-x,b-a,t))
            x=xb
    def rubble(s,m,c,r,n,sz=.35):
        for i in range(n):
            a=s.r.random()*6.28; q=r*s.r.random()**.6; k=sz*s.r.uniform(.4,1.2); s.box(m,(c[0]+math.cos(a)*q,c[1]+k*.18,c[2]+math.sin(a)*q),(k*s.r.uniform(.8,1.5),k*.75,k),yaw=s.r.random()*6,pitch=s.r.uniform(-.5,.5),roll=s.r.uniform(-.5,.5))
    # --- export glb
    def save(s,name,ao=True,ground=True,aodist=2.2,rays=20):
        Vs=[];Fs=[]
        for m,L in s.M.items():
            if m in('glass','glow'): continue
            for e in L: b=len(Vs); Vs+=e[0]; Fs.append(tuple(range(b,b+len(e[0]))))
        if ground: b=len(Vs); Vs+=[V((-60,0,60)),V((60,0,60)),V((60,0,-60)),V((-60,0,-60))]; Fs.append((b,b+1,b+2,b+3))
        T=BVHTree.FromPolygons(Vs,Fs) if ao else None
        rr=random.Random(1); D=[]
        for i in range(rays): z=1-(i+.5)/rays; a=i*2.39996; q=math.sqrt(1-z*z); D.append(V((math.cos(a)*q,math.sin(a)*q,z)))
        cache={}
        def occ(p,n):
            k=(round(p.x,2),round(p.y,2),round(p.z,2),round(n.x,1),round(n.y,1),round(n.z,1))
            if k in cache: return cache[k]
            q=V((0,0,1)).rotation_difference(n); o=0
            for d in D:
                h=T.ray_cast(p+n*.03,q@d,aodist)
                if h[0] is not None: o+=1-h[3]/aodist*.7
            v=max(.18,1-o/len(D)*1.05); cache[k]=v; return v
        bufs=[]; acc=[]; views=[]; prim=[]; mats=[]; off=0; tt=0
        def addb(a,t,c,n,mm=None,tgt=34962):
            nonlocal off
            raw=a.tobytes(); raw+=b'\0'*((4-len(raw)%4)%4); views.append(dict(buffer=0,byteOffset=off,byteLength=len(raw),target=tgt)); d=dict(bufferView=len(views)-1,componentType=c,count=n,type=t)
            if mm: d['min'],d['max']=mm
            if c==5121: d['normalized']=True
            acc.append(d); bufs.append(raw); off+=len(raw); return len(acc)-1
        for m,L in sorted(s.M.items()):
            P=[];N=[];U=[];C=[];I=[]; sm={}
            for e in L:
                pts,uv=e[0],e[1]; n=(pts[1]-pts[0]).cross(pts[2]-pts[0]); 
                if n.length<1e-9 and len(pts)==4: n=(pts[2]-pts[0]).cross(pts[3]-pts[0])
                if n.length<1e-9: continue
                n.normalize(); b=len(P); smooth=len(e)>2 and e[2]=='s'
                for i,(p,u) in enumerate(zip(pts,uv)): 
                    P.append(p); U.append((u[0],1-u[1])); N.append(n)
                    if smooth: sm.setdefault((round(p.x,3),round(p.y,3),round(p.z,3)),[]).append(len(P)-1)
                I+=[b,b+1,b+2]+([b,b+2,b+3] if len(pts)==4 else [])
            for g in sm.values():
                a=sum((N[i] for i in g),V((0,0,0))).normalized()
                for i in g: N[i]=a
            if ao and m not in('glass','glow'): C=[occ(p+ (V((0,0,0))),n) for p,n in zip(P,N)]
            else: C=[1.]*len(P)
            A=np.array([tuple(p) for p in P],np.float32); n=len(A); tt+=len(I)//3; c=np.ones((n,4)); c[:,:3]=np.array(C)[:,None]; at=dict(POSITION=addb(A,'VEC3',5126,n,(A.min(0).tolist(),A.max(0).tolist())),NORMAL=addb(np.array([tuple(x) for x in N],np.float32),'VEC3',5126,n),TEXCOORD_0=addb(np.array(U,np.float32),'VEC2',5126,n),COLOR_0=addb((c*255).astype(np.uint8),'VEC4',5121,n)); ix=np.array(I,np.uint32); prim.append(dict(attributes=at,indices=addb(ix,'SCALAR',5125,len(ix),None,34963),material=len(mats))); mats.append(dict(name=m,pbrMetallicRoughness=dict(baseColorFactor=[1,1,1,1],metallicFactor=0,roughnessFactor=.9)))
        js=dict(asset=dict(version='2.0',generator='kit'),scene=0,scenes=[dict(nodes=[0])],nodes=[dict(name=name,mesh=0)],meshes=[dict(name=name,primitives=prim)],materials=mats,accessors=acc,bufferViews=views,buffers=[dict(byteLength=off)])
        j=json.dumps(js).encode(); j+=b' '*((4-len(j)%4)%4); B=b''.join(bufs); open(f'/root/w/game/build/{name}.glb','wb').write(struct.pack('<III',0x46546C67,2,28+len(j)+len(B))+struct.pack('<II',len(j),0x4E4F534A)+j+struct.pack('<II',len(B),0x004E4942)+B)
        json.dump(dict(col=s.col,marks=s.marks,lights=s.lights),open(f'/root/w/game/build/{name}.json','w'),separators=(',',':')); print('KIT',name,'tris',tt,'mat',len(mats),'col',len(s.col),flush=True)
