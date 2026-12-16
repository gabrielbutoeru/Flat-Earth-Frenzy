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

func setup(l) -> void:
	level = l
	c = l.c
	d = l.d
	var kit = l.kit
	car = l.suburb.model("wagon")
	kit.add_child(car)
	van = kit.prop("van",0,0)
	car.reparent(self)
	van.reparent(self)
	l.suburb.neighborhood(self,d.street)
	for data in [d.road,d.road_proof]:
		var evidence: bool = data==d.road_proof
		for a in data:
			var v: Node3D = kit.prop("proof" if evidence else "crate",a[1]*c.car_gap,1.35 if evidence else 0,-a[0]*c.car_speed)
			if not evidence: v.scale.x = 1.6
			v.reparent(self)
			traffic.append({"v":v,"sec":a[0],"key":("proofRoad"+str(a[0])) if evidence else ""})
	position = Vector3(0,0,-160)
	hide()

func start(cp: int) -> void:
	clock = cp*c.car_duration*.5
	hits = 0 if cp==0 else hits
	lane = 0
	jump = 0
	car.position.x = 0
	level.p.hide()
	level.p.set_physics_process(false)
	for a in traffic: a.v.visible = a.sec>=clock and not level.collected.has(a.key)
	show()
	update_camera()

func change(step: int) -> void:
	var limit := int(c.car_lanes)/2
	lane = clampi(lane+step,-limit,limit)

func update_camera() -> void:
	car.position.z = -clock*c.car_speed
	car.get_node("Contact").position.y = .039-car.position.y
	level.suburb.scroll(car.position.z)
	van.position = Vector3(0,0,car.position.z+9-hits*1.3)
	level.cam.position = global_position+Vector3(0,6.6,car.position.z+12)
	level.cam.rotation = Vector3(-.34,0,0)

func tick(dt: float) -> void:
	if Input.is_action_just_pressed("move_left"): change(-1)
	if Input.is_action_just_pressed("move_right"): change(1)
	if Input.is_action_just_pressed("jump") and jump<=0: jump = c.hop_s
	jump = maxf(0,jump-dt)
	clock += dt
	car.position.y = sin(jump*PI/c.hop_s)*c.hop_m
	car.position.x = move_toward(car.position.x,lane*c.car_gap,dt*c.lane_speed)
	update_camera()
	for a in traffic:
		if not a.v.visible or absf(a.v.position.z-car.position.z)>2.35 or absf(a.v.position.x-car.position.x)>1.65: continue
		if a.key!="": level.collect(a.key)
		elif car.position.y<1.12:
			hits += 1
			level.failed = true
			Sfx.play(Sfx.FALL,-7)
			if hits>=c.car_hits:
				hits = 0
				level.retry(true)
				return
		a.v.hide()
	if clock>=c.car_duration*.5 and level.cp==0:
		level.cp = 1
		level.checkpoint()
	if clock>=c.car_duration:
		level.cp = 2
		if not level.failed: level.collect("file")
		level.p.show()
		level.p.set_physics_process(true)
		level.follow(1)
		level.checkpoint()
		hide()

