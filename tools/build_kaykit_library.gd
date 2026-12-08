extends SceneTree
## Estrae le animazioni KayKit che ci servono in un'unica AnimationLibrary.
## Per rigenerarla: Godot --headless --script res://tools/build_kaykit_library.gd
const D := "res://assets/kaykit/character-animations/animations/Rig_Medium_%s.glb"
const WANTED := {
	"General": ["Idle_A", "Idle_B", "Hit_A", "Hit_B", "Death_A", "Death_B", "Spawn_Air", "Spawn_Ground", "PickUp", "Interact", "Throw", "T-Pose"],
	"MovementBasic": ["Walking_A", "Walking_B", "Walking_C", "Running_A", "Running_B", "Jump_Start", "Jump_Idle", "Jump_Land", "Jump_Full_Short", "Jump_Full_Long"],
	"MovementAdvanced": ["Dodge_Forward", "Dodge_Backward", "Dodge_Left", "Dodge_Right", "Crouching", "Sneaking", "Crawling"],
	"CombatMelee": ["Melee_1H_Attack_Slice_Horizontal", "Melee_1H_Attack_Slice_Diagonal", "Melee_1H_Attack_Chop",
		"Melee_1H_Attack_Jump_Chop", "Melee_2H_Attack_Spinning", "Melee_2H_Attack_Spin", "Melee_Unarmed_Idle", "Melee_2H_Idle", "Melee_Blocking"],
	"Simulation": ["Cheering", "Waving"],
	"Tools": ["Holding_A", "Holding_B", "Holding_C"],
}
const LOOPING := ["Idle_A", "Idle_B", "Walking_A", "Walking_B", "Walking_C", "Running_A", "Running_B", "Jump_Idle",
	"Crouching", "Sneaking", "Crawling", "Melee_2H_Attack_Spinning", "Melee_Unarmed_Idle", "Melee_2H_Idle", "Melee_Blocking",
	"Cheering", "Waving", "Holding_A", "Holding_B", "Holding_C"]

var HUMANOID: Array[String] = []


func _initialize() -> void:
	var profile := SkeletonProfileHumanoid.new()
	for i in profile.bone_size:
		if profile.get_bone_name(i) != &"Root":
			HUMANOID.append(String(profile.get_bone_name(i)))
	var lib := AnimationLibrary.new()
	for file in WANTED:
		var scene: Node = (load(D % file) as PackedScene).instantiate()
		var ap := scene.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
		for n in WANTED[file]:
			if not ap.has_animation(n):
				print("MANCA ", file, "/", n); continue
			var anim: Animation = ap.get_animation(n).duplicate(true)
			anim.loop_mode = Animation.LOOP_LINEAR if n in LOOPING else Animation.LOOP_NONE
			# Le animazioni sono già "retargettate" sul profilo umanoide (vedi
			# tools/setup_retarget.gd). Si tengono solo le rotazioni delle ossa
			# che ha anche Tim, più la posizione del bacino; il percorso diventa
			# relativo al modello: "GeneralSkeleton:<osso>".
			for ti in range(anim.get_track_count() - 1, -1, -1):
				var tt := anim.track_get_type(ti)
				var bone := String(anim.track_get_path(ti)).get_slice(":", 1)
				if tt == Animation.TYPE_SCALE_3D or (tt == Animation.TYPE_POSITION_3D and bone != "Hips") \
						or not bone in HUMANOID:
					anim.remove_track(ti)
				else:
					anim.track_set_path(ti, NodePath("GeneralSkeleton:" + bone))
			lib.add_animation(n, anim)
		scene.free()
	print("animazioni: ", lib.get_animation_list().size())
	DirAccess.make_dir_recursive_absolute("res://player/animations")
	print("save: ", ResourceSaver.save(lib, "res://player/animations/kaykit_library.res", ResourceSaver.FLAG_COMPRESS))
	quit()
