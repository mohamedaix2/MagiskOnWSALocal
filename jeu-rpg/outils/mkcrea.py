import bpy,sys,math,os
from mathutils import Matrix,Vector,Euler
which=sys.argv[1]; W='/root/w/'
bpy.ops.wm.read_factory_settings(use_empty=True)
def img(src,name,size,bri=1.,sat=1.):
    from PIL import Image,ImageEnhance
    i=Image.open(src).convert('RGB').resize((size,size),Image.LANCZOS)
    if bri!=1: i=ImageEnhance.Brightness(i).enhance(bri)
    if sat!=1: i=ImageEnhance.Color(i).enhance(sat)
    p=f'{W}tmp_{name}.png'; i.save(p); return bpy.data.images.load(p)
def mat(name,diff,norm=None,rough=.8,metal=0.):
    m=bpy.data.materials.new(name); m.use_nodes=True; nt=m.node_tree; nt.nodes.clear(); b=nt.nodes.new('ShaderNodeBsdfPrincipled'); o=nt.nodes.new('ShaderNodeOutputMaterial'); nt.links.new(b.outputs[0],o.inputs[0])
    t=nt.nodes.new('ShaderNodeTexImage'); t.image=diff; nt.links.new(t.outputs[0],b.inputs['Base Color']); b.inputs['Roughness'].default_value=rough; b.inputs['Metallic'].default_value=metal
    if norm: n=nt.nodes.new('ShaderNodeTexImage'); n.image=norm; n.image.colorspace_settings.name='Non-Color'; k=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(n.outputs[0],k.inputs['Color']); nt.links.new(k.outputs[0],b.inputs['Normal'])
    m.use_backface_culling=True
    return m
def dec(o,n):
    bpy.context.view_layer.objects.active=o; t=sum(len(p.vertices)-2 for p in o.data.polygons)
    if t>n: d=o.modifiers.new('d','DECIMATE'); d.ratio=n/t; bpy.ops.object.modifier_move_to_index(modifier='d',index=0); bpy.ops.object.modifier_apply(modifier='d')
def keep(objs):
    for o in list(bpy.data.objects):
        if o not in objs: bpy.data.objects.remove(o,do_unlink=True)
def export(name):
    bpy.ops.export_scene.gltf(filepath=f'{W}crea/{name}.glb',export_format='GLB',export_animations=True,export_animation_mode='ACTIONS',export_image_format='AUTO',export_yup=True,export_force_sampling=True,export_apply=False)
def shot(name,act,fr,h,yaw=-.5):
    s=bpy.context.scene; a=next(o for o in bpy.data.objects if o.type=='ARMATURE')
    if act in bpy.data.actions:
        a.animation_data_create(); a.animation_data.action=bpy.data.actions[act]
        try: a.animation_data.action_slot=bpy.data.actions[act].slots[0]
        except Exception as e: print(e)
    s.frame_set(fr); c=bpy.data.cameras.new('c'); co=bpy.data.objects.new('c',c); s.collection.objects.link(co); d=h*2.6; co.location=(math.sin(yaw)*d,-math.cos(yaw)*d,h*.8); co.rotation_euler=(Vector((0,0,h*.45))-co.location).to_track_quat('-Z','Y').to_euler(); s.camera=co
    l=bpy.data.objects.new('l',bpy.data.lights.new('l','SUN')); l.data.energy=3; l.rotation_euler=(.8,.2,-.5); s.collection.objects.link(l); w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.3,.33,.38,1)
    s.render.engine='CYCLES'; s.cycles.samples=12; s.render.resolution_x=480; s.render.resolution_y=480; s.render.filepath=f'{W}prev/c_{name}.png'; bpy.ops.render.render(write_still=True)
os.makedirs(W+'crea',exist_ok=True)
if which=='wolf':
    bpy.ops.wm.open_mainfile(filepath=W+'oga/wolf_1.blend'); a=bpy.data.objects['wolf_armature']; m=bpy.data.objects['wolf_female']; keep([a,m])
    i=bpy.data.images['wolf_female.png']; p=W+'tmp_wolfsrc.png'; i.save_render(p); m.data.materials.clear(); m.data.materials.append(mat('wolf',img(p,'wolf',1024,.8,.85),None,.9))
    m.modifiers['ARMATURE' if 'ARMATURE' in m.modifiers else m.modifiers[0].name].object=a
    for k in list(bpy.data.actions): k.name=k.name.replace('wolf_','')
    export('wolf'); shot('wolf','run',6,.9)
if which=='forest':
    bpy.ops.wm.open_mainfile(filepath=W+'oga/forest/forest-monster-final.blend'); a=bpy.data.objects['Armature']; m=bpy.data.objects['Monster']; t=bpy.data.objects['Tree']
    T=W+'oga/forest/texture/'; print(os.listdir(T))
    bpy.data.images['forest-monster-skin1.png'].save_render(W+'tmp_f1.png'); bpy.data.images['forest-monster-norm.png'].save_render(W+'tmp_f2.png')
    print('tree mats',[n.image.name for n in t.data.materials[0].node_tree.nodes if n.type=='TEX_IMAGE'] if t.data.materials[0].node_tree else None)
    m.data.materials.clear(); m.data.materials.append(mat('fmon',img(W+'tmp_f1.png','fmon',1024),img(W+'tmp_f2.png','fmonn',1024),.85))
    keep([a,m]); export('forest'); shot('forest','Walk',10,9)
if which=='dog':
    bpy.ops.wm.open_mainfile(filepath=W+'oga/3dwolf_blend/dog2.blend'); a=bpy.data.objects['Armature']; m=bpy.data.objects['dog2']; keep([a,m])
    m.data.materials.clear(); m.data.materials.append(mat('wolf',img(W+'oga/3dwolf_blend/dog2Color.png','wolf',1024),img(W+'oga/3dwolf_blend/dog2Normal.png','wolfn',1024),.9))
    for b in a.data.bones: print(b.name,'<',b.parent and b.parent.name,[round(x*.025,2) for x in b.head_local],[round(x*.025,2) for x in b.tail_local])
    print(a.location,a.rotation_euler,[tuple(round(v,2) for v in m.matrix_world@Vector(c)) for c in m.bound_box][::6])
    shot('dog','',1,3.3,.9)
if which=='skel':
    import glob
    D=W+'oga/SkeletonOutlaw_0/SkeletonOutlaw/'
    bpy.ops.import_scene.fbx(filepath=D+'Source Model/SkeletonOutlaw.fbx')
    for o in bpy.data.objects: print(o.type,o.name,o.parent and o.parent.name,[round(x,2) for x in o.dimensions],[round(x,3) for x in o.scale],len(o.data.polygons) if o.type=='MESH' else '',[m.name for m in o.data.materials] if o.type=='MESH' else '')
    a=next(o for o in bpy.data.objects if o.type=='ARMATURE'); print([b.name for b in a.data.bones])
    h=max((o.matrix_world@Vector(c)).z for o in bpy.data.objects if o.type=='MESH' for c in o.bound_box); print('h',h)
    shot('skel','',1,h,.5)
