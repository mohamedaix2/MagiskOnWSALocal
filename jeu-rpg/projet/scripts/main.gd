class_name Main extends Node3D
# Chef d'orchestre : chargement, partie, apparitions, interactions, transitions
var world:World; var player:Player; var ui:UI; var spells:Spells
var state:="load"; var enemies:=[]; var npcs:=[]; var inter:=[]; var picks:=[]; var talk:Npc
var near={}; var slow_t:=0.0; var boss_on:=false; var boss_center:=Vector3(700,-300,0); var bossn:Enemy
var spawn_t:=0.0; var save_t:=90.0; var zone:=""; var zone_t:=0.0; var fps_t:=0.0; var fps_a:=0.0; var fps_n:=0
var quests_dirty:=false; var portal:Node3D; var nodes:={}; var herb:={}; var title_a:=0.0; var tcam:Camera3D; var bot:=false; var exiting:=false; var clock_t:=0.; var marks_t:=0.
func _ready():
	get_tree().auto_accept_quit=true; get_tree().quit_on_go_back=false; Engine.max_fps=int(Game.opt.fps); ui=UI.new(); ui.main=self; add_child(ui); await get_tree().process_frame
	world=World.new(); world.progress.connect(ui.loading); add_child(world); await world.build(); world.age_changed.connect(_age)
	spells=Spells.new(); spells.main=self; add_child(spells); _statics(); await get_tree().process_frame
	_npcs(); await get_tree().process_frame
	quality(); Game.action.connect(_action); Game.leveled.connect(func(): if player: spells.disc(player.global_position,Fx.rune(),DB.EL.temps,.5,3.,1.4,2.); spells.burst(player.global_position+Vector3.UP,DB.EL.temps,60,6.,.4,1.4,Fx.spark(),1.); Sfx.play("niveau"))
	tcam=Camera3D.new(); tcam.fov=55; tcam.far=720; add_child(tcam); title()
func quality():
	world.set_quality(Game.opt.q); get_viewport().scaling_3d_scale=Game.opt.scale; get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][Game.opt.q]; Engine.max_fps=int(Game.opt.fps); Sfx.volumes()
func title():
	state="titre"; boss_on=false; Engine.time_scale=1.; world.tscale=1.; world.interior=""; tcam.current=true; world.cam_target=tcam; world.tod=17.4; world.set_age(1,true); for n in npcs: n.show_(n.age!=0)
	if player: player.queue_free(); player=null
	_clear(); ui.title(); Sfx.music(""); Sfx.auto("titre")
func _clear():
	for e in enemies: e.queue_free()
	for p in picks: p.n.queue_free()
	enemies=[]; picks=[]; spells.clear(); near={}; bossn=null; ui.boss=null
func start():
	_clear(); state="jeu"; player=Player.new(); player.main=self; add_child(player); player.setup(); player.global_position=Game.pos; player.yaw=Game.yaw; player.face=Game.yaw+PI; world.cam_target=player; world.interior=""; world.tod=Game.tod; world.healed=Game.flag("fin1"); world.set_age(Game.age,true); world.trunk_state(); _refresh(); Sfx.music(""); player.teleport(Game.pos,Game.yaw); player.stuck_t=.3; spawn_t=0; zone=""; ui.hud(); ui.fade(0.,1.2)
	if Game.stage("m1")==0 and Game.playtime<2.: ui.card("Valombre, cent ans après la Dernière Heure","Tu te réveilles au milieu d'un cercle de pierres, une inconnue dans la main : une Montre qui n'avance plus.")
# ------------------------------------------------------- décor interactif
func I(p:Vector3,r:float,txt:String,cb:Callable,age:=-1,on:=Callable()): inter.append({"p":p,"r":r,"txt":txt,"cb":cb,"age":age,"on":on})
func _spin(path:String,p:Vector3,sc:float,col:=Color.WHITE,k:="")->Node3D:
	var n:=world.inst("res://"+path+".glb"); if path.begins_with("build"): Mats.apply(n)
	n.position=p; n.scale=Vector3.ONE*sc; add_child(n)
	if col!=Color.WHITE:
		var m:=StandardMaterial3D.new(); m.albedo_color=col; m.emission_enabled=true; m.emission=col; m.emission_energy_multiplier=1.8; m.roughness=.1; for mi in n.find_children("*","MeshInstance3D",true,false): mi.material_override=m
		var l:=OmniLight3D.new(); l.light_color=col; l.omni_range=7.; l.light_energy=2.; l.position.y=.6; n.add_child(l)
	if k!="": nodes[k]=n
	return n
