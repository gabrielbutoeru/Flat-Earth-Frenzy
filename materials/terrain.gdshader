shader_type spatial;
// Materiale procedurale per il terreno: scacchiera in coordinate mondo,
// un colore per le superfici orizzontali (erba) e uno per i lati (terra).
// La scacchiera aiuta a leggere distanze e altezze durante i salti.

// Colori di default presi dalla palette dei blocchi Kenney.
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
	// Spinge leggermente il punto "dentro" la superficie per evitare sfarfallii
	// quando una faccia cade esattamente sul bordo di una casella.
	vec3 p = floor((world_pos - world_normal * 0.01) / tile_size);
	float checker = mod(p.x + p.y + p.z, 2.0);
	float top = smoothstep(0.55, 0.8, world_normal.y);
	vec3 a = mix(side_color, top_color, top);
	vec3 b = mix(side_color_alt, top_color_alt, top);
	ALBEDO = mix(a, b, checker);
	ROUGHNESS = roughness_value;
}
