extends Control
## A page is a view into the campaign catalogue. Only Home owns a playable run.
const MAP = preload("res://home/campaign.tres")
const CORK = preload("res://home/prints/cork.png")
const BASE := Vector2(1152,648)
const PAPER := Color("fff5d9")
const INK := Color("172431")
const NIGHT := Color("101b26")
const GOLD := Color("ffd057")
const RED := Color("e33439")
const MINT := Color("77edd0")
const CENTERS := [Vector2(566,210),Vector2(770,182),Vector2(965,219),Vector2(877,411),Vector2(639,400)]
const ANGLES := [-.058,.056,-.045,.064,-.048]
const ACT := ["I","II","III","IV"]
const HERO := Vector2(281,296)
const LEFT := Vector2(45,305)
const RIGHT := Vector2(1107,305)
const MAIN := Rect2(902,556,224,70)
const PRACTICE := Rect2(552,556,174,70)
const AGAIN := Rect2(735,556,151,70)
const ARCHIVE := Rect2(13,9,306,57)
const LANGUAGE := Rect2(1040,9,89,55)
const BYPASS := Rect2(460,9,114,54)
const SHOP := Rect2(585,9,163,54)
var closet
const ROLL := preload("res://home/foil.svg")
const HUB := Rect2(304,9,149,55)
var face := FontVariation.new()
var heavy := FontVariation.new()
var world := 0
var episode := 0
var grid := false
var focus_world := 0
var unit := 1.0
var origin := Vector2.ZERO
var slide := 0.0
var turn: Tween
var pointer := -2
var start := Vector2.ZERO
var pressed := ""
var hover := ""
var wait := 0.0
var vignette := GradientTexture2D.new()
var launching := false
var evidence_open := false

func _ready() -> void:
	if "--prototypes" in OS.get_cmdline_user_args():
		Game.change_scene(Game.MENU_SCENE)
		return
	Game.hide_loading()
	Game.play_music(Game.MUSIC_MENU)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	world = Home.chapter
	episode = Home.selected
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for f in [face,heavy]:
		f.base_font = ThemeDB.fallback_font
		f.variation_embolden = .75 if f==face else 1.28
	heavy.variation_transform = Transform2D(Vector2.RIGHT,Vector2(-.06,1),Vector2.ZERO)
	vignette.gradient = Gradient.new()
	vignette.gradient.colors = PackedColorArray([Color("ffbe6412"),Color("3614161b"),Color("1a0916b8")])
	vignette.gradient.offsets = PackedFloat32Array([0,.52,1])
	vignette.fill = GradientTexture2D.FILL_RADIAL
	vignette.fill_from = Vector2(.48,.43)
	vignette.fill_to = Vector2(.97,.98)
	vignette.width = 256
	vignette.height = 144
	resized.connect(layout)
	layout()

func layout() -> void:
	var safe := Rect2(Vector2.ZERO,size)
	if OS.has_feature("mobile"):
		var area := Rect2(DisplayServer.get_display_safe_area())
		if area.has_area(): safe = safe.intersection(get_screen_transform().affine_inverse()*area)
	unit = maxf(.01,minf(safe.size.x/BASE.x,safe.size.y/BASE.y))
	origin = safe.get_center()-BASE*unit*.5
	queue_redraw()

func _process(dt: float) -> void:
	wait -= dt
	if wait<=0:
		wait = 1
		if Home.accounts()<=1: queue_redraw()

func exists(i: int) -> bool:
	return world<=1 and i>=0 and i<Home.WORLD.levels.size()

func route(i: int) -> Dictionary:
	return Home.LAB.levels[i] if world==1 else Home.WORLD.levels[i]

func cleared(i: int) -> bool:
	return exists(i) and Home.save.get_value(route(i).id,"done",false)

func open_level(i: int) -> bool:
	if world==1: return Home.lab_open(i)
	return exists(i) and i<=Home.save.get_value("profile","next",0)

func checkpoint() -> bool:
	return not (world==1 and Home.bypassing()) and open_level(episode) and Home.save.has_section_key(route(episode).id,"run")

func has_hub() -> bool:
	return Home.save.get_value("w01_l5","done",false)

