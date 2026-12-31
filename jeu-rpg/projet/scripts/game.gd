extends Node
# État de la partie : personnage, inventaire, quêtes, sauvegardes, réglages
signal changed
signal toast(txt:String,col:Color)
signal banner(titre:String,sous:String)
signal quest_changed
signal leveled
signal action(a:String)
var hero:="m"; var hero_name:="Aël"
var level:=1; var xp:=0; var gold:=25; var pts:=0; var apts:=0
var stats:={"vig":3,"esp":3,"pui":3,"agi":3}
var skills:={}
var spells:=["trait","nova"]
var slots:=["trait","nova","",""]
var bag:=[]                  # {id,q} ou {id,rar,aff,up}
var equip:={"arme":null,"robe":null,"bijou":null}
var quests:={}               # id -> {s:étape, n:compteur, done:bool}
var flags:={}
var bestiary:={}
var tracked:=""
var hp:=100.0; var mp:=60.0; var st:=100.0
var buff:=0.0
var playtime:=0.0; var kills:=0; var deaths:=0; var shifts:=0
var slot:=0
var pos:=Vector3(-110,26,-50); var yaw:=PI; var age:=0; var tod:=9.2
var discovered:={}
var dead_until:={}
var opt:={"q":1,"scale":.75,"sens":1.0,"vol":.9,"mus":.7,"inv":false,"vib":true,"fps":30,"auto":true,"shake":true,"left":1.0}
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS; var f:=FileAccess.open("user://options.json",FileAccess.READ)
	if f:
		var d=JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			for k in d:
				if opt.has(k): opt[k]=int(d[k]) if opt[k] is int else d[k]
func save_opt(): var f:=FileAccess.open("user://options.json",FileAccess.WRITE); f.store_string(JSON.stringify(opt))
func reset(h:String,s:int):
	hero=h; hero_name="Aël" if h=="m" else "Maëlys"; slot=s; level=1; xp=0; gold=25; pts=0; apts=0; stats={"vig":3,"esp":3,"pui":3,"agi":3}; skills={}; spells=["trait","nova"]; slots=["trait","nova","",""]; bag=[]; quests={}; flags={}; bestiary={}; discovered={}; dead_until={}; playtime=0; kills=0; deaths=0; shifts=0; buff=0; age=0; tod=8.6; pos=Vector3(-110,26,-46); yaw=0.
	equip={"arme":{"id":"baton1","rar":0,"aff":{}},"robe":{"id":"robe1","rar":0,"aff":{}},"bijou":null}; add("potion_vie",3,true); add("potion_mana",2,true); hp=max_hp(); mp=max_mp(); st=max_st(); start("m1",true)
# ------------------------------------------------------- statistiques
func stat(k:String)->int:
	var v:int=stats[k]
	for s in equip: var it=equip[s]; if it: v+=int(it.get("aff",{}).get(k,0))+int(DB.ITEMS[it.id].get("b",{}).get(k,0))
	return v
func sk(k:String)->int: return int(skills.get(k,0))
func max_hp()->float: return 80.+stat("vig")*12.+level*9.
func max_mp()->float: return 45.+stat("esp")*8.+level*4.
func max_st()->float: return 90.+stat("agi")*4.
func armor()->float: return stat("vig")*.6+(DB.ITEMS[equip.robe.id].arm+equip.robe.get("up",0)*2. if equip.robe else 0.)
func power()->float: return stat("pui")*3.2+level*1.6+(DB.ITEMS[equip.arme.id].pow+equip.arme.get("up",0)*4. if equip.arme else 0.)
func melee()->float: return DB.ITEMS[equip.arme.id].mel+equip.arme.get("up",0)*3.+stat("agi")*1.6+level if equip.arme else 6.+level
func crit()->float: return .05+stat("agi")*.007+sk("coeur")*.06
func spell_dmg(s:String)->float:
	var d=DB.SPELLS[s]; var m:=1.+power()/50.
	if d.el=="feu": m*=1.+sk("braises")*.12
	if d.el=="glace" or d.el=="foudre": m*=1.+sk("orage")*.10
	if s=="eclair": m*=1.+sk("conduc")*.10
	return d.dmg*m*(1.25 if buff>0 else 1.)
func spell_cd(s:String)->float: return DB.SPELLS[s].cd*(.8 if sk("heures")>0 else 1.)
func gain_xp(n:int):
	xp+=n
	while level<20 and xp>=DB.xp_need(level): xp-=DB.xp_need(level); level+=1; pts+=1; apts+=2; hp=max_hp(); mp=max_mp(); st=max_st(); leveled.emit(); banner.emit("Niveau %d"%level,"1 point de talent et 2 points d'attribut à répartir")
	changed.emit()
# ------------------------------------------------------- inventaire
func count(id:String)->int:
	var n:=0
	for b in bag:
		if b.id==id: n+=int(b.get("q",1))
	return n
