import bpy,math,numpy as np; from mathutils import Matrix,Vector,Quaternion
import bmesh
from PIL import Image,ImageEnhance
W='/root/w/'; D=W+'oga/3dwolf_blend/'
bpy.ops.wm.open_mainfile(filepath=D+'dog2.blend'); a=bpy.data.objects['Armature']; m=bpy.data.objects['dog2']
for o in list(bpy.data.objects):
    if o not in(a,m): bpy.data.objects.remove(o,do_unlink=True)
im=np.asarray(Image.open(D+'dog2Color.png').convert('RGB').resize((1024,1024)),float)/255; g=im@np.array([.35,.45,.2]); blue=(im[...,2]>im[...,0]+.05)
r=np.random.default_rng(2); n=np.asarray(Image.fromarray((r.random((512,512))*255).astype('uint8')).resize((1024,1024),Image.BICUBIC),float)/255; n2=np.asarray(Image.fromarray((r.random((24,24))*255).astype('uint8')).resize((1024,1024),Image.BICUBIC),float)/255
g=np.clip(g*.95+.035,0,1)**.85; g=g*(.62+.5*n)*(.7+.55*n2); c=np.stack([g*.60,g*.585,g*.58],-1); Image.fromarray((np.clip(c,0,1)*255).astype('uint8')).save(W+'tmp_wolf.png'); Image.open(D+'dog2Normal.png').convert('RGB').resize((1024,1024)).save(W+'tmp_wolfn.png')
def mat(name,d,nrm=None,em=None):
    M=bpy.data.materials.new(name); M.use_nodes=True; nt=M.node_tree; nt.nodes.clear(); b=nt.nodes.new('ShaderNodeBsdfPrincipled'); o=nt.nodes.new('ShaderNodeOutputMaterial'); nt.links.new(b.outputs[0],o.inputs[0]); b.inputs['Roughness'].default_value=.95
    if d: t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(d); nt.links.new(t.outputs[0],b.inputs['Base Color'])
    if nrm: q=nt.nodes.new('ShaderNodeTexImage'); q.image=bpy.data.images.load(nrm); q.image.colorspace_settings.name='Non-Color'; k=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(q.outputs[0],k.inputs['Color']); nt.links.new(k.outputs[0],b.inputs['Normal'])
    if em: b.inputs['Emission Color'].default_value=(*em,1); b.inputs['Emission Strength'].default_value=6; b.inputs['Base Color'].default_value=(*em,1)
    M.use_backface_culling=True; return M
m.data.materials.clear(); m.data.materials.append(mat('pelage',W+'tmp_wolf.png',W+'tmp_wolfn.png'))
for p in m.data.polygons: p.use_smooth=True
B=a.data.bones; em=mat('oeil',None,None,(1.,.55,.08)); es=[]
for s in('Left','Right'):
    me=bpy.data.meshes.new('e'+s); bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=2,radius=.052/.025); p=B[f'b_{s}Eye'].head_local.copy(); p.x*=1.28; p.z+=.045/.025; bmesh.ops.translate(bm,verts=bm.verts,vec=p); bm.to_mesh(me); o=bpy.data.objects.new('e'+s,me); bpy.context.scene.collection.objects.link(o); o.matrix_world=a.matrix_world; o.vertex_groups.new(name='b_Head').add(range(len(me.vertices)),1,'REPLACE'); me.materials.append(em); me.uv_layers.new(name=m.data.uv_layers[0].name); es.append(o)
bpy.context.view_layer.update(); bpy.ops.object.select_all(action='DESELECT')
for o in es+[m]: o.select_set(True)
bpy.context.view_layer.objects.active=m; bpy.ops.object.join()
R3={b.name:b.matrix_local.to_3x3() for b in B}
def X(b,th,ax=(1,0,0),t=None):
    r=R3[b]; M=(r.inverted()@Matrix.Rotation(th,3,Vector(ax))@r).to_4x4()
    if t: M.translation=r.inverted()@(Vector(t)/.025)
    return M
def bake(name,n,f):
    act=bpy.data.actions.new(name); a.animation_data_create(); a.animation_data.action=act
    for i in range(n+1):
        pose=f(i/n)
        for b in a.pose.bones:
            v=pose.get(b.name); b.rotation_mode='QUATERNION'; M=Matrix() if v is None else (X(b.name,*v) if isinstance(v,tuple) else X(b.name,v)); 
            if isinstance(M,Matrix): b.rotation_quaternion=M.to_quaternion(); b.keyframe_insert('rotation_quaternion',frame=i)
            if b.name=='b_Hip' : b.location=M.translation; b.keyframe_insert('location',frame=i)
    act.use_fake_user=True
S,C,pi=math.sin,math.cos,math.pi
def leg(ph,A,F,st=.6):
    ph%=1
    if ph<st: th=-A+2*A*ph/st; fl=0
    else: u=(ph-st)/(1-st); th=A*C(pi*u); fl=F*S(pi*u)
    return th,fl
def legs(P,phs,A,F,st,off=0,hoff=0):
    for s,ph in zip(('Left','Right'),phs[:2]):
        t,f=leg(ph,A,F,st); P[f'b_{s}UpperArm']=t*1.0-f*.35+off; P[f'b_{s}ForeArm']=f*1.15; P[f'b_{s}Hand01']=f*.9-t*.25; P[f'b_{s}Hand02']=-t*.35-f*.3; P[f'b_{s}Shoulder']=t*.25
    for s,ph in zip(('Left','Right'),phs[2:]):
        t,f=leg(ph,A,F,st); P[f'b_{s}Leg01']=t*.95-f*.45+hoff; P[f'b_{s}Leg02']=f*.95; P[f'b_{s}Foot01']=-f*.75-t*.2; P[f'b_{s}Foot02']=f*.7-t*.3
