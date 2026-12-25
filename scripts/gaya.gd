class_name Gaya
extends RefCounted
## Warna, huruf, dan pabrik komponen tampilan.

const TINTA := Color("2a1a12")
const KRIM := Color("fdf3dc")
const KRIM2 := Color("f0dfb8")
const HIJAU := Color("0e4a45")
const HIJAU2 := Color("148371")
const MERAH := Color("d93636")
const EMAS := Color("f2b632")
const ABU := Color("8d8576")
const WARNA := [Color("e0453a"), Color("2f6fd0"), Color("2f9e57"), Color("8e4ec6"), Color("e8842a"), Color("d6438f")]
const PION := ["Bajaj", "Helm Ojol", "Es Kopi", "Sandal Jepit", "Gerobak Bakso", "Kucing Oren"]

static var _judul: Font
static var _isi: Font
static var _tebal: Font
static var _gambar := {}

static func judul() -> Font:
	if _judul == null:
		_judul = load("res://aset/huruf/LilitaOne-Regular.ttf")
	return _judul

static func isi() -> Font:
	if _isi == null:
		_isi = _tebalan(650)
	return _isi

static func tebal() -> Font:
	if _tebal == null:
		_tebal = _tebalan(900)
	return _tebal

static func _tebalan(w: int) -> Font:
	var v := FontVariation.new()
	v.base_font = load("res://aset/huruf/Nunito.ttf")
	v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): w}
	return v

static func gambar(n: String) -> Texture2D:
	if not _gambar.has(n):
		_gambar[n] = load("res://aset/gambar/%s.png" % n)
	return _gambar[n]

static func jt(n: int) -> String:
	var a := absi(n)
	var o := ""
	if a >= 1000000000:
		o = _des(a / 1e9) + " M"
	elif a >= 1000000:
		o = _des(a / 1e6) + " jt"
	elif a >= 1000:
		o = str(a / 1000) + " rb"
	else:
		o = str(a)
	return ("-" if n < 0 else "") + o

static func _des(x: float) -> String:
	var t := "%.2f" % x if x < 100 else "%.1f" % x
	t = t.rstrip("0").rstrip(".")
	return t.replace(".", ",")

static func kotak(warna: Color, sudut := 24, garis := 6, tinta := TINTA, bayang := 8) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = warna
	b.set_corner_radius_all(sudut)
	b.set_border_width_all(garis)
	b.border_color = tinta
	b.anti_aliasing_size = 1.2
	if bayang > 0:
		b.shadow_color = Color(tinta, 0.9)
		b.shadow_size = 1
		b.shadow_offset = Vector2(0, bayang)
	b.content_margin_left = 24
	b.content_margin_right = 24
	b.content_margin_top = 14
	b.content_margin_bottom = 14
	return b

static func tombol(teks: String, warna := EMAS, ukuran := 38, tinggi := 104) -> Button:
	var t := Button.new()
	t.text = teks
	t.custom_minimum_size = Vector2(0, tinggi)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.focus_mode = Control.FOCUS_NONE
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.add_theme_font_override("font", judul())
	t.add_theme_font_size_override("font_size", ukuran)
	var terang := warna.get_luminance() > 0.42
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.add_theme_color_override(k, TINTA if terang else KRIM)
	t.add_theme_color_override("font_disabled_color", Color(TINTA, 0.45))
	t.add_theme_stylebox_override("normal", kotak(warna))
	t.add_theme_stylebox_override("hover", kotak(warna))
	var tekan := kotak(warna.darkened(0.12), 24, 6, TINTA, 2)
	tekan.expand_margin_top = -5
	tekan.expand_margin_bottom = 5
	t.add_theme_stylebox_override("pressed", tekan)
	t.add_theme_stylebox_override("disabled", kotak(Color("d8cdb4"), 24, 6, Color(TINTA, 0.45), 0))
	t.pressed.connect(func(): Suara.main("ketuk"))
	return t

static func label(teks: String, ukuran := 34, warna := TINTA, huruf: Font = null, tengah := false) -> Label:
	var l := Label.new()
	l.text = teks
	l.add_theme_font_override("font", huruf if huruf else isi())
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if tengah:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

static func baris(kiri: String, kanan: String, ukuran := 32, warna := TINTA) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(label(kiri, ukuran, warna))
	var r := label(kanan, ukuran, warna, tebal())
	r.size_flags_horizontal = Control.SIZE_SHRINK_END
	r.autowrap_mode = TextServer.AUTOWRAP_OFF
	h.add_child(r)
	return h

static func foto(n: String, u: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = gambar(n)
	t.custom_minimum_size = u
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

static func deret(anak: Array, jarak := 18) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", jarak)
	h.mouse_filter = Control.MOUSE_FILTER_PASS
	for a in anak:
		h.add_child(a)
	return h

static func panel(warna := KRIM, sudut := 24, garis := 6, bayang := 8) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", kotak(warna, sudut, garis, TINTA, bayang))
	return p
