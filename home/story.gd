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
var attic
var cover: Array[float] = []
var lit := {}
var hidden := false
var shelters: Array[Dictionary] = []
var move_to_leave := false
var exploration := preload("res://home/exploration.gd").new()
var markers := preload("res://home/waypoints.gd").new()
var phase := 0
var hp := 0
var vulnerability := 0.0
var attack := ""
var boss
var chase: Node3D
var drive
var neighborhood
var down_at := {}
var chain := 0.0
var flash := 0.0
var tip_time := 0.0
var intro_step := 0
var lessons := {}

var finish_layer: CanvasLayer
var ambient_pass: MeshInstance3D

func install_finish() -> void:
	finish_layer = CanvasLayer.new()
	finish_layer.layer = -1
	var panel := ColorRect.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var grade := ShaderMaterial.new()
	grade.shader = preload("res://home/porcelain.gdshader")
	grade.set_shader_parameter("tint",Vector3(1.016,1.,.993) if idx<2 else Vector3(1.02,1.013,.993))
	panel.material = grade
	add_child(finish_layer)
	finish_layer.add_child(panel)
	finish_layer.visible = not art.mobile
	ambient_pass = MeshInstance3D.new()
	ambient_pass.name = "ContactShade"
	var screen := QuadMesh.new()
	screen.size = Vector2(2,2)
	var corners := ShaderMaterial.new()
	corners.shader = preload("res://home/contact_shade.gdshader")
	corners.render_priority = -100
	screen.material = corners
	ambient_pass.mesh = screen
	ambient_pass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ambient_pass.position.z = -1.
	cam.add_child(ambient_pass)
	ambient_pass.visible = not art.mobile

