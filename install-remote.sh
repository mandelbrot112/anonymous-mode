#!/usr/bin/env bash
# Lädt anonymous-mode frisch von GitHub und installiert es direkt (ohne Paketverwaltung).
#
# Nutzung:
#   curl -fsSL https://raw.githubusercontent.com/mandelbrot112/anonymous-mode/main/install-remote.sh | bash
#
# Für Arch-Nutzer, die pacman-Tracking wollen (Deinstallation, Updates,
# .pacnew-Handling), ist der PKGBUILD-Weg vorzuziehen:
#   git clone https://github.com/mandelbrot112/anonymous-mode.git
#   cd anonymous-mode && makepkg -si
set -euo pipefail

REPO_URL="https://github.com/mandelbrot112/anonymous-mode.git"

command -v git >/dev/null 2>&1 || { echo "git wird benötigt (sudo pacman -S git)." >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "==> Klone $REPO_URL ..."
git clone --depth 1 "$REPO_URL" "$TMP/anonymous-mode" >/dev/null

echo "==> Installiere (benötigt sudo) ..."
exec sudo "$TMP/anonymous-mode/install.sh"
