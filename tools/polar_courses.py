"""Write editable Godot levels for the Polar Orbit kit. Run from tools/ with Python 3."""
import math, random, re
from pathlib import Path
from math import sin, cos, pi
root=Path(__file__).resolve().parents[1]
def vec(*v):
    return 'Vector3('+', '.join(f'{x:.5f}' for x in v)+')'

# Coordinates in the course plans are (right, forward, height). Forward = Godot -Z.
def pos(x,f,h):return vec(x,h,-f)
def ext(path):
    if path not in refs: refs[path]=f'm{len(refs)}'
    return 'ExtResource("'+refs[path]+'")'
def sub(name,kind,fields):
    resources[name]=f'[sub_resource type="{kind}" id="{name}"]\n'+fields
    return 'SubResource("'+name+'")'
def node(label,kind,parent='.',p=None,props='',groups=''):
    name=label
    if parent is not None:
        count[label]=count.get(label,0)+1
        if count[label]>1:name+=str(count[label])
    tag=f'type="{kind}"' if '/' not in kind else 'instance='+ext(kind)
    head=f'[node name="{name}"'
    if tag.startswith('type'):head+=' '+tag
    if parent:head+=f' parent="{parent}"'
    if groups:head+=f' groups=["{groups}"]'
    if tag.startswith('instance'):head+=' '+tag
    data=[head+']']
    if p is not None:data.append('position = '+pos(*p))
    if props:data.append(props)
    nodes.append('\n'.join(data))
    return name if parent in [None,'.'] else parent+'/'+name

def model(key,p,s=1,rot=(0,0,0),parent='Scenery'):
    scale=(s,s,s) if isinstance(s,(float,int)) else s
    return node(key.title().replace('_',''),f'assets/polar_orbit/{key}.glb',parent,p,
                f'rotation = {vec(*rot)}\nscale = {vec(*scale)}')
def obj(key,p,props=''):
    return node(key.title().replace('_',''),'objects/'+key+'.tscn','Gameplay',p,props)
def coins(*points):
    for x,f,y in points: obj('coin',(x,f,y+.91))
def star(x,f,y):
    obj('star',(x,f,y+.03))
def stop(x,f,y):
    obj('checkpoint',(x,f,y+.03))
def gate(x,f,y,end=False):
    parent='Scenery'
    if not end:
        parent=node('StartGate','Node3D',parent,(x,f,y),'script = '+ext('objects/start_gate.gd'))
    model('orbit_gate' if space else 'glacier_gate',(x,f,y) if end else (0,0,0),1.08 if end else .93,parent=parent)
    if end:obj('goal',(x,f,y+1.24))
def sweep(x,f,y,speed):
    obj('sweeper',(x,f,y),f'degrees_per_second = {speed}')
def platform(x,f,y,w=10,d=None,disc=False):
    d=d or w
    bank='orbit' if space else 'floe'
    body=node('Mesa' if space else 'Pack','StaticBody3D',section,(x,f,y))
    depth=1.18 if space else max(4.4,y+4.8)
    model(bank+('_disc' if disc else '_bank'),(0,0,0),(w/10,1 if space else depth/7.6,d/10),parent=body)
    if disc:
        outline=[(cos(pi*k/8),sin(pi*k/8)) for k in range(16)]
    else:
        outline=[(.68*sx+.32*cos((k+j/3)*pi/2),.68*sz+.32*sin((k+j/3)*pi/2))
                 for k,(sx,sz) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]) for j in range(4)]
    points=[v for h in (0,-depth) for a,b in outline for v in (a*w*.49,h,b*d*.49)]
    shape=sub('Bank%d'%len(resources),'ConvexPolygonShape3D','points = PackedVector3Array('+', '.join(f'{v:.4f}' for v in points)+')')
    node('Hull','CollisionShape3D',body,props='shape = '+shape)
def disc(x,f,y,d):platform(x,f,y,d,d,True)
def bridge(x,f0,f1,y0,y1,w=5):
    tilt=math.atan2(y1-y0,f1-f0)
    length=math.hypot(y1-y0,f1-f0)
    body=node('Ramp','StaticBody3D',section,(x,(f0+f1)/2,(y0+y1)/2),'rotation = '+vec(tilt,0,0))
    model('ion_bridge' if space else 'ski_bridge',(0,0,0),(w/5,1,length/8),parent=body)
    shape=sub('Plank%d'%len(resources),'BoxShape3D','size = '+vec(w,1,length))
    node('Surface','CollisionShape3D',body,(0,0,-.5),'shape = '+shape)
