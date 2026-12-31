import bpy,sys,math,random; from mathutils import Vector,Matrix,Quaternion
import numpy as np
which=sys.argv[1]; W='/root/w/'; sys.argv=['x']
from PIL import Image,ImageFilter
def noisetex(p,c0,c1,size=512,seed=1,dark=.4):
    r=np.random.default_rng(seed); a=np.zeros((size,size))
    for o in range(1,8):
        n=2**o; g=r.random((n,n)); a+=np.asarray(Image.fromarray((np.tile(g,(3,3))*255).astype('uint8')).resize((size*3,size*3),Image.BICUBIC).crop((size,size,size*2,size*2)),float)/255/1.45**o
    a=(a-a.min())/(a.max()-a.min()); a=np.clip((a-.25)*1.7,0,1)[...,None]; im=np.array(c0)*(1-a)+np.array(c1)*a; Image.fromarray((np.clip(im,0,1)*255).astype('uint8')).save(p)
def mat(name,diff,norm=None,rough=.8,metal=0.,em=None,col=None):
    m=bpy.data.materials.new(name); m.use_nodes=True; nt=m.node_tree; nt.nodes.clear(); b=nt.nodes.new('ShaderNodeBsdfPrincipled'); o=nt.nodes.new('ShaderNodeOutputMaterial'); nt.links.new(b.outputs[0],o.inputs[0])
    if diff: t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(diff); nt.links.new(t.outputs[0],b.inputs['Base Color'])
    if col: b.inputs['Base Color'].default_value=(*col,1)
    if norm: n=nt.nodes.new('ShaderNodeTexImage'); n.image=bpy.data.images.load(norm); n.image.colorspace_settings.name='Non-Color'; k=nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(n.outputs[0],k.inputs['Color']); nt.links.new(k.outputs[0],b.inputs['Normal'])
    if em: b.inputs['Emission Color'].default_value=(*em,1); b.inputs['Emission Strength'].default_value=6
    b.inputs['Roughness'].default_value=rough; b.inputs['Metallic'].default_value=metal; m.use_backface_culling=True; return m
def boxuv(me,s):
    uv=me.uv_layers.get('UVMap') or me.uv_layers.new(name='UVMap')
    for p in me.polygons:
        n=p.normal; a=max(range(3),key=lambda i:abs(n[i])); i,j=((1,2),(0,2),(0,1))[a]
        for l in p.loop_indices: c=me.vertices[me.loops[l].vertex_index].co; uv.data[l].uv=(c[i]*s,c[j]*s)
def eye(name,p,r,arm,m,bone='head'):
    import bmesh
    me=bpy.data.meshes.new(name); bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=2,radius=r); bmesh.ops.translate(bm,verts=bm.verts,vec=p); bm.to_mesh(me); o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o); me.materials.append(m); g=o.vertex_groups.new(name=bone); g.add(range(len(me.vertices)),1,'REPLACE'); me.uv_layers.new(name='UVMap'); return o
def finish(cid,arm,obs):
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs: o.select_set(True)
    bpy.context.view_layer.objects.active=obs[0]; bpy.ops.object.join(); b=obs[0]; b.name=cid; b.parent=arm
    for m in list(b.modifiers): b.modifiers.remove(m)
    m=b.modifiers.new('Armature','ARMATURE'); m.object=arm; arm.name='Armature'
    for o in list(bpy.data.objects):
        if o not in(arm,b): bpy.data.objects.remove(o,do_unlink=True)
    print('CREA',cid,'tris',sum(len(p.vertices)-2 for p in b.data.polygons))
    bpy.ops.export_scene.gltf(filepath=f'{W}chars/{cid}.glb',export_format='GLB',export_animations=False,export_yup=True)
    s=bpy.context.scene; h=max((b.matrix_world@v.co).z for v in b.data.vertices)
    cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); s.collection.objects.link(cam); cam.location=(h*.8,-h*1.9,h*.75); cam.rotation_euler=(Vector((0,0,h*.52))-cam.location).to_track_quat('-Z','Y').to_euler(); s.camera=cam
    l=bpy.data.objects.new('l',bpy.data.lights.new('l','SUN')); l.data.energy=3; l.rotation_euler=(.8,.2,.5); s.collection.objects.link(l); w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.2,.23,.28,1)
    s.render.engine='CYCLES'; s.cycles.samples=16; s.render.resolution_x=s.render.resolution_y=640; s.render.filepath=f'{W}prev/{cid}.png'; bpy.ops.render.render(write_still=True)
