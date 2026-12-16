"""Blender 4.4 --background --factory-startup --python roundsville.py -- <project root>
Build the home_suburb kit. Coordinates in metres, upright Y, front +Z, origin at grade.
"""
import bpy, sys, random, json, math
from math import sin,cos,pi,tau,atan2,hypot
from mathutils import Vector,Euler
from pathlib import Path
sys.dont_write_bytecode=True
sys.path.insert(0,str(Path(__file__).parent))
from roundsville_atlas import SWATCHES,CELL,PAD,make
base=Path(sys.argv[sys.argv.index('--')+1]).resolve()
folder=base/'assets'/'home_suburb'
src=base/'tools'/'blender_sources'
for d in (src,folder):d.mkdir(parents=True,exist_ok=True)
(src/'.gdignore').touch()
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
atlas=folder/'Roundsville.png'
make(atlas)
tex=bpy.data.images.load(str(atlas))
mat=bpy.data.materials.new('Roundsville')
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
    samples=18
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
        colors.data[v.index].color=(1-a,1-.94*a,1-.72*a,1)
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
def home(name,width,h,wall,roof,style):
    w=width
    d=5.8
    panel(0,.1,0,w+.18,1.12,d+.16,'brick')
    panel(0,h/2+.2,0,w,h,d,wall)
    panel(0,.55,0,w+.12,.2,d+.15,'latte')
    for side in [-1,1]:
        for zn in [-1,1]:
            panel(side*(w*.5-.04),h*.5+.21,zn*d*.5,.204,h,.22,'white')
        for z in [-1.34,1.33]:
            panel(side*(w*.5+.05),2.02,z,.14,1.64,1.54,'white')
            panel(side*(w*.5+.14),2.02,z,.07,1.45,1.33,'glass',0)
            panel(side*(w*.5+.19),2.02,z,.09,1.49,.07,'white',0)
    gable(0,0,w,d,h+.16,2.81,wall,roof)
    chimney(-w*.32,h+1.45,-1.24)
    if style==0:
        antenna(w*.31,h+1.58,.53)
        panel(0,h+.25,2,4.14,2.51,2.65,wall)
        gable(0,2,4.14,2.65,h+1.42,1.9,wall,roof,False)
        rooflight(0,h+1.97,3.38)
        for side in (-1,1):
            frame(side*3.35,4.84,2.94,1.32,1.59,'lamp',True)
            planter(side*3.35,3.93,3.23)
            frame(side*3.07,1.96,2.94,1.64,1.54,'glass')
        frame(0,h+.24,3.4,1.43,1.4,'lamp',True)
        door(0,.53,2.94)
        porch(0,.39,3,w-.5)
        for j in range(3):panel(0,.39-j*.16,4.79+j*.32,2.6+j*.29,.19,.56,'paving')
        # A listening dish and its red receiver.
        link((-2.4,h+1.04,1.66),(-2.35,h+2.4,1.72),.076,'dark')
        lathe((-2.35,h+2.21,1.7),[(-.21,.13,.13),(.05,.64,.64),(.18,.83,.83),(.21,.82,.82)],'chrome',20,(1.13,0,.49))
        link((-2.35,h+2.2,1.72),(-2.7,h+2.57,2.55),.051,'steel')
        orb((-2.7,h+2.57,2.55),(.12,.12,.12),'red')
    else:
        door(-w*.29,.38,2.96,'aqua' if style==1 else 'berry')
        for j in ([] if style==1 else [0,w*.29]):
            frame(j,1.91,2.94,1.31,1.59,'glass' if style!=2 else 'lamp',style!=3)
        if style==2:planter(w*.29,1.02,3.16,1.57)
        if style==1:
            panel(1.05,3,2.54,4.57,5,1.26,wall)
            gable(1.05,2.54,4.57,1.26,5.48,1.69,wall,roof,False)
            for j in [0,2.27]:frame(j,2,3.2,1.36,1.5,'lamp')
            frame(1.05,4.67,3.2,1.68,1.64,'glass',True)
        else:
            rooflight(0,h+1.09,2.95)
            if h>5:
                for j in [-2.51,0,2.51]:frame(j,4.35,2.94,1.46,1.54,'glass')
        box((-w*.29,3.15,3.37),(2.8,.24,1.5),roof,(.21,0,0),.043)
        for j in (-1,1):panel(-w*.29+j*1.04,1.62,3.81,.15,2.74,.15,'white')
    finish(name)
