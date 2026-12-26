extends SceneTree
## Pemain acak: menekan aksi apa pun (sah maupun tidak) untuk mencari kerusakan.
func _init() -> void:
	var Uji = load("res://tests/periksa.gd")
	var r := RandomNumberGenerator.new()
	var hitung := {}
	for g in 150:
		r.seed = g
		var m := Mesin.new()
		var pm := []
		for i in r.randi_range(2, 6): pm.append({"nama": "P%d" % i, "kerja": ["pns", "wira"][(i + g) % 2]})
		m.mulai({"peta": ["jakarta", "bandung", "banjar", "solo", "sumatera", "jawa", "kalimantan", "sulawesi", "balinusra", "malukupapua", "nusantara"][int(g / 3) % 11], "pemain": pm, "modal": 0, "tingkat": ["santai", "normal", "kejam"][g % 3], "menit": [0, 30][g % 2], "benih": g})
		for l in 6000:
			if m.s.selesai: break
			m.s.waktu += 0.5
			var t: Dictionary = m.tunda()
			var uang: int = m.s.pemain[t.p].uang
			var i := r.randi_range(0, 39)
			var x := r.randi_range(0, pm.size() - 1)
			var nn := r.randi_range(-5, 40) * 500000
			var a := {}
			if r.randf() < 0.45:
				a = {"a": ["gadai", "tebus", "bangun", "jual", "jual_kartu", "jual_bank", "minta", "lunasi", "pinjam", "ngawur"][r.randi_range(0, 9)], "i": i, "ke": x, "n": nn, "kartu": ["proyek", "brankas"][r.randi_range(0, 1)], "jenis": ["bank", "kpr", "haji", "online"][r.randi_range(0, 3)]}
				if m.kelola(a) == "": hitung[a.a] = hitung.get(a.a, 0) + 1
			else:
				a = {"a": ["ok", "bayar", "beli", "lelang", "tawar", "mundur", "pinjam", "tidak", "ambil", "terima", "telat", "kartu", "bangkrut", "hancurkan"][r.randi_range(0, 13)], "n": nn, "jenis": ["bank", "haji", "online"][r.randi_range(0, 2)]}
				if a.a == "bangkrut" and r.randf() < 0.8: continue
				if m.jawab(a) == "": hitung[t.j + ":" + a.a] = hitung.get(t.j + ":" + a.a, 0) + 1
			var e: String = Uji.periksa(m)
			if e != "":
				print("GAGAL benih ", g, " langkah ", l, ": ", e, " aksi ", a, " pada ", t)
				quit(1)
				return
			m.ev.clear()
	print("LULUS. aksi sah: ", hitung)
	quit()
