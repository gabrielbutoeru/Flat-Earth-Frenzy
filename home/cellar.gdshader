shader_type spatial;
render_mode diffuse_lambert;
uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic;
uniform bool room = false;
uniform bool desk = false;
varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec3 base = texture(atlas, UV).rgb * COLOR.rgb;
	vec2 tile = floor(UV * 8.0);
	float id = tile.y * 8.0 + tile.x;
	float gloss = float((id>=24.0 && id<=31.0) || id==40.0 || (id>=42.0 && id<=44.0) || id==56.0);
	ROUGHNESS = mix(.84,.46,gloss);
	SPECULAR = mix(.16,.42,gloss);
	ALBEDO = base;
	vec3 glow = vec3(0.0);
	if (room) {
		vec3 lamp = vec3(sign(local.x)*3.59,5.69,1.60);
		if (desk) {
			lamp = local.x<0.0 ? vec3(-2.39,6.07,1.54) : vec3(3.22,5.17,1.42);
			vec3 delta = local-vec3(2.69,2.76,2.42);
			glow += vec3(.016,.23,.26) * max(0.0,1.0-dot(delta,delta)*.32);
		}
		vec3 d = lamp-local;
		float beam = smoothstep(-.17,.26,d.y)*(1.0-smoothstep(.22,1.1+max(d.y,0.0)*.62,length(d.xz*vec2(1.0,.48))));
		float pool = beam * clamp(1.1-d.y*.13,0.0,1.0);
		float bounce = smoothstep(-.3,1.1,local.y);
		ALBEDO *= mix(vec3(.48,.47,.62),vec3(.78,.82,.96),bounce);
		glow += vec3(1.0,.57,.21)*pool*(base*.79+.044);
	}
	if (id==48.0 || id==49.0 || (id>=52.0 && id<=54.0)) {
		glow += base*(id==52.0 ? 1.65 : .69);
	}
	EMISSION = glow;
}
