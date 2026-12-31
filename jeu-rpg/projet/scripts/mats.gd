class_name Mats
# Bibliothèque de matériaux partagés (une seule instance par matière : moins d'appels de dessin)
static var cache:={}
static var glass:StandardMaterial3D
static var glow:StandardMaterial3D
const ROUGH:={"stone":.9,"castle":.9,"crypt":.82,"mossy":.95,"plaster":.95,"damaged":.95,"timber":.85,"planks":.88,"door":.8,"clay":.8,"slate":.6,"thatch":1.,"floor":.75,"metal":.45,"rock":.92,"cloth":.95,"cloth2":.95,"fort_wall":.92,"fort_trim":.9,"fort_plaster":.95}
const BRI:={"timber":1.9,"planks":1.6,"castle":1.45,"stone":1.4,"slate":1.5,"mossy":1.3,"crypt":1.3,"plaster":1.15,"thatch":1.4,"rock":1.2}
static func tex(n:String)->Texture2D: return load("res://tex/"+n) if ResourceLoader.exists("res://tex/"+n) else null
static func get_mat(n:String)->Material:
	if cache.has(n): return cache[n]
	var m:=StandardMaterial3D.new(); m.vertex_color_use_as_albedo=true; m.roughness=ROUGH.get(n,.9); m.metallic_specular=.4; m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC if n in ["floor","castle","fort_wall"] else BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var src:=n
	match n:
		"glass": m.albedo_color=Color(.10,.12,.14); m.roughness=.12; m.metallic_specular=.8; m.emission_enabled=true; m.emission=Color(1.,.62,.25); m.emission_energy_multiplier=.05; glass=m; cache[n]=m; return m
		"glow": m.albedo_color=Color(.2,.6,1.); m.emission_enabled=true; m.emission=Color(.25,.65,1.); m.emission_energy_multiplier=2.6; glow=m; cache[n]=m; return m
		"gold": m.albedo_color=Color(.95,.72,.30); m.metallic=.85; m.roughness=.38; src="metal"; m.albedo_color=Color(2.6,1.95,.85)
		"bronze": m.metallic=.75; m.roughness=.42; src="metal"; m.albedo_color=Color(2.1,1.4,.75)
		"metal": m.metallic=.7
		"cloth2": src="cloth"; m.albedo_color=Color(.55,.95,1.5)
		"hay": src="thatch"; m.albedo_color=Color(1.15,1.05,.72)
		"trunk","t_bark": src="trunk" if n=="trunk" else "bark"
		"face": m.albedo_texture=tex("face_a.png"); m.roughness=.6; m.emission_enabled=true; m.emission_texture=m.albedo_texture; m.emission=Color(1.,.85,.6); m.emission_energy_multiplier=.12; cache[n]=m; return m
	if BRI.has(n): m.albedo_color=Color(1,1,1)*float(BRI[n])
	m.albedo_texture=tex(src+"_a.jpg"); var nn:=tex(src+"_n.jpg")
	if nn: m.normal_enabled=true; m.normal_texture=nn; m.normal_scale=1.1
	if m.albedo_texture==null: push_warning("texture absente "+n); m.albedo_color=Color(.6,.55,.5)
	cache[n]=m; return m
static func apply(root:Node)->Node:
	for c in root.find_children("*","MeshInstance3D",true,false):
		var ms:Mesh=c.mesh
		for i in ms.get_surface_count(): c.set_surface_override_material(i,get_mat(ms.surface_get_material(i).resource_name if ms.surface_get_material(i) else "rock"))
	return root
static func shader(path:String,params:={})->ShaderMaterial:
	var m:=ShaderMaterial.new(); m.shader=load("res://shaders/"+path+".gdshader")
	for k in params: m.set_shader_parameter(k,params[k])
	return m
