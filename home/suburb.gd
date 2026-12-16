extends Node3D
## Shared exterior renderer. Meter-scale meshes face +Z and sit on Y = 0.
const PRINT = preload("res://assets/home_suburb/Roundsville.png")
var interior := ShaderMaterial.new()
var ghost: StandardMaterial3D
var decks: Array[Dictionary] = []
var material := StandardMaterial3D.new()
var mesh_cache := {}
var contact := PlaneMesh.new()
var foot_shadow := MeshInstance3D.new()
var tokens := MultiMesh.new()
var chunks := {}
var street: Node3D
var loop := 0.0
var block_size := 0.0
var last_block := -1
var mobile := OS.has_feature("mobile") or "--low-spec" in OS.get_cmdline_user_args()

func _init() -> void:
	interior.shader = preload("res://home/pendant.gdshader")
	interior.set_shader_parameter("atlas",PRINT)
	material.albedo_texture = PRINT
	material.vertex_color_use_as_albedo = true
	material.roughness = .84
	material.albedo_color = Color("eff6ff")
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	material.cull_mode = BaseMaterial3D.CULL_BACK
	ghost = material.duplicate()
	ghost.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost.albedo_color = Color(1,1,1,.21)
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
		if absf(at.z)<1.25 and absf(at.x-ledge[0])<=ledge[2]*.5 and at.y>=ledge[1]-.06:
			floor_y = maxf(floor_y,ledge[1])
	foot_shadow.visible = at.y>=floor_y-.12
	foot_shadow.position = Vector3(at.x,floor_y+.081,at.z)
	var radius := clampf(.87-(at.y-floor_y)*.081,.41,.87)
	foot_shadow.scale = Vector3(radius,1,radius*.82)

func mesh_for(key: String) -> Mesh:
	if not mesh_cache.has(key):
		var model := load("res://assets/home_suburb/"+key+".gltf") as PackedScene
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
	instance.material_override = material
	instance.lod_bias = .54 if mobile else 1.0
	if key=="wagon":
		var shade := MeshInstance3D.new()
		shade.name = "Contact"
		shade.mesh = contact
		shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shade.scale = Vector3(2.12,1,3.89)
		shade.position.y = .039
		instance.add_child(shade)
	return instance

func rolls(count: int) -> void:
	tokens.transform_format = MultiMesh.TRANSFORM_3D
	tokens.mesh = mesh_for("roll")
	tokens.instance_count = count
	tokens.visible_instance_count = 0
	var pile := MultiMeshInstance3D.new()
	pile.multimesh = tokens
	pile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pile.material_override = material
	add_child(pile)

func place_roll(i: int, pos: Vector3, yaw: float) -> void:
	tokens.set_instance_transform(i,Transform3D(Basis(Vector3.UP,yaw),pos))

func put(key: String, x: float,y: float,z: float, scale_by := Vector3.ONE, yaw := 0.0) -> void:
	var chunk := floori(x/14)
	if street: chunk = floori(-z/(block_size*2))
	elif key in ["den","salon","wash","kitchen_set","store"] or (absf(z)>7.6 and key in ["tim_home","garage","tool_shed","cottage","bungalow","duplex","treehouse","oak","fir","maple"]):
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
			for i in list.size(): batch.set_instance_transform(i,list[i])
			var node := MultiMeshInstance3D.new()
			node.name = key+"_"+str(chunk)
			node.multimesh = batch
			if chunk>500: node.layers = 1 << (8 if chunk<1500 else 9)
			if key=="contact":
				node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			else:
				node.material_override = interior if key in ["den","salon","kitchen_set","wash","store"] else material
			node.lod_bias = .34 if mobile else .66
			if key in ["grass","daisies","hedge","pumpkins","flower_box","mailbox","path","sidewalk","lawn","bank","hills"] or mobile:
				node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			host.add_child(node)
	chunks.clear()

func grounds(course: Dictionary, get_floor: Callable) -> void:
	var garden: Dictionary = course.garden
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
			var wide: bool = r>course.orbit.span[0] and l<course.orbit.span[1]
			if wide:
				put("bank",x,a[1],0,Vector3(length/4,1,2.25))
				put("lawn",x,a[1]+.151,16,Vector3(length/6,19,2.46))
			else:
				put("bank",x,a[1],0,Vector3(length/4,1,1))
			put("path",x,a[1],0,Vector3(length/4,1,1))
			put("lawn",x,a[1]+.151,-7,Vector3(length/6,19,1.012))
			put("lawn",x,a[1]+.151,-16,Vector3(length/6,19,2.1))
			if j%2==0:
				put("grass",x,a[1]+.01,2.03 if not wide else 6.78,Vector3.ONE*.72)
			if j%3==1 and not wide:
				put("daisies",x,a[1]+.02,3.54,Vector3.ONE*.67)
	if course.id=="w01_l3":
		for ledge in course.ledges:
			var x := float(ledge[0])
			var y := float(ledge[1])
			for dir in [-1,1]:
				var px: float = x+dir*ledge[2]*.38
				put("post",px,y-.19,-.97,Vector3(1,y-get_floor.call(px),1))
	for a in garden.props:
		var y := float(get_floor.call(a[1]))
		if a.size()>5: y = a[5]
		put(a[0],a[1],y,a[2],Vector3.ONE*a[3],a[4])
		var radius := Vector3.ZERO
		match a[0]:
			"oak","maple","fir","treehouse": radius = Vector3(2.45,1,1.45)
			"hedge","flower_box","pumpkins": radius = Vector3(2,1,.84)
			"tim_home","cottage","duplex","bungalow","garage": radius = Vector3(6,1,4.8)
			"tool_shed": radius = Vector3(3,1,2.2)
		if radius!=Vector3.ZERO: put("contact",a[1],y+.016,a[2],radius*a[3],a[4])
	for row in garden.fences:
		var count := maxi(1,roundi((row[2]-row[1])/4.0))
		var w := float(row[2]-row[1])/count
		for j in count:
			var x: float = row[1]+(j+.5)*w
			put(row[0],x,get_floor.call(x),row[3],Vector3(w/4.0,1,1))
	for i in range(floori(begin/16)-1,ceili(end/16)+1):
		put("hills",i*16,-2,-31,Vector3(1.13,1.8+.46*sin(i),1.1))
	bake(self)

