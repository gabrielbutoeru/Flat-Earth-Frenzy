extends Node3D
## Camera in terza persona che orbita attorno al giocatore.
## Mouse o stick destro per ruotare. Esc libera il mouse, clic per ricatturarlo.
##
## Camera guidata (sempre attiva col touch): se non la si muove a mano per un
## po', torna da sola a guardare nella direzione del percorso (come nei platform
## 3D a percorso). La direzione è quella iniziale del giocatore, oppure quella
## delle zone camera (CameraZone) in cui si trova; sui binari segue il binario.
##
## Nelle sezioni a scorrimento laterale (SideScrollZone) la camera è fissa di
## lato, sempre (anche con mouse e tastiera), finché non si esce dalla zona.

@export var mouse_sensitivity := 0.0025
@export var stick_sensitivity := 2.8
## Sensibilità del trascinamento col dito (radianti per pixel).
@export var touch_sensitivity := 0.006
@export var follow_speed := 12.0
@export var height_offset := 1.3
@export var min_pitch_deg := -65.0
@export var max_pitch_deg := 25.0

@export_group("Camera guidata")
@export_enum("Solo touch", "Sempre", "Mai") var guided := 0
## Inclinazione preferita (gradi, negativa = dall'alto).
@export var guided_pitch_deg := -26.0
## Secondi senza toccare la camera prima che torni da sola in posizione.
@export var return_delay := 1.5
## Velocità con cui torna in posizione.
@export var return_speed := 2.5

@onready var target: Node3D = get_parent()
@onready var _arm: SpringArm3D = $SpringArm3D
@onready var _camera: Camera3D = $SpringArm3D/Camera3D

var _yaw := 0.0
var _pitch := deg_to_rad(-18.0)
## Direzione "del percorso" quando non si è in nessuna zona.
var _base_yaw := 0.0
var _base_distance := 7.0
var _manual_t := 100.0
var _zones: Array[Node] = []
## Sezione 2D in corso (null = 3D normale).
var _side: SideScrollZone = null
var _side_y := 0.0
var _base_fov := 65.0
var _base_arm_mask := 1
## Uscendo da una sezione 2D la camera si rimette per un attimo alle spalle
## di Tim, nella direzione in cui stava correndo (finché non la si gira a mano).
var _recenter_t := 0.0
var _recenter_yaw := 0.0


func _ready() -> void:
	top_level = true
	add_to_group("camera_rig")
	# La camera si aggiorna ogni frame usando la posizione interpolata del giocatore.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_yaw = target.global_rotation.y
	_base_yaw = _yaw
	_base_distance = _arm.spring_length
	_base_fov = _camera.fov
	_base_arm_mask = _arm.collision_mask
	global_position = target.global_position + Vector3.UP * height_offset
	rotation = Vector3(_pitch, _yaw, 0.0)
	if not Game.touch_mode:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Game.touch_mode_changed.connect(_on_touch_mode_changed)


func _on_touch_mode_changed(enabled: bool) -> void:
	if enabled:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if Game.touch_mode:
		return  # col touch la camera si gira trascinando (vedi touch_look)
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if _side:
			return  # in 2D la camera è fissa
		_yaw -= event.relative.x * mouse_sensitivity
		_pitch -= event.relative.y * mouse_sensitivity
		_manual_t = 0.0
		_recenter_t = 0.0
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Trascinamento col dito sullo schermo (lo chiamano i comandi touch).
func touch_look(relative: Vector2) -> void:
	if _side:
		return
	_yaw -= relative.x * touch_sensitivity
	_pitch -= relative.y * touch_sensitivity
	_manual_t = 0.0
	_recenter_t = 0.0


## Le CameraZone si registrano qui quando il giocatore ci entra/esce.
func enter_zone(zone: Node) -> void:
	if zone not in _zones:
		_zones.append(zone)


func exit_zone(zone: Node) -> void:
	_zones.erase(zone)


func enter_side_zone(zone: SideScrollZone) -> void:
	_side = zone
	_side_y = target.global_position.y
	# Niente oggetti tra Tim e la camera da evitare: l'inquadratura è fissa.
	_arm.collision_mask = 0


func exit_side_zone(zone: SideScrollZone) -> void:
	if _side != zone:
		return
	_side = null
	_arm.collision_mask = _base_arm_mask
	if not zone.recenter_on_exit:
		_recenter_t = 0.0
		_manual_t = return_delay
		return
	_manual_t = 0.0  # la camera guidata riparte con calma
	var v: Vector3 = target.get("velocity") if target.get("velocity") != null else Vector3.ZERO
	if Vector2(v.x, v.z).length() > 1.0:
		_recenter_yaw = atan2(-v.x, -v.z)
		_recenter_t = 1.5


