@tool
class_name SwingRope
extends Node3D
## Corda appesa a un gancio: il giocatore ci si aggrappa saltandoci contro.
## Aggrappati: avanti/indietro per salire e scendere, sinistra/destra per
## girare attorno alla corda (e mirare), salto per lanciarsi, GIÙ per lasciarsi.
##
## Può oscillare da sola avanti e indietro lungo il proprio asse Z locale (per
## orientarla basta ruotare il nodo). Saltando via si somma lo slancio
## dell'oscillazione: più in basso ci si tiene, più si va veloci.
## Il nodo sta nel punto d'attacco (il gancio), la corda pende verso il basso.

## Lunghezza della corda (m).
@export_range(2.0, 24.0, 0.5) var length := 7.0:
	set(v):
		length = v
		_rebuild()
## Ampiezza dell'oscillazione (gradi per parte; 0 = ferma).
@export_range(0.0, 60.0) var sway_degrees := 25.0
## Durata di un'oscillazione completa (avanti e indietro), in secondi.
@export_range(0.5, 10.0, 0.1) var sway_period := 2.8
## Sfasamento (0..1 di un periodo): corde vicine possono oscillare alternate.
@export_range(0.0, 1.0, 0.01) var phase := 0.0
@export var rope_color := Color(0.66, 0.45, 0.27):
	set(v):
		rope_color = v
		_rebuild()

## Ci si tiene almeno a questa distanza dal gancio.
const MIN_HOLD := 1.0
const RADIUS := 0.1

## Inclinazione attuale (radianti) e velocità angolare.
var angle := 0.0
var angular_velocity := 0.0

var _time := 0.0
var _pivot: Node3D


func _ready() -> void:
	add_to_group("ropes")
	_rebuild()
	_update_swing(0.0)


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = rope_color
	mat.roughness = 0.9
	# Gancio: anello scuro fisso.
	var hook := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.12
	torus.outer_radius = 0.22
	hook.mesh = torus
	hook.rotation.z = PI / 2
	var hook_mat := StandardMaterial3D.new()
	hook_mat.albedo_color = Color(0.35, 0.33, 0.4)
	hook_mat.metallic = 0.6
	hook_mat.roughness = 0.4
	torus.material = hook_mat
	add_child(hook)
	# La corda ruota attorno al gancio.
	_pivot = Node3D.new()
	add_child(_pivot)
	var rope := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = RADIUS
	cyl.bottom_radius = RADIUS
	cyl.height = length
	cyl.radial_segments = 8
	cyl.rings = 1
	cyl.material = mat
	rope.mesh = cyl
	rope.position.y = -length * 0.5
	_pivot.add_child(rope)
	# Nodo in fondo alla corda.
	var knot := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = RADIUS * 2.6
	sphere.height = RADIUS * 4.4
	sphere.material = mat
	knot.mesh = sphere
	knot.position.y = -length
	_pivot.add_child(knot)


func _physics_process(delta: float) -> void:
	_update_swing(delta)


func _update_swing(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_time += delta
	var amp := deg_to_rad(sway_degrees)
	var w := TAU / sway_period
	var a := w * _time + TAU * phase
	angle = amp * sin(a)
	angular_velocity = amp * w * cos(a)
	if _pivot:
		_pivot.rotation.x = angle


## Punto della corda a "d" metri dal gancio (coordinate globali).
func point_at(d: float) -> Vector3:
	return global_transform * (Basis(Vector3.RIGHT, angle) * Vector3(0.0, -d, 0.0))


## Velocità del punto a "d" metri dal gancio.
func velocity_at(d: float) -> Vector3:
	var tangent := Basis(Vector3.RIGHT, angle) * Vector3(0.0, 0.0, -d)
	return global_basis * tangent * angular_velocity


## Distanza dal gancio del punto della corda più vicino a "p".
func closest_d(p: Vector3) -> float:
	var top := global_position
	var dir := (point_at(length) - top).normalized()
	return clampf((p - top).dot(dir), 0.0, length)
