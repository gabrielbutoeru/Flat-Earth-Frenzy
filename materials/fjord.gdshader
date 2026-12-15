shader_type spatial;
render_mode unshaded, cull_back;
varying vec2 world;
void vertex(){
    world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}
void fragment(){
    vec2 p = world * vec2(.38, 1.45);
    float t = TIME * .48;
    float wave = sin(1.38*p.y + sin(p.x + t) + t) * sin(p.x*.68 - p.y*.9 + t);
    vec3 surface = mix(vec3(.016,.365,.60),vec3(.058,.54,.79), .5+.5*wave);
    float glint = smoothstep(.89,.97, wave);
    ALBEDO = surface + glint * vec3(.32,.33,.23);
}
