class_name UnderwaterVibes
extends Node3D
## Atmosfera "costa di Atlantide" per i livelli di mare, costruita al
## caricamento attorno al terreno (niente collisioni: è solo scenografia).
## Sopra il livello del mare: spiaggia (palme, ombrelloni, palloni, teli,
## castelli di sabbia), il mare aperto fino all'orizzonte con le pinne degli
## squali e le rovine di Atlantide che spuntano dall'acqua.
## Sotto (nelle lagune e nelle gallerie, i WaterVolume): coralli luminosi,
## alghe che ondeggiano, stelle marine, banchi di pesci, bollicine e raggi di
## luce; quando la camera va sott'acqua la nebbia diventa fitta e blu.

const SEABED := preload("res://levels/seabed.gdshader")
const SHAFT_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 color : source_color = vec4(0.5, 0.95, 0.95, 0.18);
void fragment() {
	float edge = sin(UV.x * 3.14159);
	float fade = smoothstep(1.0, 0.0, UV.y) * smoothstep(0.0, 0.25, UV.y);
	float wob = 0.75 + 0.25 * sin(TIME * 0.7 + UV.x * 6.0);
	ALBEDO = color.rgb;
	ALPHA = color.a * edge * edge * (1.0 - UV.y) * fade * wob;
}
"""
const KELP_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 color : source_color = vec3(0.2, 0.65, 0.3);
uniform float height = 4.0;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float k = clamp((VERTEX.y + height * 0.5) / height, 0.0, 1.0);
	float t = TIME * 1.2 + w.x * 0.3 + w.z * 0.2;
	VERTEX.x += sin(t + k * 2.5) * k * k * 0.6;
	VERTEX.z += cos(t * 0.8 + k * 2.0) * k * k * 0.4;
}
void fragment() {
	float k = UV.y;
	ALBEDO = mix(color * 1.3, color * 0.6, k);
	ROUGHNESS = 0.6;
}
"""

@export_node_path("Node3D") var terrain_path: NodePath = ^"../Terrain"
@export var random_seed := 12
@export var corals := 40
@export var kelp := 26
@export var fish_schools := 6
@export var light_shafts := 14
## Quota del pelo del mare (sopra: spiaggia, sotto: fondale).
@export var sea_level := 0.0
@export var beach_props := 34
## Ritocca nebbia, luce ambiente e sole.
@export var tint_world := true

var _rng := RandomNumberGenerator.new()
var _center := Vector3.ZERO
var _radius := 60.0
var _lo := Vector3.ZERO
var _hi := Vector3.ZERO
var _tops: Array[Vector3] = []
var _schools: Array[Node3D] = []
var _env: Environment
var _fog_air := 0.012
var _fog_water := 0.045
var _underwater := 0.0
var _stone: ShaderMaterial
var _fins: Array[Node3D] = []
var _time := 0.0
var _air_fog := Color(0.72, 0.86, 0.95)
var _water_fog := Color(0.04, 0.3, 0.42)


func _ready() -> void:
	_rng.seed = random_seed
	_stone = ShaderMaterial.new()
	_stone.shader = SEABED
	_stone.set_shader_parameter("top_color", Color(0.4, 0.48, 0.72))
	_stone.set_shader_parameter("caustic_strength", 0.35)
	_scan_terrain()
	_ruins()
	_decorate()
	_ocean()
	_shark_fins()
	_sea.call_deferred()
	if tint_world:
		_tint.call_deferred()


