@tool
class_name PigeonDrone
extends BaseEnemy
## Drone-Piccione B.A.R.: piccione robotico paffuto con un'antenna parabolica
## in testa e una lente rossa al posto di un occhio.
## Fluttua a mezz'aria (seguendo la routine) e proietta a terra un cono di luce.
## Se Tim entra nella luce suona l'allarme e scende in picchiata in diagonale
## verso di lui; a terra resta incastrato col becco per 1,5 s, poi risale.
## Si sconfigge saltandogli in testa (anche in volo) oppure con la livella
## mentre è incastrato a terra: in volo la livella lo respinge e basta.
## Il nodo sta nel punto in cui fluttua (sotto la pancia).

enum State { PATTUGLIA, ALLARME, PICCHIATA, INCASTRATO, RISALITA }

@export_group("Routine")
@export var routine: EnemyRoutine.Kind = EnemyRoutine.Kind.AVANTI_E_INDIETRO
@export var routine_distance := 5.0
@export var custom_route: Array[Vector3] = []
@export var patrol_speed := 2.2
@export_group("Luce e picchiata")
## Raggio del cerchio di luce a terra (m).
@export var light_radius := 2.0
## Più in basso di così (m sotto il drone) la luce non arriva.
@export var light_range := 14.0
@export var alarm_time := 0.6
@export var dive_speed := 14.0
@export var stuck_time := 1.5
@export var rise_speed := 5.0

var _route := EnemyRoutine.new()
var _state := State.PATTUGLIA
var _home_y := 0.0
var _dive_dir := Vector3.ZERO
var _dive_left := 0.0
var _flap := 0.0
var _push := Vector3.ZERO
var _body: Node3D
var _wings: Array[Node3D] = []
var _lens_mat: StandardMaterial3D
var _cone: MeshInstance3D
var _spot: MeshInstance3D
var _light_mat: StandardMaterial3D
var _ground := Vector3.ZERO


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	_home_y = global_position.y
	_route.setup(global_transform, routine, routine_distance, custom_route, false, 0.5)


