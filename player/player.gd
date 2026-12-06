class_name Player
extends CharacterBody3D
## Il protagonista: omone baffuto con camicia a quadri e cappello di stagnola.
## Il modello è fatto interamente di forme primitive (vedi player.tscn).
## Movimento in stile platform 3D:
## - camminata / corsa (tasto dedicato) con curve più larghe ad alta velocità
## - scivolata quando si inverte la direzione correndo, con salto mortale all'indietro
## - catena di salti a tempo (1° → 2° → 3° salto sempre più alti)
## - doppio salto in aria
## - scivolata lungo le pareti e salto dalla parete (ricarica il doppio salto)
## - arrampicata sugli alberi (ClimbableTree)
## - salto ad altezza variabile, coyote time e jump buffer

@export_group("Movimento")
@export var walk_speed := 6.0
@export var run_speed := 11.0
## Accelerazione fino alla velocità di camminata.
@export var ground_acceleration := 30.0
## Accelerazione (più lenta) dalla camminata alla corsa.
@export var run_acceleration := 12.0
## Frenata quando non si tocca nessun comando.
@export var ground_deceleration := 40.0
## Rallentamento quando si rilascia il tasto corsa.
@export var run_release_deceleration := 14.0
## Velocità di sterzata (radianti/s) da fermi e alla massima velocità.
@export var turn_rate_slow := 18.0
@export var turn_rate_fast := 5.0
@export var air_acceleration := 18.0
@export var air_deceleration := 4.0
@export var model_turn_speed := 18.0
@export var air_turn_speed := 5.0

@export_group("Scivolata")
## Velocità minima per scivolare (sopra la camminata: serve correre).
@export var skid_min_speed := 7.0
## Quanto deve essere "opposta" la nuova direzione (-1 = esattamente opposta).
@export var skid_dot := -0.5
@export var skid_deceleration := 28.0
@export var skid_exit_speed := 2.5
## Salto mortale all'indietro eseguito durante la scivolata.
@export var sideflip_velocity := 18.0
@export var sideflip_speed := 3.5

@export_group("Salto")
## Velocità del 1°, 2° e 3° salto della catena.
@export var jump_velocities: Array[float] = [13.0, 15.5, 18.5]
@export var gravity := 34.0
## Si cade più velocemente di quanto si sale: il salto risulta più "pesante".
@export var fall_gravity_multiplier := 1.7
@export var max_fall_speed := 45.0
## Rilasciando il tasto durante la salita la velocità viene moltiplicata per questo.
@export var jump_cut_multiplier := 0.45
## Tempo in cui si può ancora saltare dopo essere scesi da un bordo.
@export var coyote_time := 0.12
## Un salto premuto poco prima di atterrare viene comunque eseguito.
@export var jump_buffer_time := 0.12
## Finestra dopo l'atterraggio per concatenare il salto successivo.
@export var chain_window := 0.2
@export var chain_min_speed := 3.0

@export_group("Doppio salto")
@export var air_jumps := 1
@export var air_jump_velocity := 12.0

@export_group("Pareti")
## Velocità massima di discesa mentre si scivola lungo una parete.
@export var wall_slide_speed := 3.5
@export var wall_jump_velocity := 14.0
## Spinta orizzontale che allontana dalla parete.
@export var wall_jump_push := 7.5
## Dopo il salto dalla parete il controllo in aria è ridotto per questo tempo,
## così non si torna subito contro il muro.
@export var wall_jump_lock_time := 0.25
@export var wall_coyote_time := 0.1

@export_group("Arrampicata")
@export var climb_speed := 3.0
## Velocità di rotazione attorno al tronco (radianti/s).
@export var climb_turn_speed := 2.5
@export var climb_jump_velocity := 12.0
@export var climb_jump_push := 6.0

@export_group("Danni e nemici")
## Secondi di invincibilità (lampeggiando) dopo un colpo.
@export var invincibility_time := 1.5
@export var knockback_speed := 7.0
@export var knockback_up := 8.0
## Secondi senza controllo dopo un colpo.
@export var hurt_lock_time := 0.4
## Rimbalzo saltando in testa a un nemico (più alto tenendo premuto salto).
@export var stomp_bounce_velocity := 11.0
@export var stomp_bounce_velocity_held := 16.0

