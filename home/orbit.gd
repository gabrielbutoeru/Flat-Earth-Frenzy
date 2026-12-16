extends RefCounted
## A continuous side-to-orbit rig. The chase, car and boss supply their own shots.
var yaw := 0.0
var elevation := 0.0
var shown_tip := false
var center := Vector3.ZERO
var area: Dictionary
var tuning: Dictionary

func setup(zone: Dictionary, settings: Dictionary) -> void:
	area = zone
	tuning = settings
	reset()

func reset() -> void:
	yaw = 0.0
	elevation = deg_to_rad(tuning.pitch)

func weight(x: float) -> float:
	var a: float = area.span[0]
	var b: float = area.span[1]
	return smoothstep(a,a+tuning.blend,x)*(1.0-smoothstep(b-tuning.blend,b,x))

func adjust(turn: Vector2) -> void:
	yaw = wrapf(yaw-turn.x,-PI,PI)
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
	var turn := lerp_angle(cam.rotation.y,yaw*smoothstep(.03,.76,t),speed)
	var tilt := lerpf(-cam.rotation.x,lerpf(pitch,elevation,t),speed)
	var focus := player+Vector3.UP*1.14
	var length := lerpf(side.distance_to(focus),float(tuning.distance),t)
	var aim := (side-Vector3(0,sin(pitch),cos(pitch))*length).lerp(focus,t)
	var back := Vector3(0,sin(tilt),cos(tilt)).rotated(Vector3.UP,turn)
	center = center.lerp(aim,speed)
	var radius := length
	# Clip against solid terrain in free view. Ignore triggers and Tim's own capsule.
	if t>0 and level.is_inside_tree():
		var query := PhysicsRayQueryParameters3D.create(center,center+back*length,1,[level.p.get_rid()])
		var hit: Dictionary = level.get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			radius = clampf(center.distance_to(hit.position)-.34,2.4,length)
	cam.position = center+back*radius
	cam.rotation = Vector3(-tilt,turn,0)
	level.art.clear_sightline(player,cam.position)
	# Opposite sets cut away when the camera travels behind the action.
	cam.set_cull_mask_value(9,cam.position.z> -7.6)
	cam.set_cull_mask_value(10,cam.position.z<7.6)
	if dt>=1: cam.reset_physics_interpolation()
