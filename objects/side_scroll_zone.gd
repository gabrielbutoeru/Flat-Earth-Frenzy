@tool
class_name SideScrollZone
extends Area3D
## Sezione a scorrimento laterale (sperimentale): finché il giocatore è dentro
## il gioco diventa "2D". Tim si muove solo sul piano verticale che passa per
## il centro della zona (l'asse X locale è la "destra" sullo schermo) e la
## camera lo inquadra di lato, fissa. Uscendo dalla zona si torna al 3D.
##
## Per orientarla basta ruotare la zona: la camera guarda lungo il suo -Z.

## Dimensioni della zona (m). La profondità (Z) deve solo bastare ad
## accorgersi che il giocatore entra; il piano di gioco è al centro.
@export var size := Vector3(40, 20, 8):
	set(v):
		size = v
		_update_shape()

## Mostra un suggerimento solo al primo ingresso e alla prima uscita.
@export var show_mode_hint := false

@export_group("Gioco")
## Velocità massima di corsa nella sezione: di lato i salti sembrano più lunghi
## e le piattaforme sono una fila sola, quindi meglio un po' più piano.
@export var max_run_speed := 8.5
## Il magnetismo è più forte di questo fattore (sul piano non ci si sbaglia
## su quale piattaforma si vuole raggiungere).
@export var magnet_boost := 1.6

@export_group("Camera")
## Disattivare se la strada gira subito dopo la traversata.
@export var recenter_on_exit := true
## Distanza della camera dal piano di gioco.
@export var camera_distance := 17.0
## Inclinazione (gradi, negativa = dall'alto).
@export_range(-30, 30) var camera_pitch_degrees := -5.0
## Campo visivo: stretto = prospettiva quasi "piatta", da platform 2D.
@export_range(20, 90) var camera_fov := 42.0
## Altezza del centro inquadratura sopra i piedi di Tim.
@export var camera_height := 1.6
## In altezza la camera si sposta solo quando Tim esce da questa fascia (m):
## piccoli salti non fanno ballare l'inquadratura.
@export var vertical_deadzone := 1.8

var _shape: CollisionShape3D
var _hint_entered := false
var _hint_exited := false


func _ready() -> void:
	add_to_group("side_scroll_zones")
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	_update_shape()
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)


func _update_shape() -> void:
	if not is_inside_tree():
		return
	if _shape == null:
		_shape = CollisionShape3D.new()
		add_child(_shape)
	var box := BoxShape3D.new()
	box.size = size
	_shape.shape = box


## Direzione "destra" sullo schermo.
func axis() -> Vector3:
	return global_basis.x.normalized()


## Normale del piano di gioco (verso la camera).
func normal() -> Vector3:
	return global_basis.z.normalized()


## Distanza (con segno) di un punto dal piano di gioco.
func depth_of(point: Vector3) -> float:
	return (point - global_position).dot(normal())


func camera_yaw() -> float:
	return global_rotation.y


func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	if show_mode_hint and not _hint_entered:
		_hint_entered = true
		Game.show_message("Vista laterale · salta sulle piattaforme", 2.0)
	if body.has_method("enter_side_zone"):
		body.enter_side_zone(self)
	var rig := body.get_node_or_null("CameraRig")
	if rig and rig.has_method("enter_side_zone"):
		rig.enter_side_zone(self)


func _on_body_exited(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	if show_mode_hint and _hint_entered and not _hint_exited:
		_hint_exited = true
		Game.show_message("Vista 3D · esplora liberamente", 2.0)
	if body.has_method("exit_side_zone"):
		body.exit_side_zone(self)
	var rig := body.get_node_or_null("CameraRig")
	if rig and rig.has_method("exit_side_zone"):
		rig.exit_side_zone(self)


## Vero se il punto è dentro la zona (nemici e piattaforme si allineano al piano).
func contains(point: Vector3) -> bool:
	var local := global_transform.affine_inverse() * point
	var h := size * 0.5
	return absf(local.x) <= h.x and absf(local.y) <= h.y and absf(local.z) <= h.z


## Zona 2D che contiene il punto (o null).
static func at(tree: SceneTree, point: Vector3) -> SideScrollZone:
	for z: SideScrollZone in tree.get_nodes_in_group("side_scroll_zones"):
		if z.contains(point):
			return z
	return null
