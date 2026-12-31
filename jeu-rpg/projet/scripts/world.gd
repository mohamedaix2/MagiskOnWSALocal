class_name World extends Node3D
# Monde de Valombre : une seule carte, deux époques superposées
signal progress(p:float,txt:String)
signal age_changed(a:int)
const HALF:=256.0
const WATER:=4.0
var H:PackedFloat32Array          # hauteurs, grille 2 m (257×257)
var data:Dictionary
var age:=0                        # 0 Présent, 1 Passé
var groups:=[[],[]]               # noeuds propres à chaque époque : [noeud, position]
var pending:=[]
var wave_r:=9999.0
var wave_p:=Vector3.ZERO
var shifting:=false
var tod:=9.2                      # heure du jour
var day_len:=1080.0               # secondes réelles pour 24 h
var weather:=0.0                  # pluie 0..1
var weather_t:=0.0
var sun:DirectionalLight3D
var env:Environment
var skym:ShaderMaterial
var terrain_mat:ShaderMaterial
var water_mat:ShaderMaterial
var grass_nodes:=[]
var t:=0.0
var ready_:=false
var tscale:=1.0
var interior:=""                  # "", "crypt", "arena"
var age_blend:=0.0
var fires:=[]
var lamps:=[]
var fire_pool:=[]
var sky_tick:=0.0
var rain:GPUParticles3D
var motes:GPUParticles3D
var clock_hands:=[]
var gears:=[]
var marks:={}
var cam_target:Node3D
var hmap:ImageTexture
var quality:=1
var healed:=false
var splat_im:Image
var tree_near:=[]
var tree_far:=[]
func height(x:float,z:float)->float:
	var fx:=clampf((x+HALF)*.5,0,255.999); var fz:=clampf((z+HALF)*.5,0,255.999); var i:=int(fx); var j:=int(fz); fx-=i; fz-=j
	var a:=H[j*257+i]; var b:=H[j*257+i+1]; var c:=H[(j+1)*257+i]; var d:=H[(j+1)*257+i+1]
	return a+(b-a)*fx+(d-b)*fz if fx>fz else a+(d-c)*fx+(c-a)*fz
func normal(x:float,z:float)->Vector3: return Vector3(height(x-1,z)-height(x+1,z),2,height(x,z-1)-height(x,z+1)).normalized()
func ground(x:float,z:float,dy:=0.0)->Vector3: return Vector3(x,height(x,z)+dy,z)
func build()->void:
	H=FileAccess.get_file_as_bytes("res://world/height.bin").to_float32_array(); data=JSON.parse_string(FileAccess.get_file_as_string("res://world/scatter.json"))
	var im:=Image.create(257,257,false,Image.FORMAT_RH)
	for j in 257: for i in 257: im.set_pixel(i,j,Color(H[j*257+i],0,0))
	hmap=ImageTexture.create_from_image(im); splat_im=(load("res://world/splat.png") as Texture2D).get_image()
	if splat_im.is_compressed(): splat_im.decompress()
	progress.emit(.05,"Le ciel se lève"); await get_tree().process_frame
	_sky(); progress.emit(.1,"Les collines de Valombre"); await get_tree().process_frame
	await _terrain(); progress.emit(.3,"Le lac et la gorge"); await get_tree().process_frame
	_water(); progress.emit(.35,"Le Bois-Creux"); await get_tree().process_frame
	await _trees(); progress.emit(.55,"Les herbes folles"); await get_tree().process_frame
	_grass(); progress.emit(.6,"Le village, d'hier et d'aujourd'hui"); await get_tree().process_frame
	await _village(); progress.emit(.75,"Le Fort d'Ombrecime"); await get_tree().process_frame
	_landmarks(); await get_tree().process_frame; progress.emit(.85,"La Crypte des Veilleurs"); await get_tree().process_frame
	_interiors(); _fx(); ready_=true; set_age(age,true); progress.emit(.95,"Les habitants")
# ---------------------------------------------------------------- ciel
func _sky():
	sun=DirectionalLight3D.new(); sun.shadow_enabled=true; sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; sun.directional_shadow_max_distance=70; sun.directional_shadow_split_1=.22; sun.shadow_bias=.04; sun.shadow_normal_bias=1.6; sun.light_angular_distance=.0; add_child(sun)
	env=Environment.new(); var sky:=Sky.new(); skym=Mats.shader("sky",{"noise_tex":load("res://tex/noise.png")}); sky.sky_material=skym; sky.process_mode=Sky.PROCESS_MODE_INCREMENTAL; sky.radiance_size=Sky.RADIANCE_SIZE_128
	env.background_mode=Environment.BG_SKY; env.sky=sky; env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color=Color(.5,.55,.65); env.ambient_light_sky_contribution=.35; env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode=Environment.TONE_MAPPER_AGX; env.tonemap_exposure=1.35 if RenderingServer.get_current_rendering_method()!="gl_compatibility" else 1.05; env.adjustment_saturation=1.22; env.adjustment_contrast=1.07
	env.fog_enabled=true; env.fog_mode=Environment.FOG_MODE_EXPONENTIAL; env.fog_density=.004; env.fog_sky_affect=.0; env.fog_aerial_perspective=.0
	env.glow_enabled=true; env.glow_intensity=.55; env.glow_strength=.95; env.glow_bloom=.02; env.glow_hdr_threshold=1.05; env.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
	env.adjustment_enabled=true; var we:=WorldEnvironment.new(); we.environment=env; add_child(we); _daylight(0.,true)
