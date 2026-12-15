"""Build the editable scenery of Studio 51. No changes to the playable route."""
from pathlib import Path
import math,random,re
from math import pi,cos,sin
root=Path(__file__).resolve().parents[1]
file=root/'levels'/'soundstage.tscn'
refs={}; sub=[]; nodes=[]; ids={}
rng=random.Random(631)
V=lambda p:'Vector3('+', '.join('%.5g'%x for x in p)+')'
def ref(path):
    if path not in refs:
        kind={'glb':'PackedScene','gd':'Script','gdshader':'Shader'}[path.split('.')[-1]]
        refs[path]=f'[ext_resource type="{kind}" path="res://{path}" id="r{len(refs)}"]'
    return 'ExtResource("'+refs[path].split('"')[-2]+'")'
def res(kind,key,body):
    sub.append(f'[sub_resource type="{kind}" id="{key}"]\n'+body)
    return 'SubResource("'+key+'")'
def group(name):
    global parent
    parent=name
    nodes.append(f'[node name="{name}" type="Node3D" parent="."]')
def node(name,kind,p,rot=(0,0,0),s=1,props='',par=None):
    if isinstance(rot,(int,float)):rot=(0,rot,0)
    if isinstance(s,(int,float)):s=(s,s,s)
    ids[name]=ids.get(name,0)+1
    if ids[name]>1:name+=str(ids[name])
    par=par or parent
    desc=f'type="{kind}" parent="{par}"' if '/' not in kind else f'parent="{par}" instance='+ref(kind)
    nodes.append(f'[node name="{name}" {desc}]\nposition = {V(p)}\nrotation = {V(rot)}\nscale = {V(s)}\n'+props)
    return par+'/'+name
def model(key,p,yaw=0,s=1,name=None,par=None):
    return node(name or key.capitalize(),'assets/soundstage/'+key+'.glb',p,yaw,s,par=par)
def box(m,p,s,rot=0,name=None,par=None):
    return node(name or m.title(),'MeshInstance3D',p,rot,s,f'mesh = SubResource("Geo{m}")\ncast_shadow = 0',par)
def label(words,p,size,yaw=0,color='1,0.92,0.66',distance=53):
    node('Scritta','Label3D',p,yaw,props=f'''text = "{words}"
font_size = 92
outline_size = 5
pixel_size = {size/92}
modulate = Color({color},1)
outline_modulate = Color(0.06,0.031,0.052,1)
visibility_range_end = {distance}
cast_shadow = 0''')
def bulb(p,tint,energy,reach):
    tint=','.join(str(float(v)) for v in tint.split(','))
    node('Practical','OmniLight3D',p,props=f'light_color = Color({tint},1)\nlight_energy = {energy}\nomni_range = {reach}\ndistance_fade_enabled = true\ndistance_fade_begin = 20.0\ndistance_fade_length = 20.0')
def rock(p,s):
    node('Regolite','MeshInstance3D',p,(0,rng.uniform(0,6),0),s,'mesh = SubResource("Rock")\ncast_shadow = 0')
def pillar(x,z,s=1,h=0,rot=0):
    model('sun_pillar',(x,h,z),rot,s)
    model('fronds',(x-1.1*s,h,z+1.1*s),.27,s*.68)
    model('fronds',(x+1.25*s,h,z+.82*s),-.67,s*.71)
def sign(p,w,h,text,size,yaw=0,hoist=None):
    global parent
    assembly=parent
    if hoist:
        parent=node(hoist,'Node3D',(0,0,0))
    x,y,z=p
    box('brass',p,(w,h,.22),yaw)
    box('ink',(x+.139*sin(yaw),y,z+.139*cos(yaw)),(w-.15,h-.15,.098),yaw)
    label(text,(x+.22*sin(yaw),y,z+.22*cos(yaw)),size,yaw)
    if hoist:
        for side in (-1,1):
            line((side*w*.43,y+.42,z),(side*w*.43,y+2.6,z),.05)
        parent=assembly
def goalpost(z):
    for x in [-10,10]:
        model('truss',(x,5,z),(0,0,pi/2),(.84,1,1))
    for x in [-6,6]:
        model('truss',(x,10.05,z))
def line(p,q,width=.025,par=None):
    x,y,z=p;dx,dy,dz=[b-a for a,b in zip(p,q)]
    box('ink',(x+dx/2,y+dy/2,z+dz/2),(width,math.dist(p,q),width),
        (math.atan2(dz,dy),0,-math.atan2(dx,math.hypot(dy,dz))),par=par)

