@tool
class_name WaterVolume
extends Node3D
## Volume d'acqua: dentro (dal petto in giù) Tim nuota. Il nodo è al centro
## del volume; il pelo dell'acqua è la faccia superiore. Niente collisioni:
## il giocatore controlla da sé se è dentro con WaterVolume.at().
## Disegna il pelo dell'acqua (onde e caustiche) e un velo azzurro sui lati.

const SHADER := preload("res://objects/water.gdshader")

@export var size := Vector3(20, 10, 20):
	set(v):
		size = v.max(Vector3(0.5, 0.5, 0.5))
		if is_inside_tree():
			_rebuild()
## Falso per le gallerie allagate (il soffitto è roccia): niente pelo
## dell'acqua, non si sta a galla e non si salta fuori.
@export var has_surface := true
## Pareti visibili (le facce laterali e il fondo).
@export var show_walls := true
## Colore dell'acqua profonda (alfa = opacità del velo).
@export var deep_color := Color(0.05, 0.35, 0.55, 0.42)
@export var shallow_color := Color(0.3, 0.85, 0.95, 0.55)

var _visual: Node3D
var _splash: CPUParticles3D


func _ready() -> void:
	add_to_group("water")
	_rebuild()


## Il volume d'acqua che contiene "point" (o null).
static func at(tree: SceneTree, point: Vector3) -> WaterVolume:
	for w: WaterVolume in tree.get_nodes_in_group("water"):
		if w.contains(point):
			return w
	return null


func contains(point: Vector3) -> bool:
	var p := global_transform.affine_inverse() * point
	var h := size * 0.5
	return absf(p.x) <= h.x and absf(p.y) <= h.y and absf(p.z) <= h.z


## Altezza (globale) del pelo dell'acqua.
func surface_y() -> float:
	return global_position.y + size.y * 0.5


## Spruzzo sul pelo dell'acqua (entrando o uscendo).
func splash(point: Vector3, strength := 1.0) -> void:
	if _splash == null:
		return
	_splash.global_position = Vector3(point.x, surface_y() + 0.05, point.z)
	_splash.amount = int(clampf(14.0 * strength, 6.0, 28.0))
	_splash.restart()
	_splash.emitting = true


func _rebuild() -> void:
	if _visual:
		_visual.queue_free()
	_visual = Node3D.new()
	_visual.name = "Visual"
	add_child(_visual, false, Node.INTERNAL_MODE_FRONT)
	# Pelo dell'acqua: piano suddiviso, le onde le fa lo shader.
	var top_mat := ShaderMaterial.new()
	top_mat.shader = SHADER
	top_mat.set_shader_parameter("surface", true)
	top_mat.set_shader_parameter("deep_color", deep_color)
	top_mat.set_shader_parameter("shallow_color", shallow_color)
	top_mat.render_priority = 1
	var plane := PlaneMesh.new()
	plane.size = Vector2(size.x, size.z)
	plane.subdivide_width = clampi(int(size.x / 1.5), 2, 60)
	plane.subdivide_depth = clampi(int(size.z / 1.5), 2, 60)
	plane.material = top_mat
	if has_surface:
		var top := MeshInstance3D.new()
		top.mesh = plane
		top.position.y = size.y * 0.5
		top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_visual.add_child(top)
	if show_walls:
		var wall_mat := ShaderMaterial.new()
		wall_mat.shader = SHADER
		wall_mat.set_shader_parameter("deep_color", deep_color)
		var box := BoxMesh.new()
		# Un filo più basso del pelo dell'acqua: niente sfarfallio con il piano.
		box.size = size - Vector3(0.02, 0.08, 0.02)
		box.material = wall_mat
		var walls := MeshInstance3D.new()
		walls.mesh = box
		walls.position.y = -0.04
		walls.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_visual.add_child(walls)
	if Engine.is_editor_hint():
		return
	# Spruzzi: goccioline bianche che saltano su e ricadono.
	_splash = CPUParticles3D.new()
	_splash.emitting = false
	_splash.one_shot = true
	_splash.explosiveness = 0.9
	_splash.lifetime = 0.7
	_splash.amount = 16
	_splash.direction = Vector3.UP
	_splash.spread = 35.0
	_splash.initial_velocity_min = 3.0
	_splash.initial_velocity_max = 6.0
	_splash.gravity = Vector3(0, -14, 0)
	_splash.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_splash.emission_sphere_radius = 0.4
	_splash.scale_amount_min = 0.6
	_splash.scale_amount_max = 1.2
	var drop := SphereMesh.new()
	drop.radius = 0.08
	drop.height = 0.16
	drop.radial_segments = 6
	drop.rings = 3
	var dm := StandardMaterial3D.new()
	dm.albedo_color = Color(0.85, 0.97, 1.0)
	dm.emission_enabled = true
	dm.emission = Color(0.5, 0.8, 0.9)
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drop.material = dm
	_splash.mesh = drop
	_visual.add_child(_splash)
