shader_type spatial;
uniform vec4 tint : source_color;
varying vec3 local;
void vertex(){ local = VERTEX; }
void fragment(){
	vec2 cell = floor(UV*4.);
	float id = cell.x+4.*cell.y;
	vec3 ink = tint.rgb;
	if (id==13. || id==3. || id==2. || id==8.) {
		ink = id==13. ? vec3(.022,.20,.55) : (id==8. ? vec3(.92,.97,.99) : (id==2. ? vec3(.036,.5,.32) : vec3(.27,.79,.24)));
		vec2 chart = vec2(atan(local.z,local.x)*1.91,asin(clamp(local.y,-1.,1.))*3.82);
		vec2 line = abs(fract(chart)-.5);
		ink += .078*smoothstep(.454,.5,max(line.x,line.y));
	} else if (id==0.) ink = vec3(.027,.06,.105);
	else if (id==4.) ink = vec3(.98,.50,.053);
	else if (id==12.) ink = vec3(.55,.925,.93);
	else ink = mix(ink,vec3(.69,.85,.98),.25+.095*UV.y);
	float rim = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	ALBEDO = ink*mix(vec3(1.),COLOR.rgb,.56);
	EMISSION = vec3(.13,.21,.23)*rim+ink*.055;
	ROUGHNESS = .61;
	SPECULAR = .27;
}