@export_group("Magnetismo")
## Aiuto all'atterraggio: mentre cade, il personaggio viene attirato
## leggermente verso la piattaforma più vicina se sta per mancarla.
## Utile soprattutto con i comandi touch.
@export var magnet_enabled := true
## Forza dell'aiuto. Si moltiplica con Game.magnet_scale (tasto M in gioco).
@export_range(0.0, 3.0, 0.05) var magnet_strength := 1.0
## Fin dove cerca piattaforme attorno al punto in cui atterreresti (m).
@export var magnet_radius := 2.0
## Spinta orizzontale massima (m/s²) con forza 1.
@export var magnet_acceleration := 22.0
## Quanto all'interno del bordo cerca di farti atterrare (m).
@export var magnet_edge_margin := 0.5
## Una superficie conta come "piattaforma" se è almeno così più alta
## del punto in cui atterreresti (m).
@export var magnet_min_step := 0.4

@export_group("Aspetto")
## Il cappello di carta stagnola (protegge dalle onde della Terra tonda).
@export var foil_hat := true:
	set(value):
		foil_hat = value
		if is_node_ready():
			$Model/Flip/Head/FoilHat.visible = value

@export_group("Varie")
@export var kill_height := -20.0

@onready var model: Node3D = $Model
@onready var flip: Node3D = $Model/Flip
@onready var head: Node3D = $Model/Flip/Head
@onready var leg_l: Node3D = $Model/Flip/LegL
@onready var leg_r: Node3D = $Model/Flip/LegR
@onready var arm_l: Node3D = $Model/Flip/ArmL
@onready var arm_r: Node3D = $Model/Flip/ArmR
@onready var shadow_ray: RayCast3D = $ShadowRay
@onready var blob_shadow: MeshInstance3D = $BlobShadow
@onready var dust: CPUParticles3D = $Dust
@onready var land_puff: CPUParticles3D = $LandPuff

var spawn_point: Vector3

var _coyote := 0.0
var _jump_buffer := 0.0
var _chain := 0
var _chain_timer := 0.0
var _can_cut_jump := false
var _was_on_floor := true
var _air_jumps_left := 0
var _skidding := false
# Pareti
var _wall_sliding := false
var _wall_normal := Vector3.ZERO
var _wall_coyote := 0.0
var _wall_lock := 0.0
# Arrampicata
var _climb_candidates: Array[ClimbableTree] = []
var _climbing: ClimbableTree = null
var _climb_angle := 0.0
var _climb_cooldown := 0.0
var _climb_moving := 0.0
var _passing_tree: ClimbableTree = null
# Danni
var _invincible := 0.0
var _hurt_lock := 0.0
var _dying := false
# Animazione
var _walk_cycle := 0.0
var _idle_time := 0.0
var _flip_rest_y := 0.0
var _head_rest_y := 0.0
var _flip_tween: Tween


func _ready() -> void:
	spawn_point = global_position
	_flip_rest_y = flip.position.y
	_head_rest_y = head.position.y
	_air_jumps_left = air_jumps
	$Model/Flip/Head/FoilHat.visible = foil_hat


func _physics_process(delta: float) -> void:
	var on_floor := is_on_floor()
	_invincible = maxf(_invincible - delta, 0.0)
	_hurt_lock = maxf(_hurt_lock - delta, 0.0)
	var has_control := _hurt_lock <= 0.0 and not _dying
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back") \
		if has_control else Vector2.ZERO
	var dir := _camera_relative(input)
	# Lampeggia quando è invincibile.
	model.visible = _invincible <= 0.0 or _dying or fmod(_invincible, 0.16) > 0.08

	_climb_cooldown = maxf(_climb_cooldown - delta, 0.0)
	_wall_lock = maxf(_wall_lock - delta, 0.0)
	_wall_coyote = maxf(_wall_coyote - delta, 0.0)
	_update_tree_pass()

	if _climbing:
		_climb_process(delta, input)
		_update_blob_shadow()
		return

	# --- Timer -------------------------------------------------------------
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)
	if on_floor:
		_coyote = coyote_time
		_chain_timer = maxf(_chain_timer - delta, 0.0)
	else:
		_coyote = maxf(_coyote - delta, 0.0)
		_skidding = false

	# --- Gravità -------------------------------------------------------------
	if not on_floor:
		var g := gravity * (fall_gravity_multiplier if velocity.y < 0.0 else 1.0)
		velocity.y = maxf(velocity.y - g * delta, -max_fall_speed)
		# Scivolando lungo una parete si scende lentamente.
		if _wall_sliding:
			velocity.y = maxf(velocity.y, -wall_slide_speed)

	if _can_cut_jump and velocity.y > 0.0 and not Input.is_action_pressed("jump"):
		velocity.y *= jump_cut_multiplier
		_can_cut_jump = false
	if velocity.y <= 0.0:
		_can_cut_jump = false

	# --- Movimento orizzontale ---------------------------------------------
	if on_floor:
		_ground_move(dir, delta)
	else:
		_air_move(dir, delta)
		if has_control and not _wall_sliding and _wall_lock <= 0.0:
			_landing_assist(dir, delta)

	# --- Salto -------------------------------------------------------------
	if has_control and Input.is_action_just_pressed("jump"):
		_jump_buffer = jump_buffer_time
		# Priorità: salto dalla parete, poi doppio salto.
		# Vicino al suolo invece il tasto resta in memoria per il salto a tempo.
		if _coyote <= 0.0 and (_wall_sliding or _wall_coyote > 0.0):
			_jump_buffer = 0.0
			_wall_jump()
		elif _coyote <= 0.0 and _air_jumps_left > 0 and not _about_to_land():
			_jump_buffer = 0.0
			_air_jump(dir)

	if _jump_buffer > 0.0 and _coyote > 0.0:
		if _skidding:
			_side_flip(dir)
		else:
			_jump()

	# Mentre si scivola, una leggera spinta verso il muro mantiene il contatto.
	if _wall_sliding:
		velocity -= _wall_normal * 0.5

	var fall_speed := -velocity.y
	move_and_slide()

	var now_on_floor := is_on_floor()
	if now_on_floor and not _was_on_floor:
		_on_landed(fall_speed)
	_was_on_floor = now_on_floor

	_update_wall_slide(dir, now_on_floor)
	_try_grab_tree()

	_update_visuals(delta, dir, now_on_floor)
	_update_blob_shadow()

	if global_position.y < kill_height and not _dying:
		# Caduto dal bordo del mondo: costa un cuore.
		Game.damage(1)
		if Game.health <= 0:
			_die()
		else:
			respawn()
			_invincible = 1.0


