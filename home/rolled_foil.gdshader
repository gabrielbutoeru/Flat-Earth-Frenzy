shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled;
varying vec3 local;
// MSAA can extrapolate UVs beyond thin bevels. Never change palette
// across a triangle, even on a grazing view of its edge.
varying flat vec2 paint_cell;
void vertex() {
	paint_cell = floor(UV*4.);
	local=VERTEX;
	if (paint_cell==vec2(3.,0.)) {
		vec2 center = local.x<0. ? vec2(-.404,.232) : vec2(.363,-.321);
		float phase = TIME*3.1+MODEL_MATRIX[3].x*1.57+sign(local.x)*1.48;
		VERTEX.xy = center+(local.xy-center)*smoothstep(.24,1.,sin(phase));
	}
}
void fragment(){
    vec2 cell = paint_cell;
    float id=cell.x+cell.y*4.;
    vec3 n=normalize(NORMAL);
    vec3 v=reflect(-VIEW,n);
    float crease=sin(local.z*26.+local.x*17.+4.*sin(12.*local.y));
    float band=dot(v,vec3(.39,.89,.23))+.053*crease;
    float broad=exp(-abs(band-.36)*4.);
    float shine=exp(-abs(band-.63)*26.)+.56*exp(-abs(band+.4)*14.);
    float rings=length(local.xy)*216.;
    float brushed=sin(rings)*(1.-smoothstep(.72,3.,fwidth(rings)));
    vec3 base=mix(vec3(.107,.129,.185),vec3(.54,.587,.66),.43+.4*n.y);
    base*=.98+.088*brushed;
    base*=.91+.079*sin(local.z*132.)*(1.-smoothstep(.011,.026,fwidth(local.z)));
    if(abs(local.z)>.339) {
        float rad=length(local.xy);
        base=vec3(.333,.372,.398)*(.86+.23*brushed+.64*smoothstep(.16,.3,rad));
        shine*=.27;
        broad*=.46;
        shine+=.313*pow(max(0.,dot(normalize(local.xy),vec2(.707,.707))),6.);
    }
    ALBEDO=base;
    EMISSION=base*.16+vec3(.18,.219,.261)*broad+vec3(.618,.662,.708)*shine;
    if(id==3.) {
        ALBEDO=vec3(1.,.83,.24);
        EMISSION=vec3(1.7,1.36,.41);
    }
    if(id==0. || id==15.) {
        ALBEDO=(id==0.?vec3(.083,.041,.03):vec3(.31,.142,.054))*(1.+n.y*.25);
        if (id==0.) ALBEDO*=.17+.77*smoothstep(.19,.36,abs(local.z));
        EMISSION=vec3(.012,.006,.003);
    }
}
