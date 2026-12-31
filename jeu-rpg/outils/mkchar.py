import bpy,sys,os,glob,json,math
sys.path.insert(0,'/root/w'); import mpfb_boot
bpy.ops.wm.read_factory_settings(use_empty=True); mpfb_boot.boot()
import logging
from bl_ext.user_default.mpfb.services.humanservice import HumanService as H
from bl_ext.user_default.mpfb.services.targetservice import TargetService as T
from bl_ext.user_default.mpfb.services.locationservice import LocationService as LS
U='/root/.config/blender/5.3/extensions/.user/user_default/mpfb/data/'
from chars_cfg import CH
from PIL import Image,ImageEnhance
import numpy as np
def find(kind,name,ext='mhclo'):
    r=glob.glob(f'{U}{kind}/{name}/*.{ext}')+glob.glob(f'{U}{kind}/**/{name}.{ext}',recursive=True)
    if not r: raise SystemExit('missing '+kind+' '+name)
    return r[0]
def mhmat_of(mhclo):
    m=None
    for l in open(mhclo,errors='ignore'):
        if l.startswith('material '): m=os.path.join(os.path.dirname(mhclo),l.split(None,1)[1].strip())
    return m
def parse_mat(p):
    d={}
    if p and os.path.exists(p):
        for l in open(p,errors='ignore'):
            s=l.split()
            if len(s)>=2:
                if s[0]=='diffuseTexture': d['diff']=os.path.join(os.path.dirname(p),' '.join(s[1:]))
                if s[0]=='normalmapTexture': d['nrm']=os.path.join(os.path.dirname(p),' '.join(s[1:]))
                if s[0]=='diffuseColor': d['col']=[float(x) for x in s[1:4]]
    return d
TD='/root/w/chars/tex/'; os.makedirs(TD,exist_ok=True)
def tex(path,name,size,tint=None,sat=1,bri=1,con=1,alpha=False,mx=2.2,gam=1.):
    im=Image.open(path).convert('RGBA'); im=im.resize((size,size),Image.LANCZOS)
    a=np.asarray(im).astype(np.float32)/255; rgb=a[...,:3]; al=a[...,3:]
    g=rgb.mean(-1,keepdims=True); rgb=g+(rgb-g)*sat
    if tint is not None:
        lum=g/max(float((g*al).sum()/max(al.sum(),1)),.02); rgb=np.clip(lum,0,mx)**gam*np.array(tint)
    rgb=(rgb-.5*0)*bri
    if con!=1: m=rgb.mean(); rgb=(rgb-m)*con+m
    out=np.concatenate([np.clip(rgb,0,1),al if alpha else np.ones_like(al)],-1)
    im=Image.fromarray((out*255).astype(np.uint8)); 
    if not alpha: im=im.convert('RGB')
    f=TD+name+('.png' if alpha else '.jpg'); im.save(f,quality=92); return f
def mat(name,diff,nrm=None,rough=.8,metal=0,alpha=False,nstr=1,twos=False):
    m=bpy.data.materials.new(name); m.use_nodes=True; nt=m.node_tree; nt.nodes.clear()
    o=nt.nodes.new('ShaderNodeOutputMaterial'); b=nt.nodes.new('ShaderNodeBsdfPrincipled'); nt.links.new(b.outputs[0],o.inputs[0])
    b.inputs['Roughness'].default_value=rough; b.inputs['Metallic'].default_value=metal
    if diff:
        t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(diff); nt.links.new(t.outputs['Color'],b.inputs['Base Color'])
        if alpha: nt.links.new(t.outputs['Alpha'],b.inputs['Alpha'])
    if nrm:
        t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(nrm); t.image.colorspace_settings.name='Non-Color'
        n=nt.nodes.new('ShaderNodeNormalMap'); n.inputs['Strength'].default_value=nstr; nt.links.new(t.outputs[0],n.inputs['Color']); nt.links.new(n.outputs[0],b.inputs['Normal'])
    m.use_backface_culling=not twos
    return m
def ntex(p,name,size):
    im=Image.open(p).convert('RGB').resize((size,size),Image.LANCZOS); f=TD+name+'.png'; im.save(f); return f
