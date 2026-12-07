extends CPUParticles3D
## Neve che cade: segue la telecamera, così nevica sempre attorno al giocatore
## senza dover riempire di fiocchi tutto il livello.

@export var area_size := 36.0
@export var height_above := 12.0


func _ready() -> void:
	local_coords = false
	emission_shape = EMISSION_SHAPE_BOX
	emission_box_extents = Vector3(area_size * 0.5, 0.5, area_size * 0.5)
	direction = Vector3.DOWN
	spread = 12.0
	gravity = Vector3(0.6, -1.5, 0.2)  # cade piano, con un filo di vento
	initial_velocity_min = 1.0
	initial_velocity_max = 2.2
	lifetime = 9.0
	preprocess = 9.0
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.09, 0.09)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.albedo_color = Color(1.0, 1.0, 1.0, 0.9)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mesh.material = mat
	self.mesh = mesh
	emitting = true


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam:
		global_position = cam.global_position + Vector3.UP * height_above
