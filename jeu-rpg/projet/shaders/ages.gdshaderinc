// Deux époques : 0 = Présent (ruine), 1 = Passé (intact). L'onde temporelle remplace l'une par l'autre.
global uniform float g_age_new;
global uniform float g_age_old;
global uniform vec4 g_wave;
global uniform float g_wave_on;
global uniform float g_time;
global uniform float g_wind;
float age_at(vec3 wp){ float d=distance(wp.xz,g_wave.xz); return mix(g_age_new,g_age_old,smoothstep(g_wave.w-2.5,g_wave.w+2.5,d)*g_wave_on); }
float ring_at(vec3 wp){ return g_wave_on*exp(-abs(distance(wp,g_wave.xyz)-g_wave.w)*.55); }
float h21(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