def hide(out,c):
    # retire les faces couvertes par une couche exterieure
    from mathutils.bvhtree import BVHTree
    import bmesh
    order=[o for o in out if not any(k in o.name for k in('eyes','brows','lash','_hair'))]
    for i,o in enumerate(order[:-1]):
        outer=order[i+1:]
        trees=[]
        for q in outer:
            bm=bmesh.new(); bm.from_mesh(q.data); bm.transform(q.matrix_world); bm.normal_update(); trees.append(BVHTree.FromBMesh(bm)); bm.free()
        bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update(); mw=o.matrix_world; kill=[]
        lim=.16 if i==0 else .45
        for f in bm.faces:
            hits=0; pts=[f.calc_center_median()]+[v.co for v in f.verts]
            n=(mw.to_3x3()@f.normal).normalized()
            for p in pts:
                p=mw@p
                for t in trees:
                    h=t.ray_cast(p-n*.004,n,lim)
                    if h[0] is not None and h[1].dot(n)>.05: hits+=1; break
            if hits==len(pts): kill.append(f)
        bmesh.ops.delete(bm,geom=kill,context='FACES'); bm.to_mesh(o.data); bm.free()
        print('  hide',o.name,len(kill))
def beard(cid,c,arm,base):
    import random
    from mathutils import Vector
    rnd=random.Random(3); o=c['beard']; L=o['len']; hb=arm.data.bones['head']; hp=arm.matrix_world@hb.head_local
    bs=[v.co for v in out_body_head(cid)]
    # menton = point le plus avant (−y) dans la tranche basse de la tete
    top=max(v.z for v in bs); fr=[v for v in bs if abs(v.x)<.012 and v.z>top-.27]
    nose=min((v for v in fr if v.z>top-.19),key=lambda v:v.y); chin=min((v for v in fr if nose.z-.095<v.z<nose.z-.06),key=lambda v:v.y)
    V=[];F=[];UV=[]
    def strip(p,w,l,yaw,out_,curl):
        b=len(V); seg=5; side=Vector((math.cos(yaw),math.sin(yaw),0)); fw=Vector((math.sin(yaw),-math.cos(yaw),0))
        for i in range(seg+1):
            t=i/seg; ww=w*(1-.65*t*t); q=p+fw*(out_*math.sin(t*1.7))+Vector((0,0,-l*t))+side*(curl*t*t)
            V.append(q-side*ww); V.append(q+side*ww); UV.append((o['u'][0],o['v'][0]+(o['v'][1]-o['v'][0])*t)); UV.append((o['u'][1],o['v'][0]+(o['v'][1]-o['v'][0])*t))
            if i: F.append((b+2*i-2,b+2*i-1,b+2*i+1,b+2*i))
    for row in range(5):
        for k in range(N_:=17 if o.get('short') else 11):
            a=(k/(N_-1)-.5)*2.9+rnd.uniform(-.08,.08); r=.05+.014*abs(a)
            p=Vector((math.sin(a)*r,chin.y+.05-math.cos(a)*r+.004*row,chin.z+.008-row*.009+.034*abs(a)**1.4*.55))
            if o.get('short'): strip(p,rnd.uniform(.009,.013),L*rnd.uniform(.7,1.05)*(1-.35*abs(a)/1.25),a,.012+.003*(4-row),rnd.uniform(-.006,.006))
            else: strip(p,rnd.uniform(.012,.02),L*rnd.uniform(.75,1.05)*(1-.32*abs(a)/1.25),a,.03+.012*(4-row)*.6,rnd.uniform(-.02,.02))
    for s_ in(-1,1):   # moustache
        for k in range(5): strip(Vector((s_*(.005+.007*k),nose.y+.022+.0035*k,nose.z-.018-.003*k)),.008,o.get('mus',.07),s_*(.3+.14*k),.01,s_*.02)
    me=bpy.data.meshes.new('beard'); me.from_pydata([tuple(v) for v in V],[],F); ob=bpy.data.objects.new(cid+'_beard',me); bpy.context.scene.collection.objects.link(ob)
    uv=me.uv_layers.new(name='UVMap')
    for l in me.loops: uv.data[l.index].uv=UV[l.vertex_index]
    g=ob.vertex_groups.new(name='head'); g.add(range(len(V)),1,'REPLACE')
    hf=glob.glob(f"{U}hair/{o['hair']}/*.mhclo")[0]; d=parse_mat(mhmat_of(hf))
    me.materials.append(mat(cid+'_beard',tex(d['diff'],cid+'_beard',512,alpha=True,**o.get('col',{})),None,rough=.8,alpha=True,twos=True))
    m=ob.modifiers.new('Armature','ARMATURE'); m.object=arm
    for p in me.polygons: p.use_smooth=True
    return ob
