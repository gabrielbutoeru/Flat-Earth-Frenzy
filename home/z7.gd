extends "res://home/story.gd"
## Short Z-7 routes share Tim, the board, camera, HUD and checkpoint format.
var cfg: Dictionary = Home.LAB.settings
var clarity := 1.0
var lens := false
var cooldown := 0.
var window := 0.
var fixtures := {}
var belts: Array[Dictionary] = []
var fans: Array[Dictionary] = []
var bridges: Array[Node3D] = []
var scientists: Array[Dictionary] = []
var tubes: Array[Dictionary] = []
var gates: Array[Dictionary] = []
var loot: Array[Dictionary] = []
var trail: Array[Transform3D] = []
var replica: CharacterRig
var copy: Node3D
var core: Node3D
var wave: Node3D
var tail: Node3D
var fists: Array[Node3D] = []
var aim_time := 0.
var timer := 0.
var punches := 0
var wave_radius := 0.
var centre := Vector3.ZERO
var lab_finish := ShaderMaterial.new()
var foot_path := false
var fan_touched := false
var clone_hit := false
var missed := false
var finishes: Array[ShaderMaterial] = []
var shade_points: Array[Transform3D] = []
var moving_shades := {}

func _ready() -> void:
	super()
	if stopped: return
	cam.environment.fog_light_color = Color(["85aec3","497292","588e88","775080","355372"][idx-5])
	sun.light_color = Color("ffe6bc" if idx==5 else "fff2e4")
	sun.light_energy = 1.01
	sun.rotation_degrees = Vector3(-51,-32,0)
	cam.environment.ambient_light_color = Color("ffe3d2" if idx==5 else "d3deff")
	cam.environment.ambient_light_energy = .66
	if idx==5: cam.environment.fog_light_color = Color("edca99")
	cam.environment.fog_depth_begin = 16.
	cam.environment.fog_depth_end = 56.
	p.wall_jump_velocity = cfg.wall_speed
	p.wall_jump_push = cfg.wall_speed
	p.wall_slide_speed = c.run*cfg.slide
	orbit.shown_tip = true
	fan_touched = collected.has("gust")
	clone_hit = collected.has("caught")
	missed = collected.has("miss")
	if idx==5 and cp==0: Game.show_message(tr("Insider404 · The lab is under the globes."),2.6)

func prepare_copy() -> void:
	var figure := preload("res://assets/tim_foil/tim_foil.fbx").instantiate() as Node3D
	figure.transform = p.flip.transform*p.tim.transform
	copy.add_child(figure)
	replica = CharacterRig.new()
	copy.add_child(replica)
	replica.setup(figure)
	var film := ShaderMaterial.new()
	film.shader = preload("res://home/z7_echo.gdshader")
	for mesh in figure.find_children("*","MeshInstance3D",true,false): mesh.material_override = film
	replica.play("Idle_A",0.)

func model(key: String, at: Vector3, size := Vector3.ONE, yaw := 0.) -> MeshInstance3D:
	if not fixtures.has(key):
		var scene := load("res://assets/atelier/z7_"+key+".gltf") as PackedScene
		var root := scene.instantiate()
		var mesh := root as MeshInstance3D
		if not mesh: mesh = root.find_children("*","MeshInstance3D",true,false)[0]
		fixtures[key] = mesh.mesh
		root.free()
	var v := MeshInstance3D.new()
	v.mesh = fixtures[key]
	var slot := 0
	match key:
		"floor": slot = 1
		"globe": slot = 2
		"studio": slot = 3
		"column","pod","terminal": slot = 4
		"lamp","meridian","bench","parcels": slot = 5
	v.material_override = finishes[slot]
	v.lod_bias = .56 if art.mobile else 1.
	v.position = at
	v.scale = size
	v.rotation.y = yaw
	v.visibility_range_end = 62 if key in ["wall","studio","floor","lift"] else 41
	add_child(v)
	return v

func solid(at: Vector3, dims: Vector3, grip := false) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = at-Vector3.UP*dims.y*.5
	body.collision_layer = 9
	var shape := BoxShape3D.new()
	shape.size = dims
	var col := CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)
	add_child(body)
	if grip: body.add_to_group("z7_grip")
	return body

