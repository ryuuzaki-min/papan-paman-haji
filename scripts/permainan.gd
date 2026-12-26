class_name Permainan
extends Control
## Layar permainan: memutar kejadian mesin, menampilkan pertanyaan, menjalankan bot.

signal keluar
signal main_lagi
signal dijawab(a: Dictionary)

const SIMPANAN := "user://simpanan.dat"

var m: Mesin
var papan: Papan
var dadu: Dadu
var laju := 1.0 # 1 normal, 0.45 cepat
var berhenti := false
var jeda := false
var _kotak_pemain: GridContainer
var _ubin := []
var _paman: TextureRect
var _balon: Label
var _brankas: Label
var _aksi: VBoxContainer
var _atas: Label
var _waktu: Label
var _lapis: Control # dialog keputusan
var _info: Control # dialog info/kelola di atasnya
var _roti: Label
var _buka_kelola := false
var _hud_tengah: VBoxContainer

func mulai(mesin: Mesin) -> void:
	m = mesin
	_bangun_layar()
	await get_tree().process_frame
	await get_tree().process_frame
	_atur_letak()
	papan.siapkan(m)
	segarkan()
	Suara.lagu("musik_" + m.s.peta)
	_putaran()

static func ada_simpanan() -> bool:
	return FileAccess.file_exists(SIMPANAN)

static func baca_simpanan() -> Mesin:
	var f := FileAccess.open(SIMPANAN, FileAccess.READ)
	if f == null: return null
	var d = f.get_var()
	if not d is Dictionary or d.get("versi", 0) != 2: return null # simpanan 1.0 memakai papan lama
	var x := Mesin.new()
	x.muat(d)
	return x

static func hapus_simpanan() -> void:
	if ada_simpanan(): DirAccess.remove_absolute(SIMPANAN)

func _simpan() -> void:
	var f := FileAccess.open(SIMPANAN, FileAccess.WRITE)
	if f: f.store_var(m.simpan())

# ------------------------------------------------------------------ tata letak

func _bangun_layar() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var bar := Gaya.deret([], 16)
	bar.name = "Atas"
	add_child(bar)
	_atas = Gaya.label("", 44, Gaya.KRIM, Gaya.judul())
	_atas.autowrap_mode = TextServer.AUTOWRAP_OFF
	_atas.clip_text = true
	bar.add_child(_atas)
	_waktu = Gaya.label("", 34, Gaya.EMAS, Gaya.tebal())
	_waktu.size_flags_horizontal = SIZE_SHRINK_END
	_waktu.autowrap_mode = TextServer.AUTOWRAP_OFF
	bar.add_child(_waktu)
	var menu := Gaya.tombol("Menu", Gaya.KRIM, 34, 82)
	menu.size_flags_horizontal = SIZE_SHRINK_END
	menu.size_flags_vertical = SIZE_SHRINK_CENTER
	menu.custom_minimum_size.x = 150
	menu.pressed.connect(buka_menu)
	bar.add_child(menu)
	papan = Papan.new()
	add_child(papan)
	papan.ditekan.connect(info_petak)
	_hud_tengah = VBoxContainer.new()
	_hud_tengah.mouse_filter = MOUSE_FILTER_IGNORE
	_hud_tengah.add_theme_constant_override("separation", 18)
	add_child(_hud_tengah)
	_kotak_pemain = GridContainer.new()
	_kotak_pemain.columns = 2
	_kotak_pemain.add_theme_constant_override("h_separation", 14)
	_kotak_pemain.add_theme_constant_override("v_separation", 18)
	_hud_tengah.add_child(_kotak_pemain)
	for p in m.s.pemain.size(): _ubin.append(_buat_ubin(p))
	var ruang := Hiasan.new()
	ruang.size_flags_vertical = SIZE_EXPAND_FILL
	ruang.mouse_filter = MOUSE_FILTER_IGNORE
	ruang.clip_contents = true
	_hud_tengah.add_child(ruang)
	var tengah := Gaya.deret([], 6)
	_paman = Gaya.foto("paman_senyum", Vector2(270, 360))
	tengah.add_child(_paman)
	var gelembung := Gaya.panel(Color("fffdf6"), 30, 6, 8)
	gelembung.size_flags_horizontal = SIZE_EXPAND_FILL
	gelembung.size_flags_vertical = SIZE_SHRINK_CENTER
	gelembung.custom_minimum_size.y = 200
	gelembung.mouse_filter = MOUSE_FILTER_IGNORE
	_balon = Gaya.label("Ayo mulai! Paman yang pegang catatannya.", 33, Gaya.TINTA, Gaya.isi(), true)
	_balon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	gelembung.add_child(_balon)
	tengah.add_child(gelembung)
	_hud_tengah.add_child(tengah)
	var bawah := Gaya.deret([], 10)
	dadu = Dadu.new()
	bawah.add_child(dadu)
	var br := Gaya.panel(Color("bfd9e2"), 20, 5, 6)
	br.size_flags_horizontal = SIZE_EXPAND_FILL
	br.size_flags_vertical = SIZE_SHRINK_CENTER
	br.mouse_filter = MOUSE_FILTER_IGNORE
	_brankas = Gaya.label("", 36, Gaya.TINTA, Gaya.judul())
	_brankas.autowrap_mode = TextServer.AUTOWRAP_OFF
	var kol := VBoxContainer.new()
	kol.add_theme_constant_override("separation", -4)
	kol.size_flags_horizontal = SIZE_EXPAND_FILL
	kol.add_child(Gaya.label("Isi Brankas Paman", 25, Gaya.TINTA, Gaya.tebal()))
	kol.add_child(_brankas)
	br.add_child(Gaya.deret([Gaya.foto("i_brankas", Vector2(72, 72)), kol], 12))
	bawah.add_child(br)
	_hud_tengah.add_child(bawah)
	_aksi = VBoxContainer.new()
	_aksi.add_theme_constant_override("separation", 16)
	_aksi.custom_minimum_size.y = 262
	_aksi.alignment = BoxContainer.ALIGNMENT_END
	_aksi.mouse_filter = MOUSE_FILTER_IGNORE
	_hud_tengah.add_child(_aksi)
	_roti = Gaya.label("", 34, Gaya.KRIM, Gaya.tebal(), true)
	_roti.add_theme_stylebox_override("normal", Gaya.kotak(Gaya.TINTA, 30, 0, Gaya.TINTA, 0))
	_roti.z_index = 50
	_roti.modulate.a = 0
	add_child(_roti)

func _notification(w: int) -> void:
	if w == NOTIFICATION_RESIZED and papan: _atur_letak()

func aman_atas() -> float:
	if OS.get_name() != "Android": return 0.0
	var layar := DisplayServer.window_get_size()
	return DisplayServer.get_display_safe_area().position.y * size.x / maxf(layar.x, 1)

func _atur_letak() -> void:
	var a := aman_atas() + 12
	var bar: Control = get_node("Atas")
	bar.position = Vector2(24, a)
	bar.size = Vector2(size.x - 48, 96)
	papan.position = Vector2(12, a + 112)
	papan.size = Vector2(size.x - 24, size.y - a - 112 - 24)
	if papan.m: papan.siapkan(m)
	var t := papan.tengah()
	_hud_tengah.position = papan.position + t.position
	_hud_tengah.size = t.size
	_roti.size = Vector2(size.x - 200, 0)
	_roti.position = Vector2(100, a + 130)

