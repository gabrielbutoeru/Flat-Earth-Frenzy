extends Area3D
## Il cristallo-bussola: toccalo per completare il livello.

@onready var pivot: Node3D = $Pivot

var _time := 0.0
var _taken := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _taken:
		return
	_time += delta
	pivot.rotate_y(1.8 * delta)
	pivot.position.y = sin(_time * 2.0) * 0.2


func _on_body_entered(body: Node3D) -> void:
	if _taken or not body.is_in_group("player"):
		return
	_taken = true
	Game.complete_level()
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.set_parallel()
	tw.tween_property(pivot, "scale", Vector3.ONE * 2.0, 0.4) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(pivot, "rotation:y", pivot.rotation.y + TAU * 3.0, 1.2)
	tw.chain().tween_property(pivot, "scale", Vector3.ZERO, 0.3)
