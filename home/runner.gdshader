shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled;
uniform vec3 felt : source_color = vec3(.055,.435,.46);
uniform vec3 piping : source_color = vec3(.97,.754,.358);
uniform sampler2D fibres : repeat_enable, filter_linear_mipmap_anisotropic;
#include "res://home/clerestory.gdshaderinc"
varying vec2 world_xz;
void vertex() {
	world_xz=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
uniform bool yard = false;
void fragment() {
	float edge = abs(UV.y);
	float w = max(fwidth(edge),.001);
	float binding = smoothstep(.83-w,.83+w,edge)-smoothstep(.885-w,.885+w,edge);
	float ticks = smoothstep(.68-w,.68+w,edge)-smoothstep(.704-w,.704+w,edge);
	float blend = 1.-smoothstep(.018,.19,w);
	float v = abs(fract(UV.x/3.65+.5)-.5)*3.65;
	float dist = abs(v+edge*1.12-.413);
	float stitch = 1.-smoothstep(.04,.04+max(.012,fwidth(dist)),dist);
	float weave = 1.16*(texture(fibres,UV*vec2(.239,.298)).b-.5);
	vec3 cloth = felt*(1.-.24*edge*edge+weave);
	ALBEDO = mix(cloth,piping,clamp(binding+.55*ticks+.81*stitch,0.,1.)*blend);
	ALBEDO *= .942+.097*cos(UV.x*.631+UV.y*.417);
	if (!yard) {
		float cut=min(UV2.x,UV2.y);
		float seam=smoothstep(.011,.079,cut);
		float hem=1.-smoothstep(.012,.036,abs(cut-.116));
		ALBEDO=mix(ALBEDO,piping,.83*hem*blend);
		vec2 light_pair=floor_light(world_xz);
		ALBEDO*=(.73+.27*seam)*light_pair.x*(.97-.11*smoothstep(.945,1.,edge));
		EMISSION=ALBEDO*vec3(.39,.251,.161)*light_pair.y;
	}
	if (yard) {
		// Sandstone pavers, with rounded corners and occasional shallow fissures.
		vec2 tile=vec2(UV.x*.92,UV.y*.5+.5);
		vec2 uv=fract(tile)-.5;
		float seed=fract(sin(floor(tile.x)*18.273)*332.153);
		vec2 q=abs(uv)-vec2(.394,.401);
		float radius=length(max(q,vec2(0.)))+min(max(q.x,q.y),0.);
		float aa=max(.002,.57*length(fwidth(tile)));
		if (radius>.082) discard;
		float rim=smoothstep(.04-aa,.081+aa,radius);
		float grain=texture(fibres,UV*.594).g;
		float crack=abs(uv.x-abs(uv.y-.1)*.243-.031*sin(uv.y*17.)+.171);
		float score=(1.-smoothstep(.005,.009+aa,crack))*smoothstep(-.097,.38,uv.y)*step(.71,seed);
		vec3 rock=mix(vec3(.623,.425,.293),vec3(.878,.705,.492),seed);
		ALBEDO=rock*(.898+.202*grain-.242*score-rim*(.262-.41*uv.y));
	}
	ROUGHNESS = .91;
}
