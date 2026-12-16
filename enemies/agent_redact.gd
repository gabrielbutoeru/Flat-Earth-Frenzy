@tool
class_name AgentRedact
extends BaseEnemy
## Agent Redact: agente segreto calvo e robusto, completo nero, occhiali da
## sole e grosso naso rossastro.
## Pattuglia un percorso (un Path3D in "patrol_path", oppure la routine).
## Davanti a sé ha un cono visivo (disegnato a terra): se Tim ci entra si
## ferma 0,6 s ad aggiustarsi gli occhiali, poi carica in linea retta.
## Dopo la carica riprende fiato e torna alla pattuglia.
## Si sconfigge saltandogli in testa o con la livella.

enum State { PATTUGLIA, OCCHIALI, CARICA, FIATONE }

const MODEL := preload("res://assets/mib_agent/mib_agent.fbx")

@export_group("Pattuglia")
## Percorso da seguire (Path3D). Vuoto = si usa la routine qui sotto.
@export_node_path("Path3D") var patrol_path: NodePath
@export var routine: EnemyRoutine.Kind = EnemyRoutine.Kind.AVANTI_E_INDIETRO
@export var routine_distance := 5.0
@export var route_ping_pong := true
@export var patrol_speed := 1.8
@export_group("Vista e carica")
@export var view_distance := 8.0
## Apertura del cono visivo (gradi per parte).
@export var view_angle := 32.0
@export var notice_time := 0.6
@export var charge_speed := 10.0
@export var charge_time := 1.3
@export var recover_time := 0.9

var _route := EnemyRoutine.new()
var _state := State.PATTUGLIA
var _charge_dir := Vector3.ZERO
var _rig: CharacterRig
var _agent: Node3D
var _cone: MeshInstance3D
var _cone_mat: StandardMaterial3D
var _nose: MeshInstance3D


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	var custom: Array[Vector3] = []
	var kind := routine
	var path := get_node_or_null(patrol_path) as Path3D
	if path and path.curve and path.curve.point_count > 0:
		kind = EnemyRoutine.Kind.PERCORSO
		var inv := global_transform.affine_inverse()
		for i in path.curve.point_count:
			custom.append(inv * (path.global_transform * path.curve.get_point_position(i)))
	_route.setup(global_transform, kind, routine_distance, custom, route_ping_pong, 0.8)
	_rig = CharacterRig.new()
	_rig.name = "Rig"
	add_child(_rig)
	_rig.setup(_agent)
	var arms := _rig.head_tilt
	arms.arm_scale = 1.1
	arms.arm_weight = 1.0
	arms.arm_side_angle = deg_to_rad(12.0)
	arms.elbow_bend = deg_to_rad(14.0)
	_attach_nose.call_deferred()


func _build() -> void:
	add_body_capsule(0.4, 1.8)
	_agent = MODEL.instantiate()
	_agent.transform = Transform3D(Basis.from_scale(Vector3(-1.9, 1.9, -1.9)), Vector3.ZERO)
	model.add_child(_agent)
	_nose = part(model, "sphere", Vector3(0.075, 0.13, 0), mat(Color(0.9, 0.3, 0.25), 0.5))
	_nose.visible = false
	add_hurtbox(_capsule(0.5, 1.9), Vector3(0, 0.95, 0), 0.45)
	# Cono visivo a terra.
	_cone_mat = StandardMaterial3D.new()
	_cone_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_cone_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_cone_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cone_mat.albedo_color = Color(1.0, 0.92, 0.4, 0.09)
	_cone = MeshInstance3D.new()
	_cone.mesh = _fan_mesh(view_distance, deg_to_rad(view_angle))
	_cone.material_override = _cone_mat
	_cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cone.position.y = 0.06
	add_child(_cone)


func _capsule(r: float, h: float) -> CapsuleShape3D:
	var s := CapsuleShape3D.new()
	s.radius = r
	s.height = h
	return s


