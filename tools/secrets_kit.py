"""Collectible, vent kit and wearable props, in metres with +Z toward viewer."""
from math import sin,cos,pi,tau
def build(lib):
    globals().update({k:lib[k] for k in ('box','panel','case','cyl','lathe','orb','link','disc','finish')})
    coin()
    grille()
    passage()
    hats()

def coin():
    # A minted eye on both faces, matching the paper trail.
    disc(0,0,0,.343,.115,'brass')
    for s in (-1,1):
        disc(0,0,.057*s,.334,.042,'gold')
        disc(0,0,.077*s,.273,.018,'brass')
        disc(0,0,.089*s,.237,.013,'gold')
        for j in (-1,1):
            for i in (-1,1):
                link((0,.128*j,.097*s),(.191*i,0,.097*s),.029,'butter',n=5)
        disc(0,0,.105*s,.081,.017,'cocoa')
        disc(-.023,.022,.117*s,.029,.012,'wool')
    finish('minted')

def grille():
    panel(0,0,0,2.27,1.76,.115,'navy',.055)
    for i in (-1,1):
        panel(1.055*i,0,.068,.162,1.793,.126,'aqua')
        panel(0,.813*i,.077,2,.157,.129,'mint')
        for j in (-1,1):disc(i*1.05,j*.794,.149,.055,.032,'gold')
    panel(0,0,.073,1.954,1.419,.048,'ink')
    for j in range(6):
        box((0,(j-2.5)*.216,.143),(1.922,.093,.173),'silver',(.4,0,0),.021)
    for i in [-1,1]:
        box((i*.166,.467,.274),(.447,.091,.073),'gold',(0,0,-.512*i),.019)
        panel(.267*i,-.41,.279,.082,.08,.226,'brass')
    panel(0,-.41,.389,.635,.098,.086,'gold')
    finish('vent')
    # cross-room utility bulkhead
    panel(0,5,-.35,21,10,.64,'cocoa')
    for i in range(-6,7):
        x=i*1.573
        panel(x,4.92,0,1.548,9.81,.128,'birch',.053)
        for j in range(2):panel(x,1.38+3.41*j,.083,1.408,2.584,.109,'cocoa',.091)
        for y in (.215,2.76,5.08):disc(x,y,.155,.067,.039,'brass')
    for y in (.109,2.88,5.36):panel(0,y,.131,21,.174,.275,'birch')
    for y in (3.4,3.8):
        link((-10,y,.305),(10,y,.305),.159,'cocoa' if y>3.6 else 'brass',n=12)
        for x in range(-8,9,2):link((x-.093,y,.305),(x+.093,y,.305),.19,'cocoa',n=12)
    panel(0,2.303,.254,1.358,.289,.199,'ink')
    panel(0,2.303,.374,1.193,.153,.108,'butter')
    finish('bulkhead')

def passage():
    # A reusable 12 metre cutaway with receding flanges and a lit inspection strip.
    panel(0,2.55,-2.36,13,6,.258,'ink')
    for i in range(-3,4):
        x=i*1.837
        panel(x,2.473,-2.21,1.786,5.121,.164,'navy',.045)
        panel(x,2.47,-2.087,1.534,4.696,.085,'aqua')
        panel(x,2.47,-2.019,1.458,4.556,.082,'navy')
        for h in (.411,4.526):
            for s in [-1,1]:disc(x+s*.561,h,-1.96,.053,.05,'silver')
        panel(x,-.247,0,1.813,.494,4.515,'aqua')
        panel(x,-.244,2.29,1.817,.103,.08,'mint')
        for j in [-1,1]:
            panel(x,.011,1.186*j,1.729,.028,.058,'brass')
            panel(x+j*.639,5.063,-.331,.086,.129,2.833,'ink')
    for i in [-1,1]:
        panel(6.374*i,2.48,0,.498,5,4.56,'navy')
        panel(6.114*i,2.498,2.116,.138,5.04,.331,'brass')
    for h in (.86,1.224,3.5):
        link((-6.18,h,-1.51),(6.18,h,-1.51),.124,'brass' if h>1 else 'aqua',n=12)
        for x in range(-5,6,2):link((x-.085,h,-1.51),(x+.085,h,-1.51),.17,'ink')
    panel(0,5.233,0,13,.439,4.514,'navy')
    for i in [-1,0,1]:
        panel(i*4.2,4.92,-.547,1.803,.282,.923,'ink')
        panel(i*4.2,4.726,-.547,1.579,.168,.769,'butter')
    finish('service_duct')

def hats():
    # Silhouette first: folded wool cap, pompom and knitted ribbing.
    lathe((0,0,0),[(-.075,.421,.421),(.044,.412,.397),(.194,.339,.316),(.333,.244,.221),(.389,.14,.132)],'rose',28)
    orb((.164,.319,0),(.277,.137,.161),'rose',20,(0,0,-.32),m=10)
    link((.274,.293,0),(.474,.098,.017),.13,'rose',.055,n=16)
    for i in range(32):
        a=tau*i/32
        orb((.392*cos(a),-.04,.391*sin(a)),(.075,.098,.075),'wool',9)
    orb((.47,.085,.023),(.13,)*3,'cream',16,m=9)
    for i in range(7):
        a=tau*i/7
        orb((.47+.088*cos(a),.085+.088*sin(a),.072),(.057,)*3,'wool',8)
    for s in (-1,1):
        orb((-.23+s*.079,.064,.361),(.109,.041,.039),'aqua',10,(0,0,s*.51))
    orb((-.228,.044,.397),(.054,)*3,'gold')
    finish('yule_cap')
    lathe((0,0,0),[(-.068,.235,.201),(-.036,.27,.249),(.069,.258,.245),(.109,.196,.178)],'aqua',20)
    for y in [-.025,.051]:cyl((0,y,0),.272,.271,.019,'butter',22)
    box((.15,-.151,-.241),(.136,.314,.048),'aqua',(0,0,.187),.016)
    for y in [-.259,-.21]:panel(.17,y,-.269,.116,.024,.021,'butter')
    finish('yule_scarf')
    lathe((0,0,0),[(-.091,.548,.526),(-.057,.565,.54),(-.021,.39,.383),(.206,.364,.352),(.271,.305,.301),(.23,.184,.152)],'cocoa',28)
    cyl((0,.057,0),.398,.384,.108,'navy',28)
    for s in [-1,1]:
        x=s*.175
        for z,r,c in [(.352,.176,'cocoa'),(.399,.147,'gold'),(.421,.114,'aqua')]:disc(x,.089,z,r,.046,c)
        disc(x-.04,.129,.45,.037,.015,'mint')
    finish('scout_cap')
    case(0,.173,0,.413,.48,.201,.079,'cocoa')
    case(0,.037,.066,.379,.218,.193,.041,'birch')
    case(0,.147,.117,.403,.148,.135,.037,'brass')
    for x in [-.113,.113]:
        panel(x,-.05,.17,.047,.357,.027,'navy')
        panel(x,-.028,.187,.066,.061,.024,'gold')
    link((-.246,-.127,.074),(-.301,.397,.088),.021,'silver')
    orb((-.301,.397,.088),(.041,)*3,'rose')
    finish('scout_pack')