home('tim_home',10.1,5.74,'sea','indigo',0)
home('cottage',8.4,4.0,'ochre','clay',1)
home('duplex',8.69,5.54,'lilac','slate',2)
home('bungalow',8,3.66,'sky','wine',3)
def outbuilding(name,garage):
    w=8.6 if garage else 4.65
    d=4 if garage else 3.24
    z=d/2
    h=3.88 if garage else 3
    panel(0,h/2,0,w,h,d,'sea' if garage else 'shed')
    gable(0,0,w,d,h,1.98 if garage else 1.49,'sea' if garage else 'shed','indigo' if garage else 'slate')
    for j in [-1,1]:panel(j*(w/2-.055),h/2,z,.17,h,.21,'white')
    if garage:
        panel(-.77,1.71,z,5.87,3.54,.29,'blue')
        for j in range(7):
            panel(-.77,.25+j*.45,z+.148,5.45,.435,.148,'latte')
        for j in range(5):frame(j*.99-2.75,2.95,z+.28,.73,.45)
        door(3.13,.18,z)
        rooflight(0,h+.66,z)
    else:
        for i in [-1,1]:
            panel(i*.71,1.21,z+.08,1.4,2.4,.15,'pine')
            box((.7*i,1.21,z+.21),(.13,2.56,.12),'white',(0,0,-.52*i))
        for i in [-1,0,1]:panel(1.43*i,1.26,z+.2,.13,2.55,.14,'white')
        panel(0,2.49,z+.24,3.18,.18,.12,'white')
        frame(0,3.19,z,.88,.57,'lamp')
    finish(name)
outbuilding('garage',True)
outbuilding('tool_shed',False)
def crown(x,y,z,s,c,detail=10):
    orb((x,y,z),(1.05*s,s*.87,s),c,detail,(.04,rng.random()*tau,.08),.09,6 if detail>=10 else 4)
def oak(autumn):
    lathe(zero,[(-.29,.94,.85),(.36,.477,.44),(1.36,.346,.34),(2.76,.29,.26),(4.5,.16,.13)],'bark',10,ripple=.095)
    for i in range(5):
        a=tau*i/5
        link((.09,1,0),(.88*cos(a),.04,.88*sin(a)),.26,'root',.13)
        link((0,1.47+.35*i,0),(1.72*cos(a),3.79+.18*i,1.72*sin(a)),.253,'root',.13)
    for i in range(7):
        a=i*tau/7
        crown(1.7*cos(a),4.1+sin(a*3)*.51,1.57*sin(a),rng.uniform(1.22,1.63),'apple' if autumn else ['shade','leaf','leaf'][i%3])
    for i in range(4):
        a=i*tau/4+.37
        crown(1.23*cos(a),5.41+.34*sin(a*3),1.25*sin(a),1.5,'amber' if autumn else 'leaf')
    crown(-.2,6.41,.03,1.45,'amber' if autumn else 'light',12)
    for i in range(8):
        a=tau*i/8
        crown(2.07*cos(a),5.67+.55*sin(i*2),1.9*sin(a),.55,'amber' if autumn else 'light',7)
    finish('maple' if autumn else 'oak')
oak(False)
oak(True)
cyl((0,1,0),.33,.16,2.3,'bark')
for j in range(4):
    s=1.98-j*.31
    lathe((0,1.13+j*1.35,0),[(0,s*.71,s*.71),(.26,s,s),(1.32,s*.63,s*.63),(2.36,s*.05,s*.05)],['shade','spruce','spruce','fern'][j],12,ripple=.09)
finish('fir')
for i in [-1,1]:
    panel(i*1.73,2.19,0,.24,4.5,.3,'pine')
    box((i*1.06,3.36,.16),(.23,2.34,.3),'cedar',(0,0,i*.87))
