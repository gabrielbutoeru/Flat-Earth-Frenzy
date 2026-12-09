@tool
class_name WeatherBalloon
extends BaseEnemy
## Sonda Meteo Pallone: pallone bianco con fascia arancione, scatola di sensori
## appesa sotto e una faccia imbronciata. Oscilla lentamente avanti e indietro
## lungo "sway_axis".
## - Atterrandoci sopra fa da trampolino: rimbalzo alto, senza esplodere.
## - Toccato di lato si gonfia per 0,4 s ed esplode: l'onda d'urto fa male a
##   chi è ancora vicino. Dopo un po' ricompare dov'era.
## - Salendo (con un salto o un rimbalzo) lo si attraversa senza farlo scoppiare.
## - Colpito con la livella scoppia subito (senza onda d'urto).
## Il nodo sta al centro del pallone.

## Direzione dell'oscillazione (globale; anche in verticale).
@export var sway_axis := Vector3.UP
## Ampiezza dell'oscillazione (m per parte; 0 = fermo).
@export var sway_amplitude := 1.2
@export_range(0.5, 12.0, 0.1) var sway_period := 4.0
@export_range(0.0, 1.0, 0.01) var phase := 0.0
## Rimbalzo saltandoci sopra.
@export var bounce_velocity := 19.0
@export var inflate_time := 0.4
## Raggio dell'onda d'urto (m).
@export var blast_radius := 2.6
## Secondi prima di ricomparire dopo lo scoppio.
@export var respawn_time := 4.0

const R := 0.95

var _home := Vector3.ZERO
var _t := 0.0
var _inflate := -1.0
var _popped := false
var _cooldown := 0.0
var _area: Area3D
var _balloon: Node3D
var _blast: MeshInstance3D
var _blast_mat: StandardMaterial3D


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	collision_layer = 0
	collision_mask = 0
	_home = global_position
	_t = phase * sway_period


func _build() -> void:
	_balloon = Node3D.new()
	model.add_child(_balloon)
	var white := mat(Color(0.97, 0.97, 0.95), 0.45)
	var orange := mat(Color(1.0, 0.5, 0.12), 0.6)
	var ink := mat(Color(0.08, 0.08, 0.12), 0.5)
	part(_balloon, "sphere", Vector3(R, R * 2.1, 0), white)
	part(_balloon, "cyl", Vector3(R * 1.045, 0.24, 0), orange, Vector3(0, -0.12, 0))
	part(_balloon, "cone", Vector3(0.16, 0.22, 0), white, Vector3(0, -R - 0.05, 0), Vector3(180, 0, 0))
	# Faccia imbronciata (sul davanti, -Z).
	for sx in [-1.0, 1.0]:
		part(_balloon, "sphere", Vector3(0.1, 0.16, 0), ink, Vector3(0.27 * sx, 0.22, -R * 0.93))
		part(_balloon, "capsule", Vector3(0.035, 0.3, 0), ink,
			Vector3(0.27 * sx, 0.42, -R * 0.86), Vector3(0, 0, 90 + 22 * sx))
	part(_balloon, "capsule", Vector3(0.035, 0.22, 0), ink, Vector3(-0.08, -0.06, -R * 0.94), Vector3(0, 0, 60))
	part(_balloon, "capsule", Vector3(0.035, 0.22, 0), ink, Vector3(0.08, -0.06, -R * 0.94), Vector3(0, 0, -60))
	# Filo e scatola dei sensori.
	part(model, "cyl", Vector3(0.015, 0.75, 0), ink, Vector3(0, -R - 0.5, 0), Vector3.ZERO, false)
	var box := part(model, "box", Vector3(0.36, 0.3, 0.3), mat(Color(0.75, 0.78, 0.8), 0.4, 0.4),
		Vector3(0, -R - 1.0, 0))
	part(box, "box", Vector3(0.2, 0.08, 0.02), glow(Color(0.3, 1.0, 0.5), 1.2), Vector3(0, 0.03, -0.16))
	part(box, "cyl", Vector3(0.012, 0.35, 0), ink, Vector3(0.12, -0.3, 0))

	_area = Area3D.new()
	_area.name = "Hurtbox"
	_area.collision_layer = 0
	_area.collision_mask = 2
	_area.monitorable = false
	var shape := SphereShape3D.new()
	shape.radius = R + 0.2
	var col := CollisionShape3D.new()
	col.shape = shape
	_area.add_child(col)
	add_child(_area)

	# Onda d'urto (riusata a ogni scoppio).
	_blast = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	_blast_mat = StandardMaterial3D.new()
	_blast_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_blast_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_blast_mat.albedo_color = Color(1, 0.75, 0.35, 0.0)
	sm.material = _blast_mat
	_blast.mesh = sm
	_blast.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_blast.visible = false
	add_child(_blast)


