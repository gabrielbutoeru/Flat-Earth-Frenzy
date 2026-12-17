"""Z-7: art department, globe maker's benches and pressure equipment."""
from math import sin,cos,tau,pi

def ring(x,y,z,r,w,col,n=32):
    # Round moulded bezel with a soft front. Profiles use the local XY plane.
    prev=None
    for i in range(n+1):
        a=tau*i/n
        row=[vertex((x+(r+w*cos(b))*cos(a),y+(r+w*cos(b))*sin(a),z+w*sin(b))) for b in [tau*j/8 for j in range(8)]]
        if prev:
            for j in range(8):face((prev[j-1],row[j-1],row[j],prev[j]),col,soft=True)
        prev=row

def handle(x,y,z,w):
    for k in (-1,1):disc(x+k*w*.5,y,z,.048,.124,'brass')
    link((x-w*.5,y,z+.064),(x+w*.5,y,z+.064),.044,'butter',n=9)

def workshop():
    panel(0,4.87,-.37,8,15,.706,'wool')
    panel(0,1.14,.033,8,2.4,.15,'aqua')
    for j in range(-4,4):
        panel(j+.5,1.18,.101,.941,1.877,.086,'navy')
        panel(j+.5,1.18,.154,.858,1.782,.075,'aqua')
    for y,c,h in [(.15,'cocoa',.27),(2.14,'birch',.15),(2.28,'cocoa',.169),(6.47,'cocoa',.27),(7.13,'aqua',.466)]:
        panel(0,y,.155,8,h,.331,c)
    for k in (-1,1):
        panel(k*3.76,3.54,.21,.418,7.17,.42,'cocoa',.068)
        for h in (.56,5.63,6.81):
            panel(k*3.76,h,.235,.469,.262,.44,'brass')
            disc(k*3.76,h,.476,.065,.044,'butter')
    panel(0,4.324,.08,5.943,3.795,.193,'birch',.054)
    panel(0,4.324,.191,5.66,3.53,.129,'cream')
    for j in range(4):
        panel((j-1.5)*1.346,4.334,.27,1.267,3.24,.088,'sky')
    for x in (-1.35,0,1.35):
        panel(x,4.3,.322,.082,3.312,.122,'cream')
    panel(0,4.96,.361,5.65,.115,.141,'cream')
    panel(0,2.46,.289,6.2,.192,.564,'cocoa',.063)
    panel(0,6.092,.35,6.015,.207,.403,'aqua')
    for j in range(7):
        panel(0,5.99-j*.095,.49,5.84,.063,.193,'butter',.017)
    for y,r in [(7.54,.135),(7.93,.208)]:
        link((-4,y,.36),(4,y,.36),r,'brass',n=12)
        for x in (-3,1.5):link((x-.089,y,.36),(x+.089,y,.36),r+.052,'navy',n=12)
    finish('z7_studio')
    # Globe meridian, polar spindle, stepped turned foot.
    lathe((0,0,0),[(0,.92,.92),(.12,1,1),(.2,.938,.938),(.25,.68,.68),(.42,.36,.36),(.67,.218,.218),(.82,.247,.247)],'cocoa',24)
    cyl((0,.395,0),.44,.408,.081,'butter',24)
    ring(0,2.15,0,1.416,.075,'brass',48)
    link((-.55,.75,0),(.55,3.556,0),.092,'butter',n=12)
    for k in (-1,1):
        orb((.55*k,2.15+1.412*k,0),(.136,.136,.136),'gold')
    for j in range(19):
        t=tau*j/19
        disc(1.414*cos(t),2.15+1.414*sin(t),.068,.036,.023,'butter')
    finish('z7_meridian')
    # Cabinetmaker's bench, brass-pull drawers, paint tins, rolled maps and vice.
    case(0,.255,0,3.82,.234,1.469,.109,'cocoa')
    case(0,1.406,0,3.716,1.219,1.382,.093,'aqua')
    for k in [-1,1]:
        for j in range(3):
            y=.435+.36*j
            panel(.895*k,y,.721,1.697,.314,.115,'aqua',.046)
            handle(.895*k,y,.796,.478)
            panel(1.394*k,y,.789,.268,.127,.039,'butter')
            panel(1.394*k,y,.818,.211,.078,.024,'cream')
    case(0,1.55,0,3.963,.192,1.648,.12,'cocoa')
    case(0,1.605,0,3.94,.07,1.65,.117,'birch')
    for j in range(3):
        x=1.412-.415*j
        cyl((x,1.803,.189),.188,.192,.393,'foil',14)
        cyl((x,1.813,.189),.195,.195,.276,['coral','aqua','gold'][j],14)
        cyl((x,2.017,.189),.207,.207,.055,'butter',14)
    panel(-.58,1.63,.02,1.935,.035,1.079,'cream')
    for j in range(2):
        link((-1.482,1.762+j*.196,-.263),(-.116,1.762+j*.196,-.263),.117,'wool',n=14)
        link((-.896,1.762+j*.196,-.263),(-.747,1.762+j*.196,-.263),.123,'coral',n=14)
    for k in (-1,1):link((-1.23,1.68,.364+k*.1),(-.54,1.68,.364+k*.1),.038,'butter')
    finish('z7_bench')
    def parcel(x,y,z,s):
        panel(x,y+s*.42,z,s,.84*s,s*.85,'birch',.047)
        panel(x,y+s*.815,z,s*1.028,.137*s,s*.88,'brass')
        panel(x,y+s*.444,z,.126*s,.896*s,s*.894,'cream')
        panel(x+s*.272,y+s*.437,z+s*.433,.223*s,.173*s,.023,'wool')
        panel(x+s*.27,y+s*.45,z+s*.446,.132*s,.035*s,.012,'navy')
    parcel(-.496,0,.074,1.32)
    parcel(.75,0,.19,1.041)
    parcel(-.51,1.168,.017,.89)
    finish('z7_parcels')
    # Enamel lamp over a packing bay.
    link((0,0,0),(0,2.44,0),.036,'ink')
    cyl((0,.035,0),.162,.125,.32,'brass',12)
    lathe((0,0,0),[(-.41,.627,.627),(-.333,.62,.62),(-.116,.337,.337),(-.066,.232,.232)],'aqua',22)
    cyl((0,-.418,0),.599,.61,.077,'butter',22)
    orb((0,-.472,0),(.317,.16,.317),'silver',14)
    finish('z7_lamp')

