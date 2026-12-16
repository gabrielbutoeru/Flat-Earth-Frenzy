extends Node

const WORLD = preload("res://home/world.tres")
const BOARD = "res://home/board.tscn"
const STORY = "res://home/story.tscn"
var cfg: Dictionary = WORLD.settings
var save := ConfigFile.new()
var file := "user://home_sweet_home.cfg"
var selected := 0
var resume_run := false
var locale := "en"
var test := false
var debug_bypass := false

func bypassing() -> bool:
	return OS.is_debug_build() and debug_bypass

func can_attempt() -> bool:
	return bypassing() or accounts()>0

func _ready() -> void:
	test = "--home-test" in OS.get_cmdline_user_args()
	if not test:
		save.load(file)
	TranslationServer.add_translation(preload("res://home/it.po"))
	language(save.get_value("profile","locale",OS.get_locale_language()),false)
	selected = clampi(save.get_value("profile","next",0),0,WORLD.levels.size()-1)

func playing() -> bool:
	return get_tree().current_scene != null and get_tree().current_scene.scene_file_path == STORY

func language(code: String, persist := true) -> void:
	locale = "it" if code == "it" else "en"
	TranslationServer.set_locale(locale)
	if persist:
		save.set_value("profile","locale",locale)
		flush()

func flush() -> void:
	if not test and save.save(file) != OK:
		push_warning("Could not save Home Sweet Home")

func accounts() -> int:
	var now := int(Time.get_unix_time_from_system())
	var deadline := int(save.get_value("profile","refill_at",0))
	return maxi(0,int(cfg.accounts)-ceili(maxi(0,deadline-now)/float(cfg.refill_s)))

func ban() -> void:
	if bypassing(): return
	var deadline := maxi(int(Time.get_unix_time_from_system()),int(save.get_value("profile","refill_at",0)))
	save.set_value("profile","refill_at",deadline+int(cfg.refill_s))
	save.set_value("profile","bans",save.get_value("profile","bans",0)+1)
	flush()

func play(index: int, resume: bool) -> void:
	if not can_attempt() or index > save.get_value("profile","next",0): return
	selected = index
	resume_run = resume
	Game.change_scene(STORY)

