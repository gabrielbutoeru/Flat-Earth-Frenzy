extends Area3D
## Trappola a spuntoni: toccarla costa un cuore e ti fa rimbalzare via.
## Non è un nemico: non si può pestare né colpire con la livella.
## Con "cycle_time" > 0 gli spuntoni sono a scomparsa: escono per "out_time"
## secondi a ogni ciclo e, poco prima di uscire, sbucano e tremano per avvisare.
## Da nascosti stanno dentro il pavimento (sotto di loro serve un blocco).

## Durata di un ciclo completo in secondi (0 = sempre fuori).
@export var cycle_time := 0.0
## Secondi in cui gli spuntoni restano fuori a ogni ciclo.
@export var out_time := 1.2
## Sfasamento in secondi: più trappole uguali con fasi diverse fanno "l'onda".
@export var phase := 0.0

const HIDDEN_DEPTH := 0.55
const WARN_TIME := 0.5
const RISE_TIME := 0.06
const SINK_TIME := 0.25

@onready var model: Node3D = $Model

var _time := 0.0
var _model_y := 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	_model_y = model.position.y
	_time = phase


func _physics_process(delta: float) -> void:
	if cycle_time > 0.0:
		_time = fmod(_time + delta, cycle_time)
		model.position.y = _model_y + _spike_height()
		if _time < RISE_TIME * 0.5 or _time > out_time:
			return
	for body in get_overlapping_bodies():
		if body is Player:
			(body as Player).take_damage(global_position)


## Altezza degli spuntoni rispetto a "tutti fuori" (0) nel ciclo corrente.
func _spike_height() -> float:
	if _time < out_time:
		return lerpf(-HIDDEN_DEPTH, 0.0, clampf(_time / RISE_TIME, 0.0, 1.0))
	if _time > cycle_time - WARN_TIME:
		# Avviso: le punte fanno capolino e tremano.
		return -HIDDEN_DEPTH * 0.65 + sin(_time * 70.0) * 0.04
	return lerpf(0.0, -HIDDEN_DEPTH, clampf((_time - out_time) / SINK_TIME, 0.0, 1.0))
