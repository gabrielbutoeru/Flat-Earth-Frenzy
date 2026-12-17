extends "res://enemies/agent_redact.gd"
## Campaign adapter. Keep Redact's patrol, telegraph, straight rush, recovery and hitbox.
var stage
var undercover := false
var origin: Vector3
var home_yaw: float
var projection := ShaderMaterial.new()
var span := Vector2.ZERO
var listen := 0.0
var sound: Vector3
signal awakened

func _ready() -> void:
	origin = position
	home_yaw = rotation.y
	super()
	_cone.position.y = .105
	projection.shader = preload("res://home/patrol.gdshader")
	projection.set_shader_parameter("sight",view_distance)
	_cone.material_override = projection
	update_span()
	plan_route()
	stage.art.add_shadow(self,.81,.079)
	if undercover: dress.call_deferred()

func dress() -> void:
	if not is_inside_tree() or _dead: return
	for piece in _agent.find_children("*","MeshInstance3D",true,false):
		var original := piece.get_active_material(0) as BaseMaterial3D
		if not original or not original.albedo_texture: continue
		var cardigan := ShaderMaterial.new()
		cardigan.shader = preload("res://home/cardigan.gdshader")
		cardigan.set_shader_parameter("uniform_map",original.albedo_texture)
		piece.material_override = cardigan
	var skeleton := _rig.skeleton
	var head := skeleton.find_bone("Head")
	if head<0: return
	var hat := stage.art.model("cloche") as MeshInstance3D
	var mount := BoneAttachment3D.new()
	mount.bone_name = "Head"
	skeleton.add_child(mount)
	mount.add_child(hat)
	var pivot := skeleton.global_transform*skeleton.get_bone_global_rest(head)
	hat.global_transform = Transform3D(global_basis,pivot.origin+Vector3.UP*.525)
	var book := stage.art.model("novel") as MeshInstance3D
	_rig.attach(book,"LeftHand",Transform3D(Basis(Vector3.UP,PI),Vector3(.034,-.012,-.11)),model)

func update_span() -> void:
	span = Vector2(-5,stage.d.exit+5)
	for step in stage.d.steps:
		if step[0]>position.x:
			span.y = step[0]
			break
		span.x = step[0]
	projection.set_shader_parameter("span",span)

func plan_route() -> void:
	var path: Array = stage.d.get("guest_routes",{}).get(str(int(origin.x)),[])
	if not path.is_empty():
		var legs: Array[Vector3] = []
		for pt in path: legs.append(Vector3(pt[0]-origin.x,0,pt[1]-origin.z))
		_route.setup(Transform3D(Basis.IDENTITY,origin),EnemyRoutine.Kind.PERCORSO,0,legs,false,stage.c.patrol_wait)
		return
	# Keep every corner on this landing, even at the edge of a camera blend.
	var left := span.x+.67
	var right := span.y-.67
	if stage.d.has("forecourt") and origin.x>=stage.d.forecourt[0]:
		left = maxf(left,stage.d.forecourt[0]+.5)
		right = minf(right,stage.d.forecourt[1]-.5)
	var dest := maxf(left,origin.x-routine_distance)
	if origin.x-dest<1.1: dest = minf(right,origin.x+routine_distance)
	var width := minf(stage.depth_at(origin.x),stage.depth_at(dest))
	# Shorten the first leg if the long leg would leave an open room.
	if stage.depth_at(origin.x)>1.3 and width<1.3:
		var other := minf(right,origin.x+routine_distance)
		dest = other if stage.depth_at(other)>1.3 and other-origin.x>1 else lerpf(origin.x,dest,.52)
		width = minf(stage.depth_at(origin.x),stage.depth_at(dest))
	var points: Array[Vector3] = [Vector3(dest-origin.x,0,0)]
	if width>1.3:
		var side := minf(stage.c.patrol_depth,width-.42)
		if origin.z>0 or (origin.z==0 and int(origin.x)%2==0): side *= -1
		if origin.z<0: side = minf(0,origin.z+stage.c.patrol_depth)
		points.append(Vector3(dest-origin.x,0,side-origin.z))
		points.append(Vector3(0,0,side-origin.z))
	_route.setup(Transform3D(Basis.IDENTITY,origin),EnemyRoutine.Kind.PERCORSO,0,points,points.size()==1,stage.c.patrol_wait)

func _reaction(alerted: bool) -> void:
	# The cone and original glasses animation signal the charge without floating text.
	if alerted and stage.idx==2: stage.failed = true

func _sees(player: Player) -> bool:
	return player!=null and not stage.hidden and player.position.x>=span.x and player.position.x<span.y and super(player)

func hear(where: Vector3) -> void:
	if _state!=State.PATTUGLIA or _dead: return
	sound = where
	listen = stage.c.listen_s
	_route._wait = maxf(_route._wait,listen)

func _physics_process(delta: float) -> void:
	if stage.stopped or _dead: return
	hurtbox.harmful = not stage.hidden
	if listen>0 and _state==State.PATTUGLIA:
		listen = maxf(0,listen-delta)
		turn_towards(yaw_to(sound),delta,turn_speed)
	else: listen = 0
	super(delta*(.18 if stage.chain>0 else 1.0))
	if _route.ping_pong:
		position.z = origin.z
		velocity.z = 0
		if _state==State.CARICA: _charge_dir = Vector3.RIGHT*signf(_charge_dir.x)
	if position.x<span.x+.34 or position.x>span.y-.34:
		position.x = clampf(position.x,span.x+.34,span.y-.34)
		if _state==State.CARICA: _set_state(State.FIATONE)
	projection.set_shader_parameter("alert",_state==State.OCCHIALI)
	if stage.d.has("forecourt") and origin.x>=stage.d.forecourt[0]:
		var zone: Array = stage.d.forecourt
		var clamped := clampf(position.x,zone[0],zone[1])
		if clamped!=position.x:
			position.x = clamped
			if _state==State.CARICA: _set_state(State.FIATONE)
			elif _state==State.PATTUGLIA: _route.advance()
	var limit: float = stage.depth_at(position.x)
	position.z = clampf(position.z,-limit,limit)
	if limit==0: velocity.z = 0

func restart_patrol() -> void:
	listen = 0
	position = origin
	rotation.y = home_yaw
	_yaw = home_yaw
	velocity = Vector3.ZERO
	plan_route()
	_set_state(State.PATTUGLIA)
	reset_physics_interpolation()

func _defeat() -> void:
	if _dead: return
	super()
	awakened.emit()