# --- Movimento ---------------------------------------------------------------

func _camera_relative(input: Vector2) -> Vector3:
	var cam := get_viewport().get_camera_3d()
	if cam == null or input == Vector2.ZERO:
		return Vector3(input.x, 0.0, input.y)
	var forward := -cam.global_basis.z
	forward.y = 0.0
	var right := cam.global_basis.x
	right.y = 0.0
	var dir := right.normalized() * input.x - forward.normalized() * input.y
	return dir.limit_length(1.0)


func _top_speed() -> float:
	return run_speed if Input.is_action_pressed("run") else walk_speed


## A terra la velocità è gestita come "direzione + modulo": così si può
## limitare la sterzata ad alta velocità e riconoscere le inversioni brusche.
func _ground_move(dir: Vector3, delta: float) -> void:
	var hvel := Vector2(velocity.x, velocity.z)
	var speed := hvel.length()
	var input_dir := Vector2(dir.x, dir.z)
	var amount := input_dir.length()
	var want := input_dir / amount if amount > 0.05 else Vector2.ZERO
	var heading := hvel / speed if speed > 0.01 else want

	if _skidding:
		# Inversione annullata: si torna a correre nella direzione di prima.
		if want != Vector2.ZERO and heading.dot(want) > 0.3:
			_skidding = false
		else:
			speed = move_toward(speed, 0.0, skid_deceleration * delta)
			if speed <= 0.5:
				_skidding = false
				if want != Vector2.ZERO:
					heading = want
					speed = skid_exit_speed
					model.rotation.y = atan2(-want.x, -want.y)
			_set_hvel(heading * speed)
			return

	# Inversione brusca mentre si corre: inizia la scivolata.
	if amount > 0.5 and speed > skid_min_speed and heading.dot(want) < skid_dot:
		_skidding = true
		return

	if amount > 0.05:
		if speed < 1.0:
			heading = want
		else:
			var rate := lerpf(turn_rate_slow, turn_rate_fast, clampf(speed / run_speed, 0.0, 1.0))
			var angle := clampf(heading.angle_to(want), -rate * delta, rate * delta)
			heading = heading.rotated(angle)
		var target_speed := _top_speed() * amount
		if speed < target_speed:
			var accel := ground_acceleration if speed < walk_speed else run_acceleration
			speed = move_toward(speed, target_speed, accel * delta)
		else:
			speed = move_toward(speed, target_speed, run_release_deceleration * delta)
	else:
		speed = move_toward(speed, 0.0, ground_deceleration * delta)

	_set_hvel(heading * speed)


## In aria si conserva lo slancio: si può correggere la traiettoria ma non
## si perde velocità solo perché si è lasciato il tasto corsa.
func _air_move(dir: Vector3, delta: float) -> void:
	var hvel := Vector2(velocity.x, velocity.z)
	var input_dir := Vector2(dir.x, dir.z)
	if input_dir.length() > 0.05:
		var top := maxf(_top_speed(), hvel.length())
		var accel := air_acceleration * (0.15 if _wall_lock > 0.0 else 1.0)
		hvel = hvel.move_toward(input_dir * top, accel * delta)
	else:
		hvel = hvel.move_toward(Vector2.ZERO, air_deceleration * delta)
	_set_hvel(hvel)


