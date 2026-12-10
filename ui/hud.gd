extends CanvasLayer
## Interfaccia: contatore monete e messaggio di vittoria.

@onready var coin_label: Label = $CoinLabel
@onready var win_label: Label = $WinLabel

var _toast: Label
var _star_label: Label
var _toast_tween: Tween
var _time_label: Label
var _time_tween: Tween


func _ready() -> void:
	Game.coins_changed.connect(_on_coins_changed)
	Game.level_completed.connect(_on_level_completed)
	win_label.hide()
	Game.magnet_changed.connect(_on_magnet_changed)
	Game.message.connect(_show_toast)
	Game.stars_changed.connect(_on_stars_changed)
	_star_label = coin_label.duplicate() as Label
	_star_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.55))
	_star_label.add_theme_font_size_override("font_size", 32)
	_star_label.position.y += 96.0
	_star_label.hide()
	add_child(_star_label)
	_on_stars_changed(Game.stars, Game.total_stars)
	# Tempo rimasto, in alto a destra.
	_time_label = Label.new()
	_time_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_time_label.offset_left = -260.0
	_time_label.offset_right = -28.0
	_time_label.offset_top = 20.0
	_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_time_label.add_theme_font_size_override("font_size", 40)
	_time_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	_time_label.add_theme_color_override("font_outline_color", Color(0.1, 0.15, 0.3))
	_time_label.add_theme_constant_override("outline_size", 12)
	add_child(_time_label)
	Game.time_changed.connect(_on_time_changed)
	Game.time_added.connect(_on_time_added)
	_on_time_changed(Game.time_left)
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
	# Comandi touch (si mostrano da soli in modalità touch) e, al loro posto,
	# niente riga dei tasti.
	var touch := CanvasLayer.new()
	touch.set_script(preload("res://ui/touch_controls.gd"))
	add_child(touch)
	Game.touch_mode_changed.connect(_on_touch_mode_changed)
	_on_touch_mode_changed(Game.touch_mode)


func _on_touch_mode_changed(enabled: bool) -> void:
	$HintLabel.visible = not enabled


func _on_coins_changed(collected: int, total: int) -> void:
	coin_label.text = "MONETE  %d / %d" % [collected, total]
	coin_label.pivot_offset = coin_label.size * 0.5
	if collected > 0:
		var tw := create_tween()
		coin_label.scale = Vector2.ONE * 1.25
		tw.tween_property(coin_label, "scale", Vector2.ONE, 0.2)


func _on_stars_changed(collected: int, total: int) -> void:
	_star_label.visible = total > 0
	_star_label.text = "STELLE  %s" % ("★".repeat(collected) + "☆".repeat(maxi(total - collected, 0)))
	if collected > 0:
		_star_label.pivot_offset = _star_label.size * 0.5
		_star_label.scale = Vector2.ONE * 1.4
		create_tween().tween_property(_star_label, "scale", Vector2.ONE, 0.3) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_time_changed(left: float) -> void:
	_time_label.visible = Game.timed
	var s := int(ceil(left))
	_time_label.text = "TEMPO %d:%02d" % [s / 60, s % 60]
	var hurry := left <= 30.0
	_time_label.add_theme_color_override("font_color", Color(1.0, 0.35, 0.3) if hurry else Color.WHITE)
	if hurry and left > 0.0:
		_time_label.pivot_offset = Vector2(_time_label.size.x, _time_label.size.y * 0.5)
		_time_label.scale = Vector2.ONE * 1.15
		create_tween().tween_property(_time_label, "scale", Vector2.ONE, 0.3)


func _on_time_added(seconds: float) -> void:
	var plus := _time_label.duplicate() as Label
	plus.text = "+%d" % int(seconds)
	plus.add_theme_color_override("font_color", Color(0.45, 1.0, 0.5))
	add_child(plus)
	plus.position.y += 44.0
	if _time_tween:
		_time_tween.kill()
	_time_label.pivot_offset = Vector2(_time_label.size.x, _time_label.size.y * 0.5)
	_time_label.scale = Vector2.ONE * 1.35
	_time_tween = create_tween()
	_time_tween.tween_property(_time_label, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK)
	var tw := plus.create_tween().set_parallel()
	tw.tween_property(plus, "position:y", plus.position.y + 40.0, 0.9)
	tw.tween_property(plus, "modulate:a", 0.0, 0.9).set_delay(0.3)
	tw.chain().tween_callback(plus.queue_free)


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
	var next := "Torno alla mappa..."
	var stars := "\nStelle: %d / %d" % [Game.stars, Game.total_stars] if Game.total_stars > 0 else ""
	win_label.text = "LIVELLO COMPLETATO!\nMonete: %d / %d%s\n\n%s" % [Game.coins, Game.total_coins, stars, next]
	win_label.show()
	win_label.pivot_offset = win_label.size * 0.5
	win_label.scale = Vector2.ZERO
	create_tween().tween_property(win_label, "scale", Vector2.ONE, 0.4) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