panel(0,4.22,0,5.8,.33,3.9,'cedar')
panel(0,5.68,0,4,2.66,2.9,'ochre')
gable(0,0,4,3,7,1.39,'ochre','clay')
frame(.83,5.89,1.54,1.26,1.18,'glass')
door(-1,4.36,1.54,'aqua')
for i in [-2.4,-1.23]:panel(i,2.25,2.03,.115,4.56,.13,'pine')
for i in range(9):panel(-1.826,i*.49+.24,2.12,1.36,.094,.12,'cedar')
finish('treehouse')
for kind in ['picket','rails','gate']:
    c='white' if kind!='rails' else 'cedar'
    for i in [-1,1]:
        panel(i*1.91,.79,0,.18,1.58,.22,c)
        panel(i*1.91,1.51,0,.23,.09,.26,'latte' if kind!='rails' else 'pine')
        cyl((i*1.91,1.65,0),.178,.024,.18,c,4,(0,pi/4,0))
    for j in [.39,1.0]:
        panel(0,j,-.073,3.79,.139,.11,'pine' if kind=='rails' else 'latte',0)
    if kind=='rails':
        box((0,.76,0),(3.8,.139,.108),'cedar',(0,0,.168))
    else:
        for i in range(10):
            x=(i-4.5)*.371
            h=1.18+(.38*cos(x*.99) if kind=='gate' else 0)
            panel(x,h/2,.055,.258,h,.116,c,0)
            lathe((x,h,.055),[(0,.182,.081),(.19,.012,.08)],'white',4,(0,pi/4,0),False)
        if kind=='gate':
            for j in [-1,1]:box((j*.825,.74,.15),(1.78,.114,.11),'cedar',(0,0,-j*.42))
    finish(kind)
def tuft(x,y,z,s):
    for i in range(5):
        a=i*tau/5
        rot=Vector((cos(a),1,sin(a))).to_track_quat('Y','Z').to_euler()
        orb((x+.15*s*cos(a),y+.14*s,z+.15*s*sin(a)),(.112*s,.28*s,.052*s),'stem' if i%2 else 'light',5,rot,m=3)
def bed(pumpkins):
    panel(0,.14,0,3.5,.23,1.17,'mulch')
    for j in [-1,1]:
        panel(0,.197,j*.59,3.65,.32,.11,'cedar')
        panel(1.77*j,.17,0,.103,.31,1.22,'pine')
    for i in range(6):
        x=(i-2.5)*.54
        tuft(x,.31,.16,.9)
        if pumpkins:
            s=rng.uniform(.22,.31)
            orb((x,.27+s,-.11),(s,s*.84,s),'stripe',9,ripple=.08,m=5)
            cyl((x,.3+s*1.9,-.11),.04,.034,.174,'stem',6)
        else:
            h=rng.uniform(.67,1.1)
            link((x,.26,0),(x,h,0),.03,'stem',n=5)
            blossom(x,h,.06,['petal','poppy','lemon','lupin'][i%4],1.13)
    finish('pumpkins' if pumpkins else 'flower_box')
bed(False)
bed(True)
for i in range(5):tuft(i*.51-1,.018,sin(i)*.138,rng.uniform(.56,1.06))
finish('grass')
for i in range(6):
    x=i*.52-1.3
    h=.51+rng.random()*.2
    crown(x,h*.47,0,h,'shade' if i%2==0 else 'leaf',8)
    crown(x,h+.05,.05,h*.71,'light',7)
finish('hedge')
for i in range(4):
    a=i*1.52
    x=.64*cos(a);z=.42*sin(a)
    tuft(x,0,z,1.23)
    link((x,.15,z),(x,.59,z),.028,'stem',n=5)
    blossom(x,.59,z,['petal','poppy'][i%2])
