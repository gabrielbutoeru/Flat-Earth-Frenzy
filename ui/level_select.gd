extends Control
## Mappa dei mondi: la schermata iniziale del gioco.
## Ogni mondo (Game.WORLDS) è una Terra piatta con i suoi livelli lungo un
## sentiero. I mondi si aprono finendo il precedente e raccogliendo stelle;
## dentro un mondo i livelli si aprono in ordine.
## Comandi: frecce/WASD/levetta per scegliere (oltre l'ultimo livello si passa
## al mondo dopo), Invio/Spazio/(A) per giocare. Col touch: tocca un livello
## per sceglierlo, toccalo di nuovo (o GIOCA) per partire; ◀ ▶ cambiano mondo.

const INK := Color(0.12, 0.18, 0.32)
const GOLD := Color(1.0, 0.84, 0.25)
const LOCKED := Color(0.55, 0.6, 0.68)
const NODE_RADIUS := 42.0

var _world := 0
var _selected := 0  # indice nel mondo corrente
var _time := 0.0
var _pop := 0.0  # piccolo salto di Tim quando cambia selezione

var _title: Label
var _stars_label: Label
var _unlock: Button
var _fullscreen: Button
var _info_title: Label
var _info_stats: Label
var _play: Button
var _prev: Button
var _next: Button
var _toast: Label


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Game.hide_loading()
	_build_ui()
	_pick_start()
	if Game.just_unlocked_world >= 0:
		_world = Game.just_unlocked_world
		_selected = 0
		_show_toast("MONDO %d SBLOCCATO!" % (_world + 1))
		Game.just_unlocked_world = -1
	_refresh()


## Si riparte dal livello giusto: il primo aperto e non ancora finito dopo
## l'ultimo giocato, o l'ultimo giocato.
func _pick_start() -> void:
	var start := 0
	if Game.last_level != "":
		for i in Game.LEVELS.size():
			if Game.LEVELS[i].path == Game.last_level:
				start = i
		if Game.is_level_done(start) and start + 1 < Game.LEVELS.size() \
				and Game.is_level_unlocked(start + 1):
			start += 1
	else:
		for i in Game.LEVELS.size():
			if Game.is_level_unlocked(i) and not Game.is_level_done(i):
				start = i
				break
	_world = maxi(Game.world_of_level(start), 0)
	_selected = maxi(Game.WORLDS[_world].levels.find(start), 0)


func _process(delta: float) -> void:
	_time += delta
	# Si può uscire dallo schermo intero anche con Esc (o dal browser).
	var fs_text := "Esci da schermo intero" if Game.is_fullscreen() else "Schermo intero"
	if _fullscreen.text != fs_text:
		_fullscreen.text = fs_text
	_pop = maxf(_pop - delta * 3.0, 0.0)
	queue_redraw()


# --- Interfaccia ------------------------------------------------------------------