func _mixc(a:Color,b:Color,k:float)->Color: return a.lerp(b,k)
func _daylight(_dt:float,force:=false):
	var a:=(tod-6.)/24.*TAU; var el:=sin(a); var dir:=Vector3(cos(a)*.85,el,.42*cos(a*.5)+.25).normalized(); var day:=smoothstep(-.10,.18,el); var gold:=smoothstep(.42,.02,absf(el))*smoothstep(-.2,.0,el); var night:=1.-day; var p:=maxf(age_blend,.72 if healed else 0.)
	var ld:=dir if el>-.04 else Vector3(-dir.x*.6,absf(el)*.8+.35,.45).normalized()
	if interior!="": night=1.; day=0.
	sun.look_at_from_position(Vector3.ZERO,-ld); var warm:=Color(1.,.93,.82).lerp(Color(1.,.56,.26),gold); var pres:=Color(.86,.86,.98).lerp(Color(.98,.56,.42),gold*.7)
	sun.light_color=pres.lerp(warm,p).lerp(Color(.48,.60,1.),night); sun.light_energy=lerpf(lerpf(1.35,1.9,p),.34,night)*(1.-weather*.6)*lerpf(1.,.75,gold)*clampf(absf(el)*14.,.15,1.)
	var amb:=Color(.40,.42,.52).lerp(Color(.50,.60,.76),p).lerp(Color(.68,.55,.56),gold*.5).lerp(Color(.17,.21,.34),night); env.ambient_light_color=amb; env.ambient_light_energy=lerpf(1.25,1.15,night)
	var hor:=Color(.43,.41,.42).lerp(Color(.66,.78,.90),p).lerp(Color(.62,.36,.32).lerp(Color(1.,.62,.36),p),gold*.8).lerp(Color(.045,.06,.115),night); var top:=Color(.17,.17,.25).lerp(Color(.13,.33,.68),p).lerp(Color(.22,.24,.42),gold*.5).lerp(Color(.008,.012,.035),night); var w:=weather
	hor=hor.lerp(Color(.40,.43,.46)*(1.-night*.85),w*.7); top=top.lerp(Color(.24,.27,.31)*(1.-night*.9),w*.75)
	if interior=="crypt": sun.visible=false; env.background_mode=Environment.BG_COLOR; env.background_color=Color(.005,.006,.01); env.ambient_light_color=Color(.27,.31,.42).lerp(Color(.60,.50,.40),p); env.ambient_light_energy=lerpf(.85,.80,p); env.fog_light_color=Color(.02,.025,.04).lerp(Color(.08,.055,.035),p); env.fog_density=.022; env.ambient_light_sky_contribution=0.; return
	if interior=="arena": sun.visible=true; env.background_mode=Environment.BG_SKY; sun.light_color=Color(.7,.62,1.).lerp(Color(1.,.86,.6),p); sun.light_energy=1.1; env.ambient_light_color=Color(.42,.34,.62).lerp(Color(.72,.6,.42),p); env.ambient_light_energy=.75; env.fog_light_color=Color(.10,.06,.18).lerp(Color(.35,.25,.14),p); env.fog_density=.008; env.ambient_light_sky_contribution=0.; sun.look_at_from_position(Vector3.ZERO,Vector3(-.4,-1.,-.55)); hor=Color(.20,.09,.34).lerp(Color(.62,.42,.20),p); top=Color(.02,.01,.06).lerp(Color(.10,.07,.12),p); night=1.
	else: sun.visible=true; env.background_mode=Environment.BG_SKY; env.ambient_light_sky_contribution=.35; env.fog_light_color=hor.lerp(top,.15); env.fog_density=lerpf(.0044,.0017,p)+w*.004+night*.001; env.fog_sun_scatter=lerpf(.05,.18,p)*day
	if water_mat: water_mat.set_shader_parameter("sky_col",Vector3(hor.r,hor.g,hor.b)*.8); water_mat.set_shader_parameter("rain",w)
	if terrain_mat: terrain_mat.set_shader_parameter("wet",w)
	if Mats.glass: Mats.glass.emission_energy_multiplier=lerpf(.05,2.2,smoothstep(.35,.9,night))*p
	sky_tick-=_dt
	if sky_tick<=0. or force or shifting:
		sky_tick=6.; var S:={"sun_dir":ld,"sun_col":Vector3(sun.light_color.r,sun.light_color.g,sun.light_color.b)*(1.-w*.8),"top":Vector3(top.r,top.g,top.b),"hor":Vector3(hor.r,hor.g,hor.b),"cover":lerpf(lerpf(.60,.56,p),.92,w),"night":night,"rift":(0. if healed else 1.-p) if interior=="" else 1.,"t":t}
		var cl:=Color(.62,.60,.66).lerp(Color(1.,.99,.97),p).lerp(Color(1.,.62,.45),gold*.7).lerp(Color(.10,.12,.19),night).lerp(Color(.5,.53,.56)*(1.-night*.8),w*.7); var cd:=cl.lerp(top,.5)*.72; S["cloud_lit"]=Vector3(cl.r,cl.g,cl.b); S["cloud_dark"]=Vector3(cd.r,cd.g,cd.b)
		for k in S: skym.set_shader_parameter(k,S[k])
