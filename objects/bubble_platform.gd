@tool
class_name BubblePlatform
extends BasePlatform
## Piattaforma "In Bolla": lastra da cantiere gialla e nera con una livella a
## bolla al centro. Bascula seguendo il peso di Tim (il lato su cui sta
## scende) e la bolla verde scappa verso il lato alto.
## Con uno schianto a terra (GIÙ in aria) vicino al centro la bolla si centra
## e la lastra si blocca in piano per sempre: emette "level_locked" e chiama
## activate() sui nodi in "activates" (porte, ponti...).
## Uno schianto lontano dal centro invece la fa inclinare di colpo.
## Il nodo sta al centro della superficie superiore.

signal level_locked

@export var size := Vector3(4.0, 0.5, 4.0):
	set(v):
		size = v
		_rebuild()
## Inclinazione massima (gradi).
@export_range(2.0, 30.0) var max_tilt_degrees := 16.0
## Inclinazione da sola, senza nessuno sopra (gradi attorno a X e a Z):
## una lastra "storta" invita a raddrizzarla.
@export var rest_tilt_degrees := Vector2(7.0, -5.0)
## Quanto in fretta segue il peso.
@export var tilt_speed := 2.5
## Distanza dal centro entro cui lo schianto la blocca (m).
@export var center_radius := 1.0
## Nodi da attivare quando si blocca (chiamando activate()).
@export var activates: Array[NodePath] = []

var locked := false
var _tilt := Vector2.ZERO  # radianti attorno a X e a Z
var _base: Basis
var _deck: Node3D
var _bubble: MeshInstance3D
var _bubble_mat: StandardMaterial3D


func _ready() -> void:
	super()
	_base = basis
	if not Engine.is_editor_hint():
		_tilt = rest_tilt_degrees * (PI / 180.0)
		_apply()


func _build() -> void:
	add_box_collision(size, Vector3(0, -size.y * 0.5, 0))
	_deck = Node3D.new()
	add_child(_deck)
	var slab := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = stripe_material(0.6)
	slab.mesh = bm
	slab.position.y = -size.y * 0.5
	_deck.add_child(slab)
	# Piano giallo al centro (le strisce restano sul bordo).
	BaseEnemy.part(_deck, "box", Vector3(size.x - 0.7, 0.03, size.z - 0.7),
		BaseEnemy.mat(Color(0.98, 0.8, 0.15), 0.6), Vector3(0, 0.01, 0))
	# Livella a bolla: vetro, cerchio di riferimento e bolla verde.
	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.8, 0.95, 1.0, 0.35)
	glass.roughness = 0.05
	BaseEnemy.part(_deck, "cyl", Vector3(0.62, 0.1, 0), glass, Vector3(0, 0.07, 0), Vector3.ZERO, false)
	BaseEnemy.part(_deck, "torus", Vector3(0.6, 0.68, 0), BaseEnemy.mat(Color(0.2, 0.2, 0.22), 0.4, 0.5),
		Vector3(0, 0.05, 0))
	BaseEnemy.part(_deck, "torus", Vector3(0.17, 0.2, 0), BaseEnemy.mat(Color(0.1, 0.1, 0.1)),
		Vector3(0, 0.125, 0), Vector3.ZERO, false)
	_bubble_mat = BaseEnemy.glow(Color(0.35, 1.0, 0.35), 1.2)
	_bubble = BaseEnemy.part(_deck, "sphere", Vector3(0.14, 0.12, 0), _bubble_mat, Vector3(0, 0.1, 0), Vector3.ZERO, false)
	# Perno sotto il centro.
	BaseEnemy.part(_deck, "sphere", Vector3(0.35, 0, 0), BaseEnemy.mat(Color(0.35, 0.37, 0.4), 0.4, 0.6),
		Vector3(0, -size.y - 0.1, 0))


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var target := rest_tilt_degrees * (PI / 180.0)
	var max_tilt := deg_to_rad(max_tilt_degrees)
	if locked:
		target = Vector2.ZERO
	else:
		var player := player_on_top()
		if player:
			var local := (_base.inverse() * (player.global_position - global_position))
			var half := Vector2(size.x, size.z) * 0.5
			target = Vector2(clampf(local.z / half.y, -1, 1), clampf(-local.x / half.x, -1, 1)) * max_tilt
	_tilt = _tilt.lerp(target, 1.0 - exp(-tilt_speed * delta))
	_apply()


func _apply() -> void:
	basis = _base * Basis.from_euler(Vector3(_tilt.x, 0.0, _tilt.y))
	if _bubble:
		var max_tilt := deg_to_rad(max_tilt_degrees)
		var off := Vector2(_tilt.y, -_tilt.x) / max_tilt * 0.42
		if off.length() > 0.42:
			off = off.normalized() * 0.42
		_bubble.position = Vector3(off.x, 0.1, off.y)


func ground_pounded(player: Player) -> void:
	if locked:
		return
	var local := _base.inverse() * (player.global_position - global_position)
	if Vector2(local.x, local.z).length() <= center_radius:
		_lock()
	else:
		# Colpo sul bordo: quel lato sprofonda.
		var half := Vector2(size.x, size.z) * 0.5
		var max_tilt := deg_to_rad(max_tilt_degrees)
		_tilt = Vector2(clampf(local.z / half.y, -1, 1), clampf(-local.x / half.x, -1, 1)) * max_tilt * 1.3
		Sfx.play_at(self, Sfx.tone(160.0, 0.2, -60.0, 0.3))


func _lock() -> void:
	locked = true
	_bubble_mat.emission_energy_multiplier = 4.0
	Sfx.play_at(self, Sfx.tone(660.0, 0.12, 0.0, 0.25))
	get_tree().create_timer(0.12).timeout.connect(
		func(): Sfx.play_at(self, Sfx.tone(990.0, 0.25, 0.0, 0.25)))
	var tw := create_tween()
	tw.tween_property(_bubble, "scale", Vector3.ONE * 1.8, 0.1)
	tw.tween_property(_bubble, "scale", Vector3.ONE, 0.3)
	level_locked.emit()
	for path in activates:
		var n := get_node_or_null(path)
		if n and n.has_method("activate"):
			n.activate()