func _statics():
	var g:=Game; var C:=world.ground(-110,-70)
	_spin("props/watch",C+Vector3(0,1.72,0),2.2,Color.WHITE,"montre"); I(C+Vector3(0,1,0),3.6,"Toucher la Montre",_wake,-1,func(): return g.stage("m1")==0)
	portal=world.inst("res://build/portal.glb"); Mats.apply(portal); portal.position=C+Vector3(0,.35,3.2); add_child(portal); var pq:=MeshInstance3D.new(); var qm:=QuadMesh.new(); qm.size=Vector2(4.,4.); pq.mesh=qm; pq.position=Vector3(0,2.1,0); pq.material_override=Mats.shader("portail",{"nz":load("res://tex/noise.png")}); portal.add_child(pq); var pl:=OmniLight3D.new(); pl.light_color=Color(.6,.4,1.); pl.omni_range=12; pl.light_energy=3; pl.position=Vector3(0,2,1); portal.add_child(pl)
	I(portal.position+Vector3(0,1,0),3.4,"Franchir le portail",func(): enter("arena"),0,func(): return g.stage("m5")>=1 and g.stage("m5")<4 and not g.flag("fin"))
	# crypte
	I(Vector3(-150,world.height(-150,140)+1.,140.2),3.2,"Descendre dans la crypte",func(): enter("crypt")); I(world.marks["crypt:exit"][0][0],2.6,"Remonter au cimetière",func(): leave())
	var sz:Vector3=world.marks["crypt:shard"][0][0]; _spin("build/shard",sz,1.1,Color(1.,.82,.35),"zenith"); I(sz,3.2,"Prendre l'Éclat du Zénith",func(): g.add("zenith"); _got(sz,Color(1.,.82,.35)),-1,func(): return g.flag("dead_roi_os") and not g.done("m3b") and g.quests.has("m3b"))
	for q in world.marks.get("crypt:chestT",[]): chest("k1",q[0],q[1],-1,["baton3","potion_vie2"],90)
	for q in world.marks.get("crypt:chestK",[]): chest("k2",q[0],q[1],-1,["livre1","elixir","fer"],60)
	# éclats
	var sa:=world.ground(148,-172,.9); _spin("build/shard",sa,1.1,Color(1.,.45,.50),"aube"); I(sa,3.2,"Prendre l'Éclat de l'Aube",func(): g.add("aube"); _got(sa,Color(1.,.45,.5)),0,func(): return g.flag("dead_brute") and g.quests.has("m3a") and not g.done("m3a"))
	var sc:=world.ground(101,81,.9); _spin("build/shard",sc,1.1,Color(.55,.40,1.),"crepuscule"); I(sc,3.2,"Prendre l'Éclat du Crépuscule",func(): g.add("crepuscule"); _got(sc,Color(.55,.4,1.)),0,func(): return g.quests.has("m3c") and not g.done("m3c"))
	I(world.ground(52,95,.5),4.,"Planter le gland",func(): g.take("graine"); g.flags["graine"]=true; spells.burst(world.ground(52,95,.3),Color(.5,1.,.4),40,3.,.4,1.4,Fx.spark(),1.); Sfx.play("plante"); g.toast.emit("La terre se referme. Reviens dans cent ans.",Color(.7,1.,.6)); world.trunk_state(); g.advance("m3c",2); _refresh(),1,func(): return g.count("graine")>0)
	_spin("props/hammer",world.ground(-90,-190,.25),1.4,Color.WHITE,"marteau").rotation=Vector3(1.4,.6,0); I(world.ground(-90,-190,.4),3.,"Ramasser le marteau",func(): g.add("marteau"); Sfx.play("butin"); _refresh(),0,func(): return g.quests.has("s3") and g.count("marteau")==0 and not g.done("s3") and g.stage("s3")==0)
	for c in DB.CHESTS: chest(c[0],world.ground(c[1],c[2]),randf()*TAU if c[0]!="c2" else 1.2,c[3],c[4],c[5])
	# feux de camp
	for q in [[-119,-58,"tent"],[-14,104,""],[137,-157.6,""],[-137,134,"tent"],[-70,-150,"tent"],[60,103,"tent"],[-112,46,"tent"]]:
		var p:=world.ground(q[0],q[1]); if q[0]!=137.: world.prop("firepit",p,0,1.1); world.add_fire(p+Vector3(0,.35,0),Color(1.,.55,.22),2.8,11.,-1)
		if q[2]!="": world.place("tent",world.ground(q[0]-3.,q[1]+2.),.8)
		I(p+Vector3(0,.5,0),3.,"Se reposer",func(): ui.rest())
	world.place("cauldron",world.ground(-20,124),0,1); I(world.ground(-20,124,.6),2.6,"Chaudron de Maela",func(): ui.alchemy(),1)
	for h in DB.HERBS: _herb(h[0],h[1],h[2])
	for q in [["À l'ouest : Bois-Creux et cimetière. Au nord : le Cercle des Heures.",-26,75],["Au nord : pont de la Gorge et Fort d'Ombrecime. À l'est : Rive du Saule.",6,72]]: I(world.ground(q[1],q[2],1.),2.4,"Lire le panneau",func(): ui.card("Panneau",q[0]))
	for q in [[-110,-58.5,"« Le Temps n'est pas une rivière. C'est un puits. » L'inscription est gravée des deux côtés de la pierre, par la même main, à cent ans d'écart."],[-150,130,"« Ici veillent ceux qui ont juré. » Dessous, plus récent : « Ils veillent encore. Ne frappez pas. »"]]: I(world.ground(q[0],q[1],1.),2.2,"Lire l'inscription",func(): ui.card("Inscription",q[2]))
