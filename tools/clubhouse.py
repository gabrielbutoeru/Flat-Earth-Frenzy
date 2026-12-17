"""Blender companion to atelier.py. Working in metres, +Y up, +Z toward viewer."""
from math import tau,pi,cos,sin
def build(lib):
    globals().update({k:lib[k] for k in ('box','panel','case','cyl','lathe','orb','link','disc','vertex','face','finish')})
    billiards()
    billiards(False)
    keepsakes()
    carpet()
    disguise()
    exits()
    highway()
    crossover()

def billiards(racked=True):
    for k in [-1,1]:
        for j in [-1,1]:
            lathe((k*1.74,0,j*.776),[(0,.24,.24),(.109,.251,.251),(.18,.167,.167),(.65,.216,.216),(.95,.29,.29)],'cocoa',12)
            cyl((k*1.74,.166,j*.776),.192,.191,.057,'brass',14)
    case(0,1.21,0,4.52,.41,2.38,.21,'cocoa',.065)
    case(0,.886,0,4.49,.062,2.36,.18,'brass')
    case(0,1.263,0,4.31,.062,2.18,.19,'aqua')
    for j in [-1,1]:
        case(2.16*j,1.365,0,.235,.176,2.22,.086,'cocoa')
        case(0,1.37,j*1.112,4.36,.18,.208,.081,'cocoa')
        for k in [-1,0,1]:
            cyl((k*2.013,1.348,j*1.016),.171,.166,.061,'brass',18)
            cyl((k*2.013,1.384,j*1.016),.138,.148,.019,'ink',18)
        for k in range(-3,4):
            if k:cyl((.528*k,1.377,1.131*j),.028,.028,.018,'cream',8)
    for i,(x,z) in enumerate([(-1.09,.24),(.39,0),(.576,.12),(.576,-.12),(.78,-.235),(.78,0),(.78,.235),(1.54,.414),(-.19,-.602)]):
        if not racked:break
        orb((x,1.361,z),(.101,)*3,['cream','gold','rose','sky','mint','ink','coral','cream','butter'][i],14,m=8)
        if i:disc(x,1.373,z+.096,.038,.011,'cream')
    link((-1.71,1.413,.918),(1.52,1.412,.722),.044,'birch',.023)
    link((-1.96,1.413,.933),(-1.07,1.413,.879),.052,'coral')
    finish('billiard' if racked else 'pool')

def keepsakes():
    for x,z,h in [(-.61,-.18,.85),(.66,.035,.68)]:
        for i in [-1,1]:
            panel(x+.59*i,h*.5,z,.049,h,1.08,'birch',.009)
            panel(x,h*.5,z+.521*i,1.15,h,.048,'birch',.011)
            box((x+.73*i,h-.046,z),(.312,.044,1.026),'birch',(0,0,-.45*i),.01)
        panel(x,h*.55,z+.551,.58,.272,.021,'wool')
        for i in range(6):panel(x-.155+.059*i,h*.55,z+.569,.019 if i%2 else .036,.15,.014,'navy')
    for j,c in enumerate(['sky','coral','aqua','cocoa','gold']):
        x=-1.047+.201*j
        panel(x,.83,-.4,.175,.857+.14*sin(j),.484,c)
        panel(x,.966,-.15,.137,.03,.021,'butter')
    # An obsolete radio and a pair of LPs.
    case(-.6,1.068,.077,1.04,.475,.363,.11,'navy')
    for x in [-.91,-.29]:
        disc(x,.909,.263,.126,.05,'silver')
        disc(x,.909,.298,.087,.033,'ink')
    for j in range(2):
        disc(.502+.235*j,.724,-.128+j*.119,.364,.058,'ink')
        disc(.502+.235*j,.724,-.08+j*.119,.121,.04,['gold','coral'][j])
    for j in range(3):case(.628,.56+j*.117,.33,.911,.108,.381,.036,['aqua','cream','rose'][j])
    finish('keepsakes')

def carpet():
    case(0,.032,0,5.67,.032,3.54,.061,'coral',.009)
    for i in [-1,1]:
        for j in range(21):panel(i*2.888,.014,(j-10)*.161,.152,.022,.092,'wool',.005)
        for pad,w in [(.127,.081),(.362,.032)]:
            panel(i*(2.83-pad),.037,0,w,.009,3.54-2*pad,'butter',0)
            panel(0,.039,i*(1.765-pad),5.66-2*pad+w,.009,w,'butter',0)
    for i in [-1,0,1]:
        for n,(w,c) in enumerate([(1.04,'wool'),(.907,'aqua'),(.54,'butter'),(.31,'coral')]):
            box((1.473*i,.044+.005*n,0),(w,.004,w),c,(0,.7854,0))
        for j in [-1,1]:
            box((1.473*i,.045,1.03*j),(.28,.008,.28),'butter',(0,.7854,0))
    finish('kilim')

