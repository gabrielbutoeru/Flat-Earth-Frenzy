"""Additional temple kit in the studio Blender scene. Front faces positive Z."""
# Fan palms with overlapping leaflets and a jointed, curving trunk
def frond(p,a,reach,apex,drop,tint):
    x,y,z=p
    def rib(t):
        return Vector((x+reach*t*cos(a),y+apex*sin(t*pi*.83)-drop*t*t,z+reach*t*sin(a)))
    cross=Vector((-sin(a),0,cos(a)))
    for k in range(13):
        t=k/13
        start=rib(t)
        end=rib(t+1/13)
        beam(start,end,.034*(1-.79*t),'65b94c',5)
        for side in (-1,1):
            width=.747*(sin(pi*(t+.044))**.61)
            bend=side*cross*width
            outer=rib(t+.173)+bend+Vector((0,-.372*width,0))
            vertices=[start,end,outer,outer-.121*Vector((cos(a),0,sin(a))),start.lerp(outer,.5)+Vector((0,.109,0))]
            idx=[add(v) for v in vertices]
            for j,uv in zip(idx,[(.5,t),(.5,min(t+.077,1)),(.5+side*.49,min(1,t+.14)),(.5+side*.49,min(1,t+.1)),(.5+side*.29,t+.054)]):leaf_uv[j]=uv
            for tri in [(0,1,4),(1,2,4),(2,3,4),(3,0,4)]:
                q=tuple(idx[i] for i in tri)
                face(q,tint);face(q[::-1],tint)
def trunk(t):return Vector((.676*sin(pi*t*.763),t*6.2,.356*t*t))
for j in range(19):
    t=j/19
    r=.471-.27*t
    p=trunk(t);q=trunk(t+1/19);v=q-p
    tube((p+q)*.5,r,r+.046,v.length+.065,'8e573b',16,v.to_track_quat('Y','Z').to_euler())
    tube(p,r+.065,r+.026,.091,'644230',16)
for k in range(13):
    frond(trunk(1),k*2.39,3.8-.122*k,.97+.091*k,2.13-.142*k,
          ['38b167','13785c','62b34b','289a4e','189178'][k%5])
for k in range(6):
    p=trunk(1)+Vector((.41*cos(k*pi/3),-.33+.18*sin(5*k),.41*sin(k*pi/3)))
    ball(p,(.282,.366,.284),'ab7348',14)
finish('palm')
# Carved gold hero figurine and its plinth
for y,r,h,c in [(.081,.93,.162,terra),(.213,.89,.108,brass),(.336,.762,.159,jade),(.482,.731,.157,'bc854c'),(.608,.827,.114,brass)]:
    tube((0,y,0),r,r,h,c,32)
for k in range(16):
    a=k*pi/8
    box((.769*cos(a),.348,.769*sin(a)),(.09,.154,.154),brass2,.09,(pi/4,-a,0))
ball((0,1.255,0),(.552,.751,.432),gold,32)
for s in [-1,1]:
    ball((s*.44,1,.021),(.272,.35,.32),brass,24)
    ball((s*.354,.811,.372),(.267,.139,.264),gold,24)
    for k in [-1,0,1]:ball((s*.354+k*.122,.794,.571),(.069,.083,.086),brass2,14)
    ball((s*.418,1.165,.282),(.164,.46,.199),gold,26,(.16,0,s*.113))
    ball((s*.462,2.35,.025),(.237,.261,.181),gold,28)
    ball((s*.462,2.35,.118),(.174,.169,.124),terra,20)
tube((0,1.544,0),.645,.545,.206,jade,48)
tube((0,1.466,0),.652,.636,.066,brass2,48)
box((0,1.456,.58),(.237,.237,.129),gold,.09,(0,0,.785))
box((0,1.456,.659),(.146,.146,.069),mint,.09,(0,0,.785))
ball((0,2.018,0),(.736,.61,.618),gold,44)
for s in [-1,1]:
    ball((s*.286,2.088,.528),(.222,.189,.118),terra,26)
    ball((s*.286,2.089,.585),(.165,.15,.117),jade,24)
    ball((s*.276,2.084,.646),(.121,.122,.084),mint,24)
    ball((s*.283,2.079,.717),(.031,.084,.022),ink,16)
    ball((s*.221,2.144,.721),(.031,.031,.023),white,12)
    ball((s*.162,1.852,.554),(.224,.16,.152),brass2,30)
    tube((s*.23,1.692,.626),.01,.058,.18,bone,20)
    for k in range(3):ball((s*(.468+k*.059),1.927,.458-k*.077),(.049,.041,.045),terra,14)
ball((0,1.935,.689),(.148,.089,.092),terra,20)
for k in range(-4,5):
    a=k*.34
    box((1.01*sin(a),2.039+cos(a),-.104),(.316,.778,.21),brass,.23,(0,0,-a))
    box((1.01*sin(a),2.039+cos(a),.003),(.19,.62,.074),jade if k%2 else teal,.22,(0,0,-a))
    lens(1.179*sin(a),2.039+1.179*cos(a),.058,.061,.036,brass2)
tube((0,2.41,0),.619,.659,.14,brass,40)
box((0,2.437,.634),(.269,.269,.074),gold,.145,(0,0,.785))
box((0,2.437,.688),(.162,.162,.065),jade,.145,(0,0,.785))
finish('guardian')
# Bronze oil bowls match the original flame animation's origin at 2.35 m.
loft((0,0,0),circle(20),[(0,.424,.424,terra),(.158,.434,.434,brass),(.29,.326,.326,jade),(.395,.251,.251,brass),(1.6,.178,.178,'8e573b'),(1.72,.258,.258,brass),(1.906,.483,.483,terra),(2.09,.523,.523,gold),(2.13,.53,.53,brass2),(2.136,.418,.418,ink)],smooth=True)
for k in range(8):
    a=k*pi/4
    box((.445*cos(a),1.955,.445*sin(a)),(.166,.152,.142),jade,.15,(pi/4,-a,0))
for i in [-1,0,1]:
    x=.178*i
    loft((x,2.08,0),circle(14),[(0,.138,.139,orange),(.251,.157,.157,lit),(.469,.103,.124,lit),(.858-.282*abs(i),.004,.003,gold)],(0,0,-i*.243),smooth=True)
finish('torch_bowl')
# A standalone ornate facade for the covered corridors and high speed cart section
box((0,2.82,0),(4.59,5.64,1.03),'96624a',.087)
for k in range(5):
    for j in [-1,0,1]:
        box((1.462*j,.589+k*1.092,.491),(1.423,1.035,.312),['d39c71','96624a','b97645'][(k+j)%3],.125)
for x in [-2.145,2.145]:
    box((x,2.794,.816),(.513,5.443,.621),'6c453c')
    box((x,2.794,1.147),(.217,5.327,.132),brass)
for y in [.417,5.19]:
    box((0,y,.76),(4.86,.576,.711),jade)
    for x in range(-3,4):
        box((x*.594,y,1.145),(.314,.314,.117),brass,.1,(0,0,.785))
for j in range(3):
    box((0,2.803,1.1+j*.116),(2.934-j*.598,2.934-j*.598,.23),[terra,'bc854c',jade][j],.1,(0,0,.785))
for k in range(12):
    a=k*pi/6
    lens(.863*cos(a),2.803+.863*sin(a),1.477,.098,.184,gold)
lens(0,2.803,1.44,.652,.21,brass)
lens(0,2.803,1.562,.49,.11,ink)
box((0,2.803,1.659),(.532,.532,.177),mint,.142,(0,0,.785))
finish('relic_wall')

