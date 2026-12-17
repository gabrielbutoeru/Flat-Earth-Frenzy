extends SceneTree
# --headless --fixed-fps 60 --script res://home/secrets_test.gd -- --home-test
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
	var ex=stage.exploration
	check(not home.wear(1),"insufficient gold")
	p.position=Vector3(9,stage.ground(9)+2.4,-2.61)
	await tick(15)
	check(home.gold()==1,"landing reward")
	await place(19.2)
	await shot("grate")
	await place(21.33)
	Input.action_press("attack")
	await tick(2)
	Input.action_release("attack")
	check(ex.switching,"enter")
	await tick(34)
	check(ex.inside,"inside duct")
	await shot("duct")
	Input.action_press("move_right")
	for i in 190:
		await physics_frame
		if p.position.x>ex.center+4: break
	Input.action_release("move_right")
	check(stage.context_action(),"leave")
	await tick(34)
	check(ex.taught and not ex.inside and p.position.x>22,"open passage")
	p.position=Vector3(46,stage.ground(46)+.03,-2.6)
	await tick(5)
	check(stage.context_action(),"reverse entrance")
	await tick(34)
	check(ex.inside and p.position.x>ex.center,"from the right")
	p.position.x=ex.center-4.8
	await tick(3)
	stage.context_action()
	await tick(34)
	check(not ex.inside and absf(p.position.x-38)<1,"optional return")
	await place(54)
	await place(50)
	check(stage.cp>0 and p.position.x<51,"back past flag")
	await place(91.25)
	p._invincible=0
	await tick(12)
	
	await shot("climb")
	await place(96)
	p.position.z=-2.18
	await tick(16)
	await shot("warning")
	p.position=Vector3(95,6.6,5.3)
	p.velocity=Vector3.ZERO
	stage.follow(1)
	await tick(14)
	check(stage.collected.has("proof93"),"high proof")
	await shot("proof")
	await place(104.7)
	p.position.z=3.2
	await tick(12)
	check(stage.context_action(),"cache entry")
	await tick(34)
	check(ex.inside and ex.current.size()==3,"dead end")
	stage.context_action()
	await tick(34)
	check(not ex.inside and absf(p.position.x-104.7)<1,"cache return")
	change_scene_to_file(home.BOARD)
	stage=null
	await scene_changed
	var b=current_scene
	while home.gold()<8: home.claim_coin("test"+str(home.gold()))
	b.click(b.hit(b.SHOP.get_center()))
	await tick(8)
	b.click("look1")
	await tick(12)
	await shot("yule")
	b.click("wear")
	check(home.gold()==0 and home.outfit()=="yule","purchase")
	var saved: String = home.save.encode_to_text()
	home.save=ConfigFile.new()
	check(home.save.parse(saved)==OK and home.outfit()=="yule" and home.gold()==0,"wardrobe reload")
	check(home.wear(0) and home.wear(1) and home.gold()==0,"reequip free")
	b.click("look2")
	await tick(12)
	await shot("scout")
	b.click("dismiss")
	await goto(0)
	await place(4)
	await shot("winter")
	stage.p.position=Vector3(9,stage.ground(9)+2.4,-2.61)
	await tick(15)
	check(home.gold()==0,"no duplicate")
	current_scene.queue_free()
	game.stop_music()
	for frame in 112:
		OS.delay_msec(15)
		await physics_frame
	print("sample failures ",failures)
	quit(failures)
