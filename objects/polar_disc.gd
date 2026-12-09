@tool
class_name PolarDisc
extends BasePlatform
## Disco Rotante Terrapiattista (Mondo 3, Ghiacciaio): un grande disco piatto
## decorato come una mappa polare (la Terra piatta vista dal Polo Nord) con il
## bordo di ghiaccio in rilievo. Gira di continuo attorno all'asse Y e porta
## Tim con sé.
## Facoltativi: "lasers" raggi laser fissi (non girano col disco) che partono
## dal perno centrale: il disco ti porta verso di loro e vanno saltati.
## Il nodo sta al centro della superficie superiore.

@export var radius := 5.0:
	set(v):
		radius = v
		_rebuild()
@export var thickness := 0.6:
	set(v):
		thickness = v
		_rebuild()
## Gradi al secondo (negativo = senso orario visto dall'alto).
@export var degrees_per_second := 30.0
## Numero di raggi laser fissi da saltare (0 = nessuno).
@export_range(0, 4) var lasers := 0:
	set(v):
		lasers = v
		_rebuild()
## Altezza dei laser sopra il disco.
@export var laser_height := 0.45

static var _map_tex: ImageTexture

var _angle := 0.0
var _laser_root: Node3D
var _laser_mats: Array[StandardMaterial3D] = []
var _hub_r := 0.7


func _ready() -> void:
	super()
	_angle = rotation.y


func _build() -> void:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = thickness
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = -thickness * 0.5
	add_child(col)
	# Bordo e fianco di ghiaccio.
	var side := StandardMaterial3D.new()
	side.albedo_color = Color(0.7, 0.88, 1.0)
	side.roughness = 0.15
	side.rim_enabled = true
	BaseEnemy.part(self, "cyl", Vector3(radius, thickness, radius), side, Vector3(0, -thickness * 0.5, 0))
	var rim := BaseEnemy.part(self, "torus", Vector3(radius - 0.28, radius + 0.05, 0),
		BaseEnemy.mat(Color(0.93, 0.98, 1.0), 0.2), Vector3(0, 0.02, 0))
	rim.scale = Vector3(1, 0.7, 1)
	# Mappa polare sopra (quadrato con il cerchio ritagliato).
	var top := StandardMaterial3D.new()
	top.albedo_texture = _map_texture()
	top.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	top.alpha_scissor_threshold = 0.5
	top.roughness = 0.6
	top.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var plane := PlaneMesh.new()
	plane.size = Vector2(radius * 2.0, radius * 2.0) * 0.97
	plane.material = top
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.position.y = 0.012
	add_child(mi)
	# Laser fissi (fuori dalla rotazione del disco).
	_laser_mats.clear()
	_laser_root = null
	if lasers > 0:
		_build_lasers()


func _build_lasers() -> void:
	_laser_root = Node3D.new()
	_laser_root.name = "Lasers"
	_laser_root.top_level = true
	add_child(_laser_root)
	_laser_root.global_transform = Transform3D(Basis(), global_position) if is_inside_tree() else Transform3D()
	var metal := BaseEnemy.mat(Color(0.35, 0.37, 0.42), 0.3, 0.7)
	var red := BaseEnemy.mat(Color(0.85, 0.15, 0.15), 0.5)
	# Perno centrale fisso (anche come appoggio).
	var hub := StaticBody3D.new()
	_laser_root.add_child(hub)
	var hs := CylinderShape3D.new()
	hs.radius = _hub_r
	hs.height = 1.4
	var hc := CollisionShape3D.new()
	hc.shape = hs
	hc.position.y = 0.7
	hub.add_child(hc)
	BaseEnemy.part(hub, "cyl", Vector3(_hub_r, 1.4, _hub_r * 0.85), metal, Vector3(0, 0.7, 0))
	BaseEnemy.part(hub, "cyl", Vector3(_hub_r + 0.05, 0.15, _hub_r + 0.05), red, Vector3(0, 0.3, 0))
	BaseEnemy.part(hub, "sphere", Vector3(0.3, 0, 0), BaseEnemy.glow(Color(1.0, 0.2, 0.2), 2.0), Vector3(0, 1.45, 0))
	for i in lasers:
		var a := TAU * i / lasers
		var arm := Node3D.new()
		arm.rotation.y = a
		_laser_root.add_child(arm)
		var m := BaseEnemy.glow(Color(1.0, 0.15, 0.2), 4.0)
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_laser_mats.append(m)
		var length := radius - _hub_r
		BaseEnemy.part(arm, "cyl", Vector3(0.05, length, 0.05), m,
			Vector3(0, laser_height, -(_hub_r + length * 0.5)), Vector3(90, 0, 0), false)
		BaseEnemy.part(arm, "box", Vector3(0.2, 0.25, 0.2), metal, Vector3(0, laser_height, -_hub_r))
		# Emettitore sul bordo (solo decorazione, sta fuori dal disco).
		BaseEnemy.part(arm, "box", Vector3(0.25, 0.3, 0.25), metal, Vector3(0, laser_height, -radius - 0.25))


