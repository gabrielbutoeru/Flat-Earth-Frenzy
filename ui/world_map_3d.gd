class_name WorldMap3D
extends Node3D
## La mappa dei mondi in 3D (sta in una SubViewport dietro all'interfaccia
## della schermata iniziale). Ogni mondo è una Terra piatta: disco di terra,
## mare, bordo di ghiaccio e crosta sotto, con le decorazioni del mondo; i
## livelli sono piattaforme lungo un sentiero e Tim saltella su quella scelta.

const TIM := preload("res://assets/tim_foil/tim_foil.fbx")
const FOIL_HAT := preload("res://objects/foil_hat.tscn")
const KIT := "res://assets/kenney/platformer-kit/%s.glb"
const INK := Color(0.12, 0.18, 0.32)
const GOLD := Color(1.0, 0.84, 0.25)
const LOCKED := Color(0.55, 0.6, 0.68)
const RADIUS := 10.0
## Decorazioni per mondo (modelli del kit Kenney).
const DECOR := [
	["tree", "tree-pine", "tree-pine-small", "flowers", "flowers-tall", "mushrooms", "rocks"],
	["tree-snow", "tree-pine-snow", "tree-pine-snow-small", "rocks", "stones"],
	["rocks", "stones", "plant", "tree-pine-small", "fence-broken", "barrel"],
	["rocks", "stones", "crate", "barrel"],
	["rocks", "stones", "plant"],
]

var _camera: Camera3D
var _env: Environment
var _sky_mat: ProceduralSkyMaterial
var _sun: DirectionalLight3D
var _disc: Node3D
var _stars_sky: Node3D
var _tim: Node3D
var _tim_rig: CharacterRig
var _level_pos: Array[Vector3] = []
var _markers: Array[Node3D] = []
var _selected := 0
var _time := 0.0
var _hop := 0.0
var _hop_from := Vector3.ZERO
var _hop_to := Vector3.ZERO


func _ready() -> void:
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	_sky_mat = ProceduralSkyMaterial.new()
	var sky := Sky.new()
	sky.sky_material = _sky_mat
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = _env
	add_child(we)
	_sun = DirectionalLight3D.new()
	_sun.rotation_degrees = Vector3(-55, -35, 0)
	_sun.shadow_enabled = true
	_sun.directional_shadow_max_distance = 60.0
	add_child(_sun)
	_camera = Camera3D.new()
	_camera.fov = 45.0
	add_child(_camera)
	_camera.make_current()
	_build_tim()


func _process(delta: float) -> void:
	_time += delta
	# La camera dondola piano attorno al disco.
	var yaw := sin(_time * 0.25) * 0.12
	var eye := Vector3(sin(yaw) * 18.5, 15.0, cos(yaw) * 18.5)
	_camera.look_at_from_position(eye, Vector3(0, 0, 2.6))
	if _disc:
		_disc.rotation.y = move_toward(_disc.rotation.y, 0.0, delta * 3.0)
	if _stars_sky:
		_stars_sky.rotation.y += delta * 0.01
	_update_tim(delta)


# --- Mondo -------------------------------------------------------------------------

