#!/usr/bin/env bash
# Installiert Anonymous Mode auf einem Arch-Linux-System.
# Ausführen mit: sudo ./install.sh
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

[[ $EUID -eq 0 ]] || { echo "Bitte mit sudo ausführen: sudo ./install.sh" >&2; exit 1; }

install -d -m 755 /etc/anonymous-mode /usr/lib/anonymous-mode \
                  /usr/bin /usr/share/anonymous-mode

# Konfigurationsdateien nicht überschreiben, falls schon vorhanden.
if [[ -f /etc/anonymous-mode/anonymous-mode.conf ]]; then
    echo "anonymous-mode.conf existiert bereits, lasse sie unangetastet."
else
    install -m 644 "$SRC/etc/anonymous-mode/anonymous-mode.conf" /etc/anonymous-mode/anonymous-mode.conf
fi
install -m 644 "$SRC/etc/anonymous-mode/torrc.anonymousmode" /etc/anonymous-mode/torrc.anonymousmode

install -m 644 "$SRC/usr/lib/anonymous-mode/common.sh" /usr/lib/anonymous-mode/common.sh
install -m 755 "$SRC/usr/bin/anonymous-mode-net"      /usr/bin/anonymous-mode-net
install -m 755 "$SRC/usr/bin/anonymous-mode"            /usr/bin/anonymous-mode
install -m 755 "$SRC/usr/share/anonymous-mode/dashboard.sh" /usr/share/anonymous-mode/dashboard.sh

echo
echo "Dateien installiert. Manuelle Schritte, die install.sh bewusst NICHT"
echo "automatisch macht (Sicherheit / persönliche Config):"
echo
echo "  1. sudoers einrichten (siehe etc/sudoers.d/anonymous-mode):"
echo "       sudo visudo -f /etc/sudoers.d/anonymous-mode"
echo "     Inhalt aus $SRC/etc/sudoers.d/anonymous-mode einfügen und ggf."
echo "     %wheel durch deinen Benutzernamen ersetzen."
echo
echo "  2. /etc/anonymous-mode/anonymous-mode.conf prüfen/anpassen (IFACE, TERMINAL, ...)."
echo
echo "  3. Alacritty-Themes kopieren:"
echo "       mkdir -p ~/.config/alacritty/themes"
echo "       cp $SRC/themes/*.toml ~/.config/alacritty/themes/"
echo "     und in ~/.config/alacritty/alacritty.toml ganz oben ergänzen:"
echo '       import = ["~/.config/alacritty/theme.toml"]'
echo
echo "  4. Bar-Snippet aus waybar/ bzw. polybar/ in deine Bar-Config übernehmen."