func _wake():
	var g:=Game; var C:=world.ground(-110,-70); g.add("montre",1,true); g.banner.emit("La Montre brisée","Ses aiguilles tournent quand tu penses à hier"); Sfx.play("bascule"); spells.disc(C+Vector3(0,.4,0),Fx.rune(),DB.EL.temps,1.,8.,1.5,2.); shake(.4); g.advance("m1",1); _refresh()
	for q in [[-7,4],[6,5]]:
		var e:=spawn("goule",world.ground(-110+q[0],-70+q[1],.1),0,"intro"); e.hpm*=.55; e.hp=e.hpm; e.aggro=true
func _open_chest(k:String,p:Vector3,items:Array,gold:int):
	Game.flags["ch_"+k]=true; nodes["ch_"+k].visible=false; Sfx.play("coffre"); spells.burst(p+Vector3(0,.7,0),DB.EL.temps,30,4.,.3,1.,Fx.spark()); Game.add_gold(gold)
	for i in items: Game.add(i)
func _boom(p:Vector3,d:float):
	spells.flash(p+Vector3.UP,DB.EL.temps,6.,8.); spells.burst(p,DB.EL.temps,26,10.,.4,.6,Fx.spark(),-6.,25.); spells.orb(p+Vector3.UP,Fx.soft(),DB.EL.temps,1.,5.,.3); Sfx.at("explosion",p,.7)
	if player.global_position.distance_to(p)<2.9: player.hurt(d,"temps",Vector3.UP)
func _herb(k:String,x:float,z:float):
	var p:=world.ground(x,z); var c:=world._card(.75,.62) if k=="chelidoine" else world._card(.55,1.05); var m:=StandardMaterial3D.new(); m.albedo_texture=load("res://veg/%s.png"%("flower1" if k=="chelidoine" else "nettle")); m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; m.alpha_scissor_threshold=.4; m.cull_mode=2; m.albedo_color=Color(1.5,1.5,1.5); c.surface_set_material(0,m); var mi:=MeshInstance3D.new(); mi.mesh=c; mi.position=p; mi.rotation.y=randf()*3.; mi.visibility_range_end=70; add_child(mi); var a:=1 if k=="chelidoine" else -1; var s:=Sprite3D.new(); s.texture=Fx.spark(); s.billboard=1; s.shaded=false; s.pixel_size=.006; s.modulate=Color(1.8,1.6,.7,.9); s.position.y=.75; mi.add_child(s); herb[mi]=[0.,a]
	I(p+Vector3(0,.4,0),2.3,"Cueillir : "+DB.ITEMS[k].n,func(): herb[mi][0]=240.; Game.add(k); Sfx.play("cueille"); mi.visible=false,a,func(): return herb[mi][0]<=0.)
func chest(k:String,p:Vector3,y:float,a:int,items:Array,gold:int):
	var n:=world.prop("chest",p,y,1.25,a,true); var s:=Sprite3D.new(); s.texture=Fx.spark(); s.billboard=1; s.shaded=false; s.pixel_size=.008; s.modulate=Color(1.8,1.4,.6,.9); s.position.y=.8; n.add_child(s); nodes["ch_"+k]=s
	I(p+Vector3(0,.5,0),2.7,"Ouvrir le coffre",func(): _open_chest(k,p,items,gold),a,func(): return not Game.flag("ch_"+k))
func _got(p:Vector3,c:Color): spells.disc(p,Fx.rune(),c,.5,6.,1.4,2.); spells.burst(p,c,70,8.,.5,1.4,Fx.spark(),1.); Sfx.play("eclat"); shake(.3); player.vib(120); _refresh()
func _refresh():
	var g:=Game; nodes.montre.visible=g.stage("m1")==0; portal.visible=g.stage("m5")>=1 and world.age==0 and not g.flag("fin"); nodes.aube.visible=g.flag("dead_brute") and not g.done("m3a") and world.age==0; nodes.zenith.visible=not g.done("m3b"); nodes.crepuscule.visible=not g.done("m3c") and world.age==0; nodes.marteau.visible=g.stage("s3")==0 and world.age==0 and g.count("marteau")==0
	for k in nodes: if k.begins_with("ch_"): nodes[k].visible=not g.flag(k)
	for n in npcs: _npc_vis(n)
	for m in herb: m.visible=herb[m][0]<=0. and (herb[m][1]<0 or herb[m][1]==world.age)
func _npc_vis(n:Npc):
	var on:bool=n.age<0 or n.age==world.age
	if n.id=="fantome": on=on and (Game.stage("s4")>=0 or Game.done("s4"))
	if n.night_off and world.is_night(): on=false
	if n.visible!=on: n.show_(on)
