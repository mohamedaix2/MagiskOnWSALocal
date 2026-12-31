class_name Fx
# Textures et effets générés par calcul
static var c:={}
static func _rad(f:Callable,n:=64)->ImageTexture:
	var i:=Image.create(n,n,true,Image.FORMAT_RGBA8)
	for y in n: for x in n: i.set_pixel(x,y,f.call(Vector2(x+.5,y+.5)/n*2.-Vector2.ONE))
	i.generate_mipmaps(); return ImageTexture.create_from_image(i)
static func soft()->Texture2D:
	if not c.has("soft"): c.soft=_rad(func(p:Vector2): var d:=clampf(1.-p.length(),0,1); return Color(1,1,1,d*d))
	return c.soft
static func spark()->Texture2D:
	if not c.has("spark"): c.spark=_rad(func(p:Vector2): var d:=clampf(1.-p.length(),0,1); return Color(1,1,1,clampf(pow(d,3.)*1.2+d*.12/(absf(p.x*p.y)*60.+.25),0,1)))
	return c.spark
static func flame()->Texture2D:
	if not c.has("flame"):
		var ns:=FastNoiseLite.new(); ns.frequency=.05; ns.seed=4
		c.flame=_rad(func(p:Vector2): var q:=Vector2(p.x*(1.25+maxf(0,-p.y)*1.1),p.y*.95+.05); var d:=clampf(1.-q.length()+ns.get_noise_2d(p.x*60,p.y*60)*.35,0,1); d=smoothstep(.05,.75,d); return Color(1.,.35+.65*d,.10+.6*d*d,d))
	return c.flame
static func smoke()->Texture2D:
	if not c.has("smoke"):
		var ns:=FastNoiseLite.new(); ns.frequency=.03; ns.seed=8; ns.fractal_octaves=4
		c.smoke=_rad(func(p:Vector2): var d:=clampf(1.-p.length()+ns.get_noise_2d(p.x*70,p.y*70)*.55,0,1); return Color(1,1,1,smoothstep(.1,.9,d)*.8))
	return c.smoke
static func ring()->Texture2D:
	if not c.has("ring"): c.ring=_rad(func(p:Vector2): var d:=p.length(); return Color(1,1,1,clampf(exp(-pow((d-.80)*14.,2))+exp(-pow((d-.62)*30.,2))*.5,0,1)),128)
	return c.ring
static func rune()->Texture2D:
	if not c.has("rune"):
		c.rune=_rad(func(p:Vector2):
			var d:=p.length(); var a:=atan2(p.y,p.x); var v:=0.
			for q in [[.94,60.],[.86,70.],[.52,60.],[.20,50.]]: v+=exp(-pow((d-q[0])*q[1],2))
			if d>.86 and d<.94: v+=.8 if fmod(a*18./PI+100.,1.)<.35 else 0.
			for k in 3: var b:=a+k*TAU/3.; var w:=cos(fmod(b+TAU*4.,TAU/3.)-PI/3.)*d; if d<.86: v+=exp(-pow((w-.43)*46.,2))
			for k in 12: var e:=Vector2(cos(k*TAU/12.),sin(k*TAU/12.))*.69; v+=exp(-pow(p.distance_to(e)*20.,2))
			return Color(1,1,1,clampf(v,0,1)),256)
	return c.rune
static func fade(col:Color)->GradientTexture1D:
	var g:=Gradient.new(); g.offsets=PackedFloat32Array([0,.15,.6,1]); g.colors=PackedColorArray([Color(col,0),col,Color(col,.7),Color(col,0)]); var t:=GradientTexture1D.new(); t.gradient=g; t.width=64; return t
static func curve(v:Array)->CurveTexture:
	var k:=Curve.new()
	for i in v.size(): k.add_point(Vector2(float(i)/(v.size()-1),v[i]))
	var t:=CurveTexture.new(); t.curve=k; t.width=64; return t
