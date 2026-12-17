"""End wall, open leaf and the view through the doorway. Local +Z faces the room."""
from math import sin,cos,pi

def build(lib):
    globals().update({k:lib[k] for k in ('box','panel','case','cyl','lathe','orb','link','disc','finish')})
    for side in (-1,1):
        # The clear dimensions between the jambs are 3.30 x 4.30 m.
        panel(side*6.825,5.75,-.24,9.95,12,.48,'aqua',.015)
        for i in range(10):
            x=side*(2.39+i*.99)
            panel(x,1.04,.04,.961,2.1,.12,'navy')
            panel(x,1.04,.106,.791,1.72,.05,'aqua')
            panel(x,6.91,.013,.043,9.32,.042,'mint',.009)
        for y,h,d,c in [(.15,.31,.267,'cocoa'),(.35,.082,.259,'birch'),(2.13,.14,.204,'cocoa'),(2.234,.093,.245,'birch')]:
            panel(6.854*side,y,d/2,9.87,h,d,c)
        panel(1.81*side,2.21,-.019,.32,4.42,.97,'wool',.044)
        panel(1.813*side,2.15,.473,.106,4.2,.049,'butter',.017)
        panel(1.813*side,.224,.197,.407,.447,.64,'birch')
        panel(2.049*side,2.2,.156,.121,4.4,.225,'cocoa')
        # Brass sconces on dark enamel mounting plates.
        for x in [3.23,8.19]:
            disc(side*x,3.54,.116,.346,.196,'navy')
            disc(side*x,3.54,.229,.264,.063,'brass')
            link((x*side,3.54,.235),(x*side,3.54,.684),.067,'cocoa')
            cyl((x*side,3.69,.67),.251,.228,.492,'butter',16)
            cyl((x*side,4.033,.67),.378,.121,.238,'coral',16)
            cyl((x*side,3.419,.67),.229,.279,.082,'brass',16)
            orb((side*x,4.17,.67),(.084,)*3,'brass')
        # Slender potted trees either side of the door.
        x=4.34*side
        lathe((x,0,.81),[(0,.307,.307),(.107,.368,.368),(.84,.462,.462),(.899,.491,.491)],'coral',20)
        cyl((x,.757,.81),.477,.48,.081,'butter',20)
        cyl((x,.902,.81),.419,.42,.033,'cocoa',20)
        for j in range(8):
            a=pi*.25*j
            tip=(x+.46*sin(a),1.46+.47*sin(j*.46),.81+.41*cos(a))
            link((x,.873,.81),tip,.043,'aqua')
            orb(tip,(.209,.46,.165),'mint' if j%2 else 'aqua',12,(.53*cos(a),0,-.52*sin(a)))
        for j in range(3):
            y=1+j*1.17
            cyl((side*1.637,y,-.243),.066,.066,.352,'brass',10)
    panel(0,8.036,-.24,3.706,7.418,.479,'aqua',.007)
    panel(0,4.48,-.01,4.131,.36,.991,'wool')
    panel(0,4.739,.14,4.46,.175,.94,'birch')
    panel(0,4.396,.502,3.875,.069,.061,'brass')
    for y,h,c in [(5.33,.183,'navy'),(5.52,.202,'birch'),(5.741,.245,'cocoa')]:
        panel(0,y,.09,23.7,h,.328,c)
    case(0,.034,0,3.436,.034,1.194,.036,'brass')
    case(0,.038,1.268,3.246,.038,1.419,.123,'cocoa')
    case(0,.047,1.268,3.116,.016,1.289,.102,'birch')
    for side in (-1,1):
        for j in range(2):
            box((.249*side,.059,1.05+.43*j),(.663,.015,.119),'wool',(0,-side*.611,0))
    finish('entry_wall')
    # Closed pose spans local X=0..3.22. The hinge is the mesh origin.
    panel(1.611,2.136,0,3.222,4.214,.196,'coral',.061)
    for side in (-1,1):
        for col in [.85,2.36]:
            for y in [.671,1.805]:
                panel(col,y,.103*side,1.278,1.005,.098,'cocoa',.046)
                panel(col,y,.157*side,1.072,.819,.071,'coral',.038)
            for y in [2.858,3.643]:
                panel(col,y,.108*side,1.289,.741,.074,'brass')
                panel(col,y,.153*side,1.171,.642,.033,'butter')
        disc(3,1.718,side*.13,.154,.13,'cocoa')
        orb((3,1.718,side*.265),(.128,)*3,'gold',16)
    finish('entry_leaf')
    # Recessed landing and a daylit window behind the open leaf.
    panel(0,4,-5.854,15,8,.33,'sky')
    for i in (-1,1):
        panel(4.95*i,3.5,-3,.202,7,5.79,'aqua')
        panel(i*2.28,2.16,-5.58,.138,4.32,.161,'wool')
        panel(0,2.15+i*2.11,-5.57,4.67,.17,.184,'wool')
        panel(i*3.48,2.15,-5.569,2.22,4.31,.158,'cream')
    for i in range(-2,3):
        orb((i*1.407,1.09,-5.251),(1.028,.989+.356*cos(i*2),.34),'mint' if i%2 else 'aqua',14)
    panel(0,2.129,-4.823,.112,4.275,.12,'cream')
    panel(0,2.267,-4.823,4.492,.108,.122,'cream')
    finish('entry_light')