func _set_hvel(hvel: Vector2) -> void:
	velocity.x = hvel.x
	velocity.z = hvel.y


# --- Magnetismo (aiuto all'atterraggio) -------------------------------------

## Istanti futuri (s) lungo la traiettoria attorno a cui cercare piattaforme.
const MAGNET_LOOKAHEAD: Array[float] = [0.15, 0.35, 0.6]
const MAGNET_DIRECTIONS := 8
const MAGNET_RINGS := 3
## Ogni quanti frame ripetere la ricerca (in mezzo si usa l'ultimo bersaglio).
const MAGNET_SEARCH_EVERY := 3

var _magnet_query := PhysicsRayQueryParameters3D.new()
var _magnet_frame := 0
## Punto verso cui il magnetismo sta attirando, o NAN se nessuno.
var magnet_target := Vector3(NAN, NAN, NAN)


## Mentre cade, cerca le piattaforme vicine alla traiettoria. Se ce n'è una
## che sta per mancare di poco, corregge un po' la velocità orizzontale per
## atterrarci. Non tira mai "all'indietro" rispetto a dove si sta andando,
## così saltare giù di proposito da un bordo resta possibile.
func _landing_assist(dir: Vector3, delta: float) -> void:
	var strength := magnet_strength * Game.magnet_scale
	# Si attiva poco prima del punto più alto del salto e per tutta la caduta.
	if not magnet_enabled or strength <= 0.0 or velocity.y > 3.0:
		magnet_target = Vector3(NAN, NAN, NAN)
		_magnet_frame = 0
		return
	if _magnet_frame % MAGNET_SEARCH_EVERY == 0:
		magnet_target = _find_magnet_target(dir, strength)
	_magnet_frame += 1
	if is_nan(magnet_target.x):
		return
	var t := _fall_time(global_position.y - magnet_target.y)
	if t <= 0.0:
		magnet_target = Vector3(NAN, NAN, NAN)
		return
	var here := Vector2(global_position.x, global_position.z)
	var need := (Vector2(magnet_target.x, magnet_target.z) - here) / maxf(t, 0.1)
	var hvel := Vector2(velocity.x, velocity.z)
	_set_hvel(hvel.move_toward(need, magnet_acceleration * strength * delta))


func _find_magnet_target(dir: Vector3, strength: float) -> Vector3:
	var none := Vector3(NAN, NAN, NAN)
	var feet := global_position.y
	var here := Vector2(global_position.x, global_position.z)
	var hvel := Vector2(velocity.x, velocity.z)
	# Conta come piattaforma solo ciò che è più alto di quello che c'è sotto ora.
	var below := _surface_height(here, feet)
	var min_h := (below if not is_nan(below) else -INF) + magnet_min_step

	# Direzione in cui il giocatore vuole andare: input, altrimenti slancio.
	var intent := Vector2(dir.x, dir.z)
	if intent.length() < 0.1:
		intent = hvel
	if intent.length() < 0.5:
		return none  # salto sul posto: nessun aiuto
	intent = intent.normalized()
	var max_speed := maxf(run_speed, hvel.length()) * 1.5

	var best := none
	var best_cost := INF
	for look in MAGNET_LOOKAHEAD:
		var center := here + hvel * look
		for i in MAGNET_DIRECTIONS * MAGNET_RINGS + 1:
			var p := center
			if i > 0:
				var ring := (i - 1) / MAGNET_DIRECTIONS + 1
				# Anelli sfalsati di mezzo passo, per coprire meglio lo spazio.
				var a := TAU * (float(i % MAGNET_DIRECTIONS) + 0.5 * (ring % 2)) / MAGNET_DIRECTIONS
				p += Vector2(cos(a), sin(a)) * magnet_radius * ring / MAGNET_RINGS
			var h := _surface_height(p, feet)
			if is_nan(h) or h < min_h:
				continue
			# Dove sarei quando arrivo a quell'altezza, senza aiuto?
			var t := _fall_time(feet - h)
			var off := p - (here + hvel * t)

			if off.length() > 0.3 and off.normalized().dot(intent) < -0.5:
				continue  # niente aiuti all'indietro
			# Spostamento che la spinta riesce a dare nel tempo rimasto:
			# più è lontano, più serve una caduta lunga (niente "teletrasporti").
			var reach := 0.5 * magnet_acceleration * strength * t * t * 1.3 + 0.1
			if off.length() > reach:
				continue
			# Un po' più dentro il bordo, se lì la superficie continua e ci si arriva.
			if off.length() > 0.05:
				for margin in [magnet_edge_margin, magnet_edge_margin * 0.5]:
					var inner: Vector2 = p + off.normalized() * margin
					if (inner - here - hvel * t).length() > reach:
						continue
					var inner_h := _surface_height(inner, feet)
					if not is_nan(inner_h) and absf(inner_h - h) < 0.1:
						p = inner
						break
			# Velocità orizzontale necessaria per arrivarci in tempo.
			var need := (p - here) / maxf(t, 0.1)
			if need.length() > max_speed:
				continue
			# Preferisce la correzione più piccola; a parità, la superficie più alta
			# (è quella che si incontra prima cadendo).
			var cost := (need - hvel).length() - h * 0.01
			if cost < best_cost:
				best_cost = cost
				best = Vector3(p.x, h, p.y)
	return best

