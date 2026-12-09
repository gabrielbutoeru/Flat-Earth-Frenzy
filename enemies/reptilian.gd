@tool
class_name Reptilian
extends BaseEnemy
## Rettiliano Infiltrato: un impiegato in giacca e cravatta dall'aria innocua
## (con la valigetta). Solo le pupille verticali che lampeggiano e la punta di
## una coda verde che spunta da dietro lo tradiscono.
## Resta fermo fingendosi un passante; quando Tim arriva entro "reveal_radius"
## sibila, diventa verde, tira fuori artigli e coda e scatta in avanti.
## Si sconfigge con la livella appena si rivela (mentre sibila) o quando
## riprende fiato dopo lo scatto; durante lo scatto la livella non basta.
## Saltargli in testa funziona sempre.

enum State { TRAVESTITO, RIVELA, SCATTO, FIATONE, TORNA }

@export var reveal_radius := 4.0
## Durata del sibilo (finestra in cui la livella lo sconfigge).
@export var reveal_time := 0.6
@export var dash_speed := 13.0
@export var dash_time := 0.5
## Secondi senza fiato dopo lo scatto (di nuovo vulnerabile).
@export var recover_time := 1.1
@export var walk_speed := 2.0

const SKIN := Color(1.0, 0.82, 0.68)
const SCALES := Color(0.35, 0.72, 0.3)

var _home := Vector3.ZERO
var _home_yaw := 0.0
var _dash_dir := Vector3.ZERO
var _skin_mat: StandardMaterial3D
var _pupil_mat: StandardMaterial3D
var _claws: Array[Node3D] = []
var _tail: Node3D
var _arms: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _walk := 0.0
var _state := State.TRAVESTITO


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	_home = global_position
	_home_yaw = _yaw
	hurtbox.harmful = false


func _build() -> void:
	add_body_capsule(0.38, 1.7)
	_skin_mat = mat(SKIN, 0.6)
	var suit := mat(Color(0.32, 0.36, 0.44), 0.7)
	var shirt := mat(Color(0.96, 0.96, 0.96), 0.6)
	var tie := mat(Color(0.7, 0.12, 0.15), 0.5)
	var hair := mat(Color(0.3, 0.2, 0.12), 0.8)
	var shoes := mat(Color(0.1, 0.08, 0.08), 0.4)
	var green := mat(SCALES, 0.5)
	var white := mat(Color(1, 1, 0.92), 0.3)
	_pupil_mat = glow(Color(0.1, 0.1, 0.05), 0.0)
	# Gambe e corpo (proporzioni chibi: testa grande).
	for sx in [-1.0, 1.0]:
		var leg := Node3D.new()
		leg.position = Vector3(0.13 * sx, 0.48, 0)
		model.add_child(leg)
		part(leg, "capsule", Vector3(0.1, 0.5, 0), suit, Vector3(0, -0.2, 0))
		part(leg, "box", Vector3(0.16, 0.1, 0.26), shoes, Vector3(0, -0.43, -0.04))
		_legs.append(leg)
	part(model, "box", Vector3(0.58, 0.6, 0.38), suit, Vector3(0, 0.78, 0))
	part(model, "prism", Vector3(0.22, 0.3, 0.02), shirt, Vector3(0, 0.92, -0.195), Vector3(0, 0, 180))
	part(model, "box", Vector3(0.07, 0.3, 0.02), tie, Vector3(0, 0.86, -0.2))
	for sx in [-1.0, 1.0]:
		var arm := Node3D.new()
		arm.position = Vector3(0.36 * sx, 1.02, 0)
		model.add_child(arm)
		part(arm, "capsule", Vector3(0.09, 0.5, 0), suit, Vector3(0, -0.22, 0))
		part(arm, "sphere", Vector3(0.09, 0, 0), _skin_mat, Vector3(0, -0.5, 0))
		for k in 3:
			var claw := part(arm, "cone", Vector3(0.025, 0.14, 0), white,
				Vector3((k - 1) * 0.04, -0.62, -0.03), Vector3(0, 0, 0))
			claw.scale = Vector3.ZERO
			_claws.append(claw)
		_arms.append(arm)
	# Valigetta nella mano destra.
	part(_arms[1], "box", Vector3(0.08, 0.26, 0.34), mat(Color(0.45, 0.28, 0.15), 0.6), Vector3(0.02, -0.66, 0))
	# Testa.
	var head := Node3D.new()
	head.position.y = 1.4
	model.add_child(head)
	part(head, "sphere", Vector3(0.36, 0.68, 0), _skin_mat)
	var comb := part(head, "sphere", Vector3(0.34, 0, 0), hair, Vector3(0.03, 0.17, 0.04))
	comb.scale = Vector3(1.02, 0.5, 1.0)
	for sx in [-1.0, 1.0]:
		part(head, "sphere", Vector3(0.085, 0.13, 0), white, Vector3(0.13 * sx, 0.02, -0.31))
		part(head, "capsule", Vector3(0.018, 0.11, 0), _pupil_mat, Vector3(0.13 * sx, 0.02, -0.39))
	part(head, "capsule", Vector3(0.02, 0.14, 0), mat(Color(0.5, 0.25, 0.25)), Vector3(0, -0.15, -0.33), Vector3(0, 0, 90))
	# Coda squamosa: ne spunta solo la punta, finché non si rivela.
	_tail = Node3D.new()
	_tail.position = Vector3(0, 0.55, 0.18)
	model.add_child(_tail)
	var seg := _tail
	for i in 4:
		var s := Node3D.new()
		s.position = Vector3(0, -0.02, 0.16) if i > 0 else Vector3.ZERO
		s.rotation.x = 0.35
		seg.add_child(s)
		part(s, "cone" if i == 3 else "capsule", Vector3(0.09 - i * 0.017, 0.26, 0), green,
			Vector3(0, 0, 0.1), Vector3(90, 0, 0))
		seg = s
	_tail.scale = Vector3.ONE * 0.4

	add_hurtbox(_capsule(0.5, 1.8), Vector3(0, 0.95, 0), 0.35)


