# Anonymous Mode – Toggle für Arch Linux

Modulares Bash-Toolkit für einen "Anonymous Mode"-Button in Waybar/Polybar:
MAC-Spoofing, transparentes Tor-Routing, Theme-Switch und ein
Dashboard-Terminal.

## Architektur

- `anonymous-mode` (User-CLI, `/usr/bin/`) – Toggle, Bar-Status-Output,
  Theme-Switch, öffnet das Dashboard-Terminal. Läuft als normaler Nutzer.
- `anonymous-mode-net` (root-Helfer, `/usr/bin/`) – MAC-Spoofing,
  eigene Tor-Instanz, iptables-Transparent-Proxy. Wird ausschließlich über
  `sudo` mit genau zwei fest definierten Kommandos (`enable`/`disable`,
  keine Argumente) aus `anonymous-mode` heraus aufgerufen.
- `common.sh` – gemeinsame Config-/Status-Funktionen.
- `dashboard.sh` – läuft im neu geöffneten Terminal, zeigt MAC/Tor-Status/IP.

Diese Trennung ist bewusst: GTK-/Terminal-Theme muss in der Session des
Nutzers laufen (root-`gsettings` hätte keine Wirkung), während
MAC-Spoofing und iptables root brauchen. Die sudoers-Regel gibt daher
**nur** die zwei exakten root-Kommandos frei, nichts Generisches.

Status wird über `/run/anonymous-mode/status.json` (root-geschrieben,
world-readable) transportiert, damit die Bar den Status alle paar Sekunden
abfragen kann, ohne selbst root-Rechte oder sudo-Prompts auszulösen.

## Benötigte Pakete (Arch Linux)

```bash
sudo pacman -S iptables macchanger tor curl alacritty
# optional, für hübschere Dashboard-Banner:
sudo pacman -S figlet
# optional, für den Matrix-Rain-Intro im Dashboard:
sudo pacman -S cmatrix
# falls du Kitty statt Alacritty nutzt:
sudo pacman -S kitty
```

`tor` legt beim Installieren automatisch den Systembenutzer `tor` an, der
für den Transparent-Proxy gebraucht wird. Der System-`tor.service` muss
dafür **nicht** aktiviert sein – Anonymous Mode startet eine eigene, isolierte
Tor-Instanz (`torrc.anonymousmode`), die nichts an einer evtl. vorhandenen
Tor-Browser-Installation ändert.

## Installation

Drei Wege, je nachdem was du willst:

### A) Als Paket (empfohlen für Arch – `pacman -R` deinstalliert sauber wieder)

```bash
git clone https://github.com/mandelbrot112/anonymous-mode.git
cd anonymous-mode
makepkg -si
```

Baut ein lokales Paket aus dem `PKGBUILD` und installiert es über
`pacman` – Dateien landen unter pacmans Kontrolle, `anonymous-mode -Qi`
zeigt Version/Dateiliste, `pacman -R anonymous-mode` entfernt alles wieder.

### B) Ein-Zeiler ohne Paketverwaltung

```bash
curl -fsSL https://raw.githubusercontent.com/mandelbrot112/anonymous-mode/main/install-remote.sh | bash
```

Lädt das Repo per `git clone` in ein Temp-Verzeichnis und führt danach
`install.sh` mit `sudo` aus. Kein pacman-Tracking, dafür ohne
`makepkg`/Build-Schritt.

### C) Manuell aus einem bereits geklonten Repo

```bash
cd anonymous-mode
sudo ./install.sh
```

Bei A–C gilt: Konfigurationsdateien (`anonymous-mode.conf`) werden bei
einem Update nicht überschrieben (Paketweg: via pacmans `backup=()`
→ `.pacnew`; `install.sh`: expliziter Check). Nach der Installation
in jedem Fall manuell:

### 1. sudoers einrichten (für den passwortlosen Button-Klick)

```bash
sudo visudo -f /etc/sudoers.d/anonymous-mode
```

Inhalt aus `etc/sudoers.d/anonymous-mode` (Paketweg A:
`/usr/share/doc/anonymous-mode/sudoers.d/anonymous-mode`) einfügen. Standardmäßig ist die
Gruppe `%wheel` freigegeben (Arch-Standard für Admin-Nutzer) – falls du
einen anderen Benutzer/Gruppe willst, die Zeile entsprechend anpassen,
z.B.:

```
deinbenutzer ALL=(root) NOPASSWD: ANONYMOUSMODE_CMDS
```

