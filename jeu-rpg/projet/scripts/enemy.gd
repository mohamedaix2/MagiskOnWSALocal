class_name Enemy extends CharacterBody3D
# Ennemis : perception, poursuite, attaques télégraphiées, altérations, et le duel final
var main:Main; var type:=""; var def:Dictionary; var key:=""
var hp:=1.; var hpm:=1.; var alive:=true; var rad:=.4; var age:=0; var lvl:=1
var model:Node3D; var skel:Skeleton3D; var ap:AnimationPlayer; var hum:=true
var home:=Vector3.ZERO; var st:="idle"; var t:=0.; var cd:=1.; var face:=0.; var vy:=0.; var goal:=Vector3.ZERO
var chill:=0.; var burn:=0.; var burn_t:=0.; var stun:=0.; var freeze:=0.; var stas:=0.; var stored:=0.; var hit_cd:=0.; var knock:=Vector3.ZERO
var aggro:=false; var cur:=""; var atk_i:=0; var struck:=false; var flash_t:=0.; var show_t:=0.; var mats:=[]
var bubble:MeshInstance3D; var dt_acc:=0.; var rate:=1.; var side:=1.; var phase:=1; var bt:=0.; var pat:=0; var inv:=false; var hands:=[]; var talked:=false; var gone:=false
const A_H:={"idle":"idle","walk":"walk","run":"jog","hit":"hit","death":"death"}
const A_W:={"idle":"idle","walk":"walk","run":"run","hit":"hit","death":"death"}
const A_F:={"idle":"Idle","walk":"Walk","run":"Walk","hit":"Melee_Hold","death":"Dying"}
var an:Dictionary
func setup(ty:String,p:Vector3,a:int,k:String):
	type=ty; def=DB.EN[ty]; key=k; age=a; home=p; position=p; rad=def.r; lvl=Game.level; var sc:float=def.get("sc",1.); collision_layer=4; collision_mask=1; floor_max_angle=1.; floor_snap_length=.5
	hpm=def.hp*(1.+(lvl-1)*(.13 if not def.get("boss",false) else .085)); hp=hpm
	var cs:=CollisionShape3D.new(); var c:=CapsuleShape3D.new(); c.radius=minf(rad,.8); c.height=maxf(def.h*.95,c.radius*2.); cs.shape=c; cs.position.y=c.height*.5+.02; add_child(cs)
	var h:=Player.humanoid(def.m); model=h[0]; skel=h[1]; ap=h[2]; hum=def.m.begins_with("chars"); an=A_H if hum else A_W if ty=="loup" else A_F; model.scale=Vector3.ONE*sc; add_child(model); face=randf()*TAU; model.rotation.y=face
	if def.has("w"): var w:=Player.attach(skel,"props/"+def.w,"hand_r",Transform3D(WOFF.get(def.w,Basis()),WPOS.get(def.w,Vector3.ZERO))); w.scale=Vector3.ONE*(1. if def.w=="estoc" else 1.5)
	for mi in model.find_children("*","MeshInstance3D",true,false):
		mi.visibility_range_end=95.
		if def.get("ghost",false): mi.material_override=Mats.shader("spectre"); mi.cast_shadow=0
	for n in ap.get_animation_list():
		if n in ["idle","walk","run","jog","Idle","Walk","zwalk","zwalk2","cidle","crun","breathe","walk2","run2"]: ap.get_animation(n).loop_mode=Animation.LOOP_LINEAR
	if ty in ["goule","goule_f"]: an=an.duplicate(); an.walk="zwalk"; an.idle="breathe"; an.run="jog" if ty=="goule_f" else "zwalk2"
	if ty=="brute" or ty=="golem": an=an.duplicate(); an.run="walk2"; an.idle="breathe"
	if ty=="boss": an=an.duplicate(); an.idle="cidle"; an.run="walk2"
	_play("idle",0.); ap.seek(randf()*2.,true); side=1. if randf()<.5 else -1.; goal=home
static var WOFF:={"estoc":Basis.from_euler(Vector3(0,0,-PI/2)),"hammer":Basis.from_euler(Vector3(0,0,-PI/2))}; static var WPOS:={"estoc":Vector3(0,.09,.03),"hammer":Vector3(0,.09,.03)}
func mid()->float: return def.h*.55
func boss()->bool: return def.get("boss",false)
func _play(k:String,b:=.2,sp:=1.):
	var n:String=an.get(k,k)
	if not ap.has_animation(n): return
	if cur!=n or k in ["hit"]: ap.play(n,b,1.); cur=n
	rate=sp
