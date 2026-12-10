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
## - accovacciamento (si passa sotto gli ostacoli bassi) e salto da
##   accucciato, molto più alto, con capriola all'indietro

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
## In cima al salto, tenendo premuto, la gravità cala per un attimo: una
## breve "sospensione" che dà tempo per mirare l'atterraggio.
@export var apex_threshold := 3.5
@export_range(0.1, 1.0, 0.05) var apex_gravity_multiplier := 0.45
## Più si va veloci, più si salta in alto (bonus a piena corsa, m/s).
@export var jump_speed_bonus := 1.5
## Bordo mancato di poco (piedi fino a tanto sotto il piano, in m): Tim ci
## si issa sopra da solo invece di sbatterci contro.
@export var ledge_assist_height := 0.6

@export_group("Accovacciamento")
## Velocità massima camminando accucciati.
@export var crouch_speed := 2.5
## Salto da accucciato: molto più alto del salto normale.
@export var crouch_jump_velocity := 19.0
## Spinta all'indietro del salto da accucciato (capriola alla Mario).
@export var crouch_jump_back := 2.5
## Altezza della capsula di collisione da accucciati (in piedi è 1.5 m):
## si passa sotto gli ostacoli più bassi di così.
@export var crouch_height := 0.95

@export_group("Rotolata")
## Tenendo premuto GIÙ a terra Tim si arrotola a palla e rotola (passa sotto
## gli ostacoli bassi); al rilascio salta. Velocità minima della palla.
@export var roll_speed := 8.0
@export var roll_max_speed := 12.5
## Quanto si può sterzare rotolando (radianti al secondo).
@export var roll_turn_rate := 3.5
## Salto al rilascio della rotolata (lo slancio in avanti si conserva).
@export var roll_jump_velocity := 14.0

@export_group("Comandi semplificati")
## Comandi pensati per il touch: tenendo premuto il salto da fermi si fa il
## salto alto (senza tasto per accucciarsi) e per il salto a muro basta
## toccare la parete e premere salto, senza spingerci contro.
@export_enum("Solo touch", "Sempre", "Mai") var simple_controls := 0
## Quanto tenere premuto il salto (da fermi) per il salto alto (s).
@export var high_jump_hold_time := 0.25
## Sopra questa velocità il salto parte subito (niente carica).
@export var charge_max_speed := 2.5
## Lasciando il joystick in aria si frena così (m/s²): atterraggi precisi.
@export var touch_air_brake := 16.0
## Con i comandi touch il magnetismo è più forte di questo fattore.
@export var touch_magnet_boost := 1.5

@export_group("Binari")
## Accelerazione in discesa (e frenata in salita) scivolando sui binari.
@export var grind_slope_accel := 16.0
## Spinta laterale del salto da un binario (per passare a quello accanto).
@export var grind_side_jump := 4.0
## Quanto Tim si gira di lato sul binario, come su uno skate (gradi).
@export var grind_stance_degrees := 70.0

@export_group("Indicatore di atterraggio")
## In aria, un cerchio a terra mostra dove si trova (e dove cadrà) Tim.
@export var landing_marker := true
@export var landing_marker_color := Color(1.0, 0.92, 0.35, 0.85)
## Raggio del cerchio in metri.
@export var landing_marker_radius := 0.5
## Altezza dal suolo da cui il cerchio inizia a comparire.
@export var landing_marker_min_height := 0.35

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

@export_group("Corde")
## Velocità di salita/discesa lungo la corda (m/s).
@export var rope_climb_speed := 3.5
## Quanto vicino alla corda bisogna passare per aggrapparsi (m).
@export var rope_grab_radius := 0.8
## Salto dalla corda: spinta verso l'alto e in avanti (si somma lo slancio
## dell'oscillazione).
@export var rope_jump_velocity := 12.5
@export var rope_jump_push := 5.0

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

@export_group("Schianto a terra")
## GIÙ in aria: Tim si ferma un istante, poi piomba giù dritto. Atterrando
## attiva ciò che c'è sotto (cartongesso, piattaforme "in bolla", ripetitori).
@export var ground_pound_enabled := true
## Pausa a mezz'aria prima della picchiata (s).
@export var ground_pound_stall := 0.22
@export var ground_pound_speed := 26.0
## Secondi fermi dopo l'impatto.
@export var ground_pound_land_lock := 0.2

@export_group("Ghiaccio")
## Sulle superfici scivolose (gruppo "slippery") si accelera di meno...
@export_range(0.05, 1.0, 0.05) var ice_acceleration := 0.3
## ...si frena molto di meno (si continua a scivolare)...
@export_range(0.02, 1.0, 0.01) var ice_deceleration := 0.08
## ...e si sterza più lentamente.
@export_range(0.05, 1.0, 0.05) var ice_turning := 0.3

@export_group("Magnetismo")
## Aiuto all'atterraggio: mentre cade, il personaggio viene attirato
## leggermente verso la piattaforma più vicina se sta per mancarla.
## Utile soprattutto con i comandi touch.
@export var magnet_enabled := true
## Forza dell'aiuto. Si moltiplica con Game.magnet_scale (tasto M in gioco).
@export_range(0.0, 3.0, 0.05) var magnet_strength := 1.0
## Fin dove cerca piattaforme attorno al punto in cui atterreresti (m).
@export var magnet_radius := 2.0
## Correzione massima della velocità orizzontale (m/s) con forza 1: oltre,
## la piattaforma è considerata "mancata di molto" e non si aiuta.
@export var magnet_max_correction := 2.5
## Rapidità con cui si applica la correzione (m/s²) con forza 1.
@export var magnet_acceleration := 30.0
## Il magnetismo si attiva quando la velocità verticale scende sotto questa.
@export var magnet_start_vy := 7.0
## Quanto all'interno del bordo cerca di farti atterrare (m).
@export var magnet_edge_margin := 0.5
## Una superficie conta come "piattaforma" se è almeno così più alta
## del punto in cui atterreresti (m).
@export var magnet_min_step := 0.4

@export_group("Livella (arma)")
## Vero se il personaggio ha già la livella (di solito si trova nel livello).
@export var has_weapon := false:
	set(value):
		has_weapon = value
		if is_node_ready():
			_weapon.visible = value
## Durata di un colpo, dalla carica alla fine del movimento (s).
@export var attack_duration := 0.3
## Pausa minima tra la fine di un colpo e il successivo (s).
@export var attack_cooldown := 0.08
## Portata del colpo, dal centro del personaggio (m).
@export var attack_range := 1.75
## Piccolo scatto in avanti quando si colpisce da terra (m/s).
@export var attack_lunge := 3.0
## Colpendo in aria si viene sostenuti per un attimo (una volta per salto).
@export var attack_air_hop := 5.0
## Velocità delle palle di fuoco rimandate indietro con la livella.
@export var fireball_reflect_speed := 15.0
## La palla torna verso chi l'ha sparata solo se sei girato verso di lui
## entro quest'angolo (gradi); altrimenti viene solo deviata in avanti.
@export_range(0.0, 90.0) var fireball_return_angle := 35.0
## Breve "fermo immagine" quando si colpisce qualcosa (s). 0 = niente.
@export var hit_stop_time := 0.06
## Dove si impugna la livella rispetto all'osso della mano (m; -Y = verso le dita).
@export var weapon_grip_offset := Vector3(0.0, -0.06, 0.0)
## A riposo la livella punta in avanti, inclinata di quest'angolo (gradi;
## positivo = verso il basso, negativo = verso l'alto).
@export_range(-60.0, 90.0) var weapon_rest_angle := -12.0

@export_group("Cappello di stagnola")
## Power-up: protegge dalle onde della Terra tonda. Finché lo indossi, un
## colpo fa volare via il cappello invece di toglierti un cuore.
@export var has_foil_hat := false:
	set(value):
		has_foil_hat = value
		if is_node_ready():
			foil_hat.visible = value
## Posizione del cappello rispetto all'osso della testa (m, assi del modello).
@export var foil_hat_offset := Vector3(0.0, 0.8, 0.0)
@export var foil_hat_tilt_degrees := Vector3(-5.0, 0.0, 4.0)
## Posizione del cappello da esploratore rispetto all'osso della testa.
@export var whip_hat_offset := Vector3(0.0, 0.7, 0.0)

@export_group("Tuta Astro e Scarponi Magnetici")
## Power-up: con la Tuta Astro le scie chimiche non fanno male.
## Come la livella, si perde quando si viene colpiti (e ricompare al suo posto).
@export var has_astro_suit := false:
	set(value):
		has_astro_suit = value
		if _astro_pack:
			_astro_pack.visible = value
## Power-up: con gli Scarponi Magnetici non si scivola sul ghiaccio e lo
## schianto a terra diventa "sismico" (frantuma lo scudo delle guardie vicine).
@export var has_magnet_boots := false:
	set(value):
		has_magnet_boots = value
		for b in _boots:
			b.visible = value
## Raggio dell'onda dello schianto sismico (m).
@export var quake_radius := 3.6

@export_group("Cappello e Frusta")
## Power-up: con Cappello e Frusta, premendo COLPO vicino a un anello d'oro
## (WhipAnchor) Tim ci lancia la frusta e oscilla appeso; lontano dagli anelli
## la frusta schiocca e colpisce i nemici davanti. Si perde se colpiti.
@export var has_whip := false:
	set(value):
		has_whip = value
		if _whip_hat:
			_whip_hat.visible = value
		if _whip_coil:
			_whip_coil.visible = value
## Distanza massima a cui si aggancia un anello (m).
@export var whip_range := 10.0
## Lunghezza massima della frusta mentre si oscilla (si riavvolge fin qui).
@export var whip_max_length := 7.5
## Spinta della levetta durante l'oscillazione (m/s²).
@export var whip_pump := 10.0
## Salto lasciando la frusta.
@export var whip_jump_velocity := 9.0
## Portata dello schiocco contro i nemici (m).
@export var whip_crack_reach := 4.5

@export_group("Animazioni")
## Velocità a cui l'animazione di camminata / corsa va a velocità normale:
## più bassa = gambe più veloci.
@export var walk_anim_speed := 2.6
@export var run_anim_speed := 5.5
## Velocità generale delle animazioni: sopra 1 sono più scattanti, "cartoon".
@export_range(0.5, 2.5, 0.05) var animation_speed_scale := 1.35:
	set(value):
		animation_speed_scale = value
		if _rig:
			_rig.base_speed = value

@export_group("Braccia cartoon")
## Braccia alla Super Mario: staccate dal corpo, gomiti piegati e pugni in
## avanti; camminando e correndo pompano in opposizione alle gambe. Le
## animazioni KayKit (fatte per braccia lunghe) terrebbero le mani di Tim
## ferme sulla pancia. Colpo, arrampicata, danno ed esultanza usano invece
## la posa originale dell'animazione.
@export var cartoon_arms := true
## Braccia più lunghe (e un po' più grosse) per le pose cartoon.
@export_range(0.5, 2.0, 0.05) var arm_scale := 1.35:
	set(value):
		arm_scale = value
		if _rig:
			_rig.head_tilt.arm_scale = value
## Dimensione delle mani rispetto al modello originale (1 = invariate),
## indipendente da arm_scale.
@export_range(0.5, 2.0, 0.05) var hand_scale := 1.0:
	set(value):
		hand_scale = value
		if _rig:
			_rig.head_tilt.hand_scale = value
## Da fermo: apertura dai fianchi e piega del gomito (gradi).
@export_range(0.0, 90.0) var arm_idle_side := 45.0
@export_range(0.0, 150.0) var arm_idle_bend := 35.0
## Camminata: oscillazione avanti/indietro e piega del gomito (gradi).
@export_range(0.0, 90.0) var arm_walk_swing := 35.0
@export_range(0.0, 150.0) var arm_walk_bend := 70.0
## Corsa: oscillazione e piega del gomito (gradi).
@export_range(0.0, 90.0) var arm_run_swing := 55.0
@export_range(0.0, 150.0) var arm_run_bend := 95.0
## Apertura dai fianchi mentre si muove (gradi).
@export_range(0.0, 90.0) var arm_move_side := 38.0
## In aria: apertura e piega del gomito (gradi).
@export_range(0.0, 90.0) var arm_air_side := 60.0
@export_range(0.0, 150.0) var arm_air_bend := 40.0

@export_group("Juice: squash & stretch")
## Allungamento al momento del salto (poi torna elasticamente a 1).
@export var jump_stretch := Vector3(0.85, 1.2, 0.85)
## Schiacciamento all'atterraggio.
@export var land_squash := Vector3(1.25, 0.75, 1.25)
## Quanto dura lo schiacciamento prima di rimbalzare indietro (s).
@export_range(0.0, 0.5, 0.01) var land_squash_time := 0.1
## Quanto resta allungato al momento del salto prima di rimbalzare (s).
@export_range(0.0, 0.5, 0.01) var jump_stretch_time := 0.08
## Durata del ritorno elastico a Vector3.ONE (s).
@export_range(0.05, 1.5, 0.01) var squash_return_time := 0.45
## Sotto questa velocità di caduta l'atterraggio schiaccia di meno (m/s).
@export var land_squash_full_speed := 14.0
## Tipo di rimbalzo del ritorno: elastico (più gommoso) o "back" (più secco).
@export var squash_elastic := true

@export_group("Juice: inclinazione")
## Inclinazione in avanti alla velocità di corsa (gradi).
@export_range(0.0, 45.0) var tilt_max_pitch := 14.0
## Inclinazione laterale massima in curva (gradi).
@export_range(0.0, 45.0) var tilt_max_roll := 18.0
## Quanto si inclina di lato per ogni rad/s di sterzata (a velocità di corsa).
@export var tilt_roll_strength := 0.12
## Velocità con cui l'inclinazione raggiunge il valore voluto.
@export var tilt_speed := 10.0
## Inclinazione all'indietro durante la scivolata (gradi).
@export var skid_lean := 25.0

@export_group("Nuoto")
## Velocità di nuoto (orizzontale; nelle sezioni 2D anche in verticale).
@export var swim_speed := 6.0
@export var swim_acceleration := 12.0
## Rallentamento in acqua senza comandi.
@export var swim_drag := 5.0
## In acqua si affonda piano fino a questa velocità.
@export var swim_sink_speed := 2.2
@export var swim_gravity := 7.0
## Bracciata (tasto salto sott'acqua): spinta verso l'alto.
@export var swim_stroke_velocity := 6.0
## Tenendo premuto il salto si risale con calma.
@export var swim_rise_speed := 3.0
## Tenendo premuto GIÙ ci si tuffa verso il fondo.
@export var swim_dive_speed := 6.0
## Salto fuori dall'acqua (dal pelo dell'acqua).
@export var swim_exit_velocity := 13.5
## Tim in muta da sub (livelli di mare): maschera alzata sulla fronte fuori
## dall'acqua, abbassata sugli occhi quando nuota.
@export var diver_outfit := false

