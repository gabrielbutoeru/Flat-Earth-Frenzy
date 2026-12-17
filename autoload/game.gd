extends Node
## Stato globale del gioco (autoload "Game").
## Tiene il conto delle monete, gestisce la vittoria e registra i comandi.

signal coins_changed(collected: int, total: int)
signal stars_changed(collected: int, total: int)
signal health_changed(health: int, max_health: int)
signal level_completed
signal magnet_changed(scale: float)
## Messaggio temporaneo da mostrare a schermo (lo visualizza l'HUD).
signal message(text: String, duration: float)
## Un oggetto del giocatore è andato perso (es. "weapon", "foil_hat"):
## il suo power-up ricompare nel livello.
signal item_lost(kind: String)
## Si è passati ai comandi touch (o tornati a tastiera/gamepad).
signal touch_mode_changed(enabled: bool)
## Tempo rimasto (secondi) e secondi appena aggiunti (orologi).
signal time_changed(left: float)
signal time_added(seconds: float)
## Tempo scaduto: Tim perde tutti i cuori (lo ascolta il giocatore).
signal time_up

var coins := 0
var total_coins := 0
## Stelle nascoste del livello (0 = il livello non ne ha).
var stars := 0
var total_stars := 0
var completed := false
## Livello successivo (lo imposta ogni livello all'avvio; vuoto = ultimo).
var next_level := ""
var max_health := 3
## Tempo del livello: scorre solo mentre si gioca (non in pausa, non durante il
## caricamento, non a livello finito). 0 = livello senza tempo.
var time_left := 0.0
var timed := false
var health := 3
## Forza dell'aiuto all'atterraggio ("magnetismo"), per tutto il gioco.
## 0 = spento, 1 = normale. Si cambia in gioco col tasto M.
var magnet_scale := 1.0
const MAGNET_STEPS: Array[float] = [0.0, 0.5, 1.0, 1.5, 2.0]

## Mappa dei mondi (la scena iniziale del gioco).
const MENU_SCENE := "res://ui/level_select.tscn"
## Tutti i livelli, in ordine: li mostra il selettore.
const LEVELS: Array[Dictionary] = [
	{"path": "res://levels/level_01.tscn", "title": "La Pianura Piatta"},
	{"path": "res://levels/level_02.tscn", "title": "Il Muro di Ghiaccio"},
	{"path": "res://levels/level_03.tscn", "title": "Le Isole del Cielo"},
	{"path": "res://levels/level_04.tscn", "title": "La Calotta Polare"},
	{"path": "res://levels/level_05.tscn", "title": "La Dimensione Piatta"},
	{"path": "res://levels/level_06.tscn", "title": "Appesi al Firmamento"},
	{"path": "res://levels/level_07.tscn", "title": "Il Cantiere della Verità"},
	{"path": "res://levels/level_08.tscn", "title": "Il Grande Complotto"},
	{"path": "res://levels/level_09.tscn", "title": "Il Lato Piatto della Luna"},
	{"path": "res://levels/level_10.tscn", "title": "Ciak! Fuga dal Set"},
	{"path": "res://levels/level_11.tscn", "title": "La Costa di Atlantide"},
]
## Mondi: gruppi di livelli (indici in LEVELS). Un mondo si apre quando il
## mondo precedente è finito E si hanno abbastanza stelle in tutto il gioco.
## Un mondo senza livelli è "prossimamente". "night": cielo nero stellato nella mappa.
## "underwater": il disco è in fondo al mare (bolle, coralli, luce verde-acqua).
const WORLDS: Array[Dictionary] = [
	{"title": "KI · La pianura nasconde una via", "stars_needed": 0, "levels": [0, 1, 2],
		"land": Color(0.36, 0.7, 0.32), "sea": Color(0.25, 0.55, 0.85)},
	{"title": "SHO · Salti oltre i confini", "stars_needed": 4, "levels": [3, 4, 5],
		"land": Color(0.92, 0.96, 1.0), "sea": Color(0.45, 0.7, 0.95)},
	{"title": "TEN · Il cielo è un set?", "stars_needed": 10, "levels": [6, 7],
		"land": Color(0.85, 0.62, 0.35), "sea": Color(0.2, 0.25, 0.5)},
	{"title": "KETSU · Oltre la mappa", "stars_needed": 16, "levels": [8, 9, 10],
		"land": Color(0.74, 0.74, 0.77), "sea": Color(0.12, 0.62, 0.78), "underwater": true},
]
const SAVE_PATH := "user://progress.cfg"
## Progressi salvati, per percorso del livello:
## {"done": bool, "coins": int, "total_coins": int, "stars": int, "total_stars": int}
var progress := {}

