extends SceneTree
# Assemble le squelette-guerrier (CC0) : maillages, matériaux, animations rognées
func _init():
	var root:Node3D=load("res://crea/skel/base.fbx").instantiate(); var sk:Skeleton3D=root.get_node("Skeleton3D")
	var ap:AnimationPlayer=root.get_node("AnimationPlayer"); root.remove_child(ap); ap.free()
	var mb:=StandardMaterial3D.new(); mb.albedo_texture=load("res://crea/skel/skel.png"); mb.roughness=.75; mb.cull_mode=BaseMaterial3D.CULL_DISABLED
	var ma:=StandardMaterial3D.new(); ma.albedo_texture=load("res://crea/skel/axe.png"); ma.roughness=.45; ma.metallic=.5
	for m in sk.get_children(): if m is MeshInstance3D: for i in m.mesh.get_surface_count(): m.set_surface_override_material(i,ma if m.name=="Axe00" else mb)
	var lib:=AnimationLibrary.new(); var names:={"Idle00":"cidle","Idle01":"idle","Walk00":"walk","Run00":"run","Attack00":"atk1","Attack01":"atk2","Attack02":"atk3","Damage00":"hit","Dead00":"death"}
	for f in names:
		var a:Animation=load("res://crea/skel/%s.fbx"%f).instantiate().get_node("AnimationPlayer").get_animation("Default Take").duplicate(true); var last:=0.0; var hips:=-1
		for t in a.get_track_count():
			var n:=a.track_get_key_count(t)
			if String(a.track_get_path(t)).ends_with("ORG-hips") and a.track_get_type(t)==Animation.TYPE_POSITION_3D: hips=t
			for k in range(1,n):
				var p=a.track_get_key_value(t,k-1); var q=a.track_get_key_value(t,k); var d:=0.0
				if p is Quaternion: d=p.angle_to(q)
				elif p is Vector3: d=p.distance_to(q)*30
				if d>.004: last=maxf(last,a.track_get_key_time(t,k))
		a.length=maxf(last,.1); a.loop_mode=Animation.LOOP_LINEAR if names[f] in ["cidle","idle","walk","run"] else Animation.LOOP_NONE
		var info:=""
		if hips>=0:
			var p0:Vector3=a.position_track_interpolate(hips,0); var p1:Vector3=a.position_track_interpolate(hips,last); info="hips %s -> %s"%[p0,p1]
		a.optimize(.003,.01,3); lib.add_animation(names[f],a); print(f," len ",last," ",info)
	ap=AnimationPlayer.new(); ap.name="AnimationPlayer"; root.add_child(ap); ap.add_animation_library("",lib)
	sk.scale=Vector3.ONE*50
	var own:=func(n,o,fn): for c in n.get_children(): c.owner=o; fn.call(c,o,fn)
	own.call(root,root,own)
	root.name="Skel"; var ps:=PackedScene.new(); ps.pack(root); print(ResourceSaver.save(ps,"res://crea/skeleton.scn",ResourceSaver.FLAG_COMPRESS)); quit()
