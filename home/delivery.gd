extends RefCounted
## One load per attempt. Coordinates are in the same space as the ramp and Tim.
enum Phase { PARKED, SIGNAL, FALL, ROLL, GONE }
var phase := Phase.PARKED
var timer := 0.0
var origin: float
var bed: Vector3
var radius: float
var config: Dictionary
var ramp: Dictionary
var ball: MeshInstance3D
var light: MeshInstance3D
var shade: MeshInstance3D
var step: StaticBody3D
var hit := false

func setup(level, x: float) -> void:
	config = level.d.delivery
	radius = config.radius
	origin = x
	for a in level.shelves:
		if a.kind=="ramp" and absf(a.x-x)<4:
			ramp = a
			break
	assert(not ramp.is_empty())
	var truck: Node3D = level.art.model("cellar_truck")
	level.kit.add_child(truck)
	truck.position = Vector3(x+1,level.ground(x+1),config.truck_depth)
	var parking := MeshInstance3D.new()
	parking.mesh = level.art.contact
	parking.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	truck.add_child(parking)
	parking.position = Vector3(3.12,.05,0)
	parking.scale = Vector3(3.54,1,1.73)
	shade = MeshInstance3D.new()
	shade.mesh = level.art.contact
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	level.kit.add_child(shade)
	light = level.art.model("cellar_beacon")
	truck.add_child(light)
	light.position = Vector3(.106,3.83,.972)
	bed = truck.position+Vector3(.59,1.27+radius,.73)
	ball = level.art.model("cellar_orb")
	level.kit.add_child(ball)
	step = level.kit.solid(x,0,1.7*radius,.14)
	var sphere := SphereShape3D.new()
	sphere.radius = radius
	step.get_child(0).shape = sphere
	reset()

func reset() -> void:
	phase = Phase.PARKED
	timer = 0.0
	hit = false
	step.collision_layer = 0
	light.hide()
	ball.show()
	shade.hide()
	ball.rotation.z = 0
	ball.scale = Vector3.ONE*radius
	ball.position = bed
	ball.reset_physics_interpolation()

func tick(level, dt: float) -> void:
	if phase==Phase.GONE: return
	var p: CharacterBody3D = level.p
	if phase==Phase.PARKED:
		if p.position.x<origin-config.trigger: return
		phase = Phase.SIGNAL
	var flat: bool = ramp.left>0
	if phase==Phase.SIGNAL:
		if flat:
			light.hide()
			return
		timer += dt
		light.visible = fmod(timer,.18)<.12
		if timer<config.warning: return
		phase = Phase.FALL
		light.hide()
		timer = 0.0
	var slope := tan(float(ramp.v.rotation.z))
	if phase==Phase.FALL:
		timer += dt
		var f := minf(1, timer/config.fall)
		var drop := Vector3(origin,level.surface_height(origin)+radius*sqrt(1+slope*slope),0)
		ball.position = bed.lerp(drop,f)
		ball.position.y = lerpf(bed.y,drop.y,f*f)
		ball.rotation.z = 1.59*f/radius
		if f<1: return
		phase = Phase.ROLL
	var distance := 0.0 if flat else float(level.c.ball_roll_speed)*dt
	ball.position.x -= distance
	ball.rotation.z += distance/radius
	var remaining: float = ball.position.x-origin+config.runout
	if remaining<=0:
		phase = Phase.GONE
		ball.hide()
		shade.hide()
		step.collision_layer = 0
		return
	var size := radius*smoothstep(0,1.15,remaining)
	ball.scale = Vector3.ONE*maxf(.001,size)
	var x := ball.position.x
	ball.position.y = level.surface_height(x)+size*(sqrt(1+slope*slope) if x>=ramp.x-4 else 1.0)
	shade.show()
	shade.position = Vector3(x,level.surface_height(x)+.048,0)
	shade.scale = Vector3(size*1.17,1,size*.95)
	shade.rotation.z = ramp.v.rotation.z if x>=ramp.x-4 else 0.0
	step.position = ball.position
	step.collision_layer = 1 if flat and size>.01 else 0
	if flat: (step.get_child(0).shape as SphereShape3D).radius = maxf(.01,size)
	if flat or hit or remaining<1.15: return
	# Closest point on Tim's vertical capsule, measured after rolling.
	var near := p.position
	near.y += clampf(ball.position.y-near.y,.4,1.1)
	if near.distance_squared_to(ball.position)<(radius+.32)*(radius+.32):
		hit = true
		p.take_damage(ball.position)
