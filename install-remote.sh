#!/usr/bin/env bash
# Lädt Hacker Mode frisch von GitHub und installiert es direkt (ohne Paketverwaltung).
#
# Nutzung:
#   curl -fsSL https://raw.githubusercontent.com/mandelbrot112/hacker-mode/main/install-remote.sh | bash
#
# Für Arch-Nutzer, die pacman-Tracking wollen (Deinstallation, Updates,
# .pacnew-Handling), ist der PKGBUILD-Weg vorzuziehen:
#   git clone https://github.com/mandelbrot112/hacker-mode.git
#   cd hacker-mode && makepkg -si
set -euo pipefail

REPO_URL="https://github.com/mandelbrot112/hacker-mode.git"

command -v git >/dev/null 2>&1 || { echo "git wird benötigt (sudo pacman -S git)." >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "==> Klone $REPO_URL ..."
git clone --depth 1 "$REPO_URL" "$TMP/hacker-mode" >/dev/null

echo "==> Installiere (benötigt sudo) ..."
exec sudo "$TMP/hacker-mode/install.sh"