## Comandi touch: joystick e pulsanti a schermo, camera guidata e salti
## semplificati. Si attiva da sola al primo tocco sullo schermo (e sui
## dispositivi mobili); per provarla sul PC: avvia con "-- --touch".
var touch_mode := false
## Ultimo livello giocato (la mappa riparte da lì).
var last_level := ""
## Mondo appena sbloccato finendo un livello (-1 = nessuno): lo festeggia la mappa.
var just_unlocked_world := -1
## Tutto sbloccato (per provare il gioco): pulsante nella mappa dei mondi,
## oppure avvia con "-- --sblocca-tutto". Il pulsante se lo ricorda.
var unlock_all := false
const SETTINGS_PATH := "user://settings.cfg"

## Musiche (assets/audio/music): una per i livelli e una per la mappa.
const MUSIC_LEVEL := preload("res://assets/audio/music/Level-RetroBeat.ogg")
const MUSIC_MENU := preload("res://assets/audio/music/Menu-RetroMystic.ogg")
## Volume della musica (dB): più bassa degli effetti.
const MUSIC_VOLUME_DB := -12.0
var _music: AudioStreamPlayer

## Ritmo: battiti al minuto e istante (s) del primo battere della musica del
## livello. Gli oggetti "a tempo" chiedono rhythm_seconds()/rhythm_beat():
## finché quella musica suona si segue la canzone, altrimenti un orologio
## interno con lo stesso tempo (così si muovono comunque).
var rhythm_bpm := 120.0
var rhythm_offset := 0.0
var rhythm_stream: AudioStream = null
var _rhythm_free := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Ogni pulsante dell'interfaccia fa "clic".
	get_tree().node_added.connect(_on_node_added)
	_setup_input()
	_load_progress()
	if OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios") \
			or "--touch" in OS.get_cmdline_user_args():
		set_touch_mode(true)
	var settings := ConfigFile.new()
	settings.load(SETTINGS_PATH)
	unlock_all = "--sblocca-tutto" in OS.get_cmdline_user_args() \
			or bool(settings.get_value("prove", "sblocca_tutto", false))
	# Sul web il browser permette lo schermo intero solo dopo un clic o un tasto:
	# all'avvio si parte sempre nella pagina.
	if not OS.has_feature("web") and bool(settings.get_value("video", "schermo_intero", false)):
		set_fullscreen(true)


# --- Tempo del livello ------------------------------------------------------------

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_rhythm_free += delta
	if not timed or completed or time_left <= 0.0:
		return
	if _loading and _loading.visible:
		return
	var before := time_left
	time_left = maxf(time_left - delta, 0.0)
	if int(ceil(before)) != int(ceil(time_left)):
		time_changed.emit(time_left)
		# Ultimi 10 secondi: tic-tac.
		if time_left <= 10.0 and time_left > 0.0:
			Sfx.play(Sfx.tone(1800.0 if int(ceil(time_left)) % 2 == 0 else 1400.0, 0.05, 0.0, 0.3), -8.0)
	if time_left <= 0.0:
		time_up.emit()


## Orologio raccolto: più tempo.
func add_time(seconds: float) -> void:
	if not timed:
		return
	time_left += seconds
	time_changed.emit(time_left)
	time_added.emit(seconds)


# --- Ritmo -------------------------------------------------------------------------

