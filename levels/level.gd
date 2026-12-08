extends Node3D
## Script base per ogni livello: conta le monete presenti, avvisa Game,
## mostra il titolo all'inizio e, a livello completato, passa al successivo.

## Titolo mostrato per qualche secondo all'inizio del livello.
@export var level_title := ""
## Scena del livello successivo (vuoto = ultimo livello).
@export_file("*.tscn") var next_level := ""


func _ready() -> void:
	Game.next_level = next_level
	# Monete sparse più quelle nascoste nei blocchi da colpire.
	var coin_count := get_tree().get_nodes_in_group("coins").size()
	for block in get_tree().get_nodes_in_group("coin_blocks"):
		coin_count += block.coin_count()
	Game.start_level(coin_count, get_tree().get_nodes_in_group("stars").size())
	if level_title != "":
		Game.show_message(level_title, 2.5)
	Game.touch_mode_changed.connect(_update_signs)
	_update_signs(Game.touch_mode)


## Cartelli che nominano i tasti: col touch nominano i pulsanti a schermo.
const TOUCH_SIGNS := {
	"Accucciati e salta:\nsalto mortale!": "Tieni premuto SALTO:\nsalto mortale!",
	"Accucciati sul tubo\nper tornare": "Premi GIÙ sul tubo\nper tornare",
	"Ctrl / C per passare": "Tieni premuto GIÙ per passare",
	"Accucciati: Ctrl / C": "Accucciati: tieni premuto GIÙ",
	"Accucciati + salto, poi doppio salto ↑": "Tieni premuto SALTO, poi doppio salto ↑",
	"Salto + ← → per cambiare binario": "SALTO + joystick ← → per cambiare binario",
}


func _update_signs(touch: bool) -> void:
	for label: Label3D in find_children("*", "Label3D", true, false):
		if not label.has_meta("keyboard_text"):
			label.set_meta("keyboard_text", label.text)
		var original: String = label.get_meta("keyboard_text")
		label.text = TOUCH_SIGNS.get(original, original) if touch else original
