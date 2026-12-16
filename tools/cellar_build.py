"""Blender 4.4 --background --factory-startup --python cellar_build.py -- <project root>
Build the cellar kit. Coordinates in metres, upright Y, front +Z, origin at grade.
"""
import bpy, sys, random, json, math
from math import sin,cos,pi,tau,atan2,hypot
from mathutils import Vector,Euler
from pathlib import Path
sys.dont_write_bytecode=True
sys.path.insert(0,str(Path(__file__).parent))
from cellar_atlas import SWATCHES,CELL,PAD,make
base=Path(sys.argv[sys.argv.index('--')+1]).resolve()
folder=base/'assets'/'cellar'
src=base/'tools'/'blender_sources'
for d in (src,folder):d.mkdir(parents=True,exist_ok=True)
(src/'.gdignore').touch()
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
atlas=folder/'Cellar.png'
make(atlas)
tex=bpy.data.images.load(str(atlas))
mat=bpy.data.materials.new('Cellar')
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
# All coordinates are in metres with +Z pointing towards the side camera.
def disk(x,y,z,r,d,col,n=20):
    cyl((x,y,z),r,r,d,col,n,(pi/2,0,0))
def cable(points,r=.032,c='ink'):
    for a,b in zip(points,points[1:]):link(a,b,r,c,n=8)
def plush(x,y,z,w,h,d,c,rounding=.14):
    # Rounded rectangular contour, piped seams and a pillowed front.
    rows=[]
    for depth,inset in [(-d*.5,rounding*.4),(-d*.28,0),(.28*d,0),(.469*d,rounding*.38),(.5*d,rounding*.85)]:
        row=[]
        for i,(dx,dy) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]):
            for j in range(5):
                a=(i+j/4)*pi/2
                rad=rounding-inset
                row.append(vertex((x+dx*(w*.5-rounding)+cos(a)*rad,y+dy*(h*.5-rounding)+sin(a)*rad,z+depth)))
        if rows:
            last=rows[-1]
            for i in range(len(row)):
                face((last[i-1],last[i],row[i],row[i-1]),c,soft=True)
        rows.append(row)
    face(rows[0][::-1],c)
    face(rows[-1],c,[(.5+(verts[i][0]-x)/w,.5+(verts[i][2]-y)/h) for i in rows[-1]])
def lamp(x,y,z):
    link((x,y,z),(x,7.44,z),.029,'boot')
    cyl((x,y+.175,z),.146,.146,.36,'brass')
    lathe((x,y,z),[(-.41,.627,.627),(-.32,.592,.592),(0,.31,.31),(.051,.133,.133)],'teal',20)
    cyl((x,y-.403,z),.645,.645,.069,'brass',20)
    cyl((x,y-.454,z),.56,.56,.054,'lamp',20)
    orb((x,y-.467,z),(.236,.183,.236),'lamp',14)
def window(x,y,z):
    panel(x,y,z,3.54,1.74,.29,'beam')
    panel(x,y,z+.17,3.27,1.52,.092,'moon')
    for j in [-1,0,1]:panel(x+j*.854,y,z+.25,.067,1.55,.067,'cedar')
    panel(x,y-.88,z+.21,3.86,.164,.625,'cedar')
