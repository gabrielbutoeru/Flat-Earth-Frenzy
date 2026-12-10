shader_type spatial;
render_mode unshaded;
// Fondale dipinto del set lunare: cielo nero-blu, stelle dipinte a mano
// (puntini un po' grossi) e un alone in basso. Sembra finto, apposta.

uniform vec3 top : source_color = vec3(0.02, 0.03, 0.1);
uniform vec3 bottom : source_color = vec3(0.12, 0.14, 0.3);

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 9137.53);
}

void fragment() {
	vec2 p = vec2(wpos.x + wpos.z, wpos.y);
	vec3 col = mix(bottom, top, clamp(wpos.y / 18.0, 0.0, 1.0));
	vec2 c = floor(p * 0.9);
	vec2 f = fract(p * 0.9) - 0.5;
	float h = hash(c);
	if (h > 0.9) {
		float r = 0.08 + 0.1 * fract(h * 13.0);
		col += vec3(1.0, 0.97, 0.85) * smoothstep(r, r * 0.4, length(f));
	}
	// Pennellate: leggere strisce orizzontali.
	col *= 0.92 + 0.08 * sin(wpos.y * 7.0 + sin(p.x * 0.7) * 2.0);
	ALBEDO = col;
}
