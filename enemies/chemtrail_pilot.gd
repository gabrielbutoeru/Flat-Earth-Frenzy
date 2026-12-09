@tool
class_name ChemtrailPilot
extends BaseEnemy
## Pilota Scie Chimiche (Mondo 2, Megalopoli): aviatore basso con casco di
## pelle, occhialoni, maschera antigas e uno zaino pressurizzato con gli ugelli
## dietro. Corre avanti e indietro lungo il suo corridoio (la direzione in cui
## guarda all'inizio, per "run_length" metri) e quando Tim si avvicina scappa
## davanti a lui. Dietro di sé lascia una scia di nubi viola tossiche che
## restano "trail_time" secondi e fanno male.
## Si sconfigge aggirando la scia e colpendolo di fianco con la livella, o
## saltandogli in testa. Con la Tuta Astro la scia non fa male.
## Messo alle strette si ferma a tremare.

@export var run_length := 12.0
@export var walk_speed := 3.2
@export var flee_speed := 6.0
@export var flee_radius := 6.5
## Secondi di vita di ogni nube della scia.
@export var trail_time := 3.0
## Ogni quanti secondi esce una nube (mentre corre).
@export var puff_every := 0.2

const PUFF_COUNT := 18
const PUFF_RADIUS := 0.62

var _home := Vector3.ZERO
var _axis := Vector3.FORWARD
var _dir := 1.0  # verso lungo il corridoio
var _puff_t := 0.0
var _puffs: Array[Node3D] = []
var _puff_age: Array[float] = []
var _next_puff := 0
var _legs: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _nozzles: Array[Node3D] = []
var _walk := 0.0
var _cornered := false


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	_home = global_position
	_axis = -global_basis.z
	_axis.y = 0.0
	_axis = _axis.normalized()
	if _side:
		_axis = (_axis - _side.normal() * _axis.dot(_side.normal())).normalized()
	_make_puffs()


func _build() -> void:
	add_body_capsule(0.38, 1.3)
	var leather := mat(Color(0.5, 0.3, 0.16), 0.7)
	var suit := mat(Color(0.55, 0.6, 0.38), 0.8)
	var metal := mat(Color(0.7, 0.72, 0.76), 0.3, 0.7)
	var dark := mat(Color(0.15, 0.15, 0.17), 0.5)
	var glass := glow(Color(0.6, 0.9, 0.7), 0.6)
	var skin := mat(Color(1.0, 0.8, 0.65), 0.6)
	for sx in [-1.0, 1.0]:
		var leg := Node3D.new()
		leg.position = Vector3(0.12 * sx, 0.38, 0)
		model.add_child(leg)
		part(leg, "capsule", Vector3(0.1, 0.4, 0), suit, Vector3(0, -0.16, 0))
		part(leg, "box", Vector3(0.16, 0.12, 0.26), dark, Vector3(0, -0.34, -0.04))
		_legs.append(leg)
	part(model, "box", Vector3(0.52, 0.5, 0.36), suit, Vector3(0, 0.66, 0))
	part(model, "box", Vector3(0.54, 0.08, 0.38), leather, Vector3(0, 0.46, 0))
	for sx in [-1.0, 1.0]:
		var arm := Node3D.new()
		arm.position = Vector3(0.33 * sx, 0.84, 0)
		model.add_child(arm)
		part(arm, "capsule", Vector3(0.08, 0.42, 0), suit, Vector3(0, -0.18, 0))
		part(arm, "sphere", Vector3(0.085, 0, 0), leather, Vector3(0, -0.42, 0))
		_arms.append(arm)
	# Zaino pressurizzato: due bombole con ugelli posteriori.
	for sx in [-1.0, 1.0]:
		part(model, "capsule", Vector3(0.12, 0.62, 0), metal, Vector3(0.13 * sx, 0.72, 0.3))
		var nz := Node3D.new()
		nz.position = Vector3(0.13 * sx, 0.38, 0.38)
		model.add_child(nz)
		part(nz, "cone", Vector3(0.07, 0.16, 0), dark, Vector3.ZERO, Vector3(180, 0, 0))
		_nozzles.append(nz)
	part(model, "box", Vector3(0.36, 0.1, 0.1), dark, Vector3(0, 0.92, 0.3))
	# Testa: casco di pelle, occhialoni, maschera antigas.
	var head := Node3D.new()
	head.position.y = 1.18
	model.add_child(head)
	part(head, "sphere", Vector3(0.33, 0.6, 0), skin)
	var cap := part(head, "sphere", Vector3(0.345, 0, 0), leather, Vector3(0, 0.07, 0.02))
	cap.scale = Vector3(1.0, 0.85, 1.0)
	for sx in [-1.0, 1.0]:
		part(head, "box", Vector3(0.08, 0.26, 0.2), leather, Vector3(0.31 * sx, -0.1, 0.02))  # paraorecchie
		part(head, "cyl", Vector3(0.1, 0.06, 0.1), metal, Vector3(0.12 * sx, 0.12, -0.29), Vector3(90, 0, 0))
		part(head, "cyl", Vector3(0.075, 0.02, 0.075), glass, Vector3(0.12 * sx, 0.12, -0.33), Vector3(90, 0, 0))
	part(head, "box", Vector3(0.62, 0.05, 0.05), leather, Vector3(0, 0.12, -0.25))
	part(head, "sphere", Vector3(0.16, 0.24, 0), dark, Vector3(0, -0.1, -0.26))
	part(head, "cyl", Vector3(0.08, 0.12, 0.09), metal, Vector3(0, -0.12, -0.42), Vector3(90, 0, 0))

	add_hurtbox(_capsule(0.48, 1.5), Vector3(0, 0.75, 0), 0.3)