# ------------------------------------------------------- habitants
func _npcs():
	var F:=func(k:String,d:float)->Array: var q=world.marks[k][0]; return [q[0]+Vector3(sin(q[1]),0,cos(q[1]))*d,q[1]]
	var L:=[["orvane","elder",Vector3(-104,0,-64),-1.9,-1,"idle",[]],["aldric","guard",Vector3(-6,0,82),2.6,1,"idle",[]],["silvere","merchant",Vector3(-19.6,0,87.6),.5,-1,"idle",[]],["hugo","peasant_m",Vector3(-24,0,94),1.6,1,"idle",[]],["lise","peasant_f",Vector3(-7,0,103),2.2,1,"idle_f",[Vector3(-7,0,103),Vector3(-16,0,110),Vector3(2,0,108)]],["tomas","peasant_m",Vector3(3,0,82),-1.,1,"idle",[Vector3(3,0,82),Vector3(-12,0,83.5),Vector3(8,0,92)]]]
	var a=world.marks["forge:anvil"][0]; L.append(["brann","smith",a[0]+Vector3(sin(a[1]),0,cos(a[1]))*-.75,a[1],1,"hammer",[]]); L.append(["maela","healer",Vector3(-21.5,0,122.6),2.4,1,"idle_f",[]]); var d:Array=F.call("inn:door",1.6); L.append(["odile","inn",d[0]+Vector3(0,0,1.7),d[1],1,"idle_f",[]]); d=F.call("inn_r:door",1.); L.append(["fantome","inn",d[0],d[1],0,"breathe",[]])
	for q in L:
		var n:=Npc.new(); n.main=self; add_child(n); var p:Vector3=q[2]; p.y=world.height(p.x,p.z); var P:Array=q[6].map(func(v): return world.ground(v.x,v.z)); n.setup(q[0],q[1],p,q[3],q[4],q[5],P); n.night_off=q[0] in ["lise","tomas"]; npcs.append(n)
	for n in npcs: inter.append({"npc":n,"p":n.position,"r":2.9,"txt":"Parler à "+Dlg.WHO[n.id],"cb":func(): speak(n),"age":n.age,"on":func(): return n.visible})
func speak(n:Npc):
	talk=n; n.talking=true; state="dlg"; var ta:String={"maela":"talk_f","odile":"talk_f","lise":"talk_f","fantome":"talk_sad"}.get(n.id,"talk1" if randf()<.5 else "talk2"); n.play(ta); ui.dialog(n.id,Dlg.entry(n.id)); if n.id=="brann" and Dlg.entry("brann")=="bra5": Game.flags["bra5"]=true
func end_talk():
	if talk: talk.talking=false; talk.play(talk.base); talk=null
	if state=="dlg": state="jeu"
	_refresh()
# ------------------------------------------------------- ennemis
func spawn(ty:String,p:Vector3,a:int,k:String)->Enemy: var e:=Enemy.new(); e.main=self; add_child(e); e.setup(ty,p,a,k); enemies.append(e); return e
func voice(ty:String)->String: return {"loup":"loup","goule":"goule","goule_f":"goule","squelette":"os","roi_os":"os","cultiste":"homme","boss":"homme","spectre":"spectre","golem":"pierre","gardien":"bete","brute":"brute"}.get(ty,"goule")
func _spawner():
	var pp:=player.global_position; var now:=Game.playtime
	for i in DB.SPAWNS.size():
		var s=DB.SPAWNS[i]; var c:=Vector3(s[1],0,s[2]); var k:="sp%d"%i; var d:=Vector2(pp.x-c.x,pp.z-c.z).length(); var outside:=world.interior==""
		if outside and d<72. and s[3]==world.age:
			if enemies.any(func(e): return e.key==k): continue
			if s[6]!="" and s[6] in ["brute","golem","gardien"] and Game.flag("dead_"+s[6]): continue
			if Game.flag("fin1") and s[3]==0 and s[0]!="loup": continue
			if Game.dead_until.get(k,-1.)>now: continue
			if s[6]=="" and d<16.: continue
			for j in s[4]: var a:=randf()*TAU; var r:=sqrt(randf())*float(s[5]); var p:=world.ground(c.x+cos(a)*r,c.z+sin(a)*r,.15); spawn(s[0],p,s[3],k)
	for e in enemies.duplicate():
		if e.gone or (e.key.begins_with("sp") and (not outside_ok(e) or e.global_position.distance_to(pp)>112.)): enemies.erase(e); e.queue_free()
func outside_ok(e:Enemy)->bool: return (e.global_position.y>-200.)==(world.interior=="")
func dead(e:Enemy):
	if e.key.begins_with("sp") and not enemies.any(func(x): return x!=e and x.alive and x.key==e.key): Game.dead_until[e.key]=Game.playtime+(420. if e.age==0 else 360.)
	if e.def.or>0: pick("or",int(e.def.or*randf_range(.7,1.4)*(1.+Game.level*.05)),e.global_position)
	for l in e.def.loot: if randf()<l[1]: pick(l[0],1,e.global_position)
	if randf()<(.07 if not e.boss() else 1.): pick(["baton2","robe2","anneau1","anneau2","anneau3","amulette1","baton3","robe3"][mini(7,randi()%(3+Game.level))],1,e.global_position)
	if e.type=="roi_os": pick("livre1",1,e.global_position) if Game.count("livre1")==0 else null
	Sfx.music("") if e.boss() else null
	_refresh()
