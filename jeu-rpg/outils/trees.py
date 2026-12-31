import bpy,sys,math,random,numpy as np; from cardlib import *; from PIL import Image
sys.argv=['x']; R=random.Random(4)
def newmat(n,img=None):
    m=bpy.data.materials.new(n); m.use_nodes=True; nt=m.node_tree; b=nt.nodes.get('Principled BSDF')
    if img: t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(img); nt.links.new(t.outputs[0],b.inputs['Base Color'])
    return m
class B:   # constructeur : cartes avec normales sphériques et couleur = vent
    def __init__(s): s.V=[];s.F=[];s.UV=[];s.N=[];s.C=[]
    def quad(s,c,x,y,uv,nc,wind,up=.35):
        b=len(s.V)
        for i,(a,d) in enumerate(((-1,-1),(1,-1),(1,1),(-1,1))):
            p=c+x*a+y*d; s.V.append(p); n=(p-nc).normalized()+Vector((0,0,up)); s.N.append(n.normalized()); s.UV.append((uv[0]+(uv[2]-uv[0])*(a+1)/2,uv[1]+(uv[3]-uv[1])*(d+1)/2)); s.C.append(wind)
        s.F.append((b,b+1,b+2,b+3))
    def obj(s,name,m):
        me=bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in s.V],[],s.F); uv=me.uv_layers.new(name='UVMap'); ca=me.color_attributes.new('Color','BYTE_COLOR','POINT')
        for l in me.loops: uv.data[l.index].uv=s.UV[l.vertex_index]
        for i,c in enumerate(s.C): ca.data[i].color=(c,c,c,1)
        me.normals_split_custom_set_from_vertices([tuple(n) for n in s.N]); me.materials.append(m); o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o); return o
def setcol(o,f):
    ca=o.data.color_attributes.new('Color','BYTE_COLOR','POINT')
    for i,v in enumerate(o.data.vertices): c=f(v.co); ca.data[i].color=(c,c,c,1)
def join(obs,name):
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active=obs[0]
    if len(obs)>1: bpy.ops.object.join()
    obs[0].name=name; return obs[0]
def exp(name): 
    print('TREE',name,sum(len(p.vertices)-2 for o in bpy.data.objects if o.type=='MESH' for p in o.data.polygons)); bpy.ops.export_scene.gltf(filepath=f'{W}game/veg/{name}.glb',export_format='GLB',export_animations=False,export_yup=True,export_image_format='NONE',export_vertex_color='ACTIVE',export_all_vertex_colors=True)