@export_group("Varie")
@export var kill_height := -20.0

@onready var model: Node3D = $Model
@onready var flip: Node3D = $Model/Flip
@onready var tim: Node3D = $Model/Flip/TimFoil
@onready var foil_hat: Node3D = $Model/Flip/FoilHat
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
var _crouching := false
var _crouch_jumping := false  # in aria dopo un salto da accucciato
var _charging := false  # salto tenuto premuto da fermi (comandi semplificati)
var _charge_t := 0.0
var _charged := false
var _body_shape: CapsuleShape3D
var _stand_height := 1.5
var _on_ice := false
# Pareti
var _wall_sliding := false
var _wall_normal := Vector3.ZERO
var _wall_coyote := 0.0
var _wall_lock := 0.0
## Dopo un salto a muro il freno in aria del touch resta spento per un po'.
var _no_air_brake := 0.0
# Arrampicata
var _climb_candidates: Array[ClimbableTree] = []
var _climbing: ClimbableTree = null
## Corda a cui si è aggrappati (null = nessuna).
var _rope: SwingRope = null
## Distanza delle mani dal gancio della corda.
var _rope_d := 0.0
## Angolo (attorno alla corda) da cui la si guarda.
var _rope_angle := 0.0
## Corda appena lasciata: per un attimo non ci si riaggrappa.
var _rope_ignore: SwingRope = null
var _rope_ignore_t := 0.0
## Lanciati da una LaunchPad: l'arco è calcolato, niente aiuti né controllo
## in aria finché non si atterra (o si fa il doppio salto).
var _launched := false
var _climb_angle := 0.0
var _climb_cooldown := 0.0
var _climb_moving := 0.0
var _passing_tree: ClimbableTree = null
# Danni
var _invincible := 0.0
var _hurt_lock := 0.0
var _dying := false
# Animazione
var _flip_rest_y := 0.0
## In palla (vedi la rotolata).
var _rolling := false
var _flip_tween: Tween
var _squash_tween: Tween
var _prev_yaw := 0.0
var _roll := 0.0
# Livella
const SPIRIT_LEVEL := preload("res://weapons/spirit_level.tscn")
## Inizio della fase "pericolosa" del colpo e sua durata (s).
const ATTACK_ACTIVE_START := 0.04
const ATTACK_ACTIVE_END := 0.22
var _weapon_holder: Node3D
var _weapon: Node3D
var _weapon_trail: CPUParticles3D
var _attack_t := -1.0  # tempo dall'inizio del colpo; < 0 = non sta colpendo
var _attack_cd := 0.0
var _attack_buffer := 0.0  # tasto premuto durante un colpo: parte appena possibile
var _attack_side := 1.0  # fendenti alterni: dritto e rovescio
var _combo_timer := 0.0
var _attack_spin := false  # in aria: giravolta a 360°
var _air_hop_used := false
var _attack_hits: Array[Node] = []
var _attack_count := 0  # cresce a ogni colpo: fa ripartire l'animazione
# Animazioni KayKit sul modello di Tim
const RIG_ATTACK_ANIM := "Melee_1H_Attack_Slice_Horizontal"
const RIG_ATTACK_SPEED := 1.2
const RIG_ATTACK_FROM := 0.15
const RIG_CLIMB_ANIM := "Crawling"
const RIG_CLIMB_OFFSET := Vector3(0.0, 0.25, -0.2)
## La testa (enorme) si piega verso il tronco mentre si arrampica.
const RIG_CLIMB_HEAD_NOD := 1.1
const RIG_WALL_ANIM := "Jump_Idle"
const RIG_SKID_ANIM := "Dodge_Backward"
## Nuoto: posa distesa alzata al centro della capsula; il petto è il punto
## che decide se si è in acqua.
const SWIM_OFFSET := Vector3(0.0, 0.45, 0.25)
const SWIM_CHEST := 1.0
const DIVER_MASK_UP := "res://assets/tim_diver/mask_up/tim_diver_mask_up.fbx"
const DIVER_MASK_DOWN := "res://assets/tim_diver/mask_down/tim_diver_mask_down.fbx"
var _rail: GrindRail = null
var _rail_offset := 0.0
var _rail_speed := 0.0
var _rail_cooldown := 0.0
var _grind_blend := 0.0
## In aria dopo aver lasciato un binario: lo slancio non si perde.
var _rail_momentum := false
var _grind_sparks: CPUParticles3D
var _rig: CharacterRig
var _rig_attack_count := 0
var _land_anim := 0.0  # tempo rimasto all'animazione di atterraggio
var _tim_rest: Transform3D
## Nuoto: volume d'acqua in cui si è (null = fuori dall'acqua).
var _water: WaterVolume = null
var _water_ignore_t := 0.0  # dopo il salto fuori dall'acqua
var _swim_blend := 0.0  # 0 = in piedi, 1 = disteso a nuotare
var _swim_kick := 0.0  # bracciata in corso (per l'animazione)
var _bubbles: CPUParticles3D
## Muta da sub: le mesh con la maschera alzata e quella abbassata (stesso scheletro).
var _mask_up: Array[MeshInstance3D] = []
var _mask_down: Array[MeshInstance3D] = []
var _climb_blend := 0.0
var _landing_marker: Node3D
var _landing_marker_mat: StandardMaterial3D
var _landing_marker_time := 0.0
var _weapon_size := 1.0  # dimensione della livella (animata quando la si raccoglie)
var _pound := 0  # schianto a terra: 0 = no, 1 = sospeso, 2 = in picchiata
var _pound_t := 0.0
## Corrente d'aria verso l'alto (camini di scarico): velocità verticale cercata.
var _updraft := 0.0
var _updraft_t := 0.0
var _astro_pack: Node3D
var _boots: Array[Node3D] = []
var _whip_hat: Node3D
## Cappelli che si sollevano in caduta: ognuno sta dentro un "supporto"
## agganciato alla testa e si muove solo rispetto a quello (la sua scala resta
## libera per l'animazione di quando lo si raccoglie).
var _hat_holders: Array[Node3D] = []  # i galleggianti
## Quanto il cappello è sollevato dalla testa (m).
var _hat_lift := 0.0
var _hat_time := 0.0
## Fase dell'oscillazione a foglia morta mentre ridiscende.
var _hat_phase := 0.0
var _whip_coil: Node3D
## Frusta: anello a cui si è appesi (null = nessuno), lunghezza attuale e voluta.
var _whip_anchor: WhipAnchor = null
var _whip_len := 0.0
var _whip_goal := 0.0
var _whip_target: WhipAnchor = null
var _whip_line: MeshInstance3D
var _whip_crack_t := -1.0
var _whip_crack_dir := Vector3.FORWARD
## Corsa sui binari in corso (RunnerTrack) o null.
var _runner: Node = null


func _ready() -> void:
	spawn_point = global_position
	_flip_rest_y = flip.position.y
	_air_jumps_left = air_jumps
	# Copia della capsula: accucciandosi la si accorcia.
	var col := $CollisionShape3D as CollisionShape3D
	_body_shape = (col.shape as CapsuleShape3D).duplicate()
	col.shape = _body_shape
	_stand_height = _body_shape.height
	if diver_outfit:
		_use_diver_models()
	_setup_rig()
	_build_weapon()
	_build_landing_marker()
	_build_grind_sparks()
	_build_bubbles()
	foil_hat.visible = has_foil_hat
	_prev_yaw = model.rotation.y
	Game.time_up.connect(_on_time_up)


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
	_no_air_brake = maxf(_no_air_brake - delta, 0.0)
	_wall_coyote = maxf(_wall_coyote - delta, 0.0)
	_update_tree_pass()

	_attack_cd = maxf(_attack_cd - delta, 0.0)
	_combo_timer = maxf(_combo_timer - delta, 0.0)

	if _climbing:
		if _attack_t >= 0.0:
			_end_attack()
		_climb_process(delta, input)
		_update_blob_shadow()
		return

	_rope_ignore_t = maxf(_rope_ignore_t - delta, 0.0)
	if _rope:
		_rope_process(delta, input, has_control)
		_update_blob_shadow()
		return

	_update_whip_crack(delta)
	if _whip_anchor:
		_whip_process(delta, dir, has_control)
		_update_blob_shadow()
		return

	_rail_cooldown = maxf(_rail_cooldown - delta, 0.0)
	if _rail:
		_grind_process(delta, dir, has_control)
		_update_blob_shadow()
		return

	_water_ignore_t = maxf(_water_ignore_t - delta, 0.0)
	if _check_water():
		_swim_process(delta, input, dir, has_control, on_floor)
		_update_blob_shadow()
		return
	_bubbles.emitting = false

	# --- Timer -------------------------------------------------------------
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)
	if on_floor:
		_rail_momentum = false
		_coyote = coyote_time
		_chain_timer = maxf(_chain_timer - delta, 0.0)
	else:
		_coyote = maxf(_coyote - delta, 0.0)
		_skidding = false

	# --- Corrente d'aria (camini) ----------------------------------------------
	_updraft_t = maxf(_updraft_t - delta, 0.0)
	var in_updraft := _updraft_t > 0.0 and _pound == 0 and not _dying
	if in_updraft:
		# Si sale verso la velocità della corrente; in cima si galleggia.
		if on_floor and _updraft > 2.0:
			velocity.y = maxf(velocity.y, 4.0)
			on_floor = false
		elif not on_floor:
			velocity.y = move_toward(velocity.y, _updraft, gravity * 1.6 * delta)
		_launched = false
		_air_jumps_left = air_jumps

	# --- Gravità -------------------------------------------------------------
	if not on_floor and not in_updraft:
		var g := gravity * (fall_gravity_multiplier if velocity.y < 0.0 else 1.0)
		# Sospensione in cima al salto (solo tenendo premuto).
		if absf(velocity.y) < apex_threshold and Input.is_action_pressed("jump") \
				and not _wall_sliding and not _launched:
			g = gravity * apex_gravity_multiplier
		velocity.y = maxf(velocity.y - g * delta, -max_fall_speed)
		# Scivolando lungo una parete si scende lentamente.
		if _wall_sliding:
			velocity.y = maxf(velocity.y, -wall_slide_speed)

	if _can_cut_jump and velocity.y > 0.0 and not Input.is_action_pressed("jump"):
		velocity.y *= jump_cut_multiplier
		_can_cut_jump = false
	if velocity.y <= 0.0:
		_can_cut_jump = false

	_update_crouch(on_floor, has_control)

	# --- Schianto a terra ----------------------------------------------------
	if _pound == 0 and ground_pound_enabled and not on_floor and has_control \
			and Input.is_action_just_pressed("crouch") and not _launched \
			and not _wall_sliding and _attack_t < 0.0:
		_start_ground_pound()
	if _pound > 0:
		_pound_t += delta
		_set_hvel(Vector2.ZERO)
		if _pound == 1 and _pound_t < ground_pound_stall:
			velocity.y = 0.0
		else:
			_pound = 2
			velocity.y = -ground_pound_speed

	# --- Movimento orizzontale ---------------------------------------------
	if on_floor:
		_ground_move(dir, delta)
	elif _pound == 0:
		if not _launched:
			_air_move(dir, delta)
		# (Nella corrente d'aria niente aiuto: tirerebbe verso la griglia sotto.)
		if has_control and not _wall_sliding and _wall_lock <= 0.0 and not _launched and not in_updraft \
				and _runner == null:
			_landing_assist(dir, delta)

	# --- Salto -------------------------------------------------------------
	if _pound > 0:
		_jump_buffer = 0.0
	elif _charging:
		_charge_process(delta, on_floor, has_control)
	elif _simple_controls() and has_control and on_floor and Input.is_action_just_pressed("jump") \
			and not _skidding and not _crouching \
			and Vector2(velocity.x, velocity.z).length() < charge_max_speed:
		# Da fermi il salto parte al rilascio: se lo si tiene premuto, carica
		# il salto alto.
		_charging = true
		_charge_t = 0.0
		_charged = false
	elif has_control and Input.is_action_just_pressed("jump"):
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
		elif _crouching:
			_crouch_jump()
		else:
			_jump()

	# --- Livella -----------------------------------------------------------
	_attack_buffer = maxf(_attack_buffer - delta, 0.0)
	var whip_used := false
	if has_whip and _runner == null:
		_update_whip_target()
		if has_control and _pound == 0 and _attack_pressed():
			if _whip_target:
				_start_whip(_whip_target, on_floor)
				whip_used = true
			elif not has_weapon:
				_start_whip_crack(dir)
	elif _whip_target:
		_whip_target.set_highlight(false)
		_whip_target = null
	if whip_used:
		_update_blob_shadow()
		return
	if has_weapon and has_control and _attack_pressed():
		_attack_buffer = 0.2
	if _attack_buffer > 0.0 and _attack_t < 0.0 and _attack_cd <= 0.0 and not _wall_sliding \
			and _pound == 0:
		_attack_buffer = 0.0
		_start_attack(on_floor, dir)
	if _attack_t >= 0.0:
		_attack_process(delta)

	# Mentre si scivola, una leggera spinta verso il muro mantiene il contatto.
	if _wall_sliding:
		velocity -= _wall_normal * 0.5

	var fall_speed := -velocity.y
	var rise_speed := velocity.y
	# Sezione 2D: niente movimento in profondità; chi entra un po' fuori dal
	# piano ci viene riportato dolcemente.
	var plane_fix := Vector3.ZERO
	if _side_zone:
		var n := _side_zone.normal()
		velocity -= n * velocity.dot(n)
		plane_fix = -n * clampf(_side_zone.depth_of(global_position) * 10.0, -9.0, 9.0)
		velocity += plane_fix
	if _runner:
		_skidding = false
		var hv: Vector3 = _runner.drive(self, delta)
		velocity.x = hv.x
		velocity.z = hv.z
	var pre_hvel := Vector2(velocity.x - plane_fix.x, velocity.z - plane_fix.z)
	move_and_slide()
	if _side_zone:
		var n := _side_zone.normal()
		velocity -= n * velocity.dot(n)
	if rise_speed > 0.0 and is_on_ceiling():
		_bump_head()
	if not is_on_floor() and has_control and _runner == null:
		_try_ledge_assist(dir, pre_hvel)

	var now_on_floor := is_on_floor()
	_on_ice = now_on_floor and _floor_is_slippery()
	if now_on_floor and not _was_on_floor:
		_on_landed(fall_speed)
	_was_on_floor = now_on_floor

	_update_wall_slide(dir, now_on_floor)
	_try_grab_tree()
	_try_grab_rail()
	_try_grab_rope()

	_update_visuals(delta, dir, now_on_floor)
	_update_blob_shadow()

	if global_position.y < kill_height and not _dying 			and WaterVolume.at(get_tree(), global_position + Vector3.UP * SWIM_CHEST) == null:
		# Caduto dal bordo del mondo (o nel mare aperto): costa un cuore.
		Game.damage(1)
		if Game.health <= 0:
			_die()
		else:
			Sfx.play(Sfx.FALL, -6.0, 1.15)
			respawn()
			_invincible = 1.0


