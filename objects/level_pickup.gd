extends Area3D
## Power-up "Livella": raccogliendola il personaggio la impugna e può
## colpire i nemici (e rimandare indietro le palle di fuoco).

@onready var pivot: Node3D = $Pivot
@onready var glow: OmniLight3D = $Glow

var _time := 0.0
var _taken := false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _taken:
		return
	_time += delta
	pivot.rotate_y(1.6 * delta)
	pivot.position.y = 1.0 + sin(_time * 2.2) * 0.15
	glow.light_energy = 1.4 + sin(_time * 4.0) * 0.4


func _on_body_entered(body: Node3D) -> void:
	if _taken or not body is Player:
		return
	_taken = true
	(body as Player).equip_weapon()
	Game.show_message("Hai trovato la LIVELLA!\nF / click sinistro / (B) per colpire")
	set_deferred("monitoring", false)
	$Sparkles.emitting = false
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(pivot, "scale", Vector3.ONE * 1.6, 0.12)
	tw.parallel().tween_property(glow, "light_energy", 4.0, 0.12)
	tw.tween_property(pivot, "scale", Vector3.ZERO, 0.18)
	tw.parallel().tween_property(glow, "light_energy", 0.0, 0.3)
	tw.tween_callback(queue_free)
