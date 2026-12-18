// The same clerestory pattern on the boards, the runner and the woven rugs.
// The room origin is the centre of a 12 m wall bay. Project toward -X, +Z.
uniform sampler2D contact_map : repeat_disable, filter_linear;
vec2 floor_light(vec2 p) {
    vec2 sample_uv = (p+vec2(8.,16.))/vec2(256.,32.);
    float contact = texture(contact_map,sample_uv).r;
    float bay = floor((p.x+.41*(p.y+9.6)+6.)/12.)*12.;
    float open_window = texture(contact_map,vec2((bay+8.)/256.,.5)).g;
    float shift = bay==0. ? 5. : 0.;
    vec2 q = vec2(p.x-bay+.41*(p.y+9.6-shift),p.y+2.35-shift);
    vec2 edge = 1.-smoothstep(vec2(2.07,2.77),vec2(2.74,4.35),abs(q));
    float bars = smoothstep(.0,.21,abs(mod(q.x+.591,1.182)-.591));
    bars *= smoothstep(.0,.43,abs(q.y-.94));
    float beam = edge.x*edge.y*(.43+.57*bars);
    float penumbra = max(0.,1.-dot(q*vec2(.182,.147),q*vec2(.182,.147)));
    return vec2(contact,open_window*(.75*beam+.25*penumbra));
}