func is_night()->bool: return tod<5.6 or tod>19.2
# ---------------------------------------------------------------- terrain
func _terrain():
	terrain_mat=Mats.shader("terrain",{"splat":load("res://world/splat.png"),"macro":load("res://world/macro.png"),"tnorm":load("res://world/normal.png"),"grass_a":load("res://tex/t_grass_a.jpg"),"dead_a":load("res://tex/t_dead_a.jpg"),"forest_a":load("res://tex/t_forest_a.jpg"),"dirt_a":load("res://tex/t_dirt_a.jpg"),"rock_a":load("res://tex/t_rock_a.jpg"),"rock_n":load("res://tex/t_rock_n.jpg"),"cob_a":load("res://tex/t_cobble_a.jpg"),"cob_n":load("res://tex/t_cobble_n.jpg")})
	for cz in 8:
		for cx in 8:
			var V:=PackedVector3Array(); var N:=PackedVector3Array(); var I:=PackedInt32Array(); V.resize(33*33); N.resize(33*33); var x0:=cx*32; var z0:=cz*32; var o:=Vector3(x0*2-HALF+32,0,z0*2-HALF+32); var lo:=1e9; var hi:=-1e9
			for j in 33: for i in 33:
				var h:=H[(z0+j)*257+x0+i]; V[j*33+i]=Vector3(i*2-32,h,j*2-32); N[j*33+i]=normal(o.x+i*2-32,o.z+j*2-32); lo=minf(lo,h); hi=maxf(hi,h)
			for j in 32: for i in 32: var a:=j*33+i; I.append_array([a,a+1,a+34,a,a+34,a+33])
			var A:=[]; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX]=V; A[Mesh.ARRAY_NORMAL]=N; A[Mesh.ARRAY_INDEX]=I; var ms:=ArrayMesh.new(); ms.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A); ms.surface_set_material(0,terrain_mat)
			var mi:=MeshInstance3D.new(); mi.mesh=ms; mi.position=o; mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if hi-lo>14. else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
		if cz%2==1: await get_tree().process_frame
	var sb:=StaticBody3D.new(); var cs:=CollisionShape3D.new(); var hs:=HeightMapShape3D.new(); hs.map_width=513; hs.map_depth=513; var D:=PackedFloat32Array(); D.resize(513*513)
	for j in 513: for i in 513: D[j*513+i]=height(i-HALF,j-HALF)
	hs.map_data=D; cs.shape=hs; sb.add_child(cs); sb.collision_layer=1; add_child(sb)
func _water():
	water_mat=Mats.shader("water",{"nrm":load("res://tex/water_n.png"),"hmap":hmap}); var m:=MeshInstance3D.new(); var q:=PlaneMesh.new(); q.size=Vector2(250,410); q.subdivide_width=1; m.mesh=q; m.material_override=water_mat; m.position=Vector3(112,WATER,-55); m.cast_shadow=0; add_child(m)
# ---------------------------------------------------------------- arbres
func _mesh_of(p:String)->Mesh:
	var s:Node=load(p).instantiate(); var m:Mesh=s.find_children("*","MeshInstance3D",true,false)[0].mesh; s.free(); return m
func _tree_mesh(k:String)->Mesh:
	var s:Node=load("res://veg/%s.glb"%k).instantiate(); var am:=ArrayMesh.new()
	for mi in s.find_children("*","MeshInstance3D",true,false):
		for i in mi.mesh.get_surface_count():
			var n:String=mi.mesh.surface_get_material(i).resource_name; am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,mi.mesh.surface_get_arrays(i)); am.surface_set_material(am.get_surface_count()-1,_veg_mat(n.get_slice(".",0)))
	s.free(); return am
var vm:={}
func _veg_mat(n:String)->Material:
	if vm.has(n): return vm[n]
	var m:Material
	match n:
		"bark","bark2": m=Mats.shader("bark",{"tex":load("res://tex/trunk_a.jpg"),"nrm":load("res://tex/trunk_n.jpg")})
		"barkfir": m=Mats.shader("bark",{"tex":load("res://tex/barkfir_a.jpg"),"nrm":load("res://tex/barkfir_n.jpg")})
		"leaf": m=Mats.shader("leaf",{"tex":load("res://veg/leaf_atlas.png"),"tint_past":Vector3(1.05,1.12,.80),"keep":.30})
		"leaffir": m=Mats.shader("leaf",{"tex":load("res://veg/fir_atlas.png"),"sway":.12,"keep":.85,"tint_pres":Vector3(.52,.46,.38),"bright":1.35})
		"leafpine": m=Mats.shader("leaf",{"tex":load("res://veg/pine.png"),"sway":.16,"keep":.8,"tint_past":Vector3(1.05,1.12,.95),"tint_pres":Vector3(.52,.45,.38),"bright":1.7})
	vm[n]=m; return m
func _mm(mesh:Mesh,xf:Array,center:Vector3,custom:=[])->MultiMeshInstance3D:
	var mm:=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.use_custom_data=not custom.is_empty(); mm.mesh=mesh; mm.instance_count=xf.size()
	for i in xf.size():
		mm.set_instance_transform(i,Transform3D(xf[i].basis,xf[i].origin-center))
		if custom: mm.set_instance_custom_data(i,custom[i])
	var n:=MultiMeshInstance3D.new(); n.multimesh=mm; n.position=center; add_child(n); return n
