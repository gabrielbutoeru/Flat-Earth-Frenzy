extends SceneTree
# godot --headless --script res://home/board_test.gd -- --home-test
var b
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	if not ok: failures += 1
	print("sample ",label," ",ok)

func snap(id: String) -> void:
	for i in 12: await process_frame
	if DisplayServer.get_name()=="headless" or OS.get_cmdline_user_args().size()<2: return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0].path_join(id+".png"))

func tap(x: float, y: float, dx := 0.0) -> void:
	for down in [true,false]:
		var e := InputEventScreenTouch.new()
		e.pressed = down
		e.position = b.origin+Vector2(x+(0.0 if down else dx),y)*b.unit
		b._input(e)

func run() -> void:
	var home = root.get_node("Home")
	if not home.test:
		quit(1)
		return
	home.language("it",false)
	change_scene_to_file(home.BOARD)
	await scene_changed
	b = current_scene
	await snap("board_start")
	check(b.world==0 and b.episode==0 and b.open_level(0),"start")
	tap(965,219)
	tap(966,586)
	check(b.episode==2 and not b.launching,"locked pin")
	tap(900,400,-280)
	await snap("board_lab")
	check(b.world==1 and not b.open_level(0),"swipe")
	var all_locked := true
	for i in range(1,20):
		for level in 5:
			b.episode = level
			b.launch(false)
			if b.launching or b.world!=i: all_locked=false
		if i<19: tap(1107,305)
	check(all_locked and home.selected==0 and home.save.get_sections().is_empty(),"19 previews · no profile changes")
	tap(40,34)
	await snap("board_grid")
	check(b.grid,"gallery")
	tap(90,149)
	await snap("board_back")
	check(b.world==0 and not b.grid,"jump home")
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = KEY_LEFT
	b._input(e)
	check(b.world==19,"keyboard wrap")
	var pad := InputEventJoypadButton.new()
	pad.pressed = true
	pad.button_index = JOY_BUTTON_RIGHT_SHOULDER
	b._input(pad)
	check(b.world==0,"controller")
	home.save.set_value("profile","next",5)
	home.save.set_value("profile","foil",1640)
	for i in 5:
		var id: String = home.WORLD.levels[i].id
		home.save.set_value(id,"done",true)
		home.save.set_value(id,"items",{"proof1":true,"proof2":true,"file":true})
	home.save.set_value("w01_l4","run",{"cp":1,"got":{"proof3":true}})
	b.episode=3
	tap(1088,33)
	check(home.locale=="en" and b.episode==3,"language")
	await snap("board_progress")
	tap(407,34)
	await snap("board_evidence")
	check(b.evidence_open and not b.grid,"case file")
	tap(1040,145)
	check(not b.evidence_open and b.episode==3,"back from case file")
	check(b.checkpoint() and b.evidence(3).proof==3,"checkpoint evidence")
	root.size=Vector2i(1440,648)
	await snap("board_wide")
	home.save.set_value("profile","refill_at",int(Time.get_unix_time_from_system())+5*home.cfg.refill_s)
	tap(973,590)
	check(not b.launching,"no lives")
	home.save.set_value("profile","refill_at",0)
	tap(973,590)
	check(b.launching and home.selected==3 and home.resume_run,"resume")
	if b.launching:
		await scene_changed
		check(current_scene.cp==1,"resumed in scene")
	root.get_node("Game").stop_music()
	current_scene.queue_free()
	for i in 80: await process_frame
	print("sample failures ",failures)
	quit(failures)

