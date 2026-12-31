#!/bin/bash
# Installs Nochi for this user, into the caelestia shell or on its own for every other desktop. Can be run again: what is there already and right is left alone.
set -euo pipefail

here=$(dirname "$(realpath "$0")")
shell=${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/caelestia
settings=$HOME/.config/nochi/settings.json
build=$here/.build # not in /tmp, which can be memory
whisper=v1.9.6
onnxruntime=1.32.0
projects=
alone=

say() { printf '\033[1;35m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31mGagal:\033[0m %s\n' "$*" >&2; exit 1; }
usage() {
    cat <<'E2'
Memasang Nochi. Kalau ada caelestia shell, Nochi menyatu di bingkainya. Kalau tidak, Nochi berjalan sendiri
di desktop apa pun. Aman dijalankan berulang kali.

  ./install.sh [--projects FOLDER] [--mandiri]

  --projects FOLDER   Tempat proyek-proyekmu, supaya Nochi mengenal namanya dan boleh bekerja di sana
  --mandiri           Berjalan sendiri walaupun ada caelestia, misalnya karena versinya belum didukung
  -h, --help          Tampilkan bantuan ini
E2
}

while (($#)); do
    case $1 in
    --projects) [ -d "${2:-}" ] || die "folder proyek \"${2:-}\" tidak ada."; projects=$(realpath "$2"); shift 2 ;;
    --mandiri) alone=1; shift ;;
    -h | --help) usage; exit ;;
    *) usage >&2; exit 2 ;;
    esac
done

# FILE CHECKSUM ADDRESS: downloads a file, unless it is there and right
fetch() {
    [ -e "$1" ] && sha256sum --status -c <<< "$2  $1" && return
    echo "    ${1##*/}"
    mkdir -p "${1%/*}"
    curl -fL --progress-bar --retry 3 -C - -o "$1.part" "$3" || die "unduhan ${1##*/} terputus. Jalankan lagi, nanti dilanjutkan."
    sha256sum --status -c <<< "$2  $1.part" || { rm "$1.part"; die "isi ${1##*/} tidak seperti seharusnya. Jalankan lagi."; }
    mv "$1.part" "$1"
}

say "Memeriksa kebutuhan"
missing=()
for tool in git cmake c++ curl jq patch pw-record pw-cat setpriv pgrep gio; do
    command -v "$tool" > /dev/null || missing+=("$tool")
done
((${#missing[@]} == 0)) || die "belum ada ${missing[*]}. Nama paketnya ada di docs/panduan/instalasi.md."
if [ -z "$alone" ] && [ ! -e "$shell/modules/drawers/Panels.qml" ]; then
    [ ! -e /etc/xdg/quickshell/caelestia ] || die "salin dulu caelestia ke $shell, atau pakai --mandiri. Lihat docs/panduan/instalasi.md."
    alone=1
fi
if [ "$alone" ]; then
    command -v qs > /dev/null || command -v quickshell > /dev/null || die "belum ada Quickshell. Cara memasangnya ada di docs/panduan/instalasi.md."
    [ ! -e "$shell/modules/nochi/Wrapper.qml" ] || die "Nochi sudah ada di caelestia. Jalankan ./uninstall.sh dulu, supaya tidak muncul dua."
fi
[[ $here =~ ^[[:alnum:]/._-]+$ ]] || die "pindahkan folder ini ke alamat tanpa spasi atau tanda khusus, sekarang $here."
case $(uname -m) in
x86_64) arch=x64 sum=bb169b7e374731730d2ae406fb39de7be4b315f413a9132efe896261c31bb503 ;;
aarch64) arch=aarch64 sum=81a46251dd90da4122f4b9ceb4433f836fbc79ee1eddffca7c09033af81a1939 ;;
*) die "prosesor $(uname -m) belum didukung." ;;
esac

say "Memeriksa model suara (sekitar 690 MB, hanya diunduh sekali)"
heard=$here/stt/ggml-large-v3-turbo-q4_k.bin # made below from the one that is downloaded
while read -r checksum file; do
    case $file in
    stt/ggml-large*) [ ! -e "$heard" ] || continue ;;&
    stt/ggml-large*) source=ggerganov/whisper.cpp/resolve/5359861c739e955e79d9a303bcbc70fb988958b1/${file#*/} ;;
    stt/*) source=ggml-org/whisper-vad/resolve/9ffd54a1e1ee413ddf265af9913beaf518d1639b/${file#*/} ;;
    tts/onnx/v*) source=csukuangfj2/sherpa-onnx-supertonic-3-tts-int8-2026-05-11/resolve/cca5a0e6c96e1d2c720986bf7e75fcc81dee3ae4/$(basename "$file" .onnx).int8.onnx ;; # the two large ones at a third of the size and half the memory, they sound the same
    tts/*) source=Supertone/supertonic-3/resolve/724fb5abbf5502583fb520898d45929e62f02c0b/${file#*/} ;;
    esac
    fetch "$here/$file" "$checksum" "https://huggingface.co/$source"
