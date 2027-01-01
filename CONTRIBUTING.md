# Contributing to MKIT-DomQuery

Vielen Dank für dein Interesse an **MKIT-DomQuery**! Damit alle Plattformen konsistent bleiben, beachte bitte bei Änderungen und Pull Requests zwingend folgende Architektur-Regeln:

## 1. Single-Source-Build (Unix)
* `domquery.zsh` ist die **einzige Unix-Quelle**.
* Die Dateien `domquery.bash` und `domquery_linux.bash` dürfen **niemals direkt editiert** werden.
* Nach jeder Änderung an `domquery.zsh` muss zwingend `python3 build.py` ausgeführt werden.

## 2. Plattform-Parität (macOS, Linux & Windows)
* Jedes neue Feature, jedes Flag und jeder Bugfix muss identisch umgesetzt werden in:
  * `domquery.zsh` (generiert via `build.py` auch die Bash-Varianten)
  * `domquery.ps1` (Windows PowerShell)

## 2b. Dynamik-Pflicht (Keine hartcodierten Kennzahlen & Grafiken)
* Versionsnummern, Befehls- und Testzähler sowie OpenGraph-/Showcase-Grafiken (`social-preview.svg`/`.png`, `evolution.svg`) werden dynamisch über `python3 build.py` aus `VERSION`, `cmd_meta.json` und `domquery.zsh` erzeugt.

## 3. Tests & Syntax-Checks
Vor jedem Pull Request müssen alle lokalen Prüfungen erfolgreich durchlaufen:
* `domq-test` (sowie gezielte Live-Tests mit `domq-test --live <befehle>`)
* `zsh -n domquery.zsh`
* `bash -n domquery.bash` und `bash -n domquery_linux.bash`
* `node --check` (falls JavaScript in `landingpage_domquery/` geändert wurde)

## 4. Recht & Rate-Limiting
* Bestehende Rate-Limits zum Schutz der WHOIS-/RDAP-Registries sowie die rechtlichen Hinweise (Markenrecht, Registry-Limits, Datenschutz & Lizenz) dürfen nicht entfernt oder umgangen werden.

## Neue Befehle einbetten
Bitte nutze vor jedem Pull Request mit neuen CLI-Befehlen die [CHECKLISTE_NEUER_BEFEHL.md](CHECKLISTE_NEUER_BEFEHL.md).

## 🏛 Engineering Governance & Qualitätsregelwerk

![Engineering Governance & Qualitätsregelwerk](./assets/governance-rules.svg)

Das Projekt folgt einem verbindlichen 4-Säulen-Regelwerk für **Architektur & Plattform-Parität** (`domquery.zsh` als Single Source of Truth für Zsh, Bash 3.2, Linux Bash & PowerShell), **Test-First-Qualitätssicherung** (Offline- & Live-Selbsttests, Syntax-Gates, CI), **Sicherheit & Compliance** (strikte Trennung interner Artefakte, Papierkorb-Sicherheit, Zero-Tracking, EU AI Act Art. 50) sowie **Workflow & Barrierefreiheit**.

## 🌱 Kuratierte Good First Issues (Einstieg für Mitwirkende)

Da direkte GitHub Issues zur Wahrung einer schmalen Angriffsfläche deaktiviert sind (siehe `SUPPORT.md`), dienen diese kuratierten **Good First Issues** als strukturierte Einstiegspunkte für eigene Forks, Community-Erweiterungen und Pull Requests:

| Bereich | Aufgabe | Betroffene Dateien | Schwierigkeit |
| :--- | :--- | :--- | :--- |
| **🌐 TLD-RDAP-Endpunkte** | Weitere Länder- und nTLD-RDAP-Server (z. B. `.ch`, `.nl`, `.se`, `.jp`, `.app`) in die TLD-Routing-Tabelle aufnehmen und mit `--cache` testen | `domquery.zsh`, `domquery.ps1` | Einsteiger |
| **🐚 Fish-Shell-Completion** | Autovervollständigung (`completions/domquery.fish`) aus `cmd_meta.json` generieren und in `install.sh` / `uninstall.sh` verankern | `cmd_meta.json`, `install.sh`, `uninstall.sh` | Einsteiger |
| **🔌 MCP-Tool-Erweiterung** | Weitere `--json`-fähige Befehle (z. B. `domq-trace`, `domq-social`, `domq-wayback`) in `mcp_server.py` als MCP-Tools registrieren | `mcp_server.py`, `domquery.zsh` | Einsteiger |
| **🧪 Offline-Test-Abdeckung** | Zusätzliche Edge-Case-Tests (IDN-Punycode, `NO_COLOR=1`, ungültige TLD-Eingaben) in `domq-test` ergänzen | `domquery.zsh`, `domquery.ps1` | Einsteiger |
| **♿ A11y & Kontrast-Check** | Screenreader-Klartextausgabe und `NO_COLOR`-Verhalten neuer Unterbefehle prüfen | `domquery.zsh`, `domquery.ps1` | Einsteiger |
