extends "res://ui/hud.gd"
const ROLL := preload("res://home/foil.svg")
@onready var game = get_parent()

var glass := StyleBoxFlat.new()

func _ready() -> void:
	super()
	glass.bg_color = Color("12233bd2")
	glass.set_border_width_all(3)
	glass.border_color = Color("e1f3ffd1")
	glass.set_corner_radius_all(16)
	glass.shadow_color = Color("10213d62")
	glass.shadow_size = 6
	glass.shadow_offset = Vector2(0,2)

func _cell(at: Vector2, width: float, height: float, inset: float, pigment: Color) -> void:
	var size := Vector2(width-inset*2.,height-inset*2.)
	var p := at+Vector2.ONE*inset
	var slip := Vector2(4,0)
	var row := Vector2(0,size.y)
	var end := Vector2(size.x,0)
	var path := PackedVector2Array([p+slip,p+end,p+end+row-slip,p+row])
	canvas.draw_colored_polygon(path,pigment)
	canvas.draw_polyline(PackedVector2Array([path[0],path[1],path[2],path[3],path[0]]),pigment,2.4,true)

func _layout_note() -> void:
	super()
	if note.position.y < edge.y+82*k and note.position.x < edge.x+507*k:
		note.position.y = edge.y+89*k

func _mode(_enabled: bool) -> void:
	hint = 0

func _process(_dt: float) -> void:
	canvas.queue_redraw()

