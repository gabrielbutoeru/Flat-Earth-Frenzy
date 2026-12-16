"""Paint the Roundsville albedo sheet. Runs with Blender's bundled NumPy."""
import numpy as np
from math import pi
import struct,zlib

CELL=128
PAD=5
# Horizontal boards, overlapping shingles, hardwood, masonry and garden materials.
SWATCHES = {
'sea':'45aaa7','ochre':'ffbd61','lilac':'a081bc','rose':'dc654b','sky':'76b5e0','sage':'9ec57a','latte':'f9e3bc','shed':'b54736',
'indigo':'314976','clay':'c55432','slate':'196675','wine':'853749','lead':'3b485b','copper':'d88a49','gable':'f8e9be','tar':'273457',
'white':'fff4d8','pine':'ab6338','oak':'723c2c','cedar':'d4904d','honey':'ffc55b','aqua':'168686','berry':'c33438','blue':'285575',
'brick':'bd4b36','stone':'8f8396','base':'af7956','sand':'eed294','soil':'8e4935','paving':'edcda5','asphalt':'47516c','gravel':'bc9262',
'leaf':'599930','light':'98c743','spruce':'167467','shade':'1e7346','apple':'f16232','amber':'ffae30','plum':'e37091','fern':'51b961',
'turf':'8fcd4c','lush':'61af50','sod':'80b444','loam':'a65e3b','bark':'73412b','root':'9f5e33','stripe':'ec9646','mulch':'663f38',
'lamp':'ffda66','glass':'306899','cool':'56cce8','dark':'1e2d4d','steel':'68859b','chrome':'c9ded8','red':'f93435','lemon':'ffbb19',
'petal':'fffce2','sun':'ff8429','poppy':'ff464b','lupin':'a766dd','stem':'299649','teal':'108695','cream':'fce9ac','ink':'292137'}
def make(path):
    rng=np.random.default_rng(413)
    n=CELL-2*PAD
    u,v=np.meshgrid(np.linspace(0,1,n),np.linspace(0,1,n))
    atlas=np.empty((CELL*8,CELL*8,3),dtype=np.uint8)
    for i,(name,code) in enumerate(SWATCHES.items()):
        row=i//8
        col=i%8
        color=np.array(list(bytes.fromhex(code)),dtype=float)
        value=1.05-.12*v+rng.normal(0,.012,u.shape)
        def ellipse(x,y,a,b,angle=0):
            x1,y1=u-x,v-y
            dx,dy=np.cos(angle)*x1+np.sin(angle)*y1,np.cos(angle)*y1-np.sin(angle)*x1
            return ((dx/a)**2+(dy/b)**2)<1
        if row==0:
            f=v*9%1
            value+=.1*(1-f)-.25*(f>.85)+.12*(f<.1)
            value-=.12*np.exp(-v*15)
            value+=.018*np.sin(v*178+np.sin(u*19+v*75))
            for j in range(9):
                value[(abs(u-((j*5%9)+.5)/9)<.005)&(v*9//1==j)]*=.78
        if row==1:
            line=np.floor(v*7)
            x=(u*9+line*.5)%1
            f=(v*7)%1
            lip=.92-.125*(2*x-1)**4
            value+=.03*np.sin(u*106)+.055*np.sin(line*109+np.floor(u*9+line*.5)*65)
            value+=.15*f-.13*(f<.26)-.26*(f>lip)-.16*(x<.045)+.085*((lip-f<.11)&(f<lip))
        if row==2 or name in ('bark','root','mulch'):
            # Directional woodgrain and two small knots.
            freq=42 if row==2 else 21
            wave=v*freq+np.sin(u*13+v*18)*.37+np.sin(11*u-32*v)*.34
            for x,y in [(0.23,.2),(.77,.74)]:
                d=np.hypot((u-x)*3,v-y)
                wave+=2*np.exp(-d*11)
                value-=.09*((d<.12)&(np.sin(d*146)>0))
            value+=.07*np.sin(wave*3)+.022*np.sin(wave*8)-.22*(np.cos(wave)>.87)
            if row==2: value=.55+.45*value
        if row==3 and col<=3:
            y=v*7
            x=u*5+np.floor(y)*.5
            value+=.05*np.sin(np.floor(x)*81+np.floor(y)*8)
            value+=.12*((y%1)<.25)
            value[(x%1<.054)|(y%1<.09)]=.64 if col else 1.36
        if row==4:
            value+=.17-.33*v+.05*np.cos(u*11+v*17)
            for _ in range(132):
                x,y=rng.random(2)
                a=rng.uniform(.016,.052)
                angle=rng.choice([-.8,.8])
                value[ellipse(x,y,a,a*.55,angle)]+=rng.uniform(-.17,.19)
        if name in ('turf','lush','sod','loam','soil','gravel','paving','asphalt'):
            value+=.026*np.cos(31*u+8*v)*np.sin(17*v)
            for _ in range(119):
                x,y=rng.random(2)
                a=rng.uniform(.004,.023)
                value[ellipse(x,y,a,a*.57,rng.uniform(-1,1))]+=rng.uniform(-.18,.12)
            if name in ('turf','lush','sod'):
                for j in range(26):
                    x,y=rng.random(2)
                    for side in (-1,1): value[ellipse(x+.01*side,y,.006,.02,side*.54)]+=.15
            if name=='sod':
                value-=.31*v+.22*(v>.84+.05*np.cos(u*26))
        if name in ('glass','cool','lamp'):
            value=.94-.26*v+.19*(np.sin(12*u+9*v)>.15)+.15*(np.sin(12*u+9*v)>.91)
            value+=.36*np.exp(-10*((u-.5)**2+(v-.75)**2)) if name=='lamp' else 0
            value-=.26*(np.minimum.reduce([u,v,1-u,1-v])<.055)
        rgb=color*value[...,None]
        if row==4: rgb[:,:,0]+=15*(1-v)
        if name=='lamp': rgb[:,:,2]+=58*(1-v)
        atlas[row*CELL:(row+1)*CELL,col*CELL:(col+1)*CELL]=np.pad(np.clip(rgb,0,255).astype('uint8'),((PAD,PAD),(PAD,PAD),(0,0)),mode='edge')
    def chunk(t,x):return struct.pack('>I',len(x))+t+x+struct.pack('>I',zlib.crc32(t+x))
    raw=b''.join(b'\0'+row.tobytes() for row in atlas)
    path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>2I5B',CELL*8,CELL*8,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(raw,8))+chunk(b'IEND',b''))

