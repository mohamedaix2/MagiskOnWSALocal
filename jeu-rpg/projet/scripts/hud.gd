class_name Hud extends Control
# Affichage tête haute et commandes tactiles, dessinés à la main
var ui:UI; var main:Main
var touch:={}; var jo:=Vector2.ZERO; var jp:=Vector2.ZERO; var press_t:={}; var lows:={}
var dmgs:=[]; var toasts:=[]; var ft:Font; var fb:Font; var fi:Font; var t:=0.
var mini:ColorRect; var mm:ShaderMaterial; var hpv:=1.; var hpl:=1.; var disc_cache:={}
const R1:=90.
func _ready():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter=MOUSE_FILTER_IGNORE; ft=ui.f_t; fb=ui.f_b; fi=ui.f_i; mini=ColorRect.new(); mini.size=Vector2(236,236); mini.mouse_filter=MOUSE_FILTER_IGNORE; mm=Mats.shader("minimap",{"map":load("res://ui/map.png")}); mini.material=mm; mini.show_behind_parent=true; add_child(mini)
func buttons()->Dictionary:
	var W:=size.x; var H:=size.y; var a:=Vector2(W-205,H-195); var b:={"attack":[a,R1],"dodge":[Vector2(W-342,H-72),54.],"jump":[Vector2(W-74,H-74),52.],"lock":[Vector2(W-62,H-312),44.],"shift":[Vector2(W-98,H-528),68.],"potion":[Vector2(W-478,H-84),50.],"menu":[Vector2(W-306,54),38.]}
	for i in 4: var g:=deg_to_rad(174.+i*35.5); b["s%d"%i]=[a+Vector2(cos(g),sin(g))*212.,60.]
	if main.near: b["use"]=[Vector2(W-735,H-262),64.]
	return b
func shown()->bool: return main.state=="jeu" and not ui.menu_on()
func _input(ev):
	if main==null or main.player==null: return
	if ev is InputEventScreenTouch:
		if ev.pressed:
			if not shown(): return
			var p:=_p(ev.position); var B:=buttons()
			for k in B: if p.distance_to(B[k][0])<B[k][1]*1.16 or (k=="use" and absf(p.x-B[k][0].x)<230. and absf(p.y-B[k][0].y)<58.): touch[ev.index]=k; press_t[k]=t; main.press(k); return
			if p.x<size.x*.42 and p.y>size.y*.28: touch[ev.index]="joy"; jo=p; jp=p; ui.stick=Vector2.ZERO
			else: touch[ev.index]="cam"
		else:
			if touch.get(ev.index,"")=="joy": ui.stick=Vector2.ZERO
			touch.erase(ev.index)
	elif ev is InputEventScreenDrag:
		var r:String=touch.get(ev.index,"")
		if r=="joy":
			jp=_p(ev.position); var d:=(jp-jo)/112.; ui.stick=d.limit_length(1.); if d.length()>1.35: jo=jp-d.normalized()*151.
		elif r=="cam" or r.begins_with("s") or r=="attack":
			if shown(): main.player.look(_p(ev.relative)*(1. if r=="cam" else .7))
func _p(v:Vector2)->Vector2: return v   # déjà en unités d'écran virtuelles
func release(): touch.clear(); ui.stick=Vector2.ZERO
func _process(dt:float):
	t+=dt; ui.pain=maxf(0.,ui.pain-dt*1.6)
	for d in dmgs: d.t+=dt
	dmgs=dmgs.filter(func(d): return d.t<d.l)
	for k in toasts: k.t+=dt
	toasts=toasts.filter(func(k): return k.t<4.2)
	visible=main!=null and main.player!=null and main.state in ["jeu","cine","dlg"]; mini.visible=main.state=="jeu" and not ui.menu_on()
	if visible: queue_redraw()
	if visible and mini.visible:
		mini.position=Vector2(size.x-262,22); var p:=main.player.global_position; if main.world.interior!="": p=Vector3(-150,0,140) if main.world.interior=="crypt" else Vector3(-110,0,-70)
		mm.set_shader_parameter("c",Vector2((p.x+256.)/512.,(p.z+256.)/512.)); mm.set_shader_parameter("a",main.player.yaw); mm.set_shader_parameter("dark",1. if main.world.interior!="" else 0.); mm.set_shader_parameter("age",main.world.age_blend)
