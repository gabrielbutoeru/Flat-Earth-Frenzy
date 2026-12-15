extends SceneTree
## Eseguire con Godot in modalità headless per ricreare le scene modificabili.

func _initialize() -> void:
	call_deferred("bake")

func own_children(parent: Node, root: Node) -> void:
	for child in parent.get_children():
		child.owner = root
		if child.scene_file_path.is_empty():
			own_children(child, root)

func bake() -> void:
	var generator = load("res://levels/route_level.gd")
	var base = load("res://levels/level.gd")
	# Solo i percorsi generici. Le scene artigianali hanno un generatore dedicato.
	for i in [1, 3, 5, 6, 7, 8, 11]:
		var path := "res://levels/level_%02d.tscn" % i
		var previous = load(path).instantiate()
		var title: String = previous.level_title
		var next: String = previous.next_level
		previous.free()
		var root = generator.new()
		root.name = "Level%02d" % i
		root.route_number = i
		root.build_layout()
		root.set_script(base)
		root.level_title = title
		root.next_level = next
		root.time_limit = 270.0
		root.guided_route = true
		own_children(root, root)
		var packed := PackedScene.new()
		var result := packed.pack(root)
		if result == OK:
			result = ResourceSaver.save(packed, path)
		root.free()
		if result != OK:
			push_error("Unable to save %s: %s" % [path, result])
			quit(1)
			return
	print("Saved generic routes")
	quit()
