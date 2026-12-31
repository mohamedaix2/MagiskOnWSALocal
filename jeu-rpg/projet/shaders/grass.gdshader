shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert_wrap, vertex_lighting, world_vertex_coords;
#include "res://shaders/ages.gdshaderinc"
#define LODT(T,U) max(0.,.5*log2(max(dot(dFdx(U*vec2(textureSize(T,0))),dFdx(U*vec2(textureSize(T,0)))),dot(dFdy(U*vec2(textureSize(T,0))),dFdy(U*vec2(textureSize(T,0)))))))
// herbe infinie : la grille suit le joueur, hauteur et densité lues dans les cartes
global uniform vec3 g_player;
uniform sampler2D tex: source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D hmap: filter_linear, repeat_disable;
uniform sampler2D splat: filter_linear, repeat_disable;
uniform sampler2D macro: filter_linear, repeat_disable;
uniform float size=60.;
uniform vec3 tint=vec3(1.);
uniform float past_only=0.;
uniform float dens=1.;
uniform float seedk=0.;
varying float ag; varying float shade; varying vec3 gcol;
void vertex(){
	vec2 b=vec2(MODEL_MATRIX[3].x,MODEL_MATRIX[3].z); vec2 c=g_player.xz; vec2 p=c+mod(b-c+size*.5,size)-size*.5; float r=h21(floor(p*7.)+seedk); vec2 uv=(p+256.)/512.; float y=textureLod(hmap,(p+257.)/514.,0.).r; vec4 s=textureLod(splat,uv,0.); vec3 m=textureLod(macro,uv,0.).rgb; ag=age_at(vec3(p.x,y,p.y));
	float d=distance(p,c); float k=(1.-smoothstep(size*.36,size*.49,d))*step(s.g*1.7+s.b*mix(1.7,3.,ag)+s.a*1.6+s.r*.55,.55+r*.2)*step(4.35,y); k*=step(r,dens*mix(.55+.5*m.g,1.,past_only)); k*=mix(1.,mix(1.-smoothstep(.42,.6,m.b)*.75,1.,ag),1.); k*=mix(1.,ag,past_only); k*=mix(.72,1.,ag);
	float a=r*6.283; mat2 q=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a))); vec3 v=VERTEX-MODEL_MATRIX[3].xyz; v.xz=q*v.xz; float w=UV.y<.5?1.:0.; float t=g_time; vec2 wd=vec2(sin(t*1.7+p.x*.25+p.y*.18)+.5*sin(t*3.9+p.x*.8),cos(t*1.3+p.y*.3))*.10*g_wind; vec2 away=p-c; float pd=length(away); vec2 bend=normalize(away+.001)*smoothstep(1.1,.2,pd)*.35; v*=k; v.xz+=(wd+bend)*w*k; v.y-=length(bend)*w*.45*k; vec3 W=vec3(p.x,y-.05,p.y)+v; shade=mix(.45,1.12,w)*mix(.7,1.,m.r); gcol=mix(vec3(.80,.70,.46),vec3(.92,1.12,.68),ag)*(.78+r*.42);
	VERTEX=W; NORMAL=vec3(0.,1.,0.);
}
void fragment(){ vec4 c=texture(tex,UV); if(c.a*(1.+LODT(tex,UV)*.16)<.38) discard; float l=dot(c.rgb,vec3(.35,.5,.15)); ALBEDO=mix(mix(vec3(l)*1.5,c.rgb,.35),c.rgb,ag)*gcol*tint*shade*1.55; BACKLIGHT=ALBEDO*.5; ROUGHNESS=1.; }