func grad(r:Rect2,a:Color,b:Color): draw_polygon([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)],[a,a,b,b])
func txt(f:Font,p:Vector2,s:String,sz:int,c:Color,al:=HORIZONTAL_ALIGNMENT_LEFT,w:=-1.):
	draw_string_outline(f,p,s,al,w,sz,maxi(4,sz/5),Color(0,0,0,.55*c.a)); draw_string(f,p,s,al,w,sz,c)
func bar(p:Vector2,w:float,h:float,k:float,a:Color,b:Color,ghost:=0.):
	draw_rect(Rect2(p-Vector2(3,3),Vector2(w+6,h+6)),Color(0,0,0,.62)); draw_rect(Rect2(p-Vector2(3,3),Vector2(w+6,h+6)),Color(.85,.68,.38,.55),false,1.5)
	if ghost>k: draw_rect(Rect2(p,Vector2(w*ghost,h)),Color(1,.9,.6,.55))
	if k>0.: grad(Rect2(p,Vector2(w*clampf(k,0,1),h)),a,b); draw_rect(Rect2(p,Vector2(w*clampf(k,0,1),h*.32)),Color(1,1,1,.16))
func proj(p:Vector3)->Vector2: var c:=get_viewport().get_camera_3d(); return c.unproject_position(p)*(size/Vector2(get_viewport().get_visible_rect().size)) if not c.is_position_behind(p) else Vector2(-9999,0)
func _draw():
	var W:=size.x; var H:=size.y; var g:=Game; var pl:=main.player
	# voiles d'état
	var lowhp:=clampf(1.-g.hp/g.max_hp()*3.,0,1)*(.55+.25*sin(t*5.)); var pn:=maxf(ui.pain*.75,lowhp)
	if pn>.01: _vig(Color(.55,.0,.0,pn*.8))
	if main.slow_t>0.: _vig(Color(.75,.52,.12,.42*clampf(main.slow_t,0,1)))
	if ui.age_f>0.: _vig(Color(1.,.8,.4,ui.age_f*.6) if main.world.age==1 else Color(.35,.2,.7,ui.age_f*.6)); ui.age_f-=get_process_delta_time()*.8
	if main.state!="jeu" or ui.menu_on(): _numbers(); return
	# repères ennemis
	for e in main.enemies:
		if e.alive and e.visible and not e.boss() and (e.show_t>0. or e==pl.aim or e==pl.lock):
			var p:=proj(e.global_position+Vector3(0,e.def.h+.38,0)); if p.x<-999.: continue
			var ww:=112.; bar(p-Vector2(ww*.5,0),ww,9,e.hp/e.hpm,Color(.95,.3,.2),Color(.55,.05,.05)); txt(fb,p+Vector2(-150,-9),"%s  %d"%[e.def.n,e.lvl],19,Color(.96,.92,.84,.92),1,300)
			var s:="" ; if e.freeze>0.: s="Gelé"
			elif e.stas>0.: s="Figé"
			elif e.stun>0.: s="Étourdi"
			elif e.burn_t>0.: s="En feu"
			elif e.chill>0.: s="Ralenti"
			if s!="": txt(fi,p+Vector2(-150,30),s,18,Color(.75,.9,1.),1,300)
	var tg:=pl.lock if pl.lock else pl.aim
	if tg and is_instance_valid(tg): var p:=proj(tg.global_position+Vector3(0,tg.mid(),0)); if p.x>-999.: var c:=Color(1.,.35,.25,.95) if pl.lock else Color(1.,.9,.65,.6); var r:=34.+3.*sin(t*4.); for i in 4: draw_arc(p,r,i*PI/2+.35+t*.5,i*PI/2+1.2+t*.5,8,c,3.,true)
	_quest(W,H); _numbers()
	# héros
	draw_circle(Vector2(82,82),56,Color(0,0,0,.6)); draw_texture_rect(ui.tx("portrait_"+g.hero),Rect2(32,32,100,100),false); draw_arc(Vector2(82,82),55,0,TAU,48,Color(.25,.2,.12),7.,true); draw_arc(Vector2(82,82),55,-PI/2,-PI/2+TAU*float(g.xp)/DB.xp_need(g.level),48,Color(1.,.8,.35),6.,true); draw_circle(Vector2(122,122),21,Color(.08,.07,.1)); draw_arc(Vector2(122,122),21,0,TAU,24,Color(1.,.8,.4),2.5,true); txt(fb,Vector2(102,131),str(g.level),24,Color(1.,.92,.7),1,40)
	var k:=g.hp/g.max_hp(); hpl=maxf(k,move_toward(hpl,k,get_process_delta_time()*.35)); bar(Vector2(158,42),380,26,k,Color(.93,.25,.2),Color(.52,.03,.05),hpl); bar(Vector2(158,80),310,18,g.mp/g.max_mp(),Color(.35,.65,1.),Color(.06,.16,.6)); bar(Vector2(158,110),250,9,g.st/g.max_st(),Color(.98,.85,.4),Color(.6,.42,.08)); txt(fb,Vector2(168,62),"%d / %d"%[ceil(g.hp),g.max_hp()],20,Color(1,1,1,.95)); txt(fb,Vector2(168,95),"%d"%g.mp,16,Color(1,1,1,.9))
	if _bad("mp"): draw_rect(Rect2(155,77,316,24),Color(1,.3,.2,.8),false,3)
	if _bad("st"): draw_rect(Rect2(155,107,256,15),Color(1,.3,.2,.8),false,3)
	if g.pts>0 or g.apts>0: draw_circle(Vector2(44,132),12.+sin(t*4.)*2.,Color(1.,.75,.25)); txt(fb,Vector2(34,140),"+",24,Color(.1,.05,0),1,20)
	if g.buff>0.: txt(fi,Vector2(420,120),"Fureur %d s"%g.buff,18,Color(1.,.6,.3))
	# suivi de quête
	if g.tracked!="" and g.quests.has(g.tracked) and not g.quests[g.tracked].done:
		var q=g.quests[g.tracked]; var s=DB.QUESTS[g.tracked].st[q.s]; var o:String=s[0]; if s.size()>3: o+="  (%d/%d)"%[q.n,s[3]]
		var hq:=fb.get_multiline_string_size(o,0,430,20,3).y; draw_polygon([Vector2(0,166),Vector2(300,166),Vector2(520,166),Vector2(520,216+hq),Vector2(300,216+hq),Vector2(0,216+hq)],[Color(0,0,0,.5),Color(0,0,0,.42),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,.42),Color(0,0,0,.5)]); txt(ft,Vector2(34,196),DB.QUESTS[g.tracked].t,22,Color(1.,.83,.5)); draw_multiline_string_outline(fb,Vector2(34,224),o,0,430,20,3,4,Color(0,0,0,.6)); draw_multiline_string(fb,Vector2(34,224),o,0,430,20,3,Color(.95,.93,.88))
	# boussole
	var mc:=Vector2(W-144,140); draw_arc(mc,118,0,TAU,64,Color(.08,.06,.04,.9),9.,true); draw_arc(mc,118,0,TAU,64,Color(.86,.67,.36),3.,true)
	for i in 4: var a:=pl.yaw+i*PI/2-PI/2; txt(fb,mc+Vector2(cos(a),sin(a))*117+Vector2(-15,8),["N","E","S","O"][i],22,Color(1.,.9,.65) if i==0 else Color(.85,.82,.75),1,30)
	if main.world.interior=="":
		for n in main.npcs: if n.visible: _dot(mc,n.global_position,Color(.55,.9,1.),5.)
		for e in main.enemies: if e.alive and e.visible and e.aggro: _dot(mc,e.global_position,Color(1.,.25,.2),5.)
		var tq:=g.target(); if tq.size()>0 and tq[0]!=null: _dot(mc,Vector3(tq[0].x,0,tq[0].y),Color(1.,.8,.25),9.,true)
	draw_colored_polygon([mc+Vector2(0,-11),mc+Vector2(8,9),mc+Vector2(0,4),mc+Vector2(-8,9)],Color(1,1,1)); var hh:=int(main.world.tod); txt(fb,Vector2(W-300,290),("Le Passé" if main.world.age==1 else "Le Présent")+"  ·  %d h %02d"%[hh,int((main.world.tod-hh)*60)],21,Color(1.,.88,.58) if main.world.age==1 else Color(.88,.86,1.),1,312)
	_boss(W); _toasts(W,H); _controls(W,H)
	if g.opt.get("dbg",false): txt(fb,Vector2(W*.5-100,H-12),"%d i/s  %.2f"%[Engine.get_frames_per_second(),g.opt.scale],18,Color(1,1,1,.7))
