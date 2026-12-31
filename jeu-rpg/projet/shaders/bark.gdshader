shader_type spatial;
render_mode specular_disabled;
#include "res://shaders/ages.gdshaderinc"
uniform sampler2D tex: source_color, filter_linear_mipmap;
uniform sampler2D nrm: hint_normal, filter_linear_mipmap;
varying vec3 wp; varying float hy;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; hy=VERTEX.y; float w=COLOR.r; vec3 d=vec3(sin(g_time*1.3+wp.x*.35+wp.z*.2),0.,cos(g_time*1.1+wp.z*.4))*w*w*.22*g_wind; VERTEX+=inverse(mat3(MODEL_MATRIX))*d; }
void fragment(){ vec3 c=texture(tex,UV).rgb; float age=age_at(wp); float l=dot(c,vec3(.33)); ALBEDO=mix(mix(c,vec3(l),.6)*vec3(.50,.48,.5),c*.92,age)*mix(.45,1.,smoothstep(-.1,1.4,hy)); NORMAL_MAP=texture(nrm,UV).xyz; ROUGHNESS=.95; EMISSION=vec3(.35,.75,1.)*ring_at(wp)*1.5; }
