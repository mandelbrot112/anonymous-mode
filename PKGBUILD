# Maintainer: mandelbrot112
pkgname=anonymous-mode
pkgver=1.0.0
pkgrel=1
pkgdesc="Waybar/Polybar-Toggle für MAC-Spoofing, isoliertes Tor-Routing und Theme-Switch auf Arch Linux"
arch=('any')
url="https://github.com/mandelbrot112/anonymous-mode"
license=('MIT')
depends=('bash' 'iptables' 'macchanger' 'tor' 'curl')
optdepends=(
    'alacritty: Terminal-Emulator für das Anonymous-Mode-Dashboard (Standard)'
    'kitty: alternativer Terminal-Emulator'
    'figlet: hübschere Dashboard-Banner'
    'cmatrix: Matrix-Rain-Intro im Dashboard'
)
backup=('etc/anonymous-mode/anonymous-mode.conf')
install=anonymous-mode.install
source=()
sha256sums=()

package() {
    cd "$startdir"

    install -Dm644 etc/anonymous-mode/anonymous-mode.conf "$pkgdir/etc/anonymous-mode/anonymous-mode.conf"
    install -Dm644 etc/anonymous-mode/torrc.anonymousmode  "$pkgdir/etc/anonymous-mode/torrc.anonymousmode"

    install -Dm644 usr/lib/anonymous-mode/common.sh      "$pkgdir/usr/lib/anonymous-mode/common.sh"
    install -Dm755 usr/bin/anonymous-mode                "$pkgdir/usr/bin/anonymous-mode"
    install -Dm755 usr/bin/anonymous-mode-net            "$pkgdir/usr/bin/anonymous-mode-net"
    install -Dm755 usr/share/anonymous-mode/dashboard.sh "$pkgdir/usr/share/anonymous-mode/dashboard.sh"

    install -Dm644 themes/anonymous.toml "$pkgdir/usr/share/anonymous-mode/themes/anonymous.toml"
    install -Dm644 themes/normal.toml "$pkgdir/usr/share/anonymous-mode/themes/normal.toml"

    # Sudoers-Regel bewusst NICHT direkt nach /etc/sudoers.d installieren
    # (passwortloser root-Zugriff sollte nie stillschweigend durch ein
    # Paket-Update aktiviert werden) -- landet als Vorlage in der Doku,
    # siehe anonymous-mode.install / README für den manuellen visudo-Schritt.
    install -Dm644 etc/sudoers.d/anonymous-mode "$pkgdir/usr/share/doc/anonymous-mode/sudoers.d/anonymous-mode"

    install -Dm644 waybar/config-snippet.jsonc  "$pkgdir/usr/share/doc/anonymous-mode/waybar/config-snippet.jsonc"
    install -Dm644 waybar/style-snippet.css     "$pkgdir/usr/share/doc/anonymous-mode/waybar/style-snippet.css"
    install -Dm644 polybar/module-snippet.ini   "$pkgdir/usr/share/doc/anonymous-mode/polybar/module-snippet.ini"
    install -Dm644 README.md                    "$pkgdir/usr/share/doc/anonymous-mode/README.md"
}
