shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform sampler2D grain_map : repeat_enable, filter_linear_mipmap;
uniform sampler2D chart : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
uniform vec4 tint : source_color;
uniform bool workshop;
uniform float arena_x = -100.;
uniform int finish = 0;
varying vec3 world;
varying vec3 local;
varying vec3 axis;
void vertex(){
	if (finish==1 && VERTEX.z>0.) {
		float cut = smoothstep(8.,13.,CAMERA_POSITION_WORLD.z);
		VERTEX.z *= 1.-.73*cut;
	}
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	axis = MODEL_NORMAL_MATRIX*NORMAL;
	local = VERTEX;
}
void fragment(){
	vec2 cell = floor(UV*4.);
	float id = cell.x+4.*cell.y;
	vec3 n = normalize(axis);
	vec3 ao = mix(vec3(1.),COLOR.rgb,.72);
	vec3 ink = texture(atlas,UV).rgb;
	vec3 shine = vec3(0.);
	vec2 coord = abs(n.y)>.68 ? world.xz : (abs(n.x)>.7 ? world.zy : world.xy);
	vec3 detail = texture(grain_map,coord*vec2(.31,.44)).rgb-.5;
	float edge = 1.-clamp(dot(NORMAL,VIEW),0.,1.);
	float rough = .53;
	float height = local.y;
	if (finish==1 && id==11.) {
		// Inset oak boards or glazed tile. Seams are filtered to pixel width.
		vec2 p = workshop ? coord*vec2(.265,1.56) : coord*.68;
		p.x += floor(p.y)*(workshop ? .417 : .5);
		vec2 tile = floor(p);
		float rand = fract(dot(tile,vec2(.754877,.569841)));
		vec2 d = .5-abs(fract(p)-.5);
		vec2 aa = max(fwidth(p),vec2(.0001));
		vec2 seam = 1.-smoothstep(vec2(0.),aa+vec2(.003,.011),d);
		vec2 bevel = 1.-smoothstep(vec2(0.),aa+vec2(.011,.026),d);
		ink = workshop ? mix(vec3(.422,.179,.063),vec3(.69,.377,.165),rand) : mix(tint.rgb,vec3(.84,.9,1.),.29+rand*.13);
		ink *= 1.+(workshop ? .51*detail.x : detail.y*.14)+detail.z*.06;
		ink *= 1.-.49*max(seam.x,seam.y)+.11*max(bevel.x,bevel.y);
		float dist = abs(world.z);
		float bay = abs(fract((world.x-world.z*.28)/8.)-.5);
		float light = smoothstep(.08,.27,bay)*(1.-smoothstep(3.,7.,dist));
		ink *= mix(vec3(.69,.69,.76),vec3(1.11,1.02,.92),light*.55+.45);
		ink *= 1.-.50*smoothstep(4.6,8.35,dist);
		if(workshop){
			vec2 cast_uv = vec2(fract((world.x-world.z*.292)/8.),world.z*.116);
			float window = (1.-smoothstep(.272,.419,abs(cast_uv.x-.5)))*smoothstep(-.65,.18,cast_uv.y);
			ink *= vec3(.91,.935,.97)+vec3(.28,.225,.139)*window;
		}
		if(n.y<.85){
			ink = workshop ? vec3(.225,.071,.032) : vec3(.049,.139,.176);
			ink *= 1.+detail.x*.4;
			if(height>-.125 || abs(height+.95)<.041) ink = vec3(.887,.451,.114);
		}
		float radius = length(world.xz-vec2(arena_x,0.));
		if(radius<6.12 && n.y>.95){
			ink *= .81;
			if (abs(radius-5.83)<.102 || abs(radius-3.54)<.058) ink = vec3(.064,.217,.27);
			if (abs(radius-5.56)<.074) ink = vec3(.977,.604,.19);
		}
		ao = vec3(1.);
		rough = .8;
	} else if (finish==2) {
		vec3 unit = normalize(local);
		vec2 uv = vec2(atan(unit.z,unit.x)/6.283185+.5,.5-asin(clamp(unit.y,-1.,1.))/3.141593);
		vec2 dx = dFdx(uv);
		vec2 dy = dFdy(uv);
		dx.x -= round(dx.x);
		dy.x -= round(dy.x);
		ink = textureGrad(chart,uv,dx,dy).rgb;
		ink *= .94+.12*n.y;
		rough = .36;
		shine += ink*.14;
	} else {
		if (id==7. || id==15.) {
			ink = (id==7. ? vec3(.64,.317,.113) : vec3(.272,.085,.042))*(1.+detail.x*.59);
			rough = .66;
		}
		if (id==2.) ink = mix(vec3(.018,.285,.283),tint.rgb,.13);
		if (id==1.) ink = vec3(.044,.094,.145);
		if (id==3.) shine = ink*.39;
		if (id==8.) ink = vec3(.93,.809,.59);
		if (id==11. || id==12.) ink = mix(vec3(.49,.614,.672),ink,.47);
		if (id==4. || id==6. || id==5.) {
			ink = mix(ink,vec3(.86,.407,.082),.22);
			rough = .35;
		}
		if (id==13.) {
			float stripe = abs(fract((coord.x-coord.y*.44)*.67)-.5);
			ink = mix(vec3(.029,.271,.353),vec3(.321,.819,.837),smoothstep(.42,.91,abs(n.y)+.61));
			if (finish==3) {
				ink = mix(vec3(1.,.809,.489),vec3(.208,.592,.801),smoothstep(2.49,5.63,height));
				shine += ink*.5;
			} else if (finish==4) {
				ink = mix(vec3(.016,.143,.172),vec3(.061,.789,.647),smoothstep(.97,4.,height));
				shine += ink*.193;
			}
			ink += .118*smoothstep(.35,.47,stripe);
			rough = .23;
		}
		if (finish==3 && id==14.) {
			float stripe = smoothstep(.45,.49,abs(fract(world.x*3.)-.5));
			ink = vec3(.173,.399,.336)*(.93+.17*stripe);
		}
		ink *= 1.+detail.y*.18+detail.z*.075;
		if (id==12. && finish==0) ink = vec3(.58,.79,.78)+.13*detail.y;
		if (finish==5 && id==12.) { ink = vec3(1.,.764,.297); shine += ink*.61; }
		if (finish==4 || finish==3 || finish==5) {
			ink *= .68+.32*smoothstep(.02,1.34,height);
		}
	}
	ALBEDO = ink*ao*mix(vec3(.7,.74,.85),vec3(1.05,1.,.96),n.y*.5+.5);
	EMISSION = shine+ink*ao*.075+vec3(.153,.166,.178)*edge*edge*edge;
	SPECULAR = .31;
	ROUGHNESS = rough;
}
