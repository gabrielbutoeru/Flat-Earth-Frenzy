extends Node3D
## Shared exterior renderer. Meter-scale meshes face +Z and sit on Y = 0.
# Same UV grid as the first kit. Keep one shared albedo in memory.
const PRINT = preload("res://assets/foundry/Foundry.png")
const FOUNDRY := ["engine_room0","engine_room1","catwalk","packing","garage","avenue_oak","fir","oak","maple","bank","path","bales"]
const ATELIER := ["trestle","library","closet","hanging","luggage","record_console","parlor_plant","cabinet","boostsign","wainscot","velvet","pelmet","divider","ottoman","arcade0","arcade1","arcade2","arcade3","vent","service_duct","bulkhead","minted","entry_wall","entry_leaf","entry_light","pool","folk","bass","drums","keys","dizzy","flashcam","rug0","carton0","rug1","carton1","rug2","carton2","rug3","carton3","rug4","carton4","rug5","carton5","rug6","carton6","rug7","carton7","rug8","carton8","rug9","carton9","porch","shutter","lockers","kilim","keepsakes","billiard","novel","cloche","avenue","crossroads","summit","airboard","levelboard","landing","repeater","sweeper","spool","couch","floor","cooler"]
const SATIN_MAP = preload("res://assets/atelier/Atelier.png")
const DETAIL = preload("res://assets/atelier/Marquetry.png")
var fabric: ShaderMaterial
var shops: ShaderMaterial
var road: ShaderMaterial
var enamel_car := ShaderMaterial.new()
var satin := ShaderMaterial.new()
var active_satin: ShaderMaterial
var oak_floor: ShaderMaterial
var wall_base: ShaderMaterial
const FOREGROUND := 11
const PANORAMA := 12
var enamel := ShaderMaterial.new()
var room_finish := ShaderMaterial.new()
var hq_finish := ShaderMaterial.new()
var interior := ShaderMaterial.new()
var ghost: StandardMaterial3D
var scenery: Array[Dictionary] = []
var decks: Array[Dictionary] = []
var material := ShaderMaterial.new()
var mesh_cache := {}
var contact := PlaneMesh.new()
var foot_shadow := MeshInstance3D.new()
var tokens := MultiMesh.new()
var chunks := {}
var street: Node3D
var block_size := 0.0
var last_block := -1
var mobile := Home.light_graphics()
var batches: Array[MultiMeshInstance3D] = []
var models: Array[MeshInstance3D] = []

func _init() -> void:
	interior.shader = preload("res://home/pendant.gdshader")
	interior.set_shader_parameter("atlas",PRINT)
	material.shader = preload("res://home/glaze.gdshader")
	material.set_shader_parameter("atlas",PRINT)
	material.set_shader_parameter("fibres",DETAIL)
	enamel_car.shader = preload("res://home/motor.gdshader")
	enamel_car.set_shader_parameter("atlas",SATIN_MAP)
	satin.shader = preload("res://home/atelier.gdshader")
	satin.set_shader_parameter("atlas",SATIN_MAP)
	satin.set_shader_parameter("fibres",DETAIL)
	fabric = satin.duplicate()
	fabric.set_shader_parameter("woven",true)
	shops = satin.duplicate()
	shops.set_shader_parameter("facade",true)
	road = satin.duplicate()
	road.set_shader_parameter("asphalt",true)
	wall_base = satin.duplicate()
	wall_base.set_shader_parameter("apron",true)
	oak_floor = ShaderMaterial.new()
	oak_floor.shader = preload("res://home/parquet.gdshader")
	oak_floor.set_shader_parameter("fibres",DETAIL)
	active_satin = satin.duplicate()
	active_satin.set_shader_parameter("light_on",true)
	ghost = StandardMaterial3D.new()
	ghost.albedo_texture = SATIN_MAP
	ghost.vertex_color_use_as_albedo = true
	ghost.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost.albedo_color = Color(1,1,1,.095)
	# Shared soft contact shadow, also visible with mobile sun shadows disabled.
	var ramp := GradientTexture2D.new()
	ramp.width = 64
	ramp.height = 64
	ramp.fill = GradientTexture2D.FILL_RADIAL
	ramp.fill_from = Vector2(.5,.5)
	ramp.fill_to = Vector2(1,.5)
	ramp.gradient = Gradient.new()
	ramp.gradient.colors = PackedColorArray([Color("102535cc"),Color("162b4188"),Color("13294300")])
	ramp.gradient.offsets = PackedFloat32Array([0,.53,1])
	var shade := StandardMaterial3D.new()
	shade.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shade.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shade.albedo_texture = ramp
	contact.material = shade
	mesh_cache["contact"] = contact
	foot_shadow.mesh = contact
	foot_shadow.visible = false
	foot_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(foot_shadow)

