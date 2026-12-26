extends SceneTree
## godot --headless -s tests/simulasi.gd -- <jumlah> <tingkat> <pemain> <batas putaran>
## Memeriksa invarian tiap langkah dan mencetak statistik keseimbangan.
func _init() -> void:
	var Uji = load("res://tests/periksa.gd")
	var a := OS.get_cmdline_user_args()
	var n := int(a[0]) if a.size() > 0 else 200
	var tingkat: String = a[1] if a.size() > 1 else "normal"
	var np := int(a[2]) if a.size() > 2 else 4
	var batas := int(a[3]) if a.size() > 3 else 400
	var modal := int(a[4]) if a.size() > 4 else 10000000
	var peta: String = a[5] if a.size() > 5 else "jakarta"
	var mode: String = a[6] if a.size() > 6 else "campur"
	var modal_wira := int(a[7]) if a.size() > 7 else 10000000
	var menang := {}
	var giliran := []
	var tamat := 0
	var gaya := [0, 0, 0]
	var gaya_n := [0, 0, 0]
	var bangkrut_ke := {}
	var arus := {}
	var paket := 0
	var pertama := []
	var berkah := {}
	var isi := []
	for g in n:
		var m := Mesin.new()
		var pm := []
		for i in np:
			pm.append({"nama": "Bot%d" % i, "bot": true, "kerja": ["pns", "wira"][(i + g) % 2] if mode == "campur" else mode})
		m.mulai({"peta": peta, "pemain": pm, "modal": modal, "tingkat": tingkat, "menit": 0, "benih": g + 1, "modal_wira": modal_wira})
		var langkah := 0
		var pert := -1
		while not m.s.selesai:
			langkah += 1
			if langkah > 400000:
				print("MACET benih ", g + 1, " ", m.tunda())
				quit(1)
				return
			if langkah % 97 == 0: # simpan-muat di tengah jalan harus mulus
				var d := bytes_to_var(var_to_bytes(m.simpan())) as Dictionary
				var m2 := Mesin.new()
				m2.muat(d)
				m = m2
			Bot.langkah(m)
			var err: String = Uji.periksa(m)
			if err != "":
				print("INVARIAN GAGAL benih ", g + 1, ": ", err, " ", m.tunda())
				quit(1)
				return
			for e in m.ev:
				if e.e == "bayar" or e.e == "dapat" or e.e == "gaji":
					var k: String = e.get("alasan", "Gaji")
					if k.begins_with("Sewa"): k = "Sewa"
					elif k.begins_with("Pajak properti"): k = "Pajak properti"
					elif k.begins_with("Kurang ") or k.begins_with("Lebih Bayar ") or k.begins_with("REST"): k = "Roda " + k.split(" ")[0]
					elif not (k.begins_with("Gaji") or k.begins_with("PP") or k.begins_with("Cicil") or k == "Liburan"): k = "Kartu/lain " + e.e
					arus[k] = arus.get(k, 0.0) + e.n / 1e6
				if e.e == "berkah":
					berkah[e.nama] = berkah.get(e.nama, 0) + 1
					berkah[e.jenis + " jt"] = berkah.get(e.jenis + " jt", 0.0) + e.n / 1e6
					if e.jenis == "ambil":
						isi.append(e.n * 100.0 / e.x / 1e6)
				if e.e == "bangkrut":
					if pert < 0: pert = m.s.nomor
					bangkrut_ke[e.ke >= 0] = bangkrut_ke.get(e.ke >= 0, 0) + 1
			m.ev.clear()
			if m.s.nomor >= batas * np:
				break
		if m.s.selesai: tamat += 1
		else: m.akhiri_paksa()
		giliran.append(m.s.nomor)
		if pert > 0: pertama.append(pert)
		for g2 in m.peta.grup:
			for i in np:
				if m.punya_paket(i, g2): paket += 1
		gaya[m.s.pemain[m.s.peringkat[0]].gaya] += 1
		var kj: String = m.kerja(m.s.peringkat[0])
		menang[kj] = menang.get(kj, 0) + 1
		for q in m.s.pemain: gaya_n[q.gaya] += 1
	giliran.sort()
	pertama.sort()
	print("%s %dp: tamat %d/%d, giliran median %d (p10 %d, p90 %d), bangkrut pertama median %s, bangkrut ke pemain/bank %s, paket/akhir %.1f" % [tingkat, np, tamat, n, giliran[n / 2], giliran[n / 10], giliran[n * 9 / 10], str(pertama[pertama.size() / 2]) if pertama.size() else "-", bangkrut_ke, float(paket) / n])
	print("  menang per gaya: ", [0, 1, 2].map(func(i): return "%d%%" % (100.0 * gaya[i] / maxi(gaya_n[i], 1) )))
	print("  menang per profesi: ", menang)
	var tot := 0.0
	for x in giliran: tot += x
	var ks := arus.keys()
	ks.sort()
	var baris := ""
	for k in ks: baris += "%s %.2f | " % [k, arus[k] / tot]
	print("  arus per giliran (juta): ", baris)
	isi.sort()
	var kali := 0
	for k in Mesin.BERKAH: if berkah.has(k[2]): kali += berkah[k[2]] if k == Mesin.BERKAH.filter(func(z): return z[2] == k[2])[0] else 0
	print("  berkah per game %.1f, isi brankas saat ambil median %.1f jt p90 %.1f jt kosong %d dari %d: %s" % [float(kali) / n, isi[isi.size() / 2], isi[isi.size() * 9 / 10], isi.count(0.0), isi.size(), berkah])
	quit()