func block(at: Vector3,size: Vector3,tint: String) -> MeshInstance3D:
	var v := MeshInstance3D.new()
	v.mesh = kit.shape(tint,"b")
	v.scale = size
	v.position = at
	add_child(v)
	return v

func ground_shade(v: Node3D,y: float,radius: float) -> void:
	var shadow_mesh: MeshInstance3D
	if moving_shades.has(v):
		shadow_mesh = moving_shades[v]
	else:
		shadow_mesh = MeshInstance3D.new()
		shadow_mesh.mesh = art.contact
		shadow_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(shadow_mesh)
		moving_shades[v] = shadow_mesh
	shadow_mesh.position = Vector3(v.position.x,y+.056,v.position.z)
	shadow_mesh.scale = Vector3(radius,1,radius*.84)
	shadow_mesh.visible = v.visible

func shadow(at: Vector3,w: float,depth: float) -> void:
	if at.z>6. and depth_at(at.x)<1.: return
	shade_points.append(Transform3D(Basis.from_scale(Vector3(w,1,depth)),at+Vector3.UP*.044))

func bake_shadows() -> void:
	var all := MultiMesh.new()
	all.transform_format = MultiMesh.TRANSFORM_3D
	all.mesh = art.contact
	all.instance_count = shade_points.size()
	for i in shade_points.size(): all.set_instance_transform(i,shade_points[i])
	var batch := MultiMeshInstance3D.new()
	batch.multimesh = all
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)

func deck(at: Vector3, secret := false) -> void:
	var v := model("step",at)
	if not secret: shadow(Vector3(at.x,ground(at.x),at.z),2.32,2.05)
	solid(at,Vector3(3,.45,2.7))
	if secret:
		bridges.append(v)
		v.hide()

func over_vat(x: float) -> bool:
	for pool in d.get("vats",[]):
		if x>pool[0] and x<pool[1]: return true
	return false

func depth_at(x: float) -> float:
	return minf(super(x),5.18)