def shell(kind):
    panel(0,1,-.28,12,25,.5,'plaster',0)
    for i in [-1,1]:
        panel(3*i,3.65,0,6,7.6,.184,'greenbrick' if kind in (0,1,4) else 'brick',0)
        panel(5.823*i,2,.163,.331,13,.4,'beam')
        panel(5.823*i,2,.384,.139,13,.069,'cedar')
        for y in [.29,3.05,6.51]:
            panel(5.823*i,y,.395,.402,.163,.125,'brass')
            disk(5.823*i,y,.484,.047,.067,'iron',8)
    panel(0,-.415,1.485,12,.84,3.31,'walnut')
    panel(0,-2.16,1.42,12,3,3.14,'beam',0)
    panel(0,.202,.269,12,.327,.352,'oak')
    panel(0,7.57,.63,12,.516,1.57,'walnut')
    for j,c in enumerate(['copper','steel']):
        y=6.89+j*.339
        link((-6,y,.47),(6,y,.47),.139,c,n=12)
        for x in [-4.3,1.3,4.2]:link((x-.11,y,.47),(x+.11,y,.47),.186,'brass',n=10)
    if kind==0:
        lamp(-2.39,6.54,1.54)
        lamp(3.22,5.64,1.42)
    else:
        lamp(-3.59,6.16,1.62)
        lamp(3.59,6.16,1.62)
    for i in [-1,1]:
        panel(i*3,.018,1.42,6,.048,3,'oak',0)
def books(x,y,z,n):
    for j in range(n):
        h=rng.uniform(.451,.814)
        c=rng.choice(['wine','jade','gold','aqua','coral','sage','blueprint','denim'])
        panel(x+.229*j,y+h*.5,z,.215,h,.434,c,.014)
        for f in [.16,.76]:panel(x+.229*j,y+h*f,z+.226,.183,.033,.019,'brass',0)
def library(x,wide=3.38):
    panel(x,2.4,.327,wide,4.8,.29,'beam')
    for i in [-1,1]:panel(x+i*(wide*.5-.073),2.41,.815,.156,4.8,.947,'oak')
    for j in range(6):
        y=.13+j*.928
        panel(x,y,.832,wide+.05,.118,1.04,'cedar')
        if j==5:continue
        if j in [0,3]:
            for i in [-1,1]:
                panel(x+i*.247*wide,y+.447,.892,wide*.432,.726,.81,'box',.034)
        else:books(x-wide*.5+.303,y+.061,1,int((wide-.38)/.229))
    panel(x,4.923,.79,wide+.22,.254,1.12,'maple')
    panel(x,4.776,1.371,wide+.105,.056,.043,'brass')
    for i in [-1,1]:
        panel(x+i*(wide*.5-.066),2.412,1.317,.123,4.762,.102,'walnut')
        for j in [0,3]:
            xc=x+i*.247*wide
            y=.571+j*.928
            panel(xc,y,1.325,wide*.416,.664,.074,'cedar',.027)
            panel(xc,y,1.376,wide*.371,.551,.046,'oak')
            panel(xc,y,1.425,.491,.192,.066,'brass')
            panel(xc,y,1.464,.373,.115,.019,'linen',0)
            panel(xc,y-.196,1.442,.383,.059,.079,'walnut')
def board():
    x,y=-2.421,3.58
    panel(x,y,.355,6.179,4.38,.333,'walnut')
    panel(x,y,.547,5.931,4.11,.098,'cork')
    for i in [-1,1]:
        panel(x,y+i*2.087,.606,6.141,.088,.097,'brass')
        panel(x+2.993*i,y,.602,.075,4.184,.101,'cedar')
    points=[]
    for j,(u,v,c) in enumerate([(-2.06,1.21,'moon'),(-.55,1.32,'paper'),(1.76,1.18,'blueprint'),(1.846,-.77,'moon'),(.32,-1.07,'paper'),(-1.51,-.89,'blueprint'),(.14,.306,'globe')]):
        a=(-1)**j*(.108+.029*(j%3))
        m=x+u
        h=y+v
        box((m,h,.64),(1.281,1.062,.037),'paper',(0,0,a))
        if c=='paper':
            for k in range(6):box((m,h+.283-.112*k,.675),(1.033 if k!=5 else .77,.051,.041),'steel',(0,0,a))
        else:
            box((m,h+.088,.688),(1.126,.733,.033),c,(0,0,a))
            if j in (0,3,6):
                disk(m,h+.131,.73,.275,.035,'ball' if j==6 else 'gold')
                if j==0:link((m-.46,h,.766),(m+.46,h+.21,.766),.027,'chalk')
        points.append((m,h+.401,.794))
        orb((m,h+.403,.797),(.077,.078,.073),'pins',10)
    for i,j in [(0,5),(0,6),(1,3),(6,2),(2,3),(3,4),(4,5),(1,5),(5,6)]:
        a,b=points[i],points[j]
        cable([a,((a[0]+b[0])*.5,(a[1]+b[1])*.5-.124,.888),b],.029,'pins')
    for j in range(3):
        panel(-4.37+j*1.65,.587,1.286,1.47,1.11,1.43,'box')