def lift(x,f,y,dx=0,df=0,dy=0,t=2.4,slip=False):
    moving=bool(dx or df or dy)
    fields='script = '+ext('objects/moving_platform.gd')+'\noffset = '+pos(dx,df,dy)+f'\nduration = {t}' if moving else ''
    body=node('Shuttle' if moving else 'Skate','AnimatableBody3D' if moving else 'StaticBody3D',section,(x,f,y),fields,'slippery' if slip else '')
    model('ion_lift' if space else 'ice_lift',(0,0,0),parent=body)
    shape=sub('Pad','CylinderShape3D','radius = 2.04\nheight = 0.88')
    node('Contact','CollisionShape3D',body,(0,0,-.44),'shape = '+shape)
def side(start,end,f,y):
    node('Traverse','Area3D','Gameplay',((start+end)/2,f,y+3),
        'script = '+ext('objects/side_scroll_zone.gd')+'\nsize = '+vec(end-start,24,9)+
        '\ncamera_distance = 15.0\ncamera_pitch_degrees = -10.0\ncamera_fov = 43.0\ncamera_height = 1.4\nrecenter_on_exit = false')
def phase(name):
    global section
    section=node(name,'Node3D')
def start(i):
    global refs,resources,nodes,space,count
    space=i==9
    refs={};resources={};nodes=[];count={}
    src=(root/f'levels/level_{i:02}.tscn').read_text('utf-8')
    title=re.search('(?m)^level_title = (.*)',src)[1]
    node(f'Level{i:02}','Node3D',None,props='script = '+ext('levels/level.gd')+
         f'\nlevel_title = {title}\nnext_level = "res://levels/level_{i+1:02}.tscn"\nguided_route = true\ntime_limit = 270.0')
    if space:
        sub('Upper','ShaderMaterial','shader = '+ext('levels/moon_sky.gdshader')+'''
shader_parameter/base_color = Color(0.047,0.038,0.16,1)
shader_parameter/band_color = Color(0.18,0.10,0.36,1)
shader_parameter/nebula_color = Color(0.31,0.13,0.49,1)''')
        mood='''ambient_light_source = 2
ambient_light_color = Color(0.74,0.72,1,1)
ambient_light_energy = 1.05
reflected_light_source = 1'''
    else:
        sub('Upper','ProceduralSkyMaterial','''sky_top_color = Color(0.08,0.42,0.88,1)
sky_horizon_color = Color(0.72,0.94,1,1)
ground_bottom_color = Color(0.12,0.39,0.70,1)
ground_horizon_color = Color(0.72,0.94,1,1)
sky_curve = 0.31''')
        mood='''ambient_light_source = 3
fog_enabled = true
fog_light_color = Color(0.62,0.87,1,1)
fog_density = 0.0045
fog_sky_affect = 0.0'''
    sub('Sky','Sky','sky_material = SubResource("Upper")')
    env=sub('Air','Environment','background_mode = 2\nsky = SubResource("Sky")\n'+mood)
    node('Environment','WorldEnvironment',props='environment = '+env)
    node('Sun','DirectionalLight3D',props='rotation = Vector3(-0.88,-0.56,0)\nlight_energy = 1.28\ndirectional_shadow_max_distance = 38.0')
    node('HUD','ui/hud.tscn')
    node('Player','player/player.tscn','.',(0,0,.12),'kill_height = '+('-8.0' if space else '-4.15'))
    node('Scenery','Node3D')
    node('Gameplay','Node3D')
    node('Follow','Area3D','Gameplay',(12,72,5),'script = '+ext('objects/camera_zone.gd')+
         '\nsize = Vector3(180, 62, 260)\npitch_degrees = -31.0\ndistance = 10.4')
    gate(0,3,0)
def write_scene(path):
    def reference(path,id):
        kind={'tscn':'PackedScene','gd':'Script','gdshader':'Shader','glb':'PackedScene'}[path.split('.')[-1]]
        return f'[ext_resource type="{kind}" path="res://{path}" id="{id}"]'
    data=['[gd_scene format=3]','\n'.join(reference(p,k) for p,k in refs.items()),*resources.values(),*nodes]
    path.write_text('\n\n'.join(data)+'\n',encoding='utf-8',newline='\n')
