@tool
class_name RailTrack
extends Path3D
## Binario metallico luminoso sospeso nel vuoto, con un carrello industriale
## (bordi smussati) che ci scorre sopra: la piattaforma su cui salire.
## Il percorso è la curva di questo Path3D (si modifica nell'editor);
## il carrello lo segue con un PathFollow3D.
## - COSTANTE: va avanti e indietro da solo, con una sosta ai capolinea.
## - AL_CONTATTO: aspetta al primo capolinea finché Tim non ci sale sopra,
##   poi parte; arrivato in fondo, se Tim scende torna indietro.

enum Mode { COSTANTE, AL_CONTATTO }

@export var mode := Mode.COSTANTE
@export var speed := 3.0
## Sosta ai capolinea (s).
@export var wait_time := 1.0
## Dimensioni del carrello (la superficie su cui si sta è in cima).
@export var cart_size := Vector3(3.0, 0.5, 2.6):
	set(v):
		cart_size = v
		_rebuild()
@export var rail_color := Color(0.35, 0.9, 1.0):
	set(v):
		rail_color = v
		_rebuild()

## Il binario passa così sotto la superficie del carrello.
const RAIL_DROP := 0.75

var cart: BasePlatform
var _follow: PathFollow3D
var _dir := 1.0
var _wait := 0.0
var _rider_t := 0.0  # da quanto tempo Tim è sopra (o giù, se negativo)
var _moving := false


func _ready() -> void:
	_rebuild()
	if not Engine.is_editor_hint():
		_moving = mode == Mode.COSTANTE
		_wait = wait_time
	elif not curve_changed.is_connected(_rebuild):
		curve_changed.connect(_rebuild)


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for child in get_children():
		if child.owner == null:
			remove_child(child)
			child.queue_free()
	if curve == null or curve.point_count < 2:
		return
	_build_rail()
	_follow = PathFollow3D.new()
	_follow.rotation_mode = PathFollow3D.ROTATION_NONE
	_follow.loop = false
	add_child(_follow)
	# Il carrello non è figlio del PathFollow3D: lo si sposta a mano ogni frame,
	# così la sua collisione (e chi ci sta sopra) lo segue sempre.
	cart = BasePlatform.new()
	cart.name = "Cart"
	add_child(cart)
	cart.position = curve.sample_baked(0.0) + Vector3.UP * RAIL_DROP
	_build_cart()


func _build_rail() -> void:
	var glow := BaseEnemy.glow(rail_color, 1.6)
	var metal := BaseEnemy.mat(Color(0.4, 0.42, 0.46), 0.35, 0.7)
	var length := curve.get_baked_length()
	var n := maxi(int(length / 0.8), 1)
	var prev := curve.sample_baked(0.0)
	for i in range(1, n + 1):
		var p := curve.sample_baked(length * i / n)
		var seg := p - prev
		var mid := (p + prev) * 0.5
		var rail := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.12, 0.12, seg.length() + 0.02)
		bm.material = glow
		rail.mesh = bm
		rail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(rail)
		if seg.length() > 0.001:
			rail.transform = Transform3D(Basis.looking_at(seg, Vector3.UP if absf(seg.normalized().y) < 0.95 else Vector3.FORWARD), mid)
		# Traversine metalliche ogni tanto.
		if i % 2 == 0:
			var tie := MeshInstance3D.new()
			var tm := BoxMesh.new()
			tm.size = Vector3(0.5, 0.06, 0.12)
			tm.material = metal
			tie.mesh = tm
			add_child(tie)
			tie.transform = rail.transform.translated_local(Vector3(0, -0.08, 0))
		prev = p
	# Capolinea.
	for t in [0.0, length]:
		BaseEnemy.part(self, "sphere", Vector3(0.2, 0, 0), glow, curve.sample_baked(t))


func _build_cart() -> void:
	var s := cart_size
	var shape := BoxShape3D.new()
	shape.size = s
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position.y = -s.y * 0.5
	cart.add_child(col)
	var body := BaseEnemy.mat(Color(0.42, 0.45, 0.5), 0.5, 0.5)
	var edge := BaseEnemy.mat(Color(0.98, 0.75, 0.12), 0.5)
	var dark := BaseEnemy.mat(Color(0.18, 0.19, 0.22), 0.6, 0.4)
	# Pianale con bordi smussati (cilindri lungo gli spigoli superiori).
	BaseEnemy.part(cart, "box", Vector3(s.x - 0.2, s.y, s.z - 0.2), body, Vector3(0, -s.y * 0.5, 0))
	BaseEnemy.part(cart, "box", Vector3(s.x, s.y - 0.2, s.z), body, Vector3(0, -s.y * 0.5 - 0.1, 0))
	for sz in [-1.0, 1.0]:
		BaseEnemy.part(cart, "cyl", Vector3(0.1, s.x - 0.2, 0), edge, Vector3(0, -0.1, (s.z * 0.5 - 0.1) * sz), Vector3(0, 0, 90))
	for sx in [-1.0, 1.0]:
		BaseEnemy.part(cart, "cyl", Vector3(0.1, s.z - 0.2, 0), edge, Vector3((s.x * 0.5 - 0.1) * sx, -0.1, 0), Vector3(90, 0, 0))
		for sz in [-1.0, 1.0]:
			BaseEnemy.part(cart, "sphere", Vector3(0.1, 0, 0), edge, Vector3((s.x * 0.5 - 0.1) * sx, -0.1, (s.z * 0.5 - 0.1) * sz))
	# Ganascia che abbraccia il binario, con le ruote.
	BaseEnemy.part(cart, "box", Vector3(0.5, RAIL_DROP - s.y + 0.1, 0.9), dark, Vector3(0, -(s.y + RAIL_DROP) * 0.5 - 0.05, 0))
	for sz in [-0.3, 0.3]:
		BaseEnemy.part(cart, "cyl", Vector3(0.12, 0.42, 0), dark, Vector3(0, -RAIL_DROP + 0.12, sz), Vector3(0, 0, 90))
	BaseEnemy.part(cart, "sphere", Vector3(0.09, 0, 0), BaseEnemy.glow(rail_color, 2.0), Vector3(0, -0.04, -(s.z * 0.5 - 0.3)))


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or _follow == null:
		return
	var length := curve.get_baked_length()
	var rider := cart.player_on_top() != null
	_rider_t = maxf(_rider_t, 0.0) + delta if rider else minf(_rider_t, 0.0) - delta
	if mode == Mode.AL_CONTATTO and not _moving:
		var at_start := _follow.progress <= 0.01
		if at_start and _rider_t > 0.35:
			_dir = 1.0
			_moving = true
		elif not at_start and _rider_t < -1.5:
			_dir = -1.0
			_moving = true
	elif mode == Mode.COSTANTE and _wait > 0.0:
		_wait -= delta
		return
	if not _moving:
		return
	_follow.progress = clampf(_follow.progress + _dir * speed * delta, 0.0, length)
	cart.position = _follow.position + Vector3.UP * RAIL_DROP
	if _follow.progress <= 0.0 or _follow.progress >= length:
		if mode == Mode.COSTANTE:
			_dir = -_dir
			_wait = wait_time
		else:
			_moving = false
