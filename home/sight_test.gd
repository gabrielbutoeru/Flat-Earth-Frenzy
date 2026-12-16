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
	await goto(2)
	await place(5)
	await shot("newGarden")
	await place(90)
	await shot("newVista")
	await place(123)
	await shot("newRamp")
	check(not stage.cam.get_cull_mask_value(11),"foreground gone on return")
	await place(220.5)
	await shot("newGarage")
	check(absf(stage.p.position.x-220.5)<.2,"garage position")
	await goto(3)
	stage.drive.clock = 6.0
	stage.drive.update_camera()
	await shot("newAvenue")
	stage.drive.clock=stage.c.car_duration
	stage.drive.tick(.001)
	await tick(5)
	check(not stage.drive.visible and stage.cp==2,"drive exit")
	for x in [9,24.78,47,68,78]:
		await place(x)
		stage.chase.position.x=x-6.7
		stage.chase.position.y=stage.ground(x-6)+3
		await shot("newHall"+str(int(x)))
		check(not stage.cam.get_cull_mask_value(11) and stage.cam.is_position_in_frustum(stage.p.position+Vector3.UP),"chase visibility "+str(x))
	await place(84)
	await shot("newField")
	await goto(4)
	await place(49)
	await shot("newDepot")
	await goto(2)
	stage.p._invincible = 1.0
	await place(48.5)
	var guard=stage.actors.filter(func(a):return a.k=="agent" and a.x==49)[0]
	guard.v.position.x=stage.p.position.x+.51
	stage.p._invincible = 1.0
	var initial: Vector3 = stage.p.position
	await tick(24)
	check(stage.p.position.distance_to(initial)<.006,"no idle push")
	await goto(0)
	await place(10.98)
	for strength in [0.0,1.0,2.0]:
		game.magnet_scale=strength
		initial=stage.p.position
		Input.action_press("jump")
		await tick(28)
		Input.action_release("jump")
		await tick(59)
		check(absf(initial.x-stage.p.position.x)<.004 and is_nan(stage.p.magnet_target.x),"neutral jump strength "+str(strength))
	initial=stage.p.position
	Input.action_press("attack")
	await tick(3)
	Input.action_release("attack")
	await tick(42)
	check(initial.distance_to(stage.p.position)<.006,"no attack lunge")
	# Simulate a near miss at the first 1.3 m step and release before landing.
	stage.p.position=Vector3(11.13,2.38,0)
	stage.p.velocity=Vector3(3.35,-1,0)
	game.magnet_scale=0.0
	stage.p._landing_assist(Vector3.RIGHT,1.0/60)
	check(is_nan(stage.p.magnet_target.x) and is_equal_approx(stage.p.velocity.x,3.35),"disabled assist")
	game.magnet_scale=1.0
	stage.p._landing_assist(Vector3.RIGHT,1.0/60)
	check(stage.p.magnet_target.x>=12 and stage.p.velocity.x>3.35,"assist toward landing only")
	var velocity: Vector3 = stage.p.velocity
	stage.p._landing_assist(Vector3.ZERO,1.0/60)
	check(stage.p.velocity==velocity and is_nan(stage.p.magnet_target.x),"release cancels correction")
	await place(4)
	var size := root.get_visible_rect().size
	var down := InputEventScreenTouch.new()
	down.index=2
	down.position=size*Vector2(.18,.53)
	down.pressed=true
	root.push_input(down,true)
	var drag := InputEventScreenDrag.new()
	drag.index=2
	drag.position=down.position+Vector2(7,115)
	drag.relative=drag.position-down.position
	root.push_input(drag,true)
	await tick(3)
	check(not stage.p._rolling,"joystick is not a swipe")
	down.pressed=false
	root.push_input(down,true)
	check(Input.get_vector("move_left","move_right","move_forward","move_back")==Vector2.ZERO,"released stick")
	current_scene.queue_free()
	game.stop_music()
	for frame in 112:
		OS.delay_msec(15)
		await physics_frame
	print("sample failures ",failures)
	quit(failures)
