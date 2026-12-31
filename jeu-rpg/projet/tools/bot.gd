extends Node
# Joueur automatique : lance le vrai jeu et prend des photos
var m:Main; var args:PackedStringArray
func w(t:float): await get_tree().create_timer(t,true,false,true).timeout
func pic(n:String): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("/root/shots/%s.png"%n); print("PHOTO ",n," ",Time.get_ticks_msec())
func _ready():
	args=OS.get_cmdline_user_args(); process_mode=PROCESS_MODE_ALWAYS; m=load("res://scripts/main.tscn").instantiate(); add_child(m)
	while m.state=="load": await get_tree().process_frame
	print("TITRE à ",Time.get_ticks_msec()); await w(.6); await call(args[0]); get_tree().quit()
func neuf(g:="m"):
	Game.reset(g,2); m.start(); await w(.3)
	if m.ui.cardn: m.ui.cardn.queue_free(); m.ui.cardn=null
	await w(.4)
func go(x:float,z:float,yaw:=0.,dy:=.1): m.player.global_position=m.world.ground(x,z,dy); m.player.yaw=yaw; m._refresh(); await w(.5)
func titre():
	await w(1.); await pic("titre")
func jeu():
	await neuf(); await go(-110,-66,PI); await pic("j1");
	for n in m.inter: if n.txt=="Toucher la Montre": n.cb.call(); break
	await w(1.2); await pic("j2"); m.press("s0"); await w(.35); await pic("j3"); await w(.5); m.press("attack"); await w(.3); await pic("j4")
func pages():
	await neuf("f"); Game.gold=500; Game.pts=3; Game.apts=2
	for i in ["potion_vie","potion_mana","fer","robe2","baton2","anneau_vif","fleur_lune"]: if DB.ITEMS.has(i): Game.add(i,3 if DB.ITEMS[i].t in ["conso","ingr"] else 1,true)
	for q in UI.PAGES: m.ui.page=q[0]; m.ui.open_menu(); await w(.15); await pic("p_"+q[0])
func shops():
	await neuf(); Game.gold=500; m.ui.shop("silvere"); await w(.2); await pic("q_shop"); m.ui.forge(); await w(.2); await pic("q_forge"); m.ui.alchemy(); await w(.2); await pic("q_alch"); m.ui.rest(); await w(.2); await pic("q_rest"); m.ui.close(); await go(-10,88); m.speak(m.npcs[0]); await w(1.5); m.ui.typ=999; await w(.2); await pic("q_dlg")
# ======================================================= joueur complet (sans affichage)
var log_:=[]; var seen:={}; var fin_:=1; var t0:=0; var minhp:=1.; var walked:=0.
func ok(c:bool,s:String): print(("  ok   " if c else "ECHEC  ")+s); if not c: log_.append(s)
func gt(sec:float): # attendre du temps de jeu en combattant si besoin
	var n:=int(sec*60.); for i in n: await get_tree().physics_frame; _brain()
var fighting:=true; var bt:=0.; var potions:=0
func _near_en()->Enemy:
	var b:Enemy=null; var bd:=24.
	for e in m.enemies: if e.alive and e.visible and (e.aggro or e.boss()): var d:float=e.global_position.distance_to(m.player.global_position); if d<bd: bd=d; b=e
	return b
var brain_n:=0
func _brain():
	var p:=m.player; if p==null or m.state!="jeu" or not p.alive: return
	minhp=minf(minhp,Game.hp/Game.max_hp()); brain_n+=1
	if Game.hp<Game.max_hp()*.45 and p.pot_cd<=0. and brain_n%10==0:
		if Game.count("potion_vie")+Game.count("potion_vie2")==0: Game.add("potion_vie",1,true); potions+=1
		m.press("potion")
	while Game.apts>0: Game.apts-=1; Game.stats[["pui","vig","esp","pui"][Game.apts%4]]+=1
	if Game.pts>0: for i in [0,2,1]: for j in 5: if Game.buy_skill(i,j): break
	for id in Game.spells: if not Game.slots.has(id): var k:=Game.slots.find(""); if k>=0: Game.slots[k]=id
	var e:=_near_en(); if e==null or not fighting: return
	var d:=e.global_position-p.global_position; var l:=Vector2(d.x,d.z).length(); p.yaw=atan2(-d.x,-d.z); p.pitch=-.1; p.lock=e
	if brain_n%4==0:
		if e.st=="atk" and l<4.5 and (m.world.interior!="" or p.global_position.y-m.world.height(p.global_position.x,p.global_position.z)<.7) and randf()<.3 and Game.st>25: p.want=Vector2(1,.3); m.press("dodge")
		else:
			var c:=[1] if l<4. else [0,2,3,0]
			var s:int=c[randi()%c.size()]; m.press("s%d"%s) if (Game.mp>12 and randf()<.8) else (m.press("attack") if l<2.8 else null)
			if Game.mp<12. and Game.count("potion_mana")>0 and randf()<.05: Game.use("potion_mana")
	if m.world.interior=="" and p.global_position.y-m.world.height(p.global_position.x,p.global_position.z)>.7: p.want=Vector2.ZERO; return
	p.want=Vector2(sin(brain_n*.02)*.6,0.-(1. if l>9. or (Game.mp<10 and l>2.) else -.5 if l<3.5 and Game.mp>10 else 0.))
