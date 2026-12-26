#!/usr/bin/env python3
"""Kartu keluarga dan tetangga: ditambahkan ke semua dek di semua papan. judul | isi | efek"""
import json, os
A = os.path.join(os.path.dirname(__file__), '..')
K = """
#proyek untung
Mandor Rumah Mertua|Kamu jadi mandor renovasi rumah mertua. Upahnya uang sungguhan, bukan cuma ucapan terima kasih.|uang 40
Warisan Dibagi Rata|Tanah kakek laku dan dibagi rata tanpa ribut. Peristiwa langka, tolong difoto.|uang 100
Pagar Tetangga|Tetangga memesan pagar kepadamu dan bayar lunas di muka.|uang 25
Tabungan Rahasia Bapak|Bapak diam-diam menabung untuk modalmu. Kamu pura-pura kelilipan.|uang 60
#proyek rugi
Atap Rumah Ibu Bocor|Semua anak sayang ibu. Kebetulan yang rumahnya paling dekat cuma kamu.|uang -50
Usaha Ketiga Adik Ipar|Adik ipar buka usaha ketiga dan butuh modal. Dua yang pertama jangan ditanya.|uang -60
Salah Bongkar|Tukang yang kamu panggil malah membongkar pagar tetangga. Ganti pagarnya.|uang -30
Motor Atas Namamu|Yang naik motornya adik ipar. Yang ditelepon penagihnya kamu.|uang -40
#brankas untung
Kiriman Ibu|Harusnya kamu yang mengirim uang. Ibu malah kirim duluan, katanya buat jajan.|uang 20
Utang Sepupu Lunas|Sepupu melunasi utang lima tahun lalu tanpa ditagih. Kamu cek tanggalan.|uang 35
Arisan Ibu Cair|Kocokan arisan ibu keluar. Kamu kebagian karena rajin membayari iurannya.|uang 25
THR dari Om|Umurmu sudah segini dan masih dapat THR dari om. Diterima dengan khidmat.|uang 15
#brankas rugi
Arisan Orang Tua|Ibu ikut tiga arisan sekaligus. Yang setor kamu.|uang -20
Angsuran Adik Ipar|Katanya cuma tiga bulan, Kak. Ini bulan kesebelas.|uang -35
Saudara Pinjam Uang|Pinjamnya lewat telepon sambil terisak. Besoknya fotonya di pantai.|uang -30
Kumpul Keluarga Besar|Acaranya butuh tenda, katering, dan kamu.|uang -20
#jalanan untung
Mangga Tetangga|Pohon mangga tetangga panen. Kamu dapat sekeranjang dan sisanya boleh dijual.|uang 5
Titip Rumah|Tetangga mudik, kamu yang jaga rumahnya. Pulangnya ia bawa oleh-oleh dan amplop.|uang 15
Dijemput Bapak|Motormu mogok dan bapak datang menjemput. Bensinnya sekalian dibayari.|uang 6
Karaoke Keluarga|Kamu juara karaoke kumpul keluarga. Semua pemain ikut menyawer.|terima_semua 3
#jalanan rugi
Oleh-oleh Sekampung|Pulang kampung bawa satu kardus oleh-oleh. Yang antre tiga RT.|uang -12
Antar Saudara|Saudara minta diantar ke bandara jam tiga pagi. Bensin dan parkirnya kamu.|uang -8
Sebelas Keponakan|Keponakanmu sebelas orang. Ulang tahunnya bulan ini semua.|uang -10
Tetangga Hajatan|Tendanya menutup pintu rumahmu. Amplopnya tetap wajib.|uang -8
"""
h = {}
for l in K.strip().split('\n'):
    if l[0] == '#':
        d, s = l[1:].split(); kini = h.setdefault(d, {})[s] = []; continue
    t, x, e = l.split('|'); a = e.split(); kini.append({'t': t, 'x': x, 'e': [[a[0], int(a[1])]]})
json.dump(h, open(A + '/data/kartu/keluarga.json', 'w'), ensure_ascii=False, indent=1)
print({d: [len(h[d][s]) for s in h[d]] for d in h})
