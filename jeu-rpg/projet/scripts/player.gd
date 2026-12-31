class_name Player extends CharacterBody3D
# Héros : déplacement, caméra, combat, magie, rembobinage
var main:Main
var model:Node3D; var skel:Skeleton3D; var ap:AnimationPlayer; var tree:AnimationTree
var cam:Camera3D
var yaw:=0.0; var pitch:=-.12; var face:=0.0; var dist:=3.7
var alive:=true
var act_t:=0.0; var act:=""; var combo:=0; var combo_t:=0.0
var inv_t:=0.0; var dodge_t:=0.0; var ddir:=Vector3.ZERO
var cds:={}; var gcd:=0.0; var pot_cd:=0.0; var shift_cd:=0.0
var lock:Enemy; var aim:Enemy
var hist:=[]; var hist_t:=0.0
var safe:=[]; var safe_t:=0.0
var vy:=0.0; var air_t:=0.0; var spd:=0.0; var stepd:=0.0
var phoenix:=0.0; var combat_t:=0.0; var shk:=0.0; var stuck_t:=0.0
var weapon:Node3D; var wid:=""; var tip:Node3D; var wlight:OmniLight3D; var fill:OmniLight3D
var want:=Vector2.ZERO
var hitstop:=0.0; var frozen:=false; var fov_k:=0.0
var ghosts:=[]
static func humanoid(path:String)->Array:   # [modèle, squelette, lecteur d'animations]
	var m:Node3D=load("res://%s.glb"%path).instantiate(); var s:Skeleton3D=m.find_children("*","Skeleton3D",true,false)[0]; var a:AnimationPlayer
	var L:=m.find_children("*","AnimationPlayer",true,false)
	if path.begins_with("chars"):
		a=AnimationPlayer.new(); m.add_child(a); a.root_node=NodePath(".."); a.add_animation_library("",load("res://anim/humanoid.res"))
	else: a=L[0]
	return [m,s,a]
static func attach(s:Skeleton3D,path:String,bone:="hand_r",off:=Transform3D())->Node3D:
	var b:=BoneAttachment3D.new(); b.bone_name=bone; s.add_child(b); var w:Node3D=load("res://%s.glb"%path).instantiate()
	if path.begins_with("build"): Mats.apply(w)
	w.transform=off; b.add_child(w); return w
func setup():
	collision_layer=2; collision_mask=1; floor_max_angle=.95; floor_snap_length=.45; floor_stop_on_slope=true
	var cs:=CollisionShape3D.new(); var c:=CapsuleShape3D.new(); c.radius=.34; c.height=1.7; cs.shape=c; cs.position.y=.85; add_child(cs)
	var h:=humanoid("chars/hero_"+Game.hero); model=h[0]; skel=h[1]; ap=h[2]; add_child(model); _tree(); equip()
	cam=Camera3D.new(); cam.fov=62; cam.near=.12; cam.far=720; cam.top_level=true; add_child(cam); cam.current=true
func _tree():
	tree=AnimationTree.new(); var bt:=AnimationNodeBlendTree.new(); var lo:=AnimationNodeBlendSpace1D.new(); lo.min_space=0; lo.max_space=5; lo.sync=true
	for q in [["idle",0.],["walk",1.42],["jog",3.22],["run",4.03]]: var a:=AnimationNodeAnimation.new(); a.animation=q[0]; lo.add_blend_point(a,q[1],-1,q[0])
	bt.add_node("loco",lo); bt.add_node("ts",AnimationNodeTimeScale.new()); bt.connect_node("ts",0,"loco"); var prev:="ts"
	for q in [["up",true],["full",false]]:
		var an:=AnimationNodeAnimation.new(); an.animation="cast1"; bt.add_node(q[0]+"A",an); bt.add_node(q[0]+"S",AnimationNodeTimeScale.new()); bt.connect_node(q[0]+"S",0,q[0]+"A"); var os:=AnimationNodeOneShot.new(); os.fadein_time=.10; os.fadeout_time=.18
		if q[1]:
			os.filter_enabled=true
			for i in skel.get_bone_count():
				var n:=skel.get_bone_name(i); if not (n in ["Root","pelvis"] or n.begins_with("thigh") or n.begins_with("calf") or n.begins_with("foot") or n.begins_with("ball")): os.set_filter_path(NodePath("Armature/Skeleton3D:"+n),true)
		bt.add_node(q[0],os); bt.connect_node(q[0],0,prev); bt.connect_node(q[0],1,q[0]+"S"); prev=q[0]
	bt.connect_node("output",0,prev); tree.tree_root=bt; model.add_child(tree); tree.anim_player=tree.get_path_to(ap); tree.active=true
