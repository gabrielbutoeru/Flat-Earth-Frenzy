shader_type canvas_item;
render_mode unshaded;
uniform sampler2D capture : hint_screen_texture, filter_linear, repeat_disable;
uniform vec3 tint = vec3(1.);
void fragment() {
	// Resolve high-contrast subpixel edges before the HUD is drawn. A very
	// small shoulder leaves the white cores of bulbs and metal legible.
	vec2 p=SCREEN_UV;
	vec2 d=SCREEN_PIXEL_SIZE*.853;
	vec3 c=texture(capture,p).rgb;
	vec3 a=texture(capture,p+d).rgb;
	vec3 b=texture(capture,p-d).rgb;
	vec3 u=texture(capture,p+vec2(d.x,-d.y)).rgb;
	vec3 v=texture(capture,p-vec2(d.x,-d.y)).rgb;
	vec3 mean=(a+b+u+v)*.25;
	c=mix(c,mean,.252);
	float l=dot(c,vec3(.27,.58,.15));
	c=mix(vec3(l),c,.914);
	c+=vec3(.026,.019,.023)*(1.-l);
	c*=tint;
	c-=.096*smoothstep(vec3(.672),vec3(1.),c)*(c-.672);
	vec2 edge=2.*(p-.5);
	c*=1.-.097*dot(edge,edge)*.5;
	COLOR=vec4(c,1.);
}
