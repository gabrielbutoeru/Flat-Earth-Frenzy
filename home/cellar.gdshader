shader_type spatial;
render_mode diffuse_lambert;
uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D fibres : repeat_enable, filter_linear_mipmap;
uniform bool room = false;
uniform bool desk = false;
varying vec3 local;
varying float up;
varying flat float side;

// MSAA can extrapolate UVs beyond thin bevels. Never change palette
// across a triangle, even on a grazing view of its edge.
varying flat vec2 paint_cell;
void vertex() {
	paint_cell = floor(UV*8.);
	local = VERTEX;
	up = NORMAL.y;
	side = sign(MODEL_MATRIX[3].z);
}

void fragment() {
	vec2 uv_safe = clamp(UV*8.-paint_cell,.048,.952)/8.+paint_cell/8.;
	if (room) {
	// A local cutaway moves with the eye. Distant wall bays stay in shot.
	float cut = max(0.,CAMERA_POSITION_WORLD.z * side - 7.6);
	if (-VERTEX.z < cut*2.6) discard;
	}
	vec3 base = textureGrad(atlas, uv_safe,clamp(dFdx(UV),vec2(-.009),vec2(.009)),clamp(dFdy(UV),vec2(-.009),vec2(.009))).rgb * COLOR.rgb;
	vec2 panel = vec2(local.x+local.z,local.y);
	float weave = sin(74.*panel.x+sin(28.*panel.y))*sin(37.*panel.y);
	base *= 1.03+.035*weave*(1.-smoothstep(.01,.05,length(fwidth(panel))));
	base *= .82+.18*smoothstep(.0,.48,local.y);
	vec2 tile = paint_cell;
	float id = tile.y * 8.0 + tile.x;
	// Upholstery ribs in object space stay continuous around rolled arms.
	if(id==16. || id==17.) {
		float axis = abs(up)>.65 ? local.z : local.x+local.z*.82;
		float rib = axis*49.;
		base *= .97+.204*cos(rib)*(1.-smoothstep(.76,3.8,fwidth(rib)));
	}
	if(id<8.) {
		vec2 grain_uv = vec2(local.x+.32*local.z,local.y+.72*local.z);
		float grain = texture(fibres,grain_uv*vec2(.314,.52)).r;
		base = mix(base,vec3(.385,.141,.064)*COLOR.rgb,.146);
		base *= .88+.25*grain;
	}
	float gloss = float((id>=24.0 && id<=31.0) || id==40.0 || (id>=42.0 && id<=44.0) || id==56.0);
	ROUGHNESS = mix(.78,.515,gloss);
	SPECULAR = mix(.165,.31,gloss);
	ALBEDO = base;
	vec3 glow = vec3(0.0);
	float rim=1.-clamp(dot(NORMAL,VIEW),0.,1.);
	float fresnel=rim*rim*rim;
	vec3 reflection=reflect(-VIEW,NORMAL);
	glow+=base*(.058+.14*fresnel)+vec3(.072,.048,.036)*fresnel;
	if(id==44. || id==49.) {
		float sheen=smoothstep(.22,.91,reflection.y);
		glow+=vec3(.087,.137,.175)*sheen;
	}
	if (room) {
		vec3 lamp = vec3(sign(local.x)*3.59,5.69,1.60);
		if (desk) {
			lamp = local.x<0.0 ? vec3(-2.39,6.07,1.54) : vec3(3.22,5.17,1.42);
			vec3 delta = local-vec3(2.69,2.76,2.42);
			glow += vec3(.029,.181,.22) * max(0.0,1.0-dot(delta,delta)*.273);
		}
		vec3 d = lamp-local;
		float beam = smoothstep(-.17,.26,d.y)*(1.0-smoothstep(.22,1.1+max(d.y,0.0)*.62,length(d.xz*vec2(1.0,.48))));
		float pool = beam * clamp(1.1-d.y*.13,0.0,1.0);
		float bounce = smoothstep(-.3,1.1,local.y);
		ALBEDO *= mix(vec3(.44,.366,.382),vec3(.929,.936,.975),bounce);
		glow += vec3(1.0,.57,.21)*pool*(base*.5+.013);
		glow += vec3(1.,.51,.153)*exp(-dot(d,d)*1.95)*.243;
		vec3 offset = (local-vec3(0.,6.04,.42))*vec3(.467,.94,.691);
		float scatter=exp(-dot(offset,offset)*.657);
		glow+=vec3(.377,.224,.103)*scatter;
		// Floor contact under the feet and the TV console.
		if(id==22.) ALBEDO*=mix(.53,1.,smoothstep(2.39,3.141,local.z));
	}
	if (room && id==40.) {
		// Golden diffusion in the panes with a cooler falloff along the upper edge.
		float top=smoothstep(5.84,6.83,local.y);
		glow+=mix(vec3(1.68,1.21,.642),vec3(.237,.276,.37),top);
	}
	if(room && id==9.) {
		float plank=fract(local.x*1.94);
		float groove=(1.-smoothstep(.0,.051,min(plank,1.-plank)))*(1.-smoothstep(.06,.27,fwidth(local.x)));
		ALBEDO=mix(ALBEDO,vec3(.191,.369,.266)*COLOR.rgb,.47)*(1.-.33*groove);
	}
	if(room && id==31.) ALBEDO=mix(ALBEDO,vec3(.386,.549,.436)*COLOR.rgb,.69);
	if(room && id==30.) ALBEDO=mix(ALBEDO,vec3(.925,.791,.568)*COLOR.rgb,.69);
	if(room && id==10. && local.y>4.8) glow+=base*.145;
	if (id==48.0 || id==49.0 || (id>=52.0 && id<=54.0)) {
		glow += base*(id==52.0 ? 1.31 : .45);
	}
	EMISSION = glow;
}
