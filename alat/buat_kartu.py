#!/usr/bin/env python3
"""Teks kartu khas tiap kota. Efek tetap dari data/kartu.json (urutan sama); '-' = pakai teks dasar."""
import json, os
A = os.path.join(os.path.dirname(__file__), '..')
URUT = [(t, s) for t in ('proyek', 'brankas', 'jalanan') for s in ('untung', 'rugi')]
BLOK = ["""
Tender Satu Peserta|-
Galian Abadi|Trotoar yang baru ditutup digali lagi buat kabel. Kamu yang punya cangkulnya.
Seminar Anti Macet|Seminar soal kemacetan digelar di hotel. Pesertanya telat semua, kateringmu laku.
Ganti Untung|Tanah warisan encang kena jalur kereta baru. Kali ini beneran ganti untung!
Orang Dalam|-
Promosi Kilat|-
Vendor Ondel-ondel|Acara kantor butuh ondel-ondel dadakan. Kamu punya dua pasang di garasi.
Aplikasi Aduan Baru|Bikin aplikasi aduan warga ke-1.001. Kamu dibayar membuat tombol kirimnya.
Stan Pekan Raya|Kerak telormu di pekan raya antre sampai parkiran.
Patungan Akhir Tahun|Anggaran harus habis sebelum Desember. Semua pemain patungan jasa konsultanmu.
Proyek Mangkrak|Tiang beton berdiri bertahun-tahun tanpa jalan di atasnya. Modalmu ikut menggantung.
Operasi Dadakan|-
Penggusuran|Satu rumahmu kena pelebaran kali. Uang gantinya cukup buat beli nasi uduk.
Pompa Banjir Ngambek|Pompa yang kamu pasang mogok pas hujan pertama. Bayar perbaikan.
Uang Koordinasi|Semua yang pakai rompi minta uang koordinasi. Padahal tidak ada yang koordinasi.
Audit Mendadak|-
Salah Ketik Angka Nol|-
Bongkar Trotoar|-
Izin Lima Loket|-
Peresmian Meriah|Yang diresmikan cuma jembatan penyeberangan, panggungnya sebesar konser. Kamu panitianya.
Bansos Musiman|-
Lebih Bayar Pajak|-
THR Penuh|-
Subsidi Tepat Sasaran|-
Viralkan Dulu|Aduanmu dibalas foto editan. Setelah viral baru ditangani. Simpan untuk bebas dari penjara, bisa dijual.
SK Turun|-
Beasiswa Anak|-
Arisan Encang|Kocokan arisan keluarga besar jatuh ke kamu. Tiap pemain setor.
Koperasi Sehat|-
Uang Kembalian Asli|-
Amplop Kondangan|Lima kondangan sehari Minggu, semuanya pakai roti buaya. Amplopnya jangan kosong.
Judi Online|-
Pinjol Pakai KTP-mu|-
Uang Kuliah Naik|-
Iuran Keamanan Wajib|Iurannya sukarela, tapi nominalnya sudah ditulis pakai spidol di pagarmu.
Biaya Admin|-
Data Bocor|-
Investasi Bodong|-
Uang Seragam|-
Traktiran Gue|Lu ketahuan ulang tahun. Traktir semua pemain, jangan ntar-ntar.
Borongan Nasi Uduk|Pesanan 200 bungkus nasi uduk lunas di muka. Tidak ada yang ngutang!
Diulas Food Vlogger|Soto Betawimu diulas food vlogger. Antreannya sampai kelurahan sebelah.
Harta Karun Celana|-
Orderan Jam Pulang|Hujan pas jam pulang kantor, orderan ojek membanjir. Jalanannya juga.
Berkat Hajatan|-
Dilirik Bos|Kamu dan bos sama-sama kejepit di KRL. Besoknya kamu naik jabatan.
Jakarta Sepi Mudik|Jalanan kosong, ongkos bensinmu hemat. Raja sehari!
Mutasi ke Wilayah Baru|-
Ngonten di CFD|Joget iseng di Car Free Day malah ditonton ramai. Semua pemain ikut nyawer.
Onthel Kota Tua|Sepeda onthel karatan di gudang ternyata dicari penyewaan Kota Tua.
Parkir Liar|Parkir resmi tutup, parkir tidak resmi buka 24 jam. Tiba-tiba ada peluit.
Macet Total|Dua jam di jalan cuma maju tiga kilometer. Bensin habis di tempat.
Jalan Berlubang|-
Banjir Rob|Motormu mogok di tengah rob. Airnya gratis, bengkelnya tidak.
PHK|-
Polisi Tidur Raksasa|-
Mutasi Dadakan|-
Tilang Ganjil Genap|Pelatmu ganjil, tanggalnya genap. Kamera tidak pernah lupa.
Polusi Lagi Juara|Udara lagi jelek sekali. Beli masker dan obat batuk.
Kabel Semrawut|-
""", """
Tender Satu Peserta|-
Angkutan Sampah|Gunungan sampah harus dipindah. Kamu yang punya truknya.
Seminar di Lembang|Rapat soal kemacetan digelar di villa sejuk. Kamu yang urus surabi dan bandrek.
Ganti Untung|Tanah warisan aki kena proyek jalur bus. Kali ini beneran ganti untung!
Orang Dalam|-
Promosi Kilat|-
Pemandu Studi Banding|Rombongan studi banding maunya ke factory outlet. Kamu yang jadi pemandu.
Aplikasi Parkir|Bikin aplikasi parkir ke sekian. Jukirnya tetap minta tunai, kamu tetap dibayar.
Pemenang Sayembara|Desain patung peuyeum raksasamu menang sayembara. Warga bingung, juri suka.
Patungan Akhir Tahun|Anggaran harus habis sebelum Desember. Semua pemain patungan jasa konsultanmu.
Gedung Parkir Wacana|Gedung parkir modern berhenti di gambar. Uang mukamu ikut jadi wacana.
Operasi Dadakan|-
Penggusuran Lapak|Satu rumahmu kena penataan jalan. Uang gantinya cukup buat semangkuk cuanki.
Drainase Mampet|Saluran air buatanmu mampet di hujan pertama. Bayar perbaikan.
Uang Rokok Berjemaah|-
Audit Mendadak|-
Salah Ketik Angka Nol|-
Bongkar Trotoar|Trotoar cantik dibongkar, dipasang, lalu dibongkar lagi. Bayar 5% gaji tiap bangunanmu.
Izin Lima Loket|-
Festival Kemewahan|Yang diresmikan cuma satu bangku taman, pestanya tujuh hari. Kamu panitianya.
Bansos Musiman|-
Lebih Bayar Pajak|-
THR Penuh|-
Bonus Pilah Sampah|Kamu rajin memilah sampah dan benar-benar dapat bonus. Tolong difoto.
Viralkan Dulu|-
SK Turun|-
Beasiswa Anak|-
Arisan Ibu-ibu|Kocokan arisan jatuh ke kamu. Mangga, tiap pemain setor.
Koperasi Sehat|-
Uang Kembalian Asli|-
Amplop Hajatan|Lima hajatan sehari, jaipongan semua. Amplopnya jangan kosong atuh.
Judi Online|-
Pinjol Pakai KTP-mu|-
Uang Kuliah Naik|-
Retribusi Sampah Plus|Sampahnya belum diangkut, iurannya sudah naik.
Biaya Admin|-
Data Bocor|-
Investasi Bodong|-
Uang Seragam|-
Traktir Seblak|Teh, kamu ulang tahun ya? Traktir seblak semua pemain.
Borongan Batagor|Pesanan 200 porsi batagor lunas di muka. Hatur nuhun!
Seblakmu Viral|Seblak level 10 buatanmu viral. Antreannya sampai gang sebelah.
Harta Karun Jaket|Ketemu uang di saku jaket yang cuma dipakai pas hujan.
Orderan Hujan Sore|Hujan sore turun tepat waktu, orderan ojek membanjir.
Berkat Hajatan|-
Dilirik Bos|Bos mencicipi surabi buatanmu lalu menangis haru. Besoknya kamu naik jabatan.
Parkir Gratis Sungguhan|Parkir di pusat kota dan tidak ada yang meniup peluit. Kamu terharu.
Mutasi ke Wilayah Baru|-
Angklung Dadakan|Iseng main angklung di trotoar, direkam wisatawan. Semua pemain ikut nyawer.
Sepatu Cibaduyut Lawas|Sepatu kulit lawas di gudang ternyata dicari kolektor.
Jukir Liar|Baru berhenti lima detik, sudah ada yang bilang terus, terus, goceng.
Macet Akhir Pekan|Tamu luar kota datang semua. Kamu terjebak di depan rumah sendiri.
Jalan Berlubang|-
Banjir Cileuncang|Hujan sejam, jalan jadi kolam. Motormu minta dikeringkan di bengkel.
PHK|-
Angkot Ngetem|Angkot ngetem sampai penuh. Kamu akhirnya naik ojek.
Mutasi Dadakan|-
Tilang Kamera|-
Sampah Menumpuk|Sampah depan rumah belum diangkut. Sewa mobil bak sendiri.
Kabel Semrawut|-
""", """
Tender Satu Peserta|-
Pengeruk Sungai Abadi|Sungai yang baru dikeruk dangkal lagi. Kamu yang punya kapal keruknya.
Seminar Sungai|Seminar pelestarian sungai digelar di hotel. Kamu yang antar wadai empat puluh satu macam.
Ganti Untung|Tanah warisan kai kena jalan baru. Kali ini beneran ganti untung!
Orang Dalam|-
Promosi Kilat|-
Pemandu Pasar Terapung|Rombongan tamu minta diantar ke pasar terapung. Kamu yang punya klotoknya.
Aplikasi Banjir|Bikin aplikasi pemantau banjir. Airnya naik duluan, honormu tetap cair.
Juara Sasirangan|Motif sasirangan rancanganmu menang lomba dan diborong panitia.
Patungan Akhir Tahun|Anggaran harus habis sebelum Desember. Semua pemain patungan jasa konsultanmu.
Siring Mangkrak|Proyek siring berhenti di tiang pertama. Modalmu ikut hanyut.
Operasi Dadakan|-
Penggusuran Bantaran|Satu rumahmu kena penataan bantaran sungai. Gantinya cukup buat sepiring lontong.
Titian Ambruk|Titian kayu yang kamu bangun ambruk sebelum gunting pita. Bayar perbaikan.
Uang Rokok Berjemaah|-
Audit Mendadak|-
Salah Ketik Angka Nol|-
Jalan Ambles Lagi|Jalan di tanah rawa ditambal, ambles, ditambal lagi. Bayar 5% gaji tiap bangunanmu.
Izin Lima Loket|-
Peresmian Meriah|Yang diresmikan cuma satu dermaga kecil, panggungnya sebesar kapal. Kamu panitianya.
Bansos Musiman|-
Lebih Bayar Pajak|-
THR Penuh|-
LPG Harga Normal|Kamu dapat gas melon dengan harga resmi. Peristiwa langka, tolong difoto.
Viralkan Dulu|-
SK Turun|-
Beasiswa Anak|-
Arisan Acil-acil|Kocokan arisan acil pasar jatuh ke kamu. Tiap pemain setor.
Koperasi Sehat|-
Temuan Galuh|Dapat intan kecil pas bantu mendulang. Kada nyangka!
Amplop Bausung|Lima pengantin bausung dalam sehari. Amplopnya jangan kosong.
Judi Online|-
Pinjol Pakai KTP-mu|-
Uang Kuliah Naik|-
Iuran Sukarela Wajib|-
Biaya Admin|-
Data Bocor|-
Batu Kada Asli|Beli intan murah dari orang di parkiran. Ternyata kaca botol.
Uang Seragam|-
Traktir Soto Banjar|Pian ketahuan ulang tahun. Traktir soto semua pemain.
Borongan Nasi Kuning|Pesanan 200 bungkus nasi kuning haruan lunas di muka. Bujur!
Wadaimu Viral|Bingka buatanmu diulas food vlogger. Antreannya sampai seberang sungai.
Harta Karun Tapih|Ketemu uang terselip di lipatan sarung.
Ojek Klotok|Jalan tergenang, klotokmu laris jadi ojek.
Berkat Selamatan|Pulang selamatan bawa berkat lengkap: nasi, lauk, dan kabar kampung.
Dilirik Bos|Bos memuji pantunmu di acara kantor. Besoknya kamu naik jabatan.
Parkir Jujur|-
Mutasi ke Wilayah Baru|-
Panting Dadakan|Iseng main panting di tepi siring, orang berkerumun. Semua pemain ikut nyawer.
Cincin Akik Lawas|Akik lawas peninggalan kai ternyata dicari kolektor.
Parkir Liar|-
Listrik Byarpet|Listrik padam, air ikut mati. Beli lilin dan galon.
Jalan Berlubang|-
Banjir Rob|Air pasang masuk rumah. Kasur dan motor minta diselamatkan.
PHK|-
Kabut Asap|Asap tebal. Jemuranmu wangi sangit dan kamu borong masker.
Mutasi Dadakan|-
Tilang Kamera|-
Antre Solar|Antre solar setengah hari, orderan hari ini lewat.
Kabel Semrawut|-
""", """
Tender Satu Peserta|-
Revitalisasi Pasar|Pasar yang baru dipugar mau dipugar lagi. Kamu pemasok gentengnya.
Sarasehan di Hotel|Sarasehan hidup sederhana digelar di hotel bintang lima. Kamu yang antar serabi.
Ganti Untung|Tanah warisan simbah kena jalan layang. Kali ini beneran ganti untung!
Orang Dalam|-
Promosi Kilat|-
Pemandu Studi Banding|Rombongan studi banding maunya borong batik. Kamu pemandunya.
Aplikasi Antre Tengkleng|Bikin aplikasi antre tengkleng. Antreannya tetap panjang, honormu cair.
Juara Motif Batik|Motif batikmu menang sayembara. Juri terharu, simbah bingung.
Patungan Akhir Tahun|Anggaran harus habis sebelum Desember. Semua pemain patungan jasa konsultanmu.
Kios Mangkrak|Deretan kios baru tidak ada pembelinya. Modalmu ikut ngetem.
Operasi Dadakan|-
Penggusuran|Satu rumahmu kena pelebaran jalan. Gantinya cukup buat semangkuk timlo.
Pendopo Bocor|Atap pendopo garapanmu bocor sebelum diresmikan. Bayar perbaikan.
Uang Rokok Berjemaah|-
Audit Mendadak|-
Salah Ketik Angka Nol|-
Bongkar Trotoar|Trotoar dibongkar, dipasang, lalu dibongkar lagi. Alon-alon asal bayar 5% gaji tiap bangunan.
Izin Lima Loket|Izin usaha lewat lima loket. Loket kelima bilang sekedhap sejak pagi.
Peresmian Meriah|Yang diresmikan cuma gapura, gamelannya tiga perangkat. Kamu panitianya.
Bansos Musiman|-
Lebih Bayar Pajak|-
THR Penuh|-
Subsidi Tepat Sasaran|-
Viralkan Dulu|-
SK Turun|-
Beasiswa Anak|-
Arisan Trah|Kocokan arisan keluarga trah jatuh ke kamu. Monggo, tiap pemain setor.
Koperasi Pedagang|Koperasi pedagang pasar membagi untung. Ketuanya masih ada di tempat.
Uang Kembalian Asli|-
Musim Jagong|Lima undangan jagong dalam sehari. Amplopnya jangan kosong.
Judi Online|-
Pinjol Pakai KTP-mu|-
Uang Kuliah Naik|-
Iuran Sukarela Wajib|-
Biaya Admin|-
Data Bocor|-
Keris Sakti Abal-abal|Beli keris bertuah lewat daring. Tuahnya cuma menguras saldo.
Uang Seragam|-
Traktir Wedangan|Sampeyan ketahuan ulang tahun. Semua pemain nambah sate usus.
Borongan Nasi Liwet|Pesanan 200 pincuk nasi liwet lunas di muka. Matur nuwun!
Angkringanmu Viral|Wedanganmu diulas food vlogger. Tikarnya sampai gang sebelah.
Harta Karun Jarik|Ketemu uang terselip di lipatan jarik simbah.
Becak Wisata|Musim liburan, becakmu diborong wisatawan.
Berkat Kenduri|Pulang kenduri bawa berkat lengkap: nasi, ingkung, dan kabar tetangga.
Dilirik Bos|Bahasa kramamu halus sekali sampai bos terharu. Kamu naik jabatan.
Parkir Sesuai Tarif|Jukir minta tarif persis sesuai karcis. Kamu terharu.
Mutasi ke Wilayah Baru|-
Nyinden Dadakan|Iseng nyinden di hajatan, direkam orang. Semua pemain ikut nyawer.
Barang Antik Triwindu|Lampu lawas di gudang ternyata dicari pemburu barang antik.
Jukir Ngepruk|Parkir sebentar, ditagih seperti menginap. Kamu cuma bisa mesem.
Antre Tengkleng Habis|Antre sejam, tengklengnya habis. Terpaksa beli menu mahal.
Jalan Berlubang|-
Genangan Kali|Hujan semalam, motormu mogok di genangan. Bayar bengkel.
PHK|-
Macet Kirab|Jalan ditutup karena pawai. Kamu muter jauh, bensin boros.
Mutasi Dadakan|-
Tilang Kamera|-
Listrik Padam|-
Kabel Semrawut|-
"""]
dasar = json.load(open(os.path.join(A, 'data/kartu.json')))
for kota, blok in zip(['jakarta', 'bandung', 'banjar', 'solo'], BLOK):
    baris = [b for b in blok.strip().split('\n')]
    assert len(baris) == 60, (kota, len(baris))
    hasil = json.loads(json.dumps(dasar))
    for n, b in enumerate(baris):
        t, x = b.split('|', 1)
        jenis, sisi = URUT[n // 10]
        c = hasil[jenis][sisi][n % 10]
        if x != '-':
            c['t'], c['x'] = t, x
    json.dump(hasil, open(os.path.join(A, 'data/kartu/%s.json' % kota), 'w'), ensure_ascii=False, indent=1)
    ubah = sum(1 for b in baris if not b.endswith('|-'))
    print(kota, ubah, 'kartu khas')
