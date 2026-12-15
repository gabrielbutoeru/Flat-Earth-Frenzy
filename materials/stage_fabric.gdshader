shader_type spatial;
render_mode cull_disabled;
uniform vec3 dye : source_color = vec3(.55,.049,.112);
uniform float spacing = .83;
varying vec3 world;

void vertex() {
    world = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}
void fragment() {
    float x = world.x + world.z;
    float wave = 6.28318 * x / spacing + .22 * sin(world.y*.34+x*.68);
    float fold = .55+.38*sin(wave)+.08*cos(2.*wave);
    float edge = smoothstep(.72,.91,abs(sin(wave*.5)));
    vec3 fabric = dye * (.44+fold*fold) + .022*edge;
    float hem = 1.-smoothstep(.055,.067,abs(world.y-.63));
    ALBEDO=mix(fabric,vec3(.91,.55,.13)*(.67+fold*.38),hem);
    ROUGHNESS=.84;
}
