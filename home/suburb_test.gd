extends SceneTree
# Run with -- --home-test. Optional first user argument is a screenshot directory.
var failures := 0
var home
var stage
var frames := 0
func _initialize() -> void: call_deferred("test")

func check(ok: bool, label: String) -> void:
	if not ok: failures += 1
	print("sample ",label," ",ok)

func tick(n: int) -> void:
	for i in n: await physics_frame

func shot(id: String) -> void:
	await tick(5)
	if DisplayServer.get_name()=="headless" or OS.get_cmdline_user_args()[0].begins_with("--"): return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0].path_join(id+".png"))
	print("tris ",id," ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

func goto(i: int) -> void:
	home.selected=i
	change_scene_to_file(home.STORY)
	await scene_changed
	stage=current_scene
	await tick(10)
	stage.hud.note.hide()

func position_tim(x: float, z:=0.0) -> void:
	stage.p.position=Vector3(x,stage.ground(x)+.07,z)
	stage.p.velocity=Vector3.ZERO
	stage.p.reset_physics_interpolation()
	stage.follow(1.0)
	await tick(5)

func test() -> void:
	home=root.get_node("Home")
	if not home.test:
		quit(1)
		return
	home.language("it",false)
	root.get_node("Game").set_touch_mode(true)
	home.save.set_value("profile","next",0)
	var due := int(Time.get_unix_time_from_system())+int(home.cfg.accounts*home.cfg.refill_s)
	home.save.set_value("profile","refill_at",due)
	change_scene_to_file(home.BOARD)
	await scene_changed
	await tick(18)
	var b = current_scene
	b.launch(false)
	check(not b.launching and home.accounts()==0,"blocked without debug")
	if OS.is_debug_build():
		b.click(b.hit(b.BYPASS.get_center()))
		check(home.can_attempt() and not b.open_level(1),"timer bypass preserves progression")
		await shot("debugboard")
		b.launch(false)
		await scene_changed
		await tick(13)
		stage = current_scene
		stage.retry(true)
		await tick(6)
		check(stage==current_scene and not stage.stopped and home.save.get_value("profile","refill_at")==due,"retry at zero with timer intact")
		home.debug_bypass = false
		check(not home.can_attempt(),"debug off")
	home.save.set_value("profile","refill_at",0)
	for i in 5:
		await goto(i)
		if i<2: await shot("interior"+str(i))
		if i==3:
			stage.drive.clock = stage.c.car_duration
			stage.drive.tick(.001)
			stage.cp = 3
			stage.chase.hide()
		var x := float([96,114,106,114,31][i])
		await position_tim(x)
		var view = stage.get_viewport().get_visible_rect().size
		var touch := InputEventScreenTouch.new()
		touch.index = 3
		touch.pressed = true
		touch.position = view*Vector2(.6,.44)
		var drag := InputEventScreenDrag.new()
		drag.index = 3
		drag.position = view*Vector2(.79,.40)
		drag.relative = Vector2(-view.y*.245,view.y*.058)
		stage.get_viewport().push_input(touch)
		stage.get_viewport().push_input(drag)
		touch.pressed = false
		stage.get_viewport().push_input(touch)
		await tick(22)
		check(stage.cam.rotation.y>.65 and stage.cam.rotation.x<-.66 and not stage.p.swiping,"touch orbit "+str(i))
		var desired: Vector3 = stage.p._camera_relative(Vector2.UP)
		check(desired.dot(-stage.cam.basis.z.slide(Vector3.UP).normalized())>.999,"relative movement "+str(i))
		stage.hud.note.hide()
		await shot("orbit"+str(i))
		stage.orbit.yaw = PI-.03
		await tick(24)
		if i<3: await shot("reverse"+str(i))
		stage.orbit.reset()
		await tick(32)
		await position_tim(x,5.75)
		check(absf(stage.p.position.z-5.75)<.05 and stage.p.is_on_floor(),"wide floor "+str(i))
		var a: Array = stage.d.orbit.decks[0]
		await position_tim(a[0],a[1])
		stage.p.position.y = stage.ground(a[0])+a[2]+.32
		stage.p.velocity = Vector3.ZERO
		await tick(18)
		check(absf(stage.p.position.y-stage.ground(a[0])-a[2])<.1,"raised branch "+str(i))
	await goto(2)
	await shot("backyard")
	check(stage.suburb.mesh_cache.size()>=20,"exterior kit")
	await position_tim(26)
	await shot("shed")
	await position_tim(66)
	stage.hud.note.hide()
	await shot("veranda")
	await position_tim(89)
	await shot("treehouse")
	await position_tim(106)
	Input.action_press("move_forward")
	await tick(41)
	Input.action_release("move_forward")
	check(stage.p.position.z< -1.5 and stage.p.is_on_floor(),"walk into lawn")
	await shot("lawn")
	await position_tim(109,0)
	check(not stage.collected.has("health109"),"refill off the main line")
	await position_tim(109,-2.7)
	check(stage.collected.has("health109"),"side pickup")
	Input.action_press("move_right")
	for step in 210:
		await physics_frame
		if stage.p.position.x>=stage.d.orbit.span[1]+.18: break
	Input.action_release("move_right")
	print("sample return ",stage.p.position,stage.cam.rotation,stage.p.is_on_floor())
	await tick(24)
	Input.action_release("move_right")
	check(stage.p.position.x>=stage.d.orbit.span[1] and absf(stage.p.position.z)<.001 and absf(stage.cam.rotation.y)<.02 and absf(stage.cam.rotation.x+.21)<.03,"side view restored")
	await position_tim(134)
	await shot("gardenHill")
	await position_tim(222)
	stage.hud.note.hide()
	await shot("garage")
	await goto(3)
	var drive=stage.drive
	for time in [0.0,6.0,11.44,25.0,35.0,55.0]:
		drive.clock=time
		drive.update_camera()
		await shot("avenue"+str(int(time)))
		var center: float = drive.car.position.z
		var ok := false
		for i in 2:
			var start: float = drive.get_node("Street"+str(i)).position.z
			if center<=start+8 and center>=start-120: ok=true
		check(ok,"street coverage")
	drive.clock=60
	drive.tick(.001)
	await position_tim(98)
	stage.hud.note.hide()
	await shot("country")
	await goto(4)
	await shot("depot")
	current_scene.queue_free()
	root.get_node("Game").stop_music()
	await tick(146)
	print("sample failures ",failures)
	quit(failures)

