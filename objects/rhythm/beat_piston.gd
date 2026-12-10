class_name BeatPiston
extends AnimatableBody3D
## Pistone del tempio: un blocco di pietra che si alza piano e si schianta a
## terra esattamente su un battito. Chi è sotto quando cade si fa male.
## Il nodo sta a terra, al centro dell'impronta del blocco.

@export var size := Vector3(2.4, 1.6, 2.4)
## Quanto si alza (m) sopra la sua posizione a terra.
@export var lift := 3.6
## Ogni quanti battiti cade.
@export var every_beats := 4
## Su quale battito del giro cade (0 = sul primo).
@export var beat_offset := 0

const DROP_TIME := 0.12

var _base: Vector3
var _model: Node3D
var _was_down := true
var _prev_h := 0.0
var _squashed := false
var _thud: AudioStream


func _ready() -> void:
	_base = position
	sync_to_physics = false
	var stone := BaseEnemy.mat(Color(0.55, 0.48, 0.38), 0.95)
	var gold := BaseEnemy.mat(Color(0.95, 0.72, 0.25), 0.35, 0.7)
	_model = Node3D.new()
	add_child(_model)
	BaseEnemy.part(_model, "box", size, stone, Vector3(0, size.y * 0.5, 0))
	BaseEnemy.part(_model, "box", Vector3(size.x * 0.6, 0.1, size.z + 0.02), gold, Vector3(0, size.y * 0.75, 0))
	# Faccia scolpita (occhi e bocca) sui due lati principali.
	var dark := BaseEnemy.mat(Color(0.2, 0.16, 0.12), 0.9)
	for sz in [-1.0, 1.0]:
		for sx in [-1.0, 1.0]:
			BaseEnemy.part(_model, "box", Vector3(0.35, 0.18, 0.05), dark, Vector3(0.45 * sx, size.y * 0.55, (size.z * 0.5 + 0.01) * sz))
		BaseEnemy.part(_model, "box", Vector3(1.0, 0.14, 0.05), dark, Vector3(0, size.y * 0.25, (size.z * 0.5 + 0.01) * sz))
	# Catena che sale fino al soffitto.
	BaseEnemy.part(_model, "cyl", Vector3(0.08, 6.0, 0.08), BaseEnemy.mat(Color(0.3, 0.3, 0.32), 0.5, 0.7),
		Vector3(0, size.y + 3.0, 0))
	var box := BoxShape3D.new()
	box.size = size
	var col := CollisionShape3D.new()
	col.shape = box
	col.position.y = size.y * 0.5
	add_child(col)
	_thud = Sfx.noise(0.35, 7.0, 0.7, 61)


## Altezza (0..lift) in funzione del tempo: giù per un battito, poi sale,
## aspetta in alto e cade in DROP_TIME secondi finendo sul battito.
func height_at(seconds: float) -> float:
	var beat := Game.beat_length()
	var cycle := beat * every_beats
	var t := fposmod(seconds - beat * beat_offset, cycle)
	if t < beat:
		return 0.0
	var to_drop := cycle - t
	if to_drop < DROP_TIME:
		return lift * (to_drop / DROP_TIME) * (to_drop / DROP_TIME)
	var rise := clampf((t - beat) / (beat * 1.5), 0.0, 1.0)
	return lift * (1.0 - (1.0 - rise) * (1.0 - rise))


func _physics_process(_delta: float) -> void:
	var s := Game.rhythm_seconds()
	var h := height_at(s)
	var beat := Game.beat_length()
	var to_drop := fposmod(beat * beat_offset - s, beat * every_beats)
	# Tremola nell'ultimo battito prima di cadere.
	var shake := Vector3.ZERO
	if h > lift * 0.9 and to_drop < beat:
		shake = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * 0.05
	position = _base + Vector3.UP * h + shake
	# Mentre cade: chi è sotto viene colpito e spostato prima che il blocco
	# lo raggiunga (altrimenti lo spingerebbe dentro il pavimento).
	if h < _prev_h - 0.001 and h < 2.2 and not _squashed:
		_squashed = _check_squash(h)
	var down := h < 0.05
	if down and not _was_down:
		Sfx.play_at(self, _thud, 24.0, randf_range(0.9, 1.05))
	if not down and h > _prev_h:
		_squashed = false
	_was_down = down
	_prev_h = h


func _check_squash(h: float) -> bool:
	var p := get_tree().get_first_node_in_group("player") as Player
	if p == null:
		return false
	# Coordinate rispetto alla base (a terra), non al blocco che si muove.
	var base_xf: Transform3D = (get_parent() as Node3D).global_transform * Transform3D(basis, _base)
	var l := base_xf.affine_inverse() * p.global_position
	if absf(l.x) < size.x * 0.5 + 0.2 and absf(l.z) < size.z * 0.5 + 0.2 and l.y < h + 0.2 and l.y > -0.5:
		p.take_damage(global_transform.origin)
		# Via da sotto il blocco.
		var out := Vector3(l.x, 0, l.z)
		if out.length() < 0.1:
			out = Vector3(0, 0, 1)
		p.global_position = base_xf * (out.normalized() * (maxf(size.x, size.z) * 0.5 + 0.8) + Vector3(0, maxf(l.y, 0.0), 0))
		p.velocity.y = maxf(p.velocity.y, 0.0)
		return true
	return false