def tail(P,b,sw,ph,A=.12):
    for i in range(1,5): P[f'b_Tail0{i}']=b[i-1]+A*S(2*pi*ph-i*.6)
def walk(u):
    P={}; legs(P,(u,u+.5,u+.75,u+.25),.36,.5,.62); P['b_Hip']=(0,(1,0,0),(0,-.05+.025*C(4*pi*u),0)); P['b_Spine02']=(.04*S(2*pi*u),(0,1,0)); P['b_Neck']=.32+.04*S(4*pi*u); P['b_Head']=-.15; tail(P,(-.45,.1,.1,.1),0,u); return P
def run(u):
    P={}; legs(P,(u,u+.1,u+.48,u+.58),.85,1.0,.42); k=C(2*pi*(u+.05)); P['b_Hip']=(.13*k,(1,0,0),(0,-.06+.13*S(2*pi*u+.6),0)); P['b_Spine01']=-.12*k; P['b_Spine02']=-.12*k; P['b_Spine03']=-.10*k; P['b_Neck']=.5+.13*k; P['b_Head']=-.38; tail(P,(-.15+.12*k,.06,.06,.1),0,u,.15); return P
def idle(u):
    P={}; s=S(2*pi*u); P['b_Hip']=(0,(1,0,0),(0,-.03+.012*s,0)); P['b_Spine03']=.02*s; P['b_Neck']=.22+.04*s; P['b_Head']=(.22*S(2*pi*u),(0,1,0)); P['b_Jaw']=.12+.06*S(8*pi*u); tail(P,(-.5,.12,.1,.1),0,u,.08)
    for q in('Left','Right'): P[f'b_{q}UpperArm']=-.02; P[f'b_{q}Leg01']=-.03; P[f'b_{q}Leg02']=.05
    return P
def key(u,ks):
    for (u0,v0),(u1,v1) in zip(ks,ks[1:]):
        if u<=u1: t=(u-u0)/(u1-u0); t=t*t*(3-2*t); return v0+(v1-v0)*t
    return ks[-1][1]
def bite(u):
    P={}; c=key(u,[(0,0),(.25,1),(.5,0),(1,0)]); j=key(u,[(0,0),(.25,0),(.48,1),(.65,.7),(1,0)]); jaw=key(u,[(0,.1),(.3,.65),(.5,.7),(.58,0),(1,.1)])
    P['b_Hip']=(.12*c-.18*j,(1,0,0),(0,-.28*c+.22*j,-.25*c+.75*j)); P['b_Neck']=.55*c+.25*j; P['b_Head']=-.45*c-.25*j; P['b_Jaw']=jaw; P['b_Spine03']=.1*c-.1*j; tail(P,(-.2-.3*j,.1,.1,.1),0,u,.05)
    for q in('Left','Right'): P[f'b_{q}UpperArm']=.35*c-.95*j; P[f'b_{q}ForeArm']=-.45*c+.55*j; P[f'b_{q}Hand01']=.3*c+.2*j; P[f'b_{q}Leg01']=-.5*c+.6*j; P[f'b_{q}Leg02']=.75*c-.35*j; P[f'b_{q}Foot01']=-.4*c+.2*j
    return P
def hit(u):
    k=S(pi*u)*math.exp(-u); P={'b_Hip':(.0,(1,0,0),(0,-.15*k,-.35*k)),'b_Neck':(.6*k,(0,1,.4)),'b_Head':(.4*k,(0,1,0)),'b_Spine02':(.25*k,(0,1,0)),'b_Jaw':.4*k}; tail(P,(-.7*k-.3,.1,.1,.1),0,u,.05); return P
def death(u):
    r=key(u,[(0,0),(.25,.1),(.7,1),(1,1)]); d=key(u,[(0,0),(.3,.35),(.7,1),(.8,.94),(.9,1),(1,1)]); P={}
    P['b_Hip']=(-1.45*r,(0,0,1),(.45*r,-1.5*d,0)); P['b_Neck']=.35*r; P['b_Head']=.15*r; P['b_Jaw']=.35*r
    for i,q in enumerate(('Left','Right')): P[f'b_{q}UpperArm']=-.35*r+.25*i*r; P[f'b_{q}ForeArm']=.6*r; P[f'b_{q}Hand01']=.5*r; P[f'b_{q}Leg01']=-.25*r+.3*i*r; P[f'b_{q}Leg02']=.5*r; P[f'b_{q}Foot01']=-.2*r
    tail(P,(.3*r,.1,.1,.1),0,0,0); return P
def howl(u):
    k=key(u,[(0,0),(.2,1),(.8,1),(1,0)]); P={'b_Hip':(.08*k,(1,0,0),(0,-.12*k,0)),'b_Neck':-.45*k+.03*S(20*pi*u)*k,'b_Head':-.75*k,'b_Jaw':.45*k,'b_Spine03':-.1*k}
    for q in('Left','Right'): P[f'b_{q}Leg01']=-.2*k; P[f'b_{q}Leg02']=.3*k; P[f'b_{q}Foot01']=-.15*k; P[f'b_{q}UpperArm']=-.08*k
    tail(P,(-.4,.1,.1,.1),0,u,.05); return P
bpy.context.scene.render.fps=30
for x in list(bpy.data.actions): bpy.data.actions.remove(x)
for nm,n,f in(('idle',90,idle),('walk',32,walk),('run',15,run),('atk1',24,bite),('hit',14,hit),('death',36,death),('howl',75,howl)): bake(nm,n,f)
a.scale=(.025*.40,)*3
bpy.ops.export_scene.gltf(filepath=W+'crea/wolf.glb',export_format='GLB',export_animations=True,export_animation_mode='ACTIONS',export_yup=True,export_force_sampling=True)