## Altezza della superficie calpestabile sotto il punto (x, z), cercando
## dall'altezza dei piedi in giù. NAN se non c'è niente.
func _surface_height(p: Vector2, from_y: float) -> float:
	_magnet_query.from = Vector3(p.x, from_y + 0.05, p.y)
	_magnet_query.to = Vector3(p.x, from_y - 40.0, p.y)
	_magnet_query.collision_mask = 1
	var hit := get_world_3d().direct_space_state.intersect_ray(_magnet_query)
	if hit.is_empty() or hit.normal.y < 0.7:
		return NAN
	return hit.position.y


## Tempo per scendere di "drop" metri con la velocità verticale attuale.
func _fall_time(drop: float) -> float:
	if drop <= 0.0:
		return 0.0
	var g := gravity * fall_gravity_multiplier
	var v := velocity.y
	return (v + sqrt(v * v + 2.0 * g * drop)) / g


# --- Salti -------------------------------------------------------------------

## Vero se stiamo per toccare terra entro la finestra del jump buffer.
func _about_to_land() -> bool:
	if velocity.y >= 0.0 or not shadow_ray.is_colliding():
		return false
	var height := global_position.y - shadow_ray.get_collision_point().y
	return height <= -velocity.y * jump_buffer_time + 0.1


func _jump() -> void:
	var hspeed := Vector2(velocity.x, velocity.z).length()
	if _chain_timer > 0.0 and hspeed >= chain_min_speed and _chain < jump_velocities.size() - 1:
		_chain += 1
	else:
		_chain = 0
	velocity.y = jump_velocities[_chain]
	_after_jump()
	model.scale = Vector3(0.75, 1.3, 0.75) if _chain < 2 else Vector3(0.65, 1.45, 0.65)
	if _chain == jump_velocities.size() - 1:
		_spin("rotation:x", -TAU, 0.55)


func _air_jump(dir: Vector3) -> void:
	_air_jumps_left -= 1
	velocity.y = air_jump_velocity
	# Il doppio salto permette di cambiare direzione mantenendo la velocità.
	var want := Vector2(dir.x, dir.z)
	if want.length() > 0.3:
		want = want.normalized()
		var speed := maxf(Vector2(velocity.x, velocity.z).length(), walk_speed * 0.5)
		_set_hvel(want * speed)
		model.rotation.y = atan2(-want.x, -want.y)
	_after_jump()
	_chain = 0
	model.scale = Vector3(0.8, 1.25, 0.8)
	_spin("rotation:y", TAU, 0.35)
	_puff()


func _side_flip(dir: Vector3) -> void:
	_skidding = false
	var want := Vector2(dir.x, dir.z)
	want = want.normalized() if want.length() > 0.1 else -Vector2(velocity.x, velocity.z).normalized()
	_set_hvel(want * sideflip_speed)
	model.rotation.y = atan2(-want.x, -want.y)
	velocity.y = sideflip_velocity
	_after_jump()
	_chain = 0
	model.scale = Vector3(0.65, 1.45, 0.65)
	_spin("rotation:x", TAU, 0.6)
	_puff()


# --- Pareti ------------------------------------------------------------------

## Si scivola quando si è in aria, si scende e si spinge contro una parete
## (quasi) verticale.
func _update_wall_slide(dir: Vector3, on_floor: bool) -> void:
	var was_sliding := _wall_sliding
	_wall_sliding = false
	if on_floor or velocity.y > 0.0 or not is_on_wall():
		return
	var n := get_wall_normal()
	if absf(n.y) > 0.3:
		return
	n.y = 0.0
	n = n.normalized()
	if dir.dot(-n) < 0.3 and not (was_sliding and dir.dot(-n) > -0.1):
		return
	_wall_sliding = true
	_wall_normal = n
	_wall_coyote = wall_coyote_time
	_chain = 0


