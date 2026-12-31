class_name Spells extends Node3D
# Sorts, projectiles, impacts et effets visuels
var main:Main
var proj:=[]        # projectiles vivants
var timed:=[]       # [temps restant, fonction]
func _m(tex:Texture2D,col:Color,add:=true)->StandardMaterial3D:
	var m:=StandardMaterial3D.new(); m.shading_mode=0; m.transparency=1; m.albedo_texture=tex; m.albedo_color=col; m.cull_mode=2; m.vertex_color_use_as_albedo=true; m.disable_receive_shadows=true; m.disable_fog=true
	if add: m.blend_mode=1
	return m
func burst(p:Vector3,col:Color,n:=24,speed:=5.,sz:=.35,life:=.6,tex:Texture2D=null,grav:=-3.,spread:=180.,dir:=Vector3.UP)->void:
	var g:=GPUParticles3D.new(); g.amount=n; g.lifetime=life; g.one_shot=true; g.explosiveness=.95; var q:=QuadMesh.new(); q.size=Vector2(sz,sz); var m:=_m(tex if tex else Fx.soft(),Color(col.r*1.6,col.g*1.6,col.b*1.6,1)); m.billboard_mode=3; m.billboard_keep_scale=true; q.material=m; g.draw_pass_1=q
	var pm:=ParticleProcessMaterial.new(); pm.direction=dir; pm.spread=spread; pm.initial_velocity_min=speed*.35; pm.initial_velocity_max=speed; pm.gravity=Vector3(0,grav,0); pm.damping_min=1.; pm.damping_max=3.; pm.scale_min=.4; pm.scale_max=1.; pm.scale_curve=Fx.curve([1.,.8,.0]); pm.color_ramp=Fx.fade(Color.WHITE); pm.angle_max=360; pm.angle_min=0; g.process_material=pm
	g.position=p; add_child(g); g.emitting=true; get_tree().create_timer(life+.3).timeout.connect(g.queue_free)
func smoke(p:Vector3,col:Color,n:=8,sz:=1.4,life:=1.1): 
	var g:=GPUParticles3D.new(); g.amount=n; g.lifetime=life; g.one_shot=true; g.explosiveness=.9; var q:=QuadMesh.new(); q.size=Vector2(sz,sz); var m:=_m(Fx.smoke(),col,false); m.billboard_mode=3; m.billboard_keep_scale=true; q.material=m; g.draw_pass_1=q; var pm:=ParticleProcessMaterial.new(); pm.direction=Vector3.UP; pm.spread=80; pm.initial_velocity_min=.6; pm.initial_velocity_max=2.; pm.gravity=Vector3(0,.5,0); pm.damping_min=1; pm.damping_max=2; pm.scale_curve=Fx.curve([.4,.9,1.3]); pm.color_ramp=Fx.fade(Color(1,1,1,.55)); pm.angle_max=360; g.process_material=pm; g.position=p; add_child(g); g.emitting=true; get_tree().create_timer(life+.3).timeout.connect(g.queue_free)
func flash(p:Vector3,col:Color,e:=5.,r:=9.,life:=.35):
	var l:=OmniLight3D.new(); l.light_color=col; l.light_energy=e; l.omni_range=r; l.position=p; add_child(l); var t:=l.create_tween(); t.tween_property(l,"light_energy",0.,life); t.tween_callback(l.queue_free)