def out_body_head(cid):
    b=bpy.data.objects[cid+'_body']; return b.data.vertices
def build(cid):
    c=CH[cid]
    macro=T.get_default_macro_info_dict()
    for k,v in c['macro'].items():
        if k=='race': macro['race']=v
        else: macro[k]=v
    base=H.create_human(macro_detail_dict=macro,mask_helpers=True)
    for t,v in c.get('targets',{}).items():
        fp=T.target_full_path(t)
        if fp: T.load_target(base,fp,weight=v)
        else: print('NO TARGET',t)
    arm=H.add_builtin_rig(base,'game_engine')
    objs=[('body',base,None)]
    for kind,name,key in [('eyes','low-poly','eyes'),('eyebrows',c.get('brows','eyebrow001'),'brows'),('eyelashes','eyelashes02','lash')]+([('hair',c['hair'],'hair')] if c.get('hair') else []):
        f=glob.glob(f'{U}{kind}/{name}/*.mhclo'); 
        if not f: print('nf',kind,name); continue
        o=H.add_mhclo_asset(f[0],base,asset_type=kind.capitalize(),subdiv_levels=0,material_type='MAKESKIN'); objs.append((key,o,f[0]))
    for cl in c['clothes']:
        f=find('clothes',cl['n']); o=H.add_mhclo_asset(f,base,asset_type='Clothes',subdiv_levels=0,material_type='MAKESKIN'); objs.append((cl['n'],o,f))
    T.bake_targets(base) if hasattr(T,'bake_targets') else None
    out=[]
    S=c.get('tex',1024)
    for key,o,f in objs:
        bpy.context.view_layer.objects.active=o; bpy.ops.object.select_all(action='DESELECT'); o.select_set(True)
        if o.data.shape_keys: bpy.ops.object.shape_key_remove(all=True,apply_mix=True)
        for m in list(o.modifiers):
            if m.type in('MASK','SUBSURF'):
                if m.type=='SUBSURF': o.modifiers.remove(m)
                else: bpy.ops.object.modifier_apply(modifier=m.name)
        tgt=c['tris'].get(key if key in c['tris'] else ('cloth' if key not in('body','eyes','brows','lash','hair') else key))
        n=sum(len(p.vertices)-2 for p in o.data.polygons)
        if tgt and n>tgt:
            d=o.modifiers.new('dec','DECIMATE'); d.ratio=tgt/n
            if key=='body':   # garder le visage détaillé
                pass
            bpy.ops.object.modifier_move_to_index(modifier='dec',index=0); bpy.ops.object.modifier_apply(modifier='dec')
        if key not in('body','eyes','brows','lash','hair'):
            oo=next(x for x in c['clothes'] if x['n']==key)
            if oo.get('cut'):
                import bmesh
                bm=bmesh.new(); bm.from_mesh(o.data); mw=o.matrix_world
                bmesh.ops.delete(bm,geom=[f for f in bm.faces if (mw@f.calc_center_median()).z>oo['cut']],context='FACES'); bm.to_mesh(o.data); bm.free()
        if key=='hair' and c.get('haircap'):
            import bmesh
            top=max((base.matrix_world@v.co).z for v in base.data.vertices)
            bm=bmesh.new(); bm.from_mesh(o.data); mw=o.matrix_world
            bmesh.ops.delete(bm,geom=[f for f in bm.faces if max((mw@v.co).z for v in f.verts)>top-.075],context='FACES'); bm.to_mesh(o.data); bm.free()
        o.data.materials.clear()
        if key=='body':
            mm=glob.glob(U+"skins/"+c["skin"]+"/*.mhmat")
            d=parse_mat(mm[0]); sk=c.get('skinopt',{})
            o.data.materials.append(mat(cid+'_skin',tex(d['diff'],cid+'_skin',S,**sk),ntex(d['nrm'],cid+'_skin_n',S) if d.get('nrm') and os.path.exists(d['nrm']) else None,rough=c.get('skinrough',.55)))
        elif key=='eyes':
            e=glob.glob(f'{U}eyes/materials/{c.get("eye","brown")}*.mhmat')[0]; d=parse_mat(e)
            o.data.materials.append(mat(cid+'_eyes',tex(d['diff'],cid+'_eyes',256),rough=.15))
        else:
            d=parse_mat(mhmat_of(f)); opt=next((x for x in c['clothes'] if x['n']==key),{}) if key not in('brows','lash','hair') else c.get(key+'opt',{})
            al=key in('brows','lash','hair') or opt.get('alpha',False)
            sz=opt.get('size',S if key!='brows' and key!='lash' else 256)
            if 'src' in opt:   # texture PBR externe
                dd=opt['src']
                df=tex(dd[0],cid+'_'+key[-14:],sz,**opt.get('col',{})); nn=ntex(dd[1],cid+'_'+key[-14:]+'_n',sz) if dd[1] else None
                if 'uv' in opt:
                    for l in o.data.uv_layers.active.data: l.uv=(l.uv[0]*opt['uv'],l.uv[1]*opt['uv'])
            else:
                if not d.get('diff') or not os.path.exists(d['diff']): print('no diff',key,d); 
                df=tex(d['diff'],cid+'_'+key[-14:],sz,alpha=al,**opt.get('col',{})) if d.get('diff') and os.path.exists(d['diff']) else None
                nn=ntex(d['nrm'],cid+'_'+key[-14:]+'_n',sz) if d.get('nrm') and os.path.exists(d['nrm']) else None
            m=mat(cid+'_'+key[-14:],df,nn,rough=opt.get('rough',.85),metal=opt.get('metal',0),alpha=al,twos=True)
            o.data.materials.append(m)
        for p in o.data.polygons: p.material_index=0; p.use_smooth=True
        o.name=cid+'_'+key[-14:]; out.append(o)
    hide(out,c)
    if c.get('beard'): out.append(beard(cid,c,arm,base))
    # fusion en un maillage multi-surfaces
    bpy.ops.object.select_all(action='DESELECT')
    for o in out:
        o.select_set(True)
        for uv in list(o.data.uv_layers)[1:]: o.data.uv_layers.remove(uv)
        o.data.uv_layers[0].name='UVMap'
        for a in [m for m in o.modifiers if m.type!='ARMATURE']: o.modifiers.remove(a)
    bpy.context.view_layer.objects.active=out[0]; bpy.ops.object.join()
    b=bpy.context.active_object; b.name=cid
    b.parent=arm; arm.name='Armature'
    # garder seulement groupes d'os
    bn={x.name for x in arm.data.bones}
    for g in list(b.vertex_groups):
        if g.name not in bn: b.vertex_groups.remove(g)
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL',limit=4); bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL',lock_active=False)
    tr=sum(len(p.vertices)-2 for p in b.data.polygons)
    print('CHAR',cid,'tris',tr,'h',round(b.dimensions.z,2),'bones',len(arm.data.bones),'mods',[m.type for m in b.modifiers])
    return arm,b
