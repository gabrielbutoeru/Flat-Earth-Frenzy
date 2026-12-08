@tool
class_name LaunchPad
extends StaticBody3D
## Piattaforma-trampolino: atterrandoci sopra si viene lanciati con un arco
## preciso fino a "target" (di solito un'altra LaunchPad: così si rimbalza
## dall'una all'altra). Senza target lancia dritto in alto.
## Tenendo premuto GIÙ (accucciati) ci si ferma sopra: per ripartire basta
## saltare e ricadere sulla piattaforma.
## Il nodo sta al centro della superficie superiore.

## Dove si atterra (il centro della superficie, se è un'altra LaunchPad).
@export var target: NodePath:
	set(v):
		target = v
		_aim_arrow()
## Quanto sopra il punto più alto tra partenza e arrivo passa l'arco (m).
@export_range(0.5, 12.0, 0.1) var arc_height := 3.0
## Velocità del lancio verticale, se non c'è un target.
@export var bounce_velocity := 22.0
@export_range(0.8, 4.0, 0.1) var radius := 1.6:
	set(v):
		radius = v
		_rebuild()
@export var color := Color(0.98, 0.45, 0.7):
	set(v):
		color = v
		_rebuild()

const THICKNESS := 0.6

var _top: Node3D
var _arrow: MeshInstance3D
var _trigger: Area3D


func _ready() -> void:
	_rebuild()
	if not Engine.is_editor_hint():
		_trigger.body_entered.connect(_on_body_entered)
		# Il target può essere più avanti nell'albero: si mira quando è pronto.
		_aim_arrow.call_deferred()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = THICKNESS
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = -THICKNESS * 0.5
	add_child(col)

	_top = Node3D.new()  # ciò che si schiaccia nel rimbalzo
	add_child(_top)
	var base_mat := StandardMaterial3D.new()
	base_mat.albedo_color = Color(0.97, 0.95, 1.0)
	base_mat.roughness = 0.6
	var base := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = radius
	bm.bottom_radius = radius * 0.8
	bm.height = THICKNESS
	bm.material = base_mat
	base.mesh = bm
	base.position.y = -THICKNESS * 0.5
	_top.add_child(base)
	var pad_mat := StandardMaterial3D.new()
	pad_mat.albedo_color = color
	pad_mat.roughness = 0.35
	pad_mat.emission_enabled = true
	pad_mat.emission = color
	pad_mat.emission_energy_multiplier = 0.25
	var pad := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = radius * 0.86
	pm.bottom_radius = radius * 0.9
	pm.height = 0.08
	pm.material = pad_mat
	pad.mesh = pm
	pad.position.y = 0.02
	_top.add_child(pad)
	# Freccia che indica dove si viene lanciati.
	var arrow_mat := StandardMaterial3D.new()
	arrow_mat.albedo_color = Color(1, 1, 1, 0.95)
	arrow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var am := PrismMesh.new()
	am.size = Vector3(radius * 0.7, radius * 0.6, 0.04)
	am.material = arrow_mat
	_arrow = MeshInstance3D.new()
	_arrow.mesh = am
	_top.add_child(_arrow)
	_aim_arrow()

	_trigger = Area3D.new()
	_trigger.collision_layer = 0
	_trigger.collision_mask = 2
	_trigger.monitorable = false
	var ts := CylinderShape3D.new()
	ts.radius = radius * 0.95
	ts.height = 0.5
	var tc := CollisionShape3D.new()
	tc.shape = ts
	tc.position.y = 0.25
	_trigger.add_child(tc)
	add_child(_trigger)


func _target_node() -> Node3D:
	if target.is_empty() or not is_inside_tree():
		return null
	return get_node_or_null(target) as Node3D


## La freccia, sdraiata sulla piattaforma, punta verso il target
## (senza target: un cerchio "in su").
func _aim_arrow() -> void:
	if _arrow == null:
		return
	var t := _target_node()
	if t == null:
		_arrow.visible = false
		return
	_arrow.visible = true
	var to := t.global_position - global_position
	to.y = 0.0
	if to.length() < 0.01:
		to = Vector3.FORWARD
	# Prisma: punta verso +Y locale. Lo si sdraia (punta verso -Z) e lo si gira.
	var yaw := atan2(-to.x, -to.z)
	_arrow.basis = Basis(Vector3.UP, yaw - global_rotation.y) * Basis(Vector3.RIGHT, -PI / 2)
	_arrow.position = Vector3(0, 0.08, 0)


func _on_body_entered(body: Node3D) -> void:
	if not body.has_method("launch") or body.velocity.y > 1.0:
		return
	if Input.is_action_pressed("crouch"):
		return  # ci si ferma sopra
	var v := Vector3.UP * bounce_velocity
	var t := _target_node()
	if t:
		v = launch_velocity(body.global_position, t.global_position,
			body.gravity, body.gravity * body.fall_gravity_multiplier)
	body.launch(v)
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(_top, "scale", Vector3(1.12, 0.55, 1.12), 0.06)
	tw.tween_property(_top, "scale", Vector3.ONE, 0.5) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## Velocità iniziale per andare da "from" a "to" con un arco che sale di
## arc_height sopra il più alto dei due (salita e discesa con gravità diverse).
func launch_velocity(from: Vector3, to: Vector3, g_up: float, g_down: float) -> Vector3:
	var apex := maxf(from.y, to.y) + arc_height
	var vy := sqrt(2.0 * g_up * (apex - from.y))
	var time := vy / g_up + sqrt(2.0 * (apex - to.y) / g_down)
	var flat := to - from
	flat.y = 0.0
	return flat / time + Vector3.UP * vy
