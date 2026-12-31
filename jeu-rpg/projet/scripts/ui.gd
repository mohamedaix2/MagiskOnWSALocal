class_name UI extends CanvasLayer
# Menus, dialogues, écrans
var main:Main; var hud_:Hud; var root:Control; var stick:=Vector2.ZERO; var pain:=0.; var age_f:=0.; var boss:Enemy
var f_t:Font; var f_b:Font; var f_x:Font; var f_i:Font; var th:Theme; var sb_pill:StyleBoxFlat; var sb_panel:StyleBoxFlat
var fr:ColorRect; var load_:Control; var bar_:ProgressBar; var lab_:Label; var menu:Control; var dlg:Control; var page:="sac"; var bann:Control; var bq:=[]; var bt:=0.; var cardn:Control; var sel=null; var texs:={}; var dn:={}; var typ:=0.; var sub:Label
const GOLD:=Color(.92,.74,.42); const INK:=Color(.95,.92,.85); const DIM:=Color(.68,.64,.58)
func sb(bg:Color,bd:=Color(.86,.67,.36,.5),r:=12,w:=2,m:=14)->StyleBoxFlat:
	var s:=StyleBoxFlat.new(); s.bg_color=bg; s.border_color=bd; s.set_border_width_all(w); s.set_corner_radius_all(r); s.set_content_margin_all(m); s.anti_aliasing=true; return s
func _ready():
	layer=5; process_mode=PROCESS_MODE_ALWAYS; f_t=load("res://fonts/titre.woff2"); f_x=load("res://fonts/texte.woff2"); f_b=load("res://fonts/gras.woff2"); f_i=load("res://fonts/ital.woff2"); sb_pill=sb(Color(.06,.05,.08,.82),GOLD,46,3); sb_panel=sb(Color(.055,.048,.075,.96),Color(.86,.67,.36,.65),16,2,26); sb_panel.shadow_color=Color(0,0,0,.5); sb_panel.shadow_size=18
	th=Theme.new(); th.default_font=f_x; th.default_font_size=26; th.set_color("font_color","Label",INK); th.set_font("font","Button",f_b); th.set_font_size("font_size","Button",27)
	for q in [["normal",sb(Color(.12,.10,.15,.95),Color(.7,.55,.32,.55))],["hover",sb(Color(.16,.13,.19,.97),GOLD)],["pressed",sb(Color(.30,.22,.13,1),GOLD,12,3)],["disabled",sb(Color(.08,.07,.09,.8),Color(.4,.36,.3,.35))],["focus",StyleBoxEmpty.new()]]: th.set_stylebox(q[0],"Button",q[1])
	th.set_color("font_color","Button",INK); th.set_color("font_hover_color","Button",Color(1,.95,.8)); th.set_color("font_pressed_color","Button",Color(1.,.88,.6)); th.set_color("font_disabled_color","Button",Color(.5,.47,.43)); th.set_stylebox("panel","PanelContainer",sb_panel); th.set_stylebox("panel","ScrollContainer",StyleBoxEmpty.new())
	th.set_stylebox("background","ProgressBar",sb(Color(.08,.07,.1),Color(.6,.48,.28,.7),8,2,2)); th.set_stylebox("fill","ProgressBar",sb(GOLD,GOLD,6,0,0)); var sl:=sb(Color(.2,.17,.22),Color(.6,.48,.28,.6),6,1,6); th.set_stylebox("slider","HSlider",sl); th.set_stylebox("grabber_area","HSlider",sb(GOLD,GOLD,6,0,6)); th.set_stylebox("grabber_area_highlight","HSlider",sb(GOLD,GOLD,6,0,6)); th.set_icon("grabber","HSlider",_knob()); th.set_icon("grabber_highlight","HSlider",_knob()); th.set_constant("separation","VBoxContainer",12); th.set_constant("separation","HBoxContainer",14)
	root=Control.new(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.theme=th; root.mouse_filter=Control.MOUSE_FILTER_IGNORE; add_child(root); hud_=Hud.new(); hud_.ui=self; hud_.main=main; root.add_child(hud_)
	bann=Control.new(); bann.set_anchors_preset(Control.PRESET_FULL_RECT); bann.mouse_filter=Control.MOUSE_FILTER_IGNORE; bann.draw.connect(_draw_bann); root.add_child(bann)
	sub=L("",28,Color(1,.93,.8),f_i); sub.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); sub.offset_top=-430; sub.offset_bottom=-330; sub.horizontal_alignment=1; sub.add_theme_constant_override("outline_size",8); sub.add_theme_color_override("font_outline_color",Color(0,0,0,.7)); sub.mouse_filter=Control.MOUSE_FILTER_IGNORE; root.add_child(sub)
	fr=ColorRect.new(); fr.set_anchors_preset(Control.PRESET_FULL_RECT); fr.color=Color(0,0,0,0); fr.mouse_filter=Control.MOUSE_FILTER_IGNORE; root.add_child(fr)
	Game.toast.connect(func(t,c): hud_.toasts.append({"txt":t,"c":c,"t":0.}); if hud_.toasts.size()>6: hud_.toasts.pop_front())
	Game.banner.connect(func(a,b): bq.append([a,b])); _loader()
func _knob()->Texture2D: return Fx._rad(func(p:Vector2): var d:=p.length(); return Color(1.,.86,.55,1.) if d<.78 else Color(.2,.14,.08,clampf((1.-d)*12.,0,1)),40)
func tx(n:String)->Texture2D:
	if not texs.has(n): texs[n]=load("res://ui/%s.png"%n) if ResourceLoader.exists("res://ui/%s.png"%n) else null
	return texs[n]
func item_tx(n:String)->Texture2D: return tx("items/"+n)
func L(t:String,sz:=26,c:=INK,f:Font=null,wrap:=false)->Label:
	var l:=Label.new(); l.text=t; l.add_theme_font_size_override("font_size",sz); l.add_theme_color_override("font_color",c); if f: l.add_theme_font_override("font",f)
	if wrap: l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE; return l
func B(t:String,cb:Callable,w:=0.,h:=76.)->Button: var b:=Button.new(); b.text=t; b.custom_minimum_size=Vector2(w,h); b.focus_mode=Control.FOCUS_NONE; b.pressed.connect(func(): Sfx.play("clic",.6); cb.call()); return b
func V(sep:=12)->VBoxContainer: var v:=VBoxContainer.new(); v.add_theme_constant_override("separation",sep); return v
func H_(sep:=14)->HBoxContainer: var v:=HBoxContainer.new(); v.add_theme_constant_override("separation",sep); return v
func full(dim:=.0)->Control:
	var c:=ColorRect.new(); c.color=Color(.02,.018,.03,dim); c.set_anchors_preset(Control.PRESET_FULL_RECT); return c