func _ready() -> void:
	var lab := scene_file_path==Home.LAB_SCENE
	idx = Home.selected+(5 if lab else 0)
	practice = Home.bypassing() if lab else idx==3 and Home.practice_drive
	Home.practice_drive = false
	d = Home.LAB.levels[Home.selected] if lab else Home.WORLD.levels[idx]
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
	if not lab:
		install_finish()
		sun.shadow_blur = 2.4
		sun.shadow_normal_bias = 1.08
		sun.shadow_opacity = .64
		if idx<2:
			env.ambient_light_color = Color("ffe6dd")
			env.ambient_light_energy = .66
			env.fog_light_color = Color("dfab90")
			env.fog_depth_begin = 20
			env.fog_depth_end = 81
			env.fog_density = .72
			sun.rotation_degrees = Vector3(-49,-32,0)
			sun.light_energy = .74
			sun.light_color = Color("ffe3bc")
			if idx==0:
				sun.rotation_degrees = Vector3(-54,158,0)
				sun.light_energy = .84
				sun.light_color = Color("ffe1b4")
				sun.shadow_opacity = .49
				sun.shadow_blur = 3.2
				env.ambient_light_color = Color("ffede0")
				env.ambient_light_energy = .61
		else:
			env.ambient_light_energy = .61
			env.ambient_light_color = Color("e4e6ff")
			sun.light_color = Color("ffecd3")
			sun.light_energy = 1.02
			sun.rotation_degrees = Vector3(-46,-33,0)
	Home.graphics_changed.connect(apply_graphics)
	sun.shadow_enabled = not art.mobile
	cam.environment = env
	cam.fov = 43
	cam.near = .24
	cam.far = c.view.far
	add_child(cam)
	build()
	add_child(exploration)
	if lab: exploration.add_child(exploration.room)
	else: exploration.setup(self)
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
	if finish_layer:
		finish_layer.visible = not art.mobile
		ambient_pass.visible = not art.mobile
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
			var z: float = d.get("pad_z",{}).get(str(int(l)),0.0)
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
				visual.position = Vector3(x,y,z)
			var angle: float = atan(.25) if kind=="ramp" else deg_to_rad(c.tilt)
			visual.rotation.z = angle if kind!="spring" else 0
			var width := 8.24 if kind=="ramp" else 3.97
			var height := .24 if kind=="ramp" else (.30 if kind=="spring" else .33)
			var body := kit.solid(x,y,width,height)
			var shape := body.get_child(0) as CollisionShape3D
			if kind!="ramp": (shape.shape as BoxShape3D).size.z = 2.37
			# Rotate around the visible top surface, keeping the shape underneath.
			body.position = visual.position
			shape.position.y = -height*.5
			body.rotation.z = visual.rotation.z
			if kind=="spring": spring_lip(x,y,z)
			shelves.append({"kind":kind,"x":x,"y":y,"z":z,"v":visual,"body":body,"angle":angle,"left":0.0,"back":0.0})
	for a in d.ledges:
		var body := kit.solid(a[0],a[1],a[2],.275,true)
		body.position.z = a[3] if a.size()>3 else 0
		(body.get_child(0).shape as BoxShape3D).size.z = 2.4
		art.add_deck(a[0],a[1],body.position.z,a[2],ground(a[0]))
	add_child(markers)
	markers.setup(self)
	for a in d.items:
		var k: String = a[0]
		var x := float(a[1])
		var y := ground(x)
		var key := k+str(int(x))
		# Preserve the IDs of evidence moved to the new side routes.
		if k=="proof":
			if idx==0 and x==95: key="proof93"
			if idx==2 and x==92: key="proof90"
		var extra := float(a[2]) if a.size()>2 else 0.0
		if k in ["agent","ball","drop"]:
			if k=="drop": create_actor(k,x,a[3],extra)
			else: create_actor(k,x,extra,a[3] if a.size()>3 else 0.0)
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
			var offset: float = a[3] if a.size()>3 else 0
			var height := 3.25 if k=="panel" else (.89 if k=="low" else 1.3)
			var body := kit.solid(x,y+height+(1.09 if k=="low" else 0.0),2.06 if k=="low" else (.38 if k=="panel" else 1.3),height)
			body.position.z = offset
			var v := art.model("divider" if k=="panel" else "ottoman" if k=="low" else "packing")
			kit.add_child(v)
			v.position = Vector3(x,y,offset)
			if k=="panel": v.rotation.y = PI*.5
			if k=="low":
				for side in [-1,1]:
					var leg := kit.solid(x,y+1.09,2.0,1.09)
					leg.position.z = offset+side*1.64
					leg.get_child(0).shape.size.z = .29
			elif k=="crate": body.get_child(0).shape.size.z=1.3
			if k=="cover": cover.append(x)
			prop_list.append({"key":key,"k":k,"v":v,"body":body,"x":x,"y":y,"z":offset})
			continue
		if k=="noise":
			kit.part(kit,Kit.GOLD,x,y+.053,0,3,.04,3.54)
			for j in 6: kit.part(kit,Kit.WOOD,x-1.3+j*.5,y+.089,0,.2,.05,3.54)
			continue
		if k=="curtain":
			var frame := art.model("pelmet")
			kit.add_child(frame)
			frame.position = Vector3(x,y,a[3])
			var leaves: Array[Node3D] = []
			for side in [-1,1]:
				var leaf := art.model("velvet")
				frame.add_child(leaf)
				leaf.position.x=side*1.36
				leaf.scale.x=-side
				leaves.append(leaf)
			shelters.append({"pos":frame.position,"leaves":leaves})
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
			var wagon: Node3D = suburb.model("toon_summit")
			kit.add_child(wagon)
			wagon.position = Vector3(x,y,-2.62)
			wagon.rotation.y = -1.32
			continue
		if k=="shed" and suburb: continue # Model in the exterior data.
		if idx<=1 and k in ["fridge","poster","boiler","basket","sofa"]:
			var props := {"sofa":"couch","fridge":"cooler","poster":"cellar_print","boiler":"cellar_heater","basket":"cellar_hamper"}
			var item := art.model(props[k])
			kit.add_child(item)
			var offset: float = a[3] if a.size()>3 else (-7.66 if depth_at(x)>0 else -2.35)
			item.position = Vector3(x,y+(1.25 if k=="poster" else 0.0),offset)
			if idx==1 and k in ["basket","sofa"]: shelters.append({"pos":item.position,"leaves":[]})
			if k=="poster": item.rotation.z = .14
			continue
		kit.prop(k,x,y,-7.56 if depth_at(x)>0 else -1.9)
	if idx==3:
		chase = art.model("cellar_orb")
		kit.add_child(chase)
		chase.scale = Vector3.ONE*3
		chase.position = Vector3(-7,3,0)
	if idx==4:
		boss = preload("res://home/bowles.gd").new()
		kit.add_child(boss)
		boss.setup(self)
	kit.bake()
	art.rolls(64)

func spring_lip(x: float, y: float, z: float) -> void:
	# A solid approach bevel lets a walking player mount the full-width pad.
	var rise: float = c.spring_height
	var run := .82
	var length := Vector2(run,rise).length()
	var angle := atan2(rise,run)
	var at := Vector3(x-1.984-run*.5,y-rise*.5,z)
	var lip := art.model("landing")
	kit.add_child(lip)
	lip.scale = Vector3(length/3,.48,.96)
	lip.rotation.z = angle
	lip.position = at
	var body := kit.solid(at.x,at.y,length,.13)
	body.rotation.z = angle
	body.position = at
	var shape := body.get_child(0) as CollisionShape3D
	shape.position.y = -.065
	(shape.shape as BoxShape3D).size.z = 2.29

