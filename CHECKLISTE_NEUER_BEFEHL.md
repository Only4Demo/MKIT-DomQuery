# Checkliste: Neuen Befehl in MKIT-DomQuery einbetten

Diese Checkliste stellt sicher, dass jeder neue öffentliche CLI-Befehl vollständig über alle Shells, Selbsttests, Dokumentationen und Web-Showcases hinweg integriert wird (ausgenommen ausdrücklich interne/versteckte Spezialbefehle).

## Visueller Integrations-Pfad (auf einen Blick)

```text
  [1. Core-Code]           [2. UI & Tab-Completion]       [3. Qualitätssicherung]
  domquery.zsh       ──►   domq-help & domq-ui      ──►   domq-test (41/41 Offline)
  build.py (Bash)          _domq_zsh_args / compdef       domq-test --live (34/34)
  domquery.ps1             Register-ArgumentCompleter            │
                                                                 ▼
  [6. Deployment]          [5. Web-Showcase]              [4. Doku & Build]
  git push & Release ◄──   index.html / konfigurator ◄──  build.py (SHA256SUMS)
  ./deploy.sh domquery     demo-domq.html (34 Live-Demos)      README.md & SHOWCASE.md
```

## 1. Core-Implementierung (alle 3 Shells)
- [ ] `domquery.zsh`: Kernfunktion `_domq_<befehl>_core` und Wrapper `domq-<befehl>()` implementiert
- [ ] `build.py`: Generierung von `domquery.bash` und `domquery_linux.bash` geprüft (`zsh -n` / `bash -n`)
- [ ] `domquery.ps1`: PowerShell-Funktion `Invoke-domq<befehl>Core` und Alias `Set-Alias -Name domq-<befehl>` ergänzt

## 2. Interaktive Hilfe & Menü (`domq-help` & `domq-ui`)
- [ ] `domquery.zsh`: `_domq_help_core` (Kategorie, Nummerierung, Gesamt-Befehlszähler) & `domq-ui` Menüpunkt aktualisiert
- [ ] `domquery.ps1`: `Invoke-domqhelpCore`, `$script:DomQMeta` & `domq-ui` Menüpunkt aktualisiert

## 3. Tab-Completion & Parameter-Vorschläge
- [ ] `domquery.zsh`: `_domq_zsh_args` (Beschreibungstext), `compdef`, `compgen -W` (Bash) und `complete -F` gepflegt
- [ ] `domquery.ps1`: `Register-ArgumentCompleter` / `$script:DomQMeta` gepflegt

## 4. Automatisierte Tests (`domq-test` & `domq-test --live`)
- [ ] `domquery.zsh`: Testfall in `_domq_test_core` alphabetisch (A–Z) einsortiert (inkl. Cleanup erzeugter Temp-Dateien)
- [ ] `domquery.zsh`: Eintrag in `cmds` und `case "$c"` von `_domq_live_test_core` (`domq-test --live`) ergänzt
- [ ] `domquery.ps1`: Testfall in `Invoke-domqtestCore` alphabetisch (A–Z) einsortiert
- [ ] `domquery.ps1`: Eintrag in `$cmds` und `switch ($c)` von `Invoke-domqlivetestCore` (`domq-test -Live`) ergänzt

## 5. Build-, Install- & Uninstall-Pipeline
- [ ] `build.py`: Befehlszähler (u. a. `PROMPT_FORTSETZUNG.md`-Generator) und `SHA256SUMS` geprüft
- [ ] `uninstall.sh` / `uninstall.ps1`: Bereinigung eventueller neuer Dateien/Verzeichnisse geprüft

## 6. Repository-Dokumentation
- [ ] `README.md`: Befehlsübersicht, Beispiele und Gesamt-Befehlszähler aktualisiert
- [ ] `SHOWCASE.md` & `SYSTEMVORAUSSETZUNGEN.md`: Beispiele und ggf. neue Systemabhängigkeiten ergänzt