static func _fan_mesh(dist: float, half: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 12
	for i in n:
		var a0 := -half + 2.0 * half * i / n
		var a1 := -half + 2.0 * half * (i + 1) / n
		st.add_vertex(Vector3.ZERO)
		st.add_vertex(Vector3(sin(a0), 0, -cos(a0)) * dist)
		st.add_vertex(Vector3(sin(a1), 0, -cos(a1)) * dist)
	return st.commit()


## Il naso si aggancia all'osso della testa (quando lo scheletro è pronto).
func _attach_nose() -> void:
	if not is_inside_tree() or _dead: return
	var sk := _rig.skeleton
	var idx := sk.find_bone("Head")
	if idx < 0:
		return
	var att := BoneAttachment3D.new()
	att.bone_name = "Head"
	sk.add_child(att)
	var head := sk.global_transform * sk.get_bone_global_rest(idx)
	var nose_pos := head.origin + Vector3.UP * 0.26 - global_basis.z * 0.27
	_nose.reparent(att, false)
	_nose.global_position = nose_pos
	_nose.visible = true


func _physics_process(delta: float) -> void:
	_state_time += delta
	var player := get_player()
	var speed := 0.0
	var desired_yaw := _yaw
	var forward := -global_basis.z

	match _state:
		State.PATTUGLIA:
			_route.tick(global_position, delta, 0.35, true)
			if not _route.is_waiting() and not _route.is_stationary():
				desired_yaw = yaw_to(_route.target())
				speed = patrol_speed
			if _sees(player):
				_set_state(State.OCCHIALI)
				_reaction(true)
				Sfx.play_at(self, Sfx.tone(900.0, 0.12, 300.0, 0.2))
		State.OCCHIALI:
			# Si aggiusta gli occhiali guardandoti, poi parte.
			if player:
				desired_yaw = yaw_to(player.global_position)
			_rig.play("Interact", 0.15)
			if _state_time >= notice_time:
				_charge_dir = forward
				if player:
					var to := onto_plane(player.global_position) - global_position
					to.y = 0.0
					if to.length() > 0.1:
						_charge_dir = to.normalized()
				_set_state(State.CARICA)
		State.CARICA:
			desired_yaw = atan2(-_charge_dir.x, -_charge_dir.z)
			forward = _charge_dir
			speed = charge_speed if ground_ahead(_charge_dir, 0.9) else 0.0
			if _state_time >= charge_time or speed == 0.0 or (_state_time > 0.15 and is_on_wall()):
				_set_state(State.FIATONE)
				_reaction(false)
		State.FIATONE:
			if _state_time >= recover_time:
				_route.resume_from(global_position)
				_set_state(State.PATTUGLIA)

	var turn_k := 16.0 if _state == State.CARICA else turn_speed
	if _state == State.PATTUGLIA:
		# Prima si gira, poi cammina.
		speed *= clampf(1.0 - absf(angle_difference(_yaw, desired_yaw)) / 1.2, 0.0, 1.0)
	turn_towards(desired_yaw, delta, turn_k)
	if _state != State.CARICA:
		forward = -global_basis.z
	if _state == State.PATTUGLIA and speed > 0.0 and not ground_ahead(forward, 0.7):
		speed = 0.0
		_route.advance()
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	move_enemy()

	_cone.visible = _state == State.PATTUGLIA or _state == State.OCCHIALI
	_cone_mat.albedo_color = Color(1.0, 0.3, 0.2, 0.2) if _state == State.OCCHIALI \
		else Color(1.0, 0.92, 0.4, 0.09)
	if _state == State.CARICA:
		_rig.play("Running_A", 0.1, 1.4)
	elif _state == State.FIATONE:
		_rig.play("Idle_B", 0.2)
	elif _state == State.PATTUGLIA:
		if speed > 0.1:
			_rig.play("Walking_A", 0.2, speed / 1.6)
		else:
			_rig.play("Idle_A", 0.25)
	_rig.head_tilt.arm_swing = deg_to_rad(26.0) if _state == State.PATTUGLIA and speed > 0.1 else 0.0


## Tim è nel cono visivo (e non c'è un muro in mezzo)?
func _sees(player: Player) -> bool:
	if player == null:
		return false
	var d := player.global_position - global_position
	if absf(d.y) > 2.5:
		return false
	var flat := Vector3(d.x, 0, d.z)
	if flat.length() > view_distance:
		return false
	var fwd := -global_basis.z
	if flat.length() > 0.8 and fwd.angle_to(flat.normalized()) > deg_to_rad(view_angle):
		return false
	return can_see(global_position + Vector3.UP * 1.6, player.global_position + Vector3.UP * 0.9)


func _reaction(alerted: bool) -> void:
	EnemyRoutine.pop_icon(self, "!" if alerted else "?", 2.3, Color(1.0, 0.3, 0.15) if alerted else Color(1.0, 0.9, 0.3))


func _set_state(state: State) -> void:
	_state = state
	_state_time = 0.0


func _defeat() -> void:
	super()
	_cone.visible = false
