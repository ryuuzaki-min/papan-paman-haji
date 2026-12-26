# Papan Paman Haji

Game papan keluarga dengan satir sosial Indonesia, untuk 2 sampai 6 pemain di satu HP Android. Edisi: Jakarta, Bandung, Banjar Raya, Solo, serta mode pulau: Sumatera, Jawa, Kalimantan, Sulawesi, Bali–Nusa Tenggara, dan Maluku–Papua. Papan Nusantara punya dua profesi: PNS dan wiraswasta.

Unduh APK di halaman **Releases**.

Seluruh tokoh dan kejadian fiktif. Hak cipta dilindungi, lihat [LICENSE](LICENSE).

## Untuk pengembang

Godot 4.5.1, GDScript.

| Bagian | Isi |
| --- | --- |
| `data/peta/` | Satu berkas per papan. Kota baru = berkas JSON baru |
| `data/kartu.json`, `data/pinjaman.json` | 60 kartu dan teks brosur pinjaman |
| `scripts/mesin.gd` | Semua aturan, terpisah dari tampilan |
| `scripts/bot.gd` | Keputusan bot |
| `scripts/permainan.gd`, `papan.gd` | Layar permainan |
| `alat/` | Pembuat gambar, musik, dan efek suara |
| `tests/` | Simulasi keseimbangan, uji aksi acak, uji layar |

```
godot --headless -s tests/simulasi.gd -- 200 normal 4
godot --headless -s tests/acak.gd
alat/uji_layar.sh 120 4 2
```

Agar APK dari GitHub Actions bisa menimpa versi lama, isi secret `KEYSTORE_BASE64` dan `KEYSTORE_SANDI`.