func disc(p:Vector3,tex:Texture2D,col:Color,r0:float,r1:float,life:float,spin:=0.,hold:=0.)->MeshInstance3D:
	var mi:=MeshInstance3D.new(); var pl:=PlaneMesh.new(); pl.size=Vector2(2,2); mi.mesh=pl; var m:=_m(tex,Color(col.r*1.25,col.g*1.1,col.b*1.,1)); m.no_depth_test=false; mi.material_override=m; mi.cast_shadow=0; mi.position=p+Vector3(0,.12,0); mi.scale=Vector3.ONE*r0; add_child(mi)
	var nn:=main.world.normal(p.x,p.z) if p.y>-50. else Vector3.UP; if nn.y<.999: mi.basis=Basis(Quaternion(Vector3.UP,nn)).scaled(Vector3.ONE*r0)
	var t:=mi.create_tween().set_parallel(); t.tween_property(mi,"scale",Vector3.ONE*r1,life).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); t.tween_property(m,"albedo_color:a",0.,life*.6).set_delay(life*.4+hold)
	if spin!=0.: t.tween_method(func(a:float): if is_instance_valid(mi): mi.rotate_object_local(Vector3.UP,spin*.016),0.,1.,life+hold)
	t.chain().tween_callback(mi.queue_free); return mi
func orb(p:Vector3,tex:Texture2D,col:Color,s0:float,s1:float,life:float):
	var s:=Sprite3D.new(); s.texture=tex; s.billboard=1; s.shaded=false; s.modulate=Color(col.r*2.,col.g*2.,col.b*2.,1); s.pixel_size=.0156; s.material_override=null; s.transparent=true; s.position=p; s.scale=Vector3.ONE*s0; add_child(s); var t:=s.create_tween().set_parallel(); t.tween_property(s,"scale",Vector3.ONE*s1,life).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); t.tween_property(s,"modulate:a",0.,life); t.chain().tween_callback(s.queue_free)
func bolt(a:Vector3,b:Vector3,col:Color,w:=.09,life:=.28,jag:=.55):
	var im:=ImmediateMesh.new(); var mi:=MeshInstance3D.new(); mi.mesh=im; mi.material_override=_m(Fx.soft(),Color(col.r*3.,col.g*3.,col.b*3.,1)); mi.cast_shadow=0; add_child(mi); var cam:=get_viewport().get_camera_3d(); var L:=a.distance_to(b); var n:=maxi(4,int(L/.7)); var P:=[]
	for i in n+1: var t:=float(i)/n; P.append(a.lerp(b,t)+(Vector3(randf()-.5,randf()-.5,randf()-.5)*jag*2.*sin(t*PI)))
	var strip:=func(Q:Array,ww:float):
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in Q.size(): var d:Vector3=(Q[mini(i+1,Q.size()-1)]-Q[maxi(i-1,0)]).normalized(); var s:=d.cross((cam.global_position-Q[i]).normalized()).normalized()*ww; im.surface_set_uv(Vector2(0,.5)); im.surface_add_vertex(Q[i]-s); im.surface_set_uv(Vector2(1,.5)); im.surface_add_vertex(Q[i]+s)
		im.surface_end()
	strip.call(P,w); strip.call(P,w*2.6)
	for k in 3:
		var i:=randi_range(1,n-1); var Q:=[P[i]]; var d2:=(b-a).normalized().rotated(Vector3.UP,randf_range(-1,1)).rotated(Vector3.RIGHT,randf_range(-.8,.8))
		for j in 4: Q.append(Q[-1]+d2*.4+Vector3(randf()-.5,randf()-.5,randf()-.5)*.5)
		strip.call(Q,w*.5)
	var t:=mi.create_tween(); t.tween_property(mi.material_override,"albedo_color:a",0.,life); t.tween_callback(mi.queue_free)
