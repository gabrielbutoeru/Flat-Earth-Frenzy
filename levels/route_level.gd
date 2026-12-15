extends "res://levels/level.gd"
@export_range(1, 11) var route_number := 1

const PLAYER := preload("res://player/player.tscn")
const HUD := preload("res://ui/hud.tscn")
const COIN := preload("res://objects/coin.tscn")
const STAR := preload("res://objects/star.tscn")
const GOAL := preload("res://objects/goal.tscn")
const CHECKPOINT := preload("res://objects/checkpoint.tscn")
const SIDE := preload("res://objects/side_scroll_zone.gd")
const CAMERA_ZONE := preload("res://objects/camera_zone.gd")
const TREE := preload("res://assets/kenney/platformer-kit/tree.glb")
const PINE := preload("res://assets/kenney/platformer-kit/tree-pine.glb")
const ARCH := preload("res://assets/route_arch.glb")

# Ogni coppia di punti con z uguale forma un tratto per la camera laterale.
const COURSES := [
	[0, 0, 8, 0, 0, -9, 0, 0, 0],
	[0, -5, 0, 0, 10, 4, 0, 0, 0],
	[0, 8, 0, 0, -10, 0, 0, 5, 0],
	[0, -8, 0, 0, -4, 10, 0, 0, 0],
	[0, 0, -12, -5, 0, 0, 10, 0, 0],
	[0, 9, 4, 0, 0, -12, 0, 0, 0],
	[0, -9, 0, 0, 12, 0, 0, -5, 0],
	[0, 0, 10, 0, 0, -12, -4, 0, 0],
	[0, 8, 0, 0, -11, 0, 0, 8, 0],
	[0, -10, -4, 0, 0, 12, 0, 0, 0],
	[0, 0, 10, 0, 0, -10, 0, 0, 0],
]
const COLORS := [
	["65ad69", "a77750", "f7cf70"],
	["a9dcec", "587fa6", "ffe293"],
	["8da9df", "635f9c", "ffcf78"],
	["c1e3ee", "587fa6", "f9d078"],
	["c988e0", "7253a6", "73e7d0"],
	["86d3e2", "515e98", "ffd16c"],
	["d3a05e", "865a49", "70e2dc"],
	["d47b64", "713e65", "ffd16c"],
	["aebad7", "565b83", "8eece0"],
	["dca16c", "824e76", "ffe398"],
	["63cbbd", "357b9a", "ffdb83"],
]
const STEP := 32.0
const LENGTH := STEP * 8.0
var _ground: Color
var _rock: Color
var _accent: Color
var _terrain_mat: StandardMaterial3D
var _mats := {}
var _meshes := {}
var _placements := {}

func _ready() -> void:
	build_layout()
	super._ready()

func _center(x: float) -> Vector3:
	var t := clampf(x / STEP, 0.0, 8.0)
	var i := mini(int(t), 7)
	var f := smoothstep(0.0, 1.0, t - i)
	var course: Array = COURSES[route_number - 1]
	var z := lerpf(float(course[i]), float(course[i + 1]), f)
	var heights := [0.0, 0.5, 1.5, 1.5, 2.4, 3.2, 3.2, 4.0, 4.0]
	return Vector3(x, lerpf(heights[i], heights[i + 1], f), z)

func _width(x: float) -> float:
	return 5.2 + 1.0 * sin(x * 0.12 + route_number * 0.7)