func evidence(i: int) -> Dictionary:
	var tally := {"proof":0,"file":false,"clue":false,"cat":false,"recipe":false}
	if not exists(i): return tally
	var items: Dictionary = Home.save.get_value(route(i).id,"items",{}).duplicate()
	var run: Dictionary = Home.save.get_value(route(i).id,"run",{})
	items.merge(run.get("got",{}))
	for key: String in items:
		if key.begins_with("proof"): tally.proof += 1
		for tag in ["file","clue","cat","recipe"]:
			if key.begins_with(tag): tally[tag] = true
	return tally

func page(to: int, direction: int) -> void:
	world = posmod(to,MAP.cases.size())
	episode = Home.selected if world==Home.chapter else 0
	grid = false
	if turn: turn.kill()
	slide = direction*154.0
	turn = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	turn.tween_method(shift,slide,0.0,.22)
	queue_redraw()

func shift(value: float) -> void:
	slide = value
	queue_redraw()

func launch(resume: bool) -> void:
	if launching or grid or not open_level(episode) or not Home.can_attempt(): return
	if resume and not checkpoint(): return
	launching = true
	Home.play(episode,resume,world)

func tile(i: int) -> Rect2:
	return Rect2(34+(i%5)*219,93+floori(i/5.0)*134,207,122)

func hit(q: Vector2) -> String:
	if SHOP.has_point(q): return "dismiss" if closet else "shop"
	if closet: return closet.hit(q)
	if OS.is_debug_build() and BYPASS.has_point(q): return "debug"
	if ARCHIVE.has_point(q): return "index"
	if LANGUAGE.has_point(q): return "lang"
	if has_hub() and HUB.has_point(q): return "hub"
	if evidence_open: return "close" if Rect2(1011,104,75,72).has_point(q) else ""
	if grid:
		for i in MAP.cases.size():
			if tile(i).has_point(q): return "w"+str(i)
		return ""
	if q.distance_to(LEFT)<44: return "prev"
	if q.distance_to(RIGHT)<44: return "next"
	if world==0 and episode==3 and PRACTICE.has_point(q): return "practice"
	if MAIN.has_point(q): return "play"
	if checkpoint() and AGAIN.has_point(q): return "again"
	for i in 5:
		if Rect2(CENTERS[i]+Vector2(slide-91,-87),Vector2(182,174)).has_point(q): return "p"+str(i)
	if Rect2(93+slide,95,374,396).has_point(q): return "index"
	return ""

func click(action: String) -> void:
	if closet and action!="dismiss":
		closet.click(action)
		return
	match action:
		"shop":
			closet = preload("res://home/closet.gd").new()
			add_child(closet)
		"dismiss":
			closet.queue_free()
			closet = null
		"debug":
			if OS.is_debug_build(): Home.debug_bypass = not Home.debug_bypass
		"index":
			grid = not grid
			evidence_open = false
			focus_world = world
		"lang": Home.language("en" if Home.locale=="it" else "it")
		"hub":
			if evidence_open: evidence_open = false
			else: open_hub()
		"close": evidence_open = false
		"prev": page(world-1,-1)
		"next": page(world+1,1)
		"practice":
			if launching or world!=0 or episode!=3: return
			launching = true
			Home.chapter = 0
			Home.selected = 3
			Home.resume_run = false
			Home.practice_drive = true
			Game.change_scene(Home.STORY)
		"play": launch(checkpoint())
		"again": launch(false)
		_:
			if action.begins_with("p"): episode = action.substr(1).to_int()
			elif action.begins_with("w"):
				var dest := action.substr(1).to_int()
				page(dest,signi(dest-world))
			else: return
	Sfx.play(Sfx.CLICK,-9)
	queue_redraw()

func point(pos: Vector2) -> Vector2:
	return (pos-origin)/unit

func tap(id: int, pos: Vector2, down: bool) -> void:
	var q := point(pos)
	if down and pointer==-2:
		pointer = id
		start = q
		pressed = hit(q)
	elif not down and id==pointer:
		pointer = -2
		var delta := q-start
		if (closet or (not grid and not evidence_open)) and absf(delta.x)>52 and absf(delta.x)>absf(delta.y)*1.25:
			click("next" if delta.x<0 else "prev")
		elif delta.length()<30 and pressed==hit(q):
			click(pressed)
		pressed = ""
	queue_redraw()

