"""Additional props built inside polar_orbit.py's Blender modeling context.
Coordinates are (right, up, toward camera). Front faces +Z."""
assets=out/'assets'/'soundstage'
assets.mkdir(exist_ok=True)
iron='222437'; ink='0c1426'; brass='d79a45'; brass2='ffe5a0'
wine='ab1536'; stone='b97645'; sand='e0a163'; jade='008c80'; terra='884432'
lit='ffdf84'; slate='48556c'; lino='434252'; bone='fff1cc'
def lens(x,y,z,r,d,c):
    tube((x,y,z),r,r,d,c,32,(pi/2,0,0))
def axle(x,y,z,r,d,c):
    tube((x,y,z),r,r,d,c,32,(0,0,pi/2))
def bar(p,d,c):
    box(p,d,c,0)
def tripod(y):
    tube((0,y*.67,0),.087,.087,y*.73,silver)
    tube((0,y*.52,0),.154,.154,y*.38,iron)
    for k in range(3):
        q=k*tau/3+.25
        ex,ez=cos(q),sin(q)
        beam((0,y*.69,0),(ex,.09,ez),.067,iron)
        beam((0,y*.34,0),(.68*ex,.57,.68*ez),.035,silver)
        ball((ex,.064,ez),(.154,.071,.14),ink)
    tube((0,y,0),.24,.24,.19,brass)
# Double magazine motion picture camera on a tripod
tripod(1.81)
box((0,2.38,0),(.98,1.05,1.72),iron,.17)
for s in [-1,1]:
    box((s*.49,2.37,0),(.05,.81,1.32),slate,.21)
    box((s*.535,2.62,-.13),(.057,.12,.43),red,.2)
    for k in range(4):box((s*.541,2.25,k*.125-.29),(.046,.28,.063),ink)
    axle(s*.551,2.23,.42,.125,.095,brass)
    beam((s*.36,2,-.44),(s*.46,1.53,-1.34),.043,silver)
    beam((s*.44,1.61,-1.18),(s*.51,1.41,-1.6),.077,ink)
for z in [-.54,.54]:
    axle(0,3.223,z,.528,.61,ink)
    for s in [-1,1]:
        axle(s*.309,3.223,z,.49,.068,brass)
        axle(s*.35,3.223,z,.443,.071,slate)
        axle(s*.398,3.223,z,.096,.073,brass2)
        for k in range(6):
            a=tau*k/6
            axle(s*.39,3.223+.287*cos(a),z+.287*sin(a),.105,.031,ink)
for z,r,d,c in [(-.98,.276,.35,ink),(-1.18,.21,.08,glass),(.93,.38,.3,ink),(1.05,.42,.12,brass),(1.27,.392,.28,iron),(1.51,.49,.25,ink),(1.655,.425,.046,glass),(1.691,.331,.033,navy)]:
    lens(0,2.39,z,r,d,c)
ball((-.139,2.516,1.728),(.092,.083,.012),ice)
for s in [-1,1]:
    for z in [-.71,.71]:
        for y in [2.043,2.708]:axle(s*.526,y,z,.052,.045,brass2)
    for k in range(12):
        a=tau*k/12
        lens(.444*cos(a),2.39+.444*sin(a),1.647,.016,.026,brass2)
    box((s*.537,2.531,-.056),(.059,.055,.527),brass2)
for k in range(6):lens(0,2.39,1.143+k*.041,.42,.015,slate)
for s in [-1,1]:
    beam((s*.509,1.19,.15),(s*.769,.19,.207),.043,brass)
    box((s*.338,2.81,-.969),(.277,.154,.231),slate)
ball((0,2.96,-.854),(.083,.084,.085),red)
finish('cine_camera')
# Fresnel with hinged barn doors
tripod(2.56)
for s in [-1,1]:
    box((s*.727,2.97,0),(.11,.93,.15),gold)
    axle(s*.737,3.39,0,.138,.26,slate)
box((0,2.58,0),(1.57,.14,.15),iron)
for z,r,d,c in [(-.41,.57,.35,iron),(0,.68,.67,slate),(.31,.71,.18,iron),(.411,.59,.045,lit)]:
    lens(0,3.39,z,r,d,c)
for j in range(4):
    a=j*pi/2
    box((cos(a)*.839,3.39+sin(a)*.839,.65),(.12,1.15,.72),iron,.14,(0,.6,a))