## Imposta il ritmo della musica del livello.
func set_rhythm(stream: AudioStream, bpm: float, offset: float) -> void:
	rhythm_stream = stream
	rhythm_bpm = bpm
	rhythm_offset = offset
	_rhythm_free = 0.0


## Secondi sulla griglia del ritmo (0 = un battere). Segue la canzone se sta
## suonando, compensando il ritardo dell'audio.
func rhythm_seconds() -> float:
	if _music and _music.playing and rhythm_stream and _music.stream == rhythm_stream:
		var t := _music.get_playback_position() + AudioServer.get_time_since_last_mix() 			- AudioServer.get_output_latency()
		return t - rhythm_offset
	return _rhythm_free


func beat_length() -> float:
	return 60.0 / rhythm_bpm


## Battiti dall'inizio (con la parte decimale).
func rhythm_beat() -> float:
	return rhythm_seconds() / beat_length()


## Vero se sta suonando la musica del ritmo (non l'orologio interno).
func rhythm_live() -> bool:
	return _music != null and _music.playing and rhythm_stream != null and _music.stream == rhythm_stream


# --- Audio ----------------------------------------------------------------------

## Fa partire una musica (in loop). Se sta già suonando la stessa, continua
## senza ricominciare: riavviando un livello la musica non si interrompe.
func play_music(stream: AudioStream) -> void:
	if _music == null:
		_music = AudioStreamPlayer.new()
		_music.bus = &"Master"
		_music.volume_db = MUSIC_VOLUME_DB
		_music.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(_music)
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	if _music.stream == stream and _music.playing:
		return
	_music.stream = stream
	_music.play()


## Fa ripartire la musica dall'inizio (anche se è la stessa).
func restart_music(stream: AudioStream) -> void:
	stop_music()
	play_music(stream)


func stop_music() -> void:
	if _music:
		_music.stop()


func _on_node_added(node: Node) -> void:
	if node is BaseButton and not node.has_meta("click_sfx"):
		node.set_meta("click_sfx", true)
		(node as BaseButton).pressed.connect(func() -> void: Sfx.play(Sfx.CLICK, -6.0))


# --- Schermo intero -------------------------------------------------------------
# F11 (o Alt+Invio) e i pulsanti nella mappa e nella pausa touch.
# Sul web chiede al browser di mettere il gioco a tutto schermo; si esce anche
# con Esc. Sugli iPhone Safari non lo permette: lì non succede nulla.

## Area dello schermo libera da notch e bordi arrotondati, nelle coordinate
## della viewport di gioco. Android la dà in pixel fisici: con lo stretch
## "canvas_items" la viewport copre tutta la finestra, quindi basta scalarla.
## Se il valore è strano (troppo piccolo o fuori dallo schermo) si usa tutto.
func safe_rect(item: CanvasItem) -> Rect2:
	var view := item.get_viewport_rect()
	if not OS.has_feature("mobile"):
		return view
	var safe := Rect2(DisplayServer.get_display_safe_area())
	var window := Vector2(DisplayServer.window_get_size())
	if not safe.has_area() or window.x <= 0.0 or window.y <= 0.0:
		return view
	var ratio := view.size / window
	var local := view.intersection(Rect2(view.position + safe.position * ratio, safe.size * ratio))
	if local.size.x < view.size.x * 0.6 or local.size.y < view.size.y * 0.6:
		return view
	return local


func is_fullscreen() -> bool:
	var mode := DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN \
			or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func set_fullscreen(enabled: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if enabled
		else DisplayServer.WINDOW_MODE_WINDOWED)
	if not OS.has_feature("web"):
		var settings := ConfigFile.new()
		settings.load(SETTINGS_PATH)
		settings.set_value("video", "schermo_intero", enabled)
		settings.save(SETTINGS_PATH)


func toggle_fullscreen() -> void:
	set_fullscreen(not is_fullscreen())