func _process(delta: float) -> void:
	_time += delta
	for i in _schools.size():
		_schools[i].rotate_y(delta * (0.25 + 0.05 * i) * (1.0 if i % 2 == 0 else -1.0))
	# Pinne di squalo che vanno su e giù lungo i fianchi del livello.
	for i in _fins.size():
		var f := _fins[i]
		var span := maxf(_hi.z - _lo.z, 40.0)
		var t := _time * 0.035 + i * 0.37
		var k := absf(fmod(t, 2.0) - 1.0)  # 0..1..0
		var z := _lo.z + span * k
		var going := 1.0 if fmod(t, 2.0) < 1.0 else -1.0
		f.position = Vector3(f.position.x + sin(_time * 0.6 + i) * delta * 1.5, sea_level, z)
		f.rotation.y = 0.0 if going > 0.0 else PI
	# Camera sott'acqua: nebbia fitta e blu; fuori, foschia leggera di mare.
	if _env:
		var cam := get_viewport().get_camera_3d()
		var under := cam != null and WaterVolume.at(get_tree(), cam.global_position) != null
		_underwater = move_toward(_underwater, 1.0 if under else 0.0, delta * 4.0)
		_env.fog_density = lerpf(_fog_air, _fog_water, _underwater)
		_env.fog_light_color = _air_fog.lerp(_water_fog, _underwater)
		_env.fog_sky_affect = lerpf(0.15, 1.0, _underwater)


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
		var top := box.end.y
		for c in [Vector2(0.15, 0.15), Vector2(0.85, 0.15), Vector2(0.15, 0.85), Vector2(0.85, 0.85)]:
			_tops.append(Vector3(box.position.x + box.size.x * c.x, top, box.position.z + box.size.z * c.y))
	if lo != Vector3.INF:
		_lo = lo
		_hi = hi
		_center = (lo + hi) * 0.5
		_radius = maxf(Vector2(hi.x - lo.x, hi.z - lo.z).length() * 0.5, 40.0)


func _tint() -> void:
	var level := get_parent()
	for we: WorldEnvironment in level.find_children("*", "WorldEnvironment", true, false):
		_env = we.environment
		if _env == null:
			continue
		_env.ambient_light_color = Color(0.7, 0.82, 0.95)
		_env.ambient_light_energy = 0.9
		_env.fog_enabled = true
		_env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
		_fog_air = 0.0045
		_env.fog_density = _fog_air
		_env.fog_light_color = _air_fog
		_env.fog_light_energy = 1.0
		_env.fog_sun_scatter = 0.1
		_env.fog_sky_affect = 0.15
		_env.fog_aerial_perspective = 0.0
		_env.volumetric_fog_enabled = false
		break
	for sun: DirectionalLight3D in level.find_children("*", "DirectionalLight3D", true, false):
		sun.light_color = Color(1.0, 0.95, 0.82)
		sun.light_energy = 1.4


# --- Rovine di Atlantide (sullo sfondo) ---------------------------------------------------

func _ruins() -> void:
	if _tops.is_empty():
		return
	var gold := BaseEnemy.mat(Color(1.0, 0.78, 0.3), 0.3, 0.85)
	# Colonnati e acquedotti lungo i due fianchi del livello, fuori dal percorso.
	var z := _hi.z
	while z > _lo.z:
		for side in [-1.0, 1.0]:
			var x := (_hi.x + 14.0 + _rng.randf() * 10.0) if side > 0.0 else (_lo.x - 14.0 - _rng.randf() * 10.0)
			# Le rovine salgono dagli abissi: la base è persa nella nebbia.
			var y := -22.0
			var r := _rng.randf()
			var node := Node3D.new()
			add_child(node)
			node.position = Vector3(x, y, z)
			node.rotation.y = PI * 0.5 + _rng.randf_range(-0.2, 0.2)
			if r < 0.4:
				_column(node, _rng.randf_range(30.0, 40.0), _rng.randf() < 0.35, gold)
			elif r < 0.75:
				_aqueduct(node, _rng.randi_range(2, 4), gold)
			else:
				node.position.y = _rng.randf_range(-8.0, -4.0)
				_fallen_column(node)
		z -= _rng.randf_range(16.0, 26.0)


func _column(node: Node3D, h: float, broken: bool, gold: Material) -> void:
	var r := 1.3
	var height := h * (0.7 if broken else 1.0)
	BaseEnemy.part(node, "box", Vector3(r * 2.8, 0.8, r * 2.8), _stone, Vector3(0, 0.4, 0))
	var shaft := BaseEnemy.part(node, "cyl", Vector3(r, height, r * 0.92), _stone, Vector3(0, 0.8 + height * 0.5, 0))
	(shaft.mesh as CylinderMesh).radial_segments = 16
	# Scanalature dorate.
	BaseEnemy.part(node, "torus", Vector3(r * 0.98, r * 1.12, 0), gold, Vector3(0, 0.85, 0), Vector3.ZERO, false)
	if broken:
		BaseEnemy.part(node, "cyl", Vector3(r * 0.92, 0.6, r * 0.5), _stone, Vector3(0.2, 0.8 + height + 0.2, 0), Vector3(12, 0, 8))
		return
	BaseEnemy.part(node, "torus", Vector3(r * 0.9, r * 1.08, 0), gold, Vector3(0, 0.8 + height - 0.1, 0), Vector3.ZERO, false)
	BaseEnemy.part(node, "box", Vector3(r * 3.0, 0.9, r * 3.0), _stone, Vector3(0, 0.8 + height + 0.45, 0))


