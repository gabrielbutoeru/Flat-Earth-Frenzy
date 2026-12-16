"""Paint the Foundry albedo sheet. Runs with Blender's bundled NumPy."""
import numpy as np
from math import pi
import struct,zlib

CELL=256
PAD=10
# Horizontal boards, overlapping shingles, hardwood, masonry and garden materials.
SWATCHES = {
'sea':'37bfb5','ochre':'ffbd61','lilac':'a081bc','rose':'dc654b','sky':'76b5e0','sage':'9ec57a','latte':'f9e3bc','shed':'b54736',
'indigo':'314976','clay':'c55432','slate':'196675','wine':'853749','lead':'3b485b','copper':'d88a49','gable':'f8e9be','tar':'273457',
'white':'fff4d8','pine':'ab6338','oak':'723c2c','cedar':'d4904d','honey':'ffc55b','aqua':'168686','berry':'c33438','blue':'285575',
'brick':'bd4b36','stone':'8f8396','base':'af7956','sand':'eed294','soil':'8e4935','paving':'edcda5','asphalt':'56647b','gravel':'bc9262',
'leaf':'54bf59','light':'94d844','spruce':'299984','shade':'18706b','apple':'ff7634','amber':'ffb737','plum':'e37091','fern':'51b961',
'turf':'94ce51','lush':'61af50','sod':'80b444','loam':'a65e3b','bark':'73412b','root':'9f5e33','stripe':'ec9646','mulch':'663f38',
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
        # Broad strokes and little reflected crescents, borrowed from the polar palette.
        wave=v+.023*np.sin(12*u+4*v)+.012*np.cos(21*v-5*u)
        if row==4:
            value=1.19-.53*v+.061*np.cos(wave*22)+.04*np.sin(8*u-6*v)
            for _ in range(63):
                x,y=rng.random(2)
                r=rng.uniform(.012,.06)
                value[ellipse(x,y,r,.5*r,-.57)]+=rng.uniform(-.135,.19)
            value+=.064*(np.cos(wave*22)>.81)
        if name in ('turf','lush'):
            value+=.04*np.sin(14*wave+5*u)+.038*np.cos(18*u-14*wave)
            for j in range(13):
                x,y=rng.random(2)
                for k in [-1,1]:
                    value[ellipse(x+k*.013,y,.007,.024,.72*k)]+=.15
        if name=='glass':
            t=(u*.65+v*.54)%1
            value=1.29-.78*v+.15*(t<.42)+.43*((t>.34)&(t<.399))+.31*((t>.296)&(t<.31))
            value+=.17*np.cos(9*wave)+.23*np.exp(-((v-.67)*19)**2)
        if name in ('amber','teal','cream','poppy','lupin','sun','steel','chrome','lemon','dark'):
            value=1.06-.22*v+.042*np.cos(wave*10)+.071*np.sin(u*4)
            value+=.18*np.exp(-((wave-.21)*22)**2)+.052*(wave<.23)
            value-=.12*np.exp(-((v-.91)*12)**2)
        if row in (0,1):
            value+=.052*np.sin(5.2*u+3.1*v)+.029*np.cos(7*wave+u*5)
        if name=='asphalt':
            value=.89+.074*np.cos(u*6*pi)+.031*np.sin(13*u+wave*4)+rng.normal(0,.032,u.shape)
            for x in [.254,.315,.68,.745]:
                value-=.074*np.exp(-((u-x+.01*np.sin(v*4))*62)**2)
        rgb=color*value[...,None]
        if row==4: rgb+=np.maximum(0,v[...,None]-.45)*[-19,12,68]
        if name=='glass': rgb+=np.maximum(0,.59-v[...,None])*[15,102,141]
        if name in ('turf','lush'): rgb+=np.maximum(0,np.cos(6*wave+4*u))[...,None]*[-12,6,25]


        if row==4: rgb[:,:,0]+=15*(1-v)
        if name=='lamp': rgb[:,:,2]+=58*(1-v)
        # Layered tileable pigment; microtexture and broad painted edge light.
        def cloud(freq):
            grid=rng.uniform(-1,1,(freq,freq))
            a=u*freq;b=v*freq
            ix=a.astype(int)%freq;iy=b.astype(int)%freq
            fx=a%1;fy=b%1
            fx=fx*fx*(3-2*fx);fy=fy*fy*(3-2*fy)
            return ((1-fx)*grid[iy,ix]+fx*grid[iy,(ix+1)%freq])*(1-fy)+fy*((1-fx)*grid[(iy+1)%freq,ix]+fx*grid[(iy+1)%freq,(ix+1)%freq])
        mottled=cloud(5)*.51+cloud(14)*.29+cloud(33)*.15+cloud(71)*.05
        edge=np.minimum.reduce([u,v,1-u,1-v])
        rgb=rgb*(1+.064*mottled[...,None])
        if row==4:
            # Tapered leaf stamps with midribs and warm, sun-facing tips.
            shade=.872+.167*mottled+cloud(16)*.096
            for j in range(240):
                x,y=rng.random(2)
                a=rng.uniform(-1.3,1.3)
                dx,dy=u-x,v-y
                w=rng.uniform(.032,.118)
                s=(dx*np.cos(a)+dy*np.sin(a))/w
                t=(dy*np.cos(a)-dx*np.sin(a))/(w*.51)
                dist=1-s*s-np.abs(t)**1.17
                leaf=dist>0
                shade[leaf]=rng.uniform(.82,1.16)+.10*s[leaf]-.078*t[leaf]+.138*(np.abs(t[leaf])<.059)-.118*(dist[leaf]<.11)
            rgb=shade[...,None]*color+np.maximum(0,1-shade[...,None])*[-12,0,66]
        if name in ('turf','lush','sod'):
            pigment=.967+.14*mottled+.073*cloud(19)
            for i in range(440):
                x,y=rng.random(2)
                for k in [-1,0,1]:
                    mask=ellipse(x+.009*k,y,.0048,rng.uniform(.009,.028),k*.61+.2)
                    pigment[mask]+=rng.uniform(-.135,.19)
            if name=='sod':pigment-=.37*v
            rgb=pigment[...,None]*color+np.maximum(0,mottled[...,None])*[34,11,0]
        if name in ('bark','root'):
            k=u*17+.41*np.sin(v*8+u*29)+.32*mottled
            f=k%1
            rgb=color*(.94+.28*mottled+.061*np.sin(k*14)-.28*(f<.094)+.196*(f>.88))[...,None]
        if name in ('steel','aqua','copper','blue','dark','chrome','honey','cedar','pine','berry','white'):
            wear=np.exp(-edge*31)
            chips=(mottled+wear*.75+cloud(52)*.25)>.945
            rgb*=1.+(.108*mottled+.173*wear-.174*np.exp(-edge*154))[...,None]
            rgb[chips]=.49*rgb[chips]+.51*np.array([251,208,141])
        if name in ('paving','loam','brick','stone'):
            brick=name in ('brick','stone')
            nx=5 if brick else 1
            ny=8 if brick else 1
            a=(u*nx+.5*(np.floor(v*ny)%2)*brick+.031*mottled)%1
            b=(v*ny+.034*mottled)%1
            d=np.minimum.reduce([a,b,1-a,1-b])
            val=1+.168*mottled+.056*cloud(31)+.063*np.sin(np.floor(u*nx+.5*(np.floor(v*ny)%2))*31+np.floor(v*ny)*61)
            if name!='loam':
                val+=.152*(b<.119)-.181*(b>.86)-.093*(a>.91)
                val-=.364*(d<(.055 if brick else .031))
            else:
                val+=.16*cloud(8)-.25*np.exp(-v*6)
            rgb=val[...,None]*color
        if name in ('glass','cool'):
            rgb+=np.maximum(0,1-v[...,None])**3*[18,39,47]
            rgb*=1.-.33*np.exp(-edge[...,None]*14)
        if row in (0,1):
            rgb*=1+(.09*mottled+.061*np.exp(-edge*34))[...,None]


        atlas[row*CELL:(row+1)*CELL,col*CELL:(col+1)*CELL]=np.pad(np.clip(rgb,0,255).astype('uint8'),((PAD,PAD),(PAD,PAD),(0,0)),mode='edge')
    def chunk(t,x):return struct.pack('>I',len(x))+t+x+struct.pack('>I',zlib.crc32(t+x))
    raw=b''.join(b'\0'+row.tobytes() for row in atlas)
    path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>2I5B',CELL*8,CELL*8,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(raw,8))+chunk(b'IEND',b''))

