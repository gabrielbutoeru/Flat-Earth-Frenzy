@tool
extends StaticBody3D
## Nastro trasportatore: trascina chi ci sta sopra lungo il suo -Z locale
## (ruota il nodo per cambiare direzione; velocità negativa = verso opposto).
## Il nastro si costruisce da solo con i moduli Kenney (anche nell'editor).

const TILE := preload("res://assets/kenney/platformer-kit/conveyor-belt.glb")
const TILE_SIZE := 2.0  # moduli in scala 2
const HEIGHT := 0.7

@export var speed := 3.0:
	set(v):
		speed = v
		_update_velocity()
@export_range(1, 30) var tiles_long := 6:
	set(v):
		tiles_long = v
		_rebuild()
@export_range(1, 6) var tiles_wide := 2:
	set(v):
		tiles_wide = v
		_rebuild()

var _slats: Array[Node3D] = []
var _offset := 0.0


func _ready() -> void:
	_rebuild()
	_update_velocity()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for c in get_children():
		if c.has_meta("conveyor_part"):
			c.free()
	_slats.clear()
	var length := tiles_long * TILE_SIZE
	var width := tiles_wide * TILE_SIZE
	for ix in tiles_wide:
		for iz in tiles_long:
			var tile := TILE.instantiate() as Node3D
			tile.set_meta("conveyor_part", true)
			tile.scale = Vector3.ONE * TILE_SIZE
			tile.position = Vector3((ix + 0.5) * TILE_SIZE - width * 0.5, 0.0,
				(iz + 0.5) * TILE_SIZE - length * 0.5)
			add_child(tile)
	var col := CollisionShape3D.new()
	col.set_meta("conveyor_part", true)
	var box := BoxShape3D.new()
	box.size = Vector3(width, HEIGHT, length)
	col.shape = box
	col.position.y = HEIGHT * 0.5
	add_child(col)
	# Listelli scuri che scorrono: fanno vedere il verso del nastro.
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.15, 0.17, 0.22)
	var mesh := BoxMesh.new()
	mesh.size = Vector3(width * 0.92, 0.03, 0.25)
	mesh.material = mat
	for i in tiles_long * 2:
		var slat := MeshInstance3D.new()
		slat.set_meta("conveyor_part", true)
		slat.mesh = mesh
		slat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(slat)
		_slats.append(slat)
	_place_slats(0.0)


func _update_velocity() -> void:
	if is_inside_tree() and not Engine.is_editor_hint():
		constant_linear_velocity = global_basis * Vector3(0.0, 0.0, -speed)



func _physics_process(delta: float) -> void:
	_offset += speed * delta
	_place_slats(_offset)


func _place_slats(offset: float) -> void:
	var length := tiles_long * TILE_SIZE
	var step := length / maxf(_slats.size(), 1)
	for i in _slats.size():
		var z := fposmod(i * step - offset, length) - length * 0.5
		_slats[i].position = Vector3(0.0, HEIGHT + 0.015, z)