func _aqueduct(node: Node3D, spans: int, gold: Material) -> void:
	var span := 6.0
	var pier_h := _rng.randf_range(24.0, 30.0)
	var w := spans * span
	for i in spans + 1:
		var x := -w * 0.5 + i * span
		BaseEnemy.part(node, "box", Vector3(1.4, pier_h, 2.2), _stone, Vector3(x, pier_h * 0.5, 0))
	# Archi: conci disposti a semicerchio tra un pilastro e l'altro.
	for i in spans:
		var cx := -w * 0.5 + (i + 0.5) * span
		var ar := span * 0.5 - 0.7
		for k in 9:
			var a := PI * k / 8.0
			var p := Vector3(cx + cos(a) * ar, pier_h + sin(a) * ar * 0.9 - 0.2, 0)
			BaseEnemy.part(node, "box", Vector3(0.9, 0.7, 2.0), _stone, p, Vector3(0, 0, rad_to_deg(a) + 90.0))
	var deck_y := pier_h + span * 0.5
	BaseEnemy.part(node, "box", Vector3(w + 1.4, 1.0, 2.6), _stone, Vector3(0, deck_y, 0))
	BaseEnemy.part(node, "box", Vector3(w + 1.6, 0.18, 2.7), gold, Vector3(0, deck_y - 0.55, 0), Vector3.ZERO, false)
	# Un pezzo crollato.
	if spans > 2:
		BaseEnemy.part(node, "box", Vector3(4.0, 1.0, 2.4), _stone, Vector3(w * 0.5 + 2.5, 0.6, 1.5), Vector3(8, 25, 14))


func _fallen_column(node: Node3D) -> void:
	var seg_len := _rng.randf_range(6.0, 10.0)
	BaseEnemy.part(node, "cyl", Vector3(0.9, seg_len, 0.85), _stone, Vector3(0, 0.85, 0), Vector3(0, 0, 90))
	BaseEnemy.part(node, "box", Vector3(2.6, 2.6, 0.8), _stone, Vector3(seg_len * 0.5 + 0.4, 1.0, 0), Vector3(0, 90, 10))


# --- Coralli e alghe -------------------------------------------------------------------

