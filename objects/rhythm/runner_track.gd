class_name RunnerTrack
extends Node3D
## Corsa infinita sui binari (stile "endless runner"): tre binari paralleli
## lungo il -Z locale. Salendo sul carrello in partenza Tim aspetta il
## prossimo battere ("3, 2, 1, VIA!") e poi viaggia da solo, un tratto di
## binario per ogni battito: ← → cambia binario, SALTO salta, GIÙ si abbassa.
##
## "pattern": una riga per battito, un carattere per binario (sinistro,
## centrale, destro):
##   .  binario normale       _  buco (niente binario: salta!)
##   J  barricata bassa (salta)        X  frana (cambia binario)
##   D  trave in alto su tutta la riga (abbassati)
##   o  moneta    ^  moneta in alto (sopra i salti)    T  orologio +30
##   S  stella (in alto: si prende saltando)
## Gli ostacoli sono al centro della loro riga: Tim ci arriva sul battito.

@export var pattern: PackedStringArray = PackedStringArray(["...", "...", "...", "..."])
@export var meters_per_beat := 4.8
@export var lane_width := 2.6
## Righe di binario libero prima e dopo lo schema.
@export var lead_in := 4
@export var lead_out := 6

const COIN_SCENE := preload("res://objects/coin.tscn")
const STAR_SCENE := preload("res://objects/star.tscn")

var _rows: PackedStringArray
var _riding: Player = null
var _start_beat := INF
var _lane := 1
var _prev_axis := 0.0
var _count_shown := -99
var _cart: Node3D
var _wheels: Array[Node3D] = []
var _length := 0.0
var _board: Area3D
var _block_board := 0.0


func _ready() -> void:
	_rows = PackedStringArray()
	for i in lead_in:
		_rows.append("...")
	for r in pattern:
		_rows.append(r.rpad(3, "."))
	for i in lead_out:
		_rows.append("...")
	_length = (_rows.size() - 0.5) * meters_per_beat
	_build_track()
	_build_cart()
	_board = Area3D.new()
	_board.collision_layer = 0
	_board.collision_mask = 2
	_board.monitorable = false
	var box := BoxShape3D.new()
	box.size = Vector3(lane_width * 3.0 + 1.0, 4.0, 3.0)
	var col := CollisionShape3D.new()
	col.shape = box
	col.position = Vector3(0, 2.0, 0.5)
	_board.add_child(col)
	add_child(_board)
	_board.body_entered.connect(_on_board)


func lane_x(lane: int) -> float:
	return (lane - 1) * lane_width


func row_s(i: int) -> float:
	return i * meters_per_beat


func track_length() -> float:
	return _length


# --- Costruzione ---------------------------------------------------------------

