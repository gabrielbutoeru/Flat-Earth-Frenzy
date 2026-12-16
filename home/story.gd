extends Node3D
const Kit = preload("res://home/kit.gd")
const Tim = preload("res://home/tim.gd")
var kit := Kit.new()
var suburb: Node3D
var orbit := preload("res://home/orbit.gd").new()
var art := preload("res://home/suburb.gd").new()
var trails: Dictionary = {}
var bundles: Dictionary = {}
var p: Tim
var cam := Camera3D.new()
var sun := DirectionalLight3D.new()
var hud
var c: Dictionary = Home.cfg
var d: Dictionary
var idx: int
var practice := false
var cp := 0
var failed := false
var stopped := false
var elapsed := 0.0
var collected := {}
var proof := 0
var foil := 0
var charge := 0
var prop_list: Array[Dictionary] = []
var shelves: Array[Dictionary] = []
var actors: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var cover: Array[float] = []
var lit := {}
var hidden := false
var alarm := 0.0
var spotted := false
var phase := 0
var hp := 0
var boss_clock := 0.0
var vulnerability := 0.0
var attack := ""
var boxes := 0
var alternate := false
var boss: Node3D
var chase: Node3D
var drive
var neighborhood
var down_at := {}
var chain := 0.0
var flash := 0.0
var tip_time := 0.0
var intro_step := 0

func _ready() -> void:
	idx = Home.selected
	practice = idx==3 and Home.practice_drive
	Home.practice_drive = false
	d = Home.WORLD.levels[idx]
	Game.completed = false
	Game.play_music(Game.MUSIC_LEVEL)
	if not practice and not Home.can_attempt():
		stopped = true
		Game.go_to_menu.call_deferred()
		return
	if Home.resume_run:
		var s: Dictionary = Home.save.get_value(d.id,"run",{})
		cp = s.get("cp",0)
		phase = s.get("phase",0)
		elapsed = s.get("elapsed",0)
		collected = s.get("got",{}).duplicate()
		failed = s.get("failed",false)
		charge = s.get("charge",0)
	elif not practice and Home.save.has_section_key(d.id,"run"):
		Home.save.erase_section_key(d.id,"run")
		Home.flush()
	Home.resume_run = false
	add_child(kit)
	orbit.setup(d.orbit,c.orbit)
	add_child(art)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_bias = .055
	sun.shadow_normal_bias = 1.65
	sun.directional_shadow_max_distance = 31
	sun.shadow_opacity = .56
	sun.rotation_degrees = Vector3(-34,-29,0)
	sun.light_energy = .95 if d.has("crossing") else 1.02
	sun.light_color = Color("ffe6cc")
	add_child(sun)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("82caff" if idx==2 else "ffa976")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("e4edff")
	env.ambient_light_energy = .49
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = Color("456493" if idx!=3 else "df9f70")
	env.fog_depth_begin = 26
	env.fog_depth_end = 76
	env.fog_density = .89
	env.fog_depth_curve = 1.2
	if d.has("garden"):
		suburb = art
		var sky := ProceduralSkyMaterial.new()
		sky.sky_top_color = Color("3486cb")
		sky.sky_horizon_color = Color("fff0bc" if idx==3 else "b9e8fc")
		sky.ground_horizon_color = sky.sky_horizon_color
		sky.ground_bottom_color = Color("559ba4")
		sky.sky_curve = .27
		env.sky = Sky.new()
		env.sky.sky_material = sky
		env.background_mode = Environment.BG_SKY
		env.fog_light_color = Color("f8c7af" if idx==3 else "b2d8fa")
		env.fog_depth_begin = c.view.mist_start
		env.fog_depth_end = c.view.mist_end
		env.fog_depth_curve = 1.95
		sun.rotation_degrees = Vector3(-48,-34,0)
	else:
		sun.light_color = Color("ffdfa9")
		env.ambient_light_color = Color("d3dcff")
		env.background_color = Color("293852")
	Home.graphics_changed.connect(apply_graphics)
	sun.shadow_enabled = not art.mobile
	cam.environment = env
	cam.fov = 43
	cam.near = .24
	cam.far = c.view.far
	add_child(cam)
	build()
	var instance = preload("res://player/player.tscn").instantiate()
	instance.set_script(Tim)
	p = instance
	p.position = spawn()
	add_child(p)
	if d.has("crossing"):
		neighborhood = preload("res://home/streetlife.gd").new()
		add_child(neighborhood)
		neighborhood.setup(self)
	cam.make_current()
	hud = preload("res://ui/hud.tscn").instantiate()
	hud.set_script(preload("res://home/overlay.gd"))
	add_child(hud)
	Game.max_health = int(c.health)
	Game.start_level(d.foil,d.evidence)
	for key: String in collected:
		if key.begins_with("foil"): foil += 1
		if key.begins_with("proof"): proof += 1
	sync()
	if idx==3:
		drive = preload("res://home/drive.gd").new()
		add_child(drive)
		drive.setup(self)
		if cp < 2: drive.start(cp)
	if idx==4 and cp>0: begin_phase()
	if idx!=3 or cp>=2: follow(1)
	welcome()
	Game.hide_loading()

