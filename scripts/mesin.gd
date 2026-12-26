class_name Mesin
extends RefCounted
## Mesin aturan Papan Paman Haji. Tidak menyentuh tampilan sama sekali.
## Pemakaian: mulai(konf) -> ulangi { t = tunda(); jawab({...}) } sampai s.selesai.
## Setiap kejadian dicatat di `ev` supaya tampilan bisa menganimasikannya.

const TINGKAT := {
	"santai": {"untung": 0.70, "jaring": true},
	"normal": {"untung": 0.55, "jaring": true},
	"kejam": {"untung": 0.35, "jaring": false},
}
const JABATAN := ["Honorer", "Kontrak", "Tetap", "Staf Khusus", "Komisaris"]
const PANGKAT := ["III/a", "III/b", "III/c", "III/d", "IV/a", "IV/b", "IV/c", "IV/d", "IV/e"]
const USAHA := ["Lapak", "Kios", "Toko", "Punya Cabang", "Juragan"]
const TUKIN := 5000000.0 / 7785700.0 # bagian tunjangan dalam gaji PNS
const KGB := 0.03 # kenaikan gaji berkala PNS, tiap dua putaran
const KGB_BATAS := 1.3 # kenaikan berkala berhenti di sini (kali gaji awal), kenaikan pangkat tetap bisa
## Omzet wiraswasta tiap lewat Start: [dadu paling besar, persen omzet dasar, sebutan]
const OMZET := [[2, 0, "libur total"], [4, 50, "sepi"], [6, 75, "agak sepi"], [7, 100, "biasa"], [9, 125, "ramai"], [11, 160, "laris"], [12, 250, "laris manis"]]
const BUNGA := {"bank": 0.10, "kpr": 0.10, "haji": 0.20, "online": 0.30}
const CICIL := {"bank": 0.20, "kpr": 0.20, "haji": 0.20, "online": 0.25}
const NAMA_UTANG := {"bank": "Pinjaman Bank", "kpr": "KPR", "haji": "Pinjaman Paman Haji", "online": "Pinjaman Online"}
const PELUANG_BANK := 0.40
const PELUANG_HAJI := 0.60 # 50% lebih sering daripada bank
const POTONGAN_ONLINE := 0.10
const DENDA_PENJARA := 500000 # bawaan; peta boleh menggantinya
const PPH := [[1.0, 0.05], [3.0, 0.15], [6.0, 0.25], [12.0, 0.30], [1e9, 0.35]] # batas dalam kali gaji awal
const PPN := 0.12
## 12 juring roda Lapor Pajak
const RODA := [
	["lebih", 5], ["kurang", 5], ["lebih", 10], ["kurang", 10], ["lebih", 5], ["kurang", 15],
	["restitusi", 50], ["kurang", 5], ["lebih", 10], ["kurang", 10], ["lebih", 15], ["kurang", 15],
]
## 12 juring roda Berkah Paman: [jenis, persen, nama, tulisan di roda].
## "ambil" = persen dari isi brankas, "bayar" = persen dari gaji pemain saat itu (masuk brankas).
const BERKAH := [
	["ambil", 100, "Warisan Paman", "WARISAN"], ["bayar", 50, "Biaya Kampanye Paman", "KAMPANYE"],
	["ambil", 25, "Proyek Paman", "PROYEK"], ["bayar", 100, "Ganti Rugi Horeg", "HOREG"],
	["ambil", 50, "Pasar Rakyat Paman", "PASAR"], ["ambil", 10, "Hadiah THR Paman", "THR"],
	["bayar", 150, "Ganti Kerugian Bantuan Paman", "BANTUAN"], ["ambil", 25, "Proyek Paman", "PROYEK"],
	["bayar", 50, "Biaya Kampanye Paman", "KAMPANYE"], ["ambil", 50, "Pasar Rakyat Paman", "PASAR"],
	["bayar", 100, "Ganti Rugi Horeg", "HOREG"], ["ambil", 10, "Hadiah THR Paman", "THR"],
]
const KE_BRANKAS := -2 # tujuan bayar: brankas Paman. -1 = bank
const BOLEH_KELOLA := ["pinjaman", "lempar", "akhir", "krisis", "beli", "penjara", "phk", "tagihan"]
const NAMA_TUMPUKAN := {"proyek": "Proyek Paman Haji", "brankas": "Brankas Paman Haji", "jalanan": "Nasib Jalanan"}

var s: Dictionary = {}
var ev: Array = []
var peta: Dictionary
var kartu: Dictionary
var dek: Dictionary = {} # kartu per profesi, hanya papan Nusantara
var iklan: Dictionary
var rng := RandomNumberGenerator.new()

static func baca_json(jalur: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(jalur))

static func rp(n: int) -> String:
	var neg := n < 0
	var t := str(absi(n))
	var o := ""
	while t.length() > 3:
		o = "." + t.right(3) + o
		t = t.left(t.length() - 3)
	return ("-Rp" if neg else "Rp") + t + o

static func bulat(x: float) -> int:
	return int(round(x / 1000.0)) * 1000

# ------------------------------------------------------------------ persiapan

func denda() -> int:
	return int(peta.get("denda", DENDA_PENJARA))

func liburan_kali() -> int:
	return int(peta.get("liburan", 100000))

func _muat_data(nama_peta: String) -> void:
	peta = baca_json("res://data/peta/%s.json" % nama_peta)
	kartu = baca_json("res://data/kartu/%s.json" % nama_peta)
	dek = {}
	if kartu.has("pns"):
		dek = kartu
		kartu = dek.pns
	var klg := baca_json("res://data/kartu/keluarga.json") # kartu keluarga ikut di semua papan
	for k in (dek.values() if not dek.is_empty() else [kartu]):
		for t in klg:
			for sisi in klg[t]:
				k[t][sisi].append_array(klg[t][sisi])
	iklan = baca_json("res://data/pinjaman.json")
	for p in peta.petak:
		if p.has("harga"):
			p.harga = int(p.harga)

func mulai(k: Dictionary) -> void:
	_muat_data(k.get("peta", "jakarta"))
	if k.has("benih"):
		rng.seed = int(k.benih)
	else:
		rng.randomize()
	var modal: int = int(k.modal) if int(k.get("modal", 0)) > 0 else int(peta.umr)
	var modal_wira := modal
	if not dek.is_empty():
		modal = int(peta.umr)
		modal_wira = int(k.get("modal_wira", 10000000))
	var n: int = peta.petak.size()
	s = {
		"versi": 2, "peta": k.get("peta", "jakarta"), "tingkat": k.get("tingkat", "normal"),
		"menit": int(k.get("menit", 60)), "waktu": 0.0, "gaji_awal": modal,
		"pemain": [], "milik": [], "rumah": [], "gadai": [], "rumah_bank": 32, "hotel_bank": 12,
		"giliran": 0, "nomor": 0, "kembar": 0, "lagi": false, "dadu": [1, 1], "brankas": modal,
		"tumpukan": {}, "antre": [], "tunda": [], "riwayat": [], "selesai": false, "peringkat": [],
	}
	for i in n:
		s.milik.append(-1)
		s.rumah.append(0)
		s.gadai.append(false)
	for d in k.pemain:
		s.pemain.append({
			"nama": d.nama, "bot": d.get("bot", false), "pion": d.get("pion", s.pemain.size()),
			"gaya": d.get("gaya", rng.randi_range(0, 2)),
			"kerja": "umum" if dek.is_empty() else d.get("kerja", "pns"), "putaran": 0, "teguran": 0, "potong": 0, "potong_n": 0,
			"uang": modal_wira if d.get("kerja", "") == "wira" and not dek.is_empty() else modal, "gaji": modal, "jabatan": 0, "pos": 0, "penjara": 0,
			"phk": false, "phk_coba": 0, "utang": {}, "cicil": [], "bebas": [], "bangkrut": false, "urut_keluar": 0,
		})
	s.giliran = rng.randi_range(0, s.pemain.size() - 1)
	s.antre = [{"l": "giliran"}]
	maju()

