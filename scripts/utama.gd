extends Control
## Menu utama, persiapan permainan, dan setelan.

const BERKAS_SETELAN := "user://setelan.cfg"
const BOT := ["Mpok Minah", "Bang Jali", "Ucok", "Mbak Sri", "Koh Hendra", "Teh Neneng"]
var setelan := {"musik": true, "efek": true, "cepat": false}
var pilihan := {"jumlah": 4, "manusia": 1, "modal": 0, "tingkat": "normal", "menit": 60, "nama": ["", "", "", "", "", ""], "mode": "campur", "modal_wira": 10000000, "kerja": ["pns", "wira", "pns", "wira", "pns", "wira"]}
## id: [nama, kelompok, warna latar]
const PAPAN := {
	"jakarta": ["Jakarta", "kota", Color("b3372f")], "bandung": ["Bandung", "kota", Color("2f6d9e")],
	"banjar": ["Banjar Raya", "kota", Color("1f7f78")], "solo": ["Solo", "kota", Color("7a3f6b")],
	"sumatera": ["Sumatera", "pulau", Color("c4641c")], "jawa": ["Jawa", "pulau", Color("a93a34")],
	"kalimantan": ["Kalimantan", "pulau", Color("2b7f4a")], "sulawesi": ["Sulawesi", "pulau", Color("6d479c")],
	"balinusra": ["Bali–Nusra", "pulau", Color("b07a12")], "malukupapua": ["Maluku–Papua", "pulau", Color("23699b")],
	"nusantara": ["Nusantara", "nusantara", Color("146d5f")],
}
const MODE := {
	"pns": ["Sesama PNS", "Mutasi, pangkat, dan hukuman disiplin"],
	"wira": ["Sesama Wiraswasta", "Omzet ikut dadu, izinnya ikut sabar"],
	"campur": ["PNS vs Wiraswasta", "Gaji tetap lawan modal nekat"],
}
var _latar: Latar
var _hal := 0
var _terakhir := {"kota": "jakarta", "pulau": "jawa", "nusantara": "nusantara"}
var _layar: Control
var _main: Permainan

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var f := ConfigFile.new()
	if f.load(BERKAS_SETELAN) == OK:
		setelan.merge(f.get_value("a", "setelan", {}), true)
		pilihan.merge(f.get_value("a", "pilihan", {}), true)
	_latar = Latar.new()
	_latar.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_latar)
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
		elif _layar and _layar.name == "Persiapan" and _hal > 0: persiapan(_hal - 1)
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
	_latar.visible = nama_layar != "Main"
	var t := MarginContainer.new()
	t.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for s in ["left", "right"]: t.add_theme_constant_override("margin_" + s, 60)
	t.add_theme_constant_override("margin_top", 96)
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

# ------------------------------------------------------------------ komponen layar awal

static func _kaca(gelap := 0.26, sudut := 34) -> StyleBoxFlat:
	var b := Gaya.kotak(Color(0.02, 0.10, 0.09, gelap), sudut, 3, Color(1, 1, 1, 0.16), 0)
	return b

## Tombol berisi komponen lain. Terpilih = emas, selain itu kaca gelap.
func _ubin(terpilih: bool, tinggi: int, aksi: Callable, isi: Array, mendatar := false) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, tinggi)
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.focus_mode = FOCUS_NONE
	var gy := Gaya.kotak(Gaya.EMAS, 34, 6, Gaya.TINTA, 9) if terpilih else _kaca()
	for n in ["normal", "hover", "disabled"]: b.add_theme_stylebox_override(n, gy)
	var tekan: StyleBoxFlat = gy.duplicate()
	tekan.bg_color = gy.bg_color.lightened(0.15)
	b.add_theme_stylebox_override("pressed", tekan)
	var k: BoxContainer = HBoxContainer.new() if mendatar else VBoxContainer.new()
	k.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 18)
	k.alignment = BoxContainer.ALIGNMENT_CENTER
	k.add_theme_constant_override("separation", 22 if mendatar else 2)
	k.mouse_filter = MOUSE_FILTER_IGNORE
	for x in isi: k.add_child(x)
	b.add_child(k)
	b.pressed.connect(func():
		Suara.main("ketuk")
		aksi.call())
	return b

