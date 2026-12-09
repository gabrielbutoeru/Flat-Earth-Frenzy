@tool
class_name SpringLizard
extends BaseEnemy
## Uomo Lucertola Molla (Mondo 3, Ghiacciaio): un rettiliano verde con un casco
## da astronauta trasparente, montato su una grossa molla al posto delle gambe.
## Rimbalza sul posto due volte a ritmo regolare; al terzo salto compie un
## balzo parabolico ampio verso dove si trova Tim in quel momento.
## - Saltargli in testa funziona sempre (meglio tra un rimbalzo e l'altro).
## - La livella funziona solo quando è a terra (all'atterraggio, mentre la
##   molla si comprime); in aria il casco la fa rimbalzare.

@export var detect_radius := 10.0
@export var hop_velocity := 6.5
@export var leap_max_distance := 7.5
## Secondi a terra tra un salto e l'altro (molla compressa).
@export var ground_time := 0.45
## Prima del balzo grande si carica più a lungo (avviso).
@export var leap_charge_time := 0.7
@export_range(0.0, 1.0, 0.01) var phase := 0.0

const LEAP_GRAVITY := 24.0

var _hops := 0
var _ground_t := 0.0
var _airborne := false
var _leaping := false
var _spring: Node3D
var _body: Node3D
var _eye_mat: StandardMaterial3D


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	gravity = LEAP_GRAVITY
	_ground_t = ground_time * (1.0 + phase * 2.0)


func _build() -> void:
	add_body_capsule(0.4, 1.6)
	var green := mat(Color(0.35, 0.72, 0.3), 0.55)
	var belly := mat(Color(0.85, 0.9, 0.55), 0.6)
	var metal := mat(Color(0.75, 0.77, 0.8), 0.25, 0.8)
	var dark := mat(Color(0.1, 0.1, 0.12), 0.4)
	_eye_mat = glow(Color(1.0, 0.85, 0.1), 1.5)
	# Molla: anelli impilati su una base.
	_spring = Node3D.new()
	_spring.name = "Spring"
	model.add_child(_spring)
	part(_spring, "cyl", Vector3(0.32, 0.08, 0.32), dark, Vector3(0, 0.04, 0))
	for i in 6:
		part(_spring, "torus", Vector3(0.18, 0.27, 0), metal, Vector3(0, 0.14 + i * 0.1, 0), Vector3(4 if i % 2 == 0 else -4, 0, 0))
	# Corpo (si appoggia in cima alla molla).
	_body = Node3D.new()
	_body.name = "Body"
	_body.position.y = 0.7
	model.add_child(_body)
	part(_body, "capsule", Vector3(0.32, 0.75, 0), green, Vector3(0, 0.35, 0))
	var b := part(_body, "sphere", Vector3(0.24, 0.5, 0), belly, Vector3(0, 0.32, -0.15))
	b.scale = Vector3(1.0, 1.0, 0.6)
	for sx in [-1.0, 1.0]:
		part(_body, "capsule", Vector3(0.08, 0.4, 0), green, Vector3(0.36 * sx, 0.45, -0.05), Vector3(-40, 0, 25 * sx))
	# Coda.
	part(_body, "cone", Vector3(0.12, 0.6, 0), green, Vector3(0, 0.1, 0.38), Vector3(-60, 0, 0))
	# Testa da lucertola con casco a bolla.
	var head := Node3D.new()
	head.position.y = 0.92
	_body.add_child(head)
	part(head, "sphere", Vector3(0.27, 0.48, 0), green)
	var snout := part(head, "sphere", Vector3(0.17, 0.24, 0), green, Vector3(0, -0.06, -0.22))
	snout.scale = Vector3(1.0, 0.8, 1.2)
	for sx in [-1.0, 1.0]:
		part(head, "sphere", Vector3(0.08, 0, 0), _eye_mat, Vector3(0.14 * sx, 0.08, -0.17))
		part(head, "capsule", Vector3(0.015, 0.1, 0), dark, Vector3(0.14 * sx, 0.08, -0.245))
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.8, 0.95, 1.0, 0.22)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.0
	glass.metallic = 0.3
	glass.rim_enabled = true
	glass.rim = 1.0
	part(head, "sphere", Vector3(0.43, 0.86, 0), glass, Vector3(0, 0.03, 0), Vector3.ZERO, false)
	part(head, "torus", Vector3(0.36, 0.44, 0), metal, Vector3(0, -0.32, 0))

	add_hurtbox(_capsule(0.5, 1.7), Vector3(0, 0.95, 0), 0.3)