func _bad(k:String)->bool: return t-lows.get(k,-9.)<.35
func _vig(c:Color):
	var W:=size.x; var H:=size.y; var z:=Color(c,0); var m:=H*.34; draw_polygon([Vector2.ZERO,Vector2(W,0),Vector2(W-m,m),Vector2(m,m)],[c,c,z,z]); draw_polygon([Vector2(0,H),Vector2(W,H),Vector2(W-m,H-m),Vector2(m,H-m)],[c,c,z,z]); draw_polygon([Vector2.ZERO,Vector2(0,H),Vector2(m,H-m),Vector2(m,m)],[c,c,z,z]); draw_polygon([Vector2(W,0),Vector2(W,H),Vector2(W-m,H-m),Vector2(W-m,m)],[c,c,z,z])
func _dot(mc:Vector2,p:Vector3,c:Color,r:float,edge:=false):
	var v:=Vector2(p.x-main.player.global_position.x,p.z-main.player.global_position.z).rotated(main.player.yaw)*(118./62.); if v.length()>104.: if not edge: return
	if v.length()>104.: v=v.normalized()*108.
	if edge: var q:=mc+v; draw_colored_polygon([q+Vector2(0,-r-2),q+Vector2(r,0),q+Vector2(0,r+2),q+Vector2(-r,0)],Color(.1,.05,0)); draw_colored_polygon([q+Vector2(0,-r+1),q+Vector2(r-3,0),q+Vector2(0,r-1),q+Vector2(-r+3,0)],c)
	else: draw_circle(mc+v,r+1.5,Color(0,0,0,.6)); draw_circle(mc+v,r,c)