def computer():
    panel(3.17,1.493,1.84,5.11,.205,2.29,'cedar',.083)
    for x in [1.046,5.342]:
        panel(x,.761,1.813,.206,1.469,1.882,'walnut')
        panel(x,.19,1.823,.248,.199,1.974,'brass')
    panel(4.427,.724,1.673,1.46,1.403,1.69,'teal')
    for j in range(3):
        panel(4.43,.271+j*.435,2.561,1.347,.391,.181,'aqua')
        panel(4.43,.297+j*.435,2.687,.412,.081,.099,'brass')
    x=2.69
    panel(x,1.707,1.632,1.482,.245,1.188,'iron')
    plush(x,2.701,1.49,2.476,1.945,1.557,'shell',.229)
    plush(x,2.736,2.28,2.209,1.606,.197,'boot',.181)
    plush(x-.06,2.769,2.424,1.961,1.361,.115,'crt',.116)
    disk(x+.911,1.891,2.39,.052,.075,'electric')
    panel(4.699,2.534,1.707,.904,1.856,1.415,'shell',.098)
    for j in range(3):
        panel(4.702,3.223-j*.203,2.449,.727,.169,.071,'iron')
        panel(4.702,3.248-j*.203,2.491,.557,.024,.021,'ink')
    disk(4.68,2.21,2.461,.137,.08,'steel')
    disk(4.68,2.21,2.518,.066,.029,'electric')
    for j in range(5):panel(4.711,1.77+j*.05,2.435,.577,.027,.049,'boot')
    box((2.577,1.663,2.723),(1.896,.102,.52),'shell',(.18,0,0),.043)
    for j in range(3):
        for k in range(11):panel(1.788+k*.158,1.764-j*.028,2.571+j*.141,.134,.078,.118,'steel' if k%4 else 'ink',.012)
    orb((3.994,1.714,2.742),(.138,.106,.213),'porcelain')
    cyl((1.161,1.811,2.36),.192,.216,.44,'ruby',16)
    cyl((1.161,2.036,2.36),.162,.166,.024,'walnut',16)
    for j in range(4):panel(1.22,1.697+.143*j,1.378,.882,.139,.559,'pages')
    for i in range(3):
        cable([(1+i*.36,1.41,1.64),(1.27+i*.32,.681-i*.19,1.64),(2.62,.31-i*.125,1.504),(4.9,1.536,1.504)],.036,'boot')
    for j in range(3):
        box((1.631+j*1.465,4.421+.313*sin(j*4),.256),(.839,.989,.081),'blueprint' if j!=1 else 'paper',(0,0,.151*(-1)**j))
    # Radio receiver with a live activity strip.
    panel(2.42,3.815,1.58,1.253,.285,.684,'boot')
    for i in [-1,1]:link((2.42+i*.529,3.87,1.53),(2.42+i*.698,4.51,1.53),.035,'ink')
    for j in range(5):panel(2.051+j*.174,3.812,1.936,.093,.058,.035,'electric')
