# 1. Instalasi

## Persyaratan

| | Wajib | Opsional |
| :--- | :--- | :--- |
| Desktop | Hyprland dengan [caelestia shell](https://github.com/caelestia-dots/shell) **v2.6.0** | |
| Prosesor | x86_64 atau aarch64 | Kartu grafis dengan Vulkan, supaya transkripsi lebih cepat |
| Ruang disk | Sekitar 1 GB untuk model suara | |
| RAM | Hampir nol saat diam, sekitar 1 GB selama menyalin ucapan, sekitar 460 MB selama bicara | |
| Suara | PipeWire dan mikrofon | |
| AI | [Claude Code](https://claude.com/product/claude-code) atau [opencode](https://opencode.ai) | Keduanya, kalau mau berganti-ganti layanan |

caelestia v2.6.0 sendiri membutuhkan Qt 6.11 atau lebih baru.

### Kenapa harus v2.6.0?

Nochi digambar sebagai bagian dari bingkai caelestia, jadi ada beberapa baris yang ditambahkan ke kode caelestia. Baris-baris itu harus cocok dengan versinya. `caelestia-shell-git` dan rilis lain menyusun bagian itu secara berbeda, sehingga pemasang akan menolak dan tidak mengubah apa pun.

## Paket yang dibutuhkan

**Arch Linux**

```bash
sudo pacman -S --needed base-devel git cmake curl jq pipewire-audio ffmpeg
```

**Ubuntu dan Debian**

```bash
sudo apt install build-essential git cmake curl jq patch pipewire-bin libglib2.0-bin ffmpeg
```

`ffmpeg` hanya dipakai untuk membuat pratinjau gambar di slot file. Font dan ikon yang dipakai Nochi sudah ikut terpasang bersama caelestia.

## Menyiapkan otaknya

Nochi menyerahkan tugasmu ke salah satu dari dua program ini. Pasang versi terbarunya, lalu masuk ke salah satunya sebelum mulai.

**Claude Code**, untuk Claude:

```bash
curl -fsSL https://claude.ai/install.sh | bash
claude          # ikuti langkah login-nya
```

**opencode**, untuk ChatGPT, Gemini, OpenRouter, dan yang lain:

```bash
curl -fsSL https://opencode.ai/install | bash
opencode auth login          # atau tempel API key nanti di pengaturan Nochi
```

## Memasang Nochi

### 1. Siapkan caelestia di folder pribadimu

Lewati langkah ini kalau caelestia-mu sudah ada di `~/.config/quickshell/caelestia`.

Paket AUR memasang caelestia di `/etc/xdg/quickshell/caelestia`, dan berkas milik paket tidak boleh diubah. Salin dulu. Quickshell mendahulukan salinan di folder pribadimu.

```bash
mkdir -p ~/.config/quickshell
cp -r /etc/xdg/quickshell/caelestia ~/.config/quickshell/
```

### 2. Jalankan pemasang

```bash
git clone https://github.com/Raditt10/nochi.git ~/nochi
cd ~/nochi
./install.sh --projects ~/Projects
```

| Opsi | Arti |
| :--- | :--- |
| `--projects FOLDER` | Tempat proyek-proyekmu. Nochi jadi mengenali nama proyek saat kamu menyebutnya, dan boleh bekerja di sana. |
| `-h`, `--help` | Bantuan singkat. |

Yang dikerjakan pemasang, semuanya tanpa `sudo`:

1. Memeriksa paket dan versi caelestia.
2. Mengunduh model pendengaran dan suara, sekitar 930 MB. Sidik jari (SHA-256) setiap berkas dicocokkan, dan unduhan yang terputus bisa dilanjutkan.
3. Membangun [whisper.cpp](https://github.com/ggml-org/whisper.cpp) dan program pembaca suara. Butuh beberapa menit.
4. Menambahkan sambungan Nochi ke caelestia.

Pemasang aman dijalankan berulang kali. Yang sudah ada dan benar tidak diunduh atau dibangun lagi.

### 3. Pasang pintasan dan muat ulang

Tambahkan satu baris di `~/.config/caelestia`, sesuai jenis konfigurasi Hyprland-mu.

`hypr-user.conf`:

```bash
bind = Super, A, global, caelestia:nochi
```

`hypr-user.lua`:

```lua
hl.bind("SUPER + A", hl.dsp.global("caelestia:nochi"))
```

Tekan `Ctrl+Super+Alt+R` untuk memuat ulang caelestia. Dua mata kecil muncul di tengah atas layar.

### 4. Tampilkan saklarnya (opsional)

Supaya Nochi bisa dinyalakan dan dimatikan dari quick toggles, buka pengaturan caelestia, lalu **Panels → Utilities → Quick toggles → Nochi**.

## Transkripsi lebih cepat dengan Vulkan

Kalau paket pengembangan Vulkan ada saat pemasang berjalan, whisper.cpp memakai kartu grafis. Kalau tidak, ia memakai prosesor. Di laptop dengan Ryzen 7 5825U, perintah pendek selesai disalin dalam sekitar 2 detik dengan Vulkan, dan 4 sampai 5 detik tanpa Vulkan.

```bash
# Arch Linux
sudo pacman -S --needed vulkan-headers vulkan-icd-loader spirv-headers shaderc

# Ubuntu dan Debian
sudo apt install glslc libvulkan-dev spirv-headers
```

Sudah telanjur memasang tanpa Vulkan? Pasang paketnya, lalu bangun ulang:

```bash
rm stt/whisper-cli
./install.sh
```

## Apa saja yang dipasang

| Isi | Lokasi |
| :--- | :--- |
| Program dan model suara | Folder Nochi, di `stt/` dan `tts/` |
| Sambungan | `~/.config/quickshell/caelestia`, tujuh berkas |
| Pengaturan dan API key | `~/.config/nochi/` |
| Daftar file titipan dan gambar dari browser | `~/.local/share/nochi/` |
| Status saklar | `~/.local/state/caelestia/nochi.json` |

## Memperbarui Nochi

```bash
cd ~/nochi
git pull
./install.sh
```

Lalu muat ulang caelestia. Pengaturan, API key, dan file titipan tidak tersentuh. Kalau [CHANGELOG](../../CHANGELOG.md) menyebut perubahan pada sambungan ke caelestia, jalankan `./uninstall.sh` **sebelum** `git pull`.

## Memperbarui caelestia

Pembaruan caelestia menimpa sambungan Nochi, jadi cabut dulu dan pasang lagi sesudahnya.

```bash
~/nochi/uninstall.sh
```

Perbarui caelestia seperti biasa. Kalau caelestia-mu dari AUR, ganti juga salinannya:

```bash
gio trash ~/.config/quickshell/caelestia
cp -r /etc/xdg/quickshell/caelestia ~/.config/quickshell/
```

Lalu sambungkan lagi:

```bash
~/nochi/install.sh
```

Kalau versi barunya belum didukung, pemasang akan bilang begitu dan caelestia tetap berjalan tanpa Nochi.

## Mencopot

```bash
./uninstall.sh           # cabut sambungannya, pengaturan tetap ada
./uninstall.sh --purge   # sekalian pindahkan pengaturan, API key, dan slot file ke Sampah
```

Setelah itu hapus baris pintasan Super+A, muat ulang caelestia, dan folder `~/nochi` boleh kamu hapus.