func apply_graphics() -> void:
	art.set_light_graphics(Home.light_graphics())
	sun.shadow_enabled = not art.mobile
	art.clear_sightline(p.position,cam.position)

func welcome() -> void:
	var tip: String = d.tips[phase+1 if idx==4 and cp>0 else cp]
	var title := tr(d.title) if cp==0 else tr("Checkpoint")
	if practice: title = tr("Test drive")
	if idx==0 and cp==0:
		title = tr("Insider404  ·  They know about you. Run!")
		tip = ""
	Game.show_message(title if tip.is_empty() else title+"  ·  "+tr(tip),3.7)
	tip_time = 3.7

func ground(x: float) -> float:
	var y := 0.0
	for step in d.steps:
		if step[0]>x: break
		y = step[1]
	return y

func surface_height(x: float) -> float:
	for a in shelves:
		if a.kind=="ramp" and absf(x-a.x)<=4:
			return a.v.position.y+tan(a.v.rotation.z)*(x-a.x)
	return ground(x)

func spawn() -> Vector3:
	var x := 1.0 if cp==0 else float(d.cp[cp-1])
	if idx==3 and cp<3: x = 1
	return Vector3(x,ground(x)+.08,0)

func build() -> void:
	if d.has("hall"): art.workshop(d,ground)
	if suburb: suburb.grounds(d,ground)
	else: art.rooms(d,ground)
	art.furnish(d,kit,ground)
	art.branch(d.orbit,kit,ground)
	art.ribbon(d,ground)
	build_trails()
	kit.solid(-4,14,2,22)
	kit.solid(d.exit+4,14,2,22)
	for i in d.steps.size():
		var a: Array = d.steps[i]
		var l := -5.0 if i==0 else float(a[0])
		var r: float = float(d.steps[i+1][0]) if i+1<d.steps.size() else d.exit+6.0
		kit.floor_piece((l+r)/2,a[1],r-l,true,"")
		if a.size()>2:
			var kind: String = a[2]
			var x := l-(4.0 if kind=="ramp" else 2.0)
			var y: float = ground(l-1)+(1 if kind=="ramp" else (c.spring_height if kind=="spring" else 2))
			var visual: Node3D
			if kind=="ramp":
				visual = art.model("deck")
				kit.add_child(visual)
				visual.scale = Vector3(8.24/3,1,1.14)
				visual.position = Vector3(x,y,0)
			else:
				visual = art.model("airboard" if kind=="spring" else "levelboard")
				kit.add_child(visual)
				visual.position = Vector3(x,y,0)
			var angle: float = atan(.25) if kind=="ramp" else deg_to_rad(c.tilt)
			visual.rotation.z = angle if kind!="spring" else 0
			var body := kit.solid(x,y,8.28 if kind=="ramp" else (2.96 if kind=="spring" else 4),.24)
			body.collision_layer = 0 if kind=="shelf" else 1
			if kind!="ramp": (body.get_child(0).shape as BoxShape3D).size.z = 2.37
			shelves.append({"kind":kind,"x":x,"y":y,"v":visual,"body":body,"angle":angle,"left":0.0,"back":0.0})
	for a in d.ledges:
		var body := kit.solid(a[0],a[1],a[2],.22,true)
		(body.get_child(0).shape as BoxShape3D).size.z = 2.4
		body.collision_layer = 0
		art.add_deck(a[0],a[1],0,a[2],ground(a[0]))
	for x in d.cp:
		if x<=0: continue
		kit.part(kit,Kit.INK,x,ground(x)+1.4,-1.7,.11,2.8,.11)
		kit.part(kit,Kit.MINT,x+.52,ground(x)+2.35,-1.7,1.08,.72,.14)
		kit.part(kit,Kit.GOLD,x,ground(x)+2.9,-1.7,.28,.28,.28,"o")
	if d.has("door"):
		var exit_door := art.model(d.door[0])
		kit.add_child(exit_door)
		exit_door.position = Vector3(d.exit,ground(d.exit),d.door[1])
	for a in d.items:
		var k: String = a[0]
		var x := float(a[1])
		var y := ground(x)
		var key := k+str(int(x))
		var extra := float(a[2]) if a.size()>2 else 0.0
		if k in ["agent","mom","ball","drop"]:
			create_actor(k,x,extra,a[3] if a.size()>3 else 0.0)
			continue
		if k in ["proof","file","recipe","cat","clue","health"]:
			if not collected.has(key):
				var v: Node3D
				if k=="cat" and suburb:
					v = suburb.model("crumbs")
					kit.add_child(v)
					v.position = Vector3(x,y+extra,0)
				elif k=="health":
					v = art.model("spool")
					kit.add_child(v)
					v.position = Vector3(x,y+extra+.84,d.garden.get("side_pickup",0) if idx==2 else 0)
					v.scale = Vector3.ONE*1.52
					extra += .84
				else: v = kit.prop(k,x,y+extra)
				if a.size()>3: v.position.z = a[3]
				prop_list.append({"key":key,"k":k,"v":v,"y":y+extra,"x":x})
			continue
		if k in ["cover","crate","low","panel"]:
			var height := 1.3 if k!="panel" else 5.0
			var body := kit.solid(x,y+height+(1.1 if k=="low" else 0.0),2 if k=="low" else 1.3,height)
			var v: Node3D
			if k in ["crate","cover"]:
				v = art.model("packing")
				kit.add_child(v)
				v.position = Vector3(x,y,0)
			else:
				v = art.model("levelboard")
				kit.add_child(v)
				if k=="panel":
					v.rotation.z = PI*.5
					v.scale = Vector3(1.25,1.3,1.59)
					v.position = Vector3(x-.18,y+2.5,0)
				else:
					v.scale = Vector3(.5,3.8,1.6)
					v.position = Vector3(x,y+2.4,0)
			if k=="cover": cover.append(x)
			prop_list.append({"key":key,"k":k,"v":v,"body":body,"x":x,"y":y})
			continue
		if k=="noise":
			kit.part(kit,Kit.GOLD,x,y+.053,0,3,.04,3.54)
			for j in 6: kit.part(kit,Kit.WOOD,x-1.3+j*.5,y+.089,0,.2,.05,3.54)
			continue
		if k=="curtain":
			art.drape(x,y,-7.56 if depth_at(x)>0 else -2.35)
			continue
		if k=="hay" and suburb:
			var bales := art.model("bales")
			kit.add_child(bales)
			bales.position = Vector3(x,y,-2.66)
			bales.rotation.y = -.13
			continue
		if k=="basket" and idx==2:
			var basket := art.model("cellar_hamper")
			kit.add_child(basket)
			basket.position = Vector3(x,y,-1.95)
			continue
		if k=="parked" and suburb:
			var wagon: Node3D = suburb.model("summit")
			kit.add_child(wagon)
			wagon.position = Vector3(x,y,-2.62)
			wagon.rotation.y = -1.32
			continue
		if k=="shed" and suburb: continue # Model in the exterior data.
		if idx<=1 and k in ["fridge","poster","boiler","basket","sofa"]:
			var props := {"sofa":"couch","fridge":"cooler","poster":"cellar_print","boiler":"cellar_heater","basket":"cellar_hamper"}
			var item := art.model(props[k])
			kit.add_child(item)
			item.position = Vector3(x,y+(1.25 if k=="poster" else 0.0),-7.66 if depth_at(x)>0 else -2.35)
			if k=="poster": item.rotation.z = .14
			continue
		kit.prop(k,x,y,-7.56 if depth_at(x)>0 else -1.9)
	if idx==3:
		chase = art.model("cellar_orb")
		kit.add_child(chase)
		chase.scale = Vector3.ONE*3
		chase.position = Vector3(-7,3,0)
	if idx==4:
		boss = Node3D.new()
		kit.add_child(boss)
		boss.position.x = d.boss_x
		var chief := AgentRedact.MODEL.instantiate() as Node3D
		chief.scale = Vector3.ONE*2.88
		boss.add_child(chief)
		var rig := CharacterRig.new()
		boss.add_child(rig)
		rig.setup(chief)
		rig.head_tilt.arm_weight = 1.0
		rig.head_tilt.arm_side_angle = deg_to_rad(13)
		rig.play("Idle_B")
		art.add_shadow(boss,1.32,.052)
		kit.part(boss,Kit.GOLD,-.19,1.49,.394,.153,.213,.042,"b",-.15)
		boss.rotation.y = -.78
	kit.bake()
	art.rolls(64)