func _buat_ubin(p: int) -> Dictionary:
	var q: Dictionary = m.s.pemain[p]
	var pn := Gaya.panel(Gaya.KRIM, 20, 6, 6)
	pn.size_flags_horizontal = SIZE_EXPAND_FILL
	pn.mouse_filter = MOUSE_FILTER_STOP
	var sb: StyleBoxFlat = pn.get_theme_stylebox("panel")
	sb.set_content_margin_all(12)
	pn.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed: info_pemain(p))
	var kol := VBoxContainer.new()
	kol.add_theme_constant_override("separation", -2)
	kol.size_flags_horizontal = SIZE_EXPAND_FILL
	kol.mouse_filter = MOUSE_FILTER_IGNORE
	var nm := Gaya.label(q.nama, 28, Gaya.TINTA, Gaya.tebal())
	nm.autowrap_mode = TextServer.AUTOWRAP_OFF
	nm.clip_text = true
	var ua := Gaya.label("", 38, Gaya.TINTA, Gaya.judul())
	ua.autowrap_mode = TextServer.AUTOWRAP_OFF
	var st := Gaya.label("", 23, Color("6b5a48"), Gaya.tebal())
	st.autowrap_mode = TextServer.AUTOWRAP_OFF
	st.clip_text = true
	for x in [nm, ua, st]: kol.add_child(x)
	var d := Gaya.deret([Gaya.foto("pion_%d" % q.pion, Vector2(74, 74)), kol], 10)
	d.mouse_filter = MOUSE_FILTER_IGNORE
	pn.add_child(d)
	_kotak_pemain.add_child(pn)
	return {"panel": pn, "gaya": sb, "nama": nm, "uang": ua, "status": st, "tampil": q.uang}

func segarkan() -> void:
	for p in _ubin.size():
		var u: Dictionary = _ubin[p]
		var q: Dictionary = m.s.pemain[p]
		var w: Color = Gaya.WARNA[q.pion]
		u.nama.text = q.nama + (" (bot)" if q.bot else "")
		u.gaya.border_color = w if not q.bangkrut else Gaya.ABU
		u.gaya.bg_color = Gaya.KRIM.lerp(w, 0.38 if p == m.s.giliran and not q.bangkrut else 0.08)
		u.panel.modulate = Color(1, 1, 1, 0.55) if q.bangkrut else Color.WHITE
		if u.tampil != q.uang and not q.bangkrut:
			var awal: int = u.tampil
			var l: Label = u.uang
			var akhir: int = q.uang
			create_tween().tween_method(func(x: float): l.text = Gaya.jt(int(lerpf(awal, akhir, x))), 0.0, 1.0, 0.5)
			u.tampil = q.uang
		else:
			u.uang.text = Gaya.jt(q.uang)
		if q.bangkrut:
			u.uang.text = "BANGKRUT"
			u.status.text = "Jadi penonton"
		else:
			var utang := m.total_utang(p)
			u.status.text = "Dipenjara" if q.penjara > 0 else (("Usaha tutup" if m.kerja(p) == "wira" else "Kena PHK") if q.phk else ("Utang " + Gaya.jt(utang) if utang > 0 else {"pns": "PNS ", "wira": "Omzet "}.get(m.kerja(p), "Gaji ") + Gaya.jt(q.gaji)))
			u.status.add_theme_color_override("font_color", Gaya.MERAH if utang > 0 or q.phk or q.penjara > 0 else Color("6b5a48"))
	_brankas.text = Gaya.jt(m.s.brankas)
	var g: Dictionary = m.s.pemain[m.s.giliran]
	_atas.text = "Giliran " + g.nama
	papan.aktif = m.s.giliran

func _process(d: float) -> void:
	if m == null or berhenti: return
	if _hud_tengah and papan.m: # label yang membungkus teks sempat membuatnya lebih tinggi dari papan
		_hud_tengah.size = papan.tengah().size
	if jeda: return
	if not m.s.selesai: m.s.waktu += minf(d, 0.25)
	if m.s.menit > 0:
		var sisa := maxi(0, int(m.s.menit * 60 - m.s.waktu))
		_waktu.text = "%d:%02d" % [sisa / 60, sisa % 60]
	else:
		_waktu.text = "Mode Gabut"

func bicara(teks: String, muka := "senyum") -> void:
	_balon.text = teks
	_paman.texture = Gaya.gambar("paman_" + muka)
	_paman.pivot_offset = _paman.size / 2
	var tw := create_tween()
	tw.tween_property(_paman, "scale", Vector2(1.05, 0.96), 0.08)
	tw.tween_property(_paman, "scale", Vector2.ONE, 0.16)

func roti(teks: String) -> void:
	_roti.text = teks
	_roti.size.y = 0
	move_child(_roti, -1)
	var tw := create_tween()
	tw.tween_property(_roti, "modulate:a", 1.0, 0.12)
	tw.tween_interval(1.9)
	tw.tween_property(_roti, "modulate:a", 0.0, 0.3)

func tunggu(d: float) -> void:
	await get_tree().create_timer(maxf(d * laju, 0.02), false).timeout
	while jeda and not berhenti:
		await get_tree().process_frame

func _melayang(p: int, n: int) -> void:
	var u: Control = _ubin[p].panel
	var l := Gaya.label(("+" if n > 0 else "") + Gaya.jt(n), 50, Color("2f9e57") if n > 0 else Gaya.MERAH, Gaya.judul(), true)
	l.add_theme_constant_override("outline_size", 14)
	l.add_theme_color_override("font_outline_color", Color.WHITE)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	add_child(l)
	l.size = Vector2(u.size.x, 60)
	l.position = u.global_position - global_position + Vector2(0, 50)
	var tw := create_tween()
	tw.tween_property(l, "position:y", l.position.y - 80, 1.0 * maxf(laju, 0.6)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.35).set_delay(0.65 * maxf(laju, 0.6))
	tw.tween_callback(l.queue_free)

# ------------------------------------------------------------------ putaran utama

func _putaran() -> void:
	while not berhenti:
		while m.ev.size() > 0 and not berhenti:
			await _mainkan(m.ev.pop_front())
		if berhenti: return
		segarkan()
		papan.rapikan(laju)
		if m.s.selesai:
			hapus_simpanan()
			_hasil()
			return
		while jeda and not berhenti:
			await get_tree().process_frame
		if berhenti: return
		if m.s.selesai: continue
		_simpan()
		var t := m.tunda()
		if m.s.pemain[t.p].bot:
			await _bot(t)
			continue
		_tutup_info()
		var a: Dictionary = await _minta(t)
		if berhenti: return
		var salah := ""
		if a.has("ulang"):
			continue
		if a.has("kelola"):
			salah = m.kelola(a.kelola)
			_buka_kelola = salah == "" and a.kelola.a in ["gadai", "tebus", "bangun", "lunasi"]
		else:
			salah = m.jawab(a)
		if salah != "":
			roti(salah)
		_tutup_lapis()

func _bot(t: Dictionary) -> void:
	_kosongkan_aksi()
	match t.j:
		"kartu":
			_lembar_kartu(t, false)
			await tunggu(2.3)
		"roda", "berkah":
			await _putar_roda(t.p, t.j == "berkah")
			_tutup_lapis()
			return
		"lelang":
			_lembar_lelang(t, false)
			await tunggu(0.55)
		"beli", "akhir", "lempar", "liburan", "penjara", "phk":
			await tunggu(0.4)
		_:
			await tunggu(0.12)
	if berhenti or m.s.selesai: return
	Bot.langkah(m)
	if m.tunda().get("j", "") != "lelang": _tutup_lapis()