func _teks(t: String, uk: int, terpilih: bool, judul := true, tengah := true, pudar := false) -> Label:
	var w := Gaya.TINTA if terpilih else Gaya.KRIM
	return Gaya.label(t, uk, Color(w, 0.78) if pudar else w, Gaya.judul() if judul else Gaya.tebal(), tengah)

func _foto(n: String, u: Vector2) -> TextureRect:
	var t := Gaya.foto(n, u)
	t.size_flags_vertical = SIZE_EXPAND_FILL
	return t

func _pil(t: String, aksi: Callable, lebar := 0) -> Button:
	var b := _ubin(false, 84, aksi, [_teks(t, 34, false)])
	b.custom_minimum_size.x = lebar
	if lebar > 0: b.size_flags_horizontal = SIZE_SHRINK_END
	return b

func _tetapkan(kunci: String, nilai) -> void:
	pilihan[kunci] = nilai
	pilihan.manusia = clampi(pilihan.manusia, 1, pilihan.jumlah)
	persiapan(_hal)

## Deretan pilihan: [[nilai, judul, keterangan], ...]
func _pilih(k: Control, judul: String, opsi: Array, kunci: String, tinggi := 104) -> void:
	k.add_child(_teks(judul, 40, false, true, false))
	var d := Gaya.deret([], 16)
	for o in opsi:
		var ya: bool = pilihan[kunci] == o[0]
		var isi := [_teks(o[1], 38, ya)]
		if o.size() > 2: isi.append(_teks(o[2], 27, ya, false, true, true))
		d.add_child(_ubin(ya, tinggi, _tetapkan.bind(kunci, o[0]), isi))
	k.add_child(d)

func _ringkas_papan(id: String) -> Dictionary:
	var pt: Dictionary = Mesin.baca_json("res://data/peta/%s.json" % id)
	var t: Array = pt.petak.filter(func(q): return q.j == "tanah")
	return {"umr": int(pt.umr), "murah": t[0].nama, "mahal": t[-1].nama, "harga": int(t[-1].harga)}

# ------------------------------------------------------------------ menu

func menu() -> void:
	Suara.lagu("musik_menu")
	_latar.ke(Color("146d5f"))
	var k := _ganti("Menu")
	var musik := _teks("Musik nyala" if setelan.musik else "Musik mati", 34, false)
	var bm := _ubin(false, 84, func():
		ganti_setelan("musik")
		if setelan.musik: Suara.lagu("musik_menu")
		musik.text = "Musik nyala" if setelan.musik else "Musik mati", [musik])
	k.add_child(Gaya.deret([_ubin(false, 84, aturan, [_teks("Aturan main", 34, false)]), bm], 20))
	var logo := Control.new()
	logo.custom_minimum_size.y = 390
	logo.mouse_filter = MOUSE_FILTER_IGNORE
	k.add_child(logo)
	for x in [["PAPAN", 118, Gaya.KRIM, 50.0], ["PAMAN HAJI", 162, Gaya.EMAS, 166.0]]:
		var l := Gaya.label(x[0], x[1], x[2], Gaya.judul(), true)
		l.autowrap_mode = TextServer.AUTOWRAP_OFF
		l.add_theme_constant_override("outline_size", 40)
		l.add_theme_color_override("font_outline_color", Gaya.TINTA)
		l.add_theme_color_override("font_shadow_color", Gaya.TINTA)
		l.add_theme_constant_override("shadow_offset_y", 14)
		l.add_theme_constant_override("shadow_outline_size", 40)
		l.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
		l.grow_horizontal = GROW_DIRECTION_BOTH
		l.offset_left = 0
		l.offset_right = 0
		l.position.y = x[3]
		l.pivot_offset = Vector2(480, 90)
		l.rotation = -0.05
		logo.add_child(l)
	var pg := Control.new()
	pg.size_flags_vertical = SIZE_EXPAND_FILL
	pg.mouse_filter = MOUSE_FILTER_IGNORE
	k.add_child(pg)
	var pt := Gaya.foto("papan_nusantara", Vector2.ZERO)
	pt.set_anchors_and_offsets_preset(PRESET_TOP_WIDE)
	pt.offset_bottom = 420
	pt.offset_left = -40
	pt.offset_right = 40
	pg.add_child(pt)
	var f := Gaya.foto("paman_senyum", Vector2.ZERO)
	f.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	f.offset_top = 150
	f.offset_bottom = 60
	pg.add_child(f)
	var tw := f.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(f, "offset_top", 172.0, 1.5)
	tw.tween_property(f, "offset_top", 150.0, 1.5)
	var bw := PanelContainer.new()
	var gy := _kaca(0.62, 44)
	gy.set_content_margin_all(30)
	bw.add_theme_stylebox_override("panel", gy)
	k.add_child(bw)
	var kb := VBoxContainer.new()
	kb.add_theme_constant_override("separation", 24)
	bw.add_child(kb)
	var sm: Mesin = Permainan.baca_simpanan() if Permainan.ada_simpanan() else null
	if sm == null:
		Permainan.hapus_simpanan() # dari versi lama, papannya sudah beda
	else:
		var ket := VBoxContainer.new()
		ket.size_flags_horizontal = SIZE_EXPAND_FILL
		ket.alignment = BoxContainer.ALIGNMENT_CENTER
		ket.mouse_filter = MOUSE_FILTER_IGNORE
		ket.add_child(_teks("Lanjutkan permainan", 44, false, true, false))
		ket.add_child(_teks("%s, %d pemain, giliran ke-%d" % [PAPAN.get(sm.s.peta, ["Papan"])[0], sm.aktif().size(), sm.s.nomor], 31, false, false, false, true))
		kb.add_child(_ubin(false, 150, func(): _mainkan(sm), [Gaya.foto("papan_" + sm.s.peta, Vector2(150, 110)), ket], true))
	var b := Gaya.tombol("MAIN BARU", Gaya.EMAS, 60, 150)
	b.pressed.connect(persiapan)
	kb.add_child(b)
	kb.add_child(_teks("4 kota, 6 pulau, dan papan Nusantara", 30, false, false, true, true))
	_masuk(k)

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

