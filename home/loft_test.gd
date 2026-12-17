extends SceneTree
# --headless --fixed-fps 60 --script res://home/loft_test.gd -- --home-test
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
	var a=stage.attic
	var p=stage.p
	check(stage.actors.all(func(actor):return actor.k!="agent" or actor.v.undercover),"undercover in basement")
	for b in a.cartons:
		check(absf(b.v.position.z)<=stage.depth_at(b.v.position.x),"reachable carton "+str(b.v.position.x))
	var total=a.reserved.size()
	for n in stage.bundles.values(): total+=n
	check(total==stage.d.foil,"preserved foil IDs")
	await place(4)
	await shot("loft")
	var carton=a.cartons[0]
	p.position=carton.v.position+Vector3.LEFT*1.14
	p.model.rotation.y=-PI/2
	await tick(3)
	var before=stage.foil
	Input.action_press("attack")
	await tick(10)
	Input.action_release("attack")
	check(not a.cartons.has(carton) and stage.foil>=before+2,"swing yields foil")
	await shot("loot")
	await place(20)
	await shot("band")
	var table=a.tables[0]
	p.position=table.host.position+Vector3.UP*1.54
	p.velocity=Vector3.DOWN*2
	stage.follow(1)
	await tick(14)
	check(table.balls[3].position.y>1.5,"balls rise after landing")
	await shot("break")
	await tick(97)
	check(table.balls.all(func(v):return absf(v.position.y-1.366)<.001),"balls settle")
	await place(54)
	await tick(90)
	check(a.routers[0].time==0 and p.reversed==0,"checkpoint outside wave trigger")
	await place(54.5)
	var router=a.routers[0]
	a.reset()
	await tick(51)
	await shot("wave")
	await tick(34)
	check(p.reversed>4 and p.reversed<=5 and a.flock.visible,"shockwave reverses controls for five seconds")
	await shot("birds")
	var inverse: Vector3=p._camera_relative(Vector2.RIGHT)
	var time_left=p.reversed
	p.reversed=0
	check(inverse.dot(p._camera_relative(Vector2.RIGHT))<-.9,"horizontal input reversed")
	p.reversed=time_left
	await tick(60)
	check(absf(p.reversed-time_left+1)<.04,"one second of reversal")
	var counts: Array[int] = [3]
	for n in 275:
		await physics_frame
		var visible: int = a.flock.get_children().filter(func(v):return v.is_visible_in_tree()).size()
		if visible!=counts.back(): counts.append(visible)
		if visible==0: break
	check(counts==[3,2,1,0] and p.reversed==0,"birds count down "+str(counts))
	stage.retry(false)
	check(not a.flock.visible and p.reversed==0,"reset clears effect")
	await tick(18)
	p.position=router.v.position+Vector3(-2,1.3,0)
	a.wave(router,stage.c.router_warn)
	a.wave(router,1.76/stage.c.wave_speed)
	check(p.reversed==0 and not router.hit,"jump clears ring")
	p.position=router.v.position+Vector3.LEFT*1.1
	p.model.rotation.y=-PI/2
	Input.action_press("attack")
	await tick(12)
	Input.action_release("attack")
	check(not a.routers.has(router),"smash router")
	await place(78)
	await shot("patrol")
	var guard=stage.actors.filter(func(actor):return actor.k=="agent")[0].v
	check(guard._route.points.size()==4 and guard._route.points[2].z!=0,"3D loop")
	if DisplayServer.get_name()=="headless":
		guard.restart_patrol()
		p.position=Vector3(72.5,8,0)
		var visited:={}
		var side:=0.0
		for n in 750:
			await physics_frame
			side=maxf(side,absf(guard.position.z))
			visited[guard._route.index]=true
		check(side>1.3 and visited.size()==4,"guard walks full loop "+str(visited))
	await goto(1)
	for b in stage.attic.cartons:
		check(absf(b.v.position.z)<=stage.depth_at(b.v.position.x),"reachable upstairs "+str(b.v.position.x))
	var guest=stage.actors.filter(func(actor):return actor.x==61)[0].v
	await place(54)
	await tick(15)
	guest.restart_patrol()
	guest._yaw=-PI/2
	guest.rotation.y=guest._yaw
	stage.p.velocity=Vector3.RIGHT*stage.c.run
	stage.creaks()
	check(guest.undercover and guest.listen>0,"book club guard hears creaky floor")
	await tick(24)
	check(-guest.basis.z.x<-.5,"investigates sound behind her")
	await goto(2)
	guard=stage.actors.filter(func(actor):return actor.k=="agent" and actor.x>218)[0].v
	check(guard._route.points.size()==2 and guard._route.ping_pong and guard._route.points[1].z==0,"2D pace")
	if DisplayServer.get_name()=="headless":
		await place(207)
		var left:=guard.position.x as float
		var right:=left
		var lane:=0.0
		for n in 520:
			await physics_frame
			left=minf(left,guard.position.x)
			right=maxf(right,guard.position.x)
			lane=maxf(lane,absf(guard.position.z))
		check(lane==0 and right-left>1.5,"side patrol stays on one plane")
	await goto(4)
	await place(54)
	p=stage.p
	p._invincible=100
	var sequence:={}
	var b=stage.boss
	for ph in 3:
		var high:=0.0
		var seen:={}
		var releases:=0
		var last_count:=0
		for frame in 680:
			await physics_frame
			var key:String=stage.attack
			seen[key]=true
			if b.remaining<last_count: releases+=1
			last_count=b.remaining
			if key=="throw" and b.timer<.24 and not sequence.has("throw"):
				sequence.throw=true
				await shot("throw")
			if key=="aim" and b.timer<.19 and not sequence.has("aim"):
				sequence.aim=true
				await shot("aim")
			if key=="recoil" and b.timer<.65 and not sequence.has("pulse"):
				sequence.pulse=true
				await shot("pulse")
			if key=="rush" and b.position.x<64 and not sequence.has("rush"):
				sequence.rush=true
				await shot("rush")
			if key=="throw": high=maxf(high,b.crate.global_position.y)
			if stage.vulnerability>0: break
		check(stage.phase==ph and stage.vulnerability>0 and seen.has(["rush","throw","recoil"][ph]),"phase "+str(ph)+" "+str(seen))
		if ph==1: check(high>2.4 and releases==3,"animated lift and three releases "+str(high))
		if ph==2: check(releases==3 and b.shots.is_empty() and b.used_cover.size()==2,"pulse burst and cover")
		p.position=b.position+Vector3.UP*2.85
		p.velocity=Vector3.DOWN*4
		await tick(3)
		check(stage.phase==ph+1,"one stomp advances one phase")
		if ph<2:
			check(home.save.get_value(stage.d.id,"run").phase==ph+1,"saved phase")
			p.position=Vector3(54,.1,0)
			p.velocity=Vector3.ZERO
	check(stage.stopped and game.completed,"three hits finish")
	await scene_changed
	current_scene.queue_free()
	game.stop_music()
	for frame in 112:
		OS.delay_msec(15)
		await physics_frame
	print("sample failures ",failures)
	quit(failures)