# --- Nuoto -------------------------------------------------------------------

## Aggiorna il volume d'acqua in cui si trova il petto. Vero se si nuota.
func _check_water() -> bool:
	var w: WaterVolume = null
	if _water_ignore_t <= 0.0 and not _dying:
		w = WaterVolume.at(get_tree(), global_position + Vector3.UP * SWIM_CHEST)
	if w != _water:
		if w:
			_enter_water(w)
		else:
			_exit_water()
	return _water != null


func _enter_water(w: WaterVolume) -> void:
	var from_air := _water == null
	_water = w
	if not from_air:
		return  # da un volume d'acqua all'altro: si continua a nuotare
	_set_mask(true)
	if velocity.y < -3.0:
		w.splash(global_position, -velocity.y / 10.0)
		Sfx.play(Sfx.SQUASH, -10.0, 0.55)
	# Entrando si frena di colpo (l'acqua è densa) e si perdono gli stati da terra.
	velocity.y *= 0.3
	_pound = 0
	_charging = false
	_launched = false
	_wall_sliding = false
	_skidding = false
	_can_cut_jump = false
	_no_air_brake = 0.0
	if _crouching or _rolling:
		_set_crouch(false)
	flip.rotation = Vector3.ZERO


func _exit_water() -> void:
	_water = null
	_set_mask(false)
	_air_jumps_left = air_jumps
	_was_on_floor = false
	_coyote = 0.0
	_swim_kick = 0.0


## Nuoto: si va dove punta la levetta (relativa alla camera), si affonda
## piano; SALTO = bracciata verso l'alto (tenuto: si risale piano), GIÙ = tuffo.
## Dal pelo dell'acqua SALTO fa saltare fuori. Nelle sezioni 2D la levetta
## su/giù fa anche salire e scendere.
func _swim_process(delta: float, input: Vector2, dir: Vector3, has_control: bool, on_floor: bool) -> void:
	var w := _water
	var surf := w.surface_y()
	var chest := global_position.y + SWIM_CHEST
	var at_surface := w.has_surface and chest > surf - 0.4
	_swim_kick = maxf(_swim_kick - delta * 2.5, 0.0)
	_jump_buffer = 0.0
	_coyote = 0.0

	# Orizzontale: accelerazione morbida, attrito dell'acqua.
	var hv := Vector2(velocity.x, velocity.z)
	var target := Vector2(dir.x, dir.z) * swim_speed
	hv = hv.move_toward(target, (swim_acceleration if target.length() > 0.1 else swim_drag) * delta)
	velocity.x = hv.x
	velocity.z = hv.y

	# Verticale.
	var vertical := 0.0
	if _side_zone and has_control:
		vertical = -input.y
	var jump_now := has_control and Input.is_action_just_pressed("jump")
	var leaping := false
	if jump_now and at_surface:
		# Salto fuori dall'acqua.
		leaping = true
		velocity.y = swim_exit_velocity
		_water_ignore_t = 0.3
		w.splash(global_position, 1.0)
		Sfx.play(Sfx.JUMP, -5.0, 0.9)
		_stretch(1.0)
		_exit_water()
	elif jump_now:
		velocity.y = maxf(velocity.y, swim_stroke_velocity)
		_swim_kick = 1.0
		Sfx.play(Sfx.JUMP, -14.0, 0.55 + randf() * 0.1)
	elif has_control and (Input.is_action_pressed("crouch") or vertical < -0.3):
		velocity.y = move_toward(velocity.y, -swim_dive_speed * maxf(absf(vertical), 1.0 if Input.is_action_pressed("crouch") else 0.0),
			20.0 * delta)
	elif has_control and (Input.is_action_pressed("jump") or vertical > 0.3):
		velocity.y = move_toward(velocity.y, swim_rise_speed * maxf(vertical, 1.0 if Input.is_action_pressed("jump") else 0.0),
			swim_gravity * 1.5 * delta)
	elif velocity.y > swim_rise_speed:
		velocity.y = move_toward(velocity.y, swim_rise_speed, swim_gravity * 1.2 * delta)
	else:
		velocity.y = move_toward(velocity.y, -swim_sink_speed, swim_gravity * delta)
	# A galla: si resta col petto al pelo dell'acqua (testa fuori), dondolando.
	if not leaping and at_surface and not (has_control and Input.is_action_pressed("crouch")) \
			and vertical > -0.3:
		var rest := surf - 0.1 + sin(Time.get_ticks_msec() * 0.003) * 0.05
		var want := clampf((rest - chest) * 5.0, -3.0, 3.0)
		if velocity.y > want:
			velocity.y = move_toward(velocity.y, want, 30.0 * delta)
		elif velocity.y < 0.0 and velocity.y > -4.0:
			velocity.y = move_toward(velocity.y, want, 6.0 * delta)

	# La livella funziona anche in acqua.
	_attack_buffer = maxf(_attack_buffer - delta, 0.0)
	if has_weapon and has_control and _attack_pressed():
		_attack_buffer = 0.2
	if _attack_buffer > 0.0 and _attack_t < 0.0 and _attack_cd <= 0.0:
		_attack_buffer = 0.0
		_start_attack(false, dir)
	if _attack_t >= 0.0:
		_attack_process(delta)

	# Sezione 2D: si resta sul piano di gioco.
	if _side_zone:
		var n := _side_zone.normal()
		velocity -= n * velocity.dot(n)
		velocity -= n * clampf(_side_zone.depth_of(global_position) * 10.0, -9.0, 9.0)
	move_and_slide()
	if _side_zone:
		var n := _side_zone.normal()
		velocity -= n * velocity.dot(n)
	var now_on_floor := is_on_floor()
	_was_on_floor = now_on_floor
	_on_ice = false
	_wall_sliding = false

	# Aspetto: ci si gira verso dove si nuota e ci si inclina su e giù.
	var speed := Vector2(velocity.x, velocity.z).length()
	if speed > 0.4:
		var yaw := atan2(-velocity.x, -velocity.z)
		model.rotation.y = lerp_angle(model.rotation.y, yaw, 1.0 - exp(-8.0 * delta))
	_prev_yaw = model.rotation.y
	var pitch := 0.0
	if not now_on_floor and speed > 1.2:
		pitch = clampf(atan2(velocity.y, speed), -0.8, 0.8)
	var k := 1.0 - exp(-6.0 * delta)
	model.rotation.x = lerp_angle(model.rotation.x, pitch, k)
	_roll = lerp_angle(_roll, 0.0, k)
	model.rotation.z = _roll
	dust.emitting = false
	_bubbles.emitting = _water != null and (global_position.y + 1.6 < surf or not w.has_surface)
	# Niente kill_height in acqua: nelle lagune si scende sotto il livello del
	# mare, che nei livelli di mare è anche il limite di caduta.
	_animate(delta, now_on_floor, speed)


## Muta da sub: al posto del modello normale si usa quello con la maschera
## alzata; la mesh con la maschera abbassata (stesso scheletro Mixamo, stesse
## animazioni) si aggancia allo stesso scheletro, nascosta finché non si nuota.
func _use_diver_models() -> void:
	var up := (load(DIVER_MASK_UP) as PackedScene).instantiate() as Node3D
	var down := (load(DIVER_MASK_DOWN) as PackedScene).instantiate() as Node3D
	up.name = "TimDiver"
	up.transform = tim.transform
	var parent := tim.get_parent()
	parent.remove_child(tim)
	tim.queue_free()
	parent.add_child(up)
	tim = up
	var skeleton := up.get_node("GeneralSkeleton") as Skeleton3D
	for mi: MeshInstance3D in skeleton.find_children("*", "MeshInstance3D", false, false):
		_mask_up.append(mi)
	for mi: MeshInstance3D in down.get_node("GeneralSkeleton").find_children("*", "MeshInstance3D", false, false):
		var xf := mi.transform
		mi.get_parent().remove_child(mi)
		mi.owner = null
		skeleton.add_child(mi)
		mi.transform = xf
		mi.skeleton = NodePath("..")
		mi.visible = false
		_mask_down.append(mi)
	down.free()


func _set_mask(down: bool) -> void:
	if _mask_down.is_empty():
		return
	for mi in _mask_up:
		mi.visible = not down
	for mi in _mask_down:
		mi.visible = down


## Bollicine che salgono dalla bocca di Tim quando è sott'acqua.
func _build_bubbles() -> void:
	_bubbles = CPUParticles3D.new()
	_bubbles.name = "Bubbles"
	_bubbles.emitting = false
	_bubbles.amount = 10
	_bubbles.lifetime = 1.6
	_bubbles.direction = Vector3.UP
	_bubbles.spread = 20.0
	_bubbles.initial_velocity_min = 0.6
	_bubbles.initial_velocity_max = 1.2
	_bubbles.gravity = Vector3(0, 1.8, 0)
	_bubbles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_bubbles.emission_sphere_radius = 0.15
	_bubbles.scale_amount_min = 0.5
	_bubbles.scale_amount_max = 1.3
	_bubbles.position = Vector3(0.0, 1.45, -0.25)
	var bubble := SphereMesh.new()
	bubble.radius = 0.06
	bubble.height = 0.12
	bubble.radial_segments = 8
	bubble.rings = 4
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.8, 0.95, 1.0, 0.55)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.emission_enabled = true
	m.emission = Color(0.4, 0.7, 0.8)
	m.rim_enabled = true
	m.rim = 1.0
	bubble.material = m
	_bubbles.mesh = bubble
	model.add_child(_bubbles)


# --- Movimento ---------------------------------------------------------------

## Vero se il pavimento appena toccato è scivoloso (nodo nel gruppo "slippery").
func _floor_is_slippery() -> bool:
	if has_magnet_boots:
		return false  # gli scarponi magnetici fanno presa anche sul ghiaccio
	# Camminando in piano move_and_slide spesso non segnala il contatto col
	# pavimento: usiamo il raggio verso il basso dell'ombra.
	shadow_ray.force_raycast_update()
	var node := shadow_ray.get_collider() as Node
	if node and node.is_in_group("slippery") \
			and global_position.y - shadow_ray.get_collision_point().y < 0.2:
		return true
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		if col.get_normal().y > 0.7:
			node = col.get_collider() as Node
			if node and node.is_in_group("slippery"):
				return true
	return false


func _camera_relative(input: Vector2) -> Vector3:
	if _side_zone:
		# Sezione 2D: conta solo destra/sinistra.
		return _side_zone.axis() * input.x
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
	if _crouching:
		return crouch_speed
	var run := run_speed
	if _side_zone:
		run = minf(run, _side_zone.max_run_speed)
	return run if Input.is_action_pressed("run") else walk_speed


## A terra la velocità è gestita come "direzione + modulo": così si può
## limitare la sterzata ad alta velocità e riconoscere le inversioni brusche.
func _ground_move(dir: Vector3, delta: float) -> void:
	if _rolling:
		_roll_move(dir, delta)
		return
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
	if amount > 0.5 and speed > skid_min_speed and heading.dot(want) < skid_dot and not _crouching:
		_skidding = true
		return

	# Sul ghiaccio: poca presa, si scivola.
	var grip_accel := ice_acceleration if _on_ice else 1.0
	var grip_decel := ice_deceleration if _on_ice else 1.0
	var grip_turn := ice_turning if _on_ice else 1.0
	if amount > 0.05:
		if speed < (0.3 if _on_ice else 1.0):
			heading = want
		else:
			var rate := lerpf(turn_rate_slow, turn_rate_fast, clampf(speed / run_speed, 0.0, 1.0)) * grip_turn
			var angle := clampf(heading.angle_to(want), -rate * delta, rate * delta)
			heading = heading.rotated(angle)
		var target_speed := _top_speed() * amount
		if speed < target_speed:
			var accel := ground_acceleration if speed < walk_speed else run_acceleration
			speed = move_toward(speed, target_speed, accel * grip_accel * delta)
		else:
			speed = move_toward(speed, target_speed, run_release_deceleration * grip_decel * delta)
	else:
		speed = move_toward(speed, 0.0, ground_deceleration * grip_decel * delta)

	_set_hvel(heading * speed)


## In aria si conserva lo slancio: si può correggere la traiettoria ma non
## si perde velocità solo perché si è lasciato il tasto corsa.
func _air_move(dir: Vector3, delta: float) -> void:
	var hvel := Vector2(velocity.x, velocity.z)
	var input_dir := Vector2(dir.x, dir.z)
	if input_dir.length() > 0.05:
		var top := maxf(_top_speed(), hvel.length())
		var accel := air_acceleration * (0.15 if _wall_lock > 0.0 else 1.0) * (0.35 if _rail_momentum else 1.0)
		hvel = hvel.move_toward(input_dir * top, accel * delta)
	elif not _rail_momentum:
		# Col touch staccare il pollice vuol dire "fermati qui".
		var brake := touch_air_brake if Game.touch_mode and _no_air_brake <= 0.0 else air_deceleration
		hvel = hvel.move_toward(Vector2.ZERO, brake * delta)
	_set_hvel(hvel)


# --- Rotolata ------------------------------------------------------------------

## Non ci si arrotola in mezzo a un'altra azione (corda, parete, rampino...).
func _can_roll() -> bool:
	return _pound == 0 and not _climbing and _rope == null and _rail == null 			and not _wall_sliding and _whip_anchor == null and not _launched

func _start_roll() -> void:
	_set_crouch(true)
	_rolling = true
	_skidding = false
	# Correndo si parte subito a palla lanciata; da fermi si resta fermi.
	var hvel := Vector2(velocity.x, velocity.z)
	if hvel.length() > 1.0:
		_set_hvel(hvel.normalized() * clampf(hvel.length(), roll_speed, roll_max_speed))
	if _flip_tween:
		_flip_tween.kill()
	flip.position.y = _flip_rest_y * 0.6
	_squash(Vector3(1.1, 0.8, 1.1), 0.0)
	_puff()
	Sfx.play(Sfx.SQUASH, -10.0, 1.6)


