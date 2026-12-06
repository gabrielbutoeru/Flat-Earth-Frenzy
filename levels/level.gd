extends Node3D
## Script base per ogni livello: conta le monete presenti e avvisa Game.


func _ready() -> void:
	Game.start_level(get_tree().get_nodes_in_group("coins").size())
