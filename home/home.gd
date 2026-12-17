extends Node

signal graphics_changed
const PROFILES := ["Auto", "Performance", "Quality"]
enum Graphics { AUTO, PERFORMANCE, QUALITY }
const WORLD = preload("res://home/world.tres")
const LAB = preload("res://home/z7.tres")
const LAB_SCENE = "res://home/z7.tscn"
var chapter := 0
const BOARD = "res://home/board.tscn"
const STORY = "res://home/story.tscn"
var cfg: Dictionary = WORLD.settings
var save := ConfigFile.new()
var file := "user://home_sweet_home.cfg"
var selected := 0
var resume_run := false
var practice_drive := false
var locale := "en"
var test := false
var debug_bypass := false

# Each minted coin has a permanent identity. Checkpoint rollback cannot mint it twice.
func gold() -> int:
	return int(save.get_value("wardrobe","coins",0))

func claim_coin(id: String) -> bool:
	if save.has_section_key("minted",id): return false
	save.set_value("minted",id,true)
	save.set_value("wardrobe","coins",gold()+1)
	flush()
	return true

func owns(key: String) -> bool:
	return key=="classic" or save.get_value("wardrobe","owns_"+key,false)

func outfit() -> String:
	var key: String = save.get_value("wardrobe","worn","classic")
	return key if owns(key) else "classic"

func wear(index: int) -> bool:
	if index<0 or index>=cfg.outfits.size(): return false
	var item: Dictionary = cfg.outfits[index]
	if not owns(item.key):
		if gold()<item.price: return false
		save.set_value("wardrobe","coins",gold()-item.price)
		save.set_value("wardrobe","owns_"+item.key,true)
	save.set_value("wardrobe","worn",item.key)
	flush()
	return true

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
	if save.get_value("w01_l5","done",false) and save.get_value("profile","chapter",1)==1:
		chapter = 1
	selected = clampi(save.get_value("profile","lab_next" if chapter else "next",0),0,4)

func playing() -> bool:
	return get_tree().current_scene != null and get_tree().current_scene.scene_file_path in [STORY,LAB_SCENE]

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

func lab_open(index: int) -> bool:
	return index>=0 and index<LAB.levels.size() and (bypassing() or (save.get_value("w01_l5","done",false) and index<=save.get_value("profile","lab_next",0)))

func play(index: int, resume: bool, book := 0) -> void:
	if not can_attempt() or book not in [0,1] or index<0 or index>=5: return
	if book==1:
		if not lab_open(index): return
	elif index>save.get_value("profile","next",0): return
	chapter = book
	practice_drive = false
	selected = index
	resume_run = resume and not (chapter==1 and bypassing())
	Game.change_scene(LAB_SCENE if chapter==1 else STORY)

func graphics_profile() -> int:
	return clampi(int(save.get_value("profile","graphics",Graphics.AUTO)),Graphics.AUTO,Graphics.QUALITY)

func light_graphics() -> bool:
	match graphics_profile():
		Graphics.QUALITY: return false
		Graphics.PERFORMANCE: return true
	return OS.has_feature("mobile") or "--low-spec" in OS.get_cmdline_user_args()

func set_graphics(index: int) -> void:
	if index<0 or index>=PROFILES.size() or index==graphics_profile(): return
	save.set_value("profile","graphics",index)
	flush()
	graphics_changed.emit()
