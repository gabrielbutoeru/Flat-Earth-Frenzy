shader_type spatial;
render_mode diffuse_burley;
// Regolite lunare: polvere grigia con crateri, sempre in coordinate del mondo
// (così i blocchi vicini combaciano senza cuciture).

uniform vec3 top_color : source_color = vec3(0.74, 0.74, 0.76);
uniform vec3 side_color : source_color = vec3(0.42, 0.42, 0.46);
uniform float crater_scale = 0.45;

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

// Crateri: un cerchio per cella, fondo scuro e bordo chiaro.
float craters(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float shade = 1.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 cell = i + g;
			if (hash(cell + 3.1) < 0.45) {
				continue;
			}
			vec2 o = vec2(hash(cell), hash(cell + 17.0)) * 0.6 + 0.2;
			float rad = 0.18 + 0.22 * hash(cell + 5.0);
			float d = length(g + o - f) / rad;
			if (d < 1.15) {
				float bowl = mix(0.72, 0.95, smoothstep(0.0, 0.85, d));
				float rim = 1.0 + 0.22 * smoothstep(0.75, 0.95, d) * (1.0 - smoothstep(0.95, 1.15, d));
				shade = min(shade, d < 0.95 ? bowl : rim);
				if (d >= 0.95) {
					shade = max(shade, rim);
				}
			}
		}
	}
	return shade;
}

void fragment() {
	float up = smoothstep(0.55, 0.85, wnorm.y);
	vec2 uv = wpos.xz;
	if (up < 0.5) {
		uv = abs(wnorm.x) > abs(wnorm.z) ? wpos.zy : wpos.xy;
	}
	float n = vnoise(uv * 1.1) * 0.5 + vnoise(uv * 4.3) * 0.3 + vnoise(uv * 15.0) * 0.2;
	vec3 col = mix(side_color, top_color, up) * (0.78 + 0.38 * n);
	if (up > 0.5) {
		col *= craters(uv * crater_scale);
		col *= mix(1.0, craters(uv * crater_scale * 3.7 + 11.0), 0.6);
	} else {
		// Strati di roccia sui fianchi.
		col *= 0.9 + 0.1 * sin(wpos.y * 5.0 + vnoise(uv * 0.7) * 4.0);
	}
	ALBEDO = col;
	ROUGHNESS = 1.0;
}