func _quest(W:float,H:float):
	var tq:=Game.target(); if tq.size()==0: return
	var p3:Vector3
	if main.world.interior=="crypt":
		var s:=Game.stage("m3b"); if s<0: p3=main.world.marks["crypt:exit"][0][0]
		else: p3=main.world.marks["crypt:shard" if s==3 else "crypt:boss"][0][0]
	elif main.world.interior!="" or tq[0]==null: return
	else: p3=main.world.ground(tq[0].x,tq[0].y,0)
	var d:=main.player.global_position.distance_to(p3); p3.y+=2.6; var wrong:bool=tq[1]>=0 and tq[1]!=main.world.age and main.world.interior==""; var c:=Color(1.,.82,.35); var p:=proj(p3); var m:=90.; var cam:=get_viewport().get_camera_3d(); var off:=p.x<m or p.x>W-m or p.y<m or p.y>H-m
	if off:
		var l:=cam.global_transform.affine_inverse()*p3; var v:=Vector2(l.x,-l.y); if l.z>0.: v.y=absf(v.y)+absf(l.x)*.2+.01
		if d<6.: return
		v=v.normalized(); var cc:=Vector2(W*.5,H*.46); p=cc+Vector2(v.x*W*.36,v.y*H*.33); draw_colored_polygon([p+v*30,p+v.orthogonal()*11+v*14,p-v.orthogonal()*11+v*14],c)
	elif d<4.: return
	var a:=.9 if d>12. else clampf((d-4.)/8.,0,1)*.9; var r:=13.+sin(t*3.)*1.5; draw_colored_polygon([p+Vector2(0,-r-4),p+Vector2(r+2,0),p+Vector2(0,r+4),p+Vector2(-r-2,0)],Color(.08,.05,.02,a)); draw_colored_polygon([p+Vector2(0,-r+1),p+Vector2(r-3,0),p+Vector2(0,r-1),p+Vector2(-r+3,0)],Color(c,a)); txt(fb,p+Vector2(-100,r+26),"%d m"%d,20,Color(1,.95,.8,a),1,200)
	if wrong: txt(fi,p+Vector2(-150,r+48),"dans le Passé" if tq[1]==1 else "au Présent",19,Color(1.,.8,.45,a) if tq[1]==1 else Color(.75,.7,1.,a),1,300)