# ------------------------------------------------------------------ persiapan, tiga langkah

func persiapan(hal := 0) -> void:
	var pindah: bool = _layar == null or _layar.name != "Persiapan" or hal != _hal
	_hal = hal
	if not PAPAN.has(pilihan.get("peta", "")): pilihan["peta"] = "jakarta"
	_terakhir[PAPAN[pilihan.peta][1]] = pilihan.peta
	_simpan()
	_latar.ke(PAPAN[pilihan.peta][2])
	var k := _ganti("Persiapan")
	var ttk := HBoxContainer.new()
	ttk.add_theme_constant_override("separation", 12)
	ttk.size_flags_horizontal = SIZE_SHRINK_END
	ttk.size_flags_vertical = SIZE_SHRINK_CENTER
	for i in 3:
		var p := Panel.new()
		p.custom_minimum_size = Vector2(76 if i == hal else 30, 22)
		p.add_theme_stylebox_override("panel", Gaya.kotak(Gaya.EMAS if i <= hal else Color(1, 1, 1, 0.25), 11, 0, Gaya.TINTA, 0))
		ttk.add_child(p)
	k.add_child(Gaya.deret([_teks(["Pilih papan", "Siapa yang main?", "Atur permainan"][hal], 72, false, true, false), ttk]))
	var g := ScrollContainer.new()
	g.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	g.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	g.size_flags_vertical = SIZE_EXPAND_FILL
	k.add_child(g)
	var isi := VBoxContainer.new()
	isi.size_flags_horizontal = SIZE_EXPAND_FILL
	isi.size_flags_vertical = SIZE_EXPAND_FILL
	isi.add_theme_constant_override("separation", 26)
	g.add_child(isi)
	[_hal_papan, _hal_pemain, _hal_aturan][hal].call(isi)
	var a := _ubin(false, 140, menu if hal == 0 else persiapan.bind(hal - 1), [_teks("Kembali", 42, false)])
	a.size_flags_stretch_ratio = 0.55
	var b := Gaya.tombol("MULAI!" if hal == 2 else "Lanjut", Gaya.EMAS, 58, 140)
	b.pressed.connect(mulai_baru if hal == 2 else persiapan.bind(hal + 1))
	k.add_child(Gaya.deret([a, b], 24))
	if pindah: _masuk(isi)