func _decorate() -> void:
	if _tops.is_empty():
		return
	var start := Vector3.INF
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player:
		start = player.global_position
	var used := {}
	var kelp_mats: Array[ShaderMaterial] = []
	for c in [Color(0.2, 0.62, 0.28), Color(0.35, 0.7, 0.2), Color(0.15, 0.5, 0.4)]:
		var km := ShaderMaterial.new()
		km.shader = Shader.new()
		km.shader.code = KELP_SHADER
		km.set_shader_parameter("color", c)
		kelp_mats.append(km)
	var bulbs := [BaseEnemy.glow(Color(1.0, 0.55, 0.15), 1.6), BaseEnemy.glow(Color(1.0, 0.85, 0.25), 1.4),
		BaseEnemy.glow(Color(1.0, 0.4, 0.55), 1.4)]
	var stalk := BaseEnemy.mat(Color(0.75, 0.45, 0.3), 0.7)
	var tubes := [BaseEnemy.mat(Color(0.45, 0.78, 0.25), 0.6), BaseEnemy.mat(Color(0.95, 0.8, 0.2), 0.6)]
	var tube_in := BaseEnemy.mat(Color(0.15, 0.2, 0.1), 0.9)
	var red := BaseEnemy.mat(Color(0.9, 0.22, 0.25), 0.6)
	var table := BaseEnemy.mat(Color(0.3, 0.5, 0.95), 0.5)
	var table_glow := BaseEnemy.glow(Color(0.45, 0.75, 1.0), 0.8)
	var star_cols := [BaseEnemy.mat(Color(1.0, 0.5, 0.2), 0.7), BaseEnemy.mat(Color(0.95, 0.35, 0.55), 0.7)]
	var wet: Array[int] = []
	var dry: Array[int] = []
	for k in _tops.size():
		if _tops[k].y < sea_level - 1.0:
			wet.append(k)
		elif _tops[k].y > sea_level + 0.4:
			dry.append(k)
	_beach(dry, start, used)
	if wet.is_empty():
		return
	var total := corals + kelp
	for i in total:
		var k := wet[_rng.randi() % wet.size()]
		if used.has(k):
			continue
		used[k] = true
		var at := _tops[k]
		if start != Vector3.INF and Vector2(at.x - start.x, at.z - start.z).length() < 10.0:
			continue
		var node := Node3D.new()
		add_child(node)
		node.position = at
		node.rotation.y = _rng.randf() * TAU
		if i >= corals:
			_kelp(node, kelp_mats[_rng.randi() % kelp_mats.size()], sea_level - at.y - 0.6)
			continue
		match _rng.randi() % 5:
			0:
				_bulb_coral(node, bulbs[_rng.randi() % bulbs.size()], stalk)
			1:
				_tube_coral(node, tubes[_rng.randi() % tubes.size()], tube_in)
			2:
				_branch_coral(node, red, Vector3.ZERO, Vector3.UP, 1.1, 2)
			3:
				_table_coral(node, table, table_glow)
			_:
				_sea_star(node, star_cols[_rng.randi() % star_cols.size()])
	# Colonne di bollicine da qualche fessura del fondale.
	for i in 8:
		_bubble_column(_tops[wet[_rng.randi() % wet.size()]])


func _bulb_coral(node: Node3D, bulb: Material, stalk: Material) -> void:
	for j in _rng.randi_range(4, 7):
		var a := _rng.randf() * TAU
		var d := _rng.randf_range(0.0, 0.5)
		var h := _rng.randf_range(0.3, 1.1)
		var base := Vector3(cos(a) * d, 0, sin(a) * d)
		BaseEnemy.part(node, "cyl", Vector3(0.05, h, 0.04), stalk, base + Vector3(0, h * 0.5, 0), Vector3.ZERO, false)
		var r := _rng.randf_range(0.14, 0.26)
		BaseEnemy.part(node, "sphere", Vector3(r, r * 2.0, 0), bulb, base + Vector3(0, h + r * 0.6, 0), Vector3.ZERO, false)


func _tube_coral(node: Node3D, outer: Material, inner: Material) -> void:
	for j in _rng.randi_range(3, 6):
		var a := _rng.randf() * TAU
		var d := _rng.randf_range(0.0, 0.45)
		var h := _rng.randf_range(0.5, 1.6)
		var r := _rng.randf_range(0.12, 0.2)
		var p := Vector3(cos(a) * d, h * 0.5, sin(a) * d)
		var tilt := Vector3(_rng.randf_range(-12, 12), 0, _rng.randf_range(-12, 12))
		var t := BaseEnemy.part(node, "cyl", Vector3(r * 0.8, h, r), outer, p, tilt, false)
		BaseEnemy.part(t, "cyl", Vector3(r * 0.75, 0.02, r * 0.75), inner, Vector3(0, h * 0.5 + 0.005, 0), Vector3.ZERO, false)


func _branch_coral(node: Node3D, m: Material, from: Vector3, dir: Vector3, seg_len: float, depth: int) -> void:
	var to := from + dir * seg_len
	var seg := BaseEnemy.part(node, "cyl", Vector3(0.07 * (depth + 1) * 0.6, seg_len, 0.05 * (depth + 1) * 0.5), m,
		(from + to) * 0.5, Vector3.ZERO, false)
	seg.basis = Basis(_rot_to(Vector3.UP, dir.normalized()))
	BaseEnemy.part(node, "sphere", Vector3(0.06 * (depth + 1) * 0.6, 0.12 * (depth + 1) * 0.6, 0), m, to, Vector3.ZERO, false)
	if depth <= 0:
		return
	for j in 3:
		var a := TAU * j / 3.0 + _rng.randf() * 0.8
		var nd := (dir + Vector3(cos(a), 0.2, sin(a)) * 0.75).normalized()
		_branch_coral(node, m, to, nd, seg_len * 0.65, depth - 1)