## Fine della rotolata: si torna in piedi e, se si è a terra, si salta.
func _end_roll(jump: bool) -> void:
	_set_crouch(false)  # azzera anche _rolling
	if jump and _runner == null:
		velocity.y = roll_jump_velocity
		_after_jump(1.15)
		_can_cut_jump = false  # il tasto salto non c'entra: salto pieno
		_chain = 0
		_stretch(1.3)
		_spin("rotation:x", -TAU, 0.45)
		_puff()


func _reset_roll_visual() -> void:
	flip.rotation.x = 0.0
	flip.position.y = _flip_rest_y
	_squash(Vector3.ONE, 0.0)


## A palla: spingendo una direzione si rotola (almeno a roll_speed) e si
## sterza; senza frecce la palla rallenta piano fino a fermarsi.
func _roll_move(dir: Vector3, delta: float) -> void:
	var hvel := Vector2(velocity.x, velocity.z)
	var speed := hvel.length()
	var want := Vector2(dir.x, dir.z)
	var heading := hvel / speed if speed > 0.1 else (want.normalized() if want.length() > 0.1 			else Vector2(-model.global_basis.z.x, -model.global_basis.z.z).normalized())
	if want.length() > 0.1:
		var angle := clampf(heading.angle_to(want.normalized()), -roll_turn_rate * delta, roll_turn_rate * delta)
		heading = heading.rotated(angle)
		if speed < roll_speed:
			speed = move_toward(speed, roll_speed, 30.0 * delta)
		else:
			speed = move_toward(speed, roll_speed, 2.5 * delta)
	else:
		speed = move_toward(speed, 0.0, 4.0 * delta)
	_set_hvel(heading * minf(speed, roll_max_speed))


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

# --- Sezioni a scorrimento laterale (2D) --------------------------------------

## Zona 2D in cui si trova il giocatore (vedi objects/side_scroll_zone.gd).
var _side_zone: SideScrollZone = null


func enter_side_zone(zone: SideScrollZone) -> void:
	_side_zone = zone


func exit_side_zone(zone: SideScrollZone) -> void:
	if _side_zone == zone:
		_side_zone = null


## Riporta un punto (x, z) sul piano della sezione 2D.
func _onto_side_plane(p: Vector2) -> Vector2:
	var n := _side_zone.normal()
	var d := _side_zone.depth_of(Vector3(p.x, _side_zone.global_position.y, p.y))
	return p - Vector2(n.x, n.z) * d


## Mentre cade, cerca le piattaforme vicine alla traiettoria. Se ce n'è una
## che sta per mancare di poco, corregge un po' la velocità orizzontale per
## atterrarci. Non tira mai "all'indietro" rispetto a dove si sta andando,
## così saltare giù di proposito da un bordo resta possibile.
func _landing_assist(dir: Vector3, delta: float) -> void:
	var strength := magnet_strength * Game.magnet_scale
	if Game.touch_mode:
		strength *= touch_magnet_boost
	if _side_zone:
		strength *= _side_zone.magnet_boost
	# Si attiva già nella seconda metà della salita (prima si corregge, meno
	# serve correggere) e per tutta la caduta.
	if not magnet_enabled or strength <= 0.0 or velocity.y > magnet_start_vy:
		magnet_target = Vector3(NAN, NAN, NAN)
		_magnet_frame = 0
		return
	if _magnet_frame % MAGNET_SEARCH_EVERY == 0:
		magnet_target = _find_magnet_target(dir, strength)
	_magnet_frame += 1
	if is_nan(magnet_target.x):
		return
	var t := _fall_time(global_position.y - magnet_target.y)
	if is_nan(t) or t <= 0.0:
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
	var max_dv := magnet_max_correction * strength

	var best := none
	var best_cost := INF
	var landing_cache := {}
	for look in MAGNET_LOOKAHEAD:
		var center := here + hvel * look
		for i in MAGNET_DIRECTIONS * MAGNET_RINGS + 1:
			var p := center
			if i > 0:
				var ring := (i - 1) / MAGNET_DIRECTIONS + 1
				# Anelli sfalsati di mezzo passo, per coprire meglio lo spazio.
				var a := TAU * (float(i % MAGNET_DIRECTIONS) + 0.5 * (ring % 2)) / MAGNET_DIRECTIONS
				p += Vector2(cos(a), sin(a)) * magnet_radius * ring / MAGNET_RINGS
			if _side_zone:
				p = _onto_side_plane(p)  # in 2D solo piattaforme sul piano
			var h := _surface_height(p, feet)
			if is_nan(h):
				continue
			# Quando arrivo a quell'altezza? (NAN: è più in alto del salto)
			var t := _fall_time(feet - h)
			if is_nan(t) or t < 0.08:
				continue
			if h < min_h:
				# La superficie che ho sotto (o una alla sua altezza) conta solo
				# se senza aiuto la mancherei: ci sto passando sopra troppo veloce.
				if is_nan(below) or absf(h - below) > 0.1 \
						or _lands_on(here + hvel * t, feet, h, landing_cache):
					continue
			# Niente aiuti all'indietro: la piattaforma deve stare davanti
			# (si può però frenare per non superarla).
			if (p - here).dot(intent) < -0.3:
				continue
			var off := p - (here + hvel * t)
			# Velocità orizzontale necessaria per arrivarci in tempo: se la
			# correzione è troppo grande la piattaforma è "mancata di molto".
			var dv := ((p - here) / t - hvel).length()
			if dv > max_dv:
				continue
			# Meglio un po' più dentro il bordo, se lì la superficie continua
			# e la correzione resta possibile.
			if off.length() > 0.05:
				for margin in [magnet_edge_margin, magnet_edge_margin * 0.5]:
					var inner: Vector2 = p + off.normalized() * margin
					var inner_dv := ((inner - here) / t - hvel).length()
					if inner_dv > max_dv:
						continue
					var inner_h := _surface_height(inner, feet)
					if not is_nan(inner_h) and absf(inner_h - h) < 0.1:
						p = inner
						dv = inner_dv
						break
			# Preferisce la correzione più piccola; a parità, la superficie più alta
			# (è quella che si incontra prima cadendo).
			var cost := dv - h * 0.01
			if cost < best_cost:
				best_cost = cost
				best = Vector3(p.x, h, p.y)
	return best

## Vero se nel punto previsto d'atterraggio c'è una superficie all'altezza h
## (risultato memorizzato per altezza: tutti i campioni alla stessa quota
## danno lo stesso punto).
func _lands_on(landing: Vector2, feet: float, h: float, cache: Dictionary) -> bool:
	var key := snappedf(h, 0.05)
	if not cache.has(key):
		var lh := _surface_height(landing, feet)
		cache[key] = not is_nan(lh) and absf(lh - h) < 0.1
	return cache[key]


## Altezza della superficie calpestabile sotto il punto (x, z), cercando
## dall'altezza dei piedi in giù. NAN se non c'è niente.
func _surface_height(p: Vector2, from_y: float) -> float:
	_magnet_query.from = Vector3(p.x, from_y + 0.05, p.y)
	_magnet_query.to = Vector3(p.x, from_y - 40.0, p.y)
	_magnet_query.collision_mask = 1
	var hit := get_world_3d().direct_space_state.intersect_ray(_magnet_query)
	if hit.is_empty() or hit.normal.y < 0.7:
		return NAN
	# I blocchi da colpire dal basso non sono piattaforme a cui "attirare".
	if hit.collider and hit.collider.has_method("hit_from_below"):
		return NAN
	return hit.position.y


## Tempo per arrivare "drop" metri più in basso (negativo: più in alto) con la
## velocità verticale attuale, salita compresa. NAN se non ci si arriva.
func _fall_time(drop: float) -> float:
	var v := velocity.y
	# Stesse fasi della gravità vera: salita, sospensione in cima (se si tiene
	# premuto il salto), caduta.
	var hold := Input.is_action_pressed("jump") and not _wall_sliding
	var a := apex_threshold if hold else 0.0
	var gh := gravity * apex_gravity_multiplier
	var t := 0.0
	if v > 0.0:
		if v > a:
			t += (v - a) / gravity
			drop += (v * v - a * a) / (2.0 * gravity)
			v = a
		if v > 0.0:
			t += v / gh
			drop += v * v / (2.0 * gh)
			v = 0.0
	if drop < 0.0:
		return NAN  # più in alto del punto massimo del salto
	var vd := -v  # velocità di discesa
	if vd < a:
		var d_hang := (a * a - vd * vd) / (2.0 * gh)
		if drop <= d_hang:
			return t + (-vd + sqrt(vd * vd + 2.0 * gh * drop)) / gh
		t += (a - vd) / gh
		drop -= d_hang
		vd = a
	var g := gravity * fall_gravity_multiplier
	return t + (-vd + sqrt(vd * vd + 2.0 * g * drop)) / g


## Bordo mancato di poco: andando contro una sporgenza con i piedi appena
## sotto il piano, Tim ci sale sopra invece di sbatterci e cadere.
func _try_ledge_assist(dir: Vector3, pre_hvel: Vector2) -> void:
	if ledge_assist_height <= 0.0 or velocity.y > 4.0:
		return
	var push := Vector3(dir.x, 0.0, dir.z)
	if push.length() < 0.1:
		push = Vector3(pre_hvel.x, 0.0, pre_hvel.y)
	if push.length() < 0.5:
		return
	push = push.normalized()
	var feet := global_position.y
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var n := col.get_normal()
		# Pareti e spigoli smussati (non abbastanza piatti da essere pavimento).
		if n.y > 0.7 or n.y < -0.3 or Vector2(n.x, n.z).length() < 0.1 \
				or col.get_collider() is CharacterBody3D or col.get_collider() is RigidBody3D:
			continue
		var flat := Vector3(n.x, 0.0, n.z).normalized()
		if push.dot(-flat) < 0.4:
			continue
		# C'è un piano calpestabile appena sopra i piedi, oltre la parete?
		var probe := col.get_position() - flat * 0.25
		_magnet_query.from = Vector3(probe.x, feet + ledge_assist_height + 0.05, probe.z)
		_magnet_query.to = Vector3(probe.x, feet, probe.z)
		_magnet_query.collision_mask = 1
		var hit := get_world_3d().direct_space_state.intersect_ray(_magnet_query)
		if hit.is_empty() or hit.normal.y < 0.7 \
				or (hit.collider and hit.collider.has_method("hit_from_below")):
			continue
		var rise: float = hit.position.y + 0.05 - feet
		# Serve spazio per salire e poi per avanzare sopra il bordo.
		if test_move(global_transform, Vector3.UP * rise):
			continue
		var up := global_transform.translated(Vector3.UP * rise)
		if test_move(up, -flat * 0.3):
			continue
		global_position.y += rise
		global_position -= flat * 0.1
		velocity.y = maxf(velocity.y, 0.0)
		_set_hvel(pre_hvel)
		_squash(Vector3(1.1, 0.9, 1.1))
		return


# --- Corde ---------------------------------------------------------------------

## Altezza delle mani sopra i piedi, aggrappati alla corda.
const ROPE_HANDS := 1.35
## Distanza orizzontale del corpo dalla corda.
const ROPE_HOLD := 0.36


## In aria, passando abbastanza vicino a una corda, ci si aggrappa.
func _try_grab_rope() -> void:
	if _dying or _rope or _climbing or _rail or is_on_floor():
		return
	for node in get_tree().get_nodes_in_group("ropes"):
		var rope := node as SwingRope
		if rope == null or (rope == _rope_ignore and _rope_ignore_t > 0.0):
			continue
		# Si prova all'altezza delle mani, del petto e delle ginocchia.
		for h: float in [ROPE_HANDS, 0.9, 0.4]:
			var body := global_position + Vector3.UP * h
			var d := rope.closest_d(body)
			var off := body - rope.point_at(d)
			if Vector2(off.x, off.z).length() < rope_grab_radius and absf(off.y) < 0.9:
				_start_rope(rope, d - (ROPE_HANDS - h))
				return


func _start_rope(rope: SwingRope, d: float) -> void:
	_pound = 0
	_rope = rope
	_rope_d = clampf(d, SwingRope.MIN_HOLD, rope.length - 0.1)
	# Si guarda la corda dal lato da cui si arriva.
	var to := rope.point_at(_rope_d) - global_position
	to.y = 0.0
	if to.length() < 0.05:
		to = -model.global_basis.z
	_rope_angle = atan2(-to.x, -to.z)
	_launched = false
	if _attack_t >= 0.0:
		_end_attack()
	if _crouching:
		_set_crouch(false)
	velocity = Vector3.ZERO
	_skidding = false
	_wall_sliding = false
	_chain = 0
	_air_jumps_left = air_jumps
	if _flip_tween:
		_flip_tween.kill()
	flip.rotation = Vector3.ZERO
	_squash(Vector3(1.15, 0.9, 1.15))


func _rope_process(delta: float, input: Vector2, has_control: bool) -> void:
	var rope := _rope
	if not has_control:
		input = Vector2.ZERO
	var up := -input.y
	_rope_d = clampf(_rope_d - up * rope_climb_speed * delta, SwingRope.MIN_HOLD, rope.length - 0.1)
	_rope_angle -= input.x * climb_turn_speed * delta
	_climb_moving = absf(up) + absf(input.x)
	var facing := Vector3(-sin(_rope_angle), 0.0, -cos(_rope_angle))
	global_position = rope.point_at(_rope_d) - facing * ROPE_HOLD - Vector3.UP * ROPE_HANDS
	velocity = rope.velocity_at(_rope_d)
	model.rotation.y = _rope_angle
	_reset_tilt()

	if has_control and Input.is_action_just_pressed("jump"):
		_rope_jump(facing)
	elif has_control and Input.is_action_just_pressed("crouch"):
		_release_rope()  # ci si lascia cadere
	dust.emitting = false
	_animate(delta, false, 0.0)


## Salto via dalla corda, nella direzione in cui si guarda, più lo slancio.
func _rope_jump(facing: Vector3) -> void:
	var swing := _rope.velocity_at(_rope_d)
	_release_rope()
	velocity = Vector3(swing.x, 0.0, swing.z) + facing * rope_jump_push
	velocity.y = rope_jump_velocity + maxf(swing.y, 0.0)
	# Col touch, senza joystick il freno in aria fermerebbe il volo: si
	# mantiene lo slancio fino all'atterraggio.
	_no_air_brake = 1.5
	_after_jump()
	_can_cut_jump = false
	_stretch(1.0)
	_spin("rotation:x", -TAU, 0.5)
	_puff()


func _release_rope() -> void:
	_rope_ignore = _rope
	_rope_ignore_t = 0.4
	_rope = null
	_coyote = 0.0
	_was_on_floor = false


