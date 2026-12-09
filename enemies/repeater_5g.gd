@tool
class_name Repeater5G
extends BaseEnemy
## Mini-Ripetitore 5G: piccola torre bianca e rossa su quattro zampe da ragno,
## con un bulbo LED viola in cima. Resta fermo; ogni "wave_interval" secondi
## emette un anello di energia viola rasoterra che si allarga fino a
## "wave_radius": bisogna saltarlo al momento giusto.
## Prima dell'onda il bulbo pulsa veloce (avviso).
## Un salto normale in testa rimbalza e basta (la livella fa solo scintille):
## si sconfigge solo con lo schianto a terra (GIÙ in aria).

@export var wave_interval := 3.0
## Raggio massimo dell'onda (m).
@export var wave_radius := 5.0
## Velocità con cui l'onda si allarga (m/s).
@export var wave_speed := 4.0
## Altezza dell'onda: chi ha i piedi più in alto di così la scavalca.
@export var wave_height := 0.45
## Sfasamento del primo impulso (0..1 di un intervallo): ripetitori vicini
## possono pulsare alternati.
@export_range(0.0, 1.0, 0.01) var phase := 0.0

const WARN := 0.6

var _timer := 0.0
var _wave_r := -1.0
var _wave_hit := false
var _bulb: MeshInstance3D
var _bulb_mat: StandardMaterial3D
var _ring: MeshInstance3D
var _ring_mat: StandardMaterial3D
var _legs: Array[Node3D] = []
var _tower: Node3D


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	_timer = wave_interval * (1.0 - phase) + 0.5
	hurtbox.stomp_needs_pound = true
	hurtbox.bounced_off.connect(func(_p): clank(hurtbox.global_position + Vector3.UP * 0.8))


func _build() -> void:
	add_body_capsule(0.5, 2.0)
	var white := mat(Color(0.96, 0.96, 0.97), 0.5)
	var red := mat(Color(0.88, 0.16, 0.16), 0.5)
	var grey := mat(Color(0.4, 0.42, 0.47), 0.45, 0.5)
	# Corpo e zampe da ragno.
	part(model, "sphere", Vector3(0.42, 0.5, 0), grey, Vector3(0, 0.62, 0))
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		var leg := Node3D.new()
		leg.position = Vector3(0, 0.62, 0)
		leg.rotation.y = a
		model.add_child(leg)
		part(leg, "capsule", Vector3(0.07, 0.62, 0), grey, Vector3(0, 0.18, -0.4), Vector3(-60, 0, 0))
		part(leg, "capsule", Vector3(0.06, 0.8, 0), grey, Vector3(0, -0.12, -0.78), Vector3(20, 0, 0))
		part(leg, "sphere", Vector3(0.08, 0, 0), red, Vector3(0, 0.38, -0.66))
		_legs.append(leg)
	# Torre a fasce bianche e rosse, sempre più stretta.
	_tower = Node3D.new()
	_tower.position.y = 0.8
	model.add_child(_tower)
	for i in 4:
		var r0 := 0.26 - i * 0.045
		part(_tower, "cyl", Vector3(r0, 0.3, r0 - 0.045), white if i % 2 == 0 else red, Vector3(0, 0.15 + i * 0.3, 0))
	# Pannelli dell'antenna.
	for i in 3:
		var a := TAU * i / 3.0
		part(_tower, "box", Vector3(0.14, 0.32, 0.05), white,
			Vector3(sin(a) * 0.2, 0.85, cos(a) * 0.2), Vector3(0, rad_to_deg(a), 0))
	# Bulbo LED.
	_bulb_mat = glow(Color(0.7, 0.25, 1.0), 2.0)
	_bulb = part(_tower, "sphere", Vector3(0.17, 0, 0), _bulb_mat, Vector3(0, 1.38, 0))

	add_hurtbox(_capsule(0.6, 2.4), Vector3(0, 1.15, 0), 0.6)

	# Anello dell'onda (uno solo, riusato).
	_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.92
	torus.outer_radius = 1.0
	torus.rings = 48
	torus.ring_segments = 6
	_ring_mat = StandardMaterial3D.new()
	_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ring_mat.albedo_color = Color(0.8, 0.35, 1.0, 0.9)
	torus.material = _ring_mat
	_ring.mesh = torus
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.top_level = true
	_ring.visible = false
	add_child(_ring)


func _capsule(r: float, h: float) -> CapsuleShape3D:
	var s := CapsuleShape3D.new()
	s.radius = r
	s.height = h
	return s


func _physics_process(delta: float) -> void:
	_state_time += delta
	_timer -= delta
	# Il bulbo pulsa piano, e veloce prima dell'onda.
	var warn := _timer < WARN
	var pulse := sin(_state_time * (22.0 if warn else 4.0)) * 0.5 + 0.5
	_bulb_mat.emission_energy_multiplier = 1.0 + pulse * (4.0 if warn else 1.5)
	_bulb.scale = Vector3.ONE * (1.0 + (pulse * 0.35 if warn else pulse * 0.08))
	for i in _legs.size():
		_legs[i].position.y = 0.62 + sin(_state_time * 3.0 + i * 1.6) * 0.02
	if _timer <= 0.0:
		_timer = wave_interval
		_emit_wave()
	if _wave_r >= 0.0:
		_update_wave(delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
		move_enemy()


func _emit_wave() -> void:
	_wave_r = 0.5
	_wave_hit = false
	_ring.visible = true
	Sfx.play_at(self, Sfx.tone(180.0, 0.45, -90.0, 0.3), 18.0)
	var tw := create_tween()
	tw.tween_property(_tower, "scale", Vector3(1.15, 0.85, 1.15), 0.06)
	tw.tween_property(_tower, "scale", Vector3.ONE, 0.25)


func _update_wave(delta: float) -> void:
	_wave_r += wave_speed * delta
	if _wave_r > wave_radius:
		_wave_r = -1.0
		_ring.visible = false
		return
	var base := global_position + Vector3.UP * 0.12
	_ring.global_transform = Transform3D(Basis.from_scale(Vector3(_wave_r, 3.0, _wave_r)), base)
	_ring_mat.albedo_color.a = 0.9 * (1.0 - pow(_wave_r / wave_radius, 3.0))
	var player := get_player()
	if player == null or _wave_hit:
		return
	var d := player.global_position - base
	var flat := Vector2(d.x, d.z).length()
	if d.y > -0.4 and d.y < wave_height and absf(flat - _wave_r) < 0.3 + _wave_r * 0.04:
		_wave_hit = true
		player.take_damage(global_position)


func hit_by_weapon(from: Vector3) -> void:
	clank(from.lerp(global_position, 0.7) + Vector3.UP)


func _on_stomped(_player: Player) -> void:
	_ring.visible = false
	Sfx.play_at(self, Sfx.noise(0.35, 6.0, 0.5))
	defeat_squash()
