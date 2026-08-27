# Maintainer: mandelbrot112
pkgname=hacker-mode
pkgver=1.0.0
pkgrel=1
pkgdesc="Waybar/Polybar-Toggle für MAC-Spoofing, isoliertes Tor-Routing und Theme-Switch auf Arch Linux"
arch=('any')
url="https://github.com/mandelbrot112/hacker-mode"
license=('MIT')
depends=('bash' 'iptables' 'macchanger' 'tor' 'curl')
optdepends=(
    'alacritty: Terminal-Emulator für das Hacking-Dashboard (Standard)'
    'kitty: alternativer Terminal-Emulator'
    'figlet: hübschere Dashboard-Banner'
    'cmatrix: Matrix-Rain-Intro im Dashboard'
)
backup=('etc/hacker-mode/hacker-mode.conf')
install=hacker-mode.install
source=()
sha256sums=()

package() {
    cd "$startdir"

    install -Dm644 etc/hacker-mode/hacker-mode.conf "$pkgdir/etc/hacker-mode/hacker-mode.conf"
    install -Dm644 etc/hacker-mode/torrc.hackermode  "$pkgdir/etc/hacker-mode/torrc.hackermode"

    install -Dm644 usr/lib/hacker-mode/common.sh      "$pkgdir/usr/lib/hacker-mode/common.sh"
    install -Dm755 usr/bin/hacker-mode                "$pkgdir/usr/bin/hacker-mode"
    install -Dm755 usr/bin/hacker-mode-net            "$pkgdir/usr/bin/hacker-mode-net"
    install -Dm755 usr/share/hacker-mode/dashboard.sh "$pkgdir/usr/share/hacker-mode/dashboard.sh"

    install -Dm644 themes/hacker.toml "$pkgdir/usr/share/hacker-mode/themes/hacker.toml"
    install -Dm644 themes/normal.toml "$pkgdir/usr/share/hacker-mode/themes/normal.toml"

    # Sudoers-Regel bewusst NICHT direkt nach /etc/sudoers.d installieren
    # (passwortloser root-Zugriff sollte nie stillschweigend durch ein
    # Paket-Update aktiviert werden) -- landet als Vorlage in der Doku,
    # siehe hacker-mode.install / README für den manuellen visudo-Schritt.
    install -Dm644 etc/sudoers.d/hacker-mode "$pkgdir/usr/share/doc/hacker-mode/sudoers.d/hacker-mode"

    install -Dm644 waybar/config-snippet.jsonc  "$pkgdir/usr/share/doc/hacker-mode/waybar/config-snippet.jsonc"
    install -Dm644 waybar/style-snippet.css     "$pkgdir/usr/share/doc/hacker-mode/waybar/style-snippet.css"
    install -Dm644 polybar/module-snippet.ini   "$pkgdir/usr/share/doc/hacker-mode/polybar/module-snippet.ini"
    install -Dm644 README.md                    "$pkgdir/usr/share/doc/hacker-mode/README.md"
}