var morts:=0
func vivre():
	if m.player.alive and m.state!="mort": return
	morts+=1; print("    mort du robot (",Game.level,") en ",m.player.global_position.snapped(Vector3.ONE)); await gt(3.); ok(m.state=="mort" and m.ui.menu!=null,"écran de mort"); m.ui.set_menu(null); m.respawn(); await gt(2.5); ok(m.player.alive and m.state=="jeu","retour à la vie")
func calm(maxs:=90.):
	var t:=0.; while _near_en()!=null and t<maxs and m.player.alive: await gt(.5); t+=.5
	m.player.want=Vector2.ZERO; m.player.lock=null
	await vivre()
func walk(x:float,z:float,r:=1.6,maxs:=60.,y:=INF)->bool:
	var t:=0.; var last:=m.player.global_position; var stuck:=0.; var side:=1.
	while t<maxs:
		if not m.player.alive: await vivre(); return false
		if _near_en()!=null and fighting: await calm(); last=m.player.global_position
		var p:=m.player.global_position; var d:=Vector2(x-p.x,z-p.z); if d.length()<r: m.player.want=Vector2.ZERO; return true
		m.player.yaw=atan2(-d.x,-d.y); m.player.want=Vector2(0,-1); if stuck>.6: m.player.want=Vector2(side,-.5); if int(t*10)%7==0: m.press("jump")
		for i in 3: await get_tree().physics_frame
		t+=.05; var mv:=m.player.global_position.distance_to(last); last=m.player.global_position; walked+=mv; if mv<.06: stuck+=.05
		else: stuck=maxf(0.,stuck-.03)
		if stuck>2.6: side=-side; stuck=.61; 
	m.player.want=Vector2.ZERO; print("    bloqué en ",m.player.global_position.snapped(Vector3.ONE*.1)," vers ",x,",",z); return false
func path(P:Array,n:String)->bool:
	var o:=true; for q in P: if not await walk(q[0],q[1]): o=false; break
	ok(o,"chemin "+n); return o
func age(a:int): 
	await vivre()
	if m.world.age!=a: await gt(.1); while m.player.shift_cd>0. or m.world.shifting: await gt(.1)
	if m.world.age!=a: m.press("shift"); await gt(1.8)
	if m.world.age!=a: ok(false,"changer d'époque")
func tp(x:float,z:float,dy:=.15): m.player.teleport(m.world.ground(x,z,dy)); await gt(.3)
func use(t:String)->bool:
	for i in m.inter:
		if i.txt==t and (not i.on.is_valid() or i.on.call()) and (i.age<0 or i.age==m.world.age):
			var p:Vector3=i.npc.global_position if i.has("npc") else i.p; if Vector2(p.x-m.player.global_position.x,p.z-m.player.global_position.z).length()>1.8: await walk(p.x,p.z,1.7,14.)
			for k in 20: await get_tree().process_frame; if m.near and m.near.txt==t: m.press("use"); await gt(.2); return true
			ok(false,"interaction hors de portée : "+t+" joueur "+str(m.player.global_position.snapped(Vector3.ONE*.1))+" cible "+str(p.snapped(Vector3.ONE*.1))+" état "+m.state); return false
	ok(false,"interaction introuvable : "+t); return false
func talk(who:String,want:=""):
	if not await use("Parler à "+Dlg.WHO[who]): return
	await chat(want)
func chat(want:=""):
	var n:=0; var used:={}
	while m.ui.dlg!=null and n<20:
		n+=1; m.ui.typ=9999.; await gt(.2); if m.ui.dn.is_empty(): break
		var B:=[]; for b in m.ui.dn.box.get_children(): B.append(b)
		if B.is_empty(): ok(false,"dialogue sans réponse"); break
		var pick_:Button=null; var bs:=-1.
		for b in B: var c=_ch(b.text); var a:String=c[3] if c.size()>3 else ""; var s:=.5 if c[1]!="" else .1; if used.has(b.text): s=.05
		for b in B:
			var c=_ch(b.text); var a:String=c[3] if c.size()>3 else ""; var s:=.5 if c[1]!="" else .1
			if used.has(b.text): s=.05
			if a!="": s=2. if not (a.begins_with("shop") or a in ["forge","alchimie","dormir"]) else .02
			if want!="" and (b.text.contains(want) or a==want): s=5.
			if a.begins_with("fin:"): s=4. if a=="fin:%d"%fin_ else .01
			if s>bs: bs=s; pick_=b
		used[pick_.text]=true; pick_.pressed.emit(); await gt(.15)
	if m.ui.menu_on() and m.state=="menu": m.ui.close()