def save(i):
    write_scene(root/f'levels/level_{i:02}.tscn')
    print(i,len(nodes),'nodes',count.get('Coin'),'coins',count.get('Star'),'stars')

def fjord(x0,x1,last,seed):
    rng=random.Random(seed)
    mat=sub('Water','ShaderMaterial','shader = '+ext('materials/fjord.gdshader'))
    surface=sub('Bay','PlaneMesh','size = Vector2(640, 640)\nmaterial = '+mat)
    node('Lagoon','MeshInstance3D','Scenery',((x0+x1)/2,last/2,-4.32),f'mesh = {surface}\ncast_shadow = 0')
    for s,x in [(-1,x0),(1,x1)]:
        for f in range(-22,last+48,19):
            model('ice_shelf',(x+s*rng.uniform(29,40),f,-5),rng.uniform(1.3,2.1),(0,pi/2+rng.uniform(-.25,.25),0))
            bank_x=x+s*rng.uniform(13,23)
            model('floe_disc',(bank_x,f+4,-3.78),(1.2,.35,.96))
            if f%3==0:model('penguins',(bank_x,f+4,-3.78),1.25,(0,-s*.95,0))

        for f in range(0,last+10,9):
            model('floe_bank',(x+s*rng.uniform(7,22),f+rng.uniform(-3,3),-4.02),
                  (rng.uniform(.24,.56),.23,rng.uniform(.16,.4)),(0,rng.uniform(-2,2),0))
    for x in range(x0-32,x1+43,20):
        model('ice_shelf',(x,last+34,-5),rng.uniform(1.2,2.3))
    for x,f in [(x0-18,18),(x1+15,last-24),(x0-16,last-13)]:
        model('floe_disc',(x,f,-3.4),(1.1,.38,1.1))
        model('weather_lab',(x,f,-3.4),1.4,(0,.6,0))
def basecamp(x,f,y):
    model('snow_fir',(x-4.3,f+1.6,y),1.08)
    model('snow_fir',(x-5.3,f-.3,y),.63)
    model('penguins',(x+4.4,f+.5,y),.82,(0,-.55,0))
def cosmos():
    rng=random.Random(44)
    for x,f,y,size,rot in [(-34,68,1,12,.32),(101,182,-11,19,-.58)]:
        model('ring_world',(x,f,y),size,(.32,0,rot))
    for x,f,y,size in [(35,58,-16,8),(-22,207,7,18)]:
        model('aurora',(x,f,y),size,(.1,.2,-.43))
    for i in range(34):
        f=rng.uniform(-10,204)
        x=rng.choice([rng.uniform(-65,-23),rng.uniform(54,85)])
        model('meteor',(x,f,rng.uniform(-34,18)),rng.uniform(.65,4.1),(rng.random(),rng.random(),rng.random()))
    for i in range(18):
        model('meteor',(rng.uniform(-18,50),rng.uniform(0,170),rng.uniform(-32,-13)),rng.uniform(.7,3.8),(rng.random(),1,rng.random()))
    for x,f,y in [(13,17,1),(-15,49,6),(15,101,8),(64,123,3)]:
        model('relay',(x,f,y),.82,(.12,-.45,.45))
def outcrop(x,f,y):
    model('geodes',(x,f,y),.88,(0,.3,0))
    model('geodes',(x+.9,f-.73,y),.46,(0,1.1,0))

