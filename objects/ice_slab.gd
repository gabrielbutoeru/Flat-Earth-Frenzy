@tool
class_name IceSlab
extends BasePlatform
## Lastra di Ghiaccio Antartico (Mondo 3, Ghiacciaio): blocco di ghiaccio
## azzurro traslucido con riflessi netti e bordi frastagliati.
## Attrito quasi nullo (friction = 0.05, gruppo "slippery"): Tim conserva lo
## slancio della corsa e per fermarsi deve saltare o fare uno schianto a terra
## (atterrando con lo schianto si inchioda sul posto).
## Il nodo sta al centro della superficie superiore.

@export var size := Vector3(4.0, 1.0, 4.0):
	set(v):
		size = v
		_rebuild()
## Punte di ghiaccio sui bordi (solo decorazione).
@export var jagged := true:
	set(v):
		jagged = v
		_rebuild()


func _ready() -> void:
	super()
	add_to_group("slippery")
	var pm := PhysicsMaterial.new()
	pm.friction = 0.05
	physics_material_override = pm


func _build() -> void:
	add_box_collision(size, Vector3(0, -size.y * 0.5, 0))
	var body := StandardMaterial3D.new()
	body.albedo_color = Color(0.62, 0.86, 1.0, 0.82)
	body.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	body.roughness = 0.08
	body.metallic = 0.15
	body.metallic_specular = 0.9
	body.rim_enabled = true
	body.rim = 0.6
	body.emission_enabled = true
	body.emission = Color(0.2, 0.45, 0.7)
	body.emission_energy_multiplier = 0.25
	BaseEnemy.part(self, "box", size, body, Vector3(0, -size.y * 0.5, 0))
	# Strato superiore più chiaro (neve compatta) e riflessi diagonali.
	var top := BaseEnemy.mat(Color(0.88, 0.96, 1.0), 0.15, 0.1)
	BaseEnemy.part(self, "box", Vector3(size.x - 0.1, 0.04, size.z - 0.1), top, Vector3(0, 0.0, 0))
	var shine := BaseEnemy.glow(Color(1, 1, 1), 0.8)
	var n := maxi(1, int(size.x / 1.6))
	for i in n:
		var x := -size.x * 0.5 + size.x * (i + 0.5) / n
		BaseEnemy.part(self, "box", Vector3(0.08, 0.01, minf(size.z * 0.5, 1.4)), shine,
			Vector3(x, 0.025, 0), Vector3(0, 35, 0), false)
	if not jagged:
		return
	# Punte frastagliate sotto e sui lati.
	var rng := RandomNumberGenerator.new()
	rng.seed = int(size.x * 31.0 + size.z * 7.0)
	var crystal := StandardMaterial3D.new()
	crystal.albedo_color = Color(0.55, 0.8, 1.0, 0.85)
	crystal.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	crystal.roughness = 0.05
	crystal.rim_enabled = true
	var count := int((size.x + size.z) * 1.2)
	for i in count:
		var px := rng.randf_range(-0.45, 0.45) * size.x
		var pz := rng.randf_range(-0.45, 0.45) * size.z
		var h := rng.randf_range(0.5, 1.4)
		BaseEnemy.part(self, "cone", Vector3(rng.randf_range(0.2, 0.4), h, 0), crystal,
			Vector3(px, -size.y - h * 0.5 + 0.05, pz), Vector3(180, 0, 0))
	for i in count / 2:
		var side := rng.randi() % 4
		var t := rng.randf_range(-0.45, 0.45)
		var p := Vector3.ZERO
		var rot := Vector3.ZERO
		match side:
			0: p = Vector3(size.x * 0.5, 0, t * size.z); rot = Vector3(0, 0, -90)
			1: p = Vector3(-size.x * 0.5, 0, t * size.z); rot = Vector3(0, 0, 90)
			2: p = Vector3(t * size.x, 0, size.z * 0.5); rot = Vector3(90, 0, 0)
			_: p = Vector3(t * size.x, 0, -size.z * 0.5); rot = Vector3(-90, 0, 0)
		p.y = -rng.randf_range(0.25, 0.75) * size.y
		BaseEnemy.part(self, "cone", Vector3(rng.randf_range(0.12, 0.22), rng.randf_range(0.3, 0.55), 0),
			crystal, p, rot)
