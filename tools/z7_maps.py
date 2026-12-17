"""Original equirectangular print and repeatable oak / enamel microdetail."""
import numpy as np
import struct,zlib

def write(path,pixels):
    h,w,_=pixels.shape
    def chunk(t,x):
        return struct.pack('>I',len(x))+t+x+struct.pack('>I',zlib.crc32(t+x))
    data=b''.join(b'\0'+row.tobytes() for row in pixels.astype('uint8'))
    path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>2I5B',w,h,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(data,8))+chunk(b'IEND',b''))

def make(folder):
    rng=np.random.default_rng(746)
    y,x=np.mgrid[0:512,0:512]/512*2*np.pi
    warp=np.sin(3*x+np.cos(y))*.48+np.sin(2*y+x)*.58+np.cos(8*y-2*x)*.28
    waves=y*65+np.sin(y*11)*2+warp*5
    grain=127+25*np.cos(y*14+warp)+24*np.sin(waves)+13*np.cos(waves*2)+rng.normal(0,8,x.shape)
    soft=128+np.sin(x*4+y*7)*11+np.sin(x*53-y*22)*4+np.sin(y*6+warp)*17+rng.normal(0,14,x.shape)
    fine=128+rng.normal(0,36,x.shape)
    write(folder/'Z7Grain.png',np.dstack((grain,soft,fine)).clip(0,255))
    y,x=np.mgrid[0:512,0:1024]
    lat=90-y*180/512
    lon=x*360/1024-180
    a,b=np.radians(lon),np.radians(lat)
    u=lon+1.6*np.cos(21*a+9*b)+.8*np.sin(29*b)+.4*np.sin(117*b+a)
    v=lat+1.54*np.sin(22*a-7*b)+.76*np.sin(51*a+b*2)+.32*np.cos(115*a)
    land=np.zeros(x.shape,dtype=bool)
    # Simplified shapes drawn in angular coordinates.
    for p in [
        [(-168,65),(-144,71),(-117,67),(-86,76),(-60,66),(-78,59),(-52,49),(-77,38),(-85,25),(-99,21),(-82,9),(-84,6),(-106,17),(-125,42),(-131,55),(-166,54)],
        [(-78,9),(-63,11),(-49,1),(-34,-6),(-47,-25),(-68,-54),(-74,-41),(-74,-20),(-82,-6)],
        [(-51,83),(-24,80),(-27,65),(-49,60),(-64,73)],
        [(-16,14),(-6,35),(11,36),(29,31),(42,13),(51,11),(42,-2),(36,-23),(24,-34),(15,-28),(8,1),(-10,6)],
        [(-9,38),(-6,48),(10,56),(13,68),(28,72),(44,60),(88,76),(159,69),(176,60),(144,49),(137,38),(121,30),(109,12),(104,3),(90,21),(78,7),(66,23),(52,28),(51,16),(40,20),(35,35),(22,39),(19,45),(8,44),(-2,36)],
        [(112,-23),(123,-15),(138,-12),(146,-19),(154,-28),(145,-39),(132,-32),(115,-35)],
        [(-9,50),(-5,59),(1,54),(1,50)],[(48,-13),(50,-20),(45,-26),(44,-17)],
        [(131,31),(144,45),(143,36),(137,32)],[(95,6),(117,-6),(133,-5),(119,5),(107,0)],
        [(130,-2),(146,-4),(149,-10),(133,-7)],[(166,-46),(179,-37),(175,-43)]]:
        inside=np.zeros_like(land)
        for (c,d),(e,f) in zip(p,p[1:]+p[:1]):
            if d!=f: inside ^= ((d>v)!=(f>v)) & (u<(e-c)*(v-d)/(f-d)+c)
        land|=inside
    sea=np.array([35,141,184])+np.cos(b)[...,None]*[10,28,21]
    rgb=np.where(land[...,None],np.array([105,181,99])+(np.cos(b*5)+np.sin(a*4+b*9))[...,None]*[18,12,4],sea)
    edge=land!=np.roll(land,1,axis=0)
    edge|=land!=np.roll(land,1,axis=1)
    rgb[edge]=[240,228,151]
    rgb[(v<-68)|(v>79)]=[235,241,207]
    rgb[(np.abs((lon+10)%20-10)<.24)|(np.abs((lat+10)%20-10)<.24)]+=18
    rgb[np.abs(lat)<.54]=[251,195,94]
    write(folder/'Z7Atlas.png',(rgb+rng.normal(0,2.1,lat.shape)[...,None]).clip(0,255))