func _ch(t:String)->Array:
	for k in Dlg.N: for c in Dlg.N[k][1]: if c[0]==t: return c
	return ["","",""]
func card_off(): if m.ui.cardn: m.ui.cardn.queue_free(); m.ui.cardn=null
func q(k:String)->int: return Game.stage(k)
func histoire(): fin_=1; await story()
func histoire2(): fin_=2; await story()
func story():
	m.bot=true; seed(int(args[1]) if args.size()>1 else 5); t0=Time.get_ticks_msec(); await neuf("m" if fin_==1 else "f"); card_off(); ok(q("m1")==0,"début m1"); await walk(-110,-67.5); await use("Toucher la Montre"); ok(q("m1")==1,"montre prise, 2 goules : %d"%m.enemies.size()); await gt(1.); await calm(); await gt(.5); ok(q("m1")==2,"goules vaincues")
	await talk("orvane"); ok(q("m1")==3,"orvane 1"); await age(1); ok(q("m1")==4,"basculement"); await talk("orvane"); ok(Game.done("m1") and Game.spells.has("ralentir"),"m1 finie, sort appris")
	await path([[-104,-58],[-92,-38],[-70,0],[-46,38],[-22,72],[-10,80]],"cercle vers Valombre (Passé)"); await talk("aldric"); ok(Game.done("m2") and q("m3a")==0 and q("m3b")==0 and q("m3c")==0,"m2 finie, 3 quêtes")
	await talk("hugo"); ok(Game.quests.has("s1"),"s1"); await walk(-17,100); await walk(-19,118); await talk("maela","Comment atteindre"); ok(q("m3c")==1 and Game.count("graine")==1,"gland"); await talk("maela","besoin d'aide"); ok(Game.quests.has("s2"),"s2"); await talk("maela","Bois-Creux"); ok(Game.quests.has("s5"),"s5"); await walk(-19,118); await walk(-14,100); await talk("odile","histoire"); ok(Game.quests.has("s4"),"s4"); await walk(-14,96); await walk(4,92); await talk("brann","contrarié"); ok(Game.quests.has("s3"),"s3"); print("  -- niveau ",Game.level," vie min ",minhp," potions offertes ",potions," t=",Game.playtime); minhp=1.
	await walk(6,80); await path([[4,72],[14,30],[5,-20],[1,-56],[5,-70.5],[12.6,-75.7],[16,-77.5]],"Valombre vers le pont"); await age(0); await age(1); ok(await walk(46,-93.5,2.,20.),"pont franchi dans le Passé"); await path([[70,-104],[96,-124],[116,-139]],"pont vers le fort"); fighting=false
	ok(not await walk(133,-153,1.5,7.),"porte du fort fermée dans le Passé"); fighting=true; await tp(114,-137); await age(0); await calm(); ok(await walk(133,-153,2.,25.),"fort ouvert au Présent"); await calm(); await walk(140,-160); await gt(1.); for e in m.enemies: if e.type=="brute": e.aggro=true
	await calm(150.)
	for k in 3: if not Game.flag("dead_brute"): await age(0); await tp(133,-153); await walk(140,-160); await gt(1.); await calm(150.)
	ok(Game.flag("dead_brute"),"Gromm vaincu"); await use("Prendre l'Éclat de l'Aube"); ok(Game.done("m3a"),"m3a finie"); print("  -- niveau ",Game.level," vie min ",minhp," potions offertes ",potions," t=",Game.playtime); minhp=1.
	# retour, bord du lac
	await tp(26,102); await age(1); await path([[40,101],[50,96]],"vers la rive"); await use("Planter le gland"); ok(q("m3c")==2,"gland planté"); await age(0); await calm(); await tp(46,96); await walk(56,93.7); ok(await walk(97,84,2.5,30.),"tronc franchi jusqu'à l'îlot : "+str(m.player.global_position.snapped(Vector3.ONE*.1))); await calm(); await use("Prendre l'Éclat du Crépuscule"); ok(Game.done("m3c"),"m3c finie")
	# lettre
	await tp(-22,98); await calm(); await talk("fantome"); ok(q("s4")==1,"lettre remise"); await age(1); await talk("odile","réponse"); ok(Game.done("s4"),"s4 finie")
	# loups + fleurs
	for i in m.inter.filter(func(x): return x.txt.begins_with("Cueillir : Chél")): if Game.count("chelidoine")<5 and Game.stage("s2")==0: await tp(i.p.x+1.,i.p.z+1.); await calm(); await use(i.txt)
	ok(q("s2")==1,"5 chélidoines"); await path([[-52,104],[-84,92],[-112,66],[-138,40]],"vers le Bois-Creux")
	for c in [[-150,52],[-122,22],[-168,20],[-150,52],[-122,22]]: if q("s1")==0: Game.dead_until={}; await tp(c[0]+13.,c[1]+12.); await gt(1.5); await walk(c[0],c[1],2.,15.); await calm()
	ok(q("s1")==1,"6 loups"); await age(0); await tp(-140,56); await gt(1.5); for e in m.enemies: if e.type=="gardien": e.aggro=true
	await walk(-140,36,3.,15.); await calm(170.); ok(q("s5")==1,"Gardien vaincu"); print("  -- niveau ",Game.level," vie min ",minhp," potions offertes ",potions," t=",Game.playtime); minhp=1.
	await path([[-160,72],[-158,104],[-151,134]],"Bois-Creux vers le cimetière"); await use("Descendre dans la crypte"); await gt(2.5); ok(m.world.interior=="crypt","dans la crypte")
	await crypte(); await tp(-22,118); await age(1); await talk("maela","C'est fait"); await talk("maela","voici"); ok(Game.done("s5"),"s5 finie"); 
	if not Game.done("s2"): await talk("maela","chélidoines")
	ok(Game.done("s2"),"s2 finie"); await tp(-22,92); await talk("hugo"); ok(Game.done("s1"),"s1 finie")
	await age(0); await tp(-108,-86); await path([[-104,-116],[-94,-150],[-88,-182]],"cercle vers la carrière"); await calm(120.); await use("Ramasser le marteau"); await tp(5,91); await age(1); await talk("brann","marteau"); ok(Game.done("s3"),"s3 finie"); await talk("brann","Éclats"); await gt(4.); ok(Game.done("m4") and Game.spells.has("stase"),"montre reforgée")
	await tp(-104,-61); await talk("orvane","prêt"); ok(q("m5")==1,"portail ouvert"); await age(0); m.save(); var gl:=Game.gold; ok(Game.load_game(2) and Game.gold==gl and q("m5")==1,"sauvegarde relue"); await walk(-110,-64.5); await use("Franchir le portail"); await gt(4.5); ok(m.world.interior=="arena","dans l'arène"); print("  -- niveau ",Game.level," vie min ",minhp," potions offertes ",potions," t=",Game.playtime); minhp=1.
	await chat(); ok(m.boss_on,"combat final lancé"); var tb:=Game.playtime; var tries:=0
	while m.bossn and is_instance_valid(m.bossn) and m.bossn.alive and Game.playtime-tb<420.:
		await gt(.5); if m.bossn and is_instance_valid(m.bossn) and m.bossn.age!=m.world.age and m.bossn.inv and m.player.shift_cd<=0.: m.press("shift")
		if not m.player.alive: tries+=1; await gt(3.); if m.ui.menu: m.ui.set_menu(null); m.respawn(); await gt(5.); await chat()
	ok(m.state!="jeu" or not m.boss_on,"Morvahn vaincu en %d s, %d défaites, vie min %.2f"%[Game.playtime-tb,tries,minhp]); await gt(4.); print("    fin : état ",m.state," dlg ",m.ui.dlg!=null," joueur ",m.player.alive," boss ",is_instance_valid(m.bossn)," on ",m.boss_on," tscale ",Engine.time_scale); await chat(); print("    ensuite ",m.state," ",Game.flags.keys().slice(-4)); await gt(4.); ok(Game.flag("fin%d"%fin_),"fin %d"%fin_)
	for i in 8: if m.ui.menu: for b in m.ui.menu.find_children("*","Button",true,false): b.pressed.emit(); await gt(.3); break
	await gt(2.); ok(m.state=="jeu" and m.world.interior=="","retour au monde après la fin"); await gt(3.); print("ECHECS : ",log_.size()," ",log_); print("temps réel ",(Time.get_ticks_msec()-t0)/1000," s, temps de jeu ",Game.playtime,", marche ",walked," m, niveau ",Game.level)
