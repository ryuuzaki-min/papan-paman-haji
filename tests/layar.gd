extends SceneTree
## Uji tampilan: memainkan game lewat layar sungguhan sebagai manusia otomatis dan memotret tiap jenis dialog.
## xvfb-run godot --path . -s tests/layar.gd -- <folder> <detik> <pemain> <manusia>
var u: Control
var folder := "/tmp/layar"
var sudah := {}
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0: folder = a[0]
	DirAccess.make_dir_recursive_absolute(folder)
	_jalan(float(a[1]) if a.size() > 1 else 60.0, int(a[2]) if a.size() > 2 else 4, int(a[3]) if a.size() > 3 else 2)

func potret(n: String) -> void:
	if sudah.has(n): return
	sudah[n] = true
	for i in 14: await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [folder, n])

func _jalan(detik: float, np: int, nm: int) -> void:
	u = load("res://utama.tscn").instantiate()
	root.add_child(u)
	await create_timer(0.6).timeout
	await potret("00_menu")
	u.pilihan.jumlah = np
	u.pilihan.manusia = nm
	u.pilihan.menit = 0
	u.pilihan.nama = ["Hernawan", "Bunda", "", "", "", ""]
	if OS.get_cmdline_user_args().size() > 4: u.pilihan.peta = OS.get_cmdline_user_args()[4]
	if OS.get_cmdline_user_args().size() > 5: u.pilihan.mode = OS.get_cmdline_user_args()[5]
	u.persiapan()
	await create_timer(0.3).timeout
	await potret("01_persiapan")
	var asli: String = u.pilihan.peta
	for x in ["jakarta", "sumatera", "nusantara"]:
		u.pilihan.peta = x
		u.persiapan()
		await create_timer(0.7).timeout
		await potret("01_papan_" + x)
	u.pilihan.mode = "campur"
	for h in [1, 2]:
		u.persiapan(h)
		await create_timer(0.7).timeout
		await potret("01_langkah_%d" % (h + 1))
	u.pilihan.jumlah = 6
	u.pilihan.manusia = 6
	u.persiapan(1)
	await create_timer(0.7).timeout
	await potret("01_enam")
	u.pilihan.jumlah = np
	u.pilihan.manusia = nm
	u.pilihan.peta = asli
	u.setelan.cepat = true
	u.mulai_baru()
	var g: Permainan = u._main
	g.laju = 0.03
	Engine.time_scale = 5.0
	await create_timer(0.8).timeout
	g.info_petak(38)
	await potret("i_berkah")
	g._tutup_info()
	var mulai := Time.get_ticks_msec()
	while Time.get_ticks_msec() - mulai < detik * 1000:
		await process_frame
		if g.m.s.selesai:
			await create_timer(1.0).timeout
			await potret("99_hasil")
			break
		var t: Dictionary = g.m.tunda()
		if t.is_empty(): continue
		if g.m.s.pemain[t.p].bot or not g.m.ev.is_empty() or g.dijawab.get_connections().is_empty():
			continue
		var paksa: String = "berkah" if not sudah.has("q_berkah") else ("roda" if not sudah.has("q_roda") else "")
		if t.j == "akhir" and paksa != "": # pastikan kedua roda ikut teruji
			g.m.s.tunda = [{"j": paksa, "p": t.p}]
			g.m.s.antre.push_front({"l": "cek_ulang", "p": t.p})
			g.dijawab.emit({"ulang": true})
			continue
		if g.m.dek.size() > 0 and t.j == "akhir": # papan Nusantara: potret kartu khas profesi
			var lanjut := false
			for c in [["pns", "proyek", "rugi", 6], ["pns", "brankas", "rugi", 1], ["pns", "brankas", "rugi", 2], ["pns", "brankas", "rugi", 10], ["wira", "jalanan", "rugi", 7]]:
				var n := "k_%s_%s_%d" % [c[0], c[1], c[3]]
				if sudah.has(n) or g.m.kerja(t.p) != c[0]: continue
				var krt: Dictionary = g.m.dek[c[0]][c[1]][c[2]][c[3]]
				g.m.s.tunda = [{"j": "kartu", "p": t.p, "t": c[1], "sisi": c[2], "id": c[3], "judul": krt.t, "isi": krt.x}]
				g.m.s.antre.push_front({"l": "cek_ulang", "p": t.p})
				g.dijawab.emit({"ulang": true})
				await create_timer(1.5).timeout
				await potret(n)
				lanjut = true
				break
			if lanjut: continue
		await potret("q_" + t.j)
		if t.j == "lempar" and g.m.s.nomor > 60: await potret("papan_akhir")
		if g.m.s.nomor > 14 and t.j == "akhir" and not sudah.has("i_kelola"):
			g.buka_kelola(t.p)
			await potret("i_kelola")
			var mm: Array = g.m.milik_pemain(t.p)
			if mm.size() > 0:
				g.info_petak(mm[-1])
				await potret("i_petak")
				g._jual_ke(t.p, {"a": "jual", "i": mm[-1]}, g.m.peta.petak[mm[-1]].nama, g.m.nilai_petak(mm[-1]))
				await potret("i_jual")
				g._pilih_angka("Harga", "Nilai tanah", 5000000, 0, "Tawarkan", func(_n): pass)
				await potret("i_angka")
			g.buka_menu()
			await potret("i_menu")
			g._riwayat()
			await potret("i_riwayat")
			g.aturan(null)
			await potret("i_aturan")
			g._tutup_info()
		if t.j in ["roda", "berkah"]:
			var baru := not sudah.has("hasil_" + t.j)
			if baru:
				g.laju = 0.6
				Engine.time_scale = 1.0
			for b in g._lapis.find_children("", "Button", true, false):
				if not b.disabled: b.pressed.emit()
			if baru: # potret saat roda baru berhenti
				var tampil := false
				while not tampil and is_instance_valid(g._lapis):
					await process_frame
					for l in g._lapis.find_children("", "Label", true, false) if g._lapis else []:
						if "! " in l.text: tampil = true
				await process_frame
				await process_frame
				sudah["hasil_" + t.j] = true
				root.get_texture().get_image().save_png("%s/hasil_%s.png" % [folder, t.j])
				g.laju = 0.03
				Engine.time_scale = 5.0
			await create_timer(0.8).timeout
			continue
		var tiru := Mesin.new()
		tiru.muat(g.m.simpan())
		Bot.langkah(tiru) # hanya untuk memastikan langkah bot sah di keadaan ini
		var j := _tiru_bot(g.m)
		g.dijawab.emit(j)
		if g.m.s.nomor > 30: await potret("papan_tengah")
		if g.m.s.nomor > 90: await potret("papan_akhir")
	if not g.m.s.selesai: # simpan, kembali ke menu, lanjutkan
		var nomor: int = g.m.s.nomor
		var uang: Array = g.m.s.pemain.map(func(q): return q.uang)
		while g.m.s.pemain[g.m.tunda().get("p", 0)].bot or g.dijawab.get_connections().is_empty(): await process_frame
		nomor = g.m.s.nomor
		uang = g.m.s.pemain.map(func(q): return q.uang)
		g.keluar.emit()
		await create_timer(1.0).timeout
		sudah.erase("00_menu")
		await potret("00_menu_lanjut")
		var m2 := Permainan.baca_simpanan()
		print("LANJUTKAN ", "COCOK" if m2.s.nomor == nomor and m2.s.pemain.map(func(q): return q.uang) == uang else "BEDA")
		u._mainkan(m2)
		await create_timer(3.0).timeout
		await potret("98_lanjutan")
		print("SELESAI UJI LAYAR nomor=", m2.s.nomor)
		quit()
		return
	print("SELESAI UJI LAYAR nomor=", g.m.s.nomor, " tamat=", g.m.s.selesai, " foto=", sudah.keys())
	quit()

## Menangkap keputusan bot sebagai jawaban manusia.
func _tiru_bot(m: Mesin) -> Dictionary:
	var c := Perekam.new()
	c.muat(m.simpan())
	c.rekam = {}
	Bot.langkah(c)
	return c.rekam if not c.rekam.is_empty() else {"a": "ok"}

class Perekam extends Mesin:
	var rekam := {}
	func jawab(a: Dictionary) -> String:
		if rekam.is_empty(): rekam = a
		return ""
	func kelola(a: Dictionary) -> String:
		if rekam.is_empty(): rekam = {"kelola": a}
		return ""
