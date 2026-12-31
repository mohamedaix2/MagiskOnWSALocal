import bpy,sys,os,json,math,numpy as np
from mathutils import Vector
W='/root/w/'
sys.path.insert(0,W); from glb import CT,NC
class GL:
    def __init__(s,k): s.k=k; s.j=json.load(open(f'{W}ph/{k}/m.gltf')); s.b=[np.memmap(f"{W}ph/{k}/{b['uri']}",np.uint8,'r') for b in s.j['buffers']]
    def acc(s,i):
        a=s.j['accessors'][i]; v=s.j['bufferViews'][a['bufferView']]; t=CT[a['componentType']]; n=NC[a['type']]; o=v.get('byteOffset',0)+a.get('byteOffset',0); return np.frombuffer(s.b[v['buffer']],t,offset=o,count=a['count']*n).reshape(-1,n)
    def prims(s,name=None):
        for nd in s.j['nodes']:
            if 'mesh' in nd and (name is None or name in nd['name']):
                for p in s.j['meshes'][nd['mesh']]['primitives']: yield nd,s.j['materials'][p['material']]['name'],s.acc(p['attributes']['POSITION']),s.acc(p['attributes']['TEXCOORD_0']),s.acc(p['indices']).reshape(-1,3)
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True); s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.samples=24; s.render.film_transparent=True; s.view_settings.view_transform='Standard'; s.cycles.transparent_max_bounces=24; s.cycles.max_bounces=0; return s
def emat(name,diff,alpha=None,ao=.5,dist=.25,bri=1.):
    m=bpy.data.materials.new(name); m.use_nodes=True; nt=m.node_tree; nt.nodes.clear(); N=nt.nodes.new; L=nt.links.new
    t=N('ShaderNodeTexImage'); t.image=bpy.data.images.load(diff); e=N('ShaderNodeEmission'); a=N('ShaderNodeAmbientOcclusion'); a.inputs['Distance'].default_value=dist; a.samples=6
    mr=N('ShaderNodeMapRange'); mr.inputs['To Min'].default_value=(1-ao)*bri; mr.inputs['To Max'].default_value=bri; L(a.outputs['AO'],mr.inputs['Value'])
    mx=N('ShaderNodeVectorMath'); mx.operation='SCALE'; L(t.outputs['Color'],mx.inputs[0]); L(mr.outputs[0],mx.inputs['Scale']); L(mx.outputs[0],e.inputs['Color']); o=N('ShaderNodeOutputMaterial')
    if alpha:
        q=N('ShaderNodeTexImage'); q.image=bpy.data.images.load(alpha); q.image.colorspace_settings.name='Non-Color'; g=N('ShaderNodeMath'); g.operation='GREATER_THAN'; g.inputs[1].default_value=.4; L(q.outputs['Color'],g.inputs[0]); T=N('ShaderNodeBsdfTransparent'); x=N('ShaderNodeMixShader'); L(g.outputs[0],x.inputs[0]); L(T.outputs[0],x.inputs[1]); L(e.outputs[0],x.inputs[2]); L(x.outputs[0],o.inputs[0])
    else: L(e.outputs[0],o.inputs[0])
    return m
def mesh(name,P,UV,I,m):
    # y-haut -> z-haut
    u,inv=np.unique(I.ravel(),return_inverse=True); V=np.asarray(P[u],float); V=np.stack([V[:,0],-V[:,2],V[:,1]],1); F=inv.reshape(-1,3)
    me=bpy.data.meshes.new(name); me.vertices.add(len(V)); me.vertices.foreach_set('co',V.ravel()); me.loops.add(F.size); me.loops.foreach_set('vertex_index',F.ravel()); me.polygons.add(len(F)); me.polygons.foreach_set('loop_start',np.arange(0,F.size,3)); me.polygons.foreach_set('loop_total',np.full(len(F),3)); 
    uv=me.uv_layers.new(name='UVMap'); q=np.asarray(UV[u],float)[F.ravel()].copy(); q[:,1]=1-q[:,1]; uv.data.foreach_set('uv',q.ravel()); me.update(); me.validate(); o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o); me.materials.append(m); return o
def ortho(s,c,r,wd,hd,px,out,samples=24):
    # c centre, r direction de vue (vecteur vers la caméra), wd/hd taille monde
    cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); s.collection.objects.link(cam); cam.data.type='ORTHO'; cam.data.ortho_scale=max(wd,hd); cam.location=Vector(c)+Vector(r).normalized()*50; cam.data.clip_end=200
    cam.rotation_euler=(-Vector(r)).to_track_quat('-Z','Y').to_euler(); s.camera=cam; s.render.resolution_x=int(px*wd/max(wd,hd)); s.render.resolution_y=int(px*hd/max(wd,hd)); s.render.image_settings.file_format='PNG'; s.render.image_settings.color_mode='RGBA'; s.cycles.samples=samples; s.render.filepath=out; bpy.ops.render.render(write_still=True)
def bleed(p,out=None,thr=110):
    from PIL import Image; from scipy.ndimage import distance_transform_edt as D
    a=np.asarray(Image.open(p).convert('RGBA')).copy(); m=a[...,3]>thr
    if m.any(): i=D(~m,return_distances=False,return_indices=True); a[...,:3]=a[i[0],i[1],:3]
    Image.fromarray(a).save(out or p)