def disguise():
    # Cloche with a ribbon, ribbon flower and rolled brim, at head attachment.
    lathe((0,0,0),[(-.052,.424,.419),(-.032,.46,.437),(.006,.463,.441),(.042,.349,.343),(.175,.312,.301),(.237,.24,.218),(.249,.126,.127)],'coral',24)
    cyl((0,.082,0),.35,.336,.084,'wool',24)
    for j in range(6):
        a=j*pi/3
        orb((.254+.074*cos(a),.101+.071*sin(a),-.255),(.051,.05,.043),'butter',8)
    orb((.254,.101,-.29),(.046,)*3,'brass')
    finish('cloche')
    for j in [-1,1]:panel(0,0,.052*j,.34,.442,.022,'aqua',.009)
    panel(0,0,0,.324,.426,.091,'wool',.009)
    panel(-.165,0,0,.047,.444,.133,'aqua')
    box((0,.05,.07),(.126,.126,.012),'butter',(0,0,.7854))
    panel(0,-.102,.07,.224,.017,.012,'butter')
    finish('novel')

def exits():
    # A painted timber door at home and a steel roller door at the storage unit.
    for industrial in [False,True]:
        panel(0,2.045,0,3.407,4.09,.384,'navy',.082)
        for k in [-1,1]:
            panel(1.537*k,2.037,.22,.257,4.074,.211,'foil' if industrial else 'wool',.05)
            panel(k*1.537,.174,.275,.293,.348,.236,'navy' if industrial else 'birch')
        panel(0,4.026,.256,3.586,.31,.334,'silver' if industrial else 'birch',.062)
        panel(0,.044,.363,3.506,.086,.694,'navy',.03)
        if industrial:
            for j in range(13):
                panel(0,.228+.288*j,.235,2.791,.279,.147,'aqua',.037)
                panel(0,.32+.288*j,.311,2.732,.041,.018,'mint',.008)
            panel(0,3.923,.491,3.27,.39,.456,'ink',.07)
            for i in range(-4,5):box((i*.34,3.92,.723),(.164,.333,.032),'butter',(0,0,-.418),.009)
            panel(0,.942,.365,.716,.3,.117,'ink',.021)
            panel(0,1.008,.446,.423,.05,.083,'foil')
        else:
            panel(0,1.956,.229,2.815,3.88,.164,'aqua',.05)
            for sign in [-1,1]:
                for j in [0,1]:
                    panel(sign*.62,.699+j*1.041,.318,1.109,.933,.147,'navy',.064)
                    panel(sign*.62,.699+j*1.041,.397,.949,.792,.084,'aqua',.038)
                for j in [-1,1]:
                    panel(.612*sign,3.01+.331*j,.334,1.127,.598,.075,'butter',.017)
                    box((.612*sign,3.01+.331*j,.38),(.093,.574,.013),'cream',(0,0,-.357))
            panel(1.137,1.781,.469,.246,.454,.102,'brass')
            orb((1.137,1.809,.593),(.131,)*3,'butter',14,m=8)
        finish('shutter' if industrial else 'porch')
    # Three vented lockers, each with a recessed latch and contrasting nameplate.
    for i,c in enumerate(['aqua','navy','aqua']):
        x=(i-1)*1.043
        case(x,3.116,0,1.029,3.114,.913,.081,'navy')
        panel(x,1.554,.467,.952,2.951,.096,c,.039)
        for j in range(4):
            for y in [.254,2.62]:panel(x,y+j*.084,.525,.591,.045,.037,'ink',.012)
        panel(x,2.298,.528,.454,.192,.041,'brass')
        panel(x,2.298,.561,.366,.119,.028,'cream')
        panel(x-.311,1.442,.548,.123,.418,.066,'ink')
        panel(x-.309,1.453,.602,.062,.27,.078,'silver')
    finish('lockers')

def highway():
    for junction in [False,True]:
        panel(0,-.112,0,56 if junction else 11.6,.224,16,'navy',0)
        for k in [-1,1]:
            if junction:
                for i in range(-5,6):
                    panel(i*.883,.015,6.51*k,.49,.026,1.38,'wool',0)
                    panel(k*6.67,.016,i*.817,1.21,.025,.448,'cream',0)
                for i in range(5):panel(k*(9+i*4),.011,0,2.5,.018,.137,'butter',0)
            else:
                panel(k*5.25,.013,0,.139,.022,16,'wool',0)
                for j in range(8):
                    panel(k*7.26,.027,j*2-7,3.13,.263,1.994,'wool',.023)
                    panel(k*5.836,.103,j*2-7,.306,.176,1.992,'birch',.018)
                for j in [-1,1]:panel(k*5.54,.018,j*4,.224,.028,1.24,'ink',0)
        if not junction:
            for j in range(4):panel(0,.016,j*4-6,.155,.026,2.312,'butter',0)
        finish('crossroads' if junction else 'avenue')

def shell(rows,c):
    last=None
    for y,w,a,b,r in rows:
        ring=[vertex((x,y,z)) for x,z in [(w-r,b),(w,b-r),(w,a+r),(w-r,a),(-w+r,a),(-w,a+r),(-w,b-r),(-w+r,b)]]
        if last:
            for i in range(8):face((last[i-1],last[i],ring[i],ring[i-1]),c)
        else:face(ring[::-1],c)
        last=ring
    face(last,c)

