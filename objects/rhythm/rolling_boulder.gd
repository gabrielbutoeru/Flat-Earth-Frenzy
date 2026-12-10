class_name RollingBoulder
extends Node3D
## Masso rotolante: quando Tim entra nell'area di partenza il masso cade dal
## soffitto alle sue spalle e, due battiti dopo, parte lungo il +X locale
## rotolando a tempo (stessi metri per ogni battito). Se raggiunge Tim lo travolge: un cuore in meno e
## si riparte dall'ultimo checkpoint. In fondo al percorso precipita.

@export var radius := 2.6
## Lunghezza del percorso (m), poi cade.
@export var path_length := 120.0
## Metri per battito (velocità).
@export var meters_per_beat := 2.7
## Area di partenza: dimensioni e posizione (locali) del varco che lo sveglia.
@export var trigger_size := Vector3(3, 6, 12)
@export var trigger_offset := Vector3(10, 3, 0)
## Altezza da cui cade (0 = è già a terra, visibile).
@export var drop_height := 14.0
## Comparse (nemici) nascoste finché il masso non si sveglia: allora saltano
## fuori dal fondale, scappano davanti al masso e vengono schiacciate. Fanno
## capire subito che bisogna correre. Non fanno male a Tim.
@export var victims: Array[NodePath] = []
## Velocità di fuga delle comparse (più lente del masso).
@export var victim_speed := 4.0

var _ball: Node3D
var _start_beat := INF
var _armed := true
var _falling := false
var _rumble: AudioStreamPlayer3D
var _trigger: Area3D
var _last_player_pos := Vector3.ZERO
var _trigger_beat := 0.0
var _victims: Array[Node3D] = []
## Posizione di arrivo (locale) di ogni comparsa e da quando corre.
var _victim_home: Array[Vector3] = []
var _victims_running := false
var _landed := false


func _ready() -> void:
	_ball = Node3D.new()
	add_child(_ball)
	var stone := BaseEnemy.mat(Color(0.58, 0.5, 0.4), 1.0)
	var s := BaseEnemy.part(_ball, "sphere", Vector3(radius, 0, 0), stone)
	(s.mesh as SphereMesh).radial_segments = 24
	(s.mesh as SphereMesh).rings = 12
	var dark := BaseEnemy.mat(Color(0.35, 0.3, 0.24), 1.0)
	for i in 6:
		var a := TAU * i / 6.0
		BaseEnemy.part(_ball, "box", Vector3(0.25, radius * 1.2, 0.2), dark,
			Vector3(cos(a), sin(a), 0) * radius * 0.92, Vector3(0, 0, rad_to_deg(a)))
	_ball.position.y = radius + drop_height
	_ball.visible = drop_height <= 0.0
	_rumble = AudioStreamPlayer3D.new()
	_rumble.stream = Sfx.noise(1.5, 0.3, 0.45, 91)
	_rumble.max_distance = 40.0
	_rumble.unit_size = 10.0
	_ball.add_child(_rumble)
	_trigger = Area3D.new()
	_trigger.collision_layer = 0
	_trigger.collision_mask = 2
	_trigger.monitorable = false
	var box := BoxShape3D.new()
	box.size = trigger_size
	var col := CollisionShape3D.new()
	col.shape = box
	_trigger.add_child(col)
	_trigger.position = trigger_offset
	add_child(_trigger)
	_trigger.body_entered.connect(_on_trigger)
	_hide_victims.call_deferred()


func _hide_victims() -> void:
	for path in victims:
		var v := get_node_or_null(path) as Node3D
		if v == null:
			continue
		_victims.append(v)
		_victim_home.append(to_local(v.global_position))
		v.visible = false
		v.process_mode = Node.PROCESS_MODE_DISABLED
		var hb := v.get_node_or_null("Hurtbox")
		if hb:
			hb.set("active", false)


