shader_type spatial;
// Pianeta "caramella" sullo sfondo dei livelli spaziali: bande morbide e
// leggermente ondulate, crateri facoltativi e un bordo luminoso che lo stacca
// dal cielo nero.
render_mode diffuse_lambert_wrap, specular_disabled, fog_disabled;

uniform vec3 color_a : source_color = vec3(0.95, 0.45, 0.75);
uniform vec3 color_b : source_color = vec3(0.85, 0.3, 0.62);
uniform float stripes = 7.0;
uniform float stripe_amount : hint_range(0.0, 1.0) = 1.0;
uniform float craters : hint_range(0.0, 1.0) = 0.0;
uniform vec3 crater_color : source_color = vec3(0.75, 0.1, 0.15);
uniform float crater_freq = 3.0;
uniform vec3 rim_color : source_color = vec3(1.0, 0.7, 0.95);
uniform float glow = 0.18;

varying vec3 lp;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

void vertex() {
	lp = normalize(VERTEX);
}

void fragment() {
	float lat = lp.y + 0.06 * sin(lp.x * 4.0 + lp.z * 3.0);
	float band = smoothstep(0.35, 0.65, 0.5 + 0.5 * sin(lat * stripes * 3.14159));
	vec3 col = mix(color_a, color_b, band * stripe_amount);
	if (craters > 0.0) {
		vec3 p = lp * crater_freq;
		vec3 c = floor(p);
		float best = 10.0;
		float h = 0.0;
		for (int x = -1; x <= 1; x++) for (int y = -1; y <= 1; y++) for (int z = -1; z <= 1; z++) {
			vec3 cell = c + vec3(float(x), float(y), float(z));
			float hc = hash(cell);
			vec3 o = cell + vec3(hash(cell + 1.7), hash(cell + 7.3), hash(cell + 3.9));
			float d = length(p - o) / (0.25 + 0.3 * hc);
			if (d < best) { best = d; h = hc; }
		}
		float inside = (1.0 - smoothstep(0.85, 1.0, best)) * step(0.45, h);
		float lip = smoothstep(0.75, 0.95, best) * (1.0 - smoothstep(0.95, 1.15, best)) * step(0.45, h);
		col = mix(col, crater_color, inside * craters);
		col += vec3(0.12) * lip * craters;
	}
	ALBEDO = col;
	ROUGHNESS = 0.9;
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = col * glow + rim_color * fres * 0.8;
}
