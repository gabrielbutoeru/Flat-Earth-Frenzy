shader_type spatial;
render_mode diffuse_burley;
// Costa di Atlantide. Sopra il livello del mare: spiaggia di sabbia chiara
// e fianchi di roccia arenaria. Sotto: sabbia più scura, blocchi di pietra
// azzurro-viola (le rovine) e il reticolo di luce delle caustiche che scorre.
// Coordinate del mondo: niente cuciture.

uniform vec3 top_color : source_color = vec3(1.0, 0.86, 0.6);
uniform vec3 side_color : source_color = vec3(0.3, 0.36, 0.62);
uniform vec3 caustic_color : source_color = vec3(0.6, 1.0, 1.0);
uniform float caustic_strength = 0.45;
uniform float sea_level = 0.0;
uniform vec3 beach_color : source_color = vec3(1.0, 0.9, 0.68);
uniform vec3 cliff_color : source_color = vec3(0.86, 0.68, 0.48);

varying vec3 wpos;
varying vec3 wnorm;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float caustic(vec2 p, float t) {
	float a = vnoise(p * 1.3 + vec2(t * 0.4, t * 0.3));
	float b = vnoise(p * 1.7 - vec2(t * 0.35, -t * 0.25) + 7.0);
	float c = 1.0 - abs(a - b) * 3.5;
	return pow(clamp(c, 0.0, 1.0), 5.0);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float up = smoothstep(0.55, 0.85, wnorm.y);
	vec2 uv = wpos.xz;
	if (up < 0.5) {
		uv = abs(wnorm.x) > abs(wnorm.z) ? wpos.zy : wpos.xy;
	}
	float n = vnoise(uv * 1.1) * 0.5 + vnoise(uv * 4.3) * 0.3 + vnoise(uv * 15.0) * 0.2;
	// 1 sott'acqua, 0 all'asciutto (sfumato vicino alla riva).
	float wet = smoothstep(sea_level + 0.3, sea_level - 0.6, wpos.y);
	vec3 col;
	if (up > 0.5) {
		// Sabbia con increspature morbide.
		float ripple = sin(wpos.x * 2.2 + wpos.z * 0.6 + vnoise(uv * 0.5) * 5.0);
		col = mix(beach_color, top_color * 0.85, wet) * (0.85 + 0.15 * n) * (0.93 + 0.07 * ripple);
	} else if (wet < 0.5) {
		// Scogliera di arenaria a strati.
		float strata = 0.88 + 0.12 * sin(wpos.y * 4.0 + vnoise(uv * 0.6) * 3.0);
		col = cliff_color * strata * (0.8 + 0.3 * n);
	} else {
		// Blocchi squadrati di pietra antica, fughe scure e un po' di muschio.
		vec2 b = vec2(uv.x / 1.4, wpos.y / 0.7);
		b.x += floor(b.y) * 0.5;
		vec2 f = fract(b);
		float joint = smoothstep(0.0, 0.05, f.x) * smoothstep(1.0, 0.95, f.x)
			* smoothstep(0.0, 0.08, f.y) * smoothstep(1.0, 0.92, f.y);
		float tone = 0.85 + 0.25 * hash(floor(b));
		col = side_color * tone * (0.8 + 0.3 * n) * mix(0.55, 1.0, joint);
		float moss = smoothstep(0.55, 0.8, vnoise(uv * 0.8 + 3.0)) * smoothstep(0.3, 0.9, fract(wpos.y * 0.25));
		col = mix(col, vec3(0.2, 0.45, 0.35), moss * 0.4);
	}
	float c = caustic(wpos.xz * 0.55 + wpos.y * 0.15, TIME);
	ALBEDO = col;
	EMISSION = caustic_color * c * caustic_strength * mix(0.35, 1.0, up) * wet;
	ROUGHNESS = 0.95;
}