func _mat(c: Color, vertex := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.vertex_color_use_as_albedo = vertex
	m.roughness = 0.85
	return m

func _instance(scene: PackedScene, pos: Vector3) -> Node3D:
	var n := scene.instantiate() as Node3D
	n.position = pos
	add_child(n)
	return n

func _primitive(kind: String, color: Color, pos: Vector3, dimensions: Vector3) -> void:
	var key := kind + color.to_html()
	if not _meshes.has(key):
		var mesh: PrimitiveMesh
		match kind:
			"cone":
				var cone := CylinderMesh.new()
				cone.top_radius = 0.0
				cone.bottom_radius = 0.5
				cone.height = 1.0
				cone.radial_segments = 7
				mesh = cone
			"rock":
				var rock := SphereMesh.new()
				rock.radius = 0.5
				rock.height = 1.0
				rock.radial_segments = 7
				rock.rings = 3
				mesh = rock
			"mesa":
				var mesa := CylinderMesh.new()
				mesa.top_radius = 0.24
				mesa.bottom_radius = 0.5
				mesa.height = 1.0
				mesa.radial_segments = 6
				mesh = mesa
			_:
				var box := BoxMesh.new()
				box.size = Vector3.ONE
				mesh = box
		var mat := _mat(color)
		if kind == "rock":
			mat.disable_ambient_light = false
		mesh.material = mat
		_meshes[key] = mesh
	if not _placements.has(key):
		_placements[key] = []
	_placements[key].append(Transform3D(Basis.IDENTITY.scaled(dimensions), pos))

func _flush_decor() -> void:
	for key in _placements:
		for placement: Transform3D in _placements[key]:
			var node := MeshInstance3D.new()
			node.mesh = _meshes[key]
			node.transform = placement
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(node)

func _land() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var offsets := [-18.0, -7.0, -2.0, -0.75, 0.0, 0.75, 2.0, 7.0, 18.0]
	var drops := [-4.0, -1.8, -0.45, 0.0, 0.0, 0.0, -0.45, -1.8, -4.0]
	var rows: Array = []
	var samples: Array[float] = []
	for k in range(1, 21):
		samples.append(-float(k) * 1.6)
	for k in range(1, 21):
		samples.append(LENGTH + float(k) * 1.6)
	for k in range(161):
		samples.append(LENGTH * k / 160.0)
	for trench in [52.0, 120.0, 168.0, 236.0]:
		for offset in [-1.4, -1.05, 1.05, 1.4]:
			samples.append(trench + offset)
	samples.sort()
	for x in samples:
		var c := _center(x)
		var row: Array = []
		for j in offsets.size():
			var z: float = c.z + offsets[j] * _width(x)
			var y: float = c.y + drops[j]
			for trench in [52.0, 120.0, 168.0, 236.0]:
				var cut := 1.0 - smoothstep(1.05, 1.4, absf(x - trench))
				y -= cut * 2.8 * (1.0 - smoothstep(0.75, 1.3, absf(offsets[j])))
			var color: Color = _ground.lerp(_accent, 0.34) if j in [3, 4, 5] else _ground.lerp(_rock, 0.08 if j in [2, 6] else (0.18 if j in [0, 8] else 0.0))
			color = color.darkened(0.035 * (1.0 + sin(x * 0.35 + j)))
			row.append([Vector3(x, y, z), color])
		rows.append(row)
	for k in range(rows.size() - 1):
		for j in range(8):
			for pair in [rows[k][j], rows[k+1][j], rows[k][j+1], rows[k+1][j], rows[k+1][j+1], rows[k][j+1]]:
				st.set_color(pair[1])
				st.add_vertex(pair[0])
	st.generate_normals()
	var mesh := st.commit()
	mesh.surface_set_material(0, _terrain_mat)
	var body := StaticBody3D.new()
	add_child(body)
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	body.add_child(visual)
	var collision := CollisionShape3D.new()
	var ground_shape := mesh.create_trimesh_shape()
	ground_shape.backface_collision = true
	collision.shape = ground_shape
	body.add_child(collision)
	# Il fondale continua oltre i bordi del percorso.
	_primitive("box", _ground.darkened(0.25), Vector3(LENGTH * 0.5, -11.2, 0), Vector3(LENGTH + 100, 1, 160))

func _branch(x: float, sign_z: float) -> void:
	# Una breve ansa percorribile si ricongiunge alla strada.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array = []
	for i in range(17):
		var t := i / 16.0
		var c := _center(x + t * 14.0)
		var bend := sin(t * PI)
		c.z += sign_z * bend * 8.0
		c.y += 0.18 + bend * 0.65
		rows.append([c + Vector3(0, -5, -3.2), c + Vector3(0, 0, -1.5), c + Vector3(0, 0, 1.5), c + Vector3(0, -5, 3.2)])
	for i in range(16):
		for j in range(3):
			for v in [rows[i][j], rows[i+1][j], rows[i][j+1], rows[i+1][j], rows[i+1][j+1], rows[i][j+1]]:
				st.set_color(_ground.lerp(_accent, 0.28) if j == 1 else _rock)
				st.add_vertex(v)
	st.generate_normals()
	var mesh := st.commit()
	mesh.surface_set_material(0, _terrain_mat)
	var body := StaticBody3D.new()
	add_child(body)
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	body.add_child(visual)
	var col := CollisionShape3D.new()
	var branch_shape := mesh.create_trimesh_shape()
	branch_shape.backface_collision = true
	col.shape = branch_shape
	body.add_child(col)
	var star_pos := _center(x + 7.0) + Vector3(0, 1.9, sign_z * 8.0)
	_instance(STAR, star_pos)

func _terrace(x: float, side: float) -> void:
	# Gradini con spazio libero sul lato opposto per chi esplora.
	for j in range(3):
		var c := _center(x + j * 1.55)
		var height := 0.4 * (j + 1)
		var body := StaticBody3D.new()
		body.position = c + Vector3(0, 0, side * 2.2)
		add_child(body)
		var shape := BoxShape3D.new()
		shape.size = Vector3(1.55, height + 0.35, 2.8)
		var col := CollisionShape3D.new()
		col.shape = shape
		col.position.y = (height - 0.35) * 0.5
		body.add_child(col)
		var visual := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = shape.size
		box.material = _mat(_rock.lerp(_accent, 0.18))
		visual.mesh = box
		visual.position = col.position
		body.add_child(visual)

func _environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("5278b2").lerp(_rock, 0.18)
	sky_mat.sky_horizon_color = Color("dbeaff").lerp(_ground, 0.13)
	sky_mat.ground_horizon_color = sky_mat.sky_horizon_color
	sky_mat.ground_bottom_color = Color("9bb9d4")
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.fog_enabled = true
	env.fog_density = 0.003
	env.fog_sky_affect = 0.0
	env.fog_light_color = sky_mat.sky_horizon_color
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 55
	add_child(sun)

func build_layout() -> void:
	var palette: Array = COLORS[route_number - 1]
	_ground = Color(palette[0])
	_rock = Color(palette[1])
	_accent = Color(palette[2])
	_terrain_mat = _mat(Color.WHITE, true)
	_environment()
	_land()
	var rng := RandomNumberGenerator.new()
	rng.seed = 4819 + route_number * 71
	# Rilievi sul fondale danno un orizzonte al percorso.
	for i in range(12):
		var x := i * 24.0 - 8.0
		for side in [-1.0, 1.0]:
			var h := rng.randf_range(13.0, 21.0)
			var z: float = _center(x).z + side * rng.randf_range(48.0, 72.0)
			_primitive("rock" if route_number not in [2, 4, 9] else "cone",
				_rock.lerp(_ground, 0.22), Vector3(x, -11.0 + h * 0.5, z),
				Vector3(rng.randf_range(14.0, 24.0), h, rng.randf_range(12.0, 22.0)))
	for i in range(1, 49):
		var x := i * 5.2 + rng.randf_range(-1.0, 1.0)
		var c := _center(x)
		var side := 1.0 if i % 2 == 0 else -1.0
		var z := c.z + side * _width(x) * 0.85
		var p := Vector3(x, c.y - 0.2, z)
		if route_number == 1:
			var tree := _instance(TREE if i % 3 == 0 else PINE, p)
			tree.scale = Vector3.ONE * rng.randf_range(1.0, 1.5)
			tree.rotation.y = rng.randf_range(0.0, TAU)
		elif route_number in [2, 4, 9]:
			_primitive("cone", _ground.lightened(0.12), p + Vector3.UP * 1.4, Vector3(1.2, 3.2, 1.2))
			_primitive("cone", _accent, p + Vector3(0.85, 0.6, 0), Vector3(0.65, 1.5, 0.65))
		elif route_number in [3, 5, 6]:
			_primitive("box", _rock.lightened(0.25), p + Vector3.UP * 0.8, Vector3(0.35, 1.6, 0.35))
			_primitive("rock", _ground, p + Vector3.UP * 1.7, Vector3(2.0, 0.8, 2.0))
			_primitive("rock", _accent, p + Vector3(0.4, 1.95, 0.15), Vector3(0.36, 0.2, 0.36))
		elif route_number in [7, 8, 10]:
			_primitive("box", _rock, p + Vector3.UP * 0.15, Vector3(1.6, 0.5, 1.6))
			_primitive("box", _ground, p + Vector3.UP * 1.6, Vector3(0.75, 2.7, 0.75))
			_primitive("box", _accent, p + Vector3.UP * 2.9, Vector3(1.25, 0.25, 1.25))
		else:
			_primitive("cone", _ground, p + Vector3.UP * 1.0, Vector3(0.7, 2.2, 0.7))
			_primitive("rock", _accent, p + Vector3(0.6, 0.3, 0), Vector3(1.1, 0.8, 1.1))
	_flush_decor()
	for i in range(1, 36):
		var c := _center(i * 6.0)
		_instance(COIN, c + Vector3.UP * 1.05)
	for x in [24.0, 100.0, 192.0]:
		_branch(x, 1.0 if rng.randf() > 0.5 else -1.0)
	for x in [65.0, 137.0, 215.0]:
		_terrace(x, 1.0 if rng.randf() > 0.5 else -1.0)
	for x in [12.0, 96.0, 192.0, 254.0]:
		var c := _center(x)
		var arch := _instance(ARCH, c + Vector3(0, 0, -_width(x) * 0.85))
		arch.scale = Vector3.ONE * 0.65
	for x in [84.0, 184.0]:
		_instance(CHECKPOINT, _center(x) + Vector3.UP * 0.05)
	var camera_zone := Area3D.new()
	camera_zone.set_script(CAMERA_ZONE)
	camera_zone.position = Vector3(LENGTH * 0.5, 3.0, 0)
	camera_zone.set("size", Vector3(LENGTH + 20.0, 30.0, 60.0))
	camera_zone.set("yaw_degrees", -90.0)
	camera_zone.set("pitch_degrees", -25.0)
	camera_zone.set("distance", 9.0)
	add_child(camera_zone)
	# Coppie di punti centrati su z=0 permettono una camera laterale stabile.
	for i in range(8):
		var course: Array = COURSES[route_number - 1]
		if course[i] == 0 and course[i+1] == 0:
			var zone := Area3D.new()
			zone.set_script(SIDE)
			zone.position = Vector3((i + 0.5) * STEP, _center((i + 0.5) * STEP).y + 2.0, 0)
			zone.set("size", Vector3(STEP - 1.0, 12.0, 7.0))
			zone.set("show_mode_hint", true)
			add_child(zone)
	_instance(GOAL, _center(LENGTH - 1.0) + Vector3.UP * 1.1)
	var player := PLAYER.instantiate() as Node3D
	player.position = _center(0.0) + Vector3.UP * 0.15
	add_child(player)
	add_child(HUD.instantiate())
