extends CanvasLayer
## Comandi touch a schermo (visibili solo in modalità touch, vedi Game.touch_mode).
## - Metà sinistra: joystick "flottante" (compare dove si appoggia il pollice).
##   Spinto fino in fondo si corre.
## - Destra: SALTO (grande), COLPO (livella) e ACCUCCIATI.
## - Trascinando sul resto della metà destra si gira la camera.
## - In alto a destra: pausa (riprendi, ricomincia, menu).
## I pulsanti premono le stesse azioni della tastiera, quindi il giocatore
## non sa nemmeno se sta usando il touch.

const JOY_RADIUS := 80.0
const RUN_THRESHOLD := 0.85
## Sotto questa frazione del raggio il joystick non muove (tremolio del pollice).
const DEAD_ZONE := 0.15
## Entro questi gradi dalle 8 direzioni principali ci si aggancia a quella:
## andare dritti verso una piattaforma diventa facile.
const SNAP_DEGREES := 12.0
const BUTTON_COLOR := Color(0.08, 0.12, 0.28, 0.38)
const BUTTON_PRESSED := Color(1, 0.75, 0.15, 0.65)
const OUTLINE := Color(1, 1, 1, 0.75)

var _canvas: Control
var _pause_panel: Control
var _fullscreen_button: Button
## Ruolo di ogni dito: indice del tocco -> "joy", "look" o nome del pulsante.
var _touches := {}
var _joy_center := Vector2.ZERO
var _joy_knob := Vector2.ZERO
var _joy_vec := Vector2.ZERO
var _pressed := {}  # pulsanti premuti (nome -> true)


func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	_canvas = Control.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_draw_controls)
	add_child(_canvas)
	_build_pause_panel()
	Game.touch_mode_changed.connect(_on_touch_mode_changed)
	_on_touch_mode_changed(Game.touch_mode)


func _exit_tree() -> void:
	_release_all()
	if get_tree():
		get_tree().paused = false


func _on_touch_mode_changed(enabled: bool) -> void:
	visible = enabled
	if not enabled:
		_release_all()


# --- Disposizione ----------------------------------------------------------------

func _size() -> Vector2:
	return _canvas.get_viewport_rect().size


## Pulsanti: nome -> [centro, raggio, scritta, azione].
func _buttons() -> Dictionary:
	var s := _size()
	return {
		"jump": [Vector2(s.x - 105, s.y - 105), 66.0, "SALTO", "jump"],
		"attack": [Vector2(s.x - 240, s.y - 70), 46.0, "COLPO", "attack"],
		"crouch": [Vector2(s.x - 95, s.y - 250), 40.0, "GIÙ", "crouch"],
		"pause": [Vector2(s.x - 44, 44), 28.0, "II", ""],
	}


func _joy_rest() -> Vector2:
	var s := _size()
	return Vector2(150, s.y - 140)


# --- Input --------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if not visible or _pause_panel.visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_down(event.index, event.position)
		else:
			_touch_up(event.index)
		_canvas.queue_redraw()
	elif event is InputEventScreenDrag:
		var role: String = _touches.get(event.index, "")
		if role == "joy":
			_update_joy(event.position)
		elif role == "look":
			var rig := get_tree().get_first_node_in_group("camera_rig")
			if rig:
				rig.touch_look(event.relative)
		_canvas.queue_redraw()


func _touch_down(index: int, pos: Vector2) -> void:
	var buttons := _buttons()
	for name: String in buttons:
		var b: Array = buttons[name]
		if pos.distance_to(b[0]) <= b[1] * 1.25:  # un po' di margine per i pollici
			_touches[index] = name
			if name == "pause":
				_open_pause()
			else:
				_pressed[name] = true
				Input.action_press(b[3])
			return
	if pos.x < _size().x * 0.45:
		_touches[index] = "joy"
		_joy_center = pos
		_update_joy(pos)
	else:
		_touches[index] = "look"


func _touch_up(index: int) -> void:
	var role: String = _touches.get(index, "")
	_touches.erase(index)
	if role == "joy":
		_joy_vec = Vector2.ZERO
		_apply_joy()
	elif role != "" and role != "look" and role != "pause":
		_pressed.erase(role)
		Input.action_release(_buttons()[role][3])


func _update_joy(pos: Vector2) -> void:
	var off := pos - _joy_center
	# Se il dito va oltre il bordo, la base lo segue (joystick "trascinabile").
	if off.length() > JOY_RADIUS:
		_joy_center = pos - off.normalized() * JOY_RADIUS
		off = pos - _joy_center
	_joy_knob = off
	var amount := off.length() / JOY_RADIUS
	if amount < DEAD_ZONE:
		_joy_vec = Vector2.ZERO
	else:
		var a := off.angle()
		var snapped := snappedf(a, PI / 4.0)
		if absf(angle_difference(a, snapped)) < deg_to_rad(SNAP_DEGREES):
			a = snapped
		_joy_vec = Vector2.from_angle(a) * (amount - DEAD_ZONE) / (1.0 - DEAD_ZONE)
	_apply_joy()