func simpan() -> Dictionary:
	s["rng"] = rng.state
	s["benih"] = rng.seed
	return s.duplicate(true)

func muat(d: Dictionary) -> void:
	s = d.duplicate(true)
	_muat_data(s.peta)
	rng.seed = s.benih
	rng.state = s.rng
	ev.clear()

func kerja(p: int) -> String:
	return s.pemain[p].get("kerja", "umum")

## Tumpukan kartu sesuai profesi pemain.
func kartu_untuk(p: int) -> Dictionary:
	return dek.get(kerja(p), kartu)

func daftar_jabatan(p: int) -> Array:
	return {"pns": PANGKAT, "wira": USAHA}.get(kerja(p), JABATAN)

func nama_jabatan(p: int) -> String:
	return ("PNS " if kerja(p) == "pns" else "") + daftar_jabatan(p)[s.pemain[p].jabatan]

func sebut_gaji(p: int) -> String:
	return "omzet" if kerja(p) == "wira" else "gaji"

# ------------------------------------------------------------------ pertanyaan

func tunda() -> Dictionary:
	return s.tunda.back() if s.tunda.size() > 0 else {}

func aktif() -> Array:
	var o := []
	for i in s.pemain.size():
		if not s.pemain[i].bangkrut:
			o.append(i)
	return o

func anggota(g: String) -> Array:
	var o := []
	for i in peta.petak.size():
		if peta.petak[i].get("g", "") == g:
			o.append(i)
	return o

func punya_paket(p: int, g: String) -> bool:
	for i in anggota(g):
		if s.milik[i] != p:
			return false
	return true

func harga_bangunan(i: int) -> int:
	return bulat(peta.petak[i].harga * peta.bangunan)

func nilai_petak(i: int) -> int:
	var h: int = peta.petak[i].harga
	if s.gadai[i]:
		h = h / 2
	return h + s.rumah[i] * (harga_bangunan(i) if s.rumah[i] > 0 else 0)

func milik_pemain(p: int) -> Array:
	var o := []
	for i in s.milik.size():
		if s.milik[i] == p:
			o.append(i)
	return o

func jumlah_bangunan(p: int) -> int:
	var n := 0
	for i in milik_pemain(p):
		n += s.rumah[i]
	return n

func total_aset(p: int) -> int:
	var n: int = s.pemain[p].uang
	for i in milik_pemain(p):
		n += nilai_petak(i)
	return n

func total_utang(p: int) -> int:
	var n := 0
	for j in s.pemain[p].utang:
		n += s.pemain[p].utang[j].sisa
	for c in s.pemain[p].cicil:
		n += c.n * c.jumlah
	return n

func kekayaan(p: int) -> int:
	return total_aset(p) - total_utang(p)

func jadi_jaminan(i: int) -> bool:
	var p: int = s.milik[i]
	if p < 0:
		return false
	for j in s.pemain[p].utang:
		if s.pemain[p].utang[j].get("jaminan", -1) == i:
			return true
	return false

func sewa(i: int, dadu := 7) -> int:
	var q: Dictionary = peta.petak[i]
	var p: int = s.milik[i]
	match q.j:
		"tanah":
			var dasar: float = q.harga * peta.grup[q.g].sewa
			var r: int = s.rumah[i]
			var x: float = dasar * peta.kali_sewa[r]
			if r == 0 and p >= 0 and punya_paket(p, q.g):
				x *= 2.0
			return bulat(x)
		"stasiun", "utilitas":
			var n := 0
			for k in milik_pemain(p):
				if peta.petak[k].j == q.j:
					n += 1
			n = maxi(n, 1)
			if q.j == "stasiun":
				return int(peta.stasiun_sewa[n - 1])
			return int(peta.utilitas_kali[n - 1]) * dadu
	return 0

func boleh_bangun(p: int, i: int) -> bool:
	var q: Dictionary = peta.petak[i]
	if q.j != "tanah" or s.milik[i] != p or s.gadai[i] or s.rumah[i] >= 5 or not punya_paket(p, q.g):
		return false
	for k in anggota(q.g):
		if s.gadai[k] or s.rumah[k] < s.rumah[i]:
			return false
	return (s.hotel_bank > 0) if s.rumah[i] == 4 else (s.rumah_bank > 0)

func boleh_gadai(p: int, i: int) -> bool:
	return s.milik[i] == p and not s.gadai[i] and s.rumah[i] == 0 and not jadi_jaminan(i)

func boleh_jual(p: int, i: int) -> bool:
	return s.milik[i] == p and not jadi_jaminan(i)

func biaya_tebus(i: int) -> int:
	return bulat(peta.petak[i].harga * 0.5 * 1.1)

func pph(p: int) -> int:
	var uang: float = s.pemain[p].uang
	var awal: float = s.gaji_awal
	var bawah := 0.0
	var n := 0.0
	for b in PPH:
		var atas: float = b[0] * awal
		if uang > bawah:
			n += (minf(uang, atas) - bawah) * b[1]
		bawah = atas
	return bulat(n)

func ppn(p: int) -> int:
	var n := 0
	for i in milik_pemain(p):
		if s.rumah[i] > 0:
			n += s.rumah[i] * harga_bangunan(i)
	return bulat(n * PPN)

func tarif_properti(n: int) -> float:
	if n <= 0: return 0.0
	if n <= 4: return 0.005
	if n <= 9: return 0.01
	if n <= 14: return 0.015
	return 0.005

func nama(p: int) -> String:
	return s.pemain[p].nama if p >= 0 else "Bank"

func nama_tujuan(ke: int) -> String:
	return "Brankas Paman" if ke == KE_BRANKAS else nama(ke)

# ------------------------------------------------------------------ alur

func catat(jenis: String, d := {}) -> void:
	d["e"] = jenis
	ev.append(d)
	if d.has("teks"):
		s.riwayat.append(d.teks)
		if s.riwayat.size() > 300:
			s.riwayat.pop_front()

func sisip(langkah: Array) -> void:
	s.antre = langkah + s.antre

func tanya(d: Dictionary) -> void:
	s.tunda.append(d)

func tutup() -> void:
	s.tunda.pop_back()

func maju() -> void:
	var pagar := 0
	while s.tunda.is_empty() and not s.selesai and not s.antre.is_empty():
		pagar += 1
		if pagar > 2000:
			push_error("Alur macet")
			return
		var l: Dictionary = s.antre.pop_front()
		if l.has("p") and l.p >= 0 and s.pemain[l.p].bangkrut:
			if l.l == "tebus_aset":
				_kosongkan(l.i)
			continue
		call("_l_" + l.l, l)

