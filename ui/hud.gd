extends CanvasLayer
## Logica indipendente dal percorso. Il disegno viene aggiornato sugli eventi
## e durante le brevi animazioni, senza una seconda camera per il ritratto.
const HEART = preload("res://ui/flight/vital.svg")
const STAR = preload("res://ui/flight/prize.svg")
const EMPTY = preload("res://ui/flight/socket.svg")
const COIN = preload("res://ui/flight/loot.svg")
const PLATE = preload("res://ui/flight/panel.svg")
const CLOCK = preload("res://ui/flight/dial.svg")
const TIM = preload("res://ui/flight/tim.png")
const GOLD := Color("#ffda78")
const AQUA := Color("#61f6ea")
const HOT := Color("#ff656b")
const INK := Color("#0c142b")
const PALE := Color("#cdd9eb")

@onready var canvas: Control = $Overlay
@onready var note: Label = $Overlay/Message
var bold := FontVariation.new()
var readout := FontVariation.new()
var edge := Vector2.ZERO
var span := Vector2.ZERO
var k := 1.0
var hp := 3
var capacity := 3
var coins := 0
var coin_max := 0
var stars := 0
var star_max := 0
var seconds := 0
var budget := 0.0
var timed := false
var won := false
var pulse := {}
var tweens := {}
var toast_tween: Tween
var hint := 0.0
var bonus := 0
var dialog := StyleBoxFlat.new()

func _ready() -> void:
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = 0.85
	readout.base_font = ThemeDB.fallback_font
	readout.variation_embolden = 1.05
	readout.variation_transform = Transform2D(Vector2.RIGHT, Vector2(-0.09, 1), Vector2.ZERO)
	dialog.bg_color = Color("#0d1934ee")
	dialog.set_corner_radius_all(15)
	dialog.set_border_width_all(1)
	dialog.border_color = Color("#ffdd90c0")
	dialog.shadow_size = 5
	dialog.shadow_color = Color("#00061768")
	note.add_theme_stylebox_override("normal", dialog)
	note.add_theme_font_override("font", bold)
	note.hide()
	canvas.draw.connect(_render)
	canvas.resized.connect(_layout)
	Game.coins_changed.connect(_coins)
	Game.stars_changed.connect(_stars)
	Game.time_changed.connect(_clock)
	Game.health_changed.connect(_health)
	Game.time_added.connect(_time_bonus)
	Game.message.connect(_toast)
	Game.magnet_changed.connect(_magnet)
	Game.level_completed.connect(_complete)
	Game.touch_mode_changed.connect(_mode)
	_layout()
	_mode(Game.touch_mode)
	_health(Game.health, Game.max_health)
	_coins(Game.coins, Game.total_coins)
	_stars(Game.stars, Game.total_stars)
	_clock(Game.time_left)
	budget = 0.0

func _layout() -> void:
	var visible_rect := canvas.get_viewport_rect()
	if OS.has_feature("mobile"):
		var safe := Rect2(DisplayServer.get_display_safe_area())
		if safe.has_area():
			visible_rect = visible_rect.intersection(canvas.get_screen_transform().affine_inverse() * safe)
	k = clampf(minf(visible_rect.size.x / 1040.0, visible_rect.size.y / 648.0), 0.49, 1.45)
	edge = visible_rect.position + Vector2(22, 18) * k
	span = (visible_rect.size - Vector2(44, 36) * k) / k
	_layout_note()
	canvas.queue_redraw()

