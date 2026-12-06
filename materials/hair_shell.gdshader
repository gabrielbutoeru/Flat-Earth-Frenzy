shader_type spatial;
// "Corona" di capelli: un guscio attorno alla testa ritagliato dallo shader.
// Copre nuca e lati, lascia scoperta la fronte e la cima (calvizie!),
// con il bordo superiore ondulato come nel disegno di riferimento.

uniform vec3 hair_color : source_color = vec3(0.2, 0.13, 0.1);
// Altezze in coordinate locali della mesh (0 = centro della sfera).
uniform float top = 0.13;
uniform float bottom = -0.32;
// Altezza minima vicino alle orecchie (le basette finiscono sopra l'orecchio).
uniform float bottom_front = 0.01;
uniform float wave_height = 0.035;
uniform float wave_count = 9.0;
// Angolo (radianti, misurato dalla nuca) oltre il quale non ci sono capelli.
uniform float max_angle = 1.95;

varying vec3 local_pos;

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	float angle = atan(local_pos.x, local_pos.z); // 0 = nuca, ±PI = viso
	float a = abs(angle);
	float edge_top = top + wave_height * sin(angle * wave_count) - smoothstep(1.4, max_angle, a) * 0.05;
	float edge_bottom = mix(bottom, bottom_front, smoothstep(1.1, 1.6, a));
	edge_bottom += wave_height * 0.6 * sin(angle * wave_count + 1.5);
	if (a > max_angle || local_pos.y > edge_top || local_pos.y < edge_bottom) {
		discard;
	}
	ALBEDO = hair_color;
	ROUGHNESS = 0.9;
}
