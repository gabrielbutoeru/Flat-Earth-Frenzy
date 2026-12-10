class_name BladePendulum
extends Node3D
## Lama a pendolo: appesa al nodo, oscilla nel piano XY locale e passa in
## basso esattamente sui battiti. Chi la tocca si fa male: si passa subito
## dopo che è passata, oppure abbassandosi (in basso lascia ~1,1 m di spazio).

@export var length := 4.5
@export_range(10.0, 80.0) var amplitude_degrees := 50.0
## Battiti per un'oscillazione da un lato all'altro.
@export var beats_per_swing := 4
## Distanza (m) dal centro della lama a cui colpisce il corpo di Tim.
@export var hit_radius := 0.95
## 0 o 1: con 1 parte dal lato opposto (lame vicine sfalsate).
@export var side := 0

var _arm: Node3D
var _whoosh: AudioStream
var _last_half := -1000


func _ready() -> void:
	var metal := BaseEnemy.mat(Color(0.75, 0.77, 0.8), 0.25, 0.9)
	var wood := BaseEnemy.mat(Color(0.35, 0.22, 0.12), 0.9)
	BaseEnemy.part(self, "box", Vector3(0.6, 0.4, 0.6), wood, Vector3.ZERO)
	_arm = Node3D.new()
	add_child(_arm)
	BaseEnemy.part(_arm, "cyl", Vector3(0.06, length, 0.06), BaseEnemy.mat(Color(0.3, 0.3, 0.32), 0.5, 0.7), Vector3(0, -length * 0.5, 0))
	# Mezzaluna: un disco sottile con il bordo affilato.
	var blade := BaseEnemy.part(_arm, "cyl", Vector3(1.0, 0.08, 1.0), metal, Vector3(0, -length, 0), Vector3(90, 0, 0))
	(blade.mesh as CylinderMesh).radial_segments = 24
	BaseEnemy.part(_arm, "torus", Vector3(0.92, 1.02, 0), BaseEnemy.mat(Color(0.95, 0.95, 1.0), 0.1, 1.0), Vector3(0, -length, 0), Vector3(90, 0, 0))
	_whoosh = Sfx.noise(0.3, 4.0, 0.3, 81)


func angle_at(beat: float) -> float:
	var ph := PI * beat / beats_per_swing + PI * 0.5 + side * PI
	return deg_to_rad(amplitude_degrees) * sin(ph)


func _physics_process(_delta: float) -> void:
	var beat := Game.rhythm_beat()
	_arm.rotation.z = angle_at(beat)
	var half := int(floor(beat / beats_per_swing))
	if half != _last_half:
		_last_half = half
		Sfx.play_at(self, _whoosh, 16.0, randf_range(0.9, 1.1))
	var p := get_tree().get_first_node_in_group("player") as Player
	if p == null:
		return
	var tip := _arm.global_transform * Vector3(0, -length, 0)
	var l := global_transform.affine_inverse() * p.global_position
	var lt := global_transform.affine_inverse() * tip
	# Il corpo di Tim è un segmento verticale (più basso se è abbassato).
	var height: float = p._body_shape.height if p._body_shape else 1.5
	var cy := clampf(lt.y, l.y + 0.3, l.y + height - 0.1)
	if Vector2(l.x - lt.x, cy - lt.y).length() < hit_radius and absf(l.z - lt.z) < 0.8:
		p.take_damage(tip)