func crypte():
	var M=m.world.marks; var sp:Vector3=M["crypt:spawn"][0][0]; var ex:Vector3=M["crypt:shard"][0][0]; print("    crypte : ",sp," -> ",ex," époque ",m.world.age); await calm()
	var goal:Vector3=M["crypt:boss"][0][0]
	ok(await path([[0,-14],[0,-26],[0,-34.3]],"crypte jusqu'au gouffre"),"gouffre atteint"); fighting=false; var hp0:=Game.hp; await walk(0,-41,1.,3.); await gt(1.2); fighting=true; ok(m.player.global_position.z>-36.5,"gouffre infranchissable au Présent (z=%.1f)"%m.player.global_position.z); await calm(); await walk(0,-34.3); await age(1); ok(await walk(0,-46.),"gouffre franchi dans le Passé"); await calm(); ok(not await walk(0,-55,1.5,5.),"grille fermée dans le Passé"); await walk(0,-46.); await age(0); await calm(); ok(await walk(0,-55.,2.),"grille disparue au Présent")
	await age(0); await gt(1.); for e in m.enemies: if e.type=="roi_os": e.aggro=true
	await calm(150.); ok(Game.flag("dead_roi_os"),"Edran vaincu"); await use("Prendre l'Éclat du Zénith"); ok(Game.done("m3b"),"m3b finie"); m.leave(); await gt(2.5); ok(m.world.interior=="","sortie de la crypte")
