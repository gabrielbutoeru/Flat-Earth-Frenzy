@tool
class_name CameramanNasa
extends BaseEnemy
## Cameraman NASA (Mondo 1, Studio 51): un operatore chibi in tuta spaziale
## bianca con la visiera dorata, dietro una cinepresa d'epoca su treppiede.
## Torretta fissa: ruota lentamente verso Tim e ogni "shot_interval" secondi
## scatta un flash abbagliante sparando una sfera di luce lenta che rimbalza
## una volta sul pavimento.
## - La sfera si può schivare o ribattere con la livella (torna indietro e lo
##   sconfigge).
## - Da davanti la livella sbatte sulla cinepresa: va colpito alle spalle o
##   con lo schianto a terra (un salto normale in testa rimbalza e basta).

@export var detect_radius := 13.0
@export var shot_interval := 2.5
@export var shot_speed := 5.0
## Gradi al secondo con cui la cinepresa segue Tim.
@export var aim_turn_speed := 55.0
@export_range(0.0, 1.0, 0.01) var phase := 0.0

const WARN := 0.55

var _timer := 0.0
var _pool: Array[EnemyShot] = []
var _rig: Node3D  # cinepresa + operatore (ruotano insieme sul treppiede)
var _lens_mat: StandardMaterial3D
var _flash: MeshInstance3D
var _flash_mat: StandardMaterial3D
var _reels: Array[Node3D] = []
var _arm: Node3D


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	_timer = shot_interval * (1.0 - phase) + 0.6
	hurtbox.stomp_needs_pound = true
	hurtbox.bounced_off.connect(func(_p): clank(hurtbox.global_position + Vector3.UP * 0.6))
	_pool = EnemyShot.make_pool(self, 3, _make_ball)


