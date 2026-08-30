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
    : "${TERMINAL:=alacritty}"
    : "${STATE_DIR:=/var/lib/anonymous-mode}"
    : "${RUN_DIR:=/run/anonymous-mode}"
    : "${GTK_THEME_ANONYMOUS:=Adwaita-dark}"
    : "${GTK_THEME_NORMAL:=Adwaita}"
    : "${ALACRITTY_CFG_DIR:=$HOME/.config/alacritty}"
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