def bay():
    start(2)
    phase('Ki_Approdo')
    platform(0,2,0,14,14)
    basecamp(0,2,0)
    model('rescue_boat',(-13,15,-4.3),1.18,(0,.44,0))
    bridge(0,8.85,17.1,0,1.45)
    platform(0,22,1.45,12,10)
    model('penguins',(-3.9,22,1.45),.86)
    disc(9.8,23,2.35,5.4)
    star(9.8,23,2.35)
    coins((0,5,0),(0,9,.1),(0,13,.72),(0,17,1.45),(0,22,1.45),(5,23,1.45),(0,26,1.45))
    phase('Sho_Lastre')
    lift(0,31,1.44,slip=True)
    disc(-1,37.5,1.82,6)
    lift(-2,44,1.77,slip=True)
    platform(-2,53.5,1.8,14,12)
    model('weather_lab',(-6.2,56,1.8),.82,(0,.52,0))
    stop(-2,51,1.8)
    coins((0,31,1.44),(-1,37.5,1.82),(-2,44,1.77),(-2,48.8,1.8),(1,53.5,1.8))
    phase('Ten_Traversata')
    side(1,38,53.5,2)
    lift(8.7,53.5,1.85,slip=True)
    disc(15.6,53.5,2.52,6)
    lift(22.5,53.5,2.52,dx=3.55)
    disc(32.6,53.5,2.5,6)
    platform(43.6,53.5,2.6,14,13)
    coins((8.7,53.5,1.85),(15.6,53.5,2.52),(24.3,53.5,3.7),(32.6,53.5,2.5),(40,53.5,2.6),(43.6,56,2.6))
    star(15.6,53.5,4.65)
    model('rescue_boat',(19,71,-4.3),1.6,(0,1.25,0))
    model('penguins',(48,51,2.6),.85)
    stop(43.6,58,2.6)
    phase('Ketsu_Faro')
    bridge(43.6,59.86,68.12,2.6,4)
    disc(43.6,74,4,12)
    sweep(43.6,74,4,49)
    lift(43.6,84,3.88,slip=True)
    lift(43.6,90.5,3.8,df=3.5)
    platform(43.6,102,3.7,14,10)
    disc(33,103,4.6,5.2)
    star(33,103,4.6)
    model('snow_fir',(48.5,102,3.7),1.28)
    bridge(43.6,106.9,115.1,3.7,5.2)
    platform(43.6,121,5.2,16,12)
    basecamp(43.6,121,5.2)
    gate(43.6,122,5.2,True)
    coins((43.6,63,3.2),(43.6,68,4),(41.2,72,4),(41.2,76,4),(43.6,79,4),(43.6,84,3.88),(43.6,92,4.65),(43.6,100,3.7),(38,102,3.7),(43.6,107,3.7),(43.6,111,4.45),(43.6,116,5.2))
    fjord(-7,49,125,17)
    save(2)

def summit():
    start(4)
    phase('Ki_CampoBase')
    platform(0,2,0,15,14)
    basecamp(0,1,0)
    model('weather_lab',(-5,5,0),.78,(0,.34,0))
    lift(0,12.6,0,dy=2.9)
    platform(0,21,3.4,13,10)
    stop(0,20,3.4)
    model('snow_fir',(4,22,3.4),1.2)
    coins((0,5,0),(0,8,0),(0,12.6,2.9),(0,17,3.4),(-3,21,3.4))
    phase('Sho_Cresta')
    side(-39,-3,21,5)
    disc(-11,21,4.3,6)
    lift(-18,21,4.3,dy=2.8)
    disc(-25.2,21,7.35,6.6)
    lift(-32.8,21,7.21,slip=True)
    platform(-43,21,7,14,12)
    model('penguins',(-48,20,7),.88)
    star(-18,21,9.12)
    coins((-6,21,3.4),(-11,21,4.3),(-18,21,6.4),(-25,21,7.35),(-32.8,21,7.21),(-39,21,7),(-43,25,7))
    phase('Ten_Bivio')
    bridge(-43,26.86,35.14,7,8.5)
    platform(-43,40,8.5,16,10)
    stop(-43,39,8.5)
    # Left route has a broad turntable. The short right route rewards timing.
    disc(-47,53,8.5,12)
    sweep(-47,53,8.5,-67)
    lift(-38,49,8.5,df=2)
    lift(-38,58,8.6,dy=1.5)
    star(-38,58,10.12)
    platform(-43,67,9,16,12)
    obj('heart_pickup',(-48,68,9.8))
    model('rescue_boat',(-26,61,-4.31),1.48,(0,-.32,0))
    coins((-43,31,7.75),(-43,35,8.5),(-47,44,8.5),(-38,44,8.5),(-49,51,8.5),(-49,55,8.5),(-47,58,8.5),(-38,50,9.1),(-45,64,9),(-43,70,9))
    phase('Ketsu_Osservatorio')
    lift(-43,77,9,dy=3)
    platform(-43,86,12.35,14,10)
    stop(-43,85,12.35)
    side(-40,-8.7,86,13)
    lift(-32.3,86,12.35,dx=3)
    disc(-23,86,13,6)
    lift(-16.1,86,13,dy=2.7)
    platform(-6,86,15.9,12,12)
    bridge(-6,91.88,101.12,15.9,17.2)
    platform(-6,107,17.2,18,12)
    model('weather_lab',(-11.5,109,17.2),1.02,(0,.45,0))
    model('penguins',(0,106,17.2),1.1)
    disc(3.3,86,16.9,5)
    star(3.3,86,16.9)
    gate(-6,108,17.2,True)
    coins((-43,77,11.8),(-43,82,12.35),(-39,86,12.35),(-31,86,13.2),(-23,86,13),(-16,86,15.4),(-9,86,15.9),(-1,86,15.9),(-6,91,15.9),(-6,96,16.48),(-6,102,17.2))
    fjord(-51,7,111,68)
    save(4)

