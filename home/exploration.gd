extends Node3D
## Off-route rewards and a reusable side-view service duct.
var stage
var prizes: Array[Dictionary] = []
var openings: Array[Dictionary] = []
var room := Node3D.new()
var far_grate: Node3D
var gate: Node3D
var barrier: StaticBody3D
var current: Array = []
var inside := false
var switching := false
var hint := ""
var curtain := 0.0
var near_end := 0
var center := 0.0
var taught := false
var told_coins := false

func setup(level) -> void:
	stage = level
	var d: Dictionary = level.d
	center = level.c.duct_center
	for i in d.orbit.decks.size():
		var a: Array = d.orbit.decks[i]
		var at := Vector3(a[0],level.ground(a[0])+a[2]+.94,a[1])
		for item in d.items:
			if item[0]=="proof" and absf(item[1]-at.x)<.94:
				at.x += 1.05
		prize("deck"+str(i),at,true)
	for i in d.ledges.size():
		var a: Array = d.ledges[i]
		var at := Vector3(a[0],a[1]+.94,a[3] if a.size()>3 else 0)
		for item in d.items:
			if item[0] in ["proof","file","cat"] and absf(item[1]-at.x)<.94:
				at.x += .98
		prize("ledge"+str(i),at,true)
	for a in level.actors:
		if a.k=="drop":
			prize("risk"+str(a.x),a.ring.position+Vector3.UP*.78,false)
	for obstacle in stage.prop_list:
		if obstacle.k=="low":
			prize("bench"+str(obstacle.x),Vector3(obstacle.x,obstacle.y+.54,obstacle.z),false)
	for spec in d.vents:
		for side in (2 if spec.size()==5 else 1):
			var x: float = spec[1+2*side]
			var z: float = spec[2+2*side]
			var pos := Vector3(x,level.ground(x),z)
			if spec[0]=="lesson":
				if side==1: continue
				if level.cp==0 and not level.collected.has("duct_open"):
					gate = model("bulkhead",pos+Vector3.RIGHT*.47,-PI/2)
					barrier = level.kit.solid(x+.47,pos.y+10,.68,10)
					barrier.get_child(0).shape.size.z=20
					var front := model("vent",pos+Vector3.UP*1.22,-PI/2)
					front.reparent(gate)
					openings.append({"pos":pos,"spec":spec,"side":0,"wall":true})
				else:
					taught = true
					floor_grate(spec,0,pos-Vector3.RIGHT*1.42)
			else: floor_grate(spec,side,pos)
	add_child(room)
	room.position.x = center
	room.add_child(level.art.model("service_duct"))
	# Seal the lower edge of the cutaway even on taller mobile screens.
	level.kit.part(room,"192c40",0,-2.36,0,18,3.8,4.6)
	level.kit.part(room,"375267",0,-.69,2.38,18,.17,.22)
	for side in [-1,1]:
		var gr: Node3D = level.art.model("vent")
		room.add_child(gr)
		gr.position = Vector3(5.03*side,1.19,-1.16)
		if side==1: far_grate = gr
	room.hide()
	level.kit.solid(center,0,13,.65)
	level.kit.solid(center,5.48,13,.48)
	for sign_x in [-1,1]:
		level.kit.solid(center+sign_x*6.37,5.5,.51,6)

func model(key: String,pos: Vector3,yaw := 0.0) -> Node3D:
	var v: Node3D = stage.art.model(key)
	add_child(v)
	v.position = pos
	v.rotation.y = yaw
	return v

func floor_grate(spec: Array,side: int,pos: Vector3) -> void:
	var v := model("vent",pos+Vector3.UP*.074)
	v.rotation.x = -PI*.5
	v.scale = Vector3(.94,.88,.4)
	openings.append({"pos":pos,"spec":spec,"side":side,"wall":false})

func prize(tag: String,at: Vector3,landing: bool,duct := false) -> void:
	var id: String = stage.d.id+"_"+tag
	if Home.save.has_section_key("minted",id): return
	var v := model("minted",at)
	v.scale *= 1.16 if not landing else 1.0
	v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	v.visibility_range_end = 42
	prizes.append({"id":id,"pos":at,"v":v,"landing":landing,"duct":duct})