# ------------------------------------------------------- projectiles
func shoot(o:Vector3,dir:Vector3,el:String,dmg:float,speed:float,who:Node3D,tgt:Node3D=null,o2:={}):
	var col:Color=DB.EL[el]; var n:=Node3D.new(); n.position=o; add_child(n); var s:=Sprite3D.new(); s.texture=Fx.spark() if el!="ombre" else Fx.soft(); s.billboard=1; s.shaded=false; s.pixel_size=.0156; s.modulate=Color(col.r*2.6,col.g*2.6,col.b*2.6,1); s.scale=Vector3.ONE*o2.get("sz",.9); n.add_child(s); var s2:=s.duplicate(); s2.texture=Fx.soft(); s2.scale*=1.7; s2.modulate=Color(col,.6); n.add_child(s2)
	if o2.get("ice",false):
		var c:=main.world.inst("res://build/shard.glb"); Mats.apply(c); c.scale=Vector3(1.1,2.2,1.1); n.add_child(c); c.rotation.x=-PI/2; c.position.z=.8; n.look_at_from_position(o,o+dir,Vector3.UP if absf(dir.y)<.95 else Vector3.RIGHT)
	var l:=OmniLight3D.new(); l.light_color=col; l.light_energy=2.2; l.omni_range=6.; n.add_child(l)
	var g:=GPUParticles3D.new(); g.amount=26; g.lifetime=.45; g.local_coords=false; var q:=QuadMesh.new(); q.size=Vector2(.42,.42); var m:=_m(Fx.flame() if el=="feu" else Fx.soft(),Color(col.r*1.6,col.g*1.6,col.b*1.6,.9)); m.billboard_mode=3; m.billboard_keep_scale=true; q.material=m; g.draw_pass_1=q; var pm:=ParticleProcessMaterial.new(); pm.spread=180; pm.initial_velocity_max=.8; pm.gravity=Vector3(0,.6 if el=="feu" else -.5,0); pm.scale_curve=Fx.curve([1.,.5,0.]); pm.color_ramp=Fx.fade(Color.WHITE); pm.emission_shape=1; pm.emission_sphere_radius=.08; g.process_material=pm; n.add_child(g)
	proj.append({"n":n,"v":dir.normalized()*speed,"el":el,"dmg":dmg,"who":who,"tgt":tgt,"t":o2.get("life",2.2),"pierce":o2.get("pierce",false),"hits":[],"home":o2.get("home",5.),"g":g,"r":o2.get("r",.55),"o":o2})
func _phys_ray(a:Vector3,b:Vector3)->Dictionary: var q:=PhysicsRayQueryParameters3D.create(a,b,1); return get_world_3d().direct_space_state.intersect_ray(q)
func step(dt:float):
	for t in timed.duplicate():
		t[0]-=dt
		if t[0]<=0.: timed.erase(t); t[1].call()
	for p in proj.duplicate():
		var mine:bool=p.who==main.player; var k:=dt if mine else dt*main.world.tscale; var n:Node3D=p.n; p.t-=k; var a:=n.position
		if p.tgt and is_instance_valid(p.tgt) and p.tgt.alive: var want:Vector3=(p.tgt.global_position+Vector3(0,p.tgt.mid(),0)-a).normalized()*p.v.length(); p.v=p.v.lerp(want,clampf(p.home*k,0,1)).normalized()*p.v.length()
		var b:Vector3=a+p.v*k; var hit:=_phys_ray(a,b); var end:=false
		if hit: b=hit.position; end=true
		n.position=b
		if mine:
			for e in main.enemies:
				if e.alive and not p.hits.has(e) and _segd(a,b,e.global_position+Vector3(0,e.mid(),0),e.global_position)<p.r+e.rad:
					p.hits.append(e); e.hurt(p.dmg,p.el,p.v.normalized(),p.o); impact(b,p.el)
					if not p.pierce: end=true
		elif main.player.alive and main.player.targetable() and _segd(a,b,main.player.global_position+Vector3(0,1.1,0),main.player.global_position)<p.r+.35: main.player.hurt(p.dmg,p.el,p.v.normalized(),p.who); impact(b,p.el); end=true
		if p.t<=0. or end:
			if hit: impact(b,p.el)
			proj.erase(p); p.g.emitting=false
			for c in n.get_children(): if c!=p.g: c.visible=false
			get_tree().create_timer(.6).timeout.connect(n.queue_free)
func _segd(a:Vector3,b:Vector3,c:Vector3,foot:Vector3)->float: 
	var q:=Geometry3D.get_closest_point_to_segment(c,a,b); var v:=c-q; var h:=(c.y-foot.y); v.y=maxf(0.,absf(v.y)-h*.75); return v.length()
