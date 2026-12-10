class_name DartTrap
extends Node3D
## Trappola a dardi: un blocco di pietra con tre fori che spara dardi lungo
## il suo -Z, a tempo di musica. I dardi si possono ribattere con la livella.

@export var every_beats := 2
@export var beat_offset := 0
@export var speed := 13.0
## Distanza massima del dardo (m).
@export var reach := 16.0
## Da dove escono i dardi, rispetto alla trappola (assi locali).
@export var muzzle_offset := Vector3.ZERO

var _pool: Array[EnemyShot] = []
var _last := -1000
var _hiss: AudioStream


func _ready() -> void:
	var stone := BaseEnemy.mat(Color(0.5, 0.44, 0.34), 0.95)
	var dark := BaseEnemy.mat(Color(0.1, 0.08, 0.06), 0.9)
	BaseEnemy.part(self, "box", Vector3(1.4, 1.4, 0.8), stone, Vector3(0, 0, 0.3))
	for i in 3:
		BaseEnemy.part(self, "cyl", Vector3(0.09, 0.05, 0.09), dark, Vector3((i - 1) * 0.4, 0, -0.11), Vector3(90, 0, 0), false)
	# Serpente scolpito sopra i fori.
	BaseEnemy.part(self, "torus", Vector3(0.12, 0.2, 0), BaseEnemy.mat(Color(0.3, 0.55, 0.25), 0.6), Vector3(0, 0.45, -0.11), Vector3(90, 0, 0))
	_pool = EnemyShot.make_pool(self, 4, _make_dart)
	_hiss = Sfx.noise(0.12, 15.0, 0.4, 71)


func _make_dart(shot: EnemyShot) -> Node3D:
	shot.radius = 0.18
	var v := Node3D.new()
	shot.add_child(v)
	var wood := BaseEnemy.mat(Color(0.55, 0.38, 0.2), 0.8)
	BaseEnemy.part(v, "cyl", Vector3(0.035, 0.7, 0.035), wood, Vector3.ZERO, Vector3(90, 0, 0))
	BaseEnemy.part(v, "cone", Vector3(0.07, 0.18, 0), BaseEnemy.mat(Color(0.7, 0.7, 0.75), 0.3, 0.8), Vector3(0, 0, -0.42), Vector3(-90, 0, 0))
	BaseEnemy.part(v, "box", Vector3(0.18, 0.02, 0.15), BaseEnemy.mat(Color(0.85, 0.2, 0.15), 0.7), Vector3(0, 0, 0.33))
	return v


func _physics_process(_delta: float) -> void:
	var b := int(floor(Game.rhythm_beat()))
	if b != _last and posmod(b - beat_offset, every_beats) == 0:
		_last = b
		_fire()
	elif b != _last:
		_last = b


func _fire() -> void:
	var p := get_tree().get_first_node_in_group("player") as Node3D
	if p == null or p.global_position.distance_to(to_global(muzzle_offset)) > reach + 10.0:
		return
	var shot := EnemyShot.take(_pool)
	if shot == null:
		return
	var dir := -global_basis.z.normalized()
	shot.shooter = self
	shot.fire(to_global(muzzle_offset) + dir * 0.3, dir * speed, reach / speed, 0.0, 0)
	shot.global_basis = Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.9 else Vector3.FORWARD)
	Sfx.play_at(self, _hiss, 18.0, randf_range(1.1, 1.3))
