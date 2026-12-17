extends Node3D
## Interactive furniture in 1-1 and 1-2. All positions are in stage coordinates.
var stage
var reserved := {}
var cartons: Array[Dictionary] = []
var tables: Array[Dictionary] = []
var routers: Array[Dictionary] = []
var flock := Node3D.new()
var told_box := false
var told_wave := false

func setup(level, stride: float) -> void:
	stage = level
	var d: Dictionary = stage.d
	for row in d.cartons:
		# Reserve local route IDs, never taking a roll from a platform.
		var ids := []
		var i := roundi((row[1]-2)/stride)
		while ids.size()<row[5] and i<d.foil:
			if not stage.trails.has(i) and not reserved.has(i):
				reserved[i] = true
				var key := "foil"+str(i)
				if not stage.collected.has(key): ids.append(key)
				else: ids.append("")
			i += 1
		ids = ids.filter(func(key):return not key.is_empty())
		if row[5]>0 and ids.is_empty(): continue
		var v := item("carton"+str(row[0]),row[1],row[2],row[3],row[4])
		var height: float = (.65+.065*(int(row[0])%4))*row[3]
		var body: StaticBody3D = stage.kit.solid(row[1],v.position.y+height,1.14*row[3],height)
		body.rotation.y = v.rotation.y
		body.position.z = row[2]
		(body.get_child(0).shape as BoxShape3D).size.z = .91*row[3]
		cartons.append({"v":v,"body":body,"ids":ids})
	for row in d.decor:
		if row[0]=="pool": pool(row)
	for row in d.get("routers",[]):
		var v := item("repeater",row[0],row[1],1,-20)
		var ring := MeshInstance3D.new()
		var mesh := TorusMesh.new()
		mesh.inner_radius = .975
		mesh.outer_radius = 1.025
		mesh.rings = 64
		mesh.ring_segments = 6
		ring.mesh = mesh
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var glow := StandardMaterial3D.new()
		glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring.material_override = glow
		add_child(ring)
		ring.position = v.position+Vector3.UP*.26
		ring.hide()
		routers.append({"v":v,"ring":ring,"time":0.0,"hit":false})
	if not routers.is_empty():
		add_child(flock)
		flock.hide()
		for i in 3:
			var bird: MeshInstance3D = stage.art.model("dizzy")
			flock.add_child(bird)
	else: flock.free()

func item(key: String,x: float,z: float,factor: float,yaw: float) -> MeshInstance3D:
	var v: MeshInstance3D = stage.art.model(key)
	add_child(v)
	v.position = Vector3(x,stage.ground(x)+.042,z)
	v.rotation_degrees.y = yaw
	v.scale *= factor
	stage.art.add_shadow(v,1.05,.044)
	return v

func struck(v: Node3D) -> bool:
	var p = stage.p
	var offset: Vector3 = p.position-v.position
	return p.weapon_covers(v.position+Vector3.UP*.66) or (p.is_ground_pounding() and offset.y<1.17 and offset.y>-.45 and Vector2(offset.x,offset.z).length()<1.04)

func smash(v: Node3D, ids: Array) -> void:
	Sfx.play(Sfx.ENEMY_DEFEAT,-12,1.4)
	var tween := create_tween().set_parallel()
	tween.tween_property(v,"scale",Vector3(.1,.04,.1),.19).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(v,"rotation:z",.31,.2)
	tween.chain().tween_callback(v.queue_free)
	for i in ids.size():
		# Credit immediately, so a checkpoint during the animation is safe.
		stage.collect(ids[i],i==ids.size()-1)
		var spool: Node3D = stage.art.model("spool")
		add_child(spool)
		spool.position = v.position+Vector3.UP*.7
		var arc := create_tween()
		arc.tween_method(fly.bind(spool,spool.position,i-(ids.size()-1)*.5),0.0,1.0,.62+.08*i)
		arc.tween_callback(spool.queue_free)

func fly(t: float, spool: Node3D, origin: Vector3, spread: float) -> void:
	spool.position = origin.lerp(stage.p.position+Vector3.UP,t)+sin(t*PI)*(Vector3.UP*1.52+stage.cam.basis.x*spread*.68)
	spool.rotation.y = stage.cam.rotation.y+t*TAU
	spool.scale = Vector3.ONE*(1.0-smoothstep(.71,1,t))