func pick(id:String,q:int,p:Vector3):
	var c:Color=Color(1.,.8,.3) if id=="or" else Color(.6,.85,1.) if DB.ITEMS[id].t in ["conso","ingr"] else Color(.85,.55,1.); var s:=Sprite3D.new(); s.texture=Fx.spark(); s.billboard=1; s.shaded=false; s.pixel_size=.011; s.modulate=Color(c.r*2.,c.g*2.,c.b*2.); add_child(s); var a:=randf()*TAU; var e:=p+Vector3(cos(a),0,sin(a))*randf_range(.5,1.3); s.global_position=p+Vector3(0,1,0); var t:=s.create_tween(); t.tween_property(s,"global_position",e+Vector3(0,1.6,0),.25); t.tween_property(s,"global_position",e+Vector3(0,.5,0),.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE); picks.append({"n":s,"id":id,"q":q,"t":0.})
func los(e:Enemy)->bool: return spells._phys_ray(player.global_position+Vector3(0,1.4,0),e.global_position+Vector3(0,e.mid(),0)).is_empty()
func find_target(p:Player)->Enemy:
	var best:Enemy=null; var bs:=1e9; var f:=p.aim_dir(); f.y=0; f=f.normalized()
	for e in enemies:
		if e.alive and e.visible and not (e.type=="boss" and not boss_on):
			var v:Vector3=e.global_position-p.global_position; var d:=v.length(); v.y=0; var c:=v.normalized().dot(f)
			if d<26. and (c>.45 or d<4.): var s:=d*(1.9-c)*(1. if e==p.aim else 1.25); if s<bs and (d<5. or los(e)): bs=s; best=e
	return best
# ------------------------------------------------------- époques, lieux clos
func can_shift()->bool: return Game.flag("fin") or Game.done("m1") or Game.stage("m1")>=3
func shift():
	if state!="jeu" or not can_shift() or player.shift_cd>0. or world.shifting or not player.alive: ui.low("shift"); return
	player.shift_cd=2.2; Game.shifts+=1; var a:=1-world.age; Game.age=a; player.play("up","cast2",2.2); Sfx.play("bascule"); player.vib(60); shake(.22); spells.disc(player.global_position,Fx.ring(),DB.EL.temps if a==1 else DB.EL.ombre,.4,14.,1.); spells.orb(player.global_position+Vector3(0,1.2,0),Fx.rune(),DB.EL.temps,.6,3.6,.7); world.set_age(a,false,player.global_position); player.stuck_t=.14; ui.age_flash(a); Game.event("age",str(a)); spawn_t=.4
	if Game.sk("paradoxe")>0: for e in enemies: if e.alive and e.global_position.distance_to(player.global_position)<8.: e.hurt(25.*Game.sk("paradoxe"),"temps",(e.global_position-player.global_position).normalized(),{"knock":2.})
func _age(_a:int):
	if state=="titre": return
	for e in enemies: _en_vis(e)
	_refresh()
func _en_vis(e:Enemy): var on:=e.type=="boss" or e.key in ["echo"] or e.age==world.age or not e.alive; e.visible=on; e.collision_layer=4 if on and e.alive else 0
func enter(w:String):
	if exiting: return
	exiting=true; state="cine"; ui.fade(1.,.6); Sfx.play("porte" if w=="crypt" else "bascule"); await get_tree().create_timer(.75).timeout; _clear(); world.interior=w; world.sky_tick=0.
	if w=="crypt":
		var s=world.marks["crypt:spawn"][0]; player.teleport(s[0],0.); Game.event("zone","crypte")
		for q in world.marks["crypt:foe"]: spawn("squelette",q[0]+Vector3(0,.1,0),0,"cr")
		for i in 2: spawn("cultiste",world.marks["crypt:foe"][i*2][0]+Vector3(1,.1,0),1,"cr")
		if not Game.flag("dead_roi_os"): spawn("roi_os",world.marks["crypt:boss"][0][0]+Vector3(0,.1,0),0,"cr")
		spawn("squelette",world.marks["crypt:elite"][0][0]+Vector3(0,.1,0),0,"cr")
	else:
		world.set_age(0,true); player.teleport(boss_center+Vector3(0,.1,17),0.); bossn=spawn("boss",boss_center+Vector3(0,.1,-6),0,"boss"); bossn.face=0.; bossn.model.rotation.y=0; Game.advance("m5",2)
	for e in enemies: _en_vis(e)
	exiting=false; ui.fade(0.,.8); state="jeu"
	if w=="arena": await get_tree().create_timer(1.4).timeout; if state=="jeu" and not boss_on: state="dlg"; ui.dialog("morvahn","mor1")