func _capsule(r: float, h: float) -> CapsuleShape3D:
	var s := CapsuleShape3D.new()
	s.radius = r
	s.height = h
	return s


## Nubi della scia (riusate a giro).
func _make_puffs() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.62, 0.35, 0.85, 0.78)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.emission_enabled = true
	m.emission = Color(0.45, 0.15, 0.6)
	m.emission_energy_multiplier = 0.6
	m.roughness = 1.0
	for i in PUFF_COUNT:
		var p := Node3D.new()
		p.top_level = true
		p.visible = false
		add_child(p)
		part(p, "sphere", Vector3(PUFF_RADIUS, 0, 0), m, Vector3.ZERO, Vector3.ZERO, false)
		part(p, "sphere", Vector3(PUFF_RADIUS * 0.7, 0, 0), m, Vector3(0.35, 0.2, 0.1), Vector3.ZERO, false)
		part(p, "sphere", Vector3(PUFF_RADIUS * 0.6, 0, 0), m, Vector3(-0.3, 0.15, -0.15), Vector3.ZERO, false)
		_puffs.append(p)
		_puff_age.append(-1.0)


func _physics_process(delta: float) -> void:
	_state_time += delta
	var player := get_player()
	var speed := walk_speed
	var along := (global_position - _home).dot(_axis)
	var half := run_length * 0.5
	_cornered = false
	if player and _near(player, flee_radius):
		# Scappa: lungo il corridoio, dalla parte opposta a Tim.
		var rel := (player.global_position - global_position).dot(_axis)
		_dir = -signf(rel) if absf(rel) > 0.2 else _dir
		speed = flee_speed
	var move := _axis * _dir
	var blocked := (along >= half and _dir > 0.0) or (along <= -half and _dir < 0.0) \
		or not ground_ahead(move, 0.8) or _wall_ahead(move)
	if blocked:
		if speed == flee_speed:
			_cornered = true  # in trappola: si ferma e trema
			speed = 0.0
		else:
			_dir = -_dir
			move = -move
			speed = 0.0
	turn_towards(atan2(-move.x, -move.z), delta, 12.0)
	velocity.x = move.x * speed
	velocity.z = move.z * speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	move_enemy()
	# Scia di nubi.
	_puff_t -= delta
	if speed > 0.1 and _puff_t <= 0.0:
		_puff_t = puff_every
		_spawn_puff()
	_update_puffs(delta, player)
	_animate(delta, speed)


func _near(player: Player, r: float) -> bool:
	var d := player.global_position - global_position
	return absf(d.y) < 2.5 and Vector2(d.x, d.z).length() < r


func _wall_ahead(dir: Vector3) -> bool:
	var from := global_position + Vector3.UP * 0.6
	var query := PhysicsRayQueryParameters3D.create(from, from + dir * 0.8, 1)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _spawn_puff() -> void:
	var p := _puffs[_next_puff]
	_puff_age[_next_puff] = 0.0
	_next_puff = (_next_puff + 1) % PUFF_COUNT
	p.global_position = global_position + global_basis.z * 0.55 + Vector3.UP * 0.55
	p.rotation.y = randf() * TAU
	p.scale = Vector3.ONE * 0.3
	p.visible = true
	p.reset_physics_interpolation()


func _update_puffs(delta: float, player: Player) -> void:
	var center := player.global_position + Vector3.UP * 0.7 if player else Vector3.INF
	for i in PUFF_COUNT:
		if _puff_age[i] < 0.0:
			continue
		_puff_age[i] += delta
		var age := _puff_age[i]
		var p := _puffs[i]
		if age >= trail_time:
			_puff_age[i] = -1.0
			p.visible = false
			continue
		# Si gonfia subito, poi si sgonfia alla fine.
		var s := minf(0.3 + age * 3.5, 1.0) * clampf((trail_time - age) / 0.5, 0.0, 1.0)
		p.scale = Vector3.ONE * maxf(s, 0.01)
		p.position.y += delta * 0.15
		p.rotation.y += delta * 0.6
		if player and not player.has_astro_suit and s > 0.55 and center.distance_to(p.global_position) < PUFF_RADIUS * s + 0.4:
			player.take_damage(p.global_position)


func _animate(delta: float, speed: float) -> void:
	if speed > 0.1:
		_walk += delta * speed * 3.2
	var s := sin(_walk) if speed > 0.1 else 0.0
	_legs[0].rotation.x = s * 0.8
	_legs[1].rotation.x = -s * 0.8
	_arms[0].rotation.x = -s * 0.7
	_arms[1].rotation.x = s * 0.7
	if _cornered:
		model.position.x = sin(_state_time * 50.0) * 0.03
		_arms[0].rotation.z = -2.4
		_arms[1].rotation.z = 2.4
	else:
		model.position.x = 0.0
		_arms[0].rotation.z = 0.0
		_arms[1].rotation.z = 0.0
	for n in _nozzles:
		n.scale = Vector3.ONE * (1.0 + (sin(_state_time * 30.0) * 0.15 if speed > 0.1 else 0.0))


func _defeat() -> void:
	super()
	for p in _puffs:
		var tw := p.create_tween()
		tw.tween_property(p, "scale", Vector3.ONE * 0.01, 0.3)
		tw.tween_callback(p.hide)
	_puff_age.fill(-1.0)
