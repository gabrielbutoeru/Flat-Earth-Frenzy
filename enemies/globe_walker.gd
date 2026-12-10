@tool
class_name GlobeWalker
extends CharacterBody3D
## "Globo": un pianetino tondo che cammina (in un mondo piatto, è il nemico!).
## Segue la sua routine finché il giocatore non entra nel suo raggio d'azione:
## allora fa un saltello ("!") e lo insegue. Se il giocatore si allontana
## abbastanza si guarda attorno confuso ("?") e torna alla routine.
## Non cade dai bordi. Si sconfigge saltandogli in testa o con la livella.
## Nell'editor, selezionandolo, si vedono il percorso (giallo) e il raggio (rosso).

enum State { ROUTINE, ALLARME, INSEGUE, CONFUSO }

@export_group("Routine")
@export var routine: EnemyRoutine.Kind = EnemyRoutine.Kind.AVANTI_E_INDIETRO:
	set(value):
		routine = value
		_refresh_preview()
## Lunghezza del tratto (avanti e indietro) o raggio del giro (m).
@export var routine_distance := 4.0:
	set(value):
		routine_distance = value
		_refresh_preview()
## Tappe del percorso, relative al punto di partenza (solo per PERCORSO).
@export var custom_route: Array[Vector3] = []:
	set(value):
		custom_route = value
		_refresh_preview()
## PERCORSO: vero = avanti e indietro lungo le tappe, falso = in giro.
@export var route_ping_pong := false:
	set(value):
		route_ping_pong = value
		_refresh_preview()
## Sosta a ogni tappa (s).
@export var waypoint_wait := 0.6
@export var patrol_speed := 2.0

@export_group("Raggio d'azione")
## Entro questa distanza il Globo ti nota e ti insegue (m).
@export var action_radius := 6.0:
	set(value):
		action_radius = value
		_refresh_preview()
## Dislivello massimo per notarti (m): non vede chi è molto sopra o sotto.
@export var action_height := 2.0
## Smette di inseguirti oltre action_radius × questo valore.
@export var give_up_factor := 1.6
@export var chase_speed := 4.5

@export_group("Varie")
@export var turn_speed := 6.0
@export var gravity := 30.0

@onready var model: Node3D = $Model
@onready var foot_l: Node3D = $Model/FootL
@onready var foot_r: Node3D = $Model/FootR
@onready var edge_ray: RayCast3D = $EdgeRay
@onready var hurtbox: EnemyHurtbox = $Hurtbox

var _route := EnemyRoutine.new()
var _state := State.ROUTINE
var _state_time := 0.0
var _home_yaw := 0.0
var _yaw := 0.0
var _dead := false
var _walk := 0.0
var _turn_cooldown := 0.0
var _foot_l_rest: Vector3
var _foot_r_rest: Vector3
var _preview: MeshInstance3D


func _ready() -> void:
	if Engine.is_editor_hint():
		_refresh_preview()
		return
	add_to_group("enemies")
	_yaw = rotation.y
	_home_yaw = _yaw
	_route.setup(global_transform, routine, routine_distance, custom_route, route_ping_pong, waypoint_wait)
	_foot_l_rest = foot_l.position
	_foot_r_rest = foot_r.position
	hurtbox.stomped.connect(_on_stomped)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or _dead:
		return
	var player := get_tree().get_first_node_in_group("player") as Player
	var on_floor := is_on_floor()
	var desired_yaw := _yaw
	var speed := 0.0
	_state_time += delta

	match _state:
		State.ROUTINE:
			if _sees(player, action_radius):
				_set_state(State.ALLARME)
				EnemyRoutine.pop_icon(self, "!", 1.45, Color(1.0, 0.3, 0.15))
				if on_floor:
					velocity.y = 5.0  # saltello di sorpresa
			elif _route.is_stationary():
				# Di guardia: si guarda attorno ogni tanto.
				desired_yaw = _home_yaw + sin(_state_time * 0.8) * 0.9
			else:
				_route.tick(global_position, delta, 0.35, true)
				if not _route.is_waiting():
					desired_yaw = _yaw_to(_route.target())
					speed = patrol_speed
		State.ALLARME:
			desired_yaw = _yaw_to(player.global_position) if player else _yaw
			if _state_time > 0.35:
				_set_state(State.INSEGUE)
		State.INSEGUE:
			if not _sees(player, action_radius * give_up_factor):
				_set_state(State.CONFUSO)
				EnemyRoutine.pop_icon(self, "?", 1.45, Color(1.0, 0.9, 0.3))
			else:
				desired_yaw = _yaw_to(player.global_position)
				speed = chase_speed
		State.CONFUSO:
			# Si guarda a destra e a sinistra, poi torna alla routine.
			desired_yaw = _yaw + sin(_state_time * 9.0) * 0.12
			if _sees(player, action_radius):
				_set_state(State.ALLARME)
				EnemyRoutine.pop_icon(self, "!", 1.45, Color(1.0, 0.3, 0.15))
			elif _state_time > 1.2:
				_route.resume_from(global_position)
				_set_state(State.ROUTINE)

	# --- Bordi e muri -------------------------------------------------------------
	_turn_cooldown = maxf(_turn_cooldown - delta, 0.0)
	var blocked := on_floor and speed > 0.0 and (not edge_ray.is_colliding() or is_on_wall())
	if blocked:
		if _state == State.INSEGUE:
			speed = 0.0  # si ferma sul bordo invece di cadere
		elif _turn_cooldown <= 0.0:
			_route.advance()  # strada sbarrata: passa alla tappa dopo
			_turn_cooldown = 0.6

	# Prima si gira, poi cammina: niente camminate di lato.
	var turn := absf(angle_difference(_yaw, desired_yaw))
	speed *= clampf(1.0 - turn / 1.2, 0.0, 1.0)
	_yaw = lerp_angle(_yaw, desired_yaw, 1.0 - exp(-turn_speed * delta))
	rotation.y = _yaw
	var forward := -global_basis.z
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed
	if not on_floor:
		velocity.y -= gravity * delta
	move_and_slide()
	_animate(delta, speed)