func tambah(p: int, n: int) -> void:
	s.pemain[p].uang += n

func _l_giliran(_l: Dictionary) -> void:
	if s.menit > 0 and s.waktu >= s.menit * 60.0:
		catat("waktu_habis", {"teks": "Waktu habis! Harta dihitung."})
		_akhiri()
		return
	s.nomor += 1
	s.kembar = 0
	s.lagi = false
	var p: int = s.giliran
	catat("giliran", {"p": p})
	s.antre = [{"l": "pinjaman", "p": p}, {"l": "siap", "p": p}, {"l": "lanjut"}]

func _l_lanjut(_l: Dictionary) -> void:
	var n: int = s.pemain.size()
	var g: int = s.giliran
	for k in n:
		g = (g + 1) % n
		if not s.pemain[g].bangkrut:
			break
	s.giliran = g
	s.antre = [{"l": "giliran"}]

func _l_pinjaman(l: Dictionary) -> void:
	var tw := tawaran_pinjaman(l.p)
	tanya({"j": "pinjaman", "p": l.p, "tawaran": tw})

func tawaran_pinjaman(p: int) -> Array:
	var o := []
	var u: Dictionary = s.pemain[p].utang
	var jam := _jaminan_terbaik(p)
	var bank_ok: bool = not u.has("bank") or u.bank.sisa <= u.bank.pokok * 0.1
	if bank_ok and jam >= 0 and rng.randf() < PELUANG_BANK:
		o.append(_iklan("bank", {"maks": bulat(peta.petak[jam].harga * 0.7), "jaminan": jam}))
	if not u.has("haji") and rng.randf() < PELUANG_HAJI:
		o.append(_iklan("haji", {"maks": s.pemain[p].gaji * 2}))
	o.append(_iklan("online", {"maks": 0}))
	return o

func _iklan(j: String, d: Dictionary) -> Dictionary:
	var v: Array = iklan[j][rng.randi_range(0, iklan[j].size() - 1)]
	d["jenis"] = j
	d["judul"] = v[0]
	d["rayuan"] = v[1]
	return d

func _jaminan_terbaik(p: int) -> int:
	var b := -1
	for i in milik_pemain(p):
		if s.gadai[i] or jadi_jaminan(i):
			continue
		if b < 0 or peta.petak[i].harga > peta.petak[b].harga:
			b = i
	return b

func _beri_pinjaman(p: int, jenis: String, jumlah: int, jaminan := -1) -> void:
	var u: Dictionary = s.pemain[p].utang
	if not u.has(jenis):
		u[jenis] = {"pokok": 0, "sisa": 0, "telat": 0, "jaminan": -1}
	u[jenis].pokok = u[jenis].sisa + jumlah
	u[jenis].sisa += jumlah
	if jaminan >= 0:
		u[jenis].jaminan = jaminan
	var cair := jumlah
	if jenis == "online":
		cair = bulat(jumlah * (1.0 - POTONGAN_ONLINE))
	tambah(p, cair)
	catat("pinjam", {"p": p, "jenis": jenis, "n": cair, "teks": "%s mengambil %s %s, cair %s." % [nama(p), NAMA_UTANG[jenis], rp(jumlah), rp(cair)]})

func _l_siap(l: Dictionary) -> void:
	tanya({"j": "penjara" if s.pemain[l.p].penjara > 0 else "lempar", "p": l.p})

func _kocok() -> void:
	s.dadu = [rng.randi_range(1, 6), rng.randi_range(1, 6)]

func _l_cek_ulang(l: Dictionary) -> void:
	if s.lagi and s.pemain[l.p].penjara == 0:
		s.lagi = false
		tanya({"j": "lempar", "p": l.p, "ulang": true})
	else:
		tanya({"j": "akhir", "p": l.p})

func _l_jalan(l: Dictionary) -> void:
	var q: Dictionary = s.pemain[l.p]
	var dari: int = q.pos
	var n: int = peta.petak.size()
	q.pos = (dari + l.n) % n
	catat("jalan", {"p": l.p, "dari": dari, "n": l.n})
	if dari + l.n >= n:
		sisip([{"l": "start", "p": l.p, "kali": l.get("kali", 1)}])

func _l_start(l: Dictionary) -> void:
	catat("start", {"p": l.p})
	var o := [{"l": "gaji", "p": l.p, "kali": l.kali}, {"l": "pajak_properti", "p": l.p}]
	for j in ["bank", "kpr", "haji", "online"]:
		o.append({"l": "bunga", "p": l.p, "jenis": j})
	o.append({"l": "cicilan", "p": l.p})
	sisip(o)

func _l_gaji(l: Dictionary) -> void:
	var q: Dictionary = s.pemain[l.p]
	if q.phk:
		tanya({"j": "phk", "p": l.p, "kali": l.kali})
		return
	var n: int = q.gaji * l.kali
	var dobel := " (dobel karena mutasi)" if l.kali > 1 else ""
	match kerja(l.p):
		"pns":
			q.putaran += 1
			if q.putaran % 2 == 0 and q.gaji < s.gaji_awal * KGB_BATAS:
				q.gaji = mini(bulat(q.gaji * (1.0 + KGB)), bulat(s.gaji_awal * KGB_BATAS))
				catat("berkala", {"p": l.p, "teks": "Kenaikan gaji berkala! Gaji %s naik 3%% menjadi %s." % [nama(l.p), rp(q.gaji)]})
			n = q.gaji * l.kali
			if q.potong_n > 0:
				var x := bulat(q.gaji * TUKIN * q.potong / 100.0) * int(l.kali)
				n -= x
				q.potong_n -= 1
				dobel += ". Tunjangan dipotong %d%%, sisa %d putaran" % [q.potong, q.potong_n]
				if q.potong_n == 0:
					q.potong = 0
		"wira":
			var d := [rng.randi_range(1, 6), rng.randi_range(1, 6)]
			var o: Array = OMZET[-1]
			for x in OMZET:
				if d[0] + d[1] <= x[0]:
					o = x
					break
			n = bulat(q.gaji * o[1] / 100.0) * int(l.kali)
			catat("dadu", {"p": l.p, "d": d, "omzet": true})
			tambah(l.p, n)
			catat("gaji", {"p": l.p, "n": n, "teks": "Usaha %s %s: omzet %d%%, dapat %s%s." % [nama(l.p), o[2], o[1], rp(n), " (dobel karena pindah)" if l.kali > 1 else ""]})
			return
	tambah(l.p, n)
	catat("gaji", {"p": l.p, "n": n, "teks": "%s gajian %s%s." % [nama(l.p), rp(n), dobel]})

func _kerja_lagi(p: int, kali: int) -> void:
	var q: Dictionary = s.pemain[p]
	q.phk = false
	q.phk_coba = 0
	q.gaji = s.gaji_awal
	q.jabatan = 0
	catat("kerja", {"p": p, "teks": ("%s buka usaha lagi, mulai dari %s." if kerja(p) == "wira" else "%s dapat kerja lagi, mulai dari %s.") % [nama(p), daftar_jabatan(p)[0]]})
	sisip([{"l": "gaji", "p": p, "kali": kali}])

