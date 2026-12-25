class_name Bot
extends RefCounted
## Otak bot. gaya: 0 hati-hati, 1 biasa, 2 nekat.

const CADANGAN := [0.6, 0.35, 0.15] # uang jaga-jaga, dalam kali gaji awal

static func cadangan(m: Mesin, p: int) -> int:
	return int(m.s.gaji_awal * CADANGAN[m.s.pemain[p].gaya])

## Nilai properti i bagi pemain p.
static func nilai(m: Mesin, p: int, i: int) -> float:
	var q: Dictionary = m.peta.petak[i]
	var h: float = m.nilai_petak(i)
	var x := 1.0
	if q.j == "tanah":
		var ag := m.anggota(q.g)
		var punya := 0
		var lawan := {}
		for k in ag:
			if k == i:
				continue
			if m.s.milik[k] == p:
				punya += 1
			elif m.s.milik[k] >= 0:
				lawan[m.s.milik[k]] = lawan.get(m.s.milik[k], 0) + 1
		if punya == ag.size() - 1:
			x = 2.0
		elif punya > 0:
			x = 1.3
		for l in lawan.values():
			if l == ag.size() - 1:
				x = maxf(x, 1.4)
	elif q.j == "stasiun":
		var n := 0
		for k in m.milik_pemain(p):
			if m.peta.petak[k].j == "stasiun":
				n += 1
		x = 1.0 + 0.25 * n
	return h * x

## Harga yang diminta bot `m2` untuk menjual petak i ke p. 0 = tidak dijual.
static func harga_jual(m: Mesin, pemilik: int, i: int, p: int) -> int:
	var h: float = m.nilai_petak(i)
	var v := nilai(m, pemilik, i)
	var w := nilai(m, p, i)
	if v >= h * 1.9:
		return 0
	return Mesin.bulat(maxf(v * 1.25, h + (w - h) * 0.7))

## Menjalankan satu keputusan bot untuk pertanyaan teratas.
static func langkah(m: Mesin) -> void:
	var t := m.tunda()
	var p: int = t.p
	var q: Dictionary = m.s.pemain[p]
	var uang: int = q.uang
	var jaga := cadangan(m, p)
	match t.j:
		"pinjaman":
			_pinjaman(m, t, p)
		"lempar", "liburan", "roda", "berkah", "kartu":
			m.jawab({"a": "ok"})
		"penjara":
			if not q.bebas.is_empty():
				m.jawab({"a": "kartu"})
			elif uang > jaga + 2 * Mesin.DENDA_PENJARA and m.s.nomor < 40 * m.s.pemain.size():
				m.jawab({"a": "bayar"})
			else:
				m.jawab({"a": "lempar"})
		"phk":
			if uang >= Mesin.DENDA_PENJARA * 2:
				m.jawab({"a": "bayar"})
			elif not q.bebas.is_empty():
				m.jawab({"a": "kartu"})
			else:
				m.jawab({"a": "lempar"})
		"beli":
			var v := nilai(m, p, t.i)
			var sisa: int = uang - t.harga
			if sisa >= 0 and (sisa >= jaga or v > t.harga * 1.25):
				m.jawab({"a": "beli"})
			else:
				m.jawab({"a": "lelang"})
		"lelang":
			var batas: float = minf(nilai(m, p, t.i) * [0.75, 0.9, 1.05][q.gaya], uang - jaga * 0.5)
			var min_n := m.tawaran_minimal(t)
			if min_n <= batas:
				var n: int = Mesin.bulat(minf(batas, min_n + m.peta.petak[t.i].harga * 0.1 * m.rng.randf()))
				m.jawab({"a": "tawar", "n": maxi(n, min_n)})
			else:
				m.jawab({"a": "mundur"})
		"kpr":
			m.jawab({"a": "ambil" if q.gaya > 0 and t.harga < m.s.gaji_awal * 1.5 and m.total_utang(p) < q.gaji * 2 else "tidak"})
		"tawaran":
			var v: float = nilai(m, p, t.i) if t.has("i") else 400000.0
			m.jawab({"a": "terima" if t.n <= v * 0.95 and uang - t.n >= jaga * 0.5 else "tolak"})
		"tebus_aset":
			m.jawab({"a": "ambil" if nilai(m, p, t.i) >= t.n and uang - t.n >= jaga else "tidak"})
		"tak_laku":
			m.jawab({"a": "biarkan"})
		"tagihan":
			if uang >= t.n:
				m.jawab({"a": "bayar"})
			elif not _cari_uang(m, p):
				m.jawab({"a": "telat"})
		"krisis":
			if uang >= t.n:
				m.jawab({"a": "bayar"})
			elif not _cari_uang(m, p):
				var kurang: int = t.n - uang
				var batas: float = q.gaji * [0.5, 1.0, 2.0][q.gaya]
				if not q.phk and m.total_utang(p) + kurang < batas:
					m.kelola({"a": "pinjam", "n": Mesin.bulat(kurang / 0.9) + 2000})
				else:
					m.jawab({"a": "bangkrut"})
		"akhir":
			if not _urus(m, p):
				m.jawab({"a": "akhir"})
		_:
			push_error("Bot bingung: " + t.j)

