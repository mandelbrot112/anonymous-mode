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

# Fortschritts-Ticker während enable/disable läuft (siehe anonymous-mode-net).
# Wird world-readable geschrieben, damit die User-CLI ihn ohne sudo lesen und
# in den Ladebalken der Bar übersetzen kann.
hm_write_progress() {
    local percent="$1" label="$2"
    install -d -m 755 "$RUN_DIR"
    cat > "$RUN_DIR/progress.json" <<EOF
{
  "percent": $percent,
  "label": "$label"
}
EOF
    chmod 644 "$RUN_DIR/progress.json"
}

hm_read_progress() {
    local f="${RUN_DIR:-/run/anonymous-mode}/progress.json"
    if [[ -f "$f" ]]; then
        cat "$f"
    else
        printf '{"percent":0,"label":""}'
    fi
}

# Sofort-Refresh für Waybar (signal 8, siehe waybar/config-snippet.jsonc).
# Wird sowohl von der User-CLI als auch (als root) vom Netzwerk-Helfer
# aufgerufen, damit der Ladebalken bei jedem Fortschrittsschritt sofort
# neu gezeichnet wird statt auf "interval" zu warten.
hm_notify_bar() {
    command -v pkill &>/dev/null && pkill -RTMIN+8 waybar 2>/dev/null || true
}