func _build() -> void:
	add_body_sphere(0.42, Vector3(0, 0.45, 0))
	_body = Node3D.new()
	_body.position.y = 0.45
	model.add_child(_body)
	var grey := mat(Color(0.55, 0.6, 0.68), 0.35, 0.55)
	var dark := mat(Color(0.3, 0.33, 0.4), 0.4, 0.5)
	var neck := mat(Color(0.35, 0.65, 0.55), 0.3, 0.6)
	var orange := mat(Color(1.0, 0.6, 0.15), 0.5)
	var white := mat(Color(0.97, 0.97, 0.97), 0.3)
	var ink := mat(Color(0.05, 0.05, 0.08), 0.3)
	var body := part(_body, "sphere", Vector3(0.44, 0.84, 0), grey)
	body.scale = Vector3(1.0, 0.95, 1.2)
	part(_body, "torus", Vector3(0.16, 0.27, 0), neck, Vector3(0, 0.3, -0.22), Vector3(-30, 0, 0))
	var head := Node3D.new()
	head.position = Vector3(0, 0.42, -0.3)
	_body.add_child(head)
	part(head, "sphere", Vector3(0.25, 0, 0), grey)
	part(head, "cone", Vector3(0.07, 0.22, 0), orange, Vector3(0, -0.04, -0.3), Vector3(-90, 0, 0))
	# Occhio vero (sinistro) e lente rossa (destro).
	part(head, "sphere", Vector3(0.07, 0, 0), white, Vector3(-0.13, 0.06, -0.19))
	part(head, "sphere", Vector3(0.035, 0, 0), ink, Vector3(-0.14, 0.07, -0.25))
	_lens_mat = glow(Color(1.0, 0.12, 0.08), 2.5)
	part(head, "cyl", Vector3(0.09, 0.06, 0), dark, Vector3(0.13, 0.06, -0.2), Vector3(-90, 0, 0))
	part(head, "sphere", Vector3(0.07, 0.08, 0), _lens_mat, Vector3(0.13, 0.06, -0.24))
	# Antenna parabolica.
	part(head, "cyl", Vector3(0.018, 0.2, 0), dark, Vector3(0, 0.3, 0))
	part(head, "cyl", Vector3(0.05, 0.07, 0.17), white, Vector3(0, 0.42, 0), Vector3(-25, 0, 0))
	part(head, "sphere", Vector3(0.025, 0, 0), _lens_mat, Vector3(0, 0.44, -0.03))
	# Ali e coda.
	for sx in [-1.0, 1.0]:
		var pivot := Node3D.new()
		pivot.position = Vector3(0.36 * sx, 0.1, 0.05)
		_body.add_child(pivot)
		var w := part(pivot, "sphere", Vector3(0.32, 0, 0), dark, Vector3(0.22 * sx, 0, 0.08))
		w.scale = Vector3(1.0, 0.22, 0.75)
		_wings.append(pivot)
	part(_body, "box", Vector3(0.4, 0.06, 0.36), dark, Vector3(0, 0.05, 0.55), Vector3(20, 0, 0))
	for sx in [-1.0, 1.0]:
		part(_body, "cyl", Vector3(0.025, 0.2, 0), orange, Vector3(0.12 * sx, -0.45, 0))

	add_hurtbox(_sphere(0.6), Vector3(0, 0.5, 0), 0.05)

	# Cono di luce e cerchio a terra.
	_light_mat = StandardMaterial3D.new()
	_light_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_light_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_light_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_light_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_light_mat.albedo_color = Color(1.0, 0.9, 0.45, 0.16)
	var cm := CylinderMesh.new()
	cm.top_radius = 0.06
	cm.bottom_radius = 1.0
	cm.height = 1.0
	cm.cap_top = false
	cm.cap_bottom = false
	cm.radial_segments = 20
	cm.material = _light_mat
	_cone = MeshInstance3D.new()
	_cone.mesh = cm
	_cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cone.top_level = true
	add_child(_cone)
	var disc := CylinderMesh.new()
	disc.top_radius = 1.0
	disc.bottom_radius = 1.0
	disc.height = 0.02
	disc.radial_segments = 24
	disc.material = _light_mat
	_spot = MeshInstance3D.new()
	_spot.mesh = disc
	_spot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_spot.top_level = true
	add_child(_spot)


func _sphere(r: float) -> SphereShape3D:
	var s := SphereShape3D.new()
	s.radius = r
	return s


