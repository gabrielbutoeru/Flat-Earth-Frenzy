extends Node3D
## Aggiunge una collisione statica a ogni mesh contenuta in questo nodo.
## Uso: trascina i modelli .glb (blocchi, alberi...) dentro questo nodo
## e diventano automaticamente "solidi" quando parte il gioco.
## Le mesh che hanno già una collisione (es. alberi scalabili) vengono saltate.


func _ready() -> void:
	for node in find_children("*", "MeshInstance3D", true, false):
		var has_body := node.get_children().any(func(c: Node) -> bool: return c is StaticBody3D)
		if not has_body:
			(node as MeshInstance3D).create_trimesh_collision()
