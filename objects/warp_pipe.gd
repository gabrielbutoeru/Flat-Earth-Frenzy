extends StaticBody3D
## Tubo: salici sopra e accucciati per infilarti dentro; esci dal tubo
## collegato ("exit_pipe"), spinto fuori verso l'alto.

## Il tubo da cui si esce (vuoto = questo tubo è solo un'uscita).
@export var exit_pipe: NodePath
## Velocità verso l'alto con cui si esce.
@export var exit_speed := 9.0

## Altezza della bocca del tubo (dove si riappare).
const TOP_HEIGHT := 1.45
const SINK_DEPTH := 1.8
const SINK_TIME := 0.5

@onready var mouth: Area3D = $Mouth

var _busy := false


func _ready() -> void:
	mouth.collision_layer = 0
	mouth.collision_mask = 2
	mouth.monitorable = false


func _physics_process(_delta: float) -> void:
	if _busy or exit_pipe.is_empty() or not Input.is_action_just_pressed("crouch"):
		return
	for body in mouth.get_overlapping_bodies():
		if body is Player and (body as Player).is_on_floor():
			_warp(body as Player)
			return


func _warp(player: Player) -> void:
	var exit := get_node(exit_pipe) as Node3D
	_busy = true
	player.set_physics_process(false)
	player.velocity = Vector3.ZERO
	# Giù nel tubo...
	var sink := Vector3(global_position.x, player.global_position.y - SINK_DEPTH, global_position.z)
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(player, "global_position", sink, SINK_TIME) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	# ...e su dall'altro.
	player.global_position = exit.global_position + Vector3.UP * TOP_HEIGHT
	player.reset_physics_interpolation()
	player.velocity = Vector3.UP * exit_speed
	player.set_physics_process(true)
	_busy = false