func _build_ui() -> void:
	_title = _label("", 40, Color.WHITE)
	_title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_title.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_title.offset_top = 22
	add_child(_title)
	_stars_label = _label("", 30, GOLD)
	_stars_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_stars_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_stars_label.offset_top = 26
	_stars_label.offset_right = -28
	add_child(_stars_label)

	_prev = _round_button("◀")
	_prev.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	_prev.offset_left = 18
	_prev.pressed.connect(_change_world.bind(-1))
	add_child(_prev)
	_next = _round_button("▶")
	_next.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	_next.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_next.offset_right = -18
	_next.pressed.connect(_change_world.bind(1))
	add_child(_next)

	var quit := _round_button("✕")
	quit.custom_minimum_size = Vector2(54, 54)
	quit.position = Vector2(18, 18)
	quit.pressed.connect(func(): get_tree().quit())
	add_child(quit)

	# Sblocco temporaneo di tutti i livelli, per provare il gioco.
	_unlock = _round_button("")
	_unlock.custom_minimum_size = Vector2(0, 54)
	_unlock.add_theme_font_size_override("font_size", 20)
	for state in ["normal", "hover", "pressed"]:
		(_unlock.get_theme_stylebox(state) as StyleBoxFlat).set_content_margin_all(14)
	_unlock.pressed.connect(_toggle_unlock_all)
	_fullscreen = _round_button("")
	_fullscreen.custom_minimum_size = Vector2(0, 54)
	_fullscreen.add_theme_font_size_override("font_size", 20)
	for state in ["normal", "hover", "pressed"]:
		(_fullscreen.get_theme_stylebox(state) as StyleBoxFlat).set_content_margin_all(14)
	_fullscreen.pressed.connect(func(): Game.toggle_fullscreen())
	# In colonna: affiancati coprirebbero il titolo del mondo sugli schermi stretti.
	var top_col := VBoxContainer.new()
	top_col.position = Vector2(84, 18)
	top_col.add_theme_constant_override("separation", 10)
	top_col.add_child(_unlock)
	top_col.add_child(_fullscreen)
	add_child(top_col)

	# Riquadro in basso: livello scelto e pulsante GIOCA.
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.offset_bottom = -18
	panel.custom_minimum_size = Vector2(720, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.92)
	sb.set_corner_radius_all(22)
	sb.set_content_margin_all(16)
	sb.shadow_color = Color(0, 0, 0, 0.2)
	sb.shadow_size = 8
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	panel.add_child(row)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	_info_title = _label("", 30, INK)
	_info_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_info_title.add_theme_constant_override("outline_size", 0)
	info.add_child(_info_title)
	_info_stats = _label("", 22, Color(0.3, 0.4, 0.55))
	_info_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_info_stats.add_theme_constant_override("outline_size", 0)
	info.add_child(_info_stats)
	_play = Button.new()
	_play.text = "GIOCA ▶"
	_play.focus_mode = Control.FOCUS_NONE
	_play.custom_minimum_size = Vector2(220, 76)
	_play.add_theme_font_size_override("font_size", 32)
	for state in ["font_color", "font_hover_color", "font_pressed_color"]:
		_play.add_theme_color_override(state, INK)
	_play.add_theme_color_override("font_disabled_color", Color(INK, 0.4))
	_play.add_theme_stylebox_override("normal", _box(GOLD))
	_play.add_theme_stylebox_override("hover", _box(GOLD.lightened(0.2)))
	_play.add_theme_stylebox_override("pressed", _box(GOLD.darkened(0.15)))
	_play.add_theme_stylebox_override("disabled", _box(Color(0.85, 0.87, 0.9)))
	_play.pressed.connect(_play_selected)
	row.add_child(_play)

	_toast = _label("", 54, GOLD)
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_toast.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toast.grow_vertical = Control.GROW_DIRECTION_BOTH
	_toast.offset_top = -120
	_toast.modulate.a = 0.0
	add_child(_toast)


func _toggle_unlock_all() -> void:
	Game.set_unlock_all(not Game.unlock_all)
	_show_toast("Tutti i livelli sbloccati!" if Game.unlock_all else "Livelli di nuovo bloccati")
	_refresh()


func _refresh() -> void:
	var w: Dictionary = Game.WORLDS[_world]
	_unlock.text = "Riblocca i livelli" if Game.unlock_all else "Sblocca tutto"
	_title.text = "Mondo %d · %s" % [_world + 1, w.title]
	_stars_label.text = "★ %d" % Game.total_stars_collected()
	_prev.disabled = _world == 0
	_next.disabled = _world == Game.WORLDS.size() - 1
	var reason := Game.world_lock_reason(_world)
	if reason != "":
		_info_title.text = "Mondo chiuso"
		_info_stats.text = reason
		_play.disabled = true
		return
	var index := _level_index()
	var info: Dictionary = Game.LEVELS[index]
	var p := Game.level_progress(info.path)
	_info_title.text = "%d-%d  %s" % [_world + 1, _selected + 1, info.title]
	if not Game.is_level_unlocked(index):
		_info_stats.text = "Finisci il livello precedente per aprirlo"
		_play.disabled = true
	elif p.get("done", false):
		var stars := ""
		if int(p.get("total_stars", 0)) > 0:
			stars = "    " + "★".repeat(p.stars) + "☆".repeat(maxi(p.total_stars - p.stars, 0))
		_info_stats.text = "Completato ✔    Monete %d/%d%s" % [p.coins, p.total_coins, stars]
		_play.disabled = false
	else:
		_info_stats.text = "Nuovo livello!"
		_play.disabled = false


func _level_index() -> int:
	return Game.WORLDS[_world].levels[_selected]


# --- Comandi ------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		_move(1)
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		_move(-1)
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("jump"):
		_play_selected()
	elif event.is_action_pressed("ui_cancel"):
		get_tree().quit()
	else:
		return
	get_viewport().set_input_as_handled()


