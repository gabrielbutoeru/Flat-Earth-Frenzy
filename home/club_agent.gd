extends "res://enemies/agent_redact.gd"
## Campaign adapter. Keep Redact's patrol, telegraph, straight rush, recovery and hitbox.
var stage
var undercover := false
var origin: Vector3
var home_yaw: float
var projection := ShaderMaterial.new()
var span := Vector2.ZERO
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

func _reaction(alerted: bool) -> void:
	# The cone and original glasses animation signal the charge without floating text.
	if alerted and stage.idx==2: stage.failed = true

func _sees(player: Player) -> bool:
	return player!=null and not stage.hidden and player.position.x>=span.x and player.position.x<span.y and super(player)

func _physics_process(delta: float) -> void:
	if stage.stopped or _dead: return
	hurtbox.harmful = not stage.hidden
	super(delta*(.18 if stage.chain>0 else 1.0))
	if position.x<span.x or position.x>=span.y: update_span()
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
	position = origin
	rotation.y = home_yaw
	_yaw = home_yaw
	velocity = Vector3.ZERO
	_route.resume_from(position)
	_set_state(State.PATTUGLIA)
	reset_physics_interpolation()

func _defeat() -> void:
	if _dead: return
	super()
	awakened.emit()