def preview(cid,arm,b,path,head=False):
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.samples=14; s.cycles.use_denoising=False; s.render.resolution_x=360; s.render.resolution_y=640
    cam=bpy.data.objects.new('c',bpy.data.cameras.new('c')); s.collection.objects.link(cam); h=b.dimensions.z
    cam.location=(1.1,-3.6*h/1.8,h*.62); s.camera=cam; cam.data.lens=50
    from mathutils import Vector
    cam.rotation_euler=(Vector((0,0,h*.5))-cam.location).to_track_quat('-Z','Y').to_euler()
    for loc,e in [((2,-3,4),260),((-3,-1,2),90),((0,3,3),160)]:
        l=bpy.data.lights.new('l','AREA'); l.energy=e; l.size=2; lo=bpy.data.objects.new('l',l); lo.location=loc; lo.rotation_euler=(Vector((0,0,1))-Vector(loc)).to_track_quat('-Z','Y').to_euler(); s.collection.objects.link(lo)
    w=bpy.data.worlds.new('w'); s.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.25,.28,.33,1)
    if head:
        s.render.resolution_x=400; s.render.resolution_y=400; cam.location=(.35,-1.25,h*.95); cam.data.lens=70; cam.rotation_euler=(Vector((0,0,arm.data.bones['head'].head_local.z+.07))-cam.location).to_track_quat('-Z','Y').to_euler()
    s.render.filepath=path; bpy.ops.render.render(write_still=True)
if __name__=='__main__':
    cid=sys.argv[1]
    arm,b=build(cid)
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); b.select_set(True)
    bpy.ops.export_scene.gltf(filepath=f'/root/w/chars/{cid}.glb',use_selection=True,export_animations=False,export_image_format='AUTO',export_yup=True)
    bpy.ops.wm.save_as_mainfile(filepath=f'/root/w/chars/{cid}.blend')
    preview(cid,arm,b,f'/root/w/prev/{cid}.png')
    preview(cid,arm,b,f'/root/w/prev/{cid}_h.png',True)
