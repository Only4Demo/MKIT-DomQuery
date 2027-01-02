![MKIT-DomQuery Mascot](./assets/domq-mascot.svg)

# 🌐 MKIT-DomQuery

> **🚀 Sofort im Browser testen (ohne Installation):** **[live.domquery.de](https://live.domquery.de)** · Hybrid Web-Cockpit & Web-Terminal (52/52 Befehle)
 (`DomQuery.de`)

> **🤖 Transparenzhinweis gemäß EU AI Act (Verordnung (EU) 2024/1689, Art. 50):**  
> Dieses Software-Toolkit, die zugehörigen Installationsskripte sowie die Dokumentation wurden unter Einsatz von Künstlicher Intelligenz (**AI GENERATED**) entwickelt, strukturiert und dokumentiert. **Verwende Code mit Vorsicht.**

![Von 0 auf 100 in 20 Tagen · Jahresend-Sprint 2026 (AI GENERATED)](./assets/sprint-2026.svg)

> 🚀 **Von 0 auf 100 in 20 Tagen (12.–31. Dez. 2026) · 0 € Budget · 100 % Alltagstauglichkeit:** **19.329 Codezeilen**, **570+ Commits**, **355+ Releases** & **61 Pflicht-Tests** über 10 Systemumgebungen – entwickelt zum Jahresende, damit 2027 direkt mit einem Werkzeug startet, das im Alltag wirklich Arbeit abnimmt.

Plattformübergreifendes Terminal-Toolkit zur schnellen Domain-Verfügbarkeitsprüfung über offizielle **RDAP-Schnittstellen** (sowie WHOIS/TCP-Fallback für `.eu`) – inklusive **vollem Umlaut-/IDN-Support** (`ä`, `ö`, `ü`, `ß` via Punycode `xn--...`).

Zentrale Installation unter `~/.domquery/` (bzw. `%USERPROFILE%\.domquery\`) mit automatischer Bereinigung alter Versionen und merkbarem Quellpfad (`.source_path`) für Updates direkt vom NAS oder lokalen Ordnern.

Kompatibel mit:
* **macOS:** Zsh (`/bin/zsh`), Apple-Bash 3.2 (`/bin/bash`), Homebrew (`brew`) & MacPorts (`port`)
* **Linux:** Ubuntu, Debian, Linux Mint, Mageia, Kali Linux & ChromeOS (Crostini Linux) *(für `.eu` ggf. `sudo apt install whois`)*
* **Windows:** PowerShell 5.1 & PowerShell 7+ (nativ ohne Zusatztools)

![Plattform-Matrix: 4 Plattform-Welten (macOS, Linux/ChromeOS/Raspberry Pi, Windows 10/11 & iPadOS)](./assets/platforms-matrix.svg)

![Human-in-the-Loop & 0-€-KI-Entwicklungsmodell](./assets/human-in-the-loop.svg)

---

## 🚀 Erstinstallation & Bereinigung

### Option A: Direkt über GitHub (ohne NAS)
**macOS Apple Silicon (Homebrew Tap):**
```bash
brew tap Only4Demo/mkit-domquery && brew install mkit-domquery && domquery-setup
```

**macOS Intel (MacPorts Repository):**
```bash
# Einmalig Repository klonen, PortIndex bauen und in /opt/local/etc/macports/sources.conf eintragen:
PDIR="/opt/local/var/macports/sources/github.com/Only4Demo/macports-mkit-domquery"
sudo mkdir -p "$(dirname "$PDIR")" && sudo git clone https://github.com/Only4Demo/macports-mkit-domquery.git "$PDIR" && (cd "$PDIR" && sudo portindex)
sudo sed -i.bak "s|^rsync://|file://${PDIR} [nosync]\n&|" /opt/local/etc/macports/sources.conf
sudo port install mkit-domquery && domquery-setup
```

**macOS & Unix (Git):**
```bash
git clone https://github.com/Only4Demo/MKIT-DomQuery.git /tmp/MKIT-DomQuery && bash /tmp/MKIT-DomQuery/install.sh && rm -rf /tmp/MKIT-DomQuery
```
**Windows (PowerShell):**
```powershell
git clone https://github.com/Only4Demo/MKIT-DomQuery.git "$env:TEMP\MKIT-DomQuery"; & "$env:TEMP\MKIT-DomQuery\install.ps1"; Remove-Item "$env:TEMP\MKIT-DomQuery" -Recurse -Force
```

### Option B: Vom NAS oder lokalen Ordner

### macOS & Unix
1. Im Terminal einmalig `install.sh` direkt aus dem Ordner `_MKIT-DomQuery` (z. B. vom eingehängten NAS) starten:
   ```bash
   bash /pfad/zu/_MKIT-DomQuery/install.sh
   ```
2. Danach einmalig `source ~/.zshrc` (bzw. `source ~/.bashrc` unter Linux) ausführen oder ein neues Terminal öffnen.

### Windows (PowerShell 5.1 & 7+)
1. Im Ordner `_MKIT-DomQuery` (auch direkt über UNC-Netzwerkpfade wie `\\NAS\...\_MKIT-DomQuery`) **`install.bat` per Doppelklick** starten.
2. Danach PowerShell / Windows Terminal neu öffnen *(bei Erstinstallation über UNC-Pfad einmalig `domq-update "\\NAS\...\_MKIT-DomQuery"` ausführen, damit der dauerhafte UNC-Pfad in `.source_path` gespeichert wird)*.

---


### Option C: Lokal auf dem iPad (iPadOS · iSH Shell & UTM)

* **iSH Shell (Alpine Linux, kostenlos im App Store):**
  ```sh
  apk add --no-cache bash curl ca-certificates python3 whois openssl git unzip && git clone https://github.com/Only4Demo/MKIT-DomQuery.git /tmp/MKIT-DomQuery && bash /tmp/MKIT-DomQuery/install.sh && rm -rf /tmp/MKIT-DomQuery && exec bash -l
  ```
* **UTM / UTM SE (iPad Pro M1/M4 ARM64 Linux-VM):** Identisch zur Linux-Installation unter Option A.

## 🔄 Updates einspielen (`domq-update`)

Sobald der Ordner `_MKIT-DomQuery` auf dem NAS (oder lokal) aktualisiert wurde, genügt auf jedem Rechner im Terminal bzw. in PowerShell *(ist kein NAS/lokaler Ordner erreichbar, weicht `domq-update` automatisch auf GitHub aus)*:
```bash
domq-update
```

*(Jedes Release wird über `SHA256SUMS (inkl. Landingpage-Sync (`index.html` & `domq.html` mit JS-Syntaxcheck))` kryptografisch abgesichert und bei `domq-update` automatisch verifiziert. Zusätzlich prüft das Toolkit höchstens **einmal alle 24 Stunden** im Hintergrund via `.last_update_check`, ob auf GitHub eine neuere Version vorliegt, und blendet bei Bedarf einen dezenten Hinweis im Footer ein – ohne den Befehlsablauf zu unterbrechen.)*

---

> **Upgrade von Vor-Rebrand-Versionen (`M1K3-DomQuery` < v4.25.0):** Ältere Installationen suchen beim GitHub-Update noch nach dem früheren Ordnernamen `M1K3-DomQuery-main`. Einmaliger Wechsel auf `MKIT-DomQuery`:
> - **macOS & Unix:** `git clone https://github.com/Only4Demo/MKIT-DomQuery.git /tmp/MKIT-DomQuery && bash /tmp/MKIT-DomQuery/install.sh && rm -rf /tmp/MKIT-DomQuery && source ~/.zshrc`
> - **Windows (PowerShell):** `$u="https://github.com/Only4Demo/MKIT-DomQuery/archive/refs/heads/main.zip";$z="$env:TEMP\mkit_dq.zip";$d="$env:TEMP\mkit_dq";Invoke-WebRequest $u -OutFile $z;Expand-Archive $z $d -Force;& "$d\MKIT-DomQuery-main\install.ps1";Remove-Item $z,$d -Recurse -Force;. $PROFILE`

## 🧹 Deinstallation (domq-uninstall)

- **Über das Toolkit (alle Plattformen):** `domq-uninstall` entfernt `~/.domquery/` sowie alle Profil-Einträge (deine Protokolle & Exports unter `~/_/DomQuery/` bleiben erhalten). Mit `domq-uninstall --purge` (Windows: `domq-uninstall -Purge`) werden auch die Logdateien gelöscht.
- **Standalone (falls das Toolkit nicht geladen ist):** `bash uninstall.sh` (macOS/Linux) bzw. `powershell -ExecutionPolicy Bypass -File uninstall.ps1` (Windows).

<a id="befehlsuebersicht"></a>
## 🧭 End-to-End Lifecycle (1st Step → Last Step)

Vom ersten Namensentwurf (`domq-gen`) über Marken-, Wert- und Security-Prüfung bis zum laufenden Website- & Zukunfts-Audit (`domq-audit`):

![MKIT-DomQuery 8-Phasen End-to-End Lifecycle (AI GENERATED)](./assets/domq-lifecycle.svg)

## 🛠 Befehlsübersicht nach Kategorien (53 öffentliche Befehle + 1 geheim)

> **Schnellnavigation:**  
> [🌐 Domain-Checks (10)](#kat-checks) · [🛡️ Analyse & Sicherheit (17)](#kat-analyse) · [🧬 Generator & Serien (3)](#kat-generator) · [👁️ Watchlist & Automation (4)](#kat-watchlist) · [⚙️ Verwaltung & System (18)](#kat-system)

---

<a id="kat-checks"></a>
### 🌐 Domain-Checks (10)

| Nr. | Befehl & Parameter | Beschreibung | Beispiel-Aufruf |
| :--- | :--- | :--- | :--- |
| **1** | **`domq-all`** `<domain1.tld> [domain2 ...]` | Prüft beliebige Endungen via RDAP & WHOIS | `domq-all mysamplename.com mysamplename.eu mysamplename.ai` |
| **2** | **`domq-bdio`** `[domain]` | Marken-Entwurf / Brand Draft I/O (erzeugt sofortige SVG- & HTML-Vorschau) | `domq-bdio mysamplename.de` |
| **3** | **`domq-card`** `<domain> [--theme dark\|light\|minimal\|gold] [--vcard] [--name ...] [--email ...] [--phone ...] [--org ...]` | 85×55 mm Visitenkarten-Entwurf (SVG/PNG/PDF + vCard-3.0-QR-Rückseite) | `domq-card domquery.de --theme gold --vcard` |
| **4** | **`domq-check`** `<name> [--social] [--typo] [--full]` | All-in-One Schnell-Check für DACH-Set, Preise, DNS, Marken, Social & Typosquatting | `domq-check mysamplename --full` |
| **5** | **`domq-de`** `<name1[.de]> [name2 ...]` | Prüft `.de`-Domains via DENIC RDAP (inkl. `redemptionPeriod`-Auto-Fav) | `domq-de mysamplename beispiel.de` |
| **6** | **`domq-expose`** `<domain1> [domain2] [domain3] [--deep\|--white-label\|--brand ...]` | Erstellt ein kompaktes Pitch- & Agentur-Exposé (max. 3 Domains, inkl. White-Label-Modus) | `domq-expose mysamplename.de mysamplename.ai` |
| **7** | **`domq-file`** `<datei.txt> [--all] [--delay <sek>]` | Prüft Domain-Listen aus Textdateien inkl. Export | `domq-file ~/Desktop/ideen.txt --all` |
| **8** | **`domq-market`** `<domain1.tld> [domain2 ...] [--open]` | Prüft Marktplatz- & Handelsstatus sowie Marken-/Listing-Signale einer Domain | `domq-market mysamplename.de` |
| **9** | **`domq-matrix`** `<name1> <name2> [name3 ...] [--tlds ...] [--social]` | Vergleicht mehrere Wunschnamen (max. 8) als kompakte Verfügbarkeits- & Social-Matrix | `domq-matrix mysamplename musterdomain --social` |
| **10** | **`domq-set`** `[--dach\|--tech\|--biz\|--short\|--all\|...] <name1> [...]` | Prüft TLD-Sets (Standard, DACH, Tech, Business, Short, All = 35 TLDs) | `domq-set --dach mysamplename` |

---

<a id="kat-analyse"></a>
### 🛡️ Analyse & Sicherheit (17)

| Nr. | Befehl & Parameter | Beschreibung | Beispiel-Aufruf |
| :--- | :--- | :--- | :--- |
| **11** | **`domq-caa`** `<domain> [--demo] [--json]` | DNS-CAA-Zertifikatsaussteller-Policy (RFC 8659) & DANE/TLSA | `domq-caa domquery.de --demo` |
| **12** | **`domq-dns`** `<domain1.tld> [domain2 ...] [--audit]` | Prüft DNS-Records (A, AAAA, MX, NS) & Mail-/Web-Security-Header (`--audit`) | `domq-dns domquery.de --audit` |
| **13** | **`domq-dpma`** `<marke1> [marke2 ...] [--de\|--eu\|--ir\|--hr\|--all] [--open]` | Marken- & Registerrecherche für DPMA (DE), EUIPO (EU), WIPO (Int.) & Handelsregister | `domq-dpma mysamplename --all --open` |
| **14** | **`domq-info`**
| **15** | **`domq-mail`** `<domain> [--demo] [--json]` | E-Mail-Security-Audit (MX, SPF, DMARC & DKIM-Selektoren) | `domq-mail domquery.de --demo` | `<domain1[.de\|.tld]> [domain2 ...]` | Zeigt RDAP-Status, Zeitstempel und Nameserver an | `domq-info domquery.de denic.de` |
| **16** | **`domq-price`**
| **17** | **`domq-puny`** `<domain> [--demo] [--json]` | IDN-Punycode-Konverter & Mixed-Script-Homograph-Guard | `domq-puny münchen.de --demo` | `[--dach\|--tech\|--biz\|--short\|--all\|...] <tld\|domain>` | Vergleicht DE/EU-Marktpreise (EUR) und US-Richtwerte (USD) | `domq-price de com eu io ai` |
| **18** | **`domq-qr`** `<domain\|url> [--svg <datei.svg>] [--open]` | Rendert einen scannbaren Unicode-QR-Code direkt im Terminal (inkl. Quishing-Hinweis) | `domq-qr https://domquery.de` |
| **19** | **`domq-score`** `<name\|domain>` | Berechnet den Marken- & Domain-Readiness-Score (0–100 Punkte) mit Balkendiagramm | `domq-score mysamplename.de` |
| **20** | **`domq-social`** `<name1\|@handle> [name2 ...]` | Prüft Social-Media-Handles auf GitHub, Instagram, X, TikTok, YouTube, Reddit & LinkedIn | `domq-social domquery @mysamplename` |
| **21** | **`domq-ssl`**
| **22** | **`domq-sub`** `<domain> [--resolve] [--demo] [--json]` | Subdomain-Discovery via Certificate Transparency (`crt.sh`) & DNS | `domq-sub domquery.de --demo` |
| **23** | **`domq-tech`** `<domain> [--demo] [--json]` | Web-Stack-, CDN-, CMS- & Security-Header-Fingerprint | `domq-tech domquery.de --demo` | `<domain1.tld> [domain2 ...] [--audit]` | Prüft HTTP→HTTPS Redirect-Kette, TLS-Protokoll/Cipher, CA-Aussteller, SANs & Restlaufzeit | `domq-ssl domquery.de github.com` |
| **24** | **`domq-trace`** `<domain.tld>` | Visualisiert den Auflösungspfad (IDN/Punycode → Root → TLD → Auth-NS → TLS/HTTP) | `domq-trace domquery.de` |
| **25** | **`domq-typo`** `<domain1.tld> [domain2 ...] [--limit <n>]` | Prüft Typosquatting- & Phishing-Varianten (Dreher, Auslassungen, Tastatur-Nachbarn) | `domq-typo domquery.de --limit 25` |
| **26** | **`domq-wayback`** `<domain.tld> [--demo] [--json]` | Prüft die Wayback-Machine-Archivhistorie (Erst-/Letzt-Snapshot & Anzahl via CDX API) | `domq-wayback domquery.de` |
| **27** | **`domq-whois`** `<domain1.tld> [domain2 ...] [--expiry] [--raw]` | Klassischer Port-43-WHOIS-Lookup (inkl. Registrar, Ablaufdatum, DNSSEC & RDAP-Fallback) | `domq-whois domquery.de --expiry` |

---

<a id="kat-generator"></a>
### 🧬 Generator & Serien (3)

| Nr. | Befehl & Parameter | Beschreibung | Beispiel-Aufruf |
| :--- | :--- | :--- | :--- |
| **28** | **`domq-combo`** `"<w1,w2>" "<w3,w4>" "<tld>" [--all] [--delay <sek>]` | Kombiniert Wortlisten und prüft alle Varianten | `domq-combo "smart,cloud,pro" "app,hub,lab" "de"` |
| **29** | **`domq-gen`** `<länge> [anzahl] [tld] [--word <stamm>] [--real] [--check]` | Generiert deutsche/englische Wörter (`de_words.txt` / `en_words.txt` via `--en`), Kunstwörter oder ICAO/DIN-Codes | `domq-gen --word dom 10 de --check` |
| **30** | **`domq-th`** `"<präfix>" "<suffix>" "<tld>" [--all] [--delay <sek>]` | Serienabfrage mit Fortschritt und Export nach `~/_/DomQuery` | `domq-th "{{a..z},{0..9}}" "th" "de"` |

---

<a id="kat-watchlist"></a>
### 👁️ Watchlist & Automation (5)

| Nr. | Befehl & Parameter | Beschreibung | Beispiel-Aufruf |
| :--- | :--- | :--- | :--- |
| **31** | **`domq-diff`** `[--watch\|--reset] [name1 ...]` | Vergleicht aktuelle Prüfungen mit früheren Läufen & zeigt neu freie/belegte Domains | `domq-diff --watch` |
| **32** | **`domq-expire`** `[TAGE] [--all] [--json]` | Expiry- & Drop-Radar für Watchlist-Domains via RDAP & WHOIS-Fallback | `domq-expire 30 --all` |
| **33** | **`domq-export`** `<csv\|json\|md\|html\|pdf> <domq-befehl ...>` | Speichert Prüfergebnisse als CSV, JSON, Markdown, HTML-Pitch-Report oder PDF nach `~/_/DomQuery` | `domq-export html domq-set mysamplename` |
| **34** | **`domq-fav`** `<add\|list\|check\|watch\|schedule\|unschedule\|del\|clear> [domain ...]` | Verwaltet & prüft deine dauerhafte Domain-Merkliste (`favorites.txt`) | `domq-fav add wunschname.de && domq-fav check` |
| **35** | **`domq-portfolio`** `<add\|list\|audit\|export\|del> [domain]` | Verwaltet eigenes Domain-Portfolio inkl. Kosten, Bulk-Audit & CSV/HTML-Export | `domq-portfolio add domquery.de --cost 12` |

---

<a id="kat-system"></a>
### ⚙️ Verwaltung & System (18)

| Nr. | Befehl & Parameter | Beschreibung | Beispiel-Aufruf |
| :--- | :--- | :--- | :--- |
| **35** | **`domq`** `[wunschname\|1-4]` | Interaktives 4-Punkte-Schnellstart-Menü oder Direkt-Check | `domq` |
| **37** | **`domq-top`** | Kompaktes 5-Sekunden-Cheat-Sheet der Top-7-Alltagsbefehle | `domq-top` |
| **38** | **`domq-init`** `[--defaults\|--show\|--reset]` | 15-Sekunden-First-Run-Assistent für `~/.domquery/config.env` | `domq-init` |
| **39** | **`domq-audit`** `<domain\|url> [--detail\|--compact\|--demo\|--json]` | Phase-8 Website-, Auffindbarkeits- (robots/sitemap/llms.txt/sameAs), JSON-LD-, A11y- & Security-Audit | `domq-audit domquery.de --compact` |
| **40** | **`domq-help`** | Zeigt die farbige Befehlsübersicht im Terminal | `domq-help` |
| **41** | **`domq-history`** `[suchbegriff\|--free\|--open]` | Durchsucht & filtert lokale Prüfverläufe nach freien Domains oder öffnet den Ordner | `domq-history --free` |
| **42** | **`domq-lab`** `[befehl]` | Interaktive DNS-/RDAP- & Regex-Spielwiese | `domq-lab` |
| **43** | **`domq-relax`** `[--game\|--blocks]` | ANSI-Blockgrafik-Screensaver (`▀▄█░▒▓`), TLD-Catcher & Domain-Stacker Block-Puzzle | `domq-relax --game` |
| **44** | **`domq-release`** `<version> [nachricht]` | *(Entwicklungs-Mac)* Aktualisiert Version/Doku, baut, testet, pusht & archiviert | `domq-release v4.41.7 "Doku-Update"` |
| **45** | **`domq-rollback`** `[version]` | Listet GitHub-Tags auf oder setzt auf eine frühere Version zurück | `domq-rollback v4.41.6` |
| **46** | **`domq-sha256`** `[text] [--avalanche] [--file <pfad>] [--self]` | Demonstriert den SHA-256-Algorithmus (5 Phasen & Avalanche-Effekt) & prüft Toolkit-Integrität | `domq-sha256 mysamplename.de --avalanche` |
| **47** | **`domq-stats`** `[--export\|--reset]` | Zeigt lokale Nutzungs-, Treffer- & Befehlsstatistiken aus den Protokollen | `domq-stats` |
| **48** | **`domq-mcp`** `[--serve\|--config\|--list-tools\|--self-test]` | Model Context Protocol (MCP) JSON-RPC 2.0 `stdio`-Server für lokale KI-Agenten (Claude, Cursor, Gemini CLI) | `domq-mcp --config` |
| **49** | **`domq-test`** `[basisname\|--live [befehl1 ...\|--all]\|--log]` | Führt den automatischen Selbsttest & Live-Tests über alle 52 öffentlichen Befehle aus | `domq-test mysamplename` |
| **50** | **`domq-ui`** | Interaktives 2-Ebenen-Terminal-Menü (9 Kombi-Workflows & alle 52 öffentlichen Befehle in 5 Kategorien) | `domq-ui` |
| **51** | **`domq-uninstall`** `[-Purge\|--purge]` | Entfernt `~/.domquery/` & Profil-Einträge (mit `--purge` auch Logs) | `domq-uninstall` |
| **52** | **`domq-update`** `[/pfad\|--github\|-Github]` | Aktualisiert das Toolkit vom NAS/lokalen Ordner oder GitHub (inkl. SHA256-Check) | `domq-update` |
| **53** | **`domq-version`** | Zeigt die installierte Toolkit-Version an | `domq-version` |

### ⚡ Globale Flags, RDAP-Cache & Fortschrittsanzeige (`--cache` / `--compact` / `--live` / `--belegt` / `--nolog`)

- **`--cache` & `--cache-clear`:** Aktiviert einen lokalen **15-Minuten-RDAP-Cache** (`~/.domquery/.rdap_cache/`, Windows `-Cache`) für wiederholte Batch-/Matrix-Abfragen (`⚡ RDAP-Cache: X Treffer · Y neu geladen`); `--cache-clear` leert den Cache sofort.
- **`--compact` / `-c`:** Zeigt bei Batch-Abfragen (`domq-set`, `domq-all`, `domq-combo`, `domq-file`, `domq-fav`, `domq-typo`, `domq-social`) einen kompakten, einzeiligen Fortschrittsbalken.
- **`--live`:** Erzwingt die Live-Statuszeile auch in nicht-interaktiven Umgebungen oder bei umgeleiteter Ausgabe.
- **`--belegt` / `-Belegt`:** Blendet `BELEGT`-Meldungen in der Protokolldatei aus (im Terminal bleiben alle Meldungen sichtbar).
- **`--nolog` / `-NoLog`:** Deaktiviert die automatische Datei-Protokollierung unter `~/_/DomQuery/verlauf_<befehl>_YYYY-MM-DD_HH-MM-SS.log`.
- **Tab-Completion:** `domq-` + `Tab` gruppiert alle 52 öffentlichen Befehle übersichtlich nach den 5 Kategorien.


## 🌐 Web-Edition (`live.domquery.de`) vs. Terminal-CLI

![live.domquery.de vs. MKIT-DomQuery CLI](https://raw.githubusercontent.com/Only4Demo/MKIT-DomQuery/main/assets/web-vs-cli.svg)

## 📄 Lizenz

Dieses Projekt steht unter der **MIT-Lizenz** (siehe Datei [`LICENSE`](LICENSE)).


> **🛡️ Kein Support & Haftungsausschluss („AS IS“):** Dieses Projekt ist ein privates Open-Source-Freizeitprojekt ohne kommerziellen Hintergrund. Kein Support · Bereitstellung 'AS IS' ohne Gewährleistung oder Haftung für Systemschäden (Nutzung auf eigene Gefahr). GitHub Issues/Discussions sind zur Wahrung einer **schmalen Angriffsfläche** deaktiviert. Details siehe [`SUPPORT.md`](SUPPORT.md), [`SHOWCASE.md`](SHOWCASE.md) & [`LICENSE`](LICENSE).

## ⚡ Offline-Fähigkeit & 15-Minuten-RDAP-Cache

- **100 % Offline (ohne Netzwerk):** Generatoren (`domq-combo`, `domq-gen`, `domq-th`, `domq-typo`), Logs & Auswertungen (`domq-fav`, `domq-history`, `domq-stats`, `domq-diff`, `domq-ui`, `domq-help`, `domq-rollback`) sowie `domq-test offline`.
- **15-Min-RDAP-Cache (`--cache` / `--cache-clear`):** Beschleunigt wiederholte Checks (`domq-check`, `domq-de`, `domq-all`, `domq-set`, `domq-file`, `domq-matrix`, `domq-expose`, `domq-info`) und schont Rate-Limits auf **macOS**, **Unix** & **Windows**.
- **Live-Verbindung nötig:** Echtzeit-Protokolle & externe Abfragen (`domq-dns`, `domq-ssl`, `domq-whois`, `domq-market`, `domq-social`, `domq-dpma`, `domq-price`, `domq-expire`, `domq-update`).


## Bedienungsanleitung & Dokumentation

- 📘 **[BEDIENUNGSANLEITUNG.md](BEDIENUNGSANLEITUNG.md)** – Anwenderhandbuch für **Installation**, **Alltags-Bedienung**, **Offline-Cache**, **Barrierefreiheit** sowie **Updates & Datensicherung**

## Transparenz, Green IT & Security

- 📊 **[TRANSPARENZ.md](TRANSPARENZ.md)** – Green IT & Energiebilanz, Bestandshardware & OpenCore Legacy Patcher (75–90 % Kostenersparnis), ehrlicher KI-Einsatz (EU AI Act Art. 50) & Security-by-Design

## 🖨️ Community-Merch & 3D-Druck-Vorlagen (`3d-print/`)
- Kostenlose STL-Vorlagen (`domq-laptop-badge.stl`, `domq-keychain.stl`, `domq-desk-plate.stl`) zum Selbstdrucken (2-Farben-Layer-Swap ab 1,2 mm).

## 🎨 Design- & Maskottchen-Evolution

Vom klassischen Pixel-Favicon (`favicon.ico`) über das erste Vektor-Signet (`favicon.svg`) und den Terminal-Block-Bot (`domq-relax`) bis zum heutigen offiziellen **DomQ-Bot**-Maskottchen (`assets/domq-mascot.svg`):

![MKIT-DomQuery Brand- und Maskottchen-Evolution (AI GENERATED)](./assets/brand-evolution.svg)

<p align="center"><img src="./assets/domq-bot-ai-org.png" alt="DomQ-Bot 3D Studio-Edition (AI GENERATED)" width="220"></p>

> ## 🏗️ Architektur-Ausblick · Vom Open-Source-CLI zur internen Blueprint-Suite

**MKIT-DomQuery** bildet den frei zugänglichen Open-Source-Kern (MIT-Lizenz, 0 €). Darauf aufbauend existiert eine erweiterte interne **Architecture & Portfolio Blueprint-Umgebung** (automatisierte Batch-Pipelines, Multi-Domain-Governance, Audit-Matrix & Release-Orchestrierung), die im Rahmen von **Fachgesprächen, Architektur-Reviews oder Entscheider-Demos** gerne live vorgestellt wird – rein nicht-kommerziell und im persönlichen Austausch (Kontakt via [DomQuery.de/#impressum](https://domquery.de), Stichwort `Architecture-Walkthrough` · *kein technisches Support-Postfach*).

**♿ Barrierefreiheit & Inklusion (A11y):** Entwickelt mit Fokus auf zugängliche Bedienung für Menschen mit Seheinschränkungen oder motorischen Handicaps – vollständige Tastatur-Navigation ohne Mauszwang (`Tab`, `↑`/`↓`), Screenreader-taugliche Klartext- & `--json`-Ausgaben, Unterstützung des [`NO_COLOR`](https://no-color.org)-Standards sowie kontraststarke Farbschemata.

> **⌨️ Durchdachte Bedienbarkeit (CLI & Web-Showcase):** Im Terminal stehen Tab-Completion, interaktive Auswahlmenüs (`domq-ui`) sowie einheitliche Flags (`--help`, `--compact`, `--detail`, `--json`, `--cache`, `--nolog`) bereit. Im Web-Showcase (`demo-domq.html`) lassen sich alle 52 öffentlichen Befehle bequem per Suchfilter, Kategorie-Tabs sowie direkt mit den **Pfeiltasten (`↑` / `↓`)** durchblättern.