func _mainkan(e: Dictionary) -> void:
	if e.has("p") and e.p >= 0 and e.e not in ["kartu"]:
		pass
	match e.e:
		"giliran":
			segarkan()
			papan.sorot = -1
			bicara("Giliran %s." % m.nama(e.p))
			await tunggu(0.35)
		"dadu":
			await dadu.lempar(e.d, laju)
			if e.d[0] == e.d[1] and not e.has("omzet"): bicara("Dadu kembar! %s" % (("Buka lagi!" if m.kerja(e.p) == "wira" else "Diterima kerja!") if e.has("lamar") else "Mantap."), "kaget")
			await tunggu(0.25)
		"jalan":
			await papan.jalan(e.p, e.dari, e.n, laju if e.n <= 12 else laju * 0.45)
		"mendarat":
			papan.sorot = e.i
			await tunggu(0.2)
		"start":
			Suara.main("untung", -8.0)
		"gaji", "dapat":
			segarkan()
			_melayang(e.p, e.n)
			bicara(e.teks)
			Suara.main("koin")
			await tunggu(0.8)
		"bayar":
			segarkan()
			_melayang(e.p, -e.n)
			if e.ke >= 0: _melayang(e.ke, e.n)
			bicara(e.teks, "licik" if e.ke < 0 else "senyum")
			Suara.main("bayar")
			await tunggu(0.9)
		"pinjam":
			segarkan()
			_melayang(e.p, e.n)
			bicara(e.teks, "licik")
			Suara.main("koin")
			await tunggu(1.0)
		"beli", "jual", "tebus", "gadai", "lunas":
			segarkan()
			bicara(e.teks)
			Suara.main("beli")
			await tunggu(0.8)
		"bangunan":
			segarkan()
			bicara(e.teks)
			Suara.main("bangun")
			await tunggu(0.6)
		"penjara", "sita", "phk", "telat", "galbay", "ngebut", "disiplin":
			segarkan()
			if e.e == "penjara": papan.rapikan(laju)
			bicara(e.teks, "sedih" if e.e == "phk" else "kaget")
			Suara.main("penjara" if e.e == "penjara" else "sial")
			await tunggu(1.3)
		"naik", "berkala":
			segarkan()
			bicara(e.teks, "kaget")
			Suara.main("jingle_naik", -9.0)
			await tunggu(2.0)
		"mutasi":
			bicara(e.teks, "licik")
			Suara.main("jingle_berangkat", -9.0)
			await tunggu(1.5)
		"bangkrut":
			segarkan()
			bicara(e.teks + " Paman ikut sedih, tapi asetnya tetap dicatat.", "sedih")
			Suara.main("bangkrut")
			await tunggu(2.2)
		"tawar":
			Suara.main("langkah")
		_:
			if e.has("teks"):
				bicara(e.teks)
				await tunggu(0.8)

# ------------------------------------------------------------------ dialog dasar

func _tutup_lapis() -> void:
	if _lapis:
		_lapis.queue_free()
		_lapis = null

func _tutup_info() -> void:
	if _info:
		_info.queue_free()
		_info = null

func _kosongkan_aksi() -> void:
	for c in _aksi.get_children():
		_aksi.remove_child(c)
		c.queue_free()

## Membuat lembar dialog. Mengembalikan kolom isi.
func _lembar(judul: String, warna := Gaya.HIJAU2, muka := "", info := false) -> VBoxContainer:
	var l := ColorRect.new()
	l.color = Color(0.06, 0.05, 0.04, 0.62)
	l.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	l.z_index = 20 if info else 10
	add_child(l)
	if info:
		_tutup_info()
		_info = l
	else:
		_tutup_lapis()
		_info_ke_atas()
		_lapis = l
	var pusat := CenterContainer.new()
	pusat.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	pusat.mouse_filter = MOUSE_FILTER_IGNORE
	l.add_child(pusat)
	var tumpuk := VBoxContainer.new()
	tumpuk.add_theme_constant_override("separation", -26)
	pusat.add_child(tumpuk)
	if muka != "":
		var f := Gaya.foto("paman_" + muka, Vector2(250, 333))
		f.size_flags_horizontal = SIZE_SHRINK_CENTER
		tumpuk.add_child(f)
	var pn := Gaya.panel(Gaya.KRIM, 38, 8, 12)
	pn.custom_minimum_size.x = 960
	var sb: StyleBoxFlat = pn.get_theme_stylebox("panel")
	sb.set_content_margin_all(8)
	sb.content_margin_bottom = 34
	tumpuk.add_child(pn)
	var kol := VBoxContainer.new()
	kol.add_theme_constant_override("separation", 0)
	pn.add_child(kol)
	var kepala := Gaya.label(judul, 52, Gaya.TINTA if warna.get_luminance() > 0.42 else Gaya.KRIM, Gaya.judul(), true)
	var kb := Gaya.kotak(warna, 30, 0, Gaya.TINTA, 0)
	kb.corner_radius_bottom_left = 0
	kb.corner_radius_bottom_right = 0
	kb.border_width_bottom = 7
	kb.set_content_margin_all(20)
	kepala.add_theme_stylebox_override("normal", kb)
	kol.add_child(kepala)
	var tepi := MarginContainer.new()
	for s in ["left", "right"]: tepi.add_theme_constant_override("margin_" + s, 34)
	tepi.add_theme_constant_override("margin_top", 28)
	kol.add_child(tepi)
	var isi := VBoxContainer.new()
	isi.add_theme_constant_override("separation", 20)
	tepi.add_child(isi)
	pn.pivot_offset = Vector2(480, 400)
	l.modulate.a = 0
	create_tween().tween_property(l, "modulate:a", 1.0, 0.14)
	return isi

func _info_ke_atas() -> void:
	if _info: move_child(_info, -1)

func _tombol(teks: String, a: Dictionary, warna := Gaya.EMAS, uk := 38) -> Button:
	var b := Gaya.tombol(teks, warna, uk)
	b.pressed.connect(func(): _kirim(a))
	return b

func _kirim(a: Dictionary) -> void:
	_tutup_info()
	dijawab.emit(a)

func _gulung(tinggi: float) -> Array:
	var g := ScrollContainer.new()
	g.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	g.custom_minimum_size.y = tinggi
	var k := VBoxContainer.new()
	k.size_flags_horizontal = SIZE_EXPAND_FILL
	k.add_theme_constant_override("separation", 14)
	g.add_child(k)
	return [g, k]

## Pemilih angka rupiah. maks 0 = tanpa batas.
func _pilih_angka(judul: String, ket: String, awal: int, maks: int, tombol: String, selesai: Callable, hitung := Callable()) -> void:
	var isi := _lembar(judul, Gaya.EMAS, "", true)
	if ket != "": isi.add_child(Gaya.label(ket, 32, Gaya.TINTA, Gaya.isi(), true))
	var n := [awal]
	var besar := Gaya.label("", 78, Gaya.TINTA, Gaya.judul(), true)
	besar.autowrap_mode = TextServer.AUTOWRAP_OFF
	var kecil := Gaya.label("", 32, Color("8a4b1f"), Gaya.tebal(), true)
	var tampil := func():
		besar.text = Mesin.rp(n[0])
		kecil.text = hitung.call(n[0]) if hitung.is_valid() else ("Paling banyak " + Mesin.rp(maks) if maks > 0 else "")
	isi.add_child(besar)
	isi.add_child(kecil)
	for tanda in [1, -1]:
		var d := Gaya.deret([], 14)
		for x in [100000, 1000000, 10000000]:
			var b := Gaya.tombol(("+" if tanda > 0 else "-") + Gaya.jt(x), Color("bfe0c9") if tanda > 0 else Color("f3c4ba"), 36, 96)
			b.pressed.connect(func():
				n[0] = maxi(0, n[0] + tanda * x)
				if maks > 0: n[0] = mini(n[0], maks)
				tampil.call())
			d.add_child(b)
		isi.add_child(d)
	var d2 := Gaya.deret([], 14)
	for x in [["Setengah", 0.5], ["Dua kali", 2.0]]:
		var b := Gaya.tombol(x[0], Gaya.KRIM2, 34, 88)
		b.pressed.connect(func():
			n[0] = Mesin.bulat(n[0] * x[1])
			if maks > 0: n[0] = mini(n[0], maks)
			tampil.call())
		d2.add_child(b)
	isi.add_child(d2)
	var batal := Gaya.tombol("Batal", Gaya.KRIM2)
	batal.pressed.connect(_tutup_info)
	var ok := Gaya.tombol(tombol, Gaya.HIJAU2)
	ok.pressed.connect(func():
		_tutup_info()
		selesai.call(n[0]))
	isi.add_child(Gaya.deret([batal, ok]))
	tampil.call()

# ------------------------------------------------------------------ pertanyaan