## Ricostruisce il disco del mondo "w". Con "unlocked" falso è spento e con un
## lucchetto gigante al centro (niente livelli).
func show_world(w: int, unlocked: bool, spin := 0.0) -> void:
	var info: Dictionary = Game.WORLDS[w]
	var night: bool = info.get("night", false)
	if _disc:
		_disc.queue_free()
	if _stars_sky:
		_stars_sky.queue_free()
		_stars_sky = null
	_disc = Node3D.new()
	add_child(_disc)
	_disc.rotation.y = spin
	_markers.clear()
	_level_pos.clear()
	_sky(night, info.get("underwater", false))
	var dim := 0.0 if unlocked else 0.45
	var land: Color = Color(info.land).darkened(dim)
	var sea: Color = Color(info.sea).darkened(dim)
	# Crosta sotto, bordo di ghiaccio, mare, terra.
	_cyl(_disc, RADIUS + 0.35, 5.0, Color(0.42, 0.3, 0.2).darkened(dim), Vector3(0, -2.9, 0), RADIUS * 0.45)
	_cyl(_disc, RADIUS + 0.35, 0.9, Color(0.93, 0.97, 1.0).darkened(dim), Vector3(0, -0.25, 0))
	_cyl(_disc, RADIUS - 0.25, 0.9, sea, Vector3(0, -0.2, 0))
	_cyl(_disc, RADIUS * 0.74, 0.6, land, Vector3(0, 0.1, 0))
	for k in 6:
		var a := TAU * k / 6.0 + 0.4
		_cyl(_disc, RADIUS * 0.17, 0.6, land, Vector3(cos(a), 0, sin(a)) * RADIUS * 0.7 + Vector3(0, 0.1, 0))
	if not unlocked:
		_lock(_disc, Vector3(0, 2.6, 0), 2.4)
		_tim.visible = false
		_decorate(w, [], dim)
		return
	var levels: Array = info.levels
	var n := levels.size()
	for i in n:
		var t := (i + 0.5) / n
		var x := lerpf(-6.0, 6.0, t) if n > 1 else 0.0
		var z := 1.6 if i % 2 == 0 else -1.0
		_level_pos.append(Vector3(x, 0.4, z))
	_decorate(w, _level_pos, dim)
	# Sentiero di sassolini tra i livelli.
	for i in n - 1:
		var a := _level_pos[i]
		var b := _level_pos[i + 1]
		var steps := int(a.distance_to(b) / 0.55)
		var open := Game.is_level_unlocked(levels[i + 1])
		for k in range(2, steps - 1):
			var p := a.lerp(b, float(k) / steps)
			_sphere(_disc, 0.1, Color(1, 1, 1) if open else Color(0.75, 0.75, 0.75, 1), p + Vector3(0, 0.02, 0))
	for i in n:
		_markers.append(_level_marker(i, levels[i], _level_pos[i]))
	_tim.visible = true
	_selected = clampi(_selected, 0, n - 1)
	_tim.position = _level_pos[_selected] if n > 0 else Vector3.ZERO
	_hop = 0.0
	var tw := _disc.create_tween()
	_disc.scale = Vector3.ONE * 0.85
	tw.tween_property(_disc, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _sky(night: bool, underwater := false) -> void:
	_env.fog_enabled = underwater
	if underwater:
		# In fondo al mare: luce verde-acqua dall'alto e bollicine che salgono.
		_sky_mat.sky_top_color = Color(0.25, 0.7, 0.8)
		_sky_mat.sky_horizon_color = Color(0.05, 0.35, 0.5)
		_sky_mat.ground_horizon_color = Color(0.05, 0.35, 0.5)
		_sky_mat.ground_bottom_color = Color(0.01, 0.08, 0.18)
		_sun.light_energy = 1.1
		_sun.light_color = Color(0.8, 1.0, 0.95)
		_env.ambient_light_energy = 1.0
		_env.fog_light_color = Color(0.08, 0.4, 0.55)
		_env.fog_density = 0.012
		_env.fog_sky_affect = 0.0
		_stars_sky = Node3D.new()
		add_child(_stars_sky)
		var bubbles := CPUParticles3D.new()
		bubbles.amount = 40
		bubbles.lifetime = 6.0
		bubbles.preprocess = 6.0
		bubbles.direction = Vector3.UP
		bubbles.spread = 10.0
		bubbles.initial_velocity_min = 1.0
		bubbles.initial_velocity_max = 2.0
		bubbles.gravity = Vector3.ZERO
		bubbles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		bubbles.emission_box_extents = Vector3(14, 1, 10)
		bubbles.scale_amount_min = 0.5
		bubbles.scale_amount_max = 1.5
		var bubble := SphereMesh.new()
		bubble.radius = 0.1
		bubble.height = 0.2
		var bm := StandardMaterial3D.new()
		bm.albedo_color = Color(0.85, 0.97, 1.0, 0.5)
		bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bm.emission_enabled = true
		bm.emission = Color(0.3, 0.6, 0.7)
		bubble.material = bm
		bubbles.mesh = bubble
		bubbles.position = Vector3(0, -1, 0)
		_stars_sky.add_child(bubbles)
		return
	if night:
		_sky_mat.sky_top_color = Color(0.01, 0.01, 0.05)
		_sky_mat.sky_horizon_color = Color(0.08, 0.08, 0.18)
		_sky_mat.ground_horizon_color = Color(0.08, 0.08, 0.18)
		_sky_mat.ground_bottom_color = Color(0.0, 0.0, 0.02)
		_sun.light_energy = 0.8
		_sun.light_color = Color(0.8, 0.85, 1.0)
		_env.ambient_light_energy = 0.6
		# Stelle: puntini luminosi su una grande sfera.
		_stars_sky = Node3D.new()
		add_child(_stars_sky)
		var rng := RandomNumberGenerator.new()
		rng.seed = 51
		var mat := BaseEnemy.glow(Color(1, 1, 1), 3.0)
		for i in 160:
			var dir := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.2, 1), rng.randf_range(-1, 1)).normalized()
			BaseEnemy.part(_stars_sky, "sphere", Vector3(rng.randf_range(0.08, 0.2), 0, 0), mat, dir * 70.0, Vector3.ZERO, false)
		# La Terra (piatta) vista dalla Luna.
		var earth := Node3D.new()
		earth.position = Vector3(-26, 22, -45)
		earth.rotation_degrees = Vector3(60, 0, 20)
		_stars_sky.add_child(earth)
		_cyl(earth, 5.0, 0.5, Color(0.25, 0.5, 0.9), Vector3.ZERO)
		_cyl(earth, 3.6, 0.55, Color(0.35, 0.7, 0.32), Vector3.ZERO)
	else:
		_sky_mat.sky_top_color = Color(0.3, 0.55, 0.92)
		_sky_mat.sky_horizon_color = Color(0.78, 0.88, 1.0)
		_sky_mat.ground_horizon_color = Color(0.78, 0.88, 1.0)
		_sky_mat.ground_bottom_color = Color(0.55, 0.7, 0.95)
		_sun.light_energy = 1.2
		_sun.light_color = Color(1.0, 0.97, 0.9)
		_env.ambient_light_energy = 1.0