def oak(name,leaf,SC,seed,kk=1.):
    rr=random.Random(seed); s=reset(); g=GL('tree_small_02'); pr={m:(P,U,I) for nd,m,P,U,I in g.prims()}; obs=[]
    for key,mn,T in(('tree_small_02_trunk','bark',800 if kk==1 else 500),('tree_small_02_branches','bark2',900 if leaf else 1500)):
        P_,U_,I_=pr[key]
        if mn=='bark2':   # ne garder que les plus grosses branches
            from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components as CC
            q=np.unique(np.round(P_,4),axis=0,return_inverse=True)[1].ravel(); J=q[I_]; n=q.max()+1; _,lab=CC(coo_matrix((np.ones(len(J)*2),(np.r_[J[:,0],J[:,1]],np.r_[J[:,1],J[:,2]])),shape=(n,n)),directed=False); tl=lab[J[:,0]]; ar=np.linalg.norm(np.cross(P_[I_[:,1]]-P_[I_[:,0]],P_[I_[:,2]]-P_[I_[:,0]]),axis=1); A_=np.bincount(tl,ar); top=np.argsort(-A_)[:(45 if leaf else 170)]; print('comps',len(A_)); I_=I_[np.isin(tl,top)]
        o=mesh(key,P_,U_,I_,newmat(mn)); bpy.context.view_layer.objects.active=o
        import bmesh
        bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-4); bm.to_mesh(o.data); bm.free()
        d=o.modifiers.new('d','DECIMATE'); d.ratio=T/len(o.data.polygons); bpy.ops.object.modifier_apply(modifier='d')
        print(mn,len(o.data.polygons))
        for v in o.data.vertices: v.co=Vector((v.co.x*SC*1.35,v.co.y*SC*1.35,v.co.z*SC))
        for p in o.data.polygons: p.use_smooth=True
        setcol(o,lambda c:min(1,max(0,c.z/(4.5*SC)-.3))*.35); obs.append(o)
    if leaf:
        z=np.load(W+'cards/tree1_cl.npz'); nc=Vector((0,0,2.9*SC)); b=B()
        for i,(c,r) in enumerate(zip(z['cen'],z['rad'])):
            c=Vector((c[0]*1.35,c[1]*1.35,c[2]))*SC; r=float(r)*SC*1.6
            for q in range(3):
                n=Vector((rr.gauss(0,1),rr.gauss(0,1),rr.gauss(0,.7))).normalized(); x=n.cross(Vector((0,0,1))).normalized(); y=x.cross(n).normalized()*-1; y=y if y.z>0 else -y; k=rr.randrange(4); u0,v0=(k%2)*.5,.5-(k//2)*.5
                if rr.random()<.5: x=-x
                b.quad(c+n*r*.12*rr.uniform(-1,1),x*r,y*r,(u0,v0,u0+.5,v0+.5),nc,.55+.45*min(1,c.z/(4.5*SC)))
        obs.append(b.obj('feuilles',newmat('leaf')))
    join([o for o in obs if o.data.materials[0].name.startswith('bark')],'tronc'); exp(name)
def tube(pts,rad,seg,m,vs=1.):
    V=[];F=[];UV=[]
    L=0
    for i,(p,r) in enumerate(zip(pts,rad)):
        if i: L+=(p-pts[i-1]).length
        for j in range(seg+1): a=j/seg*2*math.pi; V.append(p+Vector((math.cos(a)*r,math.sin(a)*r,0))); UV.append((j/seg*2,L*vs))
    for i in range(len(pts)-1):
        for j in range(seg): a=i*(seg+1)+j; F.append((a,a+1,a+seg+2,a+seg+1))
    me=bpy.data.meshes.new('t'); me.from_pydata([tuple(v) for v in V],[],F); uv=me.uv_layers.new(name='UVMap')
    for l in me.loops: uv.data[l.index].uv=UV[l.vertex_index]
    for p in me.polygons: p.use_smooth=True
    me.materials.append(m); o=bpy.data.objects.new('tronc',me); bpy.context.scene.collection.objects.link(o); return o
def fir(name,H,seed,mode='fir'):
    rr=random.Random(seed); s=reset(); m=newmat('barkfir'); wob=lambda z:Vector((math.sin(z*.7+seed)*.06,math.cos(z*.5+seed)*.06,0)); zs=[-.3,.0,.35]+[H*k/7 for k in range(1,8)]; r0=H*(.0165 if mode=='fir' else .0145)
    o=tube([Vector((0,0,z))+wob(z) for z in zs],[r0*1.7,r0*1.45,r0*1.1]+[max(.012,r0*(1-k/7)) for k in range(1,8)],8,m,.5); setcol(o,lambda c:max(0,c.z/H-.2)*.3); b=B(); 
    if mode=='fir':
        z=H*.13
        while z<H*.985:
            t=(z/H-.13)/.87; L=(H*.235)*(1-t)**.8+.18; n=max(3,int(7-3*t)); a0=rr.random()*6.28
            for q in range(n):
                a=a0+q/n*6.283+rr.uniform(-.25,.25); d=Vector((math.cos(a),math.sin(a),-.32+.75*t+rr.uniform(-.08,.08))).normalized(); l=L*rr.uniform(.82,1.12); sd=Vector((-math.sin(a),math.cos(a),0)); p=wob(z)+Vector((0,0,z)); k=rr.randrange(3)
                
                for rl in(rr.uniform(-.55,-.15),rr.uniform(.75,1.35)):
                    k=rr.randrange(3); up=sd.cross(d).normalized(); s2=(sd*math.cos(rl)+up*math.sin(rl)); b.quad(p+d*l*.5,s2*l*.42,d*l*.5,(k/3,0,(k+1)/3,1),Vector((0,0,z-L*.9)),.35+.5*t+.15)
            z+=max(.16,H*.053*(1-t*.6))
        for q in range(3): a=q*2.09; b.quad(Vector((0,0,H*.955))+wob(H),Vector((math.cos(a),math.sin(a),0))*H*.045,Vector((0,0,H*.065)),(0,0,1/3,1),Vector((0,0,H*.8)),.9)
    else:
        for i in range(int(H*5.5)):
            t=rr.random()**.7; z=H*(.42+.56*t); a=rr.random()*6.283; L=H*.2*(1-.55*abs(t-.35))*rr.uniform(.7,1.1); d=Vector((math.cos(a),math.sin(a),.25+rr.uniform(-.2,.4))).normalized(); sd=Vector((-math.sin(a),math.cos(a),rr.uniform(-.7,.7))).normalized(); b.quad(wob(z)+Vector((0,0,z))+d*L*.52,sd*L*.42,d*L*.52,(0,0,1,1),Vector((0,0,H*.62)),.8)
    b.obj('aiguilles',newmat('leaffir' if mode=='fir' else 'leafpine')); exp(name)
def bush(name,seed,r0):
    rr=random.Random(seed); reset(); b=B()
    for i in range(9):
        a=rr.random()*6.28; r=rr.uniform(0,.55)*r0; c=Vector((math.cos(a)*r,math.sin(a)*r,r0*rr.uniform(.28,.62))); n=Vector((rr.gauss(0,1),rr.gauss(0,1),rr.gauss(0,.4))).normalized(); x=n.cross(Vector((0,0,1))).normalized(); y=x.cross(n).normalized(); y=y if y.z>0 else -y; k=rr.randrange(4); s=r0*rr.uniform(.55,.75); u0,v0=(k%2)*.5,.5-(k//2)*.5; b.quad(c,x*s,y*s,(u0,v0,u0+.5,v0+.5),Vector((0,0,0)),.4)
    b.obj('buisson',newmat('leaf')); exp(name)
oak('oak',True,2.35,1); oak('oak2',True,1.75,9,.6); oak('oakdead',False,2.35,1); fir('fir',13,2); fir('pine',14,3,'pine'); fir('firdead',11,7,'none') if 0 else None; bush('bush',3,1.0); bush('bush2',8,.75)
# textures finales
A=Image.new('RGBA',(1536,512))
for i,c in enumerate('abc'): im=Image.open(f'{W}cards/p_fir_sapling_{c}.png').convert('RGBA').resize((512,512)); A.paste(im,(i*512,0))
A.resize((1024,512)).save(W+'cards/fir_atlas.png')
