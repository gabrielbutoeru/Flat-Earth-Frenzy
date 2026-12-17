extends RefCounted

static func wear(rig: CharacterRig, space: Node3D, hat: Node3D, key: String) -> void:
	if key not in ["yule","scout"]: return
	for part in hat.get_children(): part.hide()
	var cap := load("res://assets/atelier/"+key+"_cap.gltf").instantiate() as Node3D
	hat.add_child(cap)
	cap.rotation.y = PI
	cap.position = Vector3(0,-.071,.068)
	var winter := key=="yule"
	var piece := load("res://assets/atelier/"+("yule_scarf" if winter else "scout_pack")+".gltf").instantiate() as Node3D
	var offset := Vector3(0,.104,.035) if winter else Vector3(0,.046,.262)
	rig.attach(piece,"UpperChest",Transform3D(Basis.IDENTITY,offset),space)
	# Paint the knit pattern onto a private copy. Keep Tim's original skin weights.
	for node in rig.model.find_children("*","MeshInstance3D",true,false):
		var body := node as MeshInstance3D
		if body.mesh.get_surface_count()!=1: continue
		var m := body.get_active_material(0) as BaseMaterial3D
		if not m or not m.albedo_texture or not m.albedo_texture.resource_path.contains("tim_foil"): continue
		var arrays := body.mesh.surface_get_arrays(0)
		var colors := PackedColorArray()
		for v: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
			var shirt := smoothstep(.166,.201,v.y)*(1-smoothstep(.327,.376,v.y))
			shirt *= 1-smoothstep(.183,.23,absf(v.x))
			colors.append(Color(shirt,v.y,v.x+.5))
		arrays[Mesh.ARRAY_COLOR] = colors
		var copy := ArrayMesh.new()
		copy.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},body.mesh.surface_get_format(0)&Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
		var shader := ShaderMaterial.new()
		shader.shader = preload("res://home/jumper.gdshader")
		shader.set_shader_parameter("fabric",m.albedo_texture)
		shader.set_shader_parameter("winter",winter)
		shader.set_shader_parameter("dye",Color("ce1832" if winter else "19758b"))
		body.mesh = copy
		body.material_override = shader

static func mannequin(view: SubViewport,key: String) -> Node3D:
	var base := Node3D.new()
	view.add_child(base)
	var tim := preload("res://assets/tim_foil/tim_foil.fbx").instantiate() as Node3D
	base.add_child(tim)
	tim.scale = Vector3.ONE*1.53
	tim.rotation.y = PI
	var rig := CharacterRig.new()
	base.add_child(rig)
	rig.setup(tim)
	rig.head_tilt.arm_weight = 1
	var hat := preload("res://objects/foil_hat.tscn").instantiate() as Node3D
	rig.attach(hat,"Head",Transform3D(Basis.from_euler(Vector3(-.087,0,.07)),Vector3.UP*.8),base)
	wear(rig,base,hat,key)
	rig.play("Idle_A")
	return base
