extends Control
## Fila di cuori disegnati via codice (nessuna immagine necessaria).

@export var heart_size := 34.0
@export var spacing := 8.0
@export var full_color := Color(0.93, 0.18, 0.25)
@export var empty_color := Color(0.25, 0.2, 0.22, 0.6)
@export var outline_color := Color(0.25, 0.05, 0.08)

var health := 3
var max_health := 3
var _pulse := 0.0


func _ready() -> void:
	Game.health_changed.connect(_on_health_changed)


func _on_health_changed(new_health: int, new_max: int) -> void:
	if new_health < health:
		_pulse = 1.0
	health = new_health
	max_health = new_max
	custom_minimum_size = Vector2(max_health * (heart_size + spacing), heart_size)
	queue_redraw()


func _process(delta: float) -> void:
	if _pulse > 0.0:
		_pulse = maxf(_pulse - delta * 3.0, 0.0)
		queue_redraw()


func _draw() -> void:
	for i in max_health:
		var center := Vector2(i * (heart_size + spacing) + heart_size * 0.5, heart_size * 0.5)
		var s := heart_size
		# Il cuore appena perso "trema".
		if i == health and _pulse > 0.0:
			center.x += sin(_pulse * 40.0) * 4.0 * _pulse
		_draw_heart(center, s + 6.0, outline_color)
		_draw_heart(center, s, full_color if i < health else empty_color)


func _draw_heart(center: Vector2, size: float, color: Color) -> void:
	var r := size * 0.27
	draw_circle(center + Vector2(-r * 0.95, -size * 0.12), r, color)
	draw_circle(center + Vector2(r * 0.95, -size * 0.12), r, color)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-r * 1.9, -size * 0.06),
		center + Vector2(r * 1.9, -size * 0.06),
		center + Vector2(0.0, size * 0.48),
	]), color)
