@tool
class_name WhipAnchor
extends Node3D
## Aggancio per la frusta: un anello d'oro appeso a una trave di legno (o
## a un ramo). Con Cappello e Frusta, in aria (o da terra) premendo COLPO
## vicino a un anello Tim ci lancia la frusta e oscilla appeso.
## L'anello è all'origine del nodo.

## "trave": trave di legno sopra l'anello; "ramo": ramo nodoso; "nessuno": solo l'anello.
@export_enum("trave", "ramo", "nessuno") var style := "trave":
	set(v):
		style = v
		if is_inside_tree():
			_build()

var _ring: MeshInstance3D
var _halo: MeshInstance3D
var _ring_mat: StandardMaterial3D
var _lit := false
var _t := 0.0


func _ready() -> void:
	add_to_group("whip_anchors")
	_build()


func _build() -> void:
	for c in get_children():
		c.queue_free()
	_ring_mat = BaseEnemy.mat(Color(1.0, 0.78, 0.25), 0.25, 0.9)
	_ring_mat.emission_enabled = true
	_ring_mat.emission = Color(1.0, 0.7, 0.2)
	_ring_mat.emission_energy_multiplier = 0.3
	_ring = BaseEnemy.part(self, "torus", Vector3(0.28, 0.4, 0), _ring_mat, Vector3.ZERO, Vector3(90, 0, 0))
	var metal := BaseEnemy.mat(Color(0.45, 0.42, 0.38), 0.5, 0.6)
	var wood := BaseEnemy.mat(Color(0.42, 0.27, 0.14), 0.9)
	match style:
		"trave":
			BaseEnemy.part(self, "cyl", Vector3(0.035, 0.9, 0.035), metal, Vector3(0, 0.85, 0))
			BaseEnemy.part(self, "box", Vector3(2.4, 0.35, 0.4), wood, Vector3(0, 1.4, 0))
		"ramo":
			BaseEnemy.part(self, "cyl", Vector3(0.035, 0.6, 0.035), metal, Vector3(0, 0.7, 0))
			BaseEnemy.part(self, "cyl", Vector3(0.22, 4.0, 0.14), wood, Vector3(-1.2, 1.1, 0), Vector3(0, 0, -78))
			BaseEnemy.part(self, "sphere", Vector3(0.6, 0.9, 0),
				BaseEnemy.mat(Color(0.2, 0.5, 0.18), 1.0), Vector3(0.6, 1.5, 0))
	# Alone che compare quando l'anello è a portata.
	var halo_mat := BaseEnemy.glow(Color(1.0, 0.9, 0.4), 2.5)
	halo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo_mat.albedo_color.a = 0.6
	_halo = BaseEnemy.part(self, "torus", Vector3(0.55, 0.62, 0), halo_mat, Vector3.ZERO, Vector3(90, 0, 0), false)
	_halo.visible = false


## Il giocatore lo segnala come bersaglio (true) o no.
func set_highlight(on: bool) -> void:
	if on == _lit:
		return
	_lit = on
	_halo.visible = on
	_ring_mat.emission_energy_multiplier = 2.0 if on else 0.3


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or not _lit:
		return
	_t += delta
	var s := 1.0 + 0.15 * sin(_t * 10.0)
	_halo.scale = Vector3(s, s, s)


## Effetto quando la frusta si aggancia.
func grabbed() -> void:
	var tw := create_tween()
	_ring.scale = Vector3.ONE * 1.4
	tw.tween_property(_ring, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK)
