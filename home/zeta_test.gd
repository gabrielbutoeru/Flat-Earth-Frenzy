extends SceneTree
# --headless --fixed-fps 60 --script res://home/zeta_test.gd -- --home-test
var home
var stage
var game
var failures := 0
var gallery := "--z7-gallery" in OS.get_cmdline_user_args()

func _initialize() -> void: call_deferred("test")

func tick(n: int) -> void:
	for i in n: await physics_frame

func check(ok: bool, label: String) -> void:
	if not ok: failures+=1
	print("sample ",label," ",ok)

func shot(id: String) -> void:
	if DisplayServer.get_name()=="headless" or OS.get_cmdline_user_args()[0].begins_with("--"): return
	if stage: stage.hud.note.hide()
	await tick(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0].path_join(("quality_" if gallery else "")+id+".png"))
	print("tris ",id," ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

func goto(i: int) -> void:
	home.selected=i
	change_scene_to_file(home.LAB_SCENE)
	await scene_changed
	stage=current_scene
	await tick(12)

func place(x: float) -> void:
	stage.p.position=Vector3(x,stage.ground(x)+.68,0)
	stage.p.velocity=Vector3.ZERO
	stage.p.reset_physics_interpolation()
	stage.follow(1.0)
	await tick(6)

func test() -> void:
	home=root.get_node("Home")
	game=root.get_node("Game")
	if not home.test:
		quit(1)
		return
	game.set_touch_mode(not gallery)
	home.language("it",false)
	home.chapter=1
	change_scene_to_file(home.BOARD)
	await scene_changed
	await tick(6)
	check(not current_scene.open_level(0),"gate before Bowles")
	home.save.set_value("w01_l5","done",true)
	check(current_scene.open_level(0) and not current_scene.open_level(1),"unlock after Bowles")
	home.debug_bypass=true
	current_scene.queue_redraw()
	await shot("board")
	for i in 5:
		await goto(i)
		check(stage.idx==i+5 and stage.practice and home.playing(),"route "+str(i))
		await place([10,17,8,11,56][i])
		stage.p._invincible = 0.
		if gallery:
			await tick(12)
			if i==0:
				stage.orbit.yaw = .208
				stage.follow(1.)
				await shot("workshop")
				stage.orbit.yaw = 0.
				stage.follow(1.)
		if i==2: stage.power()
		if i==3: stage.gates[0].t=2.06
		await shot("lab"+str(i))
		if i==0:
			await place(61.5)
			stage.p._invincible = 0.
			stage.context_action()
			check(stage.collected.has("steps"),"staircase")
			await shot("stairs")
		if i==2:
			await place(34)
			await shot("bridge")
			await place(57.)
			stage.p._invincible = 3.
			await tick(65)
			check(stage.copy.visible and stage.copy.position.distance_to(stage.p.position)<.2,"delayed clone")
			await place(60.)
			await shot("clone")
		if i==3:
			stage.gates[0].t=2.47
			stage.power()
			await tick(6)
			check(not stage.gates[0].door.visible,"reflect")
		if i<4:
			await place(stage.d.part_x+.35)
			check(stage.collected.has("part") and not home.save.has_section_key(stage.d.id,"run"),"part / practice")
		else:
			check(stage.cp==3,"arena")
	current_scene.queue_free()
	game.stop_music()
	for frame in 112:
		OS.delay_msec(15)
		await physics_frame
	print("sample failures ",failures)
	quit(failures)
