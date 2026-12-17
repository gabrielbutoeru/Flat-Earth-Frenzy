"""Playable furniture. Y-up dimensions of 3 x 2.4 m with the landing plane at zero."""
from math import sin, cos, pi

def build(lib):
    globals().update({k:lib[k] for k in ('box','panel','case','cyl','lathe','orb','link','disc','finish')})
    for key in ('trestle','library','closet','hanging'):
        # Shared lip, recessed pinstripe and polished wood top.
        case(0,-.055,0,2.966,.16,2.367,.139,'cocoa',.033)
        case(0,-.05,0,3,.052,2.4,.15,'butter',.019)
        case(0,0,0,2.992,.055,2.39,.141,'birch',.023)
        for k in (-1,1):
            box((0,.003,1.052*k),(2.709,.009,.023),'brass')
            box((1.339*k,.003,0),(.022,.009,2.105),'brass')
        if key=='trestle':
            table()
        elif key=='hanging':
            case(0,-.159,0,2.764,.122,2.154,.159,'navy')
            for k in (-1,1):
                panel(0,-.203,1.088*k,1.786,.069,.056,'mint')
                panel(1.389*k,-.203,0,.052,.069,1.257,'mint')
                for j in (-1,1):
                    cyl((1.205*k,.006,.914*j),.051,.051,.014,'brass',12)
        else:
            cabinet(key=='library')
        finish(key)
    stereo()
    suitcase()
    palm()

def table():
    for k in (-1,1):
        panel(0,-.298,k*.936,2.628,.247,.155,'aqua')
        panel(k*1.204,-.298,0,.167,.246,1.867,'aqua')
        for s in (-1,1):
            x,z=k*1.198,s*.931
            lathe((x,0,z),[(y,r,r) for y,r in [(-1.6,.128),(-1.52,.144),(-1.43,.101),(-.83,.116),(-.716,.177),(-.648,.144),(-.619,.18),(-.466,.18),(-.407,.158),(-.167,.167)]],'cocoa',12)
            for y,r in [(-1.504,.138),(-.644,.179),(-.442,.18)]:
                cyl((x,y,z),r,r,.047,'butter',12)
        for s in (-1,1):
            panel(.581*k,-.286,s*1.02,1.081,.206,.067,'birch')
            orb((.573*k,-.291,s*1.073),(.073,.057,.04),'brass')
    # A woven runner crosses the middle of the dining table.
    box((0,.011,0),(.836,.014,2.389),'coral')
    for k in (-1,1):
        box((.338*k,.022,0),(.041,.011,2.38),'cream')
        for j in range(3):
            box((0,.024,k*(.854+j*.085)),(.629,.012,.024),'butter')

