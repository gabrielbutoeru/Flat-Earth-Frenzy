extends Area3D
## Bandierina di controllo: toccala e, se cadi o perdi un cuore cadendo,
## ricominci da qui invece che dall'inizio del livello.

@onready var flag: Node3D = $Flag
@onready var glow: OmniLight3D = $Glow

var _active := false
var _flag_scale := Vector3.ONE


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	_flag_scale = flag.scale
	# Da spenta la bandiera è "ammainata" (bassa e schiacciata).
	flag.scale = _flag_scale * Vector3(1.0, 0.45, 1.0)
	glow.light_energy = 0.0
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if _active or not body is Player:
		return
	_active = true
	(body as Player).spawn_point = global_position + Vector3.UP * 0.1
	Game.show_message("Checkpoint!", 1.5)
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.set_parallel()
	tw.tween_property(flag, "scale", _flag_scale, 0.6) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(flag, "rotation:y", flag.rotation.y + TAU, 0.5) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(glow, "light_energy", 1.5, 0.3)