# --- Salti -------------------------------------------------------------------

## Vero se stiamo per toccare terra entro la finestra del jump buffer.
func _about_to_land() -> bool:
	if velocity.y >= 0.0 or not shadow_ray.is_colliding():
		return false
	var height := global_position.y - shadow_ray.get_collision_point().y
	return height <= -velocity.y * jump_buffer_time + 0.1


# --- Accovacciamento ------------------------------------------------------------

## A terra, tenendo premuto il tasto, ci si accuccia: si va piano e la
## capsula di collisione si abbassa. Correndo, accucciandosi si scivola
## per un tratto (la velocità cala piano). Ci si rialza solo se sopra la
## testa c'è spazio.
func _update_crouch(on_floor: bool, has_control: bool) -> void:
	var charging := _charging and _charge_t > 0.08
	var held := has_control and Input.is_action_pressed("crouch")
	if _rolling:
		# Rilasciato GIÙ: ci si srotola e si salta (se c'è spazio sopra la
		# testa; altrimenti si continua a rotolare).
		if not held and (not on_floor or _can_stand_up()):
			_end_roll(on_floor or _coyote > 0.0)
		return
	# GIÙ a terra: ci si arrotola a palla (anche da fermi: la palla sta ferma
	# finché non si spinge una direzione). GIÙ + salto resta il salto mortale.
	# Sul carrello dei binari GIÙ resta il semplice "abbassati".
	if held and on_floor and not charging and _runner == null and _attack_t < 0.0 			and not _skidding and _can_roll():
		_start_roll()
		return
	var want := on_floor and has_control and (Input.is_action_pressed("crouch") or charging) \
			and _attack_t < 0.0 and not _skidding
	if want and not _crouching:
		_set_crouch(true)
	elif not want and _crouching and (not on_floor or _can_stand_up()):
		_set_crouch(false)


# --- Binari -----------------------------------------------------------------

## Cadendo vicino a un binario ci si sale sopra e si comincia a scivolare.
func _try_grab_rail() -> void:
	if _rail_cooldown > 0.0 or _dying or is_on_floor() or velocity.y > 1.0:
		return
	for node in get_tree().get_nodes_in_group("grind_rails"):
		var rail := node as GrindRail
		var off := rail.closest_offset(global_position)
		var rel := global_position - rail.point_at(off)
		if Vector2(rel.x, rel.z).length() < 0.75 and rel.y > -1.0 and rel.y < 0.9:
			_start_grind(rail, off)
			return


func _start_grind(rail: GrindRail, offset: float) -> void:
	_pound = 0
	_rail = rail
	_rail_offset = offset
	var t := rail.tangent_at(offset)
	# Si continua nel verso in cui si stava andando (o in cui si guarda).
	var along := velocity.dot(t)
	var forward := -model.global_basis.z
	var sign := signf(along) if absf(along) > 0.5 else (1.0 if forward.dot(t) >= 0.0 else -1.0)
	_rail_speed = sign * clampf(absf(along), rail.min_speed, rail.max_speed)
	if _attack_t >= 0.0:
		_end_attack()
	if _crouching:
		_set_crouch(false)
	_skidding = false
	_wall_sliding = false
	_chain = 0
	_air_jumps_left = air_jumps
	_squash(Vector3(1.15, 0.85, 1.15))
	_grind_sparks.emitting = true


func _grind_process(delta: float, dir: Vector3, has_control: bool) -> void:
	var rail := _rail
	var t := rail.tangent_at(_rail_offset)
	# In discesa si accelera, in salita si rallenta (ma non ci si ferma).
	_rail_speed += -t.y * grind_slope_accel * delta
	var sign := signf(_rail_speed) if _rail_speed != 0.0 else 1.0
	_rail_speed = sign * clampf(absf(_rail_speed), rail.min_speed, rail.max_speed)
	_rail_offset += _rail_speed * delta
	var move := t * _rail_speed

	if _rail_offset <= 0.0 or _rail_offset >= rail.length():
		# Fine del binario: lanciati in avanti (e un po' in su).
		_leave_rail(move + Vector3.UP * rail.end_launch)
		return
	global_position = rail.point_at(_rail_offset) + Vector3.UP * rail.radius
	velocity = move
	if Vector2(move.x, move.z).length() > 0.1:
		model.rotation.y = atan2(-move.x, -move.z)
	_reset_tilt()

	if has_control and Input.is_action_just_pressed("jump"):
		# Salto: si mantiene lo slancio; il comando laterale porta verso un
		# binario vicino.
		var side := dir - t * dir.dot(t)
		_leave_rail(move + Vector3.UP * jump_velocities[0] + side * grind_side_jump)
		_after_jump()
		_stretch(1.0)
		_puff()
		return
	dust.emitting = false
	_animate(delta, false, 0.0)


func _leave_rail(new_velocity: Vector3) -> void:
	_rail = null
	velocity = new_velocity
	_rail_momentum = new_velocity.length() > 0.1
	_rail_cooldown = 0.3
	_coyote = 0.0
	_was_on_floor = false
	_grind_sparks.emitting = false


## Scintille sotto i piedi mentre si scivola sul binario.
func _build_grind_sparks() -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.03, 0.03, 0.12)
	mesh.material = mat
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 1.0, 0.75, 1.0))
	ramp.set_color(1, Color(1.0, 0.45, 0.1, 0.0))
	_grind_sparks = CPUParticles3D.new()
	_grind_sparks.name = "GrindSparks"
	_grind_sparks.mesh = mesh
	_grind_sparks.amount = 40
	_grind_sparks.lifetime = 0.35
	_grind_sparks.local_coords = false
	_grind_sparks.emitting = false
	_grind_sparks.direction = Vector3.UP
	_grind_sparks.spread = 70.0
	_grind_sparks.gravity = Vector3(0.0, -14.0, 0.0)
	_grind_sparks.initial_velocity_min = 2.0
	_grind_sparks.initial_velocity_max = 4.5
	_grind_sparks.particle_flag_align_y = true
	_grind_sparks.color_ramp = ramp
	add_child(_grind_sparks)


## Testata contro un soffitto: se è un blocco da colpire (monete, mattoni...)
## lo si colpisce, scegliendo quello più vicino alla testa.
func _bump_head() -> void:
	var best: Object = null
	var best_d := INF
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		var block := col.get_collider()
		if block and block.has_method("hit_from_below") and col.get_normal().y < -0.5:
			var d := Vector2(col.get_position().x - global_position.x,
				col.get_position().z - global_position.z).length()
			if d < best_d:
				best_d = d
				best = block
	if best:
		best.hit_from_below(self)


func _set_crouch(value: bool) -> void:
	_crouching = value
	if not value and _rolling:
		_rolling = false
		_reset_roll_visual()
	var h := crouch_height if value else _stand_height
	_body_shape.height = h
	($CollisionShape3D as CollisionShape3D).position.y = h * 0.5


func _can_stand_up() -> bool:
	# Si prova a spostare la capsula (ancora bassa) verso l'alto.
	return not test_move(global_transform, Vector3.UP * (_stand_height - crouch_height))


func _simple_controls() -> bool:
	return simple_controls == 1 or (simple_controls == 0 and Game.touch_mode)


## Salto tenuto premuto da fermi: rilasciato presto è un salto normale,
## tenuto abbastanza (Tim si accuccia e "si carica") è il salto alto.
func _charge_process(delta: float, on_floor: bool, has_control: bool) -> void:
	_jump_buffer = 0.0
	if not on_floor or not has_control:
		_charging = false
		return
	if Input.is_action_pressed("jump"):
		_charge_t += delta
		if not _charged and _charge_t >= high_jump_hold_time:
			_charged = true
			_squash(Vector3(1.25, 0.7, 1.25), 0.0)
			_puff()
		return
	_charging = false
	if _charged:
		_crouch_jump()
	else:
		if _crouching:
			_set_crouch(false)
		_jump()
		_can_cut_jump = false  # il tasto è già stato rilasciato: salto pieno


## Salto da accucciato: molto alto, con una capriola all'indietro.
func _crouch_jump() -> void:
	if not _can_stand_up():
		_jump_buffer = 0.0  # niente spazio sopra la testa
		return
	var back := model.global_basis.z
	back.y = 0.0
	_set_hvel(Vector2(back.x, back.z).normalized() * crouch_jump_back)
	velocity.y = crouch_jump_velocity
	_after_jump()
	_can_cut_jump = false  # altezza fissa, come la capriola di Mario
	_chain = 0
	_crouch_jumping = true
	_set_crouch(false)
	_stretch(1.6)
	_spin("rotation:x", TAU, 0.6)
	_puff()


func _jump() -> void:
	var hspeed := Vector2(velocity.x, velocity.z).length()
	if _chain_timer > 0.0 and hspeed >= chain_min_speed and _chain < jump_velocities.size() - 1:
		_chain += 1
	else:
		_chain = 0
	velocity.y = jump_velocities[_chain] + jump_speed_bonus * clampf(
		(hspeed - walk_speed) / (run_speed - walk_speed), 0.0, 1.0)
	_after_jump()
	# Il terzo salto della catena si allunga di più.
	_stretch(1.0 if _chain < 2 else 1.6)
	if _chain == jump_velocities.size() - 1:
		_spin("rotation:x", -TAU, 0.55)


func _air_jump(dir: Vector3) -> void:
	_launched = false
	_air_jumps_left -= 1
	velocity.y = air_jump_velocity
	# Il doppio salto permette di cambiare direzione mantenendo la velocità.
	var want := Vector2(dir.x, dir.z)
	if want.length() > 0.3:
		want = want.normalized()
		var speed := maxf(Vector2(velocity.x, velocity.z).length(), walk_speed * 0.5)
		_set_hvel(want * speed)
		model.rotation.y = atan2(-want.x, -want.y)
	_after_jump(1.3)
	_chain = 0
	_stretch(0.8)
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
	_stretch(1.6)
	_spin("rotation:x", TAU, 0.6)
	_puff()


# --- Pareti ------------------------------------------------------------------

## Si scivola quando si è in aria, si scende e si spinge contro una parete
## (quasi) verticale.
func _update_wall_slide(dir: Vector3, on_floor: bool) -> void:
	var was_sliding := _wall_sliding
	_wall_sliding = false
	if _pound > 0:
		return
	if _simple_controls():
		# Comandi semplificati: basta essere accanto a una parete (anche
		# salendo, anche senza spingerci contro) per il salto a muro; cadendo
		# ci si scivola da soli, finché non si spinge per staccarsi.
		if on_floor:
			return
		var wn := _nearby_wall()
		if wn == Vector3.ZERO:
			return
		_wall_normal = wn
		_wall_coyote = wall_coyote_time
		if velocity.y <= 0.0 and dir.dot(-wn) >= -0.3:
			_wall_sliding = true
			_chain = 0
		return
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


## Normale (orizzontale) di una parete a pochi centimetri, o ZERO.
func _nearby_wall() -> Vector3:
	for i in 8:
		var a := TAU * i / 8.0
		var col := move_and_collide(Vector3(cos(a), 0.0, sin(a)) * 0.12, true)
		if col == null or col.get_collider() is CharacterBody3D:
			continue
		var n := col.get_normal()
		if absf(n.y) <= 0.3:
			n.y = 0.0
			return n.normalized()
	return Vector3.ZERO


func _wall_jump() -> void:
	var n := _wall_normal
	_wall_sliding = false
	_wall_coyote = 0.0
	velocity.y = wall_jump_velocity
	_set_hvel(Vector2(n.x, n.z) * wall_jump_push)
	model.rotation.y = atan2(-n.x, -n.z)
	_after_jump(1.15)
	_can_cut_jump = false
	_chain = 0
	_wall_lock = wall_jump_lock_time
	_no_air_brake = 0.7
	# Il salto dalla parete ricarica il doppio salto.
	_air_jumps_left = air_jumps
	_stretch(1.0)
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
	_squash(Vector3(1.15, 0.9, 1.15))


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
	_reset_tilt()

	if Input.is_action_just_pressed("jump"):
		_climb_jump(out, height >= tree.climb_top - 0.05)
	elif height <= 0.0 and up < 0.0:
		# Arrivati in fondo: si lascia il tronco.
		_release_tree()
	dust.emitting = false
	_animate(delta, false, 0.0)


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
	_stretch(1.0)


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


## "pitch": tono del suono del salto (< 0 = sale con la catena di salti).
func _after_jump(pitch := -1.0) -> void:
	if pitch < 0.0:
		pitch = 1.0 + 0.1 * _chain + randf_range(-0.03, 0.03)
	Sfx.play(Sfx.JUMP, -5.0, pitch)
	_jump_buffer = 0.0
	_coyote = 0.0
	_chain_timer = 0.0
	_can_cut_jump = true


func _on_landed(fall_speed: float) -> void:
	if _pound > 0:
		_pound_impact()
	if _launched:
		# Fine di un lancio: si "pianta" l'atterraggio invece di scivolare via.
		_set_hvel(Vector2(velocity.x, velocity.z) * 0.25)
	_launched = false
	_no_air_brake = 0.0
	_chain_timer = chain_window
	_air_jumps_left = air_jumps
	_air_hop_used = false
	_crouch_jumping = false
	# Più forte la caduta, più forte lo schiacciamento.
	var k := clampf(fall_speed / land_squash_full_speed, 0.35, 1.0)
	_squash(Vector3.ONE.lerp(land_squash, k))
	_land_anim = 0.22
	if fall_speed > 8.0:
		_puff()


func _start_ground_pound() -> void:
	_pound = 1
	_pound_t = 0.0
	velocity = Vector3.ZERO
	_can_cut_jump = false
	_charging = false
	_chain = 0
	_spin("rotation:x", -TAU, ground_pound_stall)
	_squash(Vector3(0.8, 1.2, 0.8), ground_pound_stall)


## Vero durante lo schianto a terra (i nemici e gli oggetti lo controllano).
func is_ground_pounding() -> bool:
	return _pound > 0


func is_swimming() -> bool:
	return _water != null


