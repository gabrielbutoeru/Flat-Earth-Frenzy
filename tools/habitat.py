"""Set dressing shared by the Roundsville interiors and main street."""
from math import pi,cos,sin

def build(lib):
    globals().update({k:lib[k] for k in ('box','panel','case','cyl','lathe','orb','link','disc','finish')})
    # Two mirrored leaves pivot from the outer jambs.
    for i in range(9):
        x=.078+i*.151
        z=.09*cos(i*pi)
        case(x,3.015,z,.214,2.967,.166,.079,'coral' if i%2 else 'rose',.041)
        for y in (.22,.31,2.794):
            case(x,y,z,.222,.044,.18,.074,'butter',.012)
        if i%2==0:
            cyl((x,3.063,z),.052,.052,.164,'brass',10)
    finish('velvet')
    link((-1.611,3.13,0),(1.611,3.13,0),.059,'brass',n=16)
    for k in (-1,1):
        orb((k*1.63,3.13,0),(.125,.125,.125),'butter',16,m=9)
        cyl((k*1.427,1.56,0),.049,.049,3.08,'cocoa',12)
        cyl((k*1.427,.066,0),.228,.16,.122,'brass',16)
        link((k*1.38,1.33,.102),(k*1.19,1.083,.18),.028,'butter')
        lathe((k*1.19,.964,.18),[(y,r,r) for y,r in [(-.104,.092),(.067,.041),(.099,.066),(.162,.037)]],'gold',12)
    case(0,.068,.425,2.47,.049,1.42,.156,'aqua')
    for k in [-1,1]:
        box((k*.146,.104,.533),(.38,.022,.094),'cream',(0,-k*.54,0),.01)
    finish('pelmet')
    # A roll-through, padded storage bench. Open front and rear.
    for k in (-1,1):
        for j in (-1,1):
            x,z=k*.823,j*1.637
            lathe((x,0,z),[(y,r,r) for y,r in [(0,.091),(.105,.114),(.166,.089),(.745,.134),(.815,.152),(1.1,.145)]],'cocoa',12)
            cyl((x,.128,z),.119,.119,.047,'butter',12)
        panel(0,.926,k*1.632,1.773,.209,.242,'cocoa')
        panel(k*1.03,1.338,0,.052,.061,2.974,'butter')
    case(0,1.336,0,2.072,.246,3.76,.18,'cocoa',.047)
    case(0,1.986,0,2.047,.62,3.75,.259,'aqua',.123)
    case(0,1.622,0,2.065,.047,3.765,.248,'cream',.012)
    for z in (-1.24,-.63,0,.63,1.24):
        for x in (-.46,.46):orb((x,1.977,z),(.062,.025,.062),'butter',10)
    for k in (-1,1):
        for j in (-1,1):box((k*1.044,1.784,j*.139),(.041,.074,.377),'mint',(j*-.52,0,0),.016)
    finish('ottoman')
    # Paneled screen with a brass hinge, turquoise latch and inset louvers.
    case(0,3.25,0,3.736,3.21,.296,.127,'cocoa',.061)
    for s in (-1,1):
        for j in (-1,1):
            panel(j*1.712,1.627,s*.15,.176,3.143,.104,'birch')
            for i in range(9):
                box((j*.786,.465+i*.272,s*.156),(1.429,.236,.093),'aqua',(s*.137,0,0),.019)
        for y in (.181,3.077):panel(0,y,s*.161,3.564,.184,.117,'birch')
        panel(0,1.7,s*.178,.127,2.918,.127,'birch')
        for r,z,c in [(.428,.243,'brass'),(.347,.288,'ink'),(.249,.336,'mint')]:
            disc(0,1.58,s*z,r,.069,c)
        panel(0,1.58,s*.39,.347,.082,.054,'aqua')
    for y in (.35,1.62,2.96):cyl((1.85,y,0),.094,.5*.188,.39,'gold',12)
    finish('divider')
    # Satin-panelled base of a room. End grain and a continuous brass bead.
    box((0,-5,-.14),(12,10,.26),'cocoa')
    box((0,-.116,.02),(12,.23,.054),'cocoa')
    box((0,-.246,.023),(12,.03,.046),'gold')
    for j in range(8):
        panel((j-3.5)*1.5,-1.216,.024,1.432,1.741,.057,'cocoa',.023)
        panel((j-3.5)*1.5,-1.21,.062,1.314,1.609,.042,'cocoa',.018)
    finish('wainscot')
    # Cabinet fronts under high landings. Top and bottom follow the two floors.
    box((0,-.5,.012),(19.64,.998,.032),'cocoa')
    for j in range(8):
        x=(j-3.5)*2.445
        panel(x,-.5,.04,2.369,.881,.049,'cocoa',.022)
        panel(x,-.5,.076,2.208,.805,.045,'birch',.017)
        panel(x,-.5,.107,1.951,.709,.041,'cocoa',.013)
        for k in (-1,1):
            panel(x+k*1.056,-.5,.104,.032,.751,.022,'brass',0)
            panel(x,-.5+k*.387,.104,2.121,.009,.022,'brass',0)
        if j in (0,3,4,7):
            panel(x,-.229,.147,.471,.046,.069,'brass',.011)
            panel(x,-.234,.169,.341,.025,.048,'cream',.009)
    for y,c in [(-.024,'birch'),(-.967,'cocoa')]:
        panel(0,y,.07,19.65,.046,.168,c,.019)
    finish('cabinet')
    # Matching lift chevrons are readable above Tim from the rear camera.
    for r,z,c in [(.867,0,'brass'),(.807,.052,'ink'),(.699,.094,'aqua')]:
        disc(0,0,z,r,.082,c)
    for y in (-.194,.164):
        for k in (-1,1):
            box((.197*k,y,.161),(.557,.142,.054),'mint',(0,0,-.593*k),.021)
    for k in (-1,1):
        for j in (-1,1):disc(.545*k,.515*j,.116,.048,.045,'butter')
    finish('boostsign')
    for i,col in enumerate(('aqua','coral','brass','wool')):
        shop(i,col)

