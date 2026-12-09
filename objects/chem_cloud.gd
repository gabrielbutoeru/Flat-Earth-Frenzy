@tool
class_name ChemCloud
extends BasePlatform
## Nuvola di Scie Chimiche (Mondo 2, Megalopoli): un ammasso denso color
## lavanda con particelle scintillanti dentro. Regge Tim per "hold_time"
## secondi dal primo contatto (intanto sbiadisce e trema), poi si dissolve
## (niente più collisione) e si riforma dopo "reform_time" secondi.
## Il nodo sta al centro della superficie superiore.

@export var radius := 1.6:
	set(v):
		radius = v
		_rebuild()
@export var hold_time := 1.5
@export var reform_time := 3.0
@export var color := Color(0.68, 0.5, 0.95)

enum State { FERMA, CEDE, SPARITA }

var _state := State.FERMA
var _t := 0.0
var _col: CollisionShape3D
var _visual: Node3D
var _mat: StandardMaterial3D
var _sparkles: CPUParticles3D
var _bob := 0.0


func _build() -> void:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = 0.6
	_col = CollisionShape3D.new()
	_col.shape = shape
	_col.position.y = -0.3
	add_child(_col)
	_visual = Node3D.new()
	add_child(_visual)
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = color
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.roughness = 1.0
	_mat.rim_enabled = true
	_mat.rim = 0.35
	_mat.rim_tint = 0.8
	_mat.emission_enabled = true
	_mat.emission = color * 0.2
	var rng := RandomNumberGenerator.new()
	rng.seed = int(radius * 100.0) + 3
	# Sbuffi: un anello di sfere attorno a una sfera centrale schiacciata.
	var core := BaseEnemy.part(_visual, "sphere", Vector3(radius * 0.85, 0, 0), _mat, Vector3(0, -0.25, 0))
	core.scale = Vector3(1.0, 0.45, 1.0)
	var n := int(5 + radius * 2.0)
	for i in n:
		var a := TAU * i / n + rng.randf_range(-0.2, 0.2)
		var r := rng.randf_range(0.4, 0.62) * radius
		var d := radius - r * 0.6
		var puff := BaseEnemy.part(_visual, "sphere", Vector3(r, 0, 0), _mat,
			Vector3(sin(a) * d, -0.2 + rng.randf_range(-0.1, 0.12), cos(a) * d))
		puff.scale = Vector3(1.0, 0.7, 1.0)
	for i in 3:
		var a := rng.randf() * TAU
		BaseEnemy.part(_visual, "sphere", Vector3(radius * 0.45, 0, 0), _mat,
			Vector3(sin(a) * radius * 0.3, 0.0, cos(a) * radius * 0.3)).scale = Vector3(1.0, 0.55, 1.0)
	# Scintille dentro.
	_sparkles = CPUParticles3D.new()
	_sparkles.amount = 14
	_sparkles.lifetime = 1.2
	_sparkles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_sparkles.emission_sphere_radius = radius * 0.8
	_sparkles.gravity = Vector3(0, 0.3, 0)
	_sparkles.initial_velocity_min = 0.0
	_sparkles.initial_velocity_max = 0.2
	var sm := SphereMesh.new()
	sm.radius = 0.05
	sm.height = 0.1
	sm.radial_segments = 4
	sm.rings = 2
	sm.material = BaseEnemy.glow(Color(1.0, 0.9, 1.0), 3.0)
	_sparkles.mesh = sm
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0))
	curve.add_point(Vector2(0.5, 1))
	curve.add_point(Vector2(1, 0))
	_sparkles.scale_amount_curve = curve
	_sparkles.position.y = -0.2
	_visual.add_child(_sparkles)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_bob += delta
	match _state:
		State.FERMA:
			_visual.position = Vector3(0, sin(_bob * 1.3) * 0.05, 0)
			if player_on_top():
				_state = State.CEDE
				_t = 0.0
				Sfx.play_at(self, Sfx.noise(hold_time, 1.5, 0.18, 9), 14.0)
		State.CEDE:
			_t += delta
			var k := _t / hold_time
			_mat.albedo_color.a = lerpf(1.0, 0.35, k)
			_visual.position = Vector3(sin(_t * 40.0) * 0.04 * k, -k * 0.15, 0)
			_visual.scale = Vector3.ONE * (1.0 - k * 0.12)
			if _t >= hold_time:
				_state = State.SPARITA
				_t = 0.0
				_col.set_deferred("disabled", true)
				var tw := create_tween().set_parallel()
				tw.tween_property(_visual, "scale", Vector3(1.4, 0.2, 1.4), 0.3)
				tw.tween_property(_mat, "albedo_color:a", 0.0, 0.3)
				_sparkles.emitting = false
		State.SPARITA:
			_t += delta
			if _t >= reform_time:
				_reform()


func _reform() -> void:
	_state = State.FERMA
	_col.set_deferred("disabled", false)
	_sparkles.emitting = true
	_visual.position = Vector3.ZERO
	var tw := create_tween().set_parallel()
	_visual.scale = Vector3.ONE * 0.2
	tw.tween_property(_visual, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_mat, "albedo_color:a", 1.0, 0.3)