func _wall_jump() -> void:
	var n := _wall_normal
	_wall_sliding = false
	_wall_coyote = 0.0
	velocity.y = wall_jump_velocity
	_set_hvel(Vector2(n.x, n.z) * wall_jump_push)
	model.rotation.y = atan2(-n.x, -n.z)
	_after_jump()
	_can_cut_jump = false
	_chain = 0
	_wall_lock = wall_jump_lock_time
	# Il salto dalla parete ricarica il doppio salto.
	_air_jumps_left = air_jumps
	model.scale = Vector3(0.75, 1.3, 0.75)
	_puff()


# --- Arrampicata -------------------------------------------------------------

func enter_climb_zone(tree: ClimbableTree) -> void:
	if not _climb_candidates.has(tree):
		_climb_candidates.append(tree)


func exit_climb_zone(tree: ClimbableTree) -> void:
	_climb_candidates.erase(tree)


## Ci si aggrappa al tronco toccandolo in aria (mentre si cade o andandoci contro).
func _try_grab_tree() -> void:
	if _climb_cooldown > 0.0 or is_on_floor() or _climb_candidates.is_empty():
		return
	var tree := _climb_candidates[0]
	var to_trunk := tree.global_position - global_position
	to_trunk.y = 0.0
	var height := global_position.y - tree.global_position.y
	if height < 0.1 or height > tree.climb_top + 0.6:
		return
	var moving_in := Vector2(velocity.x, velocity.z).dot(Vector2(to_trunk.x, to_trunk.z).normalized()) > 0.5
	if not moving_in and velocity.y > 0.0:
		return
	_climbing = tree
	_climb_angle = atan2(-to_trunk.x, -to_trunk.z)
	velocity = Vector3.ZERO
	_skidding = false
	_wall_sliding = false
	_chain = 0
	_air_jumps_left = air_jumps
	if _flip_tween:
		_flip_tween.kill()
	flip.rotation = Vector3.ZERO
	model.scale = Vector3(1.15, 0.9, 1.15)


func _climb_process(delta: float, input: Vector2) -> void:
	var tree := _climbing
	var up := -input.y
	var height := global_position.y - tree.global_position.y
	height = clampf(height + up * climb_speed * delta, 0.0, tree.climb_top)
	_climb_angle += input.x * climb_turn_speed * delta
	_climb_moving = absf(up) + absf(input.x)

	var out := Vector3(sin(_climb_angle), 0.0, cos(_climb_angle))
	global_position = tree.global_position + out * (tree.trunk_radius + ClimbableTree.HOLD_DISTANCE) \
		+ Vector3.UP * height
	velocity = Vector3.ZERO
	model.rotation.y = _climb_angle
	model.rotation.x = 0.0
	model.scale = model.scale.lerp(Vector3.ONE, 1.0 - exp(-12.0 * delta))

	if Input.is_action_just_pressed("jump"):
		_climb_jump(out, height >= tree.climb_top - 0.05)
	elif height <= 0.0 and up < 0.0:
		# Arrivati in fondo: si lascia il tronco.
		_release_tree()
	dust.emitting = false
	_animate_limbs(delta, false, 0.0)


func _climb_jump(out: Vector3, at_top: bool) -> void:
	var tree := _climbing
	_release_tree()
	if at_top:
		# Dalla cima si salta attraverso la chioma e si atterra sopra.
		var rise := tree.global_position.y + tree.canopy_top + 0.5 - global_position.y
		velocity.y = sqrt(2.0 * gravity * maxf(rise, 1.0))
		var t := velocity.y / gravity
		var to_center := -out * (tree.trunk_radius + ClimbableTree.HOLD_DISTANCE)
		_set_hvel(Vector2(to_center.x, to_center.z) / t)
		_passing_tree = tree
		for body in tree.get_bodies():
			add_collision_exception_with(body)
		_spin("rotation:x", -TAU, 0.6)
	else:
		velocity.y = climb_jump_velocity
		_set_hvel(Vector2(out.x, out.z) * climb_jump_push)
		model.rotation.y = atan2(-out.x, -out.z)
		_spin("rotation:y", TAU, 0.35)
	_after_jump()
	_can_cut_jump = false
	model.scale = Vector3(0.75, 1.3, 0.75)


func _release_tree() -> void:
	_climbing = null
	_climb_cooldown = 0.35
	_coyote = 0.0
	_was_on_floor = false


## Durante il salto dalla cima si attraversa la chioma; quando si ricomincia
## a scendere l'albero torna solido (e ci si atterra sopra).
func _update_tree_pass() -> void:
	if _passing_tree and velocity.y <= 0.0:
		for body in _passing_tree.get_bodies():
			if is_instance_valid(body):
				remove_collision_exception_with(body)
		_passing_tree = null


func _after_jump() -> void:
	_jump_buffer = 0.0
	_coyote = 0.0
	_chain_timer = 0.0
	_can_cut_jump = true


