import bpy,sys,math,json; from mathutils import Vector,Matrix; sys.argv=['x']
W='/root/w/'
def build(name,ruin):
    bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=W+'ph/modular_fort_01/m.gltf')
    S={o.name.replace('modular_fort_01_',''):o for o in bpy.data.objects if o.type=='MESH'}; mats=sorted({m.name for o in S.values() for m in o.data.materials}); 
    if not ruin: print(mats,[i.name for i in bpy.data.images])
    out=[]
    def put(k,x,y,yaw,dz=0,sc=1):   # position du centre bas, repère blender (y = -z godot)
        o=S[k]; me=o.data.copy(); V=[v.co for v in me.vertices]; c=Vector(((min(v.x for v in V)+max(v.x for v in V))/2,(min(v.y for v in V)+max(v.y for v in V))/2,min(v.z for v in V))); M=Matrix.Translation((x,y,dz))@Matrix.Rotation(yaw,4,'Z')@Matrix.Scale(sc,4)@Matrix.Translation(-c); me.transform(M); q=bpy.data.objects.new('p',me); bpy.context.scene.collection.objects.link(q); out.append(q)
    H=24
    for i in range(4):
        a=i*math.pi/2; R=Matrix.Rotation(a,3,'Z'); P=lambda x,y:(R@Vector((x,y,0)))
        t=P(H,-H); 
        if not(ruin and i==2): put('tower_round',t.x,t.y,a,-.3 if not ruin else -.3-3.2*(i==1))
        # côté i : le long de x a y=-H (i=0 : façade porte, -y blender = +z godot)
        segs=[(-14.9,'wall_thin_straight_01'),(0,'wall_thin_gate_01' if i==0 else 'wall_thin_straight_04'),(14.9,'wall_thin_straight_02')]
        for x,k in segs:
            if ruin and ((i==2 and x>5) or (i==1 and x==0)): continue
            p=P(x*.745 if x else 0,-H); put(k,p.x,p.y,a-math.pi/2,-.3)
    for o in list(bpy.data.objects):
        if o not in out: bpy.data.objects.remove(o,do_unlink=True)
    bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in out]; bpy.context.view_layer.objects.active=out[0]; bpy.ops.object.join(); o=bpy.context.view_layer.objects.active; o.name=name
    for m in o.data.materials: m.name='fort_'+m.name.split('01_')[1].split('_')[0]
    t=sum(len(p.vertices)-2 for p in o.data.polygons); d=o.modifiers.new('d','DECIMATE'); d.ratio=min(1,14000/t); bpy.ops.object.modifier_apply(modifier='d'); print('FORT',name,t,'->',len(o.data.polygons))
    bpy.ops.export_scene.gltf(filepath=W+f'game/build/{name}.glb',export_format='GLB',export_image_format='NONE',export_yup=True)
    if not ruin: bpy.ops.wm.save_as_mainfile(filepath=W+'tmp_fort.blend')
build('fort',False); build('fort_r',True)
