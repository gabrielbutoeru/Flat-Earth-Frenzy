class_name ChaseExtra
extends Node3D
## Comparsa della fuga dal masso (solo scena, non fa male a Tim):
## - "agente": un agente segreto (di solito su una sporgenza del fondale)
##   che, quando Tim si avvicina, alza la pistola e gli spara a tempo di
##   musica... mancandolo sempre: i colpi gli passano sopra la testa o davanti
##   e fanno scintille sul muro.
## - "lucertolone": un rettiliano già trasformato che, quando arriva Tim,
##   scappa in avanti (lungo il -Z del nodo) e al bordo del burrone si butta
##   giù urlando.
## Se il masso ("boulder") le raggiunge, le comparse vengono schiacciate.

@export_enum("agente", "lucertolone") var kind := "agente"
## Si sveglia quando Tim è più vicino di così (m).
@export var wake_distance := 11.0
@export_node_path("Node3D") var boulder: NodePath
@export_group("Agente")
## Spara ogni quanti battiti.
@export var every_beats := 2
@export var shots := 5
@export_group("Lucertolone")
@export var run_speed := 6.5
## Dopo quanti metri di corsa (lungo -Z) si butta giù.
@export var dive_after := 8.0

const AGENT := preload("res://assets/mib_agent/mib_agent.fbx")
const REPTILE := preload("res://assets/reptilian/reptilian.fbx")
const SCALE := 1.85

var _holder: Node3D
var _rig: CharacterRig
var _aim: AimArm
var _hand: BoneAttachment3D
var _pistol: Node3D
var _flash: MeshInstance3D
var _active := false
var _done := false
var _shots_left := 0
var _last_beat := -1000
var _run := 0.0
var _boulder: Node3D
var _bang: AudioStream
var _ping: AudioStream
var _home: Transform3D
var _tw: Tween


func _ready() -> void:
	add_to_group("chase_extra")
	_home = transform
	_holder = Node3D.new()
	add_child(_holder)
	var m := (AGENT if kind == "agente" else REPTILE).instantiate() as Node3D
	m.transform = Transform3D(Basis.from_scale(Vector3(-SCALE, SCALE, -SCALE)), Vector3.ZERO)
	_holder.add_child(m)
	_rig = CharacterRig.new()
	add_child(_rig)
	_rig.setup(m)
	_rig.head_tilt.arm_scale = 1.1
	_rig.head_tilt.arm_weight = 1.0
	_rig.head_tilt.arm_side_angle = deg_to_rad(12.0)
	_rig.head_tilt.elbow_bend = deg_to_rad(14.0)
	_rig.play("Idle_A", 0.0)
	_shots_left = shots
	_boulder = get_node_or_null(boulder) as Node3D
	if kind == "agente":
		_aim = AimArm.new()
		_rig.skeleton.add_child(_aim)
		_hand = BoneAttachment3D.new()
		_hand.bone_name = "RightHand"
		_rig.skeleton.add_child(_hand)
		_pistol = Node3D.new()
		_pistol.top_level = true
		add_child(_pistol)
		var black := BaseEnemy.mat(Color(0.08, 0.08, 0.1), 0.4, 0.6)
		BaseEnemy.part(_pistol, "box", Vector3(0.06, 0.1, 0.24), black, Vector3(0, 0, -0.08), Vector3.ZERO, false)
		BaseEnemy.part(_pistol, "box", Vector3(0.05, 0.12, 0.06), black, Vector3(0, -0.08, 0.02), Vector3.ZERO, false)
		_flash = BaseEnemy.part(_pistol, "sphere", Vector3(0.09, 0, 0),
			BaseEnemy.glow(Color(1.0, 0.85, 0.4), 4.0), Vector3(0, 0.01, -0.25), Vector3.ZERO, false)
		_flash.visible = false
		_bang = Sfx.noise(0.09, 20.0, 0.7, 33)
		_ping = Sfx.tone(2400.0, 0.06, -900.0, 0.2)


func _physics_process(delta: float) -> void:
	if _done:
		return
	if _crushed():
		return
	var p := get_tree().get_first_node_in_group("player") as Node3D
	if not _active:
		if p and global_position.distance_to(p.global_position) < wake_distance:
			_active = true
			EnemyRoutine.pop_icon(self, "!", 2.3, Color(1.0, 0.4, 0.2))
			if kind == "lucertolone":
				_rig.play("Running_A", 0.1, 1.3)
				Sfx.play_at(self, Sfx.tone(700.0, 0.25, 600.0, 0.25), 14.0)
		elif kind == "agente":
			_update_aim(Vector3.ZERO, delta)
		return
	if kind == "agente":
		_agent_process(p, delta)
	else:
		_lizard_process(delta)


# --- Agente ---------------------------------------------------------------------

func _agent_process(p: Node3D, delta: float) -> void:
	if p == null:
		return
	var to := p.global_position - global_position
	_holder.rotation.y = lerp_angle(_holder.rotation.y, atan2(-to.x, -to.z) - rotation.y, 1.0 - exp(-10.0 * delta))
	var target := p.global_position + Vector3.UP * 1.0
	_update_aim(target if _shots_left > 0 else Vector3.ZERO, delta)
	if _flash.visible:
		_flash.scale = _flash.scale * 0.8
		if _flash.scale.x < 0.3:
			_flash.visible = false
	var beat := int(floor(Game.rhythm_beat()))
	if _shots_left > 0 and beat != _last_beat and posmod(beat, every_beats) == 0:
		_last_beat = beat
		_fire_miss(p)