func add(id:String,q:=1,quiet:=false,rar:=-1):
	var b=DB.ITEMS[id]
	if b.t in ["arme","robe","bijou"]:
		for i in q:
			var r:=rar if rar>=0 else _roll(); var it:={"id":id,"rar":r,"aff":{}}
			for k in r: var s=["vig","esp","pui","agi"].pick_random(); it.aff[s]=int(it.aff.get(s,0))+1+randi()%2+level/6
			bag.append(it)
			if not quiet: toast.emit(b.n,DB.RAR[r][1])
	else:
		var f=null
		for x in bag: if x.id==id: f=x
		if f: f.q=int(f.q)+q
		else: bag.append({"id":id,"q":q})
		if not quiet: toast.emit(b.n+(" ×%d"%q if q>1 else ""),Color(1.,.86,.5) if b.t=="quete" else Color(.95,.93,.86))
	event("item",id); changed.emit()
func _roll()->int: var r:=randf()+level*.006; return 3 if r>.985 else 2 if r>.90 else 1 if r>.62 else 0
func take(id:String,q:=1)->bool:
	if count(id)<q: return false
	for x in bag:
		if x.id==id:
			x.q=int(x.q)-q
			if x.q<=0: bag.erase(x)
			break
	changed.emit(); return true
func add_gold(n:int):
	gold+=n; changed.emit()
	if n>0: toast.emit("%d pièces d'or"%n,Color(1.,.8,.3))
func equip_item(it):
	var t=DB.ITEMS[it.id].t; var old=equip[t]; bag.erase(it); equip[t]=it; if old: bag.append(old)
	hp=minf(hp,max_hp()); mp=minf(mp,max_mp()); changed.emit(); action.emit("equip")
func value(it)->int: return int(DB.ITEMS[it.id].get("p",0)*(1.+it.get("rar",0)*.6+it.get("up",0)*.5))
func use(id:String)->bool:
	var f=DB.ITEMS[id].fx
	if f.has("hp") and hp>=max_hp() and not f.has("mp"): return false
	if not take(id): return false
	hp=minf(max_hp(),hp+f.get("hp",0)); mp=minf(max_mp(),mp+f.get("mp",0)); if f.has("buff"): buff=f.buff
	if f.has("cd"): action.emit("cdreset")
	action.emit("boire"); changed.emit(); return true
func learn(s:String):
	if spells.has(s): return
	spells.append(s)
	for i in 4:
		if slots[i]=="":
			slots[i]=s
			break
	banner.emit(DB.SPELLS[s].n,"Nouveau sort appris"); changed.emit()
func buy_skill(b:int,i:int)->bool:
	var s=DB.TREE[b][2][i]; if pts<1 or sk(s[0])>=s[2] or not skill_open(b,i): return false
	pts-=1; skills[s[0]]=sk(s[0])+1
	if s[0].begins_with("u_"): learn(s[0].substr(2))
	changed.emit(); return true
func skill_open(b:int,i:int)->bool: return i==0 or sk(DB.TREE[b][2][i-1][0])>0
# ------------------------------------------------------- quêtes
func flag(n:String)->bool: return flags.get(n,false)
func stage(q:String)->int: return -1 if not quests.has(q) or quests[q].done else int(quests[q].s)
func done(q:String)->bool: return quests.has(q) and quests[q].done
func start(q:String,quiet:=false):
	if quests.has(q): return
	quests[q]={"s":0,"n":0,"done":false}; if tracked=="" or DB.QUESTS[q].get("main",false): tracked=q
	if not quiet: banner.emit(DB.QUESTS[q].t,"Nouvelle quête" if not DB.QUESTS[q].get("main",false) else "Quête principale")
	quest_changed.emit(); _recheck(q)
func advance(q:String,s:int):
	if not quests.has(q): start(q,true)
	if quests[q].done or quests[q].s>=s: return
	quests[q].s=s; quests[q].n=0; toast.emit("Objectif : "+DB.QUESTS[q].st[s][0],Color(.75,.9,1.)); quest_changed.emit(); _recheck(q)
func finish(q:String):
	if not quests.has(q) or quests[q].done: return
	quests[q].done=true; var d=DB.QUESTS[q]; banner.emit(d.t,"Quête accomplie"); if d.or>0: add_gold(d.or)
	if d.xp>0: gain_xp(d.xp)
	if tracked==q:
		tracked=""
		for k in quests:
			if not quests[k].done and (tracked=="" or DB.QUESTS[k].get("main",false)): tracked=k
	quest_changed.emit()
	if done("m3a") and done("m3b") and done("m3c") and not quests.has("m4"): start("m4")
	action.emit("save")
func _recheck(q:String):
	if q=="s2" and stage("s2")==0:
		quests.s2.n=mini(5,count("chelidoine"))
		if quests.s2.n>=5: advance("s2",1)
	if q=="s5" and stage("s5")==0 and flag("dead_gardien"): advance("s5",1)
	if q=="s3" and stage("s3")==0 and count("marteau")>0: advance("s3",1)
	if q=="m3a" and stage("m3a")==2 and flag("dead_brute"): advance("m3a",3)
