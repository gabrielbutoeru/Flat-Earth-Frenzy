@tool
class_name AgentShooter
extends CharacterBody3D
## "Agente": un uomo in nero dei servizi segreti, armato di pistola.
## Con "jetpack" attivo vola (come facevano i soli): resta sospeso in aria e
## segue la routine anche in verticale; altrimenti cammina e non cade dai bordi.
## Pattuglia seguendo la sua routine; quando il giocatore entra nel suo raggio
## d'azione si ferma ("!"), si gira verso di lui, alza la pistola, prende la
## mira e spara. Spara solo se ti vede (non attraverso i muri). Le pallottole
## si possono rimandare indietro con la livella. Se ti allontani torna alla
## routine. Si sconfigge saltandogli in testa o con la livella.
## Nell'editor, selezionandolo, si vedono il percorso (giallo) e il raggio (rosso).

enum State { ROUTINE, ATTACCO }

const BULLET := preload("res://enemies/bullet.tscn")
## Distanza dello zaino dal petto, verso la schiena (m).
const JETPACK_DEPTH := 0.3

## Vola con lo zaino a reazione invece di camminare.
@export var jetpack := false
@export_group("Routine")
@export var routine: EnemyRoutine.Kind = EnemyRoutine.Kind.FERMO:
	set(value):
		routine = value
		_refresh_preview()
## Lunghezza del tratto (avanti e indietro) o raggio del giro (m).
@export var routine_distance := 3.0:
	set(value):
		routine_distance = value
		_refresh_preview()
## Tappe del percorso, relative al punto di partenza (solo per PERCORSO).
@export var custom_route: Array[Vector3] = []:
	set(value):
		custom_route = value
		_refresh_preview()
## PERCORSO: vero = avanti e indietro lungo le tappe, falso = in giro.
@export var route_ping_pong := false:
	set(value):
		route_ping_pong = value
		_refresh_preview()
@export var waypoint_wait := 0.8
@export var patrol_speed := 1.6
## Velocità in volo (solo con il jetpack).
@export var fly_speed := 1.8

@export_group("Raggio d'azione")
## Entro questa distanza (in orizzontale) l'agente ti nota e spara (m).
@export var action_radius := 10.0:
	set(value):
		action_radius = value
		_refresh_preview()
## Dislivello massimo per notarti (m).
@export var action_height := 5.0
## Smette di attaccare oltre action_radius × questo valore.
@export var give_up_factor := 1.3

@export_group("Attacco")
## Secondi tra un colpo e l'altro.
@export var fire_interval := 1.9
## Secondi di mira (braccio teso, fermo) prima di ogni colpo.
@export var windup_time := 0.45
@export var projectile_speed := 13.0
## Secondi per alzare o abbassare la pistola.
@export var aim_raise_time := 0.3

@export_group("Braccia")
## Braccia un po' più lunghe (il modello le ha molto corte).
@export var arm_scale := 1.1
## Apertura delle braccia dai fianchi (gradi).
@export var arm_side_angle := 12.0
## Piega del gomito (gradi).
@export var arm_elbow_bend := 14.0
## Oscillazione delle braccia camminando (gradi).
@export var arm_walk_swing := 26.0

@export_group("Varie")
@export var turn_speed := 6.0
@export var gravity := 30.0

@onready var model: Node3D = $Model
@onready var agent: Node3D = $Model/Agent
@onready var pistol: Node3D = $Pistol
@onready var muzzle: Node3D = $Pistol/Muzzle
@onready var flash: Node3D = $Pistol/Flash
@onready var edge_ray: RayCast3D = $EdgeRay
@onready var hurtbox: EnemyHurtbox = $Hurtbox

var _rig: CharacterRig
var _aim: AimArm
var _hand: BoneAttachment3D
var _chest: BoneAttachment3D
var _jetpack: Node3D
var _time := 0.0
var _route := EnemyRoutine.new()
var _state := State.ROUTINE
var _state_time := 0.0
var _timer := 1.0
var _charge := 0.0
var _aim_weight := 0.0
var _recoil := 0.0
var _flash_time := 0.0
var _yaw := 0.0
var _home_yaw := 0.0
var _turn_cooldown := 0.0
var _dead := false
var _preview: MeshInstance3D