func mark_landing(at: Vector3, floor_y: float, ledges: Array, decks: Array, get_floor: Callable) -> void:
	for a in decks:
		if absf(at.x-a[0])<=a[3]*.5 and absf(at.z-a[1])<1.24:
			var y: float = get_floor.call(a[0])+a[2]
			if at.y>=y-.06: floor_y = maxf(floor_y,y)
	for ledge in ledges:
		if absf(at.z-(ledge[3] if ledge.size()>3 else 0))<1.25 and absf(at.x-ledge[0])<=ledge[2]*.5 and at.y>=ledge[1]-.06:
			floor_y = maxf(floor_y,ledge[1])
	foot_shadow.visible = at.y>=floor_y-.12
	foot_shadow.position = Vector3(at.x,floor_y+.081,at.z)
	var radius := clampf(.87-(at.y-floor_y)*.081,.41,.87)
	foot_shadow.scale = Vector3(radius,1,radius*.82)

func cellar_finish(key: String) -> ShaderMaterial:
	var finish := hq_finish if key=="cellar_hq" else room_finish if key in ["cellar_archive","cellar_movies","cellar_pipes","cellar_parlor","cellar_stacks","cellar_washday"] else enamel
	if finish.shader==null:
		finish.shader = preload("res://home/cellar.gdshader")
		finish.set_shader_parameter("atlas",load("res://assets/cellar/Cellar.png"))
		finish.set_shader_parameter("room",finish!=enamel)
		finish.set_shader_parameter("fibres",DETAIL)
		finish.set_shader_parameter("desk",finish==hq_finish)
	return finish

func mesh_for(key: String) -> Mesh:
	if not mesh_cache.has(key):
		var path := "res://assets/cellar/" if key.begins_with("cellar_") else "res://assets/home_suburb/"
		if key in ATELIER or key.begins_with("toon_"): path = "res://assets/atelier/"
		elif key in FOUNDRY: path = "res://assets/foundry/"
		var model := load(path+key+".gltf") as PackedScene
		var root := model.instantiate()
		var node := root as MeshInstance3D
		if not node: node = root.find_children("*","MeshInstance3D",true,false)[0]
		assert(node.mesh.get_surface_count()==1)
		mesh_cache[key] = node.mesh
		root.free()
	return mesh_cache[key]

func model(key: String) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh_for(key)
	instance.material_override = enamel_car if key.begins_with("toon_") else satin if key in ATELIER else cellar_finish(key) if key.begins_with("cellar_") else material
	models.append(instance)
	instance.lod_bias = .54 if mobile else 1.0
	if key.trim_prefix("toon_") in ["flash","truck","summit","wagon","pursuit","coupe","mint","violet","taxi","packing","bales"]:
		var shade := MeshInstance3D.new()
		shade.name = "Contact"
		shade.mesh = contact
		shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shade.scale = Vector3(2.12,1,3.89)
		if key=="packing": shade.scale = Vector3(1.13,1,1.12)
		if key=="bales": shade.scale = Vector3(2.61,1,1.38)
		shade.position.y = .074 if key=="bales" or key=="packing" else .084
		instance.add_child(shade)
	return instance

