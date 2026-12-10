@tool
class_name Anglerfish
extends BaseEnemy
## Rana Pescatrice degli Abissi: pesce tondo viola scuro con una bocca enorme
## piena di denti e la lanterna gialla che penzola davanti agli occhi.
## Nuota avanti e indietro lungo "patrol" (in coordinate del mondo),
## ondeggiando. Se Tim nuota vicino lo insegue piano (più lento di lui), ma
## non si allontana mai troppo da casa. Si sconfigge tuffandoglisi in testa
## (GIÙ sott'acqua) o con la livella. Il nodo è al centro del pesce.

@export var patrol := Vector3(0, 0, -6)
@export var patrol_speed := 1.6
@export var chase_speed := 3.4
@export var sight := 7.0
## Distanza massima da casa durante l'inseguimento.
@export var leash := 10.0
@export var size := 1.0

var _home := Vector3.ZERO
var _t := 0.0
var _phase := 0.0
var _jaw: Node3D
var _tail: Node3D
var _lure: Node3D
var _fins: Array[Node3D] = []


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	_home = global_position
	_phase = randf() * TAU


func _build() -> void:
	var k := size
	add_body_sphere(0.75 * k, Vector3.ZERO)
	add_hurtbox(_sphere_shape(0.95 * k), Vector3.ZERO, 0.2 * k)
	var skin := mat(Color(0.5, 0.32, 0.78), 0.45)
	var belly := mat(Color(0.78, 0.6, 0.9), 0.6)
	skin.rim_enabled = true
	skin.rim = 0.6
	var tooth := mat(Color(0.97, 0.96, 0.9), 0.3)
	var dark := mat(Color(0.08, 0.03, 0.1), 0.8)
	var eye := mat(Color(0.95, 0.95, 0.85), 0.2)
	var lamp := glow(Color(1.0, 0.85, 0.3), 3.0)
	var body := part(model, "sphere", Vector3(0.8 * k, 1.4 * k, 0), skin)
	body.scale = Vector3(1.0, 0.95, 1.15)
	part(model, "sphere", Vector3(0.62 * k, 1.0 * k, 0), belly, Vector3(0, -0.28 * k, -0.12 * k)).scale = Vector3(1, 0.7, 1.1)
	# Bocca spalancata: interno scuro e due file di denti.
	part(model, "sphere", Vector3(0.5 * k, 0.6 * k, 0), dark, Vector3(0, -0.12 * k, -0.62 * k)).scale = Vector3(1.2, 0.8, 0.5)
	_jaw = Node3D.new()
	_jaw.position = Vector3(0, -0.2 * k, -0.35 * k)
	model.add_child(_jaw)
	part(_jaw, "sphere", Vector3(0.55 * k, 0.5 * k, 0), skin, Vector3(0, -0.15 * k, -0.32 * k)).scale = Vector3(1.15, 0.55, 0.75)
	for i in 7:
		var x := (i - 3) * 0.13 * k
		var zt := -0.62 * k - 0.04 * k * (3 - absi(i - 3))
		part(model, "cone", Vector3(0.05 * k, 0.2 * k, 0), tooth, Vector3(x, 0.08 * k, zt), Vector3(180, 0, 0), false)
		part(_jaw, "cone", Vector3(0.05 * k, 0.18 * k, 0), tooth, Vector3(x, 0.02 * k, zt + 0.32 * k), Vector3.ZERO, false)
	# Occhietti cattivi in alto.
	for sx in [-1.0, 1.0]:
		part(model, "sphere", Vector3(0.14 * k, 0.28 * k, 0), eye, Vector3(0.3 * sx * k, 0.42 * k, -0.5 * k), Vector3.ZERO, false)
		part(model, "sphere", Vector3(0.07 * k, 0.14 * k, 0), dark, Vector3(0.32 * sx * k, 0.44 * k, -0.62 * k), Vector3.ZERO, false)
		# Pinne laterali.
		var fin := Node3D.new()
		fin.position = Vector3(0.72 * sx * k, -0.1 * k, 0.1 * k)
		model.add_child(fin)
		part(fin, "prism", Vector3(0.5 * k, 0.45 * k, 0.06 * k), belly, Vector3(0.2 * sx * k, 0, 0), Vector3(0, 90, -90 * sx), false)
		_fins.append(fin)
	# Pinna dorsale e coda.
	part(model, "prism", Vector3(0.08 * k, 0.4 * k, 0.6 * k), skin, Vector3(0, 0.78 * k, 0.25 * k), Vector3.ZERO, false)
	_tail = Node3D.new()
	_tail.position = Vector3(0, 0, 0.9 * k)
	model.add_child(_tail)
	part(_tail, "prism", Vector3(0.08 * k, 0.8 * k, 0.6 * k), skin, Vector3(0, 0, 0.25 * k), Vector3(90, 0, 0), false)
	# La lanterna: stelo curvo e lampadina luminosa davanti alla bocca.
	_lure = Node3D.new()
	_lure.position = Vector3(0, 0.75 * k, -0.35 * k)
	model.add_child(_lure)
	part(_lure, "cyl", Vector3(0.035 * k, 0.6 * k, 0), skin, Vector3(0, 0.25 * k, -0.08 * k), Vector3(-20, 0, 0), false)
	part(_lure, "cyl", Vector3(0.035 * k, 0.55 * k, 0), skin, Vector3(0, 0.5 * k, -0.42 * k), Vector3(-100, 0, 0), false)
	part(_lure, "sphere", Vector3(0.16 * k, 0.32 * k, 0), lamp, Vector3(0, 0.38 * k, -0.72 * k), Vector3.ZERO, false)
	if not Engine.is_editor_hint():
		var light := OmniLight3D.new()
		light.light_color = Color(1.0, 0.85, 0.4)
		light.light_energy = 1.6
		light.omni_range = 5.0
		light.position = Vector3(0, 0.38 * k, -0.72 * k)
		_lure.add_child(light)


