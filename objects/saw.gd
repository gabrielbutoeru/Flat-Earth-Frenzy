extends Area3D
## Sega circolare che corre avanti e indietro tra la posizione iniziale e
## "offset". Toccarla costa un cuore.

@export var offset := Vector3(6, 0, 0)
## Secondi per un viaggio di sola andata.
@export var duration := 2.0
## Giri al secondo della lama.
@export var spin_speed := 2.5
## Sfasamento in secondi.
@export var phase := 0.0

@onready var blade: Node3D = $Blade

var _start: Vector3
var _time := 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	_start = position
	_time = phase


func _physics_process(delta: float) -> void:
	_time += delta
	var t := (1.0 - cos(_time / duration * PI)) * 0.5
	position = _start + offset * t
	# La lama gira nel verso in cui "rotola".
	var dir := signf(sin(_time / duration * PI))
	blade.rotate_z(-TAU * spin_speed * dir * delta)
	for body in get_overlapping_bodies():
		if body is Player:
			(body as Player).take_damage(global_position)
