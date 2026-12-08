extends StaticBody3D
## Blocco sospeso da colpire con la testa saltandoci sotto:
## - "Monete": a ogni colpo esce una moneta (fino a "coins"), poi il blocco
##   resta vuoto;
## - "Mattone": si rompe in pezzi;
## - "Cappello": fa uscire il cappello di stagnola e resta vuoto.
## Il giocatore chiama hit_from_below() quando ci sbatte contro la testa.

@export_enum("Monete", "Mattone", "Cappello") var kind := 0
## Monete contenute (solo per il tipo "Monete").
@export_range(1, 20) var coins := 1

const HAT_PICKUP := preload("res://objects/foil_hat_pickup.tscn")
const COIN_MODEL := preload("res://assets/kenney/platformer-kit/coin-gold.glb")
const SIZE := 1.5

@onready var item_model: Node3D = $ItemModel
@onready var brick_model: Node3D = $BrickModel
@onready var empty_model: Node3D = $EmptyModel
@onready var shape: CollisionShape3D = $CollisionShape3D

var _left := 0
var _bump_tween: Tween


func _ready() -> void:
	_left = coins if kind == 0 else 1
	if kind == 0:
		add_to_group("coin_blocks")
	item_model.visible = kind != 1
	brick_model.visible = kind == 1
	empty_model.visible = false


## Monete che il blocco aggiunge al totale del livello.
func coin_count() -> int:
	return coins if kind == 0 else 0


func hit_from_below(_player: Node) -> void:
	if kind == 1:
		_break()
		return
	_bump()
	if _left <= 0:
		return
	_left -= 1
	if kind == 0:
		Game.collect_coin()
		_pop_coin()
	else:
		_spawn_hat()
	if _left <= 0:
		item_model.visible = false
		empty_model.visible = true


func _bump() -> void:
	if _bump_tween:
		_bump_tween.kill()
	for m: Node3D in [item_model, brick_model, empty_model]:
		m.position.y = 0.0
	var visible_model := empty_model if empty_model.visible else (brick_model if kind == 1 else item_model)
	_bump_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_bump_tween.tween_property(visible_model, "position:y", 0.35, 0.07) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bump_tween.tween_property(visible_model, "position:y", 0.0, 0.12) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _pop_coin() -> void:
	var coin := COIN_MODEL.instantiate() as Node3D
	add_child(coin)
	coin.scale = Vector3.ONE * 2.0
	coin.position = Vector3(0.0, SIZE * 0.6, 0.0)
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
	tw.tween_property(coin, "position:y", SIZE + 1.6, 0.3) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(coin, "rotation:y", TAU * 3.0, 0.45)
	tw.tween_property(coin, "scale", Vector3.ZERO, 0.15).set_delay(0.3)
	tw.chain().tween_callback(coin.queue_free)


func _spawn_hat() -> void:
	var hat := HAT_PICKUP.instantiate() as Node3D
	get_parent().add_child(hat)
	hat.global_position = global_position + Vector3.UP * (SIZE - 0.9)
	var tw := hat.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(hat, "global_position:y", global_position.y + SIZE, 0.5) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _break() -> void:
	shape.set_deferred("disabled", true)
	brick_model.visible = false
	# Pezzi di mattone che volano via.
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.78, 0.42, 0.26)
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * 0.4
	mesh.material = mat
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
	for i in 6:
		var piece := MeshInstance3D.new()
		piece.mesh = mesh
		add_child(piece)
		piece.position = Vector3(0.0, SIZE * 0.5, 0.0)
		# Traiettoria a parabola: velocità iniziale in fuori e in su, gravità.
		var start := piece.position
		var dir := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 6.0 + randf() * 0.5)
		var v0 := dir * randf_range(2.0, 3.5) + Vector3.UP * randf_range(6.0, 8.0)
		tw.tween_method(func(t: float) -> void:
			piece.position = start + v0 * t + Vector3.DOWN * 15.0 * t * t, 0.0, 0.7, 0.7)
		tw.tween_property(piece, "rotation", Vector3(randf() * 8.0, randf() * 8.0, 0.0), 0.7)
		tw.tween_property(piece, "scale", Vector3.ZERO, 0.25).set_delay(0.45)
	tw.chain().tween_callback(queue_free)
