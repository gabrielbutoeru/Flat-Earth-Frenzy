shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float spread;
void fragment() {
	vec2 p = vec2(UV.x,abs(UV.y*2.-1.));
	float r = length(p);
	float d = p.x*spread-p.y;
	float aa = max(fwidth(d),.001);
	float rim = smoothstep(-aa,aa,d)-smoothstep(.012-aa,.012+aa,d);
	float arc = smoothstep(.972-aa,.972+aa,r)-smoothstep(.987-aa,.987+aa,r);
	float gate = smoothstep(.065,.24,p.x)*(1.-smoothstep(.98,1.,r))*smoothstep(-aa,aa,d);
	ALBEDO = mix(vec3(1.,.276,.067),vec3(1.,.75,.215),clamp(rim+arc,0.,1.));
	ALPHA = gate*(.19+.44*rim+.58*arc);
}
