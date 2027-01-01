<div align="center">

<p><img src="./.github/banner.jpg" alt="Nochi: tinggal ngomong, langsung dikerjain" width="100%" /></p>

<p>
  <a href="https://github.com/Raditt10/nochi/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/Raditt10/nochi/ci.yml?branch=main&style=flat-square&label=CI" alt="Status CI" /></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-Apache--2.0-6f63c9?style=flat-square" alt="Lisensi Apache 2.0" /></a>
  <img src="https://img.shields.io/badge/Linux-Wayland%20%26%20X11-b383cf?style=flat-square&logo=linux&logoColor=white" alt="Linux, Wayland dan X11" />
  <img src="https://img.shields.io/badge/caelestia-v2.6.0-8f7bd6?style=flat-square" alt="Menyatu dengan caelestia v2.6.0" />
  <img src="https://img.shields.io/badge/suara-lokal-d58bc0?style=flat-square" alt="Suara diproses secara lokal" />
</p>

<p>
  <a href="#memasang">Memasang</a> •
  <a href="#cara-pakai">Cara pakai</a> •
  <a href="#memilih-ai">Memilih AI</a> •
  <a href="#izin">Izin</a> •
  <a href="#kustomisasi">Kustomisasi</a> •
  <a href="#kalau-ada-masalah">Kalau ada masalah</a>
</p>

<p><b><a href="https://raditt10.github.io/nochi/">Coba di situsnya</a></b> • <b><a href="./docs/panduan/README.md">Baca panduan lengkapnya</a></b></p>

</div>

**Nochi** adalah asisten suara yang tinggal di notch desktop Linux. Kamu klik, bicara, lalu AI pilihanmu langsung mengerjakannya di komputermu: membuka aplikasi, menjalankan proyek, merapikan file, sampai mencari di web. Begitu selesai, Nochi membacakan hasilnya.