func hurt(d:float,el:String,dir:Vector3,o:={}):
	if not alive: return
	aggro=true; show_t=5.
	if stas>0.: stored+=d; main.ui.dmg(global_position+Vector3(0,def.h+.2,0),d,DB.EL.temps,false); return
	if inv: main.ui.txt(global_position+Vector3(0,def.h+.3,0),"Hors de cette époque",DB.EL.temps); Sfx.at("refus",global_position); return
	var r:float=def.res.get(el,1.); var cr:=randf()<Game.crit(); var v:=d*r*randf_range(.92,1.08)*(1.75 if cr else 1.)*(1.35 if freeze>0. else 1.); hp-=v; flash_t=.12
	var c:Color=DB.EL[el]; main.ui.dmg(global_position+Vector3(randf_range(-.3,.3),def.h+.2,0),v,c.lerp(Color.WHITE,.35),cr,r); Sfx.at("touche",global_position)
	if type!="spectre" and type!="squelette" and type!="golem": main.spells.burst(global_position+Vector3(0,mid(),0),Color(.35,.02,.03) if type!="loup" else Color(.2,.1,.35),8,3.5,.15,.45)
	else: main.spells.burst(global_position+Vector3(0,mid(),0),Color(.7,.66,.55) if type!="spectre" else DB.EL.arcane,8,3.5,.12,.45)
	var bk:=.35 if boss() else 1.
	if o.get("burn",0)>0 and r>.6: burn=maxf(burn,o.burn); burn_t=4.
	if o.get("chill",0)>0:
		if o.get("freeze",0)>0 and chill>0.: freeze=maxf(freeze,o.freeze*bk)
		chill=maxf(chill,o.chill*(1. if not boss() else .6))
	if o.get("stun",0)>0: stun=maxf(stun,o.stun*bk)
	knock+=dir*Vector3(1,0,1)*o.get("knock",.5)*2.4*(.15 if boss() else 1.)
	if hp<=0.: die(); return
	if hit_cd<=0. and not boss() and st!="atk": _play("hit",.08,1.5); st="hit"; t=.42; hit_cd=1.4
	Sfx.at("cri_"+main.voice(type),global_position,.35)
	for e in main.enemies: if e!=self and e.alive and e.global_position.distance_to(global_position)<9.: e.aggro=true
func stasis(d:float):
	if inv: return
	stas=d; stored=0.; aggro=true
func die():
	alive=false; st="dead"; t=0.; collision_layer=0; _play("death",.12,1.15); Game.event("kill",type); Game.gain_xp(int(def.xp*(1.+(lvl-1)*.06))); Sfx.at("mort_"+main.voice(type),global_position); main.dead(self)
	for h in hands: h.queue_free()
	hands=[]
	if boss(): main.shake(.6); Game.banner.emit(def.n,"Vaincu"); main.ui.boss=null
	if type=="spectre": main.spells.burst(global_position+Vector3.UP,DB.EL.arcane,40,4.,.5,1.2)
