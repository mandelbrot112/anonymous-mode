# anonymous-mode – Terminal-Toggle für MAC-Spoofing & isoliertes Tor-Routing

Schlankes Bash-Toolkit für einen "anonymous-mode"-Terminalbefehl:
MAC-Spoofing und transparentes Tor-Routing mit automatischem Leak-Schutz
(IPv6-Block, Inbound-Lockdown). Läuft auf Arch Linux, Debian/Ubuntu,
Fedora und openSUSE (siehe [Distributionen](#distributionen)).

## Architektur

- `anonymous-mode` (User-CLI, `/usr/bin/`) – Toggle und Status-Output.
  Läuft als normaler Nutzer.
- `anonymous-mode-net` (root-Helfer, `/usr/bin/`) – MAC-Spoofing,
  eigene Tor-Instanz, iptables-Transparent-Proxy. Wird ausschließlich über
  `sudo` mit genau zwei fest definierten Kommandos (`enable`/`disable`,
  keine Argumente) aus `anonymous-mode` heraus aufgerufen.
- `common.sh` – gemeinsame Config-/Status-/Distro-Erkennungsfunktionen.

Diese Trennung ist bewusst: Nur MAC-Spoofing und iptables brauchen root,
alles andere läuft als normaler Nutzer. Die sudoers-Regel gibt daher
**nur** die zwei exakten root-Kommandos frei, nichts Generisches.

Status wird über `/run/anonymous-mode/status.json` (root-geschrieben,
world-readable) transportiert, damit `anonymous-mode status` ihn ohne
eigene root-Rechte oder sudo-Prompts auslesen kann.

## Distributionen

Das Toolkit basiert auf POSIX-Bash und Standardwerkzeugen (`iproute2`,
`iptables`, `macchanger`, `tor`, `curl`) und ist nicht an Arch Linux
gebunden. `install.sh` erkennt beim Ausführen automatisch den
Paketmanager (`pacman`, `apt`, `dnf`, `zypper`) und schlägt den
passenden Installationsbefehl vor, falls Abhängigkeiten fehlen.

Getestet/unterstützt:

- **Arch Linux** – zusätzlich als eigenes Paket über `PKGBUILD` (siehe
  Installation A).
- **Debian / Ubuntu**
- **Fedora**
- **openSUSE**

Hinweis für nftables-basierte Distros (z.B. Fedora, neuere Debian/Ubuntu):
Das Paket `iptables` stellt dort in der Regel eine `iptables-nft`-
Kompatibilitätsschicht bereit, über die die von `anonymous-mode-net`
gesetzten Regeln normal funktionieren. Auf Systemen ganz ohne
`iptables`-Kompatibilität (reines `nft`) funktioniert das Skript aktuell
nicht.

## Benötigte Pakete

```bash
# Arch Linux
sudo pacman -S iptables macchanger tor curl iproute2

# Debian / Ubuntu
sudo apt install iptables macchanger tor curl iproute2

# Fedora
sudo dnf install iptables macchanger tor curl iproute

# openSUSE
sudo zypper install iptables macchanger tor curl iproute2
```

`tor` legt beim Installieren automatisch den Systembenutzer `tor` an, der
für den Transparent-Proxy gebraucht wird. Der System-`tor.service` muss
dafür **nicht** aktiviert sein – anonymous-mode startet eine eigene, isolierte
Tor-Instanz (`torrc.anonymousmode`), die nichts an einer evtl. vorhandenen
Tor-Browser-Installation ändert.

`install.sh` prüft diese Abhängigkeiten beim Ausführen ebenfalls und
weist mit dem passenden Befehl darauf hin, falls etwas fehlt.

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

### B) Ein-Zeiler ohne Paketverwaltung (jede Distribution)

```bash
curl -fsSL https://raw.githubusercontent.com/mandelbrot112/anonymous-mode/main/install-remote.sh | bash
```

Lädt das Repo per `git clone` in ein Temp-Verzeichnis und führt danach
`install.sh` mit `sudo` aus. Kein pacman-Tracking, dafür ohne
`makepkg`/Build-Schritt – funktioniert auf jeder Distribution mit `bash`
und `git`.

### C) Manuell aus einem bereits geklonten Repo

```bash
cd anonymous-mode
sudo ./install.sh
```

Bei A–C gilt: Konfigurationsdateien (`anonymous-mode.conf`) werden bei
einem Update nicht überschrieben (Paketweg: via pacmans `backup=()`
→ `.pacnew`; `install.sh`: expliziter Check). Nach der Installation
in jedem Fall manuell:

### 1. sudoers einrichten (für den passwortlosen CLI-Aufruf)

```bash
sudo visudo -f /etc/sudoers.d/anonymous-mode
```

Inhalt aus `etc/sudoers.d/anonymous-mode` (Paketweg A:
`/usr/share/doc/anonymous-mode/sudoers.d/anonymous-mode`) einfügen. Standardmäßig ist die
Gruppe `%wheel` freigegeben (Arch-Standard für Admin-Nutzer; auf
Debian/Ubuntu/Fedora ggf. `%sudo` bzw. `%wheel` je nach Distro-Standard) –
falls du einen anderen Benutzer/Gruppe willst, die Zeile entsprechend
anpassen, z.B.:

```
deinbenutzer ALL=(root) NOPASSWD: ANONYMOUSMODE_CMDS
```

`visudo` prüft die Syntax automatisch; die Datei braucht Rechte `0440`.

### 2. Konfiguration prüfen

`/etc/anonymous-mode/anonymous-mode.conf` öffnen und mindestens `IFACE`
(oder `"auto"` belassen) kontrollieren.

## Nutzung

```bash
anonymous-mode on       # aktivieren
anonymous-mode off      # deaktivieren
anonymous-mode toggle   # umschalten
anonymous-mode status   # aktuellen Status anzeigen
```

`anonymous-mode on` zeigt nach erfolgreicher Aktivierung automatisch den
aktuellen Status (Interface, gespoofte MAC) im selben Terminal an –
es öffnet sich kein zusätzliches Fenster.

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
   - **IPv6 wird komplett geblockt** (eigene `ANONYMOUSMODE_FILTER`-Chain in
     `ip6tables`): Diese Tor-Instanz routet nur IPv4-Ziele um, es gibt also
     keinen Tor-Gegenpart für v6-Verkehr. Statt ihn unbemerkt am Schutz
     vorbeizulassen, wird er blockiert – lieber kein IPv6-Internet als ein
     stiller Leak an der eigentlichen Anonymisierung vorbei.
   - **Eingehende Verbindungen werden blockiert** (eigene `ANONYMOUSMODE_INPUT`-
     Chain, IPv4 + IPv6, standardmäßig an, siehe `BLOCK_INBOUND` in
     `anonymous-mode.conf`): schützt in offenen/öffentlichen Netzen (Café,
     Hotel, Flughafen, ...) ohne Client-Isolation davor, dass andere Geräte
     im selben Netz direkt gegen offene lokale Ports verbinden (SMB, ein
     vergessener Dev-Server, Datei-/Druckerfreigabe, ...). Nur Loopback und
     Antworten auf eigene ausgehende Verbindungen (ESTABLISHED/RELATED)
     bleiben erlaubt.
   - Abschließende Verifikation über `check.torproject.org/api/ip`.
   - **Schlägt irgendein Schritt fehl, wird automatisch zurückgerollt**
     (alle iptables/ip6tables-Regeln entfernt, Tor gestoppt, MAC
     zurückgesetzt) und mit Fehlermeldung abgebrochen – das System bleibt
     nie in einem halb konfigurierten Zustand hängen.
2. `anonymous-mode` zeigt den neuen Status (Interface, MAC) im Terminal an.

Beim Deaktivieren: alle iptables-/ip6tables-Regeln entfernen, Tor-Instanz
stoppen, `macchanger -p` (permanenter Hardware-MAC-Reset).

## Sicherheit in öffentlichen Netzen (WLAN, Hotel, Flughafen, ...)

Aktiv abgedeckt:

- **MAC-Spoofing** – verhindert Tracking über mehrere Besuche/Sessions am
  selben Access Point anhand der Hardware-Adresse.
- **IPv6-Block** und **TCP/DNS-Transparent-Proxy zu Tor** – kein Verkehr
  verlässt die Maschine unanonymisiert; was nicht über Tor läuft, wird
  geblockt statt geleakt (gilt auch für UDP jenseits von DNS, z.B.
  QUIC/HTTP3 oder WebRTC – Tor kann beliebiges UDP nicht transportieren,
  entsprechende Verbindungen schlagen fehl statt zu leaken).
- **Inbound-Lockdown** – kein anderes Gerät im selben (oft nicht
  isolierten) öffentlichen Subnetz kann initiativ zu dir verbinden.
- **mDNS/LLMNR/SSDP** (Multicast-Discovery, würde sonst Hostname/Geräte an
  alle im selben Subnetz broadcasten) landet mangels passender ACCEPT-Regel
  automatisch in der REJECT-Fallback-Regel der Filter-Chain – kein
  zusätzlicher Code nötig, da fail-closed by design.

Bewusst **nicht** automatisiert (zu system-/setup-spezifisch, um es
gefahrlos automatisch zu ändern – manuell prüfen, falls relevant):

- **DHCP-Hostname-Leak:** Viele DHCP-Clients senden den echten Hostnamen
  (Option 12) an den Router des Cafés/Hotels, unabhängig vom MAC-Spoofing.
  Bei NetworkManager z.B. `dhcp-send-hostname=false` in der Connection
  oder ein neutraler `hostname` setzen.
- **Lokale Discovery-/Freigabedienste:** `avahi-daemon`, `cups-browsed`,
  Samba o.ä. laufen ggf. weiter und könnten auf Anfragen von anderen
  Geräten im Netz antworten, auch wenn sie selbst nichts broadcasten.
  Bei Bedarf für die Dauer von anonymous-mode manuell stoppen.

## Hinweise

- **WLAN:** MAC-Wechsel an einem verbundenen WLAN-Interface erzwingt einen
  Reconnect (kurzer Verbindungsabbruch ist normal).
- **Andere Firewall-Tools:** Falls du zusätzlich `ufw`/`firewalld`
  einsetzt, prüfe, ob deren Regeln mit den `OUTPUT`-/`INPUT`-Chains
  kollidieren. Das Skript legt nur eigene, klar benannte Chains an und
  räumt sie beim Deaktivieren wieder vollständig weg.
- Das Setup routet ausschließlich den **eigenen** Traffic dieser Maschine
  über Tor (persönliche Anonymisierung/Testing) – es richtet keinen
  Tor-Exit-Relay ein und betrifft keine anderen Systeme.

## Changelog

- **1.1.0** – Theme-Switch (GTK/Terminal) und das automatisch aufpoppende
  Dashboard-Terminal entfernt (`anonymous-mode on` zeigt den Status
  stattdessen direkt im aufrufenden Terminal); `install.sh` erkennt jetzt
  den Paketmanager der Distribution und unterstützt neben Arch Linux auch
  Debian/Ubuntu, Fedora und openSUSE.
