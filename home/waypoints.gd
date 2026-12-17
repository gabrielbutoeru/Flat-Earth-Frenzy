extends Node3D
## Physical exits and animated, text-free checkpoint markers for the campaign.
var flags := {}
var stage
var gate: Node3D
const HALF_GAP := 1.65
const CLEARANCE := 4.30
const LOW := .29
const HIGH := 2.24

func setup(level) -> void:
	stage = level
	var d: Dictionary = level.d
	for i in d.cp.size():
		var x: float = d.cp[i]
		if x<=0: continue # Driving checkpoints are on the HUD.
		var pole := Node3D.new()
		add_child(pole)
		pole.position = Vector3(x,level.ground(x),d.flag_z[i] if d.has("flag_z") else -1.72)
		pole.rotation.y = -1.02 if level.depth_at(x)>2 else 0
		level.kit.part(pole,"203552",0,1.56,0,.112,3.12,.112)
		level.kit.part(pole,"23314a",0,.088,0,.49,.176,.49)
		level.kit.part(pole,"e19134",0,.20,0,.32,.10,.32)
		level.kit.part(pole,"ffc557",0,3.16,0,.275,.275,.275,"o")
		var flag := Node3D.new()
		pole.add_child(flag)
		flag.position.y = HIGH if i<level.cp else LOW
		for h in [.11,.68]:
			level.kit.part(flag,"ffcf66",0,h,0,.154,.073,.154)
		var cloth := MeshInstance3D.new()
		cloth.mesh = pennant()
		flag.add_child(cloth)
		flags[i+1] = flag
	if not d.has("door"): return
	if d.door[0]!="entry_wall":
		var shutter: Node3D = level.art.model(d.door[0])
		add_child(shutter)
		shutter.position = Vector3(d.exit,level.ground(d.exit),d.door[1])
		return
	gate = Node3D.new()
	add_child(gate)
	gate.position = Vector3(d.exit+d.door[1],level.ground(d.exit),0)
	gate.rotation.y = -PI*.5
	gate.add_child(level.art.model("entry_wall"))
	gate.add_child(level.art.model("entry_light"))
	var leaf: Node3D = level.art.model("entry_leaf")
	gate.add_child(leaf)
	leaf.position = Vector3(-HALF_GAP,0,.49)
	leaf.rotation_degrees.y = -119
	# Match the model aperture. Layer 8 also keeps the orbit camera inside the room.
	for side in [-1,1]:
		block(Vector3(side*(HALF_GAP+5),5.9,0),Vector3(10,12,.84))
	block(Vector3(0,CLEARANCE+4,0),Vector3(3.3,8,.84))
	block(leaf.position+leaf.basis*Vector3(1.61,2.13,0),Vector3(3.22,4.2,.22),leaf.rotation.y)

func block(center: Vector3,size: Vector3,yaw := 0.0) -> void:
	var body := StaticBody3D.new()
	gate.add_child(body)
	body.position = center
	body.rotation.y = yaw
	body.collision_layer = 9
	var hit := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	hit.shape = box
	body.add_child(hit)

func through(pos: Vector3) -> bool:
	if not gate: return true
	var local := gate.to_local(pos)
	return local.z<0 and absf(local.x)<HALF_GAP and local.y>=-.15 and local.y<CLEARANCE

func raise_flag(number: int) -> void:
	if not flags.has(number): return
	var flag: Node3D = flags[number]
	if flag.position.y>=HIGH: return
	var tween := flag.create_tween()
	tween.tween_property(flag,"position:y",HIGH,stage.c.hoist_s).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sfx.play(Sfx.COIN,-9,1.45)

func pennant() -> ArrayMesh:
	# Two-sided folded fabric with a swallowtail cut and a stitched hem.
	var cloth := SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 12:
		for j in 4:
			cloth.set_color(Color("ff4754") if j==0 or j==3 else Color("e11130"))
			for k in [0,1,2,2,1,3]:
				var s: float = (i+k%2)/12.0
				var t: float = [0,.054,.5,.946,1][j+int(k/2.0)]
				var cut := .28*maxf(0,1-absf(t-.5)*2)*s*s*s
				cloth.add_vertex(Vector3(.05+1.31*s-cut,t*.78-.065*s+.052*sin(6*s),.125*sin(7*s)*s))
	cloth.generate_normals()
	var fabric := StandardMaterial3D.new()
	fabric.cull_mode = BaseMaterial3D.CULL_DISABLED
	fabric.vertex_color_use_as_albedo = true
	fabric.vertex_color_is_srgb = true
	fabric.roughness = .86
	cloth.set_material(fabric)
	return cloth.commit()
