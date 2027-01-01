# 📘 Bedienungsanleitung – MKIT-DomQuery (Anwenderhandbuch)

Diese Anleitung beschreibt Installation, tägliche Nutzung, Offline-Funktionen, Barrierefreiheit sowie Updates und Datensicherung für Anwender auf **macOS**, **Linux** und **Windows**.


![MKIT-DomQuery Anwender-Ablauf und Datenfluss (AI GENERATED)](./assets/user-workflow.svg)

---

## 1. Installation & Erster Start
* **macOS (Homebrew):** `brew tap Only4Demo/mkit-domquery && brew install mkit-domquery && domquery-setup`
* **macOS / Linux (Skript):** Repository klonen und `bash install.sh` ausführen (bindet das Toolkit automatisch in `~/.zshrc` bzw. `~/.bashrc` ein).
* **Windows (PowerShell 5.1 / 7+):** `install.ps1` ausführen (richtet das Modul unter `%USERPROFILE%\.domquery\` ein).

---

## 2. Tägliche Bedienung & Schnelleinstieg
* **Interaktives Terminal-Menü (`domq-ui`):** Startet eine übersichtliche 2-Ebenen-Auswahl für alle 44 Befehle und 9 fertige Kombi-Workflows – ideal ohne Auswendiglernen von Parametern.
* **Tab-Completion & Hilfebox:** `domq-` + `Tab` zeigt alle Befehle nach Kategorien sortiert an; jeder Befehl erklärt sich selbst über `domq-<befehl> --help` (Windows: `-Help`).
* **All-in-One-Vorabcheck:** `domq-check wunschname --full` prüft DACH-Domains, Richtpreise, DNS, Marken-/Handelsregister-Links, Social-Media-Handles und Typosquatting in einem Durchlauf.
* **Pitch-Exposé & Visitenkarte:** `domq-expose wunschname.de` erzeugt ein HTML- & PDF-Exposé inkl. 3D-Markenbühne; `domq-card wunschname.de --vcard` erstellt druckfertige 85×55-mm-Visitenkarten mit QR-Code.

---

## 3. Offline-Modus, Cache & Barrierefreiheit (A11y)
* **15-Minuten-RDAP-Cache (`--cache`):** Beschleunigt wiederholte Prüfungen und schont Registry-Limits; `--cache-clear` leert den Cache sofort.
* **Offline-Werkzeuge:** Namens- & Wortgeneratoren (`domq-gen`, `domq-combo`, `domq-th`, `domq-typo`), Auswertungen (`domq-history`, `domq-stats`) sowie Demo-Ansichten (`--demo`) arbeiten komplett ohne Internetverbindung.
* **Barrierefreiheit & Inklusion:** Unterstützt den [`NO_COLOR`](https://no-color.org)-Standard (`NO_COLOR=1`) für farbfreie Screenreader-Ausgaben sowie vollständige Tastatur-Navigation (`↑` / `↓`) im Web-Showcase.

---

## 4. Eigene Daten sichern, Updates & Rollback
* **Speicherort persönlicher Daten (`~/_/DomQuery/`):** Merkliste (`favorites.txt`), Prüfverlauf (`history.csv`), Exporte und Exposés liegen gebündelt im Benutzerordner `~/_/DomQuery/` (Windows: `%USERPROFILE%\_\DomQuery\`) und bleiben bei Updates oder einer Deinstallation (`domq-uninstall`) erhalten.
* **Updates (`domq-update`):** Lädt neue Releases automatisch und verifiziert alle Dateien vorab über kryptografische Prüfsummen (`SHA256SUMS`).
* **Versions-Rollback (`domq-rollback`):** Zeigt verfügbare Release-Tags an und ermöglicht bei Bedarf das gezielte Zurückwechseln auf eine frühere Version (z. B. `domq-rollback v4.48.2`).

## 📱 Nutzung auf dem iPad (iPadOS · iSH & UTM)
1. In **iSH Shell** einmalig `apk add --no-cache bash curl ca-certificates python3 whois openssl git unzip` ausführen.
2. `MKIT-DomQuery` klonen und `bash install.sh` starten (`exec bash -l` lädt alle 42 `domq-*`-Befehle).
3. Updates auf dem iPad laufen identisch über `domq-update` (zieht automatisch den aktuellen Stand von GitHub inkl. `SHA256SUMS`-Prüfung).

## 📖 Glossar & Cache-Transparenz (`--cache-status`)
- **`--cache-status` / `-CacheStatus`:** Zeigt aktive RDAP-Cache-Einträge, Rest-TTL (15 Min.), Speicherbedarf und aufgetretene HTTP-429-Retries an.
- **RDAP-Host-Pacing:** Automatischer 250-ms-Mindestabstand pro Registry-Host bei Batch-Abfragen zum Schutz vor Rate-Limits.