nodes.append('[node name="Studio51" type="Node3D"]\nscript = '+ref('levels/soundstage.gd'))
for k,c in {'ink':'171528','steel':'344258','brass':'ffb949','wood':'914829','concrete':'41445e',
            'palm':'0e5350','linen':'fff1c4','red':'ff312e','signal':'ffcb44','light':'fff1cb'}.items():
    color=','.join(str(round(x/255,4)) for x in bytes.fromhex(c))
    props=f'albedo_color = Color({color}, 1)\nroughness = 0.69'
    if k in ['red','light','signal']:props+=f'\nemission_enabled = true\nemission = Color({color},1)\nemission_energy_multiplier = 1.1'
    res('StandardMaterial3D',k,props)
for mat,path in [('curtain','materials/stage_fabric'),('paper','levels/painted_backdrop'),
                 ('stone','levels/temple_stone'),('dust','levels/moon_regolith')]:
    res('ShaderMaterial',mat,'shader = '+ref(path+'.gdshader'))
for key in list(sub):
    k=key.split('"')[3]
    res('BoxMesh','Geo'+k,'material = SubResource("'+k+'")')
res('SphereMesh','Rock','material = SubResource("dust")\nradial_segments = 24\nrings = 12')

group('Capannone')
box('concrete',(0,-10,-532),(92,1,1190))
box('ink',(0,20,-530),(89,.7,1190))
box('ink',(0,4,22),(88,44,1))
box('curtain',(0,4,-1082),(88,44,1))
for side in [-1,1]:
    box('steel',(side*40,5,-530),(.7,37,1190))
for i,z in enumerate(range(8,-1082,-24)):
    for side in [-1,1]:
        box('ink',(side*36,4,z),(1,30,1))
        box('linen',(side*35.39,12,z),(.11,.42,15))
        box('steel',(side*34.8,11.3,z),(.92,.44,19))
        if z>0 or z< -97:
            box('curtain' if i%3==0 else 'ink',(side*32,3,z),(.4,26,24))
    for x in [-18,6]:
        model('truss',(x,15,z),0,(2.0,1.3,1.3))
    model('truss',(24,15,z),0,(1,1.3,1.3))
# Retain the original foundations and stone mouldings, excluding the outdoor hills.
old=(root/'levels'/'temple_landscape.tscn').read_text('utf-8-sig')
for b in re.split(r'(?m)(?=^\[node )',old):
    if not b.startswith('[node'):continue
    name=b.split('"')[1]
    if not re.match(r'Foundation|Corridor|(?:East|West)(Pilaster|Moulding|Frieze|Relief|Inset|Seal)',name):continue
    def vec(k):return tuple(float(v) for v in re.search(k+r' = Vector3\((.*?)\)',b)[1].split(','))
    if name.startswith('Foundation'):box('stone',vec('position'),(4.14,7.5,4.14))
    else:box('brass' if 'Inset' not in name else 'palm',vec('position'),vec('scale'))
group('TeatroA')
for z,depth,tilt in [(-15,49,-16),(-125,55,-14),(-1045,54,-18)]:
    node('CampoLungo','Area3D',(0,4,z),props='script = '+ref('objects/camera_zone.gd')+
         f'\nsize = Vector3(30, 36, {depth})\npitch_degrees = {tilt}.0\ndistance = {7.7 if z==-15 else 9.5}')
for z in [ -4.164,-35.394 ]:
    box('steel',(0,-5.65,z),(24.92,7.79,24.96 if z>-10 else 12.45))
for z in [-16.63,-29.17]:
    box('ink',(0,-2.62,z),(24.94,1.58,.36))
    box('brass',(0,-2.11,z),(24.97,.153,.44))
    for k in range(-5,6):
        box('steel',(k*2.15,-5.84,z),(.46,6.65,.42))
        box('signal',(k*2.15,-2.74,z),(1.39,.14,.46))
    for k in range(-5,5):
        box('ink',(k*2.15+1.075,-4.61,z),(.23,3.98,.44),(0,0,.57*(-1)**k))
