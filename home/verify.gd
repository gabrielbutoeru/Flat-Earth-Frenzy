extends SceneTree
## godot --headless --script res://home/verify.gd -- --home-test
## This harness only touches the in-memory profile, never a user's save.
var failures := 0

func _initialize() -> void:
	call_deferred("verify")

func expect(value: bool, feature: String) -> void:
	print("PASS " if value else "FAIL ",feature)
	if not value: failures += 1

func frames(count: int) -> void:
	for i in count: await physics_frame

func verify() -> void:
	var home = root.get_node("Home")
	var game = root.get_node("Game")
	if not home.test:
		push_error("Run with -- --home-test")
		quit(1)
		return
	home.language("en",false)
	game.set_touch_mode(true)
	for i in 5:
		home.selected = i
		change_scene_to_file(home.STORY)
		await scene_changed
		await frames(6)
		var stage = current_scene
		expect(stage.find_children("*","Label3D",true,false).is_empty() and not game.timed,"HUD 1-%d"%(i+1))
		expect(stage.p.has_weapon and stage.p.has_foil_hat,"gear 1-%d"%(i+1))
		match i:
			0:
				stage.p.position.x = 24
				Input.action_press("attack")
				await frames(2)
				Input.action_release("attack")
				expect(not stage.lit.is_empty(),"Level It")
				stage.platforms(home.cfg.flat_s+0.01)
				expect(stage.lit.is_empty(),"shelf expiry")
				stage.p.position.x = 55
				await frames(2)
				for hit in 3:
					stage.p._invincible = 0
					stage.p.take_damage(Vector3.ZERO)
				expect(home.accounts()==4 and game.health==3 and stage.p.position.x==54,"three hits, one ban, checkpoint")
				home.resume_run = true
				change_scene_to_file(home.STORY)
				await scene_changed
				expect(current_scene.cp==1 and current_scene.p.position.x==54,"checkpoint reload")
			1:
				stage.p.position.x = 10
				expect(stage.context_action(),"Measure")
				stage.p.position.x = 46
				await frames(3)
				stage.p.position.x = 57
				await frames(39)
				expect(stage.actors.all(func(a):return a.k!="mom" and (a.k!="agent" or a.v.undercover)),"all upstairs patrols in disguise")
				expect(home.accounts()==4 and stage.p.position.x>46,"spotted by guest without forced checkpoint")
			2:
				stage.p.position.x = 126
				expect(stage.context_action(),"ramp")
				var ball = stage.actors.filter(func(a):return a.k=="ball")[0]
				var x = ball.v.position.x
				await frames(10)
				expect(x==ball.v.position.x,"stopped ball")
			3:
				var road = stage.drive
				var press := InputEventScreenTouch.new()
				press.pressed = true
				press.position = Vector2(500,350)
				stage._input(press)
				var swipe := InputEventScreenDrag.new()
				swipe.position = Vector2(390,350)
				stage._input(swipe)
				expect(road.lane==-1,"lane swipe")
				for a in road.traffic.slice(0,3):
					road.lane = roundi(a.v.position.x/home.cfg.car_gap)
					road.car.position.x = a.v.position.x
					road.clock = a.sec
					road.tick(.01)
				expect(home.accounts()==3 and road.clock==0,"van catches Tim")
				road.clock = 30
				road.tick(.01)
				road.clock = 60
				road.tick(.01)
				expect(stage.cp==2 and stage.p.is_physics_processing(),"tunnel transition")
			4:
				stage.p.position.x = 54
				await frames(3)
				expect(stage.hp==1 and stage.phase==0,"arena")
				stage.fight(1)
				expect(stage.attack=="windup","charge telegraph")
				stage.phase = 1
				stage.begin_phase()
				stage.fight(1)
				expect(stage.attack=="throw" and stage.boss.crate.visible,"box overhead")
				stage.fight(home.cfg.box_warn)
				expect(stage.boss.shots.size()==1,"released carton")
				stage.phase = 2
				stage.begin_phase()
				stage.fight(1)
				expect(stage.attack=="aim" and stage.boss.camera.visible and stage.boss.shots.is_empty(),"flash tell")
				stage.fight(home.cfg.flash_warn)
				expect(stage.attack=="recoil" and stage.boss.shots.size()==1,"pulse fired")
				stage.finish()
				expect(home.save.get_value("w01_l5","done",false),"hub unlock")
				await scene_changed
				expect(current_scene.scene_file_path==home.BOARD,"map return")
				current_scene.open_hub()
				expect(current_scene.has_hub() and current_scene.evidence_open and not current_scene.grid,"hub board")
				home.language("it",false)
				expect(tr("Resume")=="Riprendi","Italian catalog")
				for ban in 3: home.ban()
				expect(home.accounts()==0,"no accounts left")
				var here = home.selected
				home.play(0,true)
				expect(home.selected==here,"blocked resume")
				home.save.set_value("profile","refill_at",int(Time.get_unix_time_from_system())+4*home.cfg.refill_s)
				expect(home.accounts()==1,"account refill")
	game.stop_music()
	current_scene.queue_free()
	await frames(145)
	print("Failures: ",failures)
	quit(failures)
