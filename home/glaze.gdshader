shader_type spatial;
render_mode world_vertex_coords, diffuse_lambert_wrap, specular_schlick_ggx;
uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D fibres : repeat_enable, filter_linear_mipmap;
uniform float edge_light = .056;
varying float up;
varying vec3 world;
varying vec3 local;

// MSAA can extrapolate UVs beyond thin bevels. Never change palette
// across a triangle, even on a grazing view of its edge.
varying flat vec2 paint_cell;
void vertex() {
	paint_cell = floor(UV*8.);
	up = NORMAL.y;
	world = VERTEX;
	local = VERTEX-MODEL_MATRIX[3].xyz;
}

void fragment() {
	vec2 uv_safe = clamp(UV*8.-paint_cell,.048,.952)/8.+paint_cell/8.;
	vec2 tile = paint_cell;
	float id = tile.y*8.0+tile.x;
	bool glass = id==49.0 || id==50.0;
	bool bulb = id==48.0 || id==54.0;
	bool meadow = (id==40.0 || id==41.0) && up>.92;
	float enamel = float(glass || (id>=51.0 && id<=54.0) || id==21.0 || id==13.0);
	// The lawn is continuous over adjacent blocks, including the wide 3D sections.
	vec2 st = world.xz*.221;
	vec2 coord = meadow ? (tile+vec2(.055)+.89*fract(st))*.125 : uv_safe;
	vec2 dx = meadow ? dFdx(st)*.11125 : dFdx(UV);
	vec2 dy = meadow ? dFdy(st)*.11125 : dFdy(UV);
	vec3 pigment = textureGrad(atlas,coord,clamp(dx,vec2(-.009),vec2(.009)),clamp(dy,vec2(-.009),vec2(.009))).rgb * COLOR.rgb;
	if (meadow) {
		float clouds = sin(world.x*.591+world.z*.45)*sin(world.z*.89-world.x*.147);
		float turf=texture(fibres,world.xz*.123).g;
		pigment=mix(pigment,vec3(.315,.557,.085),.71);
		pigment*=.836+.257*turf+.079*clouds;
		vec2 field=world.xz*vec2(1.75,2.1);
		vec2 uv=fract(field)-.5;
		float seed=fract(sin(dot(floor(field),vec2(43.19,181.16)))*281.7);
		uv+=vec2(seed-.5,fract(seed*6.)-.5)*.51;
		float blade=abs(fract(world.x*.367)-.5);
		float aa=max(.012,length(fwidth(field))*.58);
		float leaf=1.-smoothstep(.033-aa,.055+aa,abs(uv.y+abs(uv.x)*.89-.064));
		leaf*=1.-smoothstep(.091,.165,abs(uv.x));
		pigment*=1.+(.415*seed-.181)*leaf*(1.-smoothstep(.04,.124,aa));
		pigment*=.9+.117*smoothstep(.234,.246,blade);
	}
	if (id>=32. && id<=37. || id==55. || id==39.) {
		vec3 hue=vec3(.165,.405,.093);
		if (id==32.) hue=vec3(.264,.565,.104);
		if (id==33.) hue=vec3(.491,.733,.121);
		if (id==34.) hue=vec3(.082,.374,.131);
		if (id==35.) hue=vec3(.049,.266,.112);
		if (id==36.) hue=vec3(.935,.215,.057);
		if (id==37. || id==55.) hue=vec3(1.,.51,.034);
		pigment = mix(pigment,hue*mix(COLOR.rgb,vec3(1.),.248),.99);
		pigment *= .81+.253*smoothstep(-.37,.65,up);
	}
	if(id==22.) pigment=vec3(.64,.082,.062)*mix(COLOR.rgb,vec3(1.),.33);
	if(id<=7.) {
		vec3 siding=vec3(.158,.378,.535);
		if(id==0.) siding=vec3(.064,.387,.374);
		if(id==2.) siding=vec3(.434,.271,.568);
		if(id==0. || id==2. || id==4.) {
			float line=abs(fract(local.y*1.98)-.5);
			float joint=smoothstep(.421,.485,line);
			float grain=texture(fibres,vec2(world.x+world.z,world.y)*vec2(.159,.456)).r;
			pigment=siding*COLOR.rgb*(.92+grain*.16-(id==4.?0.:.225)*joint);
		}
		if(id==6.) pigment=vec3(.968,.823,.653)*mix(vec3(1.),COLOR.rgb,.37);
	}
	if (id==16.) pigment=mix(pigment,vec3(.965,.885,.766)*COLOR.rgb,.83);
	if (glass || id==48. && local.y>1.3) {
		float shine=fract((world.x+world.z)*.46+world.y*.253);
		pigment=mix(vec3(.036,.073,.114),vec3(.149,.262,.376),smoothstep(1.34,6.63,local.y));
		pigment+=smoothstep(.678,.74,shine)*vec3(.071,.077,.081);
		bulb=false;
	}
	float f = 1.0-clamp(dot(normalize(NORMAL),VIEW),0.0,1.0);
	float rim = f*f*f;
	float top = smoothstep(-.54,.84,up);
	vec3 sky = mix(vec3(.829,.821,.931),vec3(1.06,1.015,.95),top);
	// Warm highlight and ink-toned shadows for the whole neighbourhood.
	pigment *= mix(vec3(.913,.922,.996),vec3(1.055,1.025,.94),top);
	ALBEDO = pigment*sky;
	SPECULAR = mix(.106,.262,enamel);
	ROUGHNESS = mix(.763,.417,enamel);
	EMISSION = pigment*(.042+float(bulb)*.49)+vec3(.62,.85,1.0)*rim*(edge_light+.06*enamel)*(.42+.58*top);
	if (id==6.) EMISSION+=vec3(.151,.128,.093);
	if (glass) EMISSION += vec3(.038,.071,.091)*smoothstep(.26,.87,reflect(-VIEW,NORMAL).y);
}
