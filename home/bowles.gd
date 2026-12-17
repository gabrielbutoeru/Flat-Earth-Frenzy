extends Node3D
## Bowles owns his pose, telegraphs and projectiles. Story owns phase saves and victory.
class Gesture extends HeadTilt:
	var lift := 0.0
	func _arm_direction(forward: float, outward: Vector3, side: float) -> Vector3:
		return super(forward+lift,outward,side)

var stage
var c: Dictionary
var rig := CharacterRig.new()
var arms := Gesture.new()
var crate: Node3D
var camera: Node3D
var lens: MeshInstance3D
var target: MeshInstance3D
var timer := 0.0
var remaining := 0
var goal := 0.0
var start_x := 0.0
var shots: Array[Dictionary] = []
var used_cover := {}
var direction := -1.0

func setup(level) -> void:
	stage = level
	c = stage.c
	position.x = stage.d.boss_x
	var chief := AgentRedact.MODEL.instantiate() as Node3D
	chief.scale = Vector3.ONE*2.88
	add_child(chief)
	add_child(rig)
	rig.setup(chief)
	rig.head_tilt.free()
	rig.head_tilt = arms
	rig.skeleton.add_child(arms)
	arms.arm_weight = 1.0
	arms.arm_side_angle = deg_to_rad(13)
	rig.play("Idle_B")
	stage.art.add_shadow(self,1.32,.052)
	stage.kit.part(self,"ffb02e",-.19,1.49,.394,.153,.213,.042,"b",-.15)
	rotation.y = -1.31
	crate = stage.art.model("packing")
	add_child(crate)
	crate.scale *= .79
	crate.hide()
	camera = stage.art.model("flashcam")
	add_child(camera)
	camera.hide()
	lens = glow(false)
	camera.add_child(lens)
	lens.position = Vector3(0,-.031,.47)
	target = glow(true)
	stage.kit.add_child(target)
	target.hide()
	rig.skeleton.skeleton_updated.connect(hold)

func hold() -> void:
	if not is_inside_tree() or not rig.skeleton.is_inside_tree() or (not crate.visible and not camera.visible): return
	var sk := rig.skeleton
	var l := sk.get_bone_global_pose(sk.find_bone("LeftHand")).origin
	var r := sk.get_bone_global_pose(sk.find_bone("RightHand")).origin
	var hands := to_local(sk.to_global((l+r)*.5))
	# Move the grip from the sides to the underside as the arms extend.
	var raised := smoothstep(1.7,2.7,arms.lift)
	crate.position = hands+Vector3(0,lerpf(-.26,.235,raised),lerpf(.43,.14,raised))
	camera.position = hands+Vector3(0,.01,.17)

func glow(ring: bool) -> MeshInstance3D:
	var v := MeshInstance3D.new()
	if ring:
		var mesh := TorusMesh.new()
		mesh.inner_radius = .65
		mesh.outer_radius = .76
		mesh.rings = 28
		mesh.ring_segments = 5
		v.mesh = mesh
	else:
		var mesh := SphereMesh.new()
		mesh.radial_segments = 12
		mesh.rings = 6
		v.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("ff544b" if ring else "fff189")
	v.material_override = mat
	v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return v

func begin(returning := false) -> void:
	for a in stage.prop_list:
		if a.k=="cover":
			a.v.show()
			a.body.collision_layer = 1
	used_cover.clear()
	for b in shots: b.v.queue_free()
	shots.clear()
	target.hide()
	crate.hide()
	camera.hide()
	stage.vulnerability = 0
	stage.hp = int(c.phase_hp)
	start_x = position.x
	if not returning: position.x = stage.d.boss_x
	position.y = 0
	rotation = Vector3(0,-1.31,0)
	arms.arm_weight = 1
	camera.rotation.x = 0
	pose(0)
	rig.play("Idle_B")
	state("return" if returning else "ready",c.boss_start)

func state(key: String, duration: float) -> void:
	stage.attack = key
	timer = duration

func pose(angle: float) -> void:
	arms.lift = angle
	arms.arm_scale = 1.001+.65*smoothstep(1.52,2.62,angle)
	arms.elbow_bend = lerpf(.59,.22,clampf(angle/2,0,1))
	arms.arm_side_angle = lerpf(.22,-.066,clampf(angle,0,1))
	arms.arm_swing = 0
	arms.pitch = 0

func warn_box() -> void:
	goal = stage.p.position.x
	target.position = Vector3(goal,.12,0)
	target.show()
	crate.show()
	state("throw",c.box_warn)

func release_box() -> void:
	var v: Node3D = stage.art.model("packing")
	stage.kit.add_child(v)
	v.scale = crate.scale
	v.global_transform = crate.global_transform
	v.position.z = 0
	var mark := glow(true)
	stage.kit.add_child(mark)
	mark.position = target.position
	target.hide()
	# The landing marker lives exactly as long as its flying carton.
	v.tree_exiting.connect(mark.queue_free)
	shots.append({"v":v,"start":v.position,"end":Vector3(goal,0,0),"age":0.0,"box":true})
	crate.hide()
	Sfx.play(Sfx.FALL,-13,1.5)
	remaining -= 1
	state("follow",c.box_interval-c.box_warn)

