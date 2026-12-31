extends Node3D
func _ready():
	var vp:=get_viewport(); vp.transparent_bg=true; vp.msaa_3d=Viewport.MSAA_4X; var we:=WorldEnvironment.new(); var e:=Environment.new(); e.background_mode=Environment.BG_CLEAR_COLOR; e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color=Color(.55,.6,.75); e.ambient_light_energy=.8; e.tonemap_mode=Environment.TONE_MAPPER_AGX; e.tonemap_exposure=1.5; e.adjustment_enabled=true; e.adjustment_saturation=1.2; we.environment=e; add_child(we); var s:=DirectionalLight3D.new(); s.light_energy=2.2; s.light_color=Color(1,.9,.75); s.rotation_degrees=Vector3(-35,35,0); add_child(s); s=DirectionalLight3D.new(); s.light_energy=1.2; s.light_color=Color(.5,.65,1.); s.rotation_degrees=Vector3(-20,-150,0); add_child(s); var c:=Camera3D.new(); add_child(c)
	for g in ["m","f"]:
		var h:=Player.humanoid("chars/hero_"+g); add_child(h[0]); (h[2] as AnimationPlayer).play("cidle" if g=="m" else "idle"); h[2].seek(.6,true); Player.attach(h[1],"build/staff%d"%(3 if g=="m" else 5),"hand_r",Transform3D(Basis.from_euler(Player.OFF_R),Vector3(0,.09,0)+Basis.from_euler(Player.OFF_R)*Vector3(0,-.82,0)).translated(Player.OFF_P)); h[0].rotation.y=.35
		c.fov=26; c.position=Vector3(0,1.0,5.1); c.look_at(Vector3(0,.93,0)); for i in 6: await get_tree().process_frame
		vp.get_texture().get_image().save_png("res://ui/heros_%s.png"%g); var hd:Vector3=(h[1] as Skeleton3D).global_transform*(h[1] as Skeleton3D).get_bone_global_pose((h[1] as Skeleton3D).find_bone("head")).origin; c.fov=16; c.position=hd+Vector3(0,.12,1.55); c.look_at(hd+Vector3(0,.07,0)); for i in 6: await get_tree().process_frame
		var im:=vp.get_texture().get_image(); var w:=im.get_height(); im=im.get_region(Rect2i((im.get_width()-w)/2,0,w,w)); im.resize(200,200,Image.INTERPOLATE_LANCZOS)
		for y in 200: for x in 200: var p:=im.get_pixel(x,y); var r:=Vector2(x-99.5,y-99.5).length()/99.; var bg:=Color(.16,.13,.24).lerp(Color(.05,.04,.09),r); var q:=bg.lerp(Color(p.r,p.g,p.b),p.a); q.a=clampf((1.-r)*50.,0,1); im.set_pixel(x,y,q)
		im.save_png("res://ui/portrait_%s.png"%g); h[0].queue_free()
	get_tree().quit()
