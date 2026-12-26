extends Control
## Menu utama, persiapan permainan, dan setelan.

const BERKAS_SETELAN := "user://setelan.cfg"
const BOT := ["Mpok Minah", "Bang Jali", "Ucok", "Mbak Sri", "Koh Hendra", "Teh Neneng"]
var setelan := {"musik": true, "efek": true, "cepat": false}
var pilihan := {"jumlah": 4, "manusia": 1, "modal": 0, "tingkat": "normal", "menit": 60, "nama": ["", "", "", "", "", ""], "mode": "campur", "modal_wira": 10000000, "kerja": ["pns", "wira", "pns", "wira", "pns", "wira"]}
var _layar: Control
var _main: Permainan

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var f := ConfigFile.new()
	if f.load(BERKAS_SETELAN) == OK:
		setelan.merge(f.get_value("a", "setelan", {}), true)
		pilihan.merge(f.get_value("a", "pilihan", {}), true)
	add_child(Suara.new())
	Suara.atur(setelan.musik, setelan.efek)
	menu()

func _simpan() -> void:
	var f := ConfigFile.new()
	f.set_value("a", "setelan", setelan)
	f.set_value("a", "pilihan", pilihan)
	f.save(BERKAS_SETELAN)

func ganti_setelan(k: String) -> void:
	setelan[k] = not setelan[k]
	Suara.atur(setelan.musik, setelan.efek)
	if _main: _main.laju = 0.4 if setelan.cepat else 1.0
	_simpan()

func _notification(w: int) -> void:
	if w == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _main: _main.tombol_kembali()
		elif _layar and _layar.name != "Menu": menu()
		else: get_tree().quit()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Gaya.HIJAU)

func _ganti(nama_layar: String) -> VBoxContainer:
	if _main:
		_main.berhenti = true
		_main.queue_free()
		_main = null
	if _layar:
		_layar.name = "lama"
		_layar.queue_free()
	_layar = Control.new()
	_layar.name = nama_layar
	_layar.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_layar)
	var sinar := Sinar.new()
	sinar.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	sinar.mouse_filter = MOUSE_FILTER_IGNORE
	_layar.add_child(sinar)
	var t := MarginContainer.new()
	t.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for s in ["left", "right"]: t.add_theme_constant_override("margin_" + s, 60)
	t.add_theme_constant_override("margin_top", 110)
	t.add_theme_constant_override("margin_bottom", 70)
	_layar.add_child(t)
	var k := VBoxContainer.new()
	k.add_theme_constant_override("separation", 28)
	t.add_child(k)
	return k

func _judul(k: Control, a: String, uk: int, w: Color) -> void:
	var l := Gaya.label(a, uk, w, Gaya.judul(), true)
	l.add_theme_constant_override("outline_size", 34)
	l.add_theme_color_override("font_outline_color", Gaya.TINTA)
	l.add_theme_constant_override("line_spacing", -22)
	k.add_child(l)

func menu() -> void:
	Suara.lagu("musik_menu")
	var k := _ganti("Menu")
	_judul(k, "PAPAN\nPAMAN HAJI", 176, Gaya.EMAS)
	k.add_child(Gaya.label("4 kota · 6 pulau · Nusantara", 46, Gaya.KRIM, Gaya.judul(), true))
	var f := Gaya.foto("paman_senyum", Vector2(0, 500))
	f.size_flags_vertical = SIZE_EXPAND_FILL
	k.add_child(f)
	if Permainan.ada_simpanan() and Permainan.baca_simpanan() == null:
		Permainan.hapus_simpanan() # dari versi lama, papannya sudah beda
	if Permainan.ada_simpanan():
		var l := Gaya.tombol("Lanjutkan permainan", Gaya.HIJAU2, 50, 140)
		l.pressed.connect(func():
			var m := Permainan.baca_simpanan()
			if m: _mainkan(m)
			else: persiapan())
		k.add_child(l)
	var b := Gaya.tombol("Main baru", Gaya.EMAS, 50, 140)
	b.pressed.connect(persiapan)
	k.add_child(b)
	var a := Gaya.tombol("Aturan", Gaya.KRIM, 40)
	a.pressed.connect(aturan)
	var s := Gaya.tombol("Musik: " + ("Nyala" if setelan.musik else "Mati"), Gaya.KRIM, 40)
	s.pressed.connect(func():
		ganti_setelan("musik")
		if setelan.musik: Suara.lagu("musik_menu")
		s.text = "Musik: " + ("Nyala" if setelan.musik else "Mati"))
	k.add_child(Gaya.deret([a, s]))

