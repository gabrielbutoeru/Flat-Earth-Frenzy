@tool
class_name CardboardWall
extends BasePlatform
## Blocco di "Cartongesso Scenografico": sul davanti è dipinto come roccia
## (o acciaio), sul retro si vedono i listelli di legno grezzo e le viti.
## Sembra solido, ma si frantuma in pezzi di cartone con un colpo di livella
## o con uno schianto a terra: muri falsi, passaggi segreti, premi nascosti.
## Il davanti guarda verso -Z. Il nodo sta al centro della base.

signal broken

enum Style { ROCCIA, ACCIAIO }

@export var size := Vector3(2.0, 2.0, 0.6):
	set(v):
		size = v
		_rebuild()
@export var style := Style.ROCCIA:
	set(v):
		style = v
		_rebuild()

const CARDBOARD := Color(0.72, 0.55, 0.36)
const WOOD := Color(0.62, 0.45, 0.28)

static var _rock_tex: Texture2D

var _broken := false
var _paint: Color


func _ready() -> void:
	super()
	if not Engine.is_editor_hint():
		add_to_group("weapon_targets")


func _build() -> void:
	add_box_collision(size, Vector3(0, size.y * 0.5, 0))
	var h := size * 0.5
	# Anima di cartone.
	BaseEnemy.part(self, "box", size - Vector3(0.02, 0.02, 0.02), BaseEnemy.mat(CARDBOARD, 0.95), Vector3(0, h.y, 0))
	# Davanti dipinto (anche sui lati e sopra, come una quinta di teatro).
	var front := StandardMaterial3D.new()
	front.roughness = 0.9
	if style == Style.ROCCIA:
		_paint = Color(0.6, 0.58, 0.55)
		front.albedo_color = Color(1, 1, 1)
		front.albedo_texture = _rock_texture()
		front.uv1_triplanar = true
		front.uv1_scale = Vector3.ONE * 0.35
	else:
		_paint = Color(0.5, 0.56, 0.64)
		front.albedo_color = _paint
		front.metallic = 0.5
		front.roughness = 0.4
	BaseEnemy.part(self, "box", Vector3(size.x, size.y, 0.05), front, Vector3(0, h.y, -h.z - 0.02))
	BaseEnemy.part(self, "box", Vector3(size.x, 0.05, size.z * 0.6), front, Vector3(0, size.y + 0.02, -h.z * 0.4))
	if style == Style.ACCIAIO:
		var rivet := BaseEnemy.mat(Color(0.35, 0.38, 0.42), 0.3, 0.8)
		for sx in [-1.0, 1.0]:
			for sy in [0.12, size.y - 0.12]:
				BaseEnemy.part(self, "sphere", Vector3(0.05, 0, 0), rivet, Vector3((h.x - 0.12) * sx, sy, -h.z - 0.05))
		BaseEnemy.part(self, "box", Vector3(size.x * 0.9, 0.04, 0.02), rivet, Vector3(0, h.y, -h.z - 0.05))
	# Retro: listelli di legno e viti.
	var wood := BaseEnemy.mat(WOOD, 0.9)
	var screw := BaseEnemy.mat(Color(0.75, 0.75, 0.78), 0.3, 0.9)
	var back := h.z + 0.04
	for sx in [-1.0, 1.0]:
		BaseEnemy.part(self, "box", Vector3(0.14, size.y - 0.1, 0.06), wood, Vector3((h.x - 0.2) * sx, h.y, back))
	for sy in [0.35, size.y - 0.35]:
		BaseEnemy.part(self, "box", Vector3(size.x - 0.1, 0.12, 0.06), wood, Vector3(0, sy, back + 0.05))
		for sx in [-1.0, 1.0]:
			BaseEnemy.part(self, "cyl", Vector3(0.03, 0.03, 0), screw, Vector3((h.x - 0.2) * sx, sy, back + 0.09),
				Vector3(90, 0, 0))
	BaseEnemy.part(self, "box", Vector3(0.1, size.y * 1.05, 0.05), wood, Vector3(0, h.y, back + 0.02), Vector3(0, 0, 28))


static func _rock_texture() -> Texture2D:
	if _rock_tex:
		return _rock_tex
	var noise := FastNoiseLite.new()
	noise.frequency = 0.035
	noise.fractal_octaves = 3
	var img := Image.create(128, 128, false, Image.FORMAT_RGB8)
	for y in 128:
		for x in 128:
			var v := noise.get_noise_2d(x, y) * 0.5 + 0.5
			var c := Color(0.42, 0.4, 0.38).lerp(Color(0.72, 0.7, 0.66), v)
			if v > 0.47 and v < 0.5:
				c = c.darkened(0.35)  # crepe dipinte
			img.set_pixel(x, y, c)
	_rock_tex = ImageTexture.create_from_image(img)
	return _rock_tex


## Punto più vicino del blocco (per capire se la livella lo raggiunge).
func weapon_point(from: Vector3) -> Vector3:
	var local := global_transform.affine_inverse() * from
	var h := size * 0.5
	local = Vector3(clampf(local.x, -h.x, h.x), clampf(local.y, 0.0, size.y), clampf(local.z, -h.z, h.z))
	return global_transform * local


func hit_by_weapon(_from: Vector3) -> void:
	break_apart()


func ground_pounded(_player: Player) -> void:
	break_apart()


func break_apart() -> void:
	if _broken:
		return
	_broken = true
	remove_from_group("weapon_targets")
	for c in get_children():
		if c is CollisionShape3D:
			c.set_deferred("disabled", true)
		elif c is MeshInstance3D:
			c.visible = false
	Sfx.play_at(self, Sfx.noise(0.45, 5.0, 0.6, 21))
	_pieces(CARDBOARD, 14)
	_pieces(_paint, 8)
	broken.emit()
	get_tree().create_timer(1.6, false).timeout.connect(queue_free)


func _pieces(color: Color, amount: int) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = amount
	p.lifetime = 1.2
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = size * 0.45
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 7.0
	p.angular_velocity_min = -540.0
	p.angular_velocity_max = 540.0
	p.gravity = Vector3(0, -18, 0)
	p.particle_flag_align_y = false
	var m := BoxMesh.new()
	m.size = Vector3(0.32, 0.26, 0.04)
	m.material = BaseEnemy.mat(color, 0.9)
	p.mesh = m
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(0.8, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	p.scale_amount_curve = curve
	add_child(p)
	p.position.y = size.y * 0.5
	p.emitting = true
