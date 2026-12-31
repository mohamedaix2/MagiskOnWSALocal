shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert_wrap, vertex_lighting;
#include "res://shaders/ages.gdshaderinc"
#define LODT(T,U) max(0.,.5*log2(max(dot(dFdx(U*vec2(textureSize(T,0))),dFdx(U*vec2(textureSize(T,0)))),dot(dFdy(U*vec2(textureSize(T,0))),dFdy(U*vec2(textureSize(T,0)))))))
uniform sampler2D tex: source_color, filter_linear_mipmap, repeat_disable;
varying vec3 wp; varying vec3 o; varying float hsh;
void vertex(){ o=MODEL_MATRIX[3].xyz; hsh=h21(o.xz*.37); wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; UV.x=(UV.x+INSTANCE_CUSTOM.x)/4.; NORMAL=normalize(inverse(mat3(MODEL_MATRIX))*normalize(vec3(wp.x-o.x,(wp.y-o.y)*.35+1.5,wp.z-o.z))); }
void fragment(){ vec4 c=texture(tex,UV); float age=age_at(wp); float leaf=smoothstep(.0,.03,c.g-c.r*.93); float k=mix(mix(1.,.62*(.4+hsh),leaf),2.,age); if(c.a*(1.+LODT(tex,UV)*.12)<.4||fract(sin(dot(floor(UV*vec2(420.,120.)),vec2(12.99,78.2)))*437.5)>k) discard; float l=dot(c.rgb,vec3(.35,.5,.15)); ALBEDO=mix(mix(c.rgb,vec3(l)*1.9,.75)*vec3(.62,.46,.32),c.rgb*(.86+hsh*.35),age)*1.35; BACKLIGHT=ALBEDO*.3; }