finish('daisies')
panel(0,.75,0,.155,1.5,.18,'white')
panel(.11,1.39,0,.9,.13,.21,'cedar')
panel(0,1.649,0,.61,.41,.83,'berry')
cyl((0,1.84,0),.302,.302,.83,'berry',14,(pi/2,0,0))
panel(.33,1.99,0,.066,.61,.061,'steel')
panel(.33,2.22,.11,.08,.157,.29,'lemon')
panel(0,1.69,.42,.4,.082,.046,'ink')
finish('mailbox')
# Raised ground segment, 4 x 8. The front edge has its own turf and rock layers.
box((0,-3.69,0),(4,6.72,8),'loam')
box((0,-.245,0),(4,.43,8.05),'sod')
box((0,-.041,0),(4,.08,8.1),'turf')
for i in range(10):
    x=i*.401-1.8
    orb((x,-.4,4.02),(.26,.22+.09*sin(i),.085),'sod',6,m=3)
    orb((x,-.85-.24*cos(i*7),4),(.25,.113,.121),'base' if i%2 else 'soil',6,m=3)
finish('bank')
panel(0,-.164,0,6,.31,6,'lush',0)
finish('lawn')
for i in range(4):
    box((i-1.5,.012,.085*sin(i)),(.93,.101,1.38),'paving' if i%2 else 'sand',(0,.048*sin(i),0),.052)
finish('path')
for i in range(4):
    panel(i-1.5,.033,0,.985,.147,1.6,'gravel')
finish('sidewalk')
# Contact shadows baked into the landscaping, no transparent leaf cards.
for i in range(4):
    crown(i*4-6,-1.7,.3*cos(i),5+(i%2)*2,'spruce' if i%2==0 else 'shade',8)
finish('hills')
# A boarded deck sits flush with each existing one-way jumping surface.
for j in range(7):
    box(((j-3)*.428,-.109,0),(.418,.215,2.38),'cedar' if j%2 else 'honey',bevel=.024)
for side in [-1,1]:
    panel(0,-.221,side*1.14,3,.18,.16,'pine')
    for i in [-1,1]:
        panel(1.16*i,-.202,side*1.22,.19,.276,.077,'steel',.015)
finish('deck')
panel(0,-.5,0,.21,1,.21,'pine')
finish('post')
# Asphalt module with stone curbs and individually jointed sidewalk slabs.
panel(0,-.14,0,13,.27,16,'asphalt',0)
for i in [-1,1]:
    panel(i*5.55,.012,0,.17,.029,16,'lemon',0)
    for j in [-5.33,0,5.33]:
        panel(i*1.5,.015,j,.125,.02,2.5,'petal',0)
    for j in range(8):
        panel(i*6.92,.025,-7+j*2,2,.26,1.996,'gravel')
        panel(i*5.96,.041,-7+j*2,.24,.31,1.99,'latte')
finish('road')
cyl((0,2.36,0),.096,.061,4.7,'blue')
cyl((0,.63,0),.183,.139,1.27,'dark')
link((0,4.63,0),(0,5.2,.53),.086,'blue')
link((0,5.2,.53),(0,5.2,1.72),.086,'blue')
panel(0,5.11,1.6,.59,.22,1.01,'steel')
panel(0,4.99,1.6,.44,.095,.85,'lamp')
finish('lamp_post')
# Tim's station wagon, used both outside the garage and in the runner.
panel(0,.66,0,2.13,.53,4.59,'aqua',.16)
panel(0,1.02,0,2.13,.48,4.48,'teal',.13)
panel(0,1.59,.357,1.91,.893,3.04,'blue',.119)
panel(0,2.036,.36,2.025,.16,3.17,'latte',.078)
for j in [-1,1]:
    window=1.89 if j>0 else -1.18
    panel(0,1.61,window,1.77,.68,.054,'glass',.016)
    panel(0,1.59,window+.037*j,.054,.78,.043,'dark',0)
    panel(0,.51,2.28*j,2.18,.18,.171,'chrome')
    panel(0,.82,2.27*j,.73,.285,.054,'dark')
    panel(0,.81,2.301*j,.54,.206,.04,'lemon')
    panel(j*.967,1.55,.33,.041,.72,2.84,'glass',0)
    panel(j*1.065,.97,0,.055,.16,4.25,'lemon',.01)
    panel(j*1.077,.78,0,.045,.086,4.25,'latte',0)
    for z in [-.12,.91]:
        panel(j*.992,1.56,z,.066,.865,.12,'ink')
        panel(j*1.09,1.126,z-.22,.045,.062,.28,'chrome',0)
    for i in [-1,1]:
        for dx,radius,clr in [(1,.456,'ink'),(1.139,.304,'steel'),(1.166,.2,'chrome')]:
            cyl((j*dx,.471,i*1.415),radius,radius,.238 if dx==1 else .043,clr,16,(0,0,pi/2))
        panel(j*.788,.911,2.232*i,.446,.423,.127,'dark')
        panel(j*.788,1,2.303*i,.35,.157,.089,'red' if i>0 else 'lamp')
        panel(j*.788,.824,2.299*i,.35,.12,.081,'sun')
    panel(j*.788,2.15,.326,.087,.089,2.55,'steel')
    panel(0,2.213,j*.71+.31,1.76,.102,.126,'dark')
    panel(j*1.113,1.43,-.89,.264,.17,.138,'teal')
    link((j*.81,2.18,1.26),(j*1.04,3.04,1.47),.023,'steel')
    orb((j*1.04,3.04,1.47),(.074,.074,.074),'red',6,m=4)
