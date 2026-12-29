## Schnellstart: Frisch aufgesetzter Rechner (Must-Haves vs. Nice-to-Haves)

Wer einen Mac, Linux-PC oder Windows-Rechner komplett neu aufgesetzt hat, braucht für **MKIT-DomQuery** kaum Vorarbeit:

| Plattform | Must-Haves (Sofort-Start) | Nice-to-Haves (Komfort & PDF/IDN-Extras) |
| :--- | :--- | :--- |
| **macOS** | Keine Zusatzinstallation nötig (`zsh`, `curl`, `openssl` sind vorinstalliert) | Homebrew oder MacPorts: `brew install whois jq libidn2 qrencode pngquant` (bzw. `sudo port install whois jq libidn2 qrencode pngquant`) + Chrome/Edge (für PDF-Export) |
| **ChromeOS / ChromeOS Flex (Crostini)** | Linux-Entwicklungsumgebung aktivieren + `sudo apt install -y curl dnsutils openssl` | `sudo apt install -y whois jq idn2 qrencode python3` |
| **Linux (Ubuntu/Debian/Mint)** | `sudo apt update && sudo apt install -y curl dnsutils openssl` | `sudo apt install -y whois jq idn2 qrencode pngquant python3 chromium` |
| **Windows 10 / 11** | Keine Zusatzinstallation nötig (PowerShell 5.1/7+ & `curl.exe` integriert) | Windows Terminal (`winget install Microsoft.WindowsTerminal`), PowerShell 7, Edge/Chrome, `qrencode` (optional für `domq-qr`) |

![Plattform-Matrix: 4 Plattform-Welten (macOS, Linux/ChromeOS/Raspberry Pi, Windows 10/11 & iPadOS)](./assets/platforms-matrix.svg)

# 📋 Systemvoraussetzungen – MKIT-DomQuery (Alle Plattformen)

Diese Checkliste beschreibt alle Voraussetzungen für den regulären Betrieb von **MKIT-DomQuery** (inklusive `domq-expose` und `domq-bdio, domq-card` – Marken-Entwurf / Brand Draft) auf **macOS**, **Linux/Unix** und **Windows**.

## 1. Gemeinsame Basis (alle Betriebssysteme)
- [ ] **Internetverbindung** für Live-RDAP-, DNS-, WHOIS-, TLS- und Marktplatz-Abfragen (Ports `43`, `53`, `80`, `443`).
- [ ] **Python 3.9+** (`python3`) für Exposé-Generator, Matrix-Bewertung, Marken-Entwurf (`domq-bdio`), QR-Code- und SVG-Engine (keine externen `pip`-Pakete nötig).
- [ ] **Optional für PDF-Rendering (`domq-expose`, `domq-export`):** Eine installierte Chromium-basierte Browser-Engine (`Google Chrome`, `Microsoft Edge` oder `Chromium`) für den automatischen Headless-PDF-Export.

## 2. macOS (Intel x86_64 & Apple Silicon arm64)
- [ ] **macOS 12 Monterey oder neuer** (getestet unter macOS Sonoma / Sequoia / Tahoe).
- [ ] **Zsh** (`/bin/zsh`, Standard-Shell unter macOS) oder **Bash 4+**.
- [ ] **Standard-CLI-Werkzeuge:** `curl`, `dig` / `host`, `whois`, `openssl` (in macOS / Xcode Command Line Tools enthalten).
- [ ] **Optionaler Paketmanager:** [Homebrew](https://brew.sh) oder [MacPorts](https://macports.org).

## 3. Linux / Unix (Debian, Ubuntu, Fedora, Arch, Alpine)
- [ ] **Bash 4+** oder **Zsh 5+**.
- [ ] **Netzwerk-Pakete:** `curl`, `dnsutils` / `bind-tools` (`dig`), `whois`, `openssl`, `python3`.
- [ ] **Optional für Zwischenablage & PDF:** `xclip` oder `wl-clipboard`, sowie `chromium` / `google-chrome`.

## 4. Windows (Windows 10 / 11)
- [ ] **PowerShell 5.1** (vorinstalliert) oder **PowerShell 7+** (`pwsh`).
- [ ] **Python 3.9+** im `PATH` (optional für erweiterte Exposé- und Entwurfs-Funktionen).
- [ ] **Microsoft Edge** oder **Google Chrome** (vorinstalliert für den automatischen PDF-Export).

## 5. Entwicklungsrechner & Portfolio-Asset-Pipeline (MKIT-Sitegen)
- [ ] **`pngquant` (Lossy PNG-Kompressor mit vollem Alpha-Kanal):** Komprimiert `-land.png`, `-port.png`, `-dom.png`, `-quad.png`, `-butt.png`, `-card.png` und `-icon.png` automatisch um 60–80 % (macOS: `brew install pngquant` / `sudo port install pngquant` · Linux: `sudo apt install -y pngquant` · Windows: Binary von [pngquant.org](https://pngquant.org/) im `PATH`).

## 📱 iPadOS (iPad Pro M1/M4 & iPad)
* **iSH Shell (Alpine Linux Userland):** `apk add --no-cache bash curl ca-certificates python3 whois openssl git unzip`, anschließend reguläre Linux-Installation über `install.sh` (`~/.bashrc`).
* **UTM (ARM64 VM auf M1/M4):** Debian/Ubuntu ARM64 mit voller Hypervisor-Geschwindigkeit.
* **Blink Shell / a-Shell:** Ideal für Mosh/SSH-Zugriff auf den Haupt-Mac.
