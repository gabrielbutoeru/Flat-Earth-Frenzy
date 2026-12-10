extends Control
## Mappa dei mondi: la schermata iniziale del gioco.
## Ogni mondo (Game.WORLDS) è una Terra piatta in 3D (WorldMap3D, in una
## SubViewport dietro all'interfaccia) con i suoi livelli lungo un sentiero. I mondi si aprono finendo il precedente e raccogliendo stelle;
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
var _lock_label: Label
var _map: WorldMap3D
var _shown_world := -1
var _spin := 0.0


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Game.play_music(Game.MUSIC_MENU)
	get_tree().paused = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Game.hide_loading()
	_build_map()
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


# --- Interfaccia ------------------------------------------------------------------

## La mappa 3D riempie lo schermo, sotto a tutti i pulsanti.
func _build_map() -> void:
	var box := SubViewportContainer.new()
	box.stretch = true
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(box)
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_2X
	vp.handle_input_locally = false
	box.add_child(vp)
	_map = WorldMap3D.new()
	vp.add_child(_map)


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

	_lock_label = _label("", 34, Color.WHITE)
	_lock_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_lock_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_lock_label.grow_vertical = Control.GROW_DIRECTION_BOTH
	_lock_label.offset_top = 90
	add_child(_lock_label)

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
	if _shown_world != _world:
		_map.show_world(_world, reason == "", _spin)
		_shown_world = _world
		_spin = 0.0
	_lock_label.text = reason
	if reason == "":
		_map.select(_selected)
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
	var positions := _map.level_screen_positions()
	for i in positions.size():
		if event.position.distance_to(positions[i]) <= NODE_RADIUS * 1.6:
			if i == _selected:
				_play_selected()
			else:
				_selected = i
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
		_spin = -0.9 * step
		var n: int = Game.WORLDS[w].levels.size()
		_selected = 0 if step > 0 else maxi(n - 1, 0)
	else:
		_selected = target
	_refresh()


func _change_world(step: int) -> void:
	var w := clampi(_world + step, 0, Game.WORLDS.size() - 1)
	if w == _world:
		return
	_spin = -0.9 * step
	_world = w
	_selected = 0
	_refresh()


func _play_selected() -> void:
	if _play.disabled or Game.WORLDS[_world].levels.is_empty():
		return
	Game.change_scene(Game.LEVELS[_level_index()].path)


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