func _input(e: InputEvent) -> void:
	if launching: return
	if e is InputEventScreenTouch:
		tap(e.index,e.position,e.pressed)
	elif e is InputEventMouseButton and e.device!=InputEvent.DEVICE_ID_EMULATION:
		if e.button_index==MOUSE_BUTTON_LEFT: tap(-1,e.position,e.pressed)
		elif e.pressed and not grid and not evidence_open:
			if e.button_index==MOUSE_BUTTON_WHEEL_UP: click("prev")
			if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: click("next")
	elif e is InputEventMouseMotion:
		var action := hit(point(e.position))
		if hover!=action:
			hover = action
			mouse_default_cursor_shape = CURSOR_ARROW if action.is_empty() else CURSOR_POINTING_HAND
			queue_redraw()
	elif (e is InputEventKey or e is InputEventJoypadButton) and e.is_pressed() and not e.is_echo():
		var key: int = e.keycode if e is InputEventKey else 0
		var pad: int = e.button_index if e is InputEventJoypadButton else -1
		var x := int(e.is_action_pressed("ui_right") or key==KEY_D)-int(e.is_action_pressed("ui_left") or key==KEY_A)
		var y := int(e.is_action_pressed("ui_down") or key==KEY_S)-int(e.is_action_pressed("ui_up") or key==KEY_W)
		if closet:
			if e.is_action_pressed("ui_cancel") or key==KEY_C or pad==JOY_BUTTON_B: click("dismiss")
			elif x or y: click("next" if x+y>0 else "prev")
			elif e.is_action_pressed("ui_accept") or pad==JOY_BUTTON_A: click("wear")
		elif key==KEY_C or pad==JOY_BUTTON_BACK: click("shop")
		elif evidence_open:
			if e.is_action_pressed("ui_cancel") or e.is_action_pressed("ui_accept") or key==KEY_H or pad in [JOY_BUTTON_B,JOY_BUTTON_START]: click("close")
		elif key==KEY_TAB or pad==JOY_BUTTON_Y or (grid and (e.is_action_pressed("ui_cancel") or pad==JOY_BUTTON_B)): click("index")
		elif e.is_action_pressed("ui_accept") or pad==JOY_BUTTON_A:
			click("w"+str(focus_world) if grid else "play")
		elif grid:
			focus_world = posmod(focus_world+x+5*y,MAP.cases.size())
		elif x or pad in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER]:
			click("next" if x>0 or pad==JOY_BUTTON_RIGHT_SHOULDER else "prev")
		elif y: episode = posmod(episode+y,5)
		elif checkpoint() and (key==KEY_R or pad==JOY_BUTTON_X): click("again")
		elif has_hub() and (key==KEY_H or pad==JOY_BUTTON_START): click("hub")
		else: return
		get_viewport().set_input_as_handled()
		queue_redraw()

