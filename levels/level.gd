extends Node3D
## Script base per ogni livello: conta le monete presenti, avvisa Game,
## mostra il titolo all'inizio e, a livello completato, passa al successivo.

## Titolo mostrato per qualche secondo all'inizio del livello.
@export var level_title := ""
## Scena del livello successivo (vuoto = ultimo livello).
@export_file("*.tscn") var next_level := ""


func _ready() -> void:
	Game.next_level = next_level
	Game.start_level(get_tree().get_nodes_in_group("coins").size())
	if level_title != "":
		Game.show_message(level_title, 2.5)
