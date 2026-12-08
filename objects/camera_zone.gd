@tool
class_name CameraZone
extends Area3D
## Zona camera: finché il giocatore è dentro, la camera guidata guarda nella
## direzione indicata (invece di quella iniziale del livello). Utile nelle
## curve del percorso o per inquadrare meglio un passaggio (es. dall'alto,
## o più lontano nelle sezioni veloci). Agisce solo con la camera guidata
## (col touch, o se la camera ha "guided" = Sempre).

## Dimensioni della zona (m).
@export var size := Vector3(10, 8, 10):
	set(v):
		size = v
		_update_shape()
## Direzione in cui guarda la camera (gradi; 0 = verso -Z, 90 = verso -X).
@export_range(-180, 180) var yaw_degrees := 0.0
## Inclinazione (gradi, negativa = dall'alto).
@export_range(-80, 20) var pitch_degrees := -20.0
## Distanza della camera (0 = quella normale).
@export var distance := 0.0

var _shape: CollisionShape3D


func _ready() -> void:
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


func _on_body_entered(body: Node3D) -> void:
	var rig := _rig_of(body)
	if rig:
		rig.enter_zone(self)


func _on_body_exited(body: Node3D) -> void:
	var rig := _rig_of(body)
	if rig:
		rig.exit_zone(self)


func _rig_of(body: Node3D) -> Node:
	if not body.is_in_group("player"):
		return null
	return body.get_node_or_null("CameraRig")