def couch(x,c):
    for k in [-1,1]:
        cyl((x+1.97*k,.215,2.4),.098,.124,.41,'walnut')
    plush(x,.486,1.521,4.95,.584,2.02,'wine',.24)
    for k in [-1,1]:
        plush(x+1.075*k,1.498,1.028,2.146,1.799,1.001,c,.271)
        plush(x+1.072*k,.89,2.035,2.125,.563,1.574,c,.217)
        plush(x+2.378*k,1.069,1.681,.64,1.414,2.188,c,.294)
        for j in [-1,1]:disk(x+1.078*k+j*.443,1.845,1.541,.053,.059,'wine')
    box((x-1.357,1.611,1.964),(.944,.943,.33),'cushion',(0,.04,.255),.139)
    box((x+1.479,1.68,1.899),(.994,.961,.33),'denim',(-.195,0,-.219),.149)
    for k in [-1,1]:
        panel(x+1.072*k,.794,2.823,1.844,.033,.031,'linen',.009)
        for j in [-1,1]:disk(x+1.078*k+j*.443,1.51,1.551,.045,.041,'brass')
    panel(x,.056,2.911,5.83,.061,2.03,'rug')
def tv(x):
    panel(x,.592,1.682,3.422,1.12,1.928,'walnut',.09)
    panel(x,.682,2.652,3.181,.689,.077,'beam')
    for j in range(4):
        panel(x-.727,.429+.169*j,2.698,1.187,.142,.08,['wine','box','jade','gold'][j])
    plush(x,2.321,1.477,3.415,2.395,1.723,'oak',.244)
    plush(x-.26,2.362,2.338,2.565,2.034,.239,'boot',.201)
    plush(x-.26,2.37,2.483,2.353,1.809,.178,'tv',.218)
    panel(x+1.272,2.307,2.362,.487,1.998,.132,'beam')
    for j in range(2):
        disk(x+1.281,2.994-.471*j,2.479,.192,.172,'brass')
        box((x+1.281,2.994-.471*j,2.581),(.054,.272,.058),'boot',(0,0,.621*j))
    for j in range(7):panel(x+1.271,1.538+.091*j,2.453,.323,.037,.083,'ink')
    for k in [-1,1]:
        link((x,3.524,1.446),(x+k*.881,4.391,1.481),.033,'chrome')
        orb((x+k*.881,4.391,1.481),(.066,.066,.066),'red',8)
def tank(x,z,s,c):
    lathe((x,0,z),[(0,.91*s,.91*s),(.255*s,1.042*s,1.042*s),(3.487*s,1.042*s,1.042*s),(3.787*s,.895*s,.895*s),(3.951*s,.484*s,.484*s)],c,28)
    for y in [.237,1.29,3.266]:cyl((x,y*s,z),1.079*s,1.079*s,.151*s,'iron',24)
    cyl((x,4.138*s,z),.34*s,.34*s,.808*s,'steel',16)
    disk(x,2.537*s,z+1.062*s,.477*s,.216*s,'brass',24)
    disk(x,2.537*s,z+1.192*s,.39*s,.078*s,'gauge',24)
    panel(x,.828*s,z+1.027*s,.861*s,.642*s,.226*s,'boot')
    for j in range(3):panel(x,.692*s+j*.127*s,z+1.166*s,.59*s,.066*s,.07*s,'lamp')
def plumbing(x,y,z,side):
    cable([(x,y,z),(x,y+.26,z),(x+.26*side,y+.53,z),(x+side*1.26,y+.53,z),(x+side*1.53,y+.8,z),(x+side*1.53,6.91,z)],.164,'copper')
    for j in [0,1]:cyl((x+side*1.53,5.916+.564*j,z),.198,.198,.13,'brass',12)
