extends RefCounted
## A continuous side-to-orbit rig. The chase, car and boss supply their own shots.
var yaw := 0.0
var elevation := 0.0
var shown_tip := false
var manual := false
var radius := 0.0
var center := Vector3.ZERO
var area: Dictionary
var tuning: Dictionary

func setup(zone: Dictionary, settings: Dictionary) -> void:
	area = zone
	tuning = settings
	reset()

func reset() -> void:
	yaw = 0.0
	manual = false
	elevation = deg_to_rad(tuning.pitch)

func run_at(x: float) -> Array:
	for row in area.runs:
		if x>=row[0] and x<=row[1]: return row
	return []

func weight(x: float) -> float:
	var row := run_at(x)
	if row.is_empty(): return 0
	var blend := minf(tuning.blend,(row[1]-row[0])*.48)
	return smoothstep(0,blend,minf(x-row[0],row[1]-x))

func depth(x: float) -> float:
	var row := run_at(x)
	return 0.0 if row.is_empty() else weight(x)*row[2]

func adjust(turn: Vector2) -> void:
	if turn.length_squared()>.00001: manual = true
	yaw -= turn.x
	elevation = clampf(elevation+turn.y,deg_to_rad(tuning.min_pitch),deg_to_rad(tuning.max_pitch))

func drag(delta: Vector2, height: float) -> void:
	adjust(delta*float(tuning.sensitivity)/maxf(1,height))

func follow(level, dt: float, side: Vector3, pitch: float) -> void:
	var cam: Camera3D = level.cam
	var player: Vector3 = level.p.position
	var t := weight(player.x)
	if t<=0:
		reset()
	elif not level.stopped and not level.get_tree().paused:
		var stick := Input.get_vector("camera_left","camera_right","camera_up","camera_down")
		adjust(stick*float(tuning.speed)*minf(dt,.05))
		if t>.75 and not shown_tip and level.tip_time<=0:
			shown_tip = true
			var tip := "3D · Drag on the right to look around" if Game.touch_mode else ("3D · Right stick to look around" if Input.get_connected_joypads().size() else "3D · Right drag or Q / E to orbit")
			Game.show_message(tr(tip),2.6)
	var speed := 1.0-exp(-float(tuning.response)*dt) if dt<1 else 1.0
	# Stay on the orbit while crossing the rear meridian. A straight lerp would pass through Tim.
	var ease := t
	if t>0:
		# Start the turn before narrowing the lane. This lets a rightward
		# input at a checkpoint travel into the upcoming side section.
		var remaining: float = run_at(player.x)[1]-player.x
		ease = minf(t,smoothstep(0,tuning.blend*1.52,remaining))

	var trailing := -deg_to_rad(run_at(player.x)[3]) if t>0 else 0.0
	var angle := (trailing+yaw)*ease
	if manual and t<1: angle = wrapf(trailing+yaw,-PI,PI)*ease
	var turn := lerp_angle(cam.rotation.y,angle,speed)
	var tilt := lerpf(-cam.rotation.x,lerpf(pitch,elevation,t),speed)
	var focus := player+Vector3.UP*1.19+Vector3.RIGHT*(1.9*ease)
	var length := lerpf(side.distance_to(focus),float(tuning.distance),ease)
	var aim := (side-Vector3(0,sin(pitch),cos(pitch))*length).lerp(focus,t)
	var back := Vector3(0,sin(tilt),cos(tilt)).rotated(Vector3.UP,turn)
	center = center.lerp(aim,speed)
	var limit := length
	# Clip against solid terrain in free view. Ignore triggers and Tim's own capsule.
	if t>0 and level.is_inside_tree():
		var query := PhysicsRayQueryParameters3D.create(center,center+back*length,8,[level.p.get_rid()])
		var hit: Dictionary = level.get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			limit = clampf(center.distance_to(hit.position)-.34,2.6,length)
	radius = limit if dt>=1.0 else minf(limit,lerpf(radius,limit,speed))
	cam.position = center+back*radius
	cam.rotation = Vector3(-tilt,turn,0)
	level.art.clear_sightline(player,cam.position)
	# Opposite sets cut away when the camera travels behind the action.
	cam.set_cull_mask_value(level.art.PANORAMA,level.idx!=3 or player.x>76)
	cam.set_cull_mask_value(level.art.FOREGROUND,t>0 and (level.idx!=3 or player.x>76) and cam.position.z<(7.7 if cam.get_cull_mask_value(level.art.FOREGROUND) else 6.9))
	# Keep the far furniture visible from the raised side paths inside the house.
	var wall_limit := 9.15 if level.idx in [0,1] else 8.2
	cam.set_cull_mask_value(9,cam.position.z> (-wall_limit if cam.get_cull_mask_value(9) else 1.0-wall_limit))
	cam.set_cull_mask_value(10,cam.position.z<(wall_limit if cam.get_cull_mask_value(10) else wall_limit-1.0))
	if dt>=1: cam.reset_physics_interpolation()