func _masuk(n: Control) -> void:
	n.modulate.a = 0.0
	n.create_tween().tween_property(n, "modulate:a", 1.0, 0.28)

func _hal_papan(isi: VBoxContainer) -> void:
	var id: String = pilihan.peta
	var kel: String = PAPAN[id][1]
	var tab := Gaya.deret([], 16)
	for x in [["kota", "Kota"], ["pulau", "Pulau"], ["nusantara", "Nusantara"]]:
		tab.add_child(_ubin(kel == x[0], 100, _tetapkan.bind("peta", _terakhir[x[0]]), [_teks(x[1], 40, kel == x[0])]))
	isi.add_child(tab)
	# papan terpilih, tampil besar
	var r := _ringkas_papan(id)
	var pn := PanelContainer.new()
	pn.add_theme_stylebox_override("panel", Gaya.kotak(PAPAN[id][2].lightened(0.16), 48, 7, Gaya.TINTA, 12))
	pn.size_flags_vertical = SIZE_EXPAND_FILL
	pn.custom_minimum_size.y = 660
	isi.add_child(pn)
	var h := VBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	pn.add_child(h)
	h.add_child(_foto("papan_" + id, Vector2(0, 330)))
	var j := _teks(PAPAN[id][0], 104, false)
	j.add_theme_constant_override("outline_size", 26)
	j.add_theme_color_override("font_outline_color", Gaya.TINTA)
	h.add_child(j)
	h.add_child(_teks("Dari %s sampai %s" % [r.murah, r.mahal], 38, false, false))
	var c := Gaya.deret([], 14)
	for x in [["Gaji awal", Gaya.jt(r.umr)], ["Termahal", Gaya.jt(r.harga)], ["Wilayah", "22"]]:
		var kp := PanelContainer.new()
		var gy := Gaya.kotak(Color(Gaya.TINTA, 0.34), 26, 0, Gaya.TINTA, 0)
		gy.set_content_margin_all(12)
		kp.add_theme_stylebox_override("panel", gy)
		kp.size_flags_horizontal = SIZE_EXPAND_FILL
		var kk := VBoxContainer.new()
		kk.add_theme_constant_override("separation", -4)
		kk.add_child(_teks(x[1], 46, false))
		kk.add_child(_teks(x[0], 27, false, false, true, true))
		kp.add_child(kk)
		c.add_child(kp)
	h.add_child(c)
	if kel == "nusantara":
		for m in MODE:
			var ya: bool = pilihan.mode == m
			var ket := VBoxContainer.new()
			ket.size_flags_horizontal = SIZE_EXPAND_FILL
			ket.alignment = BoxContainer.ALIGNMENT_CENTER
			ket.mouse_filter = MOUSE_FILTER_IGNORE
			ket.add_child(_teks(MODE[m][0], 44, ya, true, false))
			ket.add_child(_teks(MODE[m][1], 30, ya, false, false, true))
			isi.add_child(_ubin(ya, 142, _tetapkan.bind("mode", m), [Gaya.foto({"pns": "i_brankas", "wira": "i_koin", "campur": "i_berkah"}[m], Vector2(92, 92)), ket], true))
		return
	var gr := GridContainer.new()
	gr.columns = 4 if kel == "kota" else 3
	gr.add_theme_constant_override("h_separation", 16)
	gr.add_theme_constant_override("v_separation", 20)
	isi.add_child(gr)
	for x in PAPAN:
		if PAPAN[x][1] == kel:
			var ya: bool = x == id
			gr.add_child(_ubin(ya, 250 if kel == "kota" else 212, _tetapkan.bind("peta", x), [_foto("papan_" + x, Vector2(0, 100)), _teks(PAPAN[x][0], 34, ya)]))

