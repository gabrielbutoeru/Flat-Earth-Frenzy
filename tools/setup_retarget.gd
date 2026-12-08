extends SceneTree
## Prepara il "retargeting": le animazioni KayKit (scheletro Rig_Medium) e il
## modello di Tim Foil (scheletro Mixamo) vengono importati con una BoneMap
## verso il profilo umanoide di Godot. Così entrambi gli scheletri hanno le
## stesse ossa (Hips, Spine, Head, LeftUpperArm...) con gli stessi assi e le
## animazioni KayKit funzionano su Tim.
## Uso: Godot --headless --script res://tools/setup_retarget.gd
##      poi Godot --headless --import

const KAYKIT_DIR := "res://assets/kaykit/character-animations/animations/"
const KAYKIT_MAP_PATH := "res://assets/kaykit/character-animations/kaykit_bone_map.tres"
const TIM_FBX := "res://assets/tim_foil/tim_foil.fbx"
const TIM_MAP_PATH := "res://assets/tim_foil/tim_bone_map.tres"

const KAYKIT := {
	"Root": "root", "Hips": "hips", "Spine": "spine", "Chest": "chest", "Head": "head",
	"LeftUpperArm": "upperarm.l", "LeftLowerArm": "lowerarm.l", "LeftHand": "wrist.l",
	"RightUpperArm": "upperarm.r", "RightLowerArm": "lowerarm.r", "RightHand": "wrist.r",
	"LeftUpperLeg": "upperleg.l", "LeftLowerLeg": "lowerleg.l", "LeftFoot": "foot.l", "LeftToes": "toes.l",
	"RightUpperLeg": "upperleg.r", "RightLowerLeg": "lowerleg.r", "RightFoot": "foot.r", "RightToes": "toes.r",
}

const MIXAMO := {
	"Hips": "Hips", "Spine": "Spine", "Chest": "Spine1", "UpperChest": "Spine2",
	"Neck": "Neck", "Head": "Head",
	"LeftShoulder": "LeftShoulder", "LeftUpperArm": "LeftArm", "LeftLowerArm": "LeftForeArm", "LeftHand": "LeftHand",
	"RightShoulder": "RightShoulder", "RightUpperArm": "RightArm", "RightLowerArm": "RightForeArm", "RightHand": "RightHand",
	"LeftUpperLeg": "LeftUpLeg", "LeftLowerLeg": "LeftLeg", "LeftFoot": "LeftFoot", "LeftToes": "LeftToeBase",
	"RightUpperLeg": "RightUpLeg", "RightLowerLeg": "RightLeg", "RightFoot": "RightFoot", "RightToes": "RightToeBase",
}


func _initialize() -> void:
	var kaykit := _make_map(KAYKIT, "", KAYKIT_MAP_PATH)
	var tim := _make_map(MIXAMO, "mixamorig_", TIM_MAP_PATH)
	# Dita di Mixamo: pollice, indice, medio, anulare, mignolo.
	for side in ["Left", "Right"]:
		for f in [["Thumb", "Thumb"], ["Index", "Index"], ["Middle", "Middle"], ["Ring", "Ring"], ["Little", "Pinky"]]:
			var names: Array = ["Metacarpal", "Proximal", "Distal"] if f[0] == "Thumb" else ["Proximal", "Intermediate", "Distal"]
			for i in 3:
				tim.set_skeleton_bone_name(side + f[0] + names[i], "mixamorig_%sHand%s%d" % [side, f[1], i + 1])
	ResourceSaver.save(tim, TIM_MAP_PATH)

	for file in DirAccess.get_files_at(KAYKIT_DIR):
		if file.ends_with(".glb"):
			_patch_import(KAYKIT_DIR + file, "PATH:Rig_Medium/Skeleton3D", KAYKIT_MAP_PATH)
	_patch_import(TIM_FBX, "PATH:Skeleton3D", TIM_MAP_PATH)
	quit()


func _make_map(table: Dictionary, prefix: String, path: String) -> BoneMap:
	var map := BoneMap.new()
	map.profile = SkeletonProfileHumanoid.new()
	for profile_bone in table:
		map.set_skeleton_bone_name(profile_bone, prefix + table[profile_bone])
	print("save ", path, ": ", ResourceSaver.save(map, path))
	return map


func _patch_import(source: String, skeleton_path: String, map_path: String) -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(source + ".import")
	if err != OK:
		print("ERRORE import ", source, " ", err)
		return
	var sub: Dictionary = cfg.get_value("params", "_subresources", {})
	var nodes: Dictionary = sub.get("nodes", {})
	nodes[skeleton_path] = {"retarget/bone_map": load(map_path)}
	sub["nodes"] = nodes
	cfg.set_value("params", "_subresources", sub)
	cfg.save(source + ".import")
	print("patch ", source)