func text_at(s: String, at: Vector2, fs: int, color: Color, width: float, center := false, strong := false) -> void:
	var f := heavy if strong else face
	var natural := f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	if natural>width: fs = floori(fs*width/natural)
	var x := at.x - (f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x*.5 if center else 0.0)
	draw_string(f,Vector2(x,at.y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,color)

func box(rect: Rect2, color: Color, radius: int) -> void:
	var panel := StyleBoxFlat.new()
	panel.bg_color = color
	panel.set_corner_radius_all(radius)
	draw_style_box(panel,rect)

func pose(at := Vector2.ZERO, angle := 0.0, zoom := 1.0) -> void:
	draw_set_transform(origin+at*unit,angle,Vector2.ONE*unit*zoom)

func pin(pos: Vector2, color: Color) -> void:
	draw_circle(pos+Vector2(3,6),12,Color("270f115e"),true,-1,true)
	draw_circle(pos+Vector2(0,2),11,Color("491b23"),true,-1,true)
	draw_circle(pos,10,color.darkened(.24),true,-1,true)
	draw_circle(pos+Vector2(-.7,-2),8,color,true,-1,true)
	draw_circle(pos+Vector2(-3,-5),2.6,Color("fff5dfc2"),true,-1,true)

func lock(pos: Vector2, col: Color) -> void:
	draw_arc(pos+Vector2(0,-4),7,PI,TAU,16,col,4,true)
	box(Rect2(pos-Vector2(11,3),Vector2(22,16)),col,4)
	draw_circle(pos+Vector2(0,4),2.4,INK)

func shadow(rect: Rect2) -> void:
	for i in [9,5,2]:
		draw_rect(Rect2(rect.position+Vector2(3,6),rect.size).grow(i),Color("220e142d"))
	draw_rect(Rect2(rect.position+Vector2(0,3),rect.size),Color("b89872"))

func tape(pos: Vector2, angle: float, width: float) -> void:
	pose(pos,angle)
	var pts := PackedVector2Array()
	for i in 12: pts.append(Vector2(-width/2+(i%2)*3,-13+i*2.5))
	for i in 12: pts.append(Vector2(width/2-(i%2)*3,14-i*2.5))
	draw_colored_polygon(pts,Color("ffe1a69a"))
	draw_line(Vector2(-width/2,-13),Vector2(width/2,-13),Color("ffefd490"),1,true)
	pose()

func string_line(a: Vector2,b: Vector2,done: bool) -> void:
	var offset := Vector2(1,4)
	if done:
		draw_line(a+offset,b+offset,Color("34142260"),6,true)
		draw_line(a,b,Color("921d25"),5,true)
		draw_line(a-Vector2(0,1),b-Vector2(0,1),Color("fa4740"),3.2,true)
	else:
		draw_dashed_line(a,b,Color("fde7b49c"),3,7)

func arrow(pos: Vector2, dir: int) -> void:
	var lit := hover==("next" if dir>0 else "prev")
	draw_circle(pos+Vector2(0,4),31,Color("26171c88"),true,-1,true)
	draw_circle(pos,31,GOLD if lit else NIGHT,true,-1,true)
	draw_polyline(PackedVector2Array([pos+Vector2(-5*dir,-11),pos+Vector2(6*dir,0),pos+Vector2(-5*dir,11)]),INK if lit else PAPER,5,true)

func hero(delta: Vector2) -> void:
	var frame := Rect2(-179,-167,358,334)
	pose(HERO+delta+Vector2(-5,9),.053)
	shadow(frame)
	draw_rect(frame,Color("d8b576"))
	for i in 12:
		draw_line(Vector2(-154,-123+i*24),Vector2(155,-123+i*24),Color("8a52266a"),2)
	pose(HERO+delta,-.065)
	shadow(frame)
	draw_rect(frame,PAPER)
	draw_texture_rect(MAP.prints[world],Rect2(-166,-154,332,222),false)
	text_at(MAP.cases[world].title,Vector2(0,112),33,INK,321,true,true)
	var count := 0
	for i in 5:
		if cleared(i): count += 1
		draw_circle(Vector2(-52+i*26,139),6,RED if cleared(i) else Color("c8b89e"),true,-1,true)
	if world>0 and not open_level(0):
		box(Rect2(10,21,145,35),NIGHT,5)
		lock(Vector2(30,37),GOLD)
		text_at(tr("Preview").to_upper(),Vector2(51,45),16,PAPER,96)
	else:
		box(Rect2(77,20,78,36),NIGHT,5)
		text_at("%d / 5"%count,Vector2(116,45),20,PAPER,62,true)
	pose(HERO+delta+Vector2(-53,-172),-.022)
	shadow(Rect2(-116,-23,232,46))
	draw_rect(Rect2(-116,-23,232,46),GOLD)
	text_at((tr("World %02d")%(world+1)).to_upper(),Vector2(-101,8),24,INK,133,false,true)
	draw_line(Vector2(39,-13),Vector2(39,13),Color("896c3c"),2)
	text_at(tr("Act %s")%ACT[world/5],Vector2(76,6),17,INK,65,true)
	tape(HERO+delta+Vector2(138,-152),.52,97)
	tape(HERO+delta+Vector2(-157,152),.61,88)

func lab_photo(i: int, photo: Rect2) -> void:
	var c := photo.get_center()
	var cyan := Color("58caed")
	var green := Color("158b85")
	var hot := Color("ff5659")
	draw_rect(photo,Color(["1b4761","244052","13525b","412246","233459"][i]))
	for j in 7:
		draw_line(c+Vector2(-73+23*j,-47),c+Vector2(-73+23*j,47),Color("91dfff29"),1.)
	match i:
		0:
			draw_line(c+Vector2(-20,39),c+Vector2(20,39),GOLD,5.)
			draw_arc(c,37,-1.14,2.,48,GOLD,4.,true)
			draw_circle(c,32,cyan,true,-1,true)
			for k in [Vector2(-15,-12),Vector2(-8,-5),Vector2(-1,11),Vector2(19,-4),Vector2(4,17)]:
				draw_circle(c+k,10,green,true,-1,true)
			draw_arc(c,29,3.54,4.35,22,PAPER,2.4,true)
		1:
			draw_circle(c,41,INK)
			draw_arc(c,40,0,TAU,44,cyan,3.,true)
			for j in 6:
				var tip := Vector2.RIGHT.rotated(j*TAU/6.)
				draw_colored_polygon(PackedVector2Array([c,c+tip*27.,c+tip.rotated(.23)*36.,c+tip.rotated(.69)*33.]),PAPER)
			draw_circle(c,10,GOLD)
		2:
			for k in [-1,0,1]:
				var pos := c+Vector2(42*k,0)
				box(Rect2(pos-Vector2(17,40),Vector2(34,80)),MINT if k==0 else green,13)
				draw_circle(pos-Vector2(0,12),11,INK)
				box(Rect2(pos+Vector2(-9,-5),Vector2(18,30)),INK,7)
				draw_circle(pos+Vector2(4,-14),3,hot if k==0 else GOLD)
		3:
			draw_polyline(PackedVector2Array([c+Vector2(-65,31),c+Vector2(6,-35),c+Vector2(67,21)]),hot,7.,true)
			draw_line(c+Vector2(-19,-38),c+Vector2(27,-38),PAPER,6.)
			draw_circle(c+Vector2(-47,14),19,INK)
			draw_circle(c+Vector2(-47,14),12,hot)
			draw_circle(c+Vector2(-47,14),5,PAPER)
		4:
			for k in [-1,1]:
				draw_circle(c+Vector2(44*k,13),22,GOLD)
				draw_circle(c+Vector2(50*k,27),16,hot)
			draw_circle(c,36,green)
			for k in [-1,1]:
				var eye := c+Vector2(k*14,-11)
				draw_circle(eye,11,GOLD)
				draw_line(eye-Vector2(0,7),eye+Vector2(0,7),INK,4.)
			box(Rect2(c+Vector2(-31,0),Vector2(62,23)),MINT,11)
			for k in [-1,1]: draw_circle(c+Vector2(k*7,9),3,INK)

func level_print(i: int, delta: Vector2) -> void:
	var center: Vector2 = CENTERS[i]+delta
	var selected := episode==i
	var can := open_level(i)
	var frame := Rect2(-82,-68,164,136)
	pose(center,ANGLES[i],1.085 if selected else 1.0)
	shadow(frame)
	if selected or hover=="p"+str(i):
		draw_rect(frame.grow(5),GOLD if selected else PAPER)
	draw_rect(frame,PAPER if can else Color("e4d7bf"))
	var photo := Rect2(-74,-60,148,97)
	if world==0:
		draw_texture_rect(MAP.prints[20+i],photo,false)
	elif world==1:
		lab_photo(i,photo)
	else:
		var region := Rect2([0,179,93,0,180][i],[0,20,121,99,114][i],299,196)
		draw_texture_rect_region(MAP.prints[world],photo,region)
	if not can:
		draw_rect(photo,Color("101c32a4" if world==0 else "101c32c0"))
		draw_circle(Vector2(0,-10),22,Color("101d2ee9"),true,-1,true)
		lock(Vector2(0,-10),PAPER)
	elif cleared(i):
		draw_circle(Vector2(52,15),16,NIGHT,true,-1,true)
		draw_polyline(PackedVector2Array([Vector2(43,15),Vector2(49,21),Vector2(60,9)]),MINT,4,true)
	text_at("%d-%d"%[world+1,i+1],Vector2(-69,61),21,INK,63,false,true)
	var got := evidence(i)
	if i<4:
		for j in 3:
			var x := 11+j*21
			draw_rect(Rect2(x,46,13,16),INK if got.proof>j else Color("ae9d87"))
			draw_rect(Rect2(x+2,48,9,10),MINT if got.proof>j else PAPER)
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(33,46),Vector2(44,52),Vector2(51,43),Vector2(59,52),Vector2(70,46),Vector2(66,61),Vector2(37,61)]),RED)
	if world==0 and i==3:
		box(Rect2(-74,10,78,27),NIGHT,5)
		text_at(tr("Car").to_upper(),Vector2(-35,30),18,GOLD,70,true,true)
	if got.file: draw_circle(Vector2(-10,54),7,RED,true,-1,true)
	pose()

