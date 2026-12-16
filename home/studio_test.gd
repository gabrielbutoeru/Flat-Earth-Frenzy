extends SceneTree
# --headless --fixed-fps 60 --script res://home/sight_test.gd -- --home-test
var home
var stage
var game
var failures := 0

func _initialize() -> void: call_deferred("test")

func tick(n: int) -> void:
	for i in n: await physics_frame

func check(ok: bool, label: String) -> void:
	if not ok: failures+=1
	print("sample ",label," ",ok)

func shot(id: String) -> void:
	if DisplayServer.get_name()=="headless" or OS.get_cmdline_user_args()[0].begins_with("--"): return
	stage.hud.note.hide()
	await tick(3)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0].path_join(id+".png"))
	print("tris ",id," ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

func goto(i: int) -> void:
	home.selected=i
	change_scene_to_file(home.STORY)
	await scene_changed
	stage=current_scene
	await tick(12)
	var travel := 0.0
	for run in stage.d.orbit.runs:
		travel += minf(stage.d.exit,run[1])-run[0]
	check(travel>(stage.d.exit-1)*.5,"3D majority "+str(i))
	var reachable := true
	for deck in stage.d.orbit.decks:
		if absf(deck[1])>stage.depth_at(deck[0]): reachable = false
	check(reachable,"branch centers in bounds "+str(i))

func place(x: float) -> void:
	stage.p.position=Vector3(x,stage.surface_height(x)+.041,0)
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
	game.set_touch_mode(true)
	await goto(0)
	await shot("studioStart")
	Input.action_press("move_forward")
	await tick(92)
	Input.action_release("move_forward")
	check(stage.p.position.x>7.5,"held forward enters 3D")
	await goto(0)
	var last: Vector3 = stage.cam.position
	var worst := 0.0
	Input.action_press("move_right")
	for i in 132:
		if stage.p.position.x>=9.8 and not Input.is_action_pressed("jump"): Input.action_press("jump")
		await physics_frame
		worst=maxf(worst,last.distance_to(stage.cam.position))
		last=stage.cam.position
	Input.action_release("jump")
	Input.action_release("move_right")
	print("sample max displacement ",worst," x ",stage.p.position.x)
	check(worst<.9 and stage.p.position.x>10,"moving camera")
	for x in [15,39,94,137,156]:
		await place(x)
		if x==137: await tick(90)
		await shot("studio"+str(x))
		if x==137:
			var pad=stage.shelves.filter(func(a):return a.kind=="spring")[0]
			var initial: Transform3D = pad.v.global_transform
			var initial_eye: Transform3D = stage.cam.global_transform
			await tick(90)
			check(initial.is_equal_approx(pad.v.global_transform) and initial_eye.origin.distance_to(stage.cam.position)<.001,"stable spring and camera")
			await shot("studioStill")
	await goto(1)
	await place(115)
	await shot("studioHouse")
	await goto(2)
	for x in [12,90,128,218]:
		await place(x)
		await shot("studioYard"+str(x))
	await goto(3)
	stage.drive.clock=stage.c.car_duration
	stage.drive.tick(.001)
	await tick(5)
	await place(24)
	stage.chase.position.x=17.3
	await shot("studioHall")
	await goto(4)
	await place(26)
	await shot("studioFinal")
	current_scene.queue_free()
	game.stop_music()
	for frame in 112:
		OS.delay_msec(15)
		await physics_frame
	print("sample failures ",failures)
	quit(1 if failures>0 else 0)