def rig(src):
    bpy.ops.wm.open_mainfile(filepath=f'{W}chars/{src}.blend'); arm=next(o for o in bpy.data.objects if o.type=='ARMATURE'); return arm,{b.name:arm.matrix_world@b.head_local for b in arm.data.bones}
if which=='skeleton':
    arm,J=rig('hero_m'); 
    for o in list(bpy.data.objects):
        if o is not arm: bpy.data.objects.remove(o,do_unlink=True)
    with bpy.data.libraries.load(W+'oga/fgc_skeleton.blend') as (a,b): b.objects=[n for n in a.objects if n.startswith('BONES') or n=='Manny_Armature']
    sa=bpy.data.objects['Manny_Armature']; [bpy.context.scene.collection.objects.link(o) for o in bpy.data.objects if o.name.startswith('BONES') or o is sa]; bpy.context.view_layer.update(); S={b.name:(sa.matrix_world@b.head_local,sa.matrix_world@b.tail_local) for b in sa.data.bones}
    def basis(a,b,side=None):
        z=(b-a).normalized(); 
        if side is None: return None
        x=(side-z*side.dot(z)).normalized(); return Matrix((x,z.cross(x),z)).transposed()
    def seg(sa_,sb,ta,tb,ss=None,ts=None,w=None):
        k=(tb-ta).length/(sb-sa_).length
        if ss is None: R=(sb-sa_).rotation_difference(tb-ta).to_matrix()
        else: R=basis(ta,tb,ts)@basis(sa_,sb,ss).transposed()
        D=(sb-sa_).normalized(); w=w or k
        def f(p):
            d=p-sa_; al=D*d.dot(D); return ta+R@(al*k+(d-al)*w)
        return f
    hipz=J['thigh_l'].z; sh=J['upperarm_l']; hd=J['head']
    def tor(p):
        z=np.interp(p.z,[15,20.9,32,35.4,45],[hipz-5.9*.05,hipz,sh.z,hd.z-.01,hd.z+.5]); kx=sh.x/3.75; return Vector((p.x*kx,(p.y-1.)*.05+.03,z))
    FN={'INDEX':'index','MID':'middle','RING':'ring','PINKY':'pinky','THUMB':'thumb'}
    fmap={}
    for s_,q in(('.L','_l'),('.R','_r')):
        idx=S['FING_INDEX_A'+s_][0]; pk=S['FING_PINKY_A'+s_][0]; ti=J['index_01'+q]; tp=J['pinky_01'+q]
        el=S['RADIUS'+s_][0]; wr=S['HAND'+s_][0]; sho=S['HUMERUS'+s_][0]
        fmap['HUMERUS'+s_]=(seg(sho,el,J['upperarm'+q],J['lowerarm'+q],w=.05),'upperarm'+q)
        for n in('RADIUS','ULNA'): fmap[n+s_]=(seg(el,wr,J['lowerarm'+q],J['hand'+q],pk-idx,tp-ti,w=.05),'lowerarm'+q)
        hf=seg(wr,S['FING_MID_A'+s_][0],J['hand'+q],J['middle_01'+q],pk-idx,tp-ti,w=.05)
        for n in S:
            if n.endswith(s_) and ('PALM' in n or n.startswith('HAND')): fmap[n]=(hf,'hand'+q)
        for F,f in FN.items():
            A=[S[f'FING_{F}_{c}{s_}'] for c in('ABC' if F!='THUMB' else 'AB')]; pts=[a[0] for a in A]+[A[-1][1]]
            tb=[f'{f}_0{i}{q}' for i in((1,2,3) if F!='THUMB' else (2,3))]; tp_=[J[b] for b in tb]; tp_.append(tp_[-1]+(tp_[-1]-tp_[-2])*.8)
            for i,c in enumerate('ABC' if F!='THUMB' else 'AB'): fmap[f'FING_{F}_{c}{s_}']=(seg(pts[i],pts[i+1],tp_[i],tp_[i+1],pk-idx,tp-ti,w=.05),tb[i])
        fmap['FEMUR'+s_]=(seg(S['FEMUR'+s_][0],S['TIBIA'+s_][0],J['thigh'+q],J['calf'+q],w=.052),'thigh'+q)
        for n in('TIBIA','FIBULA','PATELLA'): fmap[n+s_]=(seg(S['TIBIA'+s_][0],S['FOOT'+s_][0],J['calf'+q],J['foot'+q],w=.052),'calf'+q)
        an=S['FOOT'+s_][0]; fk=J['foot'+q]
        def ff(p,an=an,fk=fk,sg=1 if s_=='.L' else -1):
            d=(p-an)*.0545; c,s=math.cos(sg*.12),math.sin(sg*.12); return Vector((fk.x+d.x*c-d.y*s,fk.y+d.x*s+d.y*c,max(.004,fk.z+(p.z-an.z)*(fk.z-.004)/(4.8-1.75))))
        for n in S:
            if n.endswith(s_) and (n.startswith('TOE') or n.startswith('FOOT')): fmap[n]=(ff,('ball' if n.startswith('TOE') else 'foot')+q)
        for n in('CLAVICLE','SCAPULA'): fmap[n+s_]=(tor,'clavicle'+q)
    hs=S['HEAD'][0]
    for n in('HEAD','JAW'): fmap[n]=(lambda p:hd+Vector(((p.x)*.0545,(p.y-.4)*.0545-.0,(p.z-35.5)*.0545)),'head')
    obs=[]
    for o in [o for o in bpy.data.objects if o.name.startswith('BONES')]:
        if o.name not in bpy.context.scene.objects: bpy.context.scene.collection.objects.link(o)
        for m in list(o.modifiers): o.modifiers.remove(m)
        mw=o.matrix_world.copy(); gn={g.index:g.name for g in o.vertex_groups}; new=[]; wg={}
        for v in o.data.vertices:
            p=mw@v.co; b=gn[max(v.groups,key=lambda q:q.weight).group] if v.groups else ''
            if b in fmap: f,t=fmap[b]
            else:
                f=tor; z=f(p).z; t='pelvis' if b=='PELVIS' or z<J['spine_01'].z else 'spine_03' if b.startswith(('RIB','STERN')) else 'neck_01' if z>J['neck_01'].z-.04 else 'spine_03' if z>J['spine_03'].z+.03 else 'spine_02' if z>J['spine_02'].z else 'spine_01'
                if 'RIB' in o.name: t='spine_03'
            new.append(f(p)); wg.setdefault(t,[]).append(v.index)
        o.parent=None; o.matrix_world=Matrix(); 
        if o.data.shape_keys: o.shape_key_clear()
        for v,p in zip(o.data.vertices,new): v.co=p
        o.vertex_groups.clear()
        for t,i in wg.items(): o.vertex_groups.new(name=t).add(i,1,'REPLACE')
        bpy.context.view_layer.objects.active=o
        for p in o.data.polygons: p.use_smooth=True
        n=sum(len(p.vertices)-2 for p in o.data.polygons)
        if 'SPINE' in o.name: d=o.modifiers.new('d','DECIMATE'); d.ratio=.3; bpy.ops.object.modifier_apply(modifier='d')
        o.data.materials.clear(); obs.append(o)
    noisetex(W+'tmp_bone.png',(.30,.235,.15),(.78,.72,.58),seed=4); bm_=mat('os',W+'tmp_bone.png',W+'acg/Rock030_NormalGL.jpg' if 0 else None,.7)
    for o in obs: o.data.materials.append(bm_); boxuv(o.data,3.)
    em=mat('oeil',None,em=(.15,.6,1.),col=(.1,.4,.8))
    skull=next(o for o in obs if 'HEAD' in o.name); 
    for sx in(-1,1): obs.append(eye('oe%d'%sx,hd+Vector((sx*.033,-.063,.088)),.011,arm,em))
    # casque et pagne repris des tenues
    with bpy.data.libraries.load(W+'chars/guard.blend') as (a,b): b.objects=[n for n in a.objects]
    finish('skeleton',arm,obs)
