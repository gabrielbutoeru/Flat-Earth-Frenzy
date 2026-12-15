class_name VisualPolish
extends RefCounted
## Rifinitura grafica comune a tutti i livelli, applicata da level.gd al
## caricamento (così i 10 livelli restano coerenti senza ritoccarli uno a uno):
## - sole caldo con ombre morbide e senza "acne";
## - ombre fredde (luce ambiente azzurrina) per il contrasto caldo/freddo;
## - tonemapper AgX (tinte fedeli), saturazione e contrasto un filo più alti;
## - glow solo sugli oggetti che brillano davvero (soglia HDR 1);
## - nebbia di distanza tinta come l'orizzonte, per staccare i piani;
## - luce di bordo (rim) su Tim, nemici e collezionabili, per leggerli meglio;
## - pulviscolo/polline che fluttua attorno a Tim.
## SSAO e nebbia volumetrica esistono solo nel renderer Forward+: qui vengono
## accesi solo se il gioco gira con quello (oggi PC = Mobile, web = Compatibility).

const WARM_SUN := Color(1.0, 0.93, 0.8)
const COOL_AMBIENT := Color(0.62, 0.72, 0.95)

## Materiali con il rim già aggiunto (originale -> copia), condivisi tra le
## istanze: cento monete usano ancora un solo materiale.
static var _rim_cache := {}


static func apply(level: Node3D) -> void:
	var forward_plus := RenderingServer.get_current_rendering_method() == "forward_plus"
	var night := false
	for we: WorldEnvironment in level.find_children("*", "WorldEnvironment", true, false):
		if we.environment:
			we.environment = we.environment.duplicate()
			night = _environment(we.environment, forward_plus)
	for light: DirectionalLight3D in level.find_children("*", "DirectionalLight3D", true, false):
		_sun(light)
	_rim_all.call_deferred(level)
	var player := level.get_tree().get_first_node_in_group("player") as Node3D
	if player:
		player.add_child(_motes(night))


## Ritorna vero se il livello è "notturno" (cielo nero: la Luna).
static func _environment(env: Environment, forward_plus: bool) -> bool:
	var sky_mat := env.sky.sky_material as ProceduralSkyMaterial if env.sky else null
	# Notte: cielo procedurale scuro, oppure un cielo a shader (quello lunare).
	var night := (sky_mat != null and sky_mat.sky_top_color.get_luminance() < 0.12) 		or (env.sky != null and env.sky.sky_material is ShaderMaterial)
	# Colori: AgX tiene le tinte fedeli (ACES rendeva arancione la pelle di Tim);
	# saturazione e contrasto ridanno corpo ai colori.
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.0
	env.tonemap_white = 16.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.08
	env.adjustment_contrast = 1.06
	env.adjustment_brightness = 1.0
	# Glow: brillano solo le cose sopra la soglia HDR (emissivi, monete, stelle).
	env.glow_enabled = true
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.glow_hdr_threshold = 1.0
	env.glow_hdr_scale = 1.0
	env.glow_intensity = 0.42
	env.glow_bloom = 0.0
	# Ombre fredde: il cielo illumina l'ambiente, con una punta d'azzurro.
	if env.ambient_light_source == Environment.AMBIENT_SOURCE_SKY:
		env.ambient_light_color = COOL_AMBIENT
		env.ambient_light_sky_contribution = 0.8
		env.ambient_light_energy = 1.0
	# Nebbia di distanza tinta come l'orizzonte (leggera: l'area di gioco resta
	# nitida, lo sfondo si stacca).
	if not night:
		if not env.fog_enabled:
			env.fog_enabled = true
			env.fog_density = 0.0035
			env.fog_sky_affect = 0.0
			if sky_mat:
				env.fog_light_color = sky_mat.sky_horizon_color
		env.fog_aerial_perspective = 0.35
	if forward_plus:
		env.ssao_enabled = true
		env.ssao_radius = 1.2
		env.ssao_intensity = 1.6
		env.ssao_power = 1.4
		env.ssao_detail = 0.5
		if not night:
			env.volumetric_fog_enabled = true
			env.volumetric_fog_density = 0.008
			env.volumetric_fog_albedo = env.fog_light_color
			env.volumetric_fog_length = 80.0
	return night


static func _sun(light: DirectionalLight3D) -> void:
	# Sole "bianco" di default -> caldo e dorato; quelli già colorati restano.
	var c := light.light_color
	if c.r > 0.97 and c.g > 0.97 and c.b > 0.97:
		light.light_color = WARM_SUN
	light.shadow_enabled = true
	light.shadow_blur = 1.5
	# Bias calibrati sulla scala dei livelli (blocchi da ~4 m, Tim alto 1,5 m):
	# niente acne sui pavimenti e l'ombra resta attaccata ai piedi.
	light.shadow_bias = 0.04
	light.shadow_normal_bias = 1.2
	light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	light.directional_shadow_blend_splits = true


# --- Luce di bordo ------------------------------------------------------------------

static func _rim_all(level: Node) -> void:
	var tree := level.get_tree()
	if tree == null:
		return
	for group in ["player", "enemies", "coins", "stars"]:
		for n in tree.get_nodes_in_group(group):
			# Su Tim un bordo leggero e bianco: col colore della pelle diventerebbe arancione.
			if group == "player":
				add_rim(n, 0.12, 0.0)
			else:
				add_rim(n, 0.3)


## Aggiunge una luce di bordo ai materiali standard di "root" (gli shader
## personalizzati, es. la camicia a quadretti, restano com'erano).
static func add_rim(root: Node, amount := 0.3, tint := 0.5) -> void:
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(s) as StandardMaterial3D
			if mat == null or mat.rim_enabled or mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				continue
			if not _rim_cache.has(mat):
				var copy := mat.duplicate() as StandardMaterial3D
				copy.rim_enabled = true
				copy.rim = amount
				copy.rim_tint = tint
				_rim_cache[mat] = copy
			mi.set_surface_override_material(s, _rim_cache[mat])


# --- Pulviscolo ----------------------------------------------------------------------

## Granelli di polline (o polvere lunare) che fluttuano attorno a Tim: pochi,
## piccoli e su CPU, leggeri anche su telefono e web.
static func _motes(night: bool) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Pulviscolo"
	p.amount = 28
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(14, 5, 14)
	p.position = Vector3(0, 3, 0)
	p.direction = Vector3(0.3, 1, 0.2)
	p.spread = 180.0
	p.gravity = Vector3(0, -0.05, 0)
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 0.35
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.3
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0))
	curve.add_point(Vector2(0.2, 1))
	curve.add_point(Vector2(0.8, 1))
	curve.add_point(Vector2(1, 0))
	p.scale_amount_curve = curve
	var mesh := SphereMesh.new()
	mesh.radius = 0.035
	mesh.height = 0.07
	mesh.radial_segments = 8
	mesh.rings = 4
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.8, 0.85, 1.0) if night else Color(1.0, 0.95, 0.75)
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = 1.4
	# Vicino alla camera i granelli sparirebbero in macchie enormi: svaniscono.
	mat.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	mat.distance_fade_min_distance = 3.0
	mat.distance_fade_max_distance = 6.0
	mesh.material = mat
	p.mesh = mesh
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p
