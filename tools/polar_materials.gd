@tool
extends EditorScenePostImport
## La palette è incorporata nei vertici dei moduli Blender.
func _post_import(scene: Node) -> Object:
	var studio := get_source_file().begins_with("res://assets/soundstage/")
	var atlas := load("res://assets/soundstage/StudioAtlas.png" if studio else "res://assets/polar_orbit/PolarAtlas.png") as Texture2D
	var parts := scene.find_children("*", "MeshInstance3D", true, false)
	if scene is MeshInstance3D:
		parts.append(scene)
	for part: MeshInstance3D in parts:
		if not part.mesh:
			continue
		if studio:
			part.lod_bias = 0.72
			part.visibility_range_end = 63.0
			if get_source_file().get_file() in ["fronds.glb", "palm.glb", "torch_bowl.glb"]:
				part.visibility_range_end = 43.0
				part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if get_source_file().ends_with("/penguins.glb"):
			part.visibility_range_end = 48.0
			part.visibility_range_end_margin = 3.0
			part.lod_bias = 0.55
		if get_source_file().get_file() in ["ring_world.glb", "aurora.glb", "meteor.glb", "ice_shelf.glb", "truss.glb"]:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in part.mesh.get_surface_count():
			var mat := part.mesh.surface_get_material(i) as StandardMaterial3D
			if mat and (part.mesh.surface_get_format(i) & Mesh.ARRAY_FORMAT_COLOR):
				mat.vertex_color_use_as_albedo = true
				mat.vertex_color_is_srgb = false
				mat.albedo_texture = atlas
				mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
				mat.cull_mode = BaseMaterial3D.CULL_BACK
	return scene
