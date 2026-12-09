@tool
class_name IlluminatiBanker
extends BaseEnemy
## Banchiere Illuminati (Mondo 2, Megalopoli): omino in frac nero con un
## cilindro sproporzionato, monocolo a triangolo dorato e tre monete d'oro che
## gli orbitano attorno facendogli da scudo.
## Ogni "throw_interval" secondi scaglia una moneta dritta verso Tim e poi la
## rigenera.
## - La livella rimbalza sulle monete: bisogna colpirlo nel varco tra l'una e
##   l'altra (più facile subito dopo un lancio).
## - La moneta lanciata si può ribattere con la livella: lo colpisce.
## - Saltargli in testa (sul cilindro) funziona sempre.

@export var detect_radius := 11.0
@export var throw_interval := 2.0
@export var throw_speed := 9.0
## Secondi per far ricomparire una moneta lanciata.
@export var regen_time := 1.3
@export var orbit_radius := 1.0
@export var orbit_speed := 2.0
@export_range(0.0, 1.0, 0.01) var phase := 0.0

const COINS := 3
## Metà dell'angolo coperto da ogni moneta (radianti).
const COIN_COVER := 0.55
const ORBIT_HEIGHT := 0.75

var _orbit := 0.0
var _timer := 0.0
var _coins: Array[Node3D] = []
var _coin_away: Array[float] = []  # < 0: al suo posto; altrimenti tempo alla rigenerazione
var _pool: Array[EnemyShot] = []
var _hat: Node3D
var _gold: StandardMaterial3D


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	_timer = throw_interval * (1.0 - phase) + 0.8
	_pool = EnemyShot.make_pool(self, 2, _make_coin_shot)


func _build() -> void:
	add_body_capsule(0.38, 1.4)
	var black := mat(Color(0.08, 0.08, 0.1), 0.45)
	var white := mat(Color(0.97, 0.97, 0.97), 0.5)
	var skin := mat(Color(1.0, 0.82, 0.68), 0.6)
	var red := mat(Color(0.7, 0.1, 0.12), 0.5)
	_gold = glow(Color(1.0, 0.78, 0.2), 0.7)
	_gold.metallic = 0.8
	_gold.roughness = 0.25
	for sx in [-1.0, 1.0]:
		part(model, "capsule", Vector3(0.09, 0.42, 0), black, Vector3(0.11 * sx, 0.2, 0))
		part(model, "box", Vector3(0.15, 0.08, 0.24), black, Vector3(0.11 * sx, 0.03, -0.04))
	# Frac: corpo, camicia, papillon e code dietro.
	part(model, "box", Vector3(0.5, 0.5, 0.36), black, Vector3(0, 0.62, 0))
	part(model, "prism", Vector3(0.2, 0.32, 0.02), white, Vector3(0, 0.7, -0.185), Vector3(0, 0, 180))
	part(model, "prism", Vector3(0.18, 0.08, 0.04), red, Vector3(0, 0.84, -0.2), Vector3(0, 0, 90))
	for sx in [-1.0, 1.0]:
		part(model, "box", Vector3(0.16, 0.42, 0.04), black, Vector3(0.11 * sx, 0.3, 0.2), Vector3(12, 0, 6 * sx))
		part(model, "capsule", Vector3(0.08, 0.42, 0), black, Vector3(0.31 * sx, 0.6, 0), Vector3(0, 0, 15 * sx))
		part(model, "sphere", Vector3(0.08, 0, 0), white, Vector3(0.36 * sx, 0.4, 0))
	# Testa con baffi e monocolo triangolare.
	var head := Node3D.new()
	head.position.y = 1.08
	model.add_child(head)
	part(head, "sphere", Vector3(0.32, 0.6, 0), skin)
	part(head, "capsule", Vector3(0.045, 0.3, 0), mat(Color(0.85, 0.85, 0.85), 0.8), Vector3(0, -0.1, -0.29), Vector3(0, 0, 90))
	part(head, "sphere", Vector3(0.045, 0, 0), black, Vector3(-0.11, 0.05, -0.29))
	var mono := part(head, "prism", Vector3(0.22, 0.2, 0.03), _gold, Vector3(0.11, 0.06, -0.3))
	mono.name = "Monocolo"
	part(head, "prism", Vector3(0.14, 0.12, 0.031), glow(Color(1.0, 1.0, 0.8), 2.0), Vector3(0.11, 0.05, -0.31))
	part(head, "sphere", Vector3(0.035, 0, 0), black, Vector3(0.11, 0.04, -0.33))
	# Cilindro sproporzionato.
	_hat = Node3D.new()
	_hat.position.y = 0.26
	head.add_child(_hat)
	part(_hat, "cyl", Vector3(0.42, 0.04, 0.42), black, Vector3(0, 0.0, 0))
	part(_hat, "cyl", Vector3(0.27, 0.75, 0.3), black, Vector3(0, 0.38, 0))
	part(_hat, "cyl", Vector3(0.275, 0.1, 0.275), red, Vector3(0, 0.08, 0))
	# Monete in orbita.
	for i in COINS:
		var c := Node3D.new()
		model.add_child(c)
		part(c, "cyl", Vector3(0.3, 0.07, 0.3), _gold, Vector3.ZERO, Vector3(90, 0, 0))
		part(c, "prism", Vector3(0.24, 0.2, 0.08), mat(Color(0.75, 0.5, 0.1), 0.4, 0.6), Vector3(0, 0, 0))
		_coins.append(c)
		_coin_away.append(-1.0)
	_place_coins()

	add_hurtbox(_capsule(0.45, 1.9), Vector3(0, 0.95, 0), 0.55)