func center(w:float,h:float,dim:=.55)->Array:   # [racine, contenu]
	var r:=full(dim); var cc:=CenterContainer.new(); cc.set_anchors_preset(Control.PRESET_FULL_RECT); r.add_child(cc); var p:=PanelContainer.new(); p.custom_minimum_size=Vector2(w,h); cc.add_child(p); var v:=V(16); p.add_child(v); return [r,v]
func head(v:Container,t:String,s:=""): 
	var l:=L(t,40,GOLD,f_t); l.horizontal_alignment=1; v.add_child(l)
	if s!="": var q:=L(s,24,DIM,f_i,true); q.horizontal_alignment=1; v.add_child(q)
	var sp:=ColorRect.new(); sp.color=Color(.86,.67,.36,.35); sp.custom_minimum_size=Vector2(0,2); v.add_child(sp)
func set_menu(c:Control): 
	if menu: menu.queue_free()
	menu=c; hud_.release()
	if c: root.add_child(c); root.move_child(fr,-1)
func menu_on()->bool: return menu!=null or cardn!=null
# ------------------------------------------------------- chargement, titre
func _loader():
	load_=full(1.); var bg:=TextureRect.new(); bg.texture=tx("fond"); bg.set_anchors_preset(Control.PRESET_FULL_RECT); bg.expand_mode=1; bg.stretch_mode=6; bg.modulate=Color(.62,.62,.68); load_.add_child(bg); var v:=V(18); v.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); v.offset_top=-300; v.offset_left=420; v.offset_right=-420; load_.add_child(v); var t:=L("ARCANES",92,GOLD,f_t); t.horizontal_alignment=1; v.add_child(t); lab_=L("",28,INK,f_i); lab_.horizontal_alignment=1; v.add_child(lab_); bar_=ProgressBar.new(); bar_.show_percentage=false; bar_.max_value=1.; bar_.custom_minimum_size=Vector2(0,18); v.add_child(bar_); var tip:=L(DB.TIPS.pick_random(),24,DIM,null,true); tip.horizontal_alignment=1; v.add_child(tip); root.add_child(load_)
func loading(p:float,t:String): bar_.value=p; lab_.text=t+"…"
func title():
	if load_: var q:=load_; load_=null; var tw:=create_tween(); tw.tween_property(q,"modulate:a",0.,.9); tw.tween_callback(q.queue_free)
	fade(0.,1.); boss=null; var r:=Control.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); var g:=TextureRect.new(); var gt:=GradientTexture2D.new(); var gr:=Gradient.new(); gr.colors=PackedColorArray([Color(.02,.015,.04,.88),Color(.02,.015,.04,0)]); gt.gradient=gr; g.texture=gt; g.set_anchors_preset(Control.PRESET_FULL_RECT); g.anchor_right=.62; g.expand_mode=1; r.add_child(g); var v:=V(16); v.set_anchors_preset(Control.PRESET_CENTER_LEFT); v.offset_left=130; v.offset_top=-440; v.offset_right=800; r.add_child(v); v.add_child(L("ARCANES",124,Color(1.,.86,.56),f_t)); v.add_child(L("Les Deux Âges",50,INK,f_t)); v.add_child(L("Un même lieu, deux époques. Le Temps est ta quatrième direction.",27,Color(.82,.80,.76),f_i)); var sp:=Control.new(); sp.custom_minimum_size=Vector2(0,26); v.add_child(sp)
	var last:=-1; var ld:="" 
	for i in 3: var d=Game.peek(i); if d and str(d.date)>ld: ld=str(d.date); last=i
	if last>=0: v.add_child(B("Continuer",func(): Game.load_game(last); _go(),520,84))
	v.add_child(B("Nouvelle partie",func(): slots(true),520,84))
	if last>=0: v.add_child(B("Charger une partie",func(): slots(false),520,84))
	v.add_child(B("Options",func(): page="options"; open_menu(),520,84)); v.add_child(B("Crédits",credits,520,84)); set_menu(r)
func _go(): fade(1.,.4); await get_tree().create_timer(.5).timeout; set_menu(null); main.start()
func slots(new_:bool):
	var c:=center(1000,0,.6); head(c[1],"Nouvelle partie" if new_ else "Charger une partie","Choisis un emplacement")
	for i in 3:
		var d=Game.peek(i); var s:="Emplacement %d  ·  vide"%(i+1); if d: s="%d.  %s, niveau %d  ·  %s  ·  %s"%[i+1,d.hero_name,d.level,_dur(d.playtime),str(d.date).substr(0,16)]
		var h:=H_(); var b:=B(s,func(): _slot_pick(i,new_),0,92); b.size_flags_horizontal=3; b.disabled=d==null and not new_; h.add_child(b)
		if d: h.add_child(B("Effacer",func(): confirm("Effacer la partie de %s ? Elle sera perdue."%d.hero_name,func(): Game.erase(i); slots(new_)),170,92))
		c[1].add_child(h)
	c[1].add_child(B("Retour",title)); set_menu(c[0])
func _slot_pick(i:int,new_:bool):
	if new_: hero(i)
	else: Game.load_game(i); _go()
func _use(id:String):
	Game.use(id)
	if Game.count(id)==0: sel=null
	open_menu()
func _stat_up(k:String):
	if Game.apts>0: Game.apts-=1; Game.stats[k]+=1; Game.changed.emit()
	open_menu()
func _skill_up(i:int,j:int):
	if Game.buy_skill(i,j): Sfx.play("niveau",.6)
	open_menu()
func _slot_set(id:String,i:int):
	var o:=Game.slots.find(id)
	if o>=0: Game.slots[o]=Game.slots[i]
	Game.slots[i]=id; open_menu()
func _sell(it,pr:int,who:String):
	if Game.bag.any(func(x): return is_same(x,it)):
		Game.add_gold(pr)
		if it.has("q") and it.q>1: it.q-=1
		else: Game.bag.erase(it); sel=null
	shop(who,true)
func _brew(r:Array):
	for k in r[2]: Game.take(k,r[2][k])
	Game.add(r[0],r[1],true); Sfx.play("potion"); alchemy()