func _rot_to(a: Vector3, b: Vector3) -> Quaternion:
	if a.dot(b) > 0.999:
		return Quaternion()
	return Quaternion(a, b)


func _table_coral(node: Node3D, m: Material, rim: Material) -> void:
	for j in _rng.randi_range(1, 3):
		var h := _rng.randf_range(0.5, 1.4)
		var r := _rng.randf_range(0.5, 0.9)
		var p := Vector3(_rng.randf_range(-0.5, 0.5), 0, _rng.randf_range(-0.5, 0.5))
		BaseEnemy.part(node, "cyl", Vector3(0.1, h, 0.08), m, p + Vector3(0, h * 0.5, 0), Vector3.ZERO, false)
		var top := BaseEnemy.part(node, "sphere", Vector3(r, r * 0.5, 0), m, p + Vector3(0, h, 0), Vector3.ZERO, false)
		top.scale = Vector3(1, 0.6, 1)
		BaseEnemy.part(node, "torus", Vector3(r * 0.85, r, 0), rim, p + Vector3(0, h, 0), Vector3.ZERO, false)


func _sea_star(node: Node3D, m: Material) -> void:
	var s := _rng.randf_range(0.7, 1.1)
	for j in 5:
		var a := TAU * j / 5.0
		var arm := BaseEnemy.part(node, "cone", Vector3(0.12 * s, 0.42 * s, 0), m,
			Vector3(cos(a), 0, sin(a)) * 0.2 * s + Vector3(0, 0.06, 0), Vector3.ZERO, false)
		arm.basis = Basis(_rot_to(Vector3.UP, Vector3(cos(a), 0.05, sin(a)).normalized())).scaled(Vector3(1, 1, 0.5))
	BaseEnemy.part(node, "sphere", Vector3(0.12 * s, 0.12 * s, 0), m, Vector3(0, 0.06, 0), Vector3.ZERO, false)


func _kelp(node: Node3D, m: ShaderMaterial, max_h: float) -> void:
	if max_h < 1.0:
		return
	for j in _rng.randi_range(2, 4):
		var h := minf(_rng.randf_range(2.5, 5.5), max_h)
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.03
		mesh.bottom_radius = 0.12
		mesh.height = h
		mesh.radial_segments = 5
		mesh.rings = 10
		var mm := m.duplicate() as ShaderMaterial
		mm.set_shader_parameter("height", h)
		mesh.material = mm
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.position = Vector3(_rng.randf_range(-0.4, 0.4), h * 0.5, _rng.randf_range(-0.4, 0.4))
		mi.scale = Vector3(2.2, 1.0, 0.6)  # nastro piatto
		mi.rotation.y = _rng.randf() * TAU
		node.add_child(mi)


func _bubble_column(at: Vector3) -> void:
	var p := CPUParticles3D.new()
	p.amount = 18
	p.lifetime = clampf((sea_level - at.y) / 1.8, 0.8, 4.0)
	p.direction = Vector3.UP
	p.spread = 6.0
	p.initial_velocity_min = 1.2
	p.initial_velocity_max = 2.0
	p.gravity = Vector3(0, 0.4, 0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.25
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.6
	var bubble := SphereMesh.new()
	bubble.radius = 0.08
	bubble.height = 0.16
	bubble.radial_segments = 8
	bubble.rings = 4
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.85, 0.97, 1.0, 0.5)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.rim_enabled = true
	m.emission_enabled = true
	m.emission = Color(0.35, 0.65, 0.75)
	bubble.material = m
	p.mesh = bubble
	add_child(p)
	p.global_position = at


# --- Pesci e luce ---------------------------------------------------------------------