## 7. Web-Showcase (`landingpage_domquery/` & `DomQuery.de`)
- [ ] `landingpage_domquery/index.html` & `konfigurator.html`: Interaktiver Befehls-Konfigurator erweitert
- [ ] `landingpage_domquery/demo.html` & `demo-domq.html`: Interaktive Live-Demo aller Befehle inkl. `--json`-Vorschau ergänzt
- [ ] `landingpage_domquery/architektur.html` & `assets/`: Architektur-Übersicht und Befehlszähler abgeglichen

## 8. Plattformübergreifende Abnahme (vor `domq-release`)
- [ ] **macOS (Apple Silicon & Intel):** `python3 build.py && bash install.sh && source ~/.zshrc && domq-test --compact && domq-test --live --compact`
- [ ] **Linux / Unix (Bash):** `domq-test --compact`
- [ ] **Windows PowerShell (5.1 / 7+):** `.\install.ps1` & `domq-test -Compact`

- [ ] **Lokaler Webserver-Test:** `landingpage_domquery/` (`python3 -m http.server 8080 -d landingpage_domquery`) und `web_live/` (`php -S 127.0.0.1:8081 -t web_live`) vor jedem `./deploy.sh` lokal im Browser getestet

## 🖥️ Checkliste bei Änderungen an Systemplattformen / Testgeräten / OS
- [ ] **Plattform-Anzahl & OS-Liste synchron halten** (aktuell: 10 Umgebungen inkl. macOS Apple Silicon/Intel, Windows PS 5.1/7+, Debian, Ubuntu, Kali Linux, ChromeOS/Crostini, Linux Mint, Raspberry Pi OS & Mageia) in:
  - `README.md` & `SYSTEMVORAUSSETZUNGEN.md`
  - `SHOWCASE.md` & `PITCH.md`
  - `landingpage_domquery/index.html` & `landingpage_domquery/architektur.html`

## 📁 Einheitliche Output-Ordnerstruktur (`$HOME/_/DomQuery/`)
- `cards/` → Visitenkarten-Entwürfe (`domq-card-*.svg`)
- `exposes/` → HTML- & PDF-Pitch-Exposés (`domq-expose`)
- `exports/` → CSV-, JSON-, HTML- & PDF-Exporte (`domq-export`)
- `brand/` → Marken-Entwürfe & Assets (`domq-bdio`)
- `logs/` → Prüf- & Selbsttest-Protokolle (`testlauf_*.log`)
- Stammdaten (`history.csv`, `favorites.txt`, `.cache/`) verbleiben im Basisordner `$HOME/_/DomQuery/`.

## ✅ Pflicht-Check: GitHub Actions & CI (`.github/workflows/ci.yml`)
- Bei jedem neuen Befehl einen Smoke-Test in `.github/workflows/ci.yml` (Unix & Windows) ergänzen.
- Nach dem Push den Status aller Workflows unter **GitHub → Actions** gegenprüfen (alle Matrix-Jobs auf `ubuntu-latest`, `macos-latest` und `windows-latest` müssen grün sein).

- [ ] **domq- + Tab** (Zsh/Bash/PowerShell Tab-Completion, `domq-test` & `domq-test --live --all`)
- [ ] **Web-Inhalte & Doku** (`landingpage_domquery/konfigurator.html`, `landingpage_domquery/demo-domq.html`, `web_live/`, `README.md`)
- [ ] **Web-Demos & Live-Cockpit komplett abgleichen** (`landingpage_domquery/demo-domq.html` inkl. `--args`/`--out`, `landingpage_domquery/konfigurator.html` inkl. Preset, `web_live/index.html` Modal/Web-Terminal; bei `web_live/` stets Live-Server `api.php` vs. lokalem `file://`-Fallback getrennt beachten!)
- **Lösch- & Überschreibschutz (`~/.Trash`):** Niemals `rm` verwenden – zu löschende Dateien immer per `mv <datei> ~/.Trash/` verschieben. Vor dem Überschreiben geänderter Dateien immer erst eine Kopie per `cp <datei> ~/.Trash/<datei>.bak_<zeitstempel>` sichern.
- [ ] **Plattform-Parität `domq-help` (Zsh, Bash & PowerShell):** Identische Befehlsanzahl, lückenlose Nummerierung (`1..N`), Kategorie-Summen sowie Plattform-Flags (`--flag` vs. `-Flag`) abgeglichen.


