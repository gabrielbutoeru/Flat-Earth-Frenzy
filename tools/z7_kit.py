"""Z-7 modular blockout. Y up, one swatch atlas and baked vertex AO."""
from math import sin,cos,tau,pi

def bulkhead():
    panel(0,4.5,-.4,8,15,.72,'ink')
    for k in [-1,1]:
        panel(2*k,4.4,0,3.94,9,.21,'navy')
        panel(2*k,3.4,.138,3.88,4.68,.17,'foil',.066)
        panel(2*k,3.7,.243,3.54,3.36,.1,'ink')
        for i in [-1,1]:
            panel(2*k+i*.836,3.7,.31,1.61,3.12,.071,'sky')
            panel(2*k+i*.836,5.15,.356,1.28,.074,.04,'mint')
        panel(2*k,1.53,.24,3.25,.25,.06,'aqua')
        for j in range(6):panel(2*k+.17*j-.4,1.53,.285,.085,.134,.042,'mint' if j<2 else 'ink')
    for y,c in [(.4,'aqua'),(.88,'butter'),(6.52,'brass'),(7.06,'foil')]:
        link((-4,y,.39),(4,y,.39),.19,c,n=12)
        for k in [-3,0,3]:link((k-.09,y,.39),(k+.09,y,.39),.229,'ink',n=12)
    panel(0,4,.43,.45,8.35,.49,'navy',.1)
    panel(0,4,.69,.19,4.52,.053,'mint')
    panel(0,6,.47,6.42,.39,.69,'ink')
    panel(0,5.91,.824,5.88,.153,.061,'cream')
    finish('z7_wall')
    # Four metre tile with inset channels, marker lamps and amber edge rails
    panel(0,-.669,0,4,1.26,16.98,'ink')
    for k in (-1,1):
        for j in range(4):
            panel(0,-.072,(j+.5)*k*2,3.966,.144,1.971,'foil',.043)
        panel(0,.006,k*5.96,3.94,.014,.112,'butter')
        panel(0,.004,k*6.25,2.77,.018,.112,'aqua')
        panel(0,.005,k*8.15,3.97,.115,.47,'navy')
    finish('z7_floor')
    case(0,-.02,0,4,.49,3,.18,'ink')
    for k in (-1,1):
        case(0,0,k*1.364,4,.284,.235,.092,'gold')
        for x in range(-3,4): disc(x*.532,-.258,k*1.5,.117,.05,'foil')
    for x in range(-5,5):panel(.2+x*.4,-.052,0,.369,.109,2.5,'navy')
    for k in (-1,1):box((0,.018,k*.393),(.239,.029,.994),'mint',(0,k*.571,0))
    finish('z7_belt')
    case(0,0,0,3,.453,2.7,.248,'aqua')
    case(0,-.093,0,3.05,.077,2.74,.22,'mint')
    panel(0,-.015,0,2.61,.046,2.31,'silver')
    finish('z7_step')

