# 3. Pengaturan

Klik ikon gerigi di sebelah mikrofon untuk membuka halaman pengaturan.

<img src="gambar/pengaturan.webp" alt="Halaman pengaturan: pilihan layanan, API key, model, izin, suara, tepuk dua kali, dan warna tema" width="620">

Perubahan baru berlaku setelah kamu klik ✓. Nochi lalu menyapa lewat model yang kamu pilih, jadi kunci, model, atau koneksi yang salah langsung ketahuan. Klik ✕ untuk keluar tanpa menyimpan. Hanya [tepuk dua kali](#tepuk-dua-kali) dan [warna tema](#warna-tema) yang langsung berlaku tanpa ✓.

## Layanan AI

| Pilihan | Mesin | Keterangan |
| :--- | :--- | :--- |
| **Claude** | Claude Code | Bawaan. Memakai login Claude Code atau API key Anthropic. |
| **ChatGPT** | opencode | Memakai akun ChatGPT Plus atau Pro, atau API key OpenAI. |
| **Gemini** | opencode | API key dari Google AI Studio. |
| **OpenRouter** | opencode | Satu API key untuk model dari banyak perusahaan. |
| **Lainnya** | opencode | Lebih dari 300 layanan, dan server milikmu sendiri. |

Di daftar **Lainnya**, layanan yang sudah punya login atau API key berada paling atas dengan tanda "siap dipakai". Ketik namanya untuk mencari.

<img src="gambar/layanan.webp" alt="Daftar layanan dengan kolom pencarian" width="620">

Model, izin, dan API key diingat terpisah untuk tiap layanan. Jadi kamu bisa bolak-balik tanpa mengisi ulang.

## API key

1. Pilih layanannya.
2. Klik ikon panah di kanan kolom kunci untuk membuka halaman pembuatan kunci di situsnya. Di **Lainnya**, opencode 2 tidak menyertakan alamatnya, jadi yang terbuka adalah daftar layanan di dokumentasi opencode.
3. Tempel kuncinya, pilih model, lalu klik ✓. Kalau modelnya terlewat, ✓ membukakan daftarnya dulu.

| Tulisan di kolom kunci | Artinya |
| :--- | :--- |
| "Memakai login Claude Code, atau tempel API key" | Claude siap dipakai tanpa kunci. |
| "Sudah siap lewat opencode, atau tempel API key" | opencode sudah punya login untuk layanan ini. |
| "Tersimpan. Tempel yang baru untuk mengganti" | Ada kunci tersimpan. Kunci lama tidak pernah ditampilkan lagi. |
| "Dihapus saat disimpan" | Kamu sudah klik ikon hapus. Kuncinya hilang setelah ✓. |

Tempat penyimpanan dan siapa yang bisa membacanya dijelaskan di [Keamanan dan privasi](keamanan.md#api-key).

### ChatGPT Plus atau Pro tanpa API key

1. Jalankan `opencode auth login` di terminal.
2. Pilih **OpenAI**, lalu masuk dengan akun ChatGPT-mu.
3. Di pengaturan Nochi pilih **ChatGPT**, pilih modelnya, lalu klik ✓.

### Model di komputer sendiri

Server yang kompatibel dengan OpenAI, seperti Ollama atau LM Studio, didaftarkan di `~/.config/opencode/opencode.jsonc`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "provider": {
    "ollama": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Ollama",
      "options": { "baseURL": "http://localhost:11434/v1" },
      "models": { "qwen3": { "name": "Qwen 3" } }
    }
  }
}
```

Setelah itu Ollama muncul di **Lainnya**. Pilih model yang mendukung *tool calling*, karena tanpa itu AI hanya bisa bicara dan tidak bisa mengerjakan apa pun. Selengkapnya ada di [dokumentasi opencode](https://opencode.ai/docs/providers).

## Model

<img src="gambar/model.webp" alt="Daftar model Gemini beserta harga per satu juta token" width="620">

**Claude** punya lima pilihan. "Bawaan Claude Code" mengikuti model yang kamu atur di Claude Code lewat `/model`. Fable, Opus, Sonnet, dan Haiku selalu memakai versi terbarunya.

**Layanan lain** menampilkan model yang bisa memakai alat, dari yang terbaru. Angka di kanan adalah harga dalam dolar per satu juta token, masuk / keluar. Kalau harganya tidak diketahui, kolomnya kosong.

Ketik untuk mencari, `↑` `↓` untuk berpindah, `Enter` untuk memilih.

## Izin

<img src="gambar/izin.webp" alt="Empat pilihan izin: akses penuh, otomatis, edit file, dan rencana saja" width="620">

| Izin | Cocok untuk |
| :--- | :--- |
| **Akses penuh** | Komputer uji coba, atau tugas yang ditolak di **Otomatis** padahal kamu yakin aman. |
| **Otomatis** | Pemakaian sehari-hari. Ini bawaannya. |
| **Edit file** | Menulis dan merapikan file tanpa menjalankan program. |
| **Rencana saja** | Bertanya, mencari, dan membaca, tanpa mengubah apa pun. |

Batas pasti tiap izin ada di [Keamanan dan privasi](keamanan.md#batas-tiap-izin).

Mode Claude Code yang menunggu persetujuan tidak disediakan, karena Nochi tidak punya langkah konfirmasi.

## Suara

<img src="gambar/suara.webp" alt="Daftar suara perempuan dan laki-laki" width="620">

Ada lima suara perempuan dan lima suara laki-laki. Setiap kali dipilih, Nochi langsung memperdengarkan contohnya. **Tanpa suara** membuat jawaban hanya ditulis.

Volumenya mengikuti volume komputer. Tinggi dan kecepatannya bisa diubah di [Kustomisasi](kustomisasi.md#suara).

## Tepuk dua kali

Kalau menyala, kamu bisa [memanggil Nochi dengan dua tepukan](penggunaan.md#memanggil-dengan-tepukan). Mikrofon dan ruangan tiap orang berbeda, jadi Nochi belajar dulu dari tepukanmu:

1. Klik barisnya. Sakelarnya bergeser, dan tulisannya menjadi **Tepuk sekarang**.
2. Lepaskan mouse, lalu tepuk dua kali dari tempat dudukmu, sama keras, dengan jarak seperti mengetuk pintu.
3. Setelah tulisannya menjadi **Nyala, mikrofon terbuka**, tutup pengaturannya. Sekarang dua tepukan memanggil Nochi.

| Tulisan | Artinya |
| :--- | :--- |
| **Belum pas, tepuk lagi** | Nochi mendengar sesuatu, tapi bukan dua tepukan. Langsung tepuk lagi, tanpa mengklik apa pun. |
| **Kecilkan mikrofon, tepuk lagi** | Volume mikrofon terlalu tinggi, jadi tepukanmu terpotong. [Kecilkan](masalah.md#mendengar), lalu tepuk lagi. |
| Tetap **Tepuk sekarang** | Mikrofon tidak menangkap apa-apa, atau ruangannya terus bising. [Uji mikrofonnya](masalah.md#menguji-mikrofon). |

Klik barisnya lagi untuk mematikan. Setelah ganti mikrofon atau pindah ruangan, matikan lalu nyalakan lagi, supaya Nochi belajar ulang. Semuanya tersimpan saat itu juga, tanpa ✓.

Bawaannya mati, karena mikrofon harus tetap terbuka selama Nochi menunggu. Yang diukur hanya kerasnya suara. Baca [Keamanan dan privasi](keamanan.md#tepuk-dua-kali) sebelum menyalakannya.

## Warna tema

<img src="gambar/warna.webp" alt="Nochi sedang mendengarkan dalam empat warna: ungu, biru, pink, dan kuning" width="620">

Ada empat warna: **ungu** (bawaan), **biru**, **pink**, dan **kuning**. Yang berubah adalah cahaya di bibir dan matanya, tombol, serta gelombang suara. Saat Nochi menunggu, kedua matanya menyala dalam warna itu. Latar notch tidak ikut berubah, supaya tetap menyatu dengan bingkai caelestia.

Warna berganti dan tersimpan begitu diklik, tanpa ✓, dan tetap sama setelah komputer dinyalakan ulang.

Warna lain bisa ditambahkan di [Kustomisasi](kustomisasi.md#warna).

## Berkas pengaturan

Semua pilihan di atas, kecuali API key, disimpan di `~/.config/nochi/settings.json`:

```json
{
  "provider": "google",
  "models": { "google": "gemini-flash-latest" },
  "modes": { "google": "auto" },
  "voice": "F2",
  "clap": 0,
  "accent": "purple",
  "projects": "~/Projects"
}
```

| Kunci | Nilai |
| :--- | :--- |
| `provider` | Layanan yang dipakai: `claude`, atau nama layanan di opencode seperti `openai`, `google`, dan `openrouter`. |
| `models` | Model untuk tiap layanan. Kosong untuk Claude berarti bawaan Claude Code. |
| `modes` | Izin untuk tiap layanan: `bypassPermissions` (akses penuh), `auto`, `acceptEdits` (edit file), atau `plan` (rencana saja). |
| `voice` | `F1` sampai `F5`, `M1` sampai `M5`, atau `""` untuk tanpa suara. |
| `clap` | Kerasnya tepukan yang kamu ajarkan. `0` kalau dua tepukan tidak memanggil Nochi. |
| `accent` | Warnanya: `purple` (ungu), `blue` (biru), `pink`, atau `yellow` (kuning). |
| `projects` | Folder tempat proyek-proyekmu. Diisi oleh `./install.sh --projects FOLDER`, atau tulis sendiri di sini. |

Kalau kamu mengubah berkas ini dengan editor, matikan dan nyalakan lagi Nochi, atau tekan `Ctrl+Super+Alt+R` di caelestia.
