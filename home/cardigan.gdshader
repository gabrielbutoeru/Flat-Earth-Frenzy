shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform sampler2D uniform_map : source_color, filter_linear_mipmap_anisotropic;
varying vec3 local;
void vertex(){
	local = VERTEX;
}
void fragment(){
	vec3 source = texture(uniform_map,UV).rgb;
	float dark = 1.-smoothstep(.043,.185,max(max(source.r,source.g),source.b));
	float jacket = smoothstep(.19,.28,local.y)*(1.-smoothstep(.59,.66,local.y))*dark;
	vec2 weave = local.xy*31.;
	float fade = 1.-smoothstep(.18,.7,max(fwidth(weave.x),fwidth(weave.y)));
	vec2 seam = smoothstep(vec2(.395),vec2(.46),abs(fract(weave)-.5));
	vec3 tweed = (vec3(.195,.035,.109)+source*1.35)*(1.+fade*.25*(seam.x+seam.y));
	ALBEDO = mix(source,tweed,jacket);
	ROUGHNESS = mix(.51,.91,jacket);
	SPECULAR = .21;
}
