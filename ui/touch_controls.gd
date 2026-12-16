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
const INK := Color("#0d1934")
const AQUA := Color("#70f8e6")
const GOLD := Color("#ffda78")
var _armed := false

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


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED] and is_node_ready():
		_release_all()

func _exit_tree() -> void:
	_release_all()
	if get_tree():
		get_tree().paused = false


func _on_touch_mode_changed(enabled: bool) -> void:
	visible = enabled or _pause_panel.visible
	_canvas.visible = enabled and not _pause_panel.visible
	if not enabled:
		_release_all()


# --- Disposizione ----------------------------------------------------------------

func _size() -> Vector2:
	return _canvas.get_viewport_rect().size


## Pulsanti: nome -> [centro, raggio, scritta, azione].
func _buttons() -> Dictionary:
	var s := _size()
	var scale := clampf(minf(s.x / 1040.0, s.y / 648.0), 0.49, 1.45)
	var top := Vector2(s.x,0)
	if OS.has_feature("mobile"):
		var safe := Rect2(DisplayServer.get_display_safe_area())
		if safe.has_area():
			var bounds := _canvas.get_screen_transform().affine_inverse() * safe
			top = Vector2(bounds.end.x,bounds.position.y)
	return {
		"jump": [Vector2(s.x * 0.86, s.y * 0.82), 62.0 * scale, "SALTO", "jump"],
		"attack": [Vector2(s.x * 0.68, s.y * 0.9), 44.0 * scale, "COLPO", "attack"],
		"crouch": [Vector2(s.x * 0.88, s.y * 0.61), 38.0 * scale, "GIÙ", "crouch"],
		"pause": [top + Vector2(-48,46)*scale, 25.0 * scale, "II", ""],
	}


func _joy_rest() -> Vector2:
	var s := _size()
	return Vector2(s.x * 0.17, s.y * 0.81)


# --- Input --------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if Home.playing() and not Game.completed and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if _pause_panel.visible: _close_pause()
		elif not get_tree().paused: _open_pause()
		return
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
			var stage := get_tree().current_scene
			if stage and stage.has_method("orbit_drag"):
				stage.orbit_drag(event.relative)
			else:
				var rig := get_tree().get_first_node_in_group("camera_rig")
				if rig: rig.touch_look(event.relative)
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
	var active := "joy" in _touches.values()
	var c := _joy_center if active else _joy_rest()
	var r := JOY_RADIUS
	_canvas.draw_circle(c, r, Color(INK,.45 if active else .26),true,-1,true)
	_canvas.draw_arc(c,r,0,TAU,64,Color(Color.WHITE,.54),2.0,true)
	for j in 4:
		var a := j*PI/2
		_canvas.draw_arc(c,r-6,a-.28,a+.28,14,Color(AQUA,.81),3,true)
		var d := Vector2.from_angle(a)
		var t := d.orthogonal()
		_canvas.draw_polyline(PackedVector2Array([c+53*d-8*t,c+61*d,c+53*d+8*t]),Color(Color.WHITE,.54),3,true)
	var knob := c+(_joy_knob if active else Vector2.ZERO)
	_canvas.draw_circle(knob,35,Color(INK,.76),true,-1,true)
	_canvas.draw_circle(knob,32,Color(AQUA,.46 if active else .17),true,-1,true)
	_canvas.draw_arc(knob,32,0,TAU,48,AQUA if active else Color.WHITE,2.4,true)
	var buttons := _buttons()
	for name: String in buttons:
		var b: Array = buttons[name]
		var pos: Vector2 = b[0]
		var radius: float = b[1]
		var pressed := _pressed.has(name)
		var tint := GOLD if name in ["jump","pause"] else AQUA
		var alpha := .54 if name=="attack" and not _armed else 1.0
		_canvas.draw_circle(pos,radius+2,Color(INK,.54*alpha),true,-1,true)
		_canvas.draw_circle(pos,radius-1,Color(tint if pressed else INK,.87*alpha if pressed or name=="pause" else .45*alpha),true,-1,true)
		_canvas.draw_arc(pos,radius,0,TAU,64,Color(tint,alpha),2.5,true)
		_canvas.draw_arc(pos,radius-5,PI*1.1,PI*1.82,32,Color(Color.WHITE,.37*alpha),1.8,true)
		var fg := Color(INK if pressed else Color.WHITE,alpha)
		var w := radius*.103
		if name=="pause":
			for s in [-1,1]:
				_canvas.draw_rect(Rect2(pos+Vector2(s*.185-.091,-.353)*radius,Vector2(.182,.706)*radius),fg)
		elif name=="attack":
			var bolt := PackedVector2Array()
			for p in [Vector2(.07,-.52),Vector2(-.42,.09),Vector2(-.08,.09),Vector2(-.19,.56),Vector2(.43,-.14),Vector2(.12,-.14),Vector2(.31,-.52)]:
				bolt.append(pos+radius*p)
			_canvas.draw_colored_polygon(bolt,fg)
		else:
			var dir := -1.0 if name=="jump" else 1.0
			for i in 2:
				var tip := pos+Vector2(0,dir*(.46-i*.39)*radius)
				var d := Vector2(.42,-dir*.344)*radius
				_canvas.draw_polyline(PackedVector2Array([tip+d,tip,tip+Vector2(-d.x,d.y)]),fg,w,true)