func build_trails() -> void:
	# Foil stays on the main path. Off-route landings award gold.
	var stride: float = (float(d.exit)-3)/d.foil
	var reserved := {}
	if d.has("cartons"):
		attic = preload("res://home/attic.gd").new()
		add_child(attic)
		attic.setup(self,stride)
		reserved = attic.reserved

	# Compact the trail into actual bundles. Preserve individual saved foil IDs.
	var i := 0
	while i<d.foil:
		if reserved.has(i):
			i += 1
			continue
		var x := 2+stride*i
		var amount := 1
		var limit := 4 if d.has("crossing") and absf(x-d.crossing.x)<4 else 3
		if trails.has(i):
			while i+amount<d.foil and trails.get(i+amount)==trails[i]: amount += 1
		else:
			while amount<limit and i+amount<d.foil and not reserved.has(i+amount) and not trails.has(i+amount) and ground(x+amount*stride)==ground(x):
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
				if absf(x-item[1])<.94 and (item.size()<4 or absf(item[3]-pos.z)<1.9) and item[0] in ["crate","panel","cover","proof","recipe","health","file"]:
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
	for a in prop_list.duplicate():
		var dx := absf(p.position.x-a.x)
		if a.has("body"):
			if a.k=="panel":
				var past: bool = (a.x-p.position.x)*(a.x-cam.position.x)<0.0
				a.v.material_override = art.ghost if past and dx<11 else art.satin
			if a.k=="crate" and absf(p.position.z-a.z)<1.4 and dx<1.1 and (p.is_ground_pounding() or p.weapon_covers(a.v.position+Vector3.UP*.7)):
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

func nearby_shelter() -> Dictionary:
	if not p.is_on_floor() or p._rolling: return {}
	for spot in shelters:
		if p.position.distance_to(spot.pos)<c.hide_radius: return spot
	return {}

func leave_cover() -> void:
	hidden = false
	move_to_leave = false
	p.model.show()
	p.cover_grace = c.conceal_s

func update_interactions(dt: float) -> void:
	var nearby := nearby_shelter()
	for spot in shelters:
		var open: bool = not hidden and nearby==spot
		for leaf in spot.leaves:
			var width := move_toward(absf(leaf.scale.x),.43 if open else 1.0,dt/c.conceal_s)
			leaf.scale.x = -signf(leaf.position.x)*width
	if hidden:
		exploration.hint = tr("Action or move · Leave cover")
		return
	if not exploration.hint.is_empty(): return
	var hint := ""
	if not nearby.is_empty():
		hint = tr("Action · Hide from the agent")
	for a in prop_list:
		if not hint.is_empty() or not a.has("body"): continue
		var distance := Vector2(p.position.x-a.x,p.position.z-a.z).length()
		if absf(p.position.y-a.y)>1.4: continue
		if a.k=="panel" and distance<c.range_m: hint=tr("Action · Fold the screen away")
		if a.k=="low" and distance<c.range_m+1.2:
			hint=tr("Hold Roll to pass under the bench. Release to jump.")
	if hint.is_empty():
		for a in shelves:
			if a.kind=="ramp" or a.left>0: continue
			if absf(p.position.x-a.x)>4.4 or absf(p.position.z-a.z)>3.4: continue
			if a.kind=="spring" and absf(p.position.y-a.y)<1.1:
				hint=tr("Action · Launch") if on_pad(a) else tr("Step onto the arrow pad")
			elif a.kind=="shelf" and absf(p.position.y-a.y)<2.6:
				hint=tr("Action · Level the shelf, then jump")
	if not hint.is_empty() and not Game.touch_mode and Input.get_connected_joypads().is_empty():
		if hint==tr("Hold Roll to pass under the bench. Release to jump."): hint+="  [Ctrl / C]"
		elif hint!=tr("Step onto the arrow pad"): hint+="  [F / J]"
	exploration.hint = hint

func on_pad(a: Dictionary) -> bool:
	return absf(p.position.z-a.z)<1.43 and absf(p.position.x-a.x)<2.22 and absf(p.position.y-a.y)<.79