## Tocco o clic su un livello: lo sceglie; se era già scelto, parte.
func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var positions := _node_positions()
	for i in positions.size():
		if event.position.distance_to(positions[i]) <= NODE_RADIUS * 1.4:
			if i == _selected:
				_play_selected()
			else:
				_selected = i
				_pop = 1.0
				_refresh()
			return


## Avanti/indietro lungo il sentiero; oltre i bordi si cambia mondo.
func _move(step: int) -> void:
	var count: int = Game.WORLDS[_world].levels.size()
	var target := _selected + step
	if count == 0 or target < 0 or target >= count:
		var w := _world + step
		if w < 0 or w >= Game.WORLDS.size():
			return
		_world = w
		var n: int = Game.WORLDS[w].levels.size()
		_selected = 0 if step > 0 else maxi(n - 1, 0)
	else:
		_selected = target
	_pop = 1.0
	_refresh()


func _change_world(step: int) -> void:
	var w := clampi(_world + step, 0, Game.WORLDS.size() - 1)
	if w == _world:
		return
	_world = w
	_selected = 0
	_pop = 1.0
	_refresh()


func _play_selected() -> void:
	if _play.disabled or Game.WORLDS[_world].levels.is_empty():
		return
	Game.change_scene(Game.LEVELS[_level_index()].path)


# --- Disegno --------------------------------------------------------------------------

## Posizioni dei livelli sulla mappa: un sentiero a zig-zag da sinistra a destra.
func _node_positions() -> Array[Vector2]:
	var s := size
	var levels: Array = Game.WORLDS[_world].levels
	var res: Array[Vector2] = []
	var n := levels.size()
	for i in n:
		var t := (i + 0.5) / n
		var x := lerpf(s.x * 0.2, s.x * 0.8, t) if n > 1 else s.x * 0.5
		var y := s.y * (0.44 if i % 2 == 0 else 0.6)
		res.append(Vector2(x, y))
	return res


