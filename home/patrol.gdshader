shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec2 span;
uniform bool alert;
uniform float sight;
varying float distance_m;
varying float along;
void vertex(){
	distance_m = length(VERTEX.xz);
	along = (MODEL_MATRIX*vec4(VERTEX,1.)).x;
}
void fragment(){
	float range = distance_m/sight;
	float step_edge = smoothstep(0.,.26,min(along-span.x,span.y-along));
	float lip = 1.-smoothstep(.004,.023,abs(.974-range));
	ALBEDO = alert ? vec3(1.,.092,.047) : vec3(1.,.61,.12);
	ALPHA = step_edge*smoothstep(.04,.18,range)*(1.-smoothstep(.98,1.,range))*((alert ? .214 : .104)+.41*lip);
}
