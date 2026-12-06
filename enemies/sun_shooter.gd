class_name SunShooter
extends Node3D
## "Solicchio": un piccolo sole fluttuante che sputa palle di fuoco.
## Si gira verso il giocatore, si gonfia per caricare e spara. Spara solo se
## ti vede (non attraverso i muri). Si sconfigge saltandogli in testa.

const FIREBALL := preload("res://enemies/fireball.tscn")

@export var attack_range := 18.0
@export var fire_interval := 2.2
@export var windup_time := 0.5
@export var projectile_speed := 10.0
@export var spike_count := 10

@onready var model: Node3D = $Model
@onready var spikes: Node3D = $Model/Spikes
@onready var mouth: Node3D = $Model/Mouth
@onready var muzzle: Node3D = $Model/Muzzle
@onready var hurtbox: EnemyHurtbox = $Hurtbox
@onready var body_material: StandardMaterial3D = ($Model/Body as MeshInstance3D).mesh.material

var _timer := 1.5
var _charge := 0.0
var _time := 0.0
var _dead := false


func _ready() -> void:
	add_to_group("enemies")
	_build_spikes()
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
	if _dead:
		return
	_time += delta
	model.position.y = sin(_time * 2.0) * 0.12
	spikes.rotation.z += delta * 1.2

	var player := get_tree().get_first_node_in_group("player") as Player
	if player == null:
		return
	var target := player.global_position + Vector3.UP * 0.8
	var to_player := target - global_position
	var in_range := to_player.length() < attack_range
	if in_range:
		var yaw := atan2(-to_player.x, -to_player.z)
		model.rotation.y = lerp_angle(model.rotation.y, yaw, 1.0 - exp(-5.0 * delta))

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
	elif _timer <= 0.0 and in_range and _can_see(target):
		_charge = windup_time
		_timer = fire_interval
	else:
		model.scale = model.scale.lerp(Vector3.ONE, 1.0 - exp(-10.0 * delta))
		mouth.scale = mouth.scale.lerp(Vector3.ONE, 1.0 - exp(-10.0 * delta))
		body_material.emission_energy_multiplier = lerpf(body_material.emission_energy_multiplier, 0.6, 0.1)


func _can_see(target: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(muzzle.global_position, target, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _fire(target: Vector3) -> void:
	var fireball := FIREBALL.instantiate()
	get_tree().current_scene.add_child(fireball)
	fireball.global_position = muzzle.global_position
	fireball.velocity = (target - muzzle.global_position).normalized() * projectile_speed
	fireball.reset_physics_interpolation()
	model.scale = Vector3.ONE * 0.85


func _on_stomped(_player: Player) -> void:
	_dead = true
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(model, "scale", Vector3(1.4, 0.3, 1.4), 0.08)
	tw.tween_property(model, "position:y", model.position.y - 0.6, 0.4)
	tw.parallel().tween_property(model, "scale", Vector3.ZERO, 0.4)
	tw.tween_callback(queue_free)
