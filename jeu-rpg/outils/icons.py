import bpy,math,random,os; from mathutils import Vector,Matrix,Euler
W='/root/w/'; OUT=W+'game/ui/items/'; os.makedirs(OUT,exist_ok=True)
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True); s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.samples=24; s.cycles.use_denoising=True; s.render.film_transparent=True; s.render.resolution_x=s.render.resolution_y=192; s.view_settings.view_transform='AgX'; s.view_settings.look='AgX - High Contrast'; w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.5,.55,.7,1); w.node_tree.nodes['Background'].inputs[1].default_value=.42
    for e,p,c in((420,(3,-4,5),(1,.9,.75)),(260,(-4,-1,2),(.5,.65,1)),(300,(1,4,3),(1,.75,.5))): l=bpy.data.lights.new('l','AREA'); l.energy=e; l.size=2; l.color=c; o=bpy.data.objects.new('l',l); o.location=p; s.collection.objects.link(o); o.rotation_euler=(Vector((0,0,0))-o.location).to_track_quat('-Z','Y').to_euler()
    return s
def mt(c,me=0,ro=.4,em=0,tex=None,tr=0):
    m=bpy.data.materials.new('m'); m.use_nodes=True; b=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value=(*c,1); b.inputs['Metallic'].default_value=me; b.inputs['Roughness'].default_value=ro; b.inputs['Emission Color'].default_value=(*c,1); b.inputs['Emission Strength'].default_value=em; b.inputs['Transmission Weight'].default_value=tr
    if tex and os.path.exists(tex): t=m.node_tree.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(tex); x=m.node_tree.nodes.new('ShaderNodeMix'); x.data_type='RGBA'; x.blend_type='MULTIPLY'; x.inputs[0].default_value=1; m.node_tree.links.new(t.outputs[0],x.inputs[6]); x.inputs[7].default_value=(*c,1); m.node_tree.links.new(x.outputs[2],b.inputs['Base Color'])
    return m
def named(n,glow=(.25,.65,1)):
    T=W+'game/tex/'; n=n.split('.')[0]; D=dict(glow=lambda:mt(glow,0,.15,.55),gold=lambda:mt((1,.70,.28),1,.25),bronze=lambda:mt((.75,.42,.18),1,.35),metal=lambda:mt((.62,.63,.66),1,.35,0,None),glass=lambda:mt((.9,.95,1),0,.05,0,None,1),cloth2=lambda:mt((.4,.7,1.4),0,.9,0,T+'cloth_a.jpg'))
    return D[n]() if n in D else mt((1.6,1.6,1.6) if n in('timber','trunk') else (1,1,1),0,.8,0,T+('trunk_a.jpg' if n=='trunk' else n+'_a.jpg'))
