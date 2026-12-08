extends AnimatableBody3D
## Piattaforma che crolla: quando ci sali sopra trema per un attimo e poi
## precipita (portandoti giù se non salti via). Dopo un po' ricompare.

## Secondi di tremolio prima di cadere.
@export var shake_time := 0.55
## Secondi prima di ricomparire al suo posto.
@export var respawn_time := 3.0

const FALL_GRAVITY := 22.0

@onready var model: Node3D = $Model
@onready var trigger: Area3D = $Trigger
@onready var shape: CollisionShape3D = $CollisionShape3D

enum State { FERMA, TREMA, CADE, SPARITA }

var _state := State.FERMA
var _timer := 0.0
var _fall_speed := 0.0
var _start: Vector3
var _model_rest: Vector3


func _ready() -> void:
	_start = position
	_model_rest = model.position
	trigger.collision_layer = 0
	trigger.collision_mask = 2
	trigger.monitorable = false


func _physics_process(delta: float) -> void:
	match _state:
		State.FERMA:
			for body in trigger.get_overlapping_bodies():
				if body is Player and (body as Player).is_on_floor():
					_state = State.TREMA
					_timer = shake_time
		State.TREMA:
			_timer -= delta
			model.position = _model_rest + Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)) * 0.06
			if _timer <= 0.0:
				model.position = _model_rest
				_state = State.CADE
				_fall_speed = 0.0
				_timer = 2.0
		State.CADE:
			_fall_speed += FALL_GRAVITY * delta
			position.y -= _fall_speed * delta
			_timer -= delta
			if _timer <= 0.0:
				_state = State.SPARITA
				_timer = respawn_time
				visible = false
				shape.set_deferred("disabled", true)
		State.SPARITA:
			_timer -= delta
			if _timer <= 0.0:
				_respawn()


func _respawn() -> void:
	position = _start
	reset_physics_interpolation()
	visible = true
	shape.set_deferred("disabled", false)
	_state = State.FERMA
	model.scale = Vector3.ONE * 0.01
	create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS) \
		.tween_property(model, "scale", Vector3.ONE, 0.35) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