## Impatto dello schianto: avvisa ciò su cui si è atterrati.
func _pound_impact() -> void:
	_pound = 0
	_hurt_lock = maxf(_hurt_lock, ground_pound_land_lock)
	_set_hvel(Vector2.ZERO)
	_squash(Vector3(1.45, 0.55, 1.45), 0.08)
	_puff()
	var done := []
	for i in get_slide_collision_count():
		var c := get_slide_collision(i).get_collider() as Node
		while c and not c.has_method("ground_pounded") and c != get_tree().current_scene:
			c = c.get_parent()
		if c and c.has_method("ground_pounded") and not c in done:
			done.append(c)
			c.ground_pounded(self)
	# Con gli Scarponi Magnetici lo schianto è sismico: chi è nel gruppo
	# "seismic" ed è vicino la sente.
	if has_magnet_boots:
		_quake_ring()
		for n in get_tree().get_nodes_in_group("seismic"):
			var n3 := n as Node3D
			if n3 and not n3 in done and n3.has_method("seismic_hit"):
				var d := n3.global_position - global_position
				if absf(d.y) < 2.0 and Vector2(d.x, d.z).length() < quake_radius:
					n3.seismic_hit(self)
	# Onda d'urto: un anello che si allarga a terra.
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.75
	torus.outer_radius = 0.95
	torus.rings = 24
	torus.ring_segments = 6
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1, 1, 1, 0.7)
	torus.material = mat
	ring.mesh = torus
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	get_tree().current_scene.add_child(ring)
	ring.global_position = global_position + Vector3.UP * 0.08
	ring.scale = Vector3(0.5, 0.3, 0.5)
	var tw := ring.create_tween().set_parallel()
	tw.tween_property(ring, "scale", Vector3(2.2, 0.3, 2.2), 0.3).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.3)
	tw.chain().tween_callback(ring.queue_free)


## Onda sismica (con gli scarponi): un anello rosso più grande.
func _quake_ring() -> void:
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.85
	torus.outer_radius = 1.0
	torus.rings = 32
	torus.ring_segments = 6
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 0.35, 0.3, 0.8)
	torus.material = mat
	ring.mesh = torus
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	get_tree().current_scene.add_child(ring)
	ring.global_position = global_position + Vector3.UP * 0.1
	ring.scale = Vector3(0.5, 0.4, 0.5)
	var tw := ring.create_tween().set_parallel()
	tw.tween_property(ring, "scale", Vector3(quake_radius, 0.4, quake_radius), 0.35).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.4)
	tw.chain().tween_callback(ring.queue_free)
	Sfx.play_at(self, Sfx.noise(0.35, 4.0, 0.45, 31), 20.0)


## Raccolta dei power-up Tuta Astro e Scarponi Magnetici.
func equip_astro_suit() -> void:
	has_astro_suit = true
	_pop_in(_astro_pack)


func equip_magnet_boots() -> void:
	has_magnet_boots = true
	for b in _boots:
		_pop_in(b)


func _pop_in(piece: Node3D) -> void:
	if piece == null:
		return
	var s := piece.scale
	piece.scale = s * 0.01
	create_tween().tween_property(piece, "scale", s, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Chiamata dalle LaunchPad: lancio con una velocità già calcolata.
func launch(v: Vector3) -> void:
	_pound = 0
	velocity = v
	_launched = true
	_can_cut_jump = false
	_coyote = 0.0
	_jump_buffer = 0.0
	_chain = 0
	_skidding = false
	_wall_sliding = false
	_charging = false
	_air_jumps_left = air_jumps
	if _crouching:
		_set_crouch(false)
	if Vector2(v.x, v.z).length() > 0.5:
		model.rotation.y = atan2(-v.x, -v.z)
	_stretch(1.4)
	_spin("rotation:x", -TAU, 0.6)


## Chiamata da trampolini e simili.
func bounce(strength: float) -> void:
	Sfx.play(Sfx.SQUASH, -4.0, 0.75)
	_pound = 0
	velocity.y = strength
	_can_cut_jump = false
	_coyote = 0.0
	_chain = 0
	_skidding = false
	_wall_sliding = false
	_air_jumps_left = air_jumps
	_stretch(1.4)
	_spin("rotation:x", -TAU, 0.55)


## Chiamata ogni frame da una corrente d'aria (camini di scarico): Tim sale
## fino a "target_vy" (0 = galleggia).
func apply_updraft(target_vy: float) -> void:
	_updraft = target_vy
	_updraft_t = 0.06


## Spinta senza danno (es. lo scudo della Guardia del Muro di Ghiaccio).
func shove(from: Vector3, speed := 10.0, up := 5.5) -> void:
	if _dying or _climbing or _rope or _rail:
		return
	_pound = 0
	var away := global_position - from
	away.y = 0.0
	if away.length() < 0.01:
		away = model.global_basis.z
	away = away.normalized()
	if _side_zone:
		var n := _side_zone.normal()
		away = (away - n * away.dot(n))
		away = away.normalized() if away.length() > 0.01 else Vector3.ZERO
	velocity = away * speed + Vector3.UP * up
	_hurt_lock = maxf(_hurt_lock, 0.3)
	_launched = false
	_wall_sliding = false
	_skidding = false
	_chain = 0
	_can_cut_jump = false
	if _attack_t >= 0.0:
		_end_attack()
	_puff()


## Chiamata dai nemici e dai loro proiettili. "from" è il punto da cui arriva
## il colpo: il giocatore viene spinto nella direzione opposta.
func take_damage(from: Vector3) -> void:
	if _invincible > 0.0 or _dying or Game.completed:
		return
	_pound = 0
	var away := global_position - from
	away.y = 0.0
	if away.length() < 0.01:
		away = model.global_basis.z
	away = away.normalized()
	# Il cappello para il colpo (vola via al posto di un cuore); la livella
	# invece cade sempre di mano. Entrambi tornano al loro posto nel livello.
	if has_foil_hat:
		has_foil_hat = false
		_fling(foil_hat, away)
		Game.item_lost.emit("foil_hat")
	else:
		Game.damage(1)
	if has_weapon:
		if _attack_t >= 0.0:
			_end_attack()
		has_weapon = false
		_fling(_weapon, -away)
		Game.item_lost.emit("weapon")
	if has_astro_suit:
		has_astro_suit = false
		_fling(_astro_pack, away.rotated(Vector3.UP, 1.2))
		Game.item_lost.emit("astro_suit")
	if _whip_anchor:
		_release_whip()
	if has_whip:
		has_whip = false
		_fling(_whip_hat, away.rotated(Vector3.UP, 0.6))
		_fling(_whip_coil, away.rotated(Vector3.UP, -0.6))
		Game.item_lost.emit("whip")
	if has_magnet_boots:
		has_magnet_boots = false
		for b in _boots:
			_fling(b, away.rotated(Vector3.UP, -1.2))
		Game.item_lost.emit("magnet_boots")
	if _climbing:
		_release_tree()
	if _rope:
		_release_rope()
	_launched = false
	_wall_sliding = false
	_skidding = false
	_chain = 0
	if _rail and Game.health > 0:
		# Sul binario (come Sonic) non si viene sbalzati nel vuoto: si
		# rallenta e basta.
		_rail_speed = signf(_rail_speed) * _rail.min_speed
		_hurt_lock = hurt_lock_time
		_invincible = invincibility_time
		_puff()
		return
	if _rail:
		_leave_rail(Vector3.ZERO)
	velocity = away * knockback_speed + Vector3.UP * knockback_up
	_coyote = 0.0
	_can_cut_jump = false
	_hurt_lock = hurt_lock_time
	_no_air_brake = hurt_lock_time + 0.2
	_invincible = invincibility_time
	_squash(land_squash, 0.0)
	_puff()
	if Game.health <= 0:
		_die()


## Chiamata quando si salta in testa a un nemico.
func stomp_bounce() -> void:
	Sfx.play(Sfx.SQUASH, -3.0, randf_range(0.95, 1.05))
	_pound = 0
	velocity.y = stomp_bounce_velocity_held if Input.is_action_pressed("jump") else stomp_bounce_velocity
	_air_hop_used = false
	_can_cut_jump = false
	_coyote = 0.0
	_chain = 0
	_air_jumps_left = air_jumps
	_stretch(1.4)
	_spin("rotation:x", -TAU, 0.5)
	_puff()


# --- Cappello e Frusta -----------------------------------------------------------

func equip_whip() -> void:
	has_whip = true
	_pop_in(_whip_hat)
	_pop_in(_whip_coil)


## Corda della frusta: un cilindro sottile che va dalla mano all'anello.
func _build_whip_line() -> void:
	_whip_line = MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = 0.025
	m.bottom_radius = 0.035
	m.height = 1.0
	m.radial_segments = 6
	m.rings = 1
	m.material = BaseEnemy.mat(Color(0.36, 0.22, 0.1), 0.8)
	_whip_line.mesh = m
	_whip_line.top_level = true
	_whip_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_whip_line.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_whip_line.visible = false
	add_child(_whip_line)


func _hand_point() -> Vector3:
	return global_position + Vector3.UP * 1.35 - model.global_basis.z * 0.15


func _draw_whip(to: Vector3) -> void:
	var from := _hand_point()
	var d := to - from
	var l := d.length()
	if l < 0.05:
		_whip_line.visible = false
		return
	var y := d / l
	var x := y.cross(Vector3.FORWARD if absf(y.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(y)
	_whip_line.global_transform = Transform3D(Basis(x, y * l, z), from + d * 0.5)
	_whip_line.visible = true


## Anello migliore a portata (illuminato): vicino, sopra la testa, davanti.
func _update_whip_target() -> void:
	var best: WhipAnchor = null
	var best_score := INF
	var facing := -model.global_basis.z
	var hv := Vector3(velocity.x, 0.0, velocity.z)
	if hv.length() > 1.0:
		facing = hv.normalized()
	for node in get_tree().get_nodes_in_group("whip_anchors"):
		var a := node as WhipAnchor
		if a == null or not a.is_visible_in_tree():
			continue
		var off := a.global_position - global_position
		if off.y < 1.6 or off.length() > whip_range:
			continue
		if _side_zone and absf(_side_zone.depth_of(a.global_position)) > 1.5:
			continue
		var flat := Vector3(off.x, 0.0, off.z)
		var ahead := flat.normalized().dot(facing) if flat.length() > 0.3 else 1.0
		var score := off.length() - ahead * 3.0
		if score < best_score:
			best_score = score
			best = a
	if best != _whip_target:
		if _whip_target:
			_whip_target.set_highlight(false)
		_whip_target = best
		if best:
			best.set_highlight(true)


func _start_whip(anchor: WhipAnchor, on_floor: bool) -> void:
	_pound = 0
	if _attack_t >= 0.0:
		_end_attack()
	if _crouching:
		_set_crouch(false)
	_whip_anchor = anchor
	_whip_len = (anchor.global_position - global_position).length()
	_whip_goal = clampf(_whip_len, 3.0, whip_max_length)
	if on_floor:
		velocity.y = maxf(velocity.y, 7.0)
		global_position.y += 0.05
	_launched = false
	_skidding = false
	_wall_sliding = false
	_air_jumps_left = air_jumps
	anchor.grabbed()
	Sfx.play(Sfx.noise(0.12, 18.0, 0.6, 41), -2.0, 1.4)
	Sfx.play(Sfx.tone(2600.0, 0.06, -1800.0, 0.25), -6.0)
	_stretch(1.2)
	_draw_whip(anchor.global_position)


## Oscillazione appesi alla frusta: pendolo con la corda che si riavvolge fino
## a whip_max_length. SALTO lascia la presa con uno slancio, GIÙ la lascia e basta.
func _whip_process(delta: float, dir: Vector3, has_control: bool) -> void:
	var anchor := _whip_anchor
	if not is_instance_valid(anchor) or not anchor.is_visible_in_tree():
		_release_whip()
		return
	var a := anchor.global_position
	_whip_len = move_toward(_whip_len, _whip_goal, 9.0 * delta)
	velocity.y -= gravity * delta
	if has_control:
		velocity += dir * whip_pump * delta
	velocity = velocity.limit_length(22.0)
	if _side_zone:
		var n := _side_zone.normal()
		velocity -= n * velocity.dot(n)
	# Vincolo della corda: si resta entro _whip_len dall'anello.
	var p := global_position + velocity * delta
	var off := p - a
	if off.length() > _whip_len:
		p = a + off.normalized() * _whip_len
		velocity = (p - global_position) / delta
	move_and_slide()
	_draw_whip(a)
	var hv := Vector2(velocity.x, velocity.z)
	if hv.length() > 0.5:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-hv.x, -hv.y), 1.0 - exp(-10.0 * delta))
	_reset_tilt()
	dust.emitting = false
	_animate(delta, false, 0.0)
	if is_on_floor() and velocity.y <= 0.5:
		_release_whip()
		return
	if has_control and Input.is_action_just_pressed("jump"):
		_release_whip()
		velocity.y = maxf(velocity.y, 0.0) + whip_jump_velocity
		_no_air_brake = 1.2
		_after_jump(1.1)
		_can_cut_jump = false
		_spin("rotation:x", -TAU, 0.5)
		_puff()
	elif has_control and Input.is_action_just_pressed("crouch"):
		_release_whip()


func _release_whip() -> void:
	_whip_anchor = null
	_whip_line.visible = false
	_coyote = 0.0
	_was_on_floor = false


## Schiocco della frusta (lontano dagli anelli): colpisce il primo nemico
## davanti, entro whip_crack_reach.
func _start_whip_crack(dir: Vector3) -> void:
	if _whip_crack_t >= 0.0:
		return
	if dir.length() > 0.3:
		model.rotation.y = atan2(-dir.x, -dir.z)
	_whip_crack_dir = -model.global_basis.z
	_whip_crack_t = 0.0
	Sfx.play(Sfx.noise(0.1, 20.0, 0.7, 43), -1.0, 1.6)
	var space := get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 1.1
	q.shape = sphere
	q.collision_mask = 4
	q.collide_with_areas = false
	var hit := {}
	for k in [1.5, 3.0, whip_crack_reach]:
		q.transform = Transform3D(Basis(), global_position + Vector3.UP * 1.0 + _whip_crack_dir * k)
		for r in space.intersect_shape(q, 8):
			var c: Object = r.collider
			if c and c.has_method("hit_by_weapon") and not hit.has(c):
				hit[c] = true
				c.hit_by_weapon(global_position)


func _update_whip_crack(delta: float) -> void:
	if _whip_crack_t < 0.0:
		return
	_whip_crack_t += delta
	var k := _whip_crack_t / 0.25
	if k >= 1.0:
		_whip_crack_t = -1.0
		if _whip_anchor == null:
			_whip_line.visible = false
		return
	var reach := whip_crack_reach * sin(k * PI)
	_draw_whip(_hand_point() + _whip_crack_dir * reach + Vector3.UP * (0.3 * sin(k * TAU)))


## Tempo scaduto: si perdono tutti i cuori e il livello ricomincia.
func _on_time_up() -> void:
	if _dying or Game.completed:
		return
	Game.show_message("TEMPO SCADUTO!", 2.0)
	Game.damage(Game.health)
	_die()


func _die() -> void:
	Sfx.play(Sfx.FALL, -3.0)
	_dying = true
	_hurt_lock = 99.0
	velocity = Vector3(0.0, 10.0, 0.0)
	_spin("rotation:y", TAU * 4.0, 1.2)
	Game.player_died()


func respawn() -> void:
	_pound = 0
	if _rail:
		_leave_rail(Vector3.ZERO)
	global_position = spawn_point
	velocity = Vector3.ZERO
	_chain = 0
	_skidding = false
	_wall_sliding = false
	if _climbing:
		_release_tree()
	if _rope:
		_release_rope()
	if _whip_anchor:
		_release_whip()
	if _runner:
		_runner.leave(self)
	_launched = false
	_water = null
	_set_mask(false)
	reset_physics_interpolation()


# --- Aspetto -----------------------------------------------------------------

## Squash & stretch: porta subito il modello a "target", lo tiene così per
## "hold" secondi (di default land_squash_time) e poi lo riporta a
## Vector3.ONE con un rimbalzo elastico. Il pivot del nodo Model è ai piedi,
## quindi deformandolo i piedi restano attaccati a terra.
## Un nuovo squash cancella quello in corso: niente deformazioni permanenti
## anche con salti e atterraggi ravvicinati.
func _squash(target: Vector3, hold := -1.0) -> void:
	if hold < 0.0:
		hold = land_squash_time
	if _squash_tween:
		_squash_tween.kill()
	model.scale = target
	_squash_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	if hold > 0.0:
		_squash_tween.tween_interval(hold)
	_squash_tween.tween_property(model, "scale", Vector3.ONE, squash_return_time) \
		.set_trans(Tween.TRANS_ELASTIC if squash_elastic else Tween.TRANS_BACK) \
		.set_ease(Tween.EASE_OUT)


## Allungamento verticale (salti, rimbalzi): "amount" 1 = jump_stretch.
func _stretch(amount: float) -> void:
	_squash(Vector3.ONE + (jump_stretch - Vector3.ONE) * amount, jump_stretch_time)


## Un oggetto perso (cappello, livella) vola via con un arco e sparisce.
func _fling(source: Node3D, dir: Vector3) -> void:
	var copy := source.duplicate() as Node3D
	get_tree().current_scene.add_child(copy)
	copy.global_transform = source.global_transform
	copy.visible = true
	var start := copy.global_position
	var end := start + dir * 2.2 + Vector3.DOWN * 0.6
	var spin := copy.rotation + Vector3(TAU * 2.0, TAU, 0.0)
	var tw := copy.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.set_parallel()
	tw.tween_method(func(t: float) -> void:
		copy.global_position = start.lerp(end, t) + Vector3.UP * sin(t * PI) * 1.6,
		0.0, 1.0, 0.75)
	tw.tween_property(copy, "rotation", spin, 0.75)
	tw.chain().tween_property(copy, "scale", Vector3.ONE * 0.01, 0.2)
	tw.chain().tween_callback(copy.queue_free)


## Raccolta del power-up "cappello di stagnola".
func equip_foil_hat() -> void:
	has_foil_hat = true
	var s := foil_hat.scale
	foil_hat.scale = s * 0.01
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(foil_hat, "scale", s, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_stretch(1.2)
	_spin("rotation:y", TAU, 0.5)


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


# --- Livella (arma) ------------------------------------------------------------

## Crea la livella nella mano destra e la scia di scintille sulla punta.
func _build_weapon() -> void:
	# Supporto agganciato alla mano destra: il suo "giù" (-Y) punta lungo il
	# braccio, come se la livella ne fosse il prolungamento.
	var mount := Node3D.new()
	mount.name = "WeaponMount"
	var forearm := _rig.bone_rest_in(model, "RightLowerArm").origin
	var hand := _rig.bone_rest_in(model, "RightHand").origin
	var along := Basis(Quaternion(Vector3.UP, (forearm - hand).normalized()))
	_rig.attach(mount, "RightHand", Transform3D(along, along * weapon_grip_offset), model)
	_weapon_holder = Node3D.new()
	_weapon_holder.name = "WeaponHolder"
	mount.add_child(_weapon_holder)
	_weapon = SPIRIT_LEVEL.instantiate()
	_weapon_holder.add_child(_weapon)
	_weapon.visible = has_weapon

	_weapon_trail = CPUParticles3D.new()
	_weapon_trail.emitting = false
	_weapon_trail.amount = 40
	_weapon_trail.lifetime = 0.18
	_weapon_trail.local_coords = false
	_weapon_trail.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_weapon_trail.emission_box_extents = Vector3(0.02, 0.25, 0.02)
	_weapon_trail.gravity = Vector3.ZERO
	_weapon_trail.spread = 180.0
	_weapon_trail.initial_velocity_max = 0.3
	var mesh := SphereMesh.new()
	mesh.radius = 0.05
	mesh.height = 0.1
	mesh.radial_segments = 6
	mesh.rings = 3
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mesh.material = mat
	_weapon_trail.mesh = mesh
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 1.0, 0.85, 0.9))
	ramp.set_color(1, Color(1.0, 0.8, 0.2, 0.0))
	_weapon_trail.color_ramp = ramp
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(1.0, 0.2))
	_weapon_trail.scale_amount_curve = curve
	_weapon_trail.position = Vector3(0.0, -0.45, 0.0)
	_weapon.add_child(_weapon_trail)


