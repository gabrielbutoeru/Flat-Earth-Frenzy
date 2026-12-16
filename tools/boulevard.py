"""Blender geometry for Roundsville. +Y up, vehicles face -Z."""
from math import sin,cos,pi,tau
def build(g):
    globals().update({k:g[k] for k in ('box','panel','orb','link','cyl','lathe','finish','vertex','face','frame','planter','door','zero')})
    for i,paint in enumerate(('amber','teal','poppy','lupin','cream','ink')):
        auto(i,paint)
    city()
    residents()
    details()

def hull(rows,paint):
    # Horizontal octagons follow the hood and the raked tailgate.
    rings=[]
    for y,w,a,b,r in rows:
        ring=[vertex((x,y,z)) for x,z in [(w-r,b),(w,b-r),(w,a+r),(w-r,a),(-w+r,a),(-w,a+r),(-w,b-r),(-w+r,b)]]
        if rings:
            prev=rings[-1]
            for j in range(8):face((prev[j-1],prev[j],ring[j],ring[j-1]),paint,[(0,0),(1,0),(1,1),(0,1)])
        rings.append(ring)
    face(rings[0][::-1],paint)
    face(rings[-1],paint)

def auto(i,c):
    mom=i==0
    van=i==5
    names=['wagon','mint','coupe','violet','taxi','pursuit']
    high=mom or van
    front=-2.24 if high else -1.98
    end=2.21 if high else 1.94
    w=1.054 if high else .93
    roof=[2.09,1.66,1.43,1.61,1.55,2.34][i]
    sill=1.22 if high else 1.01
    hood=[-1.6,-1.34,-1.06,-1.33,-1.26,-1.86][i]
    back=[1.36,1.18,.82,1.52,1,1.98][i]
    hull([(.27,w-.107,front+.16,end-.23,.22),(.44,w+.024,front-.04,end,.19),(.783,w+.024,front-.04,end,.19),(.83,w,front,end,.17)],'lead' if mom else 'dark')
    hull([(.76,w,front,end,.18),(sill-.23,w,front,end,.18),(sill,w-.018,hood,end-.06,.127)],c)
    hull([(sill-.036,w-.035,hood,end-.08,.127),(roof-.076,w-.213,-.62,back,.14)],'glass' if not van else 'tar')
    hull([(roof-.094,w-.19,-.66,back+.08,.142),(roof,w-.207,-.66,back+.08,.105),(roof+.046,w-.26,-.51,back,.14)],c)
    for k in [-1,1]:
        for z in [front+.717,end-.697]:
            x=w*k
            r=.41 if high else .354
            for j in range(8):
                a=j*pi/8
                b=a+pi/8
                link((x,r+(r+.07)*sin(a),z+(r+.07)*cos(a)),(x,r+(r+.07)*sin(b),z+(r+.07)*cos(b)),.086,'lead' if mom else c,n=6)
            for u,rad,depth,col in [(0,r,.273,'ink'),(.146,r*.69,.046,'steel'),(.18,r*.55,.034,'chrome'),(.21,r*.257,.04,'blue')]:
                cyl((x+k*u,r,z),rad,rad,depth,col,16,(0,0,pi/2))
            if mom:
                for j in range(5):
                    a=tau*j/5
                    cyl((x+k*.216,r+.167*sin(a),z+.167*cos(a)),.044,.044,.018,'dark',7,(0,0,pi/2))
        for a,b,col,rad in [(hood,-.608,c,.061),(.04,.04,'dark',.069),(end-.13,back,c,.098)]:
            link((k*(w-.094),sill,a),(k*(w-.254),roof-.05,b),rad,col)
        if mom or van:
            link((k*(w-.04),sill,1.1),(k*(w-.196),roof-.061,.97),.079,'lead')
            link((k*(w-.229),roof+.106,-.48),(k*(w-.229),roof+.106,back-.045),.054,'ink')
        for z in [-.27,.77]:
            panel(k*w,sill-.153,z,.061,.084,.269,'chrome')
        panel(k*(w+.067),sill+.064,hood+.461,.314,.174,.198,'dark',.068)
        panel(k*(w+.041),.589,0,.108,.122,1.74,'steel')
        panel(k*.671,sill-.286,front-.021,.476,.152,.073,'petal',.061)
        panel(k*.751,.501,front-.106,.248,.096,.073,'lamp')
        panel(k*.648,.559,end,.37,.09,.078,'red')
        for j in range(2 if mom else 1):
            panel(k*.689,.918+j*.14,end-.023,.403,.115,.104,'red' if j==0 else 'lamp')
        if mom:
            panel(k*.903,1.1,front+.271,.154,.106,.266,'lamp')
            link((k*.878,1.16,end-.14),(k*.708,1.976,back+.061),.065,'berry')
            panel(k*.768,1.16,end-.051,.232,.124,.116,'poppy')
    panel(0,.71,front-.084,1.009,.231,.076,'ink',.042)
    panel(0,.53,end+.016,1.79,.188,.166,'steel',.063)
    panel(0,.87,end+.027,.643,.228,.056,'cream')
    if mom:
        panel(0,1.421,1.971,1.875,.099,.302,'dark',.033)
        panel(0,1.493,1.96,1.889,.066,.309,'amber')
        panel(0,1.489,2.119,.61,.047,.061,'red')
        link((.51,1.54,1.937),(-.32,1.6,1.888),.022,'ink')
        # Improvised luggage, rolled sleeping bag and a crooked wire aerial.
        for z in [-.316,1.08]:panel(0,2.24,z,1.69,.097,.113,'steel')
        panel(.237,2.438,.38,.916,.39,1.649,'teal',.126)
        panel(.237,2.51,.38,.962,.055,1.689,'petal')
        cyl((-.49,2.446,.38),.227,.227,1.55,'berry',16,(pi/2,0,0))
        for z in [-.14,.962]:
            panel(.233,2.635,z,.85,.042,.084,'ink')
            cyl((-.49,2.446,z),.241,.241,.077,'honey',16,(pi/2,0,0))
        link((.686,2,1.17),(.945,2.95,1.62),.017,'ink')
        orb((.945,2.95,1.62),(.085,.085,.085),'poppy')
        box((-.29,.632,2.346),(.21,.099,.02),'poppy',(0,0,.19))
    if i==4: panel(0,roof+.17,0,.688,.272,.279,'lemon')
    if van:panel(0,roof+.147,0,1.4,.202,.24,'blue')
    finish(names[i])