func _apply_joy() -> void:
	var v := _joy_vec
	_set_action("move_left", maxf(-v.x, 0.0))
	_set_action("move_right", maxf(v.x, 0.0))
	_set_action("move_forward", maxf(-v.y, 0.0))
	_set_action("move_back", maxf(v.y, 0.0))
	_set_action("run", 1.0 if v.length() > RUN_THRESHOLD else 0.0)


func _set_action(action: String, strength: float) -> void:
	if strength > 0.0:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)


func _release_all() -> void:
	_joy_vec = Vector2.ZERO
	_apply_joy()
	for name: String in _pressed:
		Input.action_release(_buttons()[name][3])
	_pressed.clear()
	_touches.clear()


# --- Disegno --------------------------------------------------------------------------

func _draw_controls() -> void:
	var font := ThemeDB.fallback_font
	# Joystick: a riposo una sagoma tenue nell'angolo, in uso sotto il pollice.
	var active := "joy" in _touches.values()
	var c := _joy_center if active else _joy_rest()
	_canvas.draw_circle(c, JOY_RADIUS, Color(0.08, 0.12, 0.28, 0.3 if active else 0.18))
	_canvas.draw_arc(c, JOY_RADIUS, 0, TAU, 48, Color(1, 1, 1, 0.7 if active else 0.4), 3.0, true)
	_canvas.draw_circle(c + (_joy_knob if active else Vector2.ZERO), 34.0,
		Color(1, 1, 1, 0.65 if active else 0.35))

	var player := get_tree().get_first_node_in_group("player")
	var buttons := _buttons()
	for name: String in buttons:
		var b: Array = buttons[name]
		var col := BUTTON_PRESSED if _pressed.has(name) else BUTTON_COLOR
		var alpha := 1.0
		if name == "attack" and player and not player.get("has_weapon"):
			alpha = 0.35  # niente livella: pulsante spento
		_canvas.draw_circle(b[0], b[1], Color(col, col.a * alpha))
		_canvas.draw_arc(b[0], b[1], 0, TAU, 40, Color(OUTLINE, OUTLINE.a * alpha), 3.0, true)
		var fs := 22 if b[1] > 50.0 else 16
		var text: String = b[2]
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, fs).x
		_canvas.draw_string_outline(font, b[0] + Vector2(-w * 0.5, fs * 0.35), text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, Color(0.1, 0.15, 0.3, 0.8 * alpha))
		_canvas.draw_string(font, b[0] + Vector2(-w * 0.5, fs * 0.35), text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1, 1, 1, alpha))


func _process(_delta: float) -> void:
	if visible:
		_canvas.queue_redraw()  # il pulsante della livella si accende/spegne


# --- Pausa ----------------------------------------------------------------------------

func _build_pause_panel() -> void:
	_pause_panel = ColorRect.new()
	_pause_panel.color = Color(0.05, 0.1, 0.25, 0.6)
	_pause_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_panel.hide()
	add_child(_pause_panel)
	var col := VBoxContainer.new()
	col.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	col.grow_horizontal = Control.GROW_DIRECTION_BOTH
	col.grow_vertical = Control.GROW_DIRECTION_BOTH
	col.custom_minimum_size = Vector2(380, 0)
	col.add_theme_constant_override("separation", 16)
	_pause_panel.add_child(col)
	var title := Label.new()
	title.text = "PAUSA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_outline_color", Color(0.1, 0.15, 0.3))
	title.add_theme_constant_override("outline_size", 12)
	col.add_child(title)
	for item in [["Riprendi", _close_pause], ["Ricomincia il livello", _restart],
			["Schermo intero", _toggle_fullscreen], ["Torna al menu", _to_menu]]:
		var b := Button.new()
		b.text = item[0]
		b.custom_minimum_size.y = 72
		b.add_theme_font_size_override("font_size", 30)
		b.pressed.connect(item[1])
		col.add_child(b)
		if item[0] == "Schermo intero":
			_fullscreen_button = b


func _open_pause() -> void:
	_release_all()
	_update_fullscreen_text()
	_pause_panel.show()
	get_tree().paused = true


func _close_pause() -> void:
	_pause_panel.hide()
	get_tree().paused = false


func _toggle_fullscreen() -> void:
	Game.toggle_fullscreen()
	_update_fullscreen_text.call_deferred()


func _update_fullscreen_text() -> void:
	_fullscreen_button.text = "Esci da schermo intero" if Game.is_fullscreen() else "Schermo intero"


func _restart() -> void:
	_close_pause()
	Game.reload_level()


func _to_menu() -> void:
	_close_pause()
	Game.go_to_menu()
