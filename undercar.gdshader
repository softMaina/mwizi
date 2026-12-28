shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;
void fragment(){
	vec2 edge=abs(UV-.5)*2.;
	float d=length(max(edge-vec2(.58,.69),vec2(0.))*vec2(1.,1.4));
	ALBEDO=vec3(.012,.015,.022);
	ALPHA=.8*(1.-smoothstep(.0,.43,d));
}