func _sphere_shape(r: float) -> SphereShape3D:
	var s := SphereShape3D.new()
	s.radius = r
	return s


func _physics_process(delta: float) -> void:
	_t += delta
	var target := _home + patrol * (0.5 - 0.5 * cos(_t * patrol_speed / maxf(patrol.length(), 0.1) * PI + _phase))
	var speed := patrol_speed * 2.0
	var player := get_player()
	if player and player.is_swimming():
		var p := player.global_position + Vector3.UP * 0.8
		if p.distance_to(global_position) < sight and p.distance_to(_home) < leash + sight:
			target = _home + (p - _home).limit_length(leash)
			speed = chase_speed
	target.y += sin(_t * 1.3 + _phase) * 0.4
	var to := onto_plane(target) - global_position
	velocity = velocity.move_toward(to.limit_length(speed), 6.0 * delta)
	move_enemy()
	if Vector2(velocity.x, velocity.z).length() > 0.2:
		turn_towards(atan2(-velocity.x, -velocity.z), delta, 3.0)
	# Animazioni: bocca che si apre e chiude, coda e pinne che sbattono, lanterna che dondola.
	var fast := 2.0 if speed > patrol_speed * 2.0 else 1.0
	_jaw.rotation.x = 0.15 + 0.25 * (0.5 + 0.5 * sin(_t * 2.5 * fast))
	_tail.rotation.y = sin(_t * 5.0 * fast) * 0.45
	for i in _fins.size():
		_fins[i].rotation.z = sin(_t * 6.0 * fast + i * PI) * 0.4
	_lure.rotation.x = sin(_t * 1.7) * 0.15
	model.rotation.x = lerpf(model.rotation.x, clampf(velocity.y * 0.15, -0.4, 0.4), 1.0 - exp(-4.0 * delta))
