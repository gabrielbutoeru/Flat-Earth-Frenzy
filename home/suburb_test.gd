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
	stage.p._invincible = 3.0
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
		stage.hud.note.hide()
		check(stage.cam.rotation.y<-.65,"automatic turn "+str(i))
		var initial: float = stage.cam.rotation.y
		await shot("follow"+str(i))
		var view = stage.get_viewport().get_visible_rect().size
		var touch := InputEventScreenTouch.new()
		touch.index = 3
		touch.pressed = true
		touch.position = view*Vector2(.6,.44)
		var drag := InputEventScreenDrag.new()
		drag.index = 3
		drag.position = view*Vector2(.79,.40)
		drag.relative = Vector2(-view.y*.245,view.y*.058)
		stage.get_viewport().push_input(touch,true)
		stage.get_viewport().push_input(drag,true)
		touch.pressed = false
		stage.get_viewport().push_input(touch,true)
		await tick(22)
		check(stage.cam.rotation.y-initial>.65 and stage.cam.rotation.x<-.53 and not stage.p.swiping,"touch orbit "+str(i))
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
	await position_tim(4)
	await shot("watch")
	await position_tim(29)
	await shot("football")
	await position_tim(50)
	await shot("dog")
	await position_tim(26)
	await shot("shed")
	await position_tim(66)
	stage.hud.note.hide()
	await shot("veranda")
	await position_tim(89)
	await shot("treehouse")
	await position_tim(98.4)
	stage.elapsed = 1.31
	await shot("crosswalk")
	var life = stage.neighborhood
	var crossing = stage.d.crossing
	var first = crossing.cars[0]
	var impact: float = (crossing.loop*.5-first[2])/first[3]
	var point := Vector3(crossing.x+crossing.lane,stage.ground(crossing.x),0)
	check(life.tick(point,impact),"street hitbox")
	check(not life.tick(point+Vector3.UP*2,impact),"jump clears traffic")
	stage.p.position = point
	stage.p._invincible = 0
	stage.elapsed = impact
	var accounts: int = home.accounts()
	await tick(3)
	check(home.accounts()==accounts-1 and stage.p.position.x<crossing.x-5,"one account and respawn")
	await position_tim(106)
	stage.orbit.yaw = deg_to_rad(stage.d.orbit.trail)
	stage.follow(1)
	Input.action_press("move_forward")
	await tick(41)
	Input.action_release("move_forward")
	check(stage.p.position.z< -1.5 and stage.p.is_on_floor(),"walk into lawn")
	await shot("lawn")
	await position_tim(109,0)
	check(not stage.collected.has("health109"),"refill off the main line")
	await position_tim(109,-2.7)
	check(stage.collected.has("health109"),"side pickup")
	stage.orbit.reset()
	stage.p.carried_axis = 1.0
	Input.action_press("move_right")
	for step in 220:
		await physics_frame
		if stage.p.position.x>=stage.d.orbit.runs[0][1]+.18: break
	Input.action_release("move_right")
	print("sample return ",stage.p.position,stage.cam.rotation,stage.p.is_on_floor())
	await tick(24)
	Input.action_release("move_right")
	check(stage.p.position.x>=stage.d.orbit.runs[0][1] and absf(stage.p.position.z)<.001 and absf(stage.cam.rotation.y)<.02 and absf(stage.cam.rotation.x+.21)<.03,"side view restored")
	await position_tim(109)
	stage.p.carried_axis = 0
	Input.action_press("move_forward")
	for i in 200:
		await physics_frame
		if stage.p.position.x>=121.12: break
	Input.action_release("move_forward")
	check(stage.p.position.x>=121 and absf(stage.p.position.z)<.01,"held forward exits orbit")
	await position_tim(134)
	await shot("gardenHill")
	await position_tim(222)
	stage.hud.note.hide()
	await shot("garage")
	await goto(3)
	var drive=stage.drive
	for time in [0.0,2.77,6.0,9.0,11.44,25.0,35.0,42.4,55.0,58.4]:
		drive.clock=time
		drive.update_camera()
		stage.hud.note.hide()
		await shot("avenue"+str(int(time)))
		var slot := floori((-drive.car.position.z+drive.d.street.spacing*.5)/(drive.d.street.spacing*drive.d.street.batch))
		check(drive.get_node("Street"+str(slot)).visible,"street coverage")
	drive.start(0)
	var running = drive.moving[7]
	drive.clock = running.sec
	drive.lane = int(running.lane)
	drive.car.position.x = drive.lane*drive.c.car_gap
	drive.tick(.001)
	check(drive.hits==1 and running.spent,"moving car collision")
	drive.tick(.001)
	check(drive.hits==1,"one hit per vehicle")
	drive.start(0)
	# Full minute at 60 Hz with ordinary lane changes. No invulnerability or jumps.
	var turns := {180:-1,336:0,450:-1,544:0,560:1,647:0,664:-1,761:0,847:-1,982:0,1086:-1,1169:0,1500:1,1632:0,1854:1,2042:0,2194:1,2400:0,2451:1,2554:0,2570:-1,2840:0,3066:-1,3216:0,3289:1,3454:0,3470:-1}
	stage.cp = 0
	drive.start(0)
	for frame in range(3602):
		if stage.cp>=2: break
		if turns.has(frame): drive.change(turns[frame]-drive.lane)
		var old_hits: int = drive.hits
		drive.tick(1.0/60)
		if drive.hits!=old_hits: print("sample route hit ",drive.clock)
	check(stage.cp==2 and drive.hits==0,"continuous drive")
	check(stage.collected.has("proofRoad12") and stage.collected.has("proofRoad42"),"both road clues")
	if stage.cp<2:
		drive.clock=60
		drive.tick(.001)
	await position_tim(98)
	stage.hud.note.hide()
	await shot("country")
	await goto(4)
	await shot("depot")
	current_scene.queue_free()
	root.get_node("Game").stop_music()
	for frame in 146:
		if DisplayServer.get_name()=="headless": OS.delay_msec(15)
		await physics_frame
	print("sample failures ",failures)
	quit(failures)
