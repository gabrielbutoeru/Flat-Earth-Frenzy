@tool
class_name BaseEnemy
extends CharacterBody3D
## Base comune dei nemici "nuovi" (vedi il documento di design):
## - hitbox separate: "Hurtbox" (EnemyHurtbox) per salto in testa e contatto,
##   colpo di livella tramite hit_by_weapon();
## - nelle sezioni 2D (SideScrollZone) il movimento resta sul piano di gioco;
## - animazioni di sconfitta condivise (schiacciato / sbalzato via);
## - aiuti per costruire il modello con forme semplici (stile cartoon, colori piatti).
##
## Le sottoclassi costruiscono il modello in _build() e muovono il nemico con
## move_enemy() al posto di move_and_slide().

@export_group("Varie")
@export var turn_speed := 6.0
@export var gravity := 30.0

var model: Node3D
var hurtbox: EnemyHurtbox
var _yaw := 0.0
var _dead := false
var _state_time := 0.0
var _side: SideScrollZone


func _ready() -> void:
	if Engine.is_editor_hint():
		set_physics_process(false)
		_build_editor_preview()
		return
	collision_layer = 4
	collision_mask = 1
	add_to_group("enemies")
	_yaw = rotation.y
	model = Node3D.new()
	model.name = "Model"
	add_child(model)
	_build()
	if hurtbox:
		hurtbox.stomped.connect(_on_stomped)
	_side = SideScrollZone.at(get_tree(), global_position)


## Da sovrascrivere: crea il modello (dentro "model"), la collisione e la hurtbox.
func _build() -> void:
	pass


## Anteprima nell'editor: per default si costruisce il modello vero.
func _build_editor_preview() -> void:
	for c in get_children():
		if c.owner == null:
			c.queue_free()
	model = Node3D.new()
	add_child(model)
	_build()
	if hurtbox:
		hurtbox.set_physics_process(false)


# --- Movimento -------------------------------------------------------------------

## move_and_slide che, dentro una sezione 2D, resta sul piano di gioco.
func move_enemy() -> void:
	if _side:
		var n := _side.normal()
		velocity -= n * velocity.dot(n)
		velocity -= n * clampf(_side.depth_of(global_position) * 10.0, -8.0, 8.0)
	move_and_slide()


## Proietta un punto sul piano della sezione 2D (se ce n'è una).
func onto_plane(point: Vector3) -> Vector3:
	if _side == null:
		return point
	return point - _side.normal() * _side.depth_of(point)


func get_player() -> Player:
	var p := get_tree().get_first_node_in_group("player") as Player
	return p if p and not p._dying else null


func yaw_to(point: Vector3) -> float:
	var d := point - global_position
	if Vector2(d.x, d.z).length() < 0.05:
		return _yaw
	return atan2(-d.x, -d.z)


func turn_towards(yaw: float, delta: float, speed := -1.0) -> void:
	var k := turn_speed if speed < 0.0 else speed
	_yaw = lerp_angle(_yaw, yaw, 1.0 - exp(-k * delta))
	rotation.y = _yaw


## Niente muri tra gli occhi e il punto?
func can_see(from: Vector3, to: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## C'è terreno davanti (a "ahead" metri)? Per non cadere dai bordi.
## Tre raggi affiancati: dove si toccano gli angoli di quattro blocchi del
## terreno c'è una fessura che un raggio solo scambierebbe per un burrone.
func ground_ahead(dir: Vector3, ahead := 0.7, depth := 1.2) -> bool:
	var d := dir.normalized()
	var side := d.cross(Vector3.UP).normalized() * 0.4
	var space := get_world_3d().direct_space_state
	for off in [Vector3.ZERO, side, -side]:
		var from: Vector3 = global_position + d * ahead + Vector3.UP * 0.3 + off
		var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * depth, 1)
		if not space.intersect_ray(query).is_empty():
			return true
	return false


# --- Sconfitta -------------------------------------------------------------------

## Colpo di livella: per default il nemico vola via.
func hit_by_weapon(from: Vector3) -> void:
	if _dead:
		return
	defeat_fly(from)


## Colpito da un proiettile ribattuto con la livella: per default vola via.
func hit_by_projectile(from: Vector3) -> void:
	if _dead:
		return
	defeat_fly(from)


## Il punto "from" sta davanti al nemico? (min_dot 0 = mezzo spazio davanti;
## più alto = solo proprio di fronte.)
func is_in_front(from: Vector3, min_dot := 0.0) -> bool:
	var d := from - global_position
	d.y = 0.0
	if d.length() < 0.01:
		return true
	return (-global_basis.z).dot(d.normalized()) > min_dot