func _trees():
	var kinds:Array=data.kinds; var meshes:={}; var info:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://veg/impostor.json")); var col:={"oak":0,"oak2":1,"fir":2,"pine":3}
	for k in ["oak","oak2","fir","pine","bush","bush2"]: meshes[k]=_tree_mesh(k)
	var ch:={}; var far:={}; var imat:=Mats.shader("impostor",{"tex":load("res://veg/impostor.png")}); var sb:=StaticBody3D.new(); add_child(sb); var cyl:=CylinderShape3D.new(); cyl.radius=.38; cyl.height=5.
	for T in data.trees:
		var k:String=kinds[int(T[0])]; var s:float=T[5]
		if k=="fir2": k="fir"; s*=.72
		var p:=Vector3(T[1],T[2],T[3]); var c:=Vector2i(int((p.x+HALF)/48.),int((p.z+HALF)/48.)); var key:=[k,c]; var b:=Basis(Vector3.UP,T[4]).scaled(Vector3(s,s*(.92+fmod(absf(p.x)*7.3,.2)),s)); ch.get_or_add(key,[]).append(Transform3D(b,p))
		if col.has(k):
			var iw:float=info[k][0]; var ih:float=info[k][1]; far.get_or_add(c,[[],[]]); far[c][0].append(Transform3D(b*Basis.from_scale(Vector3(iw,ih,iw)),p)); far[c][1].append(Color(col[k],0,0,0)); var cs:=CollisionShape3D.new(); cs.shape=cyl; cs.position=p+Vector3(0,2.4,0); sb.add_child(cs)
	await get_tree().process_frame
	for key in ch:
		var c:=Vector3(key[1].x*48-HALF+24,0,key[1].y*48-HALF+24); c.y=height(c.x,c.z); var n:=_mm(meshes[key[0]],ch[key],c); var bush:bool=key[0].begins_with("bush"); n.visibility_range_end=55. if bush else 78.; n.visibility_range_end_margin=6.; n.set_meta("bush",bush); tree_near.append(n)
		if bush: n.cast_shadow=0
	var q:=ArrayMesh.new(); var A:=[]; A.resize(Mesh.ARRAY_MAX); var V:=PackedVector3Array(); var U:=PackedVector2Array(); var I:=PackedInt32Array(); var N:=PackedVector3Array()
	for r in 2:
		var d:=Vector3(.5,0,0) if r==0 else Vector3(0,0,.5); var b:=V.size(); V.append_array([-d,d,d+Vector3.UP,-d+Vector3.UP]); U.append_array([Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(0,0)]); I.append_array([b,b+1,b+2,b,b+2,b+3]); for i in 4: N.append(Vector3.UP)
	A[Mesh.ARRAY_VERTEX]=V; A[Mesh.ARRAY_TEX_UV]=U; A[Mesh.ARRAY_INDEX]=I; A[Mesh.ARRAY_NORMAL]=N; q.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A); q.surface_set_material(0,imat)
	for c in far: var ce:=Vector3(c.x*48-HALF+24,0,c.y*48-HALF+24); ce.y=height(ce.x,ce.z); var n:=_mm(q,far[c][0],ce,far[c][1]); n.visibility_range_begin=78.; n.visibility_range_begin_margin=6.; n.cast_shadow=0; tree_far.append(n)
	# rochers et bois mort
	await get_tree().process_frame
	var rk:=["mrock1","mrock2","mrock4","mrock5","boulder","nboulder"]; var rs:=[.55,.5,.7,.6,1.1,1.5]; var rm:=[]; var rch:={}
	for k in rk: rm.append(_mesh_of("res://props/%s.glb"%k))
	for R in data.rocks:
		var i:=int(R[0]); var p:=Vector3(R[1],R[2],R[3]); var s:float=R[5]*rs[i]; var c:=Vector2i(int((p.x+HALF)/64.),int((p.z+HALF)/64.)); rch.get_or_add([i,c],[]).append(Transform3D(Basis(Vector3.UP,R[4]).scaled(Vector3.ONE*s),p))
		if s*2.>.9: var cs:=CollisionShape3D.new(); var sp:=SphereShape3D.new(); sp.radius=rm[i].get_aabb().size.x*.42*s; cs.shape=sp; cs.position=p+Vector3(0,sp.radius*.25,0); sb.add_child(cs)
	for key in rch: var c:=Vector3(key[1].x*64-HALF+32,0,key[1].y*64-HALF+32); c.y=height(c.x,c.z); var n:=_mm(rm[key[0]],rch[key],c); n.visibility_range_end=130.; n.cast_shadow=0
# ---------------------------------------------------------------- herbe
func _card(w:float,h:float,n:=2)->ArrayMesh:
	var am:=ArrayMesh.new(); var A:=[]; A.resize(Mesh.ARRAY_MAX); var V:=PackedVector3Array(); var U:=PackedVector2Array(); var I:=PackedInt32Array(); var N:=PackedVector3Array()
	for r in n:
		var a:=PI*r/n; var d:=Vector3(cos(a),0,sin(a))*w*.5; var b:=V.size(); V.append_array([-d,d,d+Vector3.UP*h,-d+Vector3.UP*h]); U.append_array([Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(0,0)]); I.append_array([b,b+1,b+2,b,b+2,b+3]); for i in 4: N.append(Vector3.UP)
	A[Mesh.ARRAY_VERTEX]=V; A[Mesh.ARRAY_TEX_UV]=U; A[Mesh.ARRAY_INDEX]=I; A[Mesh.ARRAY_NORMAL]=N; am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A); return am
func _grass():
	var L:=[["grass4",1.05,.52,3600,44.,1.,0.,Vector3(1.,1.,1.)],["grass1",.80,.72,2300,52.,.85,0.,Vector3(1.,1.,1.)],["grass2",.75,.50,1500,46.,.8,0.,Vector3(1.,1.,1.)],["grass3",.55,1.0,500,56.,.6,0.,Vector3(1.,1.,1.)],["dry",.9,.75,420,50.,.5,0.,Vector3(1.1,1.,.8)],["fern",1.35,.62,240,56.,.55,0.,Vector3(1.,1.,1.)],["flower1",.42,.34,650,40.,.55,1.,Vector3(1.2,1.2,1.2)],["flower2",.40,.28,420,36.,.5,1.,Vector3(1.2,1.2,1.2)],["nettle",.42,.85,170,50.,.5,0.,Vector3(1.,1.,1.)]]
	var sp:=load("res://world/splat.png"); var ma:=load("res://world/macro.png"); var rng:=RandomNumberGenerator.new(); rng.seed=5
	for i in L.size():
		var g:Array=L[i]; var mat:=Mats.shader("grass",{"tex":load("res://veg/%s.png"%g[0]),"hmap":hmap,"splat":sp,"macro":ma,"size":g[4],"dens":g[5],"past_only":g[6],"tint":g[7],"seedk":float(i)*3.7}); var ms:=_card(g[1],g[2]); ms.surface_set_material(0,mat); var mm:=MultiMesh.new(); mm.transform_format=MultiMesh.TRANSFORM_3D; mm.mesh=ms; mm.instance_count=g[3]; var n:=int(sqrt(g[3])); 
		for k in int(g[3]): var s:=rng.randf_range(.72,1.35); mm.set_instance_transform(k,Transform3D(Basis.from_scale(Vector3(s,s*rng.randf_range(.8,1.2),s)),Vector3(((k%n)+rng.randf())*g[4]/n,0,(int(k/n)+rng.randf())*g[4]/n)))
		var mi:=MultiMeshInstance3D.new(); mi.multimesh=mm; mi.cast_shadow=0; mi.custom_aabb=AABB(Vector3(-600,-50,-600),Vector3(1200,200,1200)); add_child(mi); mi.set_meta("full",g[3]); grass_nodes.append(mi)
# ---------------------------------------------------------------- constructions
var scn:={}
func inst(p:String)->Node3D:
	if not scn.has(p): scn[p]=load(p)
	return scn[p].instantiate()
func place(n:String,pos:Vector3,yaw:float,ag:=-1,sc:=1.0)->Node3D:
	var r:=Node3D.new(); r.name=n; var m:=inst("res://build/%s.glb"%n); Mats.apply(m); r.add_child(m); r.position=pos; r.rotation.y=yaw; r.scale=Vector3.ONE*sc; add_child(r); var jp:="res://build/%s.json"%n
	for mi in m.find_children("*","MeshInstance3D",true,false): mi.visibility_range_end=260. if mi.mesh.get_aabb().size.length()>5. else 75.
	if FileAccess.file_exists(jp):
		var j:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(jp)); var sb:=StaticBody3D.new(); r.add_child(sb)
		for b in j.col: var cs:=CollisionShape3D.new(); var bx:=BoxShape3D.new(); bx.size=Vector3(maxf(b[3],.05),maxf(b[4],.05),maxf(b[5],.05)); cs.shape=bx; cs.transform=Transform3D(Basis(Quaternion(b[6],b[7],b[8],b[9]).normalized()),Vector3(b[0],b[1],b[2])); sb.add_child(cs)
		for k in j.marks: for q in j.marks[k]: marks.get_or_add(n+":"+k,[]).append([r.transform*Vector3(q[0],q[1],q[2]),yaw+q[3],ag])
	if ag>=0: groups[ag].append([r,pos])
	return r
func prop(n:String,pos:Vector3,yaw:=0.0,sc:=1.0,ag:=-1,col:=false,parent:Node=null,tilt:=Vector3.ZERO)->Node3D:
	var m:=inst("res://props/%s.glb"%n); m.position=pos; m.rotation=Vector3(tilt.x,yaw,tilt.z); m.scale=Vector3.ONE*sc; (parent if parent else self).add_child(m)
	for mi in m.find_children("*","MeshInstance3D",true,false):
		var sz:float=mi.mesh.get_aabb().size.length()*sc; mi.visibility_range_end=clampf(sz*38.,28.,170.); if sz<.9: mi.cast_shadow=0
		if col: var sb:=StaticBody3D.new(); var cs:=CollisionShape3D.new(); var bx:=BoxShape3D.new(); var ab:AABB=mi.mesh.get_aabb(); bx.size=ab.size; cs.shape=bx; cs.position=ab.get_center(); sb.add_child(cs); m.add_child(sb)
	if ag>=0: groups[ag].append([m,pos])
	return m
func trimesh(r:Node):
	for mi in r.find_children("*","MeshInstance3D",true,false): var sb:=StaticBody3D.new(); var cs:=CollisionShape3D.new(); cs.shape=mi.mesh.create_trimesh_shape(); sb.add_child(cs); mi.add_child(sb)
func add_fire(p:Vector3,col:=Color(1.,.55,.22),e:=2.2,r:=9.,ag:=-1,flame:=true): fires.append({"p":p,"c":col,"e":e,"r":r,"age":ag,"flame":flame,"ph":randf()*9.})
func _village():
	var L:Array=JSON.parse_string(FileAccess.get_file_as_string("res://world/layout.json")); var k:=0
	for b in L:
		var p:=Vector3(b.x,10.0,b.z); place(b.n,p,b.yaw,1); place(b.ruin,p,b.yaw,0); k+=1
		if k%4==0: await get_tree().process_frame
	for kk in marks: if kk.ends_with(":lamp"): for q in marks[kk]: add_fire(q[0],Color(1.,.62,.3),1.8,8.,1,false); lamps.append(q[0])
	place("well",ground(-10,99),.4); place("stall1",ground(-19,86),.5,1); place("stall2",ground(-1,85),-.45,1); place("stall1",ground(-24,107),2.2,1); place("cart",ground(4,101),1.1,1); place("cart",ground(-46,84),.4,1); place("haystack",ground(-61,83),0,1); place("haystack",ground(-63,79),1,1); place("woodpile",ground(24,95),1.2,1); place("woodpile",ground(-46,127),.2,1)
	for q in [[-27,84,1.],[7,86,-1.],[7,113,-2.2],[-27,115,2.2],[-15,146,3.1],[30,102,-1.5],[-52,104,1.5]]: var n:=place("lamp",ground(q[0],q[1]),q[2],1); add_fire(n.transform*Vector3(.55,2.2,0),Color(1.,.66,.34),2.,10.,1,false); prop("lantern",n.transform*Vector3(.55,2.28,0),0,1.,1)
	for q in [[30,99,1.55],[33,99,1.55],[36,99.5,1.4],[-58,106,1.6],[-61.2,105.7,1.6],[-7,148,.1],[-7.2,151,.05],[-20,150,.0],[-4,60,.2],[9,57,.3],[-28,60,-.8],[44,80,.6],[43,115,2.2],[40,118,2.3],[-66,92,.9]]: place("fence",ground(q[0],q[1]),q[2],1)
	for q in [["barrels",-31,104,.3],["barrel",-32.5,90.5,0],["crate1",-20.5,84.4,.4],["crate2",-18,88.2,1.2],["basket",-20,86.6,.3],["crate1",0,83.2,-.5],["crate2",1.6,86.6,.4],["barrel",13.2,94.6,.2],["bucket",-8.4,99.6,1.],["bucket",12.6,88.,.4],["bench",-13.5,79.,3.2],["bench",-6.6,79.,3.1],["barrel",4,125.4,0],["crate2",10.6,105.4,.8],["spinwheel",-17.7,127.2,.6],["pot",-31.4,116.2,0],["pot",9.4,127,0],["stool",-30,94.6,0],["table1",-30.4,99.8,1.55]]: prop(q[0],ground(q[1],q[2],.02),q[3],1.,1,q[0] in ["barrels","barrel","table1"])
	for q in [["apple",-20.3,87.1],["apple",-20.1,87.],["apple",-20.2,86.9]]: prop(q[0],ground(q[1],q[2],.12),randf()*6,1.,1)
	for q in marks.get("stall1:goods",[])+marks.get("stall2:goods",[]): var n:String=["basket","bowl","vase1","vase3","apple","pot","goblets","books"][randi()%8]; prop(n,q[0],randf()*6,1.,1)
	for q in marks.get("forge:fire",[]): add_fire(q[0],Color(1.,.45,.15),3.,9.,1)
	for q in [["log1",-19,85,.5,1.],["crate1",-20,88,2.,1.],["barrel",12,96,1.,1.],["log2",-3,86,1.2,.8],["stump",26,103,0,1.2],["roots",-33,85,1.,1.2],["log1",3,120,2.2,1.3],["mrock1",5,92,0,.35],["mrock4",-24,98,2.,.4],["cart",0,0,0,0]]: if q[0]!="cart": prop(q[0],ground(q[1],q[2],-.05),q[3],q[4],0,q[0] in ["log2","stump","mrock1","mrock4"])
	place("sign",ground(-26,75),0.); place("sign",ground(6,72),1.2)
	place("pier",ground(57,99,0)+Vector3(0,-.6,0),1.35,1)
func _landmarks():
	var B:Array=data.places.bridge; var yb:float=B[2]-PI/2; place("bridge",Vector3(B[0],15.05,B[1]),yb,1); place("bridge_r",Vector3(B[0],15.05,B[1]),yb,0)
	for q in marks.get("bridge:lamp",[]): prop("lantern",q[0]-Vector3(0,.28,0),0,1.2,1); add_fire(q[0]+Vector3(0,.1,0),Color(1.,.66,.34),1.6,8.,1,false)
	var C:=ground(-110,-70); place("stones",C,0,1); place("stones_r",C,0,0); add_fire(C+Vector3(0,2.2,0),Color(.3,.65,1.),1.8,9.,-1,false)
	var F:=Vector3(140,27,-160); var fy:=-PI/4
	for a in 2: var n:=place("fort_r" if a==0 else "fort",F,fy,a); trimesh(n)
	var ff:=Transform3D(Basis(Vector3.UP,fy),F); var d:=prop("castledoor",ff*Vector3(0,.0,24.6),fy,1.5,1,true); d.name="PorteFort"
	for q in [["statue",0,-15,0,1.5,-1],["firepit",0,2,0,1.2,-1],["barrels",-14,8,.4,1.,1],["crate1",-12,11,.2,1.2,-1],["crate2",-13.5,12.4,1.,1.2,-1],["barrel",13,-9,0,1.,-1],["barrel",13.9,-8.2,0,1.,-1],["log2",8,9,.6,1.2,0],["mrock1",-8,-6,.4,.6,0],["cliff2",14,12,1.,1.,0],["bench",3,3.5,-2.4,1.,1],["bench",-3,3.5,2.4,1.,1],["mrock2",16,-15,0,.7,0],["roots",-15,-14,0,1.2,0]]: prop(q[0],ff*Vector3(q[1],-.02,q[2]),fy+q[3],q[4],q[5],q[0]!="roots")
	add_fire(ff*Vector3(0,.5,2),Color(1.,.5,.2),3.2,12.,-1); marks["fort:tf"]=[[F,fy,-1]]
	for s in [-1,1]: add_fire(ff*Vector3(s*4.2,2.6,26.6),Color(1.,.5,.2),2.4,9.,1)
	# cimetière
	var M:=ground(-150,146); place("mausoleum",M,PI); var rng:=RandomNumberGenerator.new(); rng.seed=9
	for i in 26:
		var gx:=-172.+(i%7)*6.4+rng.randf_range(-.8,.8); var gz:=116.+int(i/7)*6.+rng.randf_range(-.8,.8)
		if absf(gx+151)<4.2: continue
		place("grave%d"%rng.randi_range(1,3),ground(gx,gz,-.05),PI+rng.randf_range(-.2,.2),0 if i%4!=0 else -1)
	for q in [[-162,140,.3,1.3],[-138,142,2.,1.1],[-168,128,1.,1.]]: prop("roots",ground(q[0],q[1],-.1),q[2],q[3],0)
	prop("statue",ground(-158,138),PI,1.1,-1,true); prop("statue",ground(-142,138),PI,1.1,-1,true)
	for s in [-1,1]: add_fire(ground(-150+s*2.6,140.6,1.9),Color(.35,1.,.55),1.4,8.,0)
	# falaises et carrière
	for q in [[-108,-198,1.2,3.4,"cliff1"],[-62,-204,.1,3.8,"cliff2"],[-88,-212,0.,4.,"cliff1"],[-118,-176,1.9,3.2,"cliff2"],[-56,-182,-1.4,3.,"cliff1"],[20,-60,2.1,1.6,"cliff2"],[52,-104,.4,1.7,"cliff1"],[178,24,1.7,2.6,"cliff1"],[-160,8,.5,1.7,"cliff2"]]: prop(q[4],ground(q[0],q[1],-1.2),q[2],q[3],-1,true)
	for q in [["crate1",-84,-168],["crate2",-82.6,-167],["barrel",-86,-167.4],["table1",-88,-171]]: prop(q[0],ground(q[1],q[2]),randf()*6,1.,-1,true)
	# arbre-pont vers l'îlot : n'existe que si la graine a été plantée dans le Passé
	var a0:=Vector3(50.5,0,95.); var a1:=Vector3(96.,0,84.5); var mid:=(a0+a1)*.5; mid.y=8.3; var tb:=place("trunkbridge",mid,atan2(a1.x-a0.x,a1.z-a0.z)); tb.name="ArbrePont"; tb.visible=false; set_meta("trunk",tb); _col(tb,false)
	prop("statue",ground(99,84),-1.9,.9,-1,true); prop("mrock2",ground(105,89,-.2),0,.8,-1,true)
	for q in [[-134,42,.2,1.6],[-146,26,1.2,1.4],[-131,28,2.2,1.5]]: prop("roots",ground(q[0],q[1],-.1),q[2],q[3],0)
	for q in [["log2",-120,52,.7,1.6],["log1",-98,60,1.4,1.5],["stump",-126,40,0,1.4],["log2",-60,-4,.3,1.3],["log1",30,150,1.,1.6]]: prop(q[0],ground(q[1],q[2],-.1),q[3],q[4],-1,q[0]=="log2")
