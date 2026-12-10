class_name EnemyShot
extends Node3D
## Proiettile nemico riutilizzabile (object pooling): chi spara ne crea alcuni
## al caricamento del livello con make_pool() e li riusa con take() + fire(),
## senza creare nodi durante il gioco.
## - Vola dritto (o con la gravità), può rimbalzare sul pavimento;
## - colpisce il giocatore; si spegne contro i muri;
## - colpito con la livella torna verso chi l'ha sparato (come le palle di
##   fuoco: è nel gruppo "fireballs" finché è in volo) e lo colpisce.

var velocity := Vector3.ZERO
var gravity := 0.0
## Rimbalzi rimasti sul pavimento.
var bounces := 0
## Raggio del proiettile (m).
var radius := 0.28
var lifetime := 0.0
## Chi l'ha sparato (per rimandarglielo).
var shooter: Node3D
var reflected := false
var active := false
## Rotazione del modello (radianti al secondo per asse).
var spin := Vector3.ZERO
## Il modello del proiettile (creato da chi spara).
var visual: Node3D
var _tw: Tween


## Crea "count" proiettili figli di "owner_node". "build" riceve il proiettile
## e deve costruirci dentro il modello, restituendolo.
static func make_pool(owner_node: Node, count: int, build: Callable) -> Array[EnemyShot]:
	var pool: Array[EnemyShot] = []
	for i in count:
		var s := EnemyShot.new()
		s.name = "Shot%d" % (i + 1)
		s.top_level = true
		owner_node.add_child(s)
		s.visual = build.call(s)
		s._sleep()
		pool.append(s)
	return pool


## Il primo proiettile libero (null se sono tutti in volo).
static func take(pool: Array[EnemyShot]) -> EnemyShot:
	for s in pool:
		if not s.active:
			return s
	return null


func fire(from: Vector3, vel: Vector3, life := 4.0, grav := 0.0, bounce_count := 0) -> void:
	if _tw:
		_tw.kill()
	global_position = from
	velocity = vel
	gravity = grav
	bounces = bounce_count
	lifetime = life
	reflected = false
	active = true
	visible = true
	scale = Vector3.ONE
	reset_physics_interpolation()
	set_physics_process(true)
	add_to_group("fireballs")


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		finish()
		return
	velocity.y -= gravity * delta
	if visual:
		visual.rotation += spin * delta
	var from := global_position
	var step := velocity * delta
	var dir := step.normalized()
	var query := PhysicsRayQueryParameters3D.create(from, from + step + dir * radius, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var n: Vector3 = hit.normal
		if bounces > 0 and n.y > 0.5:
			bounces -= 1
			velocity.y = absf(velocity.y) * 0.8
			global_position = hit.position + n * radius
		else:
			finish()
			return
	else:
		global_position = from + step
	if reflected:
		_hit_enemies()
	else:
		_hit_player()


func _hit_player() -> void:
	var player := get_tree().get_first_node_in_group("player") as Player
	if player == null or player._dying:
		return
	# Il corpo di Tim è un segmento verticale: da accucciato (o a palla) è più
	# basso, quindi i colpi alti gli passano sopra.
	var height: float = player._body_shape.height if player._body_shape else 1.5
	var rel := global_position - player.global_position
	var center := player.global_position + Vector3.UP * clampf(rel.y, 0.3, height - 0.1)
	if center.distance_to(global_position) < radius + 0.4:
		# Se lo sta ribattendo con la livella ci pensa il giocatore.
		if player.weapon_covers(global_position):
			return
		player.take_damage(global_position - velocity.normalized())
		finish()


func _hit_enemies() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		var hurtbox := enemy.get_node_or_null("Hurtbox") as Node3D
		var point: Vector3 = hurtbox.global_position if hurtbox else enemy.global_position
		if point.distance_to(global_position) < radius + 0.75:
			if enemy.has_method("hit_by_projectile"):
				enemy.hit_by_projectile(global_position - velocity)
			elif enemy.has_method("hit_by_weapon"):
				enemy.hit_by_weapon(global_position - velocity)
			finish()
			return


## Colpo di livella: stessa interfaccia delle palle di fuoco. Se chi colpisce
## guarda verso chi ha sparato (entro return_angle gradi) il proiettile torna
## dritto da lui, altrimenti va dove guarda chi colpisce.
func reflect(forward: Vector3, speed: float, return_angle := 35.0) -> bool:
	if reflected or not active:
		return false
	reflected = true
	remove_from_group("fireballs")
	gravity = 0.0
	bounces = 0
	var flat_forward := Vector3(forward.x, 0.0, forward.z).normalized()
	var aim := flat_forward
	if is_instance_valid(shooter) and not shooter.get("_dead"):
		var hurtbox := shooter.get_node_or_null("Hurtbox") as Node3D
		var aim_point := hurtbox.global_position if hurtbox else shooter.global_position
		var to_shooter := aim_point - global_position
		var flat_to := Vector3(to_shooter.x, 0.0, to_shooter.z).normalized()
		if flat_forward.angle_to(flat_to) <= deg_to_rad(return_angle):
			aim = to_shooter.normalized()
	velocity = aim * speed
	lifetime = 2.5
	scale = Vector3.ONE * 1.3
	return true


func finish() -> void:
	if not active:
		return
	active = false
	remove_from_group("fireballs")
	set_physics_process(false)
	_tw = create_tween()
	_tw.tween_property(self, "scale", Vector3.ONE * 1.8, 0.06)
	_tw.tween_property(self, "scale", Vector3.ONE * 0.01, 0.1)
	_tw.tween_callback(_sleep)


func _sleep() -> void:
	if active:
		return
	visible = false
	set_physics_process(false)