func hall() -> void:
	var cuts := [-4,d.exit+6]
	if d.has("level"):
		var face := Vector3(d.steps[1][0]+.43,2.7,0)
		solid(face,Vector3(.86,2.7,17))
		block(face-Vector3.UP*1.35-Vector3.BACK*3.13,Vector3(.85,2.7,10.64),Kit.TEAL)
		for k in [-1,1]: model("grille",face+Vector3(-.45,-1.34,k*1.97),Vector3.ONE,-PI*.5)
	for step in d.steps:
		if step[0]>0: cuts.append(step[0])
	for pool in d.get("vats",[]):
		cuts.append_array(pool)
	cuts.sort()
	for j in range(1,cuts.size()):
		var x: float = cuts[j-1]
		var w: float = cuts[j]-x
		var y := ground(x)
		if over_vat(x+w*.5):
			var liquid := block(Vector3(x+w*.5,-1.7,0),Vector3(w,.4,16.9),Kit.MINT)
			var solution := ShaderMaterial.new()
			solution.shader = preload("res://home/z7_vat.gdshader")
			solution.set_shader_parameter("flecks",preload("res://assets/atelier/Z7Grain.png"))
			liquid.material_override = solution
			for side in [-1,1]:
				var rim := block(Vector3(x+w*.5,-.83,side*7.07),Vector3(w,1.66,2.77),Kit.TEAL)
				rim.layers = 1 << (8 if side<0 else 9)
				block(Vector3(x+w*.5,.018,side*5.79),Vector3(w,.086,.165),Kit.GOLD).layers = rim.layers
			continue
		var count := ceili(w/4.)
		solid(Vector3(x+w*.5,y,0),Vector3(w,1.3,17))
		for k in count:
			model("floor",Vector3(x+(k+.5)*w/count,y,0),Vector3(w/(4.*count),1,1))
		for k in [-1,1]:
			solid(Vector3(x+w*.5,y+9,k*8.46),Vector3(w,11,.4))
	solid(Vector3(-2,10,0),Vector3(.4,12,17))
	for j in range(-1,ceili(d.exit/8.)+2):
		var x := 8.*j
		var y := ground(x)
		for k in [-1,1]:
			var layer := 1 << (8 if k<0 else 9)
			var angle := 0. if k<0 else PI
			var key := "studio" if idx==5 or (idx==7 and x>=84.) else "wall"
			model(key,Vector3(x,y,k*8.6),Vector3.ONE,angle).layers = layer
			if y>0:
				block(Vector3(x,y*.5-2,k*8.61),Vector3(8,y+1,.6),Kit.INK).layers = layer
			var at := Vector3(x,y,k*6.92)
			var bay := posmod(j*3+(1 if k>0 else 0),5)
			if x>d.exit-1 or d.get("gates",[]).any(func(g): return absf(x-g)<1.9): continue
			if idx==5:
				if bay in [0,2,4]:
					model("meridian",at,Vector3.ONE,angle).layers = layer
					model("globe",at+Vector3.UP*2.15,Vector3.ONE*1.272,j*.91).layers = layer
					shadow(at,1.49,1.39)
				else:
					model("bench",at,Vector3.ONE,angle).layers = layer
					shadow(at,3.,1.44)
				var offset := at+Vector3(3.41,0,0)
				if bay in [1,2,4]:
					model("parcels",offset,Vector3.ONE*(.79 if bay==1 else 1.),angle+.14).layers = layer
					shadow(offset,1.83,1.45)
				else:
					var plant: Node3D = art.model("parlor_plant")
					add_child(plant)
					plant.position = offset
					plant.layers = layer
					shadow(offset,1.03,.96)
				model("lamp",at+Vector3(0,5.02,-k*.96)).layers = layer
			elif idx==6:
				var duct := at+Vector3(0,3.83,k*.46)
				model("rim",duct,Vector3.ONE*1.46,angle).layers = layer
				model("fan",duct,Vector3.ONE*1.46,angle).layers = layer
				model("terminal" if bay%2==0 else "parcels",at+Vector3.RIGHT*3.48,Vector3.ONE,angle).layers = layer
				shadow(at+Vector3.RIGHT*3.48,2.,1.55)
			else:
				var machine := "terminal" if idx==8 or bay==1 else "column"
				if idx==7 and x>=84.: machine = "bench"
				model(machine,at,Vector3.ONE,angle).layers = layer
				shadow(at,2.1,1.43)
				if bay!=1 and x+5<d.exit and not d.get("gates",[]).any(func(g): return absf(x+3.8-g)<2.):
					model("column" if idx==7 or idx==9 else "pod",at+Vector3.RIGHT*3.8,Vector3.ONE*.86,angle).layers = layer
					shadow(at+Vector3.RIGHT*3.8,1.72,1.53)
	var end := Vector3(d.exit+1.,ground(d.exit),0)
	model("lift",end,Vector3.ONE,-PI*.5)
	solid(end+Vector3(.64,10,0),Vector3(.5,11,17))
	for a in d.decks: deck(Vector3(a[0],ground(a[0])+a[2],a[1]))
	for a in d.get("bridges",[]): deck(Vector3(a[0],.25,a[1]),true)
	for x in d.get("shafts",[]):
		var base := ground(x-1)
		for side in [-1,1]:
			var xx: float = x-4.7 if side<0 else x+.48
			var h := 6. if side<0 else 7.
			var at := Vector3(xx,base+7,0)
			solid(at,Vector3(.96,h if side>0 else 4.65,4.2),true)
			var mid := at-Vector3.UP*(3.5 if side>0 else 2.325)
			var strip := model("grip",mid)
			if side<0: strip.scale.y = 4.65/7.
		block(Vector3(x+5.0,base+2.86,-3.14),Vector3(8,5.7,10.48),Kit.INK)
		for j in 2:
			for k in 2: model("grille",Vector3(x+3.03+j*4.,base+1.41+k*2.7,2.14))
	for a in d.get("fans",[]):
		var at := Vector3(a[0],ground(a[0])+1.76,-2.61)
		model("rim",at)
		fans.append({"v":model("fan",at),"side":a[1]})

