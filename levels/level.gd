extends Node3D
## Script base per ogni livello: conta le monete presenti, avvisa Game,
## mostra il titolo all'inizio e, a livello completato, passa al successivo.

## Titolo mostrato per qualche secondo all'inizio del livello.
@export var level_title := ""
@export var guided_route := false
## Scena del livello successivo (vuoto = ultimo livello).
@export_file("*.tscn") var next_level := ""
## Secondi a disposizione (gli orologi nel livello ne aggiungono 30).
## 0 = senza tempo.
@export var time_limit := 180.0

@export_group("Musica")
## Musica del livello (vuoto = quella comune dei livelli).
@export var music: AudioStream
## Battiti al minuto e istante del primo battere della musica (s): servono
## agli oggetti a tempo.
@export var music_bpm := 120.0
@export var music_offset := 0.0
## Se vero la musica non parte subito: la fa partire un ciak (CueMark).
@export var music_on_cue := false

@export_group("Renderer Compatibility (web)")
## Il renderer Compatibility (l'unico sul web) illumina più forte del renderer
## Mobile usato sul PC: il sole e l'esposizione vengono ridotti per avere lo
## stesso aspetto (valori misurati confrontando i due renderer).
@export var compat_sun_scale := 0.8
@export var compat_exposure_scale := 0.6


func _ready() -> void:
	if guided_route:
		var rig := get_node_or_null("Player/CameraRig")
		if rig:
			rig.set("guided", 1)
	Game.next_level = next_level
	var track: AudioStream = music if music else Game.MUSIC_LEVEL
	Game.set_rhythm(track, music_bpm, music_offset)
	if music_on_cue:
		Game.stop_music()
	else:
		Game.play_music(track)
	VisualPolish.apply(self)
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		_match_compat_lighting()
	# Monete sparse più quelle nascoste nei blocchi da colpire.
	var coin_count := get_tree().get_nodes_in_group("coins").size()
	for block in get_tree().get_nodes_in_group("coin_blocks"):
		coin_count += block.coin_count()
	Game.start_level(coin_count, get_tree().get_nodes_in_group("stars").size(), time_limit)
	if level_title != "":
		Game.show_message(level_title, 2.5)
	Game.touch_mode_changed.connect(_update_signs)
	_update_signs(Game.touch_mode)
	# Shader pronti prima di giocare (niente scatti la prima volta che
	# compare qualcosa), coperti dalla schermata di caricamento.
	Game.show_loading()
	var warmup := Node.new()
	warmup.set_script(preload("res://levels/shader_warmup.gd"))
	add_child(warmup)
	warmup.finished.connect(Game.hide_loading)
	warmup.run(self)


## Cartelli che nominano i tasti: col touch nominano i pulsanti a schermo.
const TOUCH_SIGNS := {
	"Accucciati e salta:\nsalto mortale!": "Tieni premuto SALTO:\nsalto mortale!",
	"Accucciati sul tubo\nper tornare": "Premi GIÙ sul tubo\nper tornare",
	"Ctrl / C per passare": "Tieni premuto GIÙ per passare",
	"Accucciati: Ctrl / C": "Accucciati: tieni premuto GIÙ",
	"Accucciati + salto, poi doppio salto ↑": "Tieni premuto SALTO, poi doppio salto ↑",
	"Salto + ← → per cambiare binario": "SALTO + joystick ← → per cambiare binario",
	"Sulla corda: W / S sali e scendi, A / D giri": "Sulla corda: joystick ↑ ↓ sali e scendi, ← → giri",
	"Ctrl / C sulla corda: ti lasci cadere": "GIÙ sulla corda: ti lasci cadere",
	"Tieni Ctrl / C per fermarti": "Tieni premuto GIÙ per fermarti",
	"Schianto a terra: salta e premi Ctrl / C": "Schianto a terra: salta e premi GIÙ",
}


func _update_signs(touch: bool) -> void:
	for label: Label3D in find_children("*", "Label3D", true, false):
		if not label.has_meta("keyboard_text"):
			label.set_meta("keyboard_text", label.text)
		var original: String = label.get_meta("keyboard_text")
		label.text = TOUCH_SIGNS.get(original, original) if touch else original


func _match_compat_lighting() -> void:
	for light: DirectionalLight3D in find_children("*", "DirectionalLight3D", true, false):
		light.light_energy *= compat_sun_scale
	for we: WorldEnvironment in find_children("*", "WorldEnvironment", true, false):
		if we.environment:
			# Copia: l'ambiente è condiviso tra un caricamento e l'altro della scena.
			we.environment = we.environment.duplicate()
			we.environment.tonemap_exposure *= compat_exposure_scale
