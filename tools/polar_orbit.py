"""Blender 4.4 --background --factory-startup --python polar_orbit.py -- <project>"""
import bpy, sys, math, random
from math import sin, cos, pi, tau
from mathutils import Vector, Euler
from pathlib import Path
out=Path(sys.argv[sys.argv.index('--')+1]).resolve()
sys.dont_write_bytecode=True
assets=out/'assets'/'polar_orbit'
sources=out/'tools'/'blender_sources'
for folder in [assets,sources]: folder.mkdir(parents=True,exist_ok=True)
(sources/'.gdignore').touch()
bpy.ops.wm.read_factory_settings(use_empty=True)
sys.path.insert(0,str(out/'tools'))
from polar_atlas import TILES, SIZE, BORDER, paint
atlas=assets/'PolarAtlas.png'
paint(atlas)
bpy.context.preferences.filepaths.save_version=0
rng=random.Random(310)
white='f5fbff'; ice='85eaff'; sea='1c98cf'; blue='285690'; navy='172746'
red='f24537'; orange='ff7824'; gold='ffbc25'; mint='36ffeb'; teal='14bcb6'
dark='26204b'; grape='523975'; iris='8169c9'; pink='fc418f'; mauve='bc85ec'
silver='a9c5e1'; glass='10609f'
mats=[]
for name,emit in [('Enamel',False),('Beacon',True),('Tungsten',True)]:
    mat=bpy.data.materials.new(name)
    mat.use_nodes=True
    nodes=mat.node_tree.nodes
    bs=nodes.get('Principled BSDF')
    bs.inputs['Roughness'].default_value=.48
    vc=nodes.new('ShaderNodeVertexColor')
    vc.layer_name='Pigment'
    vc.location=(-450,300)
    mat.node_tree.links.new(vc.outputs['Color'],bs.inputs['Base Color'])
    if emit:
        bs.inputs['Emission Color'].default_value=(.0,.62,.85,1) if name=='Beacon' else (1,.62,.22,1)
        bs.inputs['Emission Strength'].default_value=1.6
    mats.append(mat)
vs=[]; fs=[]; colors=[]; rounded=set()
def add(p):
    x,y,z=p
    vs.append((x,-z,y))
    return len(vs)-1
def face(indices,c):
    fs.append(indices); colors.append(c)
def circle(n):
    return [(cos(tau*i/n),sin(tau*i/n)) for i in range(n)]
def rect(r=.22,n=3):
    return [(x*(1-r)+r*cos((i+j/n)*pi/2),z*(1-r)+r*sin((i+j/n)*pi/2))
            for i,(x,z) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]) for j in range(n+1)]
def loft(p,outline,sections,rot=(0,0,0),cap=True,smooth=False):
    m=Euler(rot).to_matrix()
    rows=[]
    for y,a,b,c in sections:
        row=[add(Vector(p)+m@Vector((x*a,y,z*b))) for x,z in outline]
        if rows:
            old=rows[-1]
            for i in range(len(row)):
                if smooth: rounded.add(len(fs))
                face((old[i-1],row[i-1],row[i],old[i]),c if isinstance(c,str) else c[i%len(c)])
        rows.append(row)
    if cap:
        face(rows[0],sections[0][-1])
        face(rows[-1][::-1],sections[-1][-1] if isinstance(sections[-1][-1],str) else sections[0][-1])
def box(p,d,c,r=.12,rot=(0,0,0)):
    x,y,z=[i/2 for i in d]; h=min(.09,y*.48,x*r,z*r)
    loft(p,rect(r,2) if r else [(1,1),(-1,1),(-1,-1),(1,-1)],
         [(-y,x-h,z-h,c),(-y+h,x,z,c),(y-h,x,z,c),(y,x-h,z-h,c)] if h else [(-y,x,z,c),(y,x,z,c)],rot)
def tube(p,a,b,h,c,n=24,rot=(0,0,0)):
    loft(p,circle(n),[(-h/2,a,a,c),(h/2,b,b,c)],rot,smooth=n>=12)
