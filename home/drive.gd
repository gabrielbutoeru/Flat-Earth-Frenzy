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

var shell: Node3D
var landing := 0.0
var exhaust: MultiMeshInstance3D
var smoke_origins := PackedVector3Array()
var previous_age := PackedFloat32Array()
var blink := SphereMesh.new()

func setup_effects() -> void:
	var amber := StandardMaterial3D.new()
	amber.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	amber.albedo_color = Color("ffac0a")
	amber.emission_enabled = true
	amber.emission = Color("ff7500")
	amber.emission_energy_multiplier = 1.7
	blink.material = amber
	blink.radius = .145
	blink.height = .24
	var soot := StandardMaterial3D.new()
	soot.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	soot.vertex_color_use_as_albedo = true
	soot.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	soot.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	soot.albedo_texture = level.art.contact.material.albedo_texture
	var puff := QuadMesh.new()
	puff.size = Vector2.ONE*1.28
	puff.material = soot
	exhaust = MultiMeshInstance3D.new()
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = puff
	batch.instance_count = 24
	smoke_origins.resize(batch.instance_count)
	previous_age.resize(batch.instance_count)
	exhaust.multimesh = batch
	exhaust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(exhaust)

func puff_smoke() -> void:
	# Sample the tailpipe in world space so the wake trails behind a lane change.
	var batch := exhaust.multimesh
	exhaust.position = car.position
	for i in batch.instance_count:
		var nozzle: Vector3 = car.position+shell.transform * Vector3(-.63 if i%2 else .63,.285,2.25)
		var age := fposmod(clock*1.94+float(i)/batch.instance_count,1.0)
		var pos: Vector3 = smoke_origins[i]
		var reset: bool = previous_age[i]==1. or absf(pos.z-car.position.z)>c.car_speed
		if age<previous_age[i] or reset:
			pos = nozzle
			if reset: pos.z += age*c.car_speed/1.94
			smoke_origins[i] = pos
		previous_age[i] = age
		pos -= car.position
		pos.z -= age*4.8
		var point := pos+Vector3(sin(i*3.1+age*6.0)*.24*age,age*.93+.09*sin(i*1.7),0)
		var size := (.28+.76*age)*(1.+.21*sin(i*2.7))
		batch.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*size),point))
		batch.set_instance_color(i,Color(.18,.16,.173,.57*(1.-age)))

func pose_car() -> void:
	var air: float = jump/c.hop_s
	var bank := side_speed*.52
	var stretch := -.29*sin(air*PI)*sin(air*PI*2.)-.28*landing
	shell.rotation = Vector3(.255*sin((1.-air)*TAU),-side_speed*.32,bank)
	shell.scale = Vector3(1.-stretch*.55,1.+stretch,1.-stretch*.36)
	shell.position.y = absf(sin(bank))*.97+absf(sin(shell.rotation.x))*1.45
	car.get_node("Contact").position.y = .056-car.position.y
	puff_smoke()

func make_traffic() -> void:
	for data in d.street.traffic:
		var v: Node3D = level.art.model("toon_"+data[0])
		add_child(v)
		var cross: bool = data[1] in ["cross","turn"]
		var dir := signf(data[4])
		assert(cross or data[3]==dir, "Traffic lane must agree with travel direction")
		var z: float = -data[2]*d.street.spacing if cross else -data[2]*c.car_speed
		var sec: float = -z/c.car_speed+data[3] if cross else data[2]
		v.rotation.y = -PI*.5*dir if cross else (PI if dir<0 else 0.0)
		var a := {"v":v,"kind":data[0],"turn":data[1]=="turn","cross":cross,"speed":data[4],"sec":sec,"z":z,"lane":dir,"spent":false}
		if not cross or a.turn:
			var lamp := MeshInstance3D.new()
			lamp.mesh = blink
			lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			v.add_child(lamp)
			a.lamp = lamp
			lamp.hide()
		if data.size()>5:
			a.load_kind = data[5]
			a.cargo = level.art.model("toon_"+data[5])
			add_child(a.cargo)
			a.lost = false
		moving.append(a)
	for site in d.street.works:
		var fence: Node3D = level.art.model("toon_works")
		var x: float = d.street.detour.left_barrier if site[1]<0 else c.car_gap*site[1]
		add_child(fence)
		fence.position = Vector3(x,0,-site[0]*c.car_speed)
		traffic.append({"v":fence,"sec":site[0],"lane":site[1],"key":""})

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

func pass_works(a: Dictionary) -> void:
	var v: Node3D = a.v
	var cfg: Dictionary = d.street.detour
	var dir: float = a.lane
	a.lamp.hide()
	for site in d.street.works:
		if site[1]!=dir: continue
		var distance: float = (v.position.z+site[0]*c.car_speed)*dir
		var s := absf(distance)
		if s>=cfg.signal: continue
		var weight := 1.-smoothstep(cfg.end,cfg.begin,s)
		var offset: float = (cfg.left_pass+c.car_gap if dir<0 else -c.car_gap)
		v.position.x += offset*weight
		var u: float = clampf((s-cfg.end)/(cfg.begin-cfg.end),0.,1.)
		var slope: float = offset*signf(distance)*6.*u*(1.-u)/(cfg.begin-cfg.end)
		v.rotation.y -= atan(slope*dir)
		var length := 2.71 if a.kind=="truck" else 1.91
		# Use the end facing the player. Blink before the wheels begin to steer.
		a.lamp.position = Vector3(-signf(distance)*dir*.782,.862,length*dir)
		a.lamp.visible = (distance<0 and s<cfg.begin or distance>cfg.end) and fposmod(clock,.42)<.26
		return

