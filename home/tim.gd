extends Player
## Campaign rules stay local to this player instance.
var reversed := 0.0
var slide_left := 0.0
var swiping := false

func _ready() -> void:
	var c := Home.cfg
	air_jumps = 0
	attack_air_hop = 0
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
	$CameraRig.process_mode = Node.PROCESS_MODE_DISABLED
	$CameraRig/SpringArm3D/Camera3D.current = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	model.rotation.y = -PI/2

func _physics_process(dt: float) -> void:
	reversed = maxf(0,reversed-dt)
	slide_left = maxf(0,slide_left-dt)
	super(dt)
	var depth: float = get_parent().depth_at(position.x)
	position.z = clampf(position.z,-depth,depth)
	if depth==0.0 or (absf(position.z)>=depth and velocity.z*position.z>0):
		velocity.z = 0.0
	if swiping:
		Input.action_release("crouch")
		swiping = false

func _camera_relative(axis: Vector2) -> Vector3:
	var z: float = axis.y if get_parent().depth_at(position.x)>0 else 0.0
	var yaw: float = get_parent().cam.rotation.y if get_parent().depth_at(position.x)>0 else 0.0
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