## Pesci e raggi di luce: nei volumi d'acqua abbastanza grandi (lagune,
## fossa). Dopo il _ready: i WaterVolume devono essere già nel gruppo.
func _sea() -> void:
	var deep: Array[WaterVolume] = []
	for w: WaterVolume in get_tree().get_nodes_in_group("water"):
		if w.size.y > 4.0 and minf(w.size.x, w.size.z) > 6.0:
			deep.append(w)
	if deep.is_empty():
		return
	deep.sort_custom(func(a: WaterVolume, b: WaterVolume) -> bool:
		return a.size.x * a.size.y * a.size.z > b.size.x * b.size.y * b.size.z)
	for i in fish_schools:
		_schools.append(_fish_school(i, deep[i % deep.size()]))
	_light_shafts(deep)


## Banco di pesci (un MultiMesh) che gira in tondo dentro un volume d'acqua.
func _fish_school(i: int, w: WaterVolume) -> Node3D:
	var pivot := Node3D.new()
	add_child(pivot)
	pivot.position = w.global_position
	pivot.rotation.y = _rng.randf() * TAU
	var fish := PrismMesh.new()
	fish.size = Vector3(0.25, 0.6, 0.08)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.4
	m.emission_enabled = true
	m.emission = Color(0.15, 0.2, 0.25)
	fish.material = m
	var palette := [Color(1.0, 0.6, 0.15), Color(1.0, 0.9, 0.3), Color(0.35, 0.8, 1.0),
		Color(0.95, 0.4, 0.6), Color(0.5, 1.0, 0.7)]
	var col: Color = palette[i % palette.size()]
	var count := _rng.randi_range(18, 30)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.instance_count = count
	mm.mesh = fish
	var r := minf(w.size.x, w.size.z) * _rng.randf_range(0.2, 0.32)
	var y := w.global_position.y + _rng.randf_range(-0.25, 0.3) * w.size.y
	var c := w.global_position
	var count_k := 1.0
	var dir := -1.0 if i % 2 == 0 else 1.0
	for f in count:
		var off := Vector3(_rng.randf_range(-2.5, 2.5), _rng.randf_range(-1.5, 1.5), _rng.randf_range(-3.0, 3.0))
		# Pesce sdraiato (la punta del prisma in avanti, lungo la tangente).
		var b := Basis(Vector3.RIGHT, -PI * 0.5 * dir)
		mm.set_instance_transform(f, Transform3D(b.scaled(Vector3.ONE * count_k), Vector3(r, y - c.y, 0) + off * 0.6))
		mm.set_instance_color(f, col.lerp(Color.WHITE, _rng.randf() * 0.3))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pivot.add_child(mmi)
	return pivot


## Lame di luce che scendono dal pelo del mare (dentro i volumi d'acqua).
func _light_shafts(deep: Array[WaterVolume]) -> void:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = SHAFT_SHADER
	for i in light_shafts:
		var quad := QuadMesh.new()
		var width := _rng.randf_range(3.0, 7.0)
		var w: WaterVolume = deep[i % deep.size()]
		var h := w.size.y * _rng.randf_range(0.8, 1.0)
		quad.size = Vector2(width, h)
		quad.material = m
		var mi := MeshInstance3D.new()
		mi.mesh = quad
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		var x := w.global_position.x + _rng.randf_range(-0.4, 0.4) * w.size.x
		var z := w.global_position.z + _rng.randf_range(-0.4, 0.4) * w.size.z
		mi.position = Vector3(x, w.surface_y() - h * 0.5, z)
		mi.rotation = Vector3(0, _rng.randf() * TAU, deg_to_rad(_rng.randf_range(10.0, 20.0)))


# --- Spiaggia ------------------------------------------------------------------------