func confirm(t:String,cb:Callable):
	var old:=menu; menu=null; var c:=center(820,0,.7); c[1].add_child(L(t,30,INK,null,true)); var h:=H_(); var o:=B("Oui",func(): _drop(old); cb.call()); o.size_flags_horizontal=3; h.add_child(o); var n:=B("Non",func(): var m:=menu; menu=null; m.queue_free(); menu=old); n.size_flags_horizontal=3; h.add_child(n); c[1].add_child(h); menu=c[0]; root.add_child(menu); root.move_child(fr,-1)
func _drop(o:Control):
	if o and is_instance_valid(o): o.queue_free()
func _dur(s:float)->String: return "%d h %02d"%[int(s/3600),int(fmod(s,3600)/60)]
func hero(slot:int):
	var c:=center(1280,0,.5); head(c[1],"Qui porte la Montre ?","Élève d'une école de magie qui n'existe plus depuis cent ans"); var h:=H_(24); h.alignment=1; c[1].add_child(h)
	for q in [["m","Aël","Têtu, curieux, et incapable d'arriver à l'heure."],["f","Maëlys","Elle répare les horloges. Celle-ci lui résiste."]]:
		var b:=B("",func(): Game.reset(q[0],slot); _go(),560,620); var v:=V(10); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.mouse_filter=Control.MOUSE_FILTER_IGNORE; v.offset_top=24; v.offset_bottom=-20; v.offset_left=20; v.offset_right=-20; b.add_child(v); var t:=TextureRect.new(); t.texture=tx("heros_"+q[0]); t.expand_mode=1; t.stretch_mode=5; t.size_flags_vertical=3; t.mouse_filter=Control.MOUSE_FILTER_IGNORE; v.add_child(t); var n:=L(q[1],42,GOLD,f_t); n.horizontal_alignment=1; v.add_child(n); var d:=L(q[2],25,INK,f_i,true); d.horizontal_alignment=1; v.add_child(d); h.add_child(b)
	c[1].add_child(B("Retour",func(): slots(true))); set_menu(c[0])
func hud(): set_menu(null); hud_.release()
func fade(a:float,d:float,col:=Color(0,0,0)): var tw:=create_tween(); fr.color=Color(col,fr.color.a) if a>0. else fr.color; tw.tween_property(fr,"color:a",a,d)
# ------------------------------------------------------- messages
func low(k:String): hud_.lows[k]=hud_.t
func dmg(p:Vector3,v:float,c:Color,cr:bool,r:=1.): hud_.dmgs.append({"p":p,"txt":str(int(ceil(v)))+("!" if cr else ""),"c":Color(1.,.82,.3) if cr else c,"t":0.,"l":1.1 if cr else .85,"s":(46 if cr else 32)*(1.15 if r>1.2 else .8 if r<.7 else 1.),"dx":randf_range(-60,60)})
func txt(p:Vector3,s:String,c:Color): hud_.dmgs.append({"p":p,"txt":s,"c":c,"t":0.,"l":1.2,"s":25,"dx":0})
func age_flash(a:int):
	age_f=.8
	if Game.shifts<3: Game.banner.emit("Le Passé" if a==1 else "Le Présent","Cent ans plus tôt" if a==1 else "Cent ans plus tard")
func _draw_bann():
	if bq.is_empty() or menu_on() or main.state in ["titre","load","dlg"]: return
	var a:=clampf(bt*2.5,0,1)*clampf((3.2-bt)*1.6,0,1); var W:=bann.size.x; var y:=bann.size.y*.235; var t:String=bq[0][0]; var w:=f_t.get_string_size(t,0,-1,58).x; var c:=Color(1.,.86,.56,a); var z:=Color(0,0,0,0); var k:=Color(0,0,0,.5*a); bann.draw_polygon([Vector2(W*.5-620,y-66),Vector2(W*.5,y-66),Vector2(W*.5,y+58),Vector2(W*.5-620,y+58)],[z,k,k,z]); bann.draw_polygon([Vector2(W*.5,y-66),Vector2(W*.5+620,y-66),Vector2(W*.5+620,y+58),Vector2(W*.5,y+58)],[k,z,z,k])
	bann.draw_string_outline(f_t,Vector2(0,y),t,1,W,58,10,Color(0,0,0,.6*a)); bann.draw_string(f_t,Vector2(0,y),t,1,W,58,c); bann.draw_string(f_i,Vector2(0,y+42),bq[0][1],1,W,28,Color(.95,.92,.85,a)); var l:=w*.5+40.+60.*(1.-a)
	for s in [-1.,1.]: bann.draw_line(Vector2(W*.5+s*l,y-20),Vector2(W*.5+s*(l+120),y-20),Color(c,a*.7),2.); bann.draw_circle(Vector2(W*.5+s*l,y-20),4.,c)
var sub_t:=0.
func card2(t:String,s:String): bq.push_front([t,""]); bt=0.; sub.text=s; sub_t=4.5
func card(t:String,s:String):
	if cardn: cardn.queue_free()
	var c:=center(900,0,.35); cardn=c[0]; head(c[1],t); var l:=L(s,30,INK,f_i,true); l.horizontal_alignment=1; c[1].add_child(l); c[1].add_child(B("Continuer",func(): cardn.queue_free(); cardn=null)); root.add_child(cardn); hud_.release()
func _process(dt:float):
	if not bq.is_empty() and not menu_on() and main.state!="dlg":
		bt+=dt; if bt>3.2: bq.pop_front(); bt=0.
	bann.queue_redraw(); sub_t-=dt; sub.modulate.a=clampf(sub_t,0,1)
	if dlg and dn.has("lab"): typ+=dt*62.; dn.lab.visible_characters=int(typ)
	if dlg and dn.has("box") and not dn.box.visible and typ>dn.lab.text.length(): dn.box.visible=true
	if cardn!=null and main.player: main.player.want=Vector2.ZERO