for k in range(5):lens(0,3.39,.438+k*.006,.51-k*.1,.015,lit if k%2 else 'fff6ae')
for k in range(16):
    a=k*tau/16
    lens(.645*cos(a),3.39+.645*sin(a),.426,.028,.051,brass)
for k in range(5):lens(0,3.39,-.27+k*.114,.702,.041,iron)
finish('fresnel')
# Case with reinforced corners and a hinged slate on top
for y,w,d in [(.48,2.4,1.18),(1.36,1.86,.96)]:
    box((0,y,0),(w,.89,d),iron)
    for h in [-.4,.205,.41]:
        box((0,y+h,0),(w+.07,.067,d+.06),silver)
    for s in [-1,1]:
        bar((s*(w*.5-.084),y,0),(.12,.85,d+.08),slate)
        box((s*w*.29,y+.13,d*.5+.048),(.23,.285,.08),silver)
        bar((s*w*.29,y+.12,d*.5+.101),(.098,.142,.037),ink)
box((0,2.39,0),(2.05,1.22,.14),ink)
for j in range(2):
    a=.24*j
    box((0,2.95+.366*j,0),(2.112,.251,.201),ink,.1,(0,0,a))
    for k in range(-2,3):
        x=k*.425
        box((x,2.95+.366*j+x*sin(a),.108),(.24,.259,.017),bone,0,(0,0,a+.41))
for h in [1.99,2.33,2.78]:bar((0,h,.08),(1.91,.033,.014),white)
for x in [-.33,.33]:bar((x,2.16,.08),(.024,.331,.012),white)
for s in [-1,1]:
    for h in [.137,.825,1.037,1.735]:
        box((s*(1.105 if h<.9 else .837),h,.008),(.185,.17,1.32 if h<.9 else 1.07),silver)
    for h in [.333,1.207]:
        box((0,h,.64 if h<.9 else .54),(.54,.18,.044),slate)
        box((0,h,.677 if h<.9 else .571),(.378,.078,.049),silver)
    for j in range(3):
        bar((s*.551,2.653-j*.084,.091),(.568-j*.129,.034,.02),bone)
    for j in range(5):
        bar((s*(.212+j*.173),2.129,.09),(.062,.127,.013),bone)
finish('slate')
# Art direction for the lost sun temple
for h,r,d,c in [(.29,1.72,.58,terra),(.62,1.59,.23,brass),(.95,1.46,.425,stone),(1.31,1.33,.3,jade),(3.3,1.22,3.76,sand),(5.14,1.401,.3,terra),(5.41,1.51,.265,brass),(5.74,1.56,.402,jade),(6.13,1.81,.38,sand),(6.419,1.58,.2,brass)]:
    box((0,h,0),(r*2,d,r*2),c,.105)
for s in [-1,1]:
    for k in range(4):
        box((s*.92,1.913+.895*k,1.217),(.29,.804,.17),stone)
        box((s*1.214,1.913+.895*k,0),(.156,.819,2.02),stone)
    box((s*.676,3.27,1.22),(.074,3.316,.11),brass2)
box((0,3.26,1.251),(1.18,3.43,.166),terra)
box((0,3.26,1.361),(.948,3.15,.105),jade)
for y in [2.26,3.26,4.26]:
    box((0,y,1.46),(.697,.697,.16),gold,.09,(0,0,.785))
    box((0,y,1.552),(.429,.429,.073),terra,.09,(0,0,.785))
    lens(0,y,1.61,.14,.088,teal)
for k in range(-2,3):box((k*.54,5.75,1.563),(.273,.273,.072),brass2,.09,(0,0,.785))
for s in [-1,1]:
    for k in range(5):
        y=1.722+k*.746
        box((s*1.181,y,1.17),(.217,.708,.241),'bc854c',.16)
        box((s*1.303,y,0),(.125,.667,1.771),'bc854c',.08)
        lens(s*.912,y+.16,1.341,.091,.088,brass)
        for q in [-1,1]:
            box((s*1.381,y,q*.873),(.156,.424,.465),jade,.17,(pi/4,0,0))
    for h in [.385,1.309,5.434,6.113]:
        for j in range(-3,4):
            lens(j*.406,h,1.756 if h<1 else (1.36 if h<3 else 1.53 if h<6 else 1.835),.055,.052,brass2) if s>0 else None
    tube((s*.649,6.632,0),.429,.349,.314,terra,30)
    tube((s*.649,6.88,0),.349,.051,.365,brass,30)
