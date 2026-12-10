class_name SpaceVibes
extends Node3D
## Atmosfera "spazio cartoon" per i livelli spaziali, costruita al caricamento
## attorno al terreno del livello (niente collisioni: è solo scenografia):
## - cielo indaco con nebulose viola, regolite lilla;
## - grandi pianeti color caramella sullo sfondo (a strisce, a crateri, con
##   un anello di asteroidi);
## - fiumi di asteroidi viola a lastre esagonali (MultiMesh: leggeri);
## - cristalli ciano luminosi e piante aliene sui bordi delle isole;
## - un disco volante che gira attorno al livello e un razzo che passa.

const PLANET := preload("res://objects/candy_planet.gdshader")
const CYAN := Color(0.35, 0.95, 1.0)

@export_node_path("Node3D") var terrain_path: NodePath = ^"../Terrain"
@export var random_seed := 11
@export var crystal_clusters := 22
@export var alien_plants := 16
## Ritocca cielo, luce ambiente e colore della regolite.
@export var tint_world := true

var _rng := RandomNumberGenerator.new()
var _center := Vector3.ZERO
var _radius := 60.0
var _tops: Array[Vector3] = []  # angoli della superficie dei blocchi (dove decorare)
var _belts: Array[Node3D] = []
var _ufo: Node3D
var _rocket: Node3D
var _time := 0.0


func _ready() -> void:
	_rng.seed = random_seed
	_scan_terrain()
	_planets()
	_belts.append(_asteroid_ribbon(Vector3(-0.8, 0.25, -1.0), 260, 1.0))
	_belts.append(_asteroid_ribbon(Vector3(0.9, -0.1, 0.6), 200, 0.8))
	_decorate()
	_ufo = _make_ufo()
	add_child(_ufo)
	_rocket = _make_rocket()
	add_child(_rocket)
	_launch_rocket()
	if tint_world:
		_tint.call_deferred()


func _process(delta: float) -> void:
	_time += delta
	for i in _belts.size():
		_belts[i].rotate_y(delta * (0.004 + 0.003 * i))
	# Il disco volante gira largo attorno al livello, ondeggiando.
	var a := _time * 0.08
	_ufo.position = _center + Vector3(cos(a) * _radius * 0.9, 28.0 + sin(_time * 0.9) * 3.0, sin(a) * _radius * 0.9)
	_ufo.rotation = Vector3(sin(_time * 1.3) * 0.12, _time * 1.5, cos(_time * 1.1) * 0.12)


# --- Terreno ---------------------------------------------------------------------------

func _scan_terrain() -> void:
	var terrain := get_node_or_null(terrain_path) as Node3D
	if terrain == null:
		return
	var lo := Vector3.INF
	var hi := -Vector3.INF
	for mi: MeshInstance3D in terrain.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		var box := mi.global_transform * mi.mesh.get_aabb()
		lo = lo.min(box.position)
		hi = hi.max(box.end)
		# Quattro angoli della faccia superiore, un po' rientrati.
		var top := box.end.y
		for c in [Vector2(0.15, 0.15), Vector2(0.85, 0.15), Vector2(0.15, 0.85), Vector2(0.85, 0.85)]:
			_tops.append(Vector3(box.position.x + box.size.x * c.x, top, box.position.z + box.size.z * c.y))
	if lo != Vector3.INF:
		_center = (lo + hi) * 0.5
		_radius = maxf(Vector2(hi.x - lo.x, hi.z - lo.z).length() * 0.5, 40.0)


func _tint() -> void:
	var level := get_parent()
	for we: WorldEnvironment in level.find_children("*", "WorldEnvironment", true, false):
		var env := we.environment
		if env == null:
			continue
		env.ambient_light_color = Color(0.5, 0.42, 0.72)
		var sky_mat := env.sky.sky_material as ShaderMaterial if env.sky else null
		if sky_mat:
			sky_mat.set_shader_parameter("base_color", Color(0.025, 0.018, 0.075))
			sky_mat.set_shader_parameter("band_color", Color(0.12, 0.06, 0.2))
			sky_mat.set_shader_parameter("nebula_color", Color(0.2, 0.06, 0.24))
	var terrain := get_node_or_null(terrain_path)
	if terrain:
		for mi: MeshInstance3D in terrain.find_children("*", "MeshInstance3D", true, false):
			var m := mi.material_override as ShaderMaterial
			if m:
				m.set_shader_parameter("top_color", Color(0.8, 0.76, 0.9))
				m.set_shader_parameter("side_color", Color(0.46, 0.36, 0.62))
				break  # il materiale è uno solo, condiviso da tutti i blocchi