func board() -> void:
	var delta := Vector2(slide,0)
	hero(delta)
	var marks := [HERO+delta+Vector2(69,-165)]
	for i in 5:
		var mark: Vector2 = CENTERS[i]+delta+Vector2(0,-59).rotated(ANGLES[i])
		marks.append(mark)
		if not open_level(i) or i==3:
			string_line(marks[i],mark,open_level(i))
	for i in 5: level_print(i,delta)
	for i in 5:
		if i!=3 and open_level(i): string_line(marks[i],marks[i+1],true)
	# The loose ends lead out of frame to the neighbouring cases.
	string_line(Vector2(-origin.x/unit-12,473),Vector2(83,392)+delta,true)
	pin(Vector2(83,392)+delta,RED)
	string_line(Vector2((size.x-origin.x)/unit+12,149),Vector2(1060,116)+delta,true)
	pin(Vector2(1060,116)+delta,RED)
	for i in marks.size():
		var red := i==0 or cleared(i-1) or open_level(i-1)
		pin(marks[i],RED if red else Color("a3acb2"))
	pose()
	arrow(LEFT,-1)
	arrow(RIGHT,1)
	for i in MAP.cases.size():
		var x := 576+(i-9.5)*16+(floori(i/5.0)-1.5)*10
		draw_circle(Vector2(x,511),6 if i==world else 3.4,GOLD if i==world else Color("f0daadd2"),true,-1,true)

