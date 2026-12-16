shader_type spatial;
render_mode specular_disabled, diffuse_lambert;
uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic;
varying vec3 local;
void vertex() {
	local = VERTEX;
}
void fragment() {
	vec3 base = texture(atlas, UV).rgb * COLOR.rgb;
	// Two warm pendant pools in the local coordinates of the shared room kit.
	float dy = 5.42 - local.y;
	float dx = abs(local.x) - 3.6;
	float dz = local.z - 1.34;
	float bulb = 1.0 - smoothstep(0.0, 0.26, dx*dx + dy*dy + dz*dz);
	float beam = smoothstep(-0.15, 0.32, dy) * (1.0 - smoothstep(0.3, 0.81 + max(dy,0.0)*0.63, abs(dx)));
	float pool = beam * clamp(1.0 - dy*0.124, 0.0, 1.0);
	ALBEDO = base * vec3(0.78,0.83,0.95);
	EMISSION = vec3(1.0,0.63,0.23) * (bulb * 1.04 + pool * (base * 0.68 + 0.081));
}
