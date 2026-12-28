shader_type spatial;
uniform float scroll;
uniform float wet;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float hash(vec2 p) {
	vec3 a=fract(vec3(p.xyx)*.1031);
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
void fragment(){
	vec2 p=vec2(world.x,world.z-scroll);
	float grain=hash(floor(p*76.))-.5;
	float lane=abs(mod(p.x,3.5)-1.75);
	float rut=smoothstep(.06,.52,abs(lane-.79));
	float shade=.116+.034*rut+.061*grain+.018*hash(floor(p*vec2(6.,.17)));
	ALBEDO=vec3(.91,.937,1.)*shade;
	float pools=smoothstep(.27,.83,hash(floor(p*vec2(2.,.41))));
	ALBEDO=mix(ALBEDO, vec3(.063,.09,.123)+vec3(.09,.115,.14)*pools,wet);
	ROUGHNESS=mix(.87,.12,wet);
}
