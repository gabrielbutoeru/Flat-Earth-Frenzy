shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic;
uniform vec2 bend = vec2(0.);
uniform bool flooring = false;
uniform bool light_on = false;
varying vec3 world;
varying float up;
void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up = (MODEL_NORMAL_MATRIX*NORMAL).y;
	float ahead = clamp(bend.x-world.z-5.,0.,56.);
	VERTEX.x += bend.y*ahead*ahead*MODEL_MATRIX[0].x;
	VERTEX.z += bend.y*ahead*ahead*MODEL_MATRIX[2].x;
}
void fragment() {
	vec2 cell = floor(UV*4.);
	float id = cell.x+4.*cell.y;
	vec3 color = texture(atlas,UV).rgb*COLOR.rgb;
	if (flooring && abs(up)<.2 && id==1.) {
		vec2 p = vec2((world.x+world.z)*.43,world.y*.82);
		vec2 d = abs(fract(p)-.5);
		vec2 aa = max(fwidth(p),vec2(.0001));
		vec2 joint = smoothstep(vec2(.472)-aa,vec2(.493)+aa,d);
		vec2 bevel = smoothstep(vec2(.449)-aa,vec2(.461)+aa,d);
		color *= 1.1 + .26*max(bevel.x,bevel.y)-.68*max(joint.x,joint.y);
		color += vec3(.016,.047,.046)*(1.-d.y*1.65);
	}
	if (id==1. && up>.98 && bend.x<0.) {
		vec2 repeat_uv = fract(world.xz*.37);
		color = mix(color,textureGrad(atlas,(vec2(1.07,.07)+.86*repeat_uv)*.25,dFdx(world.xz)*.07955,dFdy(world.xz)*.07955).rgb,.7);
		color *= .7+.16*smoothstep(.35,1.21,abs(abs(world.x)-3.));
	}
	float satin = float(id==6. || id==11. || id==12.);
	float fresnel = 1.-max(0.,dot(NORMAL,VIEW));
	if (flooring && up>.9 && id==7.) {
		vec2 p = world.xz / vec2(3.7,.74);
		p.x += floor(p.y)*.5;
		vec2 d = abs(fract(p)-.5);
		vec2 aa = max(fwidth(p),vec2(.0001));
		vec2 seam = 1.-smoothstep(vec2(.497,.49)-aa,.5+aa,d);
		float grain = sin(world.z*58.+sin(world.x*3.+world.z*12.));
		float knot = sin(dot(floor(p),vec2(71.37,35.9)));
		float pool = .86+.17*cos(world.x*.524)*cos(world.z*.39);
		float falloff = smoothstep(5.2,9.9,abs(world.z));
		color = vec3(.63,.364,.194)*(1.+.045*knot+.014*grain)*mix(.79,1.,min(seam.x,seam.y));
		color *= mix(vec3(pool),vec3(.54,.55,.72),falloff);
	}
	ALBEDO = color*mix(vec3(.69,.78,.96),vec3(1.02,1.,.96),smoothstep(-.7,1.,up));
	SPECULAR = mix(.18,.36,satin);
	ROUGHNESS = mix(.74,.37,satin);
	EMISSION = vec3(.55,.82,1.)*.122*fresnel*fresnel*fresnel+color*(id==3. ? (light_on ? .9 : .16) : .042);
}
