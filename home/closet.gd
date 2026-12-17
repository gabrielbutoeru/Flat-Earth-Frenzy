extends Node
## A small transparent viewport renders the actual rig, only while browsing.
const BUY := Rect2(572,501,468,68)
const CLOSE := Rect2(1002,93,76,68)
var index := 0
var view := SubViewport.new()
var dummy: Node3D
var board
var turn := 0.0

func _ready() -> void:
	board = get_parent()
	view.own_world_3d = true
	view.size = Vector2i(424,446)
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_2X
	add_child(view)
	var lens := Camera3D.new()
	view.add_child(lens)
	lens.position = Vector3(0,1.12,4.4)
	lens.rotation.x = -.045
	lens.fov = 29
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("e3eeff")
	env.ambient_light_energy = .66
	lens.environment = env
	for i in 2:
		var light := DirectionalLight3D.new()
		view.add_child(light)
		light.rotation_degrees = Vector3(-35,-36 if i==0 else 128,0)
		light.light_energy = 1.13 if i==0 else .8
		light.light_color = Color("ffecd3" if i==0 else "a4e7ff")
	for i in Home.cfg.outfits.size():
		if Home.cfg.outfits[i].key==Home.outfit(): index=i
	select(index)

func select(i: int) -> void:
	index = posmod(i,Home.cfg.outfits.size())
	if dummy: dummy.queue_free()
	dummy = preload("res://home/costume.gd").mannequin(view,Home.cfg.outfits[index].key)
	turn = 0

func _process(dt: float) -> void:
	turn += dt
	dummy.rotation.y = PI-.24+.45*sin(turn*1.42)

func card(i: int) -> Rect2:
	return Rect2(572,201+i*88,468,76)

func hit(q: Vector2) -> String:
	if CLOSE.has_point(q): return "dismiss"
	if BUY.has_point(q): return "wear"
	for i in Home.cfg.outfits.size():
		if card(i).has_point(q): return "look"+str(i)
	return ""

func click(action: String) -> void:
	if action=="prev": select(index-1)
	elif action=="next": select(index+1)
	elif action.begins_with("look"): select(action.substr(4).to_int())
	elif action=="wear":
		if not Home.wear(index): return
		Sfx.play(Sfx.COIN,-8,1.12)
	board.queue_redraw()

func paint() -> void:
	var b=board
	b.shadow(Rect2(67,107,446,481))
	b.box(Rect2(67,107,446,481),b.PAPER,9)
	b.box(Rect2(80,121,420,395),Color("2a4359"),5)
	b.draw_circle(Vector2(289,306),161,Color("36586b"),true,-1,true)
	b.draw_arc(Vector2(289,306),171,0,TAU,92,Color("79ada7"),2,true)
	b.draw_texture_rect(view.get_texture(),Rect2(86,97,406,427),false)
	b.tape(Vector2(288,109),-.042,151)
	b.text_at(tr(Home.cfg.outfits[index].title),Vector2(290,563),31,b.INK,394,true,true)
	b.box(Rect2(537,105,535,485),b.NIGHT,17)
	b.text_at(tr("Skin shop"),Vector2(572,156),33,b.PAPER,287,false,true)
	b.token(Vector2(901,145),18)
	b.text_at(str(Home.gold()),Vector2(929,154),25,b.GOLD,73,false,true)
	for j in [-1,1]:
		b.draw_line(CLOSE.get_center()+Vector2(-10,j*10),CLOSE.get_center()+Vector2(10,-j*10),b.PAPER,4,true)
	b.text_at(tr("Find coins on high platforms and inside vents."),Vector2(573,182),17,Color("b1cad6"),463)
	for i in Home.cfg.outfits.size():
		var a: Dictionary = Home.cfg.outfits[i]
		var rect := card(i)
		var pos := rect.position
		var active: bool = i==index
		var ink: Color = b.INK if active else b.PAPER
		b.box(rect,b.PAPER if active else Color("273e50"),11)
		b.box(Rect2(pos+Vector2(12,13),Vector2(48,50)),[Color("8294ae"),Color("c53443"),Color("168b8c")][i],8)
		b.text_at("0"+str(i+1),pos+Vector2(36,47),21,Color.WHITE,40,true,true)
		b.text_at(tr(a.title),pos+Vector2(77,47),24,ink,248,false,true)
		if Home.owns(a.key):
			b.text_at(tr("Equipped" if a.key==Home.outfit() else "Owned"),pos+Vector2(395,45),18,ink,111,true)
		else:
			b.token(pos+Vector2(380,38),15)
			b.text_at(str(a.price),pos+Vector2(406,46),23,ink,54,false,true)
	var item: Dictionary = Home.cfg.outfits[index]
	var worn: bool = Home.outfit()==item.key
	var owned := Home.owns(item.key)
	var shortfall: int = item.price-Home.gold()
	var label := tr("Equipped") if worn else tr("Equip")
	if not owned: label = tr("Unlock and equip  ·  %d")%item.price if shortfall<=0 else tr("%d more coins needed")%shortfall
	var enabled: bool = not worn and (owned or shortfall<=0)
	b.box(BUY,b.MINT if enabled else Color("344d5c"),13)
	b.text_at(label,BUY.get_center()+Vector2(0,9),25,b.INK if enabled else b.PAPER,430,true,true)