func _interiors():
	var O:=Vector3(0,-300,0); place("crypt",O,0); place("crypt_floor",O,0,1); place("crypt_gate",O,0,1)
	for q in marks["crypt:torch"]: add_fire(q[0],Color(1.,.55,.22),2.6,11.,1); add_fire(q[0],Color(.25,.6,1.),1.3,9.,0)
	for s in [-4.,4.]: prop("candles",O+Vector3(s,0,-60),0,1.2,-1)
	for q in [["vase1",-10,-20],["vase3",-10.6,-21],["vase1",11,-22],["roots",13,-26],["candlestick",-14.6,-24]]: prop(q[0],O+Vector3(q[1],0.02,q[2]),0,1.,-1 if q[0]!="roots" else 0)
	var A:=Vector3(700,-300,0); place("arena",A,0)
	for q in marks["arena:torch"]: add_fire(q[0],Color(.7,.4,1.),2.4,10.,0); add_fire(q[0],Color(1.,.7,.3),2.4,10.,1)
	for g in [["gear1",Vector3(-30,-6,-24),Vector3(1.2,0,.4),.12],["gear2",Vector3(28,4,-26),Vector3(1.5,.3,0),-.2],["gear3",Vector3(20,12,-34),Vector3(1.5,.3,0),.35],["gear1",Vector3(34,-12,18),Vector3(.3,0,1.1),-.1],["gear2",Vector3(-34,10,14),Vector3(.2,0,-1.3),.22],["gear1",Vector3(0,-14,0),Vector3(0,0,0),.05],["gear3",Vector3(-14,16,-32),Vector3(1.4,0,0),-.4],["gear2",Vector3(6,20,-44),Vector3(1.5,0,0),.15]]: var n:=place(g[0],A+g[1],0); n.rotation=g[2]; for mi in n.find_children("*","MeshInstance3D",true,false): mi.visibility_range_end=0.; gears.append([n.get_child(0),g[3]])
# ---------------------------------------------------------------- effets d'ambiance
func _particles(n:int,life:float,tex_:Texture2D,sz:float,col:Color,add:=true)->GPUParticles3D:
	var p:=GPUParticles3D.new(); p.amount=n; p.lifetime=life; var q:=QuadMesh.new(); q.size=Vector2(sz,sz); var m:=StandardMaterial3D.new(); m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture=tex_; m.albedo_color=col; m.vertex_color_use_as_albedo=true; m.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES; m.billboard_keep_scale=true
	if add: m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	q.material=m; p.draw_pass_1=q; return p
func _fx():
	motes=_particles(70,7.,Fx.soft(),.07,Color(1.,.9,.6,.8)); var pm:=ParticleProcessMaterial.new(); pm.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents=Vector3(16,5,16); pm.gravity=Vector3(0,.03,0); pm.initial_velocity_min=.1; pm.initial_velocity_max=.5; pm.direction=Vector3(1,.2,.3); pm.spread=80; pm.color_ramp=Fx.fade(Color.WHITE); pm.turbulence_enabled=true; pm.turbulence_noise_strength=.6; motes.process_material=pm; motes.visibility_aabb=AABB(Vector3(-25,-10,-25),Vector3(50,20,50)); add_child(motes)
	rain=GPUParticles3D.new(); rain.amount=700; rain.lifetime=.75; var q:=QuadMesh.new(); q.size=Vector2(.018,.75); var m:=StandardMaterial3D.new(); m.shading_mode=0; m.transparency=1; m.albedo_color=Color(.75,.82,.9,.28); m.billboard_mode=BaseMaterial3D.BILLBOARD_FIXED_Y; q.material=m; rain.draw_pass_1=q; pm=ParticleProcessMaterial.new(); pm.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents=Vector3(13,1,13); pm.gravity=Vector3.ZERO; pm.direction=Vector3(.08,-1,0); pm.spread=1.; pm.initial_velocity_min=16; pm.initial_velocity_max=20; rain.process_material=pm; rain.emitting=false; rain.visibility_aabb=AABB(Vector3(-20,-16,-20),Vector3(40,32,40)); add_child(rain)
	for i in 6:
		var l:=OmniLight3D.new(); l.visible=false; l.shadow_enabled=false; add_child(l); var fl:=_particles(16,.75,Fx.flame(),.5,Color(1.,.75,.45,.9)); pm=ParticleProcessMaterial.new(); pm.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; pm.emission_sphere_radius=.12; pm.gravity=Vector3(0,1.8,0); pm.initial_velocity_min=.3; pm.initial_velocity_max=.8; pm.direction=Vector3.UP; pm.spread=15; pm.scale_min=.5; pm.scale_max=1.; pm.scale_curve=Fx.curve([1.,.75,.15]); pm.color_ramp=Fx.fade(Color(1,1,1)); fl.process_material=pm; fl.emitting=false; add_child(fl); fire_pool.append([l,fl,null])