func _layout_note() -> void:
	var width := minf(632.0, span.x - 42.0)
	var fs := maxi(13, roundi(21 * k))
	note.add_theme_font_size_override("font_size", fs)
	for side in ["left","right"]:
		dialog.set("content_margin_" + side, 22*k)
	for side in ["top","bottom"]:
		dialog.set("content_margin_" + side, 9*k)
	var inline_width := span.x - 702.0
	var text_width := bold.get_string_size(note.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / k + 52.0
	var inline := text_width <= inline_width and not note.text.contains("\n")
	var w := minf(width, text_width)
	note.position = edge + Vector2((span.x-w)*0.5, 6 if inline else 89) * k
	note.size.x = w*k
	note.size.y = 0
	note.set_deferred("size", Vector2(w*k,0))
	note.pivot_offset = Vector2(w*k/2, 19*k)

func _mode(enabled: bool) -> void:
	hint = 0.0 if enabled else 1.0
	if not enabled:
		_animate("help", 0.6, 5.5)
	canvas.queue_redraw()

func _animate(id: String, duration: float, delay := 0.0) -> void:
	if tweens.has(id):
		tweens[id].kill()
	var tw := create_tween()
	tweens[id] = tw
	pulse[id] = 1.0
	canvas.queue_redraw()
	tw.tween_method(_fade.bind(id), 1.0, 0.0, duration).set_delay(delay)

func _fade(v: float, id: String) -> void:
	pulse[id] = v
	canvas.queue_redraw()

func _health(value: int, maximum: int) -> void:
	if hp != value:
		_animate("hurt" if value < hp else "heal", 0.37)
	hp = value
	capacity = maximum
	canvas.queue_redraw()

func _coins(value: int, maximum: int) -> void:
	if value > coins:
		_animate("coin", 0.3)
	coins = value
	coin_max = maximum
	canvas.queue_redraw()

func _stars(value: int, maximum: int) -> void:
	if value > stars:
		_animate("star", 0.45)
	stars = value
	star_max = maximum
	canvas.queue_redraw()

func _clock(left: float) -> void:
	timed = Game.timed
	if budget <= 0.0 and timed:
		budget = left
	seconds = maxi(0, ceili(left))
	if seconds <= 30 and timed:
		_animate("urgent",0.31)
	canvas.queue_redraw()

func _time_bonus(value: float) -> void:
	bonus = roundi(value)
	_animate("bonus",1.24)

func _magnet(value: float) -> void:
	_toast("Magnetismo spento" if value <= 0 else "Magnetismo %d%%" % roundi(value*100),1.2)

func _toast(text: String, duration: float) -> void:
	if won:
		return
	if toast_tween:
		toast_tween.kill()
	note.text = text
	_layout_note()
	note.show()
	note.modulate.a = 0.0
	note.scale = Vector2(.92,.92)
	toast_tween = create_tween()
	toast_tween.tween_property(note,"modulate:a",1.0,.13)
	toast_tween.parallel().tween_property(note,"scale",Vector2.ONE,.23).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	toast_tween.tween_interval(duration)
	toast_tween.tween_property(note,"modulate:a",0.0,.32)
	toast_tween.tween_callback(note.hide)

func _complete() -> void:
	won = true
	note.hide()
	$Touch.hide()
	_animate("finish",.46)

func _icon(texture: Texture2D, center: Vector2, d: float, tint := Color.WHITE) -> void:
	canvas.draw_texture_rect(texture,Rect2(center-Vector2.ONE*d*.5,Vector2.ONE*d),false,tint)

func _text(word: String, p: Vector2, fs: int, tint: Color, face: Font, center := false) -> float:
	var w := face.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	if center:
		p.x -= w * .5
	canvas.draw_string(face, p + Vector2(0,2), word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(INK,tint.a*.85))
	canvas.draw_string(face, p, word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, tint)
	return w

func _badge() -> void:
	var c := Vector2(43,43)
	var hit := float(pulse.get("hurt",0))
	c.x += 3*hit*sin(28*hit)
	canvas.draw_circle(c+Vector2(0,3),44,Color("#060c23ad"),true,-1,true)
	canvas.draw_circle(c,43,GOLD,true,-1,true)
	canvas.draw_circle(c,40,INK,true,-1,true)
	canvas.draw_circle(c,36,Color("#126078").lerp(Color("#b6234b"),hit),true,-1,true)
	var pts := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in 64:
		var v := Vector2.from_angle(TAU*i/64)
		pts.append(c+v*36)
		uv.append(Vector2(.5,.606)+v*.403)
	canvas.draw_polygon(pts,PackedColorArray([Color.WHITE]),uv,TIM)
	canvas.draw_arc(c,37,-2.94,-.46,36,Color("#fff6cc"),2,true)
	canvas.draw_arc(c,40,0.44,2.7,40,AQUA,2,true)

func _score() -> void:
	canvas.draw_texture_rect(PLATE,Rect2(0,0,340,86),false)
	_badge()
	var size := minf(34.0,105.0/maxi(1,capacity))
	for i in capacity:
		var filled := i < hp
		var grow := float(pulse.get("heal",0)) if filled and i==hp-1 else 0.0
		_icon(HEART,Vector2(94+(i+.5)*size,27),size*(.97+.16*grow),Color.WHITE if filled else Color(.27,.37,.45,.72))
	if star_max > 0:
		var step := minf(32.0,97.0/star_max)
		for i in star_max:
			var pop := sin(PI*float(pulse.get("star",0))) if i==stars-1 else 0.0
			_icon(STAR if i<stars else EMPTY,Vector2(214+step*(i+.5),27),step*(.94+.34*pop))
	else:
		_text("TIM", Vector2(260,34),18,PALE,bold,true)
	_icon(COIN,Vector2(94,64),30+6*sin(PI*float(pulse.get("coin",0))))
	var fs := 18 if coin_max>99 else 21
	var w := _text(str(coins),Vector2(112,71),fs,GOLD,readout)
	_text(" / "+str(coin_max),Vector2(112+w,70),fs-4,PALE,bold)

func _timer() -> void:
	var x := span.x - 160 - (70 if Game.touch_mode else 0)
	var tint := HOT if seconds <= 30 else AQUA
	canvas.draw_texture_rect(CLOCK,Rect2(x,0,160,60),false)
	var c := Vector2(x+34,27)
	canvas.draw_arc(c,13,0,TAU,40,tint,2.8,true)
	canvas.draw_line(c,c+Vector2(0,-8),Color.WHITE,2.5,true)
	canvas.draw_line(c,c+Vector2(6,3),Color.WHITE,2.5,true)
	canvas.draw_line(c+Vector2(-4,-17),c+Vector2(4,-17),tint,3,true)
	canvas.draw_circle(c,2,Color.WHITE)
	_text("%d:%02d" % [seconds/60,seconds%60],Vector2(x+100,37),30+int(3*float(pulse.get("urgent",0))),HOT if seconds<=30 else Color.WHITE,readout,true)
	var bar := Vector2(x+17,48)
	canvas.draw_line(bar,bar+Vector2(123,0),Color("#49627e"),3)
	canvas.draw_line(bar,bar+Vector2(123*clampf(seconds/maxf(budget,1),0,1),0),tint,3)
	var b := float(pulse.get("bonus",0))
	if b>0:
		_text("+%d s"%bonus, Vector2(x+92,100-21*b),24,Color(AQUA,minf(1,2*b)),bold,true)

func _render() -> void:
	canvas.draw_set_transform(edge,0,Vector2.ONE*k)
	_score()
	if timed:
		_timer()
	var opacity := hint*float(pulse.get("help",0))
	if opacity>0 and not won:
		var y := span.y-36
		var bar := StyleBoxFlat.new()
		bar.bg_color = Color(INK,opacity*.82)
		bar.set_corner_radius_all(15)
		canvas.draw_style_box(bar, Rect2(span.x/2-316,y,632,36))
		_text("WASD   Muovi     SPAZIO   Salta     SHIFT   Corri     Q/E   Camera     TAB   Menu",Vector2(span.x/2,y+24),15,Color(Color.WHITE,opacity),bold,true)
	if won:
		canvas.draw_rect(Rect2(-edge/k,canvas.size/k), Color("#050a20ab"))
		var center := span/2 + Vector2(0,42*float(pulse.get("finish",0)))
		canvas.draw_style_box(dialog,Rect2(center-Vector2(259,104),Vector2(518,208)))
		_text("LIVELLO COMPLETATO",center+Vector2(0,-44),35,GOLD,readout,true)
		_icon(COIN,center+Vector2(-113,4),38)
		_text("%d / %d"%[coins,coin_max],center+Vector2(-86,14),24,Color.WHITE,bold)
		for i in star_max:
			_icon(STAR if i<stars else EMPTY,center+Vector2(51+i*39,4),37)
		_text("Ritorno alla mappa…",center+Vector2(0,71),18,PALE,bold,true)
	canvas.draw_set_transform(Vector2.ZERO)