func sonde():
	m.bot=true; await neuf(); card_off(); fighting=false; Game.flags["graine"]=true; m.world.trunk_state(); var ss=m.get_world_3d().direct_space_state
	for a in [1,0]:
		m.world.set_age(a,true); await gt(.3); print("== époque ",a)
		for L in [["pont",Vector3(14,0,-72),Vector3(46,0,-94),40.],["pont axe +",Vector3(15.2,0,-79),Vector3(44,0,-94.6),40.],["tronc",Vector3(54,0,94.5),Vector3(98,0,84),30.],["crypte axe",Vector3(0,0,2),Vector3(0,0,-66),-292.],["crypte x=4",Vector3(4,0,2),Vector3(4,0,-66),-292.],["crypte x=7",Vector3(7,0,2),Vector3(7,0,-66),-292.]]:
			var s:String="  "+str(L[0])+" : "; var n:=int((L[2]-L[1]).length()/2.)
			for i in n+1: var p:Vector3=L[1].lerp(L[2],float(i)/n); p.y=L[3]; var r:=PhysicsRayQueryParameters3D.create(p,p-Vector3(0,60,0),1); var h=ss.intersect_ray(r); s+="%.1f "%(h.position.y if h else -999.)
			print(s)
	m.world.set_age(0,true); await gt(.3)
	for P in [Vector3(50,0,95.1),Vector3(51.8,0,94.7),Vector3(53,0,94.4),Vector3(54,0,94.2)]:
		var y:=30.; var h=ss.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(P.x,40,P.z),Vector3(P.x,-10,P.z),1)); P.y=h.position.y if h else 0.; var q:=PhysicsShapeQueryParameters3D.new(); var c:=SphereShape3D.new(); c.radius=1.4; q.shape=c; q.transform.origin=P+Vector3(0,1.2,0); q.collision_mask=1; var t:=[]
		for k in ss.intersect_shape(q,12): t.append(str(k.collider.name)+"/"+str(k.collider.get_parent().name)+" "+str((k.collider as Node3D).global_position.snapped(Vector3.ONE*.1)))
		var h2=ss.intersect_ray(PhysicsRayQueryParameters3D.create(P+Vector3(-1.0,.35,.24),P+Vector3(1.2,.35,-.27),1)); print("   devant à .35 m : ",str(h2.collider.get_parent().name)+str(h2.position)+str(h2.normal) if h2 else "rien")
		print(P," sol monde ",m.world.height(P.x,P.z)," : ",t)
func finale():
	m.bot=true; seed(3); await neuf(); card_off(); fin_=int(args[1]) if args.size()>1 else 1; for k in ["m1","m2","m3a","m3b","m3c","m4"]: Game.quests[k]={"s":0,"n":0,"done":true}
	Game.start("m5"); Game.advance("m5",1); Game.level=8; Game.gain_xp(1); Game.stats={"vig":8,"esp":7,"pui":10,"agi":4}; for s in ["ralentir","stase","eclair"]: Game.learn(s)
	Game.hp=Game.max_hp(); Game.mp=Game.max_mp(); m._refresh(); await walk(-110,-64.5); await use("Franchir le portail"); await gt(4.5); ok(m.world.interior=="arena","dans l'arène"); await chat(); ok(m.boss_on,"combat lancé"); await gt(3.); m.bossn.hp=1.; m.bossn.inv=false; m.bossn.phase=3; await gt(8.)
	print("après le coup : vivant ",m.bossn.alive if is_instance_valid(m.bossn) else "libéré"," état ",m.state," dlg ",m.ui.dlg!=null," boss_on ",m.boss_on)
	for i in 10: print("  t+",i," état ",m.state," dlg ",m.ui.dlg!=null," menu ",m.ui.menu!=null); if m.ui.dlg: break
	await gt(4.); await chat(); print(" après choix : ",m.state," ",Game.flags.keys()); await gt(4.); print(" ",m.state," menu ",m.ui.menu!=null," ",Game.flag("fin%d"%fin_))
func ph(n:String,x:float,z:float,look_x:float,look_z:float,a:int,h:float,pit:=-.1): # photo en jeu
	if m.world.age!=a: m.world.set_age(a,true)
	m.world.tod=h; m.world.sky_tick=0.; m.player.teleport(m.world.ground(x,z,.1) if m.world.interior=="" else Vector3(x,-299.9,z)); var d:=Vector2(look_x-x,look_z-z); m.player.yaw=atan2(-d.x,-d.y); m.player.face=m.player.yaw+PI; m.player.pitch=pit; m._refresh(); m.ui.bq=[]; await w(.5); m.ui.bq=[]; m.ui.hud_.toasts=[]; await w(.1); await pic(n)
