extends SceneTree
# --headless --fixed-fps 60 --script res://home/rooms_test.gd -- --home-test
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
	for x in [24,62,64,68,70,108,110,199,204,213]:
		await place(x)
		var p=stage.p
		check(stage.cam.is_position_in_frustum(p.position+Vector3.UP) and stage.orbit.clear_steps(p.position+Vector3.UP*.22,stage.cam.position,stage.d.steps),"step "+str(x))
		await shot("at"+str(x))
	stage.p.position=Vector3(199.62,2.37,4.96)
	stage.p.velocity=Vector3.ZERO
	stage.follow(1)
	await tick(10)
	await shot("music")
	var total:=0
	for i in [0,1]:
		if i==1: await goto(1)
		var p=stage.p
		if i==1:
			await place(57)
			await shot("lounge")
		for row in stage.d.orbit.decks:
			var y: float=stage.ground(row[0])+row[2]
			p.position=Vector3(row[0],y+.23,row[1])
			p.velocity=Vector3.ZERO
			p._invincible=.64
			await tick(12)
			var ok: bool = p.is_on_floor() and absf(p.position.y-y)<.04 and absf(p.position.z-row[1])<.15
			if not ok: check(false,"landing "+str(row)+" "+str(p.position))
			total+=1
		for x in ([24,64,68,70,108,109,132,142,164,176,197,203,217] if i==0 else [16,49,114,139,189]):
			for sign_x in [-1,1]:
				for offset in [.45,1.05,2.5]:
					var at: float = x+sign_x*offset
					p.position=Vector3(at,stage.ground(at)+.02,0)
					for turn in [0,1.5,3.0,4.5]:
						stage.orbit.yaw=turn
						stage.orbit.manual=true
						stage.follow(1)
						if not stage.orbit.clear_steps(p.position+Vector3.UP*.22,stage.cam.position,stage.d.steps):
							check(false,"blocked "+str(at)+" "+str(turn))
						if not stage.cam.is_position_in_frustum(p.position+Vector3.UP):
							check(false,"offscreen "+str(at)+" "+str(turn))
	# Test an actual gap under the table, and the solid bulk of the adjacent bookcase.
	await goto(0)
	var p=stage.p
	p.position=Vector3(213.48,1.52,4.47)
	await tick(6)
	check(p.is_on_floor() and absf(p.position.y-1.5)<.05,"under table")
	var hit = p.test_move(p.global_transform,Vector3.UP)
	check(hit,"table blocks upward motion")
	p.position = Vector3(213.48,1.52,2.62)
	p.velocity = Vector3.ZERO
	stage.orbit.manual=true
	stage.orbit.yaw=deg_to_rad(78)
	stage.follow(1)
	Input.action_press("move_back")
	await tick(53)
	Input.action_release("move_back")
	check(p.position.z>6.04,"clear path between legs "+str(p.position))
	p.position=Vector3(218.51,3.02,4.36)
	await tick(4)
	check(p.test_move(p.global_transform,Vector3.BACK*2),"solid bookcase")
	print("sample decks checked ",total)
	current_scene.queue_free()
	game.stop_music()
	for frame in 112:
		OS.delay_msec(15)
		await physics_frame
	print("sample failures ",failures)
	quit(failures)
