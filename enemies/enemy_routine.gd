@tool
class_name EnemyRoutine
extends RefCounted
## Routine di movimento condivisa dai nemici: una lista di tappe da
## percorrere in ordine (in giro o avanti e indietro), con una breve sosta
## a ogni tappa. Contiene anche gli aiuti grafici per l'editor e i fumetti
## "!" / "?" sopra la testa.

enum Kind {
	FERMO,              ## Resta sul posto (di guardia).
	AVANTI_E_INDIETRO,  ## Va avanti per "routine_distance" metri e torna.
	GIRO,               ## Gira in tondo attorno al punto di partenza.
	PERCORSO,           ## Segue le tappe scritte in "custom_route".
}

const ROUTE_COLOR := Color(1.0, 0.85, 0.1)
const RADIUS_COLOR := Color(1.0, 0.25, 0.15)

var points: Array[Vector3] = []
var ping_pong := false
var wait_time := 0.6
var index := 0
var _step := 1
var _wait := 0.0


## Tappe nello spazio locale del nemico (la prima è sempre il punto di partenza).
static func local_points(kind: Kind, distance: float, custom: Array[Vector3]) -> Array[Vector3]:
	var pts: Array[Vector3] = [Vector3.ZERO]
	match kind:
		Kind.AVANTI_E_INDIETRO:
			pts.append(Vector3(0.0, 0.0, -distance))
		Kind.GIRO:
			pts.clear()
			for i in 8:
				var a := TAU * i / 8.0
				pts.append(Vector3(sin(a), 0.0, -cos(a)) * distance)
		Kind.PERCORSO:
			pts.append_array(custom)
	return pts


static func is_loop(kind: Kind, ping_pong_route: bool) -> bool:
	return kind == Kind.GIRO or (kind == Kind.PERCORSO and not ping_pong_route)


func setup(origin: Transform3D, kind: Kind, distance: float, custom: Array[Vector3],
		ping_pong_route: bool, wait: float) -> void:
	points.clear()
	for p in local_points(kind, distance, custom):
		points.append(origin * p)
	ping_pong = not is_loop(kind, ping_pong_route)
	wait_time = wait
	index = 0
	_step = 1
	_wait = 0.0


func is_stationary() -> bool:
	return points.size() <= 1


func target() -> Vector3:
	return points[index]


func is_waiting() -> bool:
	return _wait > 0.0


## Da chiamare ogni frame: quando si arriva alla tappa, sosta e poi la successiva.
func tick(pos: Vector3, delta: float, arrive_distance: float, flat: bool) -> void:
	if _wait > 0.0:
		_wait -= delta
		return
	if is_stationary():
		return
	var d := points[index] - pos
	if flat:
		d.y = 0.0
	if d.length() < arrive_distance:
		advance()
		_wait = wait_time


## Passa alla tappa successiva (anche quando la strada è bloccata).
func advance() -> void:
	if is_stationary():
		return
	if ping_pong:
		if index + _step >= points.size() or index + _step < 0:
			_step = -_step
		index += _step
	else:
		index = (index + 1) % points.size()


## Riprende la routine dalla tappa più vicina.
func resume_from(pos: Vector3) -> void:
	var best := INF
	for i in points.size():
		var d := points[i].distance_to(pos)
		if d < best:
			best = d
			index = i
	_wait = 0.0


# --- Aiuti grafici --------------------------------------------------------------

## Disegno per l'editor: percorso in giallo e raggio d'azione in rosso.
static func build_preview(pts: Array[Vector3], loop: bool, radius: float) -> ImmediateMesh:
	var mesh := ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.no_depth_test = true
	mesh.surface_begin(Mesh.PRIMITIVE_LINES, mat)
	var lift := Vector3.UP * 0.1
	# Percorso
	mesh.surface_set_color(ROUTE_COLOR)
	var segments := pts.size() if loop and pts.size() > 2 else pts.size() - 1
	for i in segments:
		mesh.surface_add_vertex(pts[i] + lift)
		mesh.surface_add_vertex(pts[(i + 1) % pts.size()] + lift)
	# Tappe (crocette)
	for p in pts:
		for axis in [Vector3.RIGHT, Vector3.BACK]:
			mesh.surface_add_vertex(p + lift - axis * 0.25)
			mesh.surface_add_vertex(p + lift + axis * 0.25)
	# Raggio d'azione (cerchio orizzontale)
	mesh.surface_set_color(RADIUS_COLOR)
	var n := 64
	for i in n:
		var a1 := TAU * i / n
		var a2 := TAU * (i + 1) / n
		mesh.surface_add_vertex(Vector3(cos(a1), 0.0, sin(a1)) * radius + lift)
		mesh.surface_add_vertex(Vector3(cos(a2), 0.0, sin(a2)) * radius + lift)
	mesh.surface_end()
	return mesh


## Fumetto sopra la testa ("!" quando ti vede, "?" quando ti perde).
static func pop_icon(parent: Node3D, text: String, height: float, color: Color) -> void:
	var label := Label3D.new()
	label.text = text
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.font_size = 110
	label.outline_size = 28
	label.pixel_size = 0.006
	label.modulate = color
	label.outline_modulate = Color(0.15, 0.05, 0.0)
	label.position = Vector3(0.0, height, 0.0)
	label.scale = Vector3.ONE * 0.2
	parent.add_child(label)
	var tw := label.create_tween()
	tw.tween_property(label, "scale", Vector3.ONE, 0.15) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.6)
	tw.tween_property(label, "modulate:a", 0.0, 0.25)
	tw.tween_callback(label.queue_free)