# ------------------------------------------------------- dialogues
func dialog(who:String,node:String):
	if dlg: dlg.queue_free()
	var N=Dlg.N[node]; dlg=full(0.); dlg.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: typ=9999.)
	var g:=ColorRect.new(); g.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); g.offset_top=-760; g.material=ShaderMaterial.new(); g.material.shader=load("res://shaders/bas.gdshader"); g.mouse_filter=Control.MOUSE_FILTER_IGNORE; dlg.add_child(g); var v:=V(14); v.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); v.offset_left=230; v.offset_right=-230; v.offset_top=-60; v.offset_bottom=-46; v.grow_vertical=Control.GROW_DIRECTION_BEGIN; dlg.add_child(v); v.add_child(L(Dlg.WHO.get(who,who),36,GOLD,f_t)); var l:=L(N[0],32,INK,f_x,true); l.custom_minimum_size=Vector2(0,126); l.visible_characters=0; typ=0.; v.add_child(l); var bx:=V(10); bx.visible=false; v.add_child(bx); dn={"lab":l,"box":bx}
	for c in N[1]:
		if c.size()>2 and not Dlg.cond(c[2]): continue
		var b:=B(c[0],func(): _reply(who,c),0,66); b.alignment=HORIZONTAL_ALIGNMENT_LEFT; bx.add_child(b)
	root.add_child(dlg); root.move_child(fr,-1); hud_.release()
func _reply(who:String,c:Array):
	var act:String=c[3] if c.size()>3 else ""; var nx:String=c[1]
	if act.begins_with("fin:") or act=="combat": _close_dlg(); Game.act(act); return
	if nx!="" and act!="": Game.act(act)
	if nx!="": dialog(who,nx); return
	_close_dlg(); main.end_talk()
	match act.get_slice(":",0):
		"shop": shop(act.get_slice(":",1))
		"forge": forge()
		"alchimie": alchemy()
		"": pass
		_: Game.act(act)
	main._refresh()
func _close_dlg(): if dlg: dlg.queue_free(); dlg=null; dn={}
# ------------------------------------------------------- menu principal
const PAGES:=[["sac","Sac"],["talents","Talents"],["sorts","Grimoire"],["journal","Journal"],["carte","Carte"],["bestiaire","Bestiaire"],["options","Options"]]
func back():
	if main.state in ["load","cine","dlg"]: return
	if cardn: cardn.queue_free(); cardn=null; return
	if main.state=="titre": title(); return
	if main.state=="mort": return
	if menu: Sfx.play("clic",.6); close(); return
	page="sac"; open_menu()
func close(): set_menu(null); main.state="jeu" if main.state=="menu" else main.state; Game.save_opt()
func open_menu():
	if main.state=="jeu": main.state="menu"
	var g:=main.state=="titre"; var r:=full(.72); var p:=PanelContainer.new(); p.set_anchors_preset(Control.PRESET_FULL_RECT); p.offset_left=60; p.offset_right=-60; p.offset_top=44; p.offset_bottom=-44; r.add_child(p); var v:=V(16); p.add_child(v); var tabs:=H_(10); v.add_child(tabs)
	if not g:
		for q in PAGES: var b:=B(q[1],func(): page=q[0]; sel=null; open_menu(),0,72); b.size_flags_horizontal=3; tabs.add_child(b); if q[0]==page: b.add_theme_stylebox_override("normal",sb(Color(.34,.25,.13),GOLD,12,3)); b.add_theme_color_override("font_color",Color(1,.9,.65))
	else: var s:=Control.new(); s.size_flags_horizontal=3; tabs.add_child(s)
	tabs.add_child(B("Fermer",func(): title() if g else close(),160,72)); var body:=MarginContainer.new(); body.size_flags_vertical=3; v.add_child(body); call("_p_"+page,body); set_menu(r)
func scroll(c:Control)->ScrollContainer: var s:=ScrollContainer.new(); s.size_flags_horizontal=3; s.size_flags_vertical=3; s.horizontal_scroll_mode=0; s.scroll_deadzone=12; c.size_flags_horizontal=3; s.add_child(c); return s
func icon(it,sz:=112.,cb:=Callable(),on:=false)->Button:
	var b:=Button.new(); b.custom_minimum_size=Vector2(sz,sz); b.focus_mode=0; b.mouse_filter=Control.MOUSE_FILTER_PASS; var c:=DB.item_color(it) if it else Color(.4,.36,.3); for s in ["normal","hover","pressed"]: b.add_theme_stylebox_override(s,sb(Color(c.r*.13,c.g*.13,c.b*.15,.95) if s!="pressed" else Color(.25,.2,.12),GOLD if on else Color(c,.7 if it and it.get("rar",0)>0 else .35),10,3 if on else 2,6))
	if it: b.icon=item_tx(it.id); b.expand_icon=true; b.icon_alignment=1
	if it and int(it.get("q",1))>1: var l:=L(str(int(it.q)),22,INK,f_b); l.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); l.offset_left=-50; l.offset_top=-32; l.offset_right=-9; l.offset_bottom=-3; l.horizontal_alignment=2; l.add_theme_constant_override("outline_size",6); l.add_theme_color_override("font_outline_color",Color(0,0,0)); b.add_child(l)
	if cb.is_valid(): b.pressed.connect(func(): Sfx.play("clic",.5); cb.call())
	return b
func item_desc(it)->String:
	var d=DB.ITEMS[it.id]; var s:String=d.d+"\n"
	if d.t=="arme": s+="\nPuissance +%d    Mêlée %d"%[d.pow+it.get("up",0)*4,d.mel+it.get("up",0)*3]
	if d.t=="robe": s+="\nArmure %d"%(d.arm+it.get("up",0)*2)
	for k in ["vig","esp","pui","agi"]: var n:int=int(it.get("aff",{}).get(k,0))+int(d.get("b",{}).get(k,0)); if n>0: s+="\n+%d %s"%[n,{"vig":"Vigueur","esp":"Esprit","pui":"Puissance","agi":"Agilité"}[k]]
	return s
func _detail(p:Container,it,btns:Array):
	var v:=V(12); v.custom_minimum_size=Vector2(500,0); p.add_child(v)
	if it==null: v.add_child(L("Touche un objet pour l'examiner.",26,DIM,f_i,true)); return
	var t:=TextureRect.new(); t.texture=item_tx(it.id); t.custom_minimum_size=Vector2(0,190); t.expand_mode=1; t.stretch_mode=5; v.add_child(t); var n:=L(DB.item_name(it),34,DB.item_color(it),f_t,true); n.horizontal_alignment=1; v.add_child(n); var ty:String={"arme":"Bâton","robe":"Tenue","bijou":"Bijou","conso":"Consommable","ingr":"Ingrédient","quete":"Objet de quête"}[DB.ITEMS[it.id].t]; var r:=L(ty+("  ·  "+DB.RAR[it.rar][0] if it.has("rar") else ""),22,DIM,f_i); r.horizontal_alignment=1; v.add_child(r); v.add_child(L(item_desc(it),25,INK,null,true)); for b in btns: v.add_child(b)
