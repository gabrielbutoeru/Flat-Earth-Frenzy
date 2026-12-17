extends Node3D
## Foot traffic uses the level clock. All actors are pooled at build time.
var life: Array[Dictionary] = []
var cars: Array[Dictionary] = []
var art
var road: Dictionary
var surface := 0.0
var lamps: Array[Dictionary] = []

func place(key: String, host: Node3D, at: Vector3) -> MeshInstance3D:
	var mesh: MeshInstance3D = art.model(key)
	host.add_child(mesh)
	mesh.position = at
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mesh

func shadow(host: Node3D, width: float, length: float) -> void:
	var v := MeshInstance3D.new()
	v.mesh = art.contact
	v.scale = Vector3(width,1,length)
	v.position.y = .082
	v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	host.add_child(v)

func person(host: Node3D, id: int, size: float) -> Dictionary:
	var body := place("jersey"+str(id),host,Vector3.ZERO)
	body.scale = Vector3.ONE*size
	var head := place("neighbor"+str(id),body,Vector3.UP*1.27)
	var limbs := []
	for side in [-1,1]:
		limbs.append(place("arm"+str(id),body,Vector3(side*.343,1.19,0)))
		limbs.append(place("jeans",body,Vector3(side*.158,.605,0)))
	shadow(body,.8,.58)
	return {"body":body,"limbs":limbs,"head":head}

func make_group(a: Array, grade: float) -> void:
	var group := Node3D.new()
	add_child(group)
	group.position = Vector3(a[1],grade,a[2])
	var cast := person(group,a[3],a[4])
	cast.kind = a[0]
	cast.group = group
	cast.phase = a[1]*.83
	match cast.kind:
		"catch":
			cast.kid = person(group,1,.71)
			cast.kid.body.position.x = a[5]
			cast.body.rotation.y = 1.35
			cast.kid.body.rotation.y = -1.35
			cast.ball = place("football",group,Vector3.ZERO)
		"walk":
			cast.span = a[5]
			cast.dog = place("beagle",group,Vector3.ZERO)
			cast.paws = []
			for k in [-1,1]:
				for j in [-1,1]:
					cast.paws.append(place("paw",cast.dog,Vector3(k*.119,.326,j*.228)))
			var leash := MeshInstance3D.new()
			var rope := CylinderMesh.new()
			rope.top_radius = .016
			rope.bottom_radius = .016
			rope.radial_segments = 5
			rope.height = 1
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color("7e3441")
			rope.material = mat
			leash.mesh = rope
			group.add_child(leash)
			cast.leash = leash
			shadow(cast.dog,.47,.86)
	life.append(cast)

func signal_at(pos: Vector3, yaw: float) -> void:
	var pole := place("signal",self,pos)
	pole.rotation.y = yaw
	var colors := {}
	for key in ["fern","lamp","red"]:
		var bulb := place("bulb_"+key,pole,Vector3(0,3.44+.71*colors.size(),.486))
		bulb.visible = false
		colors[key] = bulb
	lamps.append(colors)

func setup(level) -> void:
	art = level.art
	road = level.d.crossing
	surface = level.ground(road.x)
	place("zebra",self,Vector3(road.x,surface,0))
	for data in level.d.neighbors:
		make_group(data,level.ground(data[1]))
	for a in road.cars:
		var v := place("toon_"+a[0],self,Vector3.ZERO)
		v.rotation.y = PI if a[1]>0 else 0
		cars.append({"v":v,"dir":a[1],"offset":a[2],"speed":a[3]})
	for i in [-1,1]:
		signal_at(Vector3(road.x+i*4.54,surface,4.35*i),-1.34)
	tick(level.p.position,level.elapsed)

func animate(a: Dictionary,t: float, player: Vector3) -> void:
	var body: Node3D = a.body
	var time: float = t+a.phase
	match a.kind:
		"watch":
			var to := player-body.global_position
			a.head.rotation.y = clampf(atan2(to.x,to.z),-1.17,1.17)
			a.head.rotation.x = -.119*sin(time*2.7)
			a.limbs[2].rotation.z = 2.45+.32*sin(time*5.2) if absf(to.x)<6 else .29
		"catch":
			var step := fposmod(time/road.throw_s,2.0)
			var u := 1.0-absf(step-1)
			var h := 4*u*(1-u)
			var dist: float = a.kid.body.position.x
			a.ball.position = Vector3(lerpf(.52,dist-.39,u),lerpf(1.46,1.04,u)+h*1.85,.19)
			a.ball.rotation = Vector3(time*7,PI/2,0)
			a.limbs[2].rotation.x = -1.68-h*.93
			a.limbs[0].rotation.x = -.52-u
			a.kid.limbs[0].rotation.x = -1.78-h*.53
			a.kid.limbs[2].rotation.x = -1.55-h*.84
			a.kid.body.position.y = .21*pow(u,7)
			a.head.rotation.x = -.28*h
			a.kid.head.rotation.x = -.38*h
		"walk":
			var s: float = time*road.walk_rate
			var stride := sin(s*11)
			var facing := tanh(cos(s)*7)
			body.position.x = a.span*sin(s)
			body.rotation.y = facing*1.49
			a.limbs[0].rotation.x = stride*.42
			a.limbs[2].rotation.x = -.85
			a.limbs[1].rotation.x = -stride*.44
			a.limbs[3].rotation.x = stride*.44
			a.dog.position = body.position+Vector3(1.55*facing,.036*absf(stride),.71)
			a.dog.rotation.y = facing*1.51
			for i in 4: a.paws[i].rotation.x = stride*(.54 if i in [0,3] else -.54)
			var hand: Vector3 = body.transform*Vector3(.34,.86,.37)
			var collar: Vector3 = a.dog.transform*Vector3(0,.52,.33)
			var run := collar-hand
			a.leash.transform = Transform3D(Basis(Quaternion(Vector3.UP,run.normalized())).scaled_local(Vector3(1,run.length(),1)),(hand+collar)*.5)

func tick(pos: Vector3,t: float) -> bool:
	for a in life:
		a.group.visible = absf(a.group.position.x-pos.x)<road.active_range
		if a.group.visible:
			animate(a,t,pos)
			var delta: Vector3 = a.body.global_position-pos
			if delta.length_squared()<1.0: a.group.visible = false
	visible = absf(pos.x-road.x)<road.active_range or life.any(func(a):return a.group.visible)
	var danger := false
	var hit := false
	for car in cars:
		var v: Node3D = car.v
		var distance: float = fposmod(car.speed*t+car.offset,road.loop)-road.loop*.5
		var z: float = distance*car.dir
		var wrapped: bool = absf(z-v.position.z)>road.loop*.5
		v.position = Vector3(road.x+car.dir*road.lane,surface+.05,z)
		if wrapped: v.reset_physics_interpolation()
		v.visible = absf(z)<road.loop*.5-1.8
		if distance> -road.warning and distance<4.2: danger = true
		if absf(pos.x-v.position.x)<road.half_width and absf(pos.z-z)<road.half_length and pos.y<surface+road.roof and pos.y>surface-.65:
			hit = true
	for lamp in lamps:
		lamp.red.visible = danger
		lamp.fern.visible = not danger
	return hit