func aturan() -> void:
	var k := _ganti("Aturan")
	_judul(k, "Aturan", 100, Gaya.EMAS)
	var pn := Gaya.panel()
	pn.size_flags_vertical = SIZE_EXPAND_FILL
	pn.add_child(Aturan.isi(400))
	k.add_child(pn)
	var b := Gaya.tombol("Kembali", Gaya.EMAS)
	b.pressed.connect(menu)
	k.add_child(b)

func _pilih(k: Control, judul: String, opsi: Array, kunci: String, per_baris := 6) -> void:
	var kol := VBoxContainer.new()
	kol.add_theme_constant_override("separation", 10)
	kol.add_child(Gaya.label(judul, 36, Gaya.TINTA, Gaya.judul()))
	var d: Container
	for i in opsi.size():
		var o: Array = opsi[i]
		if i % per_baris == 0:
			d = Gaya.deret([], 12)
			kol.add_child(d)
		var b := Gaya.tombol(o[0], Gaya.EMAS if pilihan[kunci] == o[1] else Gaya.KRIM2, 32, 84)
		b.disabled = o.size() > 2
		(b.get_theme_stylebox("normal") as StyleBoxFlat).set_content_margin_all(6)
		(b.get_theme_stylebox("disabled") as StyleBoxFlat).set_content_margin_all(6)
		(b.get_theme_stylebox("hover") as StyleBoxFlat).set_content_margin_all(6)
		(b.get_theme_stylebox("pressed") as StyleBoxFlat).set_content_margin_all(6)
		b.pressed.connect(func():
			pilihan[kunci] = o[1]
			pilihan.manusia = clampi(pilihan.manusia, 0, pilihan.jumlah)
			persiapan())
		d.add_child(b)
	k.add_child(kol)

