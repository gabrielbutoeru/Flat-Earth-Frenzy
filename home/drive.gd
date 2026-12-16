extends Node3D
var level
var car: Node3D
var van: Node3D
var traffic: Array[Dictionary] = []
var lane := 0
var clock := 0.0
var hits := 0
var jump := 0.0
var c: Dictionary
var d: Dictionary

var walkers: Array[Dictionary] = []
var signals: Array[Dictionary] = []
var moving: Array[Dictionary] = []
var side_speed := 0.0
var bump := 0.0

func add_signal(at: Vector3, index: int) -> void:
	var pole: Node3D = level.art.model("signal")
	add_child(pole)
	pole.position = at
	var lamps := []
	for color in ["fern","lamp","red"]:
		var bulb: Node3D = level.art.model("bulb_"+color)
		pole.add_child(bulb)
		bulb.position = Vector3(0,3.44+lamps.size()*.71,.485)
		lamps.append(bulb)
	signals.append({"pole":pole,"lamps":lamps,"sec":index*d.street.spacing/c.car_speed})

func make_traffic() -> void:
	for data in d.street.traffic:
		var v: Node3D = level.art.model(data[0])
		add_child(v)
		var cross: bool = data[1] in ["cross","turn"]
		var dir := signf(data[4])
		var z: float = -data[2]*d.street.spacing if cross else -data[2]*c.car_speed
		var sec: float = -z/c.car_speed+data[3] if cross else data[2]
		v.rotation.y = -PI*.5*dir if cross else (PI if dir<0 else 0.0)
		moving.append({"v":v,"turn":data[1]=="turn","cross":cross,"speed":data[4],"sec":sec,"z":z,"lane":data[3],"spent":false})

func make_walkers() -> void:
	var people := preload("res://home/streetlife.gd").new()
	people.art = level.art
	add_child(people)
	for row in d.street.walkers:
		var actor := people.person(people,row[2],row[3])
		actor.side = row[1]
		actor.z = -row[0]*d.street.spacing
		actor.phase = row[4]
		walkers.append(actor)

func walk() -> void:
	for actor in walkers:
		var body: Node3D = actor.body
		body.visible = absf(actor.z-car.position.z)<d.street.walk_range
		if not body.visible: continue
		var cycle: float = clock*d.street.pace+actor.phase
		var step := sin(cycle*14.0)
		body.position = Vector3(actor.side*d.street.sidewalk,.163+.025*absf(step),actor.z+sin(cycle)*d.street.walk_span)
		body.rotation.y = PI*smoothstep(-.16,.16,-cos(cycle))
		actor.limbs[0].rotation.x = .44*step
		actor.limbs[2].rotation.x = -.44*step
		actor.limbs[1].rotation.x = -.47*step
		actor.limbs[3].rotation.x = .47*step
		actor.head.rotation.y = .24*sin(cycle*2.7)

func steer_turn(a: Dictionary,t: float) -> void:
	# Tangent approach, quarter circle, then oncoming traffic on the near lane.
	var v: Node3D = a.v
	var dir := signf(a.speed)
	var radius: float = d.street.radius
	var arc := absf(a.speed)*t
	var theta := clampf(arc/radius,0,PI*.5)
	var x: float = -c.car_gap-radius+radius*sin(theta)+minf(0,arc)
	var z: float = a.z+radius*(1.-cos(theta))+maxf(0,arc-radius*PI*.5)
	v.position = Vector3(dir*x,0,z)
	v.rotation.y = -dir*(PI*.5+theta)

func update_traffic() -> void:
	for signal_data in signals:
		var diff: float = signal_data.sec-clock
		signal_data.pole.visible = diff> -1.3 and diff<c.view.mist_end/c.car_speed
		if not signal_data.pole.visible: continue
		var color := 2 if diff>1.8 else (1 if diff>.8 else 0)
		for j in 3: signal_data.lamps[j].visible = j==color
	for a in moving:
		var t: float = clock-a.sec
		var v: Node3D = a.v
		if a.turn:
			steer_turn(a,t)
		elif a.cross:
			v.position = Vector3(t*a.speed,0,a.z)
		else:
			v.position = Vector3(a.lane*c.car_gap,0,a.z-t*a.speed)
		v.visible = not a.spent and absf(v.position.x)<28 and absf(v.position.z-car.position.z)<c.view.mist_end

func crash(v: Node3D) -> bool:
	v.hide()
	hits += 1
	level.failed = true
	bump = 1.0
	Sfx.play(Sfx.FALL,-7)
	if hits>=c.car_hits:
		hits = 0
		level.retry(true)
		return true
	return false


