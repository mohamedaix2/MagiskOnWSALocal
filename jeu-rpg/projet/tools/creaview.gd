extends Node3D
func _ready():
	var a:=OS.get_cmdline_user_args(); var sc:=float(a[1]); var names:=a[2].split(","); var h:=float(a[4]) if a.size()>4 else 2.0
	var env:=WorldEnvironment.new(); env.environment=Environment.new(); env.environment.background_mode=Environment.BG_COLOR; env.environment.background_color=Color(.45,.5,.55); env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color=Color(.6,.65,.7); env.environment.ambient_light_energy=.6; add_child(env)
	var l:=DirectionalLight3D.new(); l.rotation_degrees=Vector3(-45,30,0); l.shadow_enabled=true; add_child(l)
	var fl:=MeshInstance3D.new(); fl.mesh=PlaneMesh.new(); fl.mesh.size=Vector2(80,80); add_child(fl)
	var fm:=StandardMaterial3D.new(); fm.albedo_color=Color(.35,.35,.33); fl.material_override=fm
	for r in names.size():
		for c in 5:
			var m:Node3D=load(a[0]).instantiate(); add_child(m); m.scale=Vector3.ONE*sc; m.position=Vector3((c-2)*h*1.3,0,(r-names.size()/2.0)*h*1.5); m.rotation_degrees.y=40
			var ap:AnimationPlayer=m.find_child("AnimationPlayer",true,false); var an:=ap.get_animation(names[r]); ap.play(names[r]); ap.seek(an.length*c/(4.0 if an.loop_mode==0 else 5.0),true); ap.pause()
	var cam:=Camera3D.new(); add_child(cam); cam.position=Vector3(0,h*2.6,h*names.size()*.75+h*3.4); cam.look_at(Vector3(0,h*.3,-h*.4)); cam.fov=50; cam.current=true
	for i in 4: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(a[3]); get_tree().quit()
