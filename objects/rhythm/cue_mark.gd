class_name CueMark
extends Area3D
## Il segno del ciak sul set: una X gialla per terra e la claquette. Appena
## Tim ci passa sopra la claquette batte, si sente "AZIONE!" e parte la musica
## del livello (dall'inizio): da lì il livello va a tempo con la canzone.

@export var radius := 2.2
@export var text := "CIAK! AZIONE!"
## Se > 0 il ciak scatta anche passando ovunque lungo una linea larga così
## (X locale): la musica parte appena Tim supera il punto, anche senza
## centrare la X.
@export var gate_width := 0.0

var _arm: Node3D
var _done := false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = 3.0
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = 1.5
	add_child(col)
	if gate_width > 0.0:
		var gate := BoxShape3D.new()
		gate.size = Vector3(gate_width, 6.0, 1.0)
		var gcol := CollisionShape3D.new()
		gcol.shape = gate
		gcol.position.y = 3.0
		add_child(gcol)
	_build()
	body_entered.connect(_on_body_entered)


func _build() -> void:
	var tape := BaseEnemy.mat(Color(1.0, 0.85, 0.1), 0.6)
	for a in [45.0, -45.0]:
		BaseEnemy.part(self, "box", Vector3(radius * 2.0, 0.03, 0.3), tape, Vector3(0, 0.02, 0), Vector3(0, a, 0), false)
	# Claquette su un treppiede accanto alla X.
	var black := BaseEnemy.mat(Color(0.08, 0.08, 0.09), 0.5)
	var white := BaseEnemy.mat(Color(0.95, 0.95, 0.95), 0.5)
	var metal := BaseEnemy.mat(Color(0.5, 0.5, 0.55), 0.4, 0.6)
	var stand := Node3D.new()
	stand.position = Vector3(radius + 0.8, 0, 0)
	add_child(stand)
	for i in 3:
		var a := TAU * i / 3.0
		BaseEnemy.part(stand, "cyl", Vector3(0.03, 1.6, 0.03), metal,
			Vector3(cos(a) * 0.25, 0.75, sin(a) * 0.25), Vector3(sin(a) * 10.0, 0, -cos(a) * 10.0))
	BaseEnemy.part(stand, "box", Vector3(1.1, 0.75, 0.06), black, Vector3(0, 1.85, 0))
	for i in 3:
		BaseEnemy.part(stand, "box", Vector3(1.0, 0.04, 0.07), white, Vector3(0, 1.62 + i * 0.16, 0))
	_arm = Node3D.new()
	_arm.position = Vector3(-0.55, 2.27, 0)
	_arm.rotation_degrees.z = 28.0
	stand.add_child(_arm)
	BaseEnemy.part(_arm, "box", Vector3(1.1, 0.16, 0.07), black, Vector3(0.55, 0.08, 0))
	for i in 4:
		BaseEnemy.part(_arm, "box", Vector3(0.12, 0.17, 0.075), white, Vector3(0.15 + i * 0.27, 0.08, 0), Vector3(0, 0, 30))
	var lbl := Label3D.new()
	lbl.text = "SCENA 1 · CIAK 1"
	lbl.font_size = 26
	lbl.pixel_size = 0.01
	lbl.position = Vector3(0, 1.85, 0.04)
	stand.add_child(lbl)


func _on_body_entered(body: Node3D) -> void:
	if _done or not body is Player:
		return
	_done = true
	var tw := create_tween()
	tw.tween_property(_arm, "rotation_degrees:z", 0.0, 0.08)
	Sfx.play(Sfx.noise(0.08, 30.0, 0.9, 51), 0.0, 1.2)
	Game.show_message(text, 1.6)
	var level := get_tree().current_scene
	var track: AudioStream = level.get("music") if level else null
	if track:
		Game.restart_music(track)
