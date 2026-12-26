class_name Papan
extends Control
## Papan 40 petak: 7 kolom x 15 baris, jalan searah jarum jam dari kanan bawah.

signal ditekan(i: int)
const KOL := 7
const BAR := 15
var m: Mesin
var letak: Array = [] # posisi pion yang sedang tampil, dalam satuan petak (Vector2 px)
var sorot := -1
var aktif := -1
var _denyut := 0.0

func siapkan(mesin: Mesin) -> void:
	m = mesin
	letak.clear()
	for p in m.s.pemain.size():
		letak.append(titik_pion(p, m.s.pemain[p].pos))
	queue_redraw()

func _process(d: float) -> void:
	_denyut += d
	queue_redraw()

func ukuran_petak() -> Vector2:
	return Vector2(size.x / KOL, size.y / BAR)

static func sel(i: int) -> Vector2i:
	if i <= 6: return Vector2i(6 - i, 14)
	if i <= 20: return Vector2i(0, 20 - i)
	if i <= 26: return Vector2i(i - 20, 0)
	return Vector2i(6, i - 26)

func kotak_petak(i: int) -> Rect2:
	var u := ukuran_petak()
	var c := sel(i)
	return Rect2(Vector2(c) * u, u).grow(-3)

func tengah() -> Rect2:
	var u := ukuran_petak()
	return Rect2(u, size - u * 2.0).grow(-10)

func titik_pion(p: int, i: int) -> Vector2:
	var r := kotak_petak(i)
	var n := 0
	var urut := 0
	for x in m.s.pemain.size():
		if m.s.pemain[x].bangkrut or m.s.pemain[x].pos != i:
			continue
		if x < p: urut += 1
		n += 1
	n = maxi(n, urut + 1)
	var kol := 1 if n == 1 else (2 if n <= 4 else 3)
	var brs := ceili(float(n) / kol)
	return r.position + Vector2((urut % kol + 0.5) / kol * r.size.x, r.size.y - 24 - (brs - 1 - urut / kol) * 46.0)

func jalan(p: int, dari: int, n: int, laju: float) -> void:
	for k in range(1, n + 1):
		var i := (dari + k) % 40
		var r := kotak_petak(i).get_center() + Vector2(0, 10)
		var awal: Vector2 = letak[p]
		var tw := create_tween()
		tw.tween_method(func(x: float): letak[p] = awal.lerp(r, x) - Vector2(0, sin(x * PI) * 34.0), 0.0, 1.0, 0.17 * laju)
		await tw.finished
		Suara.main("langkah", -10.0)

func rapikan(laju := 1.0) -> void:
	for p in letak.size():
		if m.s.pemain[p].bangkrut: continue
		var ke := titik_pion(p, m.s.pemain[p].pos)
		var awal: Vector2 = letak[p]
		if awal.distance_to(ke) > 1.0:
			create_tween().tween_method(func(x: float): letak[p] = awal.lerp(ke, x), 0.0, 1.0, 0.2 * laju)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for i in 40:
			if kotak_petak(i).has_point(e.position):
				ditekan.emit(i)
				accept_event()
				return

func _draw() -> void:
	if m == null: return
	draw_style_box(Gaya.kotak(Gaya.TINTA, 26, 0, Gaya.TINTA, 0), Rect2(Vector2.ZERO, size).grow(5))
	var u := ukuran_petak()
	draw_rect(Rect2(u, size - u * 2.0).grow(-3), Gaya.HIJAU2.darkened(0.12))
	_motif(Rect2(u, size - u * 2.0).grow(-3))
	for i in 40: _petak(i)
	if sorot >= 0:
		draw_style_box(_bingkai(Color(1, 1, 1, 0.55 + 0.45 * sin(_denyut * 7.0)), 9), kotak_petak(sorot).grow(2))
	for p in letak.size():
		if p != aktif: _pion(p)
	if aktif >= 0: _pion(aktif)

func _motif(r: Rect2) -> void:
	var c := Color(1, 1, 1, 0.045)
	var g := 74.0
	for y in int(r.size.y / g) + 1:
		for x in int(r.size.x / g) + 1:
			var t := r.position + Vector2(x + 0.5 + (0.5 if y % 2 else 0.0), y + 0.5) * g
			if not r.grow(-22).has_point(t): continue
			for a in 4:
				draw_circle(t + Vector2.from_angle(a * PI / 2 + PI / 4) * 15.0, 10.0, c)