func _set_ghost(k:float): for mi in model.find_children("*","MeshInstance3D",true,false): if mi.material_override: mi.material_override.set_shader_parameter("k",k)
func step(rdt:float):
	var ts:float=main.world.tscale; var dt:=rdt*ts; show_t-=rdt; hit_cd-=rdt
	if stas>0.:
		stas-=rdt; ap.speed_scale=0.
		if stas<=0. and stored>0.: var s:=stored*1.25; stored=0.; hurt(s,"temps",Vector3.UP); main.spells.disc(global_position,Fx.ring(),DB.EL.temps,.5,4.,.5)
		return
	if not alive:
		t+=dt; ap.speed_scale=ts*1.1
		if type=="spectre": _set_ghost(maxf(0.,1.-t))
		elif t>5.: position.y-=dt*.45
		if t>8.: gone=true
		return
	if burn_t>0.:
		var q:=burn_t; burn_t-=dt
		if int(q*2.)!=int(burn_t*2.): hp-=burn*.5; main.ui.dmg(global_position+Vector3(0,def.h,0),burn*.5,DB.EL.feu,false); main.spells.burst(global_position+Vector3(0,mid(),0),DB.EL.feu,5,1.4,.35,.6,Fx.flame(),2.)
		if hp<=0.: die(); return
	chill-=dt; freeze-=dt; stun-=dt; var sm:=0. if freeze>0. or stun>0. else .5 if chill>0. else 1.; ap.speed_scale=ts*sm*rate; dt*=sm
	var pl:=main.player; var to:=pl.global_position-global_position; var d:=Vector2(to.x,to.z).length(); var see:=pl.alive and absf(to.y)<9.
	if type=="boss" and main.boss_on: _boss(dt,to,d); _move(rdt*ts,Vector3.ZERO,0.) if st!="run" else null; return
	t-=dt; cd-=dt; var v:=Vector3.ZERO; var sp:=0.
	if not aggro and see and d<(15. if not boss() else 17.) and (d<6. or main.los(self)): aggro=true; Sfx.at("cri_"+main.voice(type),global_position); if boss(): main.ui.boss=self; Sfx.music("boss")
	if aggro and (not see or global_position.distance_to(home)>(42. if not boss() else 38.)): aggro=false; st="walk"; goal=home; if boss() : main.ui.boss=null; hp=hpm; Sfx.music("")
	match st:
		"idle":
			_play("idle"); if aggro: st="run"
			elif t<=0.: st="walk"; t=randf_range(2.,5.); goal=home+Vector3(randf_range(-6,6),0,randf_range(-6,6))
		"walk":
			var g:=goal-global_position; g.y=0; if aggro: st="run"
			elif g.length()<.7 or t<=-6.: st="idle"; t=randf_range(2.,6.)
			else: v=g.normalized(); sp=1.1 if hum else 1.5; _play("walk",.25,sp/_nat("walk"))
		"run":
			if not aggro: st="walk"; goal=home
			else:
				var rg:float=def.rng+rad*.3; var tv:=Vector3(to.x,0,to.z).normalized(); var ranged:bool=def.get("proj",false)
				if cd<=0. and d<rg and (not ranged or main.los(self)): _attack()
				elif ranged and d<7.: v=-tv; sp=def.sp*.75; _face(tv,dt); _play("walk",.2,sp/_nat("walk"))
				elif d<rg*.8:
					v=tv.cross(Vector3.UP)*side*.8; sp=def.sp*.35; _face(tv,dt); _play("walk",.2,maxf(.6,sp/_nat("walk")))
					if randf()<dt*.4: side=-side
				else: v=_steer(tv); sp=def.sp; _play("run",.2,sp/_nat("run"))
		"atk":
			var tv:=Vector3(to.x,0,to.z).normalized(); if not struck: _face(tv,dt*.8)
			if not struck and t<=def.get("tail",.55): struck=true; _hit(d,tv)
			elif not struck and type=="loup": v=tv; sp=def.sp*(1.3 if d>1.4 else .1)
			if t<=0.: st="run"; cd=def.cdn*randf_range(.8,1.3)
		"hit": if t<=0.: st="run"; cd=maxf(cd,.35)
	_move(rdt*ts,v,sp*sm)
func _nat(k:String)->float: var a:=ap.get_animation(an[k]); return a.get_meta("speed",{"run":5.2,"walk":1.5,"Walk":2.}.get(an[k],1.5)) if a else 1.
func _face(v:Vector3,dt:float): face=lerp_angle(face,atan2(v.x,v.z),1.-exp(-dt*7.))
func _steer(v:Vector3)->Vector3:
	var o:=global_position+Vector3(0,.7,0); var w:=get_world_3d().direct_space_state
	if w.intersect_ray(PhysicsRayQueryParameters3D.create(o,o+v*1.9,1)).is_empty(): return v
	for a in [.6,1.1,1.6]:
		for s in [side,-side]:
			var q:Vector3=v.rotated(Vector3.UP,a*s); if w.intersect_ray(PhysicsRayQueryParameters3D.create(o,o+q*1.9,1)).is_empty(): side=s; return q
	return v
