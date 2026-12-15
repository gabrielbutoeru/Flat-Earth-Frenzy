"""Generate the shared albedo atlas with Blender's bundled NumPy, without add-ons."""
import numpy as np
from math import pi
import struct, zlib

SIZE, BORDER = 1024, 20
TILES = ['powder','landing','ice','basalt','deck','canopy','bands','enamel']


def paint(path):
    rng = np.random.default_rng(42)
    n = SIZE - 2*BORDER
    y,x = np.mgrid[-1:1:complex(n), -1:1:complex(n)]
    r = np.hypot(x,y)
    a = np.arctan2(y,x)
    tiles = []
    def fill(color):
        return np.full((n,n,3), color, dtype=float)
    def mark(mask, color, alpha=1):
        art[mask] = art[mask]*(1-alpha) + np.array(color)*alpha
    def store():
        rgb = np.clip(art,0,255).astype('uint8')
        tiles.append(np.pad(rgb, ((BORDER,BORDER),(BORDER,BORDER),(0,0)), 'edge'))
    def grain(amt):
        return rng.normal(0,amt,(n,n,1))
    # Wind-smoothed drifts with patches of little diamond crystals.
    art = fill((247,252,255)) + grain(3)
    wave = y + .11*np.sin(x*5+.9) + .065*np.cos(x*7+y*6) + .032*np.sin(y*18+x*5)
    art -= (1+np.cos(wave*13))[...,None]*[5,2,.4]
    mark(np.cos(wave*13)>.55,(183,226,255),.17)
    edge = np.maximum(abs(x),abs(y)) + .025*np.sin(23*x+11*y)*np.sin(15*y)
    mark(edge>.85,(170,216,253),.44)
    mark(edge>.925,(141,198,248),.38)
    for k in range(5):
        cx,cy=[(-.73,.47),(.75,.13),(.55,-.77),(-.39,-.66),(.09,.8)][k]
        dx,dy=x-cx,y-cy
        angle=(np.arctan2(dy,dx)+pi/6)%(pi/3)-pi/6
        length=np.hypot(dx,dy)/(.085+.01*k)
        j=length*np.cos(angle)
        w=length*np.abs(np.sin(angle))
        flake=((w<.035)&(length<1))|((abs(j-w-.47)<.045)&(w<.23))|((abs(j-w-.71)<.054)&(w<.16))
        mark(flake,(116,191,244),.68)
    mark(np.cos(wave*13)>.97,(255,255,255),.83)
    for i in range(84):
        cx,cy = rng.uniform(-1,1,2)
        s = rng.uniform(.006,.033)
        mark(((x-cx)/(1.65*s))**2+((y-cy)/(.63*s))**2<1,(150,201,246),.56)
        mark(((x-cx)/(1.44*s))**2+((y-cy+.006)/(.52*s))**2<1,(210,239,255),.77)
    for i in range(24):
        cx,cy = rng.uniform(-.94,.94,2)
        s = rng.uniform(.017,.048)
        d = np.sqrt(abs(x-cx)) + np.sqrt(abs(y-cy)*.8)
        mark(d<np.sqrt(s*1.35),(131,197,245),.85)
        mark(d<np.sqrt(s*.73),(255,255,255))
    store()
    # Orbital pad. Recessed honeycomb, interrupted rails and alignment ticks.
    art = fill((255,244,218))+grain(1.7)
    u,v=x/.166,y/.166
    hx,hy = abs((u+.5)%1-.5),abs((v+.866025)%1.73205-.866025)
    seam = np.minimum(.5-hx,.5-.5*hx-.866025*hy)
    seam = np.maximum(seam,np.minimum(hx,.5*hx+.866025*hy-.5))
    mark(seam<.016,(195,114,80),.47)
    mark((seam>=.016)&(seam<.034),(255,255,250),.8)
    mark(r>.87,(239,168,108),.6)
    mark((abs(r-.876)<.015)|(abs(r-.812)<.006),(145,79,80),.8)
    mark((abs(r-.849)<.017)&(np.cos(8*a)>.15),(255,255,255))
    mark((abs(r-.76)<.029)&(np.cos(48*a)>.87),(180,97,47))
    mark((r>.91)&(r<.961)&(np.cos(28*a-8*r)>0),(149,78,64),.8)
    mark(abs(r-.306)<.009,(218,137,86))
    mark((abs(r-.342)<.012)&(np.sin(3*a)>.12),(218,137,86))
    mark(abs(np.hypot(.7*x+.7*y,2.4*(x-y))-.32)<.029,(208,122,77))
    mark(r<.138,(221,144,82))
    for k in range(12):
        d=np.hypot(x-.625*np.cos(k*pi/6),y-.625*np.sin(k*pi/6))
        mark(d<.032,(255,255,244))
        mark(d<.026,(153,102,97))
        mark(d<.018,(245,195,161))
    mark((r>.52)&(r<.527)&(np.sin(a*4)>.3),(216,141,108))
    mark((r>.56)&(r<.59)&(np.cos(a*8)>.97),(255,255,255))
    store()
    # Glacial facets and strata.
    art=fill((201,232,253))+grain(1.8)
    vein = np.sin(11*y+3*x+.6*np.cos(5*x+6*y))
    mark(vein>.5,(116,197,251),.62)
    mark(vein>.84,(233,255,255),.73)
    mark(((x+y*.48)%1)<.145,(254,255,255),.56)
    mark(((x+y*.48)%1)<.026,(254,255,255))
    mark(((x-y*.18)%.48)<.087,(139,225,249),.38)
    for i in range(48):
        cx,cy=rng.uniform(-1,1,2)
        mark(abs(x-cx)+abs(y-cy)*.6<rng.uniform(.006,.039),(255,255,255),.83)
    store()
    art=fill((207,197,236))+grain(3)
    strata=y+.16*np.cos(3*x)+.07*np.sin(8*x+4*y)
    mark((strata%.58)<.085,(152,121,199))
    mark((strata%.58)<.014,(251,216,255))
    for i in range(52):
        cx,cy=rng.uniform(-1,1,2)
        d=np.hypot(x-cx,(y-cy)*1.6)
        s=rng.uniform(.012,.065)
        mark(d<s,(255,231,255))
        mark(np.hypot(x-cx,(y-cy+.014)*1.6)<s,(139,113,179))
    store()
    # Bridge decking with a recessed inspection panel and bolted edges.
    art=fill((239,244,252))+grain(2)
    u,v=abs(x),abs(y)
    mark((u>.81)|(v>.83),(151,175,207))
    mark((u>.825)|(v>.88),(207,224,242))
    mark((u>.65)&(u<.72)&(v<.55)&((y+x*2)%.37<.19),(146,164,203))
    mark((u<.54)&(v>.58)&(v<.635),(164,190,224))
    mark(np.hypot((u-.868)*5,v-.53)<.137,(88,113,161))
    mark(np.hypot((u-.868)*5,v-.53)<.088,(255,255,255))
    store()
    art=fill((118,182,239)) + y[...,None]*[-38,-44,-14]
    mark((x+.48*y)%.95<.23,(239,255,255),.6)
    mark((x+.48*y)%.95<.047,(255,255,255))
    mark((u>.94)|(v>.93),(68,101,175))
    store()
    # Equirectangular cloud belts. Wrap longitude and twist the flow around eddies.
    lon=x*pi
    lat=y.copy()
    for cx,cy,s in [(-1.68,.17,.22),(1.6,-.18,.24),(.22,.45,.12),(-.4,-.54,.13),(2.47,.38,.16)]:
        u,v=(lon-cx)*.48,lat-cy
        d=(u*u+v*v)/(s*s)
        angle=4.2*np.exp(-1.8*d)
        lon+=(u*(np.cos(angle)-1)-v*np.sin(angle))/.48
        lat+=v*(np.cos(angle)-1)+u*np.sin(angle)
    t=lat+.028*np.cos(lon*4+lat*16)+.012*np.sin(lon*9-lat*9)
    for i in [17,31,56,95]:
        t+=.11/i*np.sin(lon*i+14*t+np.sin(i*t*3))
    ribbons=np.sin(t*35)+.56*np.cos(t*78)+.27*np.cos(t*215)+.1*np.cos(t*432)
    art=fill((218,200,226))+ribbons[...,None]*[28,43,27]
    art+=np.sin(8*t)[...,None]*[8,12,22]
    mark(ribbons>1.17,(255,255,255),.73)
    store()
    art=fill((253,254,255))+grain(1.4)
    art-=(y+1)[...,None]*[9,7,5]
    art-=(np.sin(x*95+np.sin(y*18))*np.cos(y*112))[...,None]*[2,2,2]
    mark((u>.955)|(v>.946),(199,201,225),.56)
    mark((u>.98)|(v>.975),(255,255,255))
    store()
    atlas=np.vstack((np.hstack(tiles[:4]),np.hstack(tiles[4:])))
    def chunk(tag, data):
        return struct.pack('>I',len(data))+tag+data+struct.pack('>I',zlib.crc32(tag+data))
    header=struct.pack('>IIBBBBB',4*SIZE,2*SIZE,8,2,0,0,0)
    scanlines=b''.join(b'\x00'+row.tobytes() for row in atlas)
    path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',header)+chunk(b'IDAT',zlib.compress(scanlines,8))+chunk(b'IEND',b''))