func _physics_process(delta: float) -> void:
	_state_time += delta
	var player := get_player()
	_flap += delta * (30.0 if _state != State.INCASTRATO else 0.0)
	_push = _push.move_toward(Vector3.ZERO, 12.0 * delta)
	var desired_yaw := _yaw
	var pitch := 0.0
	velocity = Vector3.ZERO

	match _state:
		State.PATTUGLIA:
			_route.tick(global_position, delta, 0.3, true)
			if not _route.is_waiting() and not _route.is_stationary():
				var to := _route.target() - global_position
				to.y = 0.0
				desired_yaw = yaw_to(_route.target())
				velocity = to.normalized() * patrol_speed if to.length() > 0.05 else Vector3.ZERO
			velocity.y = (_home_y + sin(_state_time * 2.0) * 0.15 - global_position.y) * 4.0
			if _in_light(player):
				_set_state(State.ALLARME)
				EnemyRoutine.pop_icon(self, "!", 1.5, Color(1.0, 0.25, 0.15))
		State.ALLARME:
			if player:
				desired_yaw = yaw_to(player.global_position)
			var blink := fmod(_state_time, 0.16) < 0.08
			_light_mat.albedo_color = Color(1.0, 0.2, 0.15, 0.3 if blink else 0.12)
			if int(_state_time / 0.16) != int((_state_time - delta) / 0.16) and blink:
				Sfx.play_at(self, Sfx.tone(1250.0, 0.08, 0.0, 0.22))
			if _state_time >= alarm_time:
				var target := player.global_position if player else _ground
				_dive_dir = (onto_plane(target) + Vector3.UP * 0.1 - global_position).normalized()
				_dive_left = global_position.distance_to(target) * 1.6 + 2.0
				_set_state(State.PICCHIATA)
		State.PICCHIATA:
			velocity = _dive_dir * dive_speed
			_dive_left -= dive_speed * delta
			pitch = -55.0
			if is_on_floor() or is_on_wall() or _dive_left <= 0.0:
				if is_on_floor() or is_on_wall():
					_get_stuck()
				else:
					_set_state(State.RISALITA)
		State.INCASTRATO:
			pitch = -70.0
			model.rotation.z = sin(_state_time * 18.0) * 0.12
			if _state_time >= stuck_time:
				hurtbox.harmful = true
				model.rotation.z = 0.0
				_set_state(State.RISALITA)
		State.RISALITA:
			velocity.y = rise_speed
			if global_position.y >= _home_y:
				_route.resume_from(global_position)
				_set_state(State.PATTUGLIA)

	if _state != State.ALLARME:
		_light_mat.albedo_color = Color(1.0, 0.9, 0.45, 0.16)
	_update_light(_state == State.PATTUGLIA or _state == State.ALLARME)
	turn_towards(desired_yaw, delta)
	model.rotation.x = lerp_angle(model.rotation.x, deg_to_rad(pitch), 1.0 - exp(-12.0 * delta))
	for i in _wings.size():
		_wings[i].rotation.z = sin(_flap) * 0.6 * (1.0 if i == 0 else -1.0)
	_body.position.y = 0.45 + (sin(_flap * 0.5) * 0.03 if _state == State.PATTUGLIA else 0.0)
	velocity += _push
	move_enemy()


func _set_state(state: State) -> void:
	_state = state
	_state_time = 0.0


func _get_stuck() -> void:
	_set_state(State.INCASTRATO)
	hurtbox.harmful = false
	Sfx.play_at(self, Sfx.noise(0.2, 10.0, 0.45))
	EnemyRoutine.pop_icon(self, "@", 1.2, Color(1.0, 0.95, 0.5))


## Punto a terra sotto il drone (dove arriva la luce).
func _update_light(on: bool) -> void:
	_cone.visible = on
	_spot.visible = on
	if not on:
		return
	var from := global_position + Vector3.UP * 0.2
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * light_range, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		_cone.visible = false
		_spot.visible = false
		_ground = from + Vector3.DOWN * light_range
		return
	_ground = hit.position
	var h := from.y - _ground.y
	_cone.global_transform = Transform3D(Basis.from_scale(Vector3(light_radius, h, light_radius)),
		from + Vector3.DOWN * h * 0.5)
	_spot.global_transform = Transform3D(Basis.from_scale(Vector3(light_radius, 1, light_radius)),
		_ground + Vector3.UP * 0.03)


func _in_light(player: Player) -> bool:
	if player == null or not _spot.visible:
		return false
	var d := player.global_position - _ground
	return Vector2(d.x, d.z).length() < light_radius + 0.2 and d.y < 2.5 \
		and player.global_position.y < global_position.y


## Livella: in volo lo respinge soltanto, incastrato a terra lo sconfigge.
func hit_by_weapon(from: Vector3) -> void:
	if _dead:
		return
	if _state == State.INCASTRATO:
		defeat_fly(from)
		return
	var away := global_position - from
	away.y = 0.0
	_push = away.normalized() * 7.0 + Vector3.UP * 4.0
	clank(global_position + Vector3.UP * 0.5)


func _on_stomped(_player: Player) -> void:
	_cone.visible = false
	_spot.visible = false
	defeat_squash()

