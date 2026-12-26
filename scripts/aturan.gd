class_name Aturan
extends RefCounted
## Teks aturan yang dibaca pemain.
const T := [
["Tujuan", "Jadi pemain terakhir yang tidak bangkrut, atau yang hartanya terbanyak saat waktu habis. Harta bersih = uang + tanah + bangunan - utang."],
["Gaji", "Modal awal adalah gaji pertama. Di papan pulau, besarnya rata-rata UMP semua provinsi di pulau itu. Tiap lewat Start kamu gajian, lalu membayar pajak properti dan cicilan utang."],
["Beli dan lelang", "Berhenti di petak kosong: beli, atau dilelang ke semua pemain. Setelah lelang, yang tidak jadi membeli mengambil kartu Nasib Jalanan."],
["Sewa dan paket", "Punya satu paket warna lengkap: sewa tanah dobel dan boleh membangun. Rumah harus merata, paling banyak 4, lalu hotel."],
["Nasib Jalanan", "Diambil saat berhenti di properti tanpa transaksi: batal beli, tanah sendiri, atau tanah yang digadai."],
["Jual", "Tidak ada tukar-menukar, hanya jual beli. Harga terisi nilai tanah dan bebas diubah. Ketuk petak milik bot untuk menanyakan harganya."],
["Obral lewat bank", "Tanah berbangunan ditawarkan ke pemain lain setengah harga. Kalau tidak laku, hancurkan bangunannya atau biarkan."],
["Gadai", "Dapat setengah harga tanah. Tebusannya setengah harga ditambah 10%. Selama digadai tidak menghasilkan sewa."],
["Brosur pinjaman", "Datang tiap awal giliran. Bank: bunga 10%, ada jaminan, telat sekali disita. Paman Haji: bunga 20%, telat tiga kali properti termahal disita. Online: bunga 30%, tanpa batas, potongan admin 10%, telat dua kali semua disita dan bisa langsung bangkrut."],
["KPR", "Muncul saat kamu berhenti di tanah sendiri yang kosong. Satu rumah langsung berdiri walau paketnya belum lengkap."],
["Naik jabatan dan PHK", "Naik jabatan menambah gaji 5% sampai 30%, paling tinggi tiga kali gaji awal (PNS dua kali). Kena PHK: tidak gajian. Tiap lewat Start, coba dadu kembar, bayar denda, atau pakai kartu. Gaji mulai lagi dari awal."],
["Mutasi", "Pindah ke wilayah lain. Kalau melewati Start, gaji dobel."],
["Nusantara: PNS", "Gaji awal Rp7.785.700, yaitu gaji pokok III/a ditambah tunjangan Rp5 juta. Tiap dua putaran ada kenaikan gaji berkala 3%, sampai 1,3 kali gaji awal. Setelah itu hanya naik lewat kartu pangkat, paling tinggi dua kali gaji awal. PNS tidak kena PHK, tapi bisa kena hukuman disiplin. Ringan: teguran, dan teguran ketiga jadi hukuman sedang. Sedang: tunjangan dipotong 25% selama 1 sampai 3 putaran. Berat: tanpa tunjangan 2 putaran. Kartu mutasinya lebih banyak."],
["Nusantara: Wiraswasta", "Modal awal Rp10, 20, atau 30 juta. Tiap lewat Start tidak ada gaji tetap, tapi omzet sesuai dua dadu, dari omzet dasar Rp7.785.700. Jumlah 2: 0%. 3 sampai 4: 50%. 5 sampai 6: 75%. 7: 100%. 8 sampai 9: 125%. 10 sampai 11: 160%. 12: 250%. Usaha bisa tutup sementara: buka lagi dengan dadu kembar, bayar, atau kartu."],
["Penjara", "Keluar dengan dadu kembar, bayar denda (Rp500.000 di Jakarta dan Bandung, lebih murah di papan lain), atau kartu. Kesempatan ketiga gagal: wajib bayar. Sewa tetap masuk."],
["Lapor Pajak", "Bayar PPh 5% sampai 35% dari uang tunai dan PPN 12% dari nilai bangunan. Lalu putar roda: Lebih Bayar 5, 10, atau 15% dari total aset, Kurang Bayar 5, 10, atau 15%, atau Restitusi 50%."],
["Berkah Paman", "Putar roda. Dapat dari isi brankas: Warisan 100%, Pasar Rakyat 50%, Proyek 25%, THR 10%. Atau bayar dari gajimu saat itu: Biaya Kampanye 50%, Ganti Rugi Horeg 100%, Ganti Kerugian Bantuan 150%. Kena PHK tetap dihitung dari gaji terakhir."],
["Brankas Paman", "Awalnya berisi satu kali gaji awal. Bertambah dari Kurang Bayar pajak, tebusan penjara, dan semua yang dibayar di roda Berkah Paman."],
["Pajak properti", "Tiap lewat Start: 1 sampai 4 properti 0,5%, 5 sampai 9 properti 1%, 10 sampai 14 properti 1,5%, dan 15 ke atas malah turun ke 0,5%."],
["Bangkrut", "Uang yang tersisa untuk penagih, aset untuk bank. Penagih boleh membelinya seharga nilai aset ditambah 10%."],
["Tingkat kesulitan", "Santai: 70% kartu untung. Normal: 55%. Kejam: 35% dan tanpa jaring pengaman. Di Santai dan Normal, kerugian kartu paling banyak separuh uang tunaimu."],
["Catatan", "Semua tokoh dan kejadian di sini fiktif. Judi dan pinjol ilegal di dunia nyata tidak lucu, jangan dicoba."],
]

static func isi(tinggi: float) -> ScrollContainer:
	var g := ScrollContainer.new()
	g.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	g.custom_minimum_size.y = tinggi
	var k := VBoxContainer.new()
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.add_theme_constant_override("separation", 10)
	g.add_child(k)
	for x in T:
		k.add_child(Gaya.label(x[0], 42, Color("8a4b1f"), Gaya.judul()))
		k.add_child(Gaya.label(x[1], 33))
	return g