func _minta(t: Dictionary) -> Dictionary:
	_kosongkan_aksi()
	var q: Dictionary = m.s.pemain[t.p]
	var w: Color = Gaya.WARNA[q.pion]
	match t.j:
		"pinjaman": _lembar_pinjaman(t)
		"lempar":
			bicara("%s, lempar dadunya!" % q.nama if not t.has("ulang") else "Kembar! %s boleh lempar lagi." % q.nama)
			_aksi.add_child(_besar("LEMPAR DADU", {"a": "lempar"}, w))
			_aksi.add_child(_tombol_kelola(t.p))
		"akhir":
			_aksi.add_child(_besar("AKHIRI GILIRAN", {"a": "akhir"}, w))
			_aksi.add_child(_tombol_kelola(t.p))
		"beli":
			var isi := _lembar("Beli %s?" % m.peta.petak[t.i].nama, _warna_petak(t.i))
			_isi_petak(isi, t.i)
			isi.add_child(Gaya.baris("Uang " + q.nama, Mesin.rp(q.uang), 36))
			var b := _tombol("Beli " + Gaya.jt(t.harga), {"a": "beli"}, Gaya.HIJAU2, 42)
			b.disabled = q.uang < t.harga
			isi.add_child(b)
			isi.add_child(Gaya.deret([_tombol_kelola(t.p), _tombol("Tidak, lelang saja", {"a": "lelang"}, Gaya.KRIM2)]))
		"lelang": _lembar_lelang(t, true)
		"kartu": _lembar_kartu(t, true)
		"kpr":
			var isi := _lembar(t.judul, Color("5b9bd5"))
			isi.add_child(Gaya.label(t.rayuan, 38, Gaya.TINTA, Gaya.isi(), true))
			isi.add_child(Gaya.baris("Satu rumah di " + m.peta.petak[t.i].nama, Mesin.rp(t.harga)))
			isi.add_child(Gaya.baris("Bunga per putaran", "10%"))
			isi.add_child(Gaya.baris("Cicilan pokok tiap Start", Mesin.rp(Mesin.bulat(t.harga * 0.2))))
			isi.add_child(Gaya.baris("Sewa naik menjadi", Mesin.rp(m.sewa(t.i) * int(m.peta.kali_sewa[1]) / (2 if m.punya_paket(t.p, m.peta.petak[t.i].g) else 1))))
			isi.add_child(Gaya.label("Telat sekali, tanah dan rumahnya disita bank.", 32, Gaya.MERAH, Gaya.tebal(), true))
			isi.add_child(Gaya.deret([_tombol("Nanti saja", {"a": "tidak"}, Gaya.KRIM2), _tombol("Ambil KPR", {"a": "ambil"}, Gaya.HIJAU2)]))
		"roda", "berkah":
			_roda_siap(t.p, t.j == "berkah")
		"liburan":
			var isi := _lembar("Liburan!", Color("6cc9a1"), "senyum")
			isi.add_child(Gaya.label("Biaya liburan sesuai lemparan dadu, tiap angka %s." % Mesin.rp(m.liburan_kali()), 38, Gaya.TINTA, Gaya.isi(), true))
			isi.add_child(_tombol("Lempar dadu", {"a": "ok"}, w, 44))
		"penjara", "phk":
			var phk: bool = t.j == "phk"
			var isi := _lembar(("Buka Usaha Lagi" if m.kerja(t.p) == "wira" else "Melamar Kerja") if phk else "Di Balik Jeruji", Color("8d9aa5"), "sedih" if phk else "licik")
			var ke: int = q.phk_coba + 1 if phk else q.penjara
			isi.add_child(Gaya.label((("Usaha %s masih tutup, jadi tidak ada omzet. Urus dulu berkasnya, ya!" if m.kerja(t.p) == "wira" else "%s masih kena PHK, jadi belum gajian. Dapat kerja dulu, ya!") if phk else "%s di penjara, tapi sewa tetap masuk.") % q.nama, 38, Gaya.TINTA, Gaya.isi(), true))
			isi.add_child(Gaya.label("Kesempatan %d dari 3. Kalau yang ketiga gagal, wajib bayar." % ke, 32, Color("8a4b1f"), Gaya.tebal(), true))
			isi.add_child(_tombol("Coba dadu kembar", {"a": "lempar"}, w, 42))
			var b := _tombol("Bayar " + Mesin.rp(m.denda()), {"a": "bayar"}, Gaya.EMAS)
			b.disabled = q.uang < m.denda()
			isi.add_child(b)
			if not q.bebas.is_empty():
				isi.add_child(_tombol("Pakai kartu " + _nama_bebas(q.bebas.back()), {"a": "kartu"}, Gaya.HIJAU2))
			isi.add_child(_tombol_kelola(t.p))
		"tagihan":
			var isi := _lembar("Tagihan " + Mesin.NAMA_UTANG[t.jenis], Gaya.MERAH, "licik")
			isi.add_child(Gaya.baris("Harus dibayar", Mesin.rp(t.n), 38))
			isi.add_child(Gaya.baris("Uang " + q.nama, Mesin.rp(q.uang), 38))
			isi.add_child(Gaya.label({"bank": "Kalau telat, tanah jaminan langsung disita bank.", "kpr": "Kalau telat, tanah dan rumah KPR disita bank.", "haji": "Telat tiga kali, properti termahalmu jadi milik Paman.", "online": "Kalau telat, uangmu dikuras. Telat dua kali, semua properti disita sampai lunas, dan kamu bisa bangkrut."}[t.jenis], 34, Gaya.MERAH, Gaya.tebal(), true))
			var b := _tombol("Bayar", {"a": "bayar"}, Gaya.HIJAU2)
			b.disabled = q.uang < t.n
			isi.add_child(b)
			isi.add_child(Gaya.deret([_tombol_kelola(t.p), _tombol("Telat dulu", {"a": "telat"}, Gaya.KRIM2)]))
		"krisis":
			var isi := _lembar("Uang Kurang!", Gaya.MERAH, "kaget")
			isi.add_child(Gaya.label("%s harus membayar %s: %s." % [q.nama, m.nama_tujuan(t.ke), t.alasan], 36, Gaya.TINTA, Gaya.isi(), true))
			isi.add_child(Gaya.baris("Tagihan", Mesin.rp(t.n), 38))
			isi.add_child(Gaya.baris("Uangmu", Mesin.rp(q.uang), 38))
			isi.add_child(Gaya.baris("Kurang", Mesin.rp(maxi(0, t.n - q.uang)), 38, Gaya.MERAH))
			var b := _tombol("Bayar", {"a": "bayar"}, Gaya.HIJAU2)
			b.disabled = q.uang < t.n
			isi.add_child(b)
			var kl := _tombol_kelola(t.p)
			kl.text = "Gadai atau jual"
			var po := Gaya.tombol("Pinjol saja", Color("f28ab2"))
			po.pressed.connect(_pinjol_darurat.bind(t.n - q.uang))
			isi.add_child(Gaya.deret([kl, po]))
			var bg := Gaya.tombol("Menyerah, bangkrut", Gaya.KRIM2, 34, 88)
			bg.pressed.connect(func(): _yakin("Yakin bangkrut?", "%s keluar dari permainan dan semua asetnya diambil bank." % q.nama, "Ya, bangkrut", func(): _kirim({"a": "bangkrut"})))
			isi.add_child(bg)
		"tawaran":
			var nm: String = m.peta.petak[t.i].nama if t.has("i") else "Kartu " + _nama_bebas(t.kartu)
			var isi := _lembar("Tawaran untuk " + q.nama, w)
			var buka: String = "Bank mengobral %s milik %s setengah harga." if t.get("bank", false) else ("%s dijual oleh %s kepadamu." if t.get("diminta", false) else "%s ditawarkan oleh %s.")
			isi.add_child(Gaya.label(buka % [nm, m.nama(t.dari)], 38, Gaya.TINTA, Gaya.isi(), true))
			if t.has("i"): _isi_petak(isi, t.i)
			isi.add_child(Gaya.baris("Harga diminta", Mesin.rp(t.n), 42))
			isi.add_child(Gaya.baris("Uang " + q.nama, Mesin.rp(q.uang), 36))
			var b := _tombol("Beli", {"a": "terima"}, Gaya.HIJAU2)
			b.disabled = q.uang < t.n
			isi.add_child(Gaya.deret([_tombol("Tolak", {"a": "tolak"}, Gaya.KRIM2), b]))
		"tebus_aset":
			var isi := _lembar("Aset Sitaan", Gaya.EMAS, "licik")
			isi.add_child(Gaya.label("Bank menawarkan %s ke %s dengan harga nilai aset ditambah 10%%." % [m.peta.petak[t.i].nama, q.nama], 36, Gaya.TINTA, Gaya.isi(), true))
			_isi_petak(isi, t.i)
			isi.add_child(Gaya.baris("Uang " + q.nama, Mesin.rp(q.uang), 36))
			isi.add_child(Gaya.deret([_tombol("Lewatkan", {"a": "tidak"}, Gaya.KRIM2), _tombol("Beli " + Gaya.jt(t.n), {"a": "ambil"}, Gaya.HIJAU2)]))
		"tak_laku":
			var isi := _lembar("Tidak Ada yang Beli", Color("8d9aa5"), "sedih")
			isi.add_child(Gaya.label("Bangunan di %s tidak laku. Hancurkan tanpa uang ganti, atau biarkan berdiri?" % m.peta.petak[t.i].nama, 38, Gaya.TINTA, Gaya.isi(), true))
			isi.add_child(Gaya.deret([_tombol("Hancurkan", {"a": "hancurkan"}, Gaya.MERAH), _tombol("Biarkan", {"a": "biarkan"}, Gaya.HIJAU2)]))
	if _buka_kelola and m.boleh_kelola():
		buka_kelola(t.p)
	_buka_kelola = false
	return await dijawab