## Le comparse saltano fuori dal fondale (dietro al piano) e si mettono a correre.
func _release_victims() -> void:
	var dir := global_basis.x.normalized()
	for i in _victims.size():
		var v := _victims[i]
		if not is_instance_valid(v):
			continue
		v.process_mode = Node.PROCESS_MODE_INHERIT
		v.set_physics_process(false)  # niente IA: le guida il masso
		v.visible = true
		v.global_rotation = Vector3(0, atan2(-dir.x, -dir.z), 0)
		# Il cono visivo dell'agente e simili non servono.
		for c in v.get_children():
			if c is MeshInstance3D:
				c.visible = false
		if v.has_method("show_as_reptile"):
			v.call("show_as_reptile")
		for c in v.get_children():
			if c is CharacterRig:
				(c as CharacterRig).play("Running_A", 0.1, 1.3)
		var home := _victim_home[i]
		var from := to_global(home + Vector3(0, 2.5, -4.5))
		v.global_position = from
		var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		tw.tween_interval(0.12 * i)
		tw.tween_method(func(k: float) -> void:
			v.global_position = from.lerp(to_global(home), k) + Vector3.UP * sin(k * PI) * 1.5,
			0.0, 1.0, 0.4)
		tw.tween_callback(func() -> void:
			EnemyRoutine.pop_icon(v, "!", 2.3, Color(1.0, 0.4, 0.2)))
	_victims_running = true


func _update_victims(delta: float, d: float) -> void:
	var dir := global_basis.x.normalized()
	for v in _victims:
		if not is_instance_valid(v) or v.get("_dead"):
			continue
		var lx := to_local(v.global_position).x
		if _ball.visible and lx < d + radius * 0.9 and d > 0.0:
			if v.has_method("defeat_squash"):
				v.call("defeat_squash")
			else:
				v.queue_free()
			continue
		v.global_position += dir * victim_speed * delta  # scappano


func _on_trigger(body: Node3D) -> void:
	if not _armed or not body is Player:
		return
	_armed = false
	# Cade subito e parte sul secondo battito.
	_trigger_beat = Game.rhythm_beat()
	_start_beat = floorf(_trigger_beat) + 2.0
	_landed = drop_height <= 0.0
	_ball.visible = true
	if not _victims_running:
		_release_victims()
	Game.show_message("IL MASSO! CORRI!", 1.4)


func distance_at(beat: float) -> float:
	return maxf(0.0, beat - _start_beat) * meters_per_beat


func reset() -> void:
	# Le comparse rimaste (Tim travolto prima di vederle schiacciate) spariscono.
	for v in _victims:
		if is_instance_valid(v) and not v.get("_dead"):
			v.queue_free()
	_start_beat = INF
	_armed = true
	get_tree().call_group("chase_extra", "restore")
	_falling = false
	_landed = false
	_ball.position = Vector3(0, radius + drop_height, 0)
	_ball.visible = drop_height <= 0.0
	_rumble.stop()


func _physics_process(delta: float) -> void:
	if _start_beat == INF or _falling:
		return
	var beat := Game.rhythm_beat()
	if _victims_running:
		_update_victims(delta, distance_at(beat))
	if beat < _start_beat:
		# Caduta dal soffitto.
		var k := clampf((beat - _trigger_beat) / maxf(0.01, _start_beat - _trigger_beat - 0.3), 0.0, 1.0)
		_ball.position = Vector3(0, radius + drop_height * (1.0 - k * k), 0)
		if k >= 1.0 and not _landed:
			_landed = true
			Sfx.play(Sfx.SQUASH, 4.0, 0.45)
		return
	var d := distance_at(beat)
	if d <= 0.0:
		return
	if not _rumble.playing:
		_rumble.play()
	if d >= path_length:
		_fall()
		return
	_ball.position = Vector3(d, radius, 0)
	_ball.rotation.z = -d / radius
	var p := get_tree().get_first_node_in_group("player") as Player
	if p == null:
		return
	# Tim è ricomparso al checkpoint (caduto in un buco): si ricomincia.
	var jumped := p.global_position.distance_to(_last_player_pos) > 8.0
	_last_player_pos = p.global_position
	if jumped and d > 0.5:
		reset()
		return
	var l := global_transform.affine_inverse() * (p.global_position + Vector3.UP * 0.9)
	var off := l - _ball.position
	if Vector2(off.x, off.y).length() < radius + 0.4:
		p.take_damage(_ball.global_position)
		if Game.health > 0:
			p.respawn()
		reset()


func _fall() -> void:
	_falling = true
	var tw := create_tween()
	tw.tween_property(_ball, "position", _ball.position + Vector3(radius * 1.5, -25.0, 0), 1.4) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void: _ball.visible = false; _rumble.stop())
