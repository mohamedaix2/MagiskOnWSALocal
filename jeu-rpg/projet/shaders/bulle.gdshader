shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 col=vec3(1.,.8,.4); uniform float k=1.;
void fragment(){ float f=pow(1.-abs(dot(NORMAL,VIEW)),2.4); float g=abs(sin(UV.y*40.+TIME*2.))*abs(sin(UV.x*60.-TIME)); ALBEDO=col*(f*1.5+smoothstep(.86,1.,g)*.5+.05)*k; ALPHA=1.; }