def city():
    for i,c in enumerate(['lilac','sea','rose','ochre']):
        h=[14,19,10.4,8.6][i]
        panel(0,h*.5,0,10.72,h,9,c,.161)
        for y in [.29,3.98,h-.43,h]:
            panel(0,y,0,11,.277,9.34,'latte' if i%2 else 'blue',.084)
        panel(-1.6,h+.76,-.84,4.2,1.37,3.15,'lead',.15)
        for j in range(int((h-4)/2.69)):
            y=5.61+2.63*j
            for k in range(4):
                x=(k-1.5)*2.46
                panel(x,y,4.535,1.79,1.99,.179,'white',0)
                panel(x,y,4.644,1.583,1.815,.077,'glass' if (j*5+i+k)%4 else 'lamp',0)
                panel(x,y-.84,4.722,2,.157,.327,'cream',0)
                panel(x,y+.389,4.702,1.68,.083,.061,'blue',0)
            for sign in [-1,1]:
                for z in [-2.4,0,2.4]:
                    panel(5.38*sign,y,z,.114,1.84,1.57,'glass',0)
        door(0,0,4.57,'teal')
        for k in [-1,1]:
            frame(3.21*k,1.748,4.47,3.24,2.49)
            planter(3.21*k,.38,4.96,2.88)
        for k in range(15):
            col='white' if k%2 else ['poppy','lemon','teal','berry'][i]
            box(((k-7)*.7,3.48,5.072),(.7,.162,1.415),col,(.377,0,0))
            panel((k-7)*.7,3.041,5.678,.695,.37,.155,col,.047)
        finish('shop'+str(i))
    panel(0,-.106,0,56,.205,16,'asphalt',0)
    for side in [-1,1]:
        for j in range(-5,6):
            panel(j*.986,.018,side*6.4,.57,.031,1.74,'white',0)
            panel(side*8.01,.018,j*.961,1.83,.031,.545,'white',0)
        for j in range(5):
            panel(side*(11+j*3.63),.016,0,2.52,.021,.132,'lemon',0)
    finish('junction')
    # Two-way crossing, longitudinal axis Z. Keep the crosswalk at the center.
    panel(0,-.062,0,8.4,.188,56,'asphalt',0)
    for k in [-1,1]:
        for j in range(28):
            panel(k*4.46,.01,j*2-27,.59,.098,1.981,'paving',0)
        panel(k*3.975,.05,0,.114,.021,56,'white',0)
        for j in range(8):panel(.094*k,.051,k*(3.46+j*3.25),.082,.013,2.04,'lemon',0)
        panel(2*k,.053,2.26*k,3.84,.022,.251,'white',0)
    for j in range(10):panel((j-4.5)*.732,.05,0,.455,.02,3.16,'petal',0)
    finish('zebra')
    cyl((0,2.45,0),.133,.096,4.89,'lead')
    cyl((0,.384,0),.262,.187,.77,'steel')
    panel(0,4.15,0,.98,2.44,.52,'lemon',.117)
    panel(0,4.15,.269,.869,2.32,.16,'ink',.054)
    for j in [-1,0,1]:
        cyl((0,4.15+.709*j,.367),.296,.296,.113,'lead',16,(pi/2,0,0))
        panel(0,4.467+.709*j,.43,.658,.057,.408,'dark')
    finish('signal')
    for col in ['red','fern','lamp']:
        cyl(zero,.265,.265,.127,col,16,(pi/2,0,0))
        finish('bulb_'+col)
    panel(0,.065,0,1.31,.13,1.27,'ink')
    for j in range(5):
        cyl((0,.251+j*.201,0),.498-j*.077,.422-j*.077,.212,'sun' if j%2==0 else 'white',12)
    finish('cone')
    for k in [-1,1]:
        panel(8.86*k,3.46,0,4.54,7,9,'stone')
        for j in range(10):
            panel(7.085*k,.428+j*.862,4.52,1,.71,.18,'sun' if j%2 else 'ink')
    panel(0,8,0,23,2.81,10,'stone')
    panel(0,6.81,5.18,13.42,.34,.63,'lemon')
    for x in [-4,0,4]:panel(x,6.54,4.92,1.28,.157,.58,'lamp')
    finish('underpass')