done <<'E2'
394221709cd5ad1f40c46e6031ca61bce88931e6e088c188294c6d5a55ffa7e2 stt/ggml-large-v3-turbo-q5_0.bin
2aa269b785eeb53a82983a20501ddf7c1d9c48e33ab63a41391ac6c9f7fb6987 stt/ggml-silero-v6.2.0.bin
0d944a9110fed9a9602d60e0423a272903e7bd21ab060490774efc77c2275e9f tts/LICENSE
c3eb91414d5ff8a7a239b7fe9e34e7e2bf8a8140d8375ffb14718b1c639325db tts/onnx/duration_predictor.onnx
c7befd5ea8c3119769e8a6c1486c4edc6a3bc8365c67621c881bbb774b9902ff tts/onnx/text_encoder.onnx
42078d3aef1cd43ab43021f3c54f47d2d75ceb4e75f627f118890128b06a0d09 tts/onnx/tts.json
9bf7346e43883a81f8645c81224f786d43c5b57f3641f6e7671a7d6c493cb24f tts/onnx/unicode_indexer.json
20cd86fa5c6effedfda0e7cffe5b0569ca401c440a0c3a1d72bf39286c0db3fd tts/onnx/vector_estimator.onnx
e923d60f53f95eb1ce235f1dc33ec56d9c057823c96fa6f8acf98f32b0da6152 tts/onnx/vocoder.onnx
bbdec6ee00231c2c742ad05483df5334cab3b52fda3ba38e6a07059c4563dbc2 tts/voice_styles/F1.json
7c722c6a72707b1a77f035d67f0d1351ba187738e06f7683e8c72b1df3477fc6 tts/voice_styles/F2.json
12f6ef2573baa2defa1128069cb59f203e3ab67c92af77b42df8a0e3a2f7c6ab tts/voice_styles/F3.json
c2fa764c1225a76dfc3e2c73e8aa4f70d9ee48793860eb34c295fff01c2e032b tts/voice_styles/F4.json
45966e73316415626cf41a7d1c6f3b4c70dbc1ba2bee5c1978ef0ce33244fc8d tts/voice_styles/F5.json
e35604687f5d23694b8e91593a93eec0e4eca6c0b02bb8ed69139ab2ea6b0a5b tts/voice_styles/M1.json
b76cbf62bac707c710cf0ae5aba5e31eea1a6339a9734bfae33ab98499534a50 tts/voice_styles/M2.json
ea1ac35ccb91b0d7ecad533a2fbd0eec10c91513d8951e3b25fbba99954e159b tts/voice_styles/M3.json
ca8eefad4fcd989c9379032ff3e50738adc547eeb5e221b82593a6d7b3bac303 tts/voice_styles/M4.json
dd22b92740314321f8ae11c5e87f8dd60d060f15dd3a632b5adf77f471f77af2 tts/voice_styles/M5.json
E2

