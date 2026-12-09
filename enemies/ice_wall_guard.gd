@tool
class_name IceWallGuard
extends BaseEnemy
## Guardia del Muro di Ghiaccio (Mondo 3, Ghiacciaio): soldato artico con
## parka blu scuro, casco con visiera e un grande scudo rettangolare di
## ghiaccio trasparente.
## Avanza piano tenendo lo scudo puntato verso Tim (si gira lentamente).
## Lo scudo respinge ogni attacco da davanti e spinge indietro chi lo tocca
## (senza fare danno: il pericolo è finire giù dal bordo).
## - Saltandogli in testa si rimbalza: si atterra alle spalle e lì la livella
##   funziona.
## - Lo Schianto Sismico (schianto a terra con gli Scarponi Magnetici) vicino a
##   lui frantuma lo scudo e lo stordisce: senza scudo va giù con qualunque colpo. Uno schianto proprio
##   sulla testa lo sconfigge subito.

@export var detect_radius := 9.0
@export var walk_speed := 1.6
## Gradi al secondo con cui si gira verso Tim.
@export var guard_turn_speed := 80.0
@export var shove_speed := 10.0
@export var stun_time := 1.6

const SHIELD_W := 1.35
const SHIELD_H := 1.75

var _shield: Node3D
var _shield_mat: StandardMaterial3D
var _has_shield := true
var _stun := 0.0
var _shove_cd := 0.0
var _legs: Array[Node3D] = []
var _walk := 0.0


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	add_to_group("seismic")
	hurtbox.harmful = false
	hurtbox.stomp_needs_pound = true
	hurtbox.bounced_off.connect(func(_p): Sfx.play_at(self, Sfx.tone(500.0, 0.08, 200.0, 0.2)))


func _build() -> void:
	add_body_capsule(0.45, 1.8)
	var parka := mat(Color(0.12, 0.2, 0.42), 0.8)
	var fur := mat(Color(0.96, 0.95, 0.9), 1.0)
	var dark := mat(Color(0.12, 0.12, 0.14), 0.5)
	var helmet := mat(Color(0.82, 0.86, 0.9), 0.35, 0.4)
	var skin := mat(Color(1.0, 0.8, 0.66), 0.6)
	for sx in [-1.0, 1.0]:
		var leg := Node3D.new()
		leg.position = Vector3(0.15 * sx, 0.5, 0)
		model.add_child(leg)
		part(leg, "capsule", Vector3(0.13, 0.5, 0), parka, Vector3(0, -0.2, 0))
		part(leg, "box", Vector3(0.22, 0.16, 0.32), dark, Vector3(0, -0.44, -0.04))
		_legs.append(leg)
	part(model, "box", Vector3(0.7, 0.7, 0.48), parka, Vector3(0, 0.88, 0))
	part(model, "box", Vector3(0.72, 0.1, 0.5), fur, Vector3(0, 0.55, 0))
	part(model, "box", Vector3(0.06, 0.6, 0.02), dark, Vector3(0, 0.88, -0.25))  # cerniera
	part(model, "capsule", Vector3(0.11, 0.55, 0), parka, Vector3(0.42, 0.95, 0.05), Vector3(10, 0, 20))
	# Testa con casco e visiera.
	var head := Node3D.new()
	head.position.y = 1.5
	model.add_child(head)
	part(head, "torus", Vector3(0.26, 0.4, 0), fur, Vector3(0, -0.05, 0), Vector3(90, 0, 0))
	part(head, "sphere", Vector3(0.32, 0.6, 0), skin)
	part(head, "sphere", Vector3(0.35, 0.5, 0), helmet, Vector3(0, 0.12, 0.02))
	var visor := part(head, "box", Vector3(0.5, 0.14, 0.06), glow(Color(0.3, 0.75, 1.0), 0.8), Vector3(0, 0.02, -0.3))
	visor.rotation.x = 0.15
	# Scudo di ghiaccio, tenuto davanti con il braccio sinistro.
	_shield = Node3D.new()
	_shield.position = Vector3(-0.05, 0.98, -0.55)
	model.add_child(_shield)
	part(model, "capsule", Vector3(0.11, 0.55, 0), parka, Vector3(-0.36, 1.0, -0.28), Vector3(-70, 0, 0))
	_shield_mat = StandardMaterial3D.new()
	_shield_mat.albedo_color = Color(0.7, 0.9, 1.0, 0.45)
	_shield_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_shield_mat.roughness = 0.05
	_shield_mat.metallic = 0.2
	_shield_mat.rim_enabled = true
	_shield_mat.rim = 0.8
	_shield_mat.emission_enabled = true
	_shield_mat.emission = Color(0.4, 0.7, 1.0)
	_shield_mat.emission_energy_multiplier = 0.25
	part(_shield, "box", Vector3(SHIELD_W, SHIELD_H, 0.14), _shield_mat, Vector3.ZERO, Vector3.ZERO, false)
	var edge := mat(Color(0.85, 0.95, 1.0), 0.1)
	for sy in [-1.0, 1.0]:
		part(_shield, "box", Vector3(SHIELD_W + 0.06, 0.07, 0.18), edge, Vector3(0, SHIELD_H * 0.5 * sy, 0))
	for sx in [-1.0, 1.0]:
		part(_shield, "box", Vector3(0.07, SHIELD_H, 0.18), edge, Vector3(SHIELD_W * 0.5 * sx, 0, 0))
	# Crepe/riflessi diagonali.
	part(_shield, "box", Vector3(0.05, 0.9, 0.01), glow(Color(1, 1, 1), 1.0), Vector3(-0.3, 0.3, -0.08), Vector3(0, 0, 30), false)
	part(_shield, "box", Vector3(0.04, 0.5, 0.01), glow(Color(1, 1, 1), 1.0), Vector3(0.35, -0.4, -0.08), Vector3(0, 0, 30), false)

	add_hurtbox(_capsule(0.55, 2.0), Vector3(0, 1.0, 0), 0.75)


