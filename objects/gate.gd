@tool
class_name Gate
extends BasePlatform
## Sbarra da cantiere che chiude un passaggio: activate() la fa sprofondare
## (la chiamano, per esempio, le piattaforme "In Bolla" quando si bloccano).
## Con "emerge" fa il contrario: parte nascosta sotto e sale al suo posto
## (un ponte che compare). Il nodo sta al centro della base.

@export var size := Vector3(4.0, 3.0, 0.4):
	set(v):
		size = v
		_rebuild()

## Parte nascosta "travel" metri più in basso e sale quando viene attivata.
@export var emerge := false
@export var travel := 4.0
@export var show_light := true:
	set(v):
		show_light = v
		_rebuild()

var opened := false


func _ready() -> void:
	super()
	if emerge and not Engine.is_editor_hint():
		position.y -= travel
		hide()
		for c in get_children():
			if c is CollisionShape3D:
				c.disabled = true


func _build() -> void:
	add_box_collision(size, Vector3(0, size.y * 0.5, 0))
	var panel := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = stripe_material(0.8)
	panel.mesh = bm
	panel.position.y = size.y * 0.5
	add_child(panel)
	# Lampeggiante in cima.
	if show_light:
		BaseEnemy.part(self, "sphere", Vector3(0.18, 0, 0), BaseEnemy.glow(Color(1.0, 0.5, 0.1), 2.0),
			Vector3(0, size.y + 0.12, 0))


func activate() -> void:
	if opened:
		return
	opened = true
	Sfx.play_at(self, Sfx.noise(1.0, 1.5, 0.3, 11))
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	if emerge:
		show()
		for c in get_children():
			if c is CollisionShape3D:
				c.disabled = false
		tw.tween_interval(0.3)
		tw.tween_property(self, "position:y", position.y + travel, 1.0) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return
	tw.tween_interval(0.4)
	tw.tween_property(self, "position:y", position.y - size.y - 0.3, 1.2) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(hide)
