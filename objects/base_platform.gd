@tool
class_name BasePlatform
extends AnimatableBody3D
## Base comune delle piattaforme "nuove" (vedi il documento di design).
## - player_on_top(): il giocatore ci sta sopra?
## - ground_pounded(player): chiamata quando Tim ci atterra con lo schianto;
## - hit_by_weapon(from): per quelle nel gruppo "weapon_targets";
## - aiuti grafici condivisi (strisce da cantiere, forme semplici).
## Funzionano uguali in 3D e nelle sezioni 2D (SideScrollZone).

static var _stripes: ImageTexture


func _ready() -> void:
	sync_to_physics = true
	_rebuild()


## Da sovrascrivere: crea collisione e modello.
func _build() -> void:
	pass


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for child in get_children():
		if child.owner == null:
			remove_child(child)
			child.queue_free()
	_build()


func ground_pounded(_player: Player) -> void:
	pass


## Il giocatore è appoggiato su questa piattaforma?
func player_on_top() -> Player:
	var p := get_tree().get_first_node_in_group("player") as Player
	if p == null or not p.is_on_floor():
		return null
	var from := p.global_position + Vector3.UP * 0.2
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 0.6, collision_layer)
	query.exclude = [p.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return p if not hit.is_empty() and hit.collider == self else null


func add_box_collision(size: Vector3, center: Vector3) -> CollisionShape3D:
	var shape := BoxShape3D.new()
	shape.size = size
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = center
	add_child(col)
	return col


## Strisce diagonali gialle e nere (da cantiere).
static func stripe_texture() -> ImageTexture:
	if _stripes:
		return _stripes
	var img := Image.create(64, 64, false, Image.FORMAT_RGB8)
	for y in 64:
		for x in 64:
			var band := int(floor((x + y) / 16.0)) % 2 == 0
			img.set_pixel(x, y, Color(0.98, 0.78, 0.1) if band else Color(0.1, 0.1, 0.12))
	_stripes = ImageTexture.create_from_image(img)
	return _stripes


static func stripe_material(scale := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = stripe_texture()
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * scale
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	m.roughness = 0.6
	return m