func lieux1():
	m.bot=true; await neuf(); card_off(); Game.flags["graine"]=true; Game.quests.m1.done=true; Game.tracked=""; m.enemies.clear()
	await ph("l1",6,-70,30,-85,1,17.8); await ph("l2",116,-136,132,-150,1,10.); await ph("l3",124,-145,146,-166,0,15.,-.02); await ph("l4",-148,112,-150,140,0,19.4); await ph("l5",-90,-168,-84,-190,0,9.); await ph("l6",48,95.6,70,90,0,16.5)
func lieux2():
	m.bot=true; await neuf("f"); card_off(); Game.quests.m1.done=true; Game.tracked=""; m.enemies.clear()
	await ph("k1",-12,82,-14,100,1,21.3); await ph("k2",-8,84,-24,100,0,7.4); m.world.interior="crypt"; m._clear(); await ph("k3",0,1,0,-20,0,12.); await ph("k4",0,-33,0,-60,1,12.); await ph("k5",0,-52,0,-66,0,12.); m.world.interior="arena"; await ph("k6",700,17,700,0,0,12.)
func face_(e:Node3D,d:float,hgt:float,n:String): # portrait d'une créature
	var cam:=Camera3D.new(); add_child(cam); cam.fov=40; var f:=Vector3(sin(e.model.rotation.y+.45),0,cos(e.model.rotation.y+.45)); cam.global_position=e.global_position+f*d+Vector3(0,hgt*.8,0); cam.look_at(e.global_position+Vector3(0,hgt*.55,0)); cam.current=true; m.ui.hud_.visible=false; await w(.2); await pic(n); cam.queue_free(); m.player.cam.current=true
func faune(L:Array):
	m.bot=true; await neuf(); card_off(); m.world.tod=10.; m._clear(); await go(-10,96,0.)
	for q in L:
		m._clear(); var e:=m.spawn(q,m.world.ground(-10,90,.1),m.world.age,"t"); e.aggro=false; m.spawn_t=99.; await w(.4); await face_(e,e.def.h*1.75,e.def.h,"f_"+q)
func faune1(): await faune(["goule","goule_f","squelette","cultiste","loup","spectre"])
func faune2(): await faune(["brute","golem","gardien","roi_os","boss"]); await onde()
func onde():
	m._clear(); Game.quests.m1.done=true; m.spawn_t=99.; m.world.set_age(0,true); await go(-6,84,.3); m.world.tod=16.; m.press("shift"); await w(.55); await pic("f_onde")
func ecrans():
	m.bot=true; await neuf("f"); card_off(); m.enemies.clear(); await w(.3)
	m.ui.rest(); await w(.6); await pic("e_repos"); m.ui.death(); await w(.6); await pic("e_mort"); m.ui.epilogue(1,1); await w(.6); await pic("e_fin1"); m.ui.epilogue(2,99); await w(.6); await pic("e_fin2")
	m.ui.set_menu(null); m.world.interior="arena"; m._clear(); m.player.teleport(Vector3(700,-299.9,10)); m.player.yaw=0.; m._refresh(); await w(.3); var e:=m.spawn("boss",Vector3(700,-300,2),0,"t"); e.aggro=true; m.spawn_t=99.; await w(1.2); m.ui.bq=[]; await pic("e_boss1"); await w(2.2); await pic("e_boss2")
# ------------------------------------------------ doigts simulés (évènements d'écran bruts, en pixels de fenêtre)
func doigt(i:int,p:Vector2,bas:bool): var e:=InputEventScreenTouch.new(); e.index=i; e.position=get_viewport().get_final_transform()*p; e.pressed=bas; Input.parse_input_event(e)
func glisse(i:int,p:Vector2,r:Vector2): var e:=InputEventScreenDrag.new(); e.index=i; e.position=get_viewport().get_final_transform()*p; e.relative=get_viewport().get_final_transform().basis_xform(r); Input.parse_input_event(e)
func tape(p:Vector2,i:=0): doigt(i,p,true); await w(.12); doigt(i,p,false); await w(.12)
func bou(k:String)->Vector2: return m.ui.hud_.buttons()[k][0]
func boutons_ui(n:Node,out:=[])->Array:
	if n is Button and n.is_visible_in_tree() and not n.disabled: out.append(n)
	for c in n.get_children(): boutons_ui(c,out)
	return out
func trouve(t:String)->Button:
	for b in boutons_ui(m.ui.root): if t in b.text: return b
	return null
func tape_ui(t:String)->bool:
	var b:=trouve(t)
	if b==null: return false
	await tape(b.get_global_rect().get_center()); await w(.2); return true