def laundry(x):
    plush(x,1.422,1.722,2.856,2.841,2.448,'porcelain',.17)
    for i,(r,c) in enumerate([(1.031,'steel'),(.942,'chrome'),(.77,'glassblue')]):disk(x,1.261,2.99+i*.065,r,.155,c,28)
    # Brushed rim, rubber seal and recessed drum with reflected light.
    disk(x,1.261,3.187,.73,.079,'boot',36)
    disk(x,1.261,3.236,.655,.057,'glassblue',36)
    for k in range(10):
        a=.37+.099*k
        box((x+.53*cos(a),1.261+.53*sin(a),3.272),(.036,.054,.011),'chalk',(0,0,a))
    panel(x+.856,1.264,3.167,.135,.624,.196,'porcelain',.056)
    for j in range(5):panel(x-.963+j*.115,.219,2.956,.056,.128,.03,'lead')
    panel(x,2.516,2.974,2.476,.398,.157,'lead')
    panel(x-.877,2.525,3.073,.416,.253,.061,'chrome')
    panel(x+.988,2.525,3.074,.391,.181,.045,'ink')
    for j in range(3):panel(x+.881+.106*j,2.526,3.103,.026,.09,.019,'electric')
    lathe((x+.788,2.823,1.456),[(0,.207,.158),(.568,.217,.167),(.711,.123,.119)],'jade',16)
    cyl((x+.788,3.614,1.456),.127,.127,.17,'gold',14)
    for i in range(3):disk(x+.526*i-.55,2.511,3.049,.135,.124,'chalk' if i!=0 else 'lamp')
    for j in range(3):plush(x-.31,2.987+.261*j,1.917,1.564,.248,.95,['ruby','jade','linen'][j],.117)
for kind,name in enumerate(['hq','movies','stacks','pipes','washday','parlor','archive']):
    shell(kind)
    if kind==0:board(); computer()
    if kind==1:
        couch(-2.715,'ruby'); tv(2.941); window(-2.39,4.323,.274)
    if kind==2:
        library(-3.453);library(.005);library(3.582)
    if kind==3:
        for i,x in enumerate([-3.8,0,3.81]):
            tank(x,1.484,1.144 if i==1 else 1,'enamel' if i!=1 else 'copper')
            plumbing(x,4.487 if i!=1 else 5.082,1.484,1 if i!=2 else -1)
    if kind==4:
        laundry(-3.938);laundry(-.961);window(-2.369,4.744,.252);library(2.991,3.843)
    if kind==5:
        tv(-3.478);couch(2.396,'jade');window(2.627,4.451,.27)
    if kind==6:
        library(-3.521); tank(.024,1.581,1.05,'enamel');plumbing(.024,4.643,1.581,1);library(3.62)
    finish('cellar_'+name)


# Open cargo bed. Local origin is the tailgate, with the cab toward +X.
panel(2.824,.596,0,5.864,.432,2.273,'lead',.127)
panel(1.86,.959,0,4.163,.438,2.612,'orange',.115)
panel(1.889,1.197,0,4.241,.129,2.554,'oak')
panel(1.925,2.338,-1.2,4.19,2.392,.127,'enamel')
panel(3.802,2.342,0,.172,2.408,2.547,'aqua')
panel(1.898,3.588,0,4.194,.164,2.721,'shell')
# Sliding shutter and open bay show the next load.
panel(2.733,2.365,1.188,2.269,2.262,.136,'porcelain')
panel(2.733,2.237,1.28,1.999,1.417,.07,'export')
for y in [1.32,3.374]:panel(1.876,y,1.256,4.17,.145,.139,'chrome')
for x in [-.159,1.591,3.862]:panel(x,2.388,1.252,.119,2.244,.148,'steel')
for j in range(3):panel(.781,3.323-j*.134,1.229,1.611,.118,.185,'teal')
for j in range(3):
    for k in range(2):
        panel(1.281+j*.928,1.699+k*.831,-.44,.891,.784,1.215,'box',.044)
panel(-.258,1.111,0,.354,.214,2.65,'stripes')
for i in [-1,1]:
    panel(.156,1.021,1.317*i,.356,.208,.102,'tail')
    panel(2.198,.686,1.232*i,4.18,.165,.088,'stripes')
