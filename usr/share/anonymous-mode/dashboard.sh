#!/usr/bin/env bash
# /usr/share/anonymous-mode/dashboard.sh
#
# Wird in einem neuen Terminal-Fenster gestartet, sobald anonymous-mode
# aktiviert wird. Zeigt ein kompaktes Dashboard und übergibt danach an
# eine interaktive Shell.

. /usr/lib/anonymous-mode/common.sh
hm_load_config

clear
if command -v cmatrix &>/dev/null; then
    timeout 4 cmatrix -s || true
fi

clear
if command -v figlet &>/dev/null; then
    figlet -f slant "ANONYMOUS MODE" 2>/dev/null
else
    echo "==================="
    echo "   ANONYMOUS MODE"
    echo "==================="
fi

mac="$(cat /sys/class/net/"$IFACE"/address 2>/dev/null || echo "unbekannt")"

echo
echo "Interface     : $IFACE"
echo "MAC (gespooft): $mac"

echo -n "Tor-Status    : "
tor_json="$(curl --max-time 8 -s https://check.torproject.org/api/ip 2>/dev/null || true)"
if grep -q '"IsTor":true' <<<"$tor_json"; then
    exit_ip="$(grep -oP '"IP":"\K[^"]*' <<<"$tor_json")"
    echo "aktiv (Exit-IP: $exit_ip)"
else
    echo "NICHT bestätigt -- bitte Konfiguration prüfen!"
fi

echo
echo "Drücke eine beliebige Taste, um in die Shell zu wechseln..."
read -n 1 -s -r

clear
exec "${SHELL:-/bin/bash}"