## Pflicht-Checkliste: Doku, Zähler & Paket-Sync (bei jedem neuen Befehl / Release)

Damit bei Erweiterungen keine veralteten Zähler oder Manifeste stehen bleiben, müssen folgende Stellen mitgezogen werden:

1. **Befehlszähler synchronisieren (`N` Befehle):**
   - `domquery.zsh` & `domquery.ps1`: Header-Kommentar, `domq-help` (Gesamtzahl & Kategorie-Kopf) sowie `domq-ui` Hinweiszeile
   - `domquery.zsh` & `domquery.ps1`: `_domq_test_core` / `Invoke-domqtestCore` (`total=<Tests>`, `domq-completion`, `cmd_meta.json & --help` und Live-Test-Assertions)
   - `README.md`: Gesamtzahl in der Überschrift, Kategorie-Zähler in der Schnellnavigation + Kategorie-Überschrift sowie neue Tabellenzeile inkl. durchgehender Nummerierung (`1..N`)
2. **Paket-Manifeste & Prüfsummen:**
   - `Formula/mkit-domquery.rb` (Homebrew)
   - `packaging/macports/sysutils/mkit-domquery/Portfile` (MacPorts)
   - `packaging/winget/Only4Demo.MKIT-DomQuery.yaml` (WinGet – `PackageVersion`, `RelativeFilePath`, `InstallerUrl`, `InstallerSha256`)
   - `SHA256SUMS` via `python3 build.py` neu erzeugen
3. **Landingpages & Web-Teaser:**
   - `landingpage_domquery/` (`index.html`, `demo-domq.html` – bei neuen/geänderten Befehlen `python3 sync_demo_page.py` ausführen; `build.py` prüft 100% Befehls-Parität zu `cmd_meta.json`)
   - Lokaler Web-Ordner `_MKIT-Web/index.html` (`MKIT.de` Teaser: Befehlsanzahl & Fallback-Version, nicht im Git-Repo)

> **Hinweis zu versteckten Spezialbefehlen (`domq-aimg`):** Geheime/undokumentierte Befehle werden im Zähler der öffentlichen Doku (`README.md`, `landingpage_domquery/*`, Tab-Completion) **nicht** mitgezählt (aktuell: **42 öffentliche Befehle** + 1 geheimer Spezialbefehl `domq-aimg`).
- [ ] **GitHub Actions CI (`[5/5]`):** Nach Push `gh run list -R Only4Demo/MKIT-DomQuery -L 3` prüfen (Linux, macOS & Windows PowerShell AST müssen grün sein).

- [ ] **Befehlsmatrix / Feature-Matrix (`landingpage_domquery/demo-domq.html`):** `<title>`, Header-Zähler (`vX.Y.Z · N Befehle`), `Feature-Matrix (N)`-Button sowie Tabellenzeilen für alle neuen Befehle abgeglichen.

- [ ] **Tab-Completion-Gruppenzähler & fortlaufende Nummerierung:** Gruppen-Summen in `_domq_complete` (`domquery.zsh`), durchnummerierte Listen in `domq-help` (Zsh + PS1) sowie Tabellenzeilen & laufende Nummerierung in `README.md` abgeglichen.


## 🔒 VERBINDLICHE ARBEITSREGEL (Automatisiertes Checklisten-Gate)
Jeder neue Befehl durchläuft **ohne Ausnahme** und **in einem geschlossenen Durchgang** alle Punkte dieser Checkliste (`cmd_meta.json`, Zsh/Bash/PS1, 4-Zeilen-Hilfebox, durchnummerierte `domq-help`, Tab-Completion inkl. Gruppensummen, `README.md`-Tabelle `1..N`, `GLOSSAR.md`/`glossar.html`, `poster-public-protocol.svg/.pdf`, `demo-domq.html` + Feature-Matrix, `konfigurator.html`, `web_live/index.html`, CI-Workflow & Selbsttest). `build.py` erzwingt diese Konsistenz automatisch als Hard-Gate.