func _build() -> void:
	add_body_capsule(0.55, 1.6)
	var white := mat(Color(0.95, 0.95, 0.96), 0.6)
	var grey := mat(Color(0.55, 0.57, 0.6), 0.5, 0.4)
	var dark := mat(Color(0.12, 0.12, 0.14), 0.4, 0.3)
	var gold := mat(Color(1.0, 0.75, 0.2), 0.15, 0.9)
	var red := mat(Color(0.85, 0.15, 0.15), 0.5)
	var blue := mat(Color(0.15, 0.3, 0.75), 0.5)
	# Treppiede (fermo).
	for i in 3:
		var pivot := Node3D.new()
		pivot.position = Vector3(0, 1.05, -0.35)
		pivot.rotation = Vector3(0, TAU * i / 3.0 + 0.5, 0)
		model.add_child(pivot)
		part(pivot, "cyl", Vector3(0.035, 1.15, 0.03), grey, Vector3(0, -0.54, 0.2), Vector3(-20, 0, 0))
	# Parte girevole: cinepresa davanti (-Z), operatore dietro.
	_rig = Node3D.new()
	_rig.name = "Rig"
	model.add_child(_rig)
	var cam := Node3D.new()
	cam.position = Vector3(0, 1.2, -0.35)
	_rig.add_child(cam)
	part(cam, "box", Vector3(0.34, 0.36, 0.62), dark)
	part(cam, "cyl", Vector3(0.12, 0.26, 0.15), grey, Vector3(0, 0, -0.42), Vector3(90, 0, 0))
	_lens_mat = glow(Color(0.85, 0.95, 1.0), 0.6)
	part(cam, "cyl", Vector3(0.11, 0.02, 0.11), _lens_mat, Vector3(0, 0, -0.56), Vector3(90, 0, 0))
	# Bobine (due dischi sopra, girano).
	for z in [-0.12, 0.2]:
		var reel := Node3D.new()
		reel.position = Vector3(0, 0.36, z)
		cam.add_child(reel)
		part(reel, "cyl", Vector3(0.19, 0.05, 0.19), dark, Vector3.ZERO, Vector3(0, 0, 90))
		part(reel, "box", Vector3(0.06, 0.3, 0.05), grey, Vector3.ZERO)
		_reels.append(reel)
	# Lampada del flash sopra la cinepresa.
	part(cam, "cyl", Vector3(0.1, 0.12, 0.13), grey, Vector3(0.22, 0.2, -0.2), Vector3(90, 0, 0))
	# Operatore chibi.
	var op := Node3D.new()
	op.position = Vector3(0, 0, 0.35)
	_rig.add_child(op)
	for sx in [-1.0, 1.0]:
		part(op, "capsule", Vector3(0.12, 0.5, 0), white, Vector3(0.14 * sx, 0.28, 0))
		part(op, "box", Vector3(0.2, 0.12, 0.28), grey, Vector3(0.14 * sx, 0.05, -0.03))
	part(op, "box", Vector3(0.6, 0.55, 0.45), white, Vector3(0, 0.78, 0))
	part(op, "box", Vector3(0.62, 0.08, 0.47), red, Vector3(0, 0.56, 0))
	part(op, "box", Vector3(0.14, 0.14, 0.02), blue, Vector3(0.15, 0.9, -0.235))  # toppa
	part(op, "box", Vector3(0.44, 0.5, 0.2), white, Vector3(0, 0.82, 0.32))  # zaino
	_arm = Node3D.new()
	_arm.position = Vector3(0.36, 1.0, 0)
	op.add_child(_arm)
	part(_arm, "capsule", Vector3(0.1, 0.5, 0), white, Vector3(0, 0, -0.22), Vector3(-80, 0, 0))
	part(_arm, "sphere", Vector3(0.11, 0, 0), grey, Vector3(0, 0, -0.46))
	part(op, "capsule", Vector3(0.1, 0.5, 0), white, Vector3(-0.36, 0.85, -0.1), Vector3(-30, 0, 0))
	var head := Node3D.new()
	head.position = Vector3(0, 1.38, 0)
	op.add_child(head)
	part(head, "sphere", Vector3(0.38, 0.74, 0), white)
	var visor := part(head, "sphere", Vector3(0.3, 0.5, 0), gold, Vector3(0, 0.0, -0.16))
	visor.scale = Vector3(1.0, 0.85, 0.75)
	part(head, "cyl", Vector3(0.02, 0.22, 0.02), grey, Vector3(0.18, 0.4, 0))
	part(head, "sphere", Vector3(0.045, 0, 0), red, Vector3(0.18, 0.52, 0))
	# Flash (piatto, rivolto alla camera).
	_flash_mat = StandardMaterial3D.new()
	_flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_flash_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_flash_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_flash_mat.albedo_color = Color(1, 1, 0.9, 0.0)
	_flash_mat.albedo_texture = _star_texture()
	var quad := QuadMesh.new()
	quad.size = Vector2(2.4, 2.4)
	quad.material = _flash_mat
	_flash = MeshInstance3D.new()
	_flash.mesh = quad
	_flash.position = Vector3(0, 0, -0.6)
	_flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam.add_child(_flash)

	add_hurtbox(_capsule(0.6, 1.9), Vector3(0, 0.95, 0.2), 0.45)


func _capsule(r: float, h: float) -> CapsuleShape3D:
	var s := CapsuleShape3D.new()
	s.radius = r
	s.height = h
	return s


