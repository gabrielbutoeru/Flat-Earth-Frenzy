@tool
class_name Reptilian
extends BaseEnemy
## Rettiliano Infiltrato: di base è uno scienziato in camice dall'aria
## innocua (modello "scientist"). Solo un lampo verde che ogni tanto gli passa
## addosso lo tradisce.
## Quando Tim arriva entro "reveal_radius" si alza un vortice verde: lo
## scienziato gira su se stesso, si "stringe" e al culmine diventa il
## rettiliano (modello "reptilian"), che poi carica comunque: anche se Tim
## nel frattempo è uscito dal raggio, scatta verso l'ultimo punto in cui l'ha
## visto dentro il raggio.
## Si sconfigge con la livella mentre si trasforma o quando riprende fiato
## dopo lo scatto; durante lo scatto la livella non basta.
## Saltargli in testa funziona sempre.
## Dopo ogni carica riprende fiato: se Tim è ancora nel raggio ricarica,
## altrimenti torna scienziato con un altro vortice e se ne torna al suo posto.

enum State { TRAVESTITO, RIVELA, SCATTO, FIATONE, TORNA }

const SCIENTIST := preload("res://assets/reptilian/scientist.fbx")
const REPTILE := preload("res://assets/reptilian/reptilian.fbx")
const MODEL_SCALE := 1.85
const VORTEX_GREEN := Color(0.35, 1.0, 0.3)

@export var reveal_radius := 7.0
## Durata della trasformazione (finestra in cui la livella lo sconfigge).
@export var reveal_time := 0.9
@export var dash_speed := 13.0
## Durata massima di una carica (si ferma prima se arriva al bersaglio).
@export var dash_time := 0.9
## Secondi senza fiato dopo lo scatto (di nuovo vulnerabile).
@export var recover_time := 1.1
@export var walk_speed := 2.0
## Oltre reveal_radius + questo margine Tim è "fuori portata": torna umano.
@export var leave_margin := 0.75

var _home := Vector3.ZERO
var _home_yaw := 0.0
var _dash_dir := Vector3.ZERO
## Metri che mancano al bersaglio della carica.
var _dash_left := 0.0
## Ultima posizione di Tim vista dentro il raggio (bersaglio della carica).
var _last_seen := Vector3.ZERO
var _state := State.TRAVESTITO
## Contenitori dei due modelli (scala e giro della trasformazione).
var _sci_holder: Node3D
var _rep_holder: Node3D
var _sci_rig: CharacterRig
var _rep_rig: CharacterRig
var _reptile_shown := false
var _vortex: Node3D
var _vortex_mat: StandardMaterial3D
var _vortex_light: OmniLight3D
var _sparks: CPUParticles3D
var _tell_mat: StandardMaterial3D
var _morph_tween: Tween


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	_home = global_position
	_home_yaw = _yaw
	hurtbox.harmful = false
	_sci_rig = _make_rig(_sci_holder.get_child(0) as Node3D)
	_rep_rig = _make_rig(_rep_holder.get_child(0) as Node3D)
	_play("Idle_A", 0.0)


func _make_rig(fbx: Node3D) -> CharacterRig:
	var rig := CharacterRig.new()
	add_child(rig)
	rig.setup(fbx)
	# Stesse correzioni delle braccia dell'agente (stesso tipo di modello).
	rig.head_tilt.arm_scale = 1.1
	rig.head_tilt.arm_weight = 1.0
	rig.head_tilt.arm_side_angle = deg_to_rad(12.0)
	rig.head_tilt.elbow_bend = deg_to_rad(14.0)
	return rig


func _build() -> void:
	add_body_capsule(0.38, 1.7)
	_sci_holder = _holder(SCIENTIST)
	_rep_holder = _holder(REPTILE)
	_rep_holder.visible = false
	# Indizio: un velo verde che lampeggia sopra il camice.
	_tell_mat = StandardMaterial3D.new()
	_tell_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_tell_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_tell_mat.albedo_color = Color(VORTEX_GREEN, 0.0)
	for mi: MeshInstance3D in _sci_holder.find_children("*", "MeshInstance3D", true, false):
		mi.material_overlay = _tell_mat
	_build_vortex()
	add_hurtbox(_capsule(0.5, 1.8), Vector3(0, 0.95, 0), 0.35)


func _holder(scene: PackedScene) -> Node3D:
	var h := Node3D.new()
	model.add_child(h)
	var fbx := scene.instantiate() as Node3D
	fbx.transform = Transform3D(Basis.from_scale(Vector3(-MODEL_SCALE, MODEL_SCALE, -MODEL_SCALE)), Vector3.ZERO)
	h.add_child(fbx)
	return h


