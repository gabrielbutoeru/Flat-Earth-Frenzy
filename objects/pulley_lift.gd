@tool
class_name PulleyLift
extends Node3D
## Carrucole da Set (Mondo 1, Studio 51): due pedane di legno appese con
## grosse corde a una carrucola industriale in alto. Sistema a bilancia:
## salendo su una pedana questa scende per il peso di Tim, mentre la gemella
## sale altrettanto. Scese, restano dove sono (come una vera bilancia).
## Il nodo sta a metà tra le due pedane, all'altezza delle pedane in equilibrio;
## le pedane sono a sinistra (-X) e a destra (+X).

@export var pan_size := Vector3(2.6, 0.3, 2.6):
	set(v):
		pan_size = v
		_rebuild()
## Distanza tra i centri delle due pedane.
@export var separation := 5.0:
	set(v):
		separation = v
		_rebuild()
## Altezza della carrucola sopra le pedane in equilibrio.
@export var pulley_height := 7.0:
	set(v):
		pulley_height = v
		_rebuild()
## Quanto può scendere (e salire) ogni pedana dall'equilibrio.
@export var travel := 3.0
@export var speed := 2.6
## Squilibrio iniziale (-1..1): positivo = la pedana sinistra parte più in basso.
@export_range(-1.0, 1.0, 0.05) var start_offset := 0.0:
	set(v):
		start_offset = v
		_rebuild()
## Se > 0, senza nessuno sopra le pedane tornano piano in equilibrio.
@export var return_speed := 0.0

const ROPE := Color(0.72, 0.58, 0.36)
const WHEEL_R := 0.45

var _pans: Array[AnimatableBody3D] = []
var _ropes: Array[MeshInstance3D] = []
var _wheels: Array[Node3D] = []
var _d := 0.0  # spostamento verso il basso della pedana sinistra (m)


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for child in get_children():
		if child.owner == null:
			remove_child(child)
			child.queue_free()
	_pans.clear()
	_ropes.clear()
	_wheels.clear()
	_d = start_offset * travel
	_build()
	_place()


