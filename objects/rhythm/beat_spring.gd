class_name BeatSpring
extends StaticBody3D
## Tamburo rimbalzante a tempo di musica: chi ci sta sopra viene sparato in
## aria sul battito (ogni "every_beats"). Tra un lancio e l'altro la pelle si
## carica (si abbassa) e l'anello si accende sempre di più, così si sente e si
## vede quando parte. Il nodo sta al centro della superficie superiore.

@export var radius := 1.6
@export var every_beats := 2
@export var beat_offset := 0
@export var launch_velocity := 18.0
@export var color := Color(0.85, 0.3, 0.2)
## Dove far atterrare chi viene lanciato (offset dal centro del tamburo, assi
## del mondo). Se impostato il lancio è automatico: la traiettoria è calcolata
## per arrivare lì, senza bisogno di dirigersi in aria.
@export var land_at := Vector3.ZERO
## Colonna di pietra sotto il tamburo (0 = niente).
@export var pillar_depth := 14.0

var _skin: Node3D
var _ring_mat: StandardMaterial3D
var _area: Area3D
var _last := -1000
var _boing: AudioStream
var _pop := 0.0


func _ready() -> void:
	var wood := BaseEnemy.mat(Color(0.45, 0.28, 0.15), 0.8)
	var stone := BaseEnemy.mat(Color(0.55, 0.49, 0.38), 0.95)
	BaseEnemy.part(self, "cyl", Vector3(radius, 0.8, radius), wood, Vector3(0, -0.45, 0))
	for i in 8:
		var a := TAU * i / 8.0
		BaseEnemy.part(self, "box", Vector3(0.08, 0.8, 0.08), BaseEnemy.mat(Color(0.9, 0.8, 0.5), 0.6),
			Vector3(cos(a) * radius, -0.45, sin(a) * radius), Vector3(0, -rad_to_deg(a), 18.0), false)
	if pillar_depth > 0.0:
		BaseEnemy.part(self, "cyl", Vector3(radius * 0.55, pillar_depth, radius * 0.55), stone,
			Vector3(0, -0.85 - pillar_depth * 0.5, 0))
	_skin = Node3D.new()
	add_child(_skin)
	BaseEnemy.part(_skin, "cyl", Vector3(radius * 0.92, 0.1, radius * 0.92), BaseEnemy.mat(color, 0.5), Vector3(0, -0.02, 0))
	BaseEnemy.part(_skin, "cyl", Vector3(radius * 0.35, 0.11, radius * 0.35),
		BaseEnemy.mat(Color(1.0, 0.92, 0.6), 0.5), Vector3(0, -0.01, 0), Vector3.ZERO, false)
	_ring_mat = BaseEnemy.glow(Color(1.0, 0.8, 0.3), 0.5)
	BaseEnemy.part(self, "torus", Vector3(radius * 0.92, radius * 1.05, 0), _ring_mat, Vector3(0, 0.0, 0), Vector3.ZERO, false)
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = 0.9
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = -0.45
	add_child(col)
	_area = Area3D.new()
	_area.collision_layer = 0
	_area.collision_mask = 2
	_area.monitorable = false
	var top := CylinderShape3D.new()
	top.radius = radius + 0.2
	top.height = 0.8
	var acol := CollisionShape3D.new()
	acol.shape = top
	acol.position.y = 0.35
	_area.add_child(acol)
	add_child(_area)
	_boing = Sfx.tone(140.0, 0.35, 260.0, 0.4)


func _physics_process(delta: float) -> void:
	var beat := Game.rhythm_beat()
	var b := int(floor(beat))
	# 0 subito dopo il lancio, quasi 1 appena prima del prossimo.
	var f := fposmod(beat - beat_offset, every_beats) / every_beats
	_pop = maxf(0.0, _pop - delta * 5.0)
	_skin.position.y = -0.16 * f * f + 0.18 * _pop
	_skin.scale = Vector3(1.0 + 0.06 * f, 1.0, 1.0 + 0.06 * f)
	_ring_mat.emission_energy_multiplier = 0.4 + 3.5 * f * f * f + 3.0 * _pop
	if b != _last:
		_last = b
		if posmod(b - beat_offset, every_beats) == 0:
			_launch()


func _launch() -> void:
	_pop = 1.0
	var launched := false
	for body in _area.get_overlapping_bodies():
		if body.has_method("bounce") and (body as CharacterBody3D).is_on_floor():
			if land_at != Vector3.ZERO and body.has_method("launch"):
				body.launch(_aimed_velocity(body))
			else:
				body.bounce(launch_velocity)
			launched = true
	Sfx.play_at(self, _boing, 16.0 if launched else 10.0, randf_range(0.95, 1.05))


## Velocità di lancio per atterrare esattamente su "land_at" (sale con la
## gravità normale, scende con quella più forte della caduta, come Tim).
func _aimed_velocity(body: Node3D) -> Vector3:
	var g: float = body.get("gravity") if body.get("gravity") != null else 34.0
	var fall_k: float = body.get("fall_gravity_multiplier") if body.get("fall_gravity_multiplier") != null else 1.0
	var target := global_position + land_at
	var v := launch_velocity
	var t_up := v / g
	var apex := v * v / (2.0 * g)
	var drop := maxf(0.2, apex - (target.y - body.global_position.y))
	var t := t_up + sqrt(2.0 * drop / (g * fall_k))
	var d := target - body.global_position
	return Vector3(d.x / t, v, d.z / t)