func setup(l) -> void:
	level = l
	c = l.c
	d = l.d
	var kit = l.kit
	car = l.suburb.model("summit")
	kit.add_child(car)
	van = l.art.model("pursuit")
	kit.add_child(van)
	car.reparent(self)
	van.reparent(self)
	l.suburb.neighborhood(self,d.street)
	make_traffic()
	make_walkers()
	for data in [d.road,d.road_proof]:
		var evidence: bool = data==d.road_proof
		for a in data:
			var v: Node3D = kit.prop("proof",0,0) if evidence else l.art.model("cone")
			if evidence: v.reparent(self)
			else: add_child(v)
			v.position = Vector3(a[1]*c.car_gap,1.35 if evidence else 0,-a[0]*c.car_speed)
			traffic.append({"v":v,"sec":a[0],"lane":a[1],"key":("proofRoad"+str(a[0])) if evidence else ""})
	position = Vector3(0,0,-160)
	hide()

func start(cp: int) -> void:
	clock = cp*c.car_duration*.5
	hits = 0 if cp==0 else hits
	lane = 0
	jump = 0
	car.position = Vector3.ZERO
	side_speed = 0
	bump = 0
	for a in moving: a.spent = a.sec<clock-.25
	level.p.hide()
	level.p.set_physics_process(false)
	for a in traffic: a.v.visible = a.sec>=clock and not level.collected.has(a.key)
	show()
	update_camera()
	level.cam.reset_physics_interpolation()
	car.reset_physics_interpolation()

func change(step: int) -> void:
	var limit := int(c.car_lanes)/2
	lane = clampi(lane+step,-limit,limit)

func curvature() -> float:
	var turns: Array = d.street.turns
	for i in range(1,turns.size()):
		if clock<turns[i][0]:
			var t := smoothstep(turns[i-1][0],turns[i][0],clock)
			return lerpf(turns[i-1][1],turns[i][1],t)
	return 0.0

func update_camera() -> void:
	car.position.z = -clock*c.car_speed
	car.get_node("Contact").position.y = .039-car.position.y
	level.suburb.scroll(car.position.z)
	van.position = Vector3(0,0,car.position.z+10-hits*.87)
	update_traffic()
	walk()
	var bend := curvature()
	level.art.material.set_shader_parameter("bend",Vector2(car.global_position.z,bend))
	level.art.satin.set_shader_parameter("bend",Vector2(car.global_position.z,bend))
	for a in traffic:
		if a.key!="":
			var ahead := clampf(car.position.z-a.v.position.z-5,0,56)
			a.v.position.x = a.lane*c.car_gap+bend*ahead*ahead
	var sunrise := smoothstep(d.street.sunrise[0],d.street.sunrise[1],clock)
	level.cam.environment.fog_light_color = Color("ffc5a0").lerp(Color("accff0"),sunrise)
	level.cam.environment.sky.sky_material.sky_horizon_color = Color("ffceaf").lerp(Color("b4dffe"),sunrise)
	var steer := clampf((lane*c.car_gap-car.position.x)*.12,-.32,.32)
	car.rotation.y = -steer
	car.rotation.z = steer*.19
	var offset := car.position.x*.43
	var lift := .24*sin(clock*.81)+.22*car.position.y
	level.cam.position = global_position+Vector3(offset+bump*.091*sin(clock*61),5.24+lift,car.position.z+11.21)
	level.cam.rotation = Vector3(-.275-lift*.024,-offset*.019,side_speed*.024-bend*2.7)
	level.cam.fov = 46.0+1.25*sin(clock*.48)+car.position.y*1.13

func tick(dt: float) -> void:
	if Input.is_action_just_pressed("move_left"): change(-1)
	if Input.is_action_just_pressed("move_right"): change(1)
	if Input.is_action_just_pressed("jump") and jump<=0: jump = c.hop_s
	jump = maxf(0,jump-dt)
	clock += dt
	bump = maxf(0,bump-3*dt)
	side_speed = lerpf(side_speed,clampf((lane*c.car_gap-car.position.x)*.5,-1,1),1.0-exp(-8*dt))
	car.position.y = sin(jump*PI/c.hop_s)*c.hop_m
	car.position.x = move_toward(car.position.x,lane*c.car_gap,dt*c.lane_speed)
	update_camera()
	for a in traffic:
		if not a.v.visible or absf(a.v.position.z-car.position.z)>2.35 or absf(a.v.position.x-car.position.x)>1.65: continue
		if a.key!="": level.collect(a.key)
		elif car.position.y<1.12:
			if crash(a.v): return
		a.v.hide()
	for a in moving:
		if not a.v.visible: continue
		var distance: Vector3 = (a.v.position-car.position).abs()
		var across := absf(sin(a.v.rotation.y))
		if distance.z<lerpf(3.62,2.69,across) and distance.x<lerpf(1.84,2.68,across) and car.position.y<1.46:
			a.spent = true
			if crash(a.v): return
	if clock>=c.car_duration*.5 and level.cp==0:
		level.cp = 1
		level.checkpoint()
	if clock>=c.car_duration:
		if level.practice:
			level.stopped = true
			Game.go_to_menu()
			return
		level.cp = 2
		if not level.failed: level.collect("file")
		level.p.show()
		level.p.set_physics_process(true)
		level.art.material.set_shader_parameter("bend",Vector2.ZERO)
		level.art.satin.set_shader_parameter("bend",Vector2.ZERO)
		level.cam.fov = 43
		level.follow(1)
		level.checkpoint()
		hide()
