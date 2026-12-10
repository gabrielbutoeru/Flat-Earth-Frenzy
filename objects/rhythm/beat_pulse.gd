class_name BeatPulse
extends Node3D
## Pulsa a tempo di musica: a ogni battito si gonfia e torna giù (fiamme
## delle torce, luci del set...). Con "light" anche una luce figlia pulsa.

## Ogni quanti battiti pulsa.
@export var every_beats := 1
## Quanto si gonfia (0,3 = +30%).
@export var amount := 0.35
## Luce da far pulsare (facoltativa).
@export var light: Light3D

var _base := Vector3.ONE
var _light_base := 1.0


func _ready() -> void:
	_base = scale
	if light:
		_light_base = light.light_energy


func _process(_delta: float) -> void:
	var b := Game.rhythm_beat() / every_beats
	var f := b - floorf(b)
	var k := amount * exp(-f * 6.0)
	scale = _base * (1.0 + k)
	if light:
		light.light_energy = _light_base * (1.0 + k * 1.5)