func impact(p:Vector3,el:String):
	var c:Color=DB.EL[el]; flash(p,c,4.,7.,.3); burst(p,c,18,5.,.30,.5,Fx.flame() if el=="feu" else Fx.spark()); orb(p,Fx.soft(),c,.4,2.2,.25); Sfx.at("impact_"+("feu" if el=="feu" else "glace" if el=="glace" else "magie"),p)
	if el=="feu": smoke(p,Color(.16,.14,.13,.5),5,.9,.8)
func clear(): 
	for p in proj: p.n.queue_free()
	proj=[]; timed=[]
# ------------------------------------------------------- sorts du joueur
func cast(id:String,o:Vector3,dir:Vector3,tgt:Node3D):
	var pl:=main.player; var w:=main.world; var d:=Game.spell_dmg(id); var c:Color=DB.EL[DB.SPELLS[id].el]; var foot:=pl.global_position; flash(o,c,3.,6.,.25); main.quests_dirty=true
	match id:
		"trait": shoot(o,dir,"feu",d,26.,pl,tgt,{"burn":Game.sk("combustion")*5.,"home":9.}); Sfx.at("feu",o)
		"nova":
			disc(foot,Fx.rune(),c,.5,6.5,.9,2.); disc(foot,Fx.ring(),c,.4,7.5,.55); burst(foot+Vector3(0,.3,0),c,60,11.,.42,.7,Fx.spark(),-4.,40.,Vector3(0,.35,0)); smoke(foot+Vector3(0,.5,0),Color(.75,.9,1.,.4),12,2.2,1.2); Sfx.at("glace",foot); main.shake(.25)
			for i in 14: _spike(foot,TAU*i/14.+randf()*.2,randf_range(2.,5.4))
			for e in main.enemies: if e.alive and e.global_position.distance_to(foot)<7.+e.rad: e.hurt(d,"glace",(e.global_position-foot).normalized(),{"chill":4.*(1.+Game.sk("gel")*.3)})
		"eclair":
			Sfx.at("foudre",o); var cur:Node3D=tgt; var from:=o; var done:=[]
			if cur==null: bolt(o,o+dir*14.,c); return
			for i in 3+Game.sk("conduc"):
				if cur==null: break
				var to:Vector3=cur.global_position+Vector3(0,cur.mid(),0); bolt(from,to,c); flash(to,c,5.,7.,.25); burst(to,c,12,6.,.22,.35,Fx.spark()); cur.hurt(d*pow(.85,i),"foudre",(to-from).normalized(),{"stun":.5}); done.append(cur); from=to; var best:Node3D=null; var bd:=9.
				for e in main.enemies: if e.alive and not done.has(e): var q:float=e.global_position.distance_to(from); if q<bd: bd=q; best=e
				cur=best
		"lance": shoot(o,dir,"glace",d,34.,pl,null,{"ice":true,"pierce":true,"r":.7,"sz":1.1,"life":1.3,"chill":3.*(1.+Game.sk("gel")*.3),"freeze":2.*(1.+Game.sk("gel")*.3)}); Sfx.at("glace",o)
		"meteore":
			var p:Vector3=tgt.global_position if tgt else foot+dir*Vector3(1,0,1)*11.
			if p.y>-50.: p.y=w.height(p.x,p.z) if absf(w.height(p.x,p.z)-p.y)<3. else p.y
			disc(p,Fx.rune(),c,4.2,4.4,1.25,1.5); Sfx.at("meteore",p); timed.append([.85,func(): _meteor(p,d)]); var m:=MeshInstance3D.new(); var s:=SphereMesh.new(); s.radius=.8; s.height=1.6; s.radial_segments=10; s.rings=6; m.mesh=s; var mm:=StandardMaterial3D.new(); mm.albedo_color=Color(.2,.08,.03); mm.emission_enabled=true; mm.emission=Color(1.,.35,.05); mm.emission_energy_multiplier=3.; m.material_override=mm; add_child(m); m.position=p+Vector3(-9,24,-6); var l:=OmniLight3D.new(); l.light_color=c; l.light_energy=6.; l.omni_range=16.; m.add_child(l); var fl:=w._particles(40,.6,Fx.flame(),2.2,Color(1.6,1.1,.7,1)); var pm:=ParticleProcessMaterial.new(); pm.spread=180; pm.initial_velocity_max=1.5; pm.gravity=Vector3.ZERO; pm.scale_curve=Fx.curve([1.,.6,0.]); pm.color_ramp=Fx.fade(Color.WHITE); fl.process_material=pm; fl.local_coords=false; m.add_child(fl); var t:=m.create_tween(); t.tween_property(m,"position",p,.85).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.tween_callback(m.queue_free)
		"ralentir": disc(foot,Fx.rune(),c,.5,9.,1.2,3.); disc(foot,Fx.ring(),c,.5,16.,.9); main.slowmo(5.+Game.sk("sablier")); Sfx.play("temps_lent")
		"rembobiner": pl.rewind(); Sfx.play("rembobine")
		"stase":
			var p:Vector3=tgt.global_position if tgt else foot+dir*Vector3(1,0,1)*7.; var dur:=4.+Game.sk("sablier"); Sfx.at("stase",p); disc(p,Fx.rune(),c,3.8,4.2,dur*.5,1.,dur*.5); var m:=MeshInstance3D.new(); var s:=SphereMesh.new(); s.radius=4.; s.height=8.; m.mesh=s; var mm:=ShaderMaterial.new(); mm.shader=load("res://shaders/bulle.gdshader"); mm.set_shader_parameter("col",Vector3(c.r,c.g,c.b)); m.material_override=mm; m.cast_shadow=0; m.position=p; m.scale=Vector3.ONE*.1; add_child(m); var t:=m.create_tween(); t.tween_property(m,"scale",Vector3.ONE,.25); t.tween_interval(dur-.5); t.tween_property(m,"scale",Vector3.ONE*.05,.25); t.tween_callback(m.queue_free)
			for e in main.enemies: if e.alive and e.global_position.distance_to(p)<4.3+e.rad: e.stasis(dur*(.5 if e.def.get("boss",false) else 1.))