func _p_sac(p:Container):
	var g:=Game; var h:=H_(26); p.add_child(h); var c1:=V(10); c1.custom_minimum_size=Vector2(400,0); h.add_child(c1); c1.add_child(L("%s, niveau %d"%[g.hero_name,g.level],32,GOLD,f_t)); var e:=H_(12); c1.add_child(e)
	for s in ["arme","robe","bijou"]: var it=g.equip[s]; e.add_child(icon(it,120,func(): sel=it; open_menu(),it!=null and is_same(sel,it)))
	for q in [["Santé",g.max_hp()],["Mana",g.max_mp()],["Endurance",g.max_st()],["Puissance",g.power()],["Mêlée",g.melee()],["Armure",g.armor()],["Critique",g.crit()*100.]]: var l:=H_(); var a:=L(q[0],25,DIM); a.size_flags_horizontal=3; l.add_child(a); l.add_child(L(("%d %%" if q[0]=="Critique" else "%d")%int(q[1]),25,INK,f_b)); c1.add_child(l)
	var gl:=L("%d pièces d'or"%g.gold,28,Color(1.,.82,.4),f_b); c1.add_child(gl)
	var gr:=GridContainer.new(); gr.columns=6; gr.add_theme_constant_override("h_separation",12); gr.add_theme_constant_override("v_separation",12); h.add_child(scroll(gr)); var B2:=g.bag.duplicate(); var od:={"arme":0,"robe":1,"bijou":2,"conso":3,"ingr":4,"quete":5}; B2.sort_custom(func(x,y): return od[DB.ITEMS[x.id].t]*10-x.get("rar",0)<od[DB.ITEMS[y.id].t]*10-y.get("rar",0))
	for it in B2: gr.add_child(icon(it,132,func(): sel=it; open_menu(),is_same(sel,it)))
	var b:=[]
	if sel and (g.bag.any(func(x): return is_same(x,sel))):
		var ty:String=DB.ITEMS[sel.id].t
		if ty in ["arme","robe","bijou"]: var s2=sel; var cur=g.equip[ty]; b.append(B("Équiper",func(): g.equip_item(s2); open_menu())); if cur: b.append(L("Porté : "+DB.item_name(cur),22,DIM,f_i,true))
		if ty=="conso": var s2=sel; b.append(B("Utiliser",func(): _use(s2.id)))
	_detail(h,sel,b)
func _p_talents(p:Container):
	var g:=Game; var v:=V(14); p.add_child(v); var h0:=H_(18); v.add_child(h0); h0.add_child(L("Attributs  (%d à répartir)"%g.apts,28,GOLD if g.apts>0 else DIM,f_b))
	for s in DB.STATS: var b:=B("%s  %d%s"%[s[1],g.stat(s[0]),"   +" if g.apts>0 else ""],func(): _stat_up(s[0]),0,70); b.size_flags_horizontal=3; b.disabled=g.apts<=0; b.tooltip_text=s[2]; h0.add_child(b)
	v.add_child(L("Vigueur : santé, armure.   Esprit : mana.   Puissance : dégâts des sorts.   Agilité : endurance, mêlée, critiques.",21,DIM,f_i)); v.add_child(L("Talents  (%d point%s)"%[g.pts,"s" if g.pts>1 else ""],28,GOLD if g.pts>0 else DIM,f_b)); var h:=H_(18); h.size_flags_vertical=3; v.add_child(h)
	for i in 3:
		var T=DB.TREE[i]; var c:Color=DB.EL[T[1]]; var pc:=PanelContainer.new(); pc.add_theme_stylebox_override("panel",sb(Color(c.r*.07,c.g*.07,c.b*.09,.95),Color(c,.45),12,2,16)); pc.size_flags_horizontal=3; h.add_child(pc); var q:=V(9); pc.add_child(q); var tl:=L(T[0],30,c,f_t); tl.horizontal_alignment=1; q.add_child(tl)
		for j in 5:
			var s=T[2][j]; var rk:=g.sk(s[0]); var op:=g.skill_open(i,j); var b:=B("",func(): _skill_up(i,j),0,118); b.disabled=not op or rk>=s[2] or g.pts<1; if rk>0: for st in ["normal","disabled"]: b.add_theme_stylebox_override(st,sb(Color(c.r*.22,c.g*.22,c.b*.24),Color(c,.95),12,3))
			q.add_child(b); var w:=V(1); w.set_anchors_preset(Control.PRESET_FULL_RECT); w.offset_left=16; w.offset_right=-14; w.offset_top=9; w.mouse_filter=Control.MOUSE_FILTER_IGNORE; b.add_child(w); var hh:=H_(); hh.mouse_filter=2; w.add_child(hh); var nn:=L(s[1],25,INK if op else DIM,f_b); nn.size_flags_horizontal=3; hh.add_child(nn); hh.add_child(L("%d/%d"%[rk,s[2]],23,c if rk>0 else DIM,f_b)); w.add_child(L(s[3],20,DIM if rk==0 else Color(.85,.82,.76),null,true))
var spick:=-1
func _p_sorts(p:Container):
	var g:=Game; var h:=H_(26); p.add_child(h); var l:=V(10); h.add_child(scroll(l))
	for id in DB.SPELL_ORDER:
		var s=DB.SPELLS[id]; var kn:=g.spells.has(id); var c:Color=DB.EL[s.el]; var pc:=PanelContainer.new(); pc.mouse_filter=Control.MOUSE_FILTER_PASS; pc.add_theme_stylebox_override("panel",sb(Color(c.r*.10,c.g*.10,c.b*.12,.95) if kn else Color(.07,.06,.08),Color(c,.5 if kn else .15),12,2,14)); l.add_child(pc); var q:=H_(18); pc.add_child(q); var t:=TextureRect.new(); t.texture=tx("s_"+id); t.custom_minimum_size=Vector2(100,100); t.expand_mode=1; t.stretch_mode=5; t.size_flags_vertical=4; t.modulate=Color.WHITE if kn else Color(.3,.3,.35); q.add_child(t); var v:=V(2); v.size_flags_horizontal=3; q.add_child(v); v.add_child(L(s.n+("" if kn else "  (inconnu)"),28,c if kn else DIM,f_b)); v.add_child(L(s.d,23,INK if kn else DIM,null,true)); v.add_child(L("Mana %d    Délai %.1f s%s"%[s.mana,g.spell_cd(id),"    Dégâts %d"%g.spell_dmg(id) if s.dmg>0 else ""],21,DIM))
		if kn:
			var hb:=H_(8); q.add_child(hb)
			for i in 4: var b:=B(str(i+1),func(): _slot_set(id,i),72,72); hb.add_child(b); if g.slots[i]==id: b.add_theme_stylebox_override("normal",sb(Color(c.r*.4,c.g*.4,c.b*.4),c,12,3))
	var r:=V(12); r.custom_minimum_size=Vector2(330,0); h.add_child(r); r.add_child(L("Raccourcis",30,GOLD,f_t)); r.add_child(L("Touche 1, 2, 3 ou 4 à droite d'un sort pour le placer sur un des quatre boutons.",23,DIM,f_i,true))
	for i in 4: var q:=H_(); r.add_child(q); q.add_child(L(str(i+1),34,GOLD,f_t)); var id:String=g.slots[i]; if id!="": var t:=TextureRect.new(); t.texture=tx("s_"+id); t.custom_minimum_size=Vector2(82,82); t.expand_mode=1; t.stretch_mode=5; t.size_flags_vertical=4; q.add_child(t); var nl:=L(DB.SPELLS[id].n,24,INK,null,true); nl.size_flags_horizontal=3; nl.size_flags_vertical=4; q.add_child(nl)