func build() -> void:
	lab_finish.shader = preload("res://home/z7.gdshader")
	lab_finish.set_shader_parameter("tint",Color(["76a5b8","518397","68ac96","8478ac","446785"][idx-5]))
	lab_finish.set_shader_parameter("grain_map",preload("res://assets/atelier/Z7Grain.png"))
	lab_finish.set_shader_parameter("chart",preload("res://assets/atelier/Z7Atlas.png"))
	lab_finish.set_shader_parameter("atlas",art.SATIN_MAP)
	lab_finish.set_shader_parameter("workshop",idx==5)
	if d.has("boss_x"): lab_finish.set_shader_parameter("arena_x",float(d.boss_x)-2.5)
	for slot in 6:
		var mat := lab_finish.duplicate() as ShaderMaterial
		mat.set_shader_parameter("finish",slot)
		finishes.append(mat)
	hall()
	add_child(markers)
	markers.setup(self)
	art.rolls(d.foil)
	for a in d.get("belts",[]):
		var at := Vector3(a[0],ground(a[0])+.37,a[1])
		var group := Node3D.new()
		add_child(group)
		group.position = at
		for i in int(a[2]/4):
			var panel := model("belt",at+Vector3(i*4+2-a[2]*.5,0,0),Vector3.ONE,PI if a[3]>0 else 0.)
			panel.reparent(group)
			shadow(Vector3(panel.global_position.x,ground(at.x),at.z),3.7,2.13)
		var tilt: bool = a[0]==d.get("level",-1)
		var body := solid(at,Vector3(a[2],.37,3))
		if tilt:
			group.rotation.z = .052
			body.rotation.z = .052
		var balls := []
		for i in (3 if tilt else 1): balls.append(model("globe",at,Vector3.ONE*.77))
		belts.append({"row":a,"at":at,"body":body,"v":group,"balls":balls,"tilt":tilt,"off":0.,"clock":0.})
		if tilt and collected.has("steps"): staircase(belts.back())
	for a in d.get("tubes",[]): tube(Vector3(a[0],ground(a[0]),a[1]),1.)
	for a in d.get("scientists",[]):
		var at := Vector3(a[0],0,a[1])
		var v := model("doctor",at)
		shadow(at,.91,.76)
		var fin := Node3D.new()
		v.add_child(fin)
		for j in 6: kit.part(fin,Kit.MINT,.43+.195*j,.54+.053*j,.18,.51-j*.052,.42-j*.05,.42-j*.05,"o")
		fin.hide()
		scientists.append({"v":v,"fin":fin,"bad":a[2]==1})
	if d.has("clone"):
		copy = Node3D.new()
		add_child(copy)
		prepare_copy.call_deferred()
		copy.hide()
	for x in d.get("gates",[]):
		var at := Vector3(x,ground(x),0)
		var gun := model("turret",at+Vector3(0,0,-1.46),Vector3.ONE,-PI*.5)
		var bar := model("gate",at,Vector3.ONE,-PI*.5)
		gun.position.x -= .96
		shadow(at+Vector3(-.96,0,-1.46),1.23,1.21)
		var beam := block(at,Vector3.ONE,Kit.ROSE)
		beam.hide()
		var gate := {"at":at,"v":gun,"door":bar,"body":solid(at+Vector3.UP*6,Vector3(.31,6,16)),"beam":beam,"t":0.,"key":"relay"+str(x)}
		gates.append(gate)
		if collected.has(gate.key): unlock(gate)
	for a in d.loot:
		var at := Vector3(a[1],ground(a[1])+a[3]+.96,a[2])
		var v: Node3D = art.model("minted") if a[0]=="gold" else kit.prop(a[0],at.x,at.y,at.z)
		if not v.get_parent(): add_child(v)
		var key: String = a[0]+str(a[1])
		v.position = at
		v.visible = not collected.has(key) and not (a[0]=="gold" and Home.save.has_section_key("minted",d.id+key))
		loot.append({"v":v,"at":at,"key":key,"type":a[0]})
	if d.has("part_x"):
		var x: float = d.part_x
		var v := model("part"+str(idx-5),Vector3(x,ground(x)+1.6,0))
		v.visible = not collected.has("part")
		loot.append({"v":v,"at":v.position,"key":"part","type":"part"})
	else:
		build_boss()
	bake_shadows()
	kit.bake()

func tube(at: Vector3,size: float) -> void:
	tubes.append({"v":model("tube",at,Vector3.ONE*size),"size":size,"home":at,"time":0.,"from":at,"to":at})

