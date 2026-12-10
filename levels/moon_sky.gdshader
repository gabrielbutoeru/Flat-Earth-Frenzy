shader_type sky;
// Cielo lunare: nero, pieno di stelle, con una lieve fascia lattea.
// I colori sono regolabili (SpaceVibes lo rende indaco con nebulose viola).

uniform vec3 base_color : source_color = vec3(0.005, 0.006, 0.018);
uniform vec3 band_color : source_color = vec3(0.04, 0.036, 0.07);
uniform vec3 nebula_color : source_color = vec3(0.0);

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float stars(vec3 dir, float cells, float density) {
	vec3 p = dir * cells;
	vec3 c = floor(p);
	float h = hash(c);
	if (h < 1.0 - density) {
		return 0.0;
	}
	vec3 o = vec3(hash(c + 1.7), hash(c + 7.3), hash(c + 3.9)) * 0.5 + 0.25;
	float d = length(fract(p) - o);
	float twinkle = 0.7 + 0.3 * sin(TIME * (1.0 + h * 3.0) + h * 40.0);
	return smoothstep(0.22, 0.0, d) * (h - (1.0 - density)) / density * twinkle;
}

void sky() {
	vec3 d = EYEDIR;
	vec3 col = base_color;
	// Fascia lattea inclinata.
	float band = exp(-pow(dot(d, normalize(vec3(0.3, 1.0, 0.45))) * 4.0, 2.0));
	col += band_color * band;
	// Nebulose: macchie morbide di colore lungo la fascia.
	float neb = sin(d.x * 5.0 + 1.3) * sin(d.z * 4.0 - 0.7) * sin(d.y * 6.0 + 2.1);
	col += nebula_color * smoothstep(0.0, 0.6, neb) * (0.4 + band);
	float s = stars(d, 160.0, 0.05) + stars(d, 70.0, 0.03) * 1.5 + stars(d, 300.0, 0.08 * band) * 0.8;
	col += vec3(0.95, 0.95, 1.0) * s * 2.0;
	// Sole: un disco bianco abbagliante.
	if (LIGHT0_ENABLED) {
		float sun = dot(d, LIGHT0_DIRECTION);
		col += vec3(1.0, 0.98, 0.92) * (smoothstep(0.9993, 0.9996, sun) * 6.0 + pow(max(sun, 0.0), 300.0) * 0.6);
	}
	COLOR = col;
}
