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

var coins := 0
var total_coins := 0
## Stelle nascoste del livello (0 = il livello non ne ha).
var stars := 0
var total_stars := 0
var completed := false
## Livello successivo (lo imposta ogni livello all'avvio; vuoto = ultimo).
var next_level := ""
var max_health := 3
var health := 3
## Forza dell'aiuto all'atterraggio ("magnetismo"), per tutto il gioco.
## 0 = spento, 1 = normale. Si cambia in gioco col tasto M.
var magnet_scale := 1.0
const MAGNET_STEPS: Array[float] = [0.0, 0.5, 1.0, 1.5, 2.0]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_input()


func start_level(coin_count: int, star_count := 0) -> void:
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
	get_tree().reload_current_scene()


func collect_coin() -> void:
	coins += 1
	coins_changed.emit(coins, total_coins)


func collect_star() -> void:
	stars += 1
	stars_changed.emit(stars, total_stars)


func complete_level() -> void:
	if completed:
		return
	completed = true
	level_completed.emit()
	if next_level != "":
		var target := next_level
		await get_tree().create_timer(3.0).timeout
		if completed and next_level == target:  # nel frattempo nessun riavvio
			get_tree().change_scene_to_file(target)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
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