## Alberi, rocce... sparsi sulla terra lontano dal sentiero (sempre uguali).
func _decorate(w: int, avoid: Array[Vector3], dim: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234 + w * 77
	var models: Array = DECOR[mini(w, DECOR.size() - 1)]
	var placed := 0
	var tries := 0
	while placed < 26 and tries < 400:
		tries += 1
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * RADIUS * 0.72
		var p := Vector3(cos(a) * r, 0.4, sin(a) * r)
		var ok := true
		for q in avoid:
			if Vector2(p.x - q.x, p.z - q.z).length() < 1.6:
				ok = false
		# Lascia libero il sentiero tra i livelli.
		if absf(p.z - 0.3) < 1.9 and absf(p.x) < 6.8 and not avoid.is_empty():
			ok = false
		if not ok:
			continue
		var name: String = models[rng.randi() % models.size()]
		var scene := load(KIT % name) as PackedScene
		if scene == null:
			continue
		var m := scene.instantiate() as Node3D
		m.position = p
		m.rotation.y = rng.randf() * TAU
		m.scale = Vector3.ONE * rng.randf_range(0.9, 1.4)
		_disc.add_child(m)
		if dim > 0.0:
			_tint(m, dim)
		placed += 1
	if Game.WORLDS[w].get("underwater", false):
		# Spiaggia: palme, ombrelloni e stelle marine.
		var bulb := BaseEnemy.mat(Color(0.35, 0.75, 0.3))
		var tube := BaseEnemy.mat(Color(0.6, 0.43, 0.27))
		var star := BaseEnemy.mat(Color(1.0, 0.45, 0.35))
		var cloth := BaseEnemy.mat(Color(1.0, 0.35, 0.35))
		for i in 14:
			var a := rng.randf() * TAU
			var r := rng.randf_range(2.0, RADIUS * 0.7)
			var p := Vector3(cos(a) * r, 0.4, sin(a) * r)
			if absf(p.z - 0.3) < 2.0 and absf(p.x) < 6.8:
				continue
			var n := Node3D.new()
			n.position = p
			_disc.add_child(n)
			match i % 3:
				0:
					# Palma: tronco e ciuffo di foglie.
					var h := rng.randf_range(0.9, 1.4)
					BaseEnemy.part(n, "cyl", Vector3(0.06, h, 0.04), tube, Vector3(0, h * 0.5, 0), Vector3(0, 0, 8))
					for k in 5:
						var aa := TAU * k / 5.0
						BaseEnemy.part(n, "box", Vector3(0.12, 0.03, 0.5), bulb,
							Vector3(cos(aa) * 0.2 + 0.07, h - 0.05, sin(aa) * 0.2), Vector3(-20, -rad_to_deg(aa) + 90, 0), false)
				1:
					BaseEnemy.part(n, "cyl", Vector3(0.02, 0.7, 0.02), tube, Vector3(0, 0.35, 0))
					BaseEnemy.part(n, "cone", Vector3(0.35, 0.18, 0), cloth, Vector3(0, 0.72, 0))
				_:
					for k in 5:
						var aa := TAU * k / 5.0
						BaseEnemy.part(n, "box", Vector3(0.1, 0.05, 0.35), star, Vector3(cos(aa), 0.03, sin(aa)) * 0.15, Vector3(0, -rad_to_deg(aa) + 90, 0), false)
	if Game.WORLDS[w].get("night", false):
		# Crateri lunari.
		for i in 7:
			var a := rng.randf() * TAU
			var r := rng.randf_range(2.5, 6.5)
			var p := Vector3(cos(a) * r, 0.41, sin(a) * r)
			if absf(p.z - 0.3) < 2.0 and absf(p.x) < 6.8:
				continue
			_cyl(_disc, rng.randf_range(0.5, 1.0), 0.05, Color(0.5, 0.5, 0.55).darkened(dim), p)


func _tint(node: Node, dim: float) -> void:
	for c in node.find_children("*", "MeshInstance3D", true, false):
		(c as MeshInstance3D).transparency = 0.0
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.4, 0.42, 0.45).darkened(dim * 0.5)
		(c as MeshInstance3D).material_override = mat