def machines():
    # Oceans with scalloped continents and polar caps.
    def point(u,v):
        return vertex((cos(u)*cos(v),sin(v),sin(u)*cos(v)))
    for i in range(44):
        u=i*tau/44
        for j in range(24):
            v=(j-12)*pi/24
            q=u+tau/44
            t=v+pi/24
            land=cos(3*u+v*1.8)+.73*sin(5*v-2*u)+.36*cos(8*u-6*v)+.28*sin(13*u+v*11)
            c='cream' if abs(v+.06)>1.26 else ('mint' if land>.81 else 'aqua' if land>.25 else 'sky')
            face([point(u,v),point(u,t),point(q,t),point(q,v)],c,soft=True)
    finish('z7_globe')
    for y,r,h,c in [(.18,1.51,.34,'ink'),(.43,1.31,.24,'butter'),(4.53,1.54,.35,'navy'),(4.82,1.32,.22,'mint')]:
        cyl((0,y,0),r,r,h,c,24)
    lathe((0,0,0),[(.46,1.18,1.18),(.86,1.28,1.28),(3.8,1.28,1.28),(4.38,1.16,1.16)],'aqua',24)
    for k in (-1,1):
        link((k*1.12,.46,.642),(k*1.12,4.38,.642),.13,'foil')
        link((k*.91,.65,.945),(k*.91,4.3,.945),.048,'mint')
    disc(0,2.44,1.22,.907,.204,'navy')
    disc(0,2.44,1.336,.749,.057,'mint')
    disc(0,2.44,1.381,.639,.04,'sky')
    finish('z7_pod')
    for a in range(8):
        t=a*pi/4
        box((sin(t)*.85,cos(t)*.85,0),(.593,1.15,.117),'foil',(0,.39,-t),bevel=.049)
    disc(0,0,0,.41,.408,'gold')
    disc(0,0,.22,.21,.067,'ink')
    finish('z7_fan')
    case(0,.303,0,1.36,.28,1.43,.284,'navy')
    cyl((0,.52,0),.41,.295,.58,'aqua',16)
    orb((0,.98,0),(.73,.605,.593),'cream',16,m=9)
    for z,r,c in [(.469,.425,'ink'),(.59,.336,'coral'),(.644,.205,'rose')]:disc(0,1,z,r,.118,c)
    finish('z7_turret')
    for k in (-1,1):
        orb((k*.2,.118,.123),(.174,.131,.246),'navy')
    lathe((0,0,0),[(.174,.161,.161),(.34,.354,.354),(1.163,.354,.354)],'mint',16)
    cyl((0,1.16,0),.414,.414,.161,'foil',16)
    cyl((0,1.28,0),.321,.35,.15,'brass',16)
    for k in (-1,1):
        orb((k*.157,.774,.318),(.151,.181,.1),'cream')
        orb((k*.133,.77,.407),(.071,.098,.041),'ink')
    finish('z7_tube')
    for i in range(4):
        if i==0:
            lathe((0,0,0),[(-.661,.63,.63),(-.56,.63,.63),(.206,.274,.274),(.419,.286,.286)],'brass',24)
            cyl((0,.45,0),.384,.384,.139,'foil',24)
        if i==1:
            orb((0,0,0),(.453,.879,.453),'gold',18,m=12)
            for y in [-.36,.36]:cyl((0,y,0),.446,.446,.14,'ink',18)
        if i==2:
            panel(0,0,0,1.38,.976,.77,'cream',.103)
            panel(0,.064,.391,1.128,.593,.06,'ink')
            panel(0,.064,.43,.875,.434,.039,'mint')
        if i==3:
            lathe((0,0,0),[(-.61,.586,.586),(-.456,.58,.58),(.587,.137,.137),(.772,.02,.02)],'coral',24)
            cyl((0,-.17,0),.476,.367,.258,'cream',24)
        finish('z7_part'+str(i))

def scales():
    for k in (-1,1):
        case(k*.88,.728,0,1.51,.674,2.1,.494,'ink',.203)
        cyl((k*.88,1,0),.472,.44,.974,'foil',16)
        orb((k*1.775,3.3,0),(.907,.798,.773),'gold',16,m=9)
        link((k*1.795,3,0),(k*2.15,1.748,.4),.479,'ink',n=12)
    orb((0,2.637,0),(1.834,1.578,1.317),'navy',22,m=13)
    for z,r,c in [(1.26,.988,'foil'),(1.403,.772,'ink'),(1.51,.624,'mint')]:disc(0,2.651,z,r,.218,c)
    orb((0,4.285,.122),(1.28,.971,.949),'aqua',20,m=12)
    orb((0,4.055,.842),(1.114,.469,.611),'mint',16,m=8)
    for k in (-1,1):
        orb((k*.514,4.646,.871),(.418,.326,.219),'butter',14)
        orb((k*.518,4.623,1.071),(.084,.24,.059),'ink')
        orb((k*.314,4.242,1.38),(.086,.069,.061),'navy')
    finish('z7_scales')
    orb((0,0,0),(.953,.91,.88),'coral',16,m=10)
    for j in range(-1,2):orb((j*.52,-.216,.594),(.294,.458,.27),'brass')
    finish('z7_fist')

def build(lib):
    globals().update({k:lib[k] for k in ('box','panel','case','cyl','lathe','orb','link','disc','vertex','face','finish')})
    bulkhead()
    machines()
    scales()