func rolls(count: int) -> void:
	tokens.transform_format = MultiMesh.TRANSFORM_3D
	tokens.mesh = mesh_for("spool")
	tokens.instance_count = count
	tokens.visible_instance_count = 0
	var pile := MultiMeshInstance3D.new()
	pile.multimesh = tokens
	pile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var metal := ShaderMaterial.new()
	metal.shader = preload("res://home/rolled_foil.gdshader")
	pile.material_override = metal
	# Collected bundles compact into different slots every tick.
	pile.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(pile)

func place_roll(i: int, pos: Vector3, yaw: float) -> void:
	tokens.set_instance_transform(i,Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*.74),pos))

func put(key: String, x: float,y: float,z: float, scale_by := Vector3.ONE, yaw := 0.0) -> void:
	var chunk := floori(x/18)
	if street: chunk = 0
	elif (key=="lawn" and (z>0 or scale_by.x>=20)) or (z>0 and key in ["hills","puff"]):
		chunk += 4000
	elif (z>0 and key in ["maple","oak","fir","garage","cottage","bungalow","duplex","treehouse","tim_home","tool_shed","lockups","pursuit","hedge","picket","rails","contact","border"]) or (z>4. and key=="daisies"):
		# Never batch near-side scenery with the far side. A hill can extend
		# several metres past its origin and fill a side-view shot.
		chunk += 3000
	elif key.begins_with("cellar_") or key in ["den","salon","wash","kitchen_set","store"] or (absf(z)>7.6 and key in ["tim_home","garage","tool_shed","cottage","bungalow","duplex","treehouse","oak","fir","maple"]):
		chunk += 1000 if z<0 else 2000
	if not chunks.has(chunk): chunks[chunk] = {}
	if not chunks[chunk].has(key): chunks[chunk][key] = []
	var tr := Transform3D(Basis(Vector3.UP,deg_to_rad(yaw)).scaled_local(scale_by),Vector3(x,y,z))
	chunks[chunk][key].append(tr)

func bake(host: Node3D) -> void:
	for chunk in chunks:
		for key: String in chunks[chunk]:
			var list: Array = chunks[chunk][key]
			var batch := MultiMesh.new()
			batch.transform_format = MultiMesh.TRANSFORM_3D
			batch.mesh = mesh_for(key)
			batch.instance_count = list.size()
			if not street and key in ["hills","maple","fir","oak","garage","tool_shed","treehouse","tim_home","cottage","duplex","bungalow","lockups"]:
				for i in list.size():
					var xf: Transform3D = list[i]
					var bounds := xf*batch.mesh.get_aabb()
					if bounds.position.z>21 or bounds.end.z< -21: continue
					scenery.append({"batch":batch,"slot":i,"pose":xf,"box":bounds,"cut":false})
			for i in list.size(): batch.set_instance_transform(i,list[i])
			var node := MultiMeshInstance3D.new()
			node.name = key+"_"+str(chunk)
			node.multimesh = batch
			if chunk>3500: node.layers = 1 << (PANORAMA-1)
			elif chunk>2500: node.layers = 1 << (FOREGROUND-1)
			elif chunk>500: node.layers = 1 << (8 if chunk<1500 else 9)
			if key.begins_with("cellar_"):
				node.material_override = cellar_finish(key)
			elif key.begins_with("toon_"):
				node.material_override = enamel_car
			elif key in ATELIER:
				node.material_override = shops if key.begins_with("arcade") else fabric if key.begins_with("rug") else wall_base if key=="wainscot" else oak_floor if key=="floor" else road if key in ["avenue","crossroads"] else satin
			elif key=="contact":
				node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			else:
				node.material_override = interior if key in ["den","salon","kitchen_set","wash","store"] else material
			node.set_meta("asset",key)
			batches.append(node)
			style_batch(node,key)
			host.add_child(node)
	chunks.clear()

