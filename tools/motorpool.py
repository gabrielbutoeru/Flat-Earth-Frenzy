"""Die-cast chase models. Y up, nose along -Z. Swatch IDs select enamel in motor.gdshader."""
from math import pi, tau, sin, cos, copysign

def curve(x):
    return copysign(abs(x)**.48,x)

def shell(rows, color, n=32):
    # Horizontal sections: height, half-width, front, rear, material of band below.
    prev=None
    for y,r,a,b,*trim in rows:
        row=[]
        for i in range(n):
            angle=tau*i/n
            row.append(vertex((r*curve(cos(angle)),y,(a+b+(b-a)*curve(sin(angle)))*.5)))
        if prev is None:
            face(row,color)
        else:
            for i in range(n):
                face((prev[i-1],row[i-1],row[i],prev[i]),trim[0] if trim else color,soft=True)
        prev=row
    face(row[::-1],color)

def wheels(z,r,width):
    for k in (-1,1):
        p=(width*k,r+.025,z)
        tire=[(-.18,.72),(-.17,.9),(-.1,1),(.1,1),(.17,.91),(.19,.7),(.17,.54)]
        rot=(0,0,-k*pi/2)
        lathe(p,[(x,r*s,r*s) for x,s in tire],'ink',20,rot)
        lathe(p,[(.165,r*.55,r*.55),(.198,r*.52,r*.52),(.218,r*.4,r*.4)],'foil',16,rot)
        cyl((k*(width+.219),p[1],z),r*.24,r*.23,.022,'navy',12,rot)

def cabin(color,h,front,back,top_a,top_b,w):
    a=top_a; b=top_b
    shell([(h-.075,.935,front,back),(h,.925,front,back),
           (h+.038,.91,front+.025,back-.018,'aqua'),
           (w-.14,.798,a,b,'sky'),(w-.11,.79,a+.018,b-.02,'aqua'),
           (w-.06,.772,a+.05,b-.06),(w-.014,.69,a+.14,b-.14),
           (w,.56,a+.24,b-.24)],color,40)
    for k in [-1,1]:
        for u in (-.88,.88):
            link((k*.757,h-.035,(front+back+(back-front)*u)*.5),
                 (k*.654,w-.086,(a+b+(b-a)*u)*.5),.084,color,n=10)
        link((k*.92,h,(front+back)*.5),(k*.785,w-.105,(a+b)*.5),.059,color)
        orb((k*.97,h-.008,front+.26),(.14,.098,.142),color)
        orb((k*.99,h,front+.36),(.107,.073,.04),'sky')
        orb((k*.995,h-.138,(front+back)*.5-.16),(.04,.04,.119),'brass')

def car(name,col,h,top,front,back,a,b,length=1.86):
    suv=name=='summit'
    sport=name=='flash'
    L=length
    shell([(.28,.74,-L+.17,L-.14),(.32,.93,-L+.06,L-.02,'navy'),
           (.52,1.005,-L,L,'navy' if suv else col),
           (h-.24,1.015,-L,L),(h-.12,.99,-L+.04,L-.016),
           (h-.055,.956,-L+.14,L-.067),(h,.92,front,back)],col)
    cabin(col,h,front,back,a,b,top)
    for k in [-1,1]:
        wheels(k*(L-.61),.416 if suv else .38,.922)
        for side in (-1,1):
            orb((side*.944,.57,k*(L-.61)),(.128,.39,.526),col,16,m=8)
        case(0,.565,k*(L-.026),1.955,.26,.343,.16,'navy' if suv else 'ink',.07)
        case(0,.454,k*(L+.095),1.31,.1,.152,.068,'foil',.023)
        orb((k*.656,h-.304,-L+.061),(.233,.108 if sport else .188,.11),'cream',16,m=9)
        orb((k*.725,h-.302,L-.06),(.173,.21,.128),'coral',16,m=8)
        orb((k*.72,h-.35,L+.055),(.12,.046,.026),'rose')
    orb((0,.676,-L),(.366,.081,.05),'ink',16)
    panel(0,.704,L+.018,.46,.146,.039,'cream')
    if suv:
        # Split, steeply raked hatch, floating lip and roof luggage.
        case(0,1.274,1.876,1.84,.113,.34,.15,col)
        panel(0,1.078,L+.012,1.258,.243,.047,'gold')
        # Raised bumper, inset tail lamps, luggage straps, antenna and trim.
        case(0,.542,L+.067,1.976,.219,.261,.119,'foil',.049)
        link((.563,top+.018,.912),(.282,top+.652,.917),.022,'ink')
        orb((.282,top+.652,.917),(.079,.079,.079),'coral',14,m=8)
        for k in [-1,1]:
            case(k*.754,1.193,L+.043,.236,.51,.144,.069,'coral',.047)
            case(k*.754,1.003,L+.076,.218,.088,.104,.051,'cream')
            panel(k*.979,.749,.152,.073,.079,2.033,'navy')
            panel(k*.993,1.104,.522,.063,.071,.202,'foil')
            for j in [-1,1]:
                for n in range(6):
                    ang=n*tau/6
                    cyl((k*1.126,.441+.173*cos(ang),j*(L-.61)+.173*sin(ang)),.034,.034,.022,'navy',8,(0,0,pi/2))
        panel(0,.925,L+.04,.486,.053,.08,'navy')
        for k in [-1,1]:
            link((k*.62,top-.036,-.32),(k*.62,top-.036,.954),.068,'navy')
            panel(0,top+.036,k*.433+.308,1.48,.078,.115,'foil')

        case(0,top+.345,.25,1.182,.272,1.314,.18,'aqua',.089)
        case(0,top+.226,.25,1.196,.037,1.33,.18,'butter')
        for k in [-1,1]:panel(k*.37,top+.216,.25,.079,.28,1.343,'brass')
        for k in [-1,1]:
            link((k*.63,.319,L-.3),(k*.63,.285,L+.195),.091,'foil',n=16)
            disc(k*.63,.285,L+.199,.069,.02,'ink')
    if name=='taxi':
        case(0,top+.16,.17,.64,.19,.28,.092,'butter')
    if sport:
        case(0,1.345,1.626,2.13,.1,.354,.12,'ink')
        for k in [-1,1]:
            panel(k*.622,1.154,1.62,.08,.37,.11,'navy')
            disc(k*.46,.438,L+.179,.081,.118,'ink')
    finish('toon_'+name)