for z,d in [(-4.164,24.91),(-35.394,12.41)]:
    box('stone',(0,-.124,z),(24.83,.16,d))
    for x in [-1,1]:
        box('palm',(x*1.04,.012,z),(.277,.013,d))
        box('brass',(x*1.225,.015,z),(.073,.017,d))
    box('palm',(0,.012,z),(.129,.017,d))
    for i in range(-int(d/6),int(d/6)+1):
        y=z+2.73*i
        if abs(y+36)<1.9:continue
        box('palm',(0,.019,y),(.553,.016,.553),pi/4)
        box('brass',(0,.029,y),(.322,.012,.322),pi/4)
for x in [-1,1]:
    box('curtain',(x*13.4,5,-14),(.48,28,54))
    for z in [3,-11,-19,-33]:
        box('ink',(x*12.98,5,z),(.6,21,.58))
        if z!=-19:model('fronds',(x*10.6,0,z),.87,1.33)
    for z in [-6,-14,-32]:
        model('palm',(x*10.42,-.22,z),pi/2*x,1.23)
    for z in [-2,-8.2,-16,-31.2,-36]:
        model('relic_wall',(x*12.23,-.27,z),-x*pi/2,.83)
    box('stone',(x*12.1,1.65,-9),(.62,3.3,14))
    box('brass',(x*12.1,3.36,-9),(.72,.15,14))
    box('curtain',(x*9.5,6.53,-14),(6.1,13.2,.49))
    box('curtain',(x*9.5,6.53,-40),(6.1,13.2,.49))
    pillar(x*6.87,-12.1,1.02)
    pillar(x*7.9,-38,1.31)
    model('fronds',(x*9,-4.1,-19.5),0,1.22)
    model('fresnel',(x*8.34,0,-3.6),-x*.92,.94)
    model('cine_camera',(x*7.29,0,-32),-x*1.03,.96)
    model('slate',(x*9.66,0,-36),-x*.5,.92)
    for z in [1.32,-8.5,-11,-30.8,-39]:
        box('signal',(x*2.7,.018,z),(1.38,.018,.079))
        box('signal',(x*3.35,.02,z+.47),(.074,.018,1))
    for z in [-6,-36]:bulb((x*6.3,4.4,z),'1,.58,.24',1.33,7)
# Painted sun gate behind the first jump
for z in [-13.48,-38.8]:
    goalpost(z)
    box('wood',(0,8.52,z),(17.36,1.18,1.2))
    box('brass',(0,7.91,z),(17.59,.18,1.35))
    box('palm',(0,9.12,z),(17.59,.44,1.47))
    model('sun_seal',(0,8.688,z+.86),0,.87)
model('cine_camera',(-5.84,0,1.04),2.16,1.06)
model('slate',(5.73,0,.26),-.39,1)
model('fronds',(-7.12,0,-1.62),.65,.89)
model('fronds',(7.23,0,-1.35),.15,.84)
model('fresnel',(-6.43,0,-7.76),.76,.94)
model('slate',(-8.04,0,-6.2),.37,.84)
sign((0,5.78,-12.22),8.96,1.46,'SET A   •   IL SOLE PERDUTO',.57,hoist='Titolo')
sign((7,3.31,-8.8),4.21,.93,'COSTUMI',.46)
for x in [5.82,8.18]:box('steel',(x,1.46,-8.8),(.1,2.9,.1))
box('red',(-6.8,5.77,-10.21),(2.41,.84,.16))
label('● REC',(-6.8,5.77,-10.09),.388,0,'1,1,1')
# Entrance to the neighbouring stage
sign((0,6.5,-40),8.12,1.26,'TEATRO B    →',.62,hoist='Passaggio')

group('TeatroB')
box('paper',(-23,6,-69),(.46,30,63))
box('dust',(-13,-1.69,-69),(17,3.26,55))
box('steel',(-13,-6.6,-69),(16.93,6.68,55))
box('signal',(-4.46,-.37,-69),(.081,.16,54.95))
for z in [-44,-92]:
    box('curtain',(-6.8,4,z),(4.1,23,6))
    model('fresnel',(-5.5,0,z+(-4.4 if z==-44 else 4.4)),pi/2,.83)
for z in [-48,-58,-68,-78,-88]:
    model('truss',(-8,9.7,z),pi/2)
    box('light',(-4.45,-1.03,z),(.152,.1,3.78))
for z in [-53,-84]:
    model('truss',(-7,4.8,z),(0,0,pi/2),(.82,1,1))
    model('cine_camera',(-6.4,0,z),-1.1 if z>-68 else -2.1,1.27)
    model('slate',(-7.16,0,z+2),pi/2,.93)