func _on_landed(fall_speed: float) -> void:
	_chain_timer = chain_window
	_air_jumps_left = air_jumps
	model.scale = Vector3(1.3, 0.7, 1.3)
	if fall_speed > 8.0:
		_puff()


## Chiamata da trampolini e simili.
func bounce(strength: float) -> void:
	velocity.y = strength
	_can_cut_jump = false
	_coyote = 0.0
	_chain = 0
	_skidding = false
	_wall_sliding = false
	_air_jumps_left = air_jumps
	model.scale = Vector3(0.7, 1.4, 0.7)
	_spin("rotation:x", -TAU, 0.55)


## Chiamata dai nemici e dai loro proiettili. "from" è il punto da cui arriva
## il colpo: il giocatore viene spinto nella direzione opposta.
func take_damage(from: Vector3) -> void:
	if _invincible > 0.0 or _dying or Game.completed:
		return
	Game.damage(1)
	if _climbing:
		_release_tree()
	_wall_sliding = false
	_skidding = false
	_chain = 0
	var away := global_position - from
	away.y = 0.0
	if away.length() < 0.01:
		away = model.global_basis.z
	away = away.normalized()
	velocity = away * knockback_speed + Vector3.UP * knockback_up
	_coyote = 0.0
	_can_cut_jump = false
	_hurt_lock = hurt_lock_time
	_invincible = invincibility_time
	model.scale = Vector3(1.3, 0.7, 1.3)
	_puff()
	if Game.health <= 0:
		_die()


## Chiamata quando si salta in testa a un nemico.
func stomp_bounce() -> void:
	velocity.y = stomp_bounce_velocity_held if Input.is_action_pressed("jump") else stomp_bounce_velocity
	_can_cut_jump = false
	_coyote = 0.0
	_chain = 0
	_air_jumps_left = air_jumps
	model.scale = Vector3(0.7, 1.4, 0.7)
	_spin("rotation:x", -TAU, 0.5)
	_puff()


func _die() -> void:
	_dying = true
	_hurt_lock = 99.0
	velocity = Vector3(0.0, 10.0, 0.0)
	_spin("rotation:y", TAU * 4.0, 1.2)
	Game.player_died()


func respawn() -> void:
	global_position = spawn_point
	velocity = Vector3.ZERO
	_chain = 0
	_skidding = false
	_wall_sliding = false
	if _climbing:
		_release_tree()
	reset_physics_interpolation()


# --- Aspetto -----------------------------------------------------------------

func _spin(property: String, amount: float, duration: float) -> void:
	if _flip_tween:
		_flip_tween.kill()
	flip.rotation.x = 0.0
	flip.rotation.y = 0.0
	_flip_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_flip_tween.tween_property(flip, property, amount, duration) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_flip_tween.tween_callback(func() -> void:
		flip.rotation.x = 0.0
		flip.rotation.y = 0.0)


func _puff() -> void:
	land_puff.global_position = global_position
	land_puff.restart()


func _update_visuals(delta: float, dir: Vector3, on_floor: bool) -> void:
	var hvel := Vector2(velocity.x, velocity.z)
	var speed := hvel.length()

	# Orientamento: a terra segue la velocità (in scivolata guarda ancora
	# avanti), in aria si gira lentamente verso il comando.
	if _wall_sliding:
		# Di fronte alla parete, con le mani appoggiate.
		var yaw := atan2(_wall_normal.x, _wall_normal.z)
		model.rotation.y = lerp_angle(model.rotation.y, yaw, 1.0 - exp(-20.0 * delta))
	elif on_floor and speed > 0.3:
		var yaw := atan2(-hvel.x, -hvel.y)
		model.rotation.y = lerp_angle(model.rotation.y, yaw, 1.0 - exp(-model_turn_speed * delta))
	elif not on_floor and dir.length() > 0.1:
		var yaw := atan2(-dir.x, -dir.z)
		model.rotation.y = lerp_angle(model.rotation.y, yaw, 1.0 - exp(-air_turn_speed * delta))

	# Inclinazione: in avanti quando corre, all'indietro quando scivola.
	var lean := 0.0
	if _skidding:
		lean = 0.45
	elif on_floor:
		lean = -0.25 * clampf((speed - walk_speed) / (run_speed - walk_speed), 0.0, 1.0)
	model.rotation.x = lerpf(model.rotation.x, lean, 1.0 - exp(-12.0 * delta))

	model.scale = model.scale.lerp(Vector3.ONE, 1.0 - exp(-12.0 * delta))
	dust.emitting = _wall_sliding or (on_floor and (_skidding or speed > walk_speed + 1.5))
	_animate_limbs(delta, on_floor, speed)