func _capsule(r: float, h: float) -> CapsuleShape3D:
	var s := CapsuleShape3D.new()
	s.radius = r
	s.height = h
	return s


func _make_coin_shot(shot: EnemyShot) -> Node3D:
	shot.radius = 0.3
	shot.shooter = self
	shot.spin = Vector3(0, 14.0, 0)
	var v := Node3D.new()
	shot.add_child(v)
	part(v, "cyl", Vector3(0.3, 0.07, 0.3), _gold, Vector3.ZERO, Vector3(90, 0, 0), false)
	return v


## Angolo (nel piano orizzontale, in coordinate del mondo) della moneta i.
func _coin_angle(i: int) -> float:
	return _orbit + TAU * i / COINS


func _place_coins() -> void:
	for i in _coins.size():
		var a := _coin_angle(i) - rotation.y  # le monete orbitano nel mondo, non col corpo
		_coins[i].position = Vector3(sin(a) * orbit_radius, ORBIT_HEIGHT + sin(_orbit * 2.0 + i) * 0.08,
			cos(a) * orbit_radius)
		_coins[i].rotation.y = a


func _physics_process(delta: float) -> void:
	_state_time += delta
	_orbit = fmod(_orbit + orbit_speed * delta, TAU)
	var player := get_player()
	var active := false
	if player:
		var d := player.global_position - global_position
		active = d.length() < detect_radius and absf(d.y) < 5.0
		if active:
			turn_towards(yaw_to(player.global_position), delta, 4.0)
	for i in COINS:
		if _coin_away[i] >= 0.0:
			_coin_away[i] -= delta
			if _coin_away[i] < 0.0:
				_coins[i].visible = true
				_coins[i].scale = Vector3.ONE * 0.1
				create_tween().tween_property(_coins[i], "scale", Vector3.ONE, 0.25) \
					.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_place_coins()
	# Saltella da un piede all'altro, compiaciuto.
	model.position.y = absf(sin(_state_time * 3.0)) * 0.04
	if active:
		_timer -= delta
		if _timer <= 0.0:
			_timer = throw_interval
			_throw(player)
	if not is_on_floor():
		velocity.y -= gravity * delta
		move_enemy()


func _throw(player: Player) -> void:
	# Lancia la moneta più vicina alla direzione di Tim.
	var target := player.global_position + Vector3.UP * 0.8
	var to := target - global_position
	var want := atan2(to.x, to.z)
	var best := -1
	var best_d := INF
	for i in COINS:
		if _coin_away[i] >= 0.0:
			continue
		var d := absf(angle_difference(_coin_angle(i), want))
		if d < best_d:
			best_d = d
			best = i
	if best < 0:
		return
	var shot := EnemyShot.take(_pool)
	if shot == null:
		return
	var from := _coins[best].global_position
	_coins[best].visible = false
	_coin_away[best] = regen_time
	var dir := (onto_plane(target) - from).normalized()
	shot.fire(from, dir * throw_speed, 3.0)
	Sfx.play_at(self, Sfx.tone(1800.0, 0.12, 900.0, 0.2), 18.0)


## La livella passa solo nel varco tra le monete.
func hit_by_weapon(from: Vector3) -> void:
	if _dead:
		return
	var to := from - global_position
	var a := atan2(to.x, to.z)
	for i in COINS:
		if _coin_away[i] < 0.0 and absf(angle_difference(_coin_angle(i), a)) < COIN_COVER:
			clank(_coins[i].global_position)
			Sfx.play_at(self, Sfx.tone(2400.0, 0.1, -300.0, 0.2))
			return
	_drop_coins()
	defeat_fly(from)


func hit_by_projectile(from: Vector3) -> void:
	if _dead:
		return
	_drop_coins()
	defeat_fly(from)


func _on_stomped(_player: Player) -> void:
	_drop_coins()
	defeat_squash()


func _drop_coins() -> void:
	for s in _pool:
		s.finish()
	for c in _coins:
		var tw := c.create_tween()
		tw.tween_property(c, "scale", Vector3.ONE * 0.01, 0.2)