def crossover():
    # Steep windscreen, short hood, rising glass line, double rear window.
    shell([(.248,.93,-2.16,2.15,.202),(.41,1.088,-2.362,2.311,.178),(.68,1.097,-2.338,2.295,.171),(.812,1.07,-2.278,2.268,.176)],'navy')
    shell([(.785,1.069,-2.29,2.269,.176),(1.054,1.086,-2.264,2.227,.142),(1.274,1.046,-1.303,2.185,.147)],'gold')
    shell([(1.266,1.02,-1.329,2.142,.129),(1.514,.983,-1.05,2.028,.138),(2.076,.838,-.41,1.069,.136)],'ink')
    shell([(2.038,.851,-.439,1.143,.118),(2.115,.858,-.376,1.104,.118),(2.161,.756,-.295,1.006,.095)],'gold')
    for k in [-1,1]:
        for z in [-1.469,1.479]:
            for x,r,d,c in [(1.018,.437,.273,'ink'),(1.164,.303,.038,'foil'),(1.19,.259,.023,'navy'),(1.213,.093,.041,'silver')]:
                cyl((k*x,.44,z),r,r,d,c,28,(0,0,pi/2))
            for j in range(5):
                a=tau*j/5
                box((k*1.214,.44+.169*cos(a),z+.169*sin(a)),(.032,.216,.079),'foil',(a,0,0),.019)
            for j in range(11):
                a=(j-5)*.298
                box((k*1.107,.44+.519*cos(a),z+.519*sin(a)),(.116,.109,.166),'navy',(a,0,0),.021)
        for y in [.514,.645,.787]:panel(k*1.104,y,0,.052,.04,1.912,'ink',.016)
        panel(k*1.083,1.025,.023,.032,.064,1.87,'butter')
        for z in [-.89,.11,.986]:link((k*1.007,1.288,z),(k*.834,2.062,z*.74+.127),.059,'navy',n=8)
        for z in [-.19,.76]:panel(k*1.071,1.176,z,.076,.057,.245,'silver')
        for p,q in [((-1.32,1.246),(-.404,2.062)),((2.112,1.384),(1.012,2.063))]:
            link((k*.961,p[1],p[0]),(k*.794,q[1],q[0]),.084,'gold')
        case(k*1.115,1.439,-.899,.31,.173,.244,.079,'gold')
        # High stacked corner lights and the dark lower bumper.
        box((k*.893,1.208,2.193),(.215,.566,.106),'coral',(-.216,0,0),.046)
        panel(k*.89,1.084,2.279,.152,.08,.04,'cream')
        panel(k*.828,.516,2.313,.323,.082,.048,'coral')
        panel(k*.8,1.033,-2.236,.377,.111,.111,'butter')
        panel(k*.789,.707,-2.35,.339,.146,.094,'silver')
        panel(k*.333,.904,-2.292,.513,.169,.058,'ink')
        panel(k*.321,.577,-2.349,.522,.194,.058,'ink')
        panel(k*.656,2.211,.368,.073,.098,1.411,'navy')
    for z in [-.082,.882]:panel(0,2.264,z,1.453,.054,.096,'foil')
    # Folded camping mat strapped to the roof.
    cyl((.351,2.424,.347),.139,.139,1.235,'aqua',20,(pi/2,0,0))
    for z in [-.047,.768]:cyl((.351,2.424,z),.154,.154,.064,'butter',16,(pi/2,0,0))
    panel(0,1.486,2.093,1.96,.102,.352,'navy')
    panel(0,1.549,2.112,1.985,.049,.364,'gold')
    panel(0,1.501,2.275,.813,.037,.021,'coral')
    panel(0,1.199,2.219,1.526,.248,.082,'ink')
    panel(0,.927,2.266,.573,.181,.052,'cream')
    panel(0,.626,2.336,1.41,.148,.104,'foil')
    for i in range(5):
        box((0,1.61+i*.078,1.882-i*.132),(1.349,.012,.014),'navy')
    link((.584,1.598,1.914),(-.188,1.734,1.692),.028,'ink')
    # A scuffed travel case on the rack, buckles and inset tail lamps.
    case(-.285,2.553,.395,.678,.27,1.084,.089,'coral',.061)
    case(-.285,2.445,.395,.694,.041,1.101,.092,'butter',.012)
    for k in (-1,1):
        case(-.285,2.57,.395+k*.34,.71,.294,.057,.024,'cocoa')
        panel(-.642,2.434,.395+k*.34,.024,.085,.081,'brass')
        panel(.34*k,.619,2.397,.084,.085,.033,'navy')
        for n in range(3):panel(.892*k,1.157+n*.089,2.284-n*.019,.144,.043,.039,'rose')
        panel(.717*k,.947,2.234,.163,.061,.041,'brass')
        cyl((.669*k,.327,2.281),.081,.081,.29,'silver',16,(pi/2,0,0))
        cyl((.669*k,.327,2.431),.061,.061,.012,'ink',16,(pi/2,0,0))
    panel(0,.936,2.304,.47,.108,.023,'sky')
    panel(0,1.237,2.294,.346,.054,.039,'silver')
    finish('summit')