## Braccio destro teso verso il bersaglio (ZERO = pistola abbassata).
func _update_aim(target: Vector3, _delta: float) -> void:
	if _aim == null:
		return
	var sk := _rig.skeleton
	var sk_xform := sk.global_transform
	var forward := -_holder.global_basis.z
	var dir := (Vector3.DOWN * 0.85 + forward * 0.45).normalized()
	if target != Vector3.ZERO:
		var shoulder := sk_xform * sk.get_bone_global_rest(sk.find_bone("RightUpperArm")).origin
		dir = (target - shoulder).normalized()
	_aim.aim_dir = sk_xform.basis.orthonormalized().inverse() * dir
	_aim.weight = 1.0
	var up := forward if absf(dir.y) > 0.7 else Vector3.UP
	_pistol.global_transform = Transform3D(Basis.looking_at(dir, up), _hand.global_position + dir * 0.05)


## Spara mancando apposta: sopra la testa o davanti ai piedi di Tim.
func _fire_miss(p: Node3D) -> void:
	_shots_left -= 1
	var muzzle := _pistol.global_transform * Vector3(0, 0.01, -0.28)
	var vel: Vector3 = p.get("velocity") if p.get("velocity") != null else Vector3.ZERO
	var ahead := Vector3(vel.x, 0, vel.z).normalized() if Vector2(vel.x, vel.z).length() > 0.5 else Vector3.FORWARD
	var miss := p.global_position + (Vector3.UP * randf_range(2.3, 2.9) if _shots_left % 2 == 0 \
			else ahead * randf_range(2.2, 3.0) + Vector3.UP * 0.4)
	# Il colpo prosegue oltre fino al muro di fondo (o si perde lontano).
	var dir := (miss - muzzle).normalized()
	var end := muzzle + dir * 30.0
	var hit := get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(muzzle + dir * 0.5, end, 1))
	if not hit.is_empty():
		end = hit.position
	_flash.visible = true
	_flash.scale = Vector3.ONE
	Sfx.play_at(self, _bang, 22.0, randf_range(0.9, 1.1))
	_tracer(muzzle, end, not hit.is_empty())


func _tracer(from: Vector3, to: Vector3, sparks: bool) -> void:
	var t := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.05, 0.05, 0.7)
	mesh.material = BaseEnemy.glow(Color(1.0, 0.9, 0.5), 3.0)
	t.mesh = mesh
	t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t.top_level = true
	add_child(t)
	t.global_transform = Transform3D(Basis.looking_at((to - from).normalized(), Vector3.UP
		if absf((to - from).normalized().y) < 0.95 else Vector3.FORWARD), from)
	var time := from.distance_to(to) / 30.0
	var tw := t.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(t, "global_position", to, time)
	tw.tween_callback(func() -> void:
		if sparks:
			_spark(to)
		t.queue_free())


func _spark(at: Vector3) -> void:
	Sfx.play_at(self, _ping, 12.0, randf_range(0.9, 1.2))
	var s := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.15
	mesh.height = 0.3
	mesh.material = BaseEnemy.glow(Color(1.0, 0.8, 0.3), 4.0)
	s.mesh = mesh
	s.top_level = true
	add_child(s)
	s.global_position = at
	var tw := s.create_tween()
	tw.tween_property(s, "scale", Vector3.ONE * 0.05, 0.2)
	tw.tween_callback(s.queue_free)


# --- Lucertolone -------------------------------------------------------------------

func _lizard_process(delta: float) -> void:
	var step := run_speed * delta
	global_position += -global_basis.z * step
	_run += step
	if _run >= dive_after:
		_dive()


## Si butta giù nel burrone urlando, girando su se stesso.
func _dive() -> void:
	_done = true
	_rig.play("Jump_Idle", 0.1)
	Sfx.play_at(self, Sfx.tone(900.0, 0.9, -700.0, 0.3), 18.0)
	var start := global_position
	var fwd := -global_basis.z
	_tw = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	var tw := _tw
	tw.tween_method(func(k: float) -> void:
		global_position = start + fwd * (k * 3.0) + Vector3.UP * (2.2 * sin(minf(k, 0.35) / 0.35 * PI * 0.5) - 22.0 * k * k)
		_holder.rotation.x = -k * TAU * 1.5,
		0.0, 1.0, 1.4)
	tw.tween_callback(_vanish)


# --- Masso ----------------------------------------------------------------------

func _crushed() -> bool:
	if _boulder == null or not is_instance_valid(_boulder):
		return false
	var ball := _boulder.get("_ball") as Node3D
	if ball == null or not ball.visible or _boulder.get("_start_beat") == INF:
		return false
	var d := global_position - ball.global_position
	var along := d.dot(_boulder.global_basis.x.normalized())
	var r: float = _boulder.get("radius")
	if absf(along) < r * 0.8 and d.y < r * 1.2:
		_done = true
		if _pistol:
			_pistol.visible = false
		Sfx.play(Sfx.SQUASH, -2.0, 0.8)
		_tw = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		var tw := _tw
		tw.tween_property(_holder, "scale", Vector3(1.6, 0.12, 1.6), 0.06)
		tw.tween_interval(0.5)
		tw.tween_property(_holder, "scale", Vector3.ZERO, 0.15)
		tw.tween_callback(_vanish)
		return true
	return false


func _vanish() -> void:
	visible = false
	if _pistol:
		_pistol.visible = false


## Tim è ripartito dal checkpoint (il masso si è riarmato): la comparsa torna
## al suo posto per rifare la scena.
func restore() -> void:
	if _tw and _tw.is_valid():
		_tw.kill()
	transform = _home
	visible = true
	_holder.scale = Vector3.ONE
	_holder.rotation = Vector3.ZERO
	_done = false
	_active = false
	_run = 0.0
	_shots_left = shots
	_last_beat = -1000
	if _pistol:
		_pistol.visible = true
	_rig.play("Idle_A", 0.0)
