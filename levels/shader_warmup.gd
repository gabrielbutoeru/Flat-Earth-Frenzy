extends Node
## "Riscaldamento" degli shader all'avvio di un livello.
## Su web/telefono (renderer Compatibility) ogni materiale compila il suo
## shader la prima volta che viene disegnato: senza questo passaggio il gioco
## scatterebbe la prima volta che compare un nemico, un proiettile, un effetto...
## Mentre la schermata di caricamento copre tutto, per qualche frame:
## - si disegna tutto il livello (anche ciò che è fuori dall'inquadratura),
## - davanti alla camera si mostra in piccolo ogni materiale del livello,
##   compresi quelli di oggetti nascosti e di ciò che compare solo dopo
##   (proiettili, scintille, monete dei blocchi...).

signal finished

## Scene che compaiono solo durante il gioco: anche i loro materiali vanno
## preparati.
const SPAWNED: Array[PackedScene] = [
	preload("res://enemies/bullet.tscn"),
	preload("res://objects/foil_hat_pickup.tscn"),
	preload("res://weapons/spirit_level.tscn"),
	preload("res://assets/kenney/platformer-kit/coin-gold.glb"),
]
const FRAMES := 6
const GRID := 8  # materiali per riga davanti alla camera

var _margins := {}  # GeometryInstance3D -> extra_cull_margin originale
var _holder: Node3D


func run(level: Node) -> void:
	await get_tree().process_frame  # la camera del giocatore è pronta
	var cam := get_viewport().get_camera_3d()
	var items := {}  # materiale -> mesh su cui mostrarlo
	_collect(level, items)
	var temp: Array[Node] = []
	for scene in SPAWNED:
		var inst := scene.instantiate()
		temp.append(inst)
		_collect(inst, items)
	# 1. Tutto il livello viene disegnato: margine di culling enorme.
	for gi: GeometryInstance3D in level.find_children("*", "GeometryInstance3D", true, false):
		_margins[gi] = gi.extra_cull_margin
		gi.extra_cull_margin = 16384.0
	# 2. Ogni materiale, in piccolo, appena davanti alla camera.
	if cam:
		_holder = Node3D.new()
		cam.add_child(_holder)
		var i := 0
		for mat: Material in items:
			var mesh: Mesh = items[mat]
			var mi := MeshInstance3D.new()
			mi.mesh = mesh
			mi.material_override = mat
			var size := maxf(mesh.get_aabb().get_longest_axis_size(), 0.001)
			mi.scale = Vector3.ONE * (0.04 / size)
			mi.position = Vector3((i % GRID - GRID * 0.5) * 0.05, (i / GRID) * 0.05 - 0.1, -0.6)
			_holder.add_child(mi)
			i += 1
	for f in FRAMES:
		await get_tree().process_frame
	# Si rimette tutto com'era.
	# (Senza tipo nel ciclo: qualche nodo può essere stato liberato nel frattempo.)
	for gi in _margins:
		if is_instance_valid(gi):
			(gi as GeometryInstance3D).extra_cull_margin = _margins[gi]
	if _holder:
		_holder.queue_free()
	for n in temp:
		n.free()
	finished.emit()
	queue_free()


func _collect(root: Node, items: Dictionary) -> void:
	var nodes := root.find_children("*", "GeometryInstance3D", true, false)
	if root is GeometryInstance3D:
		nodes.append(root)
	var fallback := BoxMesh.new()
	for node in nodes:
		var gi := node as GeometryInstance3D
		if gi.material_override:
			items[gi.material_override] = _mesh_of(gi, fallback)
		if gi is MeshInstance3D and (gi as MeshInstance3D).mesh:
			var mi := gi as MeshInstance3D
			for s in mi.mesh.get_surface_count():
				var mat := mi.get_active_material(s)
				if mat and not items.has(mat):
					items[mat] = mi.mesh
		elif gi is CPUParticles3D and (gi as CPUParticles3D).mesh:
			var pm := (gi as CPUParticles3D).mesh
			for s in pm.get_surface_count():
				var mat := pm.surface_get_material(s)
				if mat and not items.has(mat):
					items[mat] = pm


func _mesh_of(gi: GeometryInstance3D, fallback: Mesh) -> Mesh:
	if gi is MeshInstance3D and (gi as MeshInstance3D).mesh:
		return (gi as MeshInstance3D).mesh
	if gi is CPUParticles3D and (gi as CPUParticles3D).mesh:
		return (gi as CPUParticles3D).mesh
	return fallback
