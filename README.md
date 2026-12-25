![MKIT-DomQuery Mascot](./assets/domq-mascot.svg)

# 🌐 MKIT-DomQuery (`DomQuery.de`)

> **🤖 Transparenzhinweis gemäß EU AI Act (Verordnung (EU) 2024/1689, Art. 50):**  
> Dieses Software-Toolkit, die zugehörigen Installationsskripte sowie die Dokumentation wurden unter Einsatz von Künstlicher Intelligenz (**AI GENERATED**) entwickelt, strukturiert und dokumentiert. **Verwende Code mit Vorsicht.**

Plattformübergreifendes Terminal-Toolkit zur schnellen Domain-Verfügbarkeitsprüfung über offizielle **RDAP-Schnittstellen** (sowie WHOIS/TCP-Fallback für `.eu`) – inklusive **vollem Umlaut-/IDN-Support** (`ä`, `ö`, `ü`, `ß` via Punycode `xn--...`).

Zentrale Installation unter `~/.domquery/` (bzw. `%USERPROFILE%\.domquery\`) mit automatischer Bereinigung alter Versionen und merkbarem Quellpfad (`.source_path`) für Updates direkt vom NAS oder lokalen Ordnern.

Kompatibel mit:
* **macOS:** Zsh (`/bin/zsh`), Apple-Bash 3.2 (`/bin/bash`), Homebrew (`brew`) & MacPorts (`port`)
* **Linux:** Ubuntu, Debian, Linux Mint, Mageia, Kali Linux & ChromeOS (Crostini Linux) *(für `.eu` ggf. `sudo apt install whois`)*
* **Windows:** PowerShell 5.1 & PowerShell 7+ (nativ ohne Zusatztools)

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
## 🛠 Befehlsübersicht nach Kategorien (41 Befehle)

> **Schnellnavigation:**  
> [🌐 Domain-Checks (11)](#kat-checks) · [🛡️ Analyse & Sicherheit (11)](#kat-analyse) · [🧬 Generator & Serien (3)](#kat-generator) · [👁️ Watchlist & Automation (4)](#kat-watchlist) · [⚙️ Verwaltung & System (12)](#kat-system)

---

<a id="kat-checks"></a>
### 🌐 Domain-Checks (11)

| Nr. | Befehl & Parameter | Beschreibung | Beispiel-Aufruf |
| :--- | :--- | :--- | :--- |
| **1** | **`domq-aimg`** `<domain\|prompt> [--style ...]` | *(macOS Apple Silicon)* KI-gestützte Marken- & Logo-Visualisierung für Domains | `domq-aimg domquery.de` |
| **2** | **`domq-all`** `<domain1.tld> [domain2 ...]` | Prüft beliebige Endungen via RDAP & WHOIS | `domq-all mysamplename.com mysamplename.eu mysamplename.ai` |
| **3** | **`domq-bdio`** `[domain]` | Marken-Entwurf / Brand Draft I/O (erzeugt sofortige SVG- & HTML-Vorschau) | `domq-bdio mysamplename.de` |
| **4** | **`domq-card`** `<domain> [--theme dark\|light\|minimal\|gold] [--vcard] [--name ...] [--email ...] [--phone ...] [--org ...]` | 85×55 mm Visitenkarten-Entwurf (SVG/PNG/PDF + vCard-3.0-QR-Rückseite) | `domq-card domquery.de --theme gold --vcard` |
| **5** | **`domq-check`** `<name> [--social] [--typo] [--full]` | All-in-One Schnell-Check für DACH-Set, Preise, DNS, Marken, Social & Typosquatting | `domq-check mysamplename --full` |
| **6** | **`domq-de`** `<name1[.de]> [name2 ...]` | Prüft `.de`-Domains via DENIC RDAP (inkl. `redemptionPeriod`-Auto-Fav) | `domq-de mysamplename beispiel.de` |
| **7** | **`domq-expose`** `<domain1> [domain2] [domain3]` | Erstellt ein kompaktes Pitch-Exposé (max. 3 Domains) inkl. Bewertung & Marktcheck | `domq-expose mysamplename.de mysamplename.ai` |
| **8** | **`domq-file`** `<datei.txt> [--all] [--delay <sek>]` | Prüft Domain-Listen aus Textdateien inkl. Export | `domq-file ~/Desktop/ideen.txt --all` |
| **9** | **`domq-market`** `<domain1.tld> [domain2 ...] [--open]` | Prüft Marktplatz- & Handelsstatus sowie Marken-/Listing-Signale einer Domain | `domq-market mysamplename.de` |
| **10** | **`domq-matrix`** `<name1> <name2> [name3 ...] [--tlds ...] [--social]` | Vergleicht mehrere Wunschnamen (max. 8) als kompakte Verfügbarkeits- & Social-Matrix | `domq-matrix mysamplename musterdomain --social` |
| **11** | **`domq-set`** `[--dach\|--tech\|--biz\|--short\|--all\|...] <name1> [...]` | Prüft TLD-Sets (Standard, DACH, Tech, Business, Short, All = 35 TLDs) | `domq-set --dach mysamplename` |

---

<a id="kat-analyse"></a>
### 🛡️ Analyse & Sicherheit (11)

| Nr. | Befehl & Parameter | Beschreibung | Beispiel-Aufruf |
| :--- | :--- | :--- | :--- |
| **12** | **`domq-dns`** `<domain1.tld> [domain2 ...] [--audit]` | Prüft DNS-Records (A, AAAA, MX, NS) & Mail-/Web-Security-Header (`--audit`) | `domq-dns domquery.de --audit` |
| **13** | **`domq-dpma`** `<marke1> [marke2 ...] [--all] [--open]` | Marken- & Registerrecherche für DPMA (DE), EUIPO (EU), WIPO (Int.) & Handelsregister | `domq-dpma mysamplename --all --open` |
| **14** | **`domq-info`** `<domain1[.de\|.tld]> [domain2 ...]` | Zeigt RDAP-Status, Zeitstempel und Nameserver an | `domq-info domquery.de denic.de` |
| **15** | **`domq-price`** `[--dach\|--tech\|--biz\|--short\|--all\|...] <tld\|domain>` | Vergleicht DE/EU-Marktpreise (EUR) und US-Richtwerte (USD) | `domq-price de com eu io ai` |
| **16** | **`domq-qr`** `<domain\|url> [--svg <datei.svg>] [--open]` | Rendert einen scannbaren Unicode-QR-Code direkt im Terminal (inkl. Quishing-Hinweis) | `domq-qr https://domquery.de` |
| **17** | **`domq-score`** `<name\|domain>` | Berechnet den Marken- & Domain-Readiness-Score (0–100 Punkte) mit Balkendiagramm | `domq-score mysamplename.de` |
| **18** | **`domq-social`** `<name1\|@handle> [name2 ...]` | Prüft Social-Media-Handles auf GitHub, Instagram, X, TikTok, YouTube, Reddit & LinkedIn | `domq-social domquery @mysamplename` |
| **19** | **`domq-ssl`** `<domain1.tld> [domain2 ...] [--audit]` | Prüft HTTP→HTTPS Redirect-Kette, TLS-Protokoll/Cipher, CA-Aussteller, SANs & Restlaufzeit | `domq-ssl domquery.de github.com` |
| **20** | **`domq-trace`** `<domain.tld>` | Visualisiert den Auflösungspfad (IDN/Punycode → Root → TLD → Auth-NS → TLS/HTTP) | `domq-trace domquery.de` |
| **21** | **`domq-typo`** `<domain1.tld> [domain2 ...] [--limit <n>]` | Prüft Typosquatting- & Phishing-Varianten (Dreher, Auslassungen, Tastatur-Nachbarn) | `domq-typo domquery.de --limit 25` |
| **22** | **`domq-whois`** `<domain1.tld> [domain2 ...] [--expiry] [--raw]` | Klassischer Port-43-WHOIS-Lookup (inkl. Registrar, Ablaufdatum, DNSSEC & RDAP-Fallback) | `domq-whois domquery.de --expiry` |

---

<a id="kat-generator"></a>
### 🧬 Generator & Serien (3)

| Nr. | Befehl & Parameter | Beschreibung | Beispiel-Aufruf |
| :--- | :--- | :--- | :--- |
| **23** | **`domq-combo`** `"<w1,w2>" "<w3,w4>" "<tld>" [--all] [--delay <sek>]` | Kombiniert Wortlisten und prüft alle Varianten | `domq-combo "smart,cloud,pro" "app,hub,lab" "de"` |
| **24** | **`domq-gen`** `<länge> [anzahl] [tld] [--word <stamm>] [--real] [--check]` | Generiert deutsche/englische Wörter (`de_words.txt` / `en_words.txt` via `--en`), Kunstwörter oder ICAO/DIN-Codes | `domq-gen --word dom 10 de --check` |
| **25** | **`domq-th`** `"<präfix>" "<suffix>" "<tld>" [--all] [--delay <sek>]` | Serienabfrage mit Fortschritt und Export nach `~/_/DomQuery` | `domq-th "{{a..z},{0..9}}" "th" "de"` |

---

<a id="kat-watchlist"></a>
### 👁️ Watchlist & Automation (4)

| Nr. | Befehl & Parameter | Beschreibung | Beispiel-Aufruf |
| :--- | :--- | :--- | :--- |
| **26** | **`domq-diff`** `[--watch\|--reset] [name1 ...]` | Vergleicht aktuelle Prüfungen mit früheren Läufen & zeigt neu freie/belegte Domains | `domq-diff --watch` |
| **27** | **`domq-expire`** `[TAGE] [--all] [--json]` | Expiry- & Drop-Radar für Watchlist-Domains via RDAP & WHOIS-Fallback | `domq-expire 30 --all` |
| **28** | **`domq-export`** `<csv\|json\|md\|html\|pdf> <domq-befehl ...>` | Speichert Prüfergebnisse als CSV, JSON, Markdown, HTML-Pitch-Report oder PDF nach `~/_/DomQuery` | `domq-export html domq-set mysamplename` |
| **29** | **`domq-fav`** `<add\|list\|check\|watch\|schedule\|unschedule\|del\|clear> [domain ...]` | Verwaltet & prüft deine dauerhafte Domain-Merkliste (`favorites.txt`) | `domq-fav add wunschname.de && domq-fav check` |

---

<a id="kat-system"></a>
### ⚙️ Verwaltung & System (12)

| Nr. | Befehl & Parameter | Beschreibung | Beispiel-Aufruf |
| :--- | :--- | :--- | :--- |
| **30** | **`domq-help`** | Zeigt die farbige Befehlsübersicht im Terminal | `domq-help` |
| **31** | **`domq-history`** `[suchbegriff\|--free\|--open]` | Durchsucht & filtert lokale Prüfverläufe nach freien Domains oder öffnet den Ordner | `domq-history --free` |
| **32** | **`domq-relax`** `[--game\|--blocks]` | ANSI-Blockgrafik-Screensaver (`▀▄█░▒▓`), TLD-Catcher & Domain-Stacker Block-Puzzle | `domq-relax --game` |
| **33** | **`domq-release`** `<version> [nachricht]` | *(Entwicklungs-Mac)* Aktualisiert Version/Doku, baut, testet, pusht & archiviert | `domq-release v4.41.7 "Doku-Update"` |
| **34** | **`domq-rollback`** `[version]` | Listet GitHub-Tags auf oder setzt auf eine frühere Version zurück | `domq-rollback v4.41.6` |
| **35** | **`domq-sha256`** `[text] [--avalanche] [--file <pfad>] [--self]` | Demonstriert den SHA-256-Algorithmus (5 Phasen & Avalanche-Effekt) & prüft Toolkit-Integrität | `domq-sha256 mysamplename.de --avalanche` |
| **36** | **`domq-stats`** `[--export\|--reset]` | Zeigt lokale Nutzungs-, Treffer- & Befehlsstatistiken aus den Protokollen | `domq-stats` |
| **37** | **`domq-test`** `[basisname\|--live [befehl1 ...\|--all]\|--log]` | Führt den automatischen Selbsttest & Live-Tests über alle 41 Befehle aus | `domq-test mysamplename` |
| **38** | **`domq-ui`** | Interaktives 2-Ebenen-Terminal-Menü (9 Kombi-Workflows & alle 41 Befehle in 5 Kategorien) | `domq-ui` |
| **39** | **`domq-uninstall`** `[-Purge\|--purge]` | Entfernt `~/.domquery/` & Profil-Einträge (mit `--purge` auch Logs) | `domq-uninstall` |
| **40** | **`domq-update`** `[/pfad\|--github\|-Github]` | Aktualisiert das Toolkit vom NAS/lokalen Ordner oder GitHub (inkl. SHA256-Check) | `domq-update` |
| **41** | **`domq-version`** | Zeigt die installierte Toolkit-Version an | `domq-version` |

## 🛠 Befehlsübersicht nach Kategorien (41 Befehle)

> **Schnellnavigation:**  
> [🌐 Domain-Checks (11) · 🛡️ Analyse & Sicherheit (9) · 🧬 Generator & Serien (4) · 👁️ Watchlist & Automation (5) · ⚙️ Verwaltung & System (12)](#kat-system)

---

<a id="kat-checks"></a>
### 🌐 Domain-Checks (11)

| Nr. | Befehl & Parameter | Beschreibung | Beispiel-Aufruf |
| :--- | :--- | :--- | :--- |
| **1** | **`domq-all`** `<domain1.tld> [domain2 ...]` | Prüft beliebige Endungen via RDAP & WHOIS | `domq-all mysamplename.com mysamplename.eu mysamplename.ai` |
| **2** | **`domq-check`** `<name> [--social] [--typo] [--full]` | All-in-One Schnell-Check für DACH-Set, Preise, DNS, Marken, Social & Typosquatting | `domq-check mysamplename --full` |
| **3** | **`domq-de`** `<name1[.de]> [name2 ...]` | Prüft `.de`-Domains via DENIC RDAP (inkl. `redemptionPeriod`-Auto-Fav) | `domq-de mysamplename beispiel.de` |
| **4** | **`domq-bdio`** `[domain]` | Marken-Entwurf / Brand Draft I/O (erzeugt sofortige SVG- & HTML-Vorschau) | `domq-bdio mysamplename.de` |
| **4b** | **`domq-card`** `<domain>` `[--theme dark|light|minimal|gold] [--theme dark|light|minimal|gold] [--vcard] [--name ...] [--email ...] [--phone ...] [--org ...]` | 85×55 mm Visitenkarten-Entwurf (SVG/PNG/PDF + vCard-3.0-QR-Rückseite) | `domq-card domquery.de --theme gold --vcard` |
| **5** | **`domq-expose`** `<domain1> [domain2] [domain3]` | Erstellt ein kompaktes Pitch-Exposé (max. 3 Domains) inkl. Bewertung & Marktcheck | `domq-expose mysamplename.de mysamplename.ai` |
| **6** | **`domq-file`** `<datei.txt> [--all] [--delay <sek>]` | Prüft Domain-Listen aus Textdateien inkl. Export | `domq-file ~/Desktop/ideen.txt --all` |
| **7** | **`domq-market`** `<domain1.tld> [domain2 ...]` | Prüft Marktplatz- & Handelsstatus sowie Marken-/Listing-Signale einer Domain | `domq-market mysamplename.de` |
| **8** | **`domq-matrix`** `<name1> <name2> [name3 ...] [--tlds ...] [--social]` | Vergleicht mehrere Wunschnamen (max. 8) als kompakte Verfügbarkeits- & Social-Matrix | `domq-matrix mysamplename musterdomain --social` |
| **9** | **`domq-set`** `[--dach|--tech|--biz|--short|--all|...] <name1> [...]` | Prüft TLD-Sets (Standard, DACH, Tech, Business, Short, All = 35 TLDs) | `domq-set --dach mysamplename` |

---

<a id="kat-analyse"></a>
### 🛡️ Analyse & Sicherheit (9)

| Nr. | Befehl & Parameter | Beschreibung | Beispiel-Aufruf |
| :--- | :--- | :--- | :--- |
| **10** | **`domq-dns`** `<domain1.tld> [domain2 ...] [--audit]` | Prüft DNS-Records (A, AAAA, MX, NS) & Mail-/Web-Security-Header (`--audit`) | `domq-dns domquery.de --audit` |
| **11** | **`domq-dpma`** `<marke1> [marke2 ...] [--all] [--open]` | Marken- & Registerrecherche für DPMA (DE), EUIPO (EU), WIPO (Int.) & Handelsregister | `domq-dpma mysamplename --all --open` |
| **12** | **`domq-info`** `<domain1[.de|.tld]> [domain2 ...]` | Zeigt RDAP-Status, Zeitstempel und Nameserver an | `domq-info domquery.de denic.de` |
| **13** | **`domq-price`** `[--dach|--tech|--biz|--short|--all|...] <tld|domain>` | Vergleicht DE/EU-Marktpreise (EUR) und US-Richtwerte (USD) | `domq-price de com eu io ai` |
| **14** | **`domq-social`** `<name1|@handle> [name2 ...]` | Prüft Social-Media-Handles auf GitHub, Instagram, X, TikTok, YouTube, Reddit & LinkedIn | `domq-social domquery @mysamplename` |
| **15** | **`domq-ssl`** `<domain1.tld> [domain2 ...] [--audit]` | Prüft HTTP→HTTPS Redirect-Kette, TLS-Protokoll/Cipher, CA-Aussteller, SANs & Restlaufzeit | `domq-ssl domquery.de github.com` |
| **16** | **`domq-typo`** `<domain1.tld> [domain2 ...] [--limit <n>]` | Prüft Typosquatting- & Phishing-Varianten (Dreher, Auslassungen, Tastatur-Nachbarn) | `domq-typo domquery.de --limit 25` |
| **17** | **`domq-whois`** `<domain1.tld> [domain2 ...] [--expiry] [--raw]` | Klassischer Port-43-WHOIS-Lookup (inkl. Registrar, Ablaufdatum, DNSSEC & RDAP-Fallback) | `domq-whois domquery.de --expiry` |

---

<a id="kat-generator"></a>
### 🧬 Generator & Serien (4)

| Nr. | Befehl & Parameter | Beschreibung | Beispiel-Aufruf |
| :--- | :--- | :--- | :--- |
| **18** | **`domq-combo`** `"<w1,w2>" "<w3,w4>" "<tld>" [--all] [--delay <sek>]` | Kombiniert Wortlisten und prüft alle Varianten | `domq-combo "smart,cloud,pro" "app,hub,lab" "de"` |
| **19** | **`domq-gen`** `<länge> [anzahl] [tld] [--word <stamm>] [--real] [--check]` | Generiert deutsche/englische Wörter (`de_words.txt` / `en_words.txt` via `--en`), Kunstwörter oder ICAO/DIN-Codes | `domq-gen --word dom 10 de --check` |
| **20** | **`domq-th`** `"<präfix>" "<suffix>" "<tld>" [--all] [--delay <sek>]` | Serienabfrage mit Fortschritt und Export nach `~/_/DomQuery` | `domq-th "{{a..z},{0..9}}" "th" "de"` |

---

<a id="kat-watchlist"></a>
### 👁️ Watchlist & Automation (5)

| Nr. | Befehl & Parameter | Beschreibung | Beispiel-Aufruf |
| :--- | :--- | :--- | :--- |
| **21** | **`domq-diff`** `[--watch|--reset] [name1 ...]` | Vergleicht aktuelle Prüfungen mit früheren Läufen & zeigt neu freie/belegte Domains | `domq-diff --watch` |
| **22** | **`domq-expire`** `[TAGE] [--all] [--json]` | Expiry- & Drop-Radar für Watchlist-Domains via RDAP & WHOIS-Fallback | `domq-expire 30 --all` |
| **23** | **`domq-export`** `<csv|json|md|html|pdf> <domq-befehl ...>` | Speichert Prüfergebnisse als CSV, JSON, Markdown, HTML-Pitch-Report oder PDF nach `~/_/DomQuery` | `domq-export html domq-set mysamplename` |
| **24** | **`domq-fav`** `<add|list|check|watch|schedule|unschedule|del|clear> [domain ...]` | Verwaltet & prüft deine dauerhafte Domain-Merkliste (`favorites.txt`) | `domq-fav add wunschname.de && domq-fav check` |

---

<a id="kat-system"></a>
### ⚙️ Verwaltung & System (12)

| Nr. | Befehl & Parameter | Beschreibung | Beispiel-Aufruf |
| :--- | :--- | :--- | :--- |
| **25** | **`domq-help`** | Zeigt die farbige Befehlsübersicht im Terminal | `domq-help` |
| **26** | **`domq-history`** `[suchbegriff|--free|--open]` | Durchsucht & filtert lokale Prüfverläufe nach freien Domains oder öffnet den Ordner | `domq-history --free` |
| **27** | **`domq-release`** `<version> [nachricht]` | *(Entwicklungs-Mac)* Aktualisiert Version/Doku, baut, testet, pusht & archiviert | `domq-release v4.32.7 "Doku-Update"` |
| **28** | **`domq-rollback`** `[version]` | Listet GitHub-Tags auf oder setzt auf eine frühere Version zurück | `domq-rollback v4.32.6` |
| **29** | **`domq-stats`** `[--export|--reset]` | Zeigt lokale Nutzungs-, Treffer- & Befehlsstatistiken aus den Protokollen | `domq-stats` |
| **30** | **`domq-test`** `[basisname|--live [befehl1 ...|--all]|--log]` | Führt den automatischen Selbsttest (37 Prüfungen) & Live-Tests aus | `domq-test mysamplename` |
| **31** | **`domq-ui`** | Interaktives 2-Ebenen-Terminal-Menü (9 Kombi-Workflows & alle 41 Befehle in 5 Kategorien) | `domq-ui` |
| **32** | **`domq-uninstall`** `[-Purge|--purge]` | Entfernt `~/.domquery/` & Profil-Einträge (mit `--purge` auch Logs) | `domq-uninstall` |
| **33** | **`domq-update`** `[/pfad|--github|-Github]` | Aktualisiert das Toolkit vom NAS/lokalen Ordner oder GitHub (inkl. SHA256-Check) | `domq-update` |
| **34** | **`domq-version`** | Zeigt die installierte Toolkit-Version an | `domq-version` |
| **35** | **`domq-relax`** `[--game]` | ANSI-Blockgrafik-Screensaver (`▀▄█░▒▓`), TLD-Catcher & Domain-Stacker Block-Puzzle | `domq-relax --game` |

---

### ⚡ Globale Flags, RDAP-Cache & Fortschrittsanzeige (`--cache` / `--compact` / `--live` / `--belegt` / `--nolog`)

- **`--cache` & `--cache-clear`:** Aktiviert einen lokalen **15-Minuten-RDAP-Cache** (`~/.domquery/.rdap_cache/`, Windows `-Cache`) für wiederholte Batch-/Matrix-Abfragen (`⚡ RDAP-Cache: X Treffer · Y neu geladen`); `--cache-clear` leert den Cache sofort.
- **`--compact` / `-c`:** Zeigt bei Batch-Abfragen (`domq-set`, `domq-all`, `domq-combo`, `domq-file`, `domq-fav`, `domq-typo`, `domq-social`) einen kompakten, einzeiligen Fortschrittsbalken.
- **`--live`:** Erzwingt die Live-Statuszeile auch in nicht-interaktiven Umgebungen oder bei umgeleiteter Ausgabe.
- **`--belegt` / `-Belegt`:** Blendet `BELEGT`-Meldungen in der Protokolldatei aus (im Terminal bleiben alle Meldungen sichtbar).
- **`--nolog` / `-NoLog`:** Deaktiviert die automatische Datei-Protokollierung unter `~/_/DomQuery/verlauf_<befehl>_YYYY-MM-DD_HH-MM-SS.log`.
- **Tab-Completion:** `domq-` + `Tab` gruppiert alle 41 Befehle übersichtlich nach den 5 Kategorien.


## 📄 Lizenz

Dieses Projekt steht unter der **MIT-Lizenz** (siehe Datei [`LICENSE`](LICENSE)).


> **🛡️ Kein Support & Haftungsausschluss („AS IS“):** Dieses Projekt ist ein privates Open-Source-Freizeitprojekt ohne kommerziellen Hintergrund. Kein Support · Bereitstellung 'AS IS' ohne Gewährleistung oder Haftung für Systemschäden (Nutzung auf eigene Gefahr). GitHub Issues/Discussions sind zur Wahrung einer **schmalen Angriffsfläche** deaktiviert. Details siehe [`SUPPORT.md`](SUPPORT.md), [`SHOWCASE.md`](SHOWCASE.md) & [`LICENSE`](LICENSE).

## ⚡ Offline-Fähigkeit & 15-Minuten-RDAP-Cache

- **100 % Offline (ohne Netzwerk):** Generatoren (`domq-combo`, `domq-gen`, `domq-th`, `domq-typo`), Logs & Auswertungen (`domq-fav`, `domq-history`, `domq-stats`, `domq-diff`, `domq-ui`, `domq-help`, `domq-rollback`) sowie `domq-test --offline`.
- **15-Min-RDAP-Cache (`--cache` / `--cache-clear`):** Beschleunigt wiederholte Checks (`domq-check`, `domq-de`, `domq-all`, `domq-set`, `domq-file`, `domq-matrix`, `domq-expose`, `domq-info`) und schont Rate-Limits auf **macOS**, **Unix** & **Windows**.
- **Live-Verbindung nötig:** Echtzeit-Protokolle & externe Abfragen (`domq-dns`, `domq-ssl`, `domq-whois`, `domq-market`, `domq-social`, `domq-dpma`, `domq-price`, `domq-expire`, `domq-update`).


## Transparenz, Green IT & Security

- 📊 **[TRANSPARENZ.md](TRANSPARENZ.md)** – Green IT & Energiebilanz, ehrlicher KI-Einsatz (EU AI Act Art. 50), Technologie-Stack & Security-by-Design

## 🖨️ Community-Merch & 3D-Druck-Vorlagen (`3d-print/`)
- Kostenlose STL-Vorlagen (`domq-laptop-badge.stl`, `domq-keychain.stl`, `domq-desk-plate.stl`) zum Selbstdrucken (2-Farben-Layer-Swap ab 1,2 mm).

## 🎨 Design- & Maskottchen-Evolution

Vom klassischen Pixel-Favicon (`favicon.ico`) über das erste Vektor-Signet (`favicon.svg`) und den Terminal-Block-Bot (`domq-relax`) bis zum heutigen offiziellen **DomQ-Bot**-Maskottchen (`assets/domq-mascot.svg`):

![MKIT-DomQuery Brand- und Maskottchen-Evolution (AI GENERATED)](./assets/brand-evolution.svg)
