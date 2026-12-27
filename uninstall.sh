#!/bin/bash
# Takes Nochi out of the desktop, or the caelestia shell, again. The user's own data only goes with --purge, and into the trash.
set -euo pipefail

here=$(dirname "$(realpath "$0")")
shell=${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/caelestia
die() { printf '\033[1;31mGagal:\033[0m %s\n' "$*" >&2; exit 1; }

case ${1:-} in
"" | --purge) ;;
*) echo "Pakai: ./uninstall.sh [--purge]    --purge juga membuang pengaturan, API key, dan slot file ke Sampah"; exit 2 ;;
esac

wrapper=$shell/modules/nochi/Wrapper.qml
app=${XDG_DATA_HOME:-$HOME/.local/share}/applications/nochi.desktop
if [ -e "$app" ]; then
    "$here/nochi" stop > /dev/null 2>&1 || true # not running
    rm -f "$app" "${XDG_CONFIG_HOME:-$HOME/.config}/autostart/nochi.desktop"
    echo "Nochi dimatikan dan dicabut dari menu aplikasi dan login. Hapus juga pintasan keyboard yang kamu buat."
elif [ -e "$wrapper" ]; then
    folder=$(sed -n 's#.*"file://\(.*\)/Notch.qml".*#\1#p' "$wrapper")
    changes=$(sed "s#@NOCHI@#$folder#" "$here/caelestia.patch")
    patch -d "$shell" -p1 -R --dry-run <<< "$changes" > /dev/null || die "bagian Nochi di caelestia sudah berubah, jadi tidak ada yang dicabut."
    patch -d "$shell" -p1 -R -s --no-backup-if-mismatch <<< "$changes"
    rmdir "$shell/modules/nochi" 2> /dev/null || true
    echo "Nochi dicabut dari caelestia. Muat ulang dengan Ctrl+Super+Alt+R, lalu hapus pintasan Super+A dari ~/.config/caelestia."
else
    echo "Nochi tidak terpasang."
fi

[ "${1:-}" != --purge ] || for data in "$HOME/.config/nochi" "$HOME/.local/share/nochi"; do
    [ ! -e "$data" ] || { gio trash "$data" && echo "$data dipindahkan ke Sampah."; }
done
echo "Folder $here dan model suaranya boleh kamu hapus sendiri."