## Vortice: tre nastri a spirale verdi luminosi, una luce e delle scintille.
func _build_vortex() -> void:
	_vortex = Node3D.new()
	_vortex.visible = false
	add_child(_vortex)
	_vortex_mat = StandardMaterial3D.new()
	_vortex_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_vortex_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_vortex_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_vortex_mat.vertex_color_use_as_albedo = true
	_vortex_mat.albedo_color = Color(1, 1, 1, 1)
	for k in 3:
		var mi := MeshInstance3D.new()
		mi.mesh = _helix_mesh(TAU * k / 3.0)
		mi.material_override = _vortex_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_vortex.add_child(mi)
	_vortex_light = OmniLight3D.new()
	_vortex_light.light_color = VORTEX_GREEN
	_vortex_light.light_energy = 0.0
	_vortex_light.omni_range = 5.0
	_vortex_light.position.y = 1.0
	add_child(_vortex_light)
	_sparks = CPUParticles3D.new()
	_sparks.emitting = false
	_sparks.one_shot = true
	_sparks.amount = 40
	_sparks.lifetime = 0.8
	_sparks.explosiveness = 0.7
	_sparks.position.y = 1.0
	_sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_sparks.emission_sphere_radius = 0.6
	_sparks.direction = Vector3.UP
	_sparks.spread = 180.0
	_sparks.initial_velocity_min = 2.0
	_sparks.initial_velocity_max = 4.5
	_sparks.gravity = Vector3(0, -3.0, 0)
	_sparks.scale_amount_min = 0.5
	_sparks.scale_amount_max = 1.0
	var dot := SphereMesh.new()
	dot.radius = 0.05
	dot.height = 0.1
	dot.radial_segments = 6
	dot.rings = 3
	var dot_mat := StandardMaterial3D.new()
	dot_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dot_mat.albedo_color = Color(0.7, 1.0, 0.5)
	dot.material = dot_mat
	_sparks.mesh = dot
	add_child(_sparks)