func _besar(teks: String, a: Dictionary, w: Color) -> Button:
	var b := _tombol(teks, a, w, 54)
	b.custom_minimum_size.y = 136
	return b

func _tombol_kelola(p: int) -> Button:
	var b := Gaya.tombol("Kelola aset", Gaya.KRIM2)
	b.pressed.connect(buka_kelola.bind(p))
	return b

func _nama_bebas(t: String) -> String:
	return "Orang Dalam" if t == "proyek" else "Viralkan Dulu"

func _yakin(judul: String, isi_teks: String, ya: String, f: Callable) -> void:
	var isi := _lembar(judul, Gaya.MERAH, "", true)
	isi.add_child(Gaya.label(isi_teks, 38, Gaya.TINTA, Gaya.isi(), true))
	var b := Gaya.tombol("Batal", Gaya.KRIM2)
	b.pressed.connect(_tutup_info)
	var c := Gaya.tombol(ya, Gaya.MERAH)
	c.pressed.connect(func():
		_tutup_info()
		f.call())
	isi.add_child(Gaya.deret([b, c]))

func _pinjol_darurat(kurang: int) -> void:
	_pilih_angka("CairSekedip", "Langsung cair, dipotong biaya admin 10%. Bunga 30% per putaran.", Mesin.bulat(kurang / 0.9) + 1000, 0, "Pinjam", func(n: int): _kirim({"kelola": {"a": "pinjam", "n": n}}), func(n: int) -> String: return "Cair " + Mesin.rp(Mesin.bulat(n * 0.9)))

func _lembar_pinjaman(t: Dictionary) -> void:
	var q: Dictionary = m.s.pemain[t.p]
	var isi := _lembar("Brosur untuk " + q.nama, Gaya.WARNA[q.pion])
	isi.add_child(Gaya.baris("Uang tunai", Mesin.rp(q.uang), 36))
	if m.total_utang(t.p) > 0: isi.add_child(Gaya.baris("Total utang", Mesin.rp(m.total_utang(t.p)), 36, Gaya.MERAH))
	for w in t.tawaran:
		var warna: Color = {"bank": Color("c9def3"), "haji": Color("c5e6d3"), "online": Color("ffc9dd")}[w.jenis]
		var k := Gaya.panel(warna, 24, 5, 6)
		var kol := VBoxContainer.new()
		kol.size_flags_horizontal = SIZE_EXPAND_FILL
		kol.add_theme_constant_override("separation", 4)
		kol.add_child(Gaya.label(w.judul, 42, Gaya.TINTA, Gaya.judul()))
		kol.add_child(Gaya.label(w.rayuan, 31))
		var syarat: String = {
			"bank": "Bunga 10%% per putaran, maksimal %s, jaminan %s." % [Gaya.jt(w.maks), m.peta.petak[w.get("jaminan", 0)].nama],
			"haji": "Bunga 20%% per putaran, maksimal %s, telat 3 kali properti disita." % Gaya.jt(w.maks),
			"online": "*bunga 30% per putaran, potongan admin 10%, tanpa batas pinjaman, penagih galak"}[w.jenis]
		kol.add_child(Gaya.label(syarat, 28 if w.jenis != "online" else 22, Color("6b3a1c"), Gaya.tebal()))
		var b := Gaya.tombol("Ambil", Gaya.EMAS, 34, 90)
		b.size_flags_horizontal = SIZE_SHRINK_END
		b.size_flags_vertical = SIZE_SHRINK_CENTER
		b.custom_minimum_size.x = 160
		var daring: bool = w.jenis == "online"
		b.pressed.connect(func(): _pilih_angka(w.judul, syarat, mini(q.gaji, w.maks) if w.maks > 0 else q.gaji, w.maks, "Pinjam", func(n: int): _kirim({"a": "pinjam", "jenis": w.jenis, "n": n}), (func(n: int) -> String: return "Cair " + Mesin.rp(Mesin.bulat(n * 0.9))) if daring else Callable()))
		k.add_child(Gaya.deret([kol, b], 12))
		isi.add_child(k)
	isi.add_child(_tombol("Tidak dulu, lanjut main", {"a": "tidak"}, Gaya.HIJAU2, 42))

func _lembar_lelang(t: Dictionary, manusia: bool) -> void:
	var isi := _lembar("Lelang " + m.peta.petak[t.i].nama, _warna_petak(t.i))
	isi.add_child(Gaya.baris("Harga tanah", Mesin.rp(m.peta.petak[t.i].harga)))
	isi.add_child(Gaya.label("Belum ada tawaran" if t.pemimpin < 0 else "%s menawar %s" % [m.nama(t.pemimpin), Mesin.rp(t.tawar)], 46, Gaya.TINTA, Gaya.judul(), true))
	var ikut := []
	for x in t.ikut: ikut.append(m.nama(x))
	isi.add_child(Gaya.label("Masih ikut: " + ", ".join(ikut), 30, Color("6b5a48"), Gaya.tebal(), true))
	var q: Dictionary = m.s.pemain[t.p]
	var ket := Gaya.label("%s, uangmu %s" % [q.nama, Gaya.jt(q.uang)] if manusia else "%s sedang berpikir..." % q.nama, 38, Gaya.KRIM, Gaya.judul(), true)
	ket.add_theme_stylebox_override("normal", Gaya.kotak(Gaya.WARNA[q.pion], 20, 0, Gaya.TINTA, 0))
	isi.add_child(ket)
	if manusia:
		var mn := m.tawaran_minimal(t)
		var h: int = m.peta.petak[t.i].harga
		var d := Gaya.deret([], 14)
		for x in [0.0, 0.15, 0.4]:
			var n := Mesin.bulat(mn + h * x)
			var b := _tombol(Gaya.jt(n), {"a": "tawar", "n": n}, Gaya.EMAS, 38)
			b.disabled = n > q.uang
			d.add_child(b)
		isi.add_child(d)
		isi.add_child(_tombol("Mundur", {"a": "mundur"}, Gaya.KRIM2))