func context_action() -> bool:
	if hidden:
		leave_cover()
		return true
	if exploration.interact(): return true
	var spot := nearby_shelter()
	if not spot.is_empty():
		hidden=true
		failed=true
		move_to_leave = false
		p.velocity=Vector3.ZERO
		p.model.hide()
		art.foot_shadow.hide()
		Sfx.play(Sfx.CLICK)
		return true
	for a in prop_list:
		if a.k=="panel" and absf(p.position.y-a.y)<1.4 and Vector2(p.position.x-a.x,p.position.z-a.z).length()<c.range_m:
			a.body.collision_layer = 0
			var tween := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tween.tween_property(a.v,"scale:x",.08,c.open_s)
			tween.tween_property(a.v,"position:z",a.z-1.74,c.open_s)
			tween.chain().tween_callback(a.v.queue_free)
			prop_list.erase(a)
			Sfx.play(Sfx.COIN)
			return true
	for a in shelves:
		var dx := maxf(0,absf(a.x-p.position.x)-(4 if a.kind=="ramp" else 2))
		var dz := maxf(0,absf(p.position.z-a.z)-1.2)
		if a.kind=="spring":
			if not on_pad(a): continue
			p.bounce(c.spring_velocity)
			var pulse := create_tween()
			pulse.tween_property(a.v,"scale:y",.54,.065)
			pulse.tween_property(a.v,"scale:y",1.0,.22).set_trans(Tween.TRANS_BACK)
			Sfx.play(Sfx.SQUASH,-6)
			return true
		if a.y<p.position.y-1.0 or Vector3(dx,a.y-p.position.y-.75,dz).length()>c.range_m: continue
		if not lit.is_empty() and lit!=a: release_shelf()
		lit = a
		a.left = float(c.flat_s)
		a.back = 0.0
		a.v.rotation.z = 0
		a.body.rotation.z = 0
		Sfx.play(Sfx.SQUASH,-6)
		return true
	return false

func release_shelf() -> void:
	lit.left = 0.0
	lit.back = float(c.return_s)
	lit = {}

func platforms(dt: float) -> void:
	for a in shelves:
		if a.left>0:
			a.left -= dt
			if a.left<=0: release_shelf()
		elif a.back>0 and a.kind!="spring":
			a.back = maxf(0,a.back-dt)
			a.v.rotation.z = lerpf(a.angle,0,a.back/c.return_s)
		if a.kind=="spring":
			a.v.material_override = art.active_satin if a.left>0 else art.satin
		a.body.rotation.z = a.v.rotation.z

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
	if k=="drop":
		var crate := art.model("packing")
		kit.add_child(crate)
		crate.position = Vector3(x,ground(x)+c.drop_height,z)
		var ring := MeshInstance3D.new()
		var rim := TorusMesh.new()
		rim.inner_radius = .91
		rim.outer_radius = 1.03
		rim.rings = 28
		rim.ring_segments = 5
		ring.mesh = rim
		var color := StandardMaterial3D.new()
		color.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		color.albedo_color = Color("ff5348")
		ring.material_override = color
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		kit.add_child(ring)
		ring.position = Vector3(x,ground(x)+.127,z)
		color.albedo_color = Color("ffc13a")
		actors.append({"k":k,"x":x,"v":crate,"ring":ring,"t":0.0,"fall":false,"warning":span})

func on_awakened(guard: Node3D) -> void:
	for a in actors:
		if a.v==guard:
			actors.erase(a)
			charge = mini(c.paranoia_max,charge+12)
			return

func wake(a: Dictionary) -> void:
	if a.k=="agent": a.v.hit_by_weapon(p.global_position)

func enemies(dt: float) -> void:
	if d.has("guest_routes"): creaks()
	for a in actors.duplicate():
		if a.k=="ball":
			a.delivery.tick(self,dt)
			continue
		var v: Node3D = a.v
		if idx==0 and not lessons.has(a.k) and a.x>=p.position.x and a.x-p.position.x<c.lesson_distance:
			lessons[a.k] = true
			var tip := tr("Jump on the agent or use Action to swing.") if a.k=="agent" else tr("Grab the gold. Leave the red ring before the box drops.")
			Game.show_message(tip,c.lesson_s)
		if a.k=="agent":
			var active: bool = absf(v.position.x-p.position.x)<c.guard_radius
			v.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
			v.visible = active
			continue
		if a.k=="drop": falling_box(a,dt)