func _hal_pemain(isi: VBoxContainer) -> void:
	_pilih(isi, "Jumlah pemain", range(2, 7).map(func(x): return [x, str(x)]), "jumlah")
	isi.add_child(_teks("Ketuk Bot untuk mengajak orang sungguhan", 32, false, false, false, true))
	var campur: bool = pilihan.peta == "nusantara" and pilihan.mode == "campur"
	for i in pilihan.jumlah:
		var orang: bool = i < pilihan.manusia
		var pn := PanelContainer.new()
		var gy := Gaya.kotak(Gaya.KRIM, 38, 6, Gaya.TINTA, 9) if orang else _kaca()
		gy.set_content_margin_all(18)
		pn.add_theme_stylebox_override("panel", gy)
		var bulat := PanelContainer.new()
		var gb := Gaya.kotak(Gaya.WARNA[i].lightened(0.25), 56, 5, Gaya.TINTA, 0)
		gb.set_content_margin_all(14)
		bulat.add_theme_stylebox_override("panel", gb)
		bulat.size_flags_vertical = SIZE_SHRINK_CENTER
		bulat.add_child(Gaya.foto("pion_%d" % i, Vector2(84, 84)))
		var brs := Gaya.deret([bulat], 20)
		pn.add_child(brs)
		if orang:
			var e := LineEdit.new()
			e.placeholder_text = "Nama pemain %d" % (i + 1)
			e.text = pilihan.nama[i]
			e.max_length = 12
			e.size_flags_horizontal = SIZE_EXPAND_FILL
			e.add_theme_font_override("font", Gaya.judul())
			e.add_theme_font_size_override("font_size", 46)
			e.add_theme_color_override("font_color", Gaya.TINTA)
			e.add_theme_color_override("font_placeholder_color", Color(Gaya.TINTA, 0.4))
			e.add_theme_color_override("caret_color", Gaya.TINTA)
			for st in ["normal", "focus"]: e.add_theme_stylebox_override(st, Gaya.kotak(Color.WHITE, 24, 4, Color(Gaya.TINTA, 0.25) if st == "normal" else Gaya.WARNA[i], 0))
			e.text_changed.connect(func(t: String):
				pilihan.nama[i] = t
				_simpan())
			brs.add_child(e)
			if campur:
				var kj := Gaya.tombol("PNS" if pilihan.kerja[i] == "pns" else "Usaha", Gaya.HIJAU2 if pilihan.kerja[i] == "pns" else Gaya.EMAS, 34, 96)
				kj.size_flags_horizontal = SIZE_SHRINK_END
				kj.custom_minimum_size.x = 170
				kj.pressed.connect(func():
					pilihan.kerja[i] = "wira" if pilihan.kerja[i] == "pns" else "pns"
					persiapan(_hal))
				brs.add_child(kj)
		else:
			brs.add_child(_teks("Dimainkan bot", 40, false, true, false, true))
		if i > 0:
			var tg := Gaya.tombol("Orang" if orang else "Bot", Gaya.KRIM2, 34, 96)
			tg.size_flags_horizontal = SIZE_SHRINK_END
			tg.size_flags_vertical = SIZE_SHRINK_CENTER
			tg.custom_minimum_size.x = 150
			tg.pressed.connect(_tetapkan.bind("manusia", i if orang else i + 1))
			brs.add_child(tg)
		isi.add_child(pn)
	if campur: isi.add_child(_teks("Ketuk PNS atau Usaha untuk ganti profesi. Bot mengisi yang kurang.", 32, false, false, false, true))
	if pilihan.jumlah < 5: _paman(isi, "senyum", "Makin ramai, makin cepat ada yang bangkrut!")

## Paman Haji menemani di sisa ruang bawah.
func _paman(isi: VBoxContainer, muka: String, kata: String) -> void:
	var d := Gaya.deret([], 10)
	d.size_flags_vertical = SIZE_EXPAND_FILL
	var f := _foto("paman_" + muka, Vector2(0, 260))
	f.size_flags_horizontal = SIZE_EXPAND_FILL
	f.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	d.add_child(f)
	var p := PanelContainer.new()
	var gy := Gaya.kotak(Color.WHITE, 36, 6, Gaya.TINTA, 9)
	gy.set_content_margin_all(32)
	p.add_theme_stylebox_override("panel", gy)
	p.size_flags_horizontal = SIZE_EXPAND_FILL
	p.size_flags_vertical = SIZE_SHRINK_CENTER
	p.add_child(Gaya.label(kata, 40, Gaya.TINTA, Gaya.isi(), true))
	d.add_child(p)
	isi.add_child(d)