panel(0,2.411,-.03,1.33,.366,1.06,'cedar',.095)
for i in [-1,1]:panel(i*.41,2.411,-.03,.099,.395,1.085,'oak')
finish('wagon')
# Partly unrolled sheet with a cardboard core and strips of reflected sky.
for j,color in enumerate(['steel','chrome','white','chrome','steel','chrome','petal','chrome']):
    a=pi*j/4
    box((0,.149*cos(a),.149*sin(a)),(.49,.025,.134),color,(a,0,0))
for i in [-1,1]:
    for x,r,col in [(.246,.161,'chrome'),(.255,.099,'base'),(.262,.069,'dark')]:
        cyl((i*x,0,0),r,r,.016,col,12,(0,0,pi/2))
for j,col in enumerate(['chrome','petal','steel','chrome']):
    box((0,-.076-.084*j,.17+.037*j),(.484,.099,.016),col,(-.41,0,0))
finish('roll')

# Cutaway rooms are self-contained sections. Their back wall faces +Z.
def pinboard(x,y,z):
    panel(x,y,z,5.3,3.55,.18,'oak')
    panel(x,y,z+.13,5.04,3.32,.11,'gravel')
    pins=[]
    for i,(u,v) in enumerate([(-1.72,.8),(-.32,1),(1.6,.67),(.56,-.56),(-1.3,-.48)]):
        a=(-1)**i*.14
        box((x+u,y+v,z+.22),(.94,1.11,.055),'petal',(0,0,a))
        box((x+u,y+v+.07,z+.26),(.78,.74,.034),'glass' if i%2 else 'blue',(0,0,a))
        orb((x+u,y+v+.09,z+.29),(.21,.21,.03),'lamp' if i==0 else 'cool',9,m=4)
        pt=(x+u,y+v+.41,z+.36)
        pins.append(pt)
        orb(pt,(.088,.088,.083),'red',8,m=4)
    for i,j in [(0,2),(0,3),(3,2),(4,1),(4,3)]:link(pins[i],pins[j],.029,'red',n=5)
def cupboard(x,y,z,c):
    panel(x,y,z,1.52,1.74,1.17,c,.087)
    panel(x,y,z+.59,1.37,1.55,.14,'latte',.078)
    panel(x,y,z+.67,1.18,1.32,.054,c)
    panel(x,y+.43,z+.77,.45,.075,.092,'honey')
