class_name MeteorShower
extends Node3D
## Pioggia di meteoriti: dentro un rettangolo (centrato sul nodo) cadono
## sassi infuocati. Prima compare un cerchio rosso dove colpiranno: chi è
## ancora lì sotto quando arriva il meteorite si fa male.

## Larghezza (x) e profondità (z) della zona.
@export var area := Vector2(16, 16)
## Secondi tra un meteorite e il successivo.
@export var interval := 1.4
## Quanto dura l'avviso (cerchio rosso) prima dell'impatto.
@export var warn_time := 1.3
@export var impact_radius := 1.3
## Probabilità che il meteorite miri vicino a Tim (il resto cade a caso).
@export_range(0.0, 1.0) var aim_chance := 0.55
@export var phase := 0.0

const POOL := 4
const FALL_HEIGHT := 22.0

var _t := 0.0
var _rng := RandomNumberGenerator.new()
var _pool: Array[Dictionary] = []
var _boom: AudioStream
var _whistle: AudioStream


func _ready() -> void:
	_t = -phase * interval
	_rng.seed = hash(name) + int(global_position.x * 13.0 + global_position.z * 7.0)
	_boom = Sfx.noise(0.5, 6.0, 0.5, 31)
	_whistle = Sfx.tone(1400.0, 0.9, -900.0, 0.12)
	var rock := BaseEnemy.mat(Color(0.35, 0.3, 0.28), 1.0)
	var fire := BaseEnemy.glow(Color(1.0, 0.45, 0.1), 3.0)
	var warn := BaseEnemy.glow(Color(1.0, 0.15, 0.1), 2.0)
	for i in POOL:
		var m := Node3D.new()
		m.top_level = true
		add_child(m)
		BaseEnemy.part(m, "sphere", Vector3(0.55, 0, 0), rock)
		BaseEnemy.part(m, "sphere", Vector3(0.3, 0, 0), rock, Vector3(0.35, 0.2, 0.1))
		# Coda di fuoco rivolta verso l'alto (cade dritto in giù).
		var tail := BaseEnemy.part(m, "cone", Vector3(0.6, 2.6, 0), fire, Vector3(0, 1.4, 0), Vector3.ZERO, false)
		tail.transparency = 0.25
		BaseEnemy.part(m, "sphere", Vector3(0.62, 0, 0), fire, Vector3.ZERO, Vector3.ZERO, false).transparency = 0.55
		m.visible = false
		var ring := Node3D.new()
		ring.top_level = true
		add_child(ring)
		BaseEnemy.part(ring, "torus", Vector3(impact_radius * 0.82, impact_radius, 0), warn, Vector3.ZERO, Vector3.ZERO, false)
		BaseEnemy.part(ring, "cyl", Vector3(0.12, 0.04, 0), warn, Vector3.ZERO, Vector3.ZERO, false)
		ring.scale = Vector3(1, 0.25, 1)
		ring.visible = false
		_pool.append({"meteor": m, "ring": ring, "busy": false})


func _physics_process(delta: float) -> void:
	var player := _player()
	if player == null or not _near(player.global_position, 6.0):
		return
	_t += delta
	if _t >= interval:
		_t -= interval
		_launch(player)


func _player() -> Player:
	return get_tree().get_first_node_in_group("player") as Player


## Tim è dentro la zona (più un margine)?
func _near(p: Vector3, margin: float) -> bool:
	var l := to_local(p)
	return absf(l.x) <= area.x * 0.5 + margin and absf(l.z) <= area.y * 0.5 + margin \
		and l.y > -6.0 and l.y < 14.0


func _launch(player: Player) -> void:
	var slot: Dictionary = {}
	for s in _pool:
		if not s.busy:
			slot = s
			break
	if slot.is_empty():
		return
	var l: Vector3
	if _rng.randf() < aim_chance and _near(player.global_position, 0.0):
		# Un po' davanti a dove sta andando Tim.
		var ahead := player.global_position + Vector3(player.velocity.x, 0, player.velocity.z) * 0.6
		l = to_local(ahead) + Vector3(_rng.randf_range(-1.8, 1.8), 0, _rng.randf_range(-1.8, 1.8))
	else:
		l = Vector3(_rng.randf_range(-0.5, 0.5) * area.x, 0, _rng.randf_range(-0.5, 0.5) * area.y)
	l.x = clampf(l.x, -area.x * 0.5, area.x * 0.5)
	l.z = clampf(l.z, -area.y * 0.5, area.y * 0.5)
	var top := to_global(Vector3(l.x, 12.0, l.z))
	var hit := get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(top, top + Vector3.DOWN * 30.0, 1))
	if hit.is_empty():
		return  # sotto c'è il vuoto: niente meteorite
	var ground: Vector3 = hit.position
	slot.busy = true
	var ring: Node3D = slot.ring
	var meteor: Node3D = slot.meteor
	ring.global_position = ground + Vector3.UP * 0.06
	ring.scale = Vector3(1.4, 0.25, 1.4)
	ring.visible = true
	var tw := ring.create_tween()
	tw.tween_property(ring, "scale", Vector3(1, 0.25, 1), warn_time).set_trans(Tween.TRANS_SINE)
	# Cade un po' in diagonale (da nord-est), ruotando.
	var start := ground + Vector3(4.0, FALL_HEIGHT, -3.0)
	meteor.global_position = start
	meteor.quaternion = Quaternion(Vector3.UP, (start - ground).normalized())
	meteor.visible = true
	Sfx.play_at(ring, _whistle, 30.0, _rng.randf_range(0.9, 1.1))
	var mt := meteor.create_tween()
	mt.tween_property(meteor, "global_position", ground + Vector3.UP * 0.3, warn_time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	mt.tween_callback(_impact.bind(slot, ground))


func _impact(slot: Dictionary, ground: Vector3) -> void:
	slot.meteor.visible = false
	slot.ring.visible = false
	slot.busy = false
	Sfx.play_at(slot.ring, _boom, 30.0, _rng.randf_range(0.8, 1.0))
	_dust(ground)
	var player := _player()
	if player:
		var d := player.global_position - ground
		if Vector2(d.x, d.z).length() < impact_radius + 0.35 and d.y > -0.8 and d.y < 2.2:
			player.take_damage(ground)


## Nuvola di polvere che si allarga e sparisce.
func _dust(at: Vector3) -> void:
	var puff := Node3D.new()
	puff.top_level = true
	add_child(puff)
	puff.global_position = at
	var m := BaseEnemy.mat(Color(0.78, 0.76, 0.74), 1.0)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for i in 6:
		var a := TAU * i / 6.0
		BaseEnemy.part(puff, "sphere", Vector3(0.45, 0, 0), m,
			Vector3(cos(a) * 0.6, 0.3, sin(a) * 0.6), Vector3.ZERO, false)
	var tw := puff.create_tween().set_parallel()
	tw.tween_property(puff, "scale", Vector3(3.2, 1.6, 3.2), 0.6).set_ease(Tween.EASE_OUT)
	tw.tween_property(m, "albedo_color:a", 0.0, 0.6)
	tw.chain().tween_callback(puff.queue_free)