func _l_pajak_properti(l: Dictionary) -> void:
	var m := milik_pemain(l.p)
	var nilai := 0
	for i in m:
		nilai += nilai_petak(i)
	var t := tarif_properti(m.size())
	var n := bulat(nilai * t)
	if n > 0:
		sisip([{"l": "bayar", "p": l.p, "ke": -1, "n": n, "alasan": "Pajak properti %s%% (%d properti)" % [str(t * 100.0).replace(".", ","), m.size()]}])

func _l_bunga(l: Dictionary) -> void:
	var u: Dictionary = s.pemain[l.p].utang
	if not u.has(l.jenis):
		return
	var d: Dictionary = u[l.jenis]
	var b := maxi(bulat(d.sisa * BUNGA[l.jenis]), 1000)
	d.sisa += b
	var bill := mini(d.sisa, b + bulat(d.pokok * CICIL[l.jenis]))
	if s.pemain[l.p].uang >= bill:
		_bayar_utang(l.p, l.jenis, bill)
	else:
		tanya({"j": "tagihan", "p": l.p, "jenis": l.jenis, "n": bill})

func _bayar_utang(p: int, jenis: String, n: int) -> void:
	var u: Dictionary = s.pemain[p].utang
	n = mini(n, u[jenis].sisa)
	tambah(p, -n)
	u[jenis].sisa -= n
	catat("bayar", {"p": p, "ke": -1, "n": n, "alasan": "Cicilan " + NAMA_UTANG[jenis], "teks": "%s membayar %s %s, sisa %s." % [nama(p), NAMA_UTANG[jenis], rp(n), rp(u[jenis].sisa)]})
	if u[jenis].sisa <= 0:
		u.erase(jenis)
		catat("lunas", {"p": p, "jenis": jenis, "teks": "%s lunas! %s bebas dari %s." % ["Alhamdulillah", nama(p), NAMA_UTANG[jenis]]})

func _telat(p: int, jenis: String) -> void:
	var u: Dictionary = s.pemain[p].utang
	var d: Dictionary = u[jenis]
	d.telat += 1
	match jenis:
		"bank", "kpr":
			var i: int = d.jaminan
			u.erase(jenis)
			if i >= 0 and s.milik[i] == p:
				_sita(p, i, "Bank")
		"haji":
			if d.telat >= 3:
				var i := _termahal(p)
				if i >= 0:
					u.erase("haji")
					_sita(p, i, "Paman Haji")
				else:
					var n: int = mini(s.pemain[p].uang, d.sisa)
					if n > 0:
						_bayar_utang(p, "haji", n)
			else:
				catat("telat", {"p": p, "jenis": jenis, "teks": "%s telat ke Paman Haji (%d dari 3). Buku kecilnya dicatat." % [nama(p), d.telat]})
		"online":
			var n: int = mini(s.pemain[p].uang, d.sisa)
			catat("telat", {"p": p, "jenis": jenis, "teks": "Penagih pinjol menguras %s dari %s." % [rp(n), nama(p)]})
			if n > 0:
				_bayar_utang(p, "online", n)
			if u.has("online") and u.online.telat >= 2:
				while u.has("online"):
					var i := _termahal(p)
					if i < 0:
						catat("galbay", {"p": p, "teks": "%s gagal bayar pinjol. Tidak ada lagi yang bisa disita." % nama(p)})
						_bangkrut(p, -1)
						return
					var v: int = nilai_petak(i) / 2
					_sita(p, i, "Penagih pinjol")
					u.online.sisa -= v
					if u.online.sisa <= 0:
						u.erase("online")

func _termahal(p: int) -> int:
	var b := -1
	for i in milik_pemain(p):
		if jadi_jaminan(i):
			continue
		if b < 0 or nilai_petak(i) > nilai_petak(b):
			b = i
	return b

func _sita(p: int, i: int, oleh: String) -> void:
	_kosongkan(i)
	catat("sita", {"p": p, "i": i, "teks": "%s menyita %s dari %s." % [oleh, peta.petak[i].nama, nama(p)]})

func _kosongkan(i: int) -> void:
	_buang_bangunan(i)
	s.milik[i] = -1
	s.gadai[i] = false

func _buang_bangunan(i: int) -> void:
	if s.rumah[i] == 5:
		s.hotel_bank += 1
	else:
		s.rumah_bank += s.rumah[i]
	s.rumah[i] = 0

func _l_cicilan(l: Dictionary) -> void:
	var o := []
	var sisa := []
	for c in s.pemain[l.p].cicil:
		o.append({"l": "bayar", "p": l.p, "ke": -1, "n": c.jumlah, "alasan": "Cicilan " + c.get("alasan", "pinjol pakai KTP-mu")})
		c.n -= 1
		if c.n > 0:
			sisa.append(c)
	s.pemain[l.p].cicil = sisa
	sisip(o)

func _l_bayar(l: Dictionary) -> void:
	if l.ke >= 0 and s.pemain[l.ke].bangkrut:
		l.ke = -1
	if l.n <= 0:
		return
	if s.pemain[l.p].uang < l.n:
		tanya({"j": "krisis", "p": l.p, "ke": l.ke, "n": l.n, "alasan": l.alasan})
		return
	tambah(l.p, -l.n)
	if l.ke >= 0:
		tambah(l.ke, l.n)
	elif l.ke == KE_BRANKAS:
		s.brankas += l.n
	catat("bayar", {"p": l.p, "ke": l.ke, "n": l.n, "alasan": l.alasan, "teks": "%s membayar %s ke %s: %s." % [nama(l.p), rp(l.n), nama_tujuan(l.ke), l.alasan]})

func _dapat(p: int, n: int, alasan: String) -> void:
	tambah(p, n)
	catat("dapat", {"p": p, "n": n, "alasan": alasan, "teks": "%s mendapat %s: %s." % [nama(p), rp(n), alasan]})

func _l_mendarat(l: Dictionary) -> void:
	var p: int = l.p
	var i: int = s.pemain[p].pos
	var q: Dictionary = peta.petak[i]
	catat("mendarat", {"p": p, "i": i})
	match q.j:
		"tanah", "stasiun", "utilitas":
			var m: int = s.milik[i]
			if m == -1:
				tanya({"j": "beli", "p": p, "i": i, "harga": q.harga})
			elif m == p:
				var o := [{"l": "kartu", "p": p, "t": "jalanan"}]
				if q.j == "tanah" and s.rumah[i] == 0 and not s.gadai[i] and not jadi_jaminan(i) and not s.pemain[p].utang.has("kpr") and s.rumah_bank > 0:
					o.push_front({"l": "kpr", "p": p, "i": i})
				sisip(o)
			elif s.gadai[i]:
				sisip([{"l": "kartu", "p": p, "t": "jalanan"}])
			else:
				sisip([{"l": "bayar", "p": p, "ke": m, "n": sewa(i, s.dadu[0] + s.dadu[1]), "alasan": "Sewa " + q.nama}])
		"kartu":
			sisip([{"l": "kartu", "p": p, "t": q.t}])
		"pajak":
			sisip([
				{"l": "bayar", "p": p, "ke": -1, "n": pph(p), "alasan": "PPh"},
				{"l": "bayar", "p": p, "ke": -1, "n": ppn(p), "alasan": "PPN bangunan"},
				{"l": "roda", "p": p}])
		"masuk":
			_masuk_penjara(p)
		"liburan":
			tanya({"j": "liburan", "p": p})
		"berkah":
			tanya({"j": "berkah", "p": p})

