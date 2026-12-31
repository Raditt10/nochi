#!/bin/bash
# Packs Nochi and all it needs, except Claude Code, into one file: Nochi-x86_64.AppImage. Needs Docker, and 6 GB while it works.
# Programs run with the glibc they were built with and every newer one, so this happens in a container that has one of 2021.
# The graphics driver, PipeWire and what every desktop has (X11, Wayland, fonts, GLib) stay those of the computer it is opened on.
set -euo pipefail

here=$(dirname "$(realpath "$0")")
[ -e /etc/almalinux-release ] || exec docker run --rm -it -v "$here:/nochi" almalinux:9 /nochi/appimage.sh

qt=6.10.3 # Quickshell has to be built with the very same version
version() { sed -n "s/^$1=//p" "$here/install.sh"; }
whisper=$(version whisper) onnxruntime=$(version onnxruntime)
build=$here/.build
app=$build/Nochi.AppDir
trap 'rm -rf "$build"' EXIT # belongs to root, nobody else could delete it

say() { printf '\033[1;35m==>\033[0m %s\n' "$*"; }
fetch() { curl -fsSLO --retry 3 "$2" && sha256sum --quiet -c <<< "$1  ${2##*/}"; } # CHECKSUM ADDRESS

say "Memasang alat-alatnya"
dnf -q -y install epel-release dnf-plugins-core
dnf config-manager --set-enabled crb
dnf -q -y install --setopt=tsflags= gcc-toolset-14-gcc-c++ cmake ninja-build git patch jq python3-pip squashfs-tools pipewire-utils fontconfig glslc spirv-tools libxkbcommon-x11 \
    xcb-util-{cursor,image,keysyms,renderutil,wm} {cli11,glib2,jemalloc,libdrm,libxcb,libxkbcommon,mesa-libEGL,mesa-libGL,pipewire,spirv-headers,vulkan-loader,wayland}-devel
pip3 -q install aqtinstall==3.3.0 onnx
export PATH=/opt/rh/gcc-toolset-14/root/usr/bin:$PATH LC_ALL=C.UTF-8
rm -rf "$build"
mkdir -p "$app"/{stt,tts,usr/{bin,lib,licenses}}
cd "$build"

say "Membangun Quickshell, hanya bagian yang dipakai Nochi"
aqt install-qt linux desktop $qt linux_gcc_64 --archives qtbase qtdeclarative icu -m qtshadertools > aqt.log
fetch 398036ac0eb6484982ddbde7ff86848d753231f9cdeeae983f06b52946625aa1 https://gitlab.freedesktop.org/wayland/wayland-protocols/-/releases/1.48/downloads/wayland-protocols-1.48.tar.xz
tar xf wayland-protocols-1.48.tar.xz
printf 'pkgdatadir=%s\nName: wayland-protocols\nDescription: newer than the package\nVersion: 1.48\n' "$build/wayland-protocols-1.48" > wayland-protocols.pc
git clone -q --depth 1 -b v0.3.2 https://github.com/quickshell-mirror/quickshell
PKG_CONFIG_PATH=$build cmake -GNinja -S quickshell -B quickshell/build -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$build/$qt/gcc_64" -DDISTRIBUTOR="Nochi AppImage" \
    -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON -DCMAKE_INSTALL_RPATH="\$ORIGIN/../lib" -DOpenGL_GL_PREFERENCE=LEGACY \
    -D{CRASH_HANDLER,WAYLAND_SESSION_LOCK,SCREENCOPY,I3,BLUETOOTH,NETWORK,SERVICE_{STATUS_NOTIFIER,PAM,POLKIT,GREETD,UPOWER,NOTIFICATIONS}}=OFF
cmake --build quickshell/build -j 8
install -s quickshell/build/src/quickshell "$app/usr/bin/"
ln -s quickshell "$app/usr/bin/qs"

say "Membangun whisper.cpp untuk semua prosesor, dengan dan tanpa kartu grafis"
git clone -q --depth 1 -b "$whisper" https://github.com/ggml-org/whisper.cpp
cmake -GNinja -S whisper.cpp -B whisper.cpp/build -DCMAKE_BUILD_TYPE=Release -DWHISPER_BUILD_TESTS=OFF -DCMAKE_BUILD_RPATH_USE_ORIGIN=ON \
    -DGGML_NATIVE=OFF -DGGML_BACKEND_DL=ON -DGGML_CPU_ALL_VARIANTS=ON -DGGML_VULKAN=ON
cmake --build whisper.cpp/build --target whisper-cli -j 8
cp -a whisper.cpp/build/bin/{whisper-cli,*.so*} "$app/stt/"
cp /usr/lib64/libgomp.so.1 "$app/stt/"

say "Membangun ffmpeg yang hanya membaca gambar, untuk pratinjau di slot file"
fetch 8155bdaf6640bfcec206d543a152832d1737a225eb64edf7d9e4f912f0f04bac https://ffmpeg.org/releases/ffmpeg-8.1.4.tar.xz
tar xf ffmpeg-8.1.4.tar.xz
cd ffmpeg-8.1.4
./configure --disable-everything --disable-autodetect --disable-doc --disable-x86asm --enable-zlib --enable-protocol=fd,pipe --enable-filter=scale,crop \
    --enable-demuxer=gif,image_{bmp,jpeg,png,webp}_pipe --enable-parser=bmp,gif,mjpeg,png,webp --enable-decoder=bmp,gif,mjpeg,png,webp --enable-encoder=png --enable-muxer=image2pipe > /dev/null
make -s -j 8 ffmpeg
cp ffmpeg "$app/usr/bin/"
cd ..