func build_trails() -> void:
	# Divert a few existing rolls onto the optional platforms. IDs and level totals stay stable.
	var stride: float = (float(d.exit)-3)/d.foil
	for a in d.orbit.decks:
		var mid := roundi((a[0]-2)/stride)
		for j in [-1,0,1]:
			trails[mid+j] = Vector3(a[0],ground(a[0])+a[2]+.92,a[1])

	# Compact the trail into actual bundles. Preserve individual saved foil IDs.
	var i := 0
	while i<d.foil:
		var x := 2+stride*i
		var amount := 1
		var limit := 4 if d.has("crossing") and absf(x-d.crossing.x)<4 else 3
		if trails.has(i):
			while i+amount<d.foil and trails.get(i+amount)==trails[i]: amount += 1
		else:
			while amount<limit and i+amount<d.foil and not trails.has(i+amount) and ground(x+amount*stride)==ground(x):
				amount += 1
		bundles[i] = amount
		i += amount

func sync() -> void:
	Game.coins = foil
	Game.stars = proof
	Game.coins_changed.emit(foil,d.foil)
	Game.stars_changed.emit(proof,d.evidence)

func collect(key: String,notify := true) -> void:
	if collected.has(key): return
	collected[key] = true
	if key.begins_with("proof"): proof += 1
	if key.begins_with("foil"):
		foil += 1
		charge = mini(c.paranoia_max,charge+1)
	if key.begins_with("health"): Game.heal()
	if not notify: return
	Sfx.play(Sfx.COIN,-12,1.25 if key.begins_with("foil") else .82)
	sync()

