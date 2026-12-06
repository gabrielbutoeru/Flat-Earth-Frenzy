extends Node3D
## Camera in terza persona che orbita attorno al giocatore.
## Mouse o stick destro per ruotare. Esc libera il mouse, clic per ricatturarlo.

@export var mouse_sensitivity := 0.0025
@export var stick_sensitivity := 2.8
@export var follow_speed := 12.0
@export var height_offset := 1.3
@export var min_pitch_deg := -65.0
@export var max_pitch_deg := 25.0

@onready var target: Node3D = get_parent()

var _yaw := 0.0
var _pitch := deg_to_rad(-18.0)


func _ready() -> void:
	top_level = true
	# La camera si aggiorna ogni frame usando la posizione interpolata del giocatore.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_yaw = target.global_rotation.y
	global_position = target.global_position + Vector3.UP * height_offset
	rotation = Vector3(_pitch, _yaw, 0.0)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_yaw -= event.relative.x * mouse_sensitivity
		_pitch -= event.relative.y * mouse_sensitivity
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	var look := Input.get_vector("camera_left", "camera_right", "camera_up", "camera_down")
	_yaw -= look.x * stick_sensitivity * delta
	_pitch -= look.y * stick_sensitivity * delta
	_pitch = clampf(_pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))

	var goal := target.get_global_transform_interpolated().origin + Vector3.UP * height_offset
	global_position = global_position.lerp(goal, 1.0 - exp(-follow_speed * delta))
	rotation = Vector3(_pitch, _yaw, 0.0)
