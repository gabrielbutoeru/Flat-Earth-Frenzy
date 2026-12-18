"""Blender 4.4 --background --factory-startup --python atelier.py -- <project root>
Build the atelier kit. Coordinates in metres, upright Y, front +Z, origin at grade.
"""
import bpy, sys, random, json, math, hashlib
from math import sin,cos,pi,tau,atan2,hypot
from mathutils import Vector,Euler
from pathlib import Path
sys.dont_write_bytecode=True
sys.path.insert(0,str(Path(__file__).parent))
from atelier_atlas import SWATCHES,CELL,PAD,make
base=Path(sys.argv[sys.argv.index('--')+1]).resolve()
folder=base/'assets'/'atelier'
src=base/'tools'/'blender_sources'
for d in (src,folder):d.mkdir(parents=True,exist_ok=True)
(src/'.gdignore').touch()
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
atlas=folder/'Atelier.png'
make(atlas)
import marquetry
marquetry.make(folder/'Marquetry.png')
tex=bpy.data.images.load(str(atlas))
mat=bpy.data.materials.new('Atelier')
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
    coords.extend([((tile%4+edge+u*(1-2*edge))/4,(3-tile//4+edge+v*(1-2*edge))/4) for u,v in uv])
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
    if name=='parlor_plant':
        leaves=mesh.color_attributes['Contact'].data
        for v in mesh.vertices:
            if v.co.z>.73:
                t=min(1.,(v.co.z-.73)*.74)
                tint=(.029+.177*t,.196+.281*t,.087+.071*t,1.)
                leaves[v.index].color=tuple(a*b for a,b in zip(leaves[v.index].color,tint))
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
    js['asset']['extras'] = {'bakedOcclusion':'COLOR_0', 'atlasPixels':4*CELL}
    # Recolouring the atlas UVs can change only the sidecar. Godot tracks
    # the .gltf, so invalidate these meshes even if the bounds stay identical.
    if name.startswith(('rug','carton')) or name in ('cabinet','wainscot','bulkhead','closet','library','hanging','trestle','levelboard','cooler'):
        js['asset']['extras']['geometry']=hashlib.sha256(path.with_suffix('.bin').read_bytes()).hexdigest()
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
# Rounded case with tangent cylinder corners and inset lips. Y is the top.
def case(x,top,z,w,h,d,r,col,b=.026):
    rings=[]
    b=min(h*.36,r*.59,b)
    for y,k in [(top-h,b),(top-h+b,0),(top-b,0),(top,b)]:
        row=[]
        for j,(sx,sz) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]):
            for i in range(5):
                a=(j+i*.25)*pi*.5
                dx=(w*.5-r)*sx+(r-k)*cos(a)
                dz=(d*.5-r)*sz+(r-k)*sin(a)
                row.append(vertex((x+dx,y,z+dz)))
        if rings:
            prev=rings[-1]
            for i in range(20):
                face((prev[i-1],row[i-1],row[i],prev[i]),col)
        rings.append(row)
    face(rings[0],col)
    face(rings[-1][::-1],col,[(.5+(verts[i][0]-x)/w,.5-(verts[i][1]+z)/d) for i in rings[-1][::-1]])

def disc(x,y,z,r,d,col):
    cyl((x,y,z),r,r,d,col,24,(pi/2,0,0))
def rail(x,y,z,w,c):
    case(x,y,z,w,.049,.097,.046,c,.012)
def pad(spring):
    # The playable origin is the top. Only the rubber tread is above it.
    if spring:
        case(0,-.224,0,3.98,.067,2.38,.26,'ink')
        for k in [-1,1]:
            for j in [-1,1]:
                cyl((k*1.41,-.184,j*.788),.186,.151,.117,'mint',16)
        case(0,-.071,0,3.932,.078,2.338,.263,'ink')
    else:
        case(0,-.107,0,3.938,.221,2.338,.234,'cocoa',.051)
        for k in (-1,1):
            panel(0,-.19,1.173*k,1.75,.066,.059,'mint')
            panel(1.964*k,-.19,0,.051,.066,1.308,'mint')
        case(0,-.061,0,3.974,.061,2.37,.169,'gold',.021)
        # Separate eased slats across the direction of travel.
        for j in range(13):
            x=(j-6)*.301
            case(x,0,0,.299,.081,2.322,.064,'butter' if j%2==0 else 'cocoa',.015)
            for k in (-1,1):cyl((x,.001,1.049*k),.034,.034,.01,'brass',10)
        case(0,.009,0,1.382,.03,1.093,.218,'gold',.01)
        case(0,.015,0,1.247,.018,.968,.163,'butter',.006)
    if spring:
        case(0,-.022,0,3.974,.081,2.37,.237,'gold')
        case(0,0,0,3.707,.038,2.144,.171,'cream',.013)
        for i in [-1,1]:
            rail(0,.009,.912*i,3.069,'gold')
            for j in [-1,1]:
                cyl((j*1.698,.007,.714*i),.063,.063,.021,'brass',12)
        case(0,.015,0,1.413,.022,1.43,.68,'aqua',.006)
        for k in (-1,1):
            for j in (-1,1):
                box((1.14*k,.029,.181*j),(.169,.047,.485),'aqua',(0,-k*j*.604,0),.021)
        for k in [-1,1]:
            for i in [-1,1]:
                box((.197*i,.039,.159*k+.062),(.48,.026,.125),'cream',(0,.473*i,0),.012)
    else:
        for i in [-1,1]:
            case(i*.476,.035,0,.071,.021,.769,.026,'ink')
        case(0,.038,0,.837,.025,.298,.147,'mint')
    finish('airboard' if spring else 'levelboard')
pad(True)
pad(False)
# Balanced freestanding stepping stones with inlaid corners.
case(0,-.104,0,2.96,.171,2.35,.265,'ink',.042)
case(0,-.031,0,3,.091,2.395,.263,'brass')
case(0,0,0,2.95,.067,2.344,.224,'birch')
for i in [-1,1]:
    rail(0,-.147,1.172*i,1.191,'mint')
    for j in [-1,1]:
        cyl((j*1.279,.002,i*.939),.058,.061,.014,'brass',12)
finish('landing')
# Compact portable signal box with an LED strip and rubber rounded feet.
for x in [-.571,.571]:
    for z in [-.334,.334]:
        cyl((x,.065,z),.117,.102,.127,'ink',16)
    link((x,.8,-.25),(x*1.27,1.668,-.291),.054,'ink',n=12)
    orb((x*1.27,1.668,-.291),(.065,.092,.065),'coral',12)
case(0,.732,0,1.765,.62,1.042,.193,'aqua',.103)
case(0,.808,0,1.812,.194,1.079,.217,'cream',.048)
case(0,.876,0,1.624,.107,.945,.213,'mint')
case(0,.642,.454,1.285,.353,.222,.098,'ink')
for i in range(4):disc((i-1.5)*.24,.473,.576,.068,.035,'coral' if i==0 else 'mint')
for i in range(8):case((i-3.5)*.123,.891,0,.062,.032,.464,.03,'aqua')
finish('repeater')
for y,r,h,c in [(.159,.797,.254,'ink'),(.327,.91,.201,'aqua'),(.516,.882,.206,'cream'),(.632,.771,.113,'mint'),(.73,.247,.111,'ink'),(.821,.174,.098,'coral')]:
    cyl((0,y,0),r,r*.981,h,c,32)
for i in [-1,1]:
    disc(i*.197,.357,.888,.061,.079,'coral')
    for j in range(3):link((i*.47,.11,.44),(i*(.43+.173*j),.063,1.06-j*.103),.043,'ink')
finish('sweeper')
# One revolved profile, with a hollow kraft tube and fine turned end faces.
profile=[(.296,-.357),(.306,-.342),(.306,.342),(.296,.357),
         (.134,.357),(.126,.361),(.102,.361),(.102,-.361),
         (.126,-.361),(.134,-.357)]
rows=[]
segments=20
for r,z in profile:
    rows.append([vertex((r*cos(j*tau/segments),r*sin(j*tau/segments),z)) for j in range(segments)])
for i,col in enumerate(('silver','foil','silver','silver','cocoa','cocoa','ink','cocoa','cocoa','silver')):
    lower,upper=rows[i],rows[(i+1)%len(rows)]
    for j in range(segments):
        face([lower[j-1],lower[j],upper[j],upper[j-1]],col,soft=i==1)
# A free, gently rippled sheet breaks up the cylindrical silhouette.
last=None
for i,(x,y) in enumerate(((.282,.05),(.321,-.074),(.354,-.246),(.421,-.378),(.476,-.412))):
    row=[]
    for j in range(7):
        z=(j-3)*.112
        row.append([vertex((x+.013*sin(j*2.7+.63*i)+h,y+.015*cos(j*2+i)-h,z)) for h in (0,.003)])
    if last:
        for j in range(6):
            face([last[j][1],last[j+1][1],row[j+1][1],row[j][1]],'foil')
            face([row[j][0],row[j+1][0],last[j+1][0],last[j][0]],'foil')
    last=row
# Two tiny four-point glints travel in the same instanced draw as the foil.
for x,y in [(-.404,.232),(.363,-.321)]:
    center=vertex((x,y,.318))
    points=[]
    for j in range(8):
        a=j*pi/4
        r=.028 if j%2 else .104
        points.append(vertex((x+r*cos(a),y+1.23*r*sin(a),.318)))
    for j in range(8):face([center,points[j-1],points[j]],'mint')
finish('spool')
# Felt-covered bench with turned feet, curved cushions and contrast piping.
for i in [-1,1]:
    for j in [-1,1]:cyl((1.461*i,.167,.614*j),.118,.148,.334,'birch',16)
case(0,.685,0,3.71,.424,1.56,.312,'navy',.111)
case(0,1.751,-.542,3.696,1.249,.493,.215,'coral',.12)
for i in [-1,1]:
    case(1.692*i,1.217,.107,.468,.786,1.527,.226,'coral',.117)
    case(.737*i,.931,.229,1.446,.331,1.097,.154,'rose',.085)
    case(.743*i,1.594,-.267,1.415,.766,.361,.178,'rose',.102)
    orb((i*.772,1.263,-.078),(.053,.056,.031),'coral')
rail(0,.623,.793,3.228,'butter')
finish('couch')
# Butt-joined sections. The front cap, brass apron and base meet at shared edges.
box((0,-5.375,0),(4,9.79,20),'navy')
box((0,-.35,0),(4,.26,20),'brass')
box((0,-.11,0),(4,.22,20),'birch')
finish('floor')
# Riveted cabinet doors with horizontal vent lines.
case(0,2.281,0,1.652,2.221,1.391,.163,'wool',.061)
for y,h in [(1.412,1.318),(2.251,.791)]:
    case(0,y,.708,1.568,h,.194,.087,'cream',.037)
    case(.539,y-.163,.849,.076,.326,.124,.036,'brass')
case(0,.171,0,1.61,.156,1.36,.134,'ink')
for j in range(3):case(-.441,1.981-.121*j,.822,.402,.047,.061,.024,'aqua')
finish('cooler')


import clubhouse
clubhouse.build(globals())
import attic
attic.build(globals())
import thresholds
thresholds.build(globals())
import secrets_kit
secrets_kit.build(globals())

import habitat
habitat.build(globals())
import furniture
furniture.build(globals())
import motorpool
motorpool.build(globals())
import z7_kit
z7_kit.build(globals())
import z7_finish
z7_finish.build(globals())

for i,obj in enumerate(objects):
    obj.location=(14*(i%5),-15*(i//5),0)
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        area.spaces.active.shading.color_type='TEXTURE'
        area.spaces.active.region_3d.view_distance=55
        area.spaces.active.region_3d.view_location=(25,-29,2)
tex.pack()
bpy.ops.object.select_all(action='DESELECT')
bpy.ops.wm.save_as_mainfile(filepath=str(src/'Atelier.blend'))