func falling_box(a: Dictionary,dt: float) -> void:
	var v: Node3D = a.v
	var delta := p.position-v.position
	var floor_y := ground(a.x)
	if a.t<0:
		a.t = minf(0,a.t+dt)
		if a.t==0: v.show()
		return
	if not a.fall:
		if a.t==0:
			if absf(delta.x)>c.drop_trigger or absf(delta.z)>1.30: return
			a.ring.material_override.albedo_color = Color("ff3349")
		a.t += dt
		var progress: float = minf(1,a.t/a.warning)
		a.ring.scale = Vector3.ONE*(1+.115*sin(progress*24))
		v.rotation.z = .14*sin(progress*24)
		v.position.y = floor_y+c.drop_height-progress*.89
		if a.t>=a.warning: a.fall = true
		return
	v.position.y -= dt*c.drop_speed
	if absf(delta.z)<1 and absf(delta.x)<.93 and absf(delta.y)<1.3: p.take_damage(v.position)
	if v.position.y<=floor_y:
		a.ring.material_override.albedo_color = Color("ffc13a")
		a.ring.scale = Vector3.ONE
		v.hide()
		v.position.y = floor_y+c.drop_height
		v.rotation.z = 0
		a.fall = false
		a.t = -c.drop_rest

func creaks() -> void:
	if hidden or absf(p.velocity.x)<=c.move or not p.is_on_floor() or absf(p.position.z)>1.77: return
	for tile in d.items:
		if tile[0]!="noise" or absf(tile[1]-p.position.x)>1.5: continue
		var distance: float = c.noise_range
		var nearest
		for a in actors:
			if a.k!="agent": continue
			var gap: float = a.v.position.distance_to(p.position)
			if gap<distance:
				distance = gap
				nearest = a.v
		if nearest: nearest.hear(p.position)
		return

func begin_phase() -> void:
	boss.begin()

func fight(dt: float) -> void:
	if phase<3 and cp>0 and p.position.x>=d.cp[0]-1: boss.tick(dt)

func boss_hit() -> void:
	hp -= 1
	Sfx.play(Sfx.ENEMY_DEFEAT)
	if hp>0: return
	phase += 1
	if phase==3:
		create_tween().tween_property(boss,"position:x",d.exit+11,1.1)
		if not failed: collect("file")
		finish()
	else:
		boss.begin(true)
		checkpoint()

func checkpoint() -> void:
	markers.raise_flag(cp)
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
	if idx==4 and cp>0: begin_phase()
	if hidden: leave_cover()
	if attic: attic.reset()
	if idx==2:
		if not lit.is_empty(): release_shelf()
		for a in actors:
			if a.k=="ball": a.delivery.reset()
	for actor in actors:
		if actor.k=="agent": actor.v.restart_patrol()
		if actor.k=="drop":
			actor.t = 0.0
			actor.fall = false
			actor.v.position.y = ground(actor.x)+c.drop_height
			actor.v.rotation.z = 0
			actor.v.show()
			actor.ring.material_override.albedo_color = Color("ffc13a")
	p.spawn_point = spawn()
	p.respawn()
	p._invincible = c.invulnerable
	p._hurt_lock = .22
	p.reversed = 0
	if death: Game.heal(c.health)
	orbit.reset()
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
	var progress := "lab_next" if idx>=5 else "next"
	var next := (idx%5)+1
	save.set_value("profile",progress,maxi(next,save.get_value("profile",progress,0)))
	Home.chapter = 1 if idx>=4 else 0
	save.set_value("profile","chapter",Home.chapter)
	if save.has_section_key(d.id,"run"): save.erase_section_key(d.id,"run")
	Home.flush()
	Home.selected = 0 if idx==4 else mini(4,next)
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
	if exploration.inside:
		exploration.frame_duct()
		return
	var x := p.position.x
	var aim := Vector3(x+2,p.position.y+1.6,0)
	var arena: bool = idx==4 and cp>0 and x>=d.cp[0]-1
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
	exploration.tick()
	if exploration.inside or exploration.switching: return
	update_interactions(dt)
	if neighborhood and neighborhood.tick(p.position,elapsed) and p._invincible<=0:
		retry(true)
		return
	var x := p.position.x
	if idx==0 and cp==0:
		if intro_step<2 and exploration.taught and x>=22:
			intro_step = 2
			Game.show_message(tr(d.tips[0])+("  ⚡" if Game.touch_mode else "  [F / J]"),3.7)
		elif intro_step==0 and x>=5:
			intro_step = 1
			Game.show_message(tr(d.air_tip),2.6)
	if cp<d.cp.size() and x>=d.cp[cp]:
		cp += 1
		if idx==4: begin_phase()
		checkpoint()
	platforms(dt)
	pickups()
	if attic: attic.tick(dt)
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
	if idx!=4 and x>=d.exit and p.position.x>=d.exit and markers.through(p.position): finish()