func _ready() -> void:
	if Engine.is_editor_hint():
		_refresh_preview()
		return
	add_to_group("enemies")
	_yaw = rotation.y
	_home_yaw = _yaw
	_route.setup(global_transform, routine, routine_distance, custom_route, route_ping_pong, waypoint_wait)
	hurtbox.stomped.connect(_on_stomped)
	_rig = CharacterRig.new()
	_rig.name = "Rig"
	add_child(_rig)
	_rig.setup(agent)
	_aim = AimArm.new()
	_aim.name = "AimArm"
	_rig.skeleton.add_child(_aim)
	# Le animazioni KayKit, fatte per braccia lunghe, gli terrebbero le mani
	# sulla pancia: le braccia si portano lungo i fianchi (il destro poi lo
	# sposta la mira).
	var arms := _rig.head_tilt
	arms.arm_scale = arm_scale
	arms.arm_weight = 1.0
	arms.arm_side_angle = deg_to_rad(arm_side_angle)
	arms.elbow_bend = deg_to_rad(arm_elbow_bend)
	# Segue la posa finale (dopo la mira), a differenza di get_bone_global_pose.
	_hand = _bone_attachment("RightHand")
	if jetpack:
		_chest = _bone_attachment("UpperChest")
		_jetpack = _build_jetpack()
		_rig.play("Jump_Idle", 0.0)
	else:
		_rig.play("Idle_A", 0.0)
	pistol.top_level = true
	flash.visible = false


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or _dead:
		return
	var player := get_tree().get_first_node_in_group("player") as Player
	var on_floor := is_on_floor()
	_time += delta
	var target := player.global_position + Vector3.UP * 0.9 if player else global_position
	var desired_yaw := _yaw
	var speed := 0.0
	_state_time += delta

	match _state:
		State.ROUTINE:
			if _sees(player, action_radius):
				_set_state(State.ATTACCO)
				_timer = minf(_timer, 0.7)  # primo colpo quasi subito
				EnemyRoutine.pop_icon(self, "!", 2.3, Color(1.0, 0.3, 0.15))
			elif _route.is_stationary():
				# Di guardia: si guarda attorno ogni tanto.
				desired_yaw = _home_yaw + sin(_state_time * 0.6) * 0.7
			else:
				_route.tick(global_position, delta, 0.35, not jetpack)
				if not _route.is_waiting():
					desired_yaw = _yaw_to(_route.target())
					speed = fly_speed if jetpack else patrol_speed
		State.ATTACCO:
			if not _sees(player, action_radius * give_up_factor) and _charge <= 0.0:
				_set_state(State.ROUTINE)
				_route.resume_from(global_position)
				EnemyRoutine.pop_icon(self, "?", 2.3, Color(1.0, 0.9, 0.3))
			else:
				desired_yaw = _yaw_to(player.global_position)

	# Non cade dai bordi: strada sbarrata = tappa successiva.
	_turn_cooldown = maxf(_turn_cooldown - delta, 0.0)
	if not jetpack and on_floor and speed > 0.0 and (not edge_ray.is_colliding() or is_on_wall()):
		speed = 0.0
		if _turn_cooldown <= 0.0:
			_route.advance()
			_turn_cooldown = 0.6

	# Prima si gira, poi cammina.
	var turn := absf(angle_difference(_yaw, desired_yaw))
	if not jetpack:
		speed *= clampf(1.0 - turn / 1.2, 0.0, 1.0)
	_yaw = lerp_angle(_yaw, desired_yaw, 1.0 - exp(-turn_speed * delta))
	rotation.y = _yaw
	if jetpack:
		# In volo va dritto verso la tappa (anche in su e in giù) e ondeggia.
		var to_point := _route.target() - global_position if speed > 0.0 else Vector3.ZERO
		velocity = to_point.limit_length(speed * delta) / delta
		model.position.y = sin(_time * 2.2) * 0.12
		model.rotation.x = lerpf(model.rotation.x, -0.15 if speed > 0.0 else 0.0, 1.0 - exp(-4.0 * delta))
	else:
		var forward := -global_basis.z
		velocity.x = forward.x * speed
		velocity.z = forward.z * speed
		if not on_floor:
			velocity.y -= gravity * delta
	move_and_slide()

	# --- Mira e sparo -------------------------------------------------------------
	var attacking := _state == State.ATTACCO
	_aim_weight = move_toward(_aim_weight, 1.0 if attacking else 0.0, delta / aim_raise_time)
	_timer -= delta
	if _charge > 0.0:
		_charge -= delta
		if _charge <= 0.0:
			_fire(target)
	elif attacking and _timer <= 0.0 and _aim_weight >= 1.0 and turn < 0.3 and _can_see(target):
		_charge = windup_time
		_timer = fire_interval
	_recoil = move_toward(_recoil, 0.0, delta * 5.0)
	_flash_time -= delta
	flash.visible = _flash_time > 0.0

	_animate(speed, target)