func persiapan() -> void:
	_simpan()
	var k := _ganti("Persiapan")
	_judul(k, "Main Baru", 96, Gaya.EMAS)
	var pn := Gaya.panel()
	pn.size_flags_vertical = SIZE_EXPAND_FILL
	k.add_child(pn)
	var g := ScrollContainer.new()
	g.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pn.add_child(g)
	var isi := VBoxContainer.new()
	isi.size_flags_horizontal = SIZE_EXPAND_FILL
	isi.add_theme_constant_override("separation", 26)
	g.add_child(isi)
	if not pilihan.get("peta", "") in ["jakarta", "bandung", "banjar", "solo", "sumatera", "jawa", "kalimantan", "sulawesi", "balinusra", "malukupapua", "nusantara"]: pilihan["peta"] = "jakarta"
	var umr: float = Mesin.baca_json("res://data/peta/%s.json" % pilihan.peta).umr
	_pilih(isi, "Papan kota", [["Jakarta", "jakarta"], ["Bandung", "bandung"], ["Banjar Raya", "banjar"], ["Solo", "solo"]], "peta")
	_pilih(isi, "Papan pulau", [["Sumatera", "sumatera"], ["Jawa", "jawa"], ["Kalimantan", "kalimantan"], ["Sulawesi", "sulawesi"], ["Bali–Nusra", "balinusra"], ["Maluku–Papua", "malukupapua"]], "peta", 3)
	_pilih(isi, "Papan Indonesia", [["Nusantara", "nusantara"]], "peta")
	var nusa: bool = pilihan.peta == "nusantara"
	if nusa:
		_pilih(isi, "Mode Nusantara", [["Sesama PNS", "pns"], ["Sesama Wiraswasta", "wira"], ["PNS vs Wiraswasta", "campur"]], "mode")
		if pilihan.mode != "wira":
			isi.add_child(Gaya.label("PNS: gaji awal Rp7.785.700 (gaji pokok III/a + tunjangan 5 juta), naik tiap dua putaran.", 28, Color("6b5a48"), Gaya.tebal()))
		if pilihan.mode != "pns":
			_pilih(isi, "Modal wiraswasta (omzet ikut dadu)", [["Rp10 juta", 10000000], ["Rp20 juta", 20000000], ["Rp30 juta", 30000000]], "modal_wira")
	_pilih(isi, "Jumlah pemain", range(2, 7).map(func(x): return [str(x), x]), "jumlah")
	_pilih(isi, "Pemain manusia (sisanya bot)", range(1, pilihan.jumlah + 1).map(func(x): return [str(x), x]), "manusia")
	for i in pilihan.manusia:
		var e := LineEdit.new()
		e.placeholder_text = "Nama pemain %d" % (i + 1)
		e.text = pilihan.nama[i]
		e.max_length = 12
		e.size_flags_horizontal = SIZE_EXPAND_FILL
		e.add_theme_font_override("font", Gaya.tebal())
		e.add_theme_font_size_override("font_size", 36)
		e.add_theme_color_override("font_color", Gaya.TINTA)
		e.add_theme_color_override("font_placeholder_color", Color(Gaya.TINTA, 0.45))
		e.add_theme_color_override("caret_color", Gaya.TINTA)
		for s in ["normal", "focus"]: e.add_theme_stylebox_override(s, Gaya.kotak(Color.WHITE, 18, 5, Gaya.WARNA[i], 0))
		e.text_changed.connect(func(t: String):
			pilihan.nama[i] = t
			_simpan())
		var brs := [Gaya.foto("pion_%d" % i, Vector2(80, 80)), e]
		if nusa and pilihan.mode == "campur":
			var kj := Gaya.tombol("PNS" if pilihan.kerja[i] == "pns" else "Wiraswasta", Gaya.HIJAU2 if pilihan.kerja[i] == "pns" else Gaya.EMAS, 32, 84)
			kj.pressed.connect(func():
				pilihan.kerja[i] = "wira" if pilihan.kerja[i] == "pns" else "pns"
				persiapan())
			brs.append(kj)
		isi.add_child(Gaya.deret(brs))
	if not nusa:
		var pulau: bool = pilihan.peta in ["sumatera", "jawa", "kalimantan", "sulawesi", "balinusra", "malukupapua"]
		_pilih(isi, "Modal awal dan gaji", [[("Rata-rata UMP " if pulau else "UMR ") + Gaya.jt(int(umr)), 0], ["Rp10 juta", 10000000]], "modal")
	_pilih(isi, "Kesulitan kartu", [["Santai", "santai"], ["Normal", "normal"], ["Kejam", "kejam"]], "tingkat")
	_pilih(isi, "Waktu bermain", [["30 mnt", 30], ["60 mnt", 60], ["90 mnt", 90], ["Gabut (bebas)", 0]], "menit")
	var a := Gaya.tombol("Kembali", Gaya.KRIM, 42, 120)
	a.pressed.connect(menu)
	var b := Gaya.tombol("Mulai!", Gaya.EMAS, 50, 120)
	b.pressed.connect(mulai_baru)
	k.add_child(Gaya.deret([a, b]))

func mulai_baru() -> void:
	_simpan()
	var pm := []
	var bot := BOT.duplicate()
	bot.shuffle()
	var bagi := {"pns": 0, "wira": 0}
	for i in pilihan.jumlah:
		var manusia: bool = i < pilihan.manusia
		var n: String = pilihan.nama[i].strip_edges() if manusia else bot[i]
		pm.append({"nama": n if n != "" else "Pemain %d" % (i + 1), "bot": not manusia, "pion": i})
		if pilihan.peta == "nusantara":
			var kj: String = pilihan.mode
			if kj == "campur": # bot mengisi profesi yang masih kurang
				kj = pilihan.kerja[i] if manusia else ("pns" if bagi.pns <= bagi.wira else "wira")
			bagi[kj] += 1
			pm[-1]["kerja"] = kj
	var m := Mesin.new()
	m.mulai({"peta": pilihan.peta, "pemain": pm, "modal": pilihan.modal, "tingkat": pilihan.tingkat, "menit": pilihan.menit, "modal_wira": pilihan.modal_wira})
	_mainkan(m)

func _mainkan(m: Mesin) -> void:
	_ganti("Main")
	_layar.queue_free()
	_layar = null
	_main = Permainan.new()
	_main.laju = 0.4 if setelan.cepat else 1.0
	add_child(_main)
	_main.keluar.connect(menu)
	_main.main_lagi.connect(mulai_baru)
	_main.mulai(m)

class Sinar extends Control:
	func _draw() -> void:
		var c := Vector2(size.x / 2, size.y * 0.42)
		for a in range(0, 32, 2):
			var x := a * TAU / 32
			draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(x) * 2600, c + Vector2.from_angle(x + TAU / 32) * 2600]), Color("125a53"))