func follow(dt: float) -> void:
	if idx!=9 or p.position.x<d.cp[2]-1:
		super(dt)
		return
	var mix_in := smoothstep(d.cp[2]-1,d.cp[2]+3.,p.position.x)
	if mix_in<1.: super(dt)
	var aim := centre+Vector3(-2,1.31,clampf(p.position.z*.44,-2,2))
	var angle := Vector3(-.44,-1.29,0)
	var eye := aim+Basis.from_euler(angle).z*18.6
	cam.position = cam.position.lerp(eye,mix_in)
	cam.rotation = cam.rotation.lerp(angle,mix_in)
	cam.set_cull_mask_value(9,cam.position.z> -7.)
	cam.set_cull_mask_value(10,cam.position.z<7.)
	art.mark_landing(p.position,ground(p.position.x),[],[],ground)

func welcome() -> void:
	Game.show_message(tr(d.title if cp==0 else "Checkpoint")+"  ·  "+tr(d.tips[cp]),3.4)
	tip_time = 3.4

func retry(death: bool) -> void:
	lens = false
	clarity = 1.
	window = 0.
	cooldown = 0.
	trail.clear()
	if copy: copy.hide()
	if boss: reset_boss()
	for a in gates: a.t = 0.
	super(death)

func grab(key: String) -> void:
	collect(key)
	if not practice and cp>0:
		Home.save.set_value(d.id,"run",{"cp":cp,"phase":phase,"got":collected.duplicate(),"charge":charge,"failed":failed,"elapsed":elapsed})
		Home.flush()

func prizes() -> void:
	var used := 0
	for i in d.foil:
		var x: float = 3.*i+3.
		var at := Vector3(x,ground(x)+.97,0)
		for a in loot:
			if absf(a.at.x-x)<1. and absf(a.at.z)<1.: at.y += 1.65
		for a in belts:
			if absf(x-a.at.x)<a.row[2]*.5:
				at.z = a.at.z
				at.y += .44
				if a.tilt: at.y += clampf((x-a.at.x+1.5)*.49,0,3.8)
		for sx in d.get("shafts",[]):
			if x>=sx-5 and x<=sx: at = Vector3(sx-2.2,ground(sx-1)+3.6+(x-sx+3)*.65,0)
		if over_vat(x):
			at.y += .45
			for step in d.bridges:
				if absf(step[0]-x)<=2.: at.z = step[1]
		var key := "foil"+str(i)
		if collected.has(key) or absf(x-p.position.x)>31: continue
		if at.distance_to(p.position+Vector3.UP*.8)<1.17: collect(key)
		else:
			art.place_roll(used,at,cam.rotation.y+elapsed*2.)
			used+=1
	art.tokens.visible_instance_count = used
	for a in loot:
		if not a.v.visible: continue
		a.v.rotation.y = cam.rotation.y+sin(elapsed*2.)*.55
		a.v.position.y = a.at.y+.127*sin(elapsed*3.)
		if a.type=="part":
			if p.position.x<a.at.x: continue
			Game.show_message(tr("Rocket part")+"  ·  "+tr(d.part),2.)
		elif p.position.distance_to(a.at-Vector3.UP*.8)>1.35: continue
		if a.type=="gold" and not practice: Home.claim_coin(d.id+a.key)
		if a.type=="recipe": Game.show_message(tr("Mom’s lasagna · For the department — D."),2.8)
		if a.type=="clue": Game.show_message(tr("Moon cheese sample"),2.)
		a.v.hide()
		grab(a.key)

func _input(e: InputEvent) -> void:
	if stopped or not p: return
	if e is InputEventKey and e.pressed and not e.echo:
		if (idx==7 and e.keycode==KEY_Q) or (idx>=8 and e.keycode==KEY_L): power()
	if e is InputEventJoypadButton and e.pressed:
		if (idx==7 and e.button_index==JOY_BUTTON_LEFT_SHOULDER) or (idx>=8 and e.button_index==JOY_BUTTON_RIGHT_SHOULDER): power()
	if idx>=7 and e is InputEventScreenTouch and e.pressed and hud:
		if Rect2(hud.span.x-265,3,179,65).has_point((e.position-hud.edge)/hud.k):
			power()
			return
	super(e)

