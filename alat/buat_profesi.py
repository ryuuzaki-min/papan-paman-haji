#!/usr/bin/env python3
"""Kartu papan Nusantara untuk PNS dan wiraswasta. judul | isi | efek (dipisah ;)"""
import json, os
A = os.path.join(os.path.dirname(__file__), '..')
K = {'pns': """
#proyek untung
Perjalanan Dinas|Uang perjalanan dinas cair sebelum berangkat. Keajaiban administrasi.|uang 40
Honor Narasumber|Kamu jadi narasumber tiga jam. Foto bersamanya empat jam.|uang 30
Rapat di Luar Kota|Rapat efisiensi digelar jauh dari kantor supaya fokus. Uang hariannya lumayan.|uang 25
Ganti Untung|Tanah warisan kakek kena proyek negara. Kali ini benar-benar ganti untung!|uang 200
Lulus Sertifikasi|Sertifikat keahlianmu keluar. Tunjanganmu ikut tersenyum.|uang 60
Ada Dasar Hukumnya|Ternyata semua tindakanmu ada dasar hukumnya. Simpan kartu ini untuk bebas dari penjara, bisa juga dijual.|bebas
Kenaikan Pangkat|Berkas lengkap, SK terbit tepat waktu. Kamu cek tanggalnya tiga kali.|naik
Promosi Sekaligus Pindah|Selamat, kamu dapat jabatan baru! Kantornya di pulau lain.|mutasi
Juara Inovasi|Aplikasi buatanmu menang lomba inovasi. Penggunanya baru kamu sendiri.|uang 75
Ketua Tim Lintas Unit|Semua pemain masuk timmu dan ikut patungan kegiatan.|terima_semua 10
#proyek rugi
Laporan Dinas Ditolak|Kurang satu tanda tangan. Biaya dinas berubah jadi biaya pribadi.|uang -60
Temuan Audit|Auditor datang tanpa kabar. Pemain paling kaya membayar denda 15% dari uang tunainya.|audit 15
Teken Tanpa Baca|Kamu tanda tangan tanpa membaca. Ternyata pengadaannya fiktif. Langsung masuk penjara.|penjara
Anggaran Diblokir|Kegiatanmu diblokir, padahal uang muka hotel telanjur kamu bayar.|uang -75
Tuntutan Ganti Rugi|Mobil dinas lecet di parkiran kantor. Kuncinya kebetulan ada di kamu.|uang -100
Mobil Dinas Ikut Mudik|Mobil dinas terfoto di tempat wisata. Viral sebelum sampai rumah.|disiplin sedang
Menghilang 25 Hari|Tidak masuk kerja 25 hari tanpa kabar. Alasannya lupa sandi absen.|disiplin berat
Rumah Dicek Satu-satu|Surat semua bangunanmu diperiksa. Bayar 5% gaji untuk tiap bangunanmu.|per_bangunan -5
Reorganisasi|Unitmu digabung dengan unit lain. Kursimu pindah ke pulau lain.|mutasi
Ketua Panitia|Kamu ketua panitia ulang tahun kantor. Dananya menyusul, entah kapan.|uang -40
#brankas untung
Gaji Ketiga Belas|Cair tepat saat uang sekolah anak jatuh tempo. Mampir sebentar, lalu pamit.|uang 60
THR Penuh|THR cair penuh. Grup kantor mendadak ramah.|uang 60
Tunjangan Dirapel|Tunjangan yang tertahan akhirnya dibayar sekaligus.|uang 35
Absen Sempurna|Sebulan penuh absen tepat waktu. Uang makanmu utuh.|uang 20
Nota Dinas Penyelamat|Ada nota dinas yang membuktikan kamu tidak bersalah. Simpan kartu ini untuk bebas dari penjara, bisa juga dijual.|bebas
SK Ketemu|SK pangkatmu yang hilang tiga tahun ketemu di bawah galon. Gajimu naik!|naik
Arisan Kantor|Kocokan arisan jatuh ke kamu. Tiap pemain setor.|terima_semua 5
Koperasi Pegawai|Koperasi membagi keuntungan. Ketuanya masih ada di tempat.|uang 15
Beasiswa Tugas Belajar|Kuliahmu dibiayai. Skripsinya tetap kerjakan sendiri.|uang 30
Sisa Uang Fotokopi|Kembalian fotokopi setahun akhirnya dikembalikan juga.|uang 12
#brankas rugi
Potongan Ini Itu|Iuran ini, sumbangan itu. Slip gajimu lebih panjang dari napasmu.|uang -15
Judi Online|Awalnya dikasih menang, ujungnya saldo hilang dan ketahuan atasan. Jangan dicoba di dunia nyata!|uang -60;disiplin sedang
Daftar Haji Orang Tua|Ibu dan bapak ingin daftar haji. SK-mu menginap di bank, kamu yang mencicil. Kali ini ikhlas.|pinjol 0 10 5
Uang Kuliah Naik|Uang kuliah anak naik lagi. Fasilitas barunya: satu dispenser.|uang -50
Musim Undangan|Satu kantor, lima hajatan, satu hari Minggu. Amplopnya jangan kosong.|uang -12
Seragam Ganti Model|Seragam ganti model lagi. Yang lama baru lunas kemarin.|uang -18
Telat Tiga Menit|Mesin absen menolak wajahmu karena kurang segar. Tercatat terlambat lagi.|disiplin ringan
Dikira Banyak Uang|Saudara jauh datang meminjam uang. Katanya, kan kamu PNS.|uang -40
Data Bocor|Datamu bocor. Mendadak kamu berlangganan 14 layanan yang tidak kamu kenal.|uang -20
Syukuran SK|Kabar SK-mu bocor di grup. Traktir semua pemain.|bayar_semua 4
#jalanan untung
Apel Dibatalkan|Hujan turun jam 07.25. Nasi uduk jadi lebih nikmat.|uang 5
Mutasi Pulang Kampung|SK mutasi keluar, kali ini dekat rumah mertua. Gaji dobel kalau melewati Start!|mutasi
Kantor Baru Butuh Orang|Kamu dikirim ke kantor baru, ongkosnya ditanggung. Gaji dobel kalau melewati Start!|mutasi
Penempatan Idaman|Pilihan pertamamu dikabulkan. Kamu curiga, tapi tetap berangkat. Gaji dobel kalau melewati Start!|mutasi
Boleh Kerja dari Rumah|Bensin utuh, celana kerjanya sarung.|uang 8
Kotak Kue Rapat|Pulang membawa tiga kotak kue rapat. Makan malam aman.|uang 3
Keripik Koperasi|Keripik buatan rumahmu laris di koperasi kantor.|uang 20
Penyelamat Proyektor|Cuma kamu yang bisa menyambungkan proyektor. Pimpinan terharu, kamu naik pangkat.|naik
Juara Tarik Tambang|Kantormu juara lomba tujuh belasan. Hadiahnya dibagi rata.|uang 40
Mutasi Ikut Pasangan|SK mutasi mendekatkan kamu dengan pasangan. Mertua ikut senang. Gaji dobel kalau melewati Start!|mutasi
Biduan Kantor|Kamu menyanyi di acara akhir tahun. Semua pemain ikut menyawer.|terima_semua 3
#jalanan rugi
Berjauhan Lagi|Baru sebulan serumah dengan keluarga, SK mutasi datang lagi.|mutasi
Mutasi Dadakan|SK keluar Jumat sore, Senin pagi sudah harus melapor.|mutasi
Rotasi Nasional|Semua digeser satu kursi. Kursimu kebetulan paling jauh.|mutasi
Terlalu Banyak Bertanya|Kamu bertanya di rapat. Jawabannya berupa SK mutasi.|mutasi
Ditempatkan di Pelosok|Sinyalnya ada di pohon kelapa nomor tiga.|mutasi
Ngopi Jam Kerja|Ketahuan di warung kopi pukul sepuluh. Katanya rapat koordinasi.|disiplin ringan
Joget Pakai Seragam|Siaran langsung joget di jam pelayanan. Penontonnya termasuk pimpinan.|disiplin ringan
Titip Absen|Absenmu dititipkan ke teman. Temanmu juga titip absen.|disiplin sedang
Konsumsi Rapat|Makan siangnya gratis, obat sakit perutnya bayar sendiri.|uang -10
Tilang Kamera|Mengejar apel pagi lewat lampu merah. Fotonya bagus, tagihannya juga.|uang -15
Hemat Pendingin|Pendingin ruangan dimatikan demi efisiensi. Kamu beli kipas sendiri.|uang -6
""", 'wira': """
#proyek untung
Menang Tender|Menang tender karena harganya memang bagus. Kamu sendiri sampai tidak percaya.|uang 60
Pesanan Akhir Tahun|Anggaran instansi harus habis. Semua minta barang dikirim besok.|uang 40
Masuk Katalog Pengadaan|Produkmu akhirnya tayang setelah mengunggah berkas yang sama sebelas kali.|uang 35
Investor Datang|Ada yang menanam modal sungguhan. Bukan teman lama yang ajak bisnis mendadak.|uang 200
Izin Sehari Jadi|Izin usaha terbit dalam sehari. Petugasnya kamu ajak foto bersama.|uang 25
Surat Lengkap|Ternyata semua suratmu lengkap. Simpan kartu ini untuk bebas dari penjara, bisa juga dijual.|bebas
Buka Cabang|Cabang kedua dibuka. Spanduknya lebih besar dari tokonya.|naik
Ekspansi|Ada lokasi bagus di pulau lain. Omzet dobel kalau melewati Start!|mutasi
Juara Pameran|Produkmu menang pameran usaha kecil. Pialanya dipajang di kasir.|uang 75
Kerja Sama Besar|Semua pemain ikut memesan barangmu.|terima_semua 10
#proyek rugi
Tagihan Menggantung|Pekerjaan selesai Januari. Pembayarannya menunggu revisi, lalu revisi dari revisi.|uang -60
Uang Pelicin|Kamu memberi amplop biar urusan lancar. Yang lancar malah borgolnya. Langsung masuk penjara.|penjara
Izin Lima Loket|Loket kelima minta surat dari loket pertama. Loket pertama sedang istirahat.|uang -25
Aplikasi Izin Ganti Lagi|Semua berkas harus diunggah ulang. Biayanya juga.|uang -40
Proyek Mangkrak|Pemberi kerja menghilang. Fondasinya sekarang jadi kolam lele.|uang -75
Salah Ketik Angka Nol|Kurang satu angka nol di penawaranmu. Selisihnya kamu yang tanggung.|uang -200
Disegel Sementara|Papan namamu kelebihan dua sentimeter. Tokomu disegel.|phk
Uang Koordinasi|Yang pakai rompi minta uang koordinasi. Padahal tidak ada yang koordinasi.|uang -30
Pemeriksaan Mendadak|Pembukuan diperiksa. Pemain paling kaya membayar denda 15% dari uang tunainya.|audit 15
Retribusi Berlapis|Papan nama, kebersihan, dan parkir ditagih terpisah. Bayar 5% gaji untuk tiap bangunanmu.|per_bangunan -5
#brankas untung
Panen Lebaran|Jualan seminggu setara tiga bulan. Kakimu tidak terasa lagi.|uang 100
Kredit Usaha Cair|Kredit usaha rakyat cair tanpa drama.|uang 35
Utang Pelanggan Lunas|Pelanggan yang janji bayar besok sejak tahun lalu akhirnya datang.|uang 30
Diskon Pemasok|Pemasok salah hitung, lalu ikhlas.|uang 20
Keringanan Pajak|Usaha kecilmu benar-benar dapat keringanan. Tolong difoto.|uang 20
Notaris Teliti|Notarismu menyimpan semua bukti. Simpan kartu ini untuk bebas dari penjara, bisa juga dijual.|bebas
Usaha Naik Kelas|Dari buku tulis ke mesin kasir. Omzet dasarmu naik!|naik
Arisan Pedagang|Kocokan arisan jatuh ke kamu. Tiap pemain setor.|terima_semua 5
Koperasi Sehat|Koperasi pasar membagi keuntungan. Ketuanya masih ada di tempat.|uang 15
Uang Receh Setahun|Kaleng receh di bawah kasir akhirnya dihitung.|uang 12
#brankas rugi
Kasbon Pelanggan|Catat dulu ya, Bos. Bukunya sudah jilid tiga.|uang -15
Judi Online|Modal toko dipakai judi online. Bandar tidak pernah kalah. Jangan dicoba di dunia nyata!|uang -100
Pinjol Modal Usaha|Uangnya masuk dalam semenit. Tagihannya datang lima kali tiap lewat Start.|pinjol 100 30 5
Barang Retur|Pembeli mengembalikan barang. Isinya sudah diganti batu bata.|uang -50
Karyawan Tetap Gajian|Toko sepi, karyawan tetap gajian. Kamu makan mi instan.|uang -40
Potongan Lokapasar|Potongan aplikasi naik lagi. Untungmu tinggal ucapan terima kasih.|uang -20
Iuran Sukarela Wajib|Iurannya sukarela, tapi nominalnya sudah ditulis di pintu tokomu.|uang -10
Gratis Ongkir|Ongkirnya gratis untuk pembeli, bukan untukmu.|uang -18
Tujuh Proposal|Tujuh proposal lomba tujuh belasan datang sekaligus.|uang -12
Traktiran Bos|Kan kamu bosnya. Traktir semua pemain.|bayar_semua 4
#jalanan untung
Borongan Nasi Kotak|Pesanan 200 nasi kotak lunas di muka. Tidak ada yang utang!|uang 20
Daganganmu Viral|Diulas food vlogger. Antreannya sampai kelurahan sebelah.|uang 40
Uang di Celemek|Ketemu uang di saku celemek yang baru dicuci. Agak kusut, tetap laku.|uang 2
Orderan Hujan|Hujan deras, orderan membanjir. Jalanannya juga.|uang 8
Pelanggan Setia|Sepuluh tahun beli di tempatmu dan tidak pernah menawar.|uang 5
Dilirik Pembeli Besar|Pembeli besar mencicipi daganganmu dan minta dikirim rutin. Usahamu naik kelas!|naik
Tukang Parkir Jujur|Tukang parkir menolak uang dari pelangganmu. Kamu terharu.|uang 3
Pindah ke Tempat Ramai|Dapat lokasi baru yang ramai. Omzet dobel kalau melewati Start!|mutasi
Jualan Siaran Langsung|Kamu jualan sambil joget. Semua pemain ikut membeli.|terima_semua 3
Stok Lama Laku|Barang yang mengendap lima tahun mendadak jadi tren.|uang 18
#jalanan rugi
Razia Lapak|Lapakmu dianggap menghalangi trotoar. Trotoarnya sendiri belum dibuat.|uang -20
Minta Jatah|Ada yang datang menjaga keamanan. Dari dirinya sendiri.|uang -10
Peluit Parkir|Pembeli batal mampir karena peluitnya lebih cepat dari senyummu.|uang -6
Harga Bahan Naik|Bahan naik, harga jual tidak boleh ikut. Pelanggan sudah hafal.|uang -15
Listrik Padam|Listrik padam enam jam. Isi lemari esmu ikut padam.|uang -8
Bintang Satu|Rasanya enak, kirimnya cepat, tapi hari itu hujan. Bintang satu.|uang -5
Pesaing Sebelah|Jualannya sama, spanduknya lebih besar.|uang -12
Jalan Digali|Jalan depan toko digali tanpa jadwal selesai. Tidak ada yang bisa masuk.|phk
Kontrakan Habis|Pemilik kiosmu mau buka usaha yang sama persis. Kamu harus pindah.|mutasi
Pesanan Fiktif|Dua ratus porsi diantar. Alamatnya lapangan kosong.|uang -40
"""}
h = {}
for kerja, teks in K.items():
    h[kerja] = {}; kini = None; judul = set()
    for l in teks.strip().split('\n'):
        if l[0] == '#':
            d, s = l[1:].split(); h[kerja].setdefault(d, {'nama': d}); kini = h[kerja][d][s] = []; continue
        t, x, e = l.split('|'); assert (t) not in judul, t; judul.add(t)
        ef = []
        for y in e.split(';'):
            a = y.split(); ef.append([a[0]] + [int(z) if z.lstrip('-').isdigit() else z for z in a[1:]])
        kini.append({'t': t, 'x': x, 'e': ef})
    for d in h[kerja]:
        assert len(h[kerja][d]['untung']) == len(h[kerja][d]['rugi']) >= 10, (kerja, d)
    print(kerja, 'mutasi:', sum(c['e'][0][0] == 'mutasi' for d in h[kerja].values() for s in ('untung', 'rugi') for c in d[s]))
json.dump(h, open(A + '/data/kartu/nusantara.json', 'w'), ensure_ascii=False, indent=1)