func _build_track() -> void:
	var wood := BaseEnemy.mat(Color(0.42, 0.28, 0.16), 0.9)
	var iron := BaseEnemy.mat(Color(0.45, 0.45, 0.5), 0.35, 0.8)
	var crate := BaseEnemy.mat(Color(0.62, 0.45, 0.24), 0.85)
	var rock := BaseEnemy.mat(Color(0.5, 0.44, 0.36), 1.0)
	var beam_mat := BaseEnemy.mat(Color(0.35, 0.22, 0.12), 0.9)
	var half := meters_per_beat * 0.5
	# Traversine: un MultiMesh per tutte.
	var sleepers: Array[Transform3D] = []
	for lane in 3:
		var run_start := -1
		for i in _rows.size() + 1:
			var floor_here := i < _rows.size() and _rows[i][lane] != "_"
			if floor_here and run_start < 0:
				run_start = i
			elif not floor_here and run_start >= 0:
				var s0 := row_s(run_start) - half
				var s1 := row_s(i - 1) + half
				_floor_run(lane, s0, s1, iron)
				var s := s0 + 0.6
				while s < s1:
					sleepers.append(Transform3D(Basis(), Vector3(lane_x(lane), -0.05, -s)))
					s += 1.2
				run_start = -1
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var sm := BoxMesh.new()
	sm.size = Vector3(lane_width * 0.85, 0.12, 0.35)
	sm.material = wood
	mm.mesh = sm
	mm.instance_count = sleepers.size()
	for k in sleepers.size():
		mm.set_instance_transform(k, sleepers[k])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	add_child(mmi)
	# Ostacoli, monete, orologi.
	for i in _rows.size():
		var row := _rows[i]
		var s := row_s(i)
		if "D" in row:
			_hazard(Vector3(0, 1.85, -s), Vector3(lane_width * 3.0, 1.2, 0.6))
			BaseEnemy.part(self, "box", Vector3(lane_width * 3.0 + 1.2, 0.5, 0.5), beam_mat, Vector3(0, 1.55, -s))
			for sx in [-1.0, 1.0]:
				BaseEnemy.part(self, "box", Vector3(0.4, 2.0, 0.4), beam_mat, Vector3(sx * (lane_width * 1.5 + 0.4), 0.8, -s))
		for lane in 3:
			var c := row[lane]
			var x := lane_x(lane)
			match c:
				"J":
					_hazard(Vector3(x, 0.45, -s), Vector3(lane_width * 0.8, 0.9, 0.5))
					BaseEnemy.part(self, "box", Vector3(lane_width * 0.75, 0.8, 0.7), crate, Vector3(x, 0.4, -s))
					BaseEnemy.part(self, "box", Vector3(lane_width * 0.8, 0.08, 0.75), beam_mat, Vector3(x, 0.62, -s))
				"X":
					_hazard(Vector3(x, 1.2, -s), Vector3(lane_width * 0.8, 2.4, 1.4))
					for k in 4:
						BaseEnemy.part(self, "sphere", Vector3(0.75 - k * 0.1, 0, 0), rock,
							Vector3(x + (k % 2 - 0.5) * 0.7, 0.55 + k * 0.45, -s + (k % 3 - 1) * 0.3))
				"o":
					_coin(Vector3(x, 0.9, -s))
				"^":
					_coin(Vector3(x, 2.8, -s))
				"S":
					var star := STAR_SCENE.instantiate() as Node3D
					star.position = Vector3(x, 1.6, -s)
					add_child(star)
				"T":
					var clock := TimeClock.new()
					clock.position = Vector3(x, 0.1, -s)
					add_child(clock)


## Un tratto continuo di binario: collisione + due rotaie.
func _floor_run(lane: int, s0: float, s1: float, iron: Material) -> void:
	var length := s1 - s0
	var body := StaticBody3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(lane_width * 0.95, 0.5, length)
	var col := CollisionShape3D.new()
	col.shape = box
	body.add_child(col)
	body.position = Vector3(lane_x(lane), -0.25, -(s0 + s1) * 0.5)
	add_child(body)
	for sx in [-1.0, 1.0]:
		BaseEnemy.part(self, "box", Vector3(0.1, 0.12, length), iron,
			Vector3(lane_x(lane) + sx * lane_width * 0.28, 0.06, -(s0 + s1) * 0.5))


func _hazard(pos: Vector3, size: Vector3) -> void:
	var a := Area3D.new()
	a.collision_layer = 0
	a.collision_mask = 2
	a.monitorable = false
	var box := BoxShape3D.new()
	box.size = size
	var col := CollisionShape3D.new()
	col.shape = box
	a.add_child(col)
	a.position = pos
	add_child(a)
	a.body_entered.connect(func(b: Node3D) -> void:
		if b is Player and _riding == b:
			(b as Player).take_damage(a.global_position - global_basis.z * 2.0))


func _coin(pos: Vector3) -> void:
	var c := COIN_SCENE.instantiate() as Node3D
	c.position = pos
	add_child(c)