func power() -> void:
	if idx==7:
		lens = not lens and clarity>.05
	elif idx>=8 and cooldown<=0:
		window = cfg.reflector_window_s
		cooldown = cfg.reflector_cooldown_s
		Sfx.play(Sfx.CLICK,-6)

func context_action() -> bool:
	if idx>=7:
		power()
		return true
	for a in belts:
		if absf(a.at.x-p.position.x)>a.row[2]*.5+2. or absf(a.at.z-p.position.z)>3: continue
		a.off = cfg.belt_stop_s
		if a.tilt and not collected.has("steps"): staircase(a)
		return true
	return false

func staircase(a: Dictionary) -> void:
	collect("steps",false)
	a.v.rotation.z = 0
	a.body.rotation.z = 0
	for i in 3:
		var at: Vector3 = a.at+Vector3(.41+2.21*i,.81+i*1.13,0)
		a.balls[i].position = at
		ground_shade(a.balls[i],a.at.y,1.14)
		solid(at+Vector3.UP*.71,Vector3(1.47,1.42,1.48))

func factory(dt: float) -> void:
	for a in belts:
		a.off = maxf(0,a.off-dt)
		var r: Array = a.row
		var dx: float = p.position.x-a.at.x
		var near: bool = absf(dx)<r[2]*.5 and absf(p.position.z-a.at.z)<1.55
		if a.tilt and collected.has("steps"): continue
		if near or (a.tilt and absf(dx)<8.5):
			exploration.hint = tr(d.tips[2] if a.tilt else "Action · Stop the belt")
		if a.off>0: continue
		a.clock += dt
		if near and p.is_on_floor() and absf(p.position.y-a.at.y)<.48:
			p.move_and_collide(Vector3.RIGHT*r[3]*dt)
			if idx==5 and a==belts[0]:
				if dx< -4.: foot_path = true
				if dx>4. and foot_path: collect("file")
		elif idx==5 and a==belts[0] and p.is_on_floor(): foot_path = false
		for i in a.balls.size():
			var ball: Node3D = a.balls[i]
			var t := fposmod(a.clock/cfg.globe_s+float(i)/a.balls.size(),1.)
			var off: float = (t-.5)*r[2]*signf(r[3])
			ball.position = a.at+Vector3(off,.78+maxf(0,1.-t*6.)*3.+(.052*off if a.tilt else 0.),0)
			ball.rotation.z = -off/.77
			ground_shade(ball,a.at.y+(.052*off if a.tilt else 0.),.91)
			if ball.position.distance_to(p.position+Vector3.UP*.58)<1.13:
				if p.position.y>ball.position.y and p.velocity.y<=0: p.velocity.y = c.jump
				else: p.take_damage(ball.position)
	for a in tubes.duplicate():
		var v: Node3D = a.v
		if absf(p.position.x-v.position.x)>10.: continue
		a.time += dt
		var t: float = a.time
		if t>=cfg.tube_s:
			a.time = 0.
			a.from = v.position
			a.to = v.position+(p.position-v.position).slide(Vector3.UP).limit_length(2.4)
			a.to.x = clampf(a.to.x,a.home.x-3.,a.home.x+3.)
		var u := clampf((t-cfg.squash_s)/.76,0,1)
		v.scale.y = a.size*(1.-.52*sin(PI*clampf(t/cfg.squash_s,0,1)))
		ground_shade(v,a.home.y,.67*a.size)
		v.position = a.from.lerp(a.to,u)+Vector3.UP*sin(u*PI)*1.61
		if p.position.distance_to(v.position)>.95+a.size*.47: continue
		if p.velocity.y<0 and p.position.y>v.position.y+.48*a.size:
			if a.size==1.:
				for k in [-1,1]: tube(Vector3(v.position.x+k*.79,a.home.y,v.position.z),.56)
			p.velocity.y = c.jump*.8
			if moving_shades.has(v):
				moving_shades[v].queue_free()
				moving_shades.erase(v)
			v.queue_free()
			tubes.erase(a)
		else: p.take_damage(v.position)