for j in range(3):
    y=2.26+j
    ball((0,y,1.677),(.117,.117,.086),mint,16)
finish('sun_pillar')
for z,r,d,c in [(0,1.87,.42,terra),(.28,1.728,.21,brass),(.46,1.536,.17,jade),(.58,1.04,.31,gold),(.79,.91,.147,'ffc646')]:
    lens(0,0,z,r,d,c)
for k in range(16):
    a=k*pi/8
    box((1.321*cos(a),1.321*sin(a),.62),(.31,.31,.141),brass2,.13,(0,0,a+.785))
for k in range(24):
    a=k*pi/12
    box((1.897*cos(a),1.897*sin(a),.114),(.487,.248,.18),gold,.22,(0,0,a))
    lens(1.727*cos(a),1.727*sin(a),.482,.059,.071,brass2)
for s in [-1,1]:
    ball((s*.592,.596,.943),(.311,.291,.167),brass2,24)
    ball((s*.592,.596,1.014),(.213,.193,.162),terra,22)
ball((0,0,.927),(.794,.776,.439),gold,44)
for s in [-1,1]:
    ball((s*.324,.045,1.301),(.207,.146,.069),ink,24)
    ball((s*.327,.048,1.352),(.117,.104,.047),mint,16)
    box((s*.368,.231,1.301),(.517,.152,.181),brass,.21,(0,0,s*.242))
    ball((s*.182,-.285,1.329),(.239,.18,.122),brass2,24)
    for j in range(3):lens(s*(.446+.074*j),-.156-.043*j,1.242-.042*j,.043,.033,terra)
    tube((s*.289,-.493,1.331),.014,.077,.272,bone,18)
ball((0,-.16,1.441),(.16,.095,.089),terra,22)
box((0,.445,1.329),(.222,.222,.072),jade,.15,(0,0,.785))
finish('sun_seal')
# Broad curved leaves, two-sided with a raised midrib
rng2=random.Random(996)
for j in range(18):
    a=j*2.399
    reach=rng2.uniform(.8,2.3)
    h=rng2.uniform(1,2.12) if j<12 else rng2.uniform(2.14,3.37)
    tint=['177552','20a675','367950','65b94c','008576','a5c954'][j%6]
    for k in range(10):
        t=k/9
        length=reach*(t**1.27)
        y=h*(1.9*t-.98*t*t)-.54*t**6
        w=.01+.366*(sin(t*pi)**.68)
        nxt=[add((length*cos(a)-u*w*sin(a),y-.209*abs(u)*w+u*.098*t,length*sin(a)+u*w*cos(a))) for u in (-1,0,1)]
        for b,vertex in enumerate(nxt):leaf_uv[vertex]=(b*.5,t)
        if k:
            for i in [0,1]:
                quad=(prev[i],prev[i+1],nxt[i+1],nxt[i])
                face(quad,tint);face(quad[::-1],tint)
        prev=nxt
for i in [-1,0,1]:
    for k in range(5):
        a=k*tau/5
        ball((.51*i+.15*cos(a),1.15+.34*i+.14*sin(a),1.12-.217*i),(.163,.088,.084),red if i==1 else orange,12,(0,0,a))
    ball((.51*i,1.15+.34*i,1.201-.217*i),(.128,.128,.09),gold)
finish('fronds')
# Steel roof module and amber practicals
for y in [-.348,.348]:
    for z in [-.325,.325]:bar((0,y,z),(12,.085,.085),slate)
for j in range(12):
    x=j-5.5
    for z in [-.325,.325]:
        beam((x-.5,.348*(-1)**j,z),(x+.5,-.348*(-1)**j,z),.044,slate,6)
    bar((x-.5,0,0),(.075,.76,.71),iron)
for x in [-4.5,-1.5,1.5,4.5]:
    tube((x,-.58,0),.31,.26,.54,iron,14)
    tube((x,-.857,0),.26,.26,.057,lit,20)
