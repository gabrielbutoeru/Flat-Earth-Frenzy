extends SceneTree
# --headless --fixed-fps 60 --script res://home/motor_test.gd -- --home-test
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

func check_traffic(d) -> void:
	d.start(0)
	for a in d.moving:
		if a.cross: continue
		var dir: float = signf(a.speed)
		check(a.lane==dir,"traffic lane "+a.kind)
		if a.kind=="flash":
			var skid = d.d.street.skid
			d.clock = a.sec-skid.lead+skid.duration*.55
			d.update_camera()
			check(a.v.position.x< -2.95,"supercar crosses")
			d.clock = a.sec-skid.lead+skid.duration
			d.update_camera()
			check(absf(a.v.position.x-d.c.car_gap)<.01,"supercar recovers")
		if a.has("cargo"):
			d.clock = a.sec-d.d.street.unload.lead-.61
			d.update_camera()
			check(absf(a.cargo.position.z-a.v.position.z-1.33)<.01 and a.cargo.position.y>1.3,"loaded "+a.load_kind)
			d.clock += 1.53
			d.update_camera()
			check(a.cargo.position.y<.89 and a.cargo.position.z>a.v.position.z+6.,"unloaded "+a.load_kind)
			d.lane = 1
			d.car.position.x = d.c.car_gap
			for i in 41: d.tick(1./60)
			check(a.lost and d.hits==1,"one impact "+a.load_kind)
			d.start(0)
			d.clock = a.sec-d.d.street.unload.lead+.8
			d.lane = 1
			d.car.position.x = d.c.car_gap
			d.jump = d.c.hop_s
			for i in 54: d.tick(1./60)
			check(not a.lost and d.hits==0,"jump over "+a.load_kind)
			d.start(0)
		if a.kind not in ["taxi","coupe"]: continue
		for site in d.d.street.works:
			if absf(site[0]-a.sec)>.32 or site[1]!=dir: continue
			var pass_at: float = a.sec+(site[0]-a.sec)*d.c.car_speed/a.speed
			var flashed := false
			for i in 36:
				d.clock = pass_at-(22.-i*.16)/absf(a.speed)
				d.update_camera()
				if a.lamp.visible and a.lamp.position.x*dir<0 and absf(a.v.position.x-dir*d.c.car_gap)<.01: flashed = true
			check(flashed,"signals before works "+str(site[0]))
			d.clock = pass_at
			d.update_camera()
			var expected: float = 0 if dir>0 else d.d.street.detour.left_pass
			check(absf(a.v.position.x-expected)<.01,"passes works "+str(site[0]))
			d.clock += .16
			check_return_signal(d,a,dir)
			d.clock = pass_at+2.
			d.update_camera()
			check(absf(a.v.position.x-dir*d.c.car_gap)<.01,"returns to lane")
	d.start(1)
	check(d.clock==30 and d.lane==0 and d.hits==0,"midpoint restart")
	for a in d.moving:
		if a.has("cargo"): check(a.lost==(a.sec<30),"load reset "+a.load_kind)

func check_return_signal(d,a,dir: float) -> void:
	var flashed := false
	for i in 18:
		d.clock += .016
		d.update_camera()
		if a.lamp.visible and a.lamp.position.x*dir>0: flashed = true
	check(flashed,"signals before return")

func test() -> void:
	home=root.get_node("Home")
	game=root.get_node("Game")
	if not home.test:
		quit(1)
		return
	game.set_touch_mode(true)
	home.language("it",false)
	await goto(3)
	var drive = stage.drive
	stage.set_physics_process(false)
	check_traffic(drive)
	for row in [["town",3.72,0],["works",7.74,-1],["jump",9.94,0],["left",17.23,1],["sofa",34.21,0],["ball",20.21,0],["race",26.05,1],["piano",49.78,0],["bank",5.73,0]]:
		drive.start(0)
		drive.clock = row[1]-.1
		drive.lane = row[2]
		drive.car.position.x = row[2]*stage.c.car_gap
		if row[0]=="jump": drive.jump=.728
		if row[0]=="bank": drive.change(1)
		for j in 6: drive.tick(1./60)
		if row[0]=="jump": check(drive.shell.scale.y>1.15 and drive.hits==0,"stretch on takeoff")
		if row[0]=="bank": check(drive.shell.rotation.z>.31 and drive.shell.position.y>.32,"two wheels")
		drive.reset_physics_interpolation()
		stage.cam.reset_physics_interpolation()
		await shot(row[0])
	current_scene.queue_free()
	game.stop_music()
	for frame in 112:
		OS.delay_msec(15)
		await physics_frame
	print("sample failures ",failures)
	quit(failures)