## Animazione procedurale di braccia e gambe (nessuna animazione da file).
## Le rotazioni: gamba/braccio con rotation.x > 0 va in avanti;
## braccio sinistro con rotation.z < 0 (destro > 0) si apre verso l'esterno.
func _animate_limbs(delta: float, on_floor: bool, speed: float) -> void:
	var leg_l_x := 0.0
	var leg_r_x := 0.0
	var arm_l_rot := Vector3(0.0, 0.0, -0.25)
	var arm_r_rot := Vector3(0.0, 0.0, 0.25)
	var bob := 0.0
	var sway := 0.0
	var head_y := _head_rest_y

	if _climbing:
		# Abbracciato al tronco; gambe e braccia si alternano mentre si sale.
		if _climb_moving > 0.1:
			_walk_cycle += delta * 9.0
		var s := sin(_walk_cycle)
		leg_l_x = 0.9 + s * 0.35
		leg_r_x = 0.9 - s * 0.35
		arm_l_rot = Vector3(1.9 - s * 0.35, 0.0, -0.35)
		arm_r_rot = Vector3(1.9 + s * 0.35, 0.0, 0.35)
	elif _wall_sliding:
		# Mani contro la parete, gambe leggermente in avanti.
		leg_l_x = 0.45
		leg_r_x = 0.1
		arm_l_rot = Vector3(2.4, 0.0, -0.45)
		arm_r_rot = Vector3(2.4, 0.0, 0.45)
	elif _skidding:
		# Gambe puntate in avanti, braccia all'indietro per bilanciarsi.
		leg_l_x = 0.7
		leg_r_x = 0.5
		arm_l_rot = Vector3(-0.9, 0.0, -1.0)
		arm_r_rot = Vector3(-0.9, 0.0, 1.0)
	elif on_floor and speed > 0.5:
		var run_amount := clampf((speed - walk_speed) / (run_speed - walk_speed), 0.0, 1.0)
		_walk_cycle += delta * (6.0 + speed * 1.2)
		var s := sin(_walk_cycle)
		var stride := lerpf(0.6, 0.95, run_amount)
		leg_l_x = s * stride
		leg_r_x = -s * stride
		arm_l_rot = Vector3(-s * stride * 0.9, 0.0, -lerpf(0.25, 0.5, run_amount))
		arm_r_rot = Vector3(s * stride * 0.9, 0.0, lerpf(0.25, 0.5, run_amount))
		bob = absf(cos(_walk_cycle)) * lerpf(0.03, 0.06, run_amount)
		sway = s * 0.06
	elif not on_floor:
		if velocity.y > 0.0:
			# In salita: braccio alzato a pugno chiuso, una gamba piegata.
			leg_l_x = 0.8
			leg_r_x = -0.3
			arm_l_rot = Vector3(0.2, 0.0, -2.7)
			arm_r_rot = Vector3(0.0, 0.0, 0.7)
		else:
			# In caduta: braccia aperte.
			leg_l_x = 0.3
			leg_r_x = -0.2
			arm_l_rot = Vector3(0.0, 0.0, -1.3)
			arm_r_rot = Vector3(0.0, 0.0, 1.3)
	else:
		# Fermo: leggero respiro.
		_idle_time += delta
		head_y += sin(_idle_time * 2.5) * 0.008
		arm_l_rot.z -= sin(_idle_time * 2.5) * 0.04
		arm_r_rot.z += sin(_idle_time * 2.5) * 0.04

	var t := 1.0 - exp(-18.0 * delta)
	leg_l.rotation.x = lerp_angle(leg_l.rotation.x, leg_l_x, t)
	leg_r.rotation.x = lerp_angle(leg_r.rotation.x, leg_r_x, t)
	arm_l.rotation = arm_l.rotation.lerp(arm_l_rot, t)
	arm_r.rotation = arm_r.rotation.lerp(arm_r_rot, t)
	flip.position.y = lerpf(flip.position.y, _flip_rest_y + bob, t)
	flip.rotation.z = lerpf(flip.rotation.z, sway, t)
	head.position.y = lerpf(head.position.y, head_y, t)


## Ombra circolare sempre esattamente sotto i piedi: fondamentale nei platform 3D
## per capire dove si atterrerà.
func _update_blob_shadow() -> void:
	shadow_ray.force_raycast_update()
	if not shadow_ray.is_colliding():
		blob_shadow.visible = false
		return
	blob_shadow.visible = true
	var point := shadow_ray.get_collision_point()
	var normal := shadow_ray.get_collision_normal()
	var size := clampf(1.0 - (global_position.y - point.y) / 25.0, 0.4, 1.0)
	var b := Basis(Quaternion(Vector3.UP, normal)).scaled(Vector3(size, 1.0, size))
	blob_shadow.global_transform = Transform3D(b, point + normal * 0.03)
