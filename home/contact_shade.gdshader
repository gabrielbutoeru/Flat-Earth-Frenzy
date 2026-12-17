shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, shadows_disabled;
uniform sampler2D depths : hint_depth_texture, filter_nearest, repeat_disable;

// Quality only. Opposite samples cancel the slope of a flat surface.
// Use inverse projection coefficients so the radius stays stable in metres.
void vertex() {
	POSITION = vec4(VERTEX.xy,1.,1.);
}

float depth_at(vec2 uv, vec2 coeffs) {
	float d = textureLod(depths,uv,0.).x;
	return 1./max(.0001,d*coeffs.x+coeffs.y);
}
float arc(vec2 uv, vec2 offset, float z, float radius, vec2 coeffs) {
	vec2 gap = z-vec2(depth_at(uv+offset,coeffs),depth_at(uv-offset,coeffs));
	vec2 slope = gap*inversesqrt(radius*radius+gap*gap);
	// A far surface behind the silhouette cannot cast a contact shadow.
	float obstruction = max(0.,slope.x+slope.y-.122);
	return obstruction * (1.-smoothstep(.334,1.58,max(gap.x,gap.y)));
}

void fragment() {
	vec2 coeffs=vec2(INV_PROJECTION_MATRIX[2].w,INV_PROJECTION_MATRIX[3].w);
	float z=depth_at(SCREEN_UV,coeffs);
	float shade=0.;
	if (z<39.) {
		vec2 pixel=.5*vec2(PROJECTION_MATRIX[0].x,PROJECTION_MATRIX[1].y)/max(z,1.);
		float r=max(.092,z*.005);
		shade+=arc(SCREEN_UV,vec2(r,0.)*pixel,z,r,coeffs);
		shade+=arc(SCREEN_UV,vec2(0.,r)*pixel,z,r,coeffs);
		shade+=arc(SCREEN_UV,vec2(.127,.127)*pixel,z,.18,coeffs);
		shade+=arc(SCREEN_UV,vec2(-.127,.127)*pixel,z,.18,coeffs);
		shade+=arc(SCREEN_UV,vec2(.341,.121)*pixel,z,.362,coeffs);
		shade+=arc(SCREEN_UV,vec2(-.121,.341)*pixel,z,.362,coeffs);
		shade+=arc(SCREEN_UV,vec2(.273,-.49)*pixel,z,.561,coeffs);
		shade+=arc(SCREEN_UV,vec2(.49,.273)*pixel,z,.561,coeffs);
	}
	ALBEDO=vec3(.039,.017,.024);
	ALPHA=min(.46,shade*.091)*(1.-smoothstep(24.,39.,z));
}
