@tool
class_name FlatEarthSky
extends Node3D
## La Terra vista dalla Luna: un disco (piatto, ovviamente) con il Muro di
## Ghiaccio tutto intorno e la cupola del firmamento. Solo decorazione, lontana.

@export var radius := 60.0:
	set(v):
		radius = v
		if is_inside_tree():
			_build()
## Giri al minuto attorno al polo (la Terra gira piano su se stessa).
@export var rpm := 0.4

var _disc: Node3D


func _ready() -> void:
	_build()


func _build() -> void:
	for c in get_children():
		c.queue_free()
	_disc = Node3D.new()
	add_child(_disc)
	# Mappa polare (la stessa dei dischi rotanti), senza ombre né luci: brilla da sé.
	var map := StandardMaterial3D.new()
	map.albedo_texture = PolarDisc._map_texture()
	map.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	map.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * radius * 2.0
	plane.material = map
	var top := MeshInstance3D.new()
	top.mesh = plane
	top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_disc.add_child(top)
	# Spessore: il bordo di roccia sotto la mappa.
	var rock := StandardMaterial3D.new()
	rock.albedo_color = Color(0.42, 0.32, 0.24)
	rock.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var side := CylinderMesh.new()
	side.top_radius = radius
	side.bottom_radius = radius * 0.92
	side.height = radius * 0.08
	side.radial_segments = 48
	side.material = rock
	# Senza tappo sopra: da lontano coprirebbe la mappa (la profondità non
	# distingue due superfici così vicine).
	side.cap_top = false
	var body := MeshInstance3D.new()
	body.mesh = side
	body.position.y = -radius * 0.04 - radius * 0.01
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_disc.add_child(body)
	# Muro di Ghiaccio: un anello bianco sul bordo.
	var ice := StandardMaterial3D.new()
	ice.albedo_color = Color(0.92, 0.97, 1.0)
	ice.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var wall := TorusMesh.new()
	wall.inner_radius = radius * 0.97
	wall.outer_radius = radius * 1.03
	wall.rings = 64
	wall.ring_segments = 6
	wall.material = ice
	var ring := MeshInstance3D.new()
	ring.mesh = wall
	ring.scale = Vector3(1.0, 1.6, 1.0)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)
	# Cupola del firmamento: vetro azzurrino trasparente.
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.55, 0.8, 1.0, 0.07)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.rim_enabled = false
	var dome_mesh := SphereMesh.new()
	dome_mesh.radius = radius * 1.03
	dome_mesh.height = radius * 1.03
	dome_mesh.is_hemisphere = true
	dome_mesh.radial_segments = 32
	dome_mesh.rings = 12
	dome_mesh.material = glass
	var dome := MeshInstance3D.new()
	dome.mesh = dome_mesh
	dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dome)
	# Il piccolo sole sotto la cupola.
	var sun := StandardMaterial3D.new()
	sun.albedo_color = Color(1.0, 0.85, 0.3)
	sun.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var sun_mesh := SphereMesh.new()
	sun_mesh.radius = radius * 0.045
	sun_mesh.height = radius * 0.09
	sun_mesh.material = sun
	var sun_mi := MeshInstance3D.new()
	sun_mi.mesh = sun_mesh
	sun_mi.position = Vector3(radius * 0.35, radius * 0.3, -radius * 0.1)
	sun_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sun_mi)


func _process(delta: float) -> void:
	if _disc and not Engine.is_editor_hint():
		_disc.rotation.y += TAU * rpm / 60.0 * delta