## Sblocca (o riblocca) tutti i livelli. Non tocca i progressi salvati.
func set_unlock_all(value: bool) -> void:
	unlock_all = value
	var settings := ConfigFile.new()
	settings.load(SETTINGS_PATH)
	settings.set_value("prove", "sblocca_tutto", value)
	settings.save(SETTINGS_PATH)


func set_touch_mode(enabled: bool) -> void:
	if enabled == touch_mode:
		return
	touch_mode = enabled
	# Col touch il "clic" sinistro emulato non deve far colpire: si usa il
	# pulsante a schermo.
	for ev in InputMap.action_get_events("attack"):
		if ev is InputEventMouseButton:
			InputMap.action_erase_event("attack", ev)
	if not enabled:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		InputMap.action_add_event("attack", click)
	touch_mode_changed.emit(enabled)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed and not touch_mode:
		set_touch_mode(true)
	if event is InputEventKey and event.pressed and not event.echo:
		var key: Key = event.physical_keycode
		# Sul web F11 lo gestisce già il browser (schermo intero della pagina).
		if (key == KEY_F11 and not OS.has_feature("web")) or (key == KEY_ENTER and event.alt_pressed):
			toggle_fullscreen()
			get_viewport().set_input_as_handled()


func start_level(coin_count: int, star_count := 0, time_limit := 0.0) -> void:
	timed = time_limit > 0.0
	time_left = time_limit
	time_changed.emit(time_left)
	coins = 0
	total_coins = coin_count
	stars = 0
	total_stars = star_count
	stars_changed.emit(stars, total_stars)
	completed = false
	health = max_health
	coins_changed.emit(coins, total_coins)
	health_changed.emit(health, max_health)


func damage(amount := 1) -> void:
	health = maxi(health - amount, 0)
	health_changed.emit(health, max_health)


func heal(amount := 1) -> void:
	health = mini(health + amount, max_health)
	health_changed.emit(health, max_health)


## Il giocatore ha finito i cuori: breve pausa e il livello ricomincia.
func player_died() -> void:
	await get_tree().create_timer(1.5).timeout
	reload_level()


func collect_coin() -> void:
	Sfx.play(Sfx.COIN, -6.0, randf_range(0.97, 1.05))
	coins += 1
	coins_changed.emit(coins, total_coins)


func collect_star() -> void:
	# Due monete in salita: suono più "importante".
	Sfx.play(Sfx.COIN, -2.0, 0.8)
	get_tree().create_timer(0.13).timeout.connect(func() -> void: Sfx.play(Sfx.COIN, -2.0, 1.2))
	stars += 1
	stars_changed.emit(stars, total_stars)


func complete_level() -> void:
	if completed:
		return
	completed = true
	var worlds_before := _unlocked_world_count()
	_record_progress()
	if _unlocked_world_count() > worlds_before:
		just_unlocked_world = _unlocked_world_count() - 1
	level_completed.emit()
	# Finito il livello si torna sulla mappa (che seleziona il prossimo).
	var target := MENU_SCENE
	var scene := get_tree().current_scene
	await get_tree().create_timer(3.0).timeout
	if completed and get_tree().current_scene == scene:  # nel frattempo nessun riavvio
		change_scene(target)


# --- Cambio scena con schermata di caricamento ------------------------------------

var _loading: CanvasLayer


## Cambia scena mostrando prima la schermata di caricamento (che resta finché
## il livello non ha preparato gli shader, vedi levels/shader_warmup.gd).
func change_scene(path: String) -> void:
	show_loading()
	# Due frame: la schermata compare davvero prima del caricamento.
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().change_scene_to_file(path)


func reload_level() -> void:
	var scene := get_tree().current_scene
	if scene and scene.scene_file_path != "":
		change_scene(scene.scene_file_path)
	else:
		get_tree().reload_current_scene()