func pickups() -> void:
	var stride: float = (float(d.exit)-3)/d.foil
	var start := maxi(0,floori(p.position.x/stride)-16)
	var used := 0
	for j in art.tokens.instance_count:
		var i := start+j
		if not bundles.has(i): continue
		var count: int = bundles[i]
		var first := i
		while first<i+count and collected.has("foil"+str(first)): first += 1
		if first>=i+count: continue
		var x := 2+stride*(i+(count-1)*.5)
		var pos := Vector3(x,surface_height(x)+.95+.19*sin(i*.88),art.route_z(d.orbit,x))
		if idx==2:
			# The foil describes a jump arc above the load instead of hiding it.
			for a in shelves:
				if a.kind!="ramp": continue
				var offset := absf(x-a.x-.8)
				if offset<3.6:
					pos.y += 1.64*(1.0-smoothstep(.15,3.6,offset))
		if trails.has(i): pos = trails[i]
		else:
			for item in d.items:
				if absf(x-item[1])<.94 and item[0] in ["crate","panel","cover","proof","recipe","health","file"]:
					if item[0]=="panel": pos.x = item[1]-1.12
					elif item[0] in ["crate","cover"]: pos.y += 1.44
					elif item.size()<3 or item[2]<1.7: pos.y += 1.12
					break
		# Keep the sightline readable as the camera passes over uncollected rolls.
		var to: Vector3 = pos-p.position
		var behind := to.dot(cam.basis.z)>.65 and absf(to.dot(cam.basis.x))<1.17
		if not behind:
			art.place_roll(used,pos,cam.rotation.y+.18*sin(elapsed*2+i*.34))
			used += 1
		if p.position.distance_to(pos-Vector3.UP*.65)<1.07:
			for n in range(first+1,i+count): collect("foil"+str(n),false)
			collect("foil"+str(first))
	art.tokens.visible_instance_count = used
	hidden = false
	for a in d.items:
		if idx==1 and a[0] in ["basket","curtain","sofa"] and absf(p.position.z+depth_at(a[1]))<1.65 and absf(p.position.x-a[1])<1.38 and Input.is_action_pressed("crouch"):
			hidden = true
			failed = true
	p.model.scale.z = .45 if hidden else 1.0
	for a in prop_list.duplicate():
		var dx := absf(p.position.x-a.x)
		if a.has("body"):
			if a.k=="panel":
				var past: bool = (a.x-p.position.x)*(a.x-cam.position.x)<0.0
				a.v.material_override = art.ghost if past and dx<11 else art.satin
			if a.k=="crate" and absf(p.position.z)<1.4 and dx<1.1 and (p.is_ground_pounding() or p.weapon_covers(a.v.position+Vector3.UP*.7)):
				a.body.queue_free()
				a.v.queue_free()
				prop_list.erase(a)
			continue
		if a.k=="cat" and suburb:
			# Keep the pickup center at chest height and its paws on the deck.
			a.v.position = Vector3(a.x-.42,a.y-.7,0)
			a.v.visible = a.v.position.distance_to(cam.position)>8 or p.position.y>a.y-2.0
		else:
			a.v.position.y = a.y+.12*sin(3*elapsed)
		a.v.rotation.y = .48*sin(elapsed*2)+(cam.rotation.y if a.k!="cat" else 0.0)
		if a.k=="file" and idx==0:
			var live: bool = not lit.is_empty() and lit.x==c.file_shelf
			a.v.visible = live
			if not live: continue
		if dx<.88 and absf(p.position.z-a.v.position.z)<1.05 and absf(p.position.y+.74-a.y)<1.1:
			collect(a.key)
			a.v.queue_free()
			prop_list.erase(a)

