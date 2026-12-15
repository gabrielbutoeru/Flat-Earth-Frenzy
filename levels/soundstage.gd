extends Node3D
## Regia limitata al teatro di posa. Nessun movimento della camera durante i salti.
@onready var player: Node3D = $"../Player"
@onready var actor: Node3D = $TeatroB/Controfigura
@onready var anchor := actor.position
@onready var wires: Array[Node3D] = [$TeatroB/Cavo, $TeatroB/Cavo2]
var time := 0.0
var heard := false
var warned := false
var raised := [false, false]
@onready var placards: Array[Node3D] = [$TeatroA/Titolo, $TeatroA/Passaggio]

func _ready() -> void:
	var camera := player.get_node("CameraRig/SpringArm3D/Camera3D") as Camera3D
	camera.far = 84.0
	for label: Label3D in $"../Signs".find_children("*", "Label3D", true, false):
		label.visibility_range_end = 24.0
		label.visibility_range_end_margin = 1.0

func _process(delta: float) -> void:
	var z := player.global_position.z
	for i in 2:
		var up := z < (-8.0 if i == 0 else -35.0)
		if up != raised[i]:
			raised[i] = up
			var tween := create_tween().set_trans(Tween.TRANS_SINE)
			tween.tween_property(placards[i], "position:y", 6.0 if up else 0.0, 0.35)
	if not warned and z < -4.5 and z > -16.5:
		warned = true
		Game.show_message("Frusta a destra · mira all’anello", 3.2)
	if z < -97.0 or z > -35.0:
		return
	if not heard and z < -60.0:
		heard = true
		Game.show_message("«Taglia! Si vedono i fili!»", 3.3)
	time += delta
	actor.position.y = anchor.y + 0.44 * sin(time * 1.75)
	actor.rotation.z = 0.105 * cos(time * 1.75)
	for i in 2:
		var wire := wires[i]
		var side := 2.0 * i - 1.0
		var top := Vector3(-10.47, 9.43, -70.94 + side * 0.871)
		var end := actor.transform * Vector3(-side * 0.49, 1.81, -0.46)
		wire.position = (top + end) / 2.0
		wire.rotation.x = atan2(top.z - end.z, top.y - end.y)
		wire.scale.y = top.distance_to(end)