def orbit():
    start(9)
    phase('Ki_Hangar')
    platform(0,2,0,15,14)
    outcrop(-4.9,3,0)
    outcrop(5.2,.3,0)
    model('courier',(-10,16,-3.6),1.2,(.12,.36,-.24))
    bridge(0,8.85,19.18,0,2.4)
    disc(0,25,2.4,12)
    lift(9.7,25,2.4,dy=2.3)
    disc(16.7,25,5,6.6)
    star(16.7,25,5)
    outcrop(-4,26,2.4)
    coins((0,5,0),(0,9,.1),(0,14,1.2),(0,19,2.4),(0,24,2.4),(5,25,2.4),(9.7,25,4.7),(0,29,2.4))
    phase('Sho_Acceleratore')
    obj('conveyor',(0,37,1.7),'tiles_long = 6\ntiles_wide = 2\nspeed = 2.8')
    platform(0,50,2.45,12,10)
    stop(0,48,2.45)
    lift(-2,59,2.6,df=4.5)
    disc(-3,71,3.55,11)
    sweep(-3,71,3.55,64)
    platform(-3,84,4.1,13,11)
    stop(-3,82,4.1)
    coins((0,33,2.4),(0,37,2.4),(0,41,2.4),(0,44,4),(0,52,2.45),(-2,61,3.4),(-3,66.8,3.55),(-.75,70,3.55),(-.75,73,3.55),(-3,75.6,3.55),(-3,79.7,4.1),(1,84,4.1))
    phase('Ten_Orbita')
    side(.1,46,84,4)
    lift(7.5,84,4.1,dx=3.2)
    disc(17.2,84,4.85,6.6)
    lift(24.4,84,4.85,dy=2.75)
    disc(31.3,84,7.88,6.4)
    lift(38.7,84,7.8,dx=1.6,dy=-2)
    platform(50,84,5.7,14,13)
    star(31.3,84,10.05)
    outcrop(55,83,5.7)
    coins((9,84,4.9),(17.2,84,4.85),(24.4,84,7.3),(31.3,84,7.88),(39,84,8),(45,84,5.7),(50,88,5.7))
    phase('Ketsu_Lancio')
    obj('conveyor',(50,95.5,5),'tiles_long = 5\ntiles_wide = 2\nspeed = 3.4')
    disc(49,109,5.8,12)
    sweep(49,109,5.8,-73)
    stop(49,113,5.8)
    disc(38,109,6.9,6)
    star(38,109,6.9)
    lift(48,119.3,5.8,df=3.4,dy=1.84)
    disc(46,129,8,6)
    lift(45,136.5,8,df=3)
    platform(45,149,8,18,14)
    model('courier',(39,151,8),1.12)
    outcrop(51,149,8)
    gate(45,150,8,True)
    coins((50,92,5.7),(50,96,5.7),(50,100,5.7),(49,102,7.1),(46.5,107,5.8),(44,109,5.8),(46.5,111,5.8),(48,121,7.3),(46,129,8),(45,138,8.65),(45,144,8))
    cosmos()
    save(9)

def modules():
    global refs,resources,nodes,space,count,section
    folder=root/'assets'/'polar_orbit'/'modules'
    folder.mkdir(exist_ok=True)
    for space in (False, True):
        prefix='Orbit' if space else 'Polar'
        for label,build in [
            ('Bank', lambda:platform(0,0,0)),
            ('Disc', lambda:disc(0,0,0,6)),
            ('Bridge', lambda:bridge(0,-4,4,0,0)),
            ('Ramp', lambda:bridge(0,0,8,0,1.5)),
            ('Lift', lambda:lift(0,0,0,dy=2.8)),
            ('Shuttle', lambda:lift(0,0,0,dx=3.5)),
        ]:
            refs={};resources={};nodes=[];count={};section='.'
            node(prefix+label,'Node3D',None)
            build()
            write_scene(folder/(prefix+label+'.tscn'))

if __name__=='__main__':
    modules()
    bay()
    summit()
    orbit()