def ball(p,d,c,n=12,rot=(0,0,0)):
    m=max(7,n//2)
    loft(p,circle(n),[(d[1]*sin(a),d[0]*cos(a),d[2]*cos(a),c)
         for a in ((i/m-.5)*(pi-.009) for i in range(m+1))],rot,smooth=True)
def beam(p,q,r,c,n=8):
    a=Vector(p); b=Vector(q); v=b-a
    tube((a+b)*.5,r,r,v.length,c,n,v.to_track_quat('Y','Z').to_euler())
def unwrap(mesh, name):
    """Map end caps from above, project other faces along their dominant axis."""
    layer=mesh.uv_layers.new(name='Atlas')
    for poly,c in zip(mesh.polygons,colors):
        tile='enamel'
        if name.startswith(('orbit_','floe_')) and name.endswith(('_bank','_disc')):
            if poly.center.z>-.01 and poly.normal.z>.99:
                tile='powder' if name.startswith('floe') else 'landing'
            elif poly.center.z<-.72:
                tile='ice' if name.startswith('floe') else 'basalt'
        elif name.endswith('_bridge') and c in (white,iris) and poly.normal.z>.99:
            tile='deck'
        elif name.endswith('_lift') and poly.normal.z>.99 and len(poly.vertices)>8:
            tile='landing'
        elif name=='meteor':
            tile='basalt'
        elif name in ['ring_world','aurora'] and poly.center.length<1.1:
            tile='bands'
        elif name in ['ice_shelf','geodes','snow_fir']:
            tile='powder' if c==white else 'ice'
        elif c in (ice,glass) or (name=='relay' and c in (blue,iris)):
            tile='canopy'
        idx=TILES.index(tile)
        axis=max(range(3),key=lambda j:abs(poly.normal[j]))
        ax,ay=[j for j in range(3) if j!=axis]
        pts=[mesh.vertices[j].co for j in poly.vertices]
        x0=min(v[ax] for v in pts); y0=min(v[ay] for v in pts)
        dx=max(1e-6,max(v[ax] for v in pts)-x0)
        dy=max(1e-6,max(v[ay] for v in pts)-y0)
        longitudes=[math.atan2(-v.y,v.x)/tau+.5 for v in pts] if tile=='bands' else []
        for j,(loop,v) in enumerate(zip(poly.loop_indices,pts)):
            u=(v[ax]-x0)/dx; t=(v[ay]-y0)/dy
            if tile=='bands':
                u=longitudes[j]
                if max(longitudes)-min(longitudes)>.5:
                    u=0.0 if u>.95 else u
                    if sum(longitudes)>len(pts)*.5: u=1.0 if longitudes[j]<.05 else longitudes[j]
                t=.5+math.asin(max(-1,min(1,v.z)))/pi
            elif tile=='enamel' and (len(pts)<5 or name=='penguins'):
                u=.5+.38*math.tanh(v.x)
                t=.5+.38*math.tanh(v.z*.47)
            margin=BORDER/SIZE
            layer.data[loop].uv=((idx%4+margin+u*(1-2*margin))/4,
                                 (1-idx//4+margin+t*(1-2*margin))/2)
def finish(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(vs,[],fs)
    mesh.update()
    if assets.name=='soundstage':
        studio_uv(mesh,colors,leaf_uv,name)
    else:
        unwrap(mesh,name)
    col=mesh.color_attributes.new(name='Pigment',type='BYTE_COLOR',domain='CORNER')
    for m in mats:mesh.materials.append(m)
    for poly,c in zip(mesh.polygons,colors):
        poly.use_smooth=poly.index in rounded
        poly.material_index=2 if c=='ffdf84' else int(c==mint)
        rgb=tuple(x/255 for x in bytes.fromhex(c))+(1,)
        for i in poly.loop_indices:
            if name in ('aurora','ring_world') and poly.center.length<1.1:
                h=mesh.vertices[mesh.loops[i].vertex_index].co.z
                palette=planet_colors[name]
                t=(h+1)*.5*(len(palette)-1)
                k=min(int(t),len(palette)-2)
                rgb=tuple((a+(b-a)*(t-k))/255 for a,b in zip(palette[k],palette[k+1]))+(1,)
            col.data[i].color_srgb=rgb
    ob=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(ob)
    ob.select_set(True); bpy.context.view_layer.objects.active=ob
    bpy.ops.export_scene.gltf(filepath=str(assets/(name+'.glb')),export_format='GLB',use_selection=True,export_yup=True,export_vertex_color='ACTIVE',export_cameras=False)
    ob.select_set(False)
    k=len(bpy.context.scene.objects)-1
    ob.location=((k%5)*19,-(k//5)*20,0)
    vs.clear(); fs.clear(); colors.clear(); rounded.clear()

# Module origins are on the walking surface. Shapes use a consistent 10 m footprint.
for arctic in (True,False):
    for kind,outline in [('bank',rect(.32,6)),('disc',circle(48))]:
        if arctic:
            loft((0,0,0),outline,[(-7.6,4.6,4.6,blue),(-4.3,4.85,4.85,[sea,blue,sea]),(-2.2,4.55,4.55,sea),(-1.83,4.8,4.8,'48c7e9'),(-.64,4.84,4.84,[ice,'42d6f1','56def8']),(-.55,4.8,4.8,ice)])
            loft((0,0,0),outline,[(-.74,4.78,4.78,'8ecaf0'),(-.52,5,5,'c1eaff'),(-.18,5,5,white),(0,4.86,4.86,white)])
            for j,(x,z) in enumerate(outline):
                if j%4==0:
                    h=rng.uniform(.68,1.9)
                    for shift,length in [(0,h),(.25,h*.56)]:
                        tube((4.92*x+shift*z,-.39-length*.5,4.92*z-shift*x),.025,.17,length,ice,9)
            for x,z in [(-3,4.5),(3.8,2.7),(-4.1,-3)]:
                ball((x,-2.25,z),(1.15,.42,1.15),'cdeeff',16)
            finish('floe_'+kind)
        else:
            loft((0,0,0),outline,[(-4.4,1.9,1.9,dark),(-3.55,3.6,3.6,[dark,'36295c',grape]),(-1.2,4.86,4.86,[grape,'62448b','392f6b']),(-.7,4.72,4.72,iris)])
            loft((0,0,0),outline,[(-.78,4.65,4.65,dark),(-.58,4.98,4.98,navy),(-.42,5,5,teal),(-.17,5,5,'d27445'),(0,4.83,4.83,'f4a259')])
            for s in [-1,1]:
                tube((s*2,-3.6,0),1.04,1.35,1.1,navy)
                tube((s*2,-4.24,0),.74,.94,.25,mint)
            finish('orbit_'+kind)
for polar in [True,False]:
    base=blue if polar else dark
    rim=orange if polar else mauve
    signal=gold if polar else mint
    box((0,-.52,0),(5,1,8),base)
    for i in range(8):
        box((0,-.12,i-3.5),(4.95,.24,.975),white if polar else iris,.1)
    for s in [-1,1]:
        box((s*2.35,-.18,0),(.3,.4,8),rim,.04)
        for z in [-3,-1,1,3]:
            box((s*2.52,-.53,z),(.14,.2,1.42),signal,0)
    for z in [-2,0,2]:
        for s in [-1,1]:
            box((s*.44,.013,z),(.98,.024,.23),orange if polar else mint,0,(0,-s*.44,0))
    finish('ski_bridge' if polar else 'ion_bridge')
    for s in [-1,1]:
        x=s*2.65
        box((x,.34,0),(.99,.68,1.3),base)
        box((x,2.02,0),(.65,3,.77),rim)
        for y in [1,1.39,3.2]:
            box((x,y,0),(.71,.2,.84),white)
        beam((x,3.5,0),(s*1.72,4.49,0),.35,rim)
        box((x,2.38,.396),(.29,.91,.05),signal)
    box((0,4.51,0),(4,.62,.83),base)
    box((0,4.55,0),(1.64,1,.98),rim,.38)
    for s in [-1,1]:
        box((0,4.55,s*.50),(.55,.55,.06),signal,.2,(0,0,pi/4))
    finish('glacier_gate' if polar else 'orbit_gate')


# The weather station, wildlife and rescue boat
for s in [-1,1]:
    box((s*1.5,1.1,0),(.62,2.2,3.8),navy)
    for z in [-1.4,1.4]:
        box((s*1.5,.36,z),(.95,.7,1),orange)
box((0,3,0),(5,2.85,4.2),orange,.25)
box((0,2.15,0),(5.09,.24,4.25),white)
for i in [-1,1]:
    for j in [-1,0,1]:
        box((j*1.36,3.23,i*2.08),(1.15,1.02,.16),navy,.28)
        box((j*1.36,3.29,i*2.18),(.95,.75,.07),glass,.25)
        box((i*2.5,3.12,j*1.16),(.12,1,.87),navy,.16)
box((0,4.48,0),(5.35,.49,4.6),white,.22)
tube((0,4.86,0),1.96,1.86,.42,navy,16)
loft((0,5,0),circle(12),[(1.87*sin(i*.38),1.87*cos(i*.38),1.87*cos(i*.38),white) for i in range(5)])
beam((2,4.5,1),(2,7.44,1),.065,navy)
ball((2,7.4,1),(.2,.2,.2),red,8)
box((2.55,7,1),(1.1,.55,.06),red)
finish('weather_lab')
# Three expedition mascots with separate silhouettes, eye masks and winter gear.
for j,(x,z,a,yaw) in enumerate([(0,0,1.08,-.06),(-1.06,.29,.77,.24),(1.05,.34,.72,-.3)]):
    first=len(vs)
    coat=['162449','224463','302345'][j]
    scarf=['ed3240','00acac','ff8728'][j]
    def puff(p,d,c,n=18,rot=(0,0,0)):ball(p,d,c,n,rot)
    puff((0,.634,0),(.558,.64,.466),coat,32)
    puff((0,.594,.17),(.465,.528,.367),'fff6da',28)
    puff((0,1.274,-.017),(.572,.54,.51),coat,36)
    for s in (-1,1):
        puff((s*.236,.109,.22),(.223,.104,.298),'f58320',20)
        for t in [-1,0,1]:
            puff((s*.233+.107*t,.094,.418-.041*abs(t)),(.099,.077,.136),gold,12)
        tilt=(.14,0,-s*.86 if (j==1 and s<0) else s*.42)
        puff((s*(.752 if j==1 and s<0 else .525),.99 if j==1 and s<0 else .736,.016),(.145,.412,.18),coat,20,tilt)
        puff((s*.181,1.266,.331),(.278,.315,.174),white,26)
        puff((s*.2,1.311,.494),(.074,.103,.044),'17142e',18)
        puff((s*.202-.018,1.352,.534),(.022,.028,.012),white,12)
        puff((s*.319,1.193,.474),(.08,.042,.024),'ff8d8a',16)
    puff((0,1.174,.535),(.135,.057,.118),'a73820')
    puff((0,1.211,.535),(.152,.078,.164),gold)
    puff((0,1.137,.526),(.105,.043,.115),orange)
    for y,rad,tint in [(.925,.547,scarf),(1,.542,scarf),(.966,.548,'ffe7ae')]:
        loft((0,y,0),circle(32),[(.066*sin(q),rad+.04*cos(q),rad*.885+.05*cos(q),tint) for q in (i*pi/6 for i in range(-3,4))],smooth=True) if tint==scarf else tube((0,y,0),rad+.043,rad+.043,.024,tint,32)
    box((.261,.793,.501),(.205,.43,.09),scarf,.28,(0,0,.26))
    for k in range(2):box((.297,.641+k*.062,.55),(.198,.029,.012),'ffe5c0',0,(0,0,.26))
    if j==0:
        puff((0,1.61,-.028),(.548,.429,.484),'e92235',32)
        for k in range(28):
            q=tau*k/28
            puff((.524*cos(q),1.643,.471*sin(q)-.022),(.08,.112,.08),'ffe7b0',12)
        puff((-.029,2.079,-.04),(.152,.146,.146),white,24)
        for k in range(8):
            q=tau*k/8
            puff((.102*cos(q)-.029,2.07,.102*sin(q)-.04),(.067,.07,.07),white,12)
    elif j==1:
        for s in [-1,1]:
            puff((s*.23,1.639,.31),(.226,.159,.119),gold,18)
            puff((s*.23,1.652,.351),(.19,.128,.108),navy,18)
            puff((s*.23,1.662,.383),(.16,.104,.085),'1caccf',18)
            puff((s*.23-.043,1.693,.457),(.05,.022,.013),white,10)
    else:
        for s in [-1,1]:
            puff((s*.54,1.353,0),(.137,.209,.191),scarf)
            puff((s*.627,1.353,0),(.065,.125,.129),gold)
        knots=[(.566*cos(pi*k/16),1.378+.481*sin(pi*k/16),0) for k in range(17)]
        for p,q in zip(knots,knots[1:]):beam(p,q,.045,scarf)
    for k in range(first,len(vs)):
        vx,vy,vz=vs[k]
        vs[k]=(x+a*(vx*cos(yaw)-vy*sin(yaw)),-z+a*(vy*cos(yaw)+vx*sin(yaw)),a*vz)
finish('penguins')
for i in range(3):
    h=2.3-i*.43
    tube((0,.85+i*.94,0),1.4-i*.25,.24,h,teal if i==0 else sea,9)
    tube((0,1.18+i*.94,0),1.3-i*.25,.06,h*.94,white,9)
tube((0,.35,0),.33,.26,.7,navy)
finish('snow_fir')
loft((0,0,0),rect(.54),[(-.6,2.3,6,navy),(.68,2.85,7,navy),(1.12,3,7.12,white),(2.35,3.14,7.29,red),(2.5,3.2,7.35,navy)])
box((0,3.8,-1),(4.9,2.65,7),orange)
box((0,5.12,-1),(5.5,.29,7.55),white)
box((0,5.99,.64),(4.35,1.55,3.8),navy)
box((0,6.83,.64),(4.75,.28,4.1),white)
for s in [-1,1]:
    for i in range(5):
        tube((s*2.46,4,-3.6+1.36*i),.38,.38,.16,navy,10,(0,0,pi/2))
        box((s*2.19,6,-.75+.68*i),(.11,1,.52),ice)
    for i in range(3):
        box((1.3*(i-1),6,.64+s*1.92),(1.06,1,.07),ice)
    tube((s*1.15,6,-3.45),.54,.48,1.83,red)
    tube((s*1.15,6.97,-3.45),.49,.49,.28,navy)
beam((0,6.8,0),(0,9.9,0),.094,navy)
box((.9,9.35,0),(1.8,.82,.078),gold)
finish('rescue_boat')
for i in range(5):
    x=(i-2)*3.3; h=rng.uniform(6,14)
    loft((x,0,rng.uniform(-2,2)),circle(15),[(-1,5,5,blue),(h*.52,3.65,4.45,sea),(h*.57,3.67,4.49,ice),(h*.86,2.27,3,ice),(h*.88,2.39,3.12,white),(h*.968,1.47,2.11,white),(h,.9,1.56,white)])
finish('ice_shelf')
# Orbital relay, astronomical bodies, luminous geodes and launch vehicle
for i in range(3):
    x,y,a=[(0,1.22,1),(-.57,.82,.62),(.56,.56,.52)][i]
    rot=(0,0,-x*.79)
    loft((x,y,0),circle(6),[(-1.35*a,.3*a,.3*a,grape),(.72*a,.49*a,.46*a,[pink,mauve,iris] if i else [teal,mint,ice]),(1.33*a,.02,.02,pink if i else mint)],rot)
finish('geodes')
loft((0,0,0),circle(48),[(-.4,.74,.74,navy),(.71,1.22,1.22,navy),(1.3,1.32,1.32,orange),(1.55,1.34,1.34,gold),(5.6,1.34,1.34,white),(6.1,1.26,1.26,red),(6.72,1.08,1.08,red),(7.2,.82,.82,red),(7.79,.39,.39,red),(7.95,.11,.11,orange)],smooth=True)
for y,r,c in [(0,1.03,grape),(.31,1.17,orange),(1.69,1.36,red),(2,1.36,navy),(5.31,1.36,navy),(5.51,1.36,gold)]:
    tube((0,y,0),r,r,.1,c,48)
for i in range(20):
    a=tau*i/20
    ball((1.345*cos(a),2.19,1.345*sin(a)),(.052,.052,.052),silver,10)
for i in range(4):
    a=pi/2*i
    box((1.46*cos(a),1.41,1.46*sin(a)),(1.04,2.87,.42),red,.25,(0,-a,-.25))
    for r,h,c in [(.825,1.33,silver),(.72,1.41,navy),(.595,1.47,teal),(.53,1.49,mint)]:
        beam((cos(a)*1.12,4,sin(a)*1.12),(cos(a)*h,4,sin(a)*h),r,c,36)
finish('courier')
tube((0,0,0),.95,.95,2.15,gold,10,(pi/2,0,0))
tube((0,0,1.11),.78,.78,.28,navy,10,(pi/2,0,0))
tube((0,0,1.29),.39,.38,.14,mint,10,(pi/2,0,0))
beam((-4,0,0),(4,0,0),.14,white)
for s in [-1,1]:
    box((s*3.48,0,0),(4,2.34,.16),white,.05)
    for x in range(5):
        for y in range(3):
            box((s*(1.97+x*.76),(y-1)*.745,.106),(.69,.66,.095),blue if (x+y)%3 else iris,0)
finish('relay')
planet_colors={
    'ring_world':['be3b61','ff7180','ffad62','ffdf92','ff6957','ff986a','ffd88d','fff5cc','ffad63','ff9081'],
    'aurora':['392782','6a47fc','75abff','c88cff','6452d8','897fff','ff94ce','ffd8f2','a784ed','5252bb']}
planet_colors={k:list(map(bytes.fromhex,p)) for k,p in planet_colors.items()}
for name in planet_colors:
    ball((0,0,0),(1,1,1),white,128)
    if name=='ring_world':
        for r,w,c in [(1.178,.021,'ffa45d'),(1.23,.055,'ffc18b'),(1.29,.138,gold),(1.435,.025,'fff0bf'),(1.497,.042,'ffe9bf'),(1.57,.013,'fff3b8'),(1.6,.01,'e99254')]:
            loft((0,0,0),circle(144),[(-.009,r,r,c),(.009,r,r,c),(.009,r+w,r+w,c),(-.009,r+w,r+w,c),(-.009,r,r,c)],cap=False)
    finish(name)
loft((0,0,0),circle(7),[(-1,.41,.38,dark),(-.29,1,1,[grape,dark,'423370']),(.51,.91,.85,[grape,iris,'694f94']),(.94,.38,.49,iris)])
finish('meteor')
for polar in [True,False]:
    tube((0,-.55,0),1.59,2.07,.75,blue if polar else dark,16)
    tube((0,-.23,0),2.08,2.08,.24,orange if polar else mint,16)
    tube((0,-.075,0),2.08,1.99,.15,ice if polar else iris,16)
    tube((0,-.012,0),1.52,1.52,.045,white if polar else navy,16)
    for i in range(4):
        a=i*pi/2
        box((1.23*cos(a),.019,1.23*sin(a)),(.43,.025,.18),orange if polar else mint,0,(0,-a,0))
    finish('ice_lift' if polar else 'ion_lift')
studio=out/'tools'/'studio_props.py'
from studio_atlas import studio_uv,paint_studio
leaf_uv={}
film_map=out/'assets'/'soundstage'/'StudioAtlas.png'
paint_studio(film_map)
polar_mats=mats
mats=[m.copy() for m in polar_mats]
for m in mats:m.name='Stage_'+m.name.split('.')[0]
exec(compile(studio.read_text(encoding='utf-8'),str(studio),'exec'))
deco=out/'tools'/'temple_art.py'
exec(compile(deco.read_text(encoding='utf-8'),str(deco),'exec'))
# Pack both shared material sets for Blender.
images=[bpy.data.images.load(str(p)) for p in (atlas,film_map)]
for image in images:image.pack()
for mat in polar_mats+mats:
    tree=mat.node_tree
    vc=next(n for n in tree.nodes if n.type=='VERTEX_COLOR')
    vc.location=(-690,400)
    tx=tree.nodes.new('ShaderNodeTexImage')
    tx.location=(-690,210)
    tx.image=images[int(mat in mats)]
    mix=tree.nodes.new('ShaderNodeMixRGB')
    mix.blend_type='MULTIPLY'
    mix.location=(-310,280)
    mix.inputs[0].default_value=1
    tree.links.new(vc.outputs['Color'],mix.inputs[1])
    tree.links.new(tx.outputs['Color'],mix.inputs[2])
    tree.links.new(mix.outputs[0],tree.nodes.get('Principled BSDF').inputs['Base Color'])
bpy.ops.wm.save_as_mainfile(filepath=str(sources/'PolarOrbit.blend'))
print("KIT SAVED",len(bpy.context.scene.objects))