## Nastro a spirale attorno all'asse Y: più largo in basso, sfuma alle estremità.
static func _helix_mesh(phase: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var n := 48
	for i in n + 1:
		var t := float(i) / n
		var a := phase + t * TAU * 2.2
		var r := lerpf(0.85, 0.45, t)
		var y := t * 2.3
		var alpha := sin(t * PI) * 0.85
		var c := Color(VORTEX_GREEN.r, VORTEX_GREEN.g, VORTEX_GREEN.b, alpha)
		var p := Vector3(cos(a) * r, y, sin(a) * r)
		st.set_color(c)
		st.add_vertex(p + Vector3.UP * 0.14)
		st.set_color(c)
		st.add_vertex(p - Vector3.UP * 0.14)
	return st.commit()


func _capsule(r: float, h: float) -> CapsuleShape3D:
	var s := CapsuleShape3D.new()
	s.radius = r
	s.height = h
	return s


func _physics_process(delta: float) -> void:
	_state_time += delta
	var player := get_player()
	var speed := 0.0
	var desired_yaw := _yaw
	var forward := -global_basis.z

	# Il lampo verde ogni tanto (solo travestito: è l'indizio).
	var tell := _state == State.TRAVESTITO and fmod(_state_time + 0.37, 2.6) < 0.18
	_tell_mat.albedo_color.a = 0.45 if tell else 0.0
	if _vortex.visible:
		_vortex.rotation.y += delta * 13.0

	match _state:
		State.TRAVESTITO:
			if player and _near(player, reveal_radius):
				_reveal()
		State.RIVELA:
			# Carica comunque, anche se Tim esce dal raggio: punta all'ultima
			# posizione in cui l'ha visto dentro.
			if _in_range(player):
				_last_seen = onto_plane(player.global_position)
			desired_yaw = yaw_to(_last_seen)
			if _state_time >= reveal_time:
				_dash_dir = forward
				var to := _last_seen - global_position
				to.y = 0.0
				_dash_left = to.length()
				if _dash_left > 0.1:
					_dash_dir = to.normalized()
				_set_state(State.SCATTO)
		State.SCATTO:
			desired_yaw = atan2(-_dash_dir.x, -_dash_dir.z)
			speed = dash_speed if ground_ahead(_dash_dir, 0.8) and _dash_left > 0.0 else 0.0
			speed = minf(speed, _dash_left / delta)
			_dash_left -= speed * delta
			forward = _dash_dir
			model.rotation.x = -0.25
			if _state_time >= dash_time or speed == 0.0:
				model.rotation.x = 0.0
				_set_state(State.FIATONE)
				EnemyRoutine.pop_icon(self, "~", 2.0, Color(0.7, 1.0, 0.6))
		State.FIATONE:
			if _state_time >= recover_time:
				if _in_range(player):
					_last_seen = onto_plane(player.global_position)
					_set_state(State.RIVELA)  # è già rettiliano: ricarica
					hurtbox.harmful = true
				else:
					_to_human()
		State.TORNA:
			var to := _home - global_position
			to.y = 0.0
			if to.length() < 0.2:
				desired_yaw = _home_yaw
				if absf(angle_difference(_yaw, _home_yaw)) < 0.1:
					_set_state(State.TRAVESTITO)
			else:
				desired_yaw = yaw_to(_home)
				speed = walk_speed
				forward = to.normalized()
			if player and _near(player, reveal_radius):
				_reveal()

	turn_towards(desired_yaw, delta, 14.0 if _state == State.SCATTO else turn_speed)
	velocity.x = forward.x * speed
	velocity.z = forward.z * speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	move_enemy()
	_animate(speed)


func _animate(speed: float) -> void:
	match _state:
		State.TRAVESTITO:
			_play("Idle_A", 0.25)
		State.RIVELA:
			_play("Melee_Unarmed_Idle" if _reptile_shown else "Idle_B", 0.15)
		State.SCATTO:
			_play("Running_A", 0.1, 1.5)
		State.FIATONE:
			_play("Idle_B", 0.2)
		State.TORNA:
			if speed > 0.1:
				_play("Walking_A", 0.2, speed / 1.6)
			else:
				_play("Idle_A", 0.25)
	var swing := deg_to_rad(26.0) if speed > 0.1 else 0.0
	_sci_rig.head_tilt.arm_swing = swing
	_rep_rig.head_tilt.arm_swing = swing


## La stessa animazione su tutti e due i modelli (così al cambio la posa combacia).
func _play(anim_name: String, blend: float, speed := 1.0) -> void:
	_sci_rig.play(anim_name, blend, speed)
	_rep_rig.play(anim_name, blend, speed)


func _near(player: Player, r: float) -> bool:
	var d := player.global_position - global_position
	return absf(d.y) < 2.0 and Vector2(d.x, d.z).length() < r


func _set_state(state: State) -> void:
	_state = state
	_state_time = 0.0


func _reveal() -> void:
	var player := get_player()
	_last_seen = onto_plane(player.global_position) if player else global_position
	_set_state(State.RIVELA)
	hurtbox.harmful = true
	Sfx.play_at(self, Sfx.noise(reveal_time, 2.0, 0.35, 3))
	EnemyRoutine.pop_icon(self, "!", 2.3, Color(0.4, 1.0, 0.3))
	_morph(true, reveal_time)


func _in_range(player: Player) -> bool:
	return player != null and _near(player, reveal_radius + leave_margin)


## Tim è lontano: torna scienziato (vortice) e se ne va al suo posto.
func _to_human() -> void:
	_set_state(State.TORNA)
	hurtbox.harmful = false
	model.rotation.x = 0.0
	_morph(false, 0.7)


## Trasformazione nel vortice verde: il modello visibile gira e si stringe,
## al culmine (lampo e scintille) si scambia con l'altro, che si riapre.
func _morph(to_reptile: bool, duration: float) -> void:
	if _morph_tween:
		_morph_tween.kill()
	var from := _rep_holder if _reptile_shown else _sci_holder
	var to := _rep_holder if to_reptile else _sci_holder
	var half := duration * 0.5
	var thin := Vector3(0.08, 1.12, 0.08)
	_vortex.visible = true
	_vortex.scale = Vector3(0.2, 0.2, 0.2)
	_vortex_mat.albedo_color.a = 1.0
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_morph_tween = tw
	tw.set_parallel()
	tw.tween_property(_vortex, "scale", Vector3.ONE, half).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_vortex_light, "light_energy", 3.0, half)
	tw.tween_property(from, "scale", thin, half).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(from, "rotation:y", TAU * 1.5, half).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func() -> void:
		from.visible = false
		from.scale = Vector3.ONE
		from.rotation.y = 0.0
		to.visible = true
		to.scale = thin
		to.rotation.y = -TAU * 1.5
		_reptile_shown = to_reptile
		_sparks.restart()
		_vortex_light.light_energy = 6.0)
	tw.chain().set_parallel()
	tw.tween_property(to, "scale", Vector3.ONE, half).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(to, "rotation:y", 0.0, half).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_vortex, "scale", Vector3(1.4, 0.05, 1.4), half).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(_vortex_mat, "albedo_color:a", 0.0, half)
	tw.tween_property(_vortex_light, "light_energy", 0.0, half)
	tw.chain().tween_callback(func() -> void: _vortex.visible = false)


## Per le comparse (vedi RollingBoulder): subito rettiliano, senza vortice.
func show_as_reptile() -> void:
	_sci_holder.visible = false
	_rep_holder.visible = true
	_reptile_shown = true


## Livella: funziona solo mentre si trasforma e mentre riprende fiato.
func hit_by_weapon(from: Vector3) -> void:
	if _dead:
		return
	if _state == State.RIVELA or _state == State.FIATONE:
		defeat_fly(from)
	elif _state == State.TRAVESTITO or _state == State.TORNA:
		_reveal()  # colto sul fatto: si rivela subito
	else:
		clank(global_position + Vector3.UP * 1.2)