func _draw() -> void:
	var s := size
	var w: Dictionary = Game.WORLDS[_world]
	var unlocked := Game.is_world_unlocked(_world)
	# Cielo
	var sky := Gradient.new()
	sky.set_color(0, Color(0.36, 0.62, 0.95))
	sky.set_color(1, Color(0.8, 0.9, 1.0))
	for i in 24:
		draw_rect(Rect2(0, s.y * i / 24.0, s.x, s.y / 24.0 + 1), sky.sample(i / 23.0))
	# La Terra piatta del mondo: bordo di ghiaccio, mare, terra.
	var c := Vector2(s.x * 0.5, s.y * 0.53)
	var rx := s.x * 0.44
	var ry := s.y * 0.3
	var dim := 1.0 if unlocked else 0.55
	_ellipse(c + Vector2(0, 18), rx * 1.01, ry * 1.06, Color(0.35, 0.25, 0.18).darkened(1.0 - dim))
	_ellipse(c, rx, ry, Color(0.95, 0.97, 1.0).darkened(0.3 * (1.0 - dim)))
	_ellipse(c, rx * 0.95, ry * 0.9, Color(w.sea).darkened(0.4 * (1.0 - dim)))
	var land: Color = Color(w.land).darkened(0.4 * (1.0 - dim))
	_ellipse(c, rx * 0.78, ry * 0.68, land)
	for k in 6:
		var a := TAU * k / 6.0 + 0.4
		_ellipse(c + Vector2(cos(a) * rx * 0.7, sin(a) * ry * 0.62), rx * 0.13, ry * 0.15, land)

	var font := ThemeDB.fallback_font
	if not unlocked:
		_draw_lock(c, 1.6)
		var reason := Game.world_lock_reason(_world)
		var tw := font.get_string_size(reason, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
		draw_string_outline(font, c + Vector2(-tw * 0.5, 100), reason, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, 10, INK)
		draw_string(font, c + Vector2(-tw * 0.5, 100), reason, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color.WHITE)
		return

	var positions := _node_positions()
	var levels: Array = w.levels
	# Sentiero tratteggiato tra i livelli.
	for i in positions.size() - 1:
		var a := positions[i]
		var b := positions[i + 1]
		var steps := int(a.distance_to(b) / 22.0)
		for k in range(1, steps):
			var p := a.lerp(b, float(k) / steps)
			var open := Game.is_level_unlocked(levels[i + 1])
			draw_circle(p, 5.0, Color(1, 1, 1, 0.9) if open else Color(1, 1, 1, 0.35))
	# Livelli
	for i in positions.size():
		var index: int = levels[i]
		var p := positions[i]
		var open := Game.is_level_unlocked(index)
		var done := Game.is_level_done(index)
		var col := GOLD if done else (Color.WHITE if open else LOCKED)
		var r := NODE_RADIUS * (1.12 if i == _selected else 1.0)
		draw_circle(p + Vector2(0, 6), r, Color(0, 0, 0, 0.2))
		draw_circle(p, r, col)
		draw_arc(p, r, 0, TAU, 40, INK, 4.0, true)
		if open:
			var text := str(i + 1)
			var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
			draw_string(font, p + Vector2(-tw * 0.5, 12), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, INK)
		else:
			_draw_lock(p, 0.6)
		# Stelle del livello sotto il cerchio.
		var prog := Game.level_progress(Game.LEVELS[index].path)
		var total := int(prog.get("total_stars", 3))
		var got := int(prog.get("stars", 0))
		for k in total:
			var sp := p + Vector2((k - (total - 1) * 0.5) * 26.0, r + 20)
			_draw_star(sp, 11.0, GOLD if k < got else Color(1, 1, 1, 0.45))
	# Tim sopra il livello scelto, che saltella.
	if _selected < positions.size():
		var bounce := absf(sin(_time * 3.0)) * 8.0 + _pop * 22.0
		_draw_tim(positions[_selected] + Vector2(0, -NODE_RADIUS - 46 - bounce))


func _ellipse(center: Vector2, rx: float, ry: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 48:
		var a := TAU * i / 48.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, color)


func _draw_star(center: Vector2, radius: float, color: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2 + TAU * i / 10.0
		var r := radius if i % 2 == 0 else radius * 0.45
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(pts, color)
	pts.append(pts[0])
	draw_polyline(pts, Color(INK, 0.6), 1.5, true)


func _draw_lock(center: Vector2, k: float) -> void:
	draw_arc(center + Vector2(0, -10) * k, 14.0 * k, PI, TAU, 16, INK, 6.0 * k, true)
	draw_rect(Rect2(center + Vector2(-20, -10) * k, Vector2(40, 32) * k), INK)
	draw_circle(center + Vector2(0, 4) * k, 4.0 * k, LOCKED)


## Testa di Tim: pelato, baffoni e cappello di stagnola.
func _draw_tim(p: Vector2) -> void:
	draw_circle(p + Vector2(0, 30), 14, Color(0, 0, 0, 0.15))
	draw_circle(p, 26, Color(0.96, 0.75, 0.6))
	draw_arc(p, 26, 0, TAU, 32, INK, 3.0, true)
	draw_circle(p + Vector2(-9, -4), 3.5, INK)
	draw_circle(p + Vector2(9, -4), 3.5, INK)
	var stache := PackedVector2Array([p + Vector2(-17, 9), p + Vector2(0, 3), p + Vector2(17, 9),
		p + Vector2(10, 14), p + Vector2(0, 9), p + Vector2(-10, 14)])
	draw_colored_polygon(stache, Color(0.25, 0.17, 0.12))
	var hat := PackedVector2Array([p + Vector2(-22, -16), p + Vector2(22, -16), p + Vector2(0, -50)])
	draw_colored_polygon(hat, Color(0.82, 0.85, 0.9))
	hat.append(hat[0])
	draw_polyline(hat, INK, 3.0, true)


# --- Utilità ------------------------------------------------------------------------

func _show_toast(text: String) -> void:
	_toast.text = text
	_toast.modulate.a = 1.0
	_toast.pivot_offset = _toast.size * 0.5
	_toast.scale = Vector2.ONE * 0.3
	var tw := create_tween()
	tw.tween_property(_toast, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.8)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.5)


func _round_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(72, 72)
	b.add_theme_font_size_override("font_size", 30)
	for state in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(state, INK)
	b.add_theme_color_override("font_disabled_color", Color(INK, 0.25))
	b.add_theme_stylebox_override("normal", _box(Color(1, 1, 1, 0.85), 36))
	b.add_theme_stylebox_override("hover", _box(Color.WHITE, 36))
	b.add_theme_stylebox_override("pressed", _box(GOLD, 36))
	b.add_theme_stylebox_override("disabled", _box(Color(1, 1, 1, 0.35), 36))
	return b


func _box(color: Color, radius := 18) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(8)
	return sb


func _label(text: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.1, 0.15, 0.3))
	l.add_theme_constant_override("outline_size", maxi(font_size / 6, 4))
	return l