func _p_journal(p:Container):
	var g:=Game; var l:=V(12); p.add_child(scroll(l)); var any:=false
	for dn_ in [false,true]:
		for main_ in [true,false]:
			for k in DB.QUESTS:
				if not g.quests.has(k) or g.quests[k].done!=dn_ or DB.QUESTS[k].get("main",false)!=main_: continue
				var d=DB.QUESTS[k]; var q=g.quests[k]; any=true; var b:=PanelContainer.new(); b.mouse_filter=Control.MOUSE_FILTER_PASS; b.add_theme_stylebox_override("panel",sb(Color(.16,.12,.07,.95) if g.tracked==k else Color(.08,.07,.10,.95),GOLD if g.tracked==k else Color(.5,.42,.3,.4),12,2,18)); l.add_child(b); var h:=H_(); b.add_child(h); var v:=V(4); v.size_flags_horizontal=3; h.add_child(v); v.add_child(L(d.t+("  ·  quête principale" if main_ else ""),30,(GOLD if main_ else Color(.7,.86,1.)) if not dn_ else DIM,f_t))
				if dn_: v.add_child(L("Accomplie",23,DIM,f_i))
				else:
					for i in q.s: v.add_child(L("•  "+d.st[i][0],22,Color(.5,.48,.44),null,true))
					var s=d.st[q.s]; v.add_child(L("•  "+s[0]+("  (%d/%d)"%[q.n,s[3]] if s.size()>3 else ""),26,INK,null,true)); if g.tracked!=k: h.add_child(B("Suivre",func(): g.tracked=k; open_menu(),150,70))
	if not any: l.add_child(L("Aucune quête pour l'instant.",28,DIM,f_i))
	l.add_child(L("Temps de jeu %s   ·   Ennemis vaincus %d   ·   Changements d'époque %d   ·   Morts %d"%[_dur(g.playtime),g.kills,g.shifts,g.deaths],22,DIM,f_i))
	if g.count("livre1")>0: l.add_child(L("Journal d'un Veilleur : « Le sol de la crypte n'est solide que dans les souvenirs. Et la grille, elle, n'a pas survécu aux ans. Marche hier, passe aujourd'hui. »",24,Color(.8,.78,.6),f_i,true))
func _p_carte(p:Container):
	var g:=Game; var h:=H_(24); p.add_child(h); var c:=Control.new(); c.custom_minimum_size=Vector2(920,920); c.size_flags_horizontal=3; h.add_child(c); var t:=TextureRect.new(); t.texture=tx("map"); t.expand_mode=1; t.stretch_mode=5; t.set_anchors_preset(Control.PRESET_FULL_RECT); t.modulate=Color(1.,.96,.85) if main.world.age==1 else Color(.72,.70,.86); c.add_child(t); var ov:=Control.new(); ov.set_anchors_preset(Control.PRESET_FULL_RECT); ov.mouse_filter=2; c.add_child(ov)
	var f:=func(x:float,z:float)->Vector2: var s:=minf(ov.size.x,ov.size.y); return ov.size*.5+Vector2(x,z)/512.*s
	ov.draw.connect(func():
		var s:=minf(ov.size.x,ov.size.y); ov.draw_rect(Rect2(ov.size*.5-Vector2(s,s)*.5,Vector2(s,s)),GOLD,false,3.)
		for q in DB.PLACES: var P:Vector2=f.call(q[1],q[2]); var kn:bool=g.flag("vu_"+q[0]); ov.draw_string_outline(f_t,P+Vector2(-170,-22),q[0] if kn else "?",1,340,21,7,Color(0,0,0,.8)); ov.draw_string(f_t,P+Vector2(-170,-22),q[0] if kn else "?",1,340,21,Color(1.,.92,.7) if kn else Color(.8,.78,.75,.7))
		for k in g.quests:
			if g.quests[k].done: continue
			var s2=DB.QUESTS[k].st[g.quests[k].s][1]
			if s2!=null: var P:Vector2=f.call(s2.x,s2.y); var r:=15. if k==g.tracked else 10.; ov.draw_colored_polygon([P+Vector2(0,-r-3),P+Vector2(r+3,0),P+Vector2(0,r+3),P+Vector2(-r-3,0)],Color(.1,.05,0)); ov.draw_colored_polygon([P+Vector2(0,-r),P+Vector2(r,0),P+Vector2(0,r),P+Vector2(-r,0)],Color(1.,.8,.25) if DB.QUESTS[k].get("main",false) else Color(.5,.8,1.))
		var pp:=main.player.global_position if main.world.interior=="" else Vector3(-150,0,140); var P:Vector2=f.call(pp.x,pp.z); var d:=Vector2(-sin(main.player.yaw),-cos(main.player.yaw)); ov.draw_colored_polygon([P+d*24,P-d*13+d.orthogonal()*13,P-d*5,P-d*13-d.orthogonal()*13],Color(1,1,1)); ov.draw_arc(P,28,0,TAU,24,Color(1,1,1,.7),2.,true))
	var v:=V(10); v.custom_minimum_size=Vector2(470,0); h.add_child(v); v.add_child(L("Passages mémorisés",30,GOLD,f_t)); v.add_child(L("La Montre se souvient des lieux où tu es passé. Le voyage est instantané, hors combat.",23,DIM,f_i,true))
	for k in DB.TRAVEL: if g.discovered.has(k): var b:=B(DB.TRAVEL[k][0],func(): close(); main.travel(k),0,70); b.disabled=main.world.interior!="" or main.player.combat_t>0. or main.enemies.any(func(e): return e.alive and e.aggro and e.visible); v.add_child(b)