## Orienta la livella: a riposo è tenuta in avanti e verso il basso come un
## bastone (indipendente dalla posa delle braccine di Tim); durante il colpo
## diventa il prolungamento dell'avambraccio, così segue il fendente.
func _aim_weapon(delta: float) -> void:
	var sk := _rig.skeleton
	var elbow := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("RightLowerArm")).origin
	var hand := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("RightHand")).origin
	var fwd := -model.global_basis.z
	var tip_dir: Vector3
	if _attack_t >= 0.0 and hand.distance_to(elbow) > 0.001:
		tip_dir = (hand - elbow).normalized()
	elif _climbing or _rope:
		tip_dir = Vector3.DOWN
	else:
		var a := deg_to_rad(weapon_rest_angle)
		tip_dir = (fwd * cos(a) + Vector3.DOWN * sin(a)).normalized()
	# Assi: -Y verso la punta, X verso destra del personaggio.
	var y := -tip_dir
	var x := model.global_basis.x
	x = (x - y * x.dot(y))
	if x.length() < 0.01:
		x = fwd.cross(y)
	x = x.normalized()
	var target := Basis(x, y, x.cross(y)).orthonormalized()
	var current := _weapon_holder.global_basis.orthonormalized()
	var k := 1.0 if _attack_t >= 0.0 else 1.0 - exp(-25.0 * delta)
	var rot := current.slerp(target, k)
	# La dimensione si imposta qui, non si rilegge dal nodo: il corpo viene
	# schiacciato/allungato e rileggerla la farebbe crescere a ogni salto.
	_weapon_holder.global_basis = rot.scaled(Vector3.ONE * _weapon_size)


## Raccolta del power-up.
func equip_weapon() -> void:
	has_weapon = true
	_weapon_size = 0.01
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(self, "_weapon_size", 1.0, 0.35) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_stretch(1.2)
	_spin("rotation:y", TAU, 0.5)


## Il click sinistro serve anche a ricatturare il mouse: in quel caso non colpisce.
func _attack_pressed() -> bool:
	if not Input.is_action_just_pressed("attack"):
		return false
	# Col touch ogni tocco è anche un finto click (emulazione del mouse): lì il
	# click non è legato all'attacco, quindi il controllo non serve.
	if not Game.touch_mode and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return false
	return true


func _start_attack(on_floor: bool, dir: Vector3) -> void:
	_attack_t = 0.0
	_attack_count += 1
	_attack_hits.clear()
	_attack_side = -_attack_side if _combo_timer > 0.0 else 1.0
	_attack_spin = not on_floor
	# Si colpisce nella direzione in cui si sta spingendo la levetta.
	if dir.length() > 0.3:
		model.rotation.y = atan2(-dir.x, -dir.z)
	var forward := -model.global_basis.z
	if on_floor:
		var hvel := Vector2(velocity.x, velocity.z) + Vector2(forward.x, forward.z) * attack_lunge
		_set_hvel(hvel.limit_length(maxf(run_speed, Vector2(velocity.x, velocity.z).length())))
		_skidding = false
	else:
		# Giravolta in aria: una volta per salto dà anche un piccolo sostegno.
		if not _air_hop_used and velocity.y < attack_air_hop:
			velocity.y = attack_air_hop
			_air_hop_used = true
			_can_cut_jump = false
		_spin("rotation:y", -TAU * _attack_side, attack_duration * 0.9)
	_weapon_trail.emitting = true


func _attack_process(delta: float) -> void:
	_attack_t += delta
	if _attack_t >= ATTACK_ACTIVE_START and _attack_t <= ATTACK_ACTIVE_END:
		_check_attack_hits()
	if _attack_t >= ATTACK_ACTIVE_END:
		_weapon_trail.emitting = false
	if _attack_t >= attack_duration:
		_end_attack()


func _end_attack() -> void:
	_attack_t = -1.0
	_attack_cd = attack_cooldown
	_combo_timer = 0.35
	_weapon_trail.emitting = false


## Vero se il colpo in corso copre il punto: serve ai nemici per non
## ferire il giocatore mentre li sta colpendo.
func weapon_covers(point: Vector3) -> bool:
	return _attack_t >= 0.0 and _attack_t <= ATTACK_ACTIVE_END and _in_swing(point)


func _in_swing(point: Vector3) -> bool:
	var d := point - (global_position + Vector3.UP * 0.8)
	if absf(d.y) > (1.7 if _attack_spin else 1.3):
		return false
	var flat := Vector3(d.x, 0.0, d.z)
	if flat.length() > attack_range:
		return false
	if _attack_spin or flat.length() < 0.6:
		return true  # la giravolta colpisce tutto attorno
	var forward := -model.global_basis.z
	forward.y = 0.0
	return flat.normalized().dot(forward.normalized()) > -0.2


func _check_attack_hits() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy in _attack_hits or not enemy.has_method("hit_by_weapon"):
			continue
		var hurtbox := enemy.get_node_or_null("Hurtbox") as Node3D
		var point: Vector3 = hurtbox.global_position if hurtbox else enemy.global_position
		if _in_swing(point):
			_attack_hits.append(enemy)
			enemy.hit_by_weapon(global_position)
			_hit_effect(point)
	# Altri bersagli (cartongesso, palloni...): il punto colpito lo decidono loro.
	for target in get_tree().get_nodes_in_group("weapon_targets"):
		if target in _attack_hits or not target.has_method("hit_by_weapon"):
			continue
		var tp: Vector3 = target.weapon_point(global_position + Vector3.UP * 0.8) \
			if target.has_method("weapon_point") else target.global_position
		if _in_swing(tp):
			_attack_hits.append(target)
			target.hit_by_weapon(global_position)
			_hit_effect(tp)
	for fireball in get_tree().get_nodes_in_group("fireballs"):
		if fireball in _attack_hits or not _in_swing(fireball.global_position):
			continue
		_attack_hits.append(fireball)
		if fireball.reflect(-model.global_basis.z, fireball_reflect_speed, fireball_return_angle):
			_hit_effect(fireball.global_position)


## Stelline + brevissimo fermo immagine: dà "peso" al colpo.
func _hit_effect(point: Vector3) -> void:
	var burst := CPUParticles3D.new()
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.amount = 14
	burst.lifetime = 0.35
	burst.spread = 180.0
	burst.gravity = Vector3.ZERO
	burst.initial_velocity_min = 3.0
	burst.initial_velocity_max = 6.0
	burst.damping_min = 8.0
	burst.damping_max = 10.0
	var mesh := SphereMesh.new()
	mesh.radius = 0.07
	mesh.height = 0.14
	mesh.radial_segments = 6
	mesh.rings = 3
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.95, 0.55)
	mesh.material = mat
	burst.mesh = mesh
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	burst.scale_amount_curve = curve
	get_tree().current_scene.add_child(burst)
	burst.global_position = point
	burst.emitting = true
	get_tree().create_timer(1.0).timeout.connect(burst.queue_free)
	if hit_stop_time > 0.0:
		Engine.time_scale = 0.05
		await get_tree().create_timer(hit_stop_time, true, false, true).timeout
		Engine.time_scale = 1.0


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

	_update_tilt(delta, on_floor, speed)
	dust.emitting = _wall_sliding or (on_floor and (_skidding or speed > walk_speed + 1.5))
	_animate(delta, on_floor, speed)


## Inclinazione dinamica del modello (mai del corpo fisico):
## - pitch: in avanti in proporzione alla velocità, all'indietro in scivolata;
## - roll: di lato verso l'interno della curva, in proporzione a quanto
##   velocemente si sta girando e a quanto si va veloci.
## Il pivot del nodo Model è ai piedi, quindi si inclina "dalle caviglie".
func _update_tilt(delta: float, on_floor: bool, speed: float) -> void:
	var turn_rate := angle_difference(_prev_yaw, model.rotation.y) / maxf(delta, 0.0001)
	_prev_yaw = model.rotation.y
	var pitch := 0.0
	var roll := 0.0
	if _skidding:
		pitch = deg_to_rad(skid_lean)
	elif on_floor and not _wall_sliding:
		pitch = -deg_to_rad(tilt_max_pitch) * clampf(speed / run_speed, 0.0, 1.0)
		# Girando a sinistra (yaw che cresce) ci si piega a sinistra (roll > 0).
		roll = turn_rate * tilt_roll_strength * clampf(speed / run_speed, 0.0, 1.0)
		roll = clampf(roll, -deg_to_rad(tilt_max_roll), deg_to_rad(tilt_max_roll))
	var k := 1.0 - exp(-tilt_speed * delta)
	model.rotation.x = lerp_angle(model.rotation.x, pitch, k)
	_roll = lerp_angle(_roll, roll, k)
	model.rotation.z = _roll


func _reset_tilt() -> void:
	model.rotation.x = 0.0
	model.rotation.z = 0.0
	_roll = 0.0
	_prev_yaw = model.rotation.y


# --- Modello di Tim e animazioni KayKit ------------------------------------------