func air_and_lens(dt: float) -> void:
	for a in fans:
		var active: bool = fposmod(elapsed,cfg.fan_s)<cfg.fan_s*.5
		a.v.rotation.z += dt*(9. if active else .7)
		if active and absf(p.position.x-a.v.position.x)<1.9 and not p.is_on_floor():
			p.move_and_collide(Vector3.RIGHT*a.side*cfg.fan_speed*dt)
			fan_touched = true
			collected["gust"] = true
	if idx!=7: return
	clarity = clampf(clarity+dt*(-1./cfg.lens_duration_s if lens else 1./cfg.lens_refill_s),0.,1.)
	if clarity<=0: lens = false
	for v in bridges: v.visible = lens
	for a in scientists:
		a.fin.visible = lens and a.bad
		a.v.rotation.y = cam.rotation.y
		if a.bad and a.v.position.distance_to(p.position)<1.13: p.take_damage(a.v.position)
	if p.position.x<d.clone or p.position.x>d.cp[2]:
		trail.clear()
		copy.hide()
		return
	trail.append(Transform3D(p.model.basis,p.position))
	var frames := roundi(cfg.clone_s*Engine.physics_ticks_per_second)
	copy.visible = trail.size()>frames
	if copy.visible:
		var previous := copy.position
		copy.transform = trail.pop_front()
		var speed := previous.distance_to(copy.position)/dt
		replica.play("Jump_Idle" if absf(copy.position.y-previous.y)>.032 else ("Walking_A" if speed>.05 else "Idle_A"),.12)
		if copy.position.distance_to(p.position)<.86 and p._invincible<=0:
			clone_hit = true
			collected["caught"] = true
			p.take_damage(copy.position)

func unlock(a: Dictionary) -> void:
	a.body.collision_layer = 0
	a.door.hide()
	a.beam.hide()
	a.v.hide()
	collect(a.key,false)

func ray(v: Node3D,origin: Vector3,target: Vector3,t: float) -> void:
	var line := target-origin
	v.visible = true
	v.position = origin+line*.5
	var width := .032+.164*t*t
	v.basis = Basis.looking_at(line,Vector3.UP if absf(line.normalized().y)<.99 else Vector3.RIGHT).scaled_local(Vector3(width,width,maxf(.01,line.length())))
	v.mesh = kit.shape(Kit.MINT if window>0 else Kit.ROSE,"b")

func lasers(dt: float) -> void:
	for a in gates:
		if not a.door.visible: continue
		var dx: float = a.at.x-p.position.x
		if dx>10 or dx<0:
			a.beam.hide()
			a.t = 0.
			continue
		a.t += dt
		var t: float = 1.-(cfg.laser_s-a.t)/cfg.aim_s
		exploration.hint = tr(d.tips[2] if idx==9 else d.tips[0])
		aim_time = maxf(0.,t)
		if t>0:
			ray(a.beam,a.v.position+Vector3.UP,p.position+Vector3.UP,t)
		if t>=1:
			a.t = 0.
			a.beam.hide()
			if window>0:
				unlock(a)
				Sfx.play(Sfx.COIN,-7)
			elif a==gates[0] and idx==8:
				Game.show_message(tr(d.tips[0]),1.5)
			else:
				missed = true
				collected["miss"] = true
				p.take_damage(a.at)

func build_boss() -> void:
	centre = Vector3(d.boss_x,ground(d.boss_x),0)
	shadow(centre,3.86,3.82)
	boss = model("scales",centre,Vector3.ONE,-PI*.5)
	for k in [-1,1]:
		fists.append(model("fist",centre+Vector3(-.72,2.,k*2.15),Vector3.ONE,-PI*.5))
	core = model("globe",centre+Vector3(-2,.82,0),Vector3.ONE*.76)
	tail = model("tail",centre+Vector3(-2.66,.55,0))
	wave = MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = .962
	ring.outer_radius = 1.038
	ring.material = kit.shape(Kit.ROSE,"b").material
	wave.mesh = ring
	add_child(wave)
	reset_boss()

func reset_boss() -> void:
	hp = cfg.phase_hits
	punches = 0
	vulnerability = 0
	timer = cfg.beat_s
	wave_radius = 0
	wave.hide()
	core.hide()
	tail.hide()
	boss.scale = Vector3.ONE

