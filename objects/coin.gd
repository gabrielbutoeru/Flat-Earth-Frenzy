extends Area3D
## Moneta collezionabile: gira, ondeggia e sparisce quando la raccogli.

@export var spin_speed := 3.0

@onready var pivot: Node3D = $Pivot

var _time := 0.0
var _collected := false


func _ready() -> void:
	add_to_group("coins")
	body_entered.connect(_on_body_entered)
	# Fase diversa per ogni moneta, così non ondeggiano tutte insieme.
	_time = global_position.x * 0.7 + global_position.z * 0.3


func _physics_process(delta: float) -> void:
	if _collected:
		return
	_time += delta
	pivot.rotate_y(spin_speed * delta)
	pivot.position.y = sin(_time * 2.5) * 0.12


func _on_body_entered(body: Node3D) -> void:
	if _collected or not body.is_in_group("player"):
		return
	_collected = true
	Game.collect_coin()
	set_deferred("monitoring", false)
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.set_parallel()
	tw.tween_property(pivot, "position:y", pivot.position.y + 1.2, 0.3) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(pivot, "rotation:y", pivot.rotation.y + TAU * 2.0, 0.3)
	tw.tween_property(pivot, "scale", Vector3.ZERO, 0.2).set_delay(0.15)
	tw.chain().tween_callback(queue_free)
