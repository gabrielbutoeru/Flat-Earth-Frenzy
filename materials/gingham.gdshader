shader_type spatial;
// Tessuto a quadretti (vichy) procedurale, per la camicia del protagonista.
// Il motivo è calcolato nello spazio dell'oggetto, quindi segue il personaggio
// quando si muove. Proiezione "triplanare": funziona su qualunque forma.

uniform vec3 color_white : source_color = vec3(0.96, 0.94, 0.92);
uniform vec3 color_single : source_color = vec3(0.88, 0.45, 0.48);
uniform vec3 color_cross : source_color = vec3(0.74, 0.07, 0.14);
// Righe per unità: più alto = quadretti più piccoli.
uniform float frequency = 9.0;

varying vec3 local_pos;
varying vec3 local_normal;

void vertex() {
	local_pos = VERTEX;
	local_normal = NORMAL;
}

// Onda quadra con bordi ammorbiditi (evita lo sfarfallio da lontano).
float stripe(float x) {
	float w = max(fwidth(x), 0.0001);
	return clamp((abs(fract(x) - 0.5) - 0.25) / w + 0.5, 0.0, 1.0);
}

vec3 gingham(vec2 p) {
	float a = stripe(p.x * frequency);
	float b = stripe(p.y * frequency);
	return mix(mix(color_white, color_single, a), mix(color_single, color_cross, a), b);
}

void fragment() {
	vec3 w = pow(abs(local_normal), vec3(4.0));
	w /= (w.x + w.y + w.z);
	vec3 col = gingham(local_pos.zy) * w.x
		+ gingham(local_pos.xz) * w.y
		+ gingham(local_pos.xy) * w.z;
	ALBEDO = col;
	ROUGHNESS = 0.85;
}
