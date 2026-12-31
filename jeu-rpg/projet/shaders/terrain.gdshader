shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://shaders/ages.gdshaderinc"
uniform sampler2D splat: repeat_disable, filter_linear_mipmap;
uniform sampler2D macro: repeat_disable, filter_linear_mipmap;
uniform sampler2D tnorm: repeat_disable, filter_linear_mipmap;
uniform sampler2D grass_a: source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D dead_a: source_color, filter_linear_mipmap;
uniform sampler2D forest_a: source_color, filter_linear_mipmap;
uniform sampler2D dirt_a: source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D rock_a: source_color, filter_linear_mipmap;
uniform sampler2D rock_n: hint_normal, filter_linear_mipmap;
uniform sampler2D cob_a: source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D cob_n: hint_normal, filter_linear_mipmap;
uniform float wet=0.;
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
	vec2 uv=(wp.xz+256.)/512.; vec4 s=texture(splat,uv); vec3 m=texture(macro,uv).rgb; vec3 tn=texture(tnorm,uv).xyz*2.-1.; vec3 n=normalize(vec3(tn.x,sqrt(max(.02,1.-dot(tn.xy,tn.xy))),tn.y));
	float age=age_at(wp); vec2 t=wp.xz; float var=mix(.72,1.18,m.g);
	float dl=texture(dead_a,t*.021).g; 
	vec3 g=texture(grass_a,t*.36).rgb*mix(.75,1.35,texture(grass_a,t*.047).g*1.6); vec3 pas=g*var*vec3(.86,1.06,.62);
	vec3 col=pas;
	if(age<.99){ vec3 dd=texture(dead_a,t*.31).rgb*vec3(.52,.47,.42)*mix(.55,1.45,dl); vec3 pr=mix(g*vec3(.62,.60,.44)*var,dd,smoothstep(.30,.62,m.b)); col=mix(pr,col,age); }
	if(s.r>.02){ vec3 f=texture(forest_a,t*.42).rgb*mix(vec3(.75,.72,.75),vec3(1.0,1.02,.8),age)*var; col=mix(col,f,smoothstep(.25,.75,s.r+(f.g-.12)*.8)); }
	float rough=.95; vec3 nn=n;
	if(s.g>.02){ vec3 d=texture(dirt_a,t*.30).rgb*mix(.8,1.1,m.g); float w=smoothstep(.22,.62,s.g+(d.r-.3)*.9); col=mix(col,d*mix(.78,1.,age),w); }
	if(s.b>.02){ vec3 c=texture(cob_a,t*.34).rgb; vec3 cn=texture(cob_n,t*.34).xyz*2.-1.; float w=smoothstep(.35,.65,s.b+(c.r-.35)*.7-(1.-age)*(m.b-.35)*1.1); col=mix(col,c*mix(vec3(.68,.70,.62),vec3(1.02,.98,.92),age),w); nn=normalize(nn+vec3(cn.x,0.,-cn.y)*w*.9); rough=mix(rough,.72,w); }
	if(s.a>.02){ vec2 ru=abs(n.x)>abs(n.z)?wp.zy:wp.xy; ru=n.y>.8?t:ru; vec3 r=texture(rock_a,ru*.13).rgb*mix(.7,1.25,texture(rock_a,ru*.031+.3).g*1.7); vec3 rn=texture(rock_n,ru*.13).xyz*2.-1.; float w=smoothstep(.3,.6,s.a+(r.g-.3)*.5); col=mix(col,r*mix(vec3(.72,.75,.82),vec3(1.),age),w); nn=normalize(nn+(abs(n.x)>abs(n.z)?vec3(0.,rn.y,rn.x):vec3(rn.x,rn.y,0.))*w*.7); rough=mix(rough,.86,w); float sn=smoothstep(47.,58.,wp.y+(r.g-.3)*14.+n.y*9.-6.)*smoothstep(.35,.62,n.y)*.92; col=mix(col,vec3(.80,.85,.93),sn); }
	ALBEDO=col*mix(.62,1.,m.r)*1.35; ALBEDO*=mix(1.,.62,wet); ROUGHNESS=mix(rough,.35,wet*.8); SPECULAR=.35; NORMAL=normalize((VIEW_MATRIX*vec4(nn,0.)).xyz); AO=m.r; AO_LIGHT_AFFECT=.25;
	EMISSION=vec3(.35,.75,1.)*ring_at(wp)*2.2;
}