func is_guided() -> bool:
	return guided == 1 or (guided == 0 and Game.touch_mode)


func _process(delta: float) -> void:
	if _side:
		_side_process(delta)
		return
	var runner: Node3D = target.get("_runner")
	if runner:
		_runner_process(delta, runner)
		return
	_camera.fov = lerpf(_camera.fov, _base_fov, 1.0 - exp(-4.0 * delta))
	var look := Input.get_vector("camera_left", "camera_right", "camera_up", "camera_down")
	if look != Vector2.ZERO:
		_manual_t = 0.0
	_manual_t += delta
	_yaw -= look.x * stick_sensitivity * delta
	_pitch -= look.y * stick_sensitivity * delta
	if look != Vector2.ZERO:
		_recenter_t = 0.0
	if _recenter_t > 0.0:
		_recenter_t -= delta
		_yaw = lerp_angle(_yaw, _recenter_yaw, 1.0 - exp(-4.0 * delta))

	var distance := _base_distance
	if is_guided():
		var want_yaw := _base_yaw
		var want_pitch := deg_to_rad(guided_pitch_deg)
		var zone: Node = _zones.back() if not _zones.is_empty() else null
		if zone:
			want_yaw = deg_to_rad(zone.yaw_degrees)
			want_pitch = deg_to_rad(zone.pitch_degrees)
			if zone.distance > 0.0:
				distance = zone.distance
		var rail_dir := _rail_direction()
		if rail_dir != Vector3.ZERO:
			want_yaw = atan2(-rail_dir.x, -rail_dir.z)
		if _manual_t > return_delay:
			var k := 1.0 - exp(-return_speed * delta)
			_yaw = lerp_angle(_yaw, want_yaw, k)
			_pitch = lerpf(_pitch, want_pitch, k)
	_arm.spring_length = lerpf(_arm.spring_length, distance, 1.0 - exp(-3.0 * delta))
	_pitch = clampf(_pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))

	var goal := target.get_global_transform_interpolated().origin + Vector3.UP * height_offset
	global_position = global_position.lerp(goal, 1.0 - exp(-follow_speed * delta))
	rotation = Vector3(_pitch, _yaw, 0.0)


## Sul binario la camera guarda nel verso in cui si scivola.
func _rail_direction() -> Vector3:
	if target.get("_rail") == null:
		return Vector3.ZERO
	var v: Vector3 = target.velocity
	v.y = 0.0
	return v.normalized() if v.length() > 1.0 else Vector3.ZERO


## Sezione 2D: camera di lato, fissa; segue Tim in orizzontale e in altezza
## solo quando esce dalla fascia centrale.
func _side_process(delta: float) -> void:
	var k := 1.0 - exp(-5.0 * delta)
	_yaw = lerp_angle(_yaw, _side.camera_yaw(), k)
	_pitch = lerpf(_pitch, deg_to_rad(_side.camera_pitch_degrees), k)
	_arm.spring_length = lerpf(_arm.spring_length, _side.camera_distance, k)
	_camera.fov = lerpf(_camera.fov, _side.camera_fov, k)

	var feet := target.get_global_transform_interpolated().origin
	var band := _side.vertical_deadzone
	_side_y = clampf(_side_y, feet.y - band, feet.y + band * 0.5)
	# Atterrando si ricentra piano piano.
	if target.is_on_floor():
		_side_y = lerpf(_side_y, feet.y, 1.0 - exp(-2.0 * delta))
	var goal := feet
	goal.y = _side_y + _side.camera_height
	# Il centro sta sempre sul piano di gioco, anche mentre Tim ci rientra.
	goal -= _side.normal() * _side.depth_of(goal)
	global_position = global_position.lerp(goal, 1.0 - exp(-follow_speed * delta))
	rotation = Vector3(_pitch, _yaw, 0.0)


## Corsa sui binari: camera fissa alle spalle del carrello, un po' alta,
## centrata sul binario centrale (si vedono bene tutti e tre).
func _runner_process(delta: float, runner: Node3D) -> void:
	var k := 1.0 - exp(-6.0 * delta)
	_yaw = lerp_angle(_yaw, runner.global_rotation.y, k)
	_pitch = lerpf(_pitch, deg_to_rad(-16.0), k)
	_arm.spring_length = lerpf(_arm.spring_length, 8.5, k)
	_camera.fov = lerpf(_camera.fov, 72.0, k)
	var feet := target.get_global_transform_interpolated().origin
	var local := runner.global_transform.affine_inverse() * feet
	local.x *= 0.35
	local.y = maxf(local.y, 0.0) * 0.5
	var goal := runner.global_transform * local + Vector3.UP * 2.2
	global_position = global_position.lerp(goal, 1.0 - exp(-follow_speed * 1.5 * delta))
	rotation = Vector3(_pitch, _yaw, 0.0)