## Mappa polare: oceano, continenti a macchie attorno al polo, cerchi di
## latitudine, meridiani e l'anello di ghiaccio sul bordo.
static func _map_texture() -> ImageTexture:
	if _map_tex:
		return _map_tex
	var n := 256
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var noise := FastNoiseLite.new()
	noise.seed = 42
	noise.frequency = 0.022
	noise.fractal_octaves = 3
	var ocean := Color(0.22, 0.5, 0.82)
	var land := Color(0.45, 0.72, 0.35)
	var sand := Color(0.85, 0.78, 0.5)
	var ice := Color(0.95, 0.98, 1.0)
	var line := Color(0.12, 0.25, 0.45)
	for y in n:
		for x in n:
			var p := Vector2(x + 0.5, y + 0.5) / n * 2.0 - Vector2.ONE
			var r := p.length()
			if r > 1.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var c := ocean.darkened(r * 0.15)
			var h := noise.get_noise_2d(x, y) + 0.25 - absf(r - 0.5) * 0.9
			if r > 0.86:
				c = ice.lerp(Color(0.8, 0.9, 1.0), noise.get_noise_2d(x * 3.0, y * 3.0) * 0.5 + 0.5)
			elif h > 0.12:
				c = land.darkened(clampf((h - 0.12) * 1.5, 0.0, 0.3))
			elif h > 0.07:
				c = sand
			elif r < 0.08:
				c = ice
			# Griglia: cerchi di latitudine e 12 meridiani.
			var ang := atan2(p.y, p.x)
			var on_circle := false
			for k in [0.25, 0.5, 0.75]:
				if absf(r - k) < 0.006:
					on_circle = true
			var mer := absf(fposmod(ang, TAU / 12.0) - TAU / 24.0) > TAU / 24.0 - 0.012 / maxf(r, 0.05)
			if r < 0.86 and (on_circle or mer):
				c = c.lerp(line, 0.55)
			if absf(r - 0.86) < 0.008:
				c = line
			img.set_pixel(x, y, c)
	img.generate_mipmaps()
	_map_tex = ImageTexture.create_from_image(img)
	return _map_tex


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_angle += deg_to_rad(degrees_per_second) * delta
	rotation.y = fmod(_angle, TAU)
	if _laser_root:
		_check_lasers()


func _check_lasers() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for m in _laser_mats:
		m.emission_energy_multiplier = 3.0 + sin(t * 20.0) * 1.0
	var p := get_tree().get_first_node_in_group("player") as Player
	if p == null:
		return
	var local := _laser_root.global_transform.affine_inverse() * p.global_position
	# Piedi sotto il raggio (con un po' di margine) = colpito.
	if local.y > laser_height - 0.05 or local.y < -0.6:
		return
	var flat := Vector2(local.x, local.z)
	var r := flat.length()
	if r < _hub_r or r > radius + 0.3:
		return
	for i in lasers:
		var a := TAU * i / lasers
		# Direzione del raggio: -Z ruotato di "a".
		var dir := Vector2(-sin(a), -cos(a))
		var along := flat.dot(dir)
		var side := absf(flat.x * dir.y - flat.y * dir.x)
		if along > 0.0 and side < 0.38:
			# Spinto via dal raggio, di lato.
			p.take_damage(_laser_root.to_global(Vector3(dir.x * along, laser_height, dir.y * along)))
			return
