shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
varying float height;
void vertex() {
	height = VERTEX.y;
}
void fragment() {
	vec2 cell = floor(4.0*UV);
	float id = cell.x + 4.0*cell.y;
	vec3 paint = texture(atlas, UV).rgb;
	if (id==0.) paint = vec3(.034,.031,.04);
	if (id==1.) paint = vec3(.061,.083,.125);
	if (id==3.) paint = vec3(.046,.76,.53);
	if (id==5.) paint = vec3(1.,.582,.009);
	if (id==9.) paint = vec3(1.,.026,.036);
	if (id==14.) paint = vec3(.49,.22,.85);
	float rim = 1.-clamp(dot(NORMAL,VIEW),0.,1.);
	rim = rim*rim*rim;
	bool glass = id==13.;
	if (glass) {
		paint = mix(vec3(.021,.34,.64),vec3(.132,.73,.975),smoothstep(.85,2.,height));
		paint += vec3(.07,.101,.116)*smoothstep(.25,.62,NORMAL.y);
	}
	vec3 ao = mix(vec3(1.),COLOR.rgb,.72);
	ALBEDO = paint*ao;
	ROUGHNESS = glass ? .24 : (id==0. ? .72 : .39);
	SPECULAR = glass ? .3 : .41;
	EMISSION = paint*ao*(glass ? .31 : .094)+rim*vec3(.115,.128,.16);
	if (id==8. || id==9.) EMISSION += paint*.21;
}
