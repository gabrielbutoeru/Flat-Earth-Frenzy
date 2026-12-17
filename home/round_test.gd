extends SceneTree
# --headless --fixed-fps 60 --script res://home/round_test.gd -- --home-test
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
	await place(4)
	Input.action_press("jump")
	var peak=0.0
	for i in 85:
		await physics_frame
		peak=maxf(peak,p.position.y)
		if i==24: Input.action_release("jump")
		if i==25: Input.action_press("jump")
	Input.action_release("jump")
	await place(3)
	Input.action_press("move_right")
	Input.action_press("crouch")
	await tick(12)
	check(p._rolling and absf(Vector2(p.velocity.x,p.velocity.z).length()-stage.c.run)<.05,"roll "+str(p.velocity))
	await shot("tuck")
	Input.action_release("move_right")
	Input.action_release("crouch")
	var launch=0.0
	for i in 80:
		await physics_frame
		launch=maxf(launch,p.position.y)
		if i==6:check(p._air_jumps_left==0,"no extra air jump")
	check(absf(launch-peak)<.10 and peak>3,"release "+str(launch)+" double "+str(peak))
	await place(128)
	p.position.z=5.1
	stage.follow(1)
	await tick(7)
	await shot("stairs")
	p.position.z=5.55
	stage.follow(1)
	await shot("side")
	await place(133)
	await shot("split")
	await place(140)
	p.position=Vector3(140,.33,3.55)
	stage.follow(1)
	await tick(9)
	await shot("pad")
	Input.action_press("attack")
	await tick(2)
	Input.action_release("attack")
	await tick(12)
	check(p.position.y>3.2,"launch pad "+str(p.position))
	Input.action_press("move_forward")
	await tick(45)
	Input.action_release("move_forward")
	check(p.position.x>142 and p.position.y>5.99,"first pad landing "+str(p.position))
	await place(174)
	p.position=Vector3(174,.33,-4.02)
	stage.follow(1)
	await tick(9)
	Input.action_press("attack")
	await tick(2)
	Input.action_release("attack")
	Input.action_press("move_forward")
	await tick(58)
	Input.action_release("move_forward")
	check(p.position.x>176 and p.position.y>5.99,"second pad landing "+str(p.position))
	await goto(1)
	p=stage.p
	await place(8.7)
	p.position.z=2.25
	stage.follow(1)
	await tick(8)
	await shot("divider")
	Input.action_press("attack")
	await tick(2)
	Input.action_release("attack")
	check(stage.prop_list.all(func(a):return a.k!="panel" or a.x!=11),"open screen")
	await place(14.55)
	p.position.z=-2.28
	stage.follow(1)
	await tick(6)
	await shot("bench")
	Input.action_press("crouch")
	Input.action_press("move_right")
	p.carried_axis=1
	await tick(19)
	check(home.gold()>0,"bench coin")
	check(p._rolling,"roll under bench "+str(p.position))
	Input.action_release("crouch")
	await tick(3)
	check(p._rolling and p.position.y<.1,"wait for headroom "+str(p.position))
	await tick(19)
	Input.action_release("move_right")
	check(not p._rolling and p.position.y>1.3,"exit from bench "+str(p.position))
	await place(33)
	await shot("profile")
	await place(50)
	p.position.z=-4.57
	stage.follow(1)
	await tick(16)
	await shot("drape")
	Input.action_press("attack")
	await tick(2)
	Input.action_release("attack")
	await tick(18)
	check(stage.hidden and not p.model.visible,"hide")
	await shot("hidden")
	Input.action_press("move_right")
	await tick(3)
	Input.action_release("move_right")
	check(not stage.hidden and p.model.visible,"emerge")
	await goto(3)
	var drive=stage.drive
	for clock in [4.1,10.6,22.4]:
		drive.clock=clock
		drive.update_camera()
		await tick(7)
		await shot("town"+str(int(clock)))
		check(stage.cam.fov==stage.c.drive_fov,"steady lens")
	current_scene.queue_free()
	game.stop_music()
	for frame in 112:
		OS.delay_msec(15)
		await physics_frame
	print("sample failures ",failures)
	quit(failures)
