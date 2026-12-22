# Bestehende Build-, Test- & Deploy-Prozeduren (MKIT-DomQuery)

> **Wichtig für neue Sessions / Tab-Wechsel:** Dieses Dokument beschreibt alle fertigen Skripte, Verzeichnisse und Server-Ziele im Projekt. Keine doppelten Deploy- oder Build-Skripte anlegen!

## 1. Visuelle Gesamtübersicht (Pipeline & Ziele)

```text
  Quellcode im Repo (_MKIT-DomQuery)
  ├── domquery.zsh  (Single Source of Truth für Unix)
  ├── domquery.ps1  (Windows PowerShell 5.1 / 7+)
  └── landingpage_domquery/ & web_live/
           │
           ▼  [ 1. python3 build.py ]
  ┌──────────────────────────────────────────────────────────┐
  │ • Generiert domquery.bash & domquery_linux.bash          │
  │ • Prüft Syntax (zsh -n / bash -n)                        │
  │ • Aktualisiert SHA256SUMS (15 Dateien)                   │
  │ • Aktualisiert landingpage_domquery/assets/evolution.svg │
  │ • Aktualisiert PROMPT_FORTSETZUNG.md                     │
  └──────────────────────────────────────────────────────────┘
           │
           ├──► [ 2. Selbsttests & Live-Checks ]
           │      • Unix:    domq-test --compact  (41/41 Tests)
           │      • Unix:    domq-test --live --compact --all (34/34)
           │      • Windows: domq-test -Compact  (41/41 Tests)
           │      • Windows: domq-test -Live -Compact -All (34/34)
           │
           ├──► [ 3. GitHub & Paketmanager ]
           │      • git push origin main
           │      • domq-release [patch|minor|major]
           │      • Homebrew: Formula/mkit-domquery.rb
           │      • MacPorts: packaging/macports/net/mkit-domquery/Portfile
           │
           └──► [ 4. ./deploy.sh <ziel> [--dry-run] ]  (Artfiles & NAS)
                  ├── domquery  ─► ./landingpage_domquery/ ──► artfiles:../domquery.de/www/
                  ├── live      ─► ./web_live/             ──► artfiles:../domquery.de/live/ (Stealth)
                  ├── nas       ─► ~/Developer/_MKIT-*     ──► /Volumes/_M1K3/
                  ├── mkit      ─► ../_MKIT-Web/           ──► artfiles:../mkit.de/www/
                  └── only4demo ─► ../_Only4Demo-Web/      ──► artfiles:../only4demo.de/www/
```

## 2. Die 4 Kern-Prozeduren im Detail

### A) Build & Integrität (`python3 build.py`)
* **Zweck:** Synchronisiert `domquery.zsh` nach `domquery.bash` und `domquery_linux.bash`, berechnet alle Hashes in `SHA256SUMS` neu und aktualisiert `evolution.svg`.
* **Wann ausführen:** Nach **jeder** Änderung an `domquery.zsh`, `domquery.ps1`, `install.*`, `uninstall.*` oder `README.md`.

### B) Web- & NAS-Deployment (`./deploy.sh`)
* **Server:** `dcp189530001@www136.c.artfiles.de` auf **Port 2200** (`-p 2200 -o IdentitiesOnly=yes`) mit den Keys `~/.ssh/DomQueryDE` (`domquery`/`live`), `~/.ssh/MKitDE` (`mkit`) und `~/.ssh/Only4DemoDE` (`only4demo`).
* **Ziele:**
  1. `./deploy.sh domquery [--dry-run]` → Spiegelt `landingpage_domquery/` nach `../domquery.de/www/` (**DomQuery.de**).
  2. `./deploy.sh live [--dry-run]` → Spiegelt `web_live/` nach `../domquery.de/live/` (**Stealth-Subdomain / Verzeichnis**, geschützt durch `web_live/.htaccess` mit `noindex, nofollow, noarchive` und `Options -Indexes`).
  3. `./deploy.sh nas` → Spiegelt `_MKIT-DomQuery`, `_MKIT-Web` und `_Only4Demo-Web` auf `/Volumes/_M1K3/`.
  4. `./deploy.sh mkit [--dry-run]` & `./deploy.sh only4demo [--dry-run]` → Schwester-Websites.

### C) Lokaler PHP-8.3-Testserver (Intel-Mac / MacPorts)
* Auf dem Intel-Entwicklungs-Mac ist PHP 8.3 über MacPorts installiert:
  `/opt/local/bin/php83 -S 127.0.0.1:8088 -t web_live`

### D) Automatisierte Qualitätssicherung (`domq-test`)
* **Offline/Hybrid-Selbsttest (41 Tests):** Prüft alle Kernbefehle inkl. PDF-Export (`domq-export pdf`), 15-Min-RDAP-Cache (`--cache`) und UK/EN-Wortgenerator (`--en`).
* **Echtzeit-Live-Suite (34 Szenarien):** `domq-test --live --compact --all` (Unix) bzw. `domq-test -Live -Compact -All` (Windows).
