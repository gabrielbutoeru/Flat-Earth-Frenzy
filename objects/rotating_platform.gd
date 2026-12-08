extends AnimatableBody3D
## Piattaforma che ruota attorno a un suo asse (locale). Il giocatore che ci
## sta sopra viene trasportato (anche in rotazione) automaticamente.
## - step_degrees = 0: gira di continuo a "degrees_per_second" (es. una
##   lunga sbarra che fa da ponte tra due isole: sali quando passa).
## - step_degrees > 0: piattaforma "ribaltabile": sta ferma "hold_time"
##   secondi, trema per avvisare e poi ruota di step_degrees in step_time.
##   Con 180° e degli spuntoni sotto, metà del tempo è meglio non starci.

## Asse di rotazione, negli assi della piattaforma.
@export var axis := Vector3.UP
## Velocità della rotazione continua (negativa = verso opposto).
@export var degrees_per_second := 45.0
@export_group("Ribaltabile")
## Ampiezza di ogni scatto (0 = rotazione continua).
@export var step_degrees := 0.0
## Secondi di pausa tra uno scatto e l'altro.
@export var hold_time := 2.5
## Durata dello scatto.
@export var step_time := 0.45
## Secondi di tremolio prima dello scatto.
@export var warn_time := 0.6
## Sfasamento in secondi, per non far girare insieme piattaforme uguali.
@export var phase := 0.0

var _start: Basis
var _time := 0.0


func _ready() -> void:
	_start = basis
	_time = phase


func _physics_process(delta: float) -> void:
	_time += delta
	var angle := 0.0
	if is_zero_approx(step_degrees):
		angle = deg_to_rad(degrees_per_second) * _time
	else:
		var period := hold_time + step_time
		var t := fmod(_time, period)
		var step := floorf(_time / period)
		if t > hold_time:
			step += smoothstep(0.0, 1.0, (t - hold_time) / step_time)
		elif t > hold_time - warn_time:
			angle = sin(t * 55.0) * deg_to_rad(2.5)
		angle += deg_to_rad(step_degrees) * step
	basis = _start * Basis(axis.normalized(), fmod(angle, TAU))
