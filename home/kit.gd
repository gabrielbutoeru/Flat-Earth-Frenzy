extends Node3D
## Static scenery is batched per room. Moving props share the same mesh cache.
const INK = "192643"
const GOLD = "ffb02e"
const MINT = "51f9c2"
const ROSE = "fa4859"
const MILK = "ffebbc"
const TEAL = "127989"
const WOOD = "974632"
const EDGE = "eb8c45"
var cache := {}
var batches := {}

func shape(color: String, kind: String) -> PrimitiveMesh:
	var id := kind+color
	if cache.has(id): return cache[id]
	var mesh: PrimitiveMesh
	match kind:
		"o":
			mesh = SphereMesh.new()
			mesh.radial_segments = 16
			mesh.rings = 9
		"c":
			mesh = CylinderMesh.new()
			mesh.height = 1
			mesh.radial_segments = 20
		_:
			mesh = BoxMesh.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mat.roughness = .68
	if color in [MINT,GOLD,ROSE,"b2f6ff"]:
		mat.emission_enabled = true
		mat.emission = Color(color)
		mat.emission_energy_multiplier = .38
	mesh.material = mat
	cache[id] = mesh
	return mesh

func part(p: Node3D, color: String, x: float,y: float,z: float,w: float,h: float,d: float,kind := "b",angle := 0.0) -> void:
	var mesh := shape(color,kind)
	var xf := Transform3D(Basis(Vector3.BACK,angle).scaled_local(Vector3(w,h,d)),Vector3(x,y,z))
	if p == self:
		var chunk := floori(x/20)
		if not batches.has(chunk): batches[chunk] = {}
		if not batches[chunk].has(mesh): batches[chunk][mesh] = []
		batches[chunk][mesh].append(xf)
		return
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.transform = xf
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if w<.45 else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	p.add_child(piece)

func bake() -> void:
	for chunk in batches:
		for mesh in batches[chunk]:
			var list: Array = batches[chunk][mesh]
			var batch := MultiMesh.new()
			batch.transform_format = MultiMesh.TRANSFORM_3D
			batch.mesh = mesh
			batch.instance_count = list.size()
			for i in list.size(): batch.set_instance_transform(i,list[i])
			var node := MultiMeshInstance3D.new()
			node.multimesh = batch
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if mesh is BoxMesh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(node)
	batches.clear()

func solid(x: float, top: float, width: float, height: float, thin := false) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = Vector3(x,top-height/2,0)
	var hit := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(width,height,3.8)
	hit.shape = box
	if thin: body.add_to_group("home_ledge")
	body.add_child(hit)
	add_child(body)
	return body

func floor_piece(x: float, top: float, w: float, outside: bool, mode: String) -> void:
	var h := top+7
	var surface := solid(x,top,w,h)
	surface.collision_layer = 9 # Player and camera terrain probe.
	if outside:
		(surface.get_child(0).shape as BoxShape3D).size.z = 18.0
		return
	part(self,INK,x,top-h/2-.07,0,w,h,4)
	part(self,WOOD,x,top-.68,2.01,w,.97,.15)
	part(self,EDGE,x,top-.12,0,w,.24,4.32)
	part(self,MILK,x,top-.04,2.17,w,.08,.08)
	for i in range(ceili(w/2)):
		var px := x-w/2+i*2+.32
		part(self,INK,px,top-.68,2.12,.09,.93,.1)
		part(self,GOLD,px,top-.37,2.19,.1,.1,.1,"o")
	if mode == "boiler":
		part(self,EDGE,x,top-1.6,2.2,.53,w,.53,"c",PI/2)

