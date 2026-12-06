extends CanvasLayer
## Interfaccia: contatore monete e messaggio di vittoria.

@onready var coin_label: Label = $CoinLabel
@onready var win_label: Label = $WinLabel


func _ready() -> void:
	Game.coins_changed.connect(_on_coins_changed)
	Game.level_completed.connect(_on_level_completed)
	win_label.hide()


func _on_coins_changed(collected: int, total: int) -> void:
	coin_label.text = "MONETE  %d / %d" % [collected, total]
	coin_label.pivot_offset = coin_label.size * 0.5
	if collected > 0:
		var tw := create_tween()
		coin_label.scale = Vector2.ONE * 1.25
		tw.tween_property(coin_label, "scale", Vector2.ONE, 0.2)


func _on_level_completed() -> void:
	win_label.text = "LIVELLO COMPLETATO!\nMonete: %d / %d\n\nPremi R per ricominciare" \
		% [Game.coins, Game.total_coins]
	win_label.show()
	win_label.pivot_offset = win_label.size * 0.5
	win_label.scale = Vector2.ZERO
	create_tween().tween_property(win_label, "scale", Vector2.ONE, 0.4) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