func _render() -> void:
	canvas.draw_set_transform(edge,0,Vector2.ONE*k)
	var g = game
	if won:
		canvas.draw_rect(Rect2(-edge/k,canvas.size/k), Color("#050a20ab"))
		var middle := span/2
		canvas.draw_style_box(dialog,Rect2(middle-Vector2(268,92),Vector2(536,184)))
		_text(tr("Hub unlocked") if g.idx==4 else tr("Level complete"),middle+Vector2(0,-29),32,GOLD,readout,true)
		_text(tr("Evidence")+"  %d / %d    ·    "%[stars,star_max]+tr("Foil")+"  %d"%coins,middle+Vector2(0,12),22,AQUA,bold,true)
		_text(tr("Classified File")+"  "+("✓" if g.collected.keys().any(func(a):return a.begins_with("file")) else "—"),middle+Vector2(0,53),21,PALE,bold,true)
		canvas.draw_set_transform(Vector2.ZERO)
		return
	# Foil hat protection, currency, evidence and power are separate readouts.
	canvas.draw_style_box(glass,Rect2(18,3,354,77))
	_badge()
	for i in capacity:
		var w := 88.0/capacity
		var r := Vector2(94+i*w,12)
		_cell(r,w-3,19,0,INK)
		_cell(r,w-3,19,2.4,Color("41dcda") if i<hp else Color("374765"))
		if i<hp:
			canvas.draw_line(r+Vector2(7,3.8),r+Vector2(w-7,3.8),Color("cafff9"),2,true)
			canvas.draw_line(r+Vector2(4,15.4),r+Vector2(w-10,15.4),Color("20abb4"),2,true)
	var ratio := clampf(float(g.charge)/g.c.paranoia_max,0,1)
	canvas.draw_line(Vector2(93,56),Vector2(180,56),INK,14)
	canvas.draw_line(Vector2(95,56),Vector2(178,56),Color("293951"),10)
	if ratio>0: canvas.draw_line(Vector2(95,56),Vector2(95+83*ratio,56),GOLD,9)
	var bolt := PackedVector2Array([Vector2(134,42),Vector2(146,42),Vector2(138,54),Vector2(146,54),Vector2(129,72),Vector2(133,59),Vector2(127,59),Vector2(134,42)])
	canvas.draw_polyline(bolt,INK,4.0,true)
	canvas.draw_colored_polygon(bolt,GOLD)
	canvas.draw_line(Vector2(190,14),Vector2(190,69),Color("435571"),1)
	canvas.draw_texture_rect(ROLL,Rect2(199,18,49,47),false)
	_text(tr("Foil").to_upper(),Vector2(253,31),15,PALE,bold)
	_text(str(coins),Vector2(252,64),30,Color.WHITE,readout)
	if star_max>0:
		canvas.draw_style_box(glass,Rect2(382,3,112,77))
		_text(tr("Evidence").to_upper(),Vector2(438,31),15,PALE,bold,true)
		var paper := Rect2(399,40,19,23)
		canvas.draw_circle(paper.get_center(),18,Color("46fff215"),true,-1,true)
		canvas.draw_rect(paper,AQUA)
		canvas.draw_rect(Rect2(402,43,13,11),INK)
		canvas.draw_circle(Vector2(409,48),3,AQUA)
		_text("%d/%d"%[stars,star_max],Vector2(426,63),24,AQUA,bold)


	var status := "Tim_%d    × %d"%[Home.save.get_value("profile","bans",0)+1,Home.accounts()]
	if Home.bypassing(): status = "DEBUG   ∞"
	var fill := -1.0
	if g.idx==3 and g.cp<2:
		status = "%d  /  %d"%[g.drive.hits,g.c.car_hits]
		fill = g.drive.clock/g.c.car_duration
	elif g.idx==4 and g.cp>0:
		status = "Bowles   %d / 3"%mini(3,g.phase+1)
		fill = g.vulnerability/float(g.c.rest_s)
	elif g.idx>=7:
		if g.idx==7:
			status = tr("Lens" if Game.touch_mode else "Lens · Q")
			fill = g.clarity
		else:
			status = tr("Reflect" if Game.touch_mode else "Reflect · L")
			fill = 1.-g.cooldown/g.cfg.reflector_cooldown_s
			if g.window>0: status = "◈"
			if g.idx==9 and g.cp==3:
				_text("Dr. Scales   %d/3    ♥ %d"%[g.phase+1,g.hp],Vector2(span.x*.5+23,77),22,GOLD,bold,true)
	elif g.p.reversed>0:
		status = tr("Reversed  %d s")%ceili(g.p.reversed)
		fill = g.p.reversed/g.c.router_s
	elif not g.lit.is_empty():
		fill = g.lit.left/g.c.flat_s
		status = "◉    %.1f s"%g.lit.left
	elif g.hidden: status = "◌   ✓"
	elif g.chain>0: fill = g.chain/g.c.chain_s
	var x := span.x-(265 if Game.touch_mode else 184)
	canvas.draw_style_box(glass,Rect2(x,3,179,54))
	_text(status,Vector2(x+89,36),21,GOLD if fill<0 else AQUA,bold,true)
	if fill>=0: canvas.draw_line(Vector2(x+10,49),Vector2(x+10+157*clampf(fill,0,1),49),AQUA,5)
	if g.chain>0:
		var at: Vector2 = (g.cam.unproject_position(g.p.position)-edge)/k
		for a in g.actors:
			if absf(a.v.position.x-g.p.position.x)<9 and a.k in ["router","agent","sheep","vacuum"]:
				canvas.draw_line(at,(g.cam.unproject_position(a.v.position+Vector3.UP)-edge)/k,HOT,3)
	# Permanent gold is separate from the foil counter for this run.
	var gold_x := 505.0 if star_max>0 else 382.0
	canvas.draw_style_box(glass,Rect2(gold_x,3,118,54))
	var mark := Vector2(gold_x+26,30)
	canvas.draw_circle(mark,16,Color("cd7524"),true,-1,true)
	canvas.draw_circle(mark,13,GOLD,true,-1,true)
	canvas.draw_circle(mark,8,Color("db8523"),true,-1,true)
	canvas.draw_circle(mark,4,INK,true,-1,true)
	_text(str(Home.gold()),Vector2(gold_x+76,38),22,GOLD,bold,true)
	if not g.exploration.hint.is_empty():
		var fs := 20
		var hint: String = g.exploration.hint
		var width := minf(span.x*.58,bold.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x+42)
		var at := Vector2(span.x*.5,122 if Game.touch_mode else span.y-59)
		if g.idx==9 and g.cp==3:
			at.y = span.y-44
			at.x -= 32
			fs = 16
			width = minf(343,bold.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x+24)
		canvas.draw_style_box(dialog,Rect2(at-Vector2(width*.5,25),Vector2(width,50)))
		if g.idx>=8 and g.aim_time>0:
			var start := at+Vector2(-width*.45,18)
			var extent := Vector2(width*.9,0)
			canvas.draw_line(start,start+extent,PALE,4.)
			canvas.draw_line(start,start+extent*g.aim_time,AQUA if g.aim_time>.7 else HOT,6.)
		_text(hint,at+Vector2(0,7),fs,GOLD,bold,true)
	if g.exploration.curtain>0:
		canvas.draw_rect(Rect2(-edge/k,canvas.size/k),Color(.035,.064,.11,g.exploration.curtain))
	if g.flash>0: canvas.draw_rect(Rect2(Vector2.ZERO,span),Color(Color.WHITE,g.flash))
	canvas.draw_set_transform(Vector2.ZERO)
