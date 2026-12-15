shader_type spatial;
// World aligned tiles with a fine rim and horizontal strata on the cliffs.
uniform vec3 top_color : source_color = vec3(0.37, 0.80, 0.56);
uniform vec3 top_color_alt : source_color = vec3(0.34, 0.75, 0.52);
uniform vec3 side_color : source_color = vec3(0.93, 0.60, 0.42);
uniform vec3 side_color_alt : source_color = vec3(0.88, 0.55, 0.38);
uniform float tile_size = 2.0;
uniform float roughness_value : hint_range(0.0, 1.0) = 0.9;
varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float tile = max(tile_size, 0.01);
	vec3 p = floor((world_pos - world_normal * 0.01) / tile);
	float checker = mod(p.x + p.y + p.z, 2.0);
	float top = smoothstep(0.55, 0.8, world_normal.y);
	vec3 base = mix(mix(side_color, side_color_alt, checker),
		mix(top_color, top_color_alt, checker), top);
	vec2 uv = world_pos.xz;
	if (abs(world_normal.y) < 0.7) {
		uv = abs(world_normal.x) > abs(world_normal.z) ? world_pos.zy : world_pos.xy;
	}
	vec2 grid = uv / tile;
	vec2 cell = fract(grid);
	vec2 edge = min(cell, 1.0 - cell);
	float distance_to_edge = min(edge.x, edge.y);
	float aa = max(fwidth(grid.x), fwidth(grid.y));
	float detail = 1.0 - smoothstep(0.05, 0.2, aa);
	float seam = 1.0 - smoothstep(0.012, 0.025 + aa, distance_to_edge);
	float rim = 1.0 - smoothstep(0.035, 0.055 + aa, distance_to_edge);
	float strata_phase = fract(world_pos.y / (tile * 0.5));
	float strata = 1.0 - smoothstep(0.025, 0.065 + aa, min(strata_phase, 1.0 - strata_phase));
	base *= 1.0 + detail * (0.045 * rim - 0.13 * seam - 0.075 * strata * (1.0 - top));
	ALBEDO = base;
	ROUGHNESS = roughness_value;
}