finish('truss')
# Hanging astronaut, visibly attached to the rig
box((0,1.319,-.52),(1.34,1.47,.692),silver,.23)
box((0,1.33,0),(1.285,1.544,.995),white,.24)
for s in [-1,1]:
    for y,c in [(.4,white),(.59,red),(.77,silver),(.91,white)]:
        tube((s*.335,y,0),.29,.29,.238,c,20)
    box((s*.35,.126,.112),(.611,.426,.941),white,.27)
    box((s*.35,-.056,.112),(.623,.156,.961),slate)
    p=(s*.643,1.744,0)
    q=(s*1.091,1.514+.215*s,.088)
    w=(s*1.359,1.69+.611*s,.21)
    ball(p,(.337,.337,.337),white,20)
    beam(p,q,.266,white,20)
    ball(q,(.279,.279,.279),silver,20)
    beam(q,w,.21,white,20)
    ball(w,(.255,.256,.269),white,20)
    beam(Vector(w).lerp(Vector(q),.3),Vector(w).lerp(Vector(q),.48),.236,red,20)
    axle(s*.805,2.698,0,.326,.214,silver)
tube((0,2.018,0),.671,.65,.163,iron,32)
ball((0,2.713,0),(.903,.888,.858),white,40)
for z,c,r in [(.391,ink,.811),(.448,brass,.772),(.515,'aa451e',.718),(.596,'ed8b26',.676)]:
    ball((0,2.705,z),(r,.789*r,.541),c,32)
ball((-.25,2.937,1.051),(.221,.063,.029),brass2,18,(0,.13,.31))
box((0,1.512,.546),(.855,.564,.153),slate)
for i,c in enumerate([mint,red,gold]):lens((i-1)*.201,1.542,.632,.07,.07,c)
finish('stunt_double')
# Foil-wrapped movie prop with outriggers, ladder and an offset dish.
for y,r1,r2,h,c in [(1.02,.58,.41,.38,iron),(1.38,1.58,1.63,.37,brass),(1.93,1.59,1.59,.77,'f6a125'),(2.42,1.63,1.56,.19,'ffe49d'),(2.61,1.17,1.08,.24,iron)]:
    tube((0,y,0),r1,r2,h,c,8)
for i in range(8):
    a=(i+.5)*pi/4
    box((1.462*sin(a),1.954,1.462*cos(a)),(1.09,.665,.092),'e58d23' if i%2 else 'ffb431',.094,(0,a,0))
    for k in [-1,1]:
        beam((1.54*sin(a)-k*.52*cos(a),1.582,1.54*cos(a)+k*.52*sin(a)),(1.54*sin(a)+k*.52*cos(a),2.29,1.54*cos(a)-k*.52*sin(a)),.03,brass2,6)
for i in range(4):
    a=i*pi/2+.63
    pt=Vector((cos(a),0,sin(a)))
    foot=pt*2.88+Vector((0,.156,0))
    joint=pt*1.52+Vector((0,2.38,0))
    tube(foot,.398,.294,.168,brass,24)
    beam(foot,joint,.117,slate,16)
    beam(foot.lerp(joint,.47),foot.lerp(joint,.76),.149,brass2,16)
    for side in (-1,1):
        beam(foot.lerp(joint,.24),pt*1.22+Vector((side*.682*sin(a),1.336,-side*.682*cos(a))),.064,silver,10)
box((0,3.376,-.07),(2.179,1.617,1.994),silver,.295)
box((0,3.497,.741),(1.973,1.33,.68),white,.27)
box((0,4.14,.033),(2.138,.19,1.882),iron,.28)
box((0,4.31,-.12),(1.673,.251,1.59),white,.27)
for s in [-1,1]:
    box((s*.48,3.631,1.107),(.769,.637,.142),iron,.31)
    box((s*.48,3.648,1.181),(.635,.51,.048),ice,.27)
    tube((s*1.22,3.17,-.21),.297,.297,1.26,white,22)
    beam((s*.352,.38,2.107),(s*.352,2.899,1.16),.046,slate)
for i in range(9):
    t=i/9
    beam((-.35,.403+2.52*t,2.105-.947*t),(.35,.403+2.52*t,2.105-.947*t),.037,silver)
beam((-.444,4.2,0),(-.444,4.997,0),.044,iron)
tube((-.444,5.04,0),.128,.616,.294,white,32,(.6,0,0))
beam((.688,4.311,0),(.688,5.58,0),.033,silver)
ball((.688,5.58,0),(.107,.107,.107),red,18)
finish('moon_prop')