def shop(i,col):
    h=7.8+1.93*(i%3)
    box((0,h*.5,-.6),(14.81,h,9.42),col)
    for y,w,c in [(.314,.56,'cocoa'),(3.21,.24,'cream'),(3.49,.128,'butter'),(h-.38,.154,'birch'),(h,.38,'cream')]:
        box((0,y,-.6),(15.11,w,9.86),c,bevel=.034)
    for k in (-1,1):
        for x in (2.1,5.64):
            panel(k*x,1.702,4.173,3.032,2.412,.191,'ink')
            panel(k*x,1.722,4.284,2.837,2.146,.057,'sky')
            panel(k*x,1.715,4.333,.072,2.301,.072,'cream')
            panel(k*x,2.302,4.347,2.968,.072,.054,'cream')
            panel(k*x,.458,4.359,3.233,.166,.47,'birch')
        for x in (3.861,7.194):panel(k*x,1.714,4.184,.23,3.069,.467,'cream')
        for j in range(11):
            x=k*(.722+j*.592)
            box((x,2.978,4.819),(.594,.156,1.427),'cream' if j%2 else col,(.312,0,0),.034)
            case(x,2.799,5.472,.585,.318,.183,.081,'cream' if j%2 else col,.067)
    for j in range(6):
        x=(j-2.5)*2.381
        for k in range(2+i%3):
            y=4.564+1.921*k
            panel(x,y,4.14,1.523,1.566,.159,'cream')
            panel(x,y,4.246,1.31,1.377,.075,'sky')
            panel(x,y,4.299,.071,1.39,.075,'cream')
            panel(x,y+.168,4.299,1.331,.066,.075,'cream')
            panel(x,y-.782,4.301,1.719,.146,.414,'cream')
    panel(0,h+.467,-.47,6.1,.781,4.12,'navy')
    # Recessed entrance, layered transom, lit displays and hanging shop clock.
    panel(0,1.347,4.35,1.824,2.704,.31,'cream')
    panel(0,1.304,4.529,1.537,2.586,.096,'cocoa')
    for k in (-1,1):
        panel(k*.371,1.621,4.596,.586,1.71,.067,'sky')
        panel(k*.371,.416,4.601,.576,.478,.071,col)
        panel(k*.086,1.198,4.679,.057,.363,.061,'butter')
        for j in range(4):
            x=k*(4.647+j*.62)
            panel(x,.84,4.401,.538,.57+.31*((j+i)%2),.128,['butter','rose','aqua','coral'][(j+i)%4])
        panel(k*5.633,.56,4.491,3.027,.158,.324,'cocoa')
        for y in [4.67,6.11]:
            for j in range(3):
                panel(k*7.416,y,-3.38+j*2.83,.143,1.181,1.692,'cream')
                panel(k*7.492,y,-3.38+j*2.83,.064,.983,1.516,'sky')
                panel(k*7.523,y,-3.38+j*2.83,.054,.99,.063,'cream')
                panel(k*7.497,y-.511,-3.38+j*2.83,.206,.122,1.893,'cream')
    link((3.83,4.185,4.21),(3.83,4.185,5.87),.061,'cocoa')
    for d,r,c in [(.184,.601,'ink'),(.216,.537,'butter'),(.248,.472,'cream')]:
        cyl((3.83,3.634,5.826),r,r,d,c,20,(0,0,pi/2))
    for k in (-1,1):
        x=3.83+k*.15
        if i==0:
            # Clock with an hour hand and minute hand.
            for j in range(12):
                a=j*pi/6
                box((x,3.634+cos(a)*.401,5.826+sin(a)*.401),(.038,.062,.025),'navy',(a,0,0))
            link((x,3.634,5.826),(x,3.899,5.937),.036,col)
            link((x,3.634,5.826),(x,3.723,5.647),.036,col)
        elif i==1:
            # Florist.
            for j in range(6):
                a=j*pi/3
                orb((x,3.634+.228*cos(a),5.826+.228*sin(a)),(.032,.122,.122),col,8,m=4)
            orb((x+k*.037,3.634,5.826),(.041,.139,.139),'gold',10,m=4)
        elif i==2:
            # Coffee cup.
            box((x,3.601,5.77),(.077,.283,.38),'cocoa',bevel=.034)
            box((x,3.418,5.826),(.064,.046,.591),col)
            for j in (-1,1):
                box((x,3.865,5.77+j*.066),(.058,.143,.044),col,(.234,0,0))
            orb((x,3.63,6.014),(.032,.093,.092),'brass',10,m=5)
        else:
            # Music shop.
            for j in (-1,1):
                box((x,3.683,5.884+j*.164),(.062,.389,.072),col)
                orb((x,3.496,5.806+j*.164),(.051,.092,.13),col,10,m=5)
            box((x,3.889,5.884),(.066,.081,.397),col)
    if i in (0,1):
        for k in (-1,1):
            panel(k*2.114,.677,4.633,2.553,.322,.592,'cocoa',.043)
            panel(k*2.114,.809,4.926,2.612,.099,.063,'birch')
            for j in range(7):
                x=k*(1.042+j*.35)
                orb((x,.937,4.662),(.259,.204+.058*(j%3),.254),'aqua',8,m=4)
                orb((x,1.067+.052*(j%3),4.841),(.109,.109,.089),'rose' if j%2 else 'butter',8,m=4)
    finish('arcade'+str(i))