func _build() -> void:
	var wood := BaseEnemy.mat(Color(0.62, 0.42, 0.24), 0.8)
	var wood_dark := BaseEnemy.mat(Color(0.45, 0.3, 0.17), 0.8)
	var metal := BaseEnemy.mat(Color(0.35, 0.37, 0.42), 0.35, 0.7)
	var rope := BaseEnemy.mat(ROPE, 0.9)
	var yellow := BaseEnemy.mat(Color(0.98, 0.78, 0.1), 0.5)
	for side in [-1.0, 1.0]:
		var pan := AnimatableBody3D.new()
		pan.sync_to_physics = true
		add_child(pan)
		var shape := BoxShape3D.new()
		shape.size = pan_size
		var col := CollisionShape3D.new()
		col.shape = shape
		col.position.y = -pan_size.y * 0.5
		pan.add_child(col)
		# Assi di legno.
		var n := 4
		for i in n:
			var w := pan_size.x / n
			BaseEnemy.part(pan, "box", Vector3(w - 0.04, pan_size.y, pan_size.z),
				wood if i % 2 == 0 else wood_dark,
				Vector3(-pan_size.x * 0.5 + w * (i + 0.5), -pan_size.y * 0.5, 0))
		for sz in [-1.0, 1.0]:
			BaseEnemy.part(pan, "box", Vector3(pan_size.x + 0.1, 0.12, 0.16), wood_dark,
				Vector3(0, -pan_size.y - 0.06, pan_size.z * 0.4 * sz))
		# Ganci agli angoli e corde corte verso il punto di aggancio.
		for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			var corner := Vector3(c.x * (pan_size.x * 0.5 - 0.15), 0.0, c.y * (pan_size.z * 0.5 - 0.15))
			var top := Vector3(0, 1.6, 0)
			var mid := (corner + top) * 0.5
			var length := corner.distance_to(top)
			var seg := BaseEnemy.part(pan, "cyl", Vector3(0.035, length, 0.035), rope, mid)
			seg.basis = Basis(Quaternion(Vector3.UP, (top - corner).normalized()))
		BaseEnemy.part(pan, "torus", Vector3(0.06, 0.13, 0), metal, Vector3(0, 1.65, 0), Vector3(90, 0, 0))
		# Bordo giallo di avviso.
		BaseEnemy.part(pan, "box", Vector3(pan_size.x + 0.02, 0.04, 0.1), yellow, Vector3(0, 0.005, -pan_size.z * 0.5 + 0.05))
		BaseEnemy.part(pan, "box", Vector3(pan_size.x + 0.02, 0.04, 0.1), yellow, Vector3(0, 0.005, pan_size.z * 0.5 - 0.05))
		_pans.append(pan)
		# Corda lunga verso la carrucola.
		var r := BaseEnemy.part(self, "cyl", Vector3(0.06, 1.0, 0.06), rope, Vector3.ZERO)
		_ropes.append(r)
	# Due pulegge sotto la trave, con la corda che passa sopra da una all'altra.
	var wr := WHEEL_R
	var beam_y := pulley_height + wr + 0.55
	BaseEnemy.part(self, "box", Vector3(separation + 1.0, 0.35, 0.5), metal, Vector3(0, beam_y, 0))
	BaseEnemy.part(self, "box", Vector3(separation + 1.04, 0.08, 0.54), yellow, Vector3(0, beam_y - 0.12, 0))
	var top_len := separation - wr * 2.0
	BaseEnemy.part(self, "cyl", Vector3(0.06, top_len, 0.06), rope, Vector3(0, pulley_height + wr, 0), Vector3(0, 0, 90))
	for sx in [-1.0, 1.0]:
		var cx: float = (separation * 0.5 - wr) * sx
		for sz in [-1.0, 1.0]:
			BaseEnemy.part(self, "box", Vector3(0.08, beam_y - pulley_height, 0.05), metal,
				Vector3(cx, (beam_y + pulley_height) * 0.5, 0.12 * sz))
		var wheel := Node3D.new()
		wheel.position = Vector3(cx, pulley_height, 0)
		add_child(wheel)
		BaseEnemy.part(wheel, "cyl", Vector3(wr, 0.16, wr), metal, Vector3.ZERO, Vector3(90, 0, 0))
		BaseEnemy.part(wheel, "torus", Vector3(wr - 0.05, wr + 0.04, 0), BaseEnemy.mat(Color(0.25, 0.26, 0.3), 0.4, 0.6), Vector3.ZERO, Vector3(90, 0, 0))
		BaseEnemy.part(wheel, "box", Vector3(wr * 1.7, 0.1, 0.2), yellow, Vector3.ZERO)
		BaseEnemy.part(wheel, "box", Vector3(0.1, wr * 1.7, 0.2), yellow, Vector3.ZERO)
		_wheels.append(wheel)


func _place() -> void:
	if _pans.size() < 2:
		return
	var ys := [-_d, _d]
	for i in 2:
		var sx := -1.0 if i == 0 else 1.0
		var pan := _pans[i]
		pan.position = Vector3(separation * 0.5 * sx, ys[i], 0)
		# La corda va dal gancio della pedana al bordo della ruota.
		var a := Vector3(separation * 0.5 * sx, ys[i] + 1.65, 0)
		var b := Vector3(separation * 0.5 * sx, pulley_height, 0)  # lato esterno della puleggia
		var r := _ropes[i]
		r.position = (a + b) * 0.5
		r.scale = Vector3(1, maxf(b.y - a.y, 0.05), 1)
	for w in _wheels:
		w.rotation.z = -_d / WHEEL_R


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or _pans.size() < 2:
		return
	var on_left := _player_on(_pans[0])
	var on_right := _player_on(_pans[1])
	var target := _d
	var rate := speed
	if on_left and not on_right:
		target = travel
	elif on_right and not on_left:
		target = -travel
	elif return_speed > 0.0 and not on_left and not on_right:
		target = 0.0
		rate = return_speed
	var nd := move_toward(_d, target, rate * delta)
	if not is_equal_approx(nd, _d):
		if absf(nd) >= travel and absf(_d) < travel:
			Sfx.play_at(self, Sfx.tone(140.0, 0.12, -40.0, 0.25), 18.0)
		_d = nd
		_place()


func _player_on(pan: AnimatableBody3D) -> bool:
	var p := get_tree().get_first_node_in_group("player") as Player
	if p == null or not p.is_on_floor():
		return false
	var from := p.global_position + Vector3.UP * 0.2
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 0.6)
	query.exclude = [p.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.collider == pan