func show_loading() -> void:
	if _loading == null:
		_loading = CanvasLayer.new()
		_loading.layer = 100
		var bg := ColorRect.new()
		bg.color = Color(0.22, 0.45, 0.85)
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.mouse_filter = Control.MOUSE_FILTER_STOP
		_loading.add_child(bg)
		var label := Label.new()
		label.text = "Caricamento..."
		label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		label.grow_horizontal = Control.GROW_DIRECTION_BOTH
		label.grow_vertical = Control.GROW_DIRECTION_BOTH
		label.add_theme_font_size_override("font_size", 44)
		label.add_theme_color_override("font_outline_color", Color(0.1, 0.15, 0.3))
		label.add_theme_constant_override("outline_size", 12)
		bg.add_child(label)
		add_child(_loading)
	_loading.show()
	(_loading.get_child(0) as ColorRect).modulate.a = 1.0


func hide_loading() -> void:
	if _loading == null or not _loading.visible:
		return
	var bg := _loading.get_child(0) as ColorRect
	var tw := create_tween()
	tw.tween_property(bg, "modulate:a", 0.0, 0.25)
	tw.tween_callback(_loading.hide)


func go_to_menu() -> void:
	if get_tree().current_scene and get_tree().current_scene.scene_file_path.begins_with("res://home/"):
		get_tree().paused = false
		change_scene("res://home/board.tscn")
		return
	completed = false
	var scene := get_tree().current_scene
	if scene and scene.scene_file_path != MENU_SCENE:
		last_level = scene.scene_file_path
	get_tree().paused = false
	change_scene(MENU_SCENE)


func level_progress(path: String) -> Dictionary:
	return progress.get(path, {})


func is_level_done(index: int) -> bool:
	return bool(level_progress(LEVELS[index].path).get("done", false))


func world_of_level(index: int) -> int:
	for w in WORLDS.size():
		if index in WORLDS[w].levels:
			return w
	return -1


## Perché un mondo è chiuso: "" se è aperto.
func world_lock_reason(world: int) -> String:
	if unlock_all:
		return "" if not WORLDS[world].levels.is_empty() else "Prossimamente!"
	if WORLDS[world].levels.is_empty():
		return "Prossimamente!"
	# Un mondo in cui si è già finito un livello resta aperto (salvataggi
	# fatti prima che esistessero i mondi).
	for i: int in WORLDS[world].levels:
		if is_level_done(i):
			return ""
	if world > 0:
		var prev: Array = WORLDS[world - 1].levels
		if not prev.is_empty() and not is_level_done(prev.back()):
			return "Finisci il mondo precedente"
	var need: int = WORLDS[world].stars_needed
	if total_stars_collected() < need:
		return "Servono %d ★ (ne hai %d)" % [need, total_stars_collected()]
	return ""


func is_world_unlocked(world: int) -> bool:
	return world_lock_reason(world) == ""


## Un livello si gioca se il suo mondo è aperto e il livello prima (nello
## stesso mondo) è finito.
func is_level_unlocked(index: int) -> bool:
	var w := world_of_level(index)
	if w < 0 or not is_world_unlocked(w):
		return false
	if unlock_all or is_level_done(index):
		return true
	var levels: Array = WORLDS[w].levels
	var pos := levels.find(index)
	return pos == 0 or is_level_done(levels[pos - 1])


func _unlocked_world_count() -> int:
	var n := 0
	for w in WORLDS.size():
		if is_world_unlocked(w):
			n = w + 1
	return n


## Somma delle stelle raccolte in tutti i livelli.
func total_stars_collected() -> int:
	var n := 0
	for p: Dictionary in progress.values():
		n += int(p.get("stars", 0))
	return n


func _record_progress() -> void:
	var scene := get_tree().current_scene
	if scene == null or scene.scene_file_path == "":
		return
	var path := scene.scene_file_path
	last_level = path
	var old: Dictionary = progress.get(path, {})
	# Si tiene il risultato migliore.
	progress[path] = {
		"done": true,
		"coins": maxi(coins, int(old.get("coins", 0))),
		"total_coins": total_coins,
		"stars": maxi(stars, int(old.get("stars", 0))),
		"total_stars": total_stars,
	}
	_save_progress()


