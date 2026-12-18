shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic;
uniform bool asphalt = false;
uniform sampler2D fibres : repeat_enable, filter_linear_mipmap;
#include "res://home/clerestory.gdshaderinc"
uniform bool woven=false;
uniform bool facade=false;
uniform bool apron = false;
uniform bool light_on = false;
varying vec3 world;
varying vec3 local;
varying float up;
// MSAA can extrapolate UVs beyond thin bevels. Never change palette
// across a triangle, even on a grazing view of its edge.
varying flat vec2 paint_cell;
void vertex() {
	paint_cell = floor(UV*4.);
	local=VERTEX;
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up = (MODEL_NORMAL_MATRIX*NORMAL).y;
}
void fragment() {
	vec2 uv_safe = clamp(UV*4.-paint_cell,.048,.952)/4.+paint_cell/4.;
	// Match the near-side cutaway of the room above this plinth.
	if (apron && -VERTEX.z < max(0.,CAMERA_POSITION_WORLD.z * sign(world.z) - 7.6)*2.6) discard;
	vec2 cell = paint_cell;
	float id = cell.x+4.*cell.y;
	// Clamp derivatives at seams. Tiny triangles must not sample a different paint swatch.
	vec3 texel = textureGrad(atlas,uv_safe,clamp(dFdx(UV),vec2(-.016),vec2(.016)),clamp(dFdy(UV),vec2(-.016),vec2(.016))).rgb;
	vec3 color = texel*COLOR.rgb;
	if (id==7. || id==15.) {
		vec2 grain_uv=vec2(local.x+.35*local.z,local.y+.83*local.z);
		float grain = texture(fibres,grain_uv*vec2(.46,.656)).r;
		color=mix(color,(id==7.?vec3(.777,.458,.237):vec3(.36,.138,.068))*COLOR.rgb,.59);
		color *= .739+.531*grain;
	}
	if (id==1. && up>.98 && asphalt) {
		float aggregate = texture(fibres,world.xz*.087).g;
		float track = abs(abs(world.x)-3.);
		float wear = smoothstep(.074,.41,abs(track-.821));
		color = vec3(.145,.147,.162) * (.79+.377*aggregate);
		color *= .879+.117*wear;
		color *= .624+.376*smoothstep(.03,1.08,abs(abs(world.x)-5.71));
		float brake = abs(abs(world.x+sin(world.z*.13)*.633)-.817);
		float scuff = 1.-smoothstep(.067,.119,brake);
		color *= 1.-.24*scuff*smoothstep(.19,.62,sin(world.z*.266))*aggregate;
		color *= .87+.13*smoothstep(-.51,.77,sin(world.z*.335+.64*world.x));
	}
	if (facade) {
		if (id==2. || id==6. || id==9. || id==14.) {
			vec3 paint = id==2.?vec3(.058,.383,.369):id==6.?vec3(.788,.418,.149):id==9.?vec3(.647,.125,.089):vec3(.348,.177,.494);
			float band=fract(local.y*.901);
			float seam=1.-smoothstep(.013,.077,min(band,1.-band));
			color=paint*COLOR.rgb*(1.-.211*seam);
		}
		if (id==8. || id==7.) color=vec3(.994,.854,.696)*COLOR.rgb;
		float shade=smoothstep(.1,2.1,local.y);
		color*=.679+.321*shade;
		if (local.y<3.12 && local.z<4.481) color*=.731;
	}
	if (id==13.) {
		float diagonal = abs(fract(dot(local,vec3(.39,.21,.39)))-.5);
		color = mix(vec3(.034,.091,.13),vec3(.123,.263,.335),smoothstep(.32,4.1,local.y));
		color += vec3(.051,.061,.071)*smoothstep(.29,.348,diagonal);
	}
	if(woven) {
		float thread = texture(fibres,world.xz*.228).b;
		color = mix(color,textureLod(atlas,(cell+.5)*.25,3.).rgb,.78);
		color *= (.472+.892*thread);
		vec2 light_pair=floor_light(world.xz);
		color=mix(color,vec3(.38,.178,.089),.082)*light_pair.x*(1.+.291*light_pair.y);
	}
	if (asphalt && (id==7. || id==14.) && up>.85 && abs(world.x)>5.71) {
		vec2 tile=vec2((abs(world.x)-5.998)*.713,world.z*.5);
		vec2 edge=abs(fract(tile)-.5);
		vec2 seam=smoothstep(vec2(.478)-fwidth(tile)*.4,vec2(.5)+fwidth(tile)*.4,edge);
		color=vec3(.732,.583,.424)*(1.-.281*max(seam.x,seam.y))*(.91+.18*texture(fibres,world.xz*.281).g);
	}
	if(asphalt && id==0. && up>.84) {
		float grate=smoothstep(.49,.57,abs(fract(world.z*9.)-.5)*2.);
		color+=vec3(.096,.101,.105)*grate;
	}
	float satin = float(id==6. || id==11. || id==12.);
	float fresnel = 1.-max(0.,dot(NORMAL,VIEW));
	ALBEDO = color*mix(vec3(.754,.724,.709),vec3(1.02,1.,.96),smoothstep(-.7,1.,up));
	SPECULAR = mix(.113,.24,satin);
	ROUGHNESS = mix(.74,.37,satin);
	EMISSION = vec3(.55,.82,1.)*.057*fresnel*fresnel*fresnel+color*(id==3. ? (light_on ? 1.14 : .55) : .042);
}
