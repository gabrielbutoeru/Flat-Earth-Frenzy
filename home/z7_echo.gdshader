shader_type spatial;
render_mode diffuse_lambert_wrap;
varying float y;
void vertex(){
	y = (MODEL_MATRIX*vec4(VERTEX,1.)).y;
}
void fragment(){
	float rim = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
	float scan = smoothstep(.91,1.,fract(y*5.-TIME*.73));
	ALBEDO = vec3(.022,.224,.258)+vec3(.11,.35,.32)*scan;
	EMISSION = vec3(.08,.98,.69)*(.076+rim+.14*scan);
	ROUGHNESS = .4;
}