## Stella del flash: un bagliore radiale con quattro raggi.
static var _star_tex: ImageTexture
static func _star_texture() -> ImageTexture:
	if _star_tex:
		return _star_tex
	var n := 64
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var p := Vector2(x + 0.5, y + 0.5) / n * 2.0 - Vector2.ONE
			var r := p.length()
			var glow_v := clampf(1.0 - r, 0.0, 1.0)
			var rays := maxf(clampf(1.0 - absf(p.x) * 9.0, 0, 1) * (1.0 - absf(p.y)),
				clampf(1.0 - absf(p.y) * 9.0, 0, 1) * (1.0 - absf(p.x)))
			var a := clampf(glow_v * glow_v * 1.4 + rays, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	_star_tex = ImageTexture.create_from_image(img)
	return _star_tex


func _make_ball(shot: EnemyShot) -> Node3D:
	shot.radius = 0.3
	shot.shooter = self
	var v := Node3D.new()
	shot.add_child(v)
	part(v, "sphere", Vector3(0.3, 0, 0), glow(Color(1.0, 0.95, 0.6), 3.0), Vector3.ZERO, Vector3.ZERO, false)
	var halo := part(v, "sphere", Vector3(0.45, 0, 0), _halo_mat(), Vector3.ZERO, Vector3.ZERO, false)
	halo.name = "Halo"
	return v


func _halo_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = Color(1.0, 0.9, 0.4, 0.35)
	return m


func _physics_process(delta: float) -> void:
	_state_time += delta
	var player := get_player()
	var tracking := false
	if player:
		var d := player.global_position - global_position
		tracking = d.length() < detect_radius and absf(d.y) < 6.0 \
			and can_see(global_position + Vector3.UP * 1.2, player.global_position + Vector3.UP * 0.8)
	if tracking:
		# Ruota piano (gradi al secondo): girandogli attorno si arriva alle spalle.
		var target := yaw_to(player.global_position)
		var diff := angle_difference(_yaw, target)
		_yaw += clampf(diff, -deg_to_rad(aim_turn_speed) * delta, deg_to_rad(aim_turn_speed) * delta)
		rotation.y = _yaw
		_timer -= delta
	else:
		_timer = maxf(_timer, WARN + 0.3)
	for r in _reels:
		r.rotation.x += delta * (6.0 if tracking else 1.0)
	var warn := tracking and _timer < WARN
	_lens_mat.emission_energy_multiplier = (2.0 + sin(_state_time * 40.0) * 1.5) if warn else 0.6
	if warn and _timer + delta >= WARN:
		Sfx.play_at(self, Sfx.tone(900.0, 0.12, 300.0, 0.22), 18.0)
	if _timer <= 0.0:
		_timer = shot_interval
		_shoot(player)
	if not is_on_floor():
		velocity.y -= gravity * delta
		move_enemy()


func _shoot(player: Player) -> void:
	# Flash!
	_flash_mat.albedo_color.a = 1.0
	_flash.scale = Vector3.ONE * 0.4
	var tw := create_tween().set_parallel()
	tw.tween_property(_flash, "scale", Vector3.ONE * 1.3, 0.12)
	tw.tween_property(_flash_mat, "albedo_color:a", 0.0, 0.35).set_delay(0.06)
	Sfx.play_at(self, Sfx.noise(0.25, 9.0, 0.45, 11), 22.0)
	var aw := create_tween()
	aw.tween_property(_arm, "rotation:x", 0.3, 0.05)
	aw.tween_property(_arm, "rotation:x", 0.0, 0.2)
	var shot := EnemyShot.take(_pool)
	if shot == null or player == null:
		return
	var from := _flash.global_position
	var dir := onto_plane(player.global_position) - global_position
	dir.y = 0.0
	dir = dir.normalized() if dir.length() > 0.1 else -global_basis.z
	# Leggermente verso l'alto: ricade, rimbalza una volta e prosegue.
	shot.fire(from, dir * shot_speed + Vector3.UP * 1.5, 5.0, 9.0, 1)


## La livella sbatte sulla cinepresa se arriva da davanti.
func hit_by_weapon(from: Vector3) -> void:
	if _dead:
		return
	if is_in_front(from, 0.35):
		clank(global_position + Vector3.UP * 1.2 - global_basis.z * 0.6)
		return
	_hide_shots()
	defeat_fly(from)


func hit_by_projectile(from: Vector3) -> void:
	if _dead:
		return
	_hide_shots()
	defeat_fly(from)


func _on_stomped(_player: Player) -> void:
	_hide_shots()
	Sfx.play_at(self, Sfx.noise(0.3, 6.0, 0.45))
	defeat_squash()


func _hide_shots() -> void:
	for s in _pool:
		s.finish()