func _process(_delta: float) -> void:
	if visible:
		var player := get_tree().get_first_node_in_group("player")
		var armed: bool = player != null and (player.get("has_weapon") or player.get("has_whip"))
		if _armed != armed:
			_armed = armed
			_canvas.queue_redraw()


# --- Pausa ----------------------------------------------------------------------------

func _build_pause_panel() -> void:
	if Home.playing():
		var panel := preload("res://home/quality_pause.gd").new()
		panel.hide()
		add_child(panel)
		panel.build(self)
		_pause_panel = panel
		_fullscreen_button = panel.fullscreen
		return
	_pause_panel = ColorRect.new()
	_pause_panel.color = Color(INK, 0.86)
	_pause_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_panel.hide()
	add_child(_pause_panel)
	var col := VBoxContainer.new()
	col.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	col.grow_horizontal = Control.GROW_DIRECTION_BOTH
	col.grow_vertical = Control.GROW_DIRECTION_BOTH
	col.custom_minimum_size = Vector2(minf(380.0, _size().x * 0.82), 0)
	col.add_theme_constant_override("separation", 16)
	_pause_panel.add_child(col)
	var title := Label.new()
	title.text = tr("PAUSED") if Home.playing() else "PAUSA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", GOLD)
	col.add_child(title)
	for item in [["Riprendi", _close_pause], ["Ricomincia il livello", _restart],
			["Schermo intero", _toggle_fullscreen], ["Torna al menu", _to_menu]]:
		var b := Button.new()
		b.text = tr(["Resume", "Restart level", "Fullscreen", "Back to map"][col.get_child_count()-1]) if Home.playing() else item[0]
		b.custom_minimum_size.y = 72
		b.add_theme_font_size_override("font_size", 30)
		for state in ["normal","hover","pressed","focus"]:
			var frame := StyleBoxFlat.new()
			frame.bg_color = Color("#283f5c") if state=="normal" else Color("#10636b")
			frame.set_corner_radius_all(18)
			frame.set_border_width_all(2)
			frame.border_color = GOLD if item[0]=="Riprendi" else Color("#7897b3")
			b.add_theme_stylebox_override(state,frame)
		b.pressed.connect(item[1])
		col.add_child(b)
		if item[0] == "Schermo intero":
			_fullscreen_button = b


func _open_pause() -> void:
	_release_all()
	_update_fullscreen_text()
	if Home.playing(): get_parent().canvas.hide()
	_canvas.hide()
	show()
	_pause_panel.show()
	get_tree().paused = true


func _close_pause() -> void:
	_pause_panel.hide()
	if Home.playing(): get_parent().canvas.show()
	_canvas.visible = Game.touch_mode
	visible = Game.touch_mode
	get_tree().paused = false


func _toggle_fullscreen() -> void:
	Game.toggle_fullscreen()
	_update_fullscreen_text.call_deferred()


func _update_fullscreen_text() -> void:
	if Home.playing():
		_fullscreen_button.text = tr("Exit fullscreen") if Game.is_fullscreen() else tr("Fullscreen")
		return
	_fullscreen_button.text = "Esci da schermo intero" if Game.is_fullscreen() else "Schermo intero"


func _restart() -> void:
	_close_pause()
	Game.reload_level()


func _to_menu() -> void:
	_close_pause()
	Game.go_to_menu()
