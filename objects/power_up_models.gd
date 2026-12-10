class_name PowerUpModels
extends RefCounted
## Modelli (forme semplici) dei power-up indossabili, usati sia addosso a Tim
## sia negli oggetti da raccogliere nel livello.
## - Tuta Astro: zaino da astronauta con due bombole, antenna e luce: le scie
##   chimiche non fanno più male.
## - Scarponi Magnetici: scarponi pesanti con una calamita a ferro di cavallo:
##   niente scivoloni sul ghiaccio e lo schianto a terra diventa sismico.


## Zaino della Tuta Astro (davanti = -Z: lo zaino sta dietro, verso +Z).
static func astro_pack() -> Node3D:
	var root := Node3D.new()
	root.name = "AstroPack"
	var white := BaseEnemy.mat(Color(0.96, 0.96, 0.98), 0.45)
	var blue := BaseEnemy.mat(Color(0.18, 0.38, 0.85), 0.5)
	var metal := BaseEnemy.mat(Color(0.7, 0.72, 0.76), 0.3, 0.7)
	BaseEnemy.part(root, "box", Vector3(0.42, 0.46, 0.2), white, Vector3(0, 0, 0.0))
	BaseEnemy.part(root, "box", Vector3(0.44, 0.07, 0.22), blue, Vector3(0, 0.08, 0.0))
	for sx in [-1.0, 1.0]:
		BaseEnemy.part(root, "capsule", Vector3(0.085, 0.46, 0), white, Vector3(0.12 * sx, -0.02, 0.15))
		BaseEnemy.part(root, "cyl", Vector3(0.05, 0.06, 0.05), metal, Vector3(0.12 * sx, 0.24, 0.15))
	BaseEnemy.part(root, "cyl", Vector3(0.015, 0.32, 0.015), metal, Vector3(0.16, 0.36, 0.05))
	BaseEnemy.part(root, "sphere", Vector3(0.04, 0, 0), BaseEnemy.glow(Color(1.0, 0.2, 0.2), 3.0), Vector3(0.16, 0.53, 0.05))
	# Toppa blu con stellina.
	BaseEnemy.part(root, "cyl", Vector3(0.07, 0.01, 0.07), blue, Vector3(-0.1, -0.12, 0.101), Vector3(90, 0, 0))
	BaseEnemy.part(root, "sphere", Vector3(0.025, 0, 0), BaseEnemy.glow(Color(1, 1, 0.8), 2.0), Vector3(-0.1, -0.12, 0.11))
	return root


## Uno scarpone magnetico (la punta verso -Z).
static func magnet_boot() -> Node3D:
	var root := Node3D.new()
	root.name = "MagnetBoot"
	var dark := BaseEnemy.mat(Color(0.2, 0.21, 0.25), 0.5, 0.4)
	var red := BaseEnemy.mat(Color(0.88, 0.14, 0.14), 0.4, 0.2)
	var silver := BaseEnemy.mat(Color(0.85, 0.87, 0.9), 0.2, 0.9)
	BaseEnemy.part(root, "box", Vector3(0.2, 0.08, 0.3), dark, Vector3(0, -0.02, -0.03))
	BaseEnemy.part(root, "box", Vector3(0.21, 0.05, 0.31), silver, Vector3(0, -0.07, -0.03))
	# Gambale (fa sembrare uno scarpone) con una fibbia.
	BaseEnemy.part(root, "box", Vector3(0.19, 0.16, 0.17), dark, Vector3(0, 0.09, 0.05))
	BaseEnemy.part(root, "box", Vector3(0.2, 0.035, 0.18), silver, Vector3(0, 0.12, 0.05))
	# Calamita a ferro di cavallo sul tallone.
	var magnet := Node3D.new()
	magnet.position = Vector3(0, 0.01, 0.12)
	root.add_child(magnet)
	BaseEnemy.part(magnet, "torus", Vector3(0.035, 0.085, 0), red, Vector3.ZERO, Vector3(90, 0, 0))
	for sx in [-1.0, 1.0]:
		BaseEnemy.part(magnet, "box", Vector3(0.05, 0.05, 0.06), red, Vector3(0.06 * sx, 0, 0.05))
		BaseEnemy.part(magnet, "box", Vector3(0.05, 0.05, 0.03), silver, Vector3(0.06 * sx, 0, 0.09))
	return root


## Un paio di scarponi uno accanto all'altro (per l'oggetto da raccogliere).
static func magnet_boots_pair() -> Node3D:
	var root := Node3D.new()
	for sx in [-1.0, 1.0]:
		var b := magnet_boot()
		b.position = Vector3(0.22 * sx, 0, 0)
		b.rotation = Vector3(0.5, 0.35 * sx, 0)
		b.scale = Vector3.ONE * 2.0
		root.add_child(b)
	return root


## Cappello da esploratore (fedora marrone con la fascia scura). Il centro
## della tesa è all'origine.
static func explorer_hat() -> Node3D:
	var root := Node3D.new()
	root.name = "ExplorerHat"
	var felt := BaseEnemy.mat(Color(0.52, 0.36, 0.2), 0.85)
	var band := BaseEnemy.mat(Color(0.2, 0.12, 0.08), 0.7)
	var brim := BaseEnemy.part(root, "cyl", Vector3(0.44, 0.035, 0.44), felt, Vector3.ZERO)
	(brim.mesh as CylinderMesh).radial_segments = 20
	BaseEnemy.part(root, "cyl", Vector3(0.27, 0.1, 0.275), band, Vector3(0, 0.06, 0))
	var crown := BaseEnemy.part(root, "cyl", Vector3(0.265, 0.2, 0.22), felt, Vector3(0, 0.2, 0))
	(crown.mesh as CylinderMesh).radial_segments = 16
	# Piega in cima alla cupola.
	BaseEnemy.part(root, "box", Vector3(0.06, 0.05, 0.3), band, Vector3(0, 0.31, 0))
	return root


## Frusta arrotolata (anelli di cuoio e manico), da appendere al fianco.
static func whip_coil() -> Node3D:
	var root := Node3D.new()
	root.name = "WhipCoil"
	var leather := BaseEnemy.mat(Color(0.4, 0.24, 0.12), 0.75)
	var handle := BaseEnemy.mat(Color(0.25, 0.15, 0.08), 0.6)
	for i in 3:
		var ring := BaseEnemy.part(root, "torus", Vector3(0.13, 0.17, 0), leather,
			Vector3(0, 0, 0.025 * i), Vector3(90, 0, 0))
		ring.scale = Vector3(1.0 - i * 0.06, 1.0, 1.0 - i * 0.06)
	BaseEnemy.part(root, "cyl", Vector3(0.035, 0.26, 0.03), handle, Vector3(0.12, -0.16, 0.02), Vector3(0, 0, 30))
	return root


## Cappello + frusta insieme (per l'oggetto da raccogliere).
static func explorer_kit() -> Node3D:
	var root := Node3D.new()
	var hat := explorer_hat()
	hat.scale = Vector3.ONE * 1.6
	hat.position = Vector3(0, 0.15, 0)
	hat.rotation_degrees = Vector3(-12, 0, 8)
	root.add_child(hat)
	var coil := whip_coil()
	coil.scale = Vector3.ONE * 1.7
	coil.position = Vector3(0.1, -0.25, 0.05)
	root.add_child(coil)
	return root
