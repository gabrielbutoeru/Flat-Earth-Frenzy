@tool
class_name GrindRail
extends Path3D
## Binario su cui scivolare (alla Sonic): saltaci sopra e Tim ci scorre lungo,
## accelerando in discesa e rallentando in salita. Con il salto si stacca
## (anche per passare da un binario all'altro); in fondo al binario viene
## lanciato in avanti.
## Il percorso è la curva del Path3D: si disegna nell'editor. Il tubo e i
## pali di sostegno si costruiscono da soli (anche nell'editor).

## Raggio del tubo (m).
@export var radius := 0.09:
	set(v):
		radius = v
		_rebuild()
## Distanza tra i pali di sostegno (0 = nessun palo).
@export var post_spacing := 4.0:
	set(v):
		post_spacing = v
		_rebuild()
## Lunghezza dei pali verso il basso (m).
@export var post_length := 3.0:
	set(v):
		post_length = v
		_rebuild()
@export var rail_color := Color(0.85, 0.88, 0.95):
	set(v):
		rail_color = v
		_rebuild()
## Velocità minima e massima di scivolata (m/s).
@export var min_speed := 8.0
@export var max_speed := 24.0
## Spinta verso l'alto quando si arriva in fondo (m/s).
@export var end_launch := 6.0

const SIDES := 10
const STEP := 0.25  # passo dei campioni lungo la curva (m)

var _mesh_node: MeshInstance3D


func _ready() -> void:
	if not Engine.is_editor_hint():
		add_to_group("grind_rails")
	if curve and not curve.changed.is_connected(_rebuild):
		curve.changed.connect(_rebuild)
	_rebuild()


func length() -> float:
	return curve.get_baked_length() if curve else 0.0


## Punto più vicino del binario a "world_pos", come distanza lungo la curva.
func closest_offset(world_pos: Vector3) -> float:
	return curve.get_closest_offset(to_local(world_pos))


func point_at(offset: float) -> Vector3:
	return to_global(curve.sample_baked(clampf(offset, 0.0, length()), true))


## Direzione del binario (verso le distanze crescenti) in "offset".
func tangent_at(offset: float) -> Vector3:
	var a := clampf(offset - 0.2, 0.0, length())
	var b := clampf(offset + 0.2, 0.0, length())
	var d := point_at(b) - point_at(a)
	return d.normalized() if d.length() > 0.0001 else global_basis.z


# --- Aspetto ----------------------------------------------------------------------

func _rebuild() -> void:
	if not is_inside_tree() or curve == null or curve.point_count < 2:
		return
	for c in get_children():
		if c.has_meta("rail_part"):
			c.free()
	var total := curve.get_baked_length()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = rail_color
	mat.metallic = 0.9
	mat.roughness = 0.25

	# Tubo: anelli di vertici lungo la curva.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array[PackedVector3Array] = []
	var normals: Array[PackedVector3Array] = []
	var n := maxi(int(total / STEP), 1)
	for i in n + 1:
		var off := total * i / n
		var p := curve.sample_baked(off, true)
		var t := (curve.sample_baked(minf(off + 0.1, total), true) - curve.sample_baked(maxf(off - 0.1, 0.0), true)).normalized()
		var side := t.cross(Vector3.UP)
		side = side.normalized() if side.length() > 0.01 else Vector3.RIGHT
		var up := side.cross(t).normalized()
		var ring := PackedVector3Array()
		var nr := PackedVector3Array()
		for k in SIDES:
			var a := TAU * k / SIDES
			var dir := side * cos(a) + up * sin(a)
			ring.append(p + dir * radius)
			nr.append(dir)
		rings.append(ring)
		normals.append(nr)
	for i in n:
		for k in SIDES:
			var k2 := (k + 1) % SIDES
			for idx in [[i, k], [i + 1, k], [i + 1, k2], [i, k], [i + 1, k2], [i, k2]]:
				st.set_normal(normals[idx[0]][idx[1]])
				st.add_vertex(rings[idx[0]][idx[1]])
	st.set_material(mat)
	_mesh_node = MeshInstance3D.new()
	_mesh_node.mesh = st.commit()
	_mesh_node.set_meta("rail_part", true)
	add_child(_mesh_node)

	# Pali di sostegno con un piedino.
	if post_spacing > 0.0 and post_length > 0.0:
		var post_mat := StandardMaterial3D.new()
		post_mat.albedo_color = rail_color.darkened(0.45)
		post_mat.metallic = 0.6
		post_mat.roughness = 0.4
		var post := CylinderMesh.new()
		post.top_radius = 0.05
		post.bottom_radius = 0.07
		post.height = post_length
		post.radial_segments = 8
		post.rings = 1
		post.material = post_mat
		var count := maxi(int(total / post_spacing), 1)
		for i in count + 1:
			var p := curve.sample_baked(total * i / count, true)
			var mi := MeshInstance3D.new()
			mi.mesh = post
			mi.position = p + Vector3.DOWN * (radius + post_length * 0.5)
			mi.set_meta("rail_part", true)
			add_child(mi)