func _attack(n:=""):
	st="atk"; struck=false; var L:Array=def.atk; var a:String=n if n!="" else L[atk_i%L.size()]; atk_i+=1; var len_:=ap.get_animation(a).length; var tot:float=def.wind+.6; ap.stop(true); cur=""; _play(a,.12,len_/tot*(.8 if hum else 1.)); t=tot; def=def.duplicate() if not def.has("tail") else def; def["tail"]=.6; Sfx.at("elan",global_position)
	if def.get("slam",false) and n=="": main.spells.disc(global_position+Vector3(sin(face),0,cos(face))*def.rng*.55,Fx.ring(),Color(1.,.25,.15),def.rng*.4,def.rng*.75,def.wind)
func _hit(d:float,tv:Vector3):
	var dm:float=def.dmg*(1.+(lvl-1)*.075); var f:=Vector3(sin(face),0,cos(face)); var pl:=main.player
	if def.get("proj",false):
		var o:=global_position+Vector3(0,1.5,0)+f*.6; main.spells.shoot(o,(pl.global_position+Vector3(0,1.1,0)-o),"ombre",dm,13.,self,pl,{"home":1.1,"life":3.}); Sfx.at("ombre",o); return
	if d<def.rng+rad*.3+.45 and f.dot(tv)>.25: pl.hurt(dm,"physique",tv,self)
	if def.get("slam",false): main.shake(.3 if d<14. else 0.); main.spells.smoke(global_position+f*def.rng*.6+Vector3(0,.2,0),Color(.35,.32,.28,.5),7,1.6); Sfx.at("choc",global_position)
func _move(dt:float,v:Vector3,sp:float):
	if dt<=0.: return
	if is_on_floor(): vy=-1.
	else: vy-=18.*dt
	if sp>0. and st in ["walk","run"] and v.length()>.1 and not (def.get("proj",false) and v.dot(main.player.global_position-global_position)<0.) and absf(angle_difference(face,atan2(v.x,v.z)))<2.4: _face(v,dt)
	knock=knock.lerp(Vector3.ZERO,1.-exp(-dt*7.)); var sep:=Vector3.ZERO
	for e in main.enemies: if e!=self and e.alive: var q:Vector3=global_position-e.global_position; q.y=0; var l:=q.length(); if l<rad+e.rad+.25 and l>.01: sep+=q/l*1.6
	var pq:Vector3=global_position-main.player.global_position; pq.y=0; if pq.length()<rad+.4: sep+=pq.normalized()*2.
	velocity=v*sp+knock+sep; var nx:=global_position+velocity*.25
	if global_position.y>-50. and main.world.height(nx.x,nx.z)<World.WATER-.4 and type!="spectre": velocity.x=0; velocity.z=0
	velocity.y=vy; velocity/=maxf(.01,main.world.tscale) if false else 1.; var full:=velocity; velocity*=clampf(dt/get_physics_process_delta_time(),0.,1.); move_and_slide(); velocity=full
	model.rotation.y=face
	if global_position.y<-320.: die()
# ------------------------------------------------------- Morvahn
func _bolt(ang:float,sp:=12.,el:="ombre",dm:=.8):
	var v:=main.player.global_position-global_position; v.y=0; v=v.normalized().rotated(Vector3.UP,ang); var o:=global_position+Vector3(0,1.6,0)+v*.8; main.spells.shoot(o,v,el,def.dmg*dm*(1.+(lvl-1)*.06),sp,self,null,{"life":3.5})