func token(p: Vector2,r: float) -> void:
	draw_circle(p,r,Color("b86b18"),true,-1,true)
	draw_circle(p,r*.86,GOLD,true,-1,true)
	draw_circle(p,r*.62,Color("db8523"),true,-1,true)
	draw_colored_polygon(PackedVector2Array([p+Vector2(-r*.53,0),p+Vector2(0,-r*.39),p+Vector2(r*.53,0),p+Vector2(0,r*.39)]),PAPER)
	draw_circle(p,r*.19,INK,true,-1,true)

func top_bar() -> void:
	var inv := 1/unit
	draw_rect(Rect2(-origin*inv,Vector2(size.x*inv,origin.y*inv+76)),Color("2a1516a0"))
	draw_rect(Rect2(-origin*inv,Vector2(size.x*inv,origin.y*inv+70)),NIGHT)
	if grid:
		draw_polyline(PackedVector2Array([Vector2(48,25),Vector2(36,36),Vector2(48,47)]),GOLD,4,true)
	else:
		for i in 4: box(Rect2(26+(i%2)*16,22+(i/2)*16,12,12),GOLD,2)
	text_at(tr("Worlds" if grid else "Conspiracy board"),Vector2(65,45),28,PAPER,224,false,true)
	if has_hub():
		box(HUB.grow(-5),Color("33485a"),9)
		text_at(tr("Evidence"),HUB.get_center()+Vector2(0,7),20,PAPER,135,true)
	if OS.is_debug_build():
		var on := Home.bypassing()
		box(BYPASS, MINT if on else Color("334958"),12)
		text_at(tr("Debug · unlimited" if on else "Debug · skip wait"),BYPASS.get_center()+Vector2(0,6),18,INK if on else PAPER,101,true,true)
	box(SHOP,MINT if closet else Color("4a402d"),11)
	token(Vector2(609,36),16)
	text_at(tr("Skins")+"  "+str(Home.gold()),Vector2(681,43),20,INK if closet else GOLD,111,true,true)
	var lives := Home.accounts()
	var count := "%d / %d"%[lives,Home.cfg.accounts]
	if lives==0:
		var seconds := int(Home.save.get_value("profile","refill_at",0))-int(Time.get_unix_time_from_system())-int((Home.cfg.accounts-1)*Home.cfg.refill_s)
		count = "%02d:%02d"%[seconds/60,seconds%60]
	draw_circle(Vector2(772,36),19,Color("284454"),true,-1,true)
	draw_circle(Vector2(772,30),7,MINT,true,-1,true)
	draw_arc(Vector2(772,47),10,PI,TAU,18,MINT,7,true)
	text_at(count,Vector2(797,44),20,PAPER,60)
	draw_line(Vector2(862,20),Vector2(862,50),Color("3b4650"),2)
	draw_texture_rect(ROLL,Rect2(880,16,43,39),false)
	text_at(str(Home.save.get_value("profile","foil",0)),Vector2(932,44),23,PAPER,94)
	box(LANGUAGE.grow(-5),Color("344555"),11)
	text_at(Home.locale.to_upper()+"  ⇄",LANGUAGE.get_center()+Vector2(0,7),19,PAPER,70,true)