func context_action() -> bool:
	for a in prop_list:
		if a.k=="panel" and absf(p.position.z)<=c.range_m and absf(p.position.x-a.x)<=c.range_m:
			a.body.collision_layer = 0
			var tween := create_tween().set_parallel()
			tween.tween_property(a.v,"scale:y",.05,.26)
			tween.tween_property(a.v,"rotation:z",0.0,.28)
			tween.tween_property(a.v,"position:y",a.y+.052,.28)
			tween.tween_property(a.v,"position:z",-3.42,.28)
			prop_list.erase(a)
			Sfx.play(Sfx.COIN)
			return true
	for a in shelves:
		var dx := maxf(0,absf(a.x-p.position.x)-(4 if a.kind=="ramp" else 2))
		var dz := maxf(0,absf(p.position.z)-1.2)
		if a.y<p.position.y-1.0 or Vector3(dx,a.y-p.position.y-.75,dz).length()>c.range_m: continue
		if not lit.is_empty() and lit!=a: release_shelf()
		lit = a
		a.left = float(c.flat_s)
		a.back = 0.0
		a.v.rotation.z = 0
		a.body.collision_layer = 0 if a.kind=="shelf" else 1
		a.body.rotation.z = 0
		if a.kind=="spring" and dz<.25 and absf(p.position.x-a.x)<2.33 and absf(p.position.y-a.y)<.8:
			p.bounce(c.spring_velocity)
		Sfx.play(Sfx.SQUASH,-6)
		return true
	return false

func release_shelf() -> void:
	lit.left = 0.0
	lit.back = float(c.return_s)
	if lit.kind=="shelf": lit.body.collision_layer = 0
	lit = {}

func platforms(dt: float) -> void:
	for b in get_tree().get_nodes_in_group("home_ledge"):
		b.collision_layer = 1 if p.position.y>=b.position.y+.05 and p.velocity.y<=0 else 0
	for a in shelves:
		if a.left>0:
			a.left -= dt
			if a.left<=0: release_shelf()
		elif a.back>0 and a.kind!="spring":
			a.back = maxf(0,a.back-dt)
			a.v.rotation.z = lerpf(a.angle,0,a.back/c.return_s)
		if a.kind=="spring":
			a.v.material_override = art.active_satin if a.left>0 else art.satin
		if a.kind=="shelf":
			a.body.collision_layer = 1 if a.left>0 and p.position.y>=a.y-.07 and p.velocity.y<=0 else 0
		if a.kind=="ramp":
			a.body.rotation.z = a.v.rotation.z
			a.body.position.y = a.y-.12
			a.v.position.y = a.body.position.y+.12

func create_actor(k: String,x: float,span := 0.0, z := 0.0) -> void:
	if k=="ball":
		var delivery := preload("res://home/delivery.gd").new()
		delivery.setup(self,x)
		actors.append({"k":k,"x":x,"v":delivery.ball,"delivery":delivery})
		return
	if k=="agent":
		var guard := preload("res://home/club_agent.gd").new()
		guard.stage = self
		guard.undercover = d.get("book_club",false)
		guard.position = Vector3(x,ground(x)+.022,z)
		guard.rotation.y = PI*.5
		if span>0: guard.routine_distance = span
		var record := {"k":k,"x":x,"v":guard}
		actors.append(record)
		guard.awakened.connect(on_awakened.bind(guard))
		kit.add_child(guard)
		return
	var v := kit.prop(k,x,ground(x))
	if k=="mom":
		art.add_shadow(v,1.15,.077)
		v.add_child(art.field_of_view(c.vision,c.view_deg))
	actors.append({"k":k,"x":x,"span":span,"v":v,"t":0.0,"dir":-1.0,"fall":false})