func leave():
	if exiting: return
	exiting=true; var w:=world.interior; state="cine"; ui.fade(1.,.5); await get_tree().create_timer(.6).timeout; _clear(); boss_on=false; Sfx.music(""); world.interior=""; world.sky_tick=0.; player.teleport(world.ground(-150,136.5,.1) if w=="crypt" else world.ground(-110,-62,.1),0. if w=="crypt" else PI); exiting=false; ui.fade(0.,.7); state="jeu"; spawn_t=0
func boss_phase(n:int):
	ui.card2("Morvahn, "+["","","seconde phase","dernière heure"][n],["","","« Tu veux du temps ? En voici. »","« Alors je le reprendrai à la source. »"][n]); shake(.8); Sfx.play("explosion"); world.set_age(1 if n==2 else 0,false,boss_center); if n==3: bossn.age=0
func hours(n:int,d:float):
	for i in n:
		var a:=randf()*TAU; var p:=player.global_position+Vector3(cos(a),0,sin(a))*(0. if i==0 else randf_range(2.,8.)); p.y=boss_center.y; var o:=p-boss_center; if o.length()>20.: p=boss_center+o.normalized()*20.
		spells.disc(p,Fx.rune(),Color(1.,.35,.2),2.6,2.7,1.15,1.); spells.timed.append([1.1+i*.07,func(): _boom(p,d)])
func boss_end():
	boss_on=false; Sfx.music("fin"); ui.boss=null; state="cine"; spells.clear(); world.tscale=1.; Game.advance("m5",3); await get_tree().create_timer(2.6).timeout; state="dlg"; ui.dialog("morvahn","fin")
func ending(n:int):
	state="cine"; Game.flags["fin"]=true; Game.flags["fin%d"%n]=true; Game.finish("m5"); Game.gain_xp(1500); ui.fade(1.,1.5,Color(1,.96,.88) if n==1 else Color(.04,.03,.08)); Sfx.play("cloche"); await get_tree().create_timer(1.8).timeout; ui.epilogue(n)
func after_end():
	_clear(); world.interior=""; world.healed=Game.flag("fin1"); world.tod=6.6; world.set_age(0,true); player.teleport(world.ground(-110,-58,.1),PI); player.revive(player.global_position); Game.add("baton5",1,false,3); Game.add("robe5",1,false,3); state="jeu"; Sfx.music(""); _refresh(); ui.hud(); ui.fade(0.,2.); save()
# ------------------------------------------------------- divers
func shake(v:float): if player and Game.opt.shake: player.shk=minf(1.,maxf(player.shk,v))
func slowmo(d:float): slow_t=d
func footstep(p:Vector3):
	var k:="pas_pierre" if world.interior!="" else "pas_herbe"
	if world.interior=="":
		var im:=world.splat_im; var c:=im.get_pixel(clampi(int((p.x+256.)*2.),0,1023),clampi(int((p.z+256.)*2.),0,1023)); if c.b>.4 or c.a>.5 or absf(p.y-world.height(p.x,p.z))>.4: k="pas_pierre"
		elif c.g>.4: k="pas_terre"
	Sfx.at(k,p,.55)
func died():
	Sfx.music("mort"); ui.boss=null; await get_tree().create_timer(2.2).timeout; if state!="titre": state="mort"; ui.death()
func respawn():
	ui.fade(1.,.4); await get_tree().create_timer(.5).timeout; var inside:=world.interior; boss_on=false; Sfx.music(""); _clear(); Game.gold=int(Game.gold*.95); world.tscale=1.; slow_t=0.
	if inside!="": exiting=false; player.revive(player.global_position); state="jeu"; enter(inside)
	else:
		var b:=Vector2(-110,-54); var bd:=1e9
		for k in DB.TRAVEL: if Game.discovered.has(k): var q:Vector2=DB.TRAVEL[k][1]; var d:=q.distance_to(Vector2(player.global_position.x,player.global_position.z)); if d<bd: bd=d; b=q
		player.revive(world.ground(b.x,b.y,.1)); state="jeu"; ui.fade(0.,.7); spawn_t=0
	ui.hud()
func travel(k:String): var q:Vector2=DB.TRAVEL[k][1]; state="cine"; ui.fade(1.,.4); Sfx.play("bascule"); await get_tree().create_timer(.5).timeout; _clear(); player.teleport(world.ground(q.x,q.y,.1)); player.stuck_t=.2; world.tod=fmod(world.tod+1.,24.); state="jeu"; spawn_t=0; zone=""; ui.hud(); ui.fade(0.,.6)
func rest(h:float):
	state="cine"; ui.fade(1.,.8); await get_tree().create_timer(1.).timeout; world.tod=h; world.sky_tick=0; Game.hp=Game.max_hp(); Game.mp=Game.max_mp(); Game.st=Game.max_st(); Game.dead_until={}; for e in enemies.duplicate(): if e.key.begins_with("sp"): enemies.erase(e); e.queue_free()
	state="jeu"; ui.hud(); ui.fade(0.,1.); save(); Game.toast.emit("Partie sauvegardée",Color(.7,1.,.75))