## Carrello da miniera che segue Tim mentre viaggia.
func _build_cart() -> void:
	_cart = Node3D.new()
	_cart.top_level = true
	_cart.visible = false
	add_child(_cart)
	var body := BaseEnemy.mat(Color(0.45, 0.3, 0.18), 0.8)
	var iron := BaseEnemy.mat(Color(0.3, 0.3, 0.33), 0.4, 0.8)
	BaseEnemy.part(_cart, "box", Vector3(1.5, 0.12, 1.9), iron, Vector3(0, 0.25, 0))
	for sx in [-1.0, 1.0]:
		BaseEnemy.part(_cart, "box", Vector3(0.1, 0.75, 1.9), body, Vector3(0.72 * sx, 0.65, 0))
		BaseEnemy.part(_cart, "box", Vector3(1.5, 0.75, 0.1), body, Vector3(0, 0.65, 0.92 * sx))
		BaseEnemy.part(_cart, "box", Vector3(1.6, 0.1, 0.12), iron, Vector3(0, 1.0, 0.95 * sx))
		for sz in [-1.0, 1.0]:
			var w := Node3D.new()
			w.position = Vector3(0.62 * sx, 0.2, 0.6 * sz)
			_cart.add_child(w)
			BaseEnemy.part(w, "cyl", Vector3(0.2, 0.1, 0.2), iron, Vector3.ZERO, Vector3(0, 0, 90))
			BaseEnemy.part(w, "box", Vector3(0.12, 0.3, 0.06), body, Vector3.ZERO)
			_wheels.append(w)


# --- Corsa ----------------------------------------------------------------------

func _on_board(body: Node3D) -> void:
	if _riding or _block_board > 0.0 or not body is Player:
		return
	var p := body as Player
	if p._runner != null:
		return
	_riding = p
	p._runner = self
	_lane = 1
	_prev_axis = 0.0
	# Parte al prossimo inizio di battuta (almeno un battito di attesa).
	_start_beat = ceil((Game.rhythm_beat() + 1.0) / 4.0) * 4.0
	_count_shown = -99
	_cart.visible = true
	Sfx.play(Sfx.SQUASH, -4.0, 0.7)


func is_riding() -> bool:
	return _riding != null


## Il giocatore smette di viaggiare (caduto, colpito a morte, arrivato).
func leave(p: Player) -> void:
	if p._runner == self:
		p._runner = null
	_riding = null
	_start_beat = INF
	_cart.visible = false
	_block_board = 1.0


func _process(delta: float) -> void:
	_block_board = maxf(_block_board - delta, 0.0)
	if _riding == null:
		return
	if not is_instance_valid(_riding):
		_riding = null
		_cart.visible = false
		return
	# Il carrello sotto i piedi di Tim, allineato al binario.
	_cart.global_transform = Transform3D(global_basis, _riding.get_global_transform_interpolated().origin)
	var spin := Game.rhythm_beat() * meters_per_beat / 0.2
	for w in _wheels:
		w.rotation.x = -spin if Game.rhythm_beat() > _start_beat else 0.0
	# Conto alla rovescia sugli ultimi tre battiti.
	var left := int(ceil(_start_beat - Game.rhythm_beat()))
	if left != _count_shown and left >= 0 and left <= 3:
		_count_shown = left
		Game.show_message("VIA!" if left == 0 else str(left), 0.4)
		Sfx.play(Sfx.tone(1760.0 if left == 0 else 880.0, 0.12, 0.0, 0.3), -6.0)


## Velocità orizzontale (mondo) che il giocatore deve avere in questo frame.
func drive(p: Player, delta: float) -> Vector3:
	var axis := Input.get_axis("move_left", "move_right")
	if axis > 0.5 and _prev_axis <= 0.5:
		_lane = mini(_lane + 1, 2)
	elif axis < -0.5 and _prev_axis >= -0.5:
		_lane = maxi(_lane - 1, 0)
	_prev_axis = axis
	var local := global_transform.affine_inverse() * p.global_position
	var beat := Game.rhythm_beat() + delta / Game.beat_length()
	var s_next := maxf(0.0, beat - _start_beat) * meters_per_beat
	if s_next >= _length:
		_finish(p)
		return global_basis * Vector3(0, 0, -meters_per_beat / Game.beat_length())
	var vz := (-s_next - local.z) / delta
	vz = clampf(vz, -meters_per_beat / Game.beat_length() * 2.0, 4.0)
	var vx := clampf((lane_x(_lane) - local.x) * 14.0, -16.0, 16.0)
	p.model.rotation.y = global_rotation.y + vx * -0.03
	return global_basis * Vector3(vx, 0, vz)


func _finish(p: Player) -> void:
	leave(p)
	p.velocity = global_basis * Vector3(0, 0, -meters_per_beat / Game.beat_length())
	p.velocity.y = 9.0
	p._launched = true
	Game.show_message("FINE CORSA!", 1.0)
