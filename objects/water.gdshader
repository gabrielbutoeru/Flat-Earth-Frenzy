shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, diffuse_burley, specular_schlick_ggx;
// Acqua di un WaterVolume. Due usi:
// - "surface" (pelo dell'acqua, piano suddiviso): onde, increspature e
//   riflessi; vista da sotto è uno specchio verde-azzurro luminoso;
// - pareti del volume: velo azzurro che si infittisce col radente.

uniform bool surface = false;
uniform vec4 deep_color : source_color = vec4(0.05, 0.35, 0.55, 0.42);
uniform vec4 shallow_color : source_color = vec4(0.3, 0.85, 0.95, 0.55);
uniform float wave_height = 0.12;
uniform float wave_speed = 1.0;

varying vec3 wpos;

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

float waves(vec2 p, float t) {
	return sin(p.x * 0.7 + t * 1.3) * 0.5 + sin(p.y * 0.9 - t * 1.1) * 0.35
		+ sin((p.x + p.y) * 1.6 + t * 2.1) * 0.15;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (surface) {
		float t = TIME * wave_speed;
		float h = waves(wpos.xz, t);
		VERTEX.y += h * wave_height;
		// Normale dalle derivate delle onde.
		float e = 0.2;
		float hx = waves(wpos.xz + vec2(e, 0.0), t) - h;
		float hz = waves(wpos.xz + vec2(0.0, e), t) - h;
		NORMAL = normalize(vec3(-hx * wave_height / e, 1.0, -hz * wave_height / e));
	}
}

// Reticolo di luce delle caustiche (celle di rumore "piegate").
float caustic(vec2 p, float t) {
	float a = vnoise(p * 1.3 + vec2(t * 0.4, t * 0.3));
	float b = vnoise(p * 1.7 - vec2(t * 0.35, -t * 0.25) + 7.0);
	float c = 1.0 - abs(a - b) * 4.0;
	return pow(clamp(c, 0.0, 1.0), 6.0);
}

void fragment() {
	float t = TIME * wave_speed;
	float fres = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 3.0);
	if (surface) {
		float c = caustic(wpos.xz * 0.8, t);
		vec3 col = mix(deep_color.rgb, shallow_color.rgb, 0.45 + 0.4 * c);
		ALBEDO = col;
		EMISSION = col * (0.25 + 0.6 * c) + vec3(0.8, 1.0, 1.0) * c * 0.35;
		ROUGHNESS = 0.08;
		SPECULAR = 0.8;
		ALPHA = clamp(mix(shallow_color.a, 0.92, fres) + c * 0.15, 0.0, 1.0);
		// Da sotto il pelo dell'acqua è più chiaro e meno trasparente.
		if (!FRONT_FACING) {
			EMISSION += vec3(0.2, 0.45, 0.5) * (0.4 + c);
			ALPHA = 0.5;
		}
	} else {
		float c = caustic(wpos.xz * 0.6 + wpos.y * 0.3, t);
		ALBEDO = deep_color.rgb;
		EMISSION = deep_color.rgb * (0.35 + 0.4 * c);
		ROUGHNESS = 0.2;
		ALPHA = clamp(deep_color.a * (0.55 + 0.8 * fres), 0.0, 0.85);
		// Da dentro l'acqua le pareti sono solo un velo (la nebbia fa il resto).
		if (!FRONT_FACING) {
			ALPHA *= 0.3;
		}
	}
}