func _spike(foot:Vector3,a:float,r:float):
	var p:=foot+Vector3(sin(a)*r,0,cos(a)*r); if p.y>-50.: p.y=main.world.height(p.x,p.z)
	var s:=main.world.inst("res://build/shard.glb"); Mats.apply(s); s.position=p-Vector3(0,1.,0); s.rotation=Vector3(cos(a)*.35,randf()*6,-sin(a)*.35); s.scale=Vector3.ONE*randf_range(.8,1.7); add_child(s); var t:=s.create_tween(); t.tween_interval(r*.03); t.tween_property(s,"position:y",p.y-.1,.12).set_ease(Tween.EASE_OUT); t.tween_interval(.7); t.tween_property(s,"position:y",p.y-1.4,.5); t.tween_callback(s.queue_free)
func _meteor(p:Vector3,d:float):
	flash(p+Vector3.UP,DB.EL.feu,11.,20.,.7); disc(p,Fx.ring(),DB.EL.feu,.5,8.,.6); burst(p+Vector3(0,.4,0),DB.EL.feu,70,14.,.8,.9,Fx.flame(),-9.,70.); smoke(p+Vector3(0,.6,0),Color(.14,.12,.11,.7),16,3.4,1.8); orb(p+Vector3.UP,Fx.soft(),DB.EL.feu,1.,9.,.4); Sfx.at("explosion",p); main.shake(.7)
	for e in main.enemies: if e.alive: var q:float=e.global_position.distance_to(p); if q<5.6+e.rad: e.hurt(d*(1. if q<3. else .7),"feu",(e.global_position-p).normalized()+Vector3.UP*.3,{"burn":8.+Game.sk("combustion")*4.})
