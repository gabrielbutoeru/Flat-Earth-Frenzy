extends Area3D
## Trappola a spuntoni: toccarla costa un cuore e ti fa rimbalzare via.
## Non è un nemico: non si può pestare né colpire con la livella.

func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false


func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		if body is Player:
			(body as Player).take_damage(global_position)