for k in range(34):
    z=rng.uniform(-94,-45)
    size=rng.uniform(.77,3.5)
    rock((-20+rng.uniform(-1.5,1.5),.08,z),(size*1.73,size*1.5,size*1.94))
    rock((-6-rng.random()*7,0,z),(size*.39,size*.19,size*.43))
# Stunt performer on wires in front of a star cyclorama
model('moon_prop',(-12.4,0,-63.38),1.81,1.0)
actor=model('stunt_double',(-10,1.87,-70.94),pi/2,1.04,'Controfigura')
model('truss',(-10.52,9.7,-71),pi/2)
for s in [-1,1]:
    box('brass',(-10.47,9.43,-70.94+s*.871),(.35,.38,.35))
    box('linen',(-10.47,6.51,-70.94+s*.871),(.042,5.8,.042),name='Cavo')
model('fresnel',(-6.61,0,-76.38),1.02,1.12)
model('cine_camera',(-7.31,0,-59.76),-.69,1.05)
sign((-7.55,6.93,-65),9,1.36,'SET B   •   ALLUNAGGIO',.616,pi/2)
for z in [-61.31,-68.69]:line((-7.55,7.53,z),(-7.55,9.7,z),.067)
bulb((-8,5.24,-68),'1,.84,.57',2,9)
bulb((-9,5.24,-59),'.45,.68,1',1.36,9)
bulb((-10,4,-77),'1,.61,.41',1.6,8)
box('red',(-7.4,5.82,-79),( .148,1.05,4))
label('●  REC',(-7.28,5.82,-79),.702,pi/2,'1,1,1')
# Studio walls and substructure below the first 2D runway
for z in [-43.724,-47.888,-60.354,-64.518,-81.084,-85.248,-89.414,-93.578]:
    box('ink',(0,-4.73,z),(3.88,8.9,3.88))
    box('brass',(0,-1.93,z),(4.05,.21,4.05))
group('GiunglaDiScena')
for s in [-1,1]:
    box('wood',(s*16,-4.96,-130),(17,7.93,62))
    for k in range(16):
        model('fronds',(s*rng.uniform(8.7,14.7),-.92,-100-k*3.6),rng.uniform(-1,1),rng.uniform(.96,2.46))
    pillar(s*7.48,-154,1.03)
    model('cine_camera',(s*8.84,-1,-114),-s*1.19,1.17)
    model('fresnel',(s*10.71,-1,-143),-s*1.22,1.3)
    for z in [-176,-265,-321,-839,-1029,-1058]:
        pillar(s*7.42,z,1.05)
    for z in range(-359,-825,-54):
        model('fronds',(s*9.55,-.67,z),.67,1.26)
        model('sun_pillar',(s*9.36,-.9,z-15),-s*1.127,1.61)
        model('palm',(s*10.74,-.08,z-9),.77*s,1.6)
    for z in [-161,-168,-175]:
        model('relic_wall',(s*9.02,1.44,z),-s*pi/2,.97)
    for z in range(-348,-831,-18):
        model('relic_wall',(s*11.37,-1.7,z),-s*pi/2,1.42)
    for z in [-104,-117,-130,-146]:
        model('palm',(s*11.27,-.88,z),-s,.99)
goalpost(-150)
goalpost(-183)
goalpost(-322)
goalpost(-1059)
for z in range(-210,-265,-20):
    model('sun_seal',(-4,6,z),pi/2,.81)
    model('relic_wall',(-4.46,1.2,z-9.5),pi/2,1.43)
for z in range(-878,-1017,-25):
    model('sun_seal',(-4,6,z),pi/2,.86)
    model('truss',(-3.85,10,z),pi/2,2.1)
for s in [-1,1]:
    model('fresnel',(s*5.92,0,-1059),-s*1.28,1.19)
    model('cine_camera',(s*5.54,0,-1056),-s*1.92)
    model('slate',(s*6.92,0,-1056.35),-s*.4)
model('sun_seal',(0,4.81,-1066),0,1.37)
model('guardian',(0,0,-1062.67),0,1.04)
box('curtain',(0,4,-1067),(47,30,.6))
sign((0,8.07,-1066.4),10,1.363,'STUDIO 51    •    FINE RIPRESE',.59)
file.write_text('\n\n'.join(['[gd_scene format=3]',*refs.values(),*sub,*nodes])+'\n',encoding='utf-8',newline='\n')
print(len(nodes),'scenic nodes')

