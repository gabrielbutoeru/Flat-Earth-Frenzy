class_name GlobeWalker
extends CharacterBody3D
## "Globo": un pianetino tondo che cammina (in un mondo piatto, è il nemico!).
## Pattuglia attorno al punto di partenza, quando vede il giocatore fa un
## saltello e lo insegue. Non cade dai bordi. Si sconfigge saltandogli in testa.

@export var patrol_speed := 2.0
@export var chase_speed := 4.5
## Distanza a cui nota il giocatore.
@export var detect_radius := 9.0
## Distanza massima dal punto di partenza durante la pattuglia.
@export var patrol_radius := 6.0
@export var turn_speed := 6.0
@export var gravity := 30.0

@onready var model: Node3D = $Model
@onready var foot_l: Node3D = $Model/FootL
@onready var foot_r: Node3D = $Model/FootR
@onready var edge_ray: RayCast3D = $EdgeRay
@onready var hurtbox: EnemyHurtbox = $Hurtbox

var _home: Vector3
var _yaw := 0.0
var _chasing := false
var _dead := false
var _walk := 0.0
var _turn_cooldown := 0.0
var _wander_timer := 3.0
var _foot_l_rest: Vector3
var _foot_r_rest: Vector3


func _ready() -> void:
	add_to_group("enemies")
	_home = global_position
	_yaw = rotation.y
	_foot_l_rest = foot_l.position
	_foot_r_rest = foot_r.position
	hurtbox.stomped.connect(_on_stomped)


func _physics_process(delta: float) -> void:
	if _dead:
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var desired_yaw := _yaw
	var speed := patrol_speed

	# --- Vede il giocatore? -----------------------------------------------
	var sees := false
	if player:
		var to_player := player.global_position - global_position
		sees = absf(to_player.y) < 2.0 \
			and Vector2(to_player.x, to_player.z).length() < detect_radius
		if sees:
			desired_yaw = atan2(-to_player.x, -to_player.z)
			speed = chase_speed
	if sees and not _chasing and is_on_floor():
		velocity.y = 5.0  # saltello di sorpresa
	_chasing = sees

	# --- Pattuglia ----------------------------------------------------------
	if not _chasing:
		var to_home := _home - global_position
		to_home.y = 0.0
		if to_home.length() > patrol_radius:
			desired_yaw = atan2(-to_home.x, -to_home.z)
		else:
			_wander_timer -= delta
			if _wander_timer <= 0.0:
				_wander_timer = randf_range(2.5, 5.0)
				_yaw += randf_range(-1.2, 1.2)
				desired_yaw = _yaw

	# --- Bordi e muri ---------------------------------------------------------
	_turn_cooldown = maxf(_turn_cooldown - delta, 0.0)
	var blocked := is_on_floor() and (not edge_ray.is_colliding() or is_on_wall())
	if blocked:
		if _chasing:
			speed = 0.0  # si ferma sul bordo invece di cadere
		elif _turn_cooldown <= 0.0:
			_yaw += PI
			desired_yaw = _yaw
			_turn_cooldown = 0.6

	_yaw = lerp_angle(_yaw, desired_yaw, 1.0 - exp(-turn_speed * delta))
	rotation.y = _yaw
	var forward := -global_basis.z
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	move_and_slide()
	_animate(delta, speed)


func _animate(delta: float, speed: float) -> void:
	if speed > 0.1 and is_on_floor():
		_walk += delta * speed * 4.0
	var s := sin(_walk)
	foot_l.position = _foot_l_rest + Vector3(0.0, maxf(s, 0.0) * 0.1, -s * 0.12)
	foot_r.position = _foot_r_rest + Vector3(0.0, maxf(-s, 0.0) * 0.1, s * 0.12)
	model.rotation.z = s * 0.08
	model.position.y = absf(cos(_walk)) * 0.05


func _on_stomped(_player: Player) -> void:
	_dead = true
	collision_layer = 0
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(model, "scale", Vector3(1.5, 0.2, 1.5), 0.08)
	tw.tween_interval(0.35)
	tw.tween_property(model, "scale", Vector3.ZERO, 0.15)
	tw.tween_callback(queue_free)