## Collega le animazioni al modello, il cappello alla testa.
func _setup_rig() -> void:
	_tim_rest = tim.transform
	_rig = CharacterRig.new()
	_rig.name = "Rig"
	add_child(_rig)
	_rig.setup(tim)
	_rig.base_speed = animation_speed_scale
	_rig.head_tilt.arm_scale = arm_scale
	_rig.head_tilt.hand_scale = hand_scale
	var tilt := Basis.from_euler(foil_hat_tilt_degrees * (PI / 180.0))
	_rig.attach(foil_hat, "Head", Transform3D(tilt, foil_hat_offset), model)
	# Tuta Astro (zaino sulla schiena) e Scarponi Magnetici (sui piedi).
	_astro_pack = PowerUpModels.astro_pack()
	_rig.attach(_astro_pack, "UpperChest", Transform3D(Basis(), Vector3(0.0, 0.14, 0.2)), model)
	_astro_pack.visible = has_astro_suit
	for bone in ["LeftFoot", "RightFoot"]:
		var boot := PowerUpModels.magnet_boot()
		_rig.attach(boot, bone, Transform3D(Basis().scaled(Vector3.ONE * 0.75), Vector3(0.0, -0.03, -0.02)), model)
		boot.visible = has_magnet_boots
		_boots.append(boot)
	# Cappello da esploratore in testa e frusta arrotolata al fianco destro.
	_whip_hat = PowerUpModels.explorer_hat()
	_rig.attach(_whip_hat, "Head", Transform3D(Basis.from_euler(Vector3(-0.08, 0.0, 0.05)),
		whip_hat_offset), model)
	_whip_hat.visible = has_whip
	_whip_coil = PowerUpModels.whip_coil()
	_rig.attach(_whip_coil, "Hips", Transform3D(Basis.from_euler(Vector3(0.0, PI * 0.5, 0.0)),
		Vector3(0.3, -0.05, 0.0)), model)
	_whip_coil.visible = has_whip
	_build_whip_line()
	for hat: Node3D in [foil_hat, _whip_hat]:
		_hat_holders.append(_wrap_hat(hat))
	_rig.play("Idle_A", 0.0)


func _animate(delta: float, on_floor: bool, speed: float) -> void:
	_land_anim = maxf(_land_anim - delta, 0.0)
	_float_hats(delta, on_floor)
	_aim_weapon(delta)
	# Arrampicata: l'animazione "strisciare", ruotata di 90°, diventa salire
	# sul tronco (pancia contro la corteccia, testa in su).
	var k := 1.0 - exp(-15.0 * delta)
	var climb := 1.0 if _climbing or _rope else 0.0
	_climb_blend = lerpf(_climb_blend, climb, k)
	# Sul binario: girato di lato, come su uno skate.
	_grind_blend = lerpf(_grind_blend, 1.0 if _rail else 0.0, 1.0 - exp(-12.0 * delta))
	# Nuotando: disteso a pancia in giù, alzato al centro della capsula.
	var swimming := _water != null and not on_floor and Vector2(velocity.x, velocity.z).length() > 1.2
	_swim_blend = lerpf(_swim_blend, 1.0 if swimming else 0.0, 1.0 - exp(-8.0 * delta))
	tim.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(grind_stance_degrees) * _grind_blend)
		* Basis(Vector3.RIGHT, PI * 0.5 * _climb_blend) * _tim_rest.basis,
		_tim_rest.origin + RIG_CLIMB_OFFSET * _climb_blend + SWIM_OFFSET * _swim_blend)
	_rig.head_tilt.pitch = RIG_CLIMB_HEAD_NOD * _climb_blend
	# Braccia cartoon (alla Mario) solo negli stati di movimento:
	# [peso, apertura, oscillazione, gomito] in gradi.
	var arms := Vector4(0.0, arm_idle_side, 0.0, arm_idle_bend)
	var arms_air := Vector4(1.0, arm_air_side, 0.0, arm_air_bend)

	if _dying:
		_rig.play("Death_A", 0.1)
	elif Game.completed:
		_rig.play("Cheering", 0.25)
	elif _hurt_lock > 0.0:
		_rig.play("Hit_A", 0.05)
	elif _attack_t >= 0.0:
		var restart := _rig_attack_count != _attack_count
		_rig_attack_count = _attack_count
		# Il colpo non segue animation_speed_scale: è sincronizzato con la
		# finestra in cui fa danno.
		_rig.play(RIG_ATTACK_ANIM, 0.04, RIG_ATTACK_SPEED / animation_speed_scale, restart, RIG_ATTACK_FROM)
	elif _climbing or _rope:
		_rig.play(RIG_CLIMB_ANIM, 0.15, 1.6 if _climb_moving > 0.1 else 0.0)
	elif _rail:
		# In equilibrio: ginocchia piegate e braccia larghe.
		_rig.play("Idle_A", 0.15)
		arms = Vector4(1.0, 80.0, 0.0, 20.0)
	elif _water:
		if on_floor:
			# Sul fondo si cammina al rallentatore.
			if speed > 0.5:
				_rig.play("Walking_A", 0.2, clampf(speed / walk_anim_speed, 0.4, 1.2) * 0.7)
				arms = Vector4(1.0, arm_air_side, arm_walk_swing, arm_walk_bend)
			else:
				_rig.play("Idle_A", 0.25, 0.6)
				arms = Vector4(1.0, arm_air_side, 0.0, arm_air_bend)
		elif _swim_blend > 0.5:
			# Bracciate: lo "strisciare" a pancia in giù diventa il nuoto a rana.
			_rig.play(RIG_CLIMB_ANIM, 0.2, clampf(speed / 3.0, 0.7, 2.0) + _swim_kick * 1.5)
			arms.x = 0.0
		else:
			# A galla o fermi: si sta "in piedi" scalciando, braccia larghe.
			_rig.play("Jump_Idle", 0.2, 0.6)
			var paddle := sin(Time.get_ticks_msec() * 0.006) * 25.0
			arms = Vector4(1.0, 70.0 + paddle, 0.0, 30.0 + _swim_kick * 60.0)
	elif _wall_sliding:
		_rig.play(RIG_WALL_ANIM, 0.1)
		arms = arms_air
	elif _skidding:
		_rig.play(RIG_SKID_ANIM, 0.08)
		arms = arms_air
	elif _rolling:
		# A palla: posa raccolta e capriole continue in avanti, più veloci
		# quanto più si corre (raggio della palla ~0,45 m).
		_rig.play("Crouching", 0.1, 0.2)
		arms = Vector4(1.0, 10.0, 0.0, 120.0)
		flip.rotation.x = wrapf(flip.rotation.x - speed / 0.45 * delta, -PI, PI)
	elif _crouching:
		# Fermo: passo accucciato lentissimo (con velocità 0 la transizione
		# verso la posa non finirebbe mai); muovendosi, a tempo col passo.
		_rig.play("Crouching", 0.12, clampf(speed / crouch_speed, 0.2, 1.5))
		arms = Vector4(1.0, arm_idle_side, 0.0, arm_idle_bend)
	elif not on_floor:
		_rig.play("Jump_Idle", 0.15)
		arms = arms_air
	elif _land_anim > 0.0 and speed < walk_speed:
		_rig.play("Jump_Land", 0.05, 1.5, false, 0.15)
		arms.x = 1.0
	elif speed > 0.5:
		if speed > walk_speed + 0.5:
			_rig.play("Running_A", 0.15, clampf(speed / run_anim_speed, 0.8, 2.2))
			arms = Vector4(1.0, arm_move_side, arm_run_swing, arm_run_bend)
		else:
			_rig.play("Walking_A", 0.15, clampf(speed / walk_anim_speed, 0.7, 2.2))
			arms = Vector4(1.0, arm_move_side, arm_walk_swing, arm_walk_bend)
	else:
		_rig.play("Idle_A", 0.2)
		arms.x = 1.0

	var tweak := _rig.head_tilt
	var ka := 1.0 - exp(-14.0 * delta)
	tweak.arm_weight = lerpf(tweak.arm_weight, arms.x if cartoon_arms else 0.0, ka)
	tweak.arm_side_angle = lerpf(tweak.arm_side_angle, deg_to_rad(arms.y), ka)
	tweak.arm_swing = lerpf(tweak.arm_swing, deg_to_rad(arms.z), ka)
	tweak.elbow_bend = lerpf(tweak.elbow_bend, deg_to_rad(arms.w), ka)


## Ombra circolare sempre esattamente sotto i piedi: fondamentale nei platform 3D
## per capire dove si atterrerà.
func _update_blob_shadow() -> void:
	shadow_ray.force_raycast_update()
	if not shadow_ray.is_colliding():
		blob_shadow.visible = false
		_landing_marker.visible = false
		return
	blob_shadow.visible = true
	var point := shadow_ray.get_collision_point()
	var normal := shadow_ray.get_collision_normal()
	var size := clampf(1.0 - (global_position.y - point.y) / 25.0, 0.4, 1.0)
	var b := Basis(Quaternion(Vector3.UP, normal)).scaled(Vector3(size, 1.0, size))
	blob_shadow.global_transform = Transform3D(b, point + normal * 0.03)
	_update_landing_marker(point, normal)


## Cerchio luminoso a terra, sotto Tim, mentre è in aria (come in Crash 4):
## aiuta a capire dove si atterra. Compare man mano che ci si alza.
func _build_landing_marker() -> void:
	_landing_marker_mat = StandardMaterial3D.new()
	_landing_marker_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_landing_marker_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_landing_marker_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_landing_marker_mat.albedo_color = landing_marker_color
	_landing_marker_mat.render_priority = 1
	var ring := TorusMesh.new()
	ring.inner_radius = landing_marker_radius * 0.8
	ring.outer_radius = landing_marker_radius
	ring.rings = 48
	ring.ring_segments = 6
	ring.material = _landing_marker_mat
	var dot := CylinderMesh.new()
	dot.top_radius = landing_marker_radius * 0.16
	dot.bottom_radius = dot.top_radius
	dot.height = 0.02
	dot.radial_segments = 16
	dot.material = _landing_marker_mat
	_landing_marker = Node3D.new()
	_landing_marker.name = "LandingMarker"
	_landing_marker.top_level = true
	for mesh: Mesh in [ring, dot]:
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.scale = Vector3(1.0, 0.15, 1.0)  # anello piatto
		_landing_marker.add_child(mi)
	add_child(_landing_marker)
	_landing_marker.visible = false


func _update_landing_marker(point: Vector3, normal: Vector3) -> void:
	var height := global_position.y - point.y
	var wanted := landing_marker and not is_on_floor() and not _climbing and not _rope and not _dying and not _rail \
		and _water == null and height > landing_marker_min_height
	_landing_marker.visible = wanted
	if not wanted:
		_landing_marker_time = 0.0
		return
	_landing_marker_time += get_physics_process_delta_time()
	# Compare in fretta appena staccati da terra e pulsa leggermente.
	var fade := clampf((height - landing_marker_min_height) / 0.5, 0.0, 1.0)
	var c := landing_marker_color
	c.a *= fade
	_landing_marker_mat.albedo_color = c
	var size := (0.6 + 0.4 * fade) * (1.0 + 0.07 * sin(_landing_marker_time * 12.0))
	var b := Basis(Quaternion(Vector3.UP, normal)).scaled(Vector3(size, 1.0, size))
	_landing_marker.global_transform = Transform3D(b, point + normal * 0.05)


## Cadendo da un salto il cappello (stagnola o esploratore) si solleva dalla
## testa, trattenuto dall'aria; quando Tim smette di cadere ridiscende
## planando, ondeggiando come una foglia, e si riposa sulla testa.
@export_group("Cappello in caduta")
## Sollevamento massimo dalla testa (m).
@export var hat_lift_max := 1.0
## Sollevamento per ogni m/s di caduta (oltre 1 m/s).
@export var hat_lift_per_speed := 0.09
## Discesa a foglia morta: velocità media (m/s), oscillazioni al secondo e
## ampiezza laterale (m).
@export var hat_glide_speed := 0.75
@export var hat_glide_swings := 1.3
@export var hat_glide_width := 0.35


## Mette il cappello dentro un supporto (la sua posa sulla testa) e un
## "galleggiante" che si solleva e ondeggia. Il cappello stesso non viene mai
## toccato: la sua scala resta libera per il "pop" di quando lo si raccoglie.
## Ritorna il galleggiante.
func _wrap_hat(hat: Node3D) -> Node3D:
	var holder := Node3D.new()
	holder.name = hat.name + "Supporto"
	var parent := hat.get_parent()
	parent.add_child(holder)
	holder.transform = hat.transform
	var floater := Node3D.new()
	floater.name = "Galleggiante"
	holder.add_child(floater)
	parent.remove_child(hat)
	floater.add_child(hat)
	hat.transform = Transform3D.IDENTITY
	return floater


func _float_hats(delta: float, on_floor: bool) -> void:
	if _hat_holders.is_empty():
		return
	_hat_time += delta
	var target := 0.0
	var free_fall := not on_floor and not _climbing and _rope == null and _rail == null 		and not _wall_sliding and not _dying
	if free_fall and velocity.y < -1.0:
		target = minf((-velocity.y - 1.0) * hat_lift_per_speed, hat_lift_max)
	var sway := 0.0  # -1..1: da che parte sta oscillando
	if target >= _hat_lift:
		# Su: lo prende l'aria, in fretta ma senza scatti.
		_hat_lift = lerpf(_hat_lift, target, 1.0 - exp(-9.0 * delta))
		_hat_phase = 0.0
		sway = sin(_hat_time * 5.0) * 0.25
	else:
		# Giù: a foglia morta. Oscilla a destra e a sinistra; scende veloce
		# al centro di ogni oscillazione e quasi si ferma alle estremità.
		_hat_phase += delta * TAU * hat_glide_swings
		var drop := hat_glide_speed * (0.25 + 1.5 * absf(cos(_hat_phase)))
		_hat_lift = maxf(_hat_lift - drop * delta, target)
		sway = sin(_hat_phase)
	var k := clampf(_hat_lift / 0.25, 0.0, 1.0)  # oscilla meno vicino alla testa
	var up := model.global_basis.y.normalized()
	var fwd := -model.global_basis.z.normalized()
	var side := model.global_basis.x.normalized()
	var drift := side * sway * hat_glide_width * k
	# Si inclina verso il lato in cui sta scivolando, come una foglia.
	var spin := Basis(fwd, -cos(_hat_phase) * 0.45 * k if _hat_phase > 0.0 else sway * 0.3 * k) 		* Basis(side, sin(_hat_time * 4.3) * 0.1 * k)
	for floater in _hat_holders:
		if _hat_lift < 0.001:
			floater.transform = Transform3D.IDENTITY
			continue
		# Spostamento e rotazione decisi nel mondo, riportati nel supporto
		# (che ha la scala dello scheletro, anche specchiata o schiacciata):
		# ricalcolati da zero ogni frame, niente si accumula.
		var hb := (floater.get_parent() as Node3D).global_basis
		var inv := hb.inverse()
		floater.transform = Transform3D(inv * spin * hb, inv * (up * _hat_lift + drift))
