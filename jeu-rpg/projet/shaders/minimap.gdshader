shader_type canvas_item;
uniform sampler2D map: filter_linear_mipmap; uniform vec2 c; uniform float a; uniform float dark; uniform float age;
void fragment(){ vec2 p=UV*2.-1.; float r=length(p); vec2 q=vec2(p.x*cos(a)+p.y*sin(a),-p.x*sin(a)+p.y*cos(a)); vec3 m=texture(map,c+q*.121).rgb; float l=dot(m,vec3(.33)); m=mix(mix(vec3(l),m,.45)*vec3(.80,.78,.95),m*vec3(1.08,1.02,.88),age); m=mix(m,vec3(.05,.05,.08),dark*.86); m=mix(pow(m*1.55,vec3(.82)),m,dark); m*=1.-.35*r*r; COLOR=vec4(m,smoothstep(1.,.985,r)); }