func fishtail(a: Dictionary,t: float) -> void:
	var cfg: Dictionary = d.street.skid
	var u: float = clampf((t+cfg.lead)/cfg.duration,0,1)
	# A short feint, the full crossing, then two diminishing corrections.
	var x := .69*smoothstep(0,.15,u)-6.69*smoothstep(.15,.55,u)+6.56*smoothstep(.55,.89,u)-.56*smoothstep(.89,1.,u)
	a.v.position.x += x
	a.v.rotation.y = sin(u*TAU*2.-.74)*sin(PI*u)*.58
	a.v.rotation.z = .15*sin(u*TAU*2.)*sin(u*PI)
	a.v.position.y = absf(sin(a.v.rotation.z))*.88
	a.v.get_node("Contact").position.y = .056-a.v.position.y

func unload(a: Dictionary,t: float) -> void:
	var cfg: Dictionary = d.street.unload
	var item: Node3D = a.cargo
	var ball: bool = a.load_kind=="ball"
	var height := .72 if ball else (.61 if a.load_kind=="sofa" else .753)
	var fall: float = t+cfg.lead
	var u := clampf(fall/cfg.fall,0.,1.)
	var landed: float = maxf(0,fall-cfg.fall)
	var slide := smoothstep(-.55,0.,fall)
	# Move to the lip of the open bed, drop clear of it, then roll back along the road.
	var z: float = a.z+cfg.lead*a.speed+2.42
	var x: float = c.car_gap
	if fall<0:
		var pos: Vector3 = a.v.transform*Vector3(0,.89+height,lerpf(1.33,2.42,slide))
		item.position = pos
		item.rotation = a.v.rotation
		item.rotation.x += .095*sin(slide*TAU)
	else:
		var bounce := absf(sin(landed*9.))*exp(-landed*3.4)
		var y := height+.89*(1.-u*u)+.36*sin(PI*u)+bounce*(.73 if ball else .14)
		item.position = Vector3(x,y,z+(cfg.roll*fall if ball else 1.24*u))
		item.rotation = Vector3((item.position.z-z)/height if ball else .28*sin(u*TAU),0,0)
	item.visible = not a.lost and (not a.spent or fall>=0) and absf(item.position.z-car.position.z)<c.view.mist_end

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
			if t*a.speed>=d.street.radius*PI*.5:
				a.lane = -1.0
				pass_works(a)
		elif a.cross:
			v.position = Vector3(t*a.speed,0,a.z)
		else:
			v.position = Vector3(a.lane*c.car_gap,0,a.z-t*a.speed)
			v.rotation.y = PI if a.speed<0 else 0.
			pass_works(a)
			if a.kind=="flash": fishtail(a,t)
			if a.has("cargo"): unload(a,t)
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
	car = Node3D.new()
	add_child(car)
	shell = l.suburb.model("toon_summit")
	car.add_child(shell)
	shell.get_node("Contact").reparent(car,false)
	van = l.art.model("toon_pursuit")
	add_child(van)
	setup_effects()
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
	landing = 0
	previous_age.fill(1.)
	for a in moving:
		a.spent = a.sec<clock-.25
		if a.has("cargo"): a.lost = a.spent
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

func update_camera() -> void:
	car.position.z = -clock*c.car_speed
	pose_car()
	level.suburb.scroll(car.position.z)
	van.position = Vector3(0,0,car.position.z+10-hits*.87)
	update_traffic()
	walk()
	var sunrise := smoothstep(d.street.sunrise[0],d.street.sunrise[1],clock)
	level.cam.environment.fog_light_color = Color("ffc5a0").lerp(Color("accff0"),sunrise)
	level.cam.environment.sky.sky_material.sky_horizon_color = Color("ffceaf").lerp(Color("b4dffe"),sunrise)
	var offset := car.position.x*.43
	var lift := .13*car.position.y
	level.cam.position = global_position+Vector3(offset+bump*.091*sin(clock*61),5.24+lift,car.position.z+11.21)
	level.cam.rotation = Vector3(-.261-lift*.017,-offset*.012,side_speed*.009)
	level.cam.fov = c.drive_fov

func tick(dt: float) -> void:
	if Input.is_action_just_pressed("move_left"): change(-1)
	if Input.is_action_just_pressed("move_right"): change(1)
	landing = maxf(0,landing-dt*5.7)
	if Input.is_action_just_pressed("jump") and jump<=0:
		jump = c.hop_s
		landing = 0
	if jump>0 and jump<=dt: landing = 1.
	jump = maxf(0,jump-dt)
	clock += dt
	bump = maxf(0,bump-3*dt)
	side_speed = lerpf(side_speed,clampf((lane*c.car_gap-car.position.x)*1.3,-1,1),1.0-exp(-15*dt))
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
		if a.has("cargo") and a.cargo.visible and clock>=a.sec-d.street.unload.lead:
			var gap: Vector3 = (a.cargo.position-car.position).abs()
			var top: float = a.cargo.position.y+(.54 if a.load_kind=="sofa" else .65)
			if gap.z<2.58 and gap.x<1.73 and car.position.y<top:
				a.lost = true
				if crash(a.cargo): return
		if not a.v.visible: continue
		var distance: Vector3 = (a.v.position-car.position).abs()
		var across := absf(sin(a.v.rotation.y))
		var truck: bool = a.kind=="truck"
		if distance.z<lerpf(4.54 if truck else 3.62,2.69,across) and distance.x<lerpf(1.84,2.68,across) and (truck or car.position.y<1.46):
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
		level.cam.fov = 43
		level.follow(1)
		level.checkpoint()
		hide()