func _masuk_penjara(p: int) -> void:
	for i in peta.petak.size():
		if peta.petak[i].j == "penjara":
			s.pemain[p].pos = i
	s.pemain[p].penjara = 1
	s.lagi = false
	catat("penjara", {"p": p, "teks": "%s masuk penjara." % nama(p)})

func _l_kpr(l: Dictionary) -> void:
	var t := _iklan("kpr", {"i": l.i, "p": l.p, "harga": harga_bangunan(l.i)})
	t["j"] = "kpr"
	tanya(t)

func _l_roda(l: Dictionary) -> void:
	tanya({"j": "roda", "p": l.p})

# ------------------------------------------------------------------ kartu

func _l_kartu(l: Dictionary) -> void:
	var sisi := "untung" if rng.randf() < TINGKAT[s.tingkat].untung else "rugi"
	var kunci: String = l.t + "_" + sisi
	var krt := kartu_untuk(l.p)
	if not dek.is_empty():
		kunci = kerja(l.p) + "_" + kunci
	if not s.tumpukan.has(kunci) or s.tumpukan[kunci].is_empty():
		var a := range(krt[l.t][sisi].size())
		for i in range(a.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var x = a[i]
			a[i] = a[j]
			a[j] = x
		s.tumpukan[kunci] = a
	var idx: int = s.tumpukan[kunci].pop_back()
	var c: Dictionary = krt[l.t][sisi][idx]
	if c.e[0][0] == "bebas" and _bebas_dipegang(l.t):
		sisip([l]) # kartunya sedang dipegang pemain, ambil yang lain
		return
	catat("kartu", {"p": l.p, "t": l.t, "teks": "%s membuka %s: %s." % [nama(l.p), NAMA_TUMPUKAN[l.t], c.t]})
	tanya({"j": "kartu", "p": l.p, "t": l.t, "sisi": sisi, "id": idx, "judul": c.t, "isi": c.x})

func _bebas_dipegang(t: String) -> bool:
	for q in s.pemain:
		if t in q.bebas:
			return true
	return false

func _persen(x: float) -> int:
	return bulat(s.gaji_awal * x / 100.0)

func _rugi(p: int, n: int) -> int:
	if TINGKAT[s.tingkat].jaring:
		n = mini(n, bulat(s.pemain[p].uang * 0.5))
	return n

func _efek(p: int, t: String, c: Dictionary) -> void:
	var o := []
	for e in c.e:
		match e[0]:
			"uang":
				if e[1] > 0:
					_dapat(p, _persen(e[1]), c.t)
				else:
					o.append({"l": "bayar", "p": p, "ke": -1, "n": _rugi(p, _persen(-e[1])), "alasan": c.t})
			"terima_semua":
				for x in aktif():
					if x != p:
						o.append({"l": "bayar", "p": x, "ke": p, "n": _rugi(x, _persen(e[1])), "alasan": c.t})
			"bayar_semua":
				var lain := aktif()
				lain.erase(p)
				var total := _rugi(p, _persen(e[1]) * lain.size())
				for x in lain:
					o.append({"l": "bayar", "p": p, "ke": x, "n": bulat(float(total) / lain.size()), "alasan": c.t})
			"per_bangunan":
				o.append({"l": "bayar", "p": p, "ke": -1, "n": _rugi(p, _persen(-e[1]) * jumlah_bangunan(p)), "alasan": c.t})
			"penjara":
				_masuk_penjara(p)
			"bebas":
				s.pemain[p].bebas.append(t)
			"naik":
				_naik(p)
			"phk":
				s.pemain[p].phk = true
				s.pemain[p].phk_coba = 0
				catat("phk", {"p": p, "teks": ("Usaha %s tutup sementara. Omzet berhenti." if kerja(p) == "wira" else "%s kena PHK. Gaji berhenti.") % nama(p)})
			"disiplin":
				_disiplin(p, e[1])
			"mutasi":
				var calon := []
				for i in peta.petak.size():
					if peta.petak[i].j == "tanah" and i != s.pemain[p].pos:
						calon.append(i)
				var tuju: int = calon[rng.randi_range(0, calon.size() - 1)]
				var n: int = posmod(tuju - s.pemain[p].pos, peta.petak.size())
				catat("mutasi", {"p": p, "i": tuju, "teks": ("%s pindah lokasi ke %s." if kerja(p) == "wira" else "%s dimutasi ke %s.") % [nama(p), peta.petak[tuju].nama]})
				o.append({"l": "jalan", "p": p, "n": n, "kali": 2})
				o.append({"l": "mendarat", "p": p})
			"gusur":
				var b := []
				for i in milik_pemain(p):
					if s.rumah[i] > 0 and s.rumah[i] < 5:
						b.append(i)
				if b.is_empty():
					catat("aman", {"p": p, "teks": "%s tidak punya rumah. Penggusur pulang." % nama(p)})
				else:
					var i: int = b[rng.randi_range(0, b.size() - 1)]
					s.rumah[i] -= 1
					s.rumah_bank += 1
					catat("bangunan", {"i": i, "teks": "Satu rumah di %s digusur." % peta.petak[i].nama})
					_dapat(p, _persen(e[1]), "Ganti rugi seadanya")
			"audit":
				var k := -1
				for x in aktif():
					if k < 0 or s.pemain[x].uang > s.pemain[k].uang:
						k = x
				o.append({"l": "bayar", "p": k, "ke": -1, "n": bulat(s.pemain[k].uang * e[1] / 100.0), "alasan": c.t})
			"pinjol":
				s.pemain[p].cicil.append({"n": int(e[3]), "jumlah": _persen(e[2]), "alasan": c.t})
				if e[1] > 0:
					_dapat(p, _persen(e[1]), c.t)
	sisip(o)

## Hukuman disiplin PNS, meniru tingkatan PP 94/2021. Teguran ketiga naik jadi hukuman sedang.
func _disiplin(p: int, tingkat: String) -> void:
	var q: Dictionary = s.pemain[p]
	if tingkat == "ringan":
		q.teguran += 1
		if q.teguran < 3:
			catat("disiplin", {"p": p, "teks": "%s dapat teguran %s (%d dari 3)." % [nama(p), ["lisan", "tertulis"][q.teguran - 1], q.teguran]})
			return
		q.teguran = 0
	var berat := tingkat == "berat"
	var n := 2 if berat else rng.randi_range(1, 3)
	q.potong = maxi(q.potong, 100 if berat else 25)
	q.potong_n = maxi(q.potong_n, n)
	catat("disiplin", {"p": p, "teks": ("%s dibebaskan dari jabatan. Tanpa tunjangan %d putaran." if berat else "%s kena hukuman disiplin sedang. Tunjangan dipotong 25%% selama %d putaran.") % [nama(p), q.potong_n]})

func _naik(p: int) -> void:
	var q: Dictionary = s.pemain[p]
	if q.phk:
		q.phk = false
		q.phk_coba = 0
		q.gaji = s.gaji_awal
		q.jabatan = 0
	var x := rng.randi_range(5, 30)
	q.gaji = mini(bulat(q.gaji * (1.0 + x / 100.0)), s.gaji_awal * (2 if kerja(p) == "pns" else 3))
	q.jabatan = mini(q.jabatan + 1, daftar_jabatan(p).size() - 1)
	catat("naik", {"p": p, "x": x, "teks": "%s jadi %s. %s naik %d%% menjadi %s." % [nama(p), nama_jabatan(p), "Omzet dasar" if kerja(p) == "wira" else "Gaji", x, rp(q.gaji)]})

# ------------------------------------------------------------------ jawaban

## Menjawab pertanyaan teratas. Mengembalikan "" bila sah, atau pesan kesalahan.
func jawab(a: Dictionary) -> String:
	var t := tunda()
	if t.is_empty():
		return "Tidak ada yang perlu dijawab"
	var r: String = call("_j_" + t.j, t, a)
	if r == "":
		maju()
	return r

func _j_pinjaman(t: Dictionary, a: Dictionary) -> String:
	if a.a == "pinjam":
		for w in t.tawaran:
			if w.jenis != a.jenis:
				continue
			var n := bulat(a.n)
			if n <= 0:
				return "Isi jumlah pinjaman dulu"
			if w.maks > 0 and n > w.maks:
				return "Paling banyak " + rp(w.maks)
			_beri_pinjaman(t.p, w.jenis, n, w.get("jaminan", -1))
			if w.jenis != "online":
				t.tawaran.erase(w)
			return ""
		return "Penawaran itu sudah tidak ada"
	tutup()
	return ""

func _j_lempar(t: Dictionary, _a: Dictionary) -> String:
	tutup()
	_kocok()
	var kembar: bool = s.dadu[0] == s.dadu[1]
	catat("dadu", {"p": t.p, "d": s.dadu.duplicate()})
	if kembar:
		s.kembar += 1
		if s.kembar >= 3:
			catat("ngebut", {"p": t.p, "teks": "%s tiga kali dadu kembar. Ditilang!" % nama(t.p)})
			_masuk_penjara(t.p)
			sisip([{"l": "cek_ulang", "p": t.p}])
			return ""
	s.lagi = kembar
	_langkah_jalan(t.p)
	return ""

func _langkah_jalan(p: int) -> void:
	sisip([{"l": "jalan", "p": p, "n": s.dadu[0] + s.dadu[1]}, {"l": "mendarat", "p": p}, {"l": "cek_ulang", "p": p}])

func _j_penjara(t: Dictionary, a: Dictionary) -> String:
	var q: Dictionary = s.pemain[t.p]
	match a.a:
		"bayar":
			if q.uang < denda():
				return "Uangmu belum cukup"
			tutup()
			q.penjara = 0
			sisip([{"l": "bayar", "p": t.p, "ke": KE_BRANKAS, "n": denda(), "alasan": "Tebusan penjara"}, {"l": "siap", "p": t.p}])
		"kartu":
			if q.bebas.is_empty():
				return "Tidak punya kartu bebas penjara"
			tutup()
			q.bebas.pop_back()
			q.penjara = 0
			catat("bebas", {"p": t.p, "teks": "%s bebas pakai kartu." % nama(t.p)})
			sisip([{"l": "siap", "p": t.p}])
		_:
			tutup()
			_kocok()
			catat("dadu", {"p": t.p, "d": s.dadu.duplicate()})
			s.lagi = false
			if s.dadu[0] == s.dadu[1]:
				q.penjara = 0
				catat("bebas", {"p": t.p, "teks": "%s dapat dadu kembar dan bebas." % nama(t.p)})
				_langkah_jalan(t.p)
			elif q.penjara >= 3:
				q.penjara = 0
				_langkah_jalan(t.p)
				sisip([{"l": "bayar", "p": t.p, "ke": KE_BRANKAS, "n": denda(), "alasan": "Tebusan penjara"}])
			else:
				q.penjara += 1
				catat("gagal", {"p": t.p, "teks": "%s belum dapat dadu kembar." % nama(t.p)})
				sisip([{"l": "cek_ulang", "p": t.p}])
	return ""

func _j_phk(t: Dictionary, a: Dictionary) -> String:
	var q: Dictionary = s.pemain[t.p]
	match a.a:
		"bayar":
			if q.uang < denda():
				return "Uangmu belum cukup"
			tutup()
			_kerja_lagi(t.p, t.kali)
			sisip([{"l": "bayar", "p": t.p, "ke": -1, "n": denda(), "alasan": "Biaya buka usaha lagi" if kerja(t.p) == "wira" else "Biaya melamar kerja"}])
		"kartu":
			if q.bebas.is_empty():
				return "Tidak punya kartunya"
			tutup()
			q.bebas.pop_back()
			_kerja_lagi(t.p, t.kali)
		_:
			tutup()
			var d := [rng.randi_range(1, 6), rng.randi_range(1, 6)]
			catat("dadu", {"p": t.p, "d": d, "lamar": true})
			if d[0] == d[1]:
				_kerja_lagi(t.p, t.kali)
			else:
				q.phk_coba += 1
				if q.phk_coba >= 3:
					_kerja_lagi(t.p, t.kali)
					sisip([{"l": "bayar", "p": t.p, "ke": -1, "n": denda(), "alasan": "Biaya buka usaha lagi" if kerja(t.p) == "wira" else "Biaya melamar kerja"}])
				else:
					catat("gagal", {"p": t.p, "teks": ("%s belum bisa buka usaha. Berkasnya kurang satu." if kerja(t.p) == "wira" else "%s belum dapat kerja. Kami kabari lagi, katanya.") % nama(t.p)})
	return ""

func _j_akhir(_t: Dictionary, _a: Dictionary) -> String:
	tutup()
	return ""

func _j_liburan(t: Dictionary, _a: Dictionary) -> String:
	tutup()
	var d := [rng.randi_range(1, 6), rng.randi_range(1, 6)]
	catat("dadu", {"p": t.p, "d": d, "liburan": true})
	sisip([{"l": "bayar", "p": t.p, "ke": -1, "n": (d[0] + d[1]) * liburan_kali(), "alasan": "Liburan"}])
	return ""

func _j_beli(t: Dictionary, a: Dictionary) -> String:
	if a.a == "beli":
		if s.pemain[t.p].uang < t.harga:
			return "Uangmu belum cukup"
		tutup()
		_beli(t.p, t.i, t.harga)
		return ""
	tutup()
	var urut := []
	for k in s.pemain.size():
		var x: int = (t.p + 1 + k) % s.pemain.size()
		if not s.pemain[x].bangkrut:
			urut.append(x)
	catat("lelang", {"i": t.i, "teks": "%s dilelang." % peta.petak[t.i].nama})
	sisip([{"l": "kartu", "p": t.p, "t": "jalanan"}])
	tanya({"j": "lelang", "p": urut[0], "i": t.i, "tawar": 0, "pemimpin": -1, "ikut": urut})
	return ""

func _beli(p: int, i: int, n: int) -> void:
	tambah(p, -n)
	s.milik[i] = p
	catat("beli", {"p": p, "i": i, "n": n, "teks": "%s membeli %s seharga %s." % [nama(p), peta.petak[i].nama, rp(n)]})

func tawaran_minimal(t: Dictionary) -> int:
	var h: int = peta.petak[t.i].harga
	if t.pemimpin < 0:
		return maxi(bulat(h * 0.1), 1000)
	return t.tawar + maxi(bulat(h * 0.05), 1000)

func _j_lelang(t: Dictionary, a: Dictionary) -> String:
	var ini: int = t.p
	var urut: int = t.ikut.find(ini)
	if a.a == "tawar":
		var n := bulat(a.n)
		if n < tawaran_minimal(t):
			return "Paling sedikit " + rp(tawaran_minimal(t))
		if n > s.pemain[ini].uang:
			return "Uangmu belum cukup"
		t.tawar = n
		t.pemimpin = ini
		catat("tawar", {"p": ini, "n": n})
		urut = (urut + 1) % t.ikut.size()
	else:
		t.ikut.remove_at(urut)
		catat("mundur", {"p": ini})
		if t.ikut.size() > 0:
			urut = urut % t.ikut.size()
	if t.ikut.is_empty():
		tutup()
		catat("tak_laku", {"i": t.i, "teks": "%s tidak laku dilelang." % peta.petak[t.i].nama})
	elif t.ikut.size() == 1 and t.pemimpin == t.ikut[0]:
		tutup()
		_beli(t.pemimpin, t.i, t.tawar)
	else:
		t.p = t.ikut[urut]
	return ""

func _j_kartu(t: Dictionary, _a: Dictionary) -> String:
	tutup()
	_efek(t.p, t.t, kartu_untuk(t.p)[t.t][t.sisi][t.id])
	return ""

func _j_kpr(t: Dictionary, a: Dictionary) -> String:
	tutup()
	if a.a == "ambil":
		s.pemain[t.p].utang["kpr"] = {"pokok": t.harga, "sisa": t.harga, "telat": 0, "jaminan": t.i}
		s.rumah[t.i] = 1
		s.rumah_bank -= 1
		catat("bangunan", {"i": t.i, "p": t.p, "teks": "%s mengambil KPR %s. Satu rumah berdiri di %s." % [nama(t.p), rp(t.harga), peta.petak[t.i].nama]})
	return ""

func _j_roda(t: Dictionary, _a: Dictionary) -> String:
	tutup()
	var k := rng.randi_range(0, RODA.size() - 1)
	var r: Array = RODA[k]
	var n := bulat(total_aset(t.p) * r[1] / 100.0)
	catat("roda", {"p": t.p, "k": k, "jenis": r[0], "x": r[1], "n": n})
	match r[0]:
		"lebih":
			_dapat(t.p, n, "Lebih Bayar %d%%" % r[1])
		"restitusi":
			_dapat(t.p, n, "RESTITUSI %d%%" % r[1])
		_:
			sisip([{"l": "bayar", "p": t.p, "ke": KE_BRANKAS, "n": n, "alasan": "Kurang Bayar %d%%" % r[1]}])
	return ""

func _j_berkah(t: Dictionary, _a: Dictionary) -> String:
	tutup()
	var k := rng.randi_range(0, BERKAH.size() - 1)
	var r: Array = BERKAH[k]
	var n := nilai_berkah(t.p, k)
	catat("berkah", {"p": t.p, "k": k, "jenis": r[0], "x": r[1], "n": n, "nama": r[2]})
	if r[0] == "bayar":
		sisip([{"l": "bayar", "p": t.p, "ke": KE_BRANKAS, "n": n, "alasan": r[2]}])
	elif n > 0:
		s.brankas -= n
		_dapat(t.p, n, r[2])
	else:
		catat("kosong", {"p": t.p, "teks": "%s dapat %s, tapi brankasnya kosong. Kena prank Paman!" % [nama(t.p), r[2]]})
	return ""

func nilai_berkah(p: int, k: int) -> int:
	var r: Array = BERKAH[k]
	if r[0] == "bayar":
		return bulat(s.pemain[p].gaji * r[1] / 100.0)
	return s.brankas if r[1] == 100 else mini(s.brankas, bulat(s.brankas * r[1] / 100.0))

func _j_krisis(t: Dictionary, a: Dictionary) -> String:
	if a.a == "bangkrut":
		tutup()
		_bangkrut(t.p, t.ke)
		return ""
	if s.pemain[t.p].uang < t.n:
		return "Uangnya belum cukup"
	tutup()
	sisip([{"l": "bayar", "p": t.p, "ke": t.ke, "n": t.n, "alasan": t.alasan}])
	return ""

func _j_tagihan(t: Dictionary, a: Dictionary) -> String:
	if a.a == "bayar":
		if s.pemain[t.p].uang < t.n:
			return "Uangmu belum cukup"
		tutup()
		_bayar_utang(t.p, t.jenis, t.n)
		return ""
	tutup()
	_telat(t.p, t.jenis)
	return ""

func _j_tawaran(t: Dictionary, a: Dictionary) -> String:
	if a.a == "terima":
		if s.pemain[t.p].uang < t.n:
			return "Uangmu belum cukup"
		tutup()
		tambah(t.p, -t.n)
		tambah(t.dari, t.n)
		if t.has("kartu"):
			s.pemain[t.dari].bebas.erase(t.kartu)
			s.pemain[t.p].bebas.append(t.kartu)
			catat("jual", {"p": t.dari, "ke": t.p, "n": t.n, "teks": "%s menjual kartu bebas penjara ke %s seharga %s." % [nama(t.dari), nama(t.p), rp(t.n)]})
		else:
			s.milik[t.i] = t.p
			catat("jual", {"p": t.dari, "ke": t.p, "i": t.i, "n": t.n, "teks": "%s menjual %s ke %s seharga %s." % [nama(t.dari), peta.petak[t.i].nama, nama(t.p), rp(t.n)]})
		return ""
	tutup()
	if t.get("bank", false):
		_tawar_berikut(t.dari, t.i, t.n, t.antre)
	else:
		catat("tolak", {"p": t.p, "ke": t.dari, "teks": "%s menolak tawaran %s." % [nama(t.p), nama(t.dari)]})
	return ""

func _tawar_berikut(dari: int, i: int, n: int, antre: Array) -> void:
	while antre.size() > 0:
		var x: int = antre.pop_front()
		if s.pemain[x].uang >= n:
			tanya({"j": "tawaran", "p": x, "dari": dari, "i": i, "n": n, "bank": true, "antre": antre})
			return
	tanya({"j": "tak_laku", "p": dari, "i": i})

func _j_tak_laku(t: Dictionary, a: Dictionary) -> String:
	tutup()
	if a.a == "hancurkan":
		_buang_bangunan(t.i)
		catat("bangunan", {"i": t.i, "p": t.p, "teks": "%s menghancurkan bangunan di %s." % [nama(t.p), peta.petak[t.i].nama]})
	return ""

func _l_tebus_aset(l: Dictionary) -> void:
	var n := bulat(l.nilai * 1.1)
	if s.pemain[l.p].uang >= n:
		tanya({"j": "tebus_aset", "p": l.p, "i": l.i, "n": n})
	else:
		_kosongkan(l.i)

func _j_tebus_aset(t: Dictionary, a: Dictionary) -> String:
	if a.a == "ambil":
		if s.pemain[t.p].uang < t.n:
			return "Uangmu belum cukup"
		tutup()
		s.gadai[t.i] = false
		_beli(t.p, t.i, t.n)
	else:
		tutup()
		_kosongkan(t.i)
	return ""

func _bangkrut(p: int, ke: int) -> void:
	var q: Dictionary = s.pemain[p]
	var aset := milik_pemain(p)
	if ke >= 0 and q.uang > 0:
		tambah(ke, q.uang)
	q.uang = 0
	q.utang = {}
	q.cicil = []
	q.bebas = []
	q.bangkrut = true
	var keluar := 0
	for x in s.pemain:
		if x.bangkrut:
			keluar += 1
	q.urut_keluar = keluar
	catat("bangkrut", {"p": p, "ke": ke, "teks": "%s bangkrut!" % nama(p)})
	if aktif().size() <= 1:
		for i in aset:
			_kosongkan(i)
		_akhiri()
		return
	var o := []
	for i in aset:
		if ke >= 0:
			var v := nilai_petak(i)
			s.milik[i] = -2 # dipegang bank sambil ditawarkan ke penagih
			o.append({"l": "tebus_aset", "p": ke, "i": i, "nilai": v})
		else:
			_kosongkan(i)
	sisip(o)

func _akhiri() -> void:
	s.selesai = true
	s.tunda.clear()
	s.antre.clear()
	var u := range(s.pemain.size())
	u.sort_custom(func(a, b):
		var x: Dictionary = s.pemain[a]
		var y: Dictionary = s.pemain[b]
		if x.bangkrut != y.bangkrut:
			return y.bangkrut
		if x.bangkrut:
			return x.urut_keluar > y.urut_keluar
		return kekayaan(a) > kekayaan(b))
	s.peringkat = u
	catat("selesai", {"p": u[0], "teks": "%s menang!" % nama(u[0])})

func akhiri_paksa() -> void:
	_akhiri()

# ------------------------------------------------------------------ kelola aset

func boleh_kelola() -> bool:
	var t := tunda()
	return not t.is_empty() and t.j in BOLEH_KELOLA

func kelola(a: Dictionary) -> String:
	if not boleh_kelola():
		return "Tunggu sampai urusan ini selesai"
	var p: int = tunda().p
	var q: Dictionary = s.pemain[p]
	match a.a:
		"gadai":
			if not boleh_gadai(p, a.i): return "Tidak bisa digadai"
			s.gadai[a.i] = true
			var n := bulat(peta.petak[a.i].harga * 0.5)
			tambah(p, n)
			catat("gadai", {"p": p, "i": a.i, "n": n, "teks": "%s menggadaikan %s, dapat %s." % [nama(p), peta.petak[a.i].nama, rp(n)]})
		"tebus":
			if s.milik[a.i] != p or not s.gadai[a.i]: return "Tidak sedang digadai"
			var n := biaya_tebus(a.i)
			if q.uang < n: return "Uangmu belum cukup"
			tambah(p, -n)
			s.gadai[a.i] = false
			catat("tebus", {"p": p, "i": a.i, "n": n, "teks": "%s menebus %s, bayar %s." % [nama(p), peta.petak[a.i].nama, rp(n)]})
		"bangun":
			if not boleh_bangun(p, a.i): return "Belum bisa membangun di sini"
			var n := harga_bangunan(a.i)
			if q.uang < n: return "Uangmu belum cukup"
			tambah(p, -n)
			if s.rumah[a.i] == 4:
				s.hotel_bank -= 1
				s.rumah_bank += 4
			else:
				s.rumah_bank -= 1
			s.rumah[a.i] += 1
			catat("bangunan", {"p": p, "i": a.i, "n": n, "bangun": true, "teks": "%s membangun %s di %s." % [nama(p), "hotel" if s.rumah[a.i] == 5 else "rumah", peta.petak[a.i].nama]})
		"jual":
			if not boleh_jual(p, a.i): return "Properti ini sedang jadi jaminan"
			return _tawarkan(p, a, {"i": a.i})
		"jual_kartu":
			if not a.kartu in q.bebas: return "Kamu tidak punya kartu itu"
			return _tawarkan(p, a, {"kartu": a.kartu})
		"jual_bank":
			if not boleh_jual(p, a.i) or s.rumah[a.i] == 0: return "Tidak ada bangunan yang bisa dijual"
			var urut := []
			for k in range(1, s.pemain.size()):
				var x: int = (p + k) % s.pemain.size()
				if not s.pemain[x].bangkrut: urut.append(x)
			catat("obral", {"p": p, "i": a.i, "teks": "Bank mengobral %s milik %s." % [peta.petak[a.i].nama, nama(p)]})
			_tawar_berikut(p, a.i, bulat(nilai_petak(a.i) * 0.5), urut)
		"minta":
			var m: int = s.milik[a.i]
			if m < 0 or m == p or not s.pemain[m].bot: return "Tanyakan langsung ke pemiliknya"
			if not boleh_jual(m, a.i): return "Properti itu sedang jadi jaminan"
			if s.tunda.back().get("minta", 0) >= 3: return "Cukup dulu, tetangga mulai kesal"
			s.tunda.back()["minta"] = s.tunda.back().get("minta", 0) + 1
			var n: int = Bot.harga_jual(self, m, a.i, p)
			if n <= 0: return "%s tidak mau menjual %s" % [nama(m), peta.petak[a.i].nama]
			tanya({"j": "tawaran", "p": p, "dari": m, "i": a.i, "n": n, "diminta": true})
		"lunasi":
			if not q.utang.has(a.jenis): return "Tidak ada utangnya"
			var n: int = mini(int(a.n), q.utang[a.jenis].sisa)
			if n <= 0 or q.uang < n: return "Uangmu belum cukup"
			_bayar_utang(p, a.jenis, n)
		"pinjam":
			if tunda().j != "krisis" and not (tunda().j == "tagihan" and tunda().jenis != "online"): return "Tunggu brosur pinjaman di giliranmu"
			var n := bulat(a.n)
			if n <= 0: return "Isi jumlahnya dulu"
			_beri_pinjaman(p, "online", n)
		_:
			return "Perintah tidak dikenal"
	return ""

func _tawarkan(p: int, a: Dictionary, isi: Dictionary) -> String:
	if a.ke == p or s.pemain[a.ke].bangkrut: return "Pembeli tidak sah"
	var n := bulat(a.n)
	if n < 0: return "Harganya tidak masuk akal"
	if s.pemain[a.ke].uang < n: return "Uang %s tidak cukup" % nama(a.ke)
	isi.merge({"j": "tawaran", "p": a.ke, "dari": p, "n": n})
	tanya(isi)
	return ""

## Pemain yang berhenti digantikan bot.
func jadikan_bot(p: int) -> void:
	s.pemain[p].bot = true
	catat("bot", {"p": p, "teks": "%s keluar. Bot menggantikan." % nama(p)})
