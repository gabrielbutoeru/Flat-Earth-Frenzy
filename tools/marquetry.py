"""Tileable packed detail map for the home shader. Blender NumPy, linear data."""
import struct,zlib
import numpy as np

def make(path):
    n=512
    rng=np.random.default_rng(411)
    v,u=np.mgrid[:n,:n]/n
    def noise(h,w):
        p=rng.standard_normal((h,w))
        i,j=(v*h).astype(int),(u*w).astype(int)
        x,y=u*w-j,v*h-i
        x,y=x*x*(3-2*x),y*y*(3-2*y)
        a=p[i,j]*(1-x)+p[i,(j+1)%w]*x
        b=p[(i+1)%h,j]*(1-x)+p[(i+1)%h,(j+1)%w]*x
        return (a*(1-y)+b*y)
    # Quarter-sawn grain, a few dark pores and the curved rings around small knots.
    bend=.008*noise(7,3)+.003*noise(15,6)
    for x,y in [(.28,.183),(.716,.696),(.492,.941)]:
        bend+=.025*np.exp(-((u-x)**2*112+(v-y)**2*1127))
    grain=np.sin(2*np.pi*39*(v+bend))
    red=.54+.071*noise(41,3)+.051*noise(155,12)+.034*noise(248,34)+.079*grain-.123*np.maximum(0,grain)**8
    green=.5+.103*noise(4,4)+.093*noise(12,12)+.057*noise(38,38)+.042*noise(107,107)+.071*noise(n,n)
    blue=.51+.105*np.sin(2*np.pi*u*99)*np.sin(2*np.pi*v*99)+.103*noise(n,n)
    arr=np.uint8(np.clip(np.stack((red,green,blue),axis=-1)*255,0,255))
    def chunk(t,x):return struct.pack('>I',len(x))+t+x+struct.pack('>I',zlib.crc32(t+x))
    raw=b''.join(b'\0'+row.tobytes() for row in arr)
    path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>2I5B',n,n,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(raw,8))+chunk(b'IEND',b''))
