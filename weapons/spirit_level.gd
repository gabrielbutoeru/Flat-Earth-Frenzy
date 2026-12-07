extends Node3D
## La livella a bolla. Il corpo è lungo l'asse Y: l'impugnatura è in y = 0
## e la punta in y = -LENGTH.
## La bolla si muove davvero: va sempre verso l'estremità più alta, con un
## po' di molla. Tenuta in orizzontale torna al centro.

const LENGTH := 0.7
## Quanto può spostarsi la bolla dal centro della fiala (m).
const BUBBLE_TRAVEL := 0.05

@onready var bubble: Node3D = $Vial/Bubble
@onready var tip: Node3D = $Tip

var _offset := 0.0
var _speed := 0.0


func _physics_process(delta: float) -> void:
	# Quanto l'asse +Y della livella punta verso l'alto (-1..1).
	var up_amount := global_basis.y.normalized().y
	var target := clampf(up_amount * 0.3, -BUBBLE_TRAVEL, BUBBLE_TRAVEL)
	_speed += (target - _offset) * 140.0 * delta
	_speed *= exp(-9.0 * delta)
	_offset = clampf(_offset + _speed * delta, -BUBBLE_TRAVEL, BUBBLE_TRAVEL)
	bubble.position.y = _offset