func style_batch(node: MultiMeshInstance3D, key: String) -> void:
	var landmark := key in ["maple","oak","fir","garage","engine_room0","engine_room1"]
	node.lod_bias = (.42 if landmark else .39) if mobile else (1.0 if landmark else .76)
	var trim := mobile and key in ["grass","daisies","border","pumpkins","flower_box","post","mailbox","contact"]
	node.visibility_range_end = Home.cfg.view.small_detail if trim else 0.0
	node.visibility_range_end_margin = 2.0 if trim else 0.0
	var cast := not key.begins_with("rug") and not mobile and key not in ["contact","grass","daisies","hedge","pumpkins","flower_box","mailbox","path","kilim","avenue","crossroads","sidewalk","lawn","bank","hills"]
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func set_light_graphics(value: bool) -> void:
	if value==mobile: return
	mobile = value
	for node in batches:
		if is_instance_valid(node): style_batch(node,node.get_meta("asset"))
	for instance in models:
		if is_instance_valid(instance): instance.lod_bias = .54 if mobile else 1.0

func workshop(course: Dictionary, get_floor: Callable) -> void:
	var layout: Dictionary = course.hall
	var bays: Array = layout.bays
	for i in ceili((layout.to-layout.from)/12.0):
		var x: float = layout.from+6.0+12.0*i
		put(bays[i%bays.size()],x,get_floor.call(x),layout.depth)
	for i in course.steps.size():
		var a: Array = course.steps[i]
		var left := -5.0 if i==0 else float(a[0])
		var right := float(course.steps[i+1][0]) if i+1<course.steps.size() else float(course.exit)+6
		left = maxf(left,layout.from)
		right = minf(right,layout.to)
		if left>=right: continue
		var spans := ceili((right-left)/4)
		var width := (right-left)/spans
		for j in spans:
			put("catwalk",left+(j+.5)*width,a[1],0,Vector3(width/4,1,4.5 if layout.from<0 else 1.59))
	bake(self)

func grounds(course: Dictionary, get_floor: Callable) -> void:
	var garden: Dictionary = course.garden
	# A deeper bed and a horizon on both sides keep the rotating camera inside the neighborhood.
	var x0: float = course.crossing.x
	for side in [-1,1]:
		put("lawn",x0,-1.47,side*26,Vector3(32,22,10))
		for j in range(-2,3):
			put("hills",x0+j*17,-2.7,side*34,Vector3(1.6,2.18,1.58))
		if not course.has("hall") or side>0: put("hills",x0+side*51,-2.12,side*36,Vector3(1.73,2.81,2))
	var begin := float(garden.span[0])
	var end := float(garden.span[1])
	for i in course.steps.size():
		var a: Array = course.steps[i]
		var l := maxf(begin,a[0] if i>0 else begin)
		var r := minf(end,course.steps[i+1][0] if i+1<course.steps.size() else end)
		if r<=l: continue
		var count := ceili((r-l)/4)
		var length := (r-l)/count
		for j in count:
			var x := l+(j+.5)*length
			var wide := false
			for zone in course.orbit.runs:
				if r>zone[0] and l<zone[1]:
					wide = true
					break
			var edge := 9.0 if wide else 4.0
			put("bank",x,a[1],0,Vector3(length/4,1,edge/4))
			for sign_z in [-1,1]:
				put("lawn",x,a[1]+.151,sign_z*(edge+9),Vector3(length/6,19,3))
			if j%2==0 and absf(x-course.crossing.x)>5.2:
				put("grass",x,a[1]+.01,2.03 if not wide else 6.78,Vector3.ONE*.72)
			if j%3==1 and not wide and absf(x-course.crossing.x)>5.2:
				put("daisies",x,a[1]+.02,3.54,Vector3.ONE*.67)
	for a in garden.props:
		var y := float(get_floor.call(a[1]))
		if a.size()>5: y = a[5]
		put(a[0],a[1],y,a[2],Vector3.ONE*a[3],a[4])
		var radius := Vector3.ZERO
		match a[0]:
			"oak","maple","fir","treehouse": radius = Vector3(4.24,1,2.77)
			"hedge","flower_box","pumpkins": radius = Vector3(2,1,.84)
			"tim_home","cottage","duplex","bungalow","garage": radius = Vector3(9.71,1,6.17)
			"tool_shed": radius = Vector3(3,1,2.2)
		if radius!=Vector3.ZERO: put("contact",a[1],y+.042,a[2]+radius.z*.251,radius*a[3],a[4])
	for row in garden.fences:
		var count := maxi(1,roundi((row[2]-row[1])/4.0))
		var w := float(row[2]-row[1])/count
		for j in count:
			var x: float = row[1]+(j+.5)*w
			put(row[0],x,get_floor.call(x),row[3],Vector3(w/4.0,1,1))
	for i in range(floori(begin/16)-1,ceili(end/16)+1):
		if absf(i*16-course.crossing.x)>8: put("hills",i*16,-2,-31,Vector3(1.13,1.8+.46*sin(i),1.1))
	bake(self)