plush(4.791,1.561,0,1.914,2.384,2.177,'orange',.256)
plush(4.781,2.148,1.116,1.536,1.041,.103,'lead',.115)
plush(4.814,2.151,1.194,1.327,.879,.079,'glassblue',.111)
panel(5.754,2.174,0,.098,.917,1.958,'glassblue')
panel(4.804,2.791,0,2.022,.18,2.276,'orange',.067)
panel(6.018,1.105,0,.768,.986,2.138,'orange',.154)
panel(6.268,.566,0,.586,.274,2.326,'chrome')
panel(4.462,1.283,1.116,.366,.088,.121,'chrome')
for k in [-1,1]:
    panel(6.327,1.256,.72*k,.181,.351,.563,'lamp')
    panel(5.531,1.911,k*1.364,.247,.424,.202,'lead')
    for x in [.742,4.986]:
        for off,rad,c in [(1.171,.618,'rubber'),(1.347,.418,'steel'),(1.384,.316,'chrome'),(1.419,.144,'iron')]:
            disk(x,.627,k*off,rad,.304 if off<1.2 else .076,c,22)
        for j in range(6):
            a=tau*j/6
            disk(x+.227*sin(a),.627+.227*cos(a),k*1.431,.04,.06,'boot',8)
cyl((.106,3.749,.972),.234,.23,.196,'lead')
finish('cellar_truck')
# Animated warning beacon, with a bright tip.
cyl((0,.138,0),.166,.152,.277,'lamp',14)
orb((0,.271,0),(.153,.101,.153),'lamp',12)
finish('cellar_beacon')
orb(zero,(1,1,1),'ball',36,m=21)
for x,y in [(-.274,.317),(.274,.317),(0,-.116)]:
    z=(1-x*x-y*y)**.5
    orb((x,y,z),(.124,.124,.058),'brass',12)
    orb((x,y,z+.04),(.091,.091,.053),'ink',12)
for i in [-1,1]:
    link((i*.413,.551,.739),(i*.112,.483,.909),.054,'lamp',n=8)
cable([(-.376,-.366,.855),(-.182,-.516,.853),(.18,-.516,.855),(.375,-.366,.856)],.039,'lamp')
finish('cellar_orb')
tank(0,0,1.033,'copper')
finish('cellar_heater')
plush(0,1.853,0,2.372,3.729,1.823,'mint',.19)
for y,h in [(1.257,2.274),(3.069,1.202)]:
    plush(0,y,.912,2.271,h,.241,'porcelain',.096)
    panel(.769,y,1.079,.148,.57,.148,'chrome',.059)
box((-.423,1.488,1.052),(.69,.763,.048),'paper',(0,0,.16))
disk(-.46,1.782,1.105,.085,.081,'pins')
finish('cellar_fridge')
lathe((0,0,0),[(0,.73,.697),(.148,.761,.728),(1.092,.891,.776)],'teal',20)
cyl((0,1.102,0),.916,.926,.106,'gold',22)
for i in [-1,0,1]:orb((i*.39,1.137,.147),(.342,.273,.445),['ruby','cushion','denim'][i+1],10)
finish('cellar_hamper')
panel(0,0,0,1.443,1.757,.048,'paper')
panel(0,0,.049,1.315,1.596,.058,'blueprint')
for k in [-1,1]:box((k*.55,.738,.115),(.48,.131,.062),'box',(0,0,-.688*k))
finish('cellar_print')


for i,obj in enumerate(objects):
    obj.location=(14*(i%5),-15*(i//5),0)
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        area.spaces.active.shading.color_type='TEXTURE'
        area.spaces.active.region_3d.view_distance=55
        area.spaces.active.region_3d.view_location=(25,-29,2)
tex.pack()
bpy.ops.object.select_all(action='DESELECT')
bpy.ops.wm.save_as_mainfile(filepath=str(src/'Cellar.blend'))



