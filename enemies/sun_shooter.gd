@tool
class_name SunShooter
extends Node3D
## "Solicchio": un piccolo sole fluttuante che sputa palle di fuoco.
## Vola seguendo la sua routine; quando il giocatore entra nel suo raggio
## d'azione si ferma ("!"), si gira verso di lui, si gonfia per caricare e
## spara. Spara solo se ti vede (non attraverso i muri). Se ti allontani
## torna alla routine. Si sconfigge saltandogli in testa o con la livella.
## Nell'editor, selezionandolo, si vedono il percorso (giallo) e il raggio (rosso).

enum State { ROUTINE, ATTACCO }

const FIREBALL := preload("res://enemies/fireball.tscn")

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
## Vola, quindi le tappe possono essere anche più in alto o più in basso.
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
@export var fly_speed := 1.5

@export_group("Raggio d'azione")
## Entro questa distanza (in orizzontale) il sole ti nota e spara (m).
@export var action_radius := 10.0:
	set(value):
		action_radius = value
		_refresh_preview()
## Dislivello massimo per notarti (m).
@export var action_height := 6.0
## Smette di attaccare oltre action_radius × questo valore.
@export var give_up_factor := 1.25

@export_group("Attacco")
@export var fire_interval := 2.2
@export var windup_time := 0.5
@export var projectile_speed := 10.0

@export_group("Aspetto")
@export var spike_count := 10

@onready var model: Node3D = $Model
@onready var spikes: Node3D = $Model/Spikes
@onready var mouth: Node3D = $Model/Mouth
@onready var muzzle: Node3D = $Model/Muzzle
@onready var hurtbox: EnemyHurtbox = $Hurtbox
@onready var body_material: StandardMaterial3D = ($Model/Body as MeshInstance3D).mesh.material

var _route := EnemyRoutine.new()
var _state := State.ROUTINE
var _timer := 1.0
var _charge := 0.0
var _time := 0.0
var _dead := false
var _preview: MeshInstance3D


func _ready() -> void:
	_build_spikes()
	if Engine.is_editor_hint():
		_refresh_preview()
		return
	add_to_group("enemies")
	_route.setup(global_transform, routine, routine_distance, custom_route, route_ping_pong, waypoint_wait)
	hurtbox.stomped.connect(_on_stomped)
	# Ogni sole ha il suo materiale (si illumina quando carica).
	body_material = body_material.duplicate()
	($Model/Body as MeshInstance3D).material_override = body_material


func _build_spikes() -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.0
	mesh.bottom_radius = 0.15
	mesh.height = 0.38
	mesh.radial_segments = 6
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.8, 0.2)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.6, 0.1)
	mat.emission_energy_multiplier = 0.8
	mesh.material = mat
	for i in spike_count:
		var angle := TAU * i / spike_count
		var spike := MeshInstance3D.new()
		spike.mesh = mesh
		spike.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spike.position = Vector3(cos(angle), sin(angle), 0.0) * 0.65
		spike.rotation.z = angle - PI * 0.5
		spikes.add_child(spike)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or _dead:
		return
	_time += delta
	model.position.y = sin(_time * 2.0) * 0.12
	spikes.rotation.z += delta * 1.2

	var player := get_tree().get_first_node_in_group("player") as Player
	var target := player.global_position + Vector3.UP * 0.8 if player else global_position
	var face_yaw := model.rotation.y

	match _state:
		State.ROUTINE:
			if _sees(player, action_radius):
				_state = State.ATTACCO
				_timer = minf(_timer, 0.6)  # primo colpo quasi subito
				EnemyRoutine.pop_icon(self, "!", 1.4, Color(1.0, 0.3, 0.15))
			elif _route.is_stationary():
				face_yaw += delta * 0.4  # di guardia: ruota piano su se stesso
			else:
				_route.tick(global_position, delta, 0.15, false)
				if not _route.is_waiting():
					var to_point := _route.target() - global_position
					global_position += to_point.limit_length(fly_speed * delta)
					if Vector2(to_point.x, to_point.z).length() > 0.05:
						face_yaw = atan2(-to_point.x, -to_point.z)
		State.ATTACCO:
			if not _sees(player, action_radius * give_up_factor) and _charge <= 0.0:
				_state = State.ROUTINE
				_route.resume_from(global_position)
				EnemyRoutine.pop_icon(self, "?", 1.4, Color(1.0, 0.9, 0.3))
			else:
				var to_player := target - global_position
				face_yaw = atan2(-to_player.x, -to_player.z)
	model.rotation.y = lerp_angle(model.rotation.y, face_yaw, 1.0 - exp(-5.0 * delta))

	_timer -= delta
	if _charge > 0.0:
		# Carica: si gonfia, si illumina e apre la bocca.
		_charge -= delta
		var k := 1.0 - _charge / windup_time
		model.scale = Vector3.ONE * (1.0 + 0.25 * k + sin(_time * 40.0) * 0.03)
		mouth.scale = Vector3(1.0, 1.0 + k, 1.0)
		body_material.emission_energy_multiplier = 0.6 + 2.0 * k
		if _charge <= 0.0:
			_fire(target)
	elif _state == State.ATTACCO and _timer <= 0.0 and _can_see(target):
		_charge = windup_time
		_timer = fire_interval
	else:
		model.scale = model.scale.lerp(Vector3.ONE, 1.0 - exp(-10.0 * delta))
		mouth.scale = mouth.scale.lerp(Vector3.ONE, 1.0 - exp(-10.0 * delta))
		body_material.emission_energy_multiplier = lerpf(body_material.emission_energy_multiplier, 0.6, 0.1)


## Il giocatore è dentro il raggio (e a un dislivello ragionevole)?
func _sees(player: Player, radius: float) -> bool:
	if player == null or player._dying:
		return false
	var d := player.global_position - global_position
	return absf(d.y) < action_height and Vector2(d.x, d.z).length() < radius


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

func _can_see(target: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(muzzle.global_position, target, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _fire(target: Vector3) -> void:
	var fireball := FIREBALL.instantiate()
	get_tree().current_scene.add_child(fireball)
	fireball.global_position = muzzle.global_position
	fireball.velocity = (target - muzzle.global_position).normalized() * projectile_speed
	fireball.shooter = self
	fireball.reset_physics_interpolation()
	model.scale = Vector3.ONE * 0.85


## Colpito con la livella (o dalla sua palla di fuoco rimandata indietro).
func hit_by_weapon(_from: Vector3) -> void:
	if _dead:
		return
	hurtbox.active = false
	_on_stomped(null)


func _on_stomped(_player: Player) -> void:
	_dead = true
	Sfx.play_at(self, Sfx.ENEMY_DEFEAT, 30.0, randf_range(0.95, 1.08))
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(model, "scale", Vector3(1.4, 0.3, 1.4), 0.08)
	tw.tween_property(model, "position:y", model.position.y - 0.6, 0.4)
	tw.parallel().tween_property(model, "scale", Vector3.ZERO, 0.4)
	tw.tween_callback(queue_free)
