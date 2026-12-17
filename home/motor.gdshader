shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
varying float height;
varying vec3 local;
// MSAA can extrapolate UVs beyond thin bevels. Never change palette
// across a triangle, even on a grazing view of its edge.
varying flat vec2 paint_cell;
void vertex() {
	paint_cell = floor(UV*4.);
	local = VERTEX;
	height = VERTEX.y;
}
void fragment() {
	vec2 uv_safe = clamp(UV*4.-paint_cell,.048,.952)/4.+paint_cell/4.;
	vec2 cell = paint_cell;
	float id = cell.x + 4.0*cell.y;
	vec3 paint = texture(atlas, uv_safe).rgb;
	if (id==0.) paint = vec3(.034,.031,.04);
	if (id==1.) paint = vec3(.061,.083,.125);
	if (id==3.) paint = vec3(.046,.76,.53);
	if (id==5.) paint = vec3(.985,.433,.041);
	if (id==9.) paint = vec3(1.,.026,.036);
	if (id==14.) paint = vec3(.49,.22,.85);
	float rim = 1.-clamp(dot(NORMAL,VIEW),0.,1.);
	rim = rim*rim*rim;
	bool glass = id==13.;
	if (glass) {
		vec3 reflection=reflect(-VIEW,NORMAL);
		paint = mix(vec3(.021,.036,.061),vec3(.182,.297,.365),smoothstep(1.186,2.064,height));
		float streak=smoothstep(.8,.911,sin(6.31*(local.x+local.z)-local.y*4.3));
		paint+=vec3(.077,.086,.099)*streak+.079*max(0.,reflection.y);
		// Seat silhouettes in the tinted rear glass.
		vec2 p = vec2(abs(local.x)-.372,height-1.465);
		paint*=1.-.34*(1.-smoothstep(.12,.214,length(max(abs(p)-vec2(.052,.126),vec2(0.)))));
	}
	vec3 ao = mix(vec3(1.),COLOR.rgb,.72);
	ALBEDO = paint*ao;
	ROUGHNESS = glass ? .39 : (id==0. ? .79 : .49);
	SPECULAR = glass ? .21 : .26;
	EMISSION = paint*ao*(glass ? .093 : .055)+rim*vec3(.115,.128,.16);
	if (id==8. || id==9.) EMISSION += paint*.21;
}