func room(x: float,y: float,mode: String, idx: int) -> void:
	var house := mode in ["hall","kitchen","lounge","stairs"]
	var wall := ("b9544e" if idx%2 else "21858b") if house else ("31435d" if mode in ["shelves","tunnel","depot"] else "215466")
	part(self,wall,x,y+2,-5,12.05,34,.5)
	for j in 9:
		part(self,"25314b" if not house else "f7b76e",x-5.8+j*1.42,y+3,-4.73,.062,25,.07)
	for j in [-1,1]:
		part(self,INK,x+5.9*j,y+3,-4.4,.43,25,.7)
		part(self,TEAL,x+5.85*j,y+3,-4.01,.12,25,.16)
	part(self,INK,x,y+8.8,-3.4,12.1,.55,2)
	for j in 2:
		part(self,EDGE if j==0 else TEAL,x,y+7.25+j*.52,-3.7,.3,12,.3,"c",PI/2)
		for a in [-4,0,4]: part(self,INK,x+a,y+7.25+j*.52,-3.7,.42,.3,.42,"c",PI/2)
	# Pendant lights and recessed slatted windows
	part(self,INK,x-2,y+7,-2.35,.07,3,.07)
	part(self,GOLD,x-2,y+5.58,-2.35,1.8,.58,1.8,"o")
	part(self,MILK,x-2,y+5.38,-2.35,1.4,.18,1.4,"c")
	part(self,INK,x+2.4,y+4.4,-4.39,4,2.7,.4)
	part(self,"529add",x+2.4,y+4.4,-4.1,3.6,2.32,.21)
	part(self,"b2f6ff",x+2.92,y+4.6,-3.96,1.05,1.05,.08,"o")
	for j in range(4): part(self,INK,x+1+j*.94,y+4.4,-3.83,.1,2.4,.14)
	part(self,EDGE,x+2.4,y+3,-3.9,4.5,.18,.85)
	if mode in ["boiler","laundry","tunnel"]:
		for j in 3:
			var px := x-4.4+j*1.7
			part(self,["cb5831",TEAL,INK][j],px,y+1,-3,1.4,10,1.4,"c")
			for a in 4: part(self,EDGE,px,y-1+a*2,-3,1.62,.21,1.62,"c")
	else:
		for j in range(3):
			part(self,WOOD,x-2.1,y-.77+j*1.7,-3.4,5.8,.17,1.4)
			for a in range(5):
				var px := x-4.22+a*1.07
				var col: String = [EDGE,TEAL,"d06b45",INK,"aa655c"][(j+a+idx)%5]
				part(self,col,px,y+.02+j*1.7,-3.45,1.01,1.34,1)
				part(self,MILK,px,y+.16+j*1.7,-2.93,.44,.24,.05)
				part(self,INK,px,y+.57+j*1.7,-3.44,1.06,.08,1.09)
		for j in [-1,1]: part(self,INK,x-2.1+j*2.7,y+1,-3.15,.22,6,.22)

