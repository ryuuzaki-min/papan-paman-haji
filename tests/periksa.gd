extends RefCounted
## Invarian yang harus selalu benar.
static func periksa(m: Mesin) -> String:
	var r := 0
	var h := 0
	for i in 40:
		if m.s.rumah[i] == 5: h += 1
		else: r += m.s.rumah[i]
		if m.s.rumah[i] > 0 and m.s.milik[i] == -1: return "bangunan tanpa pemilik %d" % i
		if m.s.milik[i] >= 0 and m.s.pemain[m.s.milik[i]].bangkrut: return "pemilik bangkrut %d" % i
		if m.s.gadai[i] and m.s.rumah[i] > 0: return "gadai berbangunan %d" % i
		if m.s.milik[i] == -1 and m.s.gadai[i]: return "gadai tanpa pemilik"
	if r + m.s.rumah_bank != 32: return "stok rumah %d+%d" % [r, m.s.rumah_bank]
	if h + m.s.hotel_bank != 12: return "stok hotel"
	for q in m.s.pemain:
		if q.uang < 0: return "uang minus"
		if q.gaji > m.s.gaji_awal * 3: return "gaji lewat batas"
		for j in q.utang:
			if q.utang[j].sisa <= 0: return "utang nol tersisa"
	if m.s.brankas < 0: return "brankas minus"
	if not m.s.selesai and m.tunda().is_empty(): return "tidak ada pertanyaan"
	return ""
