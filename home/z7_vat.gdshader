shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform sampler2D flecks : repeat_enable, filter_linear_mipmap;
varying vec2 world;
void vertex(){
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
	vec2 drift = vec2(.036,-.018)*TIME;
	vec2 wobble = texture(flecks,world*.125+drift).gb-.5;
	float foam = texture(flecks,world*.173-drift+wobble*.124).g;
	vec2 edge = abs(UV-.5)*2.;
	float border = smoothstep(.878,1.,max(edge.x,edge.y));
	float ring = 0.;
	vec2 grid = world*.726+wobble*.035;
	float seed = fract(dot(floor(grid),vec2(.416,.72)));
	float progress = fract(seed+TIME*.48);
	float r = length(fract(grid)-.5);
	float width = max(.018,fwidth(r));
	ring = (1.-smoothstep(.006,.006+width,abs(r-.227*progress)))*(1.-progress);
	vec3 liquid = mix(vec3(.012,.205,.226),vec3(.039,.668,.471),smoothstep(.27,.75,foam));
	liquid = mix(liquid,vec3(.305,.978,.697),ring+.55*border);
	ALBEDO = liquid;
	EMISSION = liquid*.24;
	SPECULAR = .42;
	ROUGHNESS = .24;
}
