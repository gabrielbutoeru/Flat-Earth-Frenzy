@tool
class_name SwimRing
extends Area3D
## Anello d'oro di Atlantide: passandoci dentro si riceve una spinta nella
## direzione in cui lo si attraversa (lungo l'asse Z locale). Funziona a
## nuoto e in volo. Gira piano su se stesso e luccica.

@export var radius := 1.6
@export var boost := 13.0

var _spin: Node3D
var _cool := 0.0
var _t := 0.0


func _ready() -> void:
	_spin = Node3D.new()
	add_child(_spin, false, Node.INTERNAL_MODE_FRONT)
	var gold := BaseEnemy.glow(Color(1.0, 0.78, 0.25), 0.6)
	gold.metallic = 0.9
	gold.roughness = 0.25
	var chrome := BaseEnemy.mat(Color(0.85, 0.95, 1.0), 0.15, 1.0)
	var cyan := BaseEnemy.glow(Color(0.3, 0.95, 1.0), 2.0)
	var k := radius
	BaseEnemy.part(_spin, "torus", Vector3(k * 0.86, k, 0), gold, Vector3.ZERO, Vector3(90, 0, 0))
	BaseEnemy.part(_spin, "torus", Vector3(k * 0.8, k * 0.86, 0), chrome, Vector3.ZERO, Vector3(90, 0, 0), false)
	# Quattro gemme ciano tutt'intorno.
	for i in 4:
		var a := TAU * i / 4.0
		BaseEnemy.part(_spin, "sphere", Vector3(0.14 * k, 0.28 * k, 0), cyan,
			Vector3(cos(a), sin(a), 0) * k * 0.93, Vector3.ZERO, false)
	if Engine.is_editor_hint():
		return
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	var shape := CylinderShape3D.new()
	shape.radius = k * 0.85
	shape.height = 1.0
	var col := CollisionShape3D.new()
	col.shape = shape
	col.rotation_degrees = Vector3(90, 0, 0)
	add_child(col)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_t += delta
	_cool = maxf(_cool - delta, 0.0)
	_spin.rotation.z = _t * 0.6


func _on_body_entered(body: Node3D) -> void:
	if _cool > 0.0 or not body is Player:
		return
	var p := body as Player
	var axis := global_basis.z.normalized()
	var along := p.velocity.dot(axis)
	var dir := axis if along >= 0.0 else -axis
	p.velocity = dir * maxf(boost, absf(along)) + Vector3(0, maxf(p.velocity.y, 0.0) * 0.3, 0) * (1.0 - absf(dir.y))
	_cool = 0.5
	Sfx.play(Sfx.COIN, -4.0, 1.5)
	var tw := create_tween()
	_spin.scale = Vector3.ONE * 1.35
	tw.tween_property(_spin, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