func neighborhood(host: Node3D, layout: Dictionary) -> void:
	street = host
	block_size = layout.spacing
	for group in ceili(float(layout.sections)/layout.batch):
		var block := Node3D.new()
		block.name = "Street"+str(group)
		host.add_child(block)
		var start: int = layout.batch*group
		for j in range(start,mini(start+layout.batch,layout.sections)):
			var z: float = -j*block_size
			var zone := 0
			for i in layout.districts.size():
				if j>=layout.districts[i].start: zone = i
			var district: Dictionary = layout.districts[zone]
			# Continuous verge under intersections, with a second layer beyond the sidewalk.
			for side in [-1,1]:
				put("lawn",side*27,-.23,z,Vector3(8.8,1,block_size/5.99))
				if zone>0:
					put("hills",side*(43+2*(j%3)),-2.8,z,Vector3(1.86,1.43+.22*(j%3),2.1))
					if j%2==0: put("avenue_oak",side*24,0,z-2.8,Vector3.ONE*1.35)
			if j in layout.junctions:
				put("crossroads",0,0,z)
				for k in [-1,1]:
					street.add_signal(Vector3(k*6.86,0,z+7.13),j)
					put("arcade"+str(j%4) if zone==0 else "fir",k*30,0,z,Vector3.ONE,-90*k)
				continue
			put("avenue",0,0,z,Vector3(1,1,block_size/16))
			for k in [-1,1]:
				var angle: float = -90.0*k
				var list: Array = district.buildings
				var key: String = list[posmod(j+(3 if k<0 else 0),list.size())]
				var tree: String = layout.trees[posmod(j+k,layout.trees.size())]
				put("lawn",k*17,-.036,z,Vector3(3.43,1,block_size/6))
				if zone==0:
					put("contact",k*10.4,.001,z,Vector3(3.7,1,7.2))
				if key!="":
					put(key,k*district.offset,0,z,Vector3.ONE,angle)
					put("contact",k*district.offset,-.018,z,Vector3(6,1,7))
				if zone==0:
					if j%layout.tree_interval==0:
						put("avenue_oak",k*9.31,.048,z+5.88,Vector3.ONE*.62,angle)
						put("contact",k*9.31,.186,z+5.88,Vector3(2.42,1,1.81))
					put("arcade"+str(posmod(j*k+2,4)),k*25,0,z,Vector3(1,1.52,1),angle)
					put("lamp_post",k*7.33,.16,z+4,Vector3.ONE,angle)
					put("border",k*8.46,0,z-3.1,Vector3.ONE,angle)
				elif zone==3:
					put("lamp_post",k*7.25,.16,z+4,Vector3.ONE,angle)
					put("toon_pursuit" if j%2 else "toon_taxi",k*9.83,.04,z-2,Vector3.ONE,180)
				else:
					put(tree,k*10.4,0,z+5.73,Vector3.ONE*(.71+.1*(j%3)),angle)
					put("contact",k*10.4,-.01,z+5.73,Vector3(2.42,1,1.85))
					put("picket" if zone==1 else "rails",k*8.47,0,z-3.52,Vector3(1.95,1,1),angle)
					put("hedge" if zone==1 else "pumpkins",k*9.42,0,z-2.85,Vector3.ONE,angle)
					if zone==1:
						put("mailbox",k*8.36,.06,z+1.5,Vector3.ONE,angle)
					else:
						put("hills",k*22,-2,z,Vector3(1.23,1.65,1.2),angle)
			if j%2==0:
				put("puff",(-1 if j%4 else 1)*12,10+j%5,z,Vector3(2.3,1.5,2))
		bake(block)
	put("underpass",0,0,-layout.tunnel)
	bake(host)
	scroll(0)

