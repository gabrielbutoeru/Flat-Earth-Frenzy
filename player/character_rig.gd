class_name CharacterRig
extends Node
## Anima il modello di Tim Foil con le animazioni KayKit (CC0, Kay Lousberg).
## Modello e animazioni sono importati con una BoneMap verso il profilo
## umanoide di Godot (vedi tools/setup_retarget.gd): hanno le stesse ossa
## (Hips, Spine, Head, RightHand...), quindi le animazioni funzionano su Tim.
## Gli oggetti (cappello, livella) si agganciano alle ossa con attach().

const LIBRARY := preload("res://player/animations/kaykit_library.res")

var model: Node3D
var skeleton: Skeleton3D
var anim: AnimationPlayer
var head_tilt: HeadTilt
var current := ""
## Moltiplica la velocità di tutte le animazioni (più alto = più "cartoon").
var base_speed := 1.0

var _attachments := {}


func setup(model_root: Node3D) -> void:
	model = model_root
	skeleton = model.get_node("GeneralSkeleton") as Skeleton3D

	head_tilt = HeadTilt.new()
	head_tilt.name = "HeadTilt"
	skeleton.add_child(head_tilt)

	anim = AnimationPlayer.new()
	anim.name = "AnimationPlayer"
	model.add_child(anim)  # root_node = ".." = il modello
	anim.add_animation_library("", LIBRARY)
	anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	anim.playback_default_blend_time = 0.15


## Posizione/rotazione a riposo dell'osso, nello spazio del nodo "space".
func bone_rest_in(space: Node3D, bone: String) -> Transform3D:
	return space.global_transform.affine_inverse() * skeleton.global_transform \
		* skeleton.get_bone_global_rest(skeleton.find_bone(bone))


## Aggancia "piece" all'osso. "offset" è dove deve stare il pezzo rispetto
## all'osso a riposo, negli assi e nei metri del nodo "space" (es. il nodo
## Model del giocatore): così è facile da regolare a occhio.
func attach(piece: Node3D, bone: String, offset: Transform3D, space: Node3D) -> void:
	var rest := bone_rest_in(space, bone)
	var desired := Transform3D(offset.basis, rest.origin + offset.origin)
	if piece.get_parent():
		piece.get_parent().remove_child(piece)
	_attachment(bone).add_child(piece)
	piece.transform = rest.affine_inverse() * desired


func _attachment(bone: String) -> BoneAttachment3D:
	if not _attachments.has(bone):
		var att := BoneAttachment3D.new()
		att.name = "Bone_" + bone
		att.bone_name = bone
		skeleton.add_child(att)
		_attachments[bone] = att
	return _attachments[bone]


## Riproduce un'animazione con una transizione morbida. Con "restart" la fa
## ripartire anche se è già quella in corso (es. un secondo colpo di fila).
func play(anim_name: String, blend := 0.15, speed := 1.0, restart := false, from_time := 0.0) -> void:
	anim.speed_scale = speed * base_speed
	if anim_name == current and not restart:
		return
	current = anim_name
	anim.play(anim_name, blend)
	if from_time > 0.0:
		anim.seek(from_time, true)


func is_playing(anim_name: String) -> bool:
	return current == anim_name and anim.is_playing()