func prop(kind: String, x: float,y: float,z := 0.0) -> Node3D:
	var p := Node3D.new()
	add_child(p)
	p.position = Vector3(x,y,z)
	match kind:
		"shelf","spring","ramp":
			var w := 8.0 if kind == "ramp" else 4.0
			part(p,INK,0,-.17,0,w,.34,2)
			part(p,GOLD,0,-.06,0,w+.08,.12,2.08)
			part(p,MINT,0,-.19,1.03,w*.44,.14,.12)
			for i in [-1,1]:
				part(p,EDGE,i*(w/2-.2),-.17,0,.4,.36,2.14)
				if kind == "spring": part(p,TEAL,0,-.57,0,.17,2.4,.28,"b",i*.98)
		"panel","poster":
			part(p,GOLD,0,0,0,2.56,2.34,.3)
			part(p,INK,0,0,.2,2.32,2.1,.22)
			part(p,"5089bc",0,0,.36,1.64,1.64,.1,"o")
			part(p,MINT,0,0,.43,2.12,.18,.12,"b",.4)
		"proof","file","recipe","clue":
			var col: String = {"proof":MINT,"file":ROSE,"recipe":GOLD,"clue":"ff6e38"}[kind]
			part(p,col,0,0,0,.87,1.01,.17)
			part(p,MILK,0,0,.102,.68,.85,.05)
			part(p,INK,0,.12,.14,.56,.42,.05)
			part(p,col,0,.1,.18,.26,.26,.04,"o")
			part(p,INK,0,-.24,.15,.43,.06,.02)
		"health","foil":
			var s := .72 if kind == "health" else .32
			part(p,"bbddff",0,0,0,s,s*1.2,s,"c",1.14)
			part(p,ROSE if kind=="health" else "faffff",0,0,0,s*1.04,s*.55,s*1.04,"c",1.14)
		"router","vacuum":
			part(p,INK,0,.43,0,1.72,.69,1.14,"c" if kind=="vacuum" else "b")
			part(p,TEAL,0,.76,0,1.76,.12,1.19,"c" if kind=="vacuum" else "b")
			for i in [-1,1]:
				part(p,ROSE,i*.31,.47,.59,.22,.15,.09,"o")
				if kind=="router": part(p,INK,i*.7,1.22,0,.08,1.08,.08,"c",-.23*i)
		"mom","agent","bowles","sheep","cat":
			var mom := kind=="mom"
			var sheep := kind=="sheep"
			var suit := "975295" if mom else (MILK if sheep else INK)
			for i in [-1,1]:
				part(p,INK,i*.24,.34,0,.32,.68,.45,"c")
				part(p,suit,i*.58,1.07,0,.34,.92,.44,"o",i*.35)
			part(p,suit,0,1.02,0,1.22,1.36,.91,"o")
			part(p,ROSE if not mom else GOLD,0,1.15,.46,.17,.62,.12,"b",.12)
			part(p,WOOD if sheep else "ffa574",0,1.95,0,1.15,1.19,1.09,"o")
			part(p,WOOD if mom else suit,0,2.35,0,1.32,.58,1.23,"o")
			if mom: part(p,WOOD,.31,2.66,-.13,.77,.77,.77,"o")
			for i in [-1,1]:
				part(p,INK,i*.24,1.98,.49,.43,.33,.23,"o")
				part(p,MINT if mom else "6395b4",i*.25,2.04,.59,.21,.08,.05,"o")
				if sheep: part(p,MILK,i*.6,2.2,0,.54,.42,.38,"o")
			part(p,"f57457",0,1.8,.54,.33,.24,.26,"o")
			if kind == "bowles":
				part(p,GOLD,.31,1.19,.42,.26,.29,.12,"o")
				p.scale *= 1.28
			if kind == "cat":
				p.scale *= .48
				for i in [-1,1]: part(p,INK,i*.48,2.58,0,.47,.54,.28,"b",.69)
		"ball","chase":
			part(p,INK,0,0,0,2,2,2,"o")
			for a in [Vector2(-.3,.25),Vector2(.3,.25),Vector2(0,-.3)]:
				part(p,ROSE,a.x,a.y,.94,.33,.33,.11,"o")
			if kind=="chase": p.scale *= 3
		"parked","car","van":
			var paint := INK if kind=="van" else TEAL
			part(p,paint,0,.78,0,2.12,1,4.4)
			part(p,"325779",0,1.56,.36,1.9,.89,2.91)
			part(p,paint,0,2.04,.36,2,.19,3.06)
			part(p,MILK,0,.45,2.22,2.2,.21,.14)
			for i in [-1,1]:
				part(p,ROSE,.78*i,.95,2.21,.42,.33,.08)
				part(p,INK,.75*i,2.49,.6,.05,1,.05,"c",i*.32)
				for j in [-1,1]: part(p,INK,1.04*i,.44,j*1.48,.89,.26,.89,"c",PI/2)
			if kind == "parked": p.rotation.y = -PI/2
		"basket","hay","sofa","curtain","fridge","boiler","shed","trophy","door":
			var h: float = {"sofa":1.5,"basket":1.45,"hay":3.8,"trophy":1.35}.get(kind,4.0)
			var col: String = {"curtain":ROSE,"fridge":MILK,"boiler":EDGE,"hay":GOLD,"trophy":GOLD,"door":TEAL}.get(kind,WOOD)
			part(p,col,0,h/2,0,3.12,h,1.26,"c" if kind in ["basket","boiler","trophy"] else "b")
			for j in 3: part(p,INK,0,h*(.18+.32*j),.65,3,.11,.08)
			part(p,MINT if kind=="door" else GOLD,.9,h*.47,.71,.24,.24,.24,"o")
		_:
			part(p,EDGE,0,.65,0,1.3,1.3,1.26)
			for i in [-1,1]: part(p,WOOD,0,.65,.66,.2,1.67,.1,"b",i*.78)
	return p