func scroll(z: float) -> void:
	var layout: Dictionary = street.d.street
	var current := floori((-z+block_size*.5)/(block_size*layout.batch))
	if current==last_block: return
	last_block = current
	for i in ceili(float(layout.sections)/layout.batch):
		street.get_node("Street"+str(i)).visible = i>=current-1 and i<=current+Home.cfg.view.active_blocks



func furnish(course: Dictionary, kit, get_floor: Callable) -> void:
	for row in course.get("furnishings",[]):
		var key: String = row[0]
		var y: float = get_floor.call(row[1])
		var factor: float = row[3]
		var pos := Vector3(row[1],y,row[2])
		var item := model(key)
		add_child(item)
		item.position = pos
		item.scale = Vector3.ONE*factor
		item.rotation_degrees.y = row[4]
		var size := Vector3(1.48,1.15,.88)
		if key=="record_console": size = Vector3(2.98,1.58,1.16)
		if key=="parlor_plant": size = Vector3(.94,.74,.94)
		size *= factor
		var body: StaticBody3D = kit.solid(pos.x,y+size.y,size.x,size.y)
		body.rotation.y = item.rotation.y
		body.position.z = pos.z
		body.get_child(0).shape.size.z = size.z
		register_occluder(item)
		put("contact",pos.x,y+.069,pos.z,Vector3(size.x*1.52,1,size.z*1.62),row[4])
	for row in course.get("decor",[]):
		var key: String = row[0]
		var y: float = get_floor.call(row[1])
		var factor: float = row[3]
		put(key,row[1],y,row[2],Vector3.ONE*factor,row[4])
		if key=="kilim" or key.begins_with("rug"): continue
		put("contact",row[1],y+.076,row[2],Vector3(2.42 if key in ["billiard","pool"] else 1.53,1,1.34)*factor,row[4])
		if key in ["billiard","pool"]:
			var table: StaticBody3D = kit.solid(row[1],y+1.37*factor,4.52*factor,1.37*factor)
			table.position.z = row[2]
			table.rotation.y = deg_to_rad(row[4])
			(table.get_child(0).shape as BoxShape3D).size.z = 2.37*factor
	bake(self)

func rooms(course: Dictionary, get_floor: Callable) -> void:
	var shading := preload("res://home/house_shade.gd").new().build(course)
	oak_floor.set_shader_parameter("contact_map",shading)
	fabric.set_shader_parameter("contact_map",shading)
	for n in range(-1,ceili(course.exit/12.0)+2):
		var x := n*12.0
		var stage := int(course.cp.filter(func(v):return x>=v).size())
		var options: Array = course.sets[stage]
		var mesh: String = options[posmod(n,options.size())]
		if n==0 and course.has("start_room"): mesh = course.start_room
		var y := float(get_floor.call(x))
		var rear := -7.0 if n==0 and course.has("start_room") else -12.65
		put(mesh,x,y+.047,rear)
		put(mesh,x,y+.047,12.65,Vector3.ONE,180)
		if course.has("flag_z"):
			put("wainscot",x,y,rear+2.86)
			put("wainscot",x,y,9.79,Vector3.ONE,180)
	for i in course.steps.size():
		var a: Array = course.steps[i]
		var l := -21.0 if i==0 else float(a[0])
		var r := float(course.steps[i+1][0]) if i+1<course.steps.size() else float(course.exit)+6
		# One continuous plank surface per elevation. Grain uses world-space UVs.
		put("floor",(l+r)*.5,a[1],0,Vector3((r-l)/4,1,1.32 if course.has("flag_z") else 1.0))
		if i>0 and course.has("flag_z"):
			var rise: float = a[1]-course.steps[i-1][1]
			if rise>=3.9:
				put("cabinet",l,a[1]-.224,0,Vector3(1,rise-.224,1),-90)
				if a.size()>2 and a[2]=="spring":
					var z: float = course.pad_z[str(int(l))]
					put("boostsign",l-.23,a[1]-rise*.58,z,Vector3.ONE,-90)
	bake(self)

