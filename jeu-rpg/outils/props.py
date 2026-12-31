import bpy,sys,os,math,json; from mathutils import Vector
from PIL import Image
W='/root/w/'
# nom: (modele, tris, taille texture, filtre noeud, echelle, sans_normale)
P={
'chest':('treasure_chest',2600,1024,None,1),'barrel':('wine_barrel_01',700,512,None,1),'crate1':('wooden_crate_01',500,512,None,1),'crate2':('wooden_crate_02',500,512,None,1),'barrels':('wooden_barrels_01',2200,512,None,1),
'lantern':('wooden_lantern_01',1100,512,None,1),'table1':('WoodenTable_01',800,512,None,1),'table3':('WoodenTable_03',900,512,None,1),'stool':('wooden_stool_01',500,512,None,1),'bench':('painted_wooden_bench',500,512,None,1),
'shelf':('wooden_bookshelf_worn',900,512,None,1),'books':('book_encyclopedia_set_01',1100,512,None,1),'bucket':('wooden_bucket_01',700,512,None,1),'basket':('wicker_basket_01',900,512,None,1),'firepit':('stone_fire_pit',1500,512,None,1),
'statue':('gothic_statue',5000,1024,None,1),'castledoor':('large_castle_door',2600,1024,None,1),'irongate':('large_iron_gate',3000,512,None,1),
'rock07':('rock_07',900,1024,None,1),'rock09':('rock_09',900,1024,None,1),'cliff1':('rock_face_01',2200,1024,None,1),'cliff2':('rock_face_02',2200,1024,None,1),'boulder':('boulder_01',1200,1024,None,1),'stone01':('stone_01',500,512,None,1),'nboulder':('namaqualand_boulder_05',900,1024,None,1),
'mrock1':('rock_moss_set_01',900,1024,'rock01',1),'mrock2':('rock_moss_set_01',900,1024,'rock02',1),'mrock4':('rock_moss_set_01',800,1024,'rock04',1),'mrock5':('rock_moss_set_01',900,1024,'rock05',1),
'log1':('dead_tree_trunk',1400,1024,None,1),'log2':('dead_tree_trunk_02',1400,1024,None,1),'stump':('tree_stump_01',1000,512,None,1),'roots':('root_cluster_01',2200,512,None,1),
'estoc':('antique_estoc',1400,512,None,1),'mace':('ornate_medieval_mace',1400,512,None,1),'hammer':('ornate_war_hammer',1200,512,None,1),'dagger':('ornate_medieval_dagger',1200,512,None,1),'shield':('kite_shield',1200,512,None,1),'axe':('wooden_axe',900,512,None,1),
'watch':('vintage_pocket_watch',1600,512,None,1),'horse':('horse_statue_01',3000,512,None,1),'vase1':('ceramic_vase_01',500,512,None,1),'vase3':('ceramic_vase_03',500,512,None,1),'candles':('brass_candleholders',2500,512,None,1),'candlestick':('wooden_candlestick',700,512,None,1),
'bed':('GothicBed_01',3000,512,None,1),'cabinet':('painted_wooden_cabinet',900,512,None,1),'spinwheel':('spinning_wheel_01',2500,512,None,1),'goblets':('brass_goblets',1200,512,None,1),'chandelier':('lantern_chandelier_01',1500,512,None,1),'apple':('food_apple_01',250,256,None,1),'pot':('planter_pot_clay',400,512,None,1),'bowl':('wooden_bowl_01',300,256,None,1),
'fern':('fern_02',1100,512,'fern_02_b',1),
}
def do(n):
    k,T,S,flt,sc=P[n]; bpy.ops.wm.read_factory_settings(use_empty=True); d=f'{W}ph/{k}'; tmp=f'{W}tmpx/{n}'; os.makedirs(tmp+'/textures',exist_ok=True)
    j=json.load(open(d+'/m.gltf'))
    for i in j['images']:
        u=i['uri']; im=Image.open(f'{d}/{u}').convert('RGB'); s=S if ('diff' in u or 'nor' in u) else S//2
        if max(im.size)>s: im=im.resize((s,s),Image.LANCZOS)
        im.save(f'{tmp}/{u}',quality=90)
    for b in j['buffers']:
        if not os.path.exists(f"{tmp}/{b['uri']}"): os.symlink(f"{d}/{b['uri']}",f"{tmp}/{b['uri']}")
    json.dump(j,open(tmp+'/m.gltf','w')); bpy.ops.import_scene.gltf(filepath=tmp+'/m.gltf')
    ms=[o for o in bpy.data.objects if o.type=='MESH' and (flt is None or flt in o.name)]
    for o in ms: M=o.matrix_world.copy(); o.parent=None; o.matrix_world=M
    for o in list(bpy.data.objects):
        if o not in ms: bpy.data.objects.remove(o,do_unlink=True)
    bpy.ops.object.select_all(action='DESELECT')
    for o in ms: o.select_set(True)
    bpy.context.view_layer.objects.active=ms[0]
    if len(ms)>1: bpy.ops.object.join()
    o=bpy.context.view_layer.objects.active; bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    import bmesh
    bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5); bm.to_mesh(o.data); bm.free()
    t=sum(len(p.vertices)-2 for p in o.data.polygons)
    if t>T:
        m=o.modifiers.new('d','DECIMATE'); m.ratio=T/t; bpy.ops.object.modifier_apply(modifier='d')
    V=[v.co for v in o.data.vertices]; lo=Vector([min(v[i] for v in V) for i in range(3)]); hi=Vector([max(v[i] for v in V) for i in range(3)]); c=Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z))
    for v in o.data.vertices: v.co=(v.co-c)*sc
    o.name=n; o.data.name=n
    for p in o.data.polygons: p.use_smooth=True
    print('PROP',n,t,'->',sum(len(p.vertices)-2 for p in o.data.polygons),[round(x,2) for x in (hi-lo)*sc],flush=True)
    bpy.ops.export_scene.gltf(filepath=f'{W}game/props/{n}.glb',export_format='GLB',export_animations=False,export_yup=True,export_image_format='JPEG',export_jpeg_quality=88)
a=sys.argv[1:]; sys.argv=['x']
for n in (a or P):
    try: do(n)
    except Exception as e: print('PROP ERR',n,e)
