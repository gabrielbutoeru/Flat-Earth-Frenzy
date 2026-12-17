extends SceneTree
# --headless --fixed-fps 60 --script res://home/zeta_test.gd -- --home-test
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
	game.set_touch_mode(true)
	home.language("it",false)
	home.chapter=1
	home.save.set_value("w01_l5","done",true)
	await goto(0)
	await place(60)
	stage.context_action()
	await place(93)
	check(stage.cp==3 and stage.collected.has("steps") and stage.collected.has("part"),"packing room")
	home.resume_run = true
	await goto(0)
	check(stage.cp==3 and stage.collected.has("part") and not stage.loot.back().v.visible,"resume")
	stage.finish()
	check(home.lab_open(1) and not home.lab_open(2) and home.save.get_value("w02_l1","items",{}).has("part"),"next route")
	await tick(155)
	await goto(1)
	await place(20.)
	await tick(15)
	var tim=stage.p
	Input.action_press("move_right")
	Input.action_press("jump")
	var press := -1
	var high := 0.
	for frame in 190:
		await physics_frame
		high = maxf(high,tim.position.y)
		
		if frame==13 or press==frame: Input.action_release("jump")
		if tim._wall_coyote>0 and not Input.is_action_pressed("jump"):
			print("wall ",tim.position,tim.velocity)
			Input.action_press("jump")
			press = frame+4
		if tim.position.x>23: break
	Input.action_release("move_right")
	Input.action_release("jump")
	print("position ",tim.position," peak ",high)
	check(tim.position.x>22 and high>=7.,"real climb")
	await goto(2)
	stage.power()
	await tick(375)
	check(not stage.lens and stage.clarity<.16,"lens depletion")
	await tick(245)
	check(stage.clarity>.99,"lens recharge")
	await goto(4)
	await place(57)
	stage.set_physics_process(false)
	tim=stage.p
	tim.set_physics_process(false)
	stage.cp=3
	for hit in 3:
		for j in 3:
			stage.timer=.01
			stage.fight(.02)
		tim.position=stage.core.position
		tim.velocity=Vector3.DOWN
		stage.fight(.02)
	check(stage.phase==1,"punched and stomped")
	for hit in 3:
		stage.cooldown=0.
		stage.power()
		stage.timer=.01
		stage.fight(.02)
	check(stage.phase==2,"lasers reflected")
	for hit in 3:
		stage.timer=.01
		stage.fight(.02)
		tim.position=stage.centre+Vector3(-3,1,0)
		tim._pound=2
		stage.fight(.02)
	check(stage.stopped and stage.collected.has("badge") and home.save.get_value("w02_l5","done",false),"slam and badge")

	await tick(155)
	current_scene.queue_free()
	game.stop_music()
	for frame in 112:
		OS.delay_msec(15)
		await physics_frame
	print("sample failures ",failures)
	quit(failures)