def equipment():
    # Cloning column with banded glass, bolted caps and umbilicals.
    for y,c,r,h in [(.21,'navy',1.224,.412),(.44,'brass',1.163,.118),(.718,'cream',1.116,.467),(.986,'aqua',1.184,.145),(4.1,'brass',1.134,.142),(4.42,'cream',1.196,.55),(4.793,'aqua',1.081,.206),(5.,'navy',.86,.225)]:
        lathe((0,y,0),[(-h*.5,r-.069,r-.069),(-h*.26,r,r),(h*.26,r,r),(h*.5,r-.069,r-.069)],c,24)
    cyl((0,2.52,0),.99,.99,3.073,'sky',32)
    for k in (-1,1):
        link((.889*k,.955,.495),(.889*k,4.24,.495),.128,'navy',n=10)
        link((.72*k,1.244,.704),(.72*k,3.896,.704),.039,'silver')
        link((.52*k,4.915,0),(.52*k,5.75,0),.15,'brass')
        link((.52*k,5.73,0),(.52*k,6.,-.91),.15,'brass')
    for j in range(7):
        a=j*2.39
        orb((.495*cos(a),1.41+j*.336,1.014),(.052+.02*(j%3),)*3,'mint',8,m=4)
    panel(0,.68,1.101,.798,.287,.119,'navy')
    for j in range(4):panel(-.244+.163*j,.68,1.17,.102,.164,.063,'mint' if j<3 else 'rose')
    finish('z7_column')
    # Bakelite computer with CRT, patch bay, cooling fins and indicator bulbs.
    case(0,.23,0,2.776,.217,1.452,.179,'ink')
    case(0,3.954,0,2.568,3.805,1.377,.215,'cream',.098)
    for j in range(5):
        h=.562+.328*j
        panel(0,h,.71,2.179,.285,.12,'navy',.034)
        for k in range(8): panel(-.901+k*.121,h,.778,.066,.138,.041,'ink')
        for k in range(4): disc(.438+k*.164,h,.788,.056,.07,'mint' if k<j else 'rose')
    panel(0,2.878,.748,2.218,1.609,.213,'aqua',.062)
    panel(-.215,2.895,.841,1.531,1.212,.188,'ink',.062)
    panel(-.215,2.891,.952,1.385,1.064,.065,'sky')
    for j in range(4):panel(-.374,3.24-j*.148,.992,1.-.134*j,.049,.03,'mint')
    for j in range(3):disc(.797,2.464+.427*j,.878,.16,.188,'butter' if j<2 else 'coral')
    case(0,2.089,.813,2.278,.121,.786,.105,'brass')
    for j in range(10):panel(-.784+j*.173,2.126,1.025,.132,.066,.214,'cream' if j<8 else 'gold')
    finish('z7_terminal')
    ring(0,0,0,1.46,.149,'navy')
    ring(0,0,.124,1.46,.051,'butter')
    for i in range(8):
        t=i*tau/8
        disc(1.46*cos(t),1.46*sin(t),.172,.081,.064,'foil')
    finish('z7_rim')
    # Freight shutter. Origin on the floor, facade facing +Z.
    panel(0,4.56,-.63,17.1,10.8,.97,'navy')
    for k in [-1,1]:
        panel(5.36*k,3.4,.032,5.93,7.6,.29,'aqua')
        for j in range(6):panel((3.17+.818*j)*k,3.362,.196,.146,6.52,.11,'navy')
        panel(k*2.34,2.964,.2,.726,5.964,.713,'cream',.127)
        panel(k*2.334,2.963,.56,.272,4.92,.086,'brass')
        for j in range(3):panel(k*2.331,4.87-.32*j,.627,.172,.215,.052,'mint')
    panel(0,5.67,.17,5.743,.884,.861,'aqua',.151)
    panel(0,5.619,.625,4.677,.39,.11,'ink')
    for j in (-1,1):box((.224*j,5.631,.72),(.541,.127,.1),'mint',(0,0,j*.48))
    for j in range(6):panel(0,5.11-j*.152,.004,3.967,.136,.214,'foil')
    panel(0,2.062,-.084,3.98,4.38,.13,'silver')
    finish('z7_lift')
    # Visor, pressed coat and boots for the scientists.
    for k in [-1,1]:
        cyl((.182*k,.452,0),.143,.152,.713,'navy')
        orb((.182*k,.128,.081),(.191,.126,.284),'ink')
        link((.353*k,1.212,0),(.512*k,.813,.149),.127,'cream',n=10)
        orb((.526*k,.766,.168),(.141,.149,.124),'mint')
    lathe((0,0,0),[(.478,.346,.292),(.533,.422,.343),(1.151,.372,.313),(1.316,.289,.227)],'cream',16)
    for j in range(3):disc(0,.665+.146*j,.339,.035,.035,'brass')
    panel(-.193,1.044,.293,.157,.211,.056,'aqua')
    orb((0,1.685,0),(.537,.525,.456),'birch',18,m=12)
    orb((0,1.965,-.12),(.586,.369,.482),'foil',18,m=10)
    for k in [-1,1]:
        orb((k*.46,1.745,0),(.147,.187,.122),'birch')
        ring(k*.218,1.717,.443,.169,.032,'ink',16)
        disc(k*.218,1.717,.439,.158,.041,'sky')
        orb((k*.19,1.726,.468),(.043,.079,.031),'ink')
        orb((k*.217,1.941,.386),(.146,.051,.056),'navy')
    orb((0,1.578,.491),(.111,.113,.109),'rose')
    finish('z7_doctor')

