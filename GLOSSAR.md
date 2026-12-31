# 📖 MKIT-DomQuery · Release- & Architektur-Glossar (Entwickler & Entscheider)

> **Transparenzhinweis (EU AI Act Art. 50):** Dieses Glossar erklärt jede Stufe der automatisierten Release- und Qualitätssicherungs-Pipeline (`domq-release`) aus zwei Blickwinkeln: **technische Mechanik für Entwickler** und **Governance-/Qualitätswert für Entscheider**.

![MKIT-DomQuery 5-Phasen Release-Pipeline](assets/release-pipeline.svg)

## 1. Ablauf der 5 Quality-Gates im Überblick

| Phase | Gate-Bezeichnung | Kern-Mechanismus | Abbruch-Kriterium (Fail-Fast) |
| :--- | :--- | :--- | :--- |
| **[1/5]** | **Build & Syntax** | `build.py` erzeugt aus `domquery.zsh` die Bash-Varianten & prüft `zsh -n` / `bash -n` | Jede Syntax-Warnung oder fehlende Datei stoppt den Build sofort |
| **[2/5]** | **Krypto & Parität** | `SHA256SUMS`, `Leak-Guard`, `Zsh vs. PS1`-Abgleich & `Hilfe-Paritäts-Test` | Abweichende Befehlsanzahl, unvollständige Hilfebox oder private Daten im Code |
| **[3/5]** | **Selbsttest-Suite** | 51 automatisierte End-to-End-Tests (`domq-test --compact`) inkl. NAS-Staging | Bereits **1 fehlgeschlagener Test** bricht das Release vor jedem Git-Push ab |
| **[4/5]** | **Multi-Channel-Sync** | SemVer-Bump, GitHub-Tag/Release-ZIP, NAS-Bare-Repo, Homebrew, MacPorts & WinGet | Fehlender Git-Push oder ungültige Prüfsumme im Paket-Manifest |
| **[5/5]** | **CI/CD & Web-Sync** | GitHub Actions Matrix-Workflows (Linux, macOS, Windows) & Demo-Landingpage | Verifikation der Plattform-Kompatibilität auf sauberen Cloud-Runnern |

## 2. Wörterbuch der Release-Ausgaben (Zeile für Zeile erklärt)

### `Single-Source-Build (domquery.zsh -> build.py)`
* **Entwickler-Sicht:** domquery.zsh ist die einzige gepflegte Unix-Quelldatei. build.py transpiliert sie automatisch in domquery.bash (macOS Bash 3.2) und domquery_linux.bash, aktualisiert cmd_meta.json, Demo-Landingpage & evolution.svg.
* **Entscheider-Sicht:** Verhindert Versions-Drift zwischen Shell-Dialekten und senkt den Wartungsaufwand trotz 44 Befehlen auf ein Minimum.

### `Syntax-Check (zsh -n / bash -n)`
* **Entwickler-Sicht:** Statischer Parser-Lauf ohne Code-Ausführung (-n = noexec) über alle drei Unix-Skripte. Erkennt fehlende Quotes, Klammerfehler oder Zsh-Syntax in Bash-Dateien.
* **Entscheider-Sicht:** Garantiert, dass kein syntaktisch defektes Skript ausgeliefert wird, das auf Zielsystemen beim Shell-Start zu Fehlern führt.

### `SHA256SUMS (16 Dateien)`
* **Entwickler-Sicht:** Berechnet kryptografische SHA-256-Prüfsummen über alle 16 produktiven Dateien. domq-update und domq-sha256 --self prüfen diese Hashes vor/nach jeder Installation.
* **Entscheider-Sicht:** Schützt die Software-Lieferkette (Supply-Chain-Integrität) vor unbemerkter Manipulation oder unvollständigen Downloads.

### `Paritäts-Check (Zsh vs. PS1: 44 Funktionen)`
* **Entwickler-Sicht:** Vergleicht automatisch alle Funktionsnamen und die domq-help-Übersicht zwischen Unix (domquery.zsh) und Windows (domquery.ps1).
* **Entscheider-Sicht:** Sichert konsistente Funktionalität und identische Bedienbarkeit über macOS, Linux und Windows hinweg.

### `Leak-Guard (Datentrennung Öffentlich vs. Privat)`
* **Entwickler-Sicht:** Automatisierter Scanner prüft vor jedem Build und Release, dass keine internen Portfolio-Daten, Kaufpreise oder mkit-*-Interna im öffentlichen Repo landen.
* **Entscheider-Sicht:** Verlässlicher Datenschutz und strikte Mandantentrennung (Privacy-by-Design) zwischen Open-Source-Projekt und privaten Betriebsdaten.

### `Hilfe-Paritäts-Test (44/44 Befehle mit 4-Zeilen-Hilfebox)`
* **Entwickler-Sicht:** Prüft programmatisch, ob jeder der 44 Befehle eine standardisierte 4-Zeilen-Hilfebox (Befehl, Syntax, Zweck, Optionen) bei --help / -h ausgibt.
* **Entscheider-Sicht:** Hohe Ergonomie und Barrierefreiheit (A11y) – Anwender und Screenreader erhalten bei jedem Befehl eine einheitliche Struktur.

### `Selbsttest-Suite (51/51 Tests · domq-test --compact)`
* **Entwickler-Sicht:** Führt 51 reale Funktionsprüfungen durch (RDAP-Abfragen, DNS/TLS-Audits, Visitenkarten-SVG/vCard, 15-Min-RDAP-Cache, Favoriten-Alerts, JSON-Outputs).
* **Entscheider-Sicht:** Automatisierte Abnahmeprüfung vor jedem Release – reale Schnittstellen und Kernfunktionen werden unter Praxisbedingungen verifiziert.

### `NAS-Staging Server-Test (http://M1K3HOME/_/)`
* **Entwickler-Sicht:** Spiegelt den gebauten Stand zunächst auf den lokalen Synology-DS220+-Webserver und prüft die HTTP-Erreichbarkeit vor externen Uploads.
* **Entscheider-Sicht:** Klassisches Staging-Prinzip aus dem Enterprise-Betrieb: Änderungen werden erst isoliert getestet, bevor sie live gehen.

### `Multi-Channel-Distribution (GitHub, Homebrew, MacPorts, WinGet)`
* **Entwickler-Sicht:** Erstellt Git-Tag und Release-ZIP auf GitHub, berechnet den Archiv-SHA-256-Hash und aktualisiert Formula, Portfile sowie WinGet-Manifeste.
* **Entscheider-Sicht:** Nahtlose Bereitstellung über etablierte Paketmanager – Nutzer installieren und aktualisieren das Toolkit mit gewohnten OS-Bordmitteln.
