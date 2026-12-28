shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;
uniform float density;
void fragment() {
	ALBEDO=vec3(.034,.037,.052);
	ALPHA=density*(1.-smoothstep(.08,.5,length(UV-.5)));
}