mkdir -p "$build"
# the filter hides a harmless warning about the kind of tag
source_of_whisper() { [ -d "$build/whisper" ] || git clone -q --depth 1 -b "$whisper" https://github.com/ggml-org/whisper.cpp "$build/whisper" 2> >(grep -v "is not a commit" >&2); }
if [ ! -x "$here/stt/whisper-cli" ]; then
    say "Membangun whisper.cpp $whisper (beberapa menit)"
    source_of_whisper
    configure() { rm -rf "$build/whisper/build"; cmake -S "$build/whisper" -B "$build/whisper/build" -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF -DWHISPER_BUILD_TESTS=OFF "$@" > "$build/whisper.log" 2>&1; }
    if configure -DGGML_VULKAN=ON; then
        echo "    memakai kartu grafis (Vulkan)"
    else
        echo "    memakai prosesor saja. Supaya lebih cepat, pasang paket pengembangan Vulkan, hapus stt/whisper-cli, lalu jalankan lagi."
        configure || die "whisper.cpp tidak bisa disiapkan, lihat $build/whisper.log."
    fi
    cmake --build "$build/whisper/build" --target whisper-cli -j "$(nproc)" >> "$build/whisper.log" 2>&1 || die "whisper.cpp gagal dibangun, lihat $build/whisper.log."
    install -s "$build/whisper/build/bin/whisper-cli" "$here/stt/whisper-cli"
fi
if [ ! -e "$heard" ]; then
    say "Memadatkan model pendengaran (sekitar semenit)"
    source_of_whisper
    { cmake -S "$build/whisper" -B "$build/ggml" -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF -DWHISPER_BUILD_TESTS=OFF -DWHISPER_BUILD_EXAMPLES=OFF -DGGML_OPENMP=OFF &&
        cmake --build "$build/ggml" --target ggml-base -j "$(nproc)" &&
        c++ -std=c++17 -O2 -I "$build/whisper/ggml/include" "$here/stt/padat.cpp" "$build/ggml/ggml/src/libggml-base.a" -lpthread -lm -o "$build/padat"; } > "$build/padat.log" 2>&1 || die "alat pemadatnya gagal dibangun, lihat $build/padat.log."
    "$build/padat" "$here/stt/ggml-large-v3-turbo-q5_0.bin" "$heard.part" || die "model pendengaran tidak bisa dipadatkan."
    mv "$heard.part" "$heard"
fi
rm -f "$here/stt/ggml-large-v3-turbo-q5_0.bin"
if [ ! "$here/tts/suara" -nt "$here/tts/src/suara.cpp" ]; then
    say "Membangun suara Nochi"
    fetch "$build/onnxruntime.tgz" "$sum" "https://github.com/microsoft/onnxruntime/releases/download/v$onnxruntime/onnxruntime-linux-$arch-$onnxruntime.tgz"
    fetch "$build/include/nlohmann/json.hpp" aaf127c04cb31c406e5b04a63f1ae89369fccde6d8fa7cdda1ed4f32dfc5de63 https://github.com/nlohmann/json/releases/download/v3.12.0/json.hpp
    mkdir -p "$build/onnxruntime"
    tar xzf "$build/onnxruntime.tgz" -C "$build/onnxruntime" --strip-components=1
    c++ -std=c++17 -O2 -s -I "$build/include" -I "$build/onnxruntime/include" "$here/tts/src/suara.cpp" "$here/tts/src/helper.cpp" \
        -L "$build/onnxruntime/lib" -lonnxruntime -Wl,-rpath,"\$ORIGIN" -o "$here/tts/suara"
    cp -L "$build/onnxruntime/lib/libonnxruntime.so.1" "$here/tts/"
fi

wrapper=$shell/modules/nochi/Wrapper.qml
if [ "$alone" ]; then
    say "Memasang Nochi di menu aplikasi dan saat login"
    for folder in "${XDG_DATA_HOME:-$HOME/.local/share}/applications" "${XDG_CONFIG_HOME:-$HOME/.config}/autostart"; do
        mkdir -p "$folder"
        sed "s#@NOCHI@#$here#" "$here/nochi.desktop" > "$folder/nochi.desktop"
    done
elif [ -e "$wrapper" ]; then
    sed -i "s#\"file://.*/Notch.qml\"#\"file://$here/Notch.qml\"#" "$wrapper" # this folder may have moved
else
    say "Menyambungkan ke caelestia"
    changes=$(sed "s#@NOCHI@#$here#" "$here/caelestia.patch")
    patch -d "$shell" -p1 --dry-run <<< "$changes" > "$build/patch.log" || die "caelestia-mu bukan versi yang didukung patch ini (v2.6.0). Tidak ada yang diubah, rinciannya di $build/patch.log. Dengan --mandiri, Nochi berjalan di luar caelestia."
    patch -d "$shell" -p1 -s --no-backup-if-mismatch <<< "$changes"
fi

if [ "$projects" ]; then
    mkdir -p "${settings%/*}"
    saved=$(cat "$settings" 2> /dev/null || echo '{}')
    jq --arg folder "$projects" '.projects = $folder' <<< "$saved" > "$settings"
fi
rm -rf "$build"

export PATH=$HOME/.local/bin:$HOME/.opencode/bin:$PATH
command -v claude > /dev/null || command -v opencode > /dev/null || echo "    Nochi masih butuh otaknya: pasang Claude Code atau opencode, lihat docs/panduan/instalasi.md."
if [ "$alone" ]; then
    cat <<E2

Nochi terpasang. Tinggal dua langkah:

  1. Nyalakan dari menu aplikasi, atau dengan:  $here/nochi &
     Kalau desktopmu tidak menjalankan ~/.config/autostart (Sway, i3, labwc), tambahkan perintah itu di konfigurasinya.
  2. Buat pintasan Super+A di pengaturan keyboard desktopmu untuk perintah:  $here/nochi talk
E2
    exit
fi
cat <<'E2'

Nochi terpasang. Tinggal dua langkah:

  1. Pintasan Super+A, tambahkan satu baris di ~/.config/caelestia:
       hypr-user.conf   bind = Super, A, global, caelestia:nochi
       hypr-user.lua    hl.bind("SUPER + A", hl.dsp.global("caelestia:nochi"))
  2. Muat ulang caelestia dengan Ctrl+Super+Alt+R, lalu klik notch di tengah atas layar.
E2
