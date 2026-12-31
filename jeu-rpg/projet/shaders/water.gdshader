shader_type spatial;
render_mode specular_schlick_ggx, cull_disabled, depth_draw_always;
#include "res://shaders/ages.gdshaderinc"
uniform sampler2D nrm: hint_normal, filter_linear_mipmap;
uniform sampler2D hmap: filter_linear, repeat_disable;
uniform vec3 sky_col=vec3(.5,.6,.7);
uniform float rain=0.;
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
	float h=texture(hmap,(wp.xz+257.)/514.).r; float dep=max(0.,wp.y-h); float t=g_time; vec3 a=texture(nrm,wp.xz*.09+vec2(t*.012,t*.008)).xyz*2.-1.; vec3 b=texture(nrm,wp.xz*.23+vec2(-t*.02,t*.014)).xyz*2.-1.; vec3 n=normalize(vec3((a.xy+b.xy*.7)*(.15+rain*.2),1.)); float age=age_at(wp); vec3 vn=normalize((VIEW_MATRIX*vec4(n.x,n.z*1.6,n.y,0.)).xyz); float f=pow(1.-clamp(dot(vn,VIEW),0.,1.),4.5);
	vec3 deep=mix(vec3(.018,.03,.032),vec3(.01,.075,.095),age); vec3 shal=mix(vec3(.075,.085,.055),vec3(.06,.21,.19),age); vec3 c=mix(shal,deep,smoothstep(0.,3.2,dep)); float foam=smoothstep(.38,.0,dep+a.x*.16-.02*sin(t*1.6+wp.x*.4))*.55;
	ALBEDO=mix(c,vec3(.75),foam); EMISSION=sky_col*(f*.10+.005)+vec3(.35,.75,1.)*ring_at(wp)*2.; NORMAL=vn; ROUGHNESS=.10+foam*.6; SPECULAR=.38; METALLIC=0.; ALPHA=clamp(smoothstep(0.,.5,dep)*.55+smoothstep(.4,3.,dep)*.42+f*.3,0.,.985);
}