func on_awakened(guard: Node3D) -> void:
	for a in actors:
		if a.v==guard:
			actors.erase(a)
			charge = mini(c.paranoia_max,charge+12)
			return

func wake(a: Dictionary) -> void:
	if a.k=="agent": a.v.hit_by_weapon(p.global_position)

func shoot(origin: Vector3,vel: Vector3,gravity: float) -> void:
	var v := kit.prop("box" if gravity else "health",origin.x,origin.y)
	v.scale *= .72
	shots.append({"v":v,"vel":vel,"g":gravity,"life":3.0})

func enemies(dt: float) -> void:
	spotted = false
	for a in actors.duplicate():
		if a.k=="ball":
			a.delivery.tick(self,dt)
			continue
		var v: Node3D = a.v
		if a.k=="agent":
			var active: bool = absf(v.position.x-p.position.x)<c.guard_radius
			v.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
			v.visible = active
			continue
		if absf(v.position.x-p.position.x)>22: continue
		var dx := p.position.x-v.position.x
		var dy := p.position.y-v.position.y
		var dz := absf(p.position.z-v.position.z)
		var k: String = a.k
		a.t += dt
		if k=="drop":
			if not a.fall:
				v.position.y = ground(a.x)+6
				if absf(dx)>3 or dz>1.3: a.t = 0.0
				v.rotation.z = .13*sin(a.t*25)
				if a.t>=c.drop_warn: a.fall = true
			else:
				v.position.y -= dt*10
				if dz<1 and absf(dx)<.93 and absf(dy)<1.3: p.take_damage(v.position)
				if v.position.y<=ground(a.x): a.fall = false; a.t = 0.0
			continue
		if k=="mom":
			for tile in d.items:
				if tile[0]=="noise" and absf(tile[1]-p.position.x)<1.5 and absf(dx)<10 and absf(p.velocity.x)>c.move:
					a.dir = signf(dx)
			v.rotation.y = a.dir*.65
			v.get_child(-1).rotation.y = -v.rotation.y+(PI if a.dir<0 else 0)
			var offset := Vector2(dx,Vector2(dy-1,dz).length())
			if dx*a.dir>0 and offset.length()<c.vision and offset.y<absf(dx)*tan(deg_to_rad(c.view_deg/2)) and not hidden:
				spotted = true
			if (v.position.x-a.x)*a.dir>a.span: a.dir *= -1
			v.position.x += a.dir*c.patrol_speed*dt
			v.position.y = ground(v.position.x)
	alarm = alarm+dt if spotted else 0.0
	if alarm>=c.spot_s: retry(false)
	for b in shots.duplicate():
		b.life -= dt
		b.vel.y -= b.g*dt
		b.v.position += b.vel*dt
		b.v.rotation.z += dt*5
		if b.v.position.distance_to(p.position+Vector3.UP*.75)<.88:
			p.take_damage(b.v.position)
			b.life = 0.0
		if b.life<=0 or b.v.position.y<ground(b.v.position.x):
			b.v.queue_free()
			shots.erase(b)

func summon() -> void:
	if phase==2:
		for i in int(c.agent_count): create_actor("agent",60.0+i*6)

func begin_phase() -> void:
	hp = int(c.phase_hp)
	boss_clock = 1
	attack = "ready"
	vulnerability = 0
	alternate = false
	summon()

