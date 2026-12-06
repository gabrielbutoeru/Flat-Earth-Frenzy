extends Node
## Stato globale del gioco (autoload "Game").
## Tiene il conto delle monete, gestisce la vittoria e registra i comandi.

signal coins_changed(collected: int, total: int)
signal health_changed(health: int, max_health: int)
signal level_completed

var coins := 0
var total_coins := 0
var completed := false
var max_health := 3
var health := 3


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_input()


func start_level(coin_count: int) -> void:
	coins = 0
	total_coins = coin_count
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


func complete_level() -> void:
	if completed:
		return
	completed = true
	level_completed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()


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


func _add_action(action: StringName, keys: Array, buttons: Array = [], axes: Array = []) -> void:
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
