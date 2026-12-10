class_name ArrowVolley
extends Node3D
## Raffica di frecce a scopo scenografico (non fanno male): quando Tim passa,
## dai fori nel muro di fondo partono frecce a tempo di musica che volano
## verso la telecamera (lungo il +X locale), sfiorando Tim senza colpirlo.
## Il nodo sta sulla faccia del muro; i fori sono lungo lo Z locale.

## Lunghezza del tratto di muro coi fori (m).
@export var length := 12.0
@export var every_beats := 1
## Frecce per raffica.
@export var per_volley := 3
@export var speed := 26.0
## Quanto volano prima di sparire (oltre la telecamera).
@export var travel := 24.0
## Si attiva quando Tim è entro questa distanza (lungo lo Z) dal tratto.
@export var wake_margin := 6.0

var _last := -1000
var _whoosh: AudioStream
var _wood: StandardMaterial3D
var _steel: StandardMaterial3D
var _red: StandardMaterial3D


func _ready() -> void:
	_wood = BaseEnemy.mat(Color(0.55, 0.38, 0.2), 0.8)
	_steel = BaseEnemy.mat(Color(0.75, 0.75, 0.8), 0.3, 0.8)
	_red = BaseEnemy.mat(Color(0.9, 0.2, 0.15), 0.7)
	_whoosh = Sfx.noise(0.18, 10.0, 0.35, 73)
	# Fori a teste di serpente nel muro.
	var dark := BaseEnemy.mat(Color(0.08, 0.06, 0.05), 0.9)
	var n := int(length / 1.6)
	for i in n:
		for h in [1.2, 2.6, 4.0]:
			var z := -length * 0.5 + (i + 0.5) * length / n
			BaseEnemy.part(self, "cyl", Vector3(0.12, 0.06, 0.12), dark, Vector3(0.0, h + fmod(i * 0.37, 0.5), z),
				Vector3(0, 0, 90), false)


func _physics_process(_delta: float) -> void:
	var b := int(floor(Game.rhythm_beat()))
	if b == _last:
		return
	_last = b
	if posmod(b, every_beats) != 0:
		return
	var p := get_tree().get_first_node_in_group("player") as Node3D
	if p == null:
		return
	var lp := to_local(p.global_position)
	if absf(lp.z) > length * 0.5 + wake_margin or absf(lp.x) > 12.0:
		return
	for i in per_volley:
		var z := randf_range(-length * 0.5, length * 0.5)
		# Mai addosso a Tim: le frecce lo sfiorano davanti o dietro.
		if absf(z - lp.z) < 1.3:
			z = lp.z + signf(z - lp.z + 0.01) * randf_range(1.3, 2.5)
		_shoot(Vector3(0.1, randf_range(0.8, 4.2) + lp.y, z), i * 0.06)
	Sfx.play_at(self, _whoosh, 20.0, randf_range(1.0, 1.3))


func _shoot(from: Vector3, delay: float) -> void:
	var a := Node3D.new()
	add_child(a)
	a.position = from
	a.basis = Basis.looking_at(Vector3.RIGHT, Vector3.UP).scaled(Vector3.ONE * 1.5)
	BaseEnemy.part(a, "cyl", Vector3(0.035, 0.8, 0.035), _wood, Vector3.ZERO, Vector3(90, 0, 0), false)
	BaseEnemy.part(a, "cone", Vector3(0.07, 0.18, 0), _steel, Vector3(0, 0, -0.48), Vector3(-90, 0, 0), false)
	BaseEnemy.part(a, "box", Vector3(0.18, 0.02, 0.16), _red, Vector3(0, 0, 0.36), Vector3.ZERO, false)
	BaseEnemy.part(a, "box", Vector3(0.02, 0.18, 0.16), _red, Vector3(0, 0, 0.36), Vector3.ZERO, false)
	a.visible = false
	var tw := a.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_interval(delay)
	tw.tween_callback(a.show)
	tw.tween_property(a, "position", from + Vector3(travel, randf_range(-0.6, 0.6), randf_range(-0.8, 0.8)), travel / speed)
	tw.tween_callback(a.queue_free)