## Piattaforma del livello: colore per stato, numero, stelle prese.
func _level_marker(i: int, index: int, pos: Vector3) -> Node3D:
	var open := Game.is_level_unlocked(index)
	var done := Game.is_level_done(index)
	var col := GOLD if done else (Color.WHITE if open else LOCKED)
	var m := Node3D.new()
	m.position = pos
	_disc.add_child(m)
	_cyl(m, 0.95, 0.3, INK, Vector3(0, 0.0, 0))
	_cyl(m, 0.85, 0.34, col, Vector3(0, 0.02, 0))
	if open:
		var l := _label3d(str(i + 1), 160, INK, Color.WHITE)
		l.position = Vector3(0, 0.75, 0.6)
		m.add_child(l)
	else:
		_lock(m, Vector3(0, 0.75, 0.6), 0.55)
	var prog := Game.level_progress(Game.LEVELS[index].path)
	var total := int(prog.get("total_stars", 3))
	var got := int(prog.get("stars", 0))
	if open and total > 0:
		var s := _label3d("★".repeat(got) + "☆".repeat(maxi(total - got, 0)), 130, GOLD, INK)
		s.position = Vector3(0, 0.25, 1.25)
		m.add_child(s)
	if done:
		var flag := (load(KIT % "flag") as PackedScene).instantiate() as Node3D
		flag.position = Vector3(0.6, 0.17, -0.4)
		flag.scale = Vector3.ONE * 0.8
		m.add_child(flag)
	return m


# --- Tim ---------------------------------------------------------------------------

func _build_tim() -> void:
	_tim = Node3D.new()
	_tim.scale = Vector3.ONE * 1.1
	add_child(_tim)
	var flip := Node3D.new()
	flip.position.y = 0.75
	_tim.add_child(flip)
	var model := TIM.instantiate() as Node3D
	model.transform = Transform3D(Basis.from_scale(Vector3(-1.53, 1.53, -1.53)), Vector3(0, -0.75, 0))
	flip.add_child(model)
	var hat := FOIL_HAT.instantiate() as Node3D
	flip.add_child(hat)
	_tim_rig = CharacterRig.new()
	_tim.add_child(_tim_rig)
	_tim_rig.setup(model)
	_tim_rig.head_tilt.arm_scale = 1.35
	var tilt := Basis.from_euler(Vector3(-5.0, 0.0, 4.0) * (PI / 180.0))
	_tim_rig.attach(hat, "Head", Transform3D(tilt, Vector3(0.0, 0.8, 0.0)), _tim)
	_tim_rig.play("Idle_A", 0.0)