func _beach(dry: Array[int], start: Vector3, used: Dictionary) -> void:
	if dry.is_empty():
		return
	var trunk := BaseEnemy.mat(Color(0.62, 0.45, 0.28), 0.9)
	var ring := BaseEnemy.mat(Color(0.48, 0.33, 0.2), 0.9)
	var leaf := BaseEnemy.mat(Color(0.3, 0.72, 0.28), 0.7)
	var leaf2 := BaseEnemy.mat(Color(0.42, 0.82, 0.3), 0.7)
	var coco := BaseEnemy.mat(Color(0.4, 0.27, 0.15), 0.8)
	var stripes := [BaseEnemy.mat(Color(1.0, 0.35, 0.35), 0.6), BaseEnemy.mat(Color(1.0, 1.0, 1.0), 0.6),
		BaseEnemy.mat(Color(0.25, 0.65, 1.0), 0.6), BaseEnemy.mat(Color(1.0, 0.85, 0.2), 0.6)]
	var sand := BaseEnemy.mat(Color(0.95, 0.82, 0.55), 1.0)
	var shell := BaseEnemy.mat(Color(1.0, 0.85, 0.85), 0.4)
	var star_m := BaseEnemy.mat(Color(1.0, 0.5, 0.25), 0.7)
	for i in beach_props:
		var k := dry[_rng.randi() % dry.size()]
		if used.has(k):
			continue
		used[k] = true
		var at := _tops[k]
		var near_start := start != Vector3.INF and Vector2(at.x - start.x, at.z - start.z).length() < 7.0
		var node := Node3D.new()
		add_child(node)
		node.position = at
		node.rotation.y = _rng.randf() * TAU
		var r := _rng.randf()
		if near_start and r < 0.5:
			r = 0.6  # vicino alla partenza niente palme davanti alla camera
		if r < 0.38:
			_palm(node, trunk, ring, leaf if _rng.randf() < 0.5 else leaf2, coco)
		elif r < 0.55:
			_umbrella(node, stripes[_rng.randi() % 4], stripes[1], trunk)
		elif r < 0.68:
			_towel(node, stripes[_rng.randi() % 4], stripes[1])
		elif r < 0.78:
			var col: Material = stripes[_rng.randi() % 4]
			BaseEnemy.part(node, "sphere", Vector3(0.35, 0.7, 0), col, Vector3(0, 0.35, 0))
			BaseEnemy.part(node, "sphere", Vector3(0.36, 0.2, 0), stripes[1], Vector3(0, 0.35, 0), Vector3(0, 0, 90), false)
		elif r < 0.88:
			_sandcastle(node, sand)
		else:
			_sea_star(node, star_m)
			BaseEnemy.part(node, "sphere", Vector3(0.18, 0.18, 0), shell, Vector3(0.6, 0.06, 0.3), Vector3(0, 0, 0), false).scale = Vector3(1, 0.5, 1.2)


func _palm(node: Node3D, trunk: Material, ring: Material, leaf: Material, coco: Material) -> void:
	var h := _rng.randf_range(4.5, 7.0)
	var bend := Vector3(_rng.randf_range(0.6, 1.4), 0, 0)
	var segs := 7
	var top := Vector3.ZERO
	for j in segs:
		var t0 := float(j) / segs
		var t1 := float(j + 1) / segs
		var a := Vector3(bend.x * t0 * t0, h * t0, 0)
		var b := Vector3(bend.x * t1 * t1, h * t1, 0)
		var seg := BaseEnemy.part(node, "cyl", Vector3(0.2 - 0.07 * t0, (b - a).length() + 0.05, 0.2 - 0.07 * t1),
			trunk if j % 2 == 0 else ring, (a + b) * 0.5)
		seg.basis = Basis(_rot_to(Vector3.UP, (b - a).normalized()))
		top = b
	# Foglie: lunghe lame verdi che ricadono.
	for j in 7:
		var ang := TAU * j / 7.0 + _rng.randf() * 0.3
		var dir := Vector3(cos(ang), 0, sin(ang))
		var pivot := Node3D.new()
		pivot.position = top
		node.add_child(pivot)
		pivot.basis = Basis.looking_at(dir, Vector3.UP)
		pivot.rotate_object_local(Vector3.RIGHT, deg_to_rad(_rng.randf_range(-35.0, -15.0)))
		BaseEnemy.part(pivot, "box", Vector3(0.7, 0.05, 1.6), leaf, Vector3(0, -0.15, -0.8), Vector3(-10, 0, 0))
		BaseEnemy.part(pivot, "box", Vector3(0.5, 0.05, 1.3), leaf, Vector3(0, -0.55, -2.1), Vector3(-30, 0, 0), false)
	for j in 3:
		var a := TAU * j / 3.0
		BaseEnemy.part(node, "sphere", Vector3(0.17, 0.34, 0), coco, top + Vector3(cos(a) * 0.22, -0.25, sin(a) * 0.22))