# --- Pianeti ------------------------------------------------------------------------------

func _planets() -> void:
	var far := maxf(_radius * 3.0, 220.0)
	# Gigante gassoso rosa a strisce, con un anello di asteroidi.
	var pink := _planet(Vector3(-0.75, 0.32, -0.6), far, 70.0, Color(0.98, 0.55, 0.82), Color(0.88, 0.32, 0.66), 7.0, 0.0)
	pink.rotation = Vector3(0.35, 0.0, 0.25)
	_belts.append(_ring_belt(pink, 120.0, 30.0, 160))
	# Luna rossa a crateri.
	_planet(Vector3(0.85, 0.22, -0.45), far * 0.9, 34.0, Color(0.95, 0.42, 0.5), Color(0.9, 0.35, 0.45), 2.0, 1.0,
		Color(0.78, 0.08, 0.14))
	# Pianeta viola a strisce.
	var purple := _planet(Vector3(0.45, 0.12, 0.9), far, 48.0, Color(0.62, 0.38, 0.95), Color(0.45, 0.24, 0.78), 9.0, 0.0)
	purple.rotation = Vector3(-0.4, 0.0, 0.5)
	# Pianetino azzurro lontano.
	_planet(Vector3(-0.3, 0.5, 0.85), far * 1.2, 18.0, Color(0.45, 0.8, 1.0), Color(0.3, 0.6, 0.95), 5.0, 0.4)


func _planet(dir: Vector3, dist: float, r: float, a: Color, b: Color, stripes: float, craters: float,
		crater := Color(0.6, 0.1, 0.2)) -> Node3D:
	var mi := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = r * 2.0
	mesh.radial_segments = 48
	mesh.rings = 24
	var mat := ShaderMaterial.new()
	mat.shader = PLANET
	mat.set_shader_parameter("color_a", a)
	mat.set_shader_parameter("color_b", b)
	mat.set_shader_parameter("stripes", stripes)
	mat.set_shader_parameter("stripe_amount", 0.0 if craters > 0.5 else 1.0)
	mat.set_shader_parameter("craters", craters)
	mat.set_shader_parameter("crater_color", crater)
	mat.set_shader_parameter("rim_color", a.lightened(0.3))
	mat.set_shader_parameter("glow", 0.55)
	mesh.material = mat
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 2000.0
	add_child(mi)
	mi.position = _center + dir.normalized() * dist
	return mi


# --- Asteroidi ---------------------------------------------------------------------------

func _rock_multimesh(count: int) -> MultiMeshInstance3D:
	var mesh := CylinderMesh.new()  # lastra esagonale, sfaccettata
	mesh.top_radius = 1.0
	mesh.bottom_radius = 0.85
	mesh.height = 0.7
	mesh.radial_segments = 6
	mesh.rings = 1
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.58, 0.4, 0.9)
	mat.roughness = 0.85
	mat.emission_enabled = true
	mat.emission = Color(0.32, 0.14, 0.5)
	mat.emission_energy_multiplier = 0.6
	mat.disable_fog = true
	mesh.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = count
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.extra_cull_margin = 2000.0
	return mmi


func _random_rock_basis(size: float) -> Basis:
	var b := Basis.from_euler(Vector3(_rng.randf() * TAU, _rng.randf() * TAU, _rng.randf() * TAU))
	return b * Basis.from_scale(Vector3(_rng.randf_range(1.0, 2.6), _rng.randf_range(0.6, 1.4),
		_rng.randf_range(0.8, 1.8)) * size)


## Fiume di asteroidi che attraversa il cielo, curvo, attorno al livello.
func _asteroid_ribbon(dir: Vector3, count: int, size_k: float) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = _center
	add_child(pivot)
	var mmi := _rock_multimesh(count)
	pivot.add_child(mmi)
	var axis := dir.normalized()
	var side := axis.cross(Vector3.UP).normalized()
	var dist := maxf(_radius * 1.8, 130.0)
	for i in count:
		var t := float(i) / count
		# Arco lungo il cielo, con un po' di dispersione.
		var ang := lerpf(-1.3, 1.3, t)
		var p := (axis * cos(ang) + side * sin(ang)) * dist
		p += Vector3(_rng.randf_range(-12, 12), 18.0 * sin(ang * 1.7) + _rng.randf_range(-6, 6), _rng.randf_range(-12, 12))
		var size := _rng.randf_range(0.8, 3.2) * size_k
		mmi.multimesh.set_instance_transform(i, Transform3D(_random_rock_basis(size), p))
	return pivot


