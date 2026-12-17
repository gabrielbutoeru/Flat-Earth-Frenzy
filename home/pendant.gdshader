shader_type spatial;
render_mode specular_disabled, diffuse_lambert;
uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic;
varying vec3 local;
varying flat float side;
void vertex() {
	local = VERTEX;
	side = sign(MODEL_MATRIX[3].z);
}
void fragment() {
	// A local cutaway moves with the eye. Distant wall bays stay in shot.
	float cut = max(0.,CAMERA_POSITION_WORLD.z * side - 7.6);
	if (-VERTEX.z < cut*2.6) discard;
	vec3 base = texture(atlas, UV).rgb * COLOR.rgb;
	vec2 panel = vec2(local.x+local.z,local.y);
	float weave = sin(74.*panel.x+sin(28.*panel.y))*sin(37.*panel.y);
	base *= 1.03+.035*weave*(1.-smoothstep(.01,.05,length(fwidth(panel))));
	base *= .82+.18*smoothstep(.0,.48,local.y);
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
