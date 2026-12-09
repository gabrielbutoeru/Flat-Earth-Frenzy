@tool
class_name LaunchPad
extends StaticBody3D
## Trampolino Parabolico: un'antenna satellitare concava bianca, con
## l'illuminatore rosso al centro e frecce dipinte sul bordo che indicano dove
## si va. Appena Tim tocca il disco l'antenna vibra e lo catapulta con un arco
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
## Colore delle frecce sul bordo.
@export var color := Color(0.95, 0.22, 0.2):
	set(v):
		color = v
		_rebuild()

const THICKNESS := 0.6

var _top: Node3D
var _arrow: Node3D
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

	_top = Node3D.new()  # ciò che si schiaccia (e vibra) nel lancio
	add_child(_top)
	var white := StandardMaterial3D.new()
	white.albedo_color = Color(0.97, 0.97, 0.98)
	white.roughness = 0.35
	var inner := StandardMaterial3D.new()
	inner.albedo_color = Color(0.86, 0.87, 0.9)
	inner.roughness = 0.5
	# Parabola: scodella svasata, bordo arrotondato e fondo più scuro.
	var dish := MeshInstance3D.new()
	var dm := CylinderMesh.new()
	dm.top_radius = radius
	dm.bottom_radius = radius * 0.45
	dm.height = THICKNESS
	dm.radial_segments = 32
	dm.material = white
	dish.mesh = dm
	dish.position.y = -THICKNESS * 0.5
	_top.add_child(dish)
	var rim := MeshInstance3D.new()
	var rm := TorusMesh.new()
	rm.inner_radius = radius * 0.84
	rm.outer_radius = radius * 1.02
	rm.rings = 40
	rm.ring_segments = 10
	rm.material = white
	rim.mesh = rm
	rim.position.y = 0.02
	_top.add_child(rim)
	var bowl := MeshInstance3D.new()
	var bwm := CylinderMesh.new()
	bwm.top_radius = radius * 0.86
	bwm.bottom_radius = radius * 0.86
	bwm.height = 0.02
	bwm.radial_segments = 32
	bwm.material = inner
	bowl.mesh = bwm
	bowl.position.y = 0.005
	_top.add_child(bowl)
	for k in 3:  # cerchi concentrici: danno l'idea della concavità
		var ring := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = radius * (0.22 + k * 0.2)
		tm.outer_radius = radius * (0.22 + k * 0.2) + 0.025
		tm.rings = 32
		tm.ring_segments = 4
		tm.material = white
		ring.mesh = tm
		ring.position.y = 0.012
		ring.scale.y = 0.4
		_top.add_child(ring)
	# Illuminatore rosso al centro.
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(1.0, 0.15, 0.1)
	red.emission_enabled = true
	red.emission = Color(1.0, 0.15, 0.1)
	red.emission_energy_multiplier = 1.5
	var horn := MeshInstance3D.new()
	var hm := CylinderMesh.new()
	hm.top_radius = radius * 0.11
	hm.bottom_radius = radius * 0.15
	hm.height = 0.1
	hm.material = red
	horn.mesh = hm
	horn.position.y = 0.05
	_top.add_child(horn)
	# Frecce dipinte sul bordo (puntano verso il target).
	var arrow_mat := StandardMaterial3D.new()
	arrow_mat.albedo_color = color
	arrow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_arrow = Node3D.new()
	_top.add_child(_arrow)
	for k in 2:
		var chevron := MeshInstance3D.new()
		var am := PrismMesh.new()
		am.size = Vector3(radius * 0.42, radius * 0.24, 0.03)
		am.material = arrow_mat
		chevron.mesh = am
		chevron.rotation.x = -PI / 2
		chevron.position = Vector3(0, 0.035, -radius * (0.42 + k * 0.28))
		_arrow.add_child(chevron)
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
	# Le frecce sono già sdraiate e puntano verso -Z: basta girarle.
	var yaw := atan2(-to.x, -to.z)
	_arrow.basis = Basis(Vector3.UP, yaw - global_rotation.y)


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
	Sfx.play_at(self, Sfx.tone(220.0, 0.25, 520.0, 0.28))
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for k in 4:  # l'antenna vibra
		tw.tween_property(_top, "position:x", 0.06 * (1 if k % 2 == 0 else -1), 0.025)
	tw.tween_property(_top, "position:x", 0.0, 0.025)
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
