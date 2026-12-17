shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform sampler2D fabric : source_color, filter_linear_mipmap;
uniform vec3 dye : source_color;
uniform bool winter;
void fragment() {
	vec3 base = texture(fabric,UV).rgb;
	// Vertex colors encode a bind-pose garment mask and the fabric coordinates.
	float pattern = dot(base,vec3(.4,.42,.18));
	vec3 knit = dye*(.49+pattern*1.52);
	float band = 1.-smoothstep(.007,.013,abs(COLOR.g-.268));
	float trim = 1.-smoothstep(.002,.006,abs(abs(COLOR.g-.268)-.025));
	float diamond = abs(fract(COLOR.b*15.)-.5)+abs(COLOR.g-.268)*27.;
	if(winter) knit = mix(knit,vec3(.95,.845,.63),max(trim,band*(1.-smoothstep(.31,.43,diamond))));
	else knit = mix(knit,vec3(.93,.49,.09),trim*.82);
	ALBEDO = mix(base,knit,COLOR.r);
	ROUGHNESS = .83;
}