## Anello di asteroidi attorno a un pianeta.
func _ring_belt(planet: Node3D, r: float, spread: float, count: int) -> Node3D:
	var pivot := Node3D.new()
	add_child(pivot)
	pivot.global_transform = planet.global_transform
	var mmi := _rock_multimesh(count)
	pivot.add_child(mmi)
	for i in count:
		var a := TAU * i / count + _rng.randf_range(-0.03, 0.03)
		var rr := r + _rng.randf_range(-spread, spread) * 0.5
		var p := Vector3(cos(a) * rr, _rng.randf_range(-3, 3), sin(a) * rr)
		mmi.multimesh.set_instance_transform(i, Transform3D(_random_rock_basis(_rng.randf_range(1.5, 4.5)), p))
	return pivot


# --- Cristalli e piante aliene -------------------------------------------------------------

func _decorate() -> void:
	if _tops.is_empty():
		return
	var used := {}
	# Niente decorazioni attorno alla partenza: coprirebbero la visuale.
	var start := Vector3.INF
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player:
		start = player.global_position
	var crystal_mat := BaseEnemy.glow(CYAN, 2.2)
	crystal_mat.albedo_color = Color(0.55, 0.95, 1.0)
	var violet_mat := BaseEnemy.glow(Color(0.75, 0.5, 1.0), 2.0)
	for i in crystal_clusters + alien_plants:
		var k := _rng.randi() % _tops.size()
		if used.has(k):
			continue
		used[k] = true
		var at := _tops[k]
		if start != Vector3.INF and Vector2(at.x - start.x, at.z - start.z).length() < 12.0:
			continue
		var node := Node3D.new()
		add_child(node)
		node.global_position = at
		node.rotation.y = _rng.randf() * TAU
		if i < crystal_clusters:
			_crystal_cluster(node, crystal_mat if _rng.randf() < 0.75 else violet_mat)
		else:
			_alien_plant(node)


func _crystal_cluster(node: Node3D, mat: Material) -> void:
	var n := _rng.randi_range(3, 5)
	for j in n:
		var h := _rng.randf_range(0.5, 1.3) * (1.4 if j == 0 else 1.0)
		var w := h * 0.22
		var c := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = w * 0.35
		mesh.bottom_radius = w
		mesh.height = h
		mesh.radial_segments = 6
		mesh.rings = 1
		mesh.material = mat
		c.mesh = mesh
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_child(c)
		var a := TAU * j / n
		var off := Vector3(cos(a), 0, sin(a)) * (0.0 if j == 0 else 0.22)
		c.position = off + Vector3(0, h * 0.45, 0)
		c.rotation = Vector3(sin(a) * 0.35, 0, -cos(a) * 0.35) if j > 0 else Vector3.ZERO
		# Punta.
		var tip := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = w * 0.35
		cone.height = w * 1.2
		cone.radial_segments = 6
		cone.rings = 1
		cone.material = mat
		tip.mesh = cone
		tip.position = Vector3(0, h * 0.5 + w * 0.6, 0)
		c.add_child(tip)


func _alien_plant(node: Node3D) -> void:
	if _rng.randf() < 0.5:
		# Stelo rosa attorcigliato con un bulbo luminoso in cima.
		var pink := BaseEnemy.mat(Color(0.95, 0.3, 0.6), 0.6)
		var segs := 6
		var h := _rng.randf_range(0.8, 1.4)
		for s in segs:
			var t := float(s) / segs
			var p := Vector3(sin(t * 5.0) * 0.18, t * h, cos(t * 5.0) * 0.18)
			BaseEnemy.part(node, "sphere", Vector3(0.16 * (1.0 - t * 0.4), 0, 0), pink, p, Vector3.ZERO, false)
		BaseEnemy.part(node, "sphere", Vector3(0.17, 0, 0), BaseEnemy.glow(Color(1.0, 0.85, 0.3), 2.5),
			Vector3(sin(5.0) * 0.18, h, cos(5.0) * 0.18), Vector3.ZERO, false)
	else:
		# Cactus alieno verde-acqua con due braccia e punte ciano.
		var green := BaseEnemy.mat(Color(0.3, 0.75, 0.5), 0.6)
		var h := _rng.randf_range(0.8, 1.25)
		BaseEnemy.part(node, "cyl", Vector3(0.17, h, 0.17), green, Vector3(0, h * 0.5, 0), Vector3.ZERO, false)
		BaseEnemy.part(node, "sphere", Vector3(0.17, 0, 0), green, Vector3(0, h, 0), Vector3.ZERO, false)
		for sx in [-1.0, 1.0]:
			var y := h * _rng.randf_range(0.4, 0.6)
			BaseEnemy.part(node, "cyl", Vector3(0.1, 0.35, 0.1), green, Vector3(sx * 0.25, y, 0), Vector3(0, 0, 90), false)
			BaseEnemy.part(node, "cyl", Vector3(0.1, 0.45, 0.1), green, Vector3(sx * 0.42, y + 0.2, 0), Vector3.ZERO, false)
			BaseEnemy.part(node, "sphere", Vector3(0.08, 0, 0), BaseEnemy.glow(CYAN, 2.5),
				Vector3(sx * 0.42, y + 0.45, 0), Vector3.ZERO, false)


