extends CanvasLayer
## Interfaccia: contatore monete e messaggio di vittoria.

@onready var coin_label: Label = $CoinLabel
@onready var win_label: Label = $WinLabel

var _toast: Label
var _toast_tween: Tween


func _ready() -> void:
	Game.coins_changed.connect(_on_coins_changed)
	Game.level_completed.connect(_on_level_completed)
	win_label.hide()
	Game.magnet_changed.connect(_on_magnet_changed)
	Game.message.connect(_show_toast)
	_toast = Label.new()
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast.offset_top = 40.0
	_toast.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_theme_font_size_override("font_size", 30)
	_toast.add_theme_color_override("font_outline_color", Color(0.1, 0.15, 0.3))
	_toast.add_theme_constant_override("outline_size", 10)
	_toast.modulate.a = 0.0
	add_child(_toast)


func _on_coins_changed(collected: int, total: int) -> void:
	coin_label.text = "MONETE  %d / %d" % [collected, total]
	coin_label.pivot_offset = coin_label.size * 0.5
	if collected > 0:
		var tw := create_tween()
		coin_label.scale = Vector2.ONE * 1.25
		tw.tween_property(coin_label, "scale", Vector2.ONE, 0.2)


func _on_magnet_changed(scale: float) -> void:
	_show_toast("Magnetismo: SPENTO" if scale <= 0.0 else "Magnetismo: %d%%" % roundi(scale * 100.0), 1.2)


## Messaggio in alto al centro che sparisce da solo.
func _show_toast(text: String, duration: float) -> void:
	_toast.text = text
	if _toast_tween:
		_toast_tween.kill()
	_toast.modulate.a = 1.0
	_toast.pivot_offset = _toast.size * 0.5
	_toast.scale = Vector2.ONE * 1.15
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "scale", Vector2.ONE, 0.15)
	_toast_tween.tween_interval(duration)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.4)


func _on_level_completed() -> void:
	var next := "Prossimo livello in arrivo..." if Game.next_level != "" \
		else "Hai finito tutti i livelli!\nPremi R per rigiocare"
	win_label.text = "LIVELLO COMPLETATO!\nMonete: %d / %d\n\n%s" % [Game.coins, Game.total_coins, next]
	win_label.show()
	win_label.pivot_offset = win_label.size * 0.5
	win_label.scale = Vector2.ZERO
	create_tween().tween_property(win_label, "scale", Vector2.ONE, 0.4) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