say "Mengambil opencode dan jq"
fetch da3079ad0a80fa2c4c751ac5a14e1d6f7877f2529cbc417a039fe563e7171c60 https://github.com/anomalyco/opencode/releases/download/v2.7.0/opencode-linux-x64-baseline.tar.gz
tar xf opencode-linux-x64-baseline.tar.gz -C "$app/usr/bin"
fetch 020468de7539ce70ef1bceaf7cde2e8c4f2ca6c3afb84642aabc5c97d9fc2a0d https://github.com/jqlang/jq/releases/download/jq-1.8.1/jq-linux-amd64
install jq-linux-amd64 "$app/usr/bin/jq"

cd "$here"
cp -R ./*.qml nochi nochi.svg nochi.desktop prompt.md fonts LICENSE LICENSES NOTICE install.sh "$app"
cp -R --parents tts/src stt/padat.cpp "$app"
cp --parents stt/*.bin tts/{LICENSE,onnx/*,voice_styles/*} "$app" 2> /dev/null || true # the models, if they were downloaded before
PATH=$app/usr/bin:$PATH "$app/install.sh" --mandiri > /dev/null # those that were not, and the voice
say "Menyimpan model suara dengan angka 16-bit, yang dibuka lagi menjadi 32-bit saat dimuat"
python3 - "$app"/tts/onnx/*.onnx <<'E2'
import sys
import numpy, onnx
from onnx import TensorProto, helper, numpy_helper
for file in sys.argv[1:]:
    model = onnx.load(file)
    casts = []
    for weights in model.graph.initializer:
        values = numpy_helper.to_array(weights)
        if weights.data_type == TensorProto.FLOAT and values.size > 1024 and abs(values).max() < 65504:
            name = weights.name
            weights.CopyFrom(numpy_helper.from_array(values.astype(numpy.float16), name + "/16"))
            casts.append(helper.make_node("Cast", [name + "/16"], [name], to=TensorProto.FLOAT))
    nodes = casts + list(model.graph.node)
    del model.graph.node[:]
    model.graph.node.extend(nodes)
    onnx.save(model, file)
E2

say "Menyatukan semuanya"
cd "$build/$qt/gcc_64"
cp lib/libQt6{Core,DBus,Gui,Network,OpenGL,Qml,QmlMeta,QmlModels,QmlWorkerScript,Quick,QuickEffects,QuickShapes,WaylandClient,Widgets,XcbQpa}.so.6 lib/libicu{data,i18n,uc}.so.73 "$app/usr/lib/"
cp --parents plugins/{platforms/libq{wayland,xcb},platforminputcontexts/lib{compose,ibus}platforminputcontextplugin,wayland-shell-integration/libxdg-shell,wayland-graphics-integration-client/libqt-plugin-wayland-egl,xcbglintegrations/libqxcb-{egl,glx}-integration}.so "$app/usr/"
(cd qml && cp -R --parents QtQml QtQuick/{qmldir,libqtquick2plugin.so,Effects,Shapes,Window} "$app/usr/bin/") # beside the program they come before those in QML_IMPORT_PATH
libs=(/usr/lib64/{libgthread-2.0.so.0,libjemalloc.so.2,libwayland-{cursor.so.0,egl.so.1},libxkbcommon{,-x11}.so.0,libxcb-{cursor,glx,image,randr,render,render-util,shape,shm,xfixes}.so.0,libxcb-{keysyms,sync,util,xkb}.so.1,libxcb-icccm.so.4})
cp "${libs[@]}" "$app/usr/lib/"
cd "$app"
rm -r install.sh tts/src stt/padat.cpp fonts/subset.py
sed -i 's#@NOCHI@/nochi.svg#nochi#; s#@NOCHI@/##' nochi.desktop
ln -s nochi AppRun
ln -s nochi.svg .DirIcon

cd "$app/usr/licenses" # of everything that others made, see NOTICE
for file in quickshell-mirror/quickshell/v0.3.2/LICENSE{,-GPL} ggml-org/whisper.cpp/"$whisper"/LICENSE microsoft/onnxruntime/v"$onnxruntime"/{LICENSE,ThirdPartyNotices.txt} \
    nlohmann/json/v3.12.0/LICENSE.MIT anomalyco/opencode/v2.7.0/LICENSE jqlang/jq/jq-1.8.1/COPYING AppImage/type2-runtime/20251108/LICENSE; do
    curl -fsS --retry 3 --create-dirs -o "$file" "https://raw.githubusercontent.com/$file"
done
cp "$build/ffmpeg-8.1.4/COPYING.LGPLv2.1" "$build/$qt"/gcc_64/sbom/qt{base,declarative}-$qt.spdx .
for package in $(rpm -qf --qf '%{NAME} ' "${libs[@]}") libgcc libicu; do
    rpm -ql "$package" | grep -E '/(COPYING|LICENSE)[^/]*$' | xargs -r install -D -m 644 -t "$package" || true # some have none
done
for file in libxcb/-/raw/1.13.1/COPYING libxcb-keysyms/-/raw/xcb-util-keysyms-0.4.1/COPYING; do # like these two
    curl -fsS --retry 3 --create-dirs -o "${file%%/*}/COPYING" "https://gitlab.freedesktop.org/xorg/lib/$file"
done

cd "$build"
fetch 2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-x86_64
mksquashfs "$app" nochi.squashfs -root-owned -comp zstd -Xcompression-level 22 -b 1M -quiet -no-progress
cat runtime-x86_64 nochi.squashfs > Nochi-x86_64.AppImage
chmod +x Nochi-x86_64.AppImage
chown --reference="$here" Nochi-x86_64.AppImage
mv Nochi-x86_64.AppImage "$here/" # only now, so a file that is there is always a whole one
say "Selesai: Nochi-x86_64.AppImage"