func _animate(speed: float, target: Vector3) -> void:
	var arms := _rig.head_tilt
	if jetpack:
		# Gambe a penzoloni, braccia un po' aperte per tenersi in equilibrio.
		_rig.play("Jump_Idle", 0.25)
		arms.arm_swing = 0.0
		arms.arm_side_angle = deg_to_rad(arm_side_angle + 14.0)
		_update_jetpack()
	elif speed > 0.1:
		_rig.play("Walking_A", 0.2, speed / 1.6)
		arms.arm_swing = deg_to_rad(arm_walk_swing)
	else:
		_rig.play("Idle_A", 0.25)
		arms.arm_swing = 0.0

	var sk := _rig.skeleton
	var sk_xform := sk.global_transform
	var shoulder := sk_xform * sk.get_bone_global_rest(sk.find_bone("RightUpperArm")).origin
	var aim := (target - shoulder).normalized()
	# Rinculo: la canna scatta in su e torna giù.
	var side := aim.cross(Vector3.UP)
	if side.length() > 0.01:
		aim = aim.rotated(side.normalized(), _recoil * 0.45)
	# A riposo tiene la pistola bassa, puntata a terra davanti a sé; quando
	# ti vede alza il braccio teso verso di te.
	var forward := -global_basis.z
	var low := (Vector3.DOWN * 0.85 + forward * 0.45 + global_basis.x * 0.12).normalized()
	var dir := low.slerp(aim, smoothstep(0.0, 1.0, _aim_weight)).normalized()
	_aim.aim_dir = sk_xform.basis.orthonormalized().inverse() * dir
	_aim.weight = 1.0

	# La pistola sta nella mano destra e punta lungo il braccio.
	var hand := _hand.global_position
	var up := forward if absf(dir.y) > 0.7 else Vector3.UP
	pistol.global_transform = Transform3D(Basis.looking_at(dir, up), hand + dir * 0.05)


## Il giocatore è dentro il raggio (e a un dislivello ragionevole)?
func _sees(player: Player, radius: float) -> bool:
	if player == null or player._dying:
		return false
	var d := player.global_position - global_position
	return absf(d.y) < action_height and Vector2(d.x, d.z).length() < radius


func _can_see(target: Vector3) -> bool:
	var eye := global_position + Vector3.UP * 1.6
	var query := PhysicsRayQueryParameters3D.create(eye, target, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _fire(target: Vector3) -> void:
	var bullet := BULLET.instantiate()
	var scene := get_tree().current_scene
	(scene if scene else get_parent()).add_child(bullet)
	bullet.global_position = muzzle.global_position
	bullet.velocity = (target - muzzle.global_position).normalized() * projectile_speed
	bullet.shooter = self
	bullet.reset_physics_interpolation()
	_recoil = 1.0
	_flash_time = 0.07


func _bone_attachment(bone: String) -> BoneAttachment3D:
	var att := BoneAttachment3D.new()
	att.name = "Bone_" + bone
	att.bone_name = bone
	_rig.skeleton.add_child(att)
	return att


func _yaw_to(point: Vector3) -> float:
	var d := point - global_position
	if Vector2(d.x, d.z).length() < 0.05:
		return _yaw
	return atan2(-d.x, -d.z)


func _set_state(state: State) -> void:
	_state = state
	_state_time = 0.0


# --- Jetpack ------------------------------------------------------------------------

## Zaino a reazione fatto di primitive: due bombole, una piastra e due ugelli
## con le fiamme. Si costruisce dietro la schiena e la segue (vedi
## _update_jetpack), sempre dritto come il corpo.
func _build_jetpack() -> Node3D:
	var pack := Node3D.new()
	pack.name = "Jetpack"
	pack.top_level = true
	add_child(pack)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.78, 0.8, 0.84)
	metal.metallic = 0.85
	metal.roughness = 0.3
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.16, 0.17, 0.2)
	dark.metallic = 0.5
	dark.roughness = 0.5
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.85, 0.15, 0.12)
	red.roughness = 0.4

	var plate := BoxMesh.new()
	plate.size = Vector3(0.42, 0.46, 0.08)
	plate.material = dark
	_part(pack, plate, Vector3(0.0, 0.0, 0.0))
	var strap := BoxMesh.new()
	strap.size = Vector3(0.05, 0.5, 0.03)
	strap.material = dark
	for x in [-0.14, 0.14]:
		_part(pack, strap, Vector3(x, 0.02, -0.05))
	var tank := CylinderMesh.new()
	tank.top_radius = 0.11
	tank.bottom_radius = 0.11
	tank.height = 0.5
	tank.material = metal
	var cap := SphereMesh.new()
	cap.radius = 0.11
	cap.height = 0.22
	cap.material = red
	var nozzle := CylinderMesh.new()
	nozzle.top_radius = 0.06
	nozzle.bottom_radius = 0.09
	nozzle.height = 0.12
	nozzle.material = dark
	var flame_mat := StandardMaterial3D.new()
	flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flame_mat.vertex_color_use_as_albedo = true
	flame_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var flame := CylinderMesh.new()  # cono di fiamma, punta in giù
	flame.top_radius = 0.075
	flame.bottom_radius = 0.0
	flame.height = 0.4
	flame.radial_segments = 10
	flame.rings = 1
	var flame_core_mat := flame_mat.duplicate() as StandardMaterial3D
	flame_core_mat.albedo_color = Color(1.0, 0.95, 0.6, 0.95)
	flame_mat.albedo_color = Color(1.0, 0.5, 0.1, 0.7)
	var puff := SphereMesh.new()
	puff.radius = 0.07
	puff.height = 0.14
	puff.radial_segments = 6
	puff.rings = 3
	puff.material = flame_mat
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.85, 0.4, 0.9))
	ramp.set_color(1, Color(0.6, 0.6, 0.65, 0.0))
	for x in [-0.12, 0.12]:
		_part(pack, tank, Vector3(x, 0.0, 0.11))
		_part(pack, cap, Vector3(x, 0.25, 0.11))
		_part(pack, nozzle, Vector3(x, -0.31, 0.11))
		var outer := _part(pack, flame, Vector3(x, -0.57, 0.11))
		outer.material_override = flame_mat
		outer.name = "Flame"
		var inner := _part(pack, flame, Vector3(x, -0.5, 0.11))
		inner.material_override = flame_core_mat
		inner.scale = Vector3(0.55, 0.6, 0.55)
		inner.name = "FlameCore"
		var smoke := CPUParticles3D.new()
		smoke.mesh = puff
		smoke.amount = 14
		smoke.lifetime = 0.45
		smoke.local_coords = false
		smoke.direction = Vector3.DOWN
		smoke.spread = 12.0
		smoke.gravity = Vector3.ZERO
		smoke.initial_velocity_min = 2.5
		smoke.initial_velocity_max = 3.5
		smoke.scale_amount_min = 0.8
		smoke.scale_amount_max = 1.6
		smoke.color_ramp = ramp
		smoke.position = Vector3(x, -0.6, 0.11)
		pack.add_child(smoke)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.6, 0.25)
	light.light_energy = 1.2
	light.omni_range = 2.5
	light.position = Vector3(0.0, -0.7, 0.15)
	pack.add_child(light)
	return pack


