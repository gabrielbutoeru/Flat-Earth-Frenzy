extends "res://levels/auto_collision.gd"
## Terreno lunare: come auto_collision (ogni mesh diventa solida) e in più
## ricopre i blocchi Kenney di regolite grigia con i crateri.

const REGOLITH := preload("res://levels/moon_regolith.gdshader")


func _ready() -> void:
	super()
	var m := ShaderMaterial.new()
	m.shader = REGOLITH
	for node in find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).material_override = m
