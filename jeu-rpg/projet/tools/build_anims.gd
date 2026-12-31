extends SceneTree
# Construit la bibliothèque d'animations humanoïdes à partir des mouvements transférés
func q(a) -> Quaternion: return Quaternion(a[0],a[1],a[2],a[3]).normalized()
func _init():
	var d=JSON.parse_string(FileAccess.get_file_as_string("res://anim/humanoid.json"))
	var lib:=AnimationLibrary.new(); var pl:Array=d.pelvis_local; var base:=Vector3(pl[0],pl[1],pl[2]); var pr:Quaternion=q(d.proot)
	for n in d.anims:
		var a:Dictionary=d.anims[n]; var an:=Animation.new(); var dt:=1.0/float(a.fps); an.length=(int(a.n)-1)*dt; an.loop_mode=Animation.LOOP_LINEAR if a.loop else Animation.LOOP_NONE
		var t:=an.add_track(Animation.TYPE_POSITION_3D); an.track_set_path(t,"Armature/Skeleton3D:pelvis")
		for i in a.pel.size(): var v=a.pel[i]; an.position_track_insert_key(t,i*dt,base+pr.inverse()*Vector3(v[0],v[1],v[2]))
		for b in a.rot:
			t=an.add_track(Animation.TYPE_ROTATION_3D); an.track_set_path(t,"Armature/Skeleton3D:"+b)
			var prev:=Quaternion.IDENTITY; var k:=0
			for r in a.rot[b]: 
				var c:Quaternion=q(r); if k>0 and prev.dot(c)<0: c=-c
				an.rotation_track_insert_key(t,k*dt,c); prev=c; k+=1
		for b in a.fing: t=an.add_track(Animation.TYPE_ROTATION_3D); an.track_set_path(t,"Armature/Skeleton3D:"+b); an.rotation_track_insert_key(t,0,q(a.fing[b]))
		an.optimize(0.004,0.01,3); an.set_meta("speed",a.speed); lib.add_animation(n,an)
	ResourceSaver.save(lib,"res://anim/humanoid.res",ResourceSaver.FLAG_COMPRESS); print("anims ",lib.get_animation_list().size()); quit()
