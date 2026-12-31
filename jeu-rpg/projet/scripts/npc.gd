class_name Npc extends Node3D
var main:Main; var id:=""; var age:=-1; var model:Node3D; var skel:Skeleton3D; var ap:AnimationPlayer; var base:="idle"; var face0:=0.; var face:=0.; var talking:=false; var path:=[]; var pi:=0; var wait:=0.; var t:=0.; var body:StaticBody3D; var head:=-1; var night_off:=false; var cur:=""
func setup(i:String,m:String,p:Vector3,y:float,a:int,an:="idle",pth:=[]):
	id=i; age=a; base=an; face0=y; face=y; path=pth; position=p; var h:=Player.humanoid("chars/"+m); model=h[0]; skel=h[1]; ap=h[2]; add_child(model); model.rotation.y=y; head=skel.find_bone("head")
	body=StaticBody3D.new(); var cs:=CollisionShape3D.new(); var c:=CapsuleShape3D.new(); c.radius=.32; c.height=1.7; cs.shape=c; cs.position.y=.85; body.add_child(cs); add_child(body)
	for mi in model.find_children("*","MeshInstance3D",true,false): mi.visibility_range_end=80.
	for n in ap.get_animation_list(): if n in ["idle","idle_f","breathe","walk","talk1","talk2","talk_f","talk_sad","work","hammer","listen","look","think","sit","drink"]: ap.get_animation(n).loop_mode=1
	if i=="fantome":
		for mi in model.find_children("*","MeshInstance3D",true,false): mi.material_override=Mats.shader("spectre",{"col":Vector3(.55,.75,1.)}); mi.cast_shadow=0
	play(base); ap.seek(randf()*3.,true)
func play(n:String):
	if cur!=n: cur=n; ap.play(n,.3)
func show_(on:bool): visible=on; for c in body.get_children(): c.set_deferred("disabled",not on); ap.active=on
func step(dt:float):
	if not visible: return
	t+=dt; ap.speed_scale=main.world.tscale; var want:=face0; var pl:=main.player; var d:=pl.global_position.distance_to(global_position)
	if talking: want=atan2(pl.global_position.x-global_position.x,pl.global_position.z-global_position.z)
	elif path.size()>0:
		wait-=dt
		if wait<=0. and d>1.6:
			var g:Vector3=path[pi]-global_position; g.y=0
			if g.length()<.5: pi=(pi+1)%path.size(); wait=randf_range(3.,9.); play(base)
			else: want=atan2(g.x,g.z); face0=want; position+=g.normalized()*dt*1.25*main.world.tscale; position.y=main.world.height(position.x,position.z); play("walk")
		elif d<=1.6: play(base)
	elif base in ["idle","idle_f"] and d<3.2: want=atan2(pl.global_position.x-global_position.x,pl.global_position.z-global_position.z)
	face=lerp_angle(face,want,1.-exp(-dt*5.)); model.rotation.y=face