func event(ev:String,arg:String):
	match ev:
		"kill":
			kills+=1; bestiary[arg]=int(bestiary.get(arg,0))+1
			if arg=="loup" and stage("s1")==0:
				quests.s1.n+=1; quest_changed.emit()
				if quests.s1.n>=6: advance("s1",1)
			if arg in ["brute","golem","gardien","roi_os"]: flags["dead_"+arg]=true
			if arg=="brute" and quests.has("m3a"): advance("m3a",3)
			if arg=="roi_os": advance("m3b",3)
			if arg=="gardien" and stage("s5")==0: advance("s5",1)
			if arg.begins_with("goule") and stage("m1")==1:
				quests.m1.n+=1
				if quests.m1.n>=2: advance("m1",2)
		"item":
			if arg=="chelidoine" and stage("s2")==0:
				quests.s2.n=mini(5,count("chelidoine")); quest_changed.emit()
				if quests.s2.n>=5: advance("s2",1)
			if arg=="aube":
				finish("m3a"); learn("rembobiner")
			if arg=="zenith": finish("m3b")
			if arg=="crepuscule": finish("m3c")
			if arg=="marteau" and quests.has("s3"): advance("s3",1)
		"age": if arg=="1" and stage("m1")==3: advance("m1",4)
		"zone":
			if arg=="gorge" and stage("m3a")==0: advance("m3a",1)
			if arg=="cour" and quests.has("m3a") and stage("m3a")<2: advance("m3a",2)
			if arg=="crypte" and quests.has("m3b"): advance("m3b",1)
			if arg=="edran" and quests.has("m3b"): advance("m3b",2)
			if arg=="ilot" and quests.has("m3c"): advance("m3c",3)
func act(a:String):
	var p:=a.split(":")
	match p[0]:
		"q":
			if p[2]=="0": start(p[1])
			else: advance(p[1],int(p[2]))
		"flag": flags[p[1]]=true
		"orv2": finish("m1"); learn("ralentir"); start("m2")
		"m3": finish("m2"); start("m3c",true); start("m3b",true); start("m3a"); tracked="m3a"; toast.emit("Trois quêtes ajoutées au journal",Color(.75,.9,1.)); quest_changed.emit()
		"graine": add("graine"); advance("m3c",1); tracked="m3c"
		"lettre": add("lettre"); start("s4")
		"reponse": take("lettre"); add("reponse"); advance("s4",1)
		"reforge":
			for k in ["aube","zenith","crepuscule","montre"]: take(k)
			add("montre2"); finish("m4"); learn("stase"); start("m5"); action.emit("reforge")
		"done":
			match p[1]:
				"s1": add("anneau3",1,false,1)
				"s2": take("chelidoine",5); add("potion_vie2",2); flags["alchimie"]=true
				"s3": take("marteau"); add("fer",3); flags["rabais"]=true
				"s4": take("reponse"); add("anneau2",1,false,2)
				"s5": add("elixir",2); add("robe4",1,false,1)
			finish(p[1])
		_: action.emit(a)
func target()->Array:   # objectif suivi : [Vector2|null, époque]
	if tracked=="" or not quests.has(tracked) or quests[tracked].done: return []
	var s=DB.QUESTS[tracked].st[quests[tracked].s]; return [s[1],s[2]]
# ------------------------------------------------------- sauvegarde
const KEYS:=["hero","hero_name","level","xp","gold","pts","apts","stats","skills","spells","slots","bag","equip","quests","flags","bestiary","tracked","hp","mp","st","playtime","kills","deaths","shifts","yaw","age","tod","discovered"]
func path(s:int)->String: return "user://partie_%d.json"%s
func save_game()->bool:
	var d:={"v":1,"pos":[pos.x,pos.y,pos.z],"date":Time.get_datetime_string_from_system(false,true)}
	for k in KEYS: d[k]=get(k)
	var f:=FileAccess.open(path(slot)+".tmp",FileAccess.WRITE); if f==null: return false
	f.store_string(JSON.stringify(d)); f.close(); return DirAccess.rename_absolute(path(slot)+".tmp",path(slot))==OK
func peek(s:int):
	if not FileAccess.file_exists(path(s)): return null
	var d=JSON.parse_string(FileAccess.get_file_as_string(path(s))); return d if d is Dictionary else null
func load_game(s:int)->bool:
	var d=peek(s); if d==null: return false
	reset(d.get("hero","m"),s)
	for k in KEYS:
		if d.has(k): set(k,int(d[k]) if get(k) is int else d[k])
	pos=Vector3(d.pos[0],d.pos[1],d.pos[2]); for q in quests: quests[q].s=int(quests[q].s); quests[q].n=int(quests[q].n)
	for k in stats: stats[k]=int(stats[k])
	for k in skills: skills[k]=int(skills[k])
	dead_until={}; quest_changed.emit(); changed.emit(); return true
func erase(s:int): if FileAccess.file_exists(path(s)): DirAccess.remove_absolute(path(s))