func _numbers():
	for d in dmgs:
		var p:=proj(d.p+Vector3(0,d.t*1.3,0)); if p.x<-999.: continue
		var k:float=d.t/d.l; var a:=clampf((1.-k)*2.2,0,1); var sz:=int(d.s*(1.+.5*maxf(0.,.18-d.t)*5.)); txt(fb,p+Vector2(-150+d.dx*k,0),d.txt,sz,Color(d.c,a),1,300)
func _boss(W:float):
	var b:Enemy=ui.boss; if b==null or not is_instance_valid(b) or not b.alive: return
	var w:=780.; var x:=W*.5-w*.5; txt(ft,Vector2(x,56),b.def.n,28,Color(1.,.88,.65),1,w); bar(Vector2(x,72),w,20,b.hp/b.hpm,Color(.85,.2,.25) if not b.inv else Color(.6,.5,.75),Color(.4,.02,.1) if not b.inv else Color(.25,.2,.4))
	if b.type=="boss": for q in [.33,.66]: draw_line(Vector2(x+w*q,70),Vector2(x+w*q,94),Color(1,.9,.6),2.)
	if b.inv: txt(fi,Vector2(x,122),"Il s'est ancré dans "+("le Passé" if b.age==1 else "le Présent")+" : rejoins-le !",24,Color(1.,.82,.45),1,w)
func _toasts(W:float,_H:float):
	var y:=344.
	for k in toasts: var a:=clampf(k.t*5.,0,1)*clampf((4.2-k.t)*2.,0,1); txt(fb,Vector2(W-640+(1.-a)*40.,y),k.txt,22,Color(k.c,a),2,610); y+=32.
func _btn(c:Vector2,r:float,k:String,ic:Texture2D,cd:=0.,on:=true,col:=Color(.86,.67,.36)):
	var pr:=clampf(1.-(t-press_t.get(k,-9.))*5.,0,1); var rr:=r*(1.-pr*.08); draw_circle(c,rr,Color(.04,.035,.06,.52+.25*pr))
	if ic: var s:=rr*1.52; draw_texture_rect(ic,Rect2(c-Vector2(s,s)*.5,Vector2(s,s)),false,Color(1,1,1,.96) if on else Color(.5,.5,.55,.5))
	if cd>0.: var P:=PackedVector2Array([c]); var n:=28; for i in n+1: var a:=-PI/2-TAU*cd*float(i)/n; P.append(c+Vector2(cos(a),sin(a))*rr*.97)
	if cd>0.: _pie(c,rr*.97,cd)
	draw_arc(c,rr,0,TAU,40,Color(0,0,0,.6),5.,true); draw_arc(c,rr,0,TAU,40,Color(col,.55+.45*pr) if on else Color(.4,.38,.36,.5),2.6,true)
	if _bad(k): draw_arc(c,rr+4,0,TAU,40,Color(1.,.3,.2,.9),3.,true)
