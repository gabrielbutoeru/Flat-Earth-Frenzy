"""Blender 4.4 --background --factory-startup --python foundry.py -- <project root>
Build the foundry kit. Coordinates in metres, upright Y, front +Z, origin at grade.
"""
import bpy, sys, random, json, math
from math import sin,cos,pi,tau,atan2,hypot
from mathutils import Vector,Euler
from pathlib import Path
sys.dont_write_bytecode=True
sys.path.insert(0,str(Path(__file__).parent))
from foundry_atlas import SWATCHES,CELL,PAD,make
base=Path(sys.argv[sys.argv.index('--')+1]).resolve()
folder=base/'assets'/'foundry'
src=base/'tools'/'blender_sources'
for d in (src,folder):d.mkdir(parents=True,exist_ok=True)
(src/'.gdignore').touch()
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
atlas=folder/'Foundry.png'
make(atlas)
tex=bpy.data.images.load(str(atlas))
mat=bpy.data.materials.new('Foundry')
mat.use_nodes=True
mat.use_backface_culling=True
nodes=mat.node_tree.nodes
bs=nodes.get('Principled BSDF')
bs.inputs['Roughness'].default_value=.84
image=nodes.new('ShaderNodeTexImage')
image.image=tex
image.location=(-400,250)
mat.node_tree.links.new(image.outputs['Color'],bs.inputs['Base Color'])
rng=random.Random(1937)
verts=[]; faces=[]; coords=[]; smooth=set(); objects=[]
def vertex(pt):
    x,y,z=pt
    verts.append((x,-z,y))
    return len(verts)-1