func _bingkai(w: Color, t: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.draw_center = false
	b.set_border_width_all(t)
	b.border_color = w
	b.set_corner_radius_all(12)
	return b

func _teks(huruf: Font, r: Rect2, teks: String, uk: int, w: Color) -> void:
	var tinggi := huruf.get_multiline_string_size(teks, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, uk).y
	while tinggi > r.size.y + 6 and uk > 16 or huruf.get_multiline_string_size(teks, HORIZONTAL_ALIGNMENT_CENTER, -1, uk).x > r.size.x and not " " in teks and uk > 16:
		uk -= 1
		tinggi = huruf.get_multiline_string_size(teks, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, uk).y
	draw_multiline_string(huruf, Vector2(r.position.x, r.position.y + (r.size.y - tinggi) / 2 + huruf.get_ascent(uk)), teks, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, uk, -1, w)

static func nama_pendek(q: Dictionary) -> String:
	return q.nama.replace("Stasiun ", "").replace("Pelabuhan ", "").replace("Bandara ", "").replace("Terminal ", "").replace(" Paman Haji", "")

func _petak(i: int) -> void:
	var q: Dictionary = m.peta.petak[i]
	var r := kotak_petak(i)
	var dasar := Gaya.KRIM
	match q.j:
		"start": dasar = Color("ffd9a8")
		"penjara": dasar = Color("ffe0b8")
		"masuk": dasar = Color("cfdcf2")
		"liburan": dasar = Color("cdeedd")
		"pajak": dasar = Color("fbd6d0")
		"berkah": dasar = Color("fbe7a1")
		"kartu": dasar = Color("ffe3bd") if q.t == "proyek" else Color("cfe4ec")
	var milik: int = m.s.milik[i]
	var b := StyleBoxFlat.new()
	b.bg_color = dasar if milik < 0 else dasar.lerp(Gaya.WARNA[m.s.pemain[milik].pion], 0.34)
	b.set_corner_radius_all(10)
	draw_style_box(b, r)
	if q.j == "tanah":
		var h := 34.0
		var g := StyleBoxFlat.new()
		g.bg_color = Color(m.peta.grup[q.g].warna)
		g.corner_radius_top_left = 10
		g.corner_radius_top_right = 10
		g.border_width_bottom = 4
		g.border_color = Gaya.TINTA
		draw_style_box(g, Rect2(r.position, Vector2(r.size.x, h)))
		var n: int = m.s.rumah[i]
		if n == 5:
			draw_texture_rect(Gaya.gambar("i_hotel"), Rect2(r.position + Vector2(r.size.x / 2 - 22, -8), Vector2(44, 44)), false)
		else:
			for k in n:
				draw_texture_rect(Gaya.gambar("i_rumah"), Rect2(r.position + Vector2(r.size.x / 2 + (k - n / 2.0) * 34.0, -4), Vector2(34, 34)), false)
		_teks(Gaya.tebal(), Rect2(r.position + Vector2(5, h + 2), Vector2(r.size.x - 10, r.size.y - h - 34)), nama_pendek(q), 25, Gaya.TINTA)
	else:
		var ik: String = {"kartu": q.get("t", ""), "stasiun": "stasiun", "utilitas": q.get("ikon", "")}.get(q.j, q.j)
		var uk := minf(r.size.y * 0.52, 78.0)
		draw_texture_rect(Gaya.gambar("i_" + ik), Rect2(Vector2(r.get_center().x - uk / 2, r.position.y + 6), Vector2(uk, uk)), false)
		var bawah := 30.0 if q.has("harga") else 4.0
		_teks(Gaya.tebal(), Rect2(Vector2(r.position.x + 4, r.position.y + uk + 6), Vector2(r.size.x - 8, r.size.y - uk - 6 - bawah)), nama_pendek(q), 23, Gaya.TINTA)
	if q.has("harga"):
		var t := Rect2(Vector2(r.position.x, r.end.y - 32), Vector2(r.size.x, 30))
		if milik >= 0:
			var w := StyleBoxFlat.new()
			w.bg_color = Gaya.WARNA[m.s.pemain[milik].pion]
			w.corner_radius_bottom_left = 10
			w.corner_radius_bottom_right = 10
			draw_style_box(w, Rect2(t.position, Vector2(t.size.x, 32)))
			var isi := "GADAI" if m.s.gadai[i] else "sewa " + Gaya.jt(m.sewa(i))
			if q.j == "utilitas" and not m.s.gadai[i]: isi = "sewa dadu"
			_teks(Gaya.tebal(), t, isi, 22, Color.WHITE)
		else:
			_teks(Gaya.tebal(), t, Gaya.jt(q.harga), 24, Color("8a4b1f"))
	if m.s.gadai[i]:
		var g2 := StyleBoxFlat.new()
		g2.bg_color = Color(0.1, 0.1, 0.1, 0.42)
		g2.set_corner_radius_all(10)
		draw_style_box(g2, Rect2(r.position, r.size - Vector2(0, 32)))

func _pion(p: int) -> void:
	var q: Dictionary = m.s.pemain[p]
	if q.bangkrut: return
	var t: Vector2 = letak[p]
	var besar := 27.0
	if p == aktif:
		besar = 33.0
		draw_circle(t, besar + 8 + 4 * sin(_denyut * 5.0), Color(1, 1, 1, 0.55))
	draw_circle(t + Vector2(0, 5), besar, Color(0, 0, 0, 0.35))
	draw_circle(t, besar, Gaya.TINTA)
	draw_circle(t, besar - 4, Gaya.WARNA[q.pion])
	draw_circle(t, besar - 8, Gaya.KRIM)
	var u := (besar - 6) * 1.6
	draw_texture_rect(Gaya.gambar("pion_%d" % q.pion), Rect2(t - Vector2(u, u) / 2, Vector2(u, u)), false)
	if q.penjara > 0:
		for x in [-11, 0, 11]:
			draw_line(t + Vector2(x, -21), t + Vector2(x, 21), Color("4b5760"), 5.0)
