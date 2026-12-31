extends Node3D
# planche de contrôle : chaque ligne = une animation, 6 instants
func _ready():
	var args:=OS.get_cmdline_user_args(); var ch:String=args[0]; var names:=args[1].split(","); var out:String=args[2]
	var lib:AnimationLibrary=load("res://anim/humanoid.res")
	var env:=WorldEnvironment.new(); env.environment=Environment.new(); env.environment.background_mode=Environment.BG_COLOR; env.environment.background_color=Color(.45,.5,.55); env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color=Color(.6,.65,.7); add_child(env)
	var l:=DirectionalLight3D.new(); l.rotation_degrees=Vector3(-45,30,0); add_child(l)
	var fl:=MeshInstance3D.new(); fl.mesh=PlaneMesh.new(); fl.mesh.size=Vector2(80,80); add_child(fl)
	var cols:=6; var k:=0
	for r in names.size():
		var an:=lib.get_animation(names[r]); print(names[r]," ",an.length," ",an.get_meta("speed"))
		for c in cols:
			var m:Node3D=load("res://chars/%s.glb"%ch).instantiate(); add_child(m); m.position=Vector3((c-2.5)*1.7+(r%2)*10.6-5.3,0,-(r/2)*4.2); m.rotation_degrees.y=35
			var ap:=AnimationPlayer.new(); m.add_child(ap); ap.root_node=NodePath(".."); ap.add_animation_library("h",lib); ap.play("h/"+names[r]); ap.seek(an.length*c/(cols-1 if an.loop_mode==0 else cols),true); ap.pause()
	var cam:=Camera3D.new(); add_child(cam); cam.position=Vector3(0,9,12); cam.look_at(Vector3(0,.2,-(names.size()/2-1)*2.1)); cam.fov=60; cam.current=true
	for i in 4: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out); get_tree().quit()
