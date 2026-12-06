extends StaticBody3D
## Molla: lancia in aria il giocatore quando ci atterra sopra.

@export var bounce_velocity := 26.0

@onready var model: Node3D = $Model
@onready var trigger: Area3D = $Trigger

var _rest_scale: Vector3


func _ready() -> void:
	_rest_scale = model.scale
	trigger.body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if not body.has_method("bounce"):
		return
	body.bounce(bounce_velocity)
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(model, "scale", _rest_scale * Vector3(1.15, 0.5, 1.15), 0.06)
	tw.tween_property(model, "scale", _rest_scale, 0.45) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