static func _pinjaman(m: Mesin, t: Dictionary, p: int) -> void:
	var q: Dictionary = m.s.pemain[p]
	if q.gaya > 0 and not q.phk and m.total_utang(p) == 0 and q.uang < q.gaji * 0.8:
		for w in t.tawaran:
			var mau: float = {"bank": 0.6, "haji": 0.25, "online": 0.06}[w.jenis] * q.gaya
			if m.rng.randf() < mau:
				var n: int = q.gaji if w.jenis == "bank" else q.gaji / 2
				if w.maks > 0:
					n = mini(n, w.maks)
				if m.jawab({"a": "pinjam", "jenis": w.jenis, "n": n}) == "":
					return
	m.jawab({"a": "tidak"})

## Cari uang tunai: gadai dulu, lalu jual ke pemain lain. true bila ada tindakan.
static func _cari_uang(m: Mesin, p: int) -> bool:
	var pilih := -1
	for i in m.milik_pemain(p):
		if m.boleh_gadai(p, i) and (pilih < 0 or nilai(m, p, i) < nilai(m, p, pilih)):
			pilih = i
	if pilih >= 0:
		return m.kelola({"a": "gadai", "i": pilih}) == ""
	var t := m.tunda()
	if t.get("obral", 0) < 3:
		t["obral"] = t.get("obral", 0) + 1
		for i in m.milik_pemain(p):
			if m.s.rumah[i] > 0 and m.boleh_jual(p, i):
				return m.kelola({"a": "jual_bank", "i": i}) == ""
	return false

## Urusan akhir giliran: lunasi utang mahal, tebus, bangun, sesekali menjual.
static func _urus(m: Mesin, p: int) -> bool:
	var q: Dictionary = m.s.pemain[p]
	var jaga := cadangan(m, p)
	var lebih: int = q.uang - jaga
	for j in ["online", "haji"]:
		if q.utang.has(j) and lebih > 0:
			var n: int = mini(lebih, q.utang[j].sisa)
			if n >= 100000 or n == q.utang[j].sisa:
				return m.kelola({"a": "lunasi", "jenis": j, "n": n}) == ""
	var pilih := -1
	var nilai_pilih := 0.0
	for i in m.milik_pemain(p):
		if m.boleh_bangun(p, i) and m.harga_bangunan(i) <= lebih:
			var r: int = m.s.rumah[i]
			var tambah: float = m.peta.kali_sewa[r + 1] - m.peta.kali_sewa[r]
			var v: float = tambah * m.sewa(i) / m.peta.kali_sewa[r] / m.harga_bangunan(i)
			if v > nilai_pilih:
				nilai_pilih = v
				pilih = i
	if pilih >= 0:
		return m.kelola({"a": "bangun", "i": pilih}) == ""
	for i in m.milik_pemain(p):
		if m.s.gadai[i] and m.biaya_tebus(i) <= lebih:
			return m.kelola({"a": "tebus", "i": i}) == ""
	# Sesekali menawarkan tanah yang dibutuhkan pemain lain.
	var t := m.tunda()
	if not t.has("tawar") and m.rng.randf() < 0.12:
		t["tawar"] = true
		for i in m.milik_pemain(p):
			if m.peta.petak[i].j != "tanah" or not m.boleh_jual(p, i):
				continue
			for x in m.aktif():
				if x == p or nilai(m, x, i) < m.nilai_petak(i) * 1.9:
					continue
				var h := harga_jual(m, p, i, x)
				if h > 0 and m.s.pemain[x].uang >= h:
					return m.kelola({"a": "jual", "i": i, "ke": x, "n": h}) == ""
	return false
