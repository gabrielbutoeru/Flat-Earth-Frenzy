extends SceneTree
# --headless --fixed-fps 60 --script res://home/threshold_test.gd -- --home-test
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
	if stage: stage.hud.note.hide()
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
	home.language("it",false)
	await goto(0)
	var p=stage.p
	# A solid platform must stop both a jump from below and a fall from above.
	await place(24)
	check(stage.context_action(),"level shelf")
	p.position = Vector3(26,.03,0)
	await tick(10)
	p.velocity.y = 14
	var peak := 0.0
	for n in 21:
		await physics_frame
		peak = maxf(peak,p.position.y)
	check(peak<.4,"shelf underside "+str(peak))
	p.position = Vector3(26,3.8,0)
	p.velocity = Vector3.DOWN*4
	await tick(31)
	check(absf(p.position.y-2)<.03,"shelf landing")
	await place(50)
	var flags=stage.markers.flags
	check(flags[1].position.y<.4 and flags[2].position.y<.4,"red flags start low")
	await shot("low")
	await place(54)
	await tick(44)
	check(flags[1].position.y>2 and flags[2].position.y<.4,"raise one flag")
	await shot("high")
	home.resume_run = true
	await goto(0)
	check(stage.markers.flags[1].position.y>2 and stage.markers.flags[2].position.y<.4,"flags restored")
	for idx in [0,1]:
		if idx==1:
			await goto(1)
			await place(54)
			await tick(16)
			await shot("club")
			stage.p.position=Vector3(110,.04,-3)
			stage.p.velocity=Vector3.ZERO
			await tick(9)
			Input.action_press("jump")
			await tick(5)
			Input.action_release("jump")
			await tick(3)
			Input.action_press("jump")
			await tick(6)
			Input.action_release("jump")
			check(stage.p.position.y<1.1,"3D platform blocks both jumps from below")
		else:
			await place(96)
			var box=stage.actors.filter(func(a):return a.k=="drop")[0]
			check(box.ring.visible and box.t==0,"safe central path")
			stage.p.position.z=-2.18
			await tick(6)
			check(box.t>0 and not box.fall,"warning before impact")
			await shot("warning")
		p=stage.p
		for body in get_nodes_in_group("home_ledge"):
			check(body.collision_layer==1,"solid at "+str(body.position.x))
		var x: float=stage.d.exit
		await place(x-6)
		await shot("exit"+str(idx))
		p.position=Vector3(x-1.6,6.01,3.3)
		p.carried_axis=1
		Input.action_press("move_right")
		for n in 25:
			p.velocity.x=7
			await physics_frame
		check(not stage.stopped and p.position.x<x-.8 and p.is_on_wall(),"closed wall blocks passage "+str(p.position))
		p.position=Vector3(x-1.64,6.01,0)
		for n in 32:
			p.velocity.x=7
			await physics_frame
			if stage.stopped: break
		Input.action_release("move_right")
		check(stage.stopped and game.completed,"walk through open door "+str(p.position))
		if not stage.stopped: break
		await scene_changed
	current_scene.queue_free()
	game.stop_music()
	for frame in 112:
		OS.delay_msec(15)
		await physics_frame
	print("sample failures ",failures)
	quit(failures)