func neighborhood(host: Node3D, layout: Dictionary) -> void:
	# Two static blocks of houses wrap outside the camera frustum. No spawning in the race.
	street = host
	block_size = layout.spacing
	loop = layout.houses.size()*block_size
	for section in 2:
		var block := Node3D.new()
		block.name = "Street"+str(section)
		block.position.z = -loop*section
		block.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		host.add_child(block)
		for j in layout.houses.size():
			var z: float = -j*block_size
			put("road",0,0,z,Vector3(1,1,block_size/16))
			for i in [-1,1]:
				var angle: float = -90.0*i
				var index: int = j if i<0 else posmod(j+3,layout.houses.size())
				var home: String = layout.houses[index]
				var tree: String = layout.trees[index]
				put("lawn",i*14,-.035,z,Vector3(2.44,1,block_size/6))
				put(home,i*15.3,0,z,Vector3.ONE,angle)
				put("contact",i*15.3,-.012,z,Vector3(5,1,6))
				put("contact",i*10.4,-.012,z+block_size*.39,Vector3(2.1,1,1.6))
				put(tree,i*10.4,0,z+block_size*.39,Vector3.ONE*(.68+index%3*.08),angle)
				for m in [-1,1]:
					put("picket" if j%3 else "rails",i*8.46,.0,z+m*block_size*.31,Vector3(1.47,1,1),angle)
				put("hedge",i*9.39,0,z-3.5,Vector3.ONE,angle)
				if index%3==0: put("lamp_post",i*7.42,.16,z+3.45,Vector3.ONE,angle)
				put("path",i*9.77,.0,z,Vector3.ONE,0)
				if j%2==0: put("mailbox",i*8.23,.04,z-1.6,Vector3.ONE,angle)
		bake(block)

func scroll(z: float) -> void:
	var current := floori((-z-block_size*2)/loop)
	if current==last_block: return
	last_block = current
	for i in 2:
		var k := current+posmod(i-current,2)
		street.get_node("Street"+str(i)).position.z = -k*loop


func rooms(course: Dictionary, get_floor: Callable) -> void:
	var area: Dictionary = course.orbit
	for n in range(-1,ceili(course.exit/12.0)+2):
		var x := n*12.0
		var stage := int(course.cp.filter(func(v):return x>=v).size())
		var options: Array = course.sets[stage]
		var mesh: String = options[posmod(n,options.size())]
		var wide: bool = x>area.span[0]-7 and x<area.span[1]+7
		var y := float(get_floor.call(x))
		put(mesh,x,y,-11.7 if wide else -6.2)
		if wide: put(mesh,x,y,11.7,Vector3.ONE,180)
	for i in course.steps.size():
		var a: Array = course.steps[i]
		var l := -21.0 if i==0 else float(a[0])
		var r := float(course.steps[i+1][0]) if i+1<course.steps.size() else float(course.exit)+6
		var w := (r-l)/ceili((r-l)/4)
		var wide: bool = r>area.span[0] and l<area.span[1]
		for j in ceili((r-l)/4):
			var x := l+(j+.5)*w
			var rows := 6 if wide else 2
			for row in rows:
				var z := (row-2.5)*4 if wide else (row-1)*4.0
				put("boards",x,a[1]+.006,z,Vector3(w/4,1,1))
				if row==0 or row==rows-1:
					put("fascia",x,a[1],z,Vector3(w/4,1,1))
				else:
					put("post",x,a[1]-.40,z,Vector3(w/.21,16,4/.21))
	bake(self)

func branch(area: Dictionary, kit, get_floor: Callable) -> void:
	for a in area.decks:
		var h := float(get_floor.call(a[0]))
		var body: StaticBody3D = kit.solid(a[0],h+a[2],a[3],.22,true)
		body.position.z = a[1]
		(body.get_child(0).shape as BoxShape3D).size.z = 2.4
		add_deck(a[0],h+a[2],a[1],a[3])
		for sign_x in [-1,1]:
			for sign_z in [-1,1]:
				put("post",a[0]+sign_x*a[3]*.4,h+a[2]-.16,a[1]+sign_z*.88,Vector3(1,a[2],1))
		put("contact",a[0],h+.073,a[1],Vector3(a[3]*.78,1,2.4))
	bake(self)


func add_deck(x: float, y: float, z: float, width: float) -> void:
	var v := model("deck")
	v.position = Vector3(x,y,z)
	v.scale.x = width/3
	add_child(v)
	var size := Vector3(width,.32,2.4)
	decks.append({"view":v,"bounds":AABB(v.position-size*Vector3(.5,1,.5),size).grow(.12)})

func clear_sightline(player: Vector3, eye: Vector3) -> void:
	# A one-way platform has no active collider while Tim walks underneath it.
	for entry in decks:
		var v: MeshInstance3D = entry.view
		var occluded := false
		if player.y+.2<v.position.y and absf(player.x-v.position.x)<18:
			var bounds: AABB = entry.bounds
			occluded = bounds.intersects_segment(player+Vector3.UP*.43,eye)!=null or bounds.intersects_segment(player+Vector3.UP*1.12,eye)!=null
		v.material_override = ghost if occluded else material
		v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if mobile or occluded else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