# --- Disco volante e razzo ---------------------------------------------------------------

func _make_ufo() -> Node3D:
	var u := Node3D.new()
	u.scale = Vector3.ONE * 2.2
	var hull := BaseEnemy.mat(Color(0.85, 0.35, 0.75), 0.4, 0.3)
	var saucer := BaseEnemy.part(u, "sphere", Vector3(1.6, 0, 0), hull)
	saucer.scale = Vector3(1, 0.35, 1)
	var dome := BaseEnemy.part(u, "sphere", Vector3(0.7, 0, 0), BaseEnemy.glow(Color(0.5, 0.9, 1.0), 1.2), Vector3(0, 0.3, 0))
	dome.transparency = 0.3
	BaseEnemy.part(u, "cyl", Vector3(0.03, 0.6, 0.03), BaseEnemy.mat(Color(0.7, 0.7, 0.75), 0.4, 0.6), Vector3(0, 1.1, 0))
	BaseEnemy.part(u, "sphere", Vector3(0.1, 0, 0), BaseEnemy.glow(Color(1, 0.3, 0.3), 3.0), Vector3(0, 1.45, 0))
	for i in 8:
		var a := TAU * i / 8.0
		BaseEnemy.part(u, "sphere", Vector3(0.12, 0, 0), BaseEnemy.glow(Color(1.0, 0.85, 0.3), 3.0),
			Vector3(cos(a) * 1.35, -0.05, sin(a) * 1.35), Vector3.ZERO, false)
	return u


func _make_rocket() -> Node3D:
	var r := Node3D.new()
	r.scale = Vector3.ONE * 3.0
	var body := Node3D.new()  # il razzo punta lungo il suo -Z
	body.rotation_degrees.x = -90.0
	r.add_child(body)
	var white := BaseEnemy.mat(Color(0.95, 0.93, 0.9), 0.5)
	var red := BaseEnemy.mat(Color(0.92, 0.2, 0.2), 0.5)
	BaseEnemy.part(body, "cyl", Vector3(0.45, 1.6, 0.45), white, Vector3.ZERO)
	BaseEnemy.part(body, "cone", Vector3(0.45, 0.8, 0), red, Vector3(0, 1.2, 0))
	BaseEnemy.part(body, "sphere", Vector3(0.2, 0, 0), BaseEnemy.glow(Color(0.5, 0.85, 1.0), 1.2), Vector3(0, 0.35, 0.38))
	for i in 3:
		var a := TAU * i / 3.0
		BaseEnemy.part(body, "box", Vector3(0.08, 0.6, 0.45), red, Vector3(cos(a) * 0.5, -0.65, sin(a) * 0.5),
			Vector3(0, -rad_to_deg(a), 0))
	var flame := BaseEnemy.part(body, "cone", Vector3(0.3, 0.9, 0), BaseEnemy.glow(Color(1.0, 0.75, 0.25), 4.0),
		Vector3(0, -1.3, 0), Vector3(180, 0, 0), false)
	flame.name = "Fiamma"
	return r


## Il razzo attraversa il cielo lontano, poi riparte dopo un po'.
func _launch_rocket() -> void:
	var d := maxf(_radius * 1.6, 110.0)
	var a := _rng.randf() * TAU
	var from := _center + Vector3(cos(a) * d, _rng.randf_range(10, 40), sin(a) * d)
	var to := _center + Vector3(-cos(a + 0.8) * d, _rng.randf_range(30, 60), -sin(a + 0.8) * d)
	_rocket.position = from
	_rocket.look_at(to, Vector3.UP)
	var tw := _rocket.create_tween()
	tw.tween_property(_rocket, "position", to, 9.0)
	tw.tween_interval(_rng.randf_range(6.0, 12.0))
	tw.tween_callback(_launch_rocket)
