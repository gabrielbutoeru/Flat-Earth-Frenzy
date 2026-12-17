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
        if mesh.name in ('oak','maple','fir','avenue_oak') and v.co.z>1:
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
    panel(x,y+1.75,z+.32,.94,.79,.03,'glass',0)
    for dx in [-.16,.16]:panel(x+dx,y+1.75,z+.35,.045,.85,.04,'white',0)
    orb((x+.51,y+1.06,z+.35),(.111,.111,.11),'lemon',16,m=9)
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
def spray(center,norm,up,length,c,wide=.37):
    side=norm.cross(up).normalized()
    tip=center+up*length+norm*.098
    mid=center+up*length*.46+norm*.119
    a,b,c1,d,e=[vertex(pt) for pt in [center,mid+side*length*wide-norm*.075,tip,mid-side*length*wide-norm*.075,mid]]
    face((a,e,c1,b),c,[(.5,0),(.5,.46),(.5,1),(0,.48)],True)
    face((a,d,c1,e),c,[(.5,0),(1,.48),(.5,1),(.5,.46)],True)

def tree(name,paint):
    fir=name=='fir'
    distant=name=='avenue_oak'
    lathe(zero,[(-.22,.81,.76),(.16,.56,.52),(.67,.365,.36),(1.72,.274,.261),(3.86,.16,.13)],'bark',16,ripple=.081)
    for i in range(6):
        a=tau*i/6
        link((.14*cos(a),.76,.14*sin(a)),(.96*cos(a),.009,.96*sin(a)),.236,'bark',.075,10)
        if fir or distant:continue
        joint=(.84*cos(a),2.28+.28*sin(a*3.4),.84*sin(a))
        link((0,1.35+.35*sin(a*3),0),joint,.219,'bark',.16,8)
        for k in [-1,1]:
            link(joint,(1.59*cos(a+k*.38),3.49,1.6*sin(a+k*.38)),.155,'bark',.074,9)
    if fir:
        # Rounded hems with scalloped lower edges on a flared skirt.
        for j,(y,r,h) in enumerate([(1.07,2.01,3.54),(2.87,1.644,3.12),(4.48,1.19,2.994)]):
            prev=None
            for z,w,curl in [(0,.81,.76),(.026,.957,1),(.083,1,1),(.167,.951,.86),(.48,.613,.32),(.89,.152,.04),(1,.039,0)]:
                row=[]
                for i in range(48):
                    angle=tau*i/48
                    scallop=(.5+.5*cos(angle*8+j*2))
                    rad=r*w*(1+curl*(.062*scallop-.072*(1-scallop)**4))
                    row.append(vertex((rad*cos(angle),y+z*h-.397*curl*scallop,rad*sin(angle))))
                if prev:
                    for i in range(48):face((prev[i-1],row[i-1],row[i],prev[i]),paint[j],soft=True)
                else:face(row,paint[j])
                prev=row
            face(row[::-1],paint[j])
        orb((0,7.447,0),(.096,.12,.096),'leaf')
        for x,y,z,r,c in [(-.52,1.677,1.763,.208,'shade'),(.138,3.588,1.375,.158,'spruce'),(-.25,5.315,.895,.138,'leaf')]:
            for k in (-1,1):
                orb((x+.72*r*k,y+.063*k,z),(.691*r,1.357*r,.445*r),c,10,(-.454,0,-.4*k),m=6)
    else:
        # Five lower tufts with a sunlit cap. The leaves follow each ellipsoid.
        def tuft(x,y,z,r,shade,offset):
            # Raised cap with scalloped leaves, continuous at the silhouette.
            n=32 if distant else 56
            prev=None
            layers=[(-1,.03,0),(-.78,.608,0),(-.46,.878,0),(-.1,.995,0),
                    (.14,.989,0),(.342,.935,1),(.333,1.006,1),(.406,.989,.94),
                    (.618,.817,.29),(.841,.564,0),(.967,.265,0),(.999,.039,0)]
            for j,(dy,w,ruffle) in enumerate(layers):
                row=[]
                for i in range(n):
                    t=i*tau/n
                    leaf=.5+.5*cos(t*(5 if distant else 8)+offset)
                    tip=(leaf**.65)*.211+.058*sin(t*3+offset)
                    radius=r*(w+ruffle*(.048*leaf-.017*(1-leaf)**3))
                    row.append(vertex((x+radius*cos(t),y+.948*r*(dy-ruffle*tip),z+radius*sin(t))))
                if prev:
                    for k in range(n):face((prev[k-1],row[k-1],row[k],prev[k]),shade,soft=j!=6)
                else:face(row,shade)
                prev=row
            face(row[::-1],shade)
        if distant:
            tuft(0,4.379,0,2.528,'leaf',0)
            tuft(-.359,5.6,.182,1.867,'light',.38)
            finish(name)
            return
        for i in range(5):
            angle=tau*i/5+.285
            tuft(1.59*cos(angle),4.169+.36*sin(angle*2),1.473*sin(angle),
                 1.409+.111*cos(angle*3),paint[0],angle)
        tuft(-.75,5.619,-.348,1.644,paint[1],1.273)
        tuft(.815,5.706,.547,1.469,paint[2],.473)
    finish(name)
tree('maple',['apple','amber','lemon'])
tree('oak',['shade','leaf','light'])
tree('fir',['shade','spruce','leaf'])
tree('avenue_oak',['shade','leaf','light'])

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
# Roundsville garage. Projecting casing, five inset crosslight panes and lap boards.
panel(0,1.993,0,8.6,3.98,4,'sky')
gable(0,0,8.6,4,3.98,2.14,'sky','indigo')
for i in [-1,1]:
    panel(i*4.209,2,2,.19,4,.28,'white')
    panel(i*4.21,.23,2.04,.26,.46,.31,'brick')
for j in range(15):
    y=.202+j*.38
    w=8.24 if j<10 else 8.19-(j-9)*1.436
    panel(0,y,2.022,w,.372,.128,'sky',.023)
for i,c in enumerate(['blue','white','glass']):
    disc(0,4.782,2.122+.065*i,[.642,.606,.469][i],.091,c,40)
panel(0,4.782,2.319,.072,.946,.078,'white')
panel(0,4.782,2.319,.946,.072,.078,'white')
panel(-.873,1.754,2.136,5.89,3.505,.201,'blue')
for j in range(6):
    y=.289+j*.568
    panel(-.87,y,2.214,5.517,.562,.167,'latte',.028)
for i in [-1,1]:
    panel(-.87+i*2.841,1.756,2.249,.191,3.512,.264,'white')
panel(-.87,3.53,2.211,6.037,.205,.41,'white')
panel(-.87,2.655,2.339,5.58,.115,.248,'white')
for j in range(5):
    x=-3.027+j*1.078
    panel(x,3.051,2.322,.98,.638,.095,'white')
    panel(x,3.051,2.383,.812,.482,.065,'glass')
    panel(x,3.051,2.426,.055,.497,.055,'white')
    panel(x,3.051,2.426,.827,.045,.055,'white')
door(3.162,.097,2.142,'berry')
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
