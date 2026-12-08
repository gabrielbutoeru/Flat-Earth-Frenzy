extends Area3D
## Stella nascosta: ogni livello ne può avere alcune (di solito 3), messe in
## posti difficili o segreti. Il contatore compare nell'HUD.

@onready var pivot: Node3D = $Pivot
@onready var glow: OmniLight3D = $Glow

var _time := 0.0
var _taken := false


func _ready() -> void:
	add_to_group("stars")
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _taken:
		return
	_time += delta
	pivot.rotate_y(2.2 * delta)
	pivot.position.y = sin(_time * 2.0) * 0.2


func _on_body_entered(body: Node3D) -> void:
	if _taken or not body is Player:
		return
	_taken = true
	Game.collect_star()
	Game.show_message("STELLA! %d / %d" % [Game.stars, Game.total_stars], 2.0)
	set_deferred("monitoring", false)
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
	tw.tween_property(pivot, "scale", pivot.scale * 1.8, 0.25) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(pivot, "rotation:y", pivot.rotation.y + TAU * 3.0, 0.8)
	tw.tween_property(pivot, "position:y", pivot.position.y + 1.5, 0.8)
	tw.tween_property(glow, "light_energy", 6.0, 0.3)
	tw.chain().tween_property(pivot, "scale", Vector3.ZERO, 0.2)
	tw.parallel().tween_property(glow, "light_energy", 0.0, 0.2)
	tw.chain().tween_callback(queue_free)
