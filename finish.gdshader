shader_type spatial;
render_mode cull_disabled;
uniform vec3 repaint=vec3(-1.0);
varying vec3 point;
varying vec4 surface;
void vertex(){
	point=VERTEX;
	surface=COLOR;
}
// A lightweight reflection of the sky, roadside towers and treeline,
// evaluated from the camera direction so it moves across curved panels.
vec3 street(vec3 ray){
	float u=ray.x*4.7+ray.z*3.3;
	float block=floor(u*2.);
	float tower=.052+.234*fract(sin(block*31.34)*413.72);
	float level=smoothstep(tower-.012,tower+.012,ray.y);
	vec3 sky=mix(vec3(.95,.86,.72),vec3(.29,.59,.94),smoothstep(.02,.72,ray.y));
	vec3 city=mix(vec3(.082,.11,.15),vec3(.39,.426,.45),smoothstep(-.04,.09,ray.y));
	city+=.1*step(.35,fract(u*10.))*step(.58,fract(ray.y*33.));
	return mix(city,sky,level);
}
void fragment(){
	vec3 color=surface.rgb;
	vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	vec3 eye=normalize(mat3(INV_VIEW_MATRIX)*VIEW);
	vec3 reflected=reflect(-eye,n);
	float fresnel=pow(1.-clamp(abs(dot(n,eye)),0.,1.),3.);
	float rough=.58;
	float shine=.3;
	vec3 light=vec3(0.);
	if(surface.a<.22){
		light=color*.66;
		rough=.22;
	}else if(surface.a<.43 || distance(color,vec3(32.,55.,73.)/255.)<.008){
		color=vec3(.029,.049,.07);
		light=street(reflected)*(.34+.26*fresnel)*vec3(.77,.91,1.);
		light+=.044*smoothstep(.30,.86,n.y);
		rough=.19;
		shine=.62;
	}else if(surface.a<.75){
		if(repaint.r>=0.) color=repaint;
		float occlusion=smoothstep(.12,.92,point.y);
		color*=.63+.17*occlusion;
		light=street(reflected)*(.064+.28*fresnel+.12*max(n.y,0.))*occlusion;
		float flank=abs(n.x)*smoothstep(.2,.65,point.y);
		color*=1.-flank*.26*(1.-smoothstep(.73,.88,point.y));
		light+=vec3(.077,.089,.1)*flank*exp(-abs(point.y-.856)*42.);
		light+=color*.055;
		rough=.244;
		shine=.64;
	}else if(color.b>.51 && abs(color.b-color.r)<.14){
		color*=.65;
		light=street(reflected)*.25;
		rough=.264;
		shine=.83;
	}else if(color.r>.32 && color.g<.14){
		rough=.25;
		light=color*.16;
	}
	ALBEDO=color;
	EMISSION=light;
	ROUGHNESS=rough;
	SPECULAR=shine;
}
