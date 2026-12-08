class_name AimArm
extends SkeletonModifier3D
## Punta il braccio destro (spalla, gomito e polso dritti) verso "aim_dir",
## sopra l'animazione in corso: serve all'agente per prendere la mira.
## "aim_dir" è nello spazio dello scheletro; "weight" va da 0 (posa
## dell'animazione) a 1 (braccio teso verso il bersaglio).

var weight := 0.0
var aim_dir := Vector3.BACK

var _bones: Array[int] = []


func _process_modification() -> void:
	if weight <= 0.001:
		return
	var sk := get_skeleton()
	if _bones.is_empty():
		_bones = [sk.find_bone("RightUpperArm"), sk.find_bone("RightLowerArm"), sk.find_bone("RightHand")]
	var want := aim_dir.normalized()
	for bone in _bones:
		# Le pose globali qui non sono aggiornate: si concatenano le locali.
		var parent_rot := _global_rotation(sk, sk.get_bone_parent(bone))
		var rot := sk.get_bone_pose_rotation(bone)
		var dir := (parent_rot * rot) * Vector3.UP  # l'osso punta lungo la sua Y
		if dir.cross(want).length() < 0.0001 and dir.dot(want) > 0.0:
			continue
		var arc := Quaternion.IDENTITY.slerp(Quaternion(dir.normalized(), want), weight)
		sk.set_bone_pose_rotation(bone, (parent_rot.inverse() * arc * parent_rot * rot).normalized())


func _global_rotation(sk: Skeleton3D, bone: int) -> Quaternion:
	var q := Quaternion.IDENTITY
	while bone >= 0:
		q = sk.get_bone_pose_rotation(bone) * q
		bone = sk.get_bone_parent(bone)
	return q
