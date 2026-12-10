extends "res://levels/auto_collision.gd"
## Terreno con un materiale proprio: come auto_collision (ogni mesh diventa
## solida) e in più ricopre i blocchi Kenney con lo shader indicato
## (pietra del tempio, regolite lunare...).

@export var shader: Shader


func _ready() -> void:
	super()
	if shader == null:
		return
	var m := ShaderMaterial.new()
	m.shader = shader
	for node in find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).material_override = m
