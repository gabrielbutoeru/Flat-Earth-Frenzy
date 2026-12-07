extends Area3D
## Palla di fuoco: vola dritta, colpisce il giocatore, si spegne contro i muri.
## Colpita con la livella torna indietro verso chi l'ha sparata e lo sconfigge.

var velocity := Vector3.ZERO
var lifetime := 4.0
## Chi l'ha sparata (per rimandargliela).
var shooter: Node3D
var reflected := false

@onready var core: Node3D = $Core
@onready var trail: CPUParticles3D = $Trail
@onready var burst: CPUParticles3D = $Burst

var _done := false


func _ready() -> void:
	add_to_group("fireballs")
	collision_layer = 0
	collision_mask = 1 | 2  # mondo + giocatore
	monitorable = false
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _done:
		return
	global_position += velocity * delta
	core.rotate_y(delta * 12.0)
	lifetime -= delta
	if lifetime <= 0.0:
		_explode()
		return
	if reflected:
		# Rimandata indietro: ora brucia i nemici.
		for enemy in get_tree().get_nodes_in_group("enemies"):
			var hurtbox := enemy.get_node_or_null("Hurtbox") as Node3D
			var point: Vector3 = hurtbox.global_position if hurtbox else enemy.global_position
			if point.distance_to(global_position) < 0.95 and enemy.has_method("hit_by_weapon"):
				enemy.hit_by_weapon(global_position - velocity)
				_explode()
				return


## Colpo di livella. Se chi colpisce è girato verso chi l'ha sparata
## (entro "return_angle" gradi) la palla torna dritta da lui; altrimenti
## viene solo deviata nella direzione in cui guarda chi colpisce.
## Restituisce false se era già stata rimandata.
func reflect(forward: Vector3, speed: float, return_angle := 35.0) -> bool:
	if reflected or _done:
		return false
	reflected = true
	remove_from_group("fireballs")
	var flat_forward := Vector3(forward.x, 0.0, forward.z).normalized()
	var aim := flat_forward
	if is_instance_valid(shooter) and not shooter.get("_dead"):
		var to_shooter := shooter.global_position - global_position
		var flat_to_shooter := Vector3(to_shooter.x, 0.0, to_shooter.z).normalized()
		if flat_forward.angle_to(flat_to_shooter) <= deg_to_rad(return_angle):
			aim = to_shooter.normalized()
	velocity = aim * speed
	lifetime = 3.0
	collision_mask = 1  # non colpisce più il giocatore
	core.scale = Vector3.ONE * 1.4
	return true


func _on_body_entered(body: Node3D) -> void:
	if _done:
		return
	if body is Player:
		if reflected:
			return
		(body as Player).take_damage(global_position - velocity.normalized())
	_explode()


func _explode() -> void:
	_done = true
	set_deferred("monitoring", false)
	core.hide()
	trail.emitting = false
	burst.restart()
	await get_tree().create_timer(0.8).timeout
	queue_free()
