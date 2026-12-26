#!/usr/bin/env python3
"""Papan mode pulau: 22 kota/kabupaten per pulau, urut UMK 2027 termurah ke termahal.
Angka = UMK 2027 dalam ribu rupiah (atlas.ingeos.co/umk, 25 Des 2026). '~' = belum resmi, taksiran
UMK 2026 x kenaikan UMP provinsinya (Wamena: angka 2026 apa adanya). '*' = ibu kota provinsi."""
import json, os
A = os.path.join(os.path.dirname(__file__), '..')
P = {
'sumatera': ('Sumatera', ["Pelabuhan Bakauheni", "Bandara Minangkabau", "Pelabuhan Belawan", "Bandara Kualanamu"],
 "Rejang Lebong 3074, Lampung Barat 3285, Bengkulu* 3297, Bukittinggi 3383, Padang* 3383, Samosir 3410, Nias 3410, Langkat 3600, Kerinci 3712, Bandar Lampung* 3763, Karo 4061, Jambi* 4143, Aceh Tengah 4197, Sabang 4197, Tanjungpinang* 4229, Pekanbaru* 4286, Belitung 4299, Pangkalpinang* 4299, Banda Aceh* ~4443, Palembang* 4488, Medan* 4595, Batam 5817"),
'jawa': ('Jawa', ["Pelabuhan Merak", "Terminal Purabaya", "Stasiun Gambir", "Bandara Soetta"],
 "Banyumas 2658, Wonogiri 2668, Gunungkidul 2726, Pacitan 2730, Sumenep 2743, Solo 2796, Yogyakarta* 3015, Kudus 3070, Garut 3096, Cirebon 3123, Banyuwangi 3224, Jember 3277, Lebak 3601, Malang 4009, Semarang* 4012, Serang* 4982, Bandung* 5075, Purwakarta 5425, Surabaya* 5659, Bogor 5822, Jakarta* 6137, Bekasi 6480"),
'kalimantan': ('Kalimantan', ["Pelabuhan Trisakti", "Bandara Supadio", "Pelabuhan Semayang", "Bandara Sepinggan"],
 "Kapuas Hulu 3367, Sintang 3414, Sambas 3456, Pontianak* 3482, Singkawang 3564, Ketapang 3837, Kapuas 4002, Palangka Raya* 4016, Nunukan 4052, Banjar 4055, Bontang 4073, Banjarbaru* 4155, Tanjung Selor* 4174, Malinau 4178, Banjarmasin 4207, Kotabaru 4240, Kukar 4288, Balikpapan 4316, Samarinda* 4353, Penajam 4552, Berau 4621, Tarakan 5054"),
'sulawesi': ('Sulawesi', ["Pelabuhan Pantoloan", "Stasiun Maros", "Bandara Samrat", "Bandara Hasanuddin"],
 "Donggala ~3452, Banggai ~3452, Majene 3502, Poso ~3549, Mamuju* ~3553, Wakatobi 3568, Konawe 3568, Baubau 3568, Boalemo 3748, Gorontalo* 3748, Kendari* ~3794, Palu* ~3930, Kolaka ~3980, Tana Toraja 4234, Bone 4234, Parepare 4234, Luwu Timur 4249, Tomohon 4323, Bitung 4323, Manado* ~4345, Makassar* 4492, Morowali ~4585"),
'balinusra': ('Bali–Nusa Tenggara', ["Pelabuhan Lembar", "Pelabuhan Padangbai", "Bandara Komodo", "Bandara Ngurah Rai"],
 "Alor 2602, Belu 2602, Ende 2602, Sumba Timur 2602, Manggarai Barat 2602, Kupang* ~2684, Sumbawa 2921, Lombok Tengah 2936, Lombok Utara 2942, Dompu 2945, Bima 3061, Sumbawa Barat 3201, Mataram* 3244, Karangasem 4559, Bangli 4559, Klungkung 4559, Jembrana 4559, Buleleng 4559, Tabanan 4589, Gianyar 4652, Denpasar* 4787, Badung 4900"),
'malukupapua': ('Maluku–Papua', ["Pelabuhan Ambon", "Pelabuhan Sorong", "Bandara Pattimura", "Bandara Sentani"],
 "Buru 3585, Maluku Tengah 3585, Tual 3585, Ambon* ~3635, Morotai 3651, Halmahera Tengah 3651, Sofifi* 3651, Ternate ~3744, Raja Ampat 4043, Sorong* 4043, Kaimana 4118, Fakfak 4118, Manokwari* 4118, Paniai 4286, Nabire* 4286, Wamena* ~4509, Yapen 4661, Biak 4661, Jayapura* 4661, Asmat 4772, Merauke* 4772, Mimika ~5006"),
}
P['nusantara'] = ('Nusantara', ["Bandara Sentani", "Pelabuhan Tanjung Perak", "Stasiun Gambir", "Bandara Soetta"],
 "Kupang* ~2684, Yogyakarta* 3015, Mataram* 3244, Padang* 3383, Pontianak* 3482, Ambon* ~3635, Gorontalo* 3748, Semarang* 4012, Manokwari* 4118, Banjarbaru* 4155, Pekanbaru* 4286, Manado* ~4345, Samarinda* 4353, Banda Aceh* ~4443, Palembang* 4488, Makassar* 4492, Medan* 4595, Jayapura* 4661, Denpasar* 4787, Bandung* 5075, Surabaya* 5659, Jakarta* 6137")