def truck():
    shell([(.32,.86,-2.62,2.44),(.41,1.059,-2.779,2.56),(.74,1.08,-2.773,2.56)],'navy')
    shell([(.54,1.01,-2.786,-.61),(1.256,1.036,-2.76,-.62),(1.337,.94,-2.72,-.644)],'rose')
    cabin('rose',1.33,-2.74,-.64,-2.365,-.711,2.417)
    for z in (-1.79,1.686): wheels(z,.469,1.018)
    case(0,.887,.92,2.275,.188,3.346,.088,'foil')
    panel(0,1.862,-.715,2.256,2,.143,'butter')
    case(0,2.985,.93,2.37,.166,3.45,.14,'cream')
    for k in [-1,1]:
        panel(k*1.092,1.848,.95,.132,2.062,3.319,'cream')
        panel(k*1.165,1.67,.95,.03,.52,3.245,'aqua')
        panel(k*1.165,2.095,.95,.03,.186,3.245,'rose')
        panel(k*1.086,1.866,2.629,.151,2.027,.073,'butter')
        panel(k*.865,.608,2.557,.328,.19,.074,'coral')
        panel(k*.66,.913,-2.764,.493,.214,.108,'cream')
        for j in range(3):panel(k*.622,1.166+.578*j,-.258,.72,.56,.787,'brass' if j%2 else 'birch')
    finish('toon_truck')

def loads():
    # Fallen items use a center pivot for tumble.
    for j in range(12):
        a,b=(j/12-.5)*pi,((j+1)/12-.5)*pi
        for i in range(24):
            u,v=i*tau/24,(i+1)*tau/24
            pts=[vertex((.72*cos(t)*cos(q),.72*sin(t),.72*cos(t)*sin(q))) for t,q in [(a,u),(b,u),(b,v),(a,v)]]
            face(pts,'cream' if j in (0,11) else ('gold','cream','coral','cream','mint','cream')[i//4],soft=True)
    finish('toon_ball')
    panel(0,0,-.128,1.646,1.434,.7,'cocoa',.065)
    case(0,.754,-.127,1.752,.112,.804,.111,'ink')
    panel(0,.385,.227,1.486,.423,.04,'brass')
    panel(0,.023,.34,1.726,.185,.446,'cocoa')
    for i in range(18):
        x=(i-8.5)*.084
        panel(x,.116,.42,.08,.061,.266,'cream',.005)
        if i%7 not in (2,6):panel(x+.04,.168,.364,.044,.048,.193,'ink',.006)
    for k in [-1,1]:
        link((k*.761,-.71,.426),(k*.761,.056,.426),.06,'cocoa')
        panel(k*.762,-.688,.049,.12,.099,1.061,'ink')
        panel(k*.093,-.584,.254,.082,.046,.208,'gold')
    finish('toon_piano')
    case(0,.022,.051,1.614,.453,1.053,.14,'aqua',.08)
    case(0,.613,-.341,1.644,1.031,.368,.17,'mint',.092)
    for k in (-1,1):
        case(k*.725,.343,.109,.309,.593,.942,.139,'mint',.087)
        case(k*.282,.139,.186,.556,.217,.782,.099,'cream',.06)
        for j in (-1,1):cyl((k*.673,-.503,j*.396),.061,.086,.206,'cocoa')
    finish('toon_sofa')
    for k in (-1,1):
        panel(k*.64,.573,0,.112,1.088,.133,'navy')
        case(k*.64,.128,0,.36,.115,.754,.115,'ink')
        cyl((k*.64,1.204,0),.116,.094,.186,'gold')
    panel(0,.715,0,1.784,.552,.129,'rose')
    for j in range(-2,3):
        for k in [-1,1]:box((.334*j,.715,k*.07),(.169,.555,.025),'cream',(0,0,-.46))
    finish('toon_works')

def build(lib):
    globals().update({k:lib[k] for k in ('box','panel','case','cyl','lathe','orb','link','disc','vertex','face','finish')})
    car('summit','gold',1.278,2.078,-1.338,1.932,-.707,1.011,2.082)
    car('mint','mint',1.144,1.94,-1.07,1.65,-.594,1.339)
    car('taxi','gold',1.162,1.871,-1.094,1.486,-.562,.99)
    car('coupe','rose',1.082,1.686,-1.157,1.334,-.562,.697)
    car('violet','wool',1.192,2.024,-1.076,1.679,-.566,1.433)
    car('pursuit','navy',1.25,2.042,-1.205,1.831,-.725,1.5,2.055)
    car('flash','coral',.957,1.457,-1.476,1.285,-.449,.714,2.019)
    truck()
    loads()