func _boss(dt:float,to:Vector3,d:float):
	var tv:=Vector3(to.x,0,to.z).normalized(); var w:=main.world; bt-=dt; t-=dt; cd-=dt; inv=phase==3 and w.age!=age; var k:=hp/hpm
	if (phase==1 and k<.66) or (phase==2 and k<.33): phase+=1; st="cast"; t=2.2; stun=0; freeze=0; _play("cast2",.2,.8); main.boss_phase(phase); bt=16.; main.spells.disc(global_position,Fx.rune(),DB.EL.ombre,1.,12.,1.6,3.); if to.length()<9.: main.player.hurt(12.,"ombre",tv); return
	if phase==3 and bt<=0.: bt=17.; age=1-age; main.spells.orb(global_position+Vector3.UP*1.5,Fx.rune(),DB.EL.temps,1.,5.,.8); Game.toast.emit("Morvahn s'ancre dans "+("le Passé" if age==1 else "le Présent"),DB.EL.temps); Sfx.play("bascule")
	if phase==2 and bt<=0.: bt=30.; for i in 2: main.spawn("spectre",global_position+Vector3(randf_range(-6,6),.3,randf_range(-6,6)),w.age,"echo")
	for m in model.find_children("*","MeshInstance3D",true,false): m.transparency=lerpf(m.transparency,.72 if inv else 0.,dt*5.)
	for h in hands: h.rotate_y(dt*(.75 if phase==2 else 1.05)*side); _sweep(h)
	match st:
		"idle","run","walk","hit":
			st="run"; if d>2.6: _play("run",.2,1.5); _move(dt,_steer(tv),def.sp*(1.+.18*phase))
			else: _face(tv,dt); _play("idle"); _move(dt,Vector3.ZERO,0.)
			if cd<=0.:
				if d<3.4: _attack()
				else: pat=(pat+1)%(2+phase); st="cast"; t=[1.1,1.3,1.6,1.8,1.5][pat]; struck=false; _play(["cast1","cast2","cast2","cast2","cast1"][pat],.15,1.3); Sfx.at("elan",global_position)
		"atk":
			if not struck: _face(tv,dt)
			if not struck and t<=.6: struck=true; _hit(d,tv); if phase>1: for a in [-.35,0.,.35]: _bolt(a,15.,"ombre",.45)
			if t<=0.: st="run"; cd=(.9 if phase==1 else .6)*randf_range(.7,1.3); if randf()<.55 and d<4.: cd=.05
		"cast":
			_face(tv,dt)
			if not struck and t<=.6:
				struck=true
				match pat:
					0: for i in 5+phase*2: _bolt((i-(4+phase*2)*.5)*.2)
					1: main.hours(3+phase*2,def.dmg*1.1)
					2: for i in 18: _bolt(i*TAU/18.,9.,"ombre",.6)
					3: _clock_hands(2 if phase==2 else 3)
					4: var p:=main.player.global_position-Vector3(sin(main.player.yaw),0,cos(main.player.yaw))*-2.2; main.spells.orb(global_position+Vector3.UP,Fx.soft(),DB.EL.ombre,1.,4.,.4); global_position=p.move_toward(main.boss_center,2.) if p.distance_to(main.boss_center)>18. else p; main.spells.orb(global_position+Vector3.UP,Fx.soft(),DB.EL.ombre,4.,1.,.4); _attack()
			if st=="cast" and t<=0.: st="run"; cd=1.3-phase*.2
func _clock_hands(n:int):
	for h in hands: h.queue_free()
	hands=[]; side=1. if randf()<.5 else -1.
	for i in n:
		var h:=Node3D.new(); main.world.add_child(h); h.global_position=main.boss_center+Vector3(0,.45,0); h.rotation.y=TAU*i/n+.6; var mi:=MeshInstance3D.new(); var b:=BoxMesh.new(); b.size=Vector3(.16,.5,19.); mi.mesh=b; var m:=StandardMaterial3D.new(); m.shading_mode=0; m.blend_mode=1; m.transparency=1; m.albedo_color=Color(1.6,.9,.3,.9); mi.material_override=m; mi.position.z=11.; h.add_child(mi); var l:=OmniLight3D.new(); l.light_color=Color(1,.7,.3); l.omni_range=7; l.light_energy=2; l.position.z=10.; h.add_child(l); h.set_meta("cd",0.)
	var L:=hands; for h in main.world.get_children(): if h.has_meta("cd") and not L.has(h): L.append(h)
	var ref:=hands.duplicate(); get_tree().create_timer(9.).timeout.connect(func(): for h in ref: if is_instance_valid(h): h.queue_free(); hands.erase(h))
	Sfx.play("bascule")
func _sweep(h:Node3D):
	var c:float=h.get_meta("cd")-get_physics_process_delta_time(); h.set_meta("cd",c); if c>0.: return
	var p:=h.to_local(main.player.global_position); if absf(p.x)<.45 and p.z>1.5 and p.z<20.5 and main.player.global_position.y<h.global_position.y+.25: h.set_meta("cd",1.); main.player.hurt(def.dmg*.8,"temps",h.global_basis.x*side)
