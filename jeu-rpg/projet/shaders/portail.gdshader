shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D nz: repeat_enable, filter_linear_mipmap;
void fragment(){ vec2 p=UV*2.-1.; float r=length(p); float a=atan(p.y,p.x); float s=texture(nz,vec2(a*.3183+r*.8-TIME*.10,r*.6-TIME*.22)).r; float s2=texture(nz,vec2(-a*.3183+r*.5+TIME*.06,r*1.4+TIME*.12)).r; float v=smoothstep(.35,.85,s*.7+s2*.5)*smoothstep(1.,.82,r); vec3 c=mix(vec3(.25,.10,.75),vec3(1.,.75,.40),pow(1.-r,1.5)+s2*.3); ALBEDO=c*(v*1.8+exp(-r*r*7.)*1.3+smoothstep(.10,.0,abs(r-.93))*.8)*step(r,1.); ALPHA=1.; }
