extends Node3D
# captures : args = nom;x,y,z;tx,ty,tz;age;heure[;pluie] ...
func _ready():
	var w:=World.new(); add_child(w); var t0:=Time.get_ticks_msec(); w.progress.connect(func(p,s): print("%.2f %s %d ms"%[p,s,Time.get_ticks_msec()-t0])); await w.build(); print("monde ",Time.get_ticks_msec()-t0," ms"); w.set_process(true); if OS.has_environment("Q"): w.set_quality(int(OS.get_environment("Q")))
	var cam:=Camera3D.new(); cam.fov=60; cam.far=700; add_child(cam); cam.current=true; var tg:=Node3D.new(); add_child(tg); w.cam_target=tg; get_viewport().msaa_3d=Viewport.MSAA_DISABLED
	for a in OS.get_cmdline_user_args():
		var q:=a.split(";"); var p:=Array(q[1].split(",")).map(func(x): return float(x)); var l:=Array(q[2].split(",")).map(func(x): return float(x)); var P:=Vector3(p[0],p[1],p[2]); var L:=Vector3(l[0],l[1],l[2])
		if P.y>-50.: P.y+=w.height(P.x,P.z); L.y+=w.height(L.x,L.z)
		w.interior="crypt" if P.y<-200. and P.x<300. else "arena" if P.y<-200. else ""
		cam.position=P; cam.look_at(L); tg.position=P+(L-P).normalized()*4.; w.tod=float(q[4]); w.weather=float(q[5]) if q.size()>5 else 0.; w.set_meta("wx",w.weather); w.set_age(int(q[3]),true)
		if q.size()>6: w.set_age(1-int(q[3]),false,P+(L-P)*.5); for i in 60: w._process(.016); if w.wave_r>float(q[6]): break
		for i in 5: await get_tree().process_frame
		print(q[0]," tris ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); get_viewport().get_texture().get_image().save_png("/root/shots/%s.png"%q[0])
	get_tree().quit()