var fire_t:=0.0
func _fires(dt:float):
	fire_t-=dt; var c:=cam_target.global_position if cam_target else Vector3.ZERO
	if fire_t<=0.:
		fire_t=.4; var L:=[]
		for f in fires: if f.age<0 or f.age==age: var d:float=f.p.distance_squared_to(c); if d<1600.: L.append([d,f])
		L.sort_custom(func(a,b): return a[0]<b[0]); var want:=L.slice(0,fire_pool.size()).map(func(x): return x[1])
		for s in fire_pool: if s[2]!=null and not want.has(s[2]): s[2]=null; s[0].visible=false; s[1].emitting=false
		for f in want:
			if fire_pool.any(func(s): return is_same(s[2],f)): continue
			for s in fire_pool: if s[2]==null: s[2]=f; s[0].position=f.p+Vector3(0,.25,0); s[0].light_color=f.c; s[0].omni_range=f.r; s[0].visible=true; s[1].position=f.p; s[1].emitting=f.flame; s[1].visible=f.flame; (s[1].draw_pass_1.material as StandardMaterial3D).albedo_color=Color(f.c.r,f.c.g*1.15,f.c.b*1.4,.9); break
	var dim:=1. if interior!="" or is_night() else .55
	for s in fire_pool: if s[2]!=null: s[0].light_energy=s[2].e*dim*(.82+.18*sin(t*9.+s[2].ph)+.1*sin(t*23.+s[2].ph*2.))
# ---------------------------------------------------------------- changement d'époque
func _col(n:Node,on:bool):
	for c in n.find_children("*","CollisionShape3D",true,false): c.set_deferred("disabled",not on)
func _show(n:Node3D,on:bool): n.visible=on; _col(n,on)
func set_age(a:int,instant:=false,origin:=Vector3.ZERO):
	age=a
	if instant:
		for g in 2: for e in groups[g]: if is_instance_valid(e[0]): _show(e[0],g==a)
		RenderingServer.global_shader_parameter_set("g_age_new",float(a)); RenderingServer.global_shader_parameter_set("g_age_old",float(a)); RenderingServer.global_shader_parameter_set("g_wave_on",0.); age_blend=a; shifting=false; wave_r=9999.; trunk_state(); _daylight(0.,true); age_changed.emit(a); return
	RenderingServer.global_shader_parameter_set("g_age_old",float(1-a)); RenderingServer.global_shader_parameter_set("g_age_new",float(a)); RenderingServer.global_shader_parameter_set("g_wave_on",1.); wave_p=origin; wave_r=.5; shifting=true; pending=[]
	for g in 2: for e in groups[g]: if is_instance_valid(e[0]): pending.append([Vector2(e[1].x-origin.x,e[1].z-origin.z).length() if absf(e[1].y-origin.y)<100. else 0.,e[0],g==a])
	var tb:Node3D=get_meta("trunk"); var tv:bool=a==0 and Game.flag("graine")
	if tb.visible!=tv: pending.append([Vector2(tb.position.x-origin.x,tb.position.z-origin.z).length(),tb,tv])
	pending.sort_custom(func(x,y): return x[0]<y[0]); age_changed.emit(a)
func trunk_state(): var tb:Node3D=get_meta("trunk"); _show(tb,age==0 and Game.flag("graine"))
func _process(dt:float):
	if not ready_: return
	t+=dt*tscale; RenderingServer.global_shader_parameter_set("g_time",t)
	if cam_target: RenderingServer.global_shader_parameter_set("g_player",cam_target.global_position); motes.global_position=cam_target.global_position+Vector3(0,2.5,0); rain.global_position=cam_target.global_position+Vector3(0,9,0)
	if interior=="": tod=fmod(tod+dt*tscale*24./day_len,24.)
	if shifting:
		wave_r+=dt*(26.+wave_r*2.4); RenderingServer.global_shader_parameter_set("g_wave",Vector4(wave_p.x,wave_p.y,wave_p.z,wave_r)); age_blend=move_toward(age_blend,float(age),dt*1.1)
		while pending and pending[0][0]<wave_r: var e=pending.pop_front(); if is_instance_valid(e[1]): _show(e[1],e[2])
		if wave_r>620.: shifting=false; age_blend=age; RenderingServer.global_shader_parameter_set("g_wave_on",0.); RenderingServer.global_shader_parameter_set("g_age_old",float(age)); sky_tick=0.
	weather_t-=dt
	if weather_t<=0.: weather_t=randf_range(100,240); set_meta("wx",1. if randf()<(.30 if age==1 else .42) else 0.)
	weather=move_toward(weather,float(get_meta("wx",0.)) if interior=="" else 0.,dt*.06); rain.emitting=weather>.35 and interior==""; RenderingServer.global_shader_parameter_set("g_wind",1.+weather*1.4)
	_daylight(dt); _fires(dt)
	if interior=="arena": for g in gears: g[0].rotate_object_local(Vector3.UP,g[1]*dt*tscale)
func set_quality(q:int):
	quality=q; var gd:float=[.35,.7,1.][q]
	for g in grass_nodes: g.multimesh.visible_instance_count=int(g.get_meta("full")*gd) if q<2 else -1
	sun.directional_shadow_max_distance=[32.,46.,75.][q]; sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL if q==0 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; env.glow_enabled=q>0
	var d:float=[46.,56.,82.][q]
	for n in tree_near: n.visibility_range_end=d*(.7 if n.get_meta("bush") else 1.); n.cast_shadow=0 if n.get_meta("bush") or q==0 else 1
	for n in tree_far: n.visibility_range_begin=d