func damage_core() -> void:
	hp -= 1
	vulnerability = 0
	punches = 0
	timer = cfg.beat_s
	tail.hide()
	core.hide()
	boss.scale = Vector3.ONE
	Sfx.play(Sfx.COIN,-6)
	if hp>0: return
	if phase==2:
		boss.hide()
		for fist in fists: fist.hide()
		collect("badge")
		Game.show_message(tr("Globe Society · Science Department"),2.)
		finish()
		return
	phase += 1
	reset_boss()
	checkpoint()

func fight(dt: float) -> void:
	if cp<3 or p.position.x<d.cp[2]-1: return
	p.position.x = minf(p.position.x,centre.x-1.42)
	exploration.hint = tr(cfg.phase_hints[phase])
	if wave_radius>0:
		wave_radius += dt*cfg.wave_speed
		wave.scale = Vector3(wave_radius,2.,wave_radius)
		wave.position = centre+Vector3.UP*.19
		if absf(p.position.distance_to(centre)-wave_radius)<.44 and p.position.y<centre.y+.46: p.take_damage(centre)
		if wave_radius>15.:
			wave.hide()
			wave_radius = 0
	if vulnerability>0:
		vulnerability -= dt
		var delta := p.position-centre
		exploration.hint = tr("Stomp!" if phase==0 else "Slam!")
		if phase==0 and core.position.distance_to(p.position)<1.32 and p.velocity.y<0 and delta.y>.58:
			p.velocity.y = c.jump
			damage_core()
		elif phase==2 and delta.x<0 and delta.x> -5.42 and absf(delta.z)<1.68 and p._pound==2 and delta.y<1.53:
			damage_core()
		elif vulnerability<=0:
			boss.scale.y = 1.
			core.hide()
			tail.hide()
		return
	timer -= dt
	var wind: float = cfg.windups[phase]
	var prep := clampf(1.-timer/wind,0.,1.)
	for f in fists: f.position.y = centre.y+1.36+3.06*prep
	if phase==1:
		aim_time = prep
		core.visible = timer<wind
		if core.visible: ray(core,centre+Vector3(-1.,4.51,0),p.position+Vector3.UP,prep)
	if phase==2:
		tail.show()
		tail.rotation.z = -.7*prep+.068*sin(elapsed*38.)
		tail.position.y = centre.y+1.+prep*1.6
	if timer>0: return
	timer = cfg.beat_s
	if phase==1:
		core.hide()
		if window>0: damage_core()
		else: p.take_damage(centre)
		return
	if phase==0:
		wave_radius = .01
		wave.show()
		punches += 1
		if punches<3: return
		punches = 0
		core.show()
	else:
		tail.rotation.z = 0
		tail.position.y = centre.y+.35
		if p.position.y<centre.y+.35 and p.position.distance_to(centre)<5.: p.take_damage(centre)
	vulnerability = cfg.recover_s
	boss.scale.y = .61

func finish() -> void:
	if stopped: return
	if (idx==6 and not fan_touched) or (idx==7 and not clone_hit) or (idx==8 and not missed) or (idx==9 and not failed):
		collect("file")
	if practice:
		stopped = true
		p.set_physics_process(false)
		Game.completed = true
		hud._complete()
		Home.selected = mini(4,Home.selected+1)
		await get_tree().create_timer(1.6).timeout
		Game.go_to_menu()
		return
	super()

func _physics_process(dt: float) -> void:
	if stopped or not p: return
	elapsed += dt
	tip_time = maxf(0,tip_time-dt)
	chain = maxf(0,chain-dt)
	window = maxf(0,window-dt)
	cooldown = maxf(0,cooldown-dt)
	exploration.hint = ""
	aim_time = 0.
	var x := p.position.x
	if p.position.y<ground(x)-2.5:
		retry(true)
		return
	if cp<d.cp.size() and x>=d.cp[cp] and p.position.y>=ground(x)-.1:
		cp+=1
		checkpoint()
	factory(dt)
	air_and_lens(dt)
	lasers(dt)
	prizes()
	if boss: fight(dt)
	elif x>=d.exit and absf(p.position.z)<1.88: finish()
