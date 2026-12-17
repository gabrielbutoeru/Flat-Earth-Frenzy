extends SkeletonModifier3D
## Tim's skeleton faces +Z. Pull the knees up, fold the shins, hug the knees.
var joints: Array[int] = []
var goals: Array[Vector3] = []

func _process_modification() -> void:
	var sk := get_skeleton()
	if joints.is_empty():
		for side in ["Left","Right"]:
			var sign_x := 1.0 if side=="Left" else -1.0
			for bone in ["UpperLeg","LowerLeg","UpperArm","LowerArm"]:
				joints.append(sk.find_bone(side+bone))
			goals.append_array([Vector3(.34*sign_x,.34,1),Vector3(-.25*sign_x,-.63,-1),Vector3(.52*sign_x,-.72,.87),Vector3(-.65*sign_x,.75,.49)])
	for i in joints.size():
		var bone := joints[i]
		if bone<0: continue
		var parent := sk.get_bone_parent(bone)
		var rot := Quaternion.IDENTITY
		while parent>=0:
			rot = sk.get_bone_pose_rotation(parent)*rot
			parent = sk.get_bone_parent(parent)
		var pose := sk.get_bone_pose_rotation(bone)
		var target := rot.inverse()*goals[i].normalized()
		sk.set_bone_pose_rotation(bone,(Quaternion((pose*Vector3.UP).normalized(),target)*pose).normalized())