if which=='golem':
    arm,J=rig('brute'); rnd=random.Random(5)
    for o in list(bpy.data.objects):
        if o is not arm: bpy.data.objects.remove(o,do_unlink=True)
    import bmesh
    def rock(name,c,ax,size,bone,seed,sub=3,cuts=11):
        r=random.Random(seed); bm=bmesh.new(); bmesh.ops.create_icosphere(bm,subdivisions=sub,radius=1); pl=[]
        for i in range(cuts): n=Vector((r.gauss(0,1),r.gauss(0,1),r.gauss(0,1))).normalized(); pl.append((n,r.uniform(.62,.86)))
        for v in bm.verts:
            for n,d in pl:
                k=v.co.dot(n)-d
                if k>0: v.co-=n*k*.93
        from mathutils import noise
        for v in bm.verts: v.co+=v.co.normalized()*(noise.noise(v.co*2.3+Vector((seed,0,0)))*.10+noise.noise(v.co*6+Vector((0,seed,0)))*.035)
        z=ax.normalized(); q=Vector((0,0,1)).rotation_difference(z).to_matrix()
        for v in bm.verts: v.co=c+q@Vector((v.co.x*size[0],v.co.y*size[1],v.co.z*size[2]))
        me=bpy.data.meshes.new(name); bm.normal_update(); bm.to_mesh(me); bm.free(); o=bpy.data.objects.new(name,me); bpy.context.scene.collection.objects.link(o); o.vertex_groups.new(name=bone).add(range(len(me.vertices)),1,'REPLACE')
        for p in me.polygons: p.use_smooth=True
        return o
    P=lambda a,b,t:J[a].lerp(J[b],t); U=Vector((0,0,1)); obs=[]; k=0
    def add(*a,**kw):
        global k; k+=1; obs.append(rock('r%d'%k,*a,k*7+1,**kw))
    for q in('_l','_r'):
        sg=1 if q=='_l' else -1; d=J['lowerarm'+q]-J['upperarm'+q]; add(J['upperarm'+q]+Vector((sg*.05,0,.06)),d,(.23,.22,.24),'upperarm'+q); add(P('upperarm'+q,'lowerarm'+q,.62),d,(.12,.12,.17),'upperarm'+q,sub=2)
        d=J['hand'+q]-J['lowerarm'+q]; add(P('lowerarm'+q,'hand'+q,.45),d,(.17,.16,.25),'lowerarm'+q); add(P('hand'+q,'middle_01'+q,.9),J['middle_01'+q]-J['hand'+q],(.15,.13,.17),'hand'+q)
        for i,f in enumerate(('index','ring')): add(J[f+'_02'+q],J[f+'_03'+q]-J[f+'_01'+q],(.05,.05,.10),f+'_01'+q,sub=2)
        d=J['calf'+q]-J['thigh'+q]; add(P('thigh'+q,'calf'+q,.45),d,(.19,.19,.34),'thigh'+q); d=J['foot'+q]-J['calf'+q]; add(P('calf'+q,'foot'+q,.45),d,(.19,.19,.34),'calf'+q); add(J['calf'+q]+Vector((0,-.06,0)),U,(.10,.10,.11),'calf'+q,sub=2)
        add(P('foot'+q,'ball'+q,.55)+Vector((0,0,.03)),J['ball'+q]-J['foot'+q],(.15,.12,.23),'foot'+q)
    c=J['spine_03']; top=J['neck_01']; add(c.lerp(top,.55)+Vector((0,-.02,0)),Vector((1,0,0)),(.29,.25,.37),'spine_03'); add(c.lerp(top,.75)+Vector((0,.16,.03)),U,(.27,.18,.28),'spine_03'); add(P('spine_01','spine_03',.6),U,(.24,.21,.23),'spine_02'); add(J['pelvis'],Vector((1,0,0)),(.2,.21,.3),'pelvis')
    add(J['head']+Vector((0,-.03,.05)),U,(.16,.17,.21),'head'); add(J['head']+Vector((0,-.13,.0)),Vector((1,0,0)),(.07,.09,.12),'head',sub=2)
    for i in range(5): a=rnd.uniform(-1,1); add(c.lerp(top,rnd.uniform(.6,1.15))+Vector((a*.22,.22,0)),Vector((a*.6,.7,1)),(.05,.05,rnd.uniform(.13,.24)),'spine_03',sub=2,cuts=7)
    A=Image.open(W+'acg/Rock030_Color.jpg').convert('RGB').resize((1024,1024)); A.save(W+'tmp_gol.png'); Image.open(W+'acg/Rock030_NormalGL.jpg').convert('RGB').resize((1024,1024)).save(W+'tmp_goln.png')
    m=mat('pierre',W+'tmp_gol.png',W+'tmp_goln.png',.9)
    for o in obs: o.data.materials.append(m); boxuv(o.data,1.3)
    em=mat('oeil',None,em=(1.,.42,.08),col=(1,.4,.05))
    for sx in(-1,1): obs.append(eye('g%d'%sx,J['head']+Vector((sx*.06,-.175,.075)),.022,arm,em))
    obs.append(eye('coeur',c.lerp(top,.5)+Vector((0,-.235,0)),.075,arm,em,'spine_03'))
    finish('golem',arm,obs)
