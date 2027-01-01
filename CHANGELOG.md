# Changelog

Semua perubahan penting dicatat di sini. Format mengikuti [Keep a Changelog](https://keepachangelog.com/id-ID/1.1.0/), dan proyek ini memakai [Semantic Versioning](https://semver.org/lang/id/).

## [1.4.0] - 2026-12-31

Nochi lebih ringan, hanya menuruti suara yang dekat, dan tidak lagi salah mengira ketikan sebagai tepukan. Tidak ada fitur yang dikurangi.

### Ditambahkan
- Hanya suara yang dekat yang disalin. Orang lain atau televisi di belakang yang jelas lebih pelan dari suaramu dibuang dari rekaman, dan tidak lagi membuat Nochi terus merekam.
- Saat belajar tepukanmu, Nochi memberi tahu kalau volume mikrofon terlalu tinggi.

### Diubah
- AppImage mengecil dari 800 MB menjadi 660 MB. Model pendengaran sekarang memakai 4 bit per bobot (sebelumnya 5), dan bobot model suara disimpan dengan 16 bit. Pada 201 rekaman uji, ketelitiannya tidak berkurang.
- Pemasangan dari kode sumber juga lebih kecil 95 MB. Kalau Nochi sudah terpasang, jalankan `git pull && ./install.sh`, lalu muat ulang Nochi. Model yang lama diganti dan dihapus.
- Aturan dua tepukan jauh lebih ketat. Keduanya harus kira-kira sama keras, minimal separuh dari tepukan yang kamu ajarkan, berjarak 0,25 sampai 0,6 detik, dan tanpa bunyi lain di sekitarnya. Notch terbuka 0,2 detik lebih lambat, karena Nochi menunggu lebih lama untuk memastikan tidak ada bunyi ketiga.
- Sakelar "Tepuk dua kali" di pengaturan lebih besar, dan "Warna" menjadi "Warna tema".

### Diperbaiki
- Ketikan, klik mouse, ketukan, dan obrolan tidak lagi membuka Nochi. Tepukan juga diabaikan sampai satu detik setelah keyboard atau mouse dipakai.
- Tepukan yang gagal bisa langsung diulang.

## [1.3.0] - 2026-12-29

Nochi sekarang cukup satu file yang tinggal diklik dua kali, bisa dipanggil dengan tepuk tangan, dan matanya mengikuti kursor.

### Ditambahkan
- AppImage: satu file yang sudah berisi semuanya, dari Quickshell, model suara, sampai opencode. Unduh, izinkan dijalankan, lalu klik dua kali. Nochi masuk ke menu aplikasi dan login dengan sendirinya, dan hilang dari keduanya begitu filenya dihapus.
- Situs di <https://raditt10.github.io/nochi/>, dengan contoh yang bisa diklik dan didengar.
- Tepuk tangan dua kali untuk memanggil Nochi. Saat dinyalakan di halaman pengaturan, Nochi belajar dulu dari dua tepukanmu, jadi mikrofon yang pelan pun bisa. Bawaannya mati, karena mikrofon harus tetap terbuka selama Nochi menunggu.
- Saat Nochi menunggu, kedua matanya menyala dalam warna pilihanmu. Di Hyprland, keduanya mengikuti kursor di seluruh layar.

### Diubah
- Logo baru: kepala Nochi dari satu garis cahaya, dengan huruf yang digambar sendiri. Ikon di menu aplikasi ikut berganti.
- Di Hyprland, Nochi baru tertidur setelah kursornya diam lima menit, dan bangun begitu kursor bergerak.
- Selain Claude, AI mengerjakan tugasnya sendiri tanpa sub-agen, supaya batas 100 langkah dan biaya yang tampil selalu benar.

### Diperbaiki
- Di luar caelestia, Nochi bisa menyalin ucapan, bersuara, dan membaca `prompt.md` lagi. Sejak v1.1.0 ketiganya dicari di alamat yang salah, jadi setiap perintah berakhir dengan "Transkripsi gagal (kode 127)". Kalau Nochi sudah terpasang, jalankan `git pull && ./install.sh`.
- ChatGPT, Gemini, dan layanan lain jalan dengan opencode 2. Versi itu mengubah perintahnya, jadi sebelumnya daftar model selalu gagal dimuat.
- Di opencode 1 yang baru dipasang, daftar model tidak lagi macet. Dulu unduhan pertamanya dihentikan setelah 20 detik, dan itu menahan unduhan berikutnya.
- Tombol ✓ membuka daftar model kalau modelnya belum dipilih. Pesan tentang apa yang kurang pindah ke bagian atas, supaya langsung terlihat.
- Aturan di pengaturan opencode-mu sendiri tidak bisa lagi melonggarkan izin yang kamu pilih di Nochi.

## [1.2.0] - 2026-12-28

Nochi sekarang punya empat warna, dan memakai kurang dari separuh RAM sebelumnya saat bicara.

### Ditambahkan
- Empat pilihan warna di halaman pengaturan: ungu, biru, pink, dan kuning. Berlaku begitu diklik, dan tetap sama setelah komputer dinyalakan ulang.

### Diubah
- Di caelestia, warna tombol dan cahaya di wajah Nochi mengikuti pilihan itu, tidak lagi mengikuti tema. Latarnya tetap mengikuti tema.
- Lebih hemat RAM saat bicara, dari sekitar 450 MB menjadi 210 MB, dengan suara yang sama.
- Sedikit lebih hemat RAM dan lebih cepat saat menyalin ucapan.
- Model yang diunduh berkurang dari 930 MB menjadi 690 MB, dan font ikon dari 14 MB menjadi 10 KB. Kalau Nochi sudah terpasang, jalankan `git pull && ./install.sh` supaya modelnya ikut diganti. Dari v1.0.0, baca dulu catatan v1.1.0.

## [1.1.0] - 2026-12-28

Nochi keluar dari caelestia: sekarang bisa dipakai di hampir semua desktop Linux.

### Ditambahkan
- Nochi berjalan di desktop selain caelestia: Hyprland dengan bar apa pun, Sway, KDE Plasma, GNOME, dan X11. Pemasang mengenali sendiri desktopnya, dan `--mandiri` memaksanya berjalan di luar caelestia.
- Perintah `nochi` untuk menyalakan, mematikan, dan mengirim perintah, serta ikon di menu aplikasi.

### Diubah
- Tombol di quick toggles caelestia sekarang bergambar Nochi yang berkedip. Kalau Nochi sudah terpasang di caelestia, jalankan `./uninstall.sh` **sebelum** `git pull`, lalu `./install.sh`.

## [1.0.0] - 2026-12-27

Rilis publik pertama, untuk caelestia shell v2.6.0.

### Ditambahkan
- Notch asisten suara di bingkai caelestia: klik atau `Super+A`, bicara, dan tugasnya langsung dikerjakan tanpa langkah konfirmasi.
- Ucapan disalin di komputer sendiri oleh whisper.cpp, dengan Vulkan kalau tersedia. Rekaman dihapus setelah disalin, dan keheningan tidak pernah dikirim ke AI.
- Jawaban dibacakan di komputer sendiri oleh Supertonic 3, dengan sepuluh pilihan suara. Angka, jam, harga, dan link dibaca seperti orang mengucapkannya.
- Claude lewat Claude Code, serta ChatGPT, Gemini, OpenRouter, lebih dari 300 layanan lain, dan server sendiri lewat opencode.
- Halaman pengaturan untuk layanan, API key, model, izin, dan suara. Setelah disimpan, Nochi menyapa lewat model itu untuk memastikan semuanya tersambung.
- Empat tingkat izin yang diingat untuk tiap layanan: akses penuh, otomatis, edit file, dan rencana saja.
- Lima slot untuk menitipkan file, folder, dan gambar dari browser dengan tarik dan lepas. File asli tidak pernah disentuh.
- Wajah dengan delapan ekspresi. Telinga, mata, dan mulutnya bergerak mengikuti keadaan.
- Tombol di quick toggles caelestia untuk menyalakan dan mematikan Nochi.
- Perintah `talk`, `ask`, dan `state` untuk terminal dan skrip.
- `install.sh` yang mencocokkan sidik jari setiap unduhan dan aman dijalankan berulang kali, serta `uninstall.sh` yang mengembalikan caelestia seperti semula.
- Panduan lengkap berbahasa Indonesia di `docs/panduan/`.

[1.4.0]: https://github.com/Raditt10/nochi/releases/tag/v1.4.0
[1.3.0]: https://github.com/Raditt10/nochi/releases/tag/v1.3.0
[1.2.0]: https://github.com/Raditt10/nochi/releases/tag/v1.2.0
[1.1.0]: https://github.com/Raditt10/nochi/releases/tag/v1.1.0
[1.0.0]: https://github.com/Raditt10/nochi/releases/tag/v1.0.0
