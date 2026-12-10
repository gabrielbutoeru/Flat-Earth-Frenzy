shader_type spatial;
render_mode diffuse_burley;
// Pietra del tempio: lastre sopra (con un po' di muschio), mattoni sfalsati
// sui fianchi. In coordinate del mondo: blocchi vicini combaciano.

uniform vec3 stone : source_color = vec3(0.72, 0.62, 0.46);
uniform vec3 mortar : source_color = vec3(0.36, 0.3, 0.22);
uniform vec3 moss : source_color = vec3(0.3, 0.48, 0.2);

varying vec3 wpos;
varying vec3 wnorm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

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

void fragment() {
	float up = smoothstep(0.55, 0.85, wnorm.y);
	vec2 uv;
	vec2 cell;
	vec2 f;
	if (up > 0.5) {
		uv = wpos.xz / 1.4;
		cell = floor(uv);
		f = fract(uv);
	} else {
		uv = (abs(wnorm.x) > abs(wnorm.z) ? wpos.zy : wpos.xy) * vec2(1.0 / 1.2, 1.0 / 0.55);
		float row = floor(uv.y);
		uv.x += mod(row, 2.0) * 0.5;
		cell = floor(uv);
		f = fract(uv);
	}
	float edge = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y));
	float joint = smoothstep(0.02, 0.07, edge);
	float n = vnoise(wpos.xz * 2.0 + wpos.y) * 0.5 + vnoise(uv * 6.0) * 0.5;
	vec3 col = stone * (0.82 + 0.25 * hash(cell)) * (0.85 + 0.25 * n);
	col = mix(mortar, col, joint);
	// Muschio sulle lastre e in basso sui mattoni.
	float m = smoothstep(0.55, 0.8, vnoise(wpos.xz * 0.35 + 3.0)) * up;
	m += (1.0 - up) * smoothstep(0.6, 0.85, vnoise(wpos.xz * 0.5 + wpos.y * 0.8)) * 0.6;
	col = mix(col, moss * (0.7 + 0.4 * n), clamp(m, 0.0, 0.8));
	ALBEDO = col;
	ROUGHNESS = 0.95;
}