func _hal_aturan(isi: VBoxContainer) -> void:
	var nusa: bool = pilihan.peta == "nusantara"
	var umr: int = _ringkas_papan(pilihan.peta).umr
	var ket := VBoxContainer.new()
	ket.size_flags_horizontal = SIZE_EXPAND_FILL
	ket.alignment = BoxContainer.ALIGNMENT_CENTER
	ket.add_child(_teks(PAPAN[pilihan.peta][0], 64, false, true, false))
	ket.add_child(_teks("%d orang, %d bot%s" % [pilihan.manusia, pilihan.jumlah - pilihan.manusia, ". " + MODE[pilihan.mode][0] if nusa else ""], 34, false, false, false))
	var pn := PanelContainer.new()
	var gy := Gaya.kotak(PAPAN[pilihan.peta][2].lightened(0.16), 44, 7, Gaya.TINTA, 12)
	gy.set_content_margin_all(26)
	pn.add_theme_stylebox_override("panel", gy)
	pn.add_child(Gaya.deret([Gaya.foto("papan_" + pilihan.peta, Vector2(300, 210)), ket], 28))
	isi.add_child(pn)
	if not nusa:
		_pilih(isi, "Modal awal dan gaji", [[0, Gaya.jt(umr), "Rata-rata UMP" if PAPAN[pilihan.peta][1] == "pulau" else "UMR setempat"], [10000000, "10 jt", "Langsung sultan"]], "modal", 140)
	else:
		if pilihan.mode != "wira":
			isi.add_child(_teks("Gaji PNS", 40, false, true, false))
			isi.add_child(_teks("Mulai Rp7.785.700: gaji pokok III/a ditambah tunjangan Rp5 juta. Naik tiap dua putaran.", 33, false, false, false, true))
		if pilihan.mode != "pns":
			_pilih(isi, "Modal wiraswasta", [[10000000, "10 jt", "Nekat"], [20000000, "20 jt", "Seimbang"], [30000000, "30 jt", "Nyaman"]], "modal_wira", 140)
	_pilih(isi, "Kesulitan kartu", [["santai", "Santai", "70% untung"], ["normal", "Normal", "55% untung"], ["kejam", "Kejam", "35% untung"]], "tingkat", 140)
	_pilih(isi, "Waktu bermain", [[30, "30", "menit"], [60, "60", "menit"], [90, "90", "menit"], [0, "Gabut", "bebas"]], "menit", 140)
	_paman(isi, "licik", "Sudah siap? Buku catatan Paman masih kosong, lho.")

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

## Latar layar awal: warna ikut papan, sinar berputar pelan, ikon melayang.
class Latar extends Control:
	const IKON := ["i_proyek", "i_brankas", "i_koin", "i_jalanan", "i_rumah", "pion_0", "pion_2", "pion_5", "i_berkah", "i_hotel"]
	var warna := Color("146d5f")
	var w := 0.0
	var _tw: Tween
	func _init() -> void: mouse_filter = MOUSE_FILTER_IGNORE
	func ke(c: Color) -> void:
		if _tw: _tw.kill()
		_tw = create_tween()
		_tw.tween_property(self, "warna", c, 0.35)
	func _process(d: float) -> void:
		if visible:
			w += d
			queue_redraw()
	func _draw() -> void:
		var atas := warna.lightened(0.06)
		var bawah := warna.darkened(0.62)
		draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]), PackedColorArray([atas, atas, bawah, bawah]))
		var c := Vector2(size.x / 2, size.y * 0.40)
		for a in range(0, 28, 2):
			var x := a * TAU / 28 + w * 0.03
			draw_polygon(PackedVector2Array([c, c + Vector2.from_angle(x) * 2200, c + Vector2.from_angle(x + TAU / 28) * 2200]), PackedColorArray([Color(1, 1, 1, 0.13), Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.0)]))
		for i in 10:
			var y := fposmod(size.y * (i * 0.37) - w * (14 + i % 3 * 6), size.y + 200) - 100
			var px := size.x * (0.06 + 0.88 * fposmod(i * 0.618, 1.0)) + sin(w * 0.5 + i) * 18
			draw_set_transform(Vector2(px, y), sin(w * 0.35 + i * 2.0) * 0.3)
			draw_texture_rect(Gaya.gambar(IKON[i]), Rect2(-48, -48, 96, 96), false, Color(1, 1, 1, 0.13))
		draw_set_transform(Vector2.ZERO)