func save():
	if player==null or not player.alive or state in ["titre","load"] or world.interior=="arena": return
	Game.pos=player.global_position if world.interior=="" else world.ground(-150,136.5,.1); Game.yaw=player.yaw; Game.age=world.age; Game.tod=world.tod; Game.save_game(); save_t=90.
func _action(a:String):
	var p:=a.split(":")
	match p[0]:
		"save": save()
		"equip": if player: player.equip(); Sfx.play("equipe")
		"cdreset": player.cds={}
		"boire": Sfx.play("potion"); if player: spells.burst(player.global_position+Vector3(0,1.2,0),Color(.6,1.,.7),16,2.,.25,.8,Fx.spark(),1.5)
		"combat": boss_on=true; bossn.aggro=true; bossn.bt=8.; ui.boss=bossn; Sfx.music("boss"); state="jeu"
		"fin": ending(int(p[1]))
		"reforge":
			ui.fade(1.,.3,Color(1,.9,.7))
			for i in 3: get_tree().create_timer(.3+i*.7).timeout.connect(func(): Sfx.play("enclume"); shake(.4))
			get_tree().create_timer(2.6).timeout.connect(func(): ui.fade(0.,1.); Sfx.play("eclat"); save())
		"dormir": Game.gold-=10; end_talk(); rest(7.)
func use_near(): if state=="jeu" and near and player.alive: near.cb.call(); near={}
func _music()->String:
	if world.interior=="crypt": return "crypte"
	if world.interior=="arena": return "arene"
	if enemies.any(func(e): return e.alive and e.aggro and e.visible): return "combat"
	if world.is_night(): return "nuit"
	return "passe" if world.age==1 else "present"
func _unhandled_input(ev):
	if state!="jeu" or player==null: return
	if ev is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED: player.look(ev.relative)
func _physics_process(dt:float):
	if state=="jeu" and player:
		world.tscale=lerpf(world.tscale,.22 if slow_t>0. else 1.,1.-exp(-dt*8.)); slow_t-=dt
		for e in enemies.duplicate(): if e.visible or not e.alive: e.step(dt)
		if bossn and not bossn.alive and boss_on: boss_end()
		spells.step(dt)
func _process(dt:float):
	for k in ["montre","aube","zenith","crepuscule"]: if nodes.has(k) and nodes[k].visible: nodes[k].rotate_y(dt*1.2)
	if state=="titre": title_a+=dt*.03; var c:=Vector3(-14,world.height(-14,98)+1.,98); tcam.position=Vector3(-14+sin(title_a+2.2)*27.,0,98+cos(title_a+2.2)*22.); tcam.position.y=maxf(world.height(tcam.position.x,tcam.position.z)+2.,13.5); tcam.look_at(c+Vector3(0,4.5,0)); for n in npcs: if n.visible: n.ap.speed_scale=1.
	if player==null or state in ["load","titre"]: return
	Game.playtime+=dt if state=="jeu" else 0.; _pad(dt)
	for n in npcs: n.step(dt)
	if state!="jeu": Sfx.auto(_music()); return
	var pp:=player.global_position; near={}; var bd:=9.
	for i in inter:
		var p:Vector3=i.npc.global_position if i.has("npc") else i.p; if absf(p.x-pp.x)>5. or absf(p.z-pp.z)>5.: continue
		var d:=p.distance_to(pp+Vector3(0,.9,0)); if d<i.r and d<bd and (i.age<0 or i.age==world.age) and (not i.on.is_valid() or i.on.call()): bd=d; near=i
	for k in picks.duplicate():
		k.t+=dt; var s:Node3D=k.n; var d:=s.global_position.distance_to(pp+Vector3(0,.8,0))
		if k.t>.6 and d<3.2: s.global_position=s.global_position.move_toward(pp+Vector3(0,1,0),dt*11.)
		if k.t>.6 and d<.9: picks.erase(k); s.queue_free(); Sfx.play("butin",.7); Game.add_gold(k.q) if k.id=="or" else Game.add(k.id,k.q)
	for m in herb: if herb[m][0]>0.: herb[m][0]-=dt; if herb[m][0]<=0.: m.visible=herb[m][1]<0 or herb[m][1]==world.age
	spawn_t-=dt; if spawn_t<=0.: spawn_t=1.; _spawner()
	zone_t-=dt; if zone_t<=0.: zone_t=.5; _zones(pp)
	save_t-=dt; if save_t<=0. and player.combat_t<=0. and player.is_on_floor() and world.interior=="": save()
	marks_t-=dt; if marks_t<=0.: marks_t=1.; for n in npcs: _npc_vis(n)
	var gd:=world.height(pp.x,pp.z) if world.interior=="" else 0.; Sfx.ambience(0,"amb_vent" if world.interior!="arena" else "amb_arene",(.32 if world.age==0 else .16)+world.weather*.2 if world.interior!="crypt" else .22); Sfx.ambience(1,"amb_nuit" if world.is_night() else "amb_oiseaux" if world.age==1 else "amb_corbeaux",.45 if world.interior=="" else 0.); Sfx.ambience(2,"amb_pluie" if world.weather>.2 else "amb_eau",world.weather*.7 if world.weather>.2 else clampf(1.-(gd-4.)/7.,0,1)*.5 if world.interior=="" else 0.)
	Sfx.auto(_music()); _governor(dt)