func collect_nearby() -> void:
	var p = stage.p
	for i in range(prizes.size()-1,-1,-1):
		var a: Dictionary = prizes[i]
		if a.duct!=inside or absf(a.pos.x-p.position.x)>38: continue
		var to_coin: Vector3 = a.pos-stage.cam.position
		var forward: float = -to_coin.dot(stage.cam.basis.z)
		var to_tim: Vector3 = a.pos-p.position-Vector3.UP*.94
		var covers_tim := to_tim.dot(stage.cam.basis.z)>.65 and absf(to_tim.dot(stage.cam.basis.x))<.97 and absf(to_tim.dot(stage.cam.basis.y))<1.38
		a.v.visible = forward>3.7 and not covers_tim
		var clock: float = stage.elapsed*3.1+a.pos.x*.72
		a.v.position.y = a.pos.y+.093*sin(clock)
		a.v.rotation.y = stage.cam.rotation.y+.78*sin(clock)
		if p.position.distance_to(a.pos-Vector3.UP*.84)>stage.c.prize_reach: continue
		if a.id.contains("_bench") and not p._rolling: continue
		if a.landing and (not p.is_on_floor() or absf(p.position.y+.94-a.pos.y)>.21): continue
		if not Home.claim_coin(a.id): continue
		prizes.remove_at(i)
		Sfx.play(Sfx.COIN,-6,1.47)
		var t := create_tween().set_parallel()
		t.tween_property(a.v,"position:y",a.pos.y+1,.26)
		t.tween_property(a.v,"scale",Vector3.ONE*.02,.27)
		t.chain().tween_callback(a.v.queue_free)
		if not told_coins and not inside:
			told_coins = true
			Game.show_message(tr("Gold coins unlock skins on the board."),2.1)

func nearest() -> Dictionary:
	for a in openings:
		var delta: Vector3 = stage.p.position-a.pos
		if absf(delta.y)>.72: continue
		if a.wall:
			if absf(delta.x)<2.13 and absf(delta.z)<1.45: return a
		elif delta.length()<stage.c.grate_reach: return a
	return {}

func update_hint() -> void:
	hint = ""
	var pos: Vector3 = stage.p.position
	if inside:
		var x := pos.x-center
		near_end = -1 if x< -3.69 else (1 if x>3.69 and current.size()==5 else 0)
		if current[0]=="lesson" and not taught and near_end<0:
			hint = tr("Cross the duct and jump for the coins.")
		elif near_end: hint = tr("Action · Exit vent")
		elif current.size()==3: hint = tr("Dead end · Return to the left grate")
		else: hint = tr("Cross the duct and jump for the coins.")
	elif not nearest().is_empty(): hint = tr("Action · Enter vent")
	elif gate and not taught and pos.x>gate.position.x-4.1 and pos.x<gate.position.x:
		hint = tr("Use Action at the yellow handle.")
	if not hint.is_empty() and not Game.touch_mode and Input.get_connected_joypads().is_empty() and (near_end or not inside):
		hint += "  [F / J]"

func tick() -> void:
	if switching: return
	collect_nearby()
	update_hint()

func interact() -> bool:
	if switching: return true
	if inside:
		update_hint()
		if near_end: transit(near_end)
		return true
	var a := nearest()
	if a.is_empty(): return false
	current = a.spec
	transit(-1 if a.side==0 else 1)
	return true

func transit(side: int) -> void:
	switching = true
	hint = ""
	Sfx.play(Sfx.CLICK,-6,.76)
	stage.p.set_physics_process(false)
	var t := create_tween()
	t.tween_property(self,"curtain",1.0,stage.c.grate_fade)
	t.tween_callback(swap.bind(side))
	t.tween_property(self,"curtain",0.0,stage.c.grate_fade)
	t.tween_callback(unlock)

func unlock() -> void:
	switching = false
	stage.p.set_physics_process(true)

func swap(side: int) -> void:
	var p = stage.p
	inside = not inside
	room.visible = inside
	near_end = 0
	if inside:
		far_grate.visible = current.size()==5
		p.position = Vector3(center+side*4.86,.04,0)
		for a in stage.actors:
			if a.k=="agent": a.v.process_mode = Node.PROCESS_MODE_DISABLED
		for i in stage.c.vent_rewards.size():
			var row: Array = stage.c.vent_rewards[i]
			prize(current[0]+str(i),Vector3(center+row[0],row[1],0),false,true)
		if current.size()==3: prize(current[0]+"end",Vector3(center+4.92,1,0),false,true)
	else:
		for entry in prizes.duplicate():
			if entry.duct:
				entry.v.queue_free()
				prizes.erase(entry)
		var x: float = current[1 if side<0 else 3]
		var z: float = current[2 if side<0 else 4]
		if current[0]=="lesson":
			if side<0: x -= 1.42
			elif not taught:
				taught = true
				stage.collected["duct_open"] = true
				gate.hide()
				barrier.collision_layer = 0
				var old: Dictionary = openings.pop_front()
				floor_grate(old.spec,0,old.pos-Vector3.RIGHT*1.42)
		p.position = Vector3(x,stage.ground(x)+.09,z)
		p._invincible = maxf(p._invincible,.65)
	p.velocity = Vector3.ZERO
	p.carried_axis = 0
	p.exit_axis = 0
	p.reset_physics_interpolation()
	stage.orbit.reset()
	stage.follow(1)


func frame_duct() -> void:
	stage.cam.position = Vector3(center,2.52,10.48)
	stage.cam.rotation = Vector3(-.085,0,0)
	stage.cam.reset_physics_interpolation()