func _part(parent: Node3D, mesh: Mesh, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi


func _update_jetpack() -> void:
	var back := global_basis.z  # l'agente guarda verso -Z
	var body := Basis(Vector3.UP, _yaw) * Basis(Vector3.RIGHT, model.rotation.x)
	_jetpack.global_transform = Transform3D(body, _chest.global_position + back * JETPACK_DEPTH)
	# Le fiamme tremolano.
	for c in _jetpack.get_children():
		if c.name.begins_with("Flame"):
			var k := randf_range(0.8, 1.25)
			var base := 0.55 if c.name.begins_with("FlameCore") else 1.0
			(c as Node3D).scale = Vector3(base, base * k, base)


# --- Editor -------------------------------------------------------------------------

func _refresh_preview() -> void:
	if not Engine.is_editor_hint() or not is_inside_tree():
		return
	if _preview == null:
		_preview = MeshInstance3D.new()
		_preview.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_preview)  # senza owner: non viene salvato nella scena
	_preview.mesh = EnemyRoutine.build_preview(
		EnemyRoutine.local_points(routine, routine_distance, custom_route),
		EnemyRoutine.is_loop(routine, route_ping_pong), action_radius)


# --- Sconfitta ----------------------------------------------------------------------

func _defeat() -> void:
	_dead = true
	Sfx.play_at(self, Sfx.ENEMY_DEFEAT, 30.0, randf_range(0.95, 1.08))
	hurtbox.active = false
	collision_layer = 0
	pistol.visible = false
	if _jetpack:
		_jetpack.visible = false


## Colpito con la livella (o dalla sua pallottola rimandata indietro):
## vola via girando.
func hit_by_weapon(from: Vector3) -> void:
	if _dead:
		return
	_defeat()
	var away := global_position - from
	away.y = 0.0
	away = away.normalized() if away.length() > 0.01 else global_basis.z
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
	tw.tween_property(self, "global_position", global_position + away * 4.0 + Vector3.UP * 2.5, 0.6) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(model, "rotation", Vector3(TAU * 2.0, 0.0, TAU), 0.6)
	tw.chain().tween_property(model, "scale", Vector3.ZERO, 0.15)
	tw.chain().tween_callback(queue_free)


## Pestato: si schiaccia come una frittella.
func _on_stomped(_player: Player) -> void:
	_defeat()
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(model, "scale", Vector3(1.5, 0.2, 1.5), 0.08)
	tw.tween_interval(0.4)
	tw.tween_property(model, "scale", Vector3.ZERO, 0.15)
	tw.tween_callback(queue_free)