**Nochi tidak terikat pada satu AI.** Claude berjalan lewat Claude Code. ChatGPT, Gemini, OpenRouter, lebih dari 300 layanan lain, dan model di komputermu sendiri berjalan lewat opencode. Cukup salah satunya, dan [pilihannya](#memilih-ai) bisa diganti kapan saja.

<img src="./.github/demo.webp" alt="Mata Nochi mengikuti kursor, lalu Nochi diklik, mendengarkan perintah, menyalinnya, mengerjakan langkah demi langkah, lalu membacakan jawabannya" width="100%" />

## Fitur

| Fitur | Penjelasan |
| :--- | :--- |
| **Bebas pilih model AI** | **Tidak terikat pada satu AI.** [Pakai](#memilih-ai) Claude, ChatGPT, Gemini, OpenRouter, lebih dari 300 layanan lain, atau model di komputermu sendiri, dengan login atau API key milikmu. |
| **Bicara, langsung jalan** | Tidak ada tombol kirim atau langkah konfirmasi. Diam dua detik, Nochi mulai bekerja. |
| **Panggil dengan tepukan** | Tepuk tangan dua kali, dan Nochi langsung mendengarkan. Mati sampai kamu menyalakannya, lalu Nochi belajar dulu dari tepukanmu. |
| **Izin bertingkat** | Empat tingkat, dari hanya membaca sampai akses penuh, diingat untuk tiap layanan. |
| **Suara tetap di komputermu** | Ucapanmu disalin dan jawabannya dibacakan secara lokal. Rekaman mikrofon tidak pernah dikirim ke mana pun. |
| **Titip file** | Tarik sampai lima file ke Nochi dan ia memakannya. Tarik keluar lagi saat dibutuhkan. |
| **Jalan di banyak desktop** | Hyprland, Sway, KDE Plasma, GNOME, Xfce, dan [lainnya](#desktop-yang-didukung), bersama bar atau shell apa pun. |
| **Menyatu dengan caelestia** | Di caelestia shell, Nochi digambar sebagai bagian bingkai layar, latarnya ikut tema, dan punya saklar sendiri di quick toggles. |
| **Wajah yang hidup** | Telinga, mata, dan mulutnya mengikuti apa yang sedang terjadi. |
| **Mata yang menyala** | Saat menunggu, yang terlihat hanya dua mata yang menyala dalam warna pilihanmu. Di Hyprland, keduanya mengikuti kursor di seluruh layar. |
| **Warna tema** | Ungu, biru, pink, atau kuning. Berganti dengan satu klik, dan tetap sama setelah komputer dinyalakan ulang. |

<img src="./.github/wajah.webp" alt="Delapan ekspresi Nochi: siaga, mendengar, berpikir, bekerja, senang, bicara, waduh, dan tidur" width="100%" />

## Memasang

### Satu file, tinggal dibuka

Quickshell, model suara, dan opencode sudah ada di dalamnya, jadi tidak ada yang perlu dipasang atau dibangun. Karena itu filenya sekitar 660 MB. Kode Nochi sendiri hanya 0,2 MB, [selebihnya](./docs/panduan/cara-kerja.md#isi-appimage) terutama model untuk mendengar dan bicara tanpa internet.

1. Unduh **[Nochi-x86_64.AppImage](https://github.com/Raditt10/nochi/releases/latest/download/Nochi-x86_64.AppImage)**.
2. Izinkan filenya dijalankan: klik kanan, **Properti**, lalu nyalakan izin menjalankannya sebagai program. Dari terminal: `chmod +x Nochi-x86_64.AppImage`.
3. Klik dua kali. Nochi muncul di tengah atas layar, masuk ke menu aplikasi, dan berikutnya menyala sendiri saat kamu login.
4. Klik gerigi di notch, pilih AI-mu, lalu tempel API key-nya. Untuk Claude, pasang [Claude Code](https://claude.com/product/claude-code) dan login di sana dulu.

Untuk komputer Intel dan AMD 64-bit, dengan distro keluaran 2023 ke atas. Sudah dicoba di Ubuntu 24.04 dan 26.04, Debian 12 dan 13, Fedora 44, Arch, dan openSUSE Tumbleweed. Mau mencopotnya? Matikan Nochi, lalu hapus filenya. Pintasan keyboard, cara memperbarui, dan yang lain ada di [panduan](./docs/panduan/instalasi.md#appimage).

Untuk [caelestia shell](https://github.com/caelestia-dots/shell), prosesor ARM, atau kalau kamu mau mengubah isinya, pasang dari kode sumber.

### Dari kode sumber

Yang dibutuhkan:

- **Linux** dengan salah satu [desktop yang didukung](#desktop-yang-didukung) dan PipeWire.
- **[Quickshell](https://quickshell.org/docs/guide/install-setup)**, program yang menggambar Nochi. Di caelestia sudah ada.
- **[Claude Code](https://claude.com/product/claude-code)** atau **[opencode](https://opencode.ai)** sebagai otaknya, cukup salah satu.
- Ruang kosong sekitar 700 MB, dan 1,5 GB selama memasang.

**1. Pasang paket yang diperlukan.** Contoh untuk Arch Linux, distro lain ada di [panduan instalasi](./docs/panduan/instalasi.md#paket-yang-dibutuhkan):

```bash
sudo pacman -S --needed quickshell base-devel git cmake curl jq pipewire-audio ffmpeg

# Opsional, supaya transkripsi lebih cepat:
sudo pacman -S --needed vulkan-headers vulkan-icd-loader spirv-headers shaderc
```

**2. Pasang Nochi.** Ganti `~/Projects` dengan folder tempat proyek-proyekmu, atau hapus opsinya kalau tidak perlu:

```bash
git clone https://github.com/Raditt10/nochi.git ~/nochi
cd ~/nochi
./install.sh --projects ~/Projects
```

**3. Nyalakan Nochi** dari menu aplikasi, lalu klik notch di tengah atas layar. Berikutnya ia menyala sendiri saat kamu login.

**4. Buat pintasan Super+A** di pengaturan keyboard desktopmu, untuk perintah `~/nochi/nochi talk`. Contoh untuk tiap desktop ada di [panduan](./docs/panduan/instalasi.md#pintasan-keyboard).

> [!NOTE]
> **Memakai caelestia shell?** Pemasangnya mengenali caelestia dan memasang Nochi langsung di bingkainya. Langkah 3 dan 4 sedikit berbeda, ikuti [panduan untuk caelestia](./docs/panduan/instalasi.md#di-caelestia-shell).

> [!IMPORTANT]
> Nochi berjalan dari folder `~/nochi`, jadi jangan dihapus. Kalau foldernya kamu pindah, jalankan `./install.sh` sekali lagi.

| Keperluan | Perintah |
| :--- | :--- |
| Memperbarui Nochi | `git pull && ./install.sh`, lalu matikan dan nyalakan lagi |
| Mencopot | `./uninstall.sh` |
| Mencopot beserta pengaturan dan API key | `./uninstall.sh --purge` |

### Desktop yang didukung

| Desktop | Keterangan |
| :--- | :--- |
| Hyprland, Sway, dan desktop wlroots lain | Menggantung di bawah bar yang ada, atau di tepi atas layar. |
| KDE Plasma | Sama seperti di atas. |
| GNOME | Menggantung di bawah bilah atas. Berjalan lewat XWayland, karena GNOME tidak menyediakan tempat untuk panel dari luar. |
| Xfce, Openbox, i3, dan desktop X11 lain | Di tepi atas layar. |
| [caelestia shell](https://github.com/caelestia-dots/shell) v2.6.0 | Menyatu dengan bingkai dan temanya. |

Yang bisa dikerjakan AI terhadap jendela lain bergantung pada desktopnya. Membuka aplikasi, mengurus file, dan mencari di web jalan di mana saja, tapi GNOME di Wayland tidak mengizinkan program lain memindahkan jendela atau menekan tombol.

## Cara pakai

| Yang kamu lakukan | Yang terjadi |
| :--- | :--- |
| Klik notch, atau `Super+A` | Nochi mendengarkan. |
| Tepuk tangan dua kali | Sama seperti mengklik notch. [Nyalakan dulu](./docs/panduan/pengaturan.md#tepuk-dua-kali) di pengaturan. |
| Berhenti bicara dua detik, `Enter`, atau klik lagi | Ucapanmu disalin, lalu langsung dikerjakan. |
| `Esc` atau ✕ saat mendengarkan | Batal, tidak ada yang dikirim. |
| ■ saat Nochi bekerja | Tugasnya dihentikan. |
| Bicara lagi selama jawaban belum ditutup | Lanjut di percakapan yang sama. |
| Arahkan kursor ke notch | Melihat lagi jawaban terakhir dan file titipan. |

Bicaralah seperti ke teman. Beberapa contoh:

- "Buka proyek toko kopi, terus jalankan servernya."
- "File apa yang paling besar di folder Downloads?"
- "Cari jadwal kereta ke Bandung besok pagi."
- "Kecilin volumenya jadi tiga puluh persen."

Musik dijeda selama Nochi mendengarkan dan bicara, lalu dilanjutkan sendiri.

### Menitipkan file

<img src="./.github/makan.webp" alt="Dua gambar ditarik ke notch. Nochi membuka mulut, memakannya, lalu keduanya muncul di slot." width="100%" />

Tarik file, folder, atau gambar dari browser ke notch. Slotnya lima. Nochi hanya mengingat lokasinya, jadi file aslimu tidak pernah dipindah, diubah, atau dihapus.

### Mengganti warna

<img src="./docs/panduan/gambar/warna.webp" alt="Nochi sedang mendengarkan dalam empat warna: ungu, biru, pink, dan kuning" width="100%" />

Klik ikon gerigi di sebelah mikrofon, lalu pilih **ungu** (bawaan), **biru**, **pink**, atau **kuning** di baris **Warna tema**. Nochi langsung berganti warna dan mengingatnya, jadi setelah komputer dinyalakan ulang pun tetap sama.

## Memilih AI

Klik ikon gerigi di sebelah mikrofon, lalu pilih layanan dan modelnya. Model, izin, dan API key diingat untuk tiap layanan, jadi kamu bisa berganti AI tanpa mengisi ulang.

<img src="./.github/pilih-ai.webp" alt="Kiri: halaman pengaturan berisi layanan, API key, model, izin, suara, tepuk dua kali, dan warna tema. Kanan: daftar model Gemini beserta harganya." width="100%" />

| Layanan | Mesin | Tanpa API key |
| :--- | :--- | :--- |
| Claude | [Claude Code](https://claude.com/product/claude-code) | Memakai login Claude Code. |
| ChatGPT | [opencode](https://opencode.ai) | Jalankan `opencode auth login`, lalu masuk dengan akun ChatGPT Plus atau Pro. |
| Gemini, OpenRouter, dan 300+ layanan lain | [opencode](https://opencode.ai) | Memakai login opencode kalau ada. |
| Model di komputermu, misalnya lewat Ollama | [opencode](https://opencode.ai) | Tidak perlu kunci, tapi [daftarkan dulu](./docs/panduan/pengaturan.md#model-di-komputer-sendiri) di opencode. |

Pilih model yang mendukung *tool calling*. Tanpa itu, AI hanya bisa menjawab dan tidak bisa mengerjakan apa pun di komputermu.

Tombol ✓ menyimpan, lalu Nochi menyapa lewat model yang kamu pilih. Jadi kunci, model, atau koneksi yang salah langsung ketahuan. API key disimpan di `~/.config/nochi/keys` dan hanya bisa dibaca akunmu.

Semua pilihannya dijelaskan di [panduan pengaturan](./docs/panduan/pengaturan.md).

## Izin

Nochi bekerja tanpa bertanya, jadi tentukan dulu seberapa jauh ia boleh bertindak:

| Izin | Claude | Layanan lain |
| :--- | :--- | :--- |
| **Akses penuh** | Semuanya, tanpa pemeriksaan. | Semuanya, tanpa pemeriksaan. |
| **Otomatis** (bawaan) | Semuanya, tapi tindakannya dinilai dulu dan yang berisiko ditolak. | Semuanya, kecuali perintah yang tidak bisa dibatalkan seperti `rm` dan `git push --force`. |
| **Edit file** | Membaca, mengubah, dan memindah file. Perintah lain ditolak. | Membaca, mencari di web, dan mengubah file. Semua perintah ditolak. |
| **Rencana saja** | Membaca dan menyarankan. | Membaca dan mencari di web. |

> [!WARNING]
> Nochi menjalankan perintah sungguhan dengan hak akunmu, dan AI bisa keliru. Baca [keamanan dan privasi](./docs/panduan/keamanan.md) sebelum memilih **Akses penuh**.

## Kustomisasi

| Yang diubah | Lokasi |
| :--- | :--- |
| Sifat, gaya bicara, dan aturan untuk AI | `prompt.md` |
| Bentuk dan gerak wajah | `Face.qml` |
| Tinggi dan kecepatan suara | `pitch` dan `speed` di `Voice.qml` |
| Perintah yang ditolak | `refused` di `Agent.qml` |
| Pilihan warna | `accents` di `Settings.qml` |
| Warna latar dan tulisan | `colours` di `shell.qml`. Di caelestia, keduanya ikut tema. |

Setelah mengubah kode, matikan dan nyalakan lagi Nochi, atau tekan `Ctrl+Super+Alt+R` di caelestia. Selengkapnya, termasuk mengganti bahasa, ada di [panduan kustomisasi](./docs/panduan/kustomisasi.md).

## Pengembangan

Nochi ditulis dengan QML untuk [Quickshell](https://quickshell.org). Ucapan disalin oleh [whisper.cpp](https://github.com/ggml-org/whisper.cpp), dan suaranya dibuat oleh [Supertonic 3](https://huggingface.co/Supertone/supertonic-3) lewat program C++ kecil.

```
nochi/
├── Notch.qml          # Isi notch dan alurnya: dengar, salin, kerjakan, jawab
├── Agent.qml          # Menjalankan Claude Code atau opencode
├── Settings.qml       # Halaman pengaturan
├── Voice.qml          # Membacakan jawaban
├── Shelf.qml          # Lima slot file
├── Face.qml           # Wajah Nochi
├── Logo.qml           # Logo layanan AI
├── IconButton.qml     # Tombol bulat
├── prompt.md          # Instruksi untuk AI
├── nochi              # Menyalakan Nochi dan mengirim perintah ke Nochi
├── shell.qml          # Jendela Nochi di desktop selain caelestia
├── caelestia.patch    # Sambungan ke caelestia shell
├── tts/src/           # Program pembaca suara
├── check.sh           # Tes, tanpa biaya dan tanpa AI sungguhan
├── docs/panduan/      # Panduan lengkap
└── docs/index.html    # Situs, isinya di docs/situs/
```

Jalankan `./check.sh` sebelum mengirim perubahan. Alurnya dijelaskan di [cara kerja](./docs/panduan/cara-kerja.md). Situsnya HTML biasa tanpa proses build, dan bisa dilihat di komputermu dengan `python3 -m http.server -d docs`.

## Kalau ada masalah

| Gejala | Solusi |
| :--- | :--- |
| Notch tidak muncul | Jalankan `./nochi` dari terminal dan baca pesannya. Di caelestia, muat ulang dengan `Ctrl+Super+Alt+R`. |
| Hilang setelah caelestia diperbarui | Pembaruan menimpa sambungannya. Lihat [memperbarui caelestia](./docs/panduan/instalasi.md#memperbarui-caelestia). |
| "Aku nggak dengar apa-apa" | Pastikan mikrofon yang benar menjadi masukan bawaan dan tidak dibisukan. |
| "Claude Code belum terpasang" | Pasang [Claude Code](https://claude.com/product/claude-code), atau pilih layanan lain di pengaturan. |
| Menyalin ucapan terasa lama | Bangun ulang dengan [dukungan Vulkan](./docs/panduan/instalasi.md#transkripsi-lebih-cepat-dengan-vulkan). |

Daftar lengkapnya ada di [pemecahan masalah](./docs/panduan/masalah.md).

## Kontribusi

Laporan bug, ide, dan pull request diterima. Mulai dari [CONTRIBUTING.md](./CONTRIBUTING.md). Celah keamanan dilaporkan lewat jalur pribadi di [SECURITY.md](./SECURITY.md).

## Lisensi

[Apache License 2.0](./LICENSE) © 2026 Raditt10. `caelestia.patch` mengikuti lisensi caelestia shell, GPL-3.0. Komponen pihak ketiga dan lisensinya tercantum di [NOTICE](./NOTICE). Nama dan logo layanan AI adalah milik pemiliknya masing-masing.
