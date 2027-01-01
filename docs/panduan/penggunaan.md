# 2. Penggunaan

## Bicara ke Nochi

1. **Mulai.** Klik notch, tekan `Super+A`, atau [tepuk tangan dua kali](#memanggil-dengan-tepukan).
2. **Bicara.** Batang suara bergerak mengikuti suaramu. Musik dijeda dulu supaya tidak ikut terekam.
3. **Selesai.** Diam dua detik, tekan `Enter`, `Super+A` lagi, atau klik notch.
4. **Tunggu.** Nochi menampilkan kalimat yang ia dengar, lalu setiap langkah yang sedang dikerjakan.
5. **Jawaban.** Nochi menuliskannya dan membacakannya.

<img src="gambar/alur.webp" alt="Dari atas: mendengarkan, kalimat yang didengar, langkah yang sedang dikerjakan, dan jawaban" width="620">

Tidak ada langkah konfirmasi. Begitu kamu berhenti bicara, tugasnya langsung jalan. Kalau salah ucap, tekan `Esc` atau ✕ sebelum diam dua detik. Kalau sudah telanjur jalan, klik ■.

### Yang perlu diketahui

- Rekaman paling lama dua menit.
- Kalau dalam delapan detik tidak terdengar suara, Nochi berhenti sendiri dan tidak mengirim apa pun.
- Angka di kanan adalah lama bekerja. Kalau kamu memakai API key, biayanya ikut muncul, misalnya `0:12 · $0.03`.

## Memanggil dengan tepukan

Tepuk tangan dua kali, dan Nochi langsung mendengarkan tanpa kamu menyentuh apa pun. Fitur ini mati sampai kamu menyalakannya di pengaturan dan [mengajarkan tepukanmu](pengaturan.md#tepuk-dua-kali) sekali.

1. Lepaskan keyboard dan mouse, lalu tepuk dua kali dengan jelas dan sama keras, dengan jarak seperti mengetuk pintu.
2. Tunggu kira-kira satu detik sampai notch terbuka.
3. Bicara seperti biasa.

Satu tepukan tidak berpengaruh, begitu juga tepuk tangan yang ramai, ketikan, dan klik mouse. Kalau tepukanmu tidak dikenali, tunggu sebentar lalu ulangi. Semakin dekat kamu ke mikrofon, semakin andal. Kalau dalam delapan detik tidak ada yang bicara, Nochi kembali diam tanpa pesan apa pun.

Tepukan diabaikan selama Nochi bekerja, sampai satu detik setelah keyboard atau mouse dipakai, dan selama [layar terkunci](keamanan.md#tepuk-dua-kali). Di caelestia, tepukan juga diabaikan selama ada jendela layar penuh atau dashboard sedang terbuka.

## Contoh perintah

| Keperluan | Coba bilang |
| :--- | :--- |
| Aplikasi | "Buka browser, terus buka YouTube." |
| Proyek | "Jalankan server toko kopi, terus buka di browser." |
| File | "Pindahin semua PDF di Downloads ke folder Dokumen." |
| Mencari | "Cari cara mengganti tema GRUB, kasih langkah singkatnya." |
| Sistem | "Aplikasi apa yang paling banyak makan RAM?" |
| Layar | "Lihat layarku, error ini maksudnya apa?" |

Nama proyek dikenali dari folder yang kamu isi di `--projects`, jadi sebut saja namanya.

## Setelah Nochi menjawab

| Yang kamu lakukan | Yang terjadi |
| :--- | :--- |
| Bicara lagi | Melanjutkan percakapan yang sama, jadi "yang tadi itu dihapus aja" dimengerti. |
| Klik ✕, atau tekan `Esc` saat kursor ada di notch | Jawaban ditutup, suara berhenti, dan percakapan berikutnya mulai dari awal. |
| Membiarkannya | 15 detik setelah selesai bicara, jawabannya dilipat. Arahkan kursor ke notch untuk melihatnya lagi. |
| Menyorot teks | Jawaban bisa disalin, dan link di dalamnya bisa diklik. |

## Menghentikan tugas

Klik ■. Program yang sedang dijalankan AI ikut berhenti. Aplikasi yang sudah telanjur dibuka tetap terbuka. Bilang "lanjutkan" kalau mau diteruskan.

## Menitipkan file

<img src="../../.github/makan.webp" alt="Dua gambar ditarik ke notch, dimakan, lalu muncul di slot" width="620">

Slot Nochi adalah tempat singgah untuk memindahkan file dari satu aplikasi ke aplikasi lain.

- **Menyimpan:** tarik file, folder, atau gambar dari browser ke notch, lalu lepas. Slotnya lima.
- **Mengambil:** arahkan kursor ke notch, lalu tarik filenya ke tujuan.
- **Mengeluarkan:** arahkan kursor ke file, lalu klik ✕ kecil di sudutnya.

<img src="gambar/rak.webp" alt="Lima slot berisi empat gambar dan satu folder" width="620">

File aslinya aman. Nochi hanya mengingat lokasinya, tidak pernah memindah, mengubah, atau menghapusnya. Titik kecil di bawah matanya menunjukkan berapa file yang sedang dititipkan.

Beberapa hal kecil:

- Setelah ditarik keluar, file tetap ada di slotnya sampai kamu tekan ✕. Desktop tidak memberi tahu apakah tarikannya sampai ke tujuan.
- Gambar yang ditarik dari browser disimpan di `~/.local/share/nochi`. Tombol ✕ memindahkannya ke Sampah.
- Kalau file aslinya sudah dipindah atau dihapus, slotnya menampilkan "Aslinya hilang".
- Isi slot tidak dikirim ke AI.

## Menyalakan dan mematikan

<img src="gambar/saklar.webp" alt="Quick toggles caelestia dengan tombol bergambar Nochi yang berkedip" width="440">

Klik tombol bergambar wajah Nochi di quick toggles caelestia. Kalau dimatikan saat bekerja, tugasnya dihentikan dulu dengan rapi. Kalau tombolnya belum ada, [tampilkan dulu](instalasi.md#3-tampilkan-saklarnya-opsional).

Di desktop lain, nyalakan Nochi dari menu aplikasi. Untuk mematikannya, klik kanan Nochi di menu itu lalu pilih **Matikan**, atau jalankan `~/nochi/nochi stop`.

## Saat Nochi menyingkir

- **Jendela layar penuh:** notch bersembunyi, dan muncul di atasnya hanya kalau ada yang perlu dilihat.
- **X11 dan GNOME:** apakah notch tertutup jendela layar penuh bergantung pada desktopnya.
- **Dashboard caelestia terbuka:** notch mundur supaya tidak bertumpuk.
- **Lima menit tidak dipakai:** Nochi tertidur. Arahkan kursor ke notch untuk membangunkannya. Di Hyprland, Nochi bangun begitu kursor bergerak, dan baru tertidur setelah kursornya diam lima menit.
- **Lebih dari satu layar:** Nochi hanya ada di layar pertama.

## Dari terminal

| Perintah | Hasil |
| :--- | :--- |
| `./nochi talk` | Mulai mendengarkan, sama seperti `Super+A`. |
| `./nochi ask "buka browser"` | Mengirim perintah lewat teks, tanpa mikrofon. |
| `./nochi state` | Keadaan Nochi sekarang dalam bentuk JSON. |

Jalankan dari folder Nochi. Dengan AppImage, ganti `./nochi` dengan alamat filenya, misalnya `~/Nochi-x86_64.AppImage talk`. Di caelestia, ganti `./nochi` dengan `caelestia shell nochi`, atau `qs -c caelestia ipc call nochi` kalau caelestia CLI tidak ada.