func tactile():
	m.bot=false; await neuf(); card_off(); m._clear(); m.spawn_t=999.; Game.quests.m1.done=true; await go(-40,60,0.); m.state="jeu"; print("fenêtre ",get_window().size," virtuel ",get_viewport().get_visible_rect().size)
	var P:=m.player; var a:=P.global_position; var y:=P.yaw; var j:=Vector2(260,900)
	doigt(0,j,true); await w(.05); glisse(0,j+Vector2(0,-110),Vector2(0,-110)); await w(1.); ok(P.global_position.distance_to(a)>2.,"un doigt : le héros avance (%.1f m)"%P.global_position.distance_to(a))
	var c:=Vector2(1150,520); doigt(1,c,true); for i in 10: glisse(1,c+Vector2(18*(i+1),0),Vector2(18,0)); await get_tree().process_frame
	await w(.1); a=P.global_position; await w(.5); ok(absf(P.yaw-y)>.15 and P.global_position.distance_to(a)>.8,"deux doigts : caméra (%.2f rad) et marche en même temps"%absf(P.yaw-y))
	doigt(2,bou("attack"),true); await w(.15); ok(P.act!="","trois doigts : attaque pendant la marche ("+P.act+")"); doigt(2,bou("attack"),false); doigt(1,c,false); doigt(0,j,false); await w(1.2); a=P.global_position; await w(.5); ok(P.global_position.distance_to(a)<.05,"doigts levés : arrêt net")
	var mn:=Game.mp; await tape(bou("s1")); await w(.3); ok(Game.mp<mn or P.act=="cast","sort 1 au doigt"); await w(1.5)
	await tape(bou("menu")); await w(.4); ok(m.ui.menu_on() and m.state=="menu","menu ouvert et resté ouvert")
	for t in ["Talents","Grimoire","Journal","Carte","Bestiaire","Options","Sac"]: ok(await tape_ui(t) and m.ui.menu_on(),"onglet "+t)
	m.notification(NOTIFICATION_WM_GO_BACK_REQUEST); await w(.3); ok(not m.ui.menu_on() and m.state=="jeu","retour Android ferme le menu")
	doigt(0,j,true); glisse(0,j+Vector2(0,-110),Vector2(0,-110)); await w(.3); doigt(1,bou("menu"),true); await w(.1); doigt(1,bou("menu"),false); await w(.3); doigt(0,j,false); m.notification(NOTIFICATION_WM_GO_BACK_REQUEST); await w(.4); a=P.global_position; await w(.5); ok(P.global_position.distance_to(a)<.05 and m.state=="jeu","pas de joystick fantôme après le menu")
	m.notification(NOTIFICATION_WM_GO_BACK_REQUEST); await w(.3); ok(m.ui.menu_on(),"retour Android en jeu ouvre le menu"); m.notification(NOTIFICATION_WM_GO_BACK_REQUEST); await w(.3)
	var n:Node3D=m.npcs[0]; await go(n.global_position.x,n.global_position.z+1.6,0.); m._refresh(); await w(.6); ok(m.ui.hud_.buttons().has("use"),"bouton d'action près d'un habitant"); if m.ui.hud_.buttons().has("use"): await tape(bou("use")); await w(.4)
	ok(m.state=="dlg","dialogue ouvert au doigt"); var k:=0
	while m.state=="dlg" and k<30:
		k+=1; var L_:=boutons_ui(m.ui.root); var ou:=Vector2(960,900)
		if L_.size()>0: ou=L_[-1].get_global_rect().get_center()
		await tape(ou)
	ok(m.state!="dlg","dialogue terminé au doigt en %d touches"%k); m.ui.set_menu(null); card_off(); m.state="jeu"; await w(.3)
	var f:=Game.path(Game.slot); DirAccess.remove_absolute(f); m.notification(NOTIFICATION_APPLICATION_PAUSED); ok(FileAccess.file_exists(f),"mise en pause : partie sauvegardée")
	print("BILAN ",log_.size()," échec(s) ",log_)
