extends Area3D
## Palla di fuoco: vola dritta, colpisce il giocatore, si spegne contro i muri.

var velocity := Vector3.ZERO
var lifetime := 4.0

@onready var core: Node3D = $Core
@onready var trail: CPUParticles3D = $Trail
@onready var burst: CPUParticles3D = $Burst

var _done := false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 | 2  # mondo + giocatore
	monitorable = false
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _done:
		return
	global_position += velocity * delta
	core.rotate_y(delta * 12.0)
	lifetime -= delta
	if lifetime <= 0.0:
		_explode()


func _on_body_entered(body: Node3D) -> void:
	if _done:
		return
	if body is Player:
		(body as Player).take_damage(global_position - velocity.normalized())
	_explode()


func _explode() -> void:
	_done = true
	set_deferred("monitoring", false)
	core.hide()
	trail.emitting = false
	burst.restart()
	await get_tree().create_timer(0.8).timeout
	queue_free()
