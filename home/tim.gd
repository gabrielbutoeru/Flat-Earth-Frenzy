extends Player
## Campaign rules stay local to this player instance.
var reversed := 0.0
var slide_left := 0.0
var swiping := false
var carried_axis := 0.0
var exit_axis := 0.0

func _ready() -> void:
	var c := Home.cfg
	air_jumps = int(c.air_jumps)
	air_jump_velocity = c.air_jump
	jump_cut_multiplier = c.cut
	attack_air_hop = 0
	attack_lunge = 0
	walk_speed = c.move
	run_speed = c.run
	ground_acceleration = c.accel
	run_acceleration = c.accel
	coyote_time = c.coyote
	jump_buffer_time = c.buffer
	jump_velocities = [float(c.jump),float(c.jump),float(c.jump)]
	jump_speed_bonus = 0
	simple_controls = 2
	invincibility_time = c.invulnerable
	roll_jump_velocity = c.slide_jump
	kill_height = -50
	super()
	has_weapon = true
	has_foil_hat = true
	preload("res://home/costume.gd").wear(_rig,model,foil_hat,Home.outfit())
	$CameraRig.process_mode = Node.PROCESS_MODE_DISABLED
	$CameraRig/SpringArm3D/Camera3D.current = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	model.rotation.y = -PI/2

func _air_jump(dir: Vector3) -> void:
	super(dir)
	# Let a short second tap deliver the full recovery impulse on touchscreens.
	_can_cut_jump = false

func _physics_process(dt: float) -> void:
	reversed = maxf(0,reversed-dt)
	slide_left = maxf(0,slide_left-dt)
	super(dt)
	var depth: float = get_parent().depth_at(position.x)
	position.z = clampf(position.z,-depth,depth)
	if depth==0.0 or (absf(position.z)>=depth and velocity.z*position.z>0):
		velocity.z = 0.0
	if not get_parent().stopped and visible: get_parent().follow(dt)
	if swiping:
		Input.action_release("crouch")
		swiping = false

func _ground_move(dir: Vector3, dt: float) -> void:
	_magnet_frame = 0
	magnet_target = Vector3(NAN,NAN,NAN)
	if dir.is_zero_approx() and not _rolling and _hurt_lock<=0:
		_set_hvel(Vector2.ZERO)
		_skidding = false
		return
	super(dir,dt)

func _lands_on(landing: Vector2, feet: float, h: float, cache: Dictionary) -> bool:
	# A higher surface ahead isn't a gap. Don't brake onto the lower floor
	# while the intended target is the step immediately in front of Tim.
	var key := snappedf(h,.05)
	if not cache.has(key):
		var height := _surface_height(landing,feet)
		cache[key] = not is_nan(height) and height>=h-.10
	return cache[key]

func _landing_assist(dir: Vector3, dt: float) -> void:
	# A correction must have a live direction and a reachable landing below.
	# In particular, never steer toward a target cached before a release.
	if dir.length_squared()<.01 or velocity.y>0 or not magnet_enabled or Game.magnet_scale<=0:
		magnet_target = Vector3(NAN,NAN,NAN)
		_magnet_frame = 0
		return
	if not is_nan(magnet_target.x) and (magnet_target-position).dot(dir)<=0:
		_magnet_frame = 0
	var before := velocity
	super(dir,dt)
	if not is_nan(magnet_target.x) and ((magnet_target-position).dot(dir)<=0 or velocity.dot(dir)<0):
		velocity = before
		magnet_target = Vector3(NAN,NAN,NAN)
		_magnet_frame = 0

func _try_ledge_assist(dir: Vector3, pre_hvel: Vector2) -> void:
	if magnet_enabled and Game.magnet_scale>0 and dir.length_squared()>=.01:
		super(dir,pre_hvel)

func _camera_relative(axis: Vector2) -> Vector3:
	if axis.length_squared()<.0064:
		# Player supplies zero during knockback. Preserve an uninterrupted hold
		# across that lock, but still stop immediately on an actual release.
		if _hurt_lock>0 and not Input.get_vector("move_left","move_right","move_forward","move_back").is_zero_approx():
			return Vector3.ZERO
		carried_axis = 0.0
		exit_axis = 0.0
		return Vector3.ZERO
	var free: bool = get_parent().depth_at(position.x)>0
	# Keep a held side input moving down the path as the camera swings behind Tim.
	# Steering or rotating explicitly hands control back to the camera immediately.
	var level := get_parent()
	var row: Array = level.orbit.run_at(position.x)
	var end: float = row[1] if free else -INF
	# Carry a backwards hold through a side-view blend just like a forward hold.
	if axis.y>.6 and absf(axis.x)<.35 and not level.orbit.manual:
		if not free or level.orbit.weight(position.x)<.85: return Vector3.LEFT*axis.y*(-1 if reversed>0 else 1)
	var forward: bool = axis.y<-.6 and absf(axis.x)<.35 and not level.orbit.manual
	if not forward: exit_axis = 0.0
	if not free:
		carried_axis = signf(axis.x)
		if forward: return Vector3.RIGHT*(-axis.y)*(-1 if reversed>0 else 1)
	elif forward:
		carried_axis = 0.0
		# Preserve forward intent until the trailing camera can take over.
		# Otherwise the stick points into the locked depth at the first metre.
		var blend: float = level.c.orbit.blend
		var entering: bool = position.x<row[0]+blend*.8
		if position.x<end-blend: exit_axis = 0.0
		elif velocity.x>1: exit_axis = 1.0
		if entering or exit_axis>0:
			return Vector3.RIGHT*(-axis.y)*(-1 if reversed>0 else 1)
	elif absf(axis.y)>.16 or signf(axis.x)!=carried_axis or get_parent().orbit.manual:
		carried_axis = 0.0
	if not free or carried_axis!=0: return Vector3.RIGHT*axis.x*(-1 if reversed>0 else 1)
	var z := axis.y
	var yaw: float = get_parent().cam.rotation.y
	return Vector3(axis.x,0,z).rotated(Vector3.UP,yaw) * (-1 if reversed > 0 else 1)

func _update_wall_slide(_dir: Vector3,_ground: bool) -> void:
	_wall_sliding = false

func _attack_pressed() -> bool:
	return Input.is_action_just_pressed("attack") and not get_parent().context_action()

func _update_crouch(ground: bool, control: bool) -> void:
	if not control: return
	if _rolling:
		var leap := Input.is_action_just_pressed("jump")
		if (leap or slide_left <= 0) and _can_stand_up():
			_end_roll(leap and ground)
		return
	if ground and Input.is_action_just_pressed("crouch") and _can_roll():
		slide_left = Home.cfg.slide
		_start_roll()

func _crouch_jump() -> void:
	if _can_stand_up():
		_end_roll(true)

func take_damage(from: Vector3) -> void:
	if _invincible > 0 or Game.completed: return
	Game.damage()
	get_parent().failed = true
	if Game.health == 0:
		_die()
		return
	_invincible = invincibility_time
	_hurt_lock = hurt_lock_time
	velocity = Vector3(signf(position.x-from.x)*knockback_speed,knockback_up,0)
	Sfx.play(Sfx.FALL,-9.0)

func _die() -> void:
	get_parent().retry(true)
