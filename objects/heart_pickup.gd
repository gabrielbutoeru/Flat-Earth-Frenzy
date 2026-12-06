extends Area3D
## Cuore da raccogliere: restituisce un cuore di salute.

@onready var pivot: Node3D = $Pivot

var _time := 0.0
var _taken := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _taken:
		return
	_time += delta
	pivot.rotate_y(2.0 * delta)
	pivot.position.y = sin(_time * 2.5) * 0.12


func _on_body_entered(body: Node3D) -> void:
	if _taken or not body.is_in_group("player"):
		return
	_taken = true
	Game.heal(1)
	set_deferred("monitoring", false)
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(pivot, "scale", Vector3.ONE * 1.5, 0.12)
	tw.tween_property(pivot, "scale", Vector3.ZERO, 0.2)
	tw.tween_callback(queue_free)