func fight(dt: float) -> void:
	if phase>=3 or cp==0: return
	boss_clock -= dt
	flash = maxf(0,flash-dt)
	var dx := p.position.x-boss.position.x
	if vulnerability>0:
		vulnerability -= dt
		boss.rotation.z = .12*sin(elapsed*12)
		var stomp := absf(dx)<1.25 and p.position.y>2.05 and p.position.y<3.36 and p.velocity.y<0
		if (phase!=2 or actors.all(func(a):return a.k!="agent" or a.x<50)) and (p.weapon_covers(boss.position+Vector3.UP) or stomp):
			hp -= 1
			Sfx.play(Sfx.ENEMY_DEFEAT)
			if stomp: p.stomp_bounce()
			vulnerability = 0
			boss_clock = .9
			if hp==0:
				phase += 1
				if phase==3:
					create_tween().tween_property(boss,"position:x",d.exit+11,1.1)
					if not failed: collect("file")
					finish()
				else:
					begin_phase()
					checkpoint()
		return
	boss.rotation.z = 0
	if absf(dx)<1.14 and p.position.y<2.6: p.take_damage(boss.position)
	if boss_clock>0: return
	match attack:
		"ready":
			if phase==1 or (phase==2 and alternate):
				attack = "flash"
				boss_clock = c.flash_warn
				kit.part(boss,Kit.GOLD,0,1.77,.8,.69,.52,.45)
			else:
				attack = "throw"
				boxes = int(c.volley)
				boss_clock = c.box_warn
				kit.part(boss,Kit.EDGE,0,3.05,.1,1,1,.95)
			alternate = not alternate
		"throw":
			shoot(boss.position+Vector3.UP*3.6,Vector3(dx,4,0),14)
			boxes -= 1
			boss_clock = c.box_interval
			if boxes>0: return
			boss.get_child(-1).queue_free()
			if phase!=2: vulnerability = c.rest_s
			attack = "ready"
		"flash":
			flash = .25
			boss.get_child(-1).queue_free()
			var protected := cover.any(func(x):return absf(x-p.position.x)<2.5 and x>p.position.x and p.position.y<1.0)
			if not protected and -p.model.global_basis.z.x*dx<0:
				p.reversed = c.flash_s
			vulnerability = c.flash_s
			attack = "ready"

func checkpoint() -> void:
	if practice:
		welcome()
		return
	Home.save.set_value(d.id,"run",{"cp":cp,"phase":phase,"got":collected.duplicate(),"charge":charge,"failed":failed,"elapsed":elapsed})
	Home.flush()
	welcome()

func retry(death: bool) -> void:
	if stopped: return
	stopped = true
	if death:
		if idx==4: failed = true
		if idx==3 and cp<2: failed = true
		if not practice: Home.ban()
	if not practice and not Home.can_attempt():
		Game.go_to_menu()
		return
	if idx==4 and cp>0:
		for a in actors.duplicate():
			if a.x>50:
				a.v.queue_free()
				actors.erase(a)
		if attack in ["flash","throw"]: boss.get_child(-1).queue_free()
		begin_phase()
	for b in shots: b.v.queue_free()
	shots.clear()
	if idx==2:
		if not lit.is_empty(): release_shelf()
		for a in actors:
			if a.k=="ball": a.delivery.reset()
	for actor in actors:
		if actor.k=="agent": actor.v.restart_patrol()
	p.spawn_point = spawn()
	p.respawn()
	p._invincible = c.invulnerable
	p._hurt_lock = .22
	p.reversed = 0
	if death: Game.heal(c.health)
	orbit.reset()
	alarm = 0
	if idx==3:
		if cp<2: drive.start(cp)
		elif cp==2: chase.position.x = -7
	if death and Home.bypassing(): Game.show_message(tr("Checkpoint"),1.2)
	elif death:
		Game.show_message(tr("User banned")+"  ·  Tim_"+str(Home.save.get_value("profile","bans",0)+1),1.2)
	else: Game.show_message(tr("Back to bed!"),1.2)
	if idx!=3 or cp>=2: follow(1)
	stopped = false

func finish() -> void:
	if stopped: return
	stopped = true
	if not failed and idx in [1,2]: collect("file")
	var save := Home.save
	save.set_value(d.id,"done",true)
	save.set_value(d.id,"time",minf(elapsed,save.get_value(d.id,"time",INF)))
	var permanent: Dictionary = save.get_value(d.id,"items",{})
	permanent.merge(collected)
	save.set_value(d.id,"items",permanent)
	save.set_value("profile","foil",save.get_value("profile","foil",0)+foil)
	save.set_value("profile","next",maxi(idx+1,save.get_value("profile","next",0)))
	if save.has_section_key(d.id,"run"): save.erase_section_key(d.id,"run")
	Home.flush()
	Home.selected = mini(4,idx+1)
	Game.completed = true
	p.set_physics_process(false)
	hud._complete()
	await get_tree().create_timer(2.2).timeout
	Game.go_to_menu()

func depth_at(x: float) -> float:
	return orbit.depth(x)

func orbit_drag(delta: Vector2) -> void:
	if not stopped and p and p.visible and orbit.weight(p.position.x)>0:
		orbit.drag(delta,get_viewport().get_visible_rect().size.y)

