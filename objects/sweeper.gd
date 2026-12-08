extends Node3D
## Palo con una sbarra che gira all'altezza della testa: per passare
## accucciati (ci si passa sotto) o saltala. Toccarla costa un cuore e la
## sbarra ti spinge nel verso in cui sta girando.

## Velocità di rotazione della sbarra (negativa = verso opposto).
@export var degrees_per_second := 70.0

@onready var arm: Area3D = $Arm


func _ready() -> void:
	arm.collision_layer = 0
	arm.collision_mask = 2
	arm.monitorable = false


func _physics_process(delta: float) -> void:
	var speed := deg_to_rad(degrees_per_second)
	arm.rotate_y(speed * delta)
	for body in arm.get_overlapping_bodies():
		if body is Player:
			var from_center := body.global_position - global_position
			from_center.y = 0.0
			# Spinta lungo il giro della sbarra, non verso il vuoto.
			var push := Vector3.UP.cross(from_center).normalized() * signf(speed)
			(body as Player).take_damage(body.global_position - push)
