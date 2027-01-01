# 7. Pemecahan masalah

Cari pesannya di tabel, atau ikuti [langkah memeriksa](#memeriksa-sendiri) di bawah.

## Memasang

| Pesan | Penyebab dan solusi |
| :--- | :--- |
| AppImage tidak terbuka saat diklik dua kali | [Izinkan dijalankan](instalasi.md#appimage) dulu. Kalau sudah, jalankan dari terminal dan baca pesannya. |
| "Cannot mount AppImage" | FUSE belum ada. Pasang paket `fuse3`, atau [ekstrak filenya](instalasi.md#yang-dipakai-dari-komputermu). |
| "version `GLIBC_2.34' not found" | Distromu lebih tua dari yang didukung AppImage. Pasang dari [kode sumber](instalasi.md#persyaratan). |
| "belum ada …" | Program itu belum terpasang. Lihat [nama paketnya](instalasi.md#paket-yang-dibutuhkan). |
| "belum ada Quickshell" | Pasang [Quickshell](instalasi.md#paket-yang-dibutuhkan) dulu. |
| "salin dulu caelestia ke …" | caelestia belum ada di folder pribadimu. [Salin dulu](instalasi.md#1-siapkan-caelestia-di-folder-pribadimu). |
| "caelestia-mu bukan versi yang didukung" | Sambungannya hanya cocok dengan caelestia v2.6.0. Tidak ada yang diubah, jadi caelestia-mu aman. Pakai `./install.sh --mandiri`. |
| "Nochi sudah ada di caelestia" | Jalankan `./uninstall.sh` dulu sebelum memakai `--mandiri`, supaya tidak muncul dua. |
| "unduhan … terputus" | Jalankan `./install.sh` lagi. Unduhannya dilanjutkan. |
| "isi … tidak seperti seharusnya" | Berkas yang diterima rusak dan sudah dibuang. Jalankan lagi. |
| "pindahkan folder ini ke alamat tanpa spasi" | Pindahkan foldernya, misalnya ke `~/nochi`, lalu jalankan lagi. |
| "whisper.cpp gagal dibangun" | Baca baris terakhir di berkas log yang disebutkan. Biasanya ada paket pengembangan yang kurang. |
| "bagian Nochi di caelestia sudah berubah" | Berkas caelestia yang disentuh Nochi sudah diedit, jadi pencopot tidak berani mengubahnya. Pasang ulang caelestia. |

## Notch

| Gejala | Solusi |
| :--- | :--- |
| Tidak muncul sama sekali | Jalankan `./nochi`, atau file AppImage-nya, dari terminal dan baca pesannya. |
| Tidak menyala saat login | Desktopmu tidak membaca `~/.config/autostart`. [Tambahkan sendiri perintahnya](instalasi.md#menyalakan). |
| Sudutnya hitam di X11 | Nyalakan *compositor*, misalnya `picom`. Tanpa itu, X11 tidak mengenal transparan. |
| Tidak muncul di caelestia | Muat ulang dengan `Ctrl+Super+Alt+R`. Kalau tetap tidak ada, periksa apakah Nochi dimatikan di quick toggles, lalu jalankan `./install.sh` lagi. |
| Hilang setelah caelestia diperbarui | Sambungannya tertimpa. Lihat [memperbarui caelestia](instalasi.md#memperbarui-caelestia). |
| Hilang setelah foldernya dipindah | Jalankan `./install.sh` dari lokasi yang baru. |
| Tidak ada di quick toggles | [Tampilkan tombolnya](instalasi.md#3-tampilkan-saklarnya-opsional) di pengaturan caelestia. |
| `Super+A` tidak berpengaruh | Coba perintahnya dari terminal: `./nochi talk`. Di caelestia, periksa baris pintasannya di `~/.config/caelestia`, dan pastikan `Super+A` belum dipakai pintasan lain: `hyprctl binds`. |
| Muncul hanya di satu layar | Memang begitu. Nochi hanya ada di layar pertama. |

## Mendengar

| Pesan | Penyebab dan solusi |
| :--- | :--- |
| "Aku nggak dengar apa-apa" | Mikrofon dibisukan, atau masukan bawaannya salah. Lihat [menguji mikrofon](#menguji-mikrofon). |
| "Aku nggak menangkap kata-katanya" | Ada suara, tapi bukan ucapan yang jelas. Bicara lebih dekat ke mikrofon. |
| "Transkripsi gagal (kode 127)" di luar caelestia | Kesalahan di v1.1.0 dan v1.2.0. [Perbarui Nochi](instalasi.md#memperbarui-nochi). |
| "Transkripsi gagal (kode …)" | `stt/whisper-cli` tidak bisa jalan. Hapus berkas itu, lalu jalankan `./install.sh`. |
| Nama proyek sering salah dengar | Isi [folder proyekmu](pengaturan.md#berkas-pengaturan), supaya namanya jadi petunjuk ejaan. |
| Berhenti merekam terlalu cepat | Perpanjang [waktu diamnya](kustomisasi.md#waktu-dan-batas). |
| Obrolan orang lain ikut tersalin | Mendekatlah ke mikrofon. Hanya suara yang jelas lebih pelan dari suaramu yang [dibuang](cara-kerja.md#mendengar). |
| Kata yang kamu ucapkan pelan hilang | Bicara dengan keras yang sama sampai akhir kalimat. Kata yang jauh lebih pelan dianggap suara orang lain. |
| Tepukanmu tidak dikenali | Lepaskan keyboard dan mouse, lalu tepuk sama keras tanpa bunyi lain di sekitarnya. Kalau belum bisa, matikan **Tepuk dua kali**, nyalakan lagi, lalu [ajarkan tepukanmu](pengaturan.md#tepuk-dua-kali) dari tempat dudukmu. Di ruangan yang bergema, tepuk lebih dekat ke mikrofon. |
| "Kecilkan mikrofon, tepuk lagi" | Volume mikrofon terlalu tinggi. Turunkan di pengaturan suara, atau dengan `wpctl set-volume @DEFAULT_AUDIO_SOURCE@ 40%`. |
| Tulisannya tetap "Tepuk sekarang" | Mikrofon dibisukan, atau masukan bawaannya salah. Lihat [menguji mikrofon](#menguji-mikrofon). |
| Nochi mendengarkan padahal tidak dipanggil | Ada tepat dua bunyi pendek yang sekeras tepukan. [Ajarkan](pengaturan.md#tepuk-dua-kali) tepukan yang lebih keras, atau matikan **Tepuk dua kali**. |
| Menyalin terasa lama | Bangun ulang [dengan Vulkan](instalasi.md#transkripsi-lebih-cepat-dengan-vulkan). |

## AI

| Pesan | Penyebab dan solusi |
| :--- | :--- |
| "Claude Code belum terpasang" atau "opencode belum terpasang" | [Pasang dulu](instalasi.md#menyiapkan-otaknya). |
| "Login Claude Code habis" | Jalankan `claude /login` di terminal, atau isi API key di pengaturan. |
| "… menolak API key-nya" | Kuncinya salah, sudah dicabut, atau milik layanan lain. Tempel yang baru. |
| "Kuota atau saldo … habis" | Isi saldo, tunggu kuotanya pulih, atau pilih layanan lain. |
| "… sedang penuh" | Layanannya sedang ramai. Coba beberapa menit lagi, atau pilih model lain. |
| "… tidak bisa dihubungi" | Periksa internetmu. Untuk server sendiri, pastikan servernya menyala. |
| "Model itu tidak tersedia" | Modelnya sudah dihapus, atau kuncimu tidak punya akses. Pilih model lain. |
| "Percakapan tadi sudah tidak ada" | Riwayatnya sudah dihapus. Ulangi perintahnya, dan Nochi mulai dari awal. |
| "Sudah 100 langkah" | Tugasnya sangat panjang, atau modelnya berputar-putar. Bilang "lanjutkan" kalau memang belum selesai. |
| Jawabannya bilang sesuatu ditolak | Izinnya tidak mengizinkan. Ubah **Izin** di [pengaturan](pengaturan.md#izin). |
| Claude menolak hampir semuanya, padahal izinnya **Otomatis** | Mode otomatisnya tidak tersedia. Perbarui dengan `claude update`. Di akun organisasi, admin bisa mematikannya. |
| Hanya bicara, tidak mengerjakan | Modelnya terlalu kecil atau tidak pandai memakai alat. Pilih model yang lebih mampu. |

## Pengaturan

| Pesan | Penyebab dan solusi |
| :--- | :--- |
| "Isi dulu API key …" | Layanan itu belum punya kunci atau login. |
| "Pilih dulu modelnya" | Selain Claude, modelnya harus dipilih. Tombol ✓ membukakan daftarnya. |
| "Butuh opencode, lihat README" | Selain Claude, semua layanan memakai opencode. [Pasang dulu](instalasi.md#menyiapkan-otaknya). |
| "Daftarnya gagal dimuat" | [Perbarui Nochi](instalasi.md#memperbarui-nochi), karena v1.2.0 dan sebelumnya belum mengenal opencode 2. Lalu klik untuk mengulang. Kalau tetap gagal, jalankan `opencode models` di terminal untuk melihat penyebabnya. |
| "API key-nya gagal disimpan" | Folder `~/.config/nochi` tidak bisa ditulis. Periksa pemilik dan ruang disknya. |

## Suara Nochi

| Gejala | Solusi |
| :--- | :--- |
| Jawaban hanya ditulis | Pilih suara di pengaturan. Pesan galat memang tidak dibacakan. |
| Tetap tidak ada suara | Lihat [menguji suara](#menguji-suara). |
| Terlalu pelan | Volumenya mengikuti volume komputer. |

## Slot file

| Pesan | Penyebab dan solusi |
| :--- | :--- |
| "Perutku penuh, keluarkan satu dulu" | Kelima slot terisi. Kosongkan salah satu dengan ✕. |
| "Itu sudah ada di perutku" | File itu sudah dititipkan. |
| "Gambarnya nggak sampai" | Browser tidak mengirim gambarnya. Coba tarik sekali lagi, atau simpan dulu gambarnya. |
| "Aslinya hilang" | File aslinya sudah dipindah, diganti namanya, atau dihapus. |
| Tidak ada reaksi saat ditarik | Yang ditarik bukan file atau gambar, misalnya link atau tab browser. |

## Memeriksa sendiri

### Melihat log

```bash
qs -p ~/nochi log          # di caelestia: caelestia shell -l
```

Baris yang menyebut `Notch.qml`, `Agent.qml`, atau berkas Nochi lainnya adalah milik Nochi. Tanpa caelestia CLI, pakai `qs -c caelestia log`.

### Menguji mikrofon

```bash
pw-record --rate 16000 --channels 1 /tmp/tes.wav     # bicara, lalu Ctrl+C
pw-play /tmp/tes.wav
```

Kalau tidak terdengar apa-apa, pilih masukan yang benar di `pavucontrol` atau pengaturan suara desktopmu. Kalau terdengar, uji penyalinnya dari folder Nochi:

```bash
stt/whisper-cli -m stt/ggml-large-v3-turbo-q4_k.bin -l id -nt -np -f /tmp/tes.wav
```

### Menguji suara

Dari folder Nochi:

```bash
echo "Halo, ini suaraku." | tts/suara tts F2 1.1 "pw-cat --playback --raw --channels 2 --rate 44100 -"
```

### Menguji AI tanpa mikrofon

```bash
./nochi ask "Halo, kamu bisa apa aja?"          # di caelestia: caelestia shell nochi ask "…"
./nochi state
```

### Menguji kode Nochi

```bash
./check.sh
```

Butuh `ffmpeg`. Kalau semua barisnya "ok", kode Nochi baik-baik saja dan masalahnya ada di layanan, mikrofon, atau desktopmu.

## Masih buntu?

[Buat issue](https://github.com/Raditt10/nochi/issues/new/choose) dan sertakan bagian log yang relevan. Hapus dulu API key dan hal pribadi dari log itu.