func icones()->Array: return boutons_ui(m.ui.menu).filter(func(b): return b.text=="" and b.icon!=null)
func tape_ic(i:int): await tape(icones()[i].get_global_rect().get_center()); await w(.2)
func services():
	m.bot=false; await neuf(); card_off(); m._clear(); m.spawn_t=999.; Game.quests.m1.done=true; await go(-10,88,0.); m.state="jeu"; var G:=Game; G.gold=5000
	for who in DB.SHOP:
		m.ui.sel=null; m.ui.shop(who); await w(.2); var n:=icones().size(); var o:=G.gold; await tape_ic(0); var avant:=G.bag.size(); var q0:=G.count(DB.SHOP[who][0]); ok(await tape_ui("Acheter  (") and G.gold<o and (G.bag.size()>avant or G.count(DB.SHOP[who][0])>q0),"achat chez %s (%d articles, %d or dépensés)"%[who,n,o-G.gold])
	await tape_ui("Vendre"); o_=G.gold; await tape_ic(0); ok(await tape_ui("Vendre  (") and G.gold>o_,"vente (+%d or)"%(G.gold-o_)); await tape_ui("Partir"); ok(m.state=="jeu" and not m.ui.menu_on(),"sortie de la boutique")
	G.add("fer",9,true); var d0:=G.power() if G.has_method("power") else 0.; m.ui.forge(); await w(.2); ok(await tape_ui("Renforcer") and int(G.equip["arme"].get("up",0))==1,"forge : bâton +1"); await tape_ui("Terminer")
	for r in DB.RECIPES: for k in r[2]: G.add(k,r[2][k],true)
	m.ui.alchemy(); await w(.2); var c0:=G.count(DB.RECIPES[0][0]); ok(await tape_ui("Préparer") and G.count(DB.RECIPES[0][0])>c0,"alchimie : "+DB.ITEMS[DB.RECIPES[0][0]].n); await tape_ui("Terminer")
	G.add("baton4" if DB.ITEMS.has("baton4") else "baton2",1,true,2); await tape(bou("menu")); await w(.3); await tape_ui("Sac"); var trouvé:=false
	for i in icones().size():
		await tape_ic(i); if trouve("Équiper"): trouvé=true; break
	ok(trouvé and await tape_ui("Équiper") and m.player.wid==G.equip.arme.id,"équipement changé et visible en main ("+str(G.equip.arme.id)+")")
	G.hp=20.; for i in icones().size():
		await tape_ic(i); if trouve("Utiliser"): break
	var h0:=G.hp; await tape_ui("Utiliser"); await w(.5); ok(G.hp>h0,"potion depuis le sac (%d -> %d PV)"%[h0,G.hp])
	G.pts=30; await tape_ui("Talents"); await w(.3); var pt:=G.pts; for k in 14:
		var L_:=boutons_ui(m.ui.menu).filter(func(b): return b.get_global_rect().position.y>260. and b.text!="Fermer")
		if L_.size()>0: await tape(L_[k%L_.size()].get_global_rect().get_center())
	ok(G.pts<pt,"talents : %d points dépensés, %d sorts connus"%[pt-G.pts,G.known.size() if "known" in G else -1])
	for k in DB.TRAVEL: G.discovered[k]=true
	await tape_ui("Carte"); await w(.3); var a:=m.player.global_position; var nom:=""; for k in DB.TRAVEL: if G.discovered.has(k) and k!="village": nom=DB.TRAVEL[k][0]; break
	ok(await tape_ui(nom),"carte : destination "+nom); await w(1.6); ok(m.state=="jeu" and m.player.global_position.distance_to(a)>30.,"voyage rapide (%d m)"%m.player.global_position.distance_to(a))
	m.ui.rest(); await w(.2); await tape_ui("nuit"); await w(4.); ok(m.state=="jeu" and m.world.is_night() and G.hp>=G.max_hp()-1.,"repos jusqu'à la nuit : PV pleins")
	var e:=m.spawn("goule",m.player.global_position+Vector3(0,.2,2),m.world.age,"t"); e.aggro=true; m.player.inv_t=0.; m.player.phoenix=99.; m.player.hurt(9999.,"physique",Vector3(0,0,1),e); await w(4.); ok(m.state=="mort" and m.ui.menu_on(),"écran de mort"); var o2:=G.gold; ok(await tape_ui("Remonter"),"bouton Remonter le temps"); await w(2.5); ok(m.state=="jeu" and m.player.alive and G.hp>50. and G.gold<=o2,"retour à la vie (%d PV)"%G.hp)
	await go(-40,60,0.); a=m.player.global_position; doigt(0,Vector2(260,900),true); await w(.05); glisse(0,Vector2(260,790),Vector2(0,-110)); await w(.8); doigt(0,Vector2(260,790),false); ok(m.player.global_position.distance_to(a)>1.5,"contrôle rendu après la mort")
	m.save(); var lv:=G.level; var or_:=G.gold; m.title(); await w(1.5); ok(m.state=="titre" and trouve("Continuer")!=null,"écran titre avec Continuer"); await tape_ui("Continuer"); await w(3.); card_off(); ok(m.state=="jeu" and G.gold==or_ and G.level==lv and m.player!=null,"partie rechargée depuis le titre (%d or, niveau %d)"%[G.gold,G.level])
	m.title(); await w(1.2); await tape_ui("Nouvelle partie"); await w(.3); ok(boutons_ui(m.ui.menu).size()>=4,"choix de l'emplacement"); await tape_ui("Emplacement 1"); await w(.4); await tape_ui("Emplacement"); await w(.4); var hb:=boutons_ui(m.ui.menu).filter(func(b): return b.size.y>400.); ok(hb.size()==2,"choix du héros"); if hb.size()==2: await tape(hb[1].get_global_rect().get_center())
	await w(3.); card_off(); ok(m.state=="jeu" and G.sex=="f" if "sex" in G else m.state=="jeu","nouvelle partie avec Maëlys")
	print("BILAN ",log_.size()," échec(s) ",log_)
var o_:=0