func _lembar_kartu(t: Dictionary, manusia: bool) -> void:
	var untung: bool = t.sisi == "untung"
	var isi := _lembar(Mesin.NAMA_TUMPUKAN[t.t], {"proyek": Color("f08a24"), "brankas": Color("5f8fa3"), "jalanan": Color("566270")}[t.t], ("senyum" if untung else ["sedih", "licik", "kaget"][t.id % 3]))
	var g := Gaya.foto("i_" + t.t, Vector2(150, 150))
	g.size_flags_horizontal = SIZE_SHRINK_CENTER
	isi.add_child(g)
	isi.add_child(Gaya.label(t.judul, 60, Color("1f7a45") if untung else Gaya.MERAH, Gaya.judul(), true))
	isi.add_child(Gaya.label(t.isi, 40, Gaya.TINTA, Gaya.isi(), true))
	isi.add_child(Gaya.label("\n".join(m.kartu_untuk(t.p)[t.t][t.sisi][t.id].e.map(func(x): return _ringkas_efek(x, m.kerja(t.p)))), 40, Color("1f7a45") if untung else Gaya.MERAH, Gaya.tebal(), true))
	Suara.main("kartu")
	Suara.main("untung" if untung else "sial", -9.0)
	if manusia: isi.add_child(_tombol("Oke, %s terima" % m.nama(t.p), {"a": "ok"}, Gaya.EMAS, 42))
	else: isi.add_child(Gaya.label("Kartu untuk " + m.nama(t.p), 32, Color("6b5a48"), Gaya.tebal(), true))
	# efek balik kartu
	var pn: Control = isi.get_parent().get_parent().get_parent()
	pn.scale.x = 0.05
	create_tween().tween_property(pn, "scale:x", 1.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _ringkas_efek(x: Array, kerja := "umum") -> String:
	match x[0]:
		"uang": return ("Dapat " if x[1] > 0 else "Bayar ") + Mesin.rp(m._persen(absf(x[1])))
		"terima_semua": return "Terima %s dari tiap pemain" % Mesin.rp(m._persen(x[1]))
		"bayar_semua": return "Bayar %s ke tiap pemain" % Mesin.rp(m._persen(x[1]))
		"per_bangunan": return "Bayar %s per bangunan" % Mesin.rp(m._persen(-x[1]))
		"penjara": return "Masuk penjara"
		"bebas": return "Simpan kartu ini"
		"naik": return "Omzet dasar naik 5% sampai 30%" if kerja == "wira" else "Gaji naik 5% sampai 30%"
		"phk": return "Tidak ada omzet sampai buka lagi" if kerja == "wira" else "Tidak gajian sampai kerja lagi"
		"disiplin": return {"ringan": "Hukuman ringan: teguran. Tiga kali jadi hukuman sedang", "sedang": "Hukuman sedang: tunjangan dipotong 25% selama 1 sampai 3 putaran", "berat": "Hukuman berat: tanpa tunjangan 2 putaran"}[x[1]]
		"mutasi": return "Pindah wilayah"
		"gusur": return "Kehilangan satu rumah"
		"audit": return "Yang terkaya bayar %d%% uang tunainya" % x[1]
		"pinjol" when x[1] == 0: return "Cicil %s tiap lewat Start, %d kali" % [Mesin.rp(m._persen(x[2])), x[3]]
		"pinjol": return "Dapat %s, lalu bayar %s sebanyak %d kali" % [Mesin.rp(m._persen(x[1])), Mesin.rp(m._persen(x[2])), x[3]]
	return ""

func _lembar_roda(p: int, berkah: bool) -> Roda:
	var isi := _lembar(("Berkah Paman: " if berkah else "Lapor Pajak: ") + m.nama(p), Color("e08a1e") if berkah else Gaya.MERAH)
	var r := Roda.new(berkah)
	isi.add_child(r)
	if berkah:
		isi.add_child(Gaya.baris("Isi brankas (+)", Mesin.rp(m.s.brankas), 36, Color("1f7a45")))
		isi.add_child(Gaya.baris("Gaji %s (-)" % m.nama(p), Mesin.rp(m.s.pemain[p].gaji), 36, Gaya.MERAH))
	else:
		isi.add_child(Gaya.baris("Total aset yang dihitung", Mesin.rp(m.total_aset(p))))
	return r

func _roda_siap(p: int, berkah: bool) -> void:
	var r := _lembar_roda(p, berkah)
	var b := Gaya.tombol("PUTAR", Gaya.EMAS, 54, 130)
	b.pressed.connect(func():
		b.disabled = true
		_tanpa_animasi_roda(p, r))
	r.get_parent().add_child(b)

func _tanpa_animasi_roda(p: int, r: Roda) -> void:
	m.jawab({"a": "putar"})
	await _hasil_roda(p, r)
	dijawab.emit({"ulang": true})
	_tutup_lapis()

func _putar_roda(p: int, berkah: bool) -> void:
	var r := _lembar_roda(p, berkah)
	await tunggu(0.4)
	if berhenti or m.s.selesai: return
	m.jawab({"a": "putar"})
	await _hasil_roda(p, r)

func _hasil_roda(_p: int, r: Roda) -> void:
	var e := {}
	for x in m.ev:
		if x.e in ["roda", "berkah"]: e = x
	m.ev.erase(e)
	await r.putar(e.k, laju)
	var baik: bool = not e.jenis in ["kurang", "bayar"]
	var teks: String
	if e.e == "berkah":
		teks = "%s! %s" % [e.nama, "Bayar " + Mesin.rp(e.n) if not baik else ("Dapat " + Mesin.rp(e.n) if e.n > 0 else "Yah, brankasnya kosong.")]
		if baik and e.n == 0: baik = false
	else:
		teks = {"lebih": "Lebih Bayar! Dapat ", "kurang": "Kurang Bayar! Bayar ", "restitusi": "RESTITUSI! Dapat "}[e.jenis] + Mesin.rp(e.n)
	Suara.main("untung" if baik else "sial")
	var l := Gaya.label(teks, 44, Color("1f7a45") if baik else Gaya.MERAH, Gaya.judul(), true)
	r.get_parent().add_child(l)
	await tunggu(1.7)

# ------------------------------------------------------------------ info & kelola

func _warna_petak(i: int) -> Color:
	var q: Dictionary = m.peta.petak[i]
	if q.j == "tanah": return Color(m.peta.grup[q.g].warna)
	return {"stasiun": Color("e4572e"), "utilitas": Color("4fb3e8"), "berkah": Color("e08a1e")}.get(q.j, Gaya.HIJAU2)

func _isi_petak(isi: VBoxContainer, i: int) -> void:
	var q: Dictionary = m.peta.petak[i]
	isi.add_child(Gaya.baris("Harga tanah", Mesin.rp(q.harga), 36))
	match q.j:
		"tanah":
			var dasar: float = q.harga * m.peta.grup[q.g].sewa
			var pn := Gaya.panel(Color("fff9ea"), 18, 4, 0)
			var k := VBoxContainer.new()
			k.add_theme_constant_override("separation", 0)
			var nm := ["Sewa tanah (dobel jika satu paket)", "1 rumah", "2 rumah", "3 rumah", "4 rumah", "Hotel"]
			for r in 6:
				var ini: bool = s_rumah(i) == r and m.s.milik[i] >= 0
				k.add_child(Gaya.baris(nm[r], Mesin.rp(Mesin.bulat(dasar * m.peta.kali_sewa[r])), 31, Gaya.MERAH if ini and r > 0 else Gaya.TINTA))
			pn.add_child(k)
			isi.add_child(pn)
			var nama_paket := []
			for a in m.anggota(q.g): nama_paket.append(m.peta.petak[a].nama)
			isi.add_child(Gaya.label("Paket %s: %s. Tiap rumah %s." % [m.peta.grup[q.g].nama, ", ".join(nama_paket), Gaya.jt(m.harga_bangunan(i))], 28, Color("6b5a48"), Gaya.tebal()))
		"stasiun": isi.add_child(Gaya.label("Sewa naik sesuai jumlah stasiun: %s." % ", ".join(m.peta.stasiun_sewa.map(func(x): return Gaya.jt(int(x)))), 32))
		"utilitas": isi.add_child(Gaya.label("Sewa: angka dadu x %s. Punya Listrik dan Air: x %s." % [Mesin.rp(int(m.peta.utilitas_kali[0])), Mesin.rp(int(m.peta.utilitas_kali[1]))], 32))

func s_rumah(i: int) -> int:
	return m.s.rumah[i]

## Pemain manusia yang sedang boleh mengelola asetnya, atau -1.
func _pengelola() -> int:
	if m.s.selesai or not m.boleh_kelola(): return -1
	var p: int = m.tunda().p
	return -1 if m.s.pemain[p].bot else p

func info_petak(i: int) -> void:
	var q: Dictionary = m.peta.petak[i]
	Suara.main("ketuk")
	var isi := _lembar(q.nama, _warna_petak(i), "", true)
	if not q.has("harga"):
		isi.add_child(Gaya.label({
			"start": "Lewat atau berhenti di sini: gajian, lalu bayar pajak properti dan cicilan utang.",
			"penjara": "Kalau cuma lewat atau mampir, aman.",
			"masuk": "Langsung ke penjara tanpa gajian.",
			"liburan": "Bayar biaya liburan: angka dadu x %s." % Mesin.rp(m.liburan_kali()),
			"berkah": "Putar roda Paman! Bisa dapat 10%% sampai 100%% isi brankas (sekarang %s), atau malah bayar 50%% sampai 150%% gajimu ke brankas." % Mesin.rp(m.s.brankas),
			"pajak": "Bayar PPh dari uang tunai dan PPN 12% dari nilai bangunan, lalu putar roda: Lebih Bayar, Kurang Bayar, atau Restitusi.",
			"kartu": "Ambil satu kartu %s." % q.nama}[q.j], 38, Gaya.TINTA, Gaya.isi(), true))
	else:
		_isi_petak(isi, i)
		var pm: int = m.s.milik[i]
		if pm >= 0:
			isi.add_child(Gaya.baris("Pemilik", m.nama(pm), 34, Gaya.WARNA[m.s.pemain[pm].pion].darkened(0.15)))
		else:
			isi.add_child(Gaya.baris("Pemilik", "Belum ada", 34))
		if m.s.gadai[i]: isi.add_child(Gaya.label("Sedang digadai, tidak menghasilkan sewa.", 32, Gaya.MERAH, Gaya.tebal()))
		if m.jadi_jaminan(i): isi.add_child(Gaya.label("Sedang jadi jaminan utang.", 32, Gaya.MERAH, Gaya.tebal()))
		var p := _pengelola()
		if p >= 0 and pm == p:
			var g := GridContainer.new()
			g.columns = 2
			g.add_theme_constant_override("h_separation", 16)
			g.add_theme_constant_override("v_separation", 20)
			if q.j == "tanah" and m.boleh_bangun(p, i):
				g.add_child(_tombol(("Bangun hotel " if m.s.rumah[i] == 4 else "Bangun rumah ") + Gaya.jt(m.harga_bangunan(i)), {"kelola": {"a": "bangun", "i": i}}, Gaya.HIJAU2, 34))
			if m.boleh_gadai(p, i): g.add_child(_tombol("Gadai +" + Gaya.jt(q.harga / 2), {"kelola": {"a": "gadai", "i": i}}, Gaya.KRIM2, 34))
			if m.s.gadai[i]: g.add_child(_tombol("Tebus " + Gaya.jt(m.biaya_tebus(i)), {"kelola": {"a": "tebus", "i": i}}, Gaya.HIJAU2, 34))
			if m.boleh_jual(p, i):
				var b := Gaya.tombol("Jual ke pemain", Gaya.EMAS, 34)
				b.pressed.connect(_jual_ke.bind(p, {"a": "jual", "i": i}, q.nama, m.nilai_petak(i)))
				g.add_child(b)
				if m.s.rumah[i] > 0: g.add_child(_tombol("Obral lewat bank +" + Gaya.jt(m.nilai_petak(i) / 2), {"kelola": {"a": "jual_bank", "i": i}}, Color("f3c4ba"), 34))
			isi.add_child(g)
		elif p >= 0 and pm >= 0 and m.s.pemain[pm].bot:
			isi.add_child(_tombol("Tanya harga ke " + m.nama(pm), {"kelola": {"a": "minta", "i": i}}, Gaya.EMAS))
	var t := Gaya.tombol("Tutup", Gaya.KRIM2)
	t.pressed.connect(_tutup_info)
	isi.add_child(t)

func _jual_ke(p: int, a: Dictionary, nama_barang: String, harga: int) -> void:
	var isi := _lembar("Jual " + nama_barang, Gaya.EMAS, "", true)
	isi.add_child(Gaya.label("Mau ditawarkan ke siapa?", 38, Gaya.TINTA, Gaya.isi(), true))
	for x in m.aktif():
		if x == p: continue
		var b := Gaya.tombol("%s (uang %s)" % [m.nama(x), Gaya.jt(m.s.pemain[x].uang)], Gaya.WARNA[m.s.pemain[x].pion])
		b.pressed.connect(func(): _pilih_angka("Harga " + nama_barang, "Nilai tanah dan bangunannya %s. Harganya bebas." % Mesin.rp(harga) if a.a == "jual" else "Harganya bebas.", harga, 0, "Tawarkan", func(n: int):
			var k := a.duplicate()
			k.ke = x
			k.n = n
			_kirim({"kelola": k}), func(_n: int) -> String: return "Uang %s: %s" % [m.nama(x), Mesin.rp(m.s.pemain[x].uang)]))
		isi.add_child(b)
	var t := Gaya.tombol("Batal", Gaya.KRIM2)
	t.pressed.connect(_tutup_info)
	isi.add_child(t)

func buka_kelola(p: int) -> void:
	_isi_pemain(p, true)

func info_pemain(p: int) -> void:
	Suara.main("ketuk")
	_isi_pemain(p, p == _pengelola())

func _isi_pemain(p: int, kelola: bool) -> void:
	var q: Dictionary = m.s.pemain[p]
	var isi := _lembar(("Kelola aset " if kelola else "") + q.nama, Gaya.WARNA[q.pion], "", true)
	isi.add_child(Gaya.baris("Uang tunai", Mesin.rp(q.uang), 36))
	isi.add_child(Gaya.baris("Pekerjaan", ("Usaha tutup" if m.kerja(p) == "wira" else "Kena PHK") if q.phk else "%s, %s %s" % [m.nama_jabatan(p), m.sebut_gaji(p), Gaya.jt(q.gaji)], 32))
	if m.kerja(p) == "pns":
		isi.add_child(Gaya.baris("Catatan disiplin", "Tunjangan -%d%%, %d putaran" % [q.potong, q.potong_n] if q.potong_n > 0 else ("Teguran %d dari 3" % q.teguran if q.teguran > 0 else "Bersih"), 32))
	isi.add_child(Gaya.baris("Harta bersih", Mesin.rp(m.kekayaan(p)), 32))
	var g := _gulung(0)
	var k: VBoxContainer = g[1]
	var brs := 0
	for j in ["bank", "kpr", "haji", "online"]:
		if not q.utang.has(j): continue
		brs += 1
		var u: Dictionary = q.utang[j]
		var h := Gaya.baris("%s, bunga %d%%" % [Mesin.NAMA_UTANG[j], int(Mesin.BUNGA[j] * 100)], "-" + Gaya.jt(u.sisa), 32, Gaya.MERAH)
		if kelola:
			var b := Gaya.tombol("Lunasi", Gaya.HIJAU2, 30, 84)
			b.size_flags_horizontal = SIZE_SHRINK_END
			b.custom_minimum_size.x = 170
			b.disabled = q.uang <= 0
			b.pressed.connect(func(): _pilih_angka("Lunasi " + Mesin.NAMA_UTANG[j], "", mini(q.uang, u.sisa), mini(q.uang, u.sisa), "Bayar", func(n: int): _kirim({"kelola": {"a": "lunasi", "jenis": j, "n": n}})))
			h.add_child(b)
		k.add_child(h)
	for c in q.cicil:
		brs += 1
		k.add_child(Gaya.baris("Pinjol pakai KTP-mu, sisa %d kali" % c.n, "-" + Gaya.jt(c.n * c.jumlah), 32, Gaya.MERAH))
	for c in q.bebas:
		brs += 1
		var h := Gaya.baris("Kartu " + _nama_bebas(c), "", 32)
		if kelola:
			var b := Gaya.tombol("Jual", Gaya.EMAS, 30, 84)
			b.size_flags_horizontal = SIZE_SHRINK_END
			b.custom_minimum_size.x = 170
			b.pressed.connect(_jual_ke.bind(p, {"a": "jual_kartu", "kartu": c}, "Kartu " + _nama_bebas(c), m.denda()))
			h.add_child(b)
		k.add_child(h)
	for i in m.milik_pemain(p):
		brs += 1
		var ket := ""
		if m.s.gadai[i]: ket = " (gadai)"
		elif m.jadi_jaminan(i): ket = " (jaminan)"
		elif m.s.rumah[i] == 5: ket = " (hotel)"
		elif m.s.rumah[i] > 0: ket = " (%d rumah)" % m.s.rumah[i]
		if m.boleh_bangun(p, i) and kelola: ket += ", bisa dibangun"
		var b := Gaya.tombol(m.peta.petak[i].nama + ket, _warna_petak(i), 32, 86)
		b.pressed.connect(info_petak.bind(i))
		k.add_child(b)
	if brs == 0: k.add_child(Gaya.label("Belum punya properti.", 34, Color("6b5a48"), Gaya.isi(), true))
	g[0].custom_minimum_size.y = clampf(brs * 100.0, 70, size.y - 1000)
	isi.add_child(g[0])
	if kelola and brs > 0: isi.add_child(Gaya.label("Ketuk properti untuk membangun, menggadai, atau menjual.", 28, Color("6b5a48"), Gaya.tebal(), true))
	var t := Gaya.tombol("Tutup", Gaya.KRIM2)
	t.pressed.connect(_tutup_info)
	isi.add_child(t)

# ------------------------------------------------------------------ menu jeda & hasil

func buka_menu() -> void:
	if m.s.selesai: return
	var isi := _lembar("Menu", Gaya.HIJAU2, "", true)
	jeda = true
	_info.tree_exited.connect(func(): jeda = false)
	var ut: Node = get_parent()
	for x in [["Musik", "musik"], ["Efek suara", "efek"], ["Bot cepat", "cepat"]]:
		var b := Gaya.tombol("%s: %s" % [x[0], "Nyala" if ut.setelan[x[1]] else "Mati"], Gaya.EMAS if ut.setelan[x[1]] else Gaya.KRIM2)
		b.pressed.connect(func():
			ut.ganti_setelan(x[1])
			b.text = "%s: %s" % [x[0], "Nyala" if ut.setelan[x[1]] else "Mati"]
			b.add_theme_stylebox_override("normal", Gaya.kotak(Gaya.EMAS if ut.setelan[x[1]] else Gaya.KRIM2)))
		isi.add_child(b)
	var r := Gaya.tombol("Riwayat transaksi", Gaya.KRIM2)
	r.pressed.connect(_riwayat)
	var a := Gaya.tombol("Aturan", Gaya.KRIM2)
	a.pressed.connect(func(): aturan(self))
	isi.add_child(Gaya.deret([r, a]))
	for p in m.aktif():
		if not m.s.pemain[p].bot:
			var b := Gaya.tombol("%s keluar, diganti bot" % m.nama(p), Gaya.KRIM2, 34, 90)
			b.pressed.connect(func(): _yakin("Ganti dengan bot?", "%s tidak bisa kembali bermain di game ini." % m.nama(p), "Ganti", func():
				m.jadikan_bot(p)
				_ulang()))
			isi.add_child(b)
	var h := Gaya.tombol("Selesai, hitung harta", Gaya.MERAH, 34, 90)
	h.pressed.connect(func(): _yakin("Akhiri sekarang?", "Pemenangnya yang hartanya paling banyak.", "Akhiri", func():
		m.akhiri_paksa()
		_ulang()))
	isi.add_child(h)
	var k := Gaya.tombol("Simpan dan keluar", Gaya.HIJAU2)
	k.pressed.connect(func():
		berhenti = true
		_simpan()
		dijawab.emit({})
		keluar.emit())
	var l := Gaya.tombol("Lanjut main", Gaya.EMAS)
	l.pressed.connect(_tutup_info)
	isi.add_child(Gaya.deret([k, l]))

## Membangunkan putaran utama setelah keadaan berubah dari menu.
func _ulang() -> void:
	_tutup_lapis()
	dijawab.emit({"ulang": true})

func _riwayat() -> void:
	var isi := _lembar("Riwayat", Gaya.HIJAU2, "", true)
	var g := _gulung(size.y * 0.6)
	var r: Array = m.s.riwayat.duplicate()
	r.reverse()
	for x in r.slice(0, 80): g[1].add_child(Gaya.label(x, 31))
	isi.add_child(g[0])
	var t := Gaya.tombol("Tutup", Gaya.KRIM2)
	t.pressed.connect(_tutup_info)
	isi.add_child(t)

func aturan(_x) -> void:
	var isi := _lembar("Aturan", Gaya.HIJAU2, "", true)
	isi.add_child(Aturan.isi(size.y * 0.62))
	var t := Gaya.tombol("Tutup", Gaya.KRIM2)
	t.pressed.connect(_tutup_info)
	isi.add_child(t)

func tombol_kembali() -> void:
	if _info: _tutup_info()
	else: buka_menu()

func _hasil() -> void:
	_kosongkan_aksi()
	_tutup_info()
	Suara.main("menang", -3.0)
	var u: Array = m.s.peringkat
	var isi := _lembar("%s Menang!" % m.nama(u[0]), Gaya.EMAS, "senyum")
	for k in u.size():
		var q: Dictionary = m.s.pemain[u[k]]
		var pn := Gaya.panel(Gaya.KRIM.lerp(Gaya.WARNA[q.pion], 0.4 if k == 0 else 0.15), 20, 5, 4)
		pn.add_child(Gaya.deret([Gaya.foto("pion_%d" % q.pion, Vector2(70, 70)), Gaya.baris("%d. %s" % [k + 1, q.nama], "Bangkrut" if q.bangkrut else Mesin.rp(m.kekayaan(u[k])), 36)]))
		isi.add_child(pn)
	isi.add_child(Gaya.label("Brankas Paman Haji terisi %s. Uangnya ke mana? Nah, itu rahasia." % Mesin.rp(m.s.brankas), 32, Color("6b5a48"), Gaya.isi(), true))
	var a := Gaya.tombol("Menu utama", Gaya.KRIM2)
	a.pressed.connect(func(): keluar.emit())
	var b := Gaya.tombol("Main lagi", Gaya.HIJAU2)
	b.pressed.connect(func(): main_lagi.emit())
	isi.add_child(Gaya.deret([a, b]))

## Logo dan tiga tumpukan kartu di tengah papan.
class Hiasan extends Control:
	func _notification(w: int) -> void:
		if w == NOTIFICATION_RESIZED: queue_redraw()

	func _draw() -> void:
		if size.y < 200: return
		var kartu := size.y >= 420
		var y := size.y * (0.30 if kartu else 0.55)
		var h := Gaya.judul()
		draw_set_transform(Vector2(size.x / 2, y), -0.05)
		for k in 2:
			var w := size.x
			var s: String = ["PAPAN", "PAMAN HAJI"][k]
			var uk: int = [66, 116][k]
			var pos := Vector2(-w / 2, [-62, 40][k])
			draw_string_outline(h, pos + Vector2(0, 7), s, HORIZONTAL_ALIGNMENT_CENTER, w, uk, 30, Gaya.TINTA)
			draw_string_outline(h, pos, s, HORIZONTAL_ALIGNMENT_CENTER, w, uk, 24, Gaya.TINTA)
			draw_string(h, pos, s, HORIZONTAL_ALIGNMENT_CENTER, w, uk, Gaya.KRIM if k == 0 else Gaya.EMAS)
		if not kartu:
			draw_set_transform(Vector2.ZERO)
			return
		var data := [["i_proyek", "PROYEK", Color("f08a24")], ["i_brankas", "BRANKAS", Color("86b3c4")], ["i_jalanan", "NASIB\nJALANAN", Color("c9ccd0")]]
		for i in 3:
			var c := Vector2(size.x * (0.19 + 0.31 * i), size.y * 0.74)
			for l in 3:
				draw_set_transform(c + Vector2(0, -7 * l), [-0.10, 0.03, 0.12][i] + (2 - l) * 0.035)
				draw_style_box(Gaya.kotak(data[i][2] if l == 2 else Gaya.KRIM, 18, 5, Gaya.TINTA, 3), Rect2(-84, -108, 168, 216))
			draw_texture_rect(Gaya.gambar(data[i][0]), Rect2(-54, -94, 108, 108), false)
			var brs: PackedStringArray = data[i][1].split("\n")
			for b in brs.size():
				draw_string(h, Vector2(-84, (54 if brs.size() == 1 else 46) + b * 34), brs[b], HORIZONTAL_ALIGNMENT_CENTER, 168, 32, Gaya.TINTA)
		draw_set_transform(Vector2.ZERO)