def residents():
    # Separate local hinges for arms, feet, heads and dog legs.
    for i,shirt in enumerate(['teal','poppy','lupin','lemon']):
        skin=['copper','latte','oak','base'][i]
        hair=['ink','pine','ink','oak'][i]
        lathe((0,0,0),[(.61,.324,.194),(.718,.366,.237),(1.142,.347,.211),(1.27,.254,.181)],shirt,14)
        cyl((0,1.284,0),.124,.126,.159,skin)
        panel(0,.633,0,.599,.215,.346,'blue',.063)
        for y in [1.046,1.139]:panel(0,y,.211,.609,.043,.039,'petal')
        finish('jersey'+str(i))
        orb((0,.24,0),(.386,.413,.363),skin,14,m=8)
        orb((0,.45,-.04),(.407,.28,.37),hair,14)
        for k in [-1,1]:
            orb((k*.357,.226,0),(.078,.106,.066),skin,9)
            orb((k*.132,.26,.337),(.049,.084,.037),'ink',10)
            orb((k*.13-.011,.287,.371),(.017,.022,.009),'petal',6,m=3)
            link((k*.148,.118,.324),(0,.087,.344),.016,'wine')
        orb((0,.185,.366),(.061,.053,.041),'base')
        if i in (0,1):
            cyl((0,.526,0),.419,.361,.178,shirt,14)
            orb((0,.467,.31),(.431,.042,.377),shirt,12)
        else:
            for k in [-1,1]:
                orb((k*.353,.473,-.17),(.211,.236,.214),hair,10)
            orb((-.134,.521,.26),(.294,.14,.123),hair,12,(0,0,.19))
        if i==0:
            for k in [-1,1]:orb((k*.073,.14,.365),(.098,.034,.034),'ink',8,(0,0,k*-.158))
        finish('neighbor'+str(i))
        cyl((0,-.125,0),.103,.139,.31,shirt,10)
        cyl((0,-.374,0),.073,.087,.264,skin)
        orb((0,-.516,0),(.093,.113,.108),skin,9)
        finish('arm'+str(i))
    cyl((0,-.257,0),.112,.137,.546,'blue',10)
    orb((0,-.51,.063),(.144,.102,.218),'petal',10)
    panel(0,-.574,.059,.257,.068,.385,'berry')
    finish('jeans')
    orb((0,.408,0),(.226,.235,.391),'amber',12)
    link((0,.455,-.308),(.067,.706,-.633),.055,'latte',.078)
    orb((0,.607,.334),(.252,.254,.231),'amber',11)
    orb((0,.535,.515),(.182,.133,.178),'petal',9)
    orb((0,.596,.67),(.084,.048,.043),'ink',9)
    cyl((0,.441,.322),.208,.214,.074,'poppy')
    for k in [-1,1]:
        orb((.208*k,.586,.268),(.101,.229,.127),'oak',9,(0,0,.3*k))
        orb((k*.093,.677,.542),(.028,.046,.026),'ink',8)
    finish('beagle')
    cyl((0,-.127,0),.045,.077,.297,'amber')
    orb((0,-.27,.027),(.072,.059,.102),'cream',7,m=4)
    finish('paw')
    orb(zero,(.157,.157,.257),'oak',12,m=8)
    for k in [-1,1]:cyl((0,0,.143*k),.133,.133,.028,'petal',12,(pi/2,0,0))
    for j in range(5):panel(0,.158,j*.035-.07,.092,.012,.014,'white')
    finish('football')