func _capsule(r: float, h: float) -> CapsuleShape3D:
	var s := CapsuleShape3D.new()
	s.radius = r
	s.height = h
	return s


func _physics_process(delta: float) -> void:
	_state_time += delta
	var player := get_player()
	var near := false
	if player:
		var d := player.global_position - global_position
		near = Vector2(d.x, d.z).length() < detect_radius and absf(d.y) < 5.0
		if near and not _airborne:
			turn_towards(yaw_to(player.global_position), delta, 5.0)
	var on_floor := is_on_floor()
	if _airborne:
		velocity.y -= gravity * delta
		if on_floor and velocity.y <= 0.0:
			_land()
		# La molla si allunga in salita.
		var stretch := clampf(1.0 + velocity.y * 0.05, 0.8, 1.5)
		_set_spring(stretch)
	else:
		velocity.x = 0.0
		velocity.z = 0.0
		if not on_floor:
			velocity.y -= gravity * delta
		_ground_t -= delta
		var charge := leap_charge_time if _hops >= 2 else ground_time
		# Molla compressa: si schiaccia di più prima del balzo grande.
		var k := clampf(1.0 - _ground_t / charge, 0.0, 1.0)
		_set_spring(1.0 - k * (0.5 if _hops >= 2 else 0.3))
		if _hops >= 2:
			_body.position.x = sin(_state_time * 45.0) * 0.03 * k
		if _ground_t <= 0.0 and on_floor:
			_jump(player if near else null)
	move_enemy()


func _set_spring(s: float) -> void:
	_spring.scale = Vector3(1.0 + (1.0 - s) * 0.4, s, 1.0 + (1.0 - s) * 0.4)
	_body.position.y = 0.08 + 0.62 * s


func _jump(player: Player) -> void:
	_airborne = true
	_body.position.x = 0.0
	if _hops >= 2:
		_hops = 0
		if player and _leap_to(player):
			return
	_hops += 1
	_leaping = false
	velocity = Vector3(0, hop_velocity, 0)
	Sfx.play_at(self, Sfx.tone(300.0, 0.14, 500.0, 0.2), 16.0)


## Balzo parabolico verso dove si trova Tim adesso (se lì c'è terra).
func _leap_to(player: Player) -> bool:
	var target := onto_plane(player.global_position)
	var d := target - global_position
	var flat := Vector3(d.x, 0.0, d.z)
	if flat.length() > leap_max_distance:
		flat = flat.normalized() * leap_max_distance
	target = Vector3(global_position.x + flat.x, target.y, global_position.z + flat.z)
	var from := target + Vector3.UP * 3.0
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 8.0, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return false
	target.y = hit.position.y
	var t := clampf(flat.length() / 6.0, 0.75, 1.25)
	var dy := target.y - global_position.y
	velocity = flat / t
	velocity.y = (dy + 0.5 * gravity * t * t) / t
	_leaping = true
	EnemyRoutine.pop_icon(self, "!", 2.4, Color(0.5, 1.0, 0.4))
	Sfx.play_at(self, Sfx.tone(220.0, 0.3, 700.0, 0.3), 18.0)
	return true


func _land() -> void:
	_airborne = false
	velocity = Vector3.ZERO
	_ground_t = leap_charge_time if _hops >= 2 else ground_time
	if _leaping:
		_ground_t += 0.35  # dopo il balzo grande resta un attimo a terra
		_leaping = false
		Sfx.play_at(self, Sfx.noise(0.2, 8.0, 0.35, 5), 16.0)
	else:
		Sfx.play_at(self, Sfx.tone(180.0, 0.08, -60.0, 0.15), 12.0)


## Livella: solo a terra; in aria il casco la fa rimbalzare.
func hit_by_weapon(from: Vector3) -> void:
	if _dead:
		return
	if _airborne:
		clank(global_position + Vector3.UP * 1.7)
		return
	defeat_fly(from)