`visudo` prüft die Syntax automatisch; die Datei braucht Rechte `0440`.

### 2. Konfiguration prüfen

`/etc/anonymous-mode/anonymous-mode.conf` öffnen und mindestens `IFACE`
(oder `"auto"` belassen) und `TERMINAL` (`alacritty`/`kitty`) kontrollieren.

### 3. Terminal-Theme einrichten (Alacritty-Beispiel)

```bash
mkdir -p ~/.config/alacritty/themes
cp themes/*.toml ~/.config/alacritty/themes/
```

**Wichtig:** `themes/normal.toml` ist ein Platzhalter – trage dort dein
aktuelles `[colors]`-Schema ein (z.B. aus deiner bisherigen
`alacritty.toml` kopieren), bevor du Anonymous Mode zum ersten Mal
deaktivierst.

In `~/.config/alacritty/alacritty.toml` ganz oben ergänzen:

```toml
import = ["~/.config/alacritty/theme.toml"]
```

`anonymous-mode` kopiert dann bei jedem Toggle `themes/anonymous.toml` bzw.
`themes/normal.toml` nach `theme.toml` – Alacritty lädt das dank
`live_config_reload` automatisch neu, auch in bereits offenen Fenstern.

Für Kitty: analoges Vorgehen über `~/.config/kitty/themes/{anonymous,normal}.conf`
und aktiviertes Remote-Control (`allow_remote_control yes` in `kitty.conf`).

### 4. Bar-Button einrichten

**Waybar** – Snippet aus `waybar/config-snippet.jsonc` in
`~/.config/waybar/config` unter `modules-right` (o.ä.) einhängen, Styles
aus `waybar/style-snippet.css` übernehmen, Waybar neu laden.

**Polybar** – Snippet aus `polybar/module-snippet.ini` in deine
`config.ini` übernehmen und das Modul in `modules-right` eintragen.

## Nutzung

```bash
anonymous-mode on       # aktivieren
anonymous-mode off      # deaktivieren
anonymous-mode toggle   # das, was der Bar-Button aufruft
anonymous-mode status waybar   # JSON für Waybar
anonymous-mode status polybar  # Pango-formatierter Text für Polybar
```

## Was beim Aktivieren passiert

1. `anonymous-mode-net enable` (via sudo, passwortlos dank sudoers-Regel):
   - Interface down → `macchanger -r` → Interface up (+ `nmcli` Reconnect
     falls NetworkManager läuft).
   - Startet eine eigene Tor-Instanz (`torrc.anonymousmode`), wartet bis der
     Bootstrap über den SOCKS-Port verifiziert ist.
   - Erst danach werden die iptables-Regeln gesetzt (eigene Chains
     `ANONYMOUSMODE` / `ANONYMOUSMODE_FILTER`, keine bestehenden Regeln werden
     überschrieben), die TCP/DNS-Traffic transparent zu Tor umleiten und
     alles andere blocken (Leak-Schutz).
   - Abschließende Verifikation über `check.torproject.org/api/ip`.
   - **Schlägt irgendein Schritt fehl, wird automatisch zurückgerollt**
     (iptables entfernt, Tor gestoppt, MAC zurückgesetzt) und mit
     Fehlermeldung abgebrochen – das System bleibt nie in einem halb
     konfigurierten Zustand hängen.
2. GTK-Theme + Terminal-Farbschema wechseln.
3. Neues Terminal-Fenster mit Dashboard (MAC, Tor-Exit-IP) öffnen.

Beim Deaktivieren: iptables-Regeln entfernen, Tor-Instanz stoppen,
`macchanger -p` (permanenter Hardware-MAC-Reset), Theme zurückstellen.

## Hinweise

- **WLAN:** MAC-Wechsel an einem verbundenen WLAN-Interface erzwingt einen
  Reconnect (kurzer Verbindungsabbruch ist normal).
- **Andere Firewall-Tools:** Falls du zusätzlich `ufw`/`firewalld`
  einsetzt, prüfe, ob deren Regeln mit der `OUTPUT`-Chain kollidieren.
  Das Skript legt nur eigene, klar benannte Chains an und räumt sie beim
  Deaktivieren wieder vollständig weg.
- Das Setup routet ausschließlich den **eigenen** Traffic dieser Maschine
  über Tor (persönliche Anonymisierung/Testing) – es richtet keinen
  Tor-Exit-Relay ein und betrifft keine anderen Systeme.
