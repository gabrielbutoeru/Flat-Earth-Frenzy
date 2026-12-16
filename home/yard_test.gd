extends SceneTree
# Standalone W1-3 from the front gate, using input actions only.
func _initialize() -> void: call_deferred("test")

func test() -> void:
	var home = root.get_node("Home")
	var game = root.get_node("Game")
	if not home.test:
		quit(1)
		return
	game.set_touch_mode(true)
	home.selected=2
	change_scene_to_file(home.STORY)
	await scene_changed
	var stage = current_scene
	var p = stage.p
	var loads = stage.actors.filter(func(a):return a.k=="ball")
	var last := -500
	var spent := 0
	var oldhp := 3
	var accounts: int = home.accounts()
	await physics_frame
	Input.action_press("run")
	Input.action_press("move_right")
	for frame in 3400:
		await physics_frame
		if stage.stopped: break
		var x: float = p.position.x
		if frame%240==0 or oldhp!=game.health or home.accounts()!=accounts:
			print(frame," pos ",p.position," health ",game.health," lives ",home.accounts())
			oldhp = game.health
			if home.accounts()!=accounts: break
		Input.action_release("attack")
		if (x<73 or x>188) and frame%4==0: Input.action_press("attack")
		if frame-last==24: Input.action_release("jump")
		if frame-last==26 and x>101 and x<105: Input.action_press("jump")
		if frame-last==44: Input.action_release("jump")
		if not p.is_on_floor() or frame-last<25: continue
		var jump := false
		for a in [20,36,39,60,88,102,204]:
			if x<a and a-x<2.6: jump=true
		if spent<3 and loads[spent].v.position.x-x<3.9:
			jump=true
			spent+=1
		if jump:
			last=frame
			Input.action_press("jump")
	for action in ["move_right","jump","run","attack"]: Input.action_release(action)
	var ok: bool = game.completed and home.accounts()==accounts and spent==3
	print("yard complete without respawn ",ok," time ",stage.elapsed," hearts ",game.health," end ",p.position)
	stage.queue_free()
	game.stop_music()
	for frame in 100:
		OS.delay_msec(15)
		await physics_frame
	quit(0 if ok else 1)
