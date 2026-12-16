extends ColorRect
## Leave the right side of the scene visible for live quality comparisons.
const GOLD := Color("ffda78")
const AQUA := Color("70f8e6")
const WHITE := Color("f6faff")
const INK := Color("0d1934")
var sheet: PanelContainer
var resume: Button
var fullscreen: Button
var modes: Array[Button] = []
var status: Label

func frame(color: Color, edge: Color, radius: int) -> StyleBoxFlat:
	var f := StyleBoxFlat.new()
	f.bg_color = color
	f.border_color = edge
	f.set_border_width_all(1)
	f.set_corner_radius_all(radius)
	return f

func label_for(text_value: String, size: int, tint: Color) -> Label:
	var item := Label.new()
	item.text = text_value
	item.add_theme_font_size_override("font_size",size)
	item.add_theme_color_override("font_color",tint)
	return item

func button_for(text_value: String, callback: Callable, size := 22) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size.y = 54
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size",size)
	button.add_theme_color_override("font_color",WHITE)
	button.add_theme_color_override("font_pressed_color",INK)
	button.add_theme_color_override("font_hover_pressed_color",INK)
	button.add_theme_stylebox_override("normal",frame(Color("243b59"),Color("475d79"),13))
	button.add_theme_stylebox_override("hover",frame(Color("295572"),AQUA,13))
	button.add_theme_stylebox_override("pressed",frame(AQUA,AQUA,13))
	button.add_theme_stylebox_override("hover_pressed",frame(AQUA,WHITE,13))
	button.add_theme_stylebox_override("focus",frame(Color.TRANSPARENT,GOLD,13))
	button.pressed.connect(callback)
	return button

func build(controls) -> void:
	color = Color("040b190c")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sheet = PanelContainer.new()
	var bg := frame(Color("0c1935fa"),Color("64819a"),26)
	bg.shadow_color = Color("030e236e")
	bg.shadow_size = 8
	bg.content_margin_left = 22
	bg.content_margin_right = 22
	bg.content_margin_top = 18
	bg.content_margin_bottom = 22
	sheet.add_theme_stylebox_override("panel",bg)
	add_child(sheet)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation",10)
	sheet.add_child(col)
	col.add_child(label_for(tr("PAUSED"),32,GOLD))
	resume = button_for(tr("Resume"),controls._close_pause)
	resume.name = "Resume"
	resume.add_theme_stylebox_override("normal",frame(Color("136964"),AQUA,13))
	col.add_child(resume)
	col.add_child(label_for(tr("Graphics quality"),18,AQUA))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",6)
	col.add_child(row)
	var group := ButtonGroup.new()
	for i in Home.PROFILES.size():
		var button := button_for(tr(Home.PROFILES[i]),select_profile.bind(i),17)
		button.name = Home.PROFILES[i]
		button.toggle_mode = true
		button.button_group = group
		button.custom_minimum_size.y = 50
		row.add_child(button)
		modes.append(button)
	status = label_for("",16,Color("c0d7ea"))
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(status)
	col.add_child(button_for(tr("Restart level"),controls._restart))
	fullscreen = button_for("",controls._toggle_fullscreen)
	fullscreen.visible = not OS.has_feature("mobile")
	col.add_child(fullscreen)
	col.add_child(button_for(tr("Back to map"),controls._to_menu))
	resized.connect(arrange)
	visibility_changed.connect(refresh)
	arrange()

func arrange() -> void:
	var area := Rect2(Vector2.ZERO,size)
	if OS.has_feature("mobile"):
		var safe := Rect2(DisplayServer.get_display_safe_area())
		if safe.has_area(): area = area.intersection(get_screen_transform().affine_inverse()*safe)
	var dims := sheet.get_combined_minimum_size().max(Vector2(414,0))
	var factor := clampf(minf((area.size.y-32)/dims.y,(area.size.x-32)/dims.x),.25,1.0)
	sheet.size = dims
	sheet.scale = Vector2.ONE*factor
	sheet.position = area.position+Vector2(22,(area.size.y-dims.y*factor)*.5)

func refresh() -> void:
	if not is_visible_in_tree(): return
	update_status()
	arrange()
	resume.grab_focus()

func update_status() -> void:
	modes[Home.graphics_profile()].set_pressed_no_signal(true)
	status.text = tr("Shadows off · Simplified distant models") if Home.light_graphics() else tr("Shadows on · Detailed models")

func select_profile(index: int) -> void:
	Home.set_graphics(index)
	update_status()
