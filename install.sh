#!/usr/bin/env bash
# Installiert anonymous-mode auf einer Linux-Distribution
# (Arch, Debian/Ubuntu, Fedora, openSUSE, ...).
# Ausführen mit: sudo ./install.sh
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

[[ $EUID -eq 0 ]] || { echo "Bitte mit sudo ausführen: sudo ./install.sh" >&2; exit 1; }

. "$SRC/usr/lib/anonymous-mode/common.sh"

check_deps() {
    local missing=()
    for bin in ip macchanger iptables tor curl; do
        command -v "$bin" &>/dev/null || missing+=("$bin")
    done
    if (( ${#missing[@]} > 0 )); then
        echo "Hinweis: folgende benötigte Programme fehlen noch: ${missing[*]}"
        echo "Installiere sie z.B. mit:"
        echo "  $(hm_install_hint \
            'iptables macchanger tor curl iproute2' \
            'iptables macchanger tor curl iproute2' \
            'iptables macchanger tor curl iproute' \
            'iptables macchanger tor curl iproute2')"
        echo "(Auf nftables-basierten Distros wie Fedora stellt das Paket"
        echo " 'iptables' i.d.R. eine iptables-nft-Kompatibilitätsschicht bereit.)"
        echo
    fi
}
check_deps

install -d -m 755 /etc/anonymous-mode /usr/lib/anonymous-mode /usr/bin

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

echo
echo "Dateien installiert. Manuelle Schritte, die install.sh bewusst NICHT"
echo "automatisch macht (Sicherheit / persönliche Config):"
echo
echo "  1. sudoers einrichten (siehe etc/sudoers.d/anonymous-mode):"
echo "       sudo visudo -f /etc/sudoers.d/anonymous-mode"
echo "     Inhalt aus $SRC/etc/sudoers.d/anonymous-mode einfügen und ggf."
echo "     %wheel durch deinen Benutzernamen ersetzen."
echo
echo "  2. /etc/anonymous-mode/anonymous-mode.conf prüfen/anpassen (IFACE, ...)."
