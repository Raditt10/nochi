# Berkontribusi ke Nochi

Terima kasih sudah mau membantu!

## Persiapan

```bash
git clone https://github.com/Raditt10/nochi.git
cd nochi
./check.sh                                       # tes, tanpa biaya dan tanpa AI sungguhan
shellcheck ./*.sh nochi                          # pemeriksaan skrip
```

`check.sh` butuh Quickshell, `jq`, dan `ffmpeg`. Tes berjalan tanpa jendela, dengan `HOME` sementara serta Claude, opencode, mikrofon, dan suara palsu, jadi pengaturan dan kuotamu aman. Ia tetap jalan walaupun model suaranya belum dipasang.

Untuk melihat perubahanmu langsung, jalankan `./install.sh` dari folder kerjamu, lalu `./nochi`. Di caelestia, muat ulang dengan `Ctrl+Super+Alt+R`.

`./appimage.sh` membuat `Nochi-x86_64.AppImage`. Butuh Docker, karena semuanya dibangun di dalam wadah AlmaLinux 9 supaya jalan juga di distro yang lebih tua.

## Pedoman kode

- **Sekecil mungkin.** Pakai yang sudah disediakan Qt, Quickshell, dan perkakas standar Linux sebelum menambah kode atau dependensi.
- **Bahasa.** Kode dan komentar berbahasa Inggris. Tulisan yang dilihat pemakai dan dokumentasi berbahasa Indonesia.
- **Komentar** menjelaskan alasan yang tidak terlihat dari kode. Jalan pintas yang batasnya sudah diketahui ditandai `shortcut:` beserta kapan harus diganti.
- **Warna** selalu dari `colours`, yaitu warna pilihan pemakai (`accents` di `Settings.qml`) di atas palet caelestia atau yang ada di `shell.qml`. Jangan menulis warna tetap di tempat lain, kecuali untuk wajahnya di `Face.qml`.
- **Ikon baru** dari [Material Symbols](https://fonts.google.com/icons) perlu dimasukkan ke font kecil di `fonts/`, dengan `fonts/subset.py`.
- **Tombol** punya `Accessible.name`, supaya pembaca layar mengenalinya.
- **Skrip** lolos ShellCheck tanpa peringatan.

Aturan yang tidak boleh dilanggar:

1. File milik pengguna tidak boleh dipindah, diubah, atau dihapus oleh slot file.
2. API key tidak boleh muncul di baris perintah, log, atau `settings.json`.
3. Tugas dan mikrofon tidak boleh hidup lebih lama dari notch.
4. Keheningan tidak boleh sampai ke AI.

## Mengubah sambungan ke caelestia

`caelestia.patch` dibuat untuk satu versi caelestia. Untuk mengubahnya:

```bash
git clone --depth 1 -b v2.6.0 https://github.com/caelestia-dots/shell /tmp/caelestia
sed "s#@NOCHI@#$PWD#" caelestia.patch | patch -d /tmp/caelestia -p1
# ubah berkasnya di /tmp/caelestia, lalu simpan hasilnya:
git -C /tmp/caelestia add -A
{ sed -n '1,/^$/p' caelestia.patch; git -C /tmp/caelestia diff --cached | sed "s#$PWD#@NOCHI@#"; } > baru.patch
mv baru.patch caelestia.patch
```

CI memeriksa bahwa patch itu bisa dipasang dan dicabut tanpa meninggalkan bekas.

## Pull request

1. Buat branch dari `main`.
2. Pastikan `./check.sh` dan ShellCheck lolos. Perilaku baru yang tidak sepele butuh satu baris tes di `check.sh`.
3. Perbarui dokumentasi (`README.md`, `docs/panduan/`) dan `CHANGELOG.md` kalau perilakunya berubah.
4. Jelaskan *mengapa* perubahan dibuat di deskripsi PR. Untuk perubahan tampilan, sertakan tangkapan layar.

Celah keamanan jangan dilaporkan lewat issue. Lihat [SECURITY.md](SECURITY.md).