func _pie(c:Vector2,r:float,k:float):
	k=clampf(k,.002,.998); var P:=PackedVector2Array([c]); var n:=int(6+26*k)
	for i in n+1: var a:=-PI/2-TAU*k*float(i)/n; P.append(c+Vector2(cos(a),sin(a))*r)
	draw_colored_polygon(P,Color(0,0,0,.62))
func _controls(W:float,H:float):
	var pl:=main.player; var B:=buttons(); _btn(B.attack[0],B.attack[1],"attack",ui.tx("a_attaque")); _btn(B.dodge[0],B.dodge[1],"dodge",ui.tx("a_esquive"),0.,Game.st>=16.); _btn(B.jump[0],B.jump[1],"jump",ui.tx("a_saut")); _btn(B.lock[0],B.lock[1],"lock",ui.tx("a_cible"),0.,true,Color(1.,.35,.25) if pl.lock else Color(.86,.67,.36)); _btn(B.menu[0],B.menu[1],"menu",ui.tx("a_menu"))
	var np:=Game.count("potion_vie")+Game.count("potion_vie2"); _btn(B.potion[0],B.potion[1],"potion",ui.item_tx("potion_vie"),clampf(pl.pot_cd/1.2,0,1),np>0); txt(fb,B.potion[0]+Vector2(14,46),str(np),24,Color(1,1,1),1,40)
	if main.can_shift(): var c:Vector2=B.shift[0]; draw_circle(c,B.shift[1]+6.+sin(t*2.)*2.,Color(1.,.8,.4,.14) if main.world.age==0 else Color(.5,.4,1.,.16)); _btn(c,B.shift[1],"shift",ui.tx("a_epoque"),clampf(pl.shift_cd/2.2,0,1),true,Color(1.,.82,.45) if main.world.age==0 else Color(.68,.60,1.)); txt(fb,c+Vector2(-80,-80),"Passé" if main.world.age==0 else "Présent",20,Color(1.,.85,.5) if main.world.age==0 else Color(.78,.72,1.),1,160)
	for i in 4:
		var q=B["s%d"%i]; var id:String=Game.slots[i]
		if id=="": _btn(q[0],q[1],"s%d"%i,null,0.,false); continue
		var s=DB.SPELLS[id]; var cd:float=pl.cds.get(id,0.); _btn(q[0],q[1],"s%d"%i,ui.tx("s_"+id),cd/Game.spell_cd(id) if cd>.05 else 0.,Game.mp>=s.mana,DB.EL[s.el])
		if cd>1.: txt(fb,q[0]+Vector2(-40,11),str(ceili(cd)),32,Color(1,1,1),1,80)
		if _bad("cd%d"%i): draw_arc(q[0],q[1]+4,0,TAU,40,Color(1,.3,.2,.9),3.,true)
	if main.near:
		var c:Vector2=B.use[0]; var s:String=main.near.txt; var w:=maxf(300.,fb.get_string_size(s,0,-1,27).x+130.); var r:=Rect2(c-Vector2(w*.5,46),Vector2(w,92)); var sb:StyleBoxFlat=ui.sb_pill; draw_style_box(sb,r); draw_circle(r.position+Vector2(46,46),30,Color(.95,.75,.38,.95)); draw_texture_rect(ui.tx("a_main"),Rect2(r.position+Vector2(22,22),Vector2(48,48)),false,Color(.12,.07,.02)); txt(fb,r.position+Vector2(92,55),s,27,Color(1.,.95,.84))
	if touch.values().has("joy"): draw_circle(jo,112,Color(0,0,0,.28)); draw_arc(jo,112,0,TAU,48,Color(.86,.67,.36,.6),2.5,true); var v:=(jp-jo).limit_length(112.); draw_circle(jo+v,48,Color(.95,.85,.6,.42)); draw_arc(jo+v,48,0,TAU,32,Color(1.,.9,.65,.8),2.5,true)
	else: var c:=Vector2(215,H-205); draw_arc(c,100,0,TAU,48,Color(.86,.67,.36,.25),2.5,true); draw_circle(c,42,Color(.95,.85,.6,.12))
