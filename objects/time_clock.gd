class_name TimeClock
extends Area3D
## Orologio da raccogliere: sveglia rossa con due campanelle che gira e
## ondeggia. Aggiunge "seconds" secondi al tempo del livello.

@export var seconds := 30.0

var _pivot: Node3D
var _hand_long: Node3D
var _hand_short: Node3D
var _time := 0.0
var _taken := false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	var shape := SphereShape3D.new()
	shape.radius = 0.9
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = 1.0
	add_child(col)
	_build()
	_time = global_position.x * 0.5 + global_position.z * 0.3
	body_entered.connect(_on_body_entered)


func _build() -> void:
	_pivot = Node3D.new()
	_pivot.position.y = 1.0
	add_child(_pivot)
	var red := BaseEnemy.mat(Color(0.9, 0.15, 0.12), 0.35, 0.3)
	var face := BaseEnemy.mat(Color(0.98, 0.97, 0.9), 0.6)
	var dark := BaseEnemy.mat(Color(0.12, 0.12, 0.15), 0.5)
	var gold := BaseEnemy.mat(Color(1.0, 0.8, 0.25), 0.3, 0.8)
	# Cassa (cilindro sdraiato: il quadrante guarda +Z e -Z).
	BaseEnemy.part(_pivot, "cyl", Vector3(0.55, 0.32, 0.55), red, Vector3.ZERO, Vector3(90, 0, 0))
	for sz in [-1.0, 1.0]:
		BaseEnemy.part(_pivot, "cyl", Vector3(0.47, 0.02, 0.47), face, Vector3(0, 0, 0.165 * sz), Vector3(90, 0, 0), false)
		# Tacche delle ore.
		for h in 12:
			var a := TAU * h / 12.0
			BaseEnemy.part(_pivot, "box", Vector3(0.04, 0.09 if h % 3 == 0 else 0.05, 0.01), dark,
				Vector3(sin(a) * 0.38, cos(a) * 0.38, 0.18 * sz), Vector3(0, 0, -rad_to_deg(a)), false)
	_hand_long = Node3D.new()
	_hand_short = Node3D.new()
	for h in [_hand_long, _hand_short]:
		_pivot.add_child(h)
	for sz in [-1.0, 1.0]:
		BaseEnemy.part(_hand_long, "box", Vector3(0.035, 0.34, 0.01), dark, Vector3(0, 0.15, 0.19 * sz), Vector3.ZERO, false)
		BaseEnemy.part(_hand_short, "box", Vector3(0.05, 0.22, 0.01), dark, Vector3(0, 0.09, 0.19 * sz), Vector3.ZERO, false)
	# Campanelle, martelletto e piedini.
	for sx in [-1.0, 1.0]:
		BaseEnemy.part(_pivot, "sphere", Vector3(0.2, 0.2, 0), gold, Vector3(0.3 * sx, 0.52, 0), Vector3(0, 0, -30 * sx))
		BaseEnemy.part(_pivot, "cyl", Vector3(0.04, 0.2, 0.04), gold, Vector3(0.38 * sx, -0.55, 0), Vector3(0, 0, 25 * sx))
	BaseEnemy.part(_pivot, "box", Vector3(0.06, 0.18, 0.06), gold, Vector3(0, 0.62, 0))
	BaseEnemy.part(_pivot, "box", Vector3(0.5, 0.05, 0.08), gold, Vector3(0, 0.72, 0))
	# Scritta "+30" sopra.
	var lbl := Label3D.new()
	lbl.text = "+%d" % int(seconds)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 64
	lbl.outline_size = 14
	lbl.modulate = Color(0.55, 1.0, 0.55)
	lbl.outline_modulate = Color(0.05, 0.25, 0.1)
	lbl.pixel_size = 0.01
	lbl.position.y = 1.0
	_pivot.add_child(lbl)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.5, 0.4)
	light.light_energy = 1.2
	light.omni_range = 3.0
	_pivot.add_child(light)


func _physics_process(delta: float) -> void:
	if _taken:
		return
	_time += delta
	_pivot.rotation.y += 1.8 * delta
	_pivot.position.y = 1.0 + sin(_time * 2.4) * 0.15
	# Lancette che corrono (è un orologio impaziente).
	_hand_long.rotation.z -= 6.0 * delta
	_hand_short.rotation.z -= 0.5 * delta


func _on_body_entered(body: Node3D) -> void:
	if _taken or not body is Player:
		return
	_taken = true
	Game.add_time(seconds)
	Sfx.play(Sfx.COIN, -2.0, 0.6)
	Sfx.play(Sfx.tone(2200.0, 0.35, 400.0, 0.25), -6.0)
	Game.show_message("+%d SECONDI!" % int(seconds), 1.2)
	set_deferred("monitoring", false)
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(_pivot, "scale", Vector3.ONE * 1.5, 0.12)
	tw.tween_property(_pivot, "scale", Vector3.ONE * 0.001, 0.2)
	tw.tween_callback(queue_free)