func _on_stomped(_player: Player) -> void:
	defeat_squash()


func _defeat() -> void:
	Sfx.play_at(self, Sfx.ENEMY_DEFEAT, 30.0, randf_range(0.95, 1.08))
	_dead = true
	collision_layer = 0
	if hurtbox:
		hurtbox.active = false
	set_physics_process(false)


## Schiacciato come una frittella.
func defeat_squash() -> void:
	if _dead:
		return
	_defeat()
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(model, "scale", Vector3(1.5, 0.2, 1.5), 0.08)
	tw.tween_interval(0.4)
	tw.tween_property(model, "scale", Vector3.ZERO, 0.15)
	tw.tween_callback(queue_free)


## Sbalzato via girando come una trottola.
func defeat_fly(from: Vector3) -> void:
	if _dead:
		return
	_defeat()
	var away := global_position - from
	away.y = 0.0
	away = away.normalized() if away.length() > 0.01 else global_basis.z
	if _side:
		away = (away - _side.normal() * away.dot(_side.normal())).normalized()
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
	tw.tween_property(self, "global_position", global_position + away * 4.0 + Vector3.UP * 2.5, 0.6) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(model, "rotation", Vector3(TAU * 2.0, 0.0, TAU), 0.6)
	tw.chain().tween_property(model, "scale", Vector3.ZERO, 0.15)
	tw.chain().tween_callback(queue_free)


## Rumore metallico e scintille: colpo che non fa effetto.
func clank(point: Vector3) -> void:
	Sfx.play_at(self, Sfx.tone(1400.0, 0.08, -500.0, 0.25))
	EnemyRoutine.pop_icon(self, "✕", (point - global_position).y + 0.6, Color(0.8, 0.85, 1.0))


# --- Costruzione del modello -------------------------------------------------------

## Collisione del corpo (capsula con la base all'origine).
func add_body_capsule(radius: float, height: float) -> void:
	var shape := CapsuleShape3D.new()
	shape.radius = radius
	shape.height = maxf(height, radius * 2.0)
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = shape.height * 0.5
	add_child(col)


func add_body_sphere(radius: float, center: Vector3) -> void:
	var shape := SphereShape3D.new()
	shape.radius = radius
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = center
	add_child(col)


func add_hurtbox(shape: Shape3D, center: Vector3, stomp_height := 0.0) -> EnemyHurtbox:
	hurtbox = EnemyHurtbox.new()
	hurtbox.name = "Hurtbox"
	hurtbox.position = center
	hurtbox.stomp_height = stomp_height
	var col := CollisionShape3D.new()
	col.shape = shape
	hurtbox.add_child(col)
	add_child(hurtbox)
	return hurtbox


static func mat(color: Color, roughness := 0.7, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m


static func glow(color: Color, energy := 1.5) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	return m


## Aggiunge una forma semplice al genitore. kind: "sphere", "box", "cyl",
## "capsule", "cone" (cilindro con raggio in cima 0), "torus", "prism".
## size: per sfere (raggio, altezza, -), box (x, y, z), cilindri (raggio, altezza, raggio in cima).
static func part(parent: Node3D, kind: String, size: Vector3, material: Material,
		pos := Vector3.ZERO, rot_deg := Vector3.ZERO, shadow := true) -> MeshInstance3D:
	var mesh: PrimitiveMesh
	match kind:
		"sphere":
			var m := SphereMesh.new()
			m.radius = size.x
			m.height = size.y if size.y > 0.0 else size.x * 2.0
			m.radial_segments = 16
			m.rings = 8
			mesh = m
		"box":
			var m := BoxMesh.new()
			m.size = size
			mesh = m
		"cyl", "cone":
			var m := CylinderMesh.new()
			m.bottom_radius = size.x
			m.top_radius = 0.0 if kind == "cone" else (size.z if size.z > 0.0 else size.x)
			m.height = size.y
			m.radial_segments = 12
			m.rings = 1
			mesh = m
		"capsule":
			var m := CapsuleMesh.new()
			m.radius = size.x
			m.height = maxf(size.y, size.x * 2.0)
			m.radial_segments = 12
			m.rings = 4
			mesh = m
		"torus":
			var m := TorusMesh.new()
			m.inner_radius = size.x
			m.outer_radius = size.y
			m.rings = 16
			m.ring_segments = 8
			mesh = m
		"prism":
			var m := PrismMesh.new()
			m.size = size
			mesh = m
	mesh.material = material
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot_deg
	if not shadow:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi
