shader_type sky;
uniform sampler2D noise_tex: filter_linear_mipmap, repeat_enable;
uniform vec3 sun_dir=vec3(.3,.6,.4); uniform vec3 sun_col=vec3(1.,.9,.7); uniform vec3 top=vec3(.12,.3,.62); uniform vec3 hor=vec3(.6,.72,.82); uniform vec3 cloud_lit=vec3(1.); uniform vec3 cloud_dark=vec3(.5,.55,.62); uniform float cover=.45; uniform float night=0.; uniform float rift=0.; uniform float t=0.;
float fb(vec2 p){ return texture(noise_tex,p).r*.52+texture(noise_tex,p*2.7+.3).r*.27+texture(noise_tex,p*6.1+.7).r*.14+texture(noise_tex,p*14.3+.2).r*.07; }
void sky(){
	vec3 d=EYEDIR;
	vec4 o=vec4(0.); {
		 if(d.y>.015){ vec2 p=d.xz/(d.y+.12)*.13+vec2(t*.0011,t*.0006); float n=fb(p); float c=smoothstep(.80-cover*.55,1.06-cover*.55,n); float n2=fb(p+normalize(sun_dir.xz+.001)*.03); float lit=clamp(.55+(n-n2)*4.,0.,1.); float sd=max(dot(d,sun_dir),0.); o.rgb=mix(cloud_dark,cloud_lit,lit)+sun_col*pow(sd,10.)*.35*(1.-c*.6); o.a=c*smoothstep(.015,.16,d.y); }
	} {
		float y=max(d.y,0.); vec3 c=mix(hor,top,pow(y,.48)); float sd=max(dot(d,sun_dir),0.); c+=sun_col*(pow(sd,6.)*.14+pow(sd,60.)*.25)*(1.-night*.6); float disk=smoothstep(.9994,.9998,sd); c+=sun_col*disk*mix(9.,2.2,night);
		if(night>.02){ vec2 p=d.xz/(abs(d.y)+.35)*3.2; float s=texture(noise_tex,p*1.7).g; float s2=texture(noise_tex,p*5.3+.4).g; c+=vec3(.9,.95,1.)*smoothstep(.80,.93,s*.5+s2*.62)*night*1.4*smoothstep(0.,.2,d.y); }
		if(rift>.01){ vec2 p=d.xz/(abs(d.y)+.3); float a=atan(p.y,p.x); float r=length(p-vec2(.35,-.75)); float f=texture(noise_tex,vec2(a*.16+t*.004,r*.35-t*.01)).r; c+=vec3(.55,.18,.75)*exp(-abs(r-.32-f*.18)*9.)*rift*.9*step(0.,d.y); }
		c=mix(c,o.rgb,o.a*.94);
		COLOR=mix(c,hor,smoothstep(.12,-.02,d.y)*.85);
	}
}