func bottom_bar() -> void:
	var edge := -origin.x/unit
	draw_rect(Rect2(edge,531,size.x/unit,(size.y-origin.y)/unit-531),NIGHT)
	draw_rect(Rect2(edge,531,size.x/unit,4),Color("e4974b"))
	var enabled := open_level(episode) and Home.can_attempt()
	var from_save := checkpoint()
	box(Rect2(26,562,92,55),GOLD if enabled else Color("c5b8a7"),9)
	text_at("%d-%d"%[world+1,episode+1],Vector2(72,599),28,INK,77,true,true)
	var title: String = route(episode).title if exists(episode) else MAP.cases[world].levels[episode]
	var show_car := world==0 and episode==3
	var width := 401 if show_car else (566 if from_save else 715)
	text_at(tr(title),Vector2(139,587),29 if show_car else 32,PAPER,width,false,true)
	if show_car:
		box(PRACTICE,MINT.lightened(.12) if hover=="practice" else MINT,13)
		text_at(tr("Test drive"),PRACTICE.get_center()+Vector2(0,7),21,INK,158,true,true)
	var line := ""
	if world==1 and Home.bypassing():
		line = tr("Lab preview · No progress saved")
	elif world==1 and not has_hub():
		line = tr("Complete World %d")%1
	elif world>1:
		var req := tr("Complete World %d")%world
		if MAP.gates.has(world+1): req += "  +  %d "%MAP.gates[world+1]+tr("Evidence")
		line = tr("In development")+("   ·   "+req if req else "")
	elif not open_level(episode): line = tr("Complete %d-%d")%[world+1,episode]
	elif not Home.can_attempt(): line = tr("No accounts")
	else:
		var got := evidence(episode)
		if episode<4: line = tr("Evidence")+"  %d/3     "%got.proof
		line += tr("Classified File")+("  ✓" if got.file else "  —")
		if got.cat: line += "    Crumbs ✓"
		if got.clue: line += "    "+tr("Clue")+" ✓"
		if got.recipe: line += "    "+tr("Recipe")+" ✓"
	text_at(line,Vector2(140,618),19,MINT if enabled else GOLD,width)
	if from_save and enabled:
		box(AGAIN,Color("405b69") if hover=="again" else Color("304250"),13)
		text_at(tr("Restart"),AGAIN.get_center()+Vector2(0,7),20,PAPER,133,true)
	box(Rect2(MAIN.position+Vector2(0,5),MAIN.size),Color("b56b25") if enabled else Color("213340"),14)
	box(MAIN,(GOLD.lightened(.19) if hover=="play" else GOLD) if enabled else Color("334558"),14)
	if enabled:
		var action := "Resume" if from_save else ("Replay" if cleared(episode) else "Play")
		text_at(tr(action).to_upper(),Vector2(998,601),28,INK,149,true,true)
		draw_colored_polygon(PackedVector2Array([Vector2(1072,578),Vector2(1093,591),Vector2(1072,604)]),INK)
	else:
		lock(Vector2(939,590),PAPER)
		text_at(tr("Locked"),Vector2(1036,600),24,PAPER,146,true)

func index_view() -> void:
	for i in MAP.cases.size():
		var rect := tile(i)
		var selected := focus_world==i or hover=="w"+str(i)
		if selected: draw_rect(rect.grow(4),GOLD)
		draw_rect(rect,PAPER)
		var image_rect := rect.grow(-5)
		draw_texture_rect_region(MAP.prints[i],image_rect,Rect2(0,22,480,272))
		draw_rect(Rect2(image_rect.position+Vector2(0,81),Vector2(197,31)),Color("111b29ef"))
		text_at(MAP.cases[i].title,rect.position+Vector2(103,108),17,PAPER,186,true)
		box(Rect2(rect.position+Vector2(8,8),Vector2(43,31)),GOLD if selected else NIGHT,6)
		text_at("%02d"%(i+1),rect.position+Vector2(29,31),19,INK if selected else PAPER,39,true,true)
		if i>1 or (i==1 and not Home.lab_open(0)):
			draw_circle(rect.position+Vector2(182,26),18,NIGHT,true,-1,true)
			lock(rect.position+Vector2(182,25),PAPER)

