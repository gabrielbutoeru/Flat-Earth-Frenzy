shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
uniform sampler2D fibres : repeat_enable, filter_linear_mipmap_anisotropic;
#include "res://home/clerestory.gdshaderinc"
varying vec3 world;
varying vec3 normal_world;
varying float height;
varying vec2 ends;
void vertex() {
    world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    normal_world = normalize(MODEL_NORMAL_MATRIX*NORMAL);
    height = -VERTEX.y;
    ends=vec2(2.+VERTEX.x,2.-VERTEX.x)*length(MODEL_MATRIX[0].xyz);
}

void fragment() {
    vec2 p = world.xz;
    float wall = smoothstep(5.5,10.1,abs(world.z));
    vec2 lighting = floor_light(p);
    float exposure = lighting.x;
    float pool = lighting.y;
    vec3 oak;
    ROUGHNESS = .69;
    SPECULAR = .175;
    if (normal_world.y > .9) {
        // Stagger the end joints, then sample a different part of the continuous grain per plank.
        vec2 st = p/vec2(3.97,.689);
        st.x += fract(floor(st.y)*.413)*.98;
        vec2 plank = floor(st);
        float seed = fract(sin(dot(plank,vec2(27.27,57.39)))*414.728);
        vec2 uv = p*vec2(.147,.399);
        float grain = textureGrad(fibres,uv+vec2(seed,seed*.78),dFdx(uv),dFdy(uv)).r;
        vec2 f = fract(st);
        vec2 a = max(fwidth(p)*.59,vec2(.001));
        vec2 border = min(f,1.-f)*vec2(3.97,.689);
        vec2 joint = 1.-smoothstep(vec2(.012)-a,.016+a,border);
        vec2 bevel = 1.-smoothstep(vec2(.027)-a,.045+a,f*vec2(3.97,.689));
        float seam = max(joint.x,joint.y);
        float edge = max(bevel.x,bevel.y);
        oak = mix(vec3(.49,.219,.087),vec3(.687,.371,.155),seed);
        oak *= (1.+.49*(grain-.5))*(1.+.156*edge-.53*seam);
        ROUGHNESS = .51+.135*grain+.18*seam;
        SPECULAR = .26;
        float end=min(ends.x,ends.y);
        float lip_width=max(.004,fwidth(end)*.57);
        float lip=1.-smoothstep(.107-lip_width,.113+lip_width,end);
        float inlay=1.-smoothstep(.01,.014+lip_width,abs(end-.122));
        oak=mix(oak,vec3(.657,.349,.16)*(.83+.294*grain),lip);
        oak*=1.-.44*inlay;
    } else {
        vec2 uv=vec2(p.x+p.y,-world.y)*vec2(.16,.52);
        float grain=texture(fibres,uv).r;
        oak = mix(vec3(.43,.198,.087),vec3(.19,.073,.04),smoothstep(.04,.25,height));
        oak *= .84+.3*grain;
        oak *= 1.+.34*exp(-abs(height-.081)*54.)-.38*exp(-abs(height-.21)*57.);
        if (height>.34) {
            float trim = fract((height-.34)/.484);
            oak *= .75+.41*trim+.36*smoothstep(.83,.99,trim);
        }
        exposure = .89;
        pool *= .18;
    }
    vec3 lit = oak*mix(vec3(.81,.752,.692),vec3(1.217,1.117,1.024),pool);
    lit *= mix(vec3(1.),vec3(.63,.601,.595),wall)*mix(vec3(.93,.77,.71),vec3(1.),exposure)*exposure;
    ALBEDO=lit;
    EMISSION=lit*(vec3(.071,.058,.056)+vec3(.276,.193,.111)*pool);
}
