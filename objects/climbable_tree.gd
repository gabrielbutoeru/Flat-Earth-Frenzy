@tool
class_name ClimbableTree
extends Node3D
## Albero su cui il giocatore può arrampicarsi.
## Tronco alto (regolabile) + chioma Kenney in cima. Si aggiorna anche
## nell'editor quando cambi i parametri nell'Inspector.
## Collisioni e zona di arrampicata vengono create da questo script.

const CROWNS: Array[PackedScene] = [
	preload("res://assets/kenney/platformer-kit/tree.glb"),
	preload("res://assets/kenney/platformer-kit/tree-pine.glb"),
	preload("res://assets/kenney/platformer-kit/tree-snow.glb"),
	preload("res://assets/kenney/platformer-kit/tree-pine-snow.glb"),
]
## Per ogni chioma: [altezza a cui inizia il fogliame, altezza totale] (scala 1).
const CROWN_SIZES := [Vector2(0.7, 1.93), Vector2(0.5, 2.0), Vector2(0.7, 1.93), Vector2(0.5, 2.0)]
const TRUNK_COLOR := Color8(220, 133, 94)
## Distanza tra la superficie del tronco e il centro del giocatore aggrappato.
const HOLD_DISTANCE := 0.42
## Altezza del giocatore + margine (per non sbattere la testa nella chioma).
const PLAYER_HEIGHT := 1.6

@export_range(2.0, 12.0, 0.5) var trunk_height := 5.0:
	set(value):
		trunk_height = value
		_rebuild()
@export_range(0.25, 1.0, 0.05) var trunk_radius := 0.45:
	set(value):
		trunk_radius = value
		_rebuild()
@export_enum("Tondo", "Pino", "Tondo innevato", "Pino innevato") var crown_type := 0:
	set(value):
		crown_type = value
		_rebuild()
@export_range(1.0, 5.0, 0.1) var crown_scale := 2.5:
	set(value):
		crown_scale = value
		_rebuild()

## Altezza massima (rispetto alla base) dei piedi del giocatore aggrappato.
var climb_top := 0.0
## Altezza (rispetto alla base) della cima della chioma.
var canopy_top := 0.0

var _bodies: Array[StaticBody3D] = []


func _ready() -> void:
	_rebuild()


func get_bodies() -> Array[StaticBody3D]:
	return _bodies


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_bodies.clear()

	var size: Vector2 = CROWN_SIZES[crown_type]
	# La chioma Kenney ha un pezzetto di tronco: lo sovrapponiamo al nostro.
	var crown_y := trunk_height - size.x * crown_scale * 0.7
	climb_top = maxf(crown_y + size.x * crown_scale - PLAYER_HEIGHT, 0.5)
	canopy_top = crown_y + size.y * crown_scale

	var trunk := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = trunk_radius * 0.85
	mesh.bottom_radius = trunk_radius * 1.15
	mesh.height = trunk_height
	mesh.radial_segments = 12
	var mat := StandardMaterial3D.new()
	mat.albedo_color = TRUNK_COLOR
	mat.roughness = 0.9
	mesh.material = mat
	trunk.mesh = mesh
	trunk.position.y = trunk_height * 0.5
	add_child(trunk)

	var crown: Node3D = CROWNS[crown_type].instantiate()
	crown.scale = Vector3.ONE * crown_scale
	crown.position.y = crown_y
	add_child(crown)

	if Engine.is_editor_hint():
		return

	# --- Solo in gioco: collisioni e zona di arrampicata ---------------------
	for mi in find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).create_trimesh_collision()
	for body in find_children("*", "StaticBody3D", true, false):
		_bodies.append(body)

	var zone := Area3D.new()
	zone.collision_layer = 0
	zone.collision_mask = 2
	zone.monitorable = false
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = trunk_radius + 0.6
	cyl.height = climb_top + 1.2
	shape.shape = cyl
	shape.position.y = cyl.height * 0.5 + 0.2
	zone.add_child(shape)
	add_child(zone)
	zone.body_entered.connect(func(body: Node3D) -> void:
		if body.has_method("enter_climb_zone"):
			body.enter_climb_zone(self))
	zone.body_exited.connect(func(body: Node3D) -> void:
		if body.has_method("exit_climb_zone"):
			body.exit_climb_zone(self))