func _draw() -> void:
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(CORK,Rect2(Vector2.ZERO,size),true)
	draw_texture_rect(vignette,Rect2(Vector2.ZERO,size),false)
	pose()
	if closet: closet.paint()
	elif evidence_open: dossier()
	elif grid: index_view()
	else:
		board()
		bottom_bar()
	top_bar()
	draw_set_transform(Vector2.ZERO)

func open_hub() -> void:
	if not has_hub(): return
	grid = false
	evidence_open = true
	queue_redraw()

func dossier() -> void:
	var book := 1 if world==1 else 0
	var paper := Rect2(64,117,627,474)
	shadow(paper)
	draw_rect(paper,PAPER)
	draw_rect(Rect2(91,117,2,474),Color("e5b49f"))
	text_at(MAP.cases[book].title,Vector2(113,169),31,INK,305,false,true)
	text_at(tr("Evidence"),Vector2(484,169),17,INK,90,true)
	text_at(tr("Classified File"),Vector2(602,169),17,INK,125,true)
	for i in 5:
		var y := 213+i*78
		draw_line(Vector2(66,y-25),Vector2(686,y-25),Color("c4c6b8"),1.8,true)
		draw_texture_rect(MAP.prints[1 if book else 20+i],Rect2(109,y-11,74,50),false)
		text_at(tr(route(i).title),Vector2(198,y+21),19,INK,235)
		var got := evidence(i)
		if i<4:
			for j in 3:
				var pos := Vector2(452+j*23,y+5)
				draw_rect(Rect2(pos,Vector2(17,21)),INK if j<got.proof else Color("c9b99d"))
				draw_rect(Rect2(pos+Vector2(2,2),Vector2(13,13)),MINT if j<got.proof else PAPER)
		else: text_at("—",Vector2(484,y+21),22,INK,50,true)
		text_at("✓" if got.file else "—",Vector2(603,y+21),22,INK,50,true)
	pin(Vector2(381,121),RED)
	var memo := Rect2(725,142,344,242)
	shadow(memo)
	draw_rect(memo,GOLD)
	tape(Vector2(870,141),-.09,134)
	box(Rect2(1015,118,57,55),NIGHT,13)
	text_at("×",Vector2(1044,155),34,PAPER,41,true)
	text_at(tr("Insider404  ·  If you want proof, look from above."),Vector2(744,207),19,INK,305)
	text_at(tr("Secret Lab Z-7   ·   Rocket blueprint"),Vector2(744,244),21,INK,305,false,true)
	draw_line(Vector2(746,265),Vector2(1047,265),Color("986531"),2)
	if book:
		for i in 4:
			var part: Dictionary = Home.LAB.levels[i]
			var got: Dictionary = Home.save.get_value(part.id,"items",{})
			var run: Dictionary = Home.save.get_value(part.id,"run",{})
			text_at(tr(part.part),Vector2(748,291+i*25),18,INK,235)
			text_at("✓" if got.has("part") or run.get("got",{}).has("part") else "—",Vector2(1025,291+i*25),20,INK,35,true)
		return
	text_at(tr("Recipe"),Vector2(748,303),18,INK,112)
	text_at("Crumbs",Vector2(748,334),18,INK,112)
	text_at(tr("Clue"),Vector2(748,365),18,INK,112)
	for i in 3:
		var found: bool = [evidence(0).recipe,evidence(2).cat,evidence(2).clue][i]
		text_at("✓" if found else "—",Vector2(1025,303+31*i),20,INK,35,true)
	shadow(Rect2(733,429,344,119))
	draw_rect(Rect2(733,429,344,119),PAPER)
	pin(Vector2(897,433),RED)
	var message := tr("Mom  ·  Timmy, did you take a jacket? It’s cold out.").split("?")
	text_at(message[0]+"?",Vector2(752,486),19,INK,303)
	if message.size()>1: text_at(message[1].strip_edges(),Vector2(752,516),19,INK,303)
