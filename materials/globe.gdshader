shader_type spatial;
// Pianeta "tondo" procedurale (il nemico Globo): oceani, continenti e calotte.

uniform vec3 ocean_color : source_color = vec3(0.16, 0.42, 0.88);
uniform vec3 land_color : source_color = vec3(0.35, 0.72, 0.32);
uniform vec3 ice_color : source_color = vec3(0.95, 0.97, 1.0);
uniform float land_amount : hint_range(-0.5, 0.5) = 0.1;

varying vec3 dir;

void vertex() {
	dir = normalize(VERTEX);
}

float blobs(vec3 q) {
	return sin(q.x * 5.0 + sin(q.y * 4.0 + 1.3))
		* sin(q.y * 4.5 + sin(q.z * 5.0))
		* sin(q.z * 4.0 + sin(q.x * 3.0 + 2.0));
}

void fragment() {
	float v = blobs(dir) + 0.5 * blobs(dir * 2.3 + vec3(3.1));
	float land = smoothstep(land_amount - 0.02, land_amount + 0.02, v);
	vec3 col = mix(ocean_color, land_color, land);
	float ice = smoothstep(0.8, 0.84, abs(dir.y));
	ALBEDO = mix(col, ice_color, ice);
	ROUGHNESS = mix(0.35, 0.85, land);
}