def cabinet(books):
    h=3.45 if books else 4.65
    y=-h/2
    body='cocoa' if books else 'aqua'
    box((0,y,0),(2.714,h-.223,1.997),body,bevel=.043)
    case(0,-h+.184,0,2.924,.184,2.288,.097,'cocoa')
    case(0,-h+.253,0,2.917,.066,2.263,.097,'brass')
    for k in (-1,1):
        box((1.339*k,y,0),(.134,h-.335,2.302),body,bevel=.026)
        panel(k*1.414,y,0,.036,h-.739,1.764,'birch' if books else 'navy',.014)
        panel(k*1.438,y,0,.028,h-.894,1.597,body,.011)
        for j in (-1,1):
            panel(k*1.347,y,j*1.141,.135,h-.391,.092,'birch' if books else 'brass')
    for side in (-1,1):
        if books:
            panel(0,y,side*1.009,2.566,h-.393,.054,'ink')
            for row in range(4):
                foot=-.831-row*.649
                panel(0,foot,1.092*side,2.576,.085,.181,'birch')
                for i in range(11):
                    col=('aqua','coral','brass','navy','mint','cocoa','rose')[(row*3+i*5+int(i/3))%7]
                    hh=.376+((i*3+row*2)%5)*.032
                    x=(i-5)*.222
                    panel(x,foot+.043+hh*.5,side*1.091,.204,hh,.136,col,.012)
                    if i%2==row%2:box((x,foot+.144,side*1.163),(.177,.037,.014),'butter')
            for k in (-1,1):
                panel(.627*k,-3.017,side*1.09,1.195,.299,.147,'cocoa')
                panel(.627*k,-3.017,side*1.17,.304,.062,.047,'butter')
        else:
            for k in (-1,1):
                x=.632*k
                panel(x,-2.015,side*1.054,1.226,3.519,.136,'navy')
                panel(x,-2.015,side*1.13,1.089,3.357,.081,'aqua')
                for z in (-1,1):
                    panel(x+.451*z,-2.031,side*1.172,.028,3.127,.014,'butter',.004)
                    panel(x,-2.031+1.549*z,side*1.172,.913,.027,.014,'butter',.004)
                for yy in (-2.47,-2.107):disc(k*.17,yy,side*1.199,.071,.061,'brass')
                panel(.17*k,-2.29,side*1.228,.065,.406,.078,'butter')
            panel(0,-4.094,1.071*side,2.482,.469,.165,'navy')
            panel(0,-4.094,1.171*side,.564,.072,.088,'butter')

def stereo():
    for k in (-1,1):
        for j in (-1,1):
            link((k*1.322,0,j*.532),(k*1.158,.469,j*.393),.074,'brass',.122)
    case(0,1.543,0,2.997,1.149,1.136,.129,'cocoa',.048)
    panel(0,.957,.594,2.814,.94,.096,'ink')
    for k in (-1,1):
        for r,z,c in [(.39,.642,'brass'),(.349,.68,'navy'),(.297,.706,'ink'),(.123,.734,'silver')]:
            disc(k*.967,.952,z,r,.067,c)
    panel(0,1.139,.663,.793,.264,.063,'mint')
    for k in range(7):box(((k-3)*.094,1.133,.703),(.017,.108,.023),'aqua')
    for k in (-1,1):disc(.193*k,.817,.689,.104,.09,'butter')
    for y,r,c in [(1.554,.5,'silver'),(1.58,.476,'ink'),(1.596,.165,'coral')]:
        cyl((-.38,y,0),r,r,.028,c,24)
    link((.57,1.618,-.315),(.128,1.641,.011),.033,'silver')
    link((.128,1.641,.011),(-.064,1.628,.176),.034,'cream')
    box((0,2.039,-.621),(2.984,1.077,.097),'birch',(-.179,0,0),.044)
    finish('record_console')

def suitcase():
    for i,c in enumerate(('aqua','rose','butter')):
        x,y,w=.079*(-1)**i,.384*(i+1),1.498-i*.197
        case(x,y,0,w,.379,.891,.097,c,.055)
        case(x,y-.168,0,w+.022,.036,.909,.091,'brass',.013)
        for k in (-1,1):
            case(x+k*w*.341,y+.008,0,.081,.397,.91,.032,'cocoa')
            panel(x+k*w*.341,y-.156,.464,.105,.114,.046,'butter')
        panel(x,y-.148,.494,.362,.078,.079,'ink')
    finish('luggage')

def palm():
    lathe((0,0,0),[(0,.364,.364),(.478,.501,.501),(.548,.541,.541),(.705,.524,.524)],'coral',20)
    cyl((0,.646,0),.545,.541,.083,'cream',20)
    cyl((0,.716,0),.475,.475,.034,'cocoa',20)
    for i in range(11):
        a=i*2.39
        y=.71+.102*(i%5)
        v=(.464*cos(a),y+.592,.464*sin(a))
        link((.059*cos(a),.712,.059*sin(a)),v,.024,'aqua')
        orb(v,(.174,.603,.089),'aqua' if i%3 else 'mint',8,(0,-a,-.837+.106*(i%5)),m=5)
    finish('parlor_plant')
