extends SceneTree
## Genera tutte le icone del gioco da tools/branding/icon_source.png
## (l'illustrazione 2048x2048: quadrato arrotondato su sfondo bianco).
## Uso, dalla cartella del progetto:
##   godot --headless --script res://tools/make_icons.gd
## File creati in assets/branding/:
##   icon.png             512 px, angoli trasparenti (icona del progetto, finestra, web)
##   icon_android.png     192 px, angoli trasparenti (icona Android classica)
##   icon_fg.png          432 px, primo piano dell'icona adattiva Android
##   icon_bg.png          432 px, sfondo dell'icona adattiva Android (cielo)
##   icon.ico             16-256 px, icona dell'exe Windows

const SOURCE := "res://tools/branding/icon_source.png"
const OUT := "res://assets/branding/"
## Quadrato arrotondato dentro l'immagine sorgente (misurato sul file).
const BOX := Rect2i(102, 102, 1844, 1844)
const RADIUS := 379.0
## Bordo "vetro" attorno all'illustrazione, tolto nella versione adattiva.
const RIM := 46
## Nell'icona adattiva Android si vede solo il 66% centrale (cerchio o
## "squircle" a seconda del telefono): l'illustrazione occupa l'80% del
## riquadro, così il cappello e la mano restano visibili.
const ADAPTIVE_ART := 0.8


func _initialize() -> void:
	var src := Image.load_from_file(ProjectSettings.globalize_path(SOURCE))
	src.convert(Image.FORMAT_RGBA8)
	var square := src.get_region(BOX)
	var rounded := _rounded(square)

	_save(_scaled(rounded, 512), "icon.png")
	_save(_scaled(rounded, 192), "icon_android.png")

	var inner := square.get_region(Rect2i(RIM, RIM, BOX.size.x - RIM * 2, BOX.size.y - RIM * 2))
	var sky := inner.get_pixel(inner.get_width() / 2, 8)
	var bg := Image.create(432, 432, false, Image.FORMAT_RGBA8)
	bg.fill(sky)
	_save(bg, "icon_bg.png")
	var art := _scaled(inner, int(432 * ADAPTIVE_ART))
	var fg := Image.create(432, 432, false, Image.FORMAT_RGBA8)
	fg.fill(Color(0, 0, 0, 0))
	var at := (432 - art.get_width()) / 2
	fg.blit_rect(art, Rect2i(Vector2i.ZERO, art.get_size()), Vector2i(at, at))
	_save(fg, "icon_fg.png")

	_save_ico(rounded, [16, 24, 32, 48, 64, 128, 256], "icon.ico")
	quit()


## Angoli trasparenti con bordo sfumato (antialias), 2 px più dentro del
## disegno per non lasciare l'alone bianco dello sfondo.
func _rounded(img: Image) -> Image:
	var out := img.duplicate() as Image
	var w := out.get_width()
	var h := out.get_height()
	var inset := 2.0
	var r := RADIUS - inset
	for y in h:
		for x in w:
			var px := float(x) + 0.5
			var py := float(y) + 0.5
			var cx := clampf(px, inset + r, w - inset - r)
			var cy := clampf(py, inset + r, h - inset - r)
			var d := Vector2(px - cx, py - cy).length() - r
			# Fuori dagli angoli conta anche il bordo dritto.
			d = maxf(d, maxf(inset - px, px - (w - inset)))
			d = maxf(d, maxf(inset - py, py - (h - inset)))
			var a := clampf(0.5 - d, 0.0, 1.0)
			if a < 1.0:
				var c := out.get_pixel(x, y)
				c.a *= a
				out.set_pixel(x, y, c)
	return out


func _scaled(img: Image, size: int) -> Image:
	var out := img.duplicate() as Image
	# Dimezzamenti successivi: più nitido di un solo ridimensionamento grande.
	while out.get_width() >= size * 2:
		out.resize(out.get_width() / 2, out.get_height() / 2, Image.INTERPOLATE_CUBIC)
	out.resize(size, size, Image.INTERPOLATE_LANCZOS)
	return out


func _save(img: Image, name: String) -> void:
	var err := img.save_png(OUT + name)
	print(name, "  ", "ok" if err == OK else "ERRORE %d" % err)


## File .ico con immagini PNG dentro (formato accettato da Windows Vista in poi).
func _save_ico(img: Image, sizes: Array, name: String) -> void:
	var pngs: Array[PackedByteArray] = []
	for s: int in sizes:
		pngs.append(_scaled(img, s).save_png_to_buffer())
	var f := FileAccess.open(OUT + name, FileAccess.WRITE)
	f.store_16(0)
	f.store_16(1)
	f.store_16(sizes.size())
	var offset := 6 + 16 * sizes.size()
	for i in sizes.size():
		var s: int = sizes[i]
		f.store_8(0 if s >= 256 else s)
		f.store_8(0 if s >= 256 else s)
		f.store_8(0)
		f.store_8(0)
		f.store_16(1)
		f.store_16(32)
		f.store_32(pngs[i].size())
		f.store_32(offset)
		offset += pngs[i].size()
	for data in pngs:
		f.store_buffer(data)
	f.close()
	print(name, "  ok")
