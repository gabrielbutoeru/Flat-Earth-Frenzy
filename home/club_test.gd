extends SceneTree
# --headless --fixed-fps 60 --script res://home/club_test.gd -- --home-test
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
	home.save.set_value("w01_l4","run",{"cp":2,"charge":37})
	home.selected = 3
	change_scene_to_file(home.BOARD)
	await scene_changed
	await tick(10)
	var board=current_scene
	await shot("board")
	board.click(board.hit(board.PRACTICE.get_center()))
	await scene_changed
	stage=current_scene
	await tick(12)
	var drive=stage.drive
	check(stage.practice and stage.cp==0 and drive.visible,"practice starts on road")
	drive.set_physics_process(false)
	stage.set_physics_process(false)
	for sec in [0.0,2.4,3.8,8.0,14.4,25.0,41.0,55.0]:
		drive.clock=sec
		drive.update_camera()
		await shot("road"+str(int(sec)))
		check(absf(drive.car.position.x)<.01,"center position")
	drive.clock=31
	drive.tick(.001)
	check(home.save.get_value("w01_l4","run").charge==37 and not home.save.has_section_key("profile","next"),"practice protects progress")
	drive.clock=drive.c.car_duration
	drive.tick(.001)
	await scene_changed
	check(current_scene.scene_file_path==home.BOARD and home.save.get_value("w01_l4","run").charge==37,"practice exits cleanly")
	home.save.erase_section_key("w01_l4","run")
	await goto(0)
	for x in [1,15,20,27,37,93,136]:
		await place(x)
		await shot("den"+str(x))
		if x==27:
			var q=PhysicsRayQueryParameters3D.create(stage.p.position+Vector3.UP*.65,stage.cam.position,8)
			check(stage.get_world_3d().direct_space_state.intersect_ray(q).is_empty(),"side step clear")
	await goto(1)
	await place(69)
	var agent=stage.actors.filter(func(a):return a.k=="agent")[0].v
	check(agent.undercover and agent.get_script().get_base_script().resource_path=="res://enemies/agent_redact.gd","club guest")
	await shot("guest")
	await tick(22)
	await shot("rush")
	agent.hit_by_weapon(stage.p.position)
	check(agent._dead and stage.actors.all(func(a):return a.v!=agent),"swing")
	await goto(2)
	for x in [10,48,53,55,60,144,148,151,154,158,218]:
		await place(x)
		await shot("yard"+str(x))
		check(stage.cam.is_position_in_frustum(stage.p.position+Vector3.UP),"in frame "+str(x))
	await goto(2)
	await place(51)
	var watch=stage.actors.filter(func(a):return a.x==56)[0].v
	watch.restart_patrol()
	stage.p._invincible = 5
	var states := {}
	for i in 200:
		states[watch._state] = true
		await physics_frame
	check(states.size()==4,"patrol, glasses, charge and recovery "+str(states))
	watch.restart_patrol()
	stage.p.position=watch.position+Vector3(0,2.4,0)
	stage.p.velocity=Vector3.DOWN*5
	stage.p.reset_physics_interpolation()
	await tick(16)
	check(watch._dead and stage.p.velocity.y>0,"stomp and rebound")
	await goto(4)
	await place(41)
	await shot("depot")
	await place(54)
	await tick(35)
	await shot("chief")
	current_scene.queue_free()
	game.stop_music()
	for frame in 112:
		OS.delay_msec(15)
		await physics_frame
	print("sample failures ",failures)
	quit(failures)