def details():
    for x,y,z,s in [(0,0,0,2.1),(2.7,-.54,-.27,1.57),(-2.51,-.66,0,1.29),(1.2,.65,.26,1.47),(-1.32,-.253,1.48,1.02)]:
        orb((x,y,z),(1.24*s,s*.82,s),'petal',14,ripple=.034,m=8)
    finish('puff')
    for i in range(9):
        x=(i-4)*.45
        s=.25+.21*(.5+.5*cos(i*4.52))
        for j in range(4):
            a=tau*j/4
            orb((x+cos(a)*s*.36,s*.63,sin(a)*s*.57),(.11,s,.09),'light' if i%2 else 'fern',6,(.5*cos(a),0,.38*sin(a)),m=4)
        if i%2:
            for j in range(5):
                a=tau*j/5
                orb((x+.094*cos(a),s*1.35+.091*sin(a),.02),(.087,.072,.054),'plum' if i%3 else 'lemon',7,m=4)
            orb((x,s*1.35,.055),(.062,.064,.043),'cream',7)
    finish('border')
    for j in range(6):
        x=-5+j*2
        panel(x,1.75,0,2,3.54,5,'lilac' if j%2 else 'sky',0)
        panel(x,1.41,2.51,1.76,2.84,.12,'steel',0)
        for k in range(8):panel(x,.26+k*.31,2.59,1.695,.262,.064,'berry' if j%3 else 'sun',0)
        panel(x,1.36,2.65,.257,.154,.095,'chrome')
    panel(0,3.53,0,12.41,.244,5.47,'blue')
    finish('lockups')