def face(indices,c,uv=None,soft=False):
    if soft:smooth.add(len(faces))
    faces.append(indices)
    if uv is None:
        uv=[(0,0),(0,1),(1,1),(1,0)] if len(indices)==4 else [(0.5+.45*cos(i*tau/len(indices)),.5+.45*sin(i*tau/len(indices))) for i in range(len(indices))]
    tile=list(SWATCHES).index(c)
    edge=(PAD+1)/CELL
    coords.extend([((tile%8+edge+u*(1-2*edge))/8,(7-tile//8+edge+v*(1-2*edge))/8) for u,v in uv])
def bake_light(mesh):
    # Sparse hemisphere visibility at mesh vertices. No lightmaps / runtime SSAO.
    from mathutils.bvhtree import BVHTree
    tree=BVHTree.FromPolygons(verts,faces)
    colors=mesh.color_attributes.new(name="Contact",type="BYTE_COLOR",domain="POINT")
    samples=28
    dirs=[]
    for i in range(samples):
        z=1-(i+.5)*2/samples
        r=(1-z*z)**.5
        dirs.append(Vector((r*cos(2.4*i),r*sin(2.4*i),z)))
    for v in mesh.vertices:
        normal=v.normal
        start=v.co+normal*.026
        occ=0.
        for ray in dirs:
            direction=ray if normal.dot(ray)>0 else -ray
            dist=tree.ray_cast(start,direction,1.42)[3]
            if dist!=None:occ+=1-dist/1.42
        a=min(.64,occ*1.03/samples+.08*max(0.,-normal.z))
        t=max(0,min(1,(v.co.z-2.17)/5.2))
        rgb=(1-a,1-.94*a,1-.72*a)
        if mesh.name in ('oak','maple','fir') and v.co.z>1:
            low=(.58,.37,.52) if mesh.name=='maple' else (.27,.51,.68)
            rgb=tuple(k*(l+(1-l)*t**.8) for l,k in zip(low,rgb))
        colors.data[v.index].color=(*rgb,1)
def finish(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.materials.append(mat)
    mesh.update()
    layer=mesh.uv_layers.new(name='Atlas')
    assert len(coords)==len(layer.data)
    for i,uv in enumerate(coords):layer.data[i].uv=uv
    for i in smooth:mesh.polygons[i].use_smooth=True
    bake_light(mesh)
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active=obj
    bpy.ops.export_scene.gltf(filepath=str(folder/(name+'.gltf')),export_format='GLTF_SEPARATE',
        use_selection=True,export_yup=True,export_texcoords=True,export_normals=True,export_materials='EXPORT',
        export_vertex_color='ACTIVE',export_animations=False,export_cameras=False,export_lights=False,export_image_format='AUTO')
    path=folder/(name+'.gltf')
    js=json.loads(path.read_text())
    assert len(js['meshes'])==1 and js['images'][0]['uri']==atlas.name
    js['asset']['extras'] = {'bakedOcclusion':'COLOR_0', 'atlasPixels':8*CELL}
    path.write_text(json.dumps(js,indent=2),encoding='utf8')
    print('MODEL',name,len(mesh.loop_triangles))
    objects.append(obj)
    verts.clear();faces.clear();coords.clear();smooth.clear()
zero=(0,0,0)
def box(pt,d,c,rot=zero,bevel=0,roof=False):
    mx=Euler(rot).to_matrix()
    x,y,z=[s*.5 for s in d]
    h=min(x*.7,y*.7,z*.7,bevel)
    rings=[]
    for height,cut in ([(-y,h),(-y+h,0),(y-h,0),(y,h)] if h else [(-y,0),(y,0)]):
        a,b=x-cut,z-cut
        row=[vertex(Vector(pt)+mx@Vector((i*a,height,j*b))) for i,j in [(1,1),(-1,1),(-1,-1),(1,-1)]]
        if rings:
            prev=rings[-1]
            for i in range(4):
                face((prev[i-1],row[i-1],row[i],prev[i]),c,[(0,0),(1,0),(1,1),(0,1)] if y>x and c in ('cedar','oak','white','pine','bark') else None)
        rings.append(row)
    face(rings[0],c)
    face(rings[-1][::-1],c,[(0,0),(1,0),(1,1),(0,1)] if not roof else [(0,1),(0,0),(1,0),(1,1)])
def lathe(pt,sections,c,n=10,rot=zero,round=True,ripple=0):
    mx=Euler(rot).to_matrix()
    rows=[]
    for j,(y,a,b) in enumerate(sections):
        row=[]
        for i in range(n):
            angle=tau*i/n
            f=1+ripple*(sin(angle*3+j*.58)+.48*cos(angle*5-j))
            row.append(vertex(Vector(pt)+mx@Vector((f*a*cos(angle),y,f*b*sin(angle)))))
        if rows:
            old=rows[-1]
            v0=(j-1)/(len(sections)-1);v1=j/(len(sections)-1)
            for i in range(n):
                u0=i/n; u1=(i+1)/n
                face((old[i-1],row[i-1],row[i],old[i]),c,[(u0,v0),(u0,v1),(u1,v1),(u1,v0)],round)
        rows.append(row)
    face(rows[0],c)
    face(rows[-1][::-1],c)
def cyl(pt,a,b,h,c,n=10,rot=zero):
    lathe(pt,[(-h*.5,a,a),(h*.5,b,b)],c,n,rot)
def link(p,q,r,c,end=None,n=7):
    a=Vector(p);b=Vector(q);v=b-a
    cyl((a+b)*.5,r,r if end is None else end,v.length,c,n,v.to_track_quat('Y','Z').to_euler())
def orb(pt,scale,c,n=10,rot=zero,ripple=0,m=6):
    x,y,z=scale
    lathe(pt,[(y*sin(a),x*cos(a),z*cos(a)) for a in [(i/m-.5)*3.01 for i in range(m+1)]],c,n,rot,True,ripple)
def panel(x,y,z,w,h,d,c,edge=.028):
    box((x,y,z),(w,h,d),c,bevel=edge)
def frame(x,y,z,w,h,c='glass',shutters=False):
    panel(x,y,z,w+.19,h+.22,.15,'blue')
    panel(x,y,z+.08,w+.1,h+.12,.13,'white')
    panel(x,y,z+.16,w-.13,h-.12,.04,c,0)
    panel(x,y,z+.2,.063,h,.08,'latte',0)
    panel(x,y+.13*h,z+.2,w,.066,.08,'latte',0)
    panel(x,y-h*.5-.09,z+.12,w+.31,.145,.38,'white')
    if shutters:
        for i in [-1,1]:
            panel(x+i*(w*.5+.26),y,z+.015,.36,h,.13,'aqua')
            for j in [-1,1]:panel(x+i*(w*.5+.26),y+h*j*.31,z+.1,.33,.06,.06,'blue',0)
def blossom(x,y,z,c,s=1):
    for j in range(5):
        a=j*tau/5
        orb((x+.10*s*cos(a),y+.1*s*sin(a),z),(.075*s,.103*s,.052*s),c,5,(0,0,a-pi/2),m=3)
    cyl((x,y,z+.049*s),.077*s,.055*s,.09*s,'lemon',7,(pi/2,0,0))
def planter(x,y,z,w=1.5):
    panel(x,y,z,w,.29,.43,'cedar')
    panel(x,y+.105,z,w+.09,.096,.5,'pine')
    for j in range(5):
        xx=x+(j-2)*w*.17
        orb((xx,y+.2,z),(.23,.18,.26),'leaf' if j%2 else 'fern',6,m=3)
        if j%2==0:blossom(xx,y+.275,z+.21,'poppy' if j else 'petal',.75)
def door(x,y,z,color='berry'):
    panel(x,y+1.27,z,1.76,2.69,.2,'blue')
    panel(x,y+1.27,z+.11,1.62,2.61,.14,'white')
    panel(x,y+1.21,z+.19,1.39,2.45,.12,color)
    for dx in [-.31,.31]:
        panel(x+dx,y+.58,z+.258,.49,.79,.07,'pine')
        panel(x+dx,y+.58,z+.303,.394,.69,.07,color)
    panel(x,y+1.75,z+.28,1.1,.94,.06,'latte')
    panel(x,y+1.75,z+.32,.94,.79,.03,'lamp',0)
    for dx in [-.16,.16]:panel(x+dx,y+1.75,z+.35,.045,.85,.04,'white',0)
    orb((x+.51,y+1.06,z+.35),(.111,.111,.11),'lemon',8,m=4)
    for j in range(3):panel(x,y-.07-j*.12,z+.39+j*.215,2.18+.23*j,.17,.93,'paving')
def gable(x,z,w,d,y,h,wall,roof,details=True):
    # Closed front and back, overhanging two-sided pitch and painted fascia.
    for sign in [-1,1]:
        a=vertex((x-w/2,y,z+sign*d/2)); b=vertex((x+w/2,y,z+sign*d/2)); c=vertex((x,y+h,z+sign*d/2))
        face([a,b,c] if sign==1 else [b,a,c],wall,[(0,0),(1,0),(.5,1)])
        ang=atan2(h,w/2)
        slope=hypot(w/2,h)+.59
        middle=(slope-.25)*.5
        px=x+sign*middle*cos(ang)
        py=y+h-middle*sin(ang)
        rot=(0,0,-sign*ang)
        box((px,py,z),(slope,.25,d+.88),roof,rot,.042,True)
        box((px,py-.085,z+d/2+.456),(slope,.26,.18),'white',rot,.034)
        box((px,py-.235,z+d/2+.349),(slope,.11,.14),'blue',rot)
        if details:
            panel(x+sign*(w/2+.32),y-.23,z,.19,.24,d+.92,'blue')
            panel(x+sign*(w/2+.27),y-.06,z,.17,.13,d+.92,'white')
    panel(x,y+h+.07,z,.26,.21,d+1,roof)
def rooflight(x,y,z):
    for rad,depth,c in [(.65,0,'blue'),(.56,.1,'white'),(.44,.16,'lamp')]:
        cyl((x,y,z+depth),rad,rad,.15,c,24,(pi/2,0,0))
    panel(x,y,z+.252,.065,.91,.042,'white',0)
    panel(x,y,z+.252,.91,.065,.042,'white',0)
def chimney(x,y,z):
    panel(x,y,z,1.04,3.8,.98,'brick')
    panel(x,y+1.8,z,1.24,.23,1.22,'latte')
    panel(x,y+1.98,z,1.08,.14,1,'pine')
    for side in (-.24,.24):cyl((x+side,y+2.18,z),.17,.155,.39,'clay',10)
def antenna(x,y,z):
    cyl((x,y+.83,z),.045,.04,2.4,'steel')
    for i in range(4):
        link((x-.86+i*.093,y+.91+.31*i,z),(x+.86-i*.093,y+.91+.31*i,z),.032,'dark')
    orb((x,y+2.05,z),(.106,.106,.106),'red',8,m=4)
def porch(x,y,z,w):
    panel(x,y,z+.61,w,.29,1.8,'cedar')
    panel(x,y+2.97,z+.61,w+.46,.26,2.08,'blue')
    box((x,y+3.26,z+.61),(w+.53,.25,2.26),'indigo',(.205,0,0),.04)
    panel(x,y+2.97,z+1.63,w+.58,.18,.17,'white')
    for i in [-1,1]:
        for dx in [1.32,w/2-.22]:
            a=x+i*dx
            panel(a,y+1.5,z+1.29,.21,2.96,.21,'white')
            panel(a,y+.41,z+1.29,.31,.76,.31,'blue')
            panel(a,y+.78,z+1.29,.38,.1,.38,'latte')
            box((a-i*.29,y+2.6,z+1.29),(.94,.12,.17),'white',(0,0,-i*pi/4))
        span=w/2-1.54
        panel(x+i*(1.32+span/2),y+1.02,z+1.29,span,.12,.22,'latte')
        for j in range(1,6):panel(x+i*(1.32+span*j/6),y+.58,z+1.29,.07,.87,.084,'white',0)
        panel(x+i*.99,y+2,z+.23,.196,.38,.24,'lamp')
        cyl((x+i*.99,y+2.28,z+.23),.205,.07,.18,'dark',6)
# A single continuous skin per crown. Raised, folded leaf sprays follow the
# surface normal. There are no little balls laid inside a larger one.
def skin(p,t,fir=False):
    a=p*2*pi
    if fir:
        w=(1-t)**.74
        tier=4.5*t+.044*sin(a*7)+.035*sin(a*11+4*t)
        r=.038+2.03*w*(.83+.18*cos(tau*tier)+.06*sin(9*a+3*t)+.06*sin(4*a-7*t))
        return Vector((r*cos(a),.97+t*6.66+.097*w*sin(6*a+8*t),r*sin(a)))
    phi=(t-.5)*3.096
    r=cos(phi)
    q=1+.101*sin(5*a+2*phi)*r+.05*cos(9*a-phi*3)*r+.062*sin(6*phi+2*sin(3*a)*r)+.038*sin(12*phi+sin(a*8)*r*3)
    return Vector((3.02*r*cos(a)*q+.29*t,4.96+2.71*sin(phi)*q+.14*r*cos(3*a),2.71*r*sin(a)*q))

def spray(center,norm,up,length,c,wide=.37):
    side=norm.cross(up).normalized()
    tip=center+up*length+norm*.098
    mid=center+up*length*.46+norm*.119
    a,b,c1,d,e=[vertex(pt) for pt in [center,mid+side*length*wide-norm*.075,tip,mid-side*length*wide-norm*.075,mid]]
    face((a,e,c1,b),c,[(.5,0),(.5,.46),(.5,1),(0,.48)],True)
    face((a,d,c1,e),c,[(.5,0),(1,.48),(.5,1),(.5,.46)],True)

def tree(name,paint):
    fir=name=='fir'
    lathe(zero,[(-.22,.81,.76),(.16,.56,.52),(.67,.365,.36),(1.72,.274,.261),(3.86,.16,.13)],'bark',16,ripple=.081)
    for i in range(6):
        a=tau*i/6
        link((.14*cos(a),.76,.14*sin(a)),(.96*cos(a),.009,.96*sin(a)),.236,'bark',.075,10)
        if fir:continue
        joint=(.84*cos(a),2.28+.28*sin(a*3.4),.84*sin(a))
        link((0,1.35+.35*sin(a*3),0),joint,.219,'bark',.16,12)
        for k in [-1,1]:
            link(joint,(1.59*cos(a+k*.38),3.49,1.6*sin(a+k*.38)),.155,'bark',.074,9)
    n,m=(48,44) if fir else (56,32)
    rows=[[vertex(skin(i/n,j/m,fir)) for i in range(n)] for j in range(m+1)]
    for j in range(m):
        for i in range(n):
            a=(i+1)%n
            u=i*8/n%1
            v=j*4/m%1
            face((rows[j][i],rows[j+1][i],rows[j+1][a],rows[j][a]),paint[0],[(u,v),(u,v+4/m),(u+8/n,v+4/m),(u+8/n,v)],True)
    face(rows[0],paint[0])
    face(rows[-1][::-1],paint[0])
    for i in range(158 if fir else 206):
        p=rng.random()
        t=rng.uniform(.016,.925) if fir else rng.uniform(.097,.9)
        pos=skin(p,t,fir)
        along=(skin(p+.002,t,fir)-pos).normalized()
        up=(skin(p,t+.002,fir)-pos).normalized()
        nor=up.cross(along).normalized()
        u=along.cross(nor)
        for j in [-1,0,1]:
            axis=(u*(-1 if fir else .76)+along*(j*.92+.31*cos(i))).normalized()
            spray(pos-nor*.047, nor,axis,rng.uniform(.24,.45),paint[1 if (t+rng.random()*.27)<.81 else 2],.205 if fir else .318)
    finish(name)
tree('maple',['apple','amber','lemon'])
tree('oak',['leaf','fern','light'])
tree('fir',['spruce','shade','leaf'])

# Ivy trails grow from brackets, leaving glass and doors unobstructed.
def vine(x,y,z,l):
    for i in range(l):
        x1=x+.068*cos(1.7*i)
        link((x,y,z),(x1,y-.169,z),.022,'stem',n=6)
        for k in [-1,1]:
            spray(Vector((x,y,z)),Vector((0,0,1)),Vector((k*.71,-.847,0)),rng.uniform(.219,.343),rng.choice(['leaf','fern','light']),.353)
        x=x1;y-=.163
def disc(x,y,z,r,d,col,n=16):
    cyl((x,y,z),r,r,d,col,n,(pi/2,0,0))
def lantern(x,y,z):
    panel(x,y,z,.29,.57,.15,'dark')
    cyl((x,y,z+.13),.128,.162,.331,'lamp',8)
    cyl((x,y+.224,z+.13),.227,.065,.132,'dark',8)
    cyl((x,y-.196,z+.13),.159,.176,.086,'copper',8)
    for i in [-1,1]:panel(x+i*.101,y,z+.218,.024,.337,.021,'dark')
def rivet(x,y,z):
    disc(x,y,z,.043,.039,'chrome',8)
panel(0,1.993,0,8.6,3.98,4,'sea')
gable(0,0,8.6,4,3.98,2.14,'sea','indigo')
# Lap siding and a contrasting glazed round attic vent.
for i in [-1,1]:
    panel(i*4.209,2,2,.19,4,.28,'white')
    panel(i*4.21,.23,2.04,.26,.46,.31,'brick')
for j in range(5):
    w=6.9-j*1.25
    panel(0,4.13+.311*j,2.074,w,.29,.082,'aqua')
for i,c in enumerate(['blue','copper','white','cool']):
    disc(0,4.782,2.14+.055*i,.628-.065*i,.075,c,32)
for k in [-1,1]:
    box((0,4.78,2.354),(.057,.866,.067),'white',(0,0,k*.785))
panel(-.873,1.754,2.078,5.84,3.505,.201,'blue')
for j in range(5):
    y=.368+j*.661
    panel(-.87,y,2.171,5.535,.645,.19,'white',.055)
    for i in range(4):
        x=-2.934+i*1.38
        panel(x,y,2.278,1.24,.519,.058,'oak' if j==4 else 'cedar')
        panel(x,y,2.314,1.13,.418,.061,'glass' if j==4 else 'latte')
        if j==4: panel(x,y,2.367,.045,.434,.049,'white')
    for i in [-1,1]:
        panel(-.87+i*2.519,y-.271,2.33,.306,.056,.076,'dark')
panel(-.87,3.53,2.193,6.03,.168,.455,'white')
panel(-.87,.966,2.416,.447,.084,.093,'blue')
door(3.162,.097,2.073,'berry')
for x in [-3.975,2.204]:
    lantern(x,2.52,2.207)
    link((x,3.91,2.134),(x,.169,2.134),.065,'copper',n=10)
for x in [-3.7,-3.39,-3.14,1.42,1.65,1.9,3.64,3.91]:
    vine(x,4.057,2.413,rng.randint(3,8))
for i in [-1,1]:
    box((2.29*i,5.185,2.247),(5.127,.18,.397),'white',(0,0,-.466*i))
    box((2.29*i,5.287,2.233),(5.273,.106,.483),'indigo',(0,0,-.466*i))
finish('garage')


# Machine hall: deep storage bays with flanged pipework, enamel trim and transom windows.
def pipe(x,y,z,r,h,c):
    cyl((x,y,z),r,r,h,c,18)
    for k in [-1,1]:
        cy=y+k*h*.398
        cyl((x,cy,z),r*1.221,r*1.221,.151,'blue',16)
        cyl((x,cy+.087,z),r*1.163,r*1.163,.044,'copper',16)
        for i in [-1,0,1]:
            rivet(x+i*r*.77,cy,z+r*(1.22-.31*abs(i)))
def gauge(x,y,z,r,angle):
    for i,c in enumerate(['dark','copper','white']):
        disc(x,y,z+i*.061,r*(1-i*.11),.086,c,24)
    for j in range(13):
        a=j*pi/8-.786
        box((x+.631*r*cos(a),y+.631*r*sin(a),z+.172),(.139*r,.031*r,.013),'red' if j<3 else 'dark',(0,0,a))
    link((x,y,z+.204),(x+.57*r*cos(angle),y+.57*r*sin(angle),z+.204),r*.043,'berry',n=6)
    disc(x,y,z+.237,r*.088,.071,'blue')
for bay in range(2):
    panel(0,1,-.38,12.004,24,.719,'dark')
    for j in range(-2,3):
        for i in [-1,1]:
            panel(2.98*i,2.4+j*4.812,.021,5.94,4.797,.138,'brick' if bay==0 else 'stone')
    for x in [-5.806,5.806]:
        panel(x,1,.34,.373,21.5,.481,'blue')
        panel(x,1,.615,.431,21.5,.136,'steel')
        for h in range(-2,9):
            rivet(x,h,.715)
    for h in [-.11,6.32,10]:
        panel(0,h,.202,11.38,.359,.425,'dark')
        panel(0,h+.153,.481,11.393,.114,.174,'steel')
    for j in range(3):
        x1=-4.54+j*.397
        pipe(x1,3.8,.61,.135,14,'copper' if j!=1 else 'aqua')
        link((-5.581,6.71+j*.397,.651),(5.58,6.71+j*.397,.651),.153,'copper' if j!=1 else 'aqua',n=16)
    for x in ([-1.42,2.08] if bay==0 else [-1.45]):
        panel(x,3.93,.246,3.159,3.685,.325,'blue')
        panel(x,3.99,.471,2.82,3.278,.216,'cool')
        for j in [-1,0,1]:
            panel(x+j*.694,3.982,.61,.078,3.345,.121,'blue')
            panel(x,4.0+j*.856,.627,2.92,.082,.146,'blue')
        panel(x,2.16,.592,3.407,.147,.46,'cedar')
        panel(x,5.84,.441,3.32,.236,.53,'dark')
        panel(x,5.71,.518,2.486,.07,.29,'lamp')
    for x in [-5.18,5.18]:lantern(x,3.696,.482)
    if bay:
        for i in range(2):
            x=1.372+i*2.28
            lathe((x,0,1.545),[(.061,.73,.73),(.32,.969,.969),(3.818,.969,.969),(4.158,.862,.862),(4.388,.35,.35)],'aqua' if i else 'steel',24)
            pipe(x,5.29,1.545,.222,1.83,'copper')
            for h in [.479,3.65]:
                cyl((x,h,1.545),1.013,1.013,.16,'dark',20)
                cyl((x,h+.086,1.545),1.014,1.014,.042,'honey',20)
            gauge(x,2.532,2.48,.61,.578+i*1.25)
            panel(x,1.072,2.493,.925,.48,.136,'blue')
            for k in [-1,0,1]:panel(x,1.076+k*.116,2.57,.832,.059,.04,'chrome')
    else:
        for i in range(6):
            x=-3.021+i*1.293
            panel(x,.84,.83,1.247,1.528,1.175,'aqua')
            panel(x,.928,1.447,1.126,1.222,.087,'blue')
            for j in range(5):panel(x,.591+j*.158,1.521,.91,.088,.137,'steel')
            disc(x+.439,1.394,1.545,.055,.05,'lamp')
        panel(.205,1.646,.973,7.88,.112,1.368,'cedar')
    # Recessed plinth and service curb carry the equipment down to floor level.
    panel(0,-2.671,1.56,12,5.324,3.456,'blue')
    panel(0,-.074,1.629,12,.143,3.411,'steel')
    panel(0,-.242,3.29,12,.218,.204,'dark')
    for j in range(8):
        panel(-5.3+j*1.516,-.248,3.412,.688,.159,.091,'copper')
    finish('engine_room'+str(bay))

# Field of riveted skirting. Origin is the top surface of a 4 m span.
panel(0,-5,0,4,9.81,4,'dark')
for i in [-1,1]:
    panel(i,-1.03,2,1.955,1.78,.163,'aqua')
    panel(i,-1.015,2.103,1.658,1.227,.114,'blue')
    for j in range(6):
        panel(i,-.583-j*.17,2.203,1.449,.102,.136,'steel')
    for j in [-1,1]:
        for k in [-1,1]:rivet(i+.818*j,-1.062+k*.701,2.131)
for x in [-1.913,0,1.913]:
    panel(x,-2.61,2.03,.162,4.99,.21,'steel')
for j in range(4):
    panel(j-1.5,-.103,0,.996,.205,4.337,'honey',.037)
panel(0,-.183,2.21,4,.162,.13,'copper')
panel(0,-.302,2.174,4,.039,.127,'cream')
finish('catwalk')
panel(0,.633,0,1.14,1.152,1.12,'oak')
for k in [-1,1]:
    for j in range(4):
        panel(0,.228+j*.278,.552*k,1.12,.262,.111,'cedar')
    for i in [-1,1]:
        panel(i*.57,.639,k*.569,.15,1.28,.163,'honey')
        panel(0,.643+i*.562,k*.561,1.119,.148,.157,'honey')
        rivet(i*.566,.647+k*.563,.665)
    box((0,.628,k*.618),(1.344,.153,.081),'honey',(0,0,.786*k))
for i in [-1,1]:panel(i*.568,.636,0,.147,1.265,.993,'pine')
finish('packing')
# Continuous sod line with a sculpted lip; avoid the repeating bead pattern.
panel(0,-3.816,0,4,6.89,8,'loam',0)
panel(0,-.233,0,4,.451,8.018,'sod',0)
panel(0,-.058,0,4,.114,8.112,'turf',0)
for i in range(19):
    j=i*4/19-1.91
    h=.153+.162*sin(i*.713)**2
    spray(Vector((j,-.071,4.06)),Vector((0,0,1)),Vector((.21,-.941,0)),h,'light' if i%4==0 else 'fern',.53)
for i in range(13):
    x=rng.uniform(-1.813,1.813)
    y=rng.uniform(-1.33,-.52)
    r=rng.uniform(.071,.192)
    orb((x,y,3.983),(r,.52*r,.31*r),rng.choice(['soil','base','mulch']),7,(0,0,rng.uniform(-.45,.45)),.15,4)
finish('bank')
for i in [-1,0,1]:
    panel(i*1.324,.011,.029*sin(i),1.281,.087,1.241,'paving',.041)
finish('path')

# Bound bales, irregular hand-cut edge and a row of short straw tufts.
def bale(x,y,z):
    panel(x,y+.505,z,1.891,1,1.46,'honey',.119)
    for i in [-1,1]:
        panel(x+i*.53,y+.51,z,.096,1.016,1.49,'oak',.056)
        panel(x+i*.53,y+.539,z+.748,.15,.135,.071,'pine')
    for i in range(49):
        a,b=rng.uniform(-.89,.89),rng.uniform(.133,.87)
        box((x+a,y+b,z+.731),(rng.uniform(.058,.219),.025,.024),rng.choice(['cream','cedar','lemon']),(0,0,rng.uniform(-.21,.21)))
    for i in range(19):
        a=rng.uniform(-.869,.869)
        link((x+a,y+.935,z+.5),(x+a+.08,y+1.068,z+.582),.021,'honey',.005,5)
bale(-.971,0,0)
bale(.971,0,0)
bale(.063,1.037,-.055)
finish('bales')


for i,obj in enumerate(objects):
    obj.location=(14*(i%5),-15*(i//5),0)
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        area.spaces.active.shading.color_type='TEXTURE'
        area.spaces.active.region_3d.view_distance=55
        area.spaces.active.region_3d.view_location=(25,-29,2)
tex.pack()
bpy.ops.object.select_all(action='DESELECT')
bpy.ops.wm.save_as_mainfile(filepath=str(src/'Foundry.blend'))

