#!/usr/bin/env bash
# /usr/lib/anonymous-mode/common.sh
# Gemeinsame Funktionen für anonymous-mode (User-CLI) und anonymous-mode-net (root-Helfer).
# Wird per `. /usr/lib/anonymous-mode/common.sh` eingebunden, nicht ausgeführt.

HM_CONF="/etc/anonymous-mode/anonymous-mode.conf"

hm_load_config() {
    if [[ -f "$HM_CONF" ]]; then
        # shellcheck source=/etc/anonymous-mode/anonymous-mode.conf
        source "$HM_CONF"
    else
        echo "anonymous-mode: Konfigurationsdatei $HM_CONF fehlt" >&2
        exit 1
    fi

    : "${IFACE:=auto}"
    : "${TOR_SOCKS_PORT:=9050}"
    : "${TOR_TRANS_PORT:=9040}"
    : "${TOR_DNS_PORT:=5353}"
    : "${STATE_DIR:=/var/lib/anonymous-mode}"
    : "${RUN_DIR:=/run/anonymous-mode}"
    : "${BLOCK_INBOUND:=1}"

    if [[ "$IFACE" == "auto" ]]; then
        IFACE="$(ip route show default 2>/dev/null | awk '/default/ {print $5; exit}')"
    fi
}

hm_log() {
    printf '[anonymous-mode] %s\n' "$*" >&2
}

hm_die() {
    hm_log "FEHLER: $*"
    exit 1
}

# Schreibt den maschinenlesbaren Netzwerkstatus. Wird ausschließlich von
# anonymous-mode-net (als root) aufgerufen; die Datei ist absichtlich
# world-readable, damit die User-CLI ohne sudo den Status lesen kann.
hm_write_net_status() {
    local state="$1" mac="$2" tor_ok="$3"
    install -d -m 755 "$RUN_DIR"
    cat > "$RUN_DIR/status.json" <<EOF
{
  "state": "$state",
  "iface": "$IFACE",
  "mac": "$mac",
  "tor": $tor_ok
}
EOF
    chmod 644 "$RUN_DIR/status.json"
}

hm_read_net_status() {
    local f="${RUN_DIR:-/run/anonymous-mode}/status.json"
    if [[ -f "$f" ]]; then
        cat "$f"
    else
        printf '{"state":"off","iface":"","mac":"","tor":false}'
    fi
}

# Erkennt den Paketmanager der laufenden Distribution, um in
# Installations-/Fehlermeldungen den richtigen Installationsbefehl
# vorschlagen zu können (Arch/Debian/Ubuntu/Fedora/openSUSE, ...).
hm_detect_pkgmgr() {
    if command -v pacman &>/dev/null; then echo pacman
    elif command -v apt-get &>/dev/null; then echo apt
    elif command -v dnf &>/dev/null; then echo dnf
    elif command -v zypper &>/dev/null; then echo zypper
    else echo unknown
    fi
}

# Gibt einen distro-passenden Installationsbefehl für ein oder mehrere
# Pakete zurück (Paketnamen der jeweiligen Distro als Argumente, in der
# Reihenfolge pacman apt dnf zypper).
hm_install_hint() {
    local pkgs_pacman="$1" pkgs_apt="$2" pkgs_dnf="$3" pkgs_zypper="$4"
    case "$(hm_detect_pkgmgr)" in
        pacman) echo "sudo pacman -S $pkgs_pacman" ;;
        apt)    echo "sudo apt install $pkgs_apt" ;;
        dnf)    echo "sudo dnf install $pkgs_dnf" ;;
        zypper) echo "sudo zypper install $pkgs_zypper" ;;
        *)      echo "installiere über den Paketmanager deiner Distribution: $pkgs_pacman" ;;
    esac
}