func branch(area: Dictionary, kit, get_floor: Callable) -> void:
	for a in area.decks:
		var h := float(get_floor.call(a[0]))
		var kind: String = a[4] if a.size()>4 else "hanging"
		var top: float = h+a[2]
		var width: float = a[3]
		var thickness := .28
		if kind=="trestle": thickness=.42*a[2]/1.6
		elif kind!="hanging": thickness=a[2]
		var body: StaticBody3D = kit.solid(a[0],top,width,thickness,true)
		body.position.z = a[1]
		body.get_child(0).shape.size.z = 2.4
		if kind=="trestle":
			for sx in [-1,1]:
				for sz in [-1,1]:
					var leg := CollisionShape3D.new()
					var shape := BoxShape3D.new()
					shape.size = Vector3(.31*width/3,a[2]-thickness,.31)
					leg.shape = shape
					leg.position = Vector3(sx*.399*width,-a[2]*.5,sz*.931)
					body.add_child(leg)
		add_deck(a[0],top,a[1],width,h,kind)
		if kind!="hanging":
			put("contact",a[0],h+.073,a[1],Vector3(width*1.31,1,3.3))
	bake(self)

func add_deck(x: float, y: float, z: float, width: float, base: float, kind := "hanging") -> void:
	var v := model(kind)
	v.position = Vector3(x,y,z)
	var sy := 1.0
	if kind!="hanging":
		var height: float = {"trestle":1.6,"library":3.45,"closet":4.65}[kind]
		sy = (y-base)/height
		if z>0: v.rotation.y = PI
	v.scale = Vector3(width/3,sy,1)
	add_child(v)
	register_occluder(v)

func register_occluder(v: MeshInstance3D) -> void:
	var bounds: AABB = v.transform*v.mesh.get_aabb()
	decks.append({"view":v,"bounds":bounds.grow(.08),"top":bounds.end.y})

func clear_sightline(player: Vector3, eye: Vector3) -> void:
	# An orbit can cross the canopy on either side. Cut only the individual
	# instance in the sightline and use a wider margin before bringing it back.
	for item in scenery:
		var box: AABB = item.box
		var cut := false
		if player.x>=box.position.x-18 and player.x<=box.end.x+18:
			var bounds := box.grow(.69 if item.cut else .18)
			cut = bounds.intersects_segment(player+Vector3.UP*.48,eye)!=null or bounds.intersects_segment(player+Vector3.UP*1.35,eye)!=null
		if cut==item.cut: continue
		item.cut = cut
		var pose: Transform3D = item.pose
		if cut: pose.origin.y -= 200
		item.batch.set_instance_transform(item.slot,pose)
		item.batch.reset_instance_physics_interpolation(item.slot)
	# Only fade the artwork. Every platform keeps its solid collision shape.
	for entry in decks:
		var v: MeshInstance3D = entry.view
		var occluded := false
		if player.y+.16<entry.top and absf(player.x-v.position.x)<18:
			var bounds: AABB = entry.bounds.grow(.46 if v.material_override==ghost else .27)
			occluded = bounds.intersects_segment(player+Vector3.UP*.43,eye)!=null or bounds.intersects_segment(player+Vector3.UP*1.12,eye)!=null
		v.material_override = ghost if occluded else satin
		v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if mobile or occluded else GeometryInstance3D.SHADOW_CASTING_SETTING_ON


