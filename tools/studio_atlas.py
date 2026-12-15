"""Small shared surface atlas for the props, authored in sRGB. Run via Blender."""
import numpy as np
import struct,zlib
from math import pi

def paint_studio(path):
    n=504
    v,u=np.mgrid[0:1:complex(n),0:1:complex(n)]
    x,y=u*2-1,v*2-1
    r=np.hypot(x,y)
    rng=np.random.default_rng(550)
    def noise(w,h):
        t=rng.standard_normal((h+1,w+1))
        i=np.minimum((u*w).astype(int),w-1)
        j=np.minimum((v*h).astype(int),h-1)
        a,b=u*w-i,v*h-j
        a=a*a*(3-2*a)
        b=b*b*(3-2*b)
        return (t[j,i]*(1-a)+t[j,i+1]*a)*(1-b)+(t[j+1,i]*(1-a)+t[j+1,i+1]*a)*b
    body=noise(5,5)
    marbling=body*.6+noise(17,17)*.32+noise(43,43)*.13+noise(128,128)*.09
    grit=rng.standard_normal(x.shape)
    tiles=[]
    def add(luma,tint=(1,1,1)):
        tile=np.clip(luma[:,:,None]*tint,0,255).astype('uint8')
        tiles.append(np.pad(tile,((4,4),(4,4),(0,0)),'edge'))
    # Brushed enamel, gold leaf and sandstone
    edge=np.maximum(abs(x),abs(y))
    add(236+7*noise(4,240)+grit*3-13*edge**5+20*(edge>.973),(.96,.985,1))
    add(226+marbling*14+grit*4+noise(2,170)*5+31*np.cos(8*x+7*y)+22*np.cos(14*x+12*y)**16,(1.08,1,.9))
    grain=np.sin(45*y+2*body+np.sin(4*x)*3)
    pits=30*(noise(112,112)>1.67)+47*(grit>2.45)
    add(232+12*marbling+8*grain+grit*6-pits-22*edge**6,(1,.965,.923))
    # Turquoise stone with pale mineral veins
    veins=abs(np.sin(8*x+5*y+marbling*4))
    add(212+18*marbling+3*grit+38*np.exp(-veins*18)+9*noise(9,12),(.9,1,1))
    # Palm midrib and feathering. Leaves have explicit longitudinal coordinates.
    veins=np.sin((y-.34*abs(x))*49+np.sin(x*5))
    add(230+11*veins+9*marbling+grit*3-28*abs(x)+42*np.exp(-abs(x)*43)-18*y,(.98,1,.916))
    # Embossed stone frieze with a stepped diamond pattern
    d=(np.floor(abs(x)*8)+np.floor(abs(y)*8))%6
    add(216+16*marbling+7*grit-74*(d==2)+36*(d==3)-37*(edge>.87)+63*(edge>.944),(1,.95,.825))
    # Lacquered wood, optical glass
    add(210+noise(7,3)*18+grit*4+14*np.sin(36*x+marbling*8)+16*noise(220,3),(1,.94,.86))
    add(212-63*r+42*(np.cos(8*(x+y))>.63)+46*(np.cos(8*(x+y))>.97)+13*np.cos(20*r),(.83,.96,1.14))
    def chunk(tag,data):
        return struct.pack('>I',len(data))+tag+data+struct.pack('>I',zlib.crc32(tag+data))
    img=np.vstack([np.hstack(tiles[:4]),np.hstack(tiles[4:])])
    data=b''.join(b'\0'+row.tobytes() for row in img)
    hdr=struct.pack('>IIBBBBB',2048,1024,8,2,0,0,0)
    path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',hdr)+chunk(b'IDAT',zlib.compress(data,8))+chunk(b'IEND',b''))

def studio_uv(mesh,colors,leaf_uv,name):
    layer=mesh.uv_layers.new(name='Atlas')
    for poly,c in zip(mesh.polygons,colors):
        axis=max(range(3),key=lambda j:abs(poly.normal[j]))
        ax,ay=[j for j in range(3) if j!=axis]
        pts=[mesh.vertices[j].co for j in poly.vertices]
        x0=min(v[ax] for v in pts);y0=min(v[ay] for v in pts)
        dx=max(1e-6,max(v[ax] for v in pts)-x0);dy=max(1e-6,max(v[ay] for v in pts)-y0)
        if poly.vertices[0] in leaf_uv:idx=4
        elif c in ['d79a45','ffe5a0','ffbc25','e39922','ffd151','f6a125','f9c163','b75b25']:idx=1
        elif c in ['b97645','e0a163','884432','d39c71','6c453c','96624a']:idx=2
        elif c in ['008c80','14bcb6','186057','00978e','145558']:idx=3
        elif c=='bc854c':idx=5
        elif c in ['644230','8e573b','ab7348']:idx=6
        elif c in ['10609f','85eaff']:idx=7
        else:idx=0
        for loop,j in zip(poly.loop_indices,poly.vertices):
            p=mesh.vertices[j].co
            if idx==4:u,t=leaf_uv[j]
            elif len(pts)>4 or idx==5:
                u,t=(p[ax]-x0)/dx,(p[ay]-y0)/dy
            else:
                u=.5+.485*np.tanh(p[ax]*.64)
                t=.5+.485*np.tanh((p[ay]-1)*.52)
            layer.data[loop].uv=((idx%4+.009+.982*u)/4,(1-idx//4+.009+.982*t)/2)
    leaf_uv.clear()
