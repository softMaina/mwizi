shader_type sky;
uniform float dusk;
float hash(vec2 p) {
	vec3 a=fract(vec3(p.xyx)*.1031);
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float noise(vec2 p){
	vec2 i=floor(p);
	vec2 u=fract(p);
	u=u*u*(3.-2.*u);
	return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),u.x),u.y);
}
void sky(){
	float h=max(EYEDIR.y,.001);
	vec2 p=EYEDIR.xz/(h+.03)*3.7;
	float cloud=noise(p)*.54+noise(p*2.11)*.27+noise(p*4.13)*.13+noise(p*8.4)*.06;
	vec3 day=mix(vec3(1.,.889,.716),vec3(.16,.52,.87),smoothstep(.0,.47,h));
	COLOR=mix(day,vec3(.995,.973,.924),smoothstep(.53,.75,cloud)*.76*smoothstep(.03,.126,h));
	COLOR=mix(COLOR,mix(vec3(.98,.29,.124),vec3(.05,.038,.175),smoothstep(0.,.32,h)),dusk);
}
