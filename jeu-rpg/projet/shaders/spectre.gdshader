shader_type spatial;
render_mode blend_add, cull_back, depth_draw_always, unshaded, shadows_disabled;
uniform vec3 col=vec3(.35,.8,1.); uniform float k=1.; uniform sampler2D tex: source_color, hint_default_white;
void fragment(){ float f=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),1.8); vec3 c=texture(tex,UV).rgb; ALBEDO=(col*(f*1.4+.10)+c*col*.55)*k*(.85+.15*sin(TIME*3.+UV.y*9.)); }