## Tim salta sul livello "i" (con un balzo se si sposta).
func select(i: int) -> void:
	if i < 0 or i >= _level_pos.size():
		return
	if i != _selected or _hop <= 0.0:
		_hop_from = _tim.position
		_hop_to = _level_pos[i]
		_hop = 1.0
		_tim_rig.play("Jump_Idle", 0.08)
	_selected = i


func _update_tim(delta: float) -> void:
	if not _tim.visible or _level_pos.is_empty():
		return
	var base := _level_pos[clampi(_selected, 0, _level_pos.size() - 1)] + Vector3(0, 0.19, 0)
	if _hop > 0.0:
		_hop = maxf(_hop - delta * 2.6, 0.0)
		var k := 1.0 - _hop
		var from := _hop_from
		var to := base
		_tim.position = from.lerp(to, k) + Vector3.UP * sin(k * PI) * 1.6
		var d := to - from
		if Vector2(d.x, d.z).length() > 0.1:
			_tim.rotation.y = lerp_angle(_tim.rotation.y, atan2(-d.x, -d.z), 1.0 - exp(-12.0 * delta))
		if _hop == 0.0:
			_tim_rig.play("Idle_A", 0.15)
	else:
		# Saltella sul posto, guardando verso la camera.
		_tim.position = base + Vector3.UP * absf(sin(_time * 3.0)) * 0.12
		_tim.rotation.y = lerp_angle(_tim.rotation.y, PI, 1.0 - exp(-6.0 * delta))


# --- Clic e utilità ----------------------------------------------------------------

## Posizioni sullo schermo (pixel della viewport) delle piattaforme dei livelli.
func level_screen_positions() -> Array[Vector2]:
	var res: Array[Vector2] = []
	for p in _level_pos:
		res.append(_camera.unproject_position(_disc.global_transform * p if _disc else p))
	return res


func _cyl(parent: Node3D, r: float, h: float, color: Color, pos: Vector3, bottom := -1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = r
	mesh.bottom_radius = r if bottom < 0.0 else bottom
	mesh.height = h
	mesh.radial_segments = 64 if r > 3.0 else 24
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	mesh.material = mat
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi


func _sphere(parent: Node3D, r: float, color: Color, pos: Vector3) -> void:
	BaseEnemy.part(parent, "sphere", Vector3(r, 0, 0), BaseEnemy.mat(color, 0.6), pos, Vector3.ZERO, false)


func _lock(parent: Node3D, pos: Vector3, k: float) -> void:
	var lock := Node3D.new()
	lock.position = pos
	lock.scale = Vector3.ONE * k
	parent.add_child(lock)
	var metal := BaseEnemy.mat(Color(0.95, 0.78, 0.3), 0.35, 0.7)
	BaseEnemy.part(lock, "box", Vector3(0.8, 0.65, 0.3), metal, Vector3(0, -0.1, 0))
	BaseEnemy.part(lock, "torus", Vector3(0.22, 0.32, 0), BaseEnemy.mat(Color(0.7, 0.72, 0.78), 0.3, 0.8),
		Vector3(0, 0.25, 0), Vector3(90, 0, 0))
	BaseEnemy.part(lock, "sphere", Vector3(0.08, 0, 0), BaseEnemy.mat(INK, 0.6), Vector3(0, -0.08, 0.16), Vector3.ZERO, false)
	var tw := lock.create_tween().set_loops()
	tw.tween_property(lock, "rotation:y", 0.35, 1.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(lock, "rotation:y", -0.35, 1.6).set_trans(Tween.TRANS_SINE)


func _label3d(text: String, size: int, color: Color, outline: Color) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.outline_size = maxi(size / 6, 8)
	l.modulate = color
	l.outline_modulate = outline
	l.pixel_size = 0.005
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = false
	return l