func fire() -> void:
	var v := glow(false)
	stage.kit.add_child(v)
	v.position = Vector3(lens.global_position.x,lens.global_position.y,0)
	v.scale = Vector3(1.09,.57,.57)
	var rim := glow(true)
	v.add_child(rim)
	rim.rotation.z = PI/2
	rim.scale *= .92
	shots.append({"v":v,"start":v.position,"age":0.0,"box":false})
	Sfx.play_at(self,Sfx.tone(1050,.16,280,.2))
	remaining -= 1
	state("recoil",c.pulse_interval)

func projectiles(dt: float) -> void:
	for b in shots.duplicate():
		var v: Node3D = b.v
		b.age += dt
		var expired := false
		var center: Vector3
		if b.box:
			var u := clampf(b.age/c.box_flight,0,1)
			v.position = b.start.lerp(b.end,u)+Vector3.UP*(8*u*(1-u))
			v.rotation.z = TAU*u
			center = v.position+Vector3.UP*.48
			expired = u>=1
		else:
			v.position.x += direction*dt*c.shot_speed
			v.position.y = lerpf(b.start.y,.84,smoothstep(0,2,absf(b.start.x-v.position.x)))
			center = v.position
			expired = v.position.x<c.boss_min_x-3 or v.position.x>stage.d.exit+1
			for x in stage.cover:
				if used_cover.has(x) or absf(v.position.x-x)>.86 or v.position.y>=1.46: continue
				used_cover[x] = true
				for a in stage.prop_list:
					if a.k=="cover" and a.x==x:
						a.body.collision_layer = 0
						a.v.hide()
						Sfx.play(Sfx.ENEMY_DEFEAT,-12,1.21)
				expired = true
				break
		if not expired and center.distance_to(stage.p.position+Vector3.UP*.74)<(.92 if b.box else .72):
			expired = true
			stage.p.take_damage(v.position)
			if not shots.has(b): return # retry cleared the volley
		if expired:
			v.queue_free()
			shots.erase(b)

func rest() -> void:
	state("rest",c.rest_s)
	stage.vulnerability = c.rest_s
	rig.play("Idle_B")
	pose(0)
	crate.hide()
	camera.hide()
	target.hide()

func tick(dt: float) -> void:
	projectiles(dt)
	timer = maxf(0,timer-dt)
	var p = stage.p
	var dx: float = p.position.x-position.x
	if stage.attack=="rest":
		stage.vulnerability = timer
		arms.pitch = .23+.12*sin(timer*9)
		rotation.z = .048*sin(timer*9)
		var stomp: bool = absf(dx)<1.17 and p.position.y>1.92 and p.position.y<3.36 and p.velocity.y<0
		if p.weapon_covers(position+Vector3.UP) or stomp:
			if stomp: p.stomp_bounce()
			stage.boss_hit()
		elif timer<=0:
			rotation.z = 0
			state("ready",c.boss_start)
		return
	if stage.attack!="return" and absf(dx)<1.05 and absf(p.position.y-position.y)<2.57:
		p.take_damage(position)
	match stage.attack:
		"return":
			var u: float = 1-timer/c.boss_start
			position.x = lerpf(start_x,stage.d.boss_x,smoothstep(0,1,u))
			position.y = sin(u*PI)*3.1
			if timer<=0: state("ready",c.boss_start)
		"ready":
			if timer>0: return
			direction = -1.0 if dx<=0 else 1.0
			rotation.y = direction*1.36
			match stage.phase:
				0:
					goal = clampf(p.position.x+signf(dx)*1.65,c.boss_min_x,c.boss_max_x)
					for x in stage.cover:
						if absf(goal-x)<2.4: goal = x+(-2.41 if dx<0 else 2.41)
					rig.play("Interact",.12,1.2,true)
					arms.arm_weight = 0
					target.position = Vector3(goal,.12,0)
					target.show()
					state("windup",c.chase_warn)
				1:
					remaining = int(c.volley)
					warn_box()
				2:
					remaining = int(c.pulse_count)
					camera.show()
					state("aim",c.flash_warn)
		"windup":
			arms.pitch = .21
			if timer<=0:
				pose(0)
				arms.arm_weight = 1
				arms.arm_swing = .72
				rig.play("Running_A",.09,1.48)
				state("rush",absf(goal-position.x)/c.boss_rush)
		"rush":
			position.x = move_toward(position.x,goal,c.boss_rush*dt)
			position.y = 0
			for x in stage.cover:
				position.y = maxf(position.y,1.53*(1-smoothstep(.75,2.4,absf(position.x-x))))
			if timer<=0: rest()
		"throw":
			var u: float = 1-timer/c.box_warn
			pose(.62+2.25*smoothstep(0,.68,u)-1.04*smoothstep(.74,1,u))
			arms.pitch = -.18*sin(u*PI)
			if timer<=0: release_box()
		"follow":
			pose(.62+1.21*timer/(c.box_interval-c.box_warn))
			if timer<=0:
				if remaining>0: warn_box()
				else: state("wait",c.box_flight)
		"aim":
			pose(1.49*smoothstep(0,.64,1-timer/c.flash_warn))
			lens.scale = Vector3.ONE*(.14+.31*(1-timer/c.flash_warn))
			if timer<=0: fire()
		"recoil":
			var kick := sin(PI*clampf((c.pulse_interval-timer)/.29,0,1))
			pose(1.49+.53*kick)
			arms.pitch = -.28*kick
			camera.rotation.x = -.35*kick
			lens.scale = Vector3.ONE*(.23+.6*kick)
			if timer<=0:
				if remaining>0: fire()
				else: state("wait",c.pulse_interval)
		"wait":
			if shots.is_empty(): rest()
