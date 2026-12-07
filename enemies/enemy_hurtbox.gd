@tool
class_name EnemyHurtbox
extends Area3D
## Zona di contatto di un nemico, condivisa da tutti i nemici.
## - Se il giocatore ci cade sopra dall'alto: "pestone" (segnale stomped).
## - Altrimenti il giocatore subisce danno.

signal stomped(player: Player)

## Altezza minima dei piedi del giocatore (rispetto al centro di quest'area)
## perché il contatto conti come pestone. Valori bassi = pestone più facile.
## Nota: il contatto viene rilevato con un frame di ritardo, quindi cadendo
## veloci i piedi sono già "dentro" il nemico: meglio essere generosi.
@export var stomp_height := -0.1
@export var can_be_stomped := true

var active := true
var _prev_feet := -INF


func _ready() -> void:
	if Engine.is_editor_hint():
		set_physics_process(false)
		return
	collision_layer = 0
	collision_mask = 2
	monitorable = false


func _physics_process(_delta: float) -> void:
	if not active:
		return
	var player_node := get_tree().get_first_node_in_group("player") as Player
	if player_node == null:
		return
	# Altezza dei piedi rispetto a quest'area, ora e al frame prima: cadendo
	# veloci, quando il contatto viene rilevato i piedi sono già scesi molto.
	var feet := player_node.global_position.y - global_position.y
	var prev_feet := _prev_feet
	_prev_feet = feet
	for body in get_overlapping_bodies():
		if body == player_node:
			var player := body as Player
			var from_above := player.velocity.y < 0.0 \
				and maxf(feet, prev_feet) >= stomp_height
			if from_above and can_be_stomped:
				active = false
				player.stomp_bounce()
				stomped.emit(player)
			elif not player.weapon_covers(global_position):
				# (se il giocatore lo sta colpendo con la livella, vince lui)
				player.take_damage(global_position)