def challenge():
    # Climbing shoes, reversible grip plates and the closed faces of the risers.
    panel(0,0,0,.931,6.99,4.132,'navy',.084)
    for k in [-1,1]:
        panel(0,0,k*2.081,.852,6.85,.136,'aqua',.045)
        panel(k*.441,0,0,.077,6.91,4.139,'brass')
        panel(k*.362,0,2.171,.073,6.72,.086,'butter')
    for j in range(11):
        y=j*.59-2.95
        for k in [-1,1]:
            box((.15*k,y,2.161),(.37,.154,.082),'butter',(0,0,-.44*k),.023)
            panel(.464*k,y,0,.061,.163,3.98,'foil')
    for k in [-1,1]:
        panel(0,3.328*k,2.151,.941,.266,.134,'ink')
        for s in [-1,1]:disc(.305*s,3.327*k,2.227,.061,.033,'foil')
    finish('z7_grip')
    # Operable pressure shutters use the same paint as the vents.
    panel(0,2.7,0,15.2,5.4,.257,'navy')
    for j in range(10):
        y=.27+j*.54
        panel(0,y,.145,15.151,.507,.114,'aqua' if j in [1,8] else 'navy')
        for k in (-1,1):
            panel(6.953*k,y,.214,.816,.307,.113,'ink')
            panel(6.953*k,y,.279,.581,.112,.049,'gold')
    for k in (-1,1):
        panel(5.81*k,2.7,.247,.406,5.4,.413,'foil')
        panel(5.81*k,2.7,.444,.181,5.17,.064,'brass')
    for j in range(5):panel(0,.61+j*1.04,.214,11.413,.094,.079,'coral')
    finish('z7_gate')
    # Controlled, tapering segments on Scales' tail.
    for i in range(11):
        h=.561-.035*i
        pt=(2.276-.449*i,0,0)
        orb(pt,(.57,h,h),'aqua' if i%2==0 else 'mint',12,m=7)
        cyl((pt[0],h,0),.166,.021,.376,'gold',10)
    finish('z7_tail')
    ring(0,0,0,1.242,.073,'gold')
    ring(0,0,0,1.415,.049,'brass')
    for j in range(12):
        t=tau*j/12
        box((1.322*cos(t),1.322*sin(t),0),(.129,.066,.059),'cream',(0,0,t))
    finish('z7_badge')
    # Soft faceted radiator housing, heater bars and fan grille.
    panel(0,0,0,3.86,2.422,.24,'navy',.081)
    for j in range(7):
        panel(0,.299*(j-3),.18,3.486,.156,.151,'aqua',.045)
    for k in (-1,1):
        panel(1.81*k,0,.155,.14,2.23,.174,'brass')
        for j in (-1,0,1):disc(1.81*k,j*.973,.239,.053,.027,'butter')
    finish('z7_grille')

def build(lib):
    globals().update({k:lib[k] for k in ('box','panel','case','cyl','lathe','orb','link','disc','vertex','face','finish')})
    import z7_maps
    z7_maps.make(lib['folder'])
    workshop()
    equipment()
    challenge()
