extends SceneTree
func dump(n,d): 
	print("  ".repeat(d),n.name," ",n.get_class()," ",(n.position if n is Node3D else ""),(" s"+str(n.scale) if n is Node3D else ""),(" tris %d aabb %s"%[n.mesh.get_faces().size()/3,n.mesh.get_aabb()] if n is MeshInstance3D and n.mesh else ""))
	if n is AnimationPlayer: for a in n.get_animation_list(): var q=n.get_animation(a); print("  ".repeat(d+1),a," ",q.length," tr ",q.get_track_count()," ",q.track_get_path(0) if q.get_track_count() else "")
	if n is Skeleton3D: print("  ".repeat(d+1),n.get_bone_count()," bones: ",range(n.get_bone_count()).map(func(i): return n.get_bone_name(i)))
	for c in n.get_children(): dump(c,d+1)
func _init():
	for f in OS.get_cmdline_user_args(): print("== ",f); dump(load(f).instantiate(),0)
	quit()
