extends Node
# Sons et musiques, avec fondus enchaînés
var lib:={}; var pool:=[]; var pool3:=[]; var mus:=[]; var cur:=""; var forced:=""; var mi:=0; var amb:=[]; var last:={}
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	for b in ["Musique","Effets"]: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count-1,b)
	for i in 10: var p:=AudioStreamPlayer.new(); p.bus="Effets"; add_child(p); pool.append(p)
	for i in 14: var p:=AudioStreamPlayer3D.new(); p.bus="Effets"; p.unit_size=7.; p.max_distance=55.; p.attenuation_filter_cutoff_hz=20500; add_child(p); pool3.append(p)
	for i in 2: var p:=AudioStreamPlayer.new(); p.bus="Musique"; p.volume_db=-60; add_child(p); mus.append(p)
	for i in 3: var p:=AudioStreamPlayer.new(); p.bus="Effets"; p.volume_db=-60; add_child(p); amb.append(p)
	volumes()
func volumes(): AudioServer.set_bus_volume_db(1,linear_to_db(maxf(.0001,Game.opt.mus*.85))); AudioServer.set_bus_volume_db(2,linear_to_db(maxf(.0001,Game.opt.vol)))
func s(n:String)->AudioStream:
	if not lib.has(n): var p:="res://audio/%s.ogg"%n; lib[n]=load(p) if ResourceLoader.exists(p) else null
	return lib[n]
func play(n:String,v:=1.,pitch:=1.):
	var a:=s(n); if a==null: return
	for p in pool: if not p.playing: p.stream=a; p.volume_db=linear_to_db(v); p.pitch_scale=pitch; p.play(); return
func at(n:String,pos:Vector3,v:=1.):
	var a:=s(n); if a==null: return
	var now:=Time.get_ticks_msec(); if now-int(last.get(n,0))<45: return
	last[n]=now
	for p in pool3: if not p.playing: p.stream=a; p.global_position=pos; p.volume_db=linear_to_db(v); p.pitch_scale=randf_range(.93,1.08); p.play(); return
func music(n:String): forced=n
func auto(n:String):
	var w:=forced if forced!="" else n
	if w==cur: return
	cur=w; var a:=s("mus_"+w); mi=1-mi; var p:AudioStreamPlayer=mus[mi]; var o:AudioStreamPlayer=mus[1-mi]; var t:=create_tween().set_parallel(); t.tween_property(o,"volume_db",-60.,2.2); if a: a.loop=true; p.stream=a; p.volume_db=-40; p.play(); t.tween_property(p,"volume_db",0.,1.6)
var amb_n:=["","",""]
func ambience(i:int,n:String,v:float):
	var p:AudioStreamPlayer=amb[i]
	if amb_n[i]!=n: amb_n[i]=n; var a:=s(n) if n!="" else null; if a: a.loop=true; p.stream=a; p.play()
	p.volume_db=lerpf(p.volume_db,linear_to_db(maxf(.001,v)),.06)