func route_z(area: Dictionary, x: float) -> float:
	var path: Array = area.route
	for i in range(1,path.size()):
		var end: Array = path[i]
		if x>end[0]: continue
		var start: Array = path[i-1]
		return lerpf(start[1],end[1],smoothstep(start[0],end[0],x))
	return 0.0

func ribbon(course: Dictionary, get_floor: Callable) -> void:
	if course.orbit.has("colors") and (course.orbit.has("runner") or not course.has("cartons")):
		_make_path(course,get_floor,false)
	if course.has("garden"):
		_make_path(course,get_floor,true)

func _make_path(course: Dictionary, get_floor: Callable, yard: bool) -> void:
	var cloth := ShaderMaterial.new()
	cloth.shader = preload("res://home/runner.gdshader")
	cloth.set_shader_parameter("yard",yard)
	cloth.set_shader_parameter("fibres",DETAIL)
	if not yard:
		cloth.set_shader_parameter("contact_map",oak_floor.get_shader_parameter("contact_map"))
		cloth.set_shader_parameter("felt",Color(course.orbit.colors[0]))
		cloth.set_shader_parameter("piping",Color(course.orbit.colors[1]))
	var geo := SurfaceTool.new()
	geo.begin(Mesh.PRIMITIVE_TRIANGLES)
	var guide: Dictionary = course.orbit.get("runner_path",course.orbit)
	var stop := float(course.hall.to) if course.has("hall") and not yard else float(course.exit)
	for i in course.steps.size():
		var a: Array = course.steps[i]
		var x := float(a[0])-4 if i==0 else float(a[0])
		var end := minf(stop,course.steps[i+1][0] if i+1<course.steps.size() else stop)
		if i+1<course.steps.size() and course.steps[i+1].size()>2:
			var kind: String = course.steps[i+1][2]
			if kind=="spring": end -= 4.04
			if kind=="ramp": end -= 8.04
		if not yard and course.orbit.has("runner"):
			x = maxf(x,course.orbit.runner[0][0])
		if yard: x = maxf(x,course.garden.span[0])
		if x>=end: continue
		var height := float(get_floor.call(x))+(.064 if yard else (.014 if course.has("cartons") else .027))
		var start := x
		while x<end:
			var next := minf(end,x+.42)
			if not yard and course.orbit.has("runner"):
				if not course.orbit.runner.any(func(span): return x>=span[0] and x<span[1]):
					x = next
					continue
			if yard and absf((x+next)*.5-course.crossing.x)<4.26:
				x = next
				continue
			var left := route_z(guide,x)
			var right := route_z(guide,next)
			for j in [0,2,1,1,2,3]:
				var u := x if j<2 else next
				var v := -1.0 if j%2==0 else 1.0
				geo.set_uv(Vector2(u,v))
				geo.set_uv2(Vector2(u-start,end-u))
				geo.set_normal(Vector3.UP)
				geo.add_vertex(Vector3(u,height,(left if j<2 else right)+v*(.98 if yard else 1.32)))
			x = next
	geo.index()
	var strip := MeshInstance3D.new()
	strip.mesh = geo.commit()
	strip.material_override = cloth
	strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(strip)

func add_shadow(host: Node3D, radius: float, lift: float) -> void:
	var shadow := MeshInstance3D.new()
	shadow.mesh = contact
	shadow.scale = Vector3(radius,1,radius*.79)
	shadow.position.y = lift
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	host.add_child(shadow)

func field_of_view(distance: float, angle: float) -> MeshInstance3D:
	var cone := MeshInstance3D.new()
	var shape := PlaneMesh.new()
	shape.size = Vector2(distance,distance*2)
	shape.center_offset = Vector3(distance*.5,.087,0)
	cone.mesh = shape
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://home/field.gdshader")
	glow.set_shader_parameter("spread",tan(deg_to_rad(angle*.5)))
	cone.material_override = glow
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return cone
