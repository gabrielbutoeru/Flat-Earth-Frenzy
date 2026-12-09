@tool
class_name ExhaustVent
extends StaticBody3D
## Camino di Scarico (Mondo 2, Megalopoli): una griglia di aerazione rotonda
## con una ventola che gira e una colonna d'aria semitrasparente verso l'alto.
## Finché Tim resta nel flusso viene sollevato; in cima galleggia e può
## spostarsi di lato per raggiungere piattaforme più alte.
## Il nodo sta al centro della griglia (che si può calpestare).

@export var radius := 1.3:
	set(v):
		radius = v
		_rebuild()
## Altezza della colonna d'aria sopra la griglia.
@export var height := 8.0:
	set(v):
		height = v
		_rebuild()
## Velocità di salita nel flusso (m/s).
@export var lift_speed := 9.0
@export var enabled := true:
	set(v):
		enabled = v
		if _column:
			_column.visible = v
		if _air:
			_air.emitting = v

var _fan: Node3D
var _column: MeshInstance3D
var _column_mat: StandardMaterial3D
var _air: CPUParticles3D
var _hum: AudioStreamPlayer3D


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for child in get_children():
		if child.owner == null:
			remove_child(child)
			child.queue_free()
	_build()


func _build() -> void:
	var metal := BaseEnemy.mat(Color(0.5, 0.52, 0.56), 0.35, 0.7)
	var dark := BaseEnemy.mat(Color(0.18, 0.19, 0.22), 0.5, 0.4)
	var stripe := BasePlatform.stripe_material(0.6)
	# Base e griglia (calpestabile).
	var shape := CylinderShape3D.new()
	shape.radius = radius + 0.25
	shape.height = 0.5
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = -0.25
	add_child(col)
	BaseEnemy.part(self, "cyl", Vector3(radius + 0.25, 0.5, radius + 0.25), stripe, Vector3(0, -0.27, 0))
	BaseEnemy.part(self, "cyl", Vector3(radius, 0.06, radius), dark, Vector3(0, 0.0, 0))
	BaseEnemy.part(self, "torus", Vector3(radius - 0.06, radius + 0.08, 0), metal, Vector3(0, 0.03, 0))
	for i in 5:
		BaseEnemy.part(self, "box", Vector3(radius * 2.0 * sqrt(1.0 - pow((i - 2) / 2.6, 2.0)), 0.05, 0.07), metal,
			Vector3(0, 0.06, (i - 2) * radius * 0.38))
	# Ventola sotto la griglia.
	_fan = Node3D.new()
	_fan.position.y = -0.05
	add_child(_fan)
	for i in 4:
		BaseEnemy.part(_fan, "box", Vector3(radius * 1.7, 0.03, 0.32), metal, Vector3.ZERO, Vector3(14, 45 * i, 0))
	BaseEnemy.part(_fan, "cyl", Vector3(0.18, 0.1, 0.18), dark)
	# Colonna d'aria.
	_column_mat = StandardMaterial3D.new()
	_column_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_column_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_column_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_column_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_column_mat.albedo_texture = _column_texture()
	_column_mat.albedo_color = Color(0.75, 0.9, 1.0, 0.5)
	_column_mat.uv1_scale = Vector3(3.0, 1.0, 1.0)
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius * 1.05
	cyl.bottom_radius = radius * 0.95
	cyl.height = height
	cyl.cap_top = false
	cyl.cap_bottom = false
	cyl.radial_segments = 20
	cyl.material = _column_mat
	_column = MeshInstance3D.new()
	_column.mesh = cyl
	_column.position.y = height * 0.5
	_column.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_column.visible = enabled
	add_child(_column)
	# Particelle che salgono.
	_air = CPUParticles3D.new()
	_air.amount = 24
	_air.lifetime = height / 7.0
	_air.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_air.emission_sphere_radius = radius * 0.8
	_air.direction = Vector3.UP
	_air.spread = 4.0
	_air.gravity = Vector3.ZERO
	_air.initial_velocity_min = 6.0
	_air.initial_velocity_max = 8.0
	var bm := BoxMesh.new()
	bm.size = Vector3(0.04, 0.5, 0.04)
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm.albedo_color = Color(1, 1, 1, 0.55)
	bm.material = pm
	_air.mesh = bm
	_air.position.y = 0.3
	_air.emitting = enabled
	add_child(_air)


## Strisce verticali sfumate (scorrono verso l'alto).
static var _col_tex: ImageTexture
static func _column_texture() -> ImageTexture:
	if _col_tex:
		return _col_tex
	var img := Image.create(32, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 32:
			var stripe := 0.5 + 0.5 * sin(x / 32.0 * TAU * 2.0 + sin(y / 64.0 * TAU) * 0.8)
			var a := 0.1 + 0.45 * stripe  # si ripete anche in verticale (scorre)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	_col_tex = ImageTexture.create_from_image(img)
	return _col_tex


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or not enabled:
		return
	_fan.rotation.y += delta * 14.0
	_column_mat.uv1_offset.y += delta * 1.6
	var p := get_tree().get_first_node_in_group("player") as Player
	if p == null:
		return
	var local := global_transform.affine_inverse() * p.global_position
	if Vector2(local.x, local.z).length() > radius + 0.2 or local.y < -0.3 or local.y > height:
		return
	# Sale veloce in basso e sempre più piano verso la cima, dove galleggia.
	var k := clampf((height - 0.6 - local.y) / 2.5, -0.6, 1.0)
	p.apply_updraft(lift_speed * k)