func play(layer:String,a:String,sp:=1.):
	(tree.tree_root.get_node(layer+"A") as AnimationNodeAnimation).animation=a; tree.set("parameters/%sS/scale"%layer,sp); tree.set("parameters/%s/request"%layer,AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
func stop_anim(l:String): tree.set("parameters/%s/request"%l,AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
const STAFF_OFF:=Transform3D(Basis(Vector3(1,0,0),Vector3(0,0,1),Vector3(0,-1,0)),Vector3(.0,.085,.0))
func equip():
	var id:String=Game.equip.arme.id if Game.equip.arme else ""
	if id==wid: return
	if weapon: weapon.get_parent().queue_free(); weapon=null
	wid=id
	if id=="": return
	var n:=int(id.substr(5)); weapon=attach(skel,"build/staff%d"%n,"hand_r",Transform3D(Basis.from_euler(OFF_R),Vector3(0,.09,0)+Basis.from_euler(OFF_R)*Vector3(0,-.82,0)).translated(OFF_P)); tip=Node3D.new(); tip.position=Vector3(0,1.76,0); weapon.add_child(tip); wlight=OmniLight3D.new(); wlight.light_color=Color(.4,.75,1.); wlight.omni_range=5.5; wlight.light_energy=.0; tip.add_child(wlight)
static var OFF_R:=Vector3(0,0,-PI/2); static var OFF_P:=Vector3(0,0,0.03)
func mid()->float: return 1.05
func targetable()->bool: return alive and inv_t<=0. and not frozen
func fwd()->Vector3: return Vector3(sin(yaw),0,cos(yaw))*-1.
func aim_dir()->Vector3: return -cam.global_basis.z
# ------------------------------------------------------- commandes
func look(d:Vector2):
	var s:float=.0032*Game.opt.sens; yaw=wrapf(yaw-d.x*s,-PI,PI); pitch=clampf(pitch-d.y*s*(-1. if Game.opt.inv else 1.),-1.05,.62)
func busy()->bool: return not alive or frozen or dodge_t>0. or act_t>0.
func _face_target():
	var t:=lock if lock else aim; var d:=(t.global_position-global_position) if t else fwd(); face=atan2(d.x,d.z)
func attack():
	if not alive or frozen or dodge_t>0. or (act_t>.12 and act!="") : return
	if Game.st<8.: main.ui.low("st"); return
	Game.st-=8.; combo=(combo+1)%3 if combo_t>0. else 0; combo_t=1.05; var a:String=["atk1","atk2","atk3"][combo]; var L:=ap.get_animation(a).length; var sp:=1.45+Game.stat("agi")*.012; play("full",a,sp); act="melee"; act_t=minf(L/sp*.62,.62); _face_target(); Sfx.at("souffle",global_position); var c:=combo; get_tree().create_timer(act_t*.5).timeout.connect(func(): _strike(c)); combat_t=5.
func _strike(c:int):
	if not alive: return
	var f:=Vector3(sin(face),0,cos(face)); var n:=0; var d:float=Game.melee()*[1.,1.12,1.6][c]*(1.25 if Game.buff>0 else 1.)
	for e in main.enemies:
		if e.alive:
			var v:Vector3=e.global_position-global_position; var h:=v.length(); v.y=0
			if h<2.55+e.rad and v.normalized().dot(f)>.15: e.hurt(d,"physique",v.normalized(),{"knock":1.+c*.8}); n+=1
	if n>0: hitstop=.06; main.shake(.18+.1*c); Sfx.at("coup",global_position+f); Game.mp=minf(Game.max_mp(),Game.mp+4.); vib(25)
func vib(ms:int): if Game.opt.vib: Input.vibrate_handheld(ms)
func cast(i:int):
	var id:String=Game.slots[i]
	if id=="" or not alive or frozen or dodge_t>0. or gcd>0.: return
	if cds.get(id,0.)>0.: main.ui.low("cd%d"%i); return
	var s=DB.SPELLS[id]; var free:=randf()<Game.sk("echo")*.08
	if Game.mp<s.mana and not free: main.ui.low("mp"); Sfx.play("refus"); return
	if id=="rembobiner" and hist.size()<8: return
	if not free: Game.mp-=s.mana; cds[id]=Game.spell_cd(id)
	else: Game.toast.emit("Écho : sort gratuit !",DB.EL.temps)
	gcd=.42; combat_t=5.; act="cast"; act_t=.34; var big:bool=id in ["nova","meteore","ralentir","stase"]; play("up","cast2" if big else "cast1",2.1 if big else 2.4); _face_target()
	get_tree().create_timer(.2).timeout.connect(func(): _release(id))
func _release(id:String):
	if not alive: return
	var t:=lock if lock else aim; var o:=tip.global_position if tip else global_position+Vector3(0,1.4,0); var d:=aim_dir()
	if t: d=(t.global_position+Vector3(0,t.mid(),0)-o).normalized()
	else:
		var far:=cam.global_position+aim_dir()*30.; var h:=main.spells._phys_ray(cam.global_position+aim_dir()*4.,far); d=((h.position if h else far)-o).normalized()
	main.spells.cast(id,o,d,t); vib(18)
func dodge():
	if not alive or frozen or dodge_t>0.: return
	var c:=22.*(1.-Game.sk("reflexe")*.12)
	if Game.st<c: main.ui.low("st"); return
	Game.st-=c; Game.mp=minf(Game.max_mp(),Game.mp+Game.sk("reflexe")*4.); var m:=_dir(); ddir=m if m.length()>.1 else -Vector3(sin(face),0,cos(face)); face=atan2(ddir.x,ddir.z); dodge_t=.52; inv_t=.42; act=""; act_t=0; play("full","roll",ap.get_animation("roll").length/.62); Sfx.at("roulade",global_position)
func jump():
	if not alive or frozen or dodge_t>0. or air_t>.14: return
	vy=6.1; air_t=.2; Sfx.at("saut",global_position)
func potion():
	if not alive or pot_cd>0.: return
	var id:="potion_vie" if Game.count("potion_vie")>0 else "potion_vie2"
	if Game.max_hp()-Game.hp>150. and Game.count("potion_vie2")>0: id="potion_vie2"
	if Game.use(id): pot_cd=1.2
	else: main.ui.low("pot")
func rewind():
	if hist.is_empty(): return
	var h:Array=hist[0]; ghosts=hist.duplicate(); frozen=true; inv_t=1.; var a:=global_position; main.spells.orb(a+Vector3.UP,Fx.rune(),DB.EL.temps,.5,3.,.6)
	var tw:=create_tween(); var L:=hist.duplicate(); L.reverse(); tw.tween_method(func(k:float): global_position=L[mini(int(k*(L.size()-1)),L.size()-1)][0],0.,1.,.55); tw.tween_callback(func(): global_position=h[0]; Game.hp=maxf(Game.hp,h[1]); vy=0; frozen=false; hist=[]; main.spells.disc(global_position,Fx.ring(),DB.EL.temps,.3,4.,.6))
func revive(p:Vector3): alive=true; Game.hp=Game.max_hp()*.7; Game.mp=Game.max_mp()*.7; Game.st=Game.max_st(); teleport(p); stop_anim("full"); inv_t=2.; act_t=0; tree.active=true; frozen=false; cds={}
func teleport(p:Vector3,y:=INF):
	global_position=p; velocity=Vector3.ZERO; vy=0; hist=[]; safe=[p]; reset_physics_interpolation()
	if y!=INF: yaw=y; face=y+PI
	_camera(1.)
func hurt(d:float,el:String,dir:Vector3,who=null):
	if not targetable(): return
	var a:=Game.armor(); var v:=d*(60./(60.+a)); Game.hp-=v; combat_t=6.; main.ui.dmg(global_position+Vector3(0,1.9,0),v,Color(1.,.3,.25),false); main.ui.pain=1.; main.shake(.35); vib(45); Sfx.at("aie_"+Game.hero,global_position); main.spells.burst(global_position+Vector3(0,1.2,0),Color(.8,.1,.08) if el!="ombre" else DB.EL.ombre,10,3.5,.16,.45)
	if Game.hp<=0.:
		if Game.sk("phenix")>0 and phoenix<=0.:
			phoenix=120.; Game.hp=Game.max_hp()*.5; inv_t=2.; main.spells.cast("nova",global_position+Vector3.UP,fwd(),null); main.spells.burst(global_position+Vector3.UP,DB.EL.feu,80,9.,.7,1.1,Fx.flame()); Game.banner.emit("Cendres du phénix","Pas encore."); return
		Game.hp=0.; alive=false; Game.deaths+=1; play("full","death",1.); main.died(); return
	if v>Game.max_hp()*.09 and act_t<=0. : play("up","hit" if randf()<.5 else "hit2",1.5)
	inv_t=maxf(inv_t,.35); global_position+=Vector3(dir.x,0,dir.z)*.12
func _dir()->Vector3:
	var b:=Basis(Vector3.UP,yaw); return b*Vector3(want.x,0,want.y)
func _physics_process(dt:float):
	if main==null or main.state!="jeu":
		if main and main.state in ["dlg","cine"] and alive: spd=lerpf(spd,0.,dt*8.); _loco(); _camera(dt)
		return
	if hitstop>0.: hitstop-=dt; tree.set("parameters/fullS/scale",.05); if hitstop<=0.: tree.set("parameters/fullS/scale",1.4)
	for k in cds: cds[k]=maxf(0.,cds[k]-dt)
	gcd-=dt; act_t-=dt; combo_t-=dt; inv_t-=dt; pot_cd-=dt; shift_cd-=dt; phoenix-=dt; combat_t-=dt; Game.buff=maxf(0.,Game.buff-dt)
	if act_t<=0.: act=""
	if alive:
		var fight:=combat_t>0.; Game.mp=minf(Game.max_mp(),Game.mp+dt*(2.2+Game.stat("esp")*.28)*(1. if fight else 2.4)); Game.st=minf(Game.max_st(),Game.st+dt*(17. if act=="" and dodge_t<=0. else 5.))
		if not fight: Game.hp=minf(Game.max_hp(),Game.hp+dt*Game.max_hp()*.012)
	var m:=_dir() if alive and not frozen else Vector3.ZERO; var g:=is_on_floor(); var top:=5.5; if act=="cast": top=2.6
	if act=="melee": top=1.4
	var v:=m*top; if m.length()<.35: v=m*4.
	if dodge_t>0.: dodge_t-=dt; v=ddir*lerpf(3.5,9.6,clampf(dodge_t/.52,0,1))
	elif m.length()>.08 and act=="": var want_f:=atan2(m.x,m.z); face=lerp_angle(face,want_f,1.-exp(-dt*12.))
	if act=="melee": v+=Vector3(sin(face),0,cos(face))*1.8
	if g and air_t>.5: Sfx.at("pas_herbe",global_position)
	if g and vy<=0.: vy=-1.
	else: vy-=16.5*dt
	air_t=0. if g else air_t+dt
	var hv:=Vector3(velocity.x,0,velocity.z).lerp(v,1.-exp(-dt*(14. if g else 4.))); velocity=Vector3(hv.x,vy,hv.z)
	if frozen: velocity=Vector3.ZERO
	else: move_and_slide()
	if vy>0. and is_on_ceiling(): vy=0.
	spd=Vector2(get_real_velocity().x,get_real_velocity().z).length(); model.rotation.y=lerp_angle(model.rotation.y,face,1.-exp(-dt*16.)); _loco()
	if g and spd>.6 and dodge_t<=0.: stepd+=spd*dt; if stepd>(1.55 if spd>3. else .78): stepd=0.; main.footstep(global_position)
	hist_t-=dt; if hist_t<=0. and not frozen: hist_t=.1; hist.append([global_position,Game.hp]); if hist.size()>40: hist.pop_front()
	safe_t-=dt
	if g and safe_t<=0. and not main.world.shifting and global_position.y>(World.WATER-.4 if global_position.y>-50. else -301.) and get_floor_normal().y>.75: safe_t=.4; safe.append(global_position); if safe.size()>6: safe.pop_front()
	var wt:=global_position.y<World.WATER-1.25 and global_position.y>-50.
	if alive and not frozen and (wt or global_position.y<-306.): _fallen(wt)
	if stuck_t>0.: stuck_t-=dt; if stuck_t<=0.: unstick()
	if fill==null: fill=OmniLight3D.new(); fill.omni_range=6.5; fill.light_color=Color(.80,.86,1.); fill.shadow_enabled=false; fill.light_specular=.25; fill.position=Vector3(.9,.7,-.9); fill.light_energy=0.; cam.add_child(fill)
	fill.light_energy=lerpf(fill.light_energy,.75 if main.world.is_night() or main.world.interior!="" else 0.,dt*3.); fill.visible=fill.light_energy>.03
	if wlight: var nn:=1. if main.world.is_night() or main.world.interior!="" else 0.; wlight.light_energy=lerpf(wlight.light_energy,nn*1.5+(1.5 if act=="cast" else 0.),dt*4.)
	aim=main.find_target(self); if lock and (not is_instance_valid(lock) or not lock.alive or lock.global_position.distance_to(global_position)>34.): lock=null
	_camera(dt)
func _fallen(water:bool):
	var p:Vector3=safe[0] if safe.size()>0 else global_position; frozen=true; Sfx.play("eau" if water else "rembobine"); main.ui.fade(1.,.25); get_tree().create_timer(.4).timeout.connect(func(): teleport(p); frozen=false; Game.hp=maxf(1.,Game.hp-Game.max_hp()*.12); main.ui.fade(0.,.5); Game.toast.emit("Le courant t'emporte. La Montre te ramène." if water else "Le vide t'avale. La Montre te ramène.",Color(.75,.9,1.)))
func _free(p:Vector3)->bool:
	var q:=PhysicsShapeQueryParameters3D.new(); var c:=CapsuleShape3D.new(); c.radius=.33; c.height=1.55; q.shape=c; q.transform=Transform3D(Basis(),p+Vector3(0,1.02,0)); q.collision_mask=1; return get_world_3d().direct_space_state.intersect_shape(q,1).is_empty()
func unstick():
	if _free(global_position): return
	for r in [.6,1.2,2.,3.,4.,5.5,7.,9.]:
		for k in 12:
			var p:=global_position+Vector3(sin(k*TAU/12.)*r,0,cos(k*TAU/12.)*r); if p.y>-50.: p.y=maxf(main.world.height(p.x,p.z),p.y if absf(main.world.height(p.x,p.z)-p.y)>4. else -99.)+.05
			if _free(p): teleport(p); return
func _loco():
	var s:=clampf(spd,0.,4.03); tree.set("parameters/loco/blend_position",s if air_t<.18 else 3.4); tree.set("parameters/ts/scale",(maxf(1.,spd/4.03) if spd>1.42 else 1.) if air_t<.18 else .25)
func _camera(dt:float):
	var k:=1.-exp(-dt*9.)
	if lock and is_instance_valid(lock): var v:=lock.global_position-global_position; yaw=lerp_angle(yaw,atan2(-v.x,-v.z),k*.55); pitch=lerpf(pitch,-.16,k*.2)
	var pv:=global_position+Vector3(0,1.52,0); var b:=Basis.from_euler(Vector3(pitch,yaw,0)); var dd:=4.6 if lock and lock.def.get("boss",false) else 3.7; dist=lerpf(dist,dd,k*.4); var off:=b*Vector3(.46,.16,0); var L:=dist
	if main.state=="dlg" and main.talk: var np:Vector3=main.talk.global_position; var mid_:=(np+global_position)*.5+Vector3(0,1.45,0); var side:=(np-global_position).cross(Vector3.UP).normalized(); var cp:=np+Vector3(0,1.55,0)+(global_position-np).normalized()*1.5+side*.75; cam.global_position=cam.global_position.lerp(cp,k*.6); cam.global_basis=cam.global_basis.slerp(Basis.looking_at(np+Vector3(0,1.42,0)-side*.22-cam.global_position),k*.8).orthonormalized(); mid_=mid_; return
	var ss:=get_world_3d().direct_space_state; var o:=pv+off; var h:=ss.intersect_ray(PhysicsRayQueryParameters3D.create(pv,o,1)); if h: o=pv.lerp(h.position,.7)
	h=ss.intersect_ray(PhysicsRayQueryParameters3D.create(o,o+b.z*(L+.25),1)); if h: L=maxf(.5,o.distance_to(h.position)-.28)
	var p:=o+b.z*L
	if p.y>-50.: p.y=maxf(p.y,main.world.height(p.x,p.z)+.3)
	shk=maxf(0.,shk-dt*1.8); var q:=shk*shk*.22
	if dt<1.: p=cam.global_position.lerp(p,1.-exp(-dt*26.))
	cam.global_position=p; cam.global_basis=b*Basis.from_euler(Vector3(randf_range(-q,q),randf_range(-q,q),0)); cam.fov=lerpf(cam.fov,62.+(7. if dodge_t>0. else 0.)+fov_k,k)
