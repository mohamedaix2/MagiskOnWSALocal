shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert_wrap;
#include "res://shaders/ages.gdshaderinc"
#define LODT(T,U) max(0.,.5*log2(max(dot(dFdx(U*vec2(textureSize(T,0))),dFdx(U*vec2(textureSize(T,0)))),dot(dFdy(U*vec2(textureSize(T,0))),dFdy(U*vec2(textureSize(T,0)))))))
uniform sampler2D tex: source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 tint_past=vec3(1.);
uniform vec3 tint_pres=vec3(.62,.42,.24);
uniform float keep=.55;
uniform float sway=.22;
uniform float bright=1.5;
varying vec3 wp; varying float hsh;
void vertex(){
	vec3 o=MODEL_MATRIX[3].xyz; hsh=h21(o.xz*.37+floor(VERTEX.xz*2.)*.013); wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; float w=COLOR.r; float t=g_time; 
	vec3 d=vec3(sin(t*1.3+wp.x*.35+wp.z*.2),sin(t*2.1+wp.x*.9+wp.y)*.35,cos(t*1.1+wp.z*.4))*w*w*sway*g_wind+vec3(sin(t*5.+wp.y*3.+wp.x*2.),0.,cos(t*4.3+wp.x*3.))*.03*w*g_wind;
	VERTEX+=(inverse(mat3(MODEL_MATRIX))*d);
}
void fragment(){
	vec4 c=texture(tex,UV); float age=age_at(wp); float a=c.a*(1.+LODT(tex,UV)*.09); float cut=.42; float k=mix(keep*(.25+hsh*1.2),2.,age); if(a<cut||smoothstep(.12,.88,.5+.5*sin(UV.x*97.+hsh*40.+3.*sin(UV.y*71.))*sin(UV.y*89.+3.*sin(UV.x*63.+hsh*17.)))>k) discard;
	vec3 past=c.rgb*tint_past*(.86+hsh*.35); float lum=dot(c.rgb,vec3(.35,.5,.15)); vec3 pres=mix(c.rgb,vec3(lum)*2.1,.75)*tint_pres*(.7+hsh*.6);
	ALBEDO=mix(pres,past,age)*bright; if(!FRONT_FACING) NORMAL=-NORMAL; NORMAL=normalize(mix(NORMAL,(VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz,.15)); ROUGHNESS=.9; BACKLIGHT=ALBEDO*.45; EMISSION=vec3(.35,.75,1.)*ring_at(wp)*1.5;
}