func follow(dt: float) -> void:
	var x := p.position.x
	var aim := Vector3(x+2,p.position.y+1.6,0)
	var arena := idx==4 and cp>0
	if arena: aim = Vector3(62,2,0)
	var pos := aim+Vector3(0,2.4 if arena else 2.0,18.0 if arena else 15.5)
	var pitch := .13
	if idx==0:
		# Frame the board and CRT at spawn, ease back to the regular run camera.
		var opening := 1.0-smoothstep(1.0,8.0,x)
		pos += Vector3(-2.3,.19,-2.62)*opening
	if idx==2:
		pitch = .21
		var floor_y := surface_height(x)
		pos = Vector3(x+2,floor_y+1.85+maxf(0,p.position.y-floor_y-1.4)*.68,0)+Vector3(0,sin(pitch),cos(pitch))*15.7
	# In profile, keep the eye on Tim's side of tall risers.
	if not arena:
		for step in d.steps:
			var ahead: float = step[0]-x
			if ahead<=0 or ahead>=4: continue
			var high := smoothstep(.7,1.9,step[1]-p.position.y)
			pos.x -= 2.45*high*(1.0-smoothstep(0,4,ahead))
			break
	art.mark_landing(p.position,surface_height(x),d.ledges,d.orbit.decks,ground)
	orbit.follow(self,dt,pos,pitch)

func _input(e: InputEvent) -> void:
	if stopped: return
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_RIGHT:
		orbit_drag(e.relative)
	elif e is InputEventScreenTouch:
		if e.pressed:
			# Ignore thumbstick and button drags for the on-foot slide gesture.
			if (idx==3 and cp<2) or (e.position.x>=get_viewport().get_visible_rect().size.x*.45 and e.position.y<get_viewport().get_visible_rect().size.y*.51):
				down_at[e.index] = e.position
			if hud and Rect2(0,0,188,82).has_point((e.position-hud.edge)/hud.k) and charge>=c.paranoia_max: chain = c.chain_s
			elif chain>0: connect_dots()
		else: down_at.erase(e.index)
	elif e is InputEventScreenDrag and down_at.has(e.index):
		var diff: Vector2 = e.position-down_at[e.index]
		if diff.length()<c.swipe: return
		if idx==3 and cp<2:
			if absf(diff.x)>absf(diff.y): drive.change(signi(int(diff.x)))
		elif diff.y>absf(diff.x) and orbit.weight(p.position.x)<=0:
			Input.action_press("crouch")
			p.swiping = true
		down_at.erase(e.index)
	elif e is InputEventKey and e.pressed and not e.echo and (e.keycode==KEY_P or (e.keycode==KEY_E and orbit.weight(p.position.x)<=0)) and charge>=c.paranoia_max:
		connect_dots()

func connect_dots() -> void:
	for a in actors.duplicate():
		if a.k=="agent" and p.position.distance_to(a.v.position)<9: wake(a)
	charge = 0
	chain = 0

func _physics_process(dt: float) -> void:
	if stopped: return
	elapsed += dt
	tip_time = maxf(0,tip_time-dt)
	if idx==3 and cp<2:
		drive.tick(dt)
		return
	if neighborhood and neighborhood.tick(p.position,elapsed) and p._invincible<=0:
		retry(true)
		return
	var x := p.position.x
	if idx==0 and cp==0:
		if intro_step<2 and x>=17:
			intro_step = 2
			Game.show_message(tr(d.tips[0])+("  ⚡" if Game.touch_mode else "  [F / J]"),3.7)
		elif intro_step==0 and x>=5:
			intro_step = 1
			Game.show_message(tr(d.air_tip),2.6)
	if cp<d.cp.size() and x>=d.cp[cp]:
		cp += 1
		if idx==4: begin_phase()
		checkpoint()
	if cp>0:
		p.position.x = maxf(p.position.x,spawn().x-1.1)
	platforms(dt)
	pickups()
	chain = maxf(0,chain-dt)
	enemies(dt*.18 if chain>0 else dt)
	if idx==4: fight(dt)
	if stopped: return
	if idx==3 and cp==2:
		if x>3 or chase.position.x> -7: chase.position.x += c.ball_speed*dt
		chase.position.y = ground(chase.position.x)+3
		chase.rotation.z -= dt*2
		if x-chase.position.x<2.9: retry(true)
	if idx==3 and cp>=3: chase.hide()
	if idx==2 and actors.any(func(a):return a.k=="agent" and a.x>=d.forecourt[0]):
		p.position.x = minf(p.position.x,d.exit-5.0)
	if idx!=4 and x>=d.exit and p.position.x>=d.exit: finish()