for name in ['den','wash','kitchen_set','salon','store']:
    upstairs=name in ['kitchen_set','salon']
    panel(0,1.4,-.49,12,22,.75,'sage' if upstairs else 'indigo',0)
    panel(0,1.6,-.075,12,3.2,.27,'aqua' if upstairs else 'blue',0)
    for y in [.18,3.18,7.44]:
        panel(0,y,.12,12,.21,.41,'white' if upstairs else 'pine')
    for x in [-5.79,5.79]:panel(x,3.82,.14,.41,7.64,.52,'cedar' if upstairs else 'tar')
    if not upstairs:
        for i,col in enumerate(['copper','aqua']):
            y=6.56+.48*i
            link((-6,y,.47),(6,y,.47),.17,col,n=10)
            for x in [-4,0,4]:link((x-.1,y,.47),(x+.1,y,.47),.218,'lead')
    for x in [-3.6,3.6]:
        cyl((x,6.69,1.34),.043,.043,2.1,'ink')
        cyl((x,5.77,1.34),.76,.23,.54,'berry' if upstairs else 'teal',16)
        cyl((x,5.51,1.34),.704,.704,.083,'lamp',16)
        orb((x,5.49,1.34),(.32,.23,.32),'petal')
    if name=='den':
        pinboard(-1.92,3.48,.2)
        panel(-1.86,1.36,1.22,6, .24,1.95,'cedar',.09)
        for x in [-4.33,.63]:panel(x,.63,1.29,.29,1.27,1.53,'oak')
        for i in range(3):
            panel(-3.85+i*.16,1.565+i*.158,1.46,1.15,.151,.93,'cream')
        for i in [0,1]:
            x=2.35+1.91*i
            panel(x,1.83,.98,1.8,3.65,1.68,'teal',.12)
            for j in range(4):
                panel(x,.5+j*.88,1.88,1.66,.794,.12,'blue',.06)
                panel(x,.58+j*.88,1.98,.61,.233,.08,'latte')
                panel(x,.345+j*.88,2.06,.53,.071,.18,'steel')
        frame(3.28,4.76,.25,3,1.65)
    if name=='wash':
        for x in [-3.81,-.96]:
            panel(x,1.58,1.62,2.78,3.16,2.53,'white',.21)
            for z,r,c in [(2.94,1.09,'steel'),(3.01,.92,'chrome'),(3.075,.808,'glass')]:
                cyl((x,1.32,z),r,r,.14,c,24,(pi/2,0,0))
            panel(x,2.76,2.917,2.35,.42,.12,'lead')
            for i in range(3):cyl((x+.86-i*.386,2.76,3.01),.132,.132,.16,'lamp' if i==0 else 'white',10,(pi/2,0,0))
        for x in [2.26,4.48]:
            lathe((x,0,1.64),[(0,.82,.82),(.32,1,1),(4.27,1,1),(4.65,.78,.78)],'copper' if x<4 else 'teal',18)
            for y in [.45,3.44,4.21]:cyl((x,y,1.64),1.054,1.054,.16,'lead',18)
            cyl((x,5.58,1.64),.25,.25,2.1,'steel',12)
            cyl((x,2.91,2.68),.373,.373,.17,'white',16,(pi/2,0,0))
            link((x,2.91,2.78),(x+.17,3.12,2.79),.036,'red')
    if name=='kitchen_set':
        frame(.48,3.91,.37,4.1,2.56,'glass',True)
        for i in range(7):
            x=-4.65+i*1.55
            cupboard(x,.88,1.22,'sea')
            if i in (0,1,5,6):cupboard(x,4.3,.73,'latte')
        panel(0,1.84,1.29,11,.24,1.88,'white',.08)
        for i,col in enumerate(['honey','berry','teal']):
            x=-4.3+.74*i
            cyl((x,2.36,1.33),.32,.26,.88,col,12)
            cyl((x,2.82,1.33),.285,.285,.11,'lead',12)
        planter(1,1.96,1.19,1.63)
    if name=='salon':
        frame(-2.41,4.32,.33,4.47,2.52,'glass',True)
        panel(-2.5,1.12,1.02,5.1,2.22,1.1,'wine',.36)
        for x in [-4.15,-2.5,-.85]:
            panel(x,.69,1.93,1.64,.83,1.61,'berry',.21)
            panel(x,1.77,1.26,1.628,1.37,.96,'berry',.23)
        for x in [-5.05,.06]:panel(x,.87,1.97,.53,1.41,1.97,'wine',.21)
        panel(3,1,1.43,4,1.92,1.73,'pine')
        panel(3,3.44,1.45,3.78,2.9,1.52,'ink',.2)
        panel(2.81,3.44,2.22,3.11,2.52,.23,'glass',.14)
        for i in [-1,1]:link((3,4.88,1.5),(3+i*.72,5.64,1.5),.05,'chrome')
    if name=='store':
        for j in range(3):
            panel(0,.15+j*1.7,1.46,10.64,.18,2.41,'steel')
            for i in range(6):
                x=-4.23+i*1.7
                panel(x,1+j*1.7,1.5,1.63,1.55,1.56,['cedar','oak','honey','blue'][(j+i)%4])
                panel(x,1+j*1.7,2.29,.31,1.54,.08,'sand')
                panel(x+.4,1.28+j*1.7,2.32,.38,.26,.088,'petal')
        for x in [-5.2,0,5.2]:panel(x,2.9,2.67,.17,5.8,.22,'lead')
    finish(name)
