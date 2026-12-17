"""Pigments for Tim's cellar. Blender's NumPy, sRGB, 8 x 8 padded UV islands."""
import numpy as np
from math import pi
import struct,zlib
CELL,PAD=256,10
names="""oak cedar walnut ash teal beam maple barrel
brick greenbrick plaster cork paper box pages blueprint
ruby jade cushion lemon violet linen rug denim
red copper steel brass iron shell porcelain enamel
ink boot wine aqua sage sky coral mint
glass lead gold chrome glassblue rubber orange chalk
crt tv moon pins lamp electric tail gauge
ball globe woodcut clouds stripes arrow stars export""".split()
colors="""995836 d98e58 743c28 ba6040 126869 553025 d9964c 804130
39405a 236270 324868 b1744d f0ddb3 b87a46 dbbc8d 1979b7
c74540 258c81 f6bd59 ffac32 664999 f8e1ae b34242 385177
d33228 c66937 587293 e49e3c 313650 e4c690 f2e4c9 1d96ad
12162b 242740 832742 1fa693 61977b 77c0d8 ee6651 7cc2b6
254e76 3d465d e9a83b cddde7 365064 1f2032 f57521 f4dcab
13546a 223456 307cb7 cf233c ffd25c 66ffff ff3e22 ecd2a2
142451 2c66ba 965232 fdf1d1 ed8420 fdd661 914e82 358de3""".split()
SWATCHES=dict(zip(names,colors))
def make(path):
    rng=np.random.default_rng(8822)
    n=CELL-2*PAD
    v,u=np.mgrid[0:1:complex(n),0:1:complex(n)]
    x=u-.5
    y=v-.5
    edge=np.maximum(abs(x),abs(y))
    atlas=np.empty((CELL*8,CELL*8,3),dtype=np.uint8)
    for i,(name,code) in enumerate(SWATCHES.items()):
        row,col=divmod(i,8)
        shade=1.12-.22*v-.145*(edge*2)**6
        shade+=.022*np.sin(u*19+v*29)+.029*np.sin(v*7-u*9)
        grain=rng.normal(0,.014,u.shape)
        rgb=np.array(list(bytes.fromhex(code)))*(shade+grain)[...,None]
        def add(m,c,a=1):
            rgb[m]=rgb[m]*(1-a)+np.array(c)*a
        def spot(a,b,r,c,alpha=1): add((u-a)**2+(v-b)**2<r*r,c,alpha)
        if row==0 or name=='woodcut':
            ring=np.hypot((u-.34)*.53,(v-.57))
            uv=v+.016*np.sin(11*u+v*9)+.027*np.sin(7*u+v*13)-.053*np.exp(-ring*18)
            rgb*=1+(.064*np.sin(uv*74)+.031*np.sin(uv*220)+.017*np.sin(uv*344+u*5))[...,None]
            add((np.sin(ring*337)>.55)&(ring<.059),(60,20,20),.24)
            for _ in range(72):
                a,b=rng.random(2)
                add((abs(uv-b)<.0025)&(abs(u-a)<rng.uniform(.016,.09)),(255,201,125),.16)
        if name=='brick':
            by=v*7
            bx=(u*5+.5*np.floor(by))%1
            by=by%1
            add((bx<.035)|(by<.071),(21,26,48),.82)
            add((by>.071)&(by<.118),(241,196,160),.19)
            rgb+=rng.normal(0,4,x.shape)[...,None]
            rgb*=(.73+.27*np.sin(pi*u)**.5)[...,None]
        if name=='plaster':
            rgb=[241,213,175]*(.985+.014*np.cos(21*u)+grain*.42)[...,None]
        if name=='greenbrick':
            # Periodic wood fibres and soft bevels, one vertical board per repeat.
            a=(u*12)%1
            g=np.sin(2*pi*(u*77+.095*np.sin(2*pi*(3*u+v))))
            rgb=[121,162,140]*(.984+.024*g+.036*np.cos(2*pi*u*12)+grain*.48)[...,None]
            add(a<.055,(46,74,63),.65)
            add((a>.055)&(a<.124),(248,224,182),.41)
            add((abs((u*6)%1-.74)+abs((v*3)%1-.53)*1.44)<.102,(239,222,171),.27)
        if name in ('cork','box','plaster'):
            rgb+=rng.normal(0,12 if name=='cork' else 5,x.shape)[...,None]
            if name=='box':
                add(abs(x)<.082,(236,178,98),.77)
                add((abs(u-.736)<.145)&(abs(v-.31)<.108),(248,226,194))
                for j in range(4):add((abs(u-.74)<.082)&(abs(v-.251-j*.036)<.006),(114,71,52))
                add((v>.82)&(v<.87)&(u<.29),(81,49,38),.53)
        if name=='pages':rgb*=(.92+.08*np.sin(310*v))[...,None]
        if name=='blueprint' or name=='crt':
            add((u*14%1<.039)|(v*10%1<.031),(148,228,242),.29)
            r=np.hypot(x+.13,y)
            for j in range(3): add(abs(r-.13-j*.088)<.006,(167,251,254),.78)
            add((abs(y)<.007)|(abs(x+.13)<.007),(255,246,196),.85)
            add((abs(x-.303)<.115)&(v>.12)&(v<.86)&(v*12%1<.26),(128,255,194),.88)
            add((abs(r-.33)<.061)&(x<0)&(y<0),(70,226,205),.62)
            spot(.34,.32,.034,(255,193,78))
        if row==2:
            rgb*= (1+.036*np.sin(345*u)*np.cos(296*v)+.023*np.cos(v*427+u*4))[...,None]
            add((abs(edge-.44)<.005)&((u+v)*18%1>.23),(255,210,137),.74)
            if name=='denim':
                for axis in (u,v):
                    add((axis*5%1)<.27,(201,211,197),.38)
                    add(abs(axis*5%1-.365)<.031,(245,174,103),.77)
            if name=='cushion':
                add(abs(x)>.31,(189,97,46),.44)
                add(abs(abs(x)-.27)<.024,(255,220,122),.9)
            if name=='rug':
                a,b=(u*6%1)-.5,(v*4%1)-.5
                d=abs(a)+abs(b)
                add((d<.34)&(d>.19),(255,222,141),.66)
                add(d<.106,(35,61,98),.72)
                add((edge>.404)&(edge<.449),(239,142,56))
        if row==3 or row==5:
            rgb*=(.92+.17*np.sin(2*pi*u)+.33*np.exp(-((u-.24)*17)**2)+.18*np.exp(-((u-.83)*9)**2))[...,None]
            for j in range(40):
                a,b=rng.random(2)
                add((abs(u-a)<.025)&(abs(v-b+.25*(u-a))<.0026),(255,235,213),.27)
        if name in ('tv','moon','glass','glassblue'):
            rgb+=np.maximum(0,.84-v)[...,None]*[16,66,95]
            wave=u+.55*v
            add(((wave>.36)&(wave<.56))|((wave>.61)&(wave<.66)),(233,255,250),.185)
            if name=='moon':
                for _ in range(39):spot(*rng.random(2),rng.uniform(.003,.011),(255,247,189))
                spot(.675,.319,.192,(255,239,178))
                for j in range(11):
                    add((u>.1*j)&(u<.1*j+.099)&(v>rng.uniform(.62,.95)),(20,34,72))
            if name=='tv':
                add((v*58%1)<.27,(10,19,51),.31)
                add(abs(y-.072*np.sin(u*19)+.189*np.exp(-((u-.39)*17)**2)-.203*np.exp(-((u-.55)*17)**2))<.009,(152,255,244),.95)
        if name=='gauge':
            a=np.arctan2(y,x)
            radius=np.hypot(x,y)
            add((np.sin(a*27)>.22)&(radius>.31)&(radius<.44),(46,36,49))
            add((radius>.35)&(radius<.435)&(x>.21)&(y<0),(201,41,12))
            add((abs(y+x*.85)<.026)&(radius<.325)&(x>-.04),(205,36,22))
            spot(.5,.5,.061,(32,37,44))
        if name in ('ball','globe'):
            lat=v+.069*np.sin(4*pi*u+v*7)+.042*np.sin(8*pi*u-5*v)
            rgb*=(1+.21*np.sin(26*lat)+.078*np.sin(81*lat))[...,None]
            add(np.cos(41*lat)>.8,(135,106,210),.43)
            add(np.cos(41*lat)>.97,(211,185,255),.52)
            add((abs(v-.5)<.088),(225,54,30),.92)
            add(abs(abs(v-.5)-.085)<.012,(255,200,62))
            for _ in range(208):spot(*rng.random(2),.0035,(242,238,222),.63)
        if name in ('stripes','arrow'):
            add(((u*7-v*2)%1)>.55,(44,44,62))
        if name=='stars':
            add((np.cos(u*25+v*17)+np.sin(v*27-u*16))>1.3,(252,207,120),.8)
        if name=='export':
            add(abs(y)<.095,(255,211,91))
            add((abs(x)<.29)&(abs(y)<.315-abs(x)*.63),(244,247,217))
            add((abs(x)<.205)&(abs(y)<.232-abs(x)*.71),(253,109,43))
        rgb+=np.maximum(0,v-.67)[...,None]*[-7,-3,8]
        atlas[row*CELL:(row+1)*CELL,col*CELL:(col+1)*CELL]=np.pad(np.clip(rgb,0,255).astype('uint8'),((PAD,PAD),(PAD,PAD),(0,0)),mode='edge')
    def chunk(t,x):return struct.pack('>I',len(x))+t+x+struct.pack('>I',zlib.crc32(t+x))
    raw=b''.join(b'\0'+row.tobytes() for row in atlas)
    path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>2I5B',CELL*8,CELL*8,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(raw,8))+chunk(b'IEND',b''))
