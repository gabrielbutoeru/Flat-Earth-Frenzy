@tool
class_name HologramPlatform
extends BasePlatform
## Piattaforma Ologramma Glitch: reticolo ciano semitrasparente con un
## proiettore metallico sotto e righe di disturbo che scorrono.
## Alterna "solid_time" secondi solida e "ghost_time" secondi intangibile;
## mezzo secondo prima di ogni cambio sfarfalla e fa un bip.
## Con "phase" piattaforme vicine si alternano (0,5 = opposte).
## Il nodo sta al centro della superficie superiore.

@export var size := Vector3(3.0, 0.4, 3.0):
	set(v):
		size = v
		_rebuild()
@export var solid_time := 2.0
@export var ghost_time := 2.0
@export var warn_time := 0.5
@export_range(0.0, 1.0, 0.01) var phase := 0.0
@export var color := Color(0.3, 0.95, 1.0)
## A tempo di musica: i tempi (in secondi) si contano sulla griglia del
## ritmo del livello (es. 1,3636 = una battuta a 176 BPM).
@export var beat_sync := false

const SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_add;
uniform vec4 color : source_color;
uniform float strength = 1.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float scan = 0.45 + 0.55 * step(0.5, fract(wp.y * 9.0 - TIME * 1.6));
	float line = step(0.93, fract(wp.y * 2.5 + TIME * 0.7));
	ALBEDO = color.rgb * (scan + line);
	ALPHA = color.a * strength * (scan + line * 0.5);
}
"""

static var _shader: Shader

var solid := true
var _t := 0.0
var _col: CollisionShape3D
var _visual: Node3D
var _fill_mat: ShaderMaterial
var _edge_mat: StandardMaterial3D
var _warned := false


func _build() -> void:
	_col = add_box_collision(size, Vector3(0, -size.y * 0.5, 0))
	_visual = Node3D.new()
	add_child(_visual)
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER
	_fill_mat = ShaderMaterial.new()
	_fill_mat.shader = _shader
	_fill_mat.set_shader_parameter("color", Color(color, 0.22))
	var fill := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = _fill_mat
	fill.mesh = bm
	fill.position.y = -size.y * 0.5
	fill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_visual.add_child(fill)
	# Spigoli e reticolo in cima.
	_edge_mat = StandardMaterial3D.new()
	_edge_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_edge_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_edge_mat.albedo_color = Color(color, 0.95)
	var t := 0.05
	var h := size * 0.5
	for sy in [0.0, -size.y]:
		for sz in [-1.0, 1.0]:
			_edge(Vector3(size.x + t, t, t), Vector3(0, sy, h.z * sz))
		for sx in [-1.0, 1.0]:
			_edge(Vector3(t, t, size.z + t), Vector3(h.x * sx, sy, 0))
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_edge(Vector3(t, size.y, t), Vector3(h.x * sx, -h.y, h.z * sz))
	var n := int(size.x / 0.75)
	for i in range(1, n):
		_edge(Vector3(0.025, 0.01, size.z), Vector3(-h.x + size.x * i / n, 0.0, 0))
	n = int(size.z / 0.75)
	for i in range(1, n):
		_edge(Vector3(size.x, 0.01, 0.025), Vector3(0, 0.0, -h.z + size.z * i / n))
	# Proiettore (sempre visibile, non fa parte dell'ologramma).
	var metal := BaseEnemy.mat(Color(0.45, 0.47, 0.52), 0.35, 0.7)
	BaseEnemy.part(self, "cyl", Vector3(0.28, 0.3, 0.2), metal, Vector3(0, -size.y - 0.2, 0))
	BaseEnemy.part(self, "sphere", Vector3(0.12, 0.1, 0), BaseEnemy.glow(color, 2.0), Vector3(0, -size.y - 0.04, 0))


func _edge(s: Vector3, p: Vector3) -> void:
	var e := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = s
	bm.material = _edge_mat
	e.mesh = bm
	e.position = p
	e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_visual.add_child(e)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var period := solid_time + ghost_time
	if beat_sync:
		_t = Game.rhythm_seconds()
	else:
		_t += delta
	var t := fmod(_t + phase * period, period)
	var now_solid := t < solid_time
	var to_change := (solid_time - t) if now_solid else (period - t)
	if now_solid != solid:
		_set_solid(now_solid)
	var warn := to_change < warn_time
	if warn and not _warned:
		_warned = true
		Sfx.play_at(self, Sfx.tone(1500.0 if solid else 1000.0, 0.09, 0.0, 0.2), 16.0)
	elif not warn:
		_warned = false
	# Sfarfallio di avviso.
	_visual.visible = not warn or fmod(to_change, 0.1) > 0.04
	_visual.position.x = (sin(_t * 90.0) * 0.04) if warn else 0.0


func _set_solid(value: bool) -> void:
	solid = value
	_col.set_deferred("disabled", not value)
	_fill_mat.set_shader_parameter("strength", 1.0 if value else 0.25)
	_edge_mat.albedo_color.a = 0.95 if value else 0.2