for i in range(6):
    panel(0,-.11,-1.69+i*.676,4,.21,.67,'pine' if i%2 else 'cedar',.027)
panel(0,-.346,0,4,.29,4.1,'oak')
panel(0,-.25,2.057,4,.33,.083,'honey')
finish('boards')
# Cross-section below the playable surface, flush at grade with the plank boards.
panel(0,-4.48,0,4,8,4,'tar',0)
for i in [-1,1]:
    panel(0,-.583,1.97*i,4,.34,.15,'oak')
    panel(0,-.86,1.974*i,4,.16,.17,'steel')
    panel(0,-1.03,1.975*i,4,.14,.18,'blue')
    for y in [-1.52,-2.16,-2.8,-3.44]:
        panel(0,y,i*1.995,3.98,.61,.06,'lead',.017)
    for x in [-1.86,1.86]:
        panel(x,-2.37,2.025*i,.252,3.44,.2,'blue')
        for y in [-.71,-1.2,-2.65]:
            cyl((x,y,2.15*i),.062,.062,.1,'chrome',8,(pi/2,0,0))
    panel(0,-1.64,2.053*i,1.72,.88,.12,'ink')
    for j in range(4):panel(0,-1.91+j*.18,2.133*i,1.43,.088,.14,'steel')
finish('fascia')
# A few curves and bright accents keep the agents readable at phone scale.
for sheep in [False,True]:
    for i in [-1,1]:
        cyl((.236*i,.46,0),.148,.168,.703,'ink',10)
        orb((.236*i,.151,.078),(.216,.15,.307),'dark')
        orb((.236*i,.055,.063),(.221,.059,.325),'ink')
    if sheep:
        orb((0,1.06,0),(.661,.646,.475),'cream',14)
        for j in range(11):
            a=tau*j/11
            orb((.51*cos(a),1.04+.46*sin(a),.04),(.24,.23,.337),'petal',8,m=4)
    else:
        lathe((0,0,0),[(.58,.563,.361),(.66,.612,.386),(1.38,.568,.319),(1.51,.465,.246),(1.55,.254,.206)],'dark',16)
        panel(0,1.28,.306,.432,.486,.11,'petal')
        for i in [-1,1]:
            box((.244*i,1.22,.371),(.192,.676,.073),'blue',(0,0,-.39*i),.018)
        panel(.336,1.073,.347,.211,.242,.051,'white')
        panel(.336,1.129,.383,.146,.069,.03,'cool')
    for i in [-1,1]:
        link((.518*i,1.343,0),(.706*i,.91,.072),.189,'petal' if sheep else 'dark',.142,10)
        orb((.715*i,.823,.109),(.163,.19,.171),'oak' if sheep else 'base')
    box((0,1.159,.449),(.136,.514,.08),'red',(0,0,-.13),.04)
    orb((.029,1.412,.446),(.122,.091,.087),'berry')
    orb((0,1.944,.03),(.592,.53,.512),'oak' if sheep else 'base',18,m=10)
    if sheep:
        for j in range(7):
            a=pi*j/6
            orb((.506*cos(a),2.089+.325*sin(a),.042),(.248,.239,.36),'petal',9,m=5)
        for i in [-1,1]:
            orb((.616*i,1.973,.063),(.272,.142,.182),'oak',10,(0,0,.39*i))
            orb((.696*i,1.988,.147),(.164,.084,.111),'plum',8,(0,0,.39*i))
            orb((i*.19,1.994,.483),(.178,.206,.079),'petal',10)
            orb((i*.164,1.976,.552),(.089,.12,.041),'ink',9)
            orb((i*.164-.027,2.023,.599),(.034,.034,.014),'white',6,m=3)
        orb((0,1.756,.497),(.258,.17,.172),'latte')
        orb((0,1.835,.657),(.12,.063,.048),'wine',9)
    else:
        orb((0,2.253,-.043),(.635,.327,.545),'ink',16)
        orb((-.062,2.411,.21),(.605,.159,.36),'lead',14,(0,0,.121))
        for i in [-1,1]:
            orb((i*.561,1.932,0),(.127,.169,.125),'base')
            orb((i*.235,2.001,.475),(.29,.191,.107),'ink',12)
            orb((i*.235,2.012,.507),(.253,.153,.102),'blue',12)
            box((.23*i,2.063,.61),(.202,.026,.016),'chrome',(0,0,.4))
        orb((0,1.873,.545),(.104,.095,.102),'copper')
        panel(0,1.697,.48,.232,.033,.031,'ink')
        cyl((.662,1.954,0),.107,.107,.079,'steel',12,(0,0,pi/2))
        link((.685,1.95,.01),(.65,1.653,.332),.026,'ink')
        link((.65,1.653,.332),(.36,1.65,.55),.025,'ink')
        orb((.36,1.65,.55),(.072,.048,.057),'ink')
    finish('flock' if sheep else 'suit')