func _physics_process(delta: float) -> void:
	_t += delta
	if sway_amplitude > 0.0 and sway_axis.length() > 0.01:
		var off := sway_axis.normalized() * sway_amplitude * sin(TAU * _t / sway_period)
		global_position = onto_plane(_home + off)
	_cooldown = maxf(_cooldown - delta, 0.0)
	if _popped:
		return
	# Ondeggia un po' anche da fermo.
	_balloon.rotation.z = sin(_t * 1.7) * 0.06

	if _inflate >= 0.0:
		_inflate += delta
		var k := _inflate / inflate_time
		_balloon.scale = Vector3.ONE * (1.0 + 0.4 * k) + Vector3(sin(_inflate * 60.0), 0, cos(_inflate * 55.0)) * 0.05 * k
		if _inflate >= inflate_time:
			_explode(true)
		return

	for body in _area.get_overlapping_bodies():
		var player := body as Player
		if player == null or player._dying:
			continue
		var feet := player.global_position.y - global_position.y
		if player.velocity.y <= 1.0 and feet > R * 0.25:
			if _cooldown <= 0.0:
				_cooldown = 0.25
				player.bounce(bounce_velocity)
				Sfx.play_at(self, Sfx.tone(260.0, 0.22, 380.0, 0.3))
				var tw := create_tween()
				tw.tween_property(_balloon, "scale", Vector3(1.25, 0.7, 1.25), 0.07)
				tw.tween_property(_balloon, "scale", Vector3.ONE, 0.45) \
					.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		elif _cooldown <= 0.0 and player.velocity.y <= 1.0:
			# Salendo lo si attraversa (si arriva da sotto per atterrarci sopra);
			# di lato, camminando o cadendo, si gonfia ed esplode.
			_start_inflate()


func _start_inflate() -> void:
	_inflate = 0.0
	Sfx.play_at(self, Sfx.tone(300.0, inflate_time, 900.0, 0.22))
	EnemyRoutine.pop_icon(self, "!", R + 0.7, Color(1.0, 0.35, 0.15))


func hit_by_weapon(_from: Vector3) -> void:
	if not _popped:
		_explode(false)


func _explode(harmful: bool) -> void:
	_popped = true
	_inflate = -1.0
	_balloon.scale = Vector3.ONE
	model.visible = false
	Sfx.play_at(self, Sfx.noise(0.4, 9.0, 0.7))
	_confetti()
	if harmful:
		var player := get_player()
		if player and player.global_position.distance_to(global_position) < blast_radius + 0.4:
			player.take_damage(global_position)
		_blast.visible = true
		_blast.scale = Vector3.ONE * 0.4
		_blast_mat.albedo_color.a = 0.55
		var tw := create_tween().set_parallel()
		tw.tween_property(_blast, "scale", Vector3.ONE * blast_radius, 0.22).set_ease(Tween.EASE_OUT)
		tw.tween_property(_blast_mat, "albedo_color:a", 0.0, 0.3)
		tw.chain().tween_callback(_blast.hide)
	get_tree().create_timer(respawn_time, false).timeout.connect(_respawn)


func _respawn() -> void:
	if not is_inside_tree():
		return
	_popped = false
	model.visible = true
	model.scale = Vector3.ONE * 0.05
	var tw := create_tween()
	tw.tween_property(model, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _confetti() -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 18
	p.lifetime = 0.7
	p.spread = 180.0
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 8.0
	p.gravity = Vector3(0, -12, 0)
	var m := BoxMesh.new()
	m.size = Vector3(0.14, 0.02, 0.1)
	m.material = mat(Color(0.97, 0.97, 0.95))
	p.mesh = m
	p.color = Color.WHITE
	get_tree().current_scene.add_child(p)
	p.global_position = global_position
	p.emitting = true
	get_tree().create_timer(1.2).timeout.connect(p.queue_free)