func _p_bestiaire(p:Container):
	var g:=Game; var gr:=GridContainer.new(); gr.columns=2; gr.add_theme_constant_override("h_separation",16); gr.add_theme_constant_override("v_separation",14); p.add_child(scroll(gr))
	for k in DB.EN:
		var d=DB.EN[k]; var n:=int(g.bestiary.get(k,0)); var pc:=PanelContainer.new(); pc.mouse_filter=Control.MOUSE_FILTER_PASS; pc.size_flags_horizontal=3; pc.custom_minimum_size=Vector2(840,0); pc.add_theme_stylebox_override("panel",sb(Color(.09,.075,.11,.95),Color(.6,.48,.3,.45),12,2,16)); gr.add_child(pc); var v:=V(4); pc.add_child(v); v.add_child(L(d.n if n>0 else "Créature inconnue",28,GOLD if n>0 else DIM,f_t)); if n==0: v.add_child(L("Affronte-la pour en apprendre plus.",22,DIM,f_i)); continue
		v.add_child(L(d.d,24,INK,f_i,true)); var wk:=[]; var rs:=[]
		for e in d.res: (wk if d.res[e]>1.05 else rs).append({"feu":"feu","glace":"glace","foudre":"foudre","physique":"coups","arcane":"arcane","ombre":"ombre","temps":"temps"}[e])
		v.add_child(L("Craint : %s     Résiste : %s     Vaincus : %d"%[", ".join(wk) if wk else "rien","  ".join(PackedStringArray(rs)) if rs else "rien",n],22,DIM))
func _opt(v:Container,n:String,vals:Array,labs:Array,k:String): var h:=H_(12); var l:=L(n,27); l.custom_minimum_size=Vector2(470,0); h.add_child(l); v.add_child(h); for i in vals.size(): var b:=B(labs[i],func(): Game.opt[k]=vals[i]; main.quality(); Game.save_opt(); open_menu(),150,66); b.size_flags_horizontal=3; h.add_child(b); if typeof(Game.opt[k])==typeof(vals[i]) and is_equal_approx(float(Game.opt[k]),float(vals[i])): b.add_theme_stylebox_override("normal",sb(Color(.34,.25,.13),GOLD,12,3))
func _sl(v:Container,n:String,a:float,b:float,k:String): var h:=H_(12); var l:=L(n,27); l.custom_minimum_size=Vector2(470,0); h.add_child(l); v.add_child(h); var s:=HSlider.new(); s.min_value=a; s.max_value=b; s.step=.05; s.value=Game.opt[k]; s.size_flags_horizontal=3; s.custom_minimum_size=Vector2(0,60); s.size_flags_vertical=4; h.add_child(s); var q:=L("%d %%"%(s.value*100),25,DIM); q.custom_minimum_size=Vector2(90,0); h.add_child(q); s.value_changed.connect(func(x): Game.opt[k]=x; q.text="%d %%"%(x*100); Sfx.volumes(); if k=="scale": get_viewport().scaling_3d_scale=x)
func _p_options(p:Container):
	var v:=V(10); p.add_child(scroll(v)); _opt(v,"Qualité des détails",[0,1,2],["Légère","Équilibrée","Maximale"],"q"); _sl(v,"Finesse de l'image 3D",.45,1.,"scale"); _opt(v,"Images par seconde visées",[30,45,60],["30","45","60"],"fps"); _opt(v,"Ajustement automatique",[true,false],["Oui","Non"],"auto"); _sl(v,"Sensibilité de la caméra",.4,2.2,"sens"); _opt(v,"Axe vertical inversé",[false,true],["Non","Oui"],"inv"); _sl(v,"Volume des effets",0.,1.,"vol"); _sl(v,"Volume de la musique",0.,1.,"mus"); _opt(v,"Vibrations",[true,false],["Oui","Non"],"vib"); _opt(v,"Secousses de caméra",[true,false],["Oui","Non"],"shake")
	if main.state!="titre":
		var h:=H_(16); v.add_child(h); for q in [["Sauvegarder",func(): main.state="jeu"; main.save(); Game.toast.emit("Partie sauvegardée",Color(.7,1.,.75)); close()],["Retour au titre",func(): confirm("Revenir à l'écran titre ? La partie sera sauvegardée.",func(): main.state="jeu"; main.save(); main.title())]]: var b:=B(q[0],q[1]); b.size_flags_horizontal=3; h.add_child(b)
	v.add_child(L("Manette : A saut, B esquive, X attaque, Y interagir, LB RB et croix pour les sorts, Select pour changer d'époque.",22,DIM,f_i,true))
# ------------------------------------------------------- commerces
func _open(c:Array): main.state="menu"; set_menu(c[0])
func shop(who:String,sell:=false):
	var g:=Game; var c:=center(1500,900,.6); head(c[1],Dlg.WHO[who],"%d pièces d'or"%g.gold); var h0:=H_(); c[1].add_child(h0); for q in [["Acheter",false],["Vendre",true]]: var b:=B(q[0],func(): sel=null; shop(who,q[1]),0,66); b.size_flags_horizontal=3; h0.add_child(b); if q[1]==sell: b.add_theme_stylebox_override("normal",sb(Color(.34,.25,.13),GOLD,12,3))
	var h:=H_(24); h.size_flags_vertical=3; c[1].add_child(h); var gr:=GridContainer.new(); gr.columns=6; gr.add_theme_constant_override("h_separation",12); gr.add_theme_constant_override("v_separation",12); var sc:=scroll(gr); sc.custom_minimum_size=Vector2(880,520); h.add_child(sc); var L_:=[]
	if sell: L_=g.bag.filter(func(x): return DB.ITEMS[x.id].t!="quete")
	else: for id in DB.SHOP[who]: L_.append({"id":id,"rar":0,"aff":{}} if DB.ITEMS[id].t in ["arme","robe","bijou"] else {"id":id,"q":1})
	for it in L_: gr.add_child(icon(it,132,func(): sel=it; shop(who,sell),sel!=null and (is_same(sel,it) or (not sell and sel.id==it.id))))
	var bt_:=[]
	if sel:
		var pr:=g.value(sel); var s2=sel
		if sell: pr=maxi(1,int(pr*.4)); bt_.append(B("Vendre  (%d or)"%pr,func(): _sell(s2,pr,who)))
		else:
			pr=int(pr*(.8 if g.flag("rabais") and who=="brann" else 1.)); var b:=B("Acheter  (%d or)"%pr,func(): g.gold-=pr; g.add(s2.id,1,true,0); Sfx.play("butin"); shop(who,false)); b.disabled=g.gold<pr; bt_.append(b)
	_detail(h,sel,bt_); c[1].add_child(B("Partir",func(): sel=null; close())); _open(c)
