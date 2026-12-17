extends SceneTree
## --headless --fixed-fps 60 --script res://home/cellar_test.gd -- --home-test
var failures := 0
var home
var stage
var game
var pictures := false

func _initialize() -> void: call_deferred("test")

func check(ok: bool, label: String) -> void:
	if not ok: failures += 1
	print("sample ",label," ",ok)

func tick(n: int) -> void:
	for i in n: await physics_frame

func shot(id: String) -> void:
	if not pictures: return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0].path_join(id+".png"))
	print("tris ",id," ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

func goto(i: int) -> void:
	home.selected=i
	if i==2:
		home.save.set_value("w01_l3","run",{"cp":2})
		home.resume_run=true
	change_scene_to_file(home.STORY)
	await scene_changed
	stage=current_scene
	await tick(16)
	stage.hud.note.hide()

func position_tim(x: float) -> void:
	stage.p.position=Vector3(x,stage.surface_height(x)+.07,0)
	stage.p.velocity=Vector3.ZERO
	stage.p.reset_physics_interpolation()
	stage.follow(1.0)
	await tick(8)
	stage.hud.note.hide()

func route(double: bool, run: bool) -> void:
	await goto(2)
	var loads = stage.actors.filter(func(a):return a.k=="ball")
	var start_accounts: int = home.accounts()
	var passed := 0
	var last := -500
	var spent := 0
	Input.action_press("move_right")
	if run: Input.action_press("run")
	for frame in 1000:
		if passed<3 and loads[passed].v.position.x-stage.p.position.x<(3.9 if run else 3.2):
			Input.action_press("jump")
			passed += 1
			last = frame
		if double:
			if frame-last==6: Input.action_release("jump")
			if frame-last==13: Input.action_press("jump")
			if frame-last==16:
				Input.action_release("jump")
				if stage.p._air_jumps_left==0: spent+=1
		elif frame-last==27: Input.action_release("jump")
		if stage.p.position.x>=186 or game.health<3 or home.accounts()!=start_accounts: break
		await physics_frame
	for action in ["move_right","jump","run"]: Input.action_release(action)
	print("route ",stage.p.position," health ",game.health," jumps ",passed," spent ",spent)
	check(stage.p.position.x>=186 and passed==3 and (not double or spent==3) and game.health==3 and home.accounts()==start_accounts,"three ramps double=%s run=%s"%[double,run])

func test() -> void:
	home=root.get_node("Home")
	game=root.get_node("Game")
	if not home.test:
		quit(1)
		return
	pictures=DisplayServer.get_name()!="headless" and not OS.get_cmdline_user_args()[0].begins_with("--")
	home.language("it",false)
	game.set_touch_mode(true)
	await goto(0)
	check(stage.art.mesh_cache.has("cellar_hq") and stage.art.mesh_cache.has("cellar_movies"),"basement sets")
	await shot("cellarHQ")
	Input.action_press("jump")
	await tick(18)
	Input.action_release("jump")
	await tick(4)
	Input.action_press("jump")
	await tick(3)
	Input.action_release("jump")
	check(stage.p.velocity.y>4 and stage.p._air_jumps_left==0,"second tap")
	await tick(8)
	var before: float=stage.p.velocity.y
	Input.action_press("jump")
	await tick(3)
	Input.action_release("jump")
	check(stage.p.velocity.y<before,"no third jump")
	await tick(68)
	check(stage.p.is_on_floor() and stage.p._air_jumps_left==1,"recharged on landing")
	Input.action_press("jump")
	await tick(26)
	Input.action_release("jump")
	await tick(1)
	Input.action_press("jump")
	var peak := 0.0
	for i in 36:
		peak = maxf(peak,stage.p.position.y)
		await physics_frame
	Input.action_release("jump")
	print("peak ",peak)
	check(peak<3.96,"shelves still require Level It")
	await tick(56)
	if pictures:
		for x in [9,21,34,94,141]:
			await position_tim(x)
			await shot("cellar"+str(x))
	await goto(2)
	await position_tim(123.8)
	var load1 = stage.actors.filter(func(a):return a.k=="ball")[0].delivery
	await shot("truck")
	await tick(26)
	await shot("unload")
	await tick(53)
	await shot("rolling")
	check(stage.context_action(),"level ramp")
	var x0: float = load1.ball.position.x
	await tick(44)
	check(game.health==3 and is_equal_approx(x0,load1.ball.position.x),"safe parked ball")
	# The stopped load has a solid volume. Start the fall above its crown.
	stage.p.position = load1.ball.position+Vector3.UP*(load1.radius+.16)
	stage.p.reset_physics_interpolation()
	stage.p.velocity = Vector3.ZERO
	await tick(26)
	check(stage.p.is_on_floor() and absf(stage.p.position.y-load1.ball.position.y-load1.radius)<.04,"stand on the ball")
	if not pictures:
		await goto(2)
		await position_tim(123)
		await tick(266)
		check(game.health==2 and not load1_is_visible(),"one hit then cleared")
		stage.retry(false)
		await tick(5)
		check(load1_is_visible(),"reloaded on retry")
		for run in [false,true]:
			for double in [false,true]:
				await route(double,run)
	print("sample failures ",failures)
	current_scene.queue_free()
	game.stop_music()
	for frame in 112:
		OS.delay_msec(15)
		await physics_frame
	quit(1 if failures else 0)

func load1_is_visible() -> bool:
	return stage.actors.filter(func(a):return a.k=="ball")[0].v.visible
