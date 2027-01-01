# 4. Keamanan dan privasi

Nochi menjalankan perintah sungguhan di komputermu tanpa bertanya dulu. Bab ini menjelaskan apa yang bisa ia lakukan, apa yang dikirim ke luar, dan di mana batasnya.

## Apa yang keluar dari komputermu

| Data | Tujuan |
| :--- | :--- |
| Rekaman suaramu | Tidak ke mana-mana. Disalin menjadi teks di komputermu, lalu rekamannya dihapus. |
| Suara di sekitarmu selama Nochi menunggu, kalau [Tepuk dua kali](#tepuk-dua-kali) menyala | Tidak ke mana-mana. Hanya kerasnya yang diukur, dan tidak direkam. |
| Teks perintahmu | Layanan AI yang kamu pilih. |
| Isi file, keluaran perintah, dan tangkapan layar yang dibaca AI saat bekerja | Layanan AI yang kamu pilih. |
| Kata kunci pencarian web | Claude mencari lewat Anthropic. Layanan lain lewat [Exa](https://exa.ai). |
| Jawaban yang dibacakan | Tidak ke mana-mana. Suaranya dibuat di komputermu. |
| API key | Hanya layanan pemilik kunci itu. |
| File di slot | Tidak ke mana-mana. |
| Posisi kursor, di Hyprland | Tidak ke mana-mana. Hanya untuk menggerakkan mata Nochi, dan tidak disimpan. |

Nochi sendiri tidak mengumpulkan data pemakaian. Claude Code, opencode, dan layanan AI yang kamu pilih punya kebijakan privasinya masing-masing.

Rekaman ditulis di `$XDG_RUNTIME_DIR/nochi.wav`, yang berada di memori dan hanya bisa dibaca akunmu. Berkasnya dihapus begitu selesai disalin atau dibatalkan.

## Batas tiap izin

| Izin | Claude | Layanan lain |
| :--- | :--- | :--- |
| **Akses penuh**<br>`bypassPermissions` | Semuanya, tanpa pemeriksaan. | Semuanya, tanpa pemeriksaan. |
| **Otomatis**<br>`auto` | Semuanya, tapi tindakannya dinilai dulu oleh model pemeriksa. Yang berisiko ditolak. | Semuanya, kecuali `rm`, `shred`, `git push --force`, `git reset --hard`, dan `git clean`. |
| **Edit file**<br>`acceptEdits` | Membaca, serta mengubah, menyalin, dan memindah file di folder home dan folder proyekmu. Perintah lain ditolak, kecuali yang hanya membaca seperti `ls`. | Membaca, mencari di web, dan mengubah file. Semua perintah ditolak. |
| **Rencana saja**<br>`plan` | Membaca dan menyarankan. Perintah hanya jalan kalau dinilai aman oleh model pemeriksa. | Membaca dan mencari di web. Mengubah file dan semua perintah ditolak. |

Perbedaan pentingnya ada di **Otomatis**. Untuk Claude, penilaiannya dilakukan [mode otomatis Claude Code](https://code.claude.com/docs/en/permission-modes). Layanan lain tidak punya penilaian seperti itu, jadi perintah di luar daftar tadi langsung jalan.

Aturan izin yang sudah kamu tulis di `~/.claude/settings.json` juga berlaku untuk Nochi, karena yang bekerja adalah Claude Code yang sama. Di layanan lain, yang berlaku hanya izin yang kamu pilih di Nochi. Aturan di pengaturan opencode-mu sendiri diabaikan, juga yang lebih ketat.

> [!WARNING]
> Daftar perintah yang ditolak mencegah kekeliruan. Daftar itu bukan pagar untuk AI yang mencari jalan lain, misalnya lewat skrip. Kalau butuh pemisahan yang sungguh-sungguh, jalankan di akun atau mesin virtual tersendiri.

## Yang selalu berlaku

1. **Menghapus lewat Sampah.** AI diminta memakai `gio trash`, supaya file yang salah hapus bisa dikembalikan. Perintah `rm` sendiri ditolak di **Edit file**, dan di **Otomatis** untuk layanan selain Claude.
2. **Tidak ada `sudo` diam-diam.** Nochi tidak punya kata sandimu. Perintah yang butuh `sudo` dibukakan di terminal, dan kamu yang memutuskan.
3. **Berhenti berarti berhenti.** Tombol ■ mengakhiri AI beserta semua program yang sedang dijalankannya. Hal yang sama terjadi kalau Nochi atau caelestia dimatikan, dimuat ulang, atau crash.
4. **Batas langkah.** Di luar Claude, tugas berhenti setelah 100 langkah supaya model yang berputar-putar tidak membengkakkan tagihan. Sub-agen dimatikan di sana, karena langkah dan biayanya tidak ikut terhitung.
5. **Tidak menebak yang berbahaya.** Kalau ucapanmu kurang jelas dan akibatnya tidak bisa dibatalkan, AI diminta bertanya dulu.

Nomor 1, 2, dan 5 adalah instruksi untuk AI di `prompt.md`, jadi kekuatannya bergantung pada model yang kamu pakai.

## Tepuk dua kali

Fitur ini mati sampai kamu menyalakannya, karena mikrofon harus tetap terbuka selama Nochi menunggu.

- **Hanya kerasnya suara yang diukur.** Tidak ada suara yang direkam atau dikirim, dan hasil ukurannya dilupakan setelah 2,5 detik. Yang disimpan hanya satu angka, yaitu kerasnya tepukan yang kamu ajarkan. Rekaman baru dimulai setelah dua tepukan, sama seperti saat kamu mengklik notch. Nochi juga diberi tahu desktopmu apakah keyboard atau mouse sedang dipakai, tapi tidak pernah tombol apa yang ditekan.
- **Mikrofon ditutup** begitu fiturnya kamu matikan, begitu pengaturan ditutup sebelum Nochi hafal tepukanmu, dan selama Nochi dimatikan atau bersembunyi.
- **Siapa pun bisa menepuk.** Nochi tidak mengenali orangnya. Teman di sebelahmu atau suara dari video pun bisa memanggilnya, dan ucapan yang terdengar sesudahnya dikerjakan sebagai perintah. Karena itu, jangan menyalakannya bersama **Akses penuh**.
- **Layar terkunci.** Tepukan diabaikan di Hyprland, GNOME, dan KDE Plasma. Di desktop lain, ini berlaku untuk swaylock, hyprlock, gtklock, waylock, i3lock, slock, dan xsecurelock. Kalau pengunci layarmu tidak ada di daftar ini, jangan nyalakan fiturnya di tempat yang dilewati orang lain.

## Halaman web dan file dari orang lain

AI membaca isi halaman web dan file. Orang bisa menyelipkan kalimat di dalamnya yang menyuruh AI melakukan hal lain. Model yang bagus biasanya menolak, tapi tidak selalu. Pakai **Rencana saja** saat menyuruh Nochi membaca sesuatu yang tidak kamu percaya, dan hindari **Akses penuh** di komputer yang menyimpan data penting.

## API key

- Setiap kunci disimpan di berkasnya sendiri, `~/.config/nochi/keys/<layanan>`, dengan hak akses `600` sehingga hanya akunmu yang bisa membacanya.
- Kuncinya tidak dienkripsi. Program lain yang berjalan sebagai akunmu bisa membacanya, sama seperti kunci milik kebanyakan aplikasi terminal.
- Kunci tidak pernah ditampilkan lagi di pengaturan, tidak ditulis di log, dan tidak ikut di baris perintah.
- Mengganti layanan mengosongkan kolom kunci, jadi kunci tidak bisa tersimpan di layanan yang salah.
- Untuk menghapusnya, klik ikon hapus di pengaturan lalu ✓, atau jalankan `./uninstall.sh --purge`.

## File titipan

- Slot hanya menyimpan alamat file. Nochi tidak pernah memindah, mengubah, atau menghapus file aslimu.
- Dari browser hanya gambar yang diterima. Skrip dan program ditolak, dan nama berkasnya dibersihkan.
- Gambar dari browser disimpan di `~/.local/share/nochi`. Tombol ✕ memindahkannya ke Sampah.
- Pratinjau dibuat oleh `ffmpeg` dalam proses terpisah yang hanya boleh membaca file itu, jadi gambar yang rusak tidak ikut menjatuhkan Nochi atau caelestia.

## Unduhan saat memasang

`install.sh` mengunci versi setiap unduhan. Model suara, ONNX Runtime, dan pustaka JSON dicocokkan dengan sidik jari SHA-256 sebelum dipakai. whisper.cpp dibangun dari tag resminya. Tidak ada yang dijalankan dengan `sudo`.

AppImage dibuat oleh `appimage.sh` dari kode yang sama, dan setiap unduhannya juga dikunci. GitHub menampilkan sidik jari SHA-256 filenya di [halaman rilis](https://github.com/Raditt10/nochi/releases/latest), yang bisa kamu cocokkan dengan `sha256sum Nochi-x86_64.AppImage`.

## Melaporkan celah keamanan

Jangan lewat issue publik. Caranya ada di [SECURITY.md](../../SECURITY.md).