func _load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	for path in cfg.get_sections():
		var p := {}
		for key in cfg.get_section_keys(path):
			p[key] = cfg.get_value(path, key)
		progress[path] = p


func _save_progress() -> void:
	var cfg := ConfigFile.new()
	for path: String in progress:
		for key: String in progress[path]:
			cfg.set_value(path, key, progress[path][key])
	cfg.save(SAVE_PATH)


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().current_scene and get_tree().current_scene.scene_file_path == "res://home/board.tscn":
		return
	var in_menu := get_tree().current_scene != null \
		and get_tree().current_scene.scene_file_path == MENU_SCENE
	if in_menu:
		return
	if event.is_action_pressed("menu"):
		go_to_menu()
	elif event.is_action_pressed("restart"):
		reload_level()
	elif event.is_action_pressed("magnet"):
		var i := MAGNET_STEPS.find(magnet_scale)
		set_magnet_scale(MAGNET_STEPS[(i + 1) % MAGNET_STEPS.size()])


func show_message(text: String, duration := 3.0) -> void:
	message.emit(text, duration)


func set_magnet_scale(value: float) -> void:
	magnet_scale = maxf(value, 0.0)
	magnet_changed.emit(magnet_scale)


# --- Comandi ---------------------------------------------------------------
# Le azioni vengono create qui solo se non esistono già: se in futuro le
# definisci in Progetto > Impostazioni > Mappa input, verranno usate quelle.

func _setup_input() -> void:
	_add_action("move_left", [KEY_A, KEY_LEFT], [], [[JOY_AXIS_LEFT_X, -1.0]])
	_add_action("move_right", [KEY_D, KEY_RIGHT], [], [[JOY_AXIS_LEFT_X, 1.0]])
	_add_action("move_forward", [KEY_W, KEY_UP], [], [[JOY_AXIS_LEFT_Y, -1.0]])
	_add_action("move_back", [KEY_S, KEY_DOWN], [], [[JOY_AXIS_LEFT_Y, 1.0]])
	_add_action("jump", [KEY_SPACE], [JOY_BUTTON_A])
	_add_action("run", [KEY_SHIFT], [JOY_BUTTON_X])
	_add_action("camera_left", [KEY_Q], [], [[JOY_AXIS_RIGHT_X, -1.0]])
	_add_action("camera_right", [KEY_E], [], [[JOY_AXIS_RIGHT_X, 1.0]])
	_add_action("camera_up", [], [], [[JOY_AXIS_RIGHT_Y, -1.0]])
	_add_action("camera_down", [], [], [[JOY_AXIS_RIGHT_Y, 1.0]])
	_add_action("restart", [KEY_R], [JOY_BUTTON_BACK])
	_add_action("magnet", [KEY_M], [JOY_BUTTON_Y])
	_add_action("menu", [KEY_TAB], [JOY_BUTTON_START])
	_add_action("attack", [KEY_F, KEY_J], [JOY_BUTTON_B], [], [MOUSE_BUTTON_LEFT])
	_add_action("crouch", [KEY_CTRL, KEY_C], [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER],
		[[JOY_AXIS_TRIGGER_LEFT, 1.0], [JOY_AXIS_TRIGGER_RIGHT, 1.0]])


func _add_action(action: StringName, keys: Array, buttons: Array = [], axes: Array = [],
		mouse_buttons: Array = []) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action, 0.2)
	for key: Key in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = key
		InputMap.action_add_event(action, ev)
	for button: JoyButton in buttons:
		var ev := InputEventJoypadButton.new()
		ev.button_index = button
		InputMap.action_add_event(action, ev)
	for axis: Array in axes:
		var ev := InputEventJoypadMotion.new()
		ev.axis = axis[0]
		ev.axis_value = axis[1]
		InputMap.action_add_event(action, ev)
	for mouse_button: MouseButton in mouse_buttons:
		var ev := InputEventMouseButton.new()
		ev.button_index = mouse_button
		InputMap.action_add_event(action, ev)
