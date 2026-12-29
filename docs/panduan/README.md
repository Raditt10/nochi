<div align="center">

<img src="../../.github/wajah.webp" alt="Delapan ekspresi Nochi" width="100%">

# Panduan Nochi

</div>

Semua yang perlu kamu tahu tentang **Nochi**, dari memasang sampai mengubah isinya. Baca berurutan kalau baru mulai, atau langsung ke bab yang kamu butuhkan.

| Bab | Isi |
| :--- | :--- |
| [1. Instalasi](instalasi.md) | Persyaratan, cara pasang, memperbarui, dan mencopot |
| [2. Penggunaan](penggunaan.md) | Bicara, memanggil dengan tepukan, membaca jawaban, menitipkan file, saklar, dan perintah terminal |
| [3. Pengaturan](pengaturan.md) | Layanan AI, API key, model, izin, suara, tepukan, warna, dan isi `settings.json` |
| [4. Keamanan dan privasi](keamanan.md) | Apa yang dikirim ke luar, batas tiap izin, dan cara menyimpan kunci |
| [5. Cara kerja](cara-kerja.md) | Alur dari suara sampai jawaban, isi tiap berkas, dan sambungan ke desktop |
| [6. Kustomisasi](kustomisasi.md) | Sifat, wajah, suara, bahasa, dan aturan |
| [7. Pemecahan masalah](masalah.md) | Pesan galat, penyebab, dan solusinya |

## Mulai cepat

Cara termudah adalah [satu file AppImage](instalasi.md#appimage): unduh, izinkan dijalankan, lalu klik dua kali.

Dari kode sumber, untuk yang sudah memasang [paketnya](instalasi.md#paket-yang-dibutuhkan) dan sudah masuk ke Claude Code:

```bash
git clone https://github.com/Raditt10/nochi.git ~/nochi
cd ~/nochi
./install.sh --projects ~/Projects
```

Nyalakan Nochi dari menu aplikasi (atau muat ulang dengan `Ctrl+Super+Alt+R` di caelestia), klik notch di tengah atas layar, lalu coba bilang: "Halo, kamu bisa apa aja?"