func _capsule(r: float, h: float) -> CapsuleShape3D:
	var s := CapsuleShape3D.new()
	s.radius = r
	s.height = h
	return s


func _physics_process(delta: float) -> void:
	_state_time += delta
	var player := get_player()
	var speed := 0.0
	var desired_yaw := _yaw
	var forward := -global_basis.z

	# Le pupille lampeggiano ogni tanto (anche travestito: è l'indizio).
	var blink := fmod(_state_time + 0.37, 2.2) < 0.15 or _state != State.TRAVESTITO
	_pupil_mat.emission = Color(1.0, 0.85, 0.1)
	_pupil_mat.emission_energy_multiplier = 3.0 if blink else 0.0

	match _state:
		State.TRAVESTITO:
			# Finge di aspettare: si dondola e guarda l'orologio.
			model.position.y = absf(sin(_state_time * 1.6)) * 0.02
			_tail.rotation.y = sin(_state_time * 2.5) * 0.3
			if player and _near(player, reveal_radius):
				_reveal()
		State.RIVELA:
			if player:
				desired_yaw = yaw_to(player.global_position)
			model.position.y = 0.0
			_tail.rotation.y = sin(_state_time * 25.0) * 0.5
			model.rotation.x = -0.15 * sin(_state_time * 30.0)
			if _state_time >= reveal_time:
				model.rotation.x = 0.0
				_dash_dir = forward
				if player:
					var to := onto_plane(player.global_position) - global_position
					to.y = 0.0
					if to.length() > 0.1:
						_dash_dir = to.normalized()
				_set_state(State.SCATTO)
		State.SCATTO:
			desired_yaw = atan2(-_dash_dir.x, -_dash_dir.z)
			speed = dash_speed if ground_ahead(_dash_dir, 0.8) else 0.0
			forward = _dash_dir
			model.rotation.x = -0.35
			if _state_time >= dash_time or speed == 0.0:
				model.rotation.x = 0.0
				_set_state(State.FIATONE)
				EnemyRoutine.pop_icon(self, "~", 2.0, Color(0.7, 1.0, 0.6))
		State.FIATONE:
			model.position.y = -absf(sin(_state_time * 9.0)) * 0.05
			if _state_time >= recover_time:
				if player and _near(player, reveal_radius * 1.5):
					_reveal()
				else:
					_set_state(State.TORNA)
		State.TORNA:
			var to := _home - global_position
			to.y = 0.0
			if to.length() < 0.2:
				desired_yaw = _home_yaw
				if absf(angle_difference(_yaw, _home_yaw)) < 0.1:
					_disguise()
			else:
				desired_yaw = yaw_to(_home)
				speed = walk_speed
				forward = to.normalized()
			if player and _near(player, reveal_radius):
				_reveal()

	turn_towards(desired_yaw, delta, 14.0 if _state == State.SCATTO else turn_speed)
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	move_enemy()
	_animate(delta, speed)


func _near(player: Player, r: float) -> bool:
	var d := player.global_position - global_position
	return absf(d.y) < 2.0 and Vector2(d.x, d.z).length() < r


func _set_state(state: State) -> void:
	_state = state
	_state_time = 0.0


func _reveal() -> void:
	_set_state(State.RIVELA)
	hurtbox.harmful = true
	Sfx.play_at(self, Sfx.noise(reveal_time, 2.0, 0.35, 3))
	EnemyRoutine.pop_icon(self, "!", 2.1, Color(0.4, 1.0, 0.3))
	var tw := create_tween().set_parallel()
	tw.tween_property(_skin_mat, "albedo_color", SCALES, 0.2)
	tw.tween_property(_tail, "scale", Vector3.ONE * 1.2, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for c in _claws:
		tw.tween_property(c, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in _arms.size():
		tw.tween_property(_arms[i], "rotation:x", -1.2, 0.2)


func _disguise() -> void:
	_set_state(State.TRAVESTITO)
	hurtbox.harmful = false
	var tw := create_tween().set_parallel()
	tw.tween_property(_skin_mat, "albedo_color", SKIN, 0.5)
	tw.tween_property(_tail, "scale", Vector3.ONE * 0.4, 0.4)
	for c in _claws:
		tw.tween_property(c, "scale", Vector3.ZERO, 0.3)
	for a in _arms:
		tw.tween_property(a, "rotation:x", 0.0, 0.3)


func _animate(delta: float, speed: float) -> void:
	if speed > 0.1:
		_walk += delta * speed * 3.5
	var s := sin(_walk) if speed > 0.1 else 0.0
	_legs[0].rotation.x = s * 0.6
	_legs[1].rotation.x = -s * 0.6
	if _state == State.TRAVESTITO or _state == State.TORNA:
		_arms[0].rotation.x = -s * 0.4
		_arms[1].rotation.x = s * 0.4


## Livella: funziona solo mentre si rivela e mentre riprende fiato.
func hit_by_weapon(from: Vector3) -> void:
	if _dead:
		return
	if _state == State.RIVELA or _state == State.FIATONE:
		defeat_fly(from)
	elif _state == State.TRAVESTITO or _state == State.TORNA:
		_reveal()  # colto sul fatto: si rivela subito
	else:
		clank(global_position + Vector3.UP * 1.2)
