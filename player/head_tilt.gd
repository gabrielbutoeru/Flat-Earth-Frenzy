class_name HeadTilt
extends SkeletonModifier3D
## Piccole correzioni di posa applicate sopra l'animazione in corso:
## - "pitch": piega la testa in avanti (es. strisciare ruotato → arrampicarsi:
##   la testa guarda il tronco invece del cielo);
## - braccia "cartoon" alla Super Mario: staccate dal corpo, gomiti piegati e
##   pugni in avanti; camminando e correndo pompano avanti e indietro in
##   opposizione alle gambe (gamba sinistra avanti → braccio sinistro indietro).
##   Le animazioni KayKit, fatte per braccia lunghe, su Tim terrebbero le mani
##   ferme sulla pancia.

var pitch := 0.0
## 0 = posa originale dell'animazione, 1 = braccia cartoon.
var arm_weight := 0.0
## Quanto le braccia si staccano dai fianchi (radianti dalla verticale).
var arm_side_angle := deg_to_rad(25.0)
## Oscillazione massima avanti/indietro del braccio (radianti).
var arm_swing := 0.0
## Piega del gomito: l'avambraccio punta in avanti di quest'angolo
## rispetto al braccio (radianti).
var elbow_bend := deg_to_rad(35.0)
## Angolo della coscia (dalla verticale) che corrisponde all'oscillazione
## massima delle braccia.
var leg_reference := deg_to_rad(45.0)
## Proporzioni cartoon: braccia più lunghe. Si applicano sempre.
var arm_scale := 1.0
## Dimensione delle mani rispetto all'originale (1 = come nel modello),
## indipendente da arm_scale.
var hand_scale := 1.0

var _head := -1
var _upper: Array[int] = []
var _lower: Array[int] = []
var _thigh: Array[int] = []
var _hand: Array[int] = []


func _process_modification() -> void:
	var sk := get_skeleton()
	if _head < 0:
		_head = sk.find_bone("Head")
		_upper = [sk.find_bone("LeftUpperArm"), sk.find_bone("RightUpperArm")]
		_lower = [sk.find_bone("LeftLowerArm"), sk.find_bone("RightLowerArm")]
		_thigh = [sk.find_bone("LeftUpperLeg"), sk.find_bone("RightUpperLeg")]
		_hand = [sk.find_bone("LeftHand"), sk.find_bone("RightHand")]
	if not is_zero_approx(pitch):
		var rot := sk.get_bone_pose_rotation(_head)
		sk.set_bone_pose_rotation(_head, rot * Quaternion(Vector3.RIGHT, pitch))
	for i in 2:
		if arm_weight > 0.001:
			_cartoon_arm(sk, i)
		# La scala del braccio vale anche per avambraccio e mano (figli).
		if not is_equal_approx(arm_scale, 1.0):
			sk.set_bone_pose_scale(_upper[i], Vector3.ONE * arm_scale)
		# La mano eredita la scala del braccio: la si compensa.
		var hand := hand_scale / arm_scale
		if not is_equal_approx(hand, 1.0):
			sk.set_bone_pose_scale(_hand[i], Vector3.ONE * hand)


## Il modello guarda verso +Z; il lato sinistro (i = 0) sta verso +X.
## Le pose globali qui non sono ancora aggiornate: si concatenano le locali.
func _cartoon_arm(sk: Skeleton3D, i: int) -> void:
	var outward := Vector3.RIGHT if i == 0 else Vector3.LEFT
	# Fase del passo: differenza tra le due cosce (simmetrica anche se
	# l'animazione non lo è). Quando la gamba di questo lato va avanti, il
	# braccio va indietro.
	var stride := (_leg_angle(sk, _thigh[i]) - _leg_angle(sk, _thigh[1 - i])) * 0.5
	var swing := -clampf(stride / leg_reference, -1.0, 1.0) * arm_swing

	# Braccio: giù, staccato dal fianco, ruotato avanti/indietro di "swing".
	var upper := _upper[i]
	var parent_rot := _global_rotation(sk, sk.get_bone_parent(upper))
	var rot := sk.get_bone_pose_rotation(upper)
	var dir := (parent_rot * rot) * Vector3.UP  # l'osso punta lungo la sua Y
	var want := _arm_direction(swing, outward, arm_side_angle)
	var new_rot := _turn(parent_rot, rot, dir, want)
	sk.set_bone_pose_rotation(upper, new_rot)

	# Avambraccio: piegato in avanti, pugno davanti.
	var upper_rot := parent_rot * new_rot
	var rot2 := sk.get_bone_pose_rotation(_lower[i])
	var dir2 := (upper_rot * rot2) * Vector3.UP
	# Stessa apertura del braccio: piegandosi non deve rientrare sulla pancia.
	var want2 := _arm_direction(swing + elbow_bend, outward, arm_side_angle)
	sk.set_bone_pose_rotation(_lower[i], _turn(upper_rot, rot2, dir2, want2))


## Direzione "giù" ruotata in avanti di "forward" (verso +Z) e aperta
## lateralmente di "side".
func _arm_direction(forward: float, outward: Vector3, side: float) -> Vector3:
	var sagittal := Vector3.DOWN * cos(forward) + Vector3.BACK * sin(forward)
	return (sagittal * cos(side) + outward * sin(side)).normalized()


## Ruota (con peso arm_weight) un osso che punta "from" verso "to";
## restituisce la nuova rotazione locale.
func _turn(parent_rot: Quaternion, local: Quaternion, from: Vector3, to: Vector3) -> Quaternion:
	if from.cross(to).length() < 0.0001 and from.dot(to) > 0.0:
		return local
	var arc := Quaternion(from.normalized(), to.normalized())
	arc = Quaternion.IDENTITY.slerp(arc, arm_weight)
	return (parent_rot.inverse() * arc * parent_rot * local).normalized()


## Angolo della coscia dalla verticale, positivo in avanti (+Z).
func _leg_angle(sk: Skeleton3D, thigh: int) -> float:
	var d := _global_rotation(sk, thigh) * Vector3.UP
	return atan2(d.z, -d.y)


func _global_rotation(sk: Skeleton3D, bone: int) -> Quaternion:
	var q := Quaternion.IDENTITY
	while bone >= 0:
		q = sk.get_bone_pose_rotation(bone) * q
		bone = sk.get_bone_parent(bone)
	return q