# Gaji awal pulau = rata-rata UMP 2027 semua provinsi di pulau itu (Kemnaker lewat Katadata)
UMP = {
'sumatera': [4197134, 3410000, 3383258, 4031142, 3711516, 4210059, 3059085, 3285152, 4299000, 4229356],
'jawa': [6136941, 3372828, 3000000, 2655454, 2725000, 2730000],
'kalimantan': [3316862, 3949697, 4055221, 4046360, 4027901],
'sulawesi': [4323465, 3748000, 3452372, 3502290, 4233913, 3568198],
'balinusra': [4559287, 2921059, 2602441],
'malukupapua': [3584844, 3650650, 4661424, 4118000, 4042500, 4285848, 4771600, 4285850],
}
GAJI_PNS = 2785700 + 5000000  # gaji pokok III/a masa kerja 0 (PP 5/2024) + tunjangan rata-rata
# tangga harga (persen gaji awal): dalam satu warna selisihnya paling besar sekitar 1,2x
T = [12, 13, 22, 25, 27, 29, 32, 35, 39, 42, 45, 47, 50, 53, 71, 75, 80, 100, 110, 118, 126, 142]
dasar = json.load(open(A + '/data/peta/jakarta.json'))
b = lambda x, k: int(round(x / k)) * k
for id_, (nama, st, teks) in P.items():
    kota = []
    for x in teks.split(', '):
        n, u = x.rsplit(' ', 1)
        kota.append((n.rstrip('*'), int(u.strip('~')), '*' in n))
    assert len(kota) == 22 and len({k[0] for k in kota}) == 22, id_
    assert [k[1] for k in kota] == sorted(k[1] for k in kota), id_
    umr = GAJI_PNS if id_ == 'nusantara' else b(sum(UMP[id_]) / len(UMP[id_]), 1000)
    j = json.loads(json.dumps(dasar)); it = iter(zip(kota, T)); s = iter(st); grup = {}
    for q in j['petak']:
        if q['j'] == 'tanah':
            k, t = next(it); q['nama'] = k[0]; q['harga'] = b(umr * t / 100, 10000)
            grup.setdefault(q.get('g', q.get('grup')), []).append(q['harga'])
        elif q['j'] == 'stasiun': q['nama'] = next(s); q['harga'] = b(umr * .8, 100000)
        elif q['j'] == 'utilitas': q['harga'] = b(umr * .53, 100000)
    for g, h in grup.items(): assert max(h) / min(h) <= 1.27, (id_, g, h)
    ss = b(umr * .08, 10000)
    j.update(id=id_, nama=nama, umr=umr, stasiun_sewa=[ss, ss * 2, ss * 4, ss * 8],
             utilitas_kali=[b(umr * .008, 1000), b(umr * .02, 1000)], denda=ss, liburan=b(umr * .016, 5000))
    if id_ == 'nusantara':  # gaji PNS tak pernah berhenti, sewa dinaikkan supaya permainan tetap tamat
        for g in j['grup'].values(): g['sewa'] = round(g['sewa'] * 1.25, 4)
    kep = json.dumps({k: v for k, v in j.items() if k != 'petak'}, ensure_ascii=False, indent=1)[:-2]
    open(A + '/data/peta/%s.json' % id_, 'w').write(kep + ',\n "petak":[\n' + ',\n'.join('  ' + json.dumps(q, ensure_ascii=False, separators=(',', ':')) for q in j['petak']) + '\n ]\n}\n')
    print(id_, umr, 'ibu kota:', sum(k[2] for k in kota), 'denda', ss, 'liburan', j['liburan'])

