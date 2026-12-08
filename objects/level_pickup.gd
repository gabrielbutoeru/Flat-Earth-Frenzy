extends Area3D
## Power-up da raccogliere nel livello:
## - "weapon": la Livella, per colpire i nemici (e rimandare indietro le
##   palle di fuoco);
## - "foil_hat": il cappello di stagnola, che para un colpo.
## Quando il giocatore perde l'oggetto (colpito da un nemico) il power-up
## ricompare qui dopo qualche istante.

@export_enum("weapon", "foil_hat") var kind := "weapon"
## Secondi prima di ricomparire dopo che il giocatore ha perso l'oggetto.
@export var respawn_delay := 1.5

@onready var pivot: Node3D = $Pivot
@onready var glow: OmniLight3D = $Glow
@onready var sparkles: CPUParticles3D = $Sparkles

var _time := 0.0
var _taken := false
var _pivot_scale := Vector3.ONE
var _glow_energy := 1.4


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	_pivot_scale = pivot.scale
	_glow_energy = glow.light_energy
	body_entered.connect(_on_body_entered)
	Game.item_lost.connect(_on_item_lost)


func _physics_process(delta: float) -> void:
	if _taken:
		return
	_time += delta
	pivot.rotate_y(1.6 * delta)
	pivot.position.y = 1.0 + sin(_time * 2.2) * 0.15
	glow.light_energy = _glow_energy + sin(_time * 4.0) * 0.4


func _on_body_entered(body: Node3D) -> void:
	if _taken or not body is Player:
		return
	var player := body as Player
	if kind == "weapon":
		if player.has_weapon:
			return
		player.equip_weapon()
		Game.show_message("Hai trovato la LIVELLA!\n" + ("Premi COLPO per colpire" if Game.touch_mode
			else "F / click sinistro / (B) per colpire"))
	else:
		if player.has_foil_hat:
			return
		player.equip_foil_hat()
		Game.show_message("CAPPELLO DI STAGNOLA!\nTi protegge da un colpo")
	_taken = true
	set_deferred("monitoring", false)
	sparkles.emitting = false
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(pivot, "scale", _pivot_scale * 1.6, 0.12)
	tw.parallel().tween_property(glow, "light_energy", 4.0, 0.12)
	tw.tween_property(pivot, "scale", Vector3.ONE * 0.001, 0.18)
	tw.parallel().tween_property(glow, "light_energy", 0.0, 0.3)
	tw.tween_callback(func() -> void: visible = false)


func _on_item_lost(lost_kind: String) -> void:
	if lost_kind != kind or not _taken:
		return
	await get_tree().create_timer(respawn_delay, false).timeout
	if not is_inside_tree():
		return
	visible = true
	_taken = false
	monitoring = true
	sparkles.emitting = true
	pivot.scale = Vector3.ONE * 0.001
	glow.light_energy = 0.0
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(pivot, "scale", _pivot_scale, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(glow, "light_energy", _glow_energy, 0.4)
