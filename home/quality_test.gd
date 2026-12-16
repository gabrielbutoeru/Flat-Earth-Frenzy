extends SceneTree
# Run with -- --home-test --low-spec (optional screenshot directory first).
var failures := 0

func _initialize() -> void: call_deferred("test")

func tick(n: int) -> void:
	for i in n: await physics_frame

func check(result: bool, label: String) -> void:
	print("sample ",label," ",result)
	if not result: failures+=1

func esc() -> void:
	var key := InputEventKey.new()
	key.keycode = KEY_ESCAPE
	key.pressed = true
	root.push_input(key,true)
	key.pressed = false
	root.push_input(key,true)
	await tick(3)

func shot(id: String) -> void:
	if DisplayServer.get_name()=="headless" or OS.get_cmdline_user_args()[0].begins_with("--"): return
	await tick(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0].path_join(id+".png"))

func test() -> void:
	var home = root.get_node("Home")
	var game = root.get_node("Game")
	if not home.test:
		quit(1)
		return
	home.language("it",false)
	home.selected=2
	game.set_touch_mode(false)
	change_scene_to_file(home.STORY)
	await scene_changed
	await tick(15)
	var stage = current_scene
	stage.hud.note.hide()
	var controls = stage.hud.get_node("Touch")
	check(stage.art.mobile==home.light_graphics(),"automatic preset")
	await esc()
	check(paused and controls.visible and controls._pause_panel.visible and not stage.hud.canvas.visible,"Esc opens pause")
	var panel = controls._pause_panel
	if not panel.has_method("select_profile"):
		print("sample missing panel")
		quit(1)
		return
	var initial: Vector3 = stage.p.position
	var time: float = stage.elapsed
	await shot("graphicsAuto")
	for i in [2,1,0,2]:
		var button: Button=panel.modes[i]
		var point := button.get_global_rect().get_center()
		for state in [true,false]:
			var click := InputEventMouseButton.new()
			click.button_index=MOUSE_BUTTON_LEFT
			click.position=point
			click.pressed=state
			root.push_input(click,true)
		await tick(5)
		check(home.graphics_profile()==i and button.button_pressed,"select "+str(i))
		check(stage.sun.shadow_enabled!=home.light_graphics() and stage.art.mobile==home.light_graphics(),"live shadows")
		check(stage.art.batches.all(func(node):return (node.lod_bias<.6)==home.light_graphics()),"live detail")
	check(paused and time==stage.elapsed and stage.p.position==initial,"no restart or movement")
	await shot("graphicsHigh")
	await esc()
	check(not paused and not controls.visible and stage.hud.canvas.visible,"Esc resumes desktop")
	await shot("qualityGarden")
	home.selected=3
	game.set_touch_mode(true)
	change_scene_to_file(home.STORY)
	await scene_changed
	await tick(12)
	stage=current_scene
	controls=stage.hud.get_node("Touch")
	check(not stage.art.mobile and stage.sun.shadow_enabled,"preset kept across levels")
	var touch := InputEventScreenTouch.new()
	touch.position=controls._buttons().pause[0]
	touch.pressed=true
	root.push_input(touch,true)
	touch.pressed=false
	root.push_input(touch,true)
	await tick(4)
	check(paused and controls._pause_panel.visible,"touch opens pause")
	await shot("qualityDrive")
	controls._pause_panel.select_profile(1)
	await tick(4)
	check(not stage.sun.shadow_enabled and stage.art.mobile,"drive performance")
	controls._close_pause()
	check(not paused and controls.visible and controls._canvas.visible and stage.hud.canvas.visible,"resume restores touch")
	current_scene.queue_free()
	game.stop_music()
	for frame in 112:
		OS.delay_msec(15)
		await physics_frame
	print("sample failures ",failures)
	quit(failures)