# Kartu khas pulau: kode (dek+sisi+nomor) | judul | isi. Efek mengikuti data/kartu.json.
K = {}
K['sumatera'] = """
PU1|Tambal Lintas Sumatera|Jalan lintas ditambal lagi di titik yang sama. Kamu pemasok aspalnya.
PU2|Rapat Sambil Makan|Rapat penghematan digelar di rumah makan Padang. Semua piring dihitung, kamu yang punya warung.
PU6|Pemandu Danau|Rombongan studi banding maunya ke Danau Toba. Kamu yang antar naik kapal.
PU8|Juara Tugu Durian|Desain tugu durianmu menang sayembara. Warga bingung, juri kekenyangan.
PR3|Gapura Selamat Datang|Gapura batas provinsi yang kamu bangun miring sebelum diresmikan. Bayar perbaikan.
PR9|Peresmian Meriah|Yang diresmikan cuma halte, orgen tunggalnya sampai subuh. Kamu panitianya.
BU7|Arisan Perantau|Kocokan arisan perantau jatuh ke kamu. Tiap pemain setor.
BR0|Musim Pesta|Lima undangan pesta adat dalam sebulan. Amplop dan ulosnya jangan ketinggalan.
BR9|Traktir Kopi|Kamu ketahuan ulang tahun di warung kopi Aceh. Traktir semua pemain.
JU0|Borongan Rendang|Pesanan 200 bungkus nasi rendang lunas di muka. Tidak ada yang utang!
JU1|Pempekmu Viral|Pempek buatanmu diulas food vlogger. Cukonya sampai diminum langsung.
JU3|Panen Durian|Durian runtuh, harfiah. Untung tidak kena kepala.
JU8|Gondang Dadakan|Iseng ikut manortor di pesta orang, malah disawer semua pemain.
JR0|Parkir Mendadak|Berhenti beli bika ambon semenit, pulang sudah ada peluit.
JR3|Mogok di Tanjakan|Truk mogok di tanjakan, kamu ikut antre lima jam. Bekal dan bensin habis.
JR5|Lubang Jalan Lintas|Lubangnya lebih besar dari ban. Peleknya jadi oval."""
K['jawa'] = """
PU1|Trotoar Musiman|Trotoar dibongkar tiap akhir tahun. Kamu pemasok kerikilnya.
PU2|Sarasehan Hemat|Sarasehan hidup hemat digelar di hotel bintang lima. Kamu yang urus tumpeng.
PU6|Pemandu Studi Banding|Rombongan studi banding maunya ke pusat oleh-oleh. Kamu pemandunya.
PU8|Juara Tugu Tahu|Desain tugu tahu raksasamu menang sayembara. Warga bingung, juri lapar.
PR3|Flyover Tanggung|Jalan layangmu berhenti tepat di depan sawah. Bayar perbaikan.
PR9|Peresmian Meriah|Yang diresmikan cuma gapura gang, wayangannya semalam suntuk. Kamu panitianya.
BU7|Arisan Trah|Kocokan arisan keluarga besar jatuh ke kamu. Tiap pemain setor.
BR0|Musim Hajatan|Lima hajatan dalam sehari, tiga di antaranya menutup jalan. Amplopnya jangan kosong.
BR9|Traktir Angkringan|Kamu ketahuan ulang tahun di angkringan. Traktir semua pemain.
JU0|Borongan Nasi Gudeg|Pesanan 200 besek gudeg lunas di muka. Tidak ada yang utang!
JU1|Rujak Cingurmu Viral|Rujak cingurmu diulas food vlogger. Antreannya sampai kelurahan sebelah.
JU3|Rezeki Mudik|Arus mudik lewat depan rumah. Es kelapamu habis sebelum zuhur.
JU8|Klakson Telolet|Bus telolet berhenti di depanmu, kamu joget. Semua pemain ikut menyawer.
JR0|Parkir Minimarket|Tulisannya parkir gratis. Peluitnya tidak setuju.
JR3|Macet Pantura|Delapan jam di pantura cuma maju dua kabupaten. Bensin dan sabar habis.
JR5|Kereta Penuh|Ketinggalan kereta karena pintunya penuh orang. Terpaksa naik ojek."""
K['kalimantan'] = """
PU1|Pengeruk Sungai Abadi|Sungai yang baru dikeruk dangkal lagi. Kamu yang punya kapal keruknya.
PU2|Seminar Hutan|Seminar pelestarian hutan memakai meja kayu utuh. Kamu yang urus katering.
PU6|Pemandu Susur Sungai|Rombongan studi banding maunya susur sungai. Kamu yang punya klotoknya.
PU8|Juara Tugu Bekantan|Patung bekantanmu menang sayembara. Hidungnya makan separuh anggaran.
PR3|Jembatan Baru Miring|Jembatan ulin garapanmu miring sebelum gunting pita. Bayar perbaikan.
PR9|Peresmian Meriah|Yang diresmikan cuma dermaga kecil, panggungnya sebesar tongkang. Kamu panitianya.
BU7|Arisan Dermaga|Kocokan arisan warga dermaga jatuh ke kamu. Tiap pemain setor.
BR0|Musim Kawinan|Lima undangan kawin, tiga harus naik perahu. Amplopnya jangan basah.
BR9|Traktir Soto Banjar|Kamu ketahuan ulang tahun. Traktir soto semua pemain.
JU0|Borongan Nasi Kuning|Pesanan 200 bungkus nasi kuning lunas di muka. Tidak ada yang utang!
JU1|Bubur Pedasmu Viral|Bubur pedas Sambasmu diulas food vlogger. Antreannya sampai seberang sungai.
JU3|Ojek Perahu|Jalan tergenang, perahumu laris jadi ojek.
JU8|Sape Dadakan|Iseng memetik sape di tepi sungai, orang berkerumun. Semua pemain menyawer.
JR1|Kabut Asap|Asap tebal. Jemuranmu wangi sangit dan kamu borong masker.
JR3|Antre Solar|Antre solar seharian di tanah penghasil energi. Orderan hari ini lewat.
JR8|Listrik Byarpet|Tetangga lampu jalan tambang, rumahmu pakai lilin."""
K['sulawesi'] = """
PU1|Dermaga Abadi|Dermaga yang baru jadi dianggarkan lagi. Kamu pemasok kayunya.
PU2|Rapat Rasa Coto|Rapat penghematan digelar di hotel, tapi semua minta coto. Kamu yang punya warungnya.
PU6|Pemandu Selam|Rombongan studi banding maunya menyelam di Bunaken. Kamu yang sewakan pelampung.
PU8|Juara Tugu Cakalang|Desain tugu cakalangmu menang sayembara. Kucing sekota ikut merayakan.
PR3|Tanggul Retak|Tanggul pantai garapanmu retak sebelum gunting pita. Bayar perbaikan.
PR9|Peresmian Meriah|Yang diresmikan cuma lampu taman, panggungnya sebesar konser. Kamu panitianya.
BU7|Arisan Keluarga Besar|Kocokan arisan keluarga besar jatuh ke kamu. Tiap pemain setor.
BR0|Musim Pesta|Lima undangan pesta dalam sepekan. Amplopnya jangan kosong.
BR9|Traktir Pisang Epe|Kamu ketahuan ulang tahun di tepi pantai. Traktir semua pemain.
JU0|Borongan Coto|Pesanan 200 mangkuk coto lunas di muka. Tidak ada yang utang!
JU1|Tinutuanmu Viral|Bubur Manado buatanmu diulas food vlogger. Sambalnya bikin dia menangis haru.
JU3|Tangkapan Besar|Ikan cakalang sedang murah hati. Jaringmu penuh.
JU8|Kolintang Dadakan|Iseng main kolintang di hajatan, direkam orang. Semua pemain menyawer.
JR0|Parkir Losari|Turun foto semenit, naik mobil sudah ada yang bilang terus, terus.
JR3|Kapal Ditunda|Ombak tinggi, kapalmu ditunda dua hari. Bayar penginapan.
JR7|Debu Truk Nikel|Truk tambang lewat tanpa henti. Bayar cuci mobil, cuci baju, cuci muka."""
K['balinusra'] = """
PU1|Tambal Jalan Wisata|Jalan ke pantai ditambal tiap musim liburan. Kamu pemasok aspalnya.
PU2|Seminar di Vila|Seminar penghematan digelar di vila tepi tebing. Kamu yang urus katering.
PU6|Pemandu Komodo|Rombongan studi banding maunya lihat komodo. Kamu dapat honor dan pelajaran lari.
PU8|Juara Patung Kuda|Patung kuda Sumbamu menang sayembara. Kudanya tampak lebih percaya diri dari kamu.
PR3|Embung Bocor|Embung garapanmu bocor tepat di musim kemarau. Bayar perbaikan.
PR9|Peresmian Meriah|Yang diresmikan cuma papan selamat datang, panggungnya sebesar konser. Kamu panitianya.
BU7|Arisan Kampung|Kocokan arisan kampung jatuh ke kamu. Tiap pemain setor.
BR0|Musim Undangan|Lima undangan dalam sepekan, dua di pulau seberang. Amplopnya jangan kosong.
BR9|Traktir Jagung Bose|Kamu ketahuan ulang tahun. Traktir semua pemain.
JU0|Borongan Ayam Taliwang|Pesanan 200 ayam taliwang lunas di muka. Tidak ada yang utang!
JU1|Kopi Floresmu Viral|Kopi buatanmu diulas vlogger mancanegara. Namanya salah tulis, untungnya benar.
JU3|Musim Turis|Turis datang serombongan, semuanya mau sewa motor.
JU8|Sasando Dadakan|Iseng memetik sasando di pantai, orang berkerumun. Semua pemain menyawer.
JR0|Parkir Pantai|Pantainya gratis. Parkir, toilet, dan duduknya tidak.
JR3|Macet Jalur Pantai|Tiga jam menuju matahari terbenam. Sampai sana sudah gelap.
JR5|Dikejar Monyet|Kacamatamu direbut monyet. Tebusannya pisang satu tandan."""
K['malukupapua'] = """
PU1|Landasan Perintis|Landasan kecil diaspal lagi. Aspalnya naik kapal seminggu, kamu pemasoknya.
PU2|Seminar Ikan|Seminar cinta ikan menyajikan ayam. Kamu yang urus katering, tidak ikut menyusun menu.
PU6|Pemandu Raja Ampat|Rombongan studi banding maunya menyelam. Kamu yang punya perahunya.
PU8|Juara Tugu Cenderawasih|Desain tugu cenderawasihmu menang sayembara. Bulunya saja tiga lantai.
PR3|Dermaga Miring|Dermaga garapanmu miring sebelum gunting pita. Bayar perbaikan.
PR9|Peresmian Meriah|Yang diresmikan cuma satu tiang sinyal, panggungnya sebesar konser. Kamu panitianya.
BU7|Arisan Pelabuhan|Kocokan arisan orang pelabuhan jatuh ke kamu. Tiap pemain setor.
BR0|Musim Pesta|Lima undangan pesta, tiap undangan beda pulau. Ongkos perahunya lebih besar dari amplopnya.
BR5|Ongkos Kirim|Barangnya Rp20 ribu, ongkos kirimnya bikin duduk dulu.
BR9|Traktir Papeda|Kamu ketahuan ulang tahun. Traktir papeda dan ikan kuah kuning semua pemain.
JU0|Borongan Ikan Bakar|Pesanan 200 porsi ikan bakar lunas di muka. Tidak ada yang utang!
JU1|Kopi Wamenamu Viral|Kopimu diulas vlogger. Antreannya sampai bandara.
JU3|Panen Pala|Pala sedang mahal, kebunmu sedang lebat.
JU8|Tifa Dadakan|Iseng menabuh tifa di pantai, orang ikut menari. Semua pemain menyawer.
JR3|Pesawat Ditunda|Kabut turun, pesawat kecilmu ditunda sampai besok. Bayar penginapan.
JR7|Hilang Sinyal|Transfer gagal terus, sinyalnya cuma ada di atas bukit. Bayar ojek naik bukit."""
kd = json.load(open(A + '/data/kartu.json'))
DEK = {'P': 'proyek', 'B': 'brankas', 'J': 'jalanan'}; SISI = {'U': 'untung', 'R': 'rugi'}
for id_ in K:
    h = json.loads(json.dumps(kd)); n = 0
    for l in K[id_].strip().split('\n'):
        kode, t, x = l.split('|'); c = h[DEK[kode[0]]][SISI[kode[1]]][int(kode[2])]
        c['t'], c['x'] = t, x; n += 1
    json.dump(h, open(A + '/data/kartu/%s.json' % id_, 'w'), ensure_ascii=False, indent=1)
    print(id_, n, 'kartu khas')
