shader_type spatial;
render_mode world_vertex_coords, diffuse_lambert_wrap, specular_schlick_ggx;
uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic;
uniform float edge_light = 0.104;
uniform vec2 bend = vec2(0.0);
varying float up;
varying vec3 world;

void vertex() {
	up = NORMAL.y;
	world = VERTEX;
	float ahead = clamp(bend.x - VERTEX.z - 5.0,0.0,56.0);
	VERTEX.x += bend.y*ahead*ahead;
}

void fragment() {
	vec2 tile = floor(UV*8.0);
	float id = tile.y*8.0+tile.x;
	bool glass = id==49.0 || id==50.0;
	bool bulb = id==48.0 || id==54.0;
	bool meadow = (id==40.0 || id==41.0) && up>.92;
	float enamel = float(glass || (id>=51.0 && id<=54.0) || id==21.0 || id==13.0);
	// The lawn is continuous over adjacent blocks, including the wide 3D sections.
	vec2 st = world.xz*.221;
	vec2 coord = meadow ? (tile+vec2(.055)+.89*fract(st))*.125 : UV;
	vec2 dx = meadow ? dFdx(st)*.11125 : dFdx(UV);
	vec2 dy = meadow ? dFdy(st)*.11125 : dFdy(UV);
	vec3 pigment = textureGrad(atlas,coord,dx*1.18,dy*1.18).rgb * COLOR.rgb;
	if (meadow) {
		float clouds = sin(world.x*.591+world.z*.45)*sin(world.z*.89-world.x*.147);
		pigment = mix(pigment,vec3(.116,.398,.145),.57);
		pigment *= mix(vec3(.71,.91,1.08),vec3(1.19,1.05,.88),.51+.48*clouds);
	}
	float f = 1.0-clamp(dot(normalize(NORMAL),VIEW),0.0,1.0);
	float rim = f*f*f;
	float top = smoothstep(-.54,.84,up);
	vec3 sky = mix(vec3(.61,.71,1.06),vec3(1.06,1.015,.95),top);
	// Warm highlight and ink-toned shadows for the whole neighbourhood.
	pigment *= mix(vec3(.81,.91,1.03),vec3(1.055,1.025,.94),top);
	ALBEDO = pigment*sky;
	SPECULAR = mix(.13,.41,enamel);
	ROUGHNESS = mix(.89,.29,enamel);
	EMISSION = pigment*(.042+float(bulb)*.49)+vec3(.62,.85,1.0)*rim*(edge_light+.18*enamel)*(.42+.58*top);
	if (glass) EMISSION += vec3(.08,.15,.23)*smoothstep(.26,.87,reflect(-VIEW,NORMAL).y);
}
