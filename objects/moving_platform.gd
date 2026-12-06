extends AnimatableBody3D
## Piattaforma che va avanti e indietro tra la posizione iniziale e "offset".
## Il giocatore che ci sta sopra viene trasportato automaticamente.

@export var offset := Vector3(0, 0, -8)
## Secondi per un viaggio di sola andata.
@export var duration := 4.0

var _start: Vector3
var _time := 0.0


func _ready() -> void:
	_start = position


func _physics_process(delta: float) -> void:
	_time += delta
	# Coseno: rallenta dolcemente alle estremità del percorso.
	var t := (1.0 - cos(_time / duration * PI)) * 0.5
	position = _start + offset * t