def shoot(s,name,dir_=(.55,-1,.45),pad=1.06):
    M=[o for o in bpy.data.objects if o.type=='MESH' and not o.name.startswith('Ico') or o.type=='MESH' and name in('anneau2','anneau3','fer','coeur_pierre')]; bpy.context.view_layer.update(); d=Vector(dir_).normalized(); q=d.to_track_quat('Z','Y'); R=q.to_matrix(); P=[]
    dg=bpy.context.evaluated_depsgraph_get()
    for o in M: e=o.evaluated_get(dg); me=e.to_mesh(); st=max(1,len(me.vertices)//3000); P+= [o.matrix_world@v.co for v in list(me.vertices)[::st]]
    X=[p.dot(R.col[0]) for p in P]; Y=[p.dot(R.col[1]) for p in P]; c=R.col[0]*(min(X)+max(X))/2+R.col[1]*(min(Y)+max(Y))/2; S=max(max(X)-min(X),max(Y)-min(Y))*pad
    cam=bpy.data.cameras.new('c'); cam.type='ORTHO'; cam.ortho_scale=S; o=bpy.data.objects.new('c',cam); s.collection.objects.link(o); mid=sum(P,Vector())/len(P); o.location=c+d*(d.dot(mid)+20*S); cam.clip_end=1000; o.rotation_euler=q.to_euler(); s.camera=o
    for l in [x for x in bpy.data.objects if x.type=='LIGHT']: l.location=c+d*d.dot(mid)+l.location*S*.55; l.data.energy*=S*S*.17; l.data.size*=S*.6
    s.render.filepath=OUT+name+'.png'; bpy.ops.render.render(write_still=True); print('ICO',name)
def imp(p,rot=(0,0,0),glow=(.25,.65,1),remat=True):
    bpy.ops.import_scene.gltf(filepath=W+'game/'+p+'.glb'); N=[o for o in bpy.context.selected_objects]
    for o in N:
        if o.type=='MESH' and remat:
            for i,m in enumerate(o.data.materials): o.data.materials[i]=named(m.name,glow)
    e=bpy.data.objects.new('e',None); bpy.context.scene.collection.objects.link(e)
    for o in N:
        if o.parent is None: o.parent=e
    e.rotation_euler=rot; return N
def prim(f,m,**k): f(**k); o=bpy.context.object; o.data.materials.append(m); bpy.ops.object.shade_smooth(); return o
O=bpy.ops.mesh
import sys; part=sys.argv[-1]; J=[]
for i in range(1,6): J.append(('baton%d'%i,lambda i=i:(imp('build/staff%d'%i,(0,.75,0)),None)[1],(.0,-1,.15)))
def ring(c,gem):
    prim(O.primitive_torus_add,c,major_radius=1,minor_radius=.17,major_segments=48,minor_segments=16,rotation=(1.2,.3,0))
    if gem: prim(O.primitive_ico_sphere_add,gem,radius=.36,subdivisions=1,location=(.28,-.33,1.05)); bpy.ops.object.shade_flat()
def amu(c,gem,big):
    prim(O.primitive_torus_add,c,major_radius=1,minor_radius=.05,major_segments=64,location=(0,0,1.1),rotation=(1.57,0,0)).scale=(1,1.25,1); prim(O.primitive_torus_add,c,major_radius=.42,minor_radius=.09,location=(0,0,-.55),rotation=(1.57,0,0)); g=prim(O.primitive_uv_sphere_add,gem,radius=.38,location=(0,0,-.55)); g.scale=(1,.5,1)
    if big:
        for i in range(12): a=i/12*6.283; prim(O.primitive_cube_add,c,size=.12,location=(math.sin(a)*.55,0,-.55+math.cos(a)*.55),rotation=(0,a,0))
G=mt
J+=[('anneau1',lambda:ring(mt((.8,.38,.18),1,.3),None),None),('anneau2',lambda:ring(mt((.8,.82,.86),1,.2),mt((.05,.2,1),0,.05,.5)),None),('anneau3',lambda:ring(mt((1,.68,.25),1,.25),mt((.05,.05,.07),.3,.15)),None),('amulette1',lambda:amu(mt((1,.7,.3),1,.3),mt((1,.35,.02),0,.05,.7),0),(0,-1,.1)),('amulette2',lambda:amu(mt((1,.75,.35),1,.2),mt((.2,.8,1),0,.05,1.6),1),(0,-1,.1))]
def pot(c,s=1,e=.6):
    k=mt((.95,.97,1),0,.03,0,None,1); prim(O.primitive_uv_sphere_add,mt(c,0,.1,e),radius=.86,segments=40,ring_count=24); prim(O.primitive_uv_sphere_add,k,radius=1,segments=40,ring_count=24); prim(O.primitive_cylinder_add,k,radius=.3,depth=.8,location=(0,0,1.25)); prim(O.primitive_torus_add,mt((.9,.7,.35),1,.3),major_radius=.33,minor_radius=.07,location=(0,0,1.02)); prim(O.primitive_cylinder_add,mt((.45,.26,.12),0,.9),radius=.27,depth=.42,location=(0,0,1.75))
    if s>1: prim(O.primitive_torus_add,mt((1,.72,.3),1,.25),major_radius=1.01,minor_radius=.06); prim(O.primitive_torus_add,mt((1,.72,.3),1,.25),major_radius=1.01,minor_radius=.06,rotation=(1.57,0,.7))
J+=[('potion_vie',lambda:pot((.9,.02,.03)),None),('potion_vie2',lambda:pot((1,.03,.08),2,.9),None),('potion_mana',lambda:pot((.03,.15,1)),None),('elixir',lambda:pot((1,.6,.08),2,1.1),None),('philtre',lambda:pot((1,.22,.02),1,1.),None),('essence',lambda:pot((.25,1,.8),1,1.6),None)]
def pain():
    for s,k in((1,0),): 
        o=prim(O.primitive_uv_sphere_add,mt((.55,.27,.09),0,.75),radius=1,segments=48,ring_count=24); o.scale=(1.5,.85,.62)
        for i in(-1,0,1): q=prim(O.primitive_uv_sphere_add,mt((.92,.72,.42),0,.9),radius=.5,location=(i*.62,0,.42),rotation=(0,0,.5)); q.scale=(.24,1.1,.45)
def croc():
    V_,F=[],[]; n,g=22,20
    for i in range(n+1):
        t=i/n; c=Vector((math.sin(t*1.25)*1.1,0,t*2.3)); r=.44*(1-t)**.72+.004
        for j in range(g): a=j/g*6.2832; V_.append(c+Vector((math.cos(a)*r*math.cos(t*.9),math.sin(a)*r*.85,-math.cos(a)*r*math.sin(t*.9))))
    for i in range(n):
        for j in range(g): F.append((i*g+j,i*g+(j+1)%g,(i+1)*g+(j+1)%g,(i+1)*g+j))
    me=bpy.data.meshes.new('c'); me.from_pydata(V_,[],F); o=bpy.data.objects.new('dent',me); bpy.context.scene.collection.objects.link(o); me.materials.append(mt((.80,.70,.48),0,.3)); [setattr(q,'use_smooth',True) for q in me.polygons]
    q=prim(O.primitive_uv_sphere_add,mt((.25,.04,.06),0,.5),radius=.5,location=(0,0,-.08)); q.scale=(1,.9,.55)
def os_():
    m=mt((.85,.78,.62),0,.6); prim(O.primitive_cylinder_add,m,radius=.2,depth=2.4,rotation=(0,.9,0))
    for s in(-1,1):
        for q in(-1,1): prim(O.primitive_uv_sphere_add,m,radius=.33,location=(s*.98+q*.14,0,s*.76-q*.2))
def rockm(c,gl=0):
    r=random.Random(3); o=prim(O.primitive_ico_sphere_add,mt(c,.6 if not gl else 0,.45),radius=1,subdivisions=3); 
    for v in o.data.vertices: v.co*=1+.22*math.sin(v.co.x*5+1)*math.sin(v.co.y*6)*math.cos(v.co.z*5)+r.uniform(-.04,.04)
    bpy.ops.object.shade_flat()
    if gl:
        for i in range(5): a=i*1.25; prim(O.primitive_uv_sphere_add,mt((1,.35,.05),0,.3,6),radius=.2,location=(math.sin(a)*.62,-.72,math.cos(a)*.62))
def gland():
    b=prim(O.primitive_uv_sphere_add,mt((.55,.32,.10),0,.3),radius=.8,segments=40,ring_count=24); b.scale=(.85,.85,1.15); c=prim(O.primitive_uv_sphere_add,mt((.30,.18,.08),0,.95),radius=.86,location=(0,0,.52),segments=32,ring_count=16); c.scale=(1,1,.62); prim(O.primitive_cylinder_add,mt((.25,.15,.07),0,.9),radius=.09,depth=.6,location=(.05,0,1.2),rotation=(0,.2,0)); prim(O.primitive_torus_add,mt((.4,1,.4),0,.3,3),major_radius=.74,minor_radius=.025,location=(0,0,-.1))
def let(c):
    o=prim(O.primitive_cube_add,mt((.86,.76,.56),0,.9),size=2); o.scale=(1.25,.04,.8)
    for s in(-1,1): f=prim(O.primitive_cube_add,mt((.74,.62,.42),0,.9),size=2,location=(s*.55,-.05,.28),rotation=(0,s*.62,0)); f.scale=(.72,.02,.012)
    prim(O.primitive_cylinder_add,mt(c,0,.35),radius=.24,depth=.12,location=(0,-.08,-.12),rotation=(1.57,0,0))
J+=[('pain',pain,None),('croc',croc,None),('os',os_,(0,-1,.2)),('fer',lambda:rockm((.10,.11,.14)),None),('coeur_pierre',lambda:rockm((.25,.23,.22),1),(0,-1,.25)),('graine',gland,None),('lettre',lambda:let((.7,.05,.05)),(.2,-1,.25)),('reponse',lambda:let((.1,.25,.6)),(.2,-1,.25)),('marteau',lambda:imp('props/hammer',(0,.7,0),remat=False),(.1,-1,.2)),('livre1',lambda:imp('props/books',(0,0,.4),remat=False),None),('montre',lambda:imp('props/watch',(0,0,0),remat=False),(.1,-1,.9)),('montre2',lambda:imp('props/watch',(0,0,0),remat=False),(.1,-.6,1)),('aube',lambda:imp('build/shard',glow=(1,.35,.40)),None),('zenith',lambda:imp('build/shard',glow=(1,.85,.35)),None),('crepuscule',lambda:imp('build/shard',glow=(.45,.25,1)),None)]
for i,c in enumerate(('hero_m','merchant','elder','boss','hero_f')): J.append(('robe%d'%(i+1),lambda c=c:robe(c),(.35,-1,.12)))
def robe(c):
    N=imp('chars/'+c,remat=False); 
    for o in N:
        if o.type=='MESH':
            arm=[m for m in o.modifiers]; dg=bpy.context.evaluated_depsgraph_get(); me=bpy.data.meshes.new_from_object(o.evaluated_get(dg)); q=bpy.data.objects.new('r',me); bpy.context.scene.collection.objects.link(q); q.matrix_world=o.matrix_world
            import bmesh; b=bmesh.new(); b.from_mesh(me); kill=[f for f in b.faces if any(k in me.materials[f.material_index].name for k in('skin','eyes','hair','brow','lash','beard','boot','shoe','hat','teeth'))]; bmesh.ops.delete(b,geom=kill,context='FACES'); z=[ (q.matrix_world@v.co).z for v in b.verts]; bmesh.ops.delete(b,geom=[v for v in b.verts if not v.link_faces],context='VERTS'); b.to_mesh(me); b.free()
    for o in N: bpy.data.objects.remove(o,do_unlink=True)
if __name__=='__main__':
    n,k=map(int,part.split('/'))
    for name,f,d in J[n::k]:
        try: s=reset(); f(); shoot(s,name,d or (.45,-1,.45))
        except Exception as e: print('ECHEC',name,repr(e)[:150])
