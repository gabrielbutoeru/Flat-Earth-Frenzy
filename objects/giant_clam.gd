@tool
class_name GiantClam
extends Node3D
## Vongola gigante con la perla (solo scenografia, senza collisioni): la
## valva di sopra si apre e si chiude piano. Il nodo è al centro della base.

@export var size := 1.0
@export var with_pearl := true

var _lid: Node3D
var _t := 0.0


func _ready() -> void:
	var k := size
	var shell := BaseEnemy.mat(Color(0.95, 0.7, 0.85), 0.35)
	var rib := BaseEnemy.mat(Color(0.85, 0.5, 0.75), 0.4)
	var inside := BaseEnemy.glow(Color(1.0, 0.85, 0.95), 0.25)
	var bottom := BaseEnemy.part(self, "sphere", Vector3(1.6 * k, 1.6 * k, 0), shell, Vector3(0, 0.35 * k, 0))
	bottom.scale = Vector3(1.0, 0.55, 0.85)
	BaseEnemy.part(self, "sphere", Vector3(1.45 * k, 0.6 * k, 0), inside, Vector3(0, 0.62 * k, 0), Vector3.ZERO, false).scale = Vector3(1, 0.5, 0.8)
	_lid = Node3D.new()
	_lid.position = Vector3(0, 0.75 * k, 1.3 * k)
	add_child(_lid)
	var top := BaseEnemy.part(_lid, "sphere", Vector3(1.6 * k, 1.6 * k, 0), shell, Vector3(0, 0, -1.3 * k))
	top.scale = Vector3(1.0, 0.45, 0.85)
	# Costole a ventaglio sulle due valve.
	for i in 7:
		var a := lerpf(-60.0, 60.0, i / 6.0)
		BaseEnemy.part(_lid, "box", Vector3(0.12 * k, 0.12 * k, 2.6 * k), rib,
			Vector3(sin(deg_to_rad(a)) * 0.7 * k, 0.6 * k, -1.3 * k), Vector3(0, a, 0), false)
		BaseEnemy.part(self, "box", Vector3(0.12 * k, 0.12 * k, 2.6 * k), rib,
			Vector3(sin(deg_to_rad(a)) * 0.7 * k, -0.15 * k, 0), Vector3(0, a, 0), false)
	if with_pearl:
		var pearl := BaseEnemy.glow(Color(1.0, 0.97, 0.92), 1.2)
		pearl.metallic = 0.3
		pearl.roughness = 0.1
		BaseEnemy.part(self, "sphere", Vector3(0.45 * k, 0.9 * k, 0), pearl, Vector3(0, 1.0 * k, -0.2 * k), Vector3.ZERO, false)
		if not Engine.is_editor_hint():
			var light := OmniLight3D.new()
			light.light_color = Color(1.0, 0.9, 0.95)
			light.light_energy = 1.2
			light.omni_range = 6.0
			light.position = Vector3(0, 1.4 * k, 0)
			add_child(light)


func _process(delta: float) -> void:
	_t += delta
	_lid.rotation.x = deg_to_rad(42.0 + 10.0 * sin(_t * 0.8))
