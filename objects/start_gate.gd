extends Node3D
## L'arco d'ingresso rientra nel basamento appena Tim lo attraversa.
## La visuale rimane libera sulla prima rampa anche se il giocatore torna indietro.
@onready var player := get_tree().get_first_node_in_group("player") as Node3D
@onready var arch := get_child(0) as Node3D

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return
	var depth := to_local(player.global_position).z
	if depth < -0.75:
		set_process(false)
		var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(arch, "position:y", -4.8, 0.21)
		tween.tween_callback(hide)

