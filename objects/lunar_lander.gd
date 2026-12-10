@tool
class_name LunarLander
extends Node3D
## Modulo lunare (decorazione): stadio di discesa dorato, quattro zampe,
## cabina grigia con finestrini e antenna. Le zampe poggiano a y = 0.


func _ready() -> void:
	for c in get_children():
		c.queue_free()
	var gold := BaseEnemy.mat(Color(0.85, 0.65, 0.2), 0.35, 0.7)
	var metal := BaseEnemy.mat(Color(0.75, 0.76, 0.78), 0.4, 0.6)
	var dark := BaseEnemy.mat(Color(0.15, 0.15, 0.18), 0.5)
	var glass := BaseEnemy.glow(Color(0.3, 0.6, 1.0), 0.6)
	# Stadio di discesa: ottagono dorato.
	var base := BaseEnemy.part(self, "cyl", Vector3(1.5, 1.2, 0), gold, Vector3(0, 1.8, 0))
	(base.mesh as CylinderMesh).radial_segments = 8
	BaseEnemy.part(self, "cone", Vector3(0.55, 0.6, 0), dark, Vector3(0, 0.95, 0), Vector3(180, 0, 0))
	for i in 4:
		var a := TAU * i / 4.0 + PI / 4.0
		var d := Vector3(cos(a), 0, sin(a))
		# Zampa inclinata e piede a disco.
		var leg := BaseEnemy.part(self, "cyl", Vector3(0.07, 2.2, 0), metal, d * 1.75 + Vector3.UP * 1.1)
		leg.look_at_from_position(leg.position, d * 2.4 + Vector3.UP * 0.1, Vector3.UP)
		leg.rotate_object_local(Vector3.RIGHT, PI / 2.0)
		BaseEnemy.part(self, "cyl", Vector3(0.35, 0.08, 0), metal, d * 2.4 + Vector3.UP * 0.04)
	# Cabina di risalita.
	var cab := BaseEnemy.part(self, "cyl", Vector3(1.05, 1.3, 0.85), metal, Vector3(0, 3.05, 0))
	(cab.mesh as CylinderMesh).radial_segments = 6
	BaseEnemy.part(self, "box", Vector3(0.5, 0.4, 0.1), glass, Vector3(-0.35, 3.2, 0.88), Vector3(0, 0, 0))
	BaseEnemy.part(self, "box", Vector3(0.5, 0.4, 0.1), glass, Vector3(0.35, 3.2, 0.88), Vector3(0, 0, 0))
	BaseEnemy.part(self, "box", Vector3(0.7, 0.9, 0.12), dark, Vector3(0, 2.0, 1.48))
	BaseEnemy.part(self, "cyl", Vector3(0.03, 1.0, 0), metal, Vector3(0.5, 4.1, -0.2))
	BaseEnemy.part(self, "sphere", Vector3(0.28, 0.14, 0), metal, Vector3(0.5, 4.6, -0.2), Vector3(-30, 0, 0))
	BaseEnemy.part(self, "sphere", Vector3(0.07, 0, 0), BaseEnemy.glow(Color(1, 0.2, 0.2), 3.0), Vector3(-0.6, 3.75, 0))
