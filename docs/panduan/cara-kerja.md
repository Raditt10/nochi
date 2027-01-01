# 5. Cara kerja

Bab ini untuk yang ingin tahu isi Nochi, atau mau mengubahnya.

## Alurnya

```mermaid
flowchart LR
    A["Ucapanmu"] --> B["pw-record<br/>merekam"]
    B --> C["whisper.cpp<br/>menyalin jadi teks"]
    C --> D{"Layanan<br/>pilihanmu"}
    D -->|Claude| E["Claude Code"]
    D -->|lainnya| F["opencode"]
    E --> G["Jawaban"]
    F --> G
    G --> H["Supertonic 3<br/>membacakan"]
```

Hanya kotak Claude Code dan opencode yang berhubungan dengan internet. Sisanya berjalan di komputermu.

`Notch.qml` memegang satu keadaan pada satu waktu:

| Fase | Yang terjadi | Berikutnya |
| :--- | :--- | :--- |
| `idle` | Menunggu. Hanya [matanya](#mata-yang-mengikuti-kursor) yang terlihat. | `listen` atau `settings` |
| `listen` | Merekam, dan menghentikan musik. | `transcribe`, atau `idle` kalau batal |
| `transcribe` | whisper.cpp menyalin rekaman, lalu rekamannya dihapus. | `work`, atau `done` kalau tidak ada kata |
| `work` | AI bekerja. Langkahnya tampil satu per satu. | `done` |
| `done` | Jawaban tampil dan dibacakan. | `listen`, atau `idle` setelah ditutup |
| `settings` | Halaman pengaturan terbuka. | `work` untuk menyapa, atau kembali ke fase sebelumnya |

## Mendengar

- Suara direkam 16 kHz mono oleh `pw-record` dari masukan bawaan PipeWire.
- Akhir ucapan ditentukan dari kerasnya suara dibanding bising ruangan dan dibanding suaramu sendiri, yang diukur terus selama merekam. Diam dua detik berarti selesai, juga kalau orang lain di belakang masih mengobrol.
- Sebelum disalin, `silenceOthers()` di `Notch.qml` membuang suara yang jauh: semua yang lebih pelan dari 40% kerasnya suaramu menjadi hening, kecuali 0,2 detik di sekitar kata-katamu. Yang dipakai sebagai ukuran adalah sepersepuluh bagian rekaman yang paling keras, jadi satu batuk atau gonggongan tidak mengacaukannya. Pada 18 rekaman FLEURS yang dicampur orang lain, kata yang salah turun dari 16,5% menjadi 4,8% kalau orang itu 18 dB lebih pelan, dan dari 17,2% menjadi 6,2% kalau 15 dB. Pada 12 dB bedanya tinggal sedikit, dan orang yang sekeras kamu tetap ikut tersalin. Batas yang lebih ketat membuang lebih banyak, tapi juga kata yang kamu ucapkan pelan.
- Penyalinnya whisper.cpp dengan model `large-v3-turbo` yang dipadatkan menjadi 4 bit per bobot (q4_k) oleh `stt/padat.cpp`. Model kecil kedua, Silero VAD, membuang bagian yang hening. Tanpa itu, Whisper suka mengarang kalimat dari keheningan.
- Model sebesar itu (452 MB) dipilih demi ketelitian, karena Nochi langsung mengerjakan apa yang didengarnya. Pada 30 rekaman orang Indonesia dari [FLEURS](https://huggingface.co/datasets/google/fleurs), kata yang salah disalin 7,9%, sedangkan dengan model `small` (181 MB) 15,9%. Itu diukur dengan 5 bit per bobot (547 MB). Dengan 4 bit hasilnya setara: 6,6% dibanding 6,7% pada 105 rekaman FLEURS, dan 11,2% dibanding 13,4% pada 96 perintah buatan yang bercampur istilah Inggris. Dengan 3 bit, istilah Inggris mulai salah dengar.
- Whisper selalu mendengarkan 30 detik penuh. Nochi memendekkannya sesuai panjang rekaman, jadi perintah pendek selesai kira-kira dua kali lebih cepat.
- Nama folder di `projects` diberikan sebagai petunjuk ejaan.

### Mengenali tepukan

Kalau [Tepuk dua kali](pengaturan.md#tepuk-dua-kali) menyala, `hear()` di `Notch.qml` mencatat kerasnya suara dari mikrofon selama Nochi menunggu, 25 sampai 50 kali per detik. Volume mikrofon tidak ikut dihitung, karena aplikasi rapat sering mengubahnya sendiri. Setelah ada bunyi yang keras, Nochi menunggu 0,6 detik tanpa bunyi keras lain, lalu `clapped()` memeriksa rangkaian bunyi yang terakhir. Bunyi sebelum jeda 0,7 detik dianggap percobaan lain, jadi tepukan yang gagal bisa langsung diulang. Aturannya sengaja ketat, karena terpanggil sendiri lebih mengganggu daripada harus mengulang tepukan. Itu dianggap panggilan kalau:

- ada tepat dua bunyi, berjarak 0,25 sampai 0,6 detik,
- yang lebih pelan paling tidak separuh kerasnya yang lain, dan keduanya paling tidak separuh kerasnya tepukan yang kamu ajarkan,
- selain keduanya, tidak ada bunyi baru yang mencapai seperdua belas kerasnya. Gema tidak dianggap bunyi baru, karena gema hanya mereda,
- masing-masing turun ke separuh puncaknya sendiri dalam 0,18 detik. Tepukan habis dalam sekejap, sedangkan kata yang diucapkan lebih panjang,
- keyboard dan mouse tidak dipakai selama satu detik terakhir. Tangan yang mengetik tidak sedang bertepuk. Yang diketahui Nochi hanya apakah ada yang dipakai, bukan tombol apa. Ini butuh compositor dengan `ext-idle-notify-v1`, misalnya Hyprland. Tanpa itu, hanya bunyinya yang dinilai.

Seberapa keras itu "keras" diukur dari tepukanmu sendiri. Saat fiturnya dinyalakan, Nochi mendengarkan dua tepukan dengan aturan yang sama, lalu menyimpan kerasnya. Jadi mikrofon yang pelan pun bisa dipakai tanpa menyetel angka.

Aturan ini diuji dengan rekaman ketikan, klik mouse, ketukan pintu, langkah kaki, batuk, dan obrolan yang dibuat sekeras tepukan. Yang masih bisa mengecohnya adalah tepat dua bunyi pendek yang sama-sama sekeras tepukan, misalnya kaleng yang dibuka atau batuk di dekat mikrofon.

## Mengerjakan

`Agent.qml` menjalankan salah satu dari dua program, lalu membaca kejadian yang dikirimnya baris demi baris dalam bentuk JSON.

| | Claude | Layanan lain |
| :--- | :--- | :--- |
| Program | `claude -p --output-format stream-json` | `opencode run --format json` |
| Izin | `--permission-mode` | Agen `nochi` dengan aturannya sendiri, lewat `OPENCODE_CONFIG_CONTENT` |
| API key | Dibaca oleh `apiKeyHelper` | Dirujuk sebagai `{file:…}` |
| Instruksi | `prompt.md` ditambahkan ke instruksi sistem | `prompt.md` di `instructions` |
| Lanjutan | `--resume` | `--session` |

Di kedua program, API key hanya dirujuk lewat alamat berkasnya. Jadi kuncinya tidak terlihat di daftar proses.

**Dua versi opencode.** Versi 1 dan 2 dipanggil dengan cara yang berbeda, jadi Nochi memeriksa versinya dulu. Di versi 2, setiap perintah mendapat server opencode sendiri yang mati begitu selesai, karena server bersamanya tidak tahu izin dan kunci yang kamu pilih di Nochi. Daftar modelnya juga ditanyakan ke server seperti itu.

**Menghentikan tugas.** AI dan program yang dijalankannya dibungkus `setpriv --pdeathsig TERM` dua lapis. Lapis pertama ikut mati kalau Nochi atau caelestia ditutup paksa. Lapis kedua lalu membereskan semua proses di bawahnya. Karena itu tidak ada tugas yang tertinggal di belakang layar.

**Kalau layanan bermasalah.** Tiap layanan menulis pesan galatnya sendiri-sendiri. `reason()` menerjemahkannya menjadi satu kalimat yang jelas, misalnya kunci ditolak, kuota habis, atau tidak ada internet. opencode mencoba lagi tanpa batas, jadi Nochi menyerah setelah 60 detik tanpa kabar.

## Bicara

- `Voice.qml` mengubah tulisan menjadi seperti yang diucapkan orang. "Rp1.500" menjadi "seribu lima ratus rupiah", "14.30" menjadi "empat belas tiga puluh", dan link dibaca nama situsnya saja.
- `tts/src/suara.cpp` membuat suaranya dengan Supertonic 3 lewat ONNX Runtime. Kalimat berikutnya dibuat selagi kalimat pertama diputar, jadi jawaban panjang pun langsung mulai dibaca.
- Kerasnya suara diukur untuk menggerakkan mulut dan telinganya.
- Pesan galat hanya ditulis, tidak dibacakan.

Model pendengaran dan suara hanya dimuat selama dipakai. Saat Nochi diam, tidak ada model yang tinggal di RAM.

## Slot file

`Shelf.qml` menyimpan lima alamat file di `~/.local/share/nochi/shelf.json`. Isi filenya tidak disalin, kecuali gambar dari browser, karena gambar itu memang belum punya file. Pratinjaunya dibuat `ffmpeg` dalam proses terpisah.

## Mata yang mengikuti kursor

Di Wayland, program hanya tahu letak kursor saat kursor itu ada di atas jendelanya sendiri. Karena itu, di Hyprland `Notch.qml` menanyakan letaknya (`cursorpos`) lewat soket Hyprland: 25 kali per detik selama kursor bergerak, dan sekitar 7 kali per detik saat diam. Selama Nochi terbuka, dimatikan, atau tertutup jendela layar penuh, ia tidak bertanya sama sekali.

Desktop lain tidak punya pertanyaan yang sama. Di sana matanya melirik ke sana kemari dengan sendirinya.

## Jendelanya

Isi notch, `Notch.qml`, tidak tahu di desktop mana ia berada. Yang menempatkannya di layar ada dua:

- **`shell.qml`** di desktop biasa. Ia membuka panel di tengah atas layar lewat layer-shell, atau sebagai jendela *dock* di X11, dan membawa warna latarnya sendiri. Hanya bentuk notch-nya yang menerima klik.
- **`caelestia.patch`** di caelestia, lihat di bawah.

`nochi` adalah skrip kecil yang menyalakan `shell.qml` dan meneruskan perintah `talk`, `ask`, `state`, dan `stop`. GNOME, Cinnamon, dan Pantheon tidak menyediakan layer-shell, jadi di sana skrip ini menjalankan Nochi sebagai program X11 lewat XWayland.

`prompt.md` memberi AI cara mengendalikan jendela di tiap desktop.

## Isi AppImage

AppImage adalah satu file berisi folder yang dibuka langsung di tempatnya, tanpa diekstrak. Di dalamnya ada berkas Nochi yang sama, ditambah semua yang biasanya disiapkan sendiri. Itu yang membuatnya sekitar 660 MB:

| Isi | Ukuran di dalam file |
| :--- | ---: |
| Model pendengaran: Whisper `large-v3-turbo` dan Silero VAD | 407 MB |
| Model suara Nochi: Supertonic 3 | 93 MB |
| opencode, untuk ChatGPT, Gemini, dan layanan lain | 109 MB |
| Quickshell dan Qt, hanya bagian yang dipakai Nochi, serta `jq` dan `ffmpeg` kecil yang hanya bisa membaca gambar | 31 MB |
| Mesin pendengaran dan suara: whisper.cpp dan ONNX Runtime | 23 MB |
| Nochi: wajah, notch, dan pengaturan | 0,2 MB |

whisper.cpp dibawa dalam varian untuk tiap generasi prosesor dan satu untuk Vulkan, lalu yang cocok dipilih saat berjalan. Kalau komputermu sudah punya opencode, `jq`, atau `ffmpeg`, yang dipakai milikmu.

Ukuran file bukan pemakaian RAM. Yang dimuat hanya bagian yang sedang dipakai, dan [saat Nochi diam](#bicara) tidak ada model yang tinggal di RAM.

Driver kartu grafis, PipeWire, dan pustaka dasar desktop tetap dari komputermu, karena harus cocok dengan sistemnya.

`appimage.sh` membangun semuanya di wadah AlmaLinux 9. Program Linux jalan di sistem yang sama tuanya atau lebih baru dari tempatnya dibangun, dan AlmaLinux 9 lebih tua dari semua distro yang didukung. Skrip `nochi` yang ada di dalamnya sama, hanya saja ia juga menulis `nochi.desktop` ke menu aplikasi dan login saat alamat filenya berubah. Kedua berkas itu memakai `TryExec`, jadi desktop mengabaikannya begitu filenya dihapus.

## Sambungan ke caelestia

`caelestia.patch` mengubah lima berkas dan menambah dua:

| Berkas caelestia | Tambahannya |
| :--- | :--- |
| `modules/nochi/Wrapper.qml` (baru) | Memuat `Notch.qml`, menempatkannya di tengah atas, dan memberi jendela sendiri di atas aplikasi layar penuh. |
| `services/Nochi.qml` (baru) | Menyimpan status nyala atau mati. |
| `modules/drawers/Panels.qml` | Menaruh Nochi sejajar dengan dashboard dan launcher. |
| `modules/drawers/ContentWindow.qml` | Menggambar bentuk hitamnya sebagai bagian bingkai, dan meminjam keyboard saat dibutuhkan. |
| `modules/drawers/Regions.qml` | Membuat area notch bisa diklik. |
| `modules/utilities/cards/Toggles.qml` | Tombol di quick toggles. |
| `modules/nexus/pages/panels/UtilitiesPanel.qml` | Pilihan untuk menampilkan tombol itu. |

Kode Nochi sendiri tidak masuk ke caelestia. `Wrapper.qml` memuatnya lewat alamat foldermu, jadi kesalahan di kode Nochi tidak bisa menghalangi caelestia menyala.

## Keadaan dalam JSON

`./nochi state` (di caelestia: `caelestia shell nochi state`) mencetak satu baris JSON, berguna untuk skrip dan status bar:

| Kunci | Isi |
| :--- | :--- |
| `phase` | Fase sekarang, seperti di tabel pertama. |
| `status` | Langkah yang sedang dikerjakan. |
| `answer`, `failed` | Jawaban terakhir, dan apakah itu kegagalan. |
| `session` | Nomor percakapan di Claude Code atau opencode. Kosong berarti perintah berikutnya mulai dari awal. |
| `provider`, `model`, `mode` | Layanan, model, dan izin yang dipakai. |
| `files` | Isi lima slot. |

## Tes

`./check.sh` menjalankan salinan notch tanpa jendela, dengan `claude`, `opencode`, mikrofon, dan suara palsu. Jadi tesnya tidak pernah memakai kuota, dan tidak menyentuh pengaturanmu. Yang diperiksa antara lain:

- perintah, perintah lanjutan, dan pesan galat di Claude Code, opencode 1, dan opencode 2,
- keheningan tidak pernah dikirim ke AI,
- tugas benar-benar berhenti saat Nochi dimuat ulang atau crash,
- batas tiap izin,
- API key hanya bisa dibaca pemiliknya,
- slot tidak pernah mengubah file asli,
- matanya mengikuti kursor,
- dua tepukan memanggil Nochi setelah diajarkan, sedangkan ucapan, rekaman ketikan, klik mouse, ketukan, bunyi yang lebih pelan, tepukan selama keyboard atau mouse dipakai, dan tepukan di depan layar yang terkunci tidak,
- suara yang jauh lebih pelan dibuang dari rekaman,
- warna yang dipilih bertahan setelah Nochi dimuat ulang atau crash.