# Crumbs watches from the treehouse, with the tiny camera from the story on her collar.
orb((0,.29,0),(.31,.38,.28),'sun',12)
orb((0,.255,.19),(.201,.262,.111),'cream',9)
for i in [-1,1]:
    orb((i*.169,.072,.16),(.125,.093,.149),'petal',8)
    cyl((i*.241,.974,0),.19,.012,.346,'sun',6,(0,0,-.27*i))
    cyl((i*.238,.978,.098),.117,.012,.241,'plum',5,(0,0,-.27*i))
orb((0,.747,0),(.421,.342,.33),'sun',14)
for i in [-1,1]:
    orb((i*.155,.783,.297),(.075,.101,.047),'ink',9)
    orb((i*.156-.014,.82,.343),(.026,.026,.014),'petal',6,m=3)
    orb((i*.079,.646,.313),(.125,.091,.058),'cream',8)
    link((.18*i,.67,.316),(.47*i,.719,.323),.008,'ink',n=4)
    link((.18*i,.643,.316),(.465*i,.605,.323),.008,'ink',n=4)
orb((0,.699,.365),(.053,.038,.031),'ink',7)
cyl((0,.483,0),.288,.28,.081,'berry',12)
cyl((0,.43,.294),.092,.092,.079,'dark',10,(pi/2,0,0))
cyl((0,.43,.34),.046,.046,.026,'cool',10,(pi/2,0,0))
for i in range(7):
    orb((.238+.061*i,.107+i*i*.014,-.13),(.103,.116,.111),'cream' if i>4 else 'sun',7,m=4)
finish('crumbs')
for i,obj in enumerate(objects):
    obj.location=(14*(i%5),-15*(i//5),0)
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        area.spaces.active.shading.color_type='TEXTURE'
        area.spaces.active.region_3d.view_distance=55
        area.spaces.active.region_3d.view_location=(25,-29,2)
tex.pack()
bpy.ops.object.select_all(action='DESELECT')
bpy.ops.wm.save_as_mainfile(filepath=str(src/'Roundsville.blend'))