func _zones(pp:Vector3):
	if world.interior=="crypt": if pp.z<-53. and world.age==0: Game.event("zone","edran")
	if world.interior!="": return
	var z:=""; for q in DB.PLACES: if Vector2(pp.x-q[1],pp.z-q[2]).length()<q[3]: z=q[0]; break
	if z!=zone and z!="": Game.banner.emit(z,"" if Game.flag("vu_"+z) else "Lieu découvert"); if not Game.flag("vu_"+z): Game.flags["vu_"+z]=true; Game.gain_xp(20)
	if z!="" or zone=="": zone=z
	for k in DB.TRAVEL: if not Game.discovered.has(k) and (DB.TRAVEL[k][1] as Vector2).distance_to(Vector2(pp.x,pp.z))<18.: Game.discovered[k]=true; Game.toast.emit("Passage mémorisé : "+DB.TRAVEL[k][0],Color(1.,.85,.5))
	if Vector2(pp.x-46,pp.z+93).length()<9.: Game.event("zone","gorge")
	if Vector2(pp.x-140,pp.z+160).length()<21. and world.age==0: Game.event("zone","cour")
	if Vector2(pp.x-99,pp.z-84).length()<13. and world.age==0: Game.event("zone","ilot")
func _governor(dt:float):
	fps_t+=dt; fps_n+=1
	if fps_t<4.: return
	var f:=fps_n/fps_t; fps_t=0; fps_n=0
	if not Game.opt.auto or bot: return
	var tg:float=Game.opt.fps; var s:float=Game.opt.scale
	if f<tg*.86:
		if s>.52: Game.opt.scale=maxf(.5,s-.07)
		elif Game.opt.q>0: Game.opt.q-=1; Game.opt.scale=.6
		elif tg>30: Game.opt.fps=30
		quality(); Game.save_opt()
	elif f>tg*.985 and s<.8 and fps_a>4.: Game.opt.scale=minf(.8,s+.03); get_viewport().scaling_3d_scale=Game.opt.scale; fps_a=0
	fps_a+=1
func _pad(dt:float):
	if state!="jeu": player.want=Vector2.ZERO; return
	var v:=Vector2(Input.get_joy_axis(0,JOY_AXIS_LEFT_X),Input.get_joy_axis(0,JOY_AXIS_LEFT_Y)); if v.length()<.18: v=Vector2.ZERO
	v+=Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W))); if not bot: player.want=(v+ui.stick).limit_length(1.)
	var r:=Vector2(Input.get_joy_axis(0,JOY_AXIS_RIGHT_X),Input.get_joy_axis(0,JOY_AXIS_RIGHT_Y)); if r.length()>.15: player.look(r*dt*950.)
const PAD:={JOY_BUTTON_X:"attack",JOY_BUTTON_A:"jump",JOY_BUTTON_B:"dodge",JOY_BUTTON_Y:"use",JOY_BUTTON_LEFT_SHOULDER:"s0",JOY_BUTTON_RIGHT_SHOULDER:"s1",JOY_BUTTON_DPAD_LEFT:"s2",JOY_BUTTON_DPAD_RIGHT:"s3",JOY_BUTTON_DPAD_UP:"potion",JOY_BUTTON_DPAD_DOWN:"lock",JOY_BUTTON_BACK:"shift",JOY_BUTTON_START:"menu"}
const KEYS:={KEY_SPACE:"jump",KEY_SHIFT:"dodge",KEY_F:"attack",KEY_E:"use",KEY_1:"s0",KEY_2:"s1",KEY_3:"s2",KEY_4:"s3",KEY_R:"potion",KEY_TAB:"lock",KEY_T:"shift",KEY_ESCAPE:"menu"}
func _input(ev):
	if ev is InputEventJoypadButton and ev.pressed and PAD.has(ev.button_index): press(PAD[ev.button_index])
	if ev is InputEventKey and ev.pressed and not ev.echo and KEYS.has(ev.physical_keycode): press(KEYS[ev.physical_keycode])
func press(b:String):
	if b=="menu": ui.back(); return
	if state!="jeu" or player==null: return
	match b:
		"attack": player.attack()
		"jump": player.jump()
		"dodge": player.dodge()
		"potion": player.potion()
		"use": use_near()
		"shift": shift()
		"lock": player.lock=null if player.lock else player.aim
		_: player.cast(int(b.substr(1)))
func _notification(w:int):
	if w==NOTIFICATION_WM_GO_BACK_REQUEST and ui: ui.back()
	if w==NOTIFICATION_APPLICATION_PAUSED: save()
