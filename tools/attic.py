"""Attic collection. +Y up, +Z front, measurements in metres."""
from math import pi,cos,sin

def build(lib):
    globals().update({k:lib[k] for k in ('box','panel','case','cyl','lathe','orb','link','disc','vertex','face','finish')})
    for i in range(10):
        rug(i)
        carton(i)
    for i in [0,1]:
        guitar(i)
        finish(['folk','bass'][i])
    drums()
    keys()
    bird()
    camera()

def rug(i):
    # Single woven face per stitch. Adjacent stitches share edges, no stacked decals.
    palette=['aqua coral butter','wool coral gold','coral butter cocoa','cream aqua coral',
             'coral butter wool','cocoa coral wool','coral gold cream','coral butter cocoa',
             'navy rose butter','butter aqua coral'][i].split()
    case(0,.034,0,5.6,.034,3.36,.043,palette[0],.007)
    for side in (-1,1):
        for j in range(19):
            panel(side*2.866,.018,(j-9)*.17,.155,.019,.101,palette[2],0)
    grid=[[vertex(((u-17.5)*.156,.035,(v-10.5)*.156)) for v in range(22)] for u in range(36)]
    for a in range(35):
        for b in range(21):
            x,y=abs(a-17),abs(b-10)
            r=abs((x+5)%10-5)+y
            n=min(17-x,10-y)
            k=[r//2%3,(y+abs(x%8-4))//2%3,(x//3+y//3)%3,
               int((x+2*y)/4)%3,(x//2%2+y//2%2),int((x*x+4*y*y)**.5/2)%3,
               (2 if r<3 else 1 if r in (4,5) else 0),int(abs(y-4)*.5+x//6)%3,
               min(x%6,y%6)%3, (max(x//2,y)//2)%3][i]
            if n<=2:k=[1,2 if (a+b+i)%3 else 0,1][n]
            elif i in (0,3,9):
                ring=x+y
                k=1 if ring==9 or ring==10 else 2 if ring>=8 else 1 if ring>=6 else 2 if ring>=4 else 0
                if x>10 and y<5:k=2 if x-y>10 else 0
                if i==9:k=(k+1)%3
            face([grid[a][b],grid[a][b+1],grid[a+1][b+1],grid[a+1][b]],palette[k])
    finish('rug'+str(i))

def carton(i):
    h=.65+.065*(i%4)
    t='birch'
    accent=['coral','sky','gold','aqua','rose'][i%5]
    case(0,h-.19,0,1.07,h-.22,.84,.025,'cocoa')
    for s in (-1,1):
        panel(0,h*.5,.442*s,1.15,h,.045,t,.01)
        panel(.553*s,h*.5,0,.048,h,.848,t,.01)
        a=.33+i*.042
        box((.553*s+.179*s*cos(a),h+.179*sin(a),0),(.369,.035,.843),t,(0,0,s*a),.011)
        box((0,h+.053,.517*s),(1.128,.036,.212),t,(s*-.54,0,0),.009)
        panel(-.232,h*.142,.471*s,.137,.24,.013,'wool',.005)
        panel(.178,h-.065,.472*s,.158,.171,.014,'wool',.005)
        panel(.432*s,h*.51,.47,.032,h,.012,'cocoa',0)
    panel(-.094,h*.47,.478,.48,.221,.016,'wool',.007)
    panel(-.218,h*.47,.489,.137,.146,.012,accent,.004)
    for j in range(2):panel(.002,h*.42+.073*j,.49,.195,.025,.013,'ink',0)
    y=h+.098
    if i==0: # 35mm camera
        case(0,y+.23,0,.85,.51,.5,.08,'ink')
        case(0,y+.26,0,.855,.095,.508,.09,'silver')
        for z,r,c in [(.29,.217,'silver'),(.34,.181,'navy'),(.389,.122,'sky')]:disc(0,y,z,r,.07,c)
        panel(-.21,y+.316,0,.24,.086,.2,'coral')
    if i==1: # teddy
        orb((0,y,0),(.38,.47,.32),'brass',14)
        for s in (-1,1):
            orb((s*.286,y+.32,0),(.148,)*3,'brass')
            orb((s*.288,y+.32,.1),(.083,)*3,'rose')
            orb((s*.135,y+.123,.29),(.046,)*3,'ink')
        orb((0,y-.025,.297),(.183,.128,.09),'butter')
        orb((0,y+.034,.377),(.072,.048,.03),'cocoa')
    if i==2: # neglected vinyl
        for j in range(3):
            x,z=(j-1)*.178,(j-1)*.201
            disc(x,y-.05,z,.363,.067,'ink')
            disc(x,y-.05,z+.036,.145,.024,['sky','mint','gold'][j])
        panel(-.15,y-.02,.34,.69,.32,.073,'aqua')
    if i==3: # hardbacks
        for j,c in enumerate(['gold','aqua','rose','navy','sky']):
            x=-.412+j*.205
            top=y+.258+.103*sin(j*4)
            case(x,top,0,.193,.564,.639,.037,c)
            panel(x,top-.116,.32,.177,.043,.018,'butter')
    if i==4: # toy locomotive
        case(0,y,0,.938,.13,.494,.04,'coral')
        panel(-.25,y+.21,0,.35,.47,.422,'aqua')
        panel(-.25,y+.48,0,.45,.08,.56,'gold')
        link((-.112,y+.162,0),(.407,y+.162,0),.166,'navy',n=12)
        cyl((.283,y+.369,0),.072,.125,.211,'ink')
        for j in [-1,0,1]:disc(j*.318,y,.275,.135,.086,'gold')
    if i==5: # old portable radio
        case(0,y+.286,0,.947,.52,.45,.081,'coral')
        for x in (-.232,.232):
            disc(x,y,.23,.186,.035,'silver')
            disc(x,y,.263,.147,.037,'navy')
        link((-.368,y+.26,0),(-.116,y+.746,0),.014,'silver')
        panel(.185,y+.311,0,.308,.085,.136,'butter')
    if i==6: # basketball
        orb((0,y,0),(.414,)*3,'coral',18,m=12)
        for a in [0,pi/2]:
            cyl((0,y,0),.419,.419,.03,'cocoa',24,(0,0,a))
    if i==7: # desk lamp
        link((0,y-.18,0),(-.221,y+.532,0),.036,'brass')
        link((-.221,y+.532,0),(.174,y+.661,0),.037,'brass')
        cyl((.198,y+.542,0),.284,.093,.259,'aqua',18)
        orb((.198,y+.406,0),(.107,)*3,'butter')
    if i==8: # game console
        for j in range(2):
            case(0,y+.17*j,0,.945,.172,.602,.072,['navy','cream'][j])
        panel(0,y+.18,0,.766,.046,.183,'ink')
        panel(.125,y+.29,0,.455,.284,.094,'sky')
        panel(.125,y+.33,.049,.336,.128,.015,'gold')
        disc(-.327,y+.076,.306,.054,.03,'rose')
    if i==9: # two painted maracas
        for s in [-1,1]:
            link((.09*s,y-.181,0),(.289*s,y+.34,0),.055,'birch')
            orb((.282*s,y+.335,0),(.198,.271,.198),'aqua' if s==1 else 'rose',14)
            cyl((.282*s,y+.334,0),.202,.202,.064,'butter',16)
    finish('carton'+str(i))

def guitar(electric):
    col='coral' if electric else 'brass'
    for z,c in [(-.017,'cocoa'),(.045,'butter'),(.068,col)]:
        for y,r in [(.48,.466),(1.04,.343)]:
            orb((0,y,z),(r,.419 if y>1 else .489,.119),c,20,m=12)
    panel(0,1.829,.14,.164,1.78,.094,'cocoa')
    panel(0,2.785,.14,.221,.39,.118,col)
    if not electric:
        disc(0,.898,.185,.163,.024,'butter')
        disc(0,.898,.199,.139,.022,'ink')
    else:
        for y in (.673,.868):panel(0,y,.19,.272,.099,.056,'cream')
        for y in (.433,.575):disc(.249,y,.18,.049,.045,'silver')
    panel(0,.45,.192,.415,.088,.054,'navy')
    for j in range(11):panel(0,1.21+j*.116,.192,.163,.013,.012,'brass',0)
    for j in [-1,1]:
        for k in range(3):link((j*.099,2.679+k*.105,.139),(j*.156,2.679+k*.105,.139),.027,'silver')
    for j in range(4):link(((j-1.5)*.036,.45,.228),((j-1.5)*.036,2.645,.21),.006,'wool',n=4)
    for s in (-1,1):link((0,.477,-.183),(.359*s,.042,.062),.042,'ink')
    link((0,.468,-.173),(0,.035,-.515),.048,'ink')

def drums():
    for r,z,c in [(.655,0,'rose'),(.675,.302,'brass'),(.607,.331,'wool'),(.203,.364,'navy')]:
        disc(0,.676,z,r,.616 if not z else .056,c)
    for s in (-1,1):
        x=s*.86
        link((x,.028,0),(x,1.92,0),.034,'silver')
        cyl((x,1.958,0),.463,.086,.093,'brass',20)
        for h,c in [(1.034,'coral'),(1.217,'silver'),(.857,'silver')]:
            cyl((s*.66,h,.101),.316,.316,.044 if c=='silver' else .349,c,16)
    finish('drums')

def keys():
    for s in [-1,1]:
        link((s*.72,.033,0),(-s*.716,1.22,0),.046,'ink')
    case(0,1.34,0,2.17,.21,.804,.081,'navy')
    for i in range(17):
        x=(i-8)*.119
        panel(x,1.38,.118,.115,.095,.565,'wool',.008)
        if i%7 not in [2,6] and i<16:panel(x+.058,1.465,.018,.062,.083,.32,'ink',.008)
    for i in range(4):panel(-.88+.113*i,1.362,-.289,.084,.048,.102,'rose')
    finish('keys')

def bird():
    orb((0,0,0),(.179,.154,.147),'gold',14,m=9)
    orb((.119,.09,0),(.139,)*3,'butter',14,m=8)
    link((.219,.069,0),(.36,.047,0),.074,'coral',.008)
    for s in (-1,1):
        orb((.173,.126,s*.115),(.032,)*3,'ink')
        orb((-.071,.052,s*.137),(.084,.137,.049),'cream',10,(0,0,.62))
    link((-.099,0,0),(-.28,.143,0),.074,'gold',.011)
    finish('dizzy')

def camera():
    panel(0,0,0,1.05,.627,.496,'navy',.07)
    panel(0,.229,0,1.056,.169,.518,'silver')
    panel(.227,.41,0,.416,.228,.269,'ink')
    panel(.227,.41,.145,.336,.154,.044,'butter')
    for z,r,c in [(.261,.277,'ink'),(.34,.233,'brass'),(.391,.186,'aqua'),(.43,.105,'sky')]:
        disc(0,-.035,z,r,.078,c)
    finish('flashcam')