func pool(row: Array) -> void:
	var host := Node3D.new()
	add_child(host)
	host.position = Vector3(row[1],stage.ground(row[1]),row[2])
	host.rotation_degrees.y = row[4]
	host.scale *= row[3]
	var balls := []
	var rack := [[-1.09,.24],[.39,0],[.59,.12],[.59,-.12],[.79,-.235],[.79,0],[.79,.235],[1.54,.414],[-.19,-.602]]
	var mesh := SphereMesh.new()
	mesh.radius = .103
	mesh.height = .206
	mesh.radial_segments = 12
	mesh.rings = 6
	for i in rack.size():
		var v := MeshInstance3D.new()
		v.mesh = mesh
		var m := StandardMaterial3D.new()
		m.roughness = .24
		m.albedo_color = Color(["fff0d7","ffbb15","e33846","4674ff","67ffcc","171b29","ff5b29","ae62ef","f5e229"][i])
		v.material_override = m
		host.add_child(v)
		v.position = Vector3(rack[i][0],1.366,rack[i][1])
		balls.append(v)
	tables.append({"host":host,"balls":balls,"hit":false,"time":-1.0})

func bounce(a: Dictionary,dt: float) -> void:
	var p = stage.p
	var pos: Vector3 = a.host.to_local(p.position)
	var near := Vector3(clampf(pos.x,-2.16,2.16),1.2,clampf(pos.z,-1.1,1.1))
	var hit: bool = (absf(pos.x)<2.53 and absf(pos.z)<1.48 and absf(pos.y-1.37)<.15 and p.is_on_floor()) or p.weapon_covers(a.host.to_global(near))
	if hit and not a.hit and a.time<0:
		a.time = 0.0
		Sfx.play(Sfx.COIN,-16,1.7)
	a.hit = hit
	if a.time<0: return
	a.time += dt
	var done := true
	for i in a.balls.size():
		var speed: float = stage.c.pool_speed*(.68+.08*(i*3%5))
		var t: float = a.time
		for j in 3:
			var air: float = 2*speed/stage.c.pool_gravity
			if t<air: break
			t -= air
			speed *= .42
		var h := maxf(0,t*(speed-.5*stage.c.pool_gravity*t))
		a.balls[i].position.y = 1.366+h
		if h>0: done = false
	if done: a.time = -1.0

func wave(r: Dictionary,dt: float) -> void:
	var c: Dictionary = stage.c
	var p = stage.p
	var offset: Vector3 = p.position-r.v.position
	var dist := Vector2(offset.x,offset.z).length()
	if r.time<0:
		r.time = minf(0,r.time+dt)
		return
	if r.time==0 and (dist>c.wave_trigger or absf(offset.y)>2 or p.reversed>0): return
	if r.time==0 and not told_wave:
		told_wave = true
		Game.show_message(tr("Jump the wave or smash the router!"),2)
	r.time += dt
	r.ring.show()
	var warning: bool = r.time<c.router_warn
	var radius: float = .44+.35*sin(PI*r.time/c.router_warn) if warning else .24+(r.time-c.router_warn)*c.wave_speed
	r.ring.material_override.albedo_color = Color("ffc332" if warning else "ff4264")
	r.ring.scale = Vector3(radius,3.8,radius)
	r.v.rotation.z = .062*sin(26*r.time) if warning else 0
	if not warning and not r.hit and absf(dist-radius)<.4 and offset.y>=-.36 and offset.y<c.wave_height:
		r.hit = true
		p.reversed = c.router_s
		Game.show_message(tr("Movement reversed!"),1.5)
		Sfx.play(Sfx.FALL,-9,1.48)
	if radius>=c.wave_range:
		r.ring.hide()
		r.hit = false
		r.time = -c.wave_gap

func reset() -> void:
	for r in routers:
		r.time = 0.0
		r.hit = false
		r.v.rotation.z = 0
		r.ring.hide()
	if is_instance_valid(flock): flock.hide()

func tick(dt: float) -> void:
	var p = stage.p
	for a in cartons.duplicate():
		if absf(a.v.position.x-p.position.x)>5: continue
		if not told_box and a.v.position.distance_to(p.position)<2.7:
			told_box = true
			Game.show_message(tr("Hit the cartons to find foil."),2.1)
		if struck(a.v):
			a.body.collision_layer = 0
			a.body.queue_free()
			smash(a.v,a.ids)
			cartons.erase(a)
	for a in tables: bounce(a,dt)
	for r in routers.duplicate():
		if struck(r.v):
			smash(r.v,[])
			r.ring.queue_free()
			routers.erase(r)
		else: wave(r,dt)
	if not is_instance_valid(flock): return
	flock.visible = p.reversed>0
	if not flock.visible: return
	flock.position = p.position+Vector3.UP*2.35
	var count := clampi(ceili(3.0*p.reversed/stage.c.router_s),1,3)
	for i in flock.get_child_count():
		var bird := flock.get_child(i) as Node3D
		bird.visible = i<count
		if not bird.visible: continue
		var angle: float = stage.elapsed*4.3+i*TAU/count
		bird.position = Vector3(sin(angle)*.57,sin(angle*2)*.103,cos(angle)*.57)
		bird.rotation.y = angle
		bird.rotation.z = .26*cos(angle*2)