## Il giocatore è dentro il raggio (e a un dislivello ragionevole)?
func _sees(player: Player, radius: float) -> bool:
	if player == null or player._dying:
		return false
	var d := player.global_position - global_position
	return absf(d.y) < action_height and Vector2(d.x, d.z).length() < radius


func _yaw_to(point: Vector3) -> float:
	var d := point - global_position
	if Vector2(d.x, d.z).length() < 0.05:
		return _yaw
	return atan2(-d.x, -d.z)


func _set_state(state: State) -> void:
	_state = state
	_state_time = 0.0


func _animate(delta: float, speed: float) -> void:
	if speed > 0.1 and is_on_floor():
		_walk += delta * speed * 4.0
	var s := sin(_walk)
	foot_l.position = _foot_l_rest + Vector3(0.0, maxf(s, 0.0) * 0.1, -s * 0.12)
	foot_r.position = _foot_r_rest + Vector3(0.0, maxf(-s, 0.0) * 0.1, s * 0.12)
	model.rotation.z = s * 0.08
	model.position.y = absf(cos(_walk)) * 0.05


# --- Editor -------------------------------------------------------------------------

func _refresh_preview() -> void:
	if not Engine.is_editor_hint() or not is_inside_tree():
		return
	if _preview == null:
		_preview = MeshInstance3D.new()
		_preview.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_preview)  # senza owner: non viene salvato nella scena
	_preview.mesh = EnemyRoutine.build_preview(
		EnemyRoutine.local_points(routine, routine_distance, custom_route),
		EnemyRoutine.is_loop(routine, route_ping_pong), action_radius)


# --- Sconfitta ----------------------------------------------------------------------

## Colpito con la livella: vola via girando come una trottola.
func hit_by_weapon(from: Vector3) -> void:
	if _dead:
		return
	_dead = true
	Sfx.play_at(self, Sfx.ENEMY_DEFEAT, 30.0, randf_range(0.95, 1.08))
	hurtbox.active = false
	collision_layer = 0
	var away := global_position - from
	away.y = 0.0
	away = away.normalized() if away.length() > 0.01 else -global_basis.z
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
	tw.tween_property(self, "global_position", global_position + away * 4.0 + Vector3.UP * 2.0, 0.5) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(model, "rotation", Vector3(TAU * 2.0, 0.0, TAU), 0.5)
	tw.chain().tween_property(model, "scale", Vector3.ZERO, 0.15)
	tw.chain().tween_callback(queue_free)


func _on_stomped(_player: Player) -> void:
	_dead = true
	Sfx.play_at(self, Sfx.ENEMY_DEFEAT, 30.0, randf_range(0.95, 1.08))
	collision_layer = 0
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(model, "scale", Vector3(1.5, 0.2, 1.5), 0.08)
	tw.tween_interval(0.35)
	tw.tween_property(model, "scale", Vector3.ZERO, 0.15)
	tw.tween_callback(queue_free)
