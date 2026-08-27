#!/usr/bin/env bash
# Installiert Hacker Mode auf einem Arch-Linux-System.
# Ausführen mit: sudo ./install.sh
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

[[ $EUID -eq 0 ]] || { echo "Bitte mit sudo ausführen: sudo ./install.sh" >&2; exit 1; }

install -d -m 755 /etc/hacker-mode /usr/lib/hacker-mode \
                  /usr/bin /usr/share/hacker-mode

# Konfigurationsdateien nicht überschreiben, falls schon vorhanden.
if [[ -f /etc/hacker-mode/hacker-mode.conf ]]; then
    echo "hacker-mode.conf existiert bereits, lasse sie unangetastet."
else
    install -m 644 "$SRC/etc/hacker-mode/hacker-mode.conf" /etc/hacker-mode/hacker-mode.conf
fi
install -m 644 "$SRC/etc/hacker-mode/torrc.hackermode" /etc/hacker-mode/torrc.hackermode

install -m 644 "$SRC/usr/lib/hacker-mode/common.sh" /usr/lib/hacker-mode/common.sh
install -m 755 "$SRC/usr/bin/hacker-mode-net"      /usr/bin/hacker-mode-net
install -m 755 "$SRC/usr/bin/hacker-mode"            /usr/bin/hacker-mode
install -m 755 "$SRC/usr/share/hacker-mode/dashboard.sh" /usr/share/hacker-mode/dashboard.sh

echo
echo "Dateien installiert. Manuelle Schritte, die install.sh bewusst NICHT"
echo "automatisch macht (Sicherheit / persönliche Config):"
echo
echo "  1. sudoers einrichten (siehe etc/sudoers.d/hacker-mode):"
echo "       sudo visudo -f /etc/sudoers.d/hacker-mode"
echo "     Inhalt aus $SRC/etc/sudoers.d/hacker-mode einfügen und ggf."
echo "     %wheel durch deinen Benutzernamen ersetzen."
echo
echo "  2. /etc/hacker-mode/hacker-mode.conf prüfen/anpassen (IFACE, TERMINAL, ...)."
echo
echo "  3. Alacritty-Themes kopieren:"
echo "       mkdir -p ~/.config/alacritty/themes"
echo "       cp $SRC/themes/*.toml ~/.config/alacritty/themes/"
echo "     und in ~/.config/alacritty/alacritty.toml ganz oben ergänzen:"
echo '       import = ["~/.config/alacritty/theme.toml"]'
echo
echo "  4. Bar-Snippet aus waybar/ bzw. polybar/ in deine Bar-Config übernehmen."
