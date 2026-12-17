"""Muted satin grain, wood, brushed metal and fabric swatches with padded UVs."""
import struct,zlib
import numpy as np
CELL,PAD=256,12
SWATCHES=dict(zip("ink navy aqua mint butter gold brass birch cream coral rose foil silver sky wool cocoa".split(),
    "18283D 375269 087C82 5AE9CE FFC457 F09B28 CB7439 E7BA88 FFF1CB D0473D FF7851 A2B9D2 D7F7FA 98CFDE EFDEBD 9D6445".split()))
def make(path):
    rng=np.random.default_rng(413)
    n=CELL-2*PAD
    u,v=np.meshgrid(np.linspace(0,1,n),np.linspace(0,1,n))
    atlas=np.empty((CELL*4,CELL*4,3),dtype=np.uint8)
    for i,(name,code) in enumerate(SWATCHES.items()):
        col=np.array(list(bytes.fromhex(code)),dtype=float)
        f=.992+.035*np.cos(v*np.pi)+rng.normal(0,.009,u.shape)
        if name in ('aqua','rose','coral','wool'):
            f+=.029*np.sin(v*355)*np.cos(u*466)+.031*np.cos(u*18+v*11)
        if name=='navy':f+=rng.normal(0,.039,u.shape)+.029*np.sin(v*41+np.sin(u*19))
        if name in ('birch','cocoa'):
            wave=v*123+1.12*np.cos(v*15+u*7.2)+.32*np.sin(v*37+u*13)
            f+=.033*np.cos(wave)+.011*np.sin(wave*2.7)+.031*np.sin(v*25+u*3)
        if name in ('brass','silver','foil'):
            f+=.147*np.sin(u*19+v*.78)+.054*np.cos(u*42)-.16*(u<.187)
            f+=.328*np.exp(-((u-.621)*23)**2)
            f+=rng.normal(0,.016,(1,n))
        if name in ('cream','wool','aqua','coral','rose'):
            thread=np.sin(u*264+v*6)*np.cos(v*253+u*7)
            f+=thread*.049+.016*np.sin(23*u-17*v)
        if name in ('cocoa','birch'):
            ring=np.hypot((u-.29)*.7,(v-.55)*1.58)
            f+=np.sin(97*ring+u*13)*.062*np.exp(-9*ring)+.025*np.sin(183*v+np.cos(u*7))
        if name=='sky':
            f+=.14*np.cos(5*v)+.19*np.exp(-((u+.58*v-.62)*9)**2)-.14
        if name=='ink':
            f+=.14*np.sin(17*u+v*9)+.09*np.cos(14*v)
        patch=np.clip(f[...,None]*col,0,255).astype('uint8')
        j,k=divmod(i,4)
        atlas[j*CELL:(j+1)*CELL,k*CELL:(k+1)*CELL]=np.pad(patch,((PAD,PAD),(PAD,PAD),(0,0)),mode='edge')
    def chunk(t,x):return struct.pack('>I',len(x))+t+x+struct.pack('>I',zlib.crc32(t+x))
    raw=b''.join(bytes([0])+row.tobytes() for row in atlas)
    path.write_bytes(bytes.fromhex("89504e470d0a1a0a")+chunk(b'IHDR',struct.pack('>2I5B',CELL*4,CELL*4,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(raw,8))+chunk(b'IEND',b''))
