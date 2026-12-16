shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled;
uniform vec3 felt : source_color = vec3(.055,.435,.46);
uniform vec3 piping : source_color = vec3(.97,.754,.358);
uniform bool yard = false;
void fragment() {
	float edge = abs(UV.y);
	float w = max(fwidth(edge),.001);
	float binding = smoothstep(.83-w,.83+w,edge)-smoothstep(.885-w,.885+w,edge);
	float ticks = smoothstep(.68-w,.68+w,edge)-smoothstep(.704-w,.704+w,edge);
	float blend = 1.-smoothstep(.018,.19,w);
	float v = abs(fract(UV.x/5.6+.5)-.5)*5.6;
	float dist = abs(v+edge*1.25-.36);
	float stitch = 1.-smoothstep(.04,.04+max(.012,fwidth(dist)),dist);
	float weave = .024*cos(UV.x*41.)*sin(UV.y*79.)*blend;
	vec3 cloth = felt*(1.-.24*edge*edge+weave);
	ALBEDO = mix(cloth,piping,clamp(binding+.55*ticks+.63*stitch,0.,1.)*blend);
	if (yard) {
		float offset = floor(UV.y+.999)*.56;
		vec2 tile = vec2(UV.x*.87+offset,UV.y);
		vec2 lip = abs(fract(tile)-.5);
		vec2 aa = max(fwidth(tile),vec2(.0001));
		vec2 mortar = smoothstep(vec2(.471)-aa,vec2(.495)+aa,lip);
		float light = sin(dot(floor(tile),vec2(23.42,113.41)));
		float chip = cos(UV.x*21.)*sin(UV.y*42.)*blend;
		vec3 rock = vec3(.91,.646,.36)*(1.+light*.068+chip*.028-.28*edge*edge);
		ALBEDO = mix(rock,vec3(.46,.29,.135),max(mortar.x,mortar.y));
	}
	ROUGHNESS = .91;
}
