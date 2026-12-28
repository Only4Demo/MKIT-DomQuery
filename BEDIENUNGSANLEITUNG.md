# 📘 Bedienungsanleitung – Anwendung, Entwicklung & Sicherung

Diese kompakte Bedienungsanleitung fasst die tägliche Nutzung, den technischen Aufbau für eigene Anpassungen sowie die Sicherungs- und Update-Mechanismen von **MKIT-DomQuery** zusammen.

---

## 1. Anwendung (Installation, Alltag & Offline-Nutzung)

### Installation & Start
* **macOS (Homebrew):** `brew tap Only4Demo/mkit-domquery && brew install mkit-domquery && domquery-setup`
* **macOS / Linux (Skript):** Repository klonen und `bash install.sh` ausführen (lädt automatisch in `~/.zshrc` bzw. `~/.bashrc`).
* **Windows (PowerShell 5.1 / 7+):** `install.ps1` ausführen (richtet das Modul unter `%USERPROFILE%\.domquery\` ein).

### Schnelleinstieg im Alltag
* **Interaktives Menü:** `domq-ui` startet das kategorisierte 2-Ebenen-Terminal-Menü (ohne Auswendiglernen von Befehlen).
* **Tab-Completion & Hilfe:** `domq-` + `Tab` zeigt alle 42 Befehle gruppiert an; jeder Befehl besitzt eine kompakte Hilfebox (`domq-<befehl> --help`).
* **All-in-One-Check:** `domq-check wunschname --full` prüft DACH-Domains, Preise, DNS, Marken-/Handelsregister-Links, Social-Handles und Typosquatting in einem Durchlauf.
* **Offline- & Cache-Modus:** Mit `--cache` werden RDAP-Antworten 15 Minuten lokal zwischengespeichert; Generatoren (`domq-gen`, `domq-combo`, `domq-th`, `domq-typo`) und Demo-Modi (`--demo`) arbeiten komplett ohne Internetverbindung.
* **Barrierefreiheit (A11y):** Unterstützt den [`NO_COLOR`](https://no-color.org)-Standard (`NO_COLOR=1`) für farbfreie Screenreader-Ausgaben sowie vollständige Tastatur-Navigation im Web-Showcase (`↑` / `↓`).

---

## 2. Entwicklung & Qualitätssicherung

### Single-Source-Architektur
* **Unix-Hauptquelle:** `domquery.zsh` bildet die alleinige Quelle für macOS (Zsh & Apple-Bash 3.2) und Linux (Bash).
* **Build-Pipeline (`python3 build.py`):** Erzeugt automatisch `domquery.bash` und `domquery_linux.bash`, prüft die Shell-Syntax (`zsh -n`, `bash -n`), verifiziert die Parität zwischen Unix und Windows (`domquery.ps1`) und aktualisiert `SHA256SUMS`.
* **Automatisierte Tests:** `domq-test --compact` führt 50 Struktur- und Funktionsprüfungen aus; mit `domq-test --live` lassen sich echte Netzwerkabfragen verifizieren.

---

## 3. Sicherung, Updates & Rollback

### Eigene Daten sichern (`~/_/DomQuery/`)
* Alle persönlichen Daten (Merkliste `favorites.txt`, Prüfverlauf `history.csv`, HTML-/PDF-Exposés und Visitenkarten-Entwürfe) liegen gebündelt im Benutzerordner `~/_/DomQuery/` (Windows: `%USERPROFILE%\_\DomQuery\`) und bleiben auch bei Updates oder einer Deinstallation (`domq-uninstall`) erhalten.

### Updates & Versions-Rollback
* **Aktualisieren (`domq-update`):** Lädt neue Stände vom konfigurierten Quellpfad oder direkt von GitHub und prüft vor der Aktivierung alle kryptografischen Prüfsummen (`SHA256SUMS`).
* **Zurücksetzen (`domq-rollback`):** Listet verfügbare Release-Tags auf und ermöglicht bei Bedarf das gezielte Zurückwechseln auf eine frühere Version (z. B. `domq-rollback v4.48.1`).