func _capsule(r: float, h: float) -> CapsuleShape3D:
	var s := CapsuleShape3D.new()
	s.radius = r
	s.height = h
	return s


func _physics_process(delta: float) -> void:
	_state_time += delta
	_shove_cd = maxf(_shove_cd - delta, 0.0)
	var player := get_player()
	var speed := 0.0
	var forward := -global_basis.z
	if _stun > 0.0:
		_stun -= delta
		model.rotation.z = sin(_state_time * 20.0) * 0.08
		if _stun <= 0.0:
			model.rotation.z = 0.0
			hurtbox.harmful = true
	elif player:
		var d := player.global_position - global_position
		var flat := Vector2(d.x, d.z).length()
		if flat < detect_radius and absf(d.y) < 3.0:
			var target := yaw_to(player.global_position)
			var diff := angle_difference(_yaw, target)
			var turn := deg_to_rad(guard_turn_speed) * delta
			_yaw += clampf(diff, -turn, turn)
			rotation.y = _yaw
			forward = -global_basis.z
			if flat > 0.8 and absf(diff) < 0.6 and ground_ahead(forward, 0.9):
				speed = walk_speed
			if _has_shield:
				_shield_contact(player, d)
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	move_enemy()
	if speed > 0.1:
		_walk += delta * speed * 4.0
	_legs[0].rotation.x = sin(_walk) * 0.5 if speed > 0.1 else 0.0
	_legs[1].rotation.x = -_legs[0].rotation.x


## Lo scudo spinge via chi lo tocca da davanti.
func _shield_contact(player: Player, d: Vector3) -> void:
	if _shove_cd > 0.0 or d.y > 1.4 or d.y < -0.8:
		return
	var local := global_basis.inverse() * d
	if local.z < -0.1 and local.z > -1.25 and absf(local.x) < SHIELD_W * 0.5 + 0.35:
		_shove(player)


func _shove(player: Player) -> void:
	_shove_cd = 0.5
	player.shove(global_position, shove_speed, 5.5)
	Sfx.play_at(self, Sfx.tone(320.0, 0.15, -120.0, 0.3))
	var tw := create_tween()
	tw.tween_property(_shield, "position:z", -0.85, 0.06)
	tw.tween_property(_shield, "position:z", -0.55, 0.2)


## Livella: da davanti la para lo scudo (e Tim viene respinto).
func hit_by_weapon(from: Vector3) -> void:
	if _dead:
		return
	if _has_shield and is_in_front(from, -0.1):
		clank(_shield.global_position)
		var player := get_player()
		if player:
			_shove(player)
		return
	defeat_fly(from)


func hit_by_projectile(from: Vector3) -> void:
	if _dead:
		return
	if _has_shield and is_in_front(from, -0.1):
		clank(_shield.global_position)
		return
	defeat_fly(from)


## Schianto sismico lì vicino: lo scudo va in frantumi e la guardia resta stordita.
func seismic_hit(_player: Player) -> void:
	if _dead or not _has_shield:
		return
	_has_shield = false
	hurtbox.stomp_needs_pound = false
	_stun = stun_time
	_shatter()
	EnemyRoutine.pop_icon(self, "@", 2.3, Color(0.7, 0.9, 1.0))


func _shatter() -> void:
	Sfx.play_at(self, Sfx.noise(0.45, 5.0, 0.5, 21))
	var pos := _shield.global_position
	_shield.visible = false
	var root := get_tree().current_scene
	for i in 10:
		var shard := MeshInstance3D.new()
		var pm := PrismMesh.new()
		pm.size = Vector3(randf_range(0.2, 0.4), randf_range(0.25, 0.5), 0.08)
		pm.material = _shield_mat
		shard.mesh = pm
		shard.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(shard)
		shard.global_position = pos + Vector3(randf_range(-0.6, 0.6), randf_range(-0.7, 0.7), 0)
		var to := shard.global_position + Vector3(randf_range(-1.8, 1.8), randf_range(0.5, 1.8), randf_range(-1.8, 1.8))
		var tw := shard.create_tween().set_parallel()
		tw.tween_property(shard, "global_position", to, 0.35).set_ease(Tween.EASE_OUT)
		tw.tween_property(shard, "rotation", Vector3(randf() * 6, randf() * 6, randf() * 6), 0.6)
		tw.chain().tween_property(shard, "global_position:y", to.y - 3.0, 0.4).set_ease(Tween.EASE_IN)
		tw.chain().tween_callback(shard.queue_free)


func _on_stomped(_player: Player) -> void:
	if _has_shield:
		_shield.visible = false
	defeat_squash()