func _umbrella(node: Node3D, a: Material, b: Material, pole: Material) -> void:
	var tilt := Node3D.new()
	tilt.rotation = Vector3(deg_to_rad(_rng.randf_range(-12.0, 12.0)), 0, deg_to_rad(_rng.randf_range(-12.0, 12.0)))
	node.add_child(tilt)
	BaseEnemy.part(tilt, "cyl", Vector3(0.04, 2.4, 0.04), pole, Vector3(0, 1.2, 0))
	# Spicchi alternati: coni sottili uno sull'altro.
	BaseEnemy.part(tilt, "cone", Vector3(1.4, 0.55, 0), a, Vector3(0, 2.5, 0))
	BaseEnemy.part(tilt, "cone", Vector3(1.0, 0.4, 0), b, Vector3(0, 2.66, 0), Vector3.ZERO, false)
	BaseEnemy.part(tilt, "cone", Vector3(0.55, 0.22, 0), a, Vector3(0, 2.83, 0), Vector3.ZERO, false)
	BaseEnemy.part(tilt, "sphere", Vector3(0.07, 0.14, 0), b, Vector3(0, 2.95, 0), Vector3.ZERO, false)


func _towel(node: Node3D, a: Material, b: Material) -> void:
	BaseEnemy.part(node, "box", Vector3(0.9, 0.03, 1.8), a, Vector3(0, 0.02, 0), Vector3.ZERO, false)
	for j in 3:
		BaseEnemy.part(node, "box", Vector3(0.92, 0.035, 0.18), b, Vector3(0, 0.025, -0.6 + j * 0.6), Vector3.ZERO, false)


func _sandcastle(node: Node3D, sand: Material) -> void:
	BaseEnemy.part(node, "box", Vector3(1.2, 0.5, 1.2), sand, Vector3(0, 0.25, 0))
	for c in [Vector2(-0.55, -0.55), Vector2(0.55, -0.55), Vector2(-0.55, 0.55), Vector2(0.55, 0.55)]:
		BaseEnemy.part(node, "cyl", Vector3(0.22, 0.85, 0.2), sand, Vector3(c.x, 0.42, c.y))
		BaseEnemy.part(node, "cone", Vector3(0.24, 0.3, 0), sand, Vector3(c.x, 1.0, c.y))
	BaseEnemy.part(node, "cyl", Vector3(0.3, 0.9, 0.26), sand, Vector3(0, 0.95, 0))
	BaseEnemy.part(node, "box", Vector3(0.02, 0.4, 0.02), BaseEnemy.mat(Color(0.5, 0.4, 0.3)), Vector3(0, 1.6, 0), Vector3.ZERO, false)
	BaseEnemy.part(node, "box", Vector3(0.25, 0.15, 0.01), BaseEnemy.mat(Color(1.0, 0.3, 0.3)), Vector3(0.13, 1.72, 0), Vector3.ZERO, false)


## Il mare aperto fino all'orizzonte (solo da vedere: lì non si nuota).
func _ocean() -> void:
	var m := ShaderMaterial.new()
	m.shader = WaterVolume.SHADER
	m.set_shader_parameter("surface", true)
	m.set_shader_parameter("deep_color", Color(0.04, 0.32, 0.55, 0.9))
	m.set_shader_parameter("shallow_color", Color(0.15, 0.7, 0.85, 0.92))
	m.set_shader_parameter("wave_height", 0.18)
	var plane := PlaneMesh.new()
	plane.size = Vector2(1400, 1400)
	plane.subdivide_width = 120
	plane.subdivide_depth = 120
	plane.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.position = Vector3(_center.x, sea_level - 0.08, _center.z)


func _shark_fins() -> void:
	var grey := BaseEnemy.mat(Color(0.45, 0.5, 0.58), 0.5)
	for i in 4:
		var f := Node3D.new()
		add_child(f)
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := (_lo.x - _rng.randf_range(6.0, 14.0)) if side < 0.0 else (_hi.x + _rng.randf_range(6.0, 14.0))
		f.position = Vector3(x, sea_level, _center.z)
		BaseEnemy.part(f, "prism", Vector3(0.12, 1.1, 1.2), grey, Vector3(0, 0.35, 0), Vector3(0, 0, 0))
		_fins.append(f)
