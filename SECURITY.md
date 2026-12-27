# Kebijakan Keamanan

## Versi yang didukung

| Versi | Didukung |
| :--- | :--- |
| 1.x | ✅ |

## Melaporkan celah

Nochi menjalankan perintah di komputer pemakainya, jadi laporan celah keamanan sangat dihargai. Yang termasuk celah, misalnya:

- tindakan yang seharusnya ditolak oleh **Otomatis**, **Edit file**, atau **Rencana saja**, tapi tetap jalan karena kesalahan Nochi,
- API key yang bisa dibaca akun lain, atau muncul di log,
- file yang ditarik ke slot lalu dijalankan, diubah, atau dihapus,
- tugas yang tetap berjalan setelah dihentikan.

**Jangan membuka issue publik.** Laporkan secara pribadi lewat [GitHub Security Advisories](https://github.com/Raditt10/nochi/security/advisories/new). Sertakan langkah reproduksi, layanan AI dan izin yang dipakai, serta versinya (`git describe --tags`). Kami akan merespons dalam 7 hari.

Batas yang sudah diketahui, seperti daftar perintah terlarang yang bisa diakali lewat skrip, dijelaskan di [Keamanan dan privasi](docs/panduan/keamanan.md).
