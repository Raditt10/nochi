# 6. Kustomisasi

Semua kode Nochi ada di folder tempat kamu memasangnya. Setelah mengubah sesuatu, matikan dan nyalakan lagi Nochi (atau tekan `Ctrl+Super+Alt+R` di caelestia), dan jalankan `./check.sh` untuk memastikan tidak ada yang rusak.

Perubahanmu bisa bentrok dengan `git pull`. Simpan dulu dengan `git stash`, atau buat *fork* sendiri.

## Sifat dan gaya bicara

Ubah `prompt.md`. Isinya instruksi biasa dalam bahasa Inggris, dan boleh ditulis dalam bahasa Indonesia. Yang paling sering diubah:

- **Sifat:** baris yang dimulai dengan "Your reply appears in a small card". Panjang jawaban juga diatur di situ, sekitar 40 kata.
- **Kebiasaan:** tambahkan baris sendiri, misalnya "Kalau diminta membuka browser, pakai Firefox."
- **Perintah desktop:** bagian bawah berisi cara membuka aplikasi, memindah jendela, dan mengambil tangkapan layar di Hyprland.

`prompt.md` dibaca setiap kali Nochi mulai bekerja, jadi perubahannya berlaku tanpa memuat ulang.

## Suara

Orangnya dipilih di [pengaturan](pengaturan.md#suara). Tinggi dan kecepatannya ada di awal `Voice.qml`:

```qml
readonly property real pitch: 1
readonly property real speed: 1.1
```

`pitch` di atas 1 terdengar lebih muda, di bawah 1 lebih berat. Coba berubah sedikit demi sedikit, misalnya 0,05.

## Wajah

Wajahnya digambar dengan kode di `Face.qml`, tanpa gambar.

| Yang diubah | Bagian |
| :--- | :--- |
| Bentuk kepala dan telinga | `resting`, `upright`, dan `drooping`. Tiap baris berisi titik-titik dari pipi sampai puncak kepala. |
| Arah telinga di tiap ekspresi | `pose` di `Ear`. 1 berarti tegak, -1 berarti terkulai. |
| Ukuran mata di tiap ekspresi | `open` di `Eye` |
| Kemiringan kepala | `tilt` di `body` |
| Cahaya mata saat menunggu | Dua `Light` pertama di `Eye`. `blur` adalah lebar sebarannya. |
| Jarak lirikan mata | `reach`. Angka pertama untuk saat menunggu. |

## Warna

Pilihan di [pengaturan](pengaturan.md#warna-tema) berasal dari `accents` di `Settings.qml`. Untuk menambah warna, tulis satu baris lagi:

```qml
{ id: "green", name: "Hijau", pale: "#94d9a0", second: "#d3e58c", deep: "#143d22" }
```

| Kunci | Dipakai untuk |
| :--- | :--- |
| `pale` | Tombol, gelombang suara, dan ujung pertama cahaya di bibirnya |
| `second` | Ujung kedua cahaya di bibirnya |
| `deep` | Ikon di atas `pale`. Di mode terang caelestia, keduanya bertukar. |

Latar dan tulisan di notch memakai `colours`. Di caelestia, isinya mengikuti tema. Di desktop lain, isinya ada di `shell.qml`.

## Perintah yang ditolak

Daftarnya `refused` di `Agent.qml`, dan berlaku di izin **Otomatis** (selain Claude) dan **Edit file**. Tanda `*` cocok dengan apa saja:

```qml
readonly property var refused: ["rm *", "shred *", "git push *--force*", "git push *-f*", "git reset *--hard*", "git clean *"]
```

Misalnya, tambahkan `"docker system prune*"` supaya AI tidak bisa membersihkan Docker.

## Waktu dan batas

| Yang diatur | Bawaan | Lokasi |
| :--- | :--- | :--- |
| Diam sebelum ucapan dianggap selesai | 2 detik | `2000 / interval` di `Notch.qml` |
| Menunggu suara pertama | 8 detik | `8000 / interval` di `Notch.qml` |
| Rekaman paling lama | 2 menit | `120000 / interval` di `Notch.qml` |
| Suara jauh yang diabaikan | Lebih pelan dari 40% kerasnya suaramu (8 dB) | `nearest(…) * 0.4` di dua tempat, `Notch.qml` |
| Menunggu tepukan ketiga | 0,6 detik | `900 : 600` di `Notch.qml` |
| Tepukan paling pelan yang dikenali | Separuh dari tepukan yang [kamu ajarkan](pengaturan.md#tepuk-dua-kali) | `Math.max(taught, loudest) / 2` di `Notch.qml` |
| Bunyi lain yang membatalkan tepukan | Seperdua belas kerasnya tepukan | `loudest / 12` di dua tempat, `Notch.qml` |
| Tepukan diabaikan setelah keyboard atau mouse dipakai | 1 detik | `timeout: 1` di `Notch.qml` |
| Lama satu tepukan beserta gemanya | 0,18 detik | `< 180` di `Notch.qml` |
| Jarak antara dua tepukan | 0,25 sampai 0,6 detik | `> 250` dan `< 600` di `Notch.qml` |
| Jawaban dilipat | 15 detik | `interval: 15000` di `Notch.qml` |
| Tertidur | 5 menit | `interval: 300000` di `Notch.qml` |
| Langkah paling banyak, di luar Claude | 100 | `steps > 100` di `Agent.qml` |
| Menunggu layanan yang tidak menjawab | 60 detik | `interval: 60000` di `Agent.qml` |

## Pintasan

Ganti tombolnya di [tempat kamu membuatnya](instalasi.md#pintasan-keyboard). Di caelestia, ganti `SUPER + A` di `hypr-user.conf` atau `hypr-user.lua` dengan kombinasi lain. Nama pintasannya tetap `caelestia:nochi`.

## Layanan di baris utama

Empat kotak pertama di pengaturan ada di `tiles` di `Settings.qml`. `id` harus sama dengan nama layanan itu di opencode, dan `keys` adalah halaman pembuatan kuncinya. Logonya ditambahkan di `Logo.qml` sebagai garis SVG.

## Bahasa lain

Nochi disetel untuk bahasa Indonesia yang bercampur istilah Inggris. Untuk bahasa lain, ubah keempatnya:

1. **Pendengaran:** `-l id` di `Notch.qml`, misalnya menjadi `-l en`.
2. **Suara:** `{"id"}` di `tts/src/suara.cpp`, lalu jalankan `./install.sh` supaya dibangun ulang. Supertonic mendukung 31 bahasa. Kodenya ada di awal `tts/src/helper.cpp`.
3. **Angka dan satuan yang dibacakan:** `words()` dan `spoken()` di `Voice.qml`.
4. **Tulisan di notch:** teks berbahasa Indonesia di berkas-berkas `.qml`.

AI sendiri menjawab dengan bahasa yang kamu pakai.
