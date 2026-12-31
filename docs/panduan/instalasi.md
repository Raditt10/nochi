# 1. Instalasi

Ada dua cara memasang Nochi:

| Cara | Untuk siapa |
| :--- | :--- |
| [AppImage](#appimage) | Hampir semua orang. Satu file, dan semuanya sudah ada di dalam. |
| [Kode sumber](#persyaratan) | Pemakai [caelestia shell](#di-caelestia-shell), prosesor ARM, distro yang lebih tua, dan yang mau mengubah isinya. |

## AppImage

1. **Unduh** [Nochi-x86_64.AppImage](https://github.com/Raditt10/nochi/releases/latest/download/Nochi-x86_64.AppImage), [sekitar 660 MB](cara-kerja.md#isi-appimage). Simpan di tempat yang tetap, misalnya folder pribadimu.
2. **Izinkan dijalankan.** Klik kanan filenya, buka **Properties**, lalu nyalakan **Executable as Program** di GNOME, atau **Allow executing file as program** di tab **Permissions** pada desktop lain. Dari terminal:

   ```bash
   chmod +x ~/Nochi-x86_64.AppImage
   ```

3. **Klik dua kali.** Dua mata kecil muncul di tengah atas layar.
4. **Pilih AI-mu.** Klik gerigi di notch, pilih layanannya, lalu tempel API key. opencode, program yang menjalankan ChatGPT, Gemini, dan yang lain, sudah ada di dalam. Untuk Claude, [pasang Claude Code](#menyiapkan-otaknya) dan login di sana dulu, karena program itu tidak boleh dibagikan ulang.

Saat pertama dibuka, Nochi menambahkan dirinya ke menu aplikasi dan menyala sendiri setiap login. Kalau filenya kamu pindah atau ganti namanya, buka sekali dari tempat barunya.

### Yang dipakai dari komputermu

| | |
| :--- | :--- |
| Prosesor | Intel atau AMD 64-bit. |
| Distro | Keluaran 2023 ke atas, yaitu yang punya glibc 2.34 dan PipeWire 0.3.65 atau lebih baru. Sudah dicoba di Ubuntu 24.04 dan 26.04, Debian 12 dan 13, Fedora 44, Arch, dan openSUSE Tumbleweed. |
| Suara | PipeWire dengan `pw-record`. Biasanya sudah ada. Kalau belum, pasang `pipewire-bin` (Ubuntu, Debian), `pipewire-utils` (Fedora), `pipewire-tools` (openSUSE), atau `pipewire-audio` (Arch). Kalau suaranya masih diatur PulseAudio, pindah dulu ke PipeWire. |
| FUSE | `fusermount3`, supaya filenya bisa dibuka tanpa diekstrak. Biasanya sudah ada, di paket `fuse3`. |
| Kartu grafis | Opsional. Dengan driver Vulkan, ucapan disalin lebih cepat. |

Tidak bisa memakai FUSE? Ekstrak sekali, lalu jalankan dari foldernya. Yang ini tidak menambahkan dirinya ke menu dan login:

```bash
~/Nochi-x86_64.AppImage --appimage-extract
./squashfs-root/nochi
```

### Perintah dan pintasan

Semua perintah `~/nochi/nochi …` di panduan ini juga berlaku untuk AppImage. Ganti alamatnya saja, misalnya `~/Nochi-x86_64.AppImage talk` untuk mulai mendengarkan. Pakai perintah itu saat membuat [pintasan keyboard](#pintasan-keyboard).

### Memperbarui dan mencopot AppImage

- **Memperbarui:** matikan Nochi (klik kanan di menu aplikasi, lalu **Matikan**), ganti filenya dengan [yang terbaru](https://github.com/Raditt10/nochi/releases/latest), lalu buka lagi. Pengaturan dan API key tidak tersentuh.
- **Mencopot:** matikan Nochi, lalu hapus filenya. Nochi hilang dari menu dan tidak lagi dibuka saat login. Untuk membuang juga pengaturan, API key, dan daftar file titipannya:

  ```bash
  gio trash ~/.config/nochi ~/.local/share/nochi
  ```

## Persyaratan

Bagian ini dan selanjutnya untuk memasang dari kode sumber.

| | Wajib | Opsional |
| :--- | :--- | :--- |
| Desktop | Wayland dengan layer-shell (Hyprland, Sway, KDE Plasma, dan lainnya), GNOME, atau X11 | [caelestia shell](https://github.com/caelestia-dots/shell) **v2.6.0**, supaya Nochi menyatu di bingkainya |
| Penggambar | [Quickshell](https://quickshell.org) | |
| Prosesor | x86_64 atau aarch64 | Kartu grafis dengan Vulkan, supaya transkripsi lebih cepat |
| Ruang disk | Sekitar 700 MB, dan 1,5 GB selama memasang | |
| RAM | Sekitar 80 sampai 130 MB saat diam (sekitar 15 MB di caelestia), sekitar 930 MB selama menyalin ucapan, sekitar 210 MB selama bicara | |
| Suara | PipeWire dan mikrofon | |
| AI | [Claude Code](https://claude.com/product/claude-code) atau [opencode](https://opencode.ai) | Keduanya, kalau mau berganti-ganti layanan |

## Paket yang dibutuhkan

**Arch Linux**

```bash
sudo pacman -S --needed quickshell base-devel git cmake curl jq pipewire-audio ffmpeg
```

**Ubuntu dan Debian**

```bash
sudo apt install build-essential git cmake curl jq patch pipewire-bin libglib2.0-bin ffmpeg
```

`ffmpeg` hanya dipakai untuk membuat pratinjau gambar di slot file.

**Quickshell** ada di gudang resmi Arch, Debian testing, dan Fedora Rawhide dengan nama paket `quickshell`. Untuk Ubuntu, Fedora, openSUSE, Nix, Gentoo, dan Guix, ikuti [petunjuk Quickshell](https://quickshell.org/docs/guide/install-setup). Lewati bagian ini kalau kamu memakai caelestia, karena Quickshell sudah ada.

## Menyiapkan otaknya

Nochi menyerahkan tugasmu ke salah satu dari dua program ini. Pasang versi terbarunya, lalu masuk ke salah satunya sebelum mulai.

**Claude Code**, untuk Claude:

```bash
curl -fsSL https://claude.ai/install.sh | bash
claude          # ikuti langkah login-nya
```

**opencode** versi 1 atau 2, untuk ChatGPT, Gemini, OpenRouter, dan yang lain (di AppImage sudah ada):

```bash
curl -fsSL https://opencode.ai/install | bash
opencode auth login          # atau tempel API key nanti di pengaturan Nochi
```

## Memasang Nochi

```bash
git clone https://github.com/Raditt10/nochi.git ~/nochi
cd ~/nochi
./install.sh --projects ~/Projects
```

| Opsi | Arti |
| :--- | :--- |
| `--projects FOLDER` | Tempat proyek-proyekmu. Nochi jadi mengenali nama proyek saat kamu menyebutnya, dan boleh bekerja di sana. |
| `--mandiri` | Berjalan di jendelanya sendiri walaupun ada caelestia, misalnya karena versi caelestia-mu belum didukung. |
| `-h`, `--help` | Bantuan singkat. |

Yang dikerjakan pemasang, semuanya tanpa `sudo`:

1. Memeriksa paket yang dibutuhkan.
2. Mengunduh model pendengaran dan suara, sekitar 690 MB. Sidik jari (SHA-256) setiap berkas dicocokkan, dan unduhan yang terputus bisa dilanjutkan.
3. Membangun [whisper.cpp](https://github.com/ggml-org/whisper.cpp) dan program pembaca suara, lalu memadatkan model pendengaran menjadi 452 MB. Butuh beberapa menit.
4. Memasang Nochi di menu aplikasi dan menyalakannya setiap login. Kalau caelestia ada, Nochi disambungkan ke sana.

Pemasang aman dijalankan berulang kali. Yang sudah ada dan benar tidak diunduh atau dibangun lagi.

### Menyalakan

Buka **Nochi** dari menu aplikasi, atau jalankan `~/nochi/nochi &`. Dua mata kecil muncul di tengah atas layar.

GNOME, KDE Plasma, Xfce, dan desktop lengkap lainnya menyalakannya sendiri setiap login. Sway, i3, labwc, Openbox, dan Hyprland tanpa uwsm biasanya tidak membaca `~/.config/autostart`, jadi tambahkan perintahnya di konfigurasi mereka, misalnya untuk Sway dan i3:

```bash
exec ~/nochi/nochi
```

### Pintasan keyboard

Buat pintasan `Super+A`, atau tombol lain yang kamu suka, untuk perintah `~/nochi/nochi talk`:

| Desktop | Tempatnya |
| :--- | :--- |
| GNOME | **Settings → Keyboard → View and Customize Shortcuts → Custom Shortcuts**. Tulis alamat lengkapnya, `/home/namamu/nochi/nochi talk`. `Super+A` sudah dipakai GNOME, jadi pilih yang lain, misalnya `Super+Z`. |
| KDE Plasma | **System Settings → Keyboard → Shortcuts → Add New → Command or Script** |
| Xfce | **Settings → Keyboard → Application Shortcuts** |
| Hyprland | `bind = SUPER, A, exec, ~/nochi/nochi talk` |
| Sway, i3 | `bindsym Mod4+a exec ~/nochi/nochi talk` |
| niri | `Mod+A { spawn-sh "~/nochi/nochi talk"; }` |

## Di caelestia shell

Nochi digambar sebagai bagian dari bingkai caelestia, jadi ada beberapa baris yang ditambahkan ke kode caelestia. Baris-baris itu harus cocok dengan versinya, yaitu **v2.6.0**. `caelestia-shell-git` dan rilis lain menyusun bagian itu secara berbeda, sehingga pemasang akan menolak dan tidak mengubah apa pun. Di versi seperti itu, pakai `./install.sh --mandiri`.

### 1. Siapkan caelestia di folder pribadimu

Lewati langkah ini kalau caelestia-mu sudah ada di `~/.config/quickshell/caelestia`.

Paket AUR memasang caelestia di `/etc/xdg/quickshell/caelestia`, dan berkas milik paket tidak boleh diubah. Salin dulu. Quickshell mendahulukan salinan di folder pribadimu.

```bash
mkdir -p ~/.config/quickshell
cp -r /etc/xdg/quickshell/caelestia ~/.config/quickshell/
```

Lalu [jalankan pemasang](#memasang-nochi) seperti biasa.

### 2. Pasang pintasan dan muat ulang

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

### 3. Tampilkan saklarnya (opsional)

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
| Menu aplikasi dan login | `nochi.desktop` di `~/.local/share/applications/` dan `~/.config/autostart/` |
| Sambungan, hanya di caelestia | `~/.config/quickshell/caelestia`, tujuh berkas |
| Pengaturan dan API key | `~/.config/nochi/` |
| Daftar file titipan dan gambar dari browser | `~/.local/share/nochi/` |
| Status saklar, hanya di caelestia | `~/.local/state/caelestia/nochi.json` |

## Memperbarui Nochi

```bash
cd ~/nochi
git pull
./install.sh
```

Lalu matikan dan nyalakan lagi Nochi, atau muat ulang caelestia. Pengaturan, API key, dan file titipan tidak tersentuh. Kalau [CHANGELOG](../../CHANGELOG.md) menyebut perubahan pada sambungan ke caelestia, jalankan `./uninstall.sh` **sebelum** `git pull`.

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
./uninstall.sh           # matikan dan cabut Nochi, pengaturan tetap ada
./uninstall.sh --purge   # sekalian pindahkan pengaturan, API key, dan slot file ke Sampah
```

Setelah itu hapus pintasan Super+A, muat ulang caelestia kalau kamu memakainya, dan folder `~/nochi` boleh kamu hapus.