func forge():
	var g:=Game; var c:=center(960,0,.6); head(c[1],"La forge de Brann","Fer noir : %d     Or : %d"%[g.count("fer"),g.gold])
	for s in ["arme","robe"]:
		var it=g.equip[s]; if it==null: continue
		var u:int=it.get("up",0); var f:=1+u/2; var o:=40+u*45; var h:=H_(18); c[1].add_child(h); h.add_child(icon(it,110)); var v:=V(2); v.size_flags_horizontal=3; h.add_child(v); v.add_child(L(DB.item_name(it),28,DB.item_color(it),f_b)); v.add_child(L("Au maximum" if u>=5 else "Renforcer en +%d : %d fer noir, %d or"%[u+1,f,o],24,DIM)); var b:=B("Renforcer",func(): g.take("fer",f); g.gold-=o; it["up"]=u+1; Sfx.play("enclume"); g.changed.emit(); forge(),210,90); b.disabled=u>=5 or g.count("fer")<f or g.gold<o; h.add_child(b)
	c[1].add_child(B("Terminer",close)); _open(c)
func alchemy():
	var g:=Game; var c:=center(1160,0,.6); head(c[1],"Chaudron","Deux fleurs, une ortie, et du respect")
	for r in DB.RECIPES:
		var h:=H_(16); c[1].add_child(h); h.add_child(icon({"id":r[0],"q":1},92)); var v:=V(1); v.size_flags_horizontal=3; h.add_child(v); v.add_child(L("%s  (tu en as %d)"%[DB.ITEMS[r[0]].n,g.count(r[0])],26,INK,f_b)); var s:=[]; var ok:=true
		for k in r[2]: s.append("%s %d/%d"%[DB.ITEMS[k].n,g.count(k),r[2][k]]); ok=ok and g.count(k)>=r[2][k]
		v.add_child(L("   ".join(PackedStringArray(s)),22,DIM if not ok else Color(.7,.95,.7))); var b:=B("Préparer",func(): _brew(r),190,84); b.disabled=not ok; h.add_child(b)
	c[1].add_child(B("Terminer",close)); _open(c)
func rest():
	var c:=center(760,0,.55); head(c[1],"Feu de camp","Se reposer soigne, sauvegarde la partie et fait revenir les ennemis")
	for q in [["Jusqu'à l'aube",6.5],["Jusqu'à midi",12.],["Jusqu'au crépuscule",18.3],["Jusqu'à la nuit",22.]]: c[1].add_child(B(q[0],func(): set_menu(null); main.rest(q[1])))
	c[1].add_child(B("Repartir",close)); _open(c)
func _recharge(v:Container):
	if Game.peek(Game.slot): v.add_child(B("Charger la dernière sauvegarde",func(): Game.load_game(Game.slot); _go()))
func death():
	var c:=center(860,0,.62); head(c[1],"Le Temps te rattrape","Mais la Montre n'a pas dit sa dernière heure"); c[1].add_child(B("Remonter le temps",func(): set_menu(null); main.respawn())); _recharge(c[1]); c[1].add_child(B("Écran titre",func(): main.title())); set_menu(c[0])
const EPI:=[["","Tu tournes la dernière aiguille.","Un siècle entier s'écoule en un battement de cils. Les goules s'assoient, soupirent, et s'endorment enfin. Dans la grande salle, une petite fille ouvre les yeux juste assez longtemps pour dire : « Papa, il est tard. »","Morvahn la prend dans ses bras. Quand la cloche sonne, ils ne sont plus là.","Au Présent, l'herbe repousse entre les pavés. Orvane a regardé le soleil se lever, puis il a posé sa canne contre une pierre. On ne l'a plus revu, mais l'horloge du village est toujours à l'heure."],["","Tu frappes le cadran. Le verre chante, et se brise.","L'heure volée s'échappe par les fissures, et avec elle les deux âges, libres, côte à côte. Morvahn n'a plus rien à retenir. Il s'assoit près de sa fille et, pour la première fois, il écoute son souffle au lieu de le compter.","Il n'y aura pas de fin nette. Il y aura quelqu'un pour marcher d'une rive à l'autre, et veiller à ce que chacun garde son heure.","Ce quelqu'un, c'est toi. Orvane t'a laissé sa canne, et un mot : « Ne sois pas en retard. »"]]
func epilogue(n:int,i:=1):
	var r:=full(0.); var v:=V(40); v.set_anchors_preset(Control.PRESET_CENTER); v.custom_minimum_size=Vector2(1200,0); v.grow_horizontal=2; v.grow_vertical=2; r.add_child(v); var dk:=n==1; var c:=Color(.16,.11,.07) if dk else INK
	if i<EPI[n-1].size(): var l:=L(EPI[n-1][i],38,c,f_i,true); l.horizontal_alignment=1; l.custom_minimum_size=Vector2(1200,0); v.add_child(l); v.add_child(B("Continuer",func(): epilogue(n,i+1),340))
	else: var l:=L("ARCANES\nLes Deux Âges",64,c,f_t); l.horizontal_alignment=1; v.add_child(l); var s:=L("Fin %d sur 2.  Temps de jeu : %s.  Ennemis vaincus : %d.\nTu reçois le Sceptre des Heures et l'Habit du Chronomage."%[n,_dur(Game.playtime),Game.kills],30,c,f_x); s.horizontal_alignment=1; v.add_child(s); v.add_child(B("Continuer l'aventure",func(): set_menu(null); main.after_end(),440))
	for b in v.get_children(): if b is Button: b.size_flags_horizontal=4
	set_menu(r); root.move_child(r,-1)
func credits():
	var c:=center(1300,900,.6); head(c[1],"Crédits"); var l:=L(FileAccess.get_file_as_string("res://credits.txt"),23,INK,null,true); c[1].add_child(scroll(l)); c[1].add_child(B("Retour",title)); set_menu(c[0])
