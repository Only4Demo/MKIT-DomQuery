# 🌐 MKIT-DomQuery (`DomQuery.de`)

> **🤖 Transparenzhinweis gemäß EU AI Act (Verordnung (EU) 2024/1689, Art. 50):**  
> Dieses Software-Toolkit, die zugehörigen Installationsskripte sowie die Dokumentation wurden unter Einsatz von Künstlicher Intelligenz (**AI GENERATED**) entwickelt, strukturiert und dokumentiert. **Verwende Code mit Vorsicht.**

Plattformübergreifendes Terminal-Toolkit zur schnellen Domain-Verfügbarkeitsprüfung über offizielle **RDAP-Schnittstellen** (sowie WHOIS/TCP-Fallback für `.eu`) – inklusive **vollem Umlaut-/IDN-Support** (`ä`, `ö`, `ü`, `ß` via Punycode `xn--...`).

Zentrale Installation unter `~/.domquery/` (bzw. `%USERPROFILE%\.domquery\`) mit automatischer Bereinigung alter Versionen und merkbarem Quellpfad (`.source_path`) für Updates direkt vom NAS oder lokalen Ordnern.

Kompatibel mit:
* **macOS:** Zsh (`/bin/zsh`), Apple-Bash 3.2 (`/bin/bash`), Homebrew (`brew`) & MacPorts (`port`)
* **Linux:** Ubuntu, Debian, Linux Mint, Mageia & Kali Linux *(für `.eu` ggf. `sudo apt install whois`)*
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
# Einmalig in /opt/local/etc/macports/sources.conf eintragen:
# https://github.com/Only4Demo/macports-mkit-domquery.git [nosync]
sudo port sync && sudo port install mkit-domquery && domquery-setup
```

**macOS & Linux (Git):**
```bash
git clone https://github.com/Only4Demo/MKIT-DomQuery.git /tmp/MKIT-DomQuery && bash /tmp/MKIT-DomQuery/install.sh && rm -rf /tmp/MKIT-DomQuery
```
**Windows (PowerShell):**
```powershell
git clone https://github.com/Only4Demo/MKIT-DomQuery.git "$env:TEMP\MKIT-DomQuery"; & "$env:TEMP\MKIT-DomQuery\install.ps1"; Remove-Item "$env:TEMP\MKIT-DomQuery" -Recurse -Force
```

### Option B: Vom NAS oder lokalen Ordner

### macOS & Linux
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
> - **macOS & Linux:** `git clone https://github.com/Only4Demo/MKIT-DomQuery.git /tmp/MKIT-DomQuery && bash /tmp/MKIT-DomQuery/install.sh && rm -rf /tmp/MKIT-DomQuery && source ~/.zshrc`
> - **Windows (PowerShell):** `$u="https://github.com/Only4Demo/MKIT-DomQuery/archive/refs/heads/main.zip";$z="$env:TEMP\mkit_dq.zip";$d="$env:TEMP\mkit_dq";Invoke-WebRequest $u -OutFile $z;Expand-Archive $z $d -Force;& "$d\MKIT-DomQuery-main\install.ps1";Remove-Item $z,$d -Recurse -Force;. $PROFILE`

## 🧹 Deinstallation (domq-uninstall)

- **Über das Toolkit (alle Plattformen):** `domq-uninstall` entfernt `~/.domquery/` sowie alle Profil-Einträge (deine Protokolle & Exports unter `~/_/DomQuery/` bleiben erhalten). Mit `domq-uninstall --purge` (Windows: `domq-uninstall -Purge`) werden auch die Logdateien gelöscht.
- **Standalone (falls das Toolkit nicht geladen ist):** `bash uninstall.sh` (macOS/Linux) bzw. `powershell -ExecutionPolicy Bypass -File uninstall.ps1` (Windows).

## 🛠 Befehlsübersicht nach Kategorien (33 Befehle)


### 🌐  -> Domain-Checks (6)

| Nr. | Befehl & Funktion | Beispiel-Aufruf |
| :--- | :--- | :--- |
| **1** | **`domq-all`** `<domain1.tld> [domain2 ...]`<br>Prüft beliebige Endungen via RDAP & WHOIS | `domq-all meinefirma.com meinefirma.eu meinefirma.ai` |
| **2** | **`domq-check`** `<name> [--social] [--typo] [--full]`<br>All-in-One Schnell-Check für DACH-Set, Preise, DNS, Marken, Social & Typosquatting | `domq-check meinefirma --full` |
| **3** | **`domq-de`** `<name1[.de]> [name2 ...]`<br>Prüft .de-Domains via DENIC RDAP (inkl. redemptionPeriod-Auto-Fav) | `domq-de meinefirma beispiel.de` |
| **4** | **`domq-file`** `<datei.txt> [--all] [--delay <sek>]`<br>Prüft Domain-Listen aus Textdateien inkl. Export | `domq-file ~/Desktop/ideen.txt --all` |
| **5** | **`domq-expose / domq-market / domq-matrix`** `<name1> <name2> [name3 ...] [--tlds de,com,eu,io,ai] [--social]`<br>Vergleicht mehrere Wunschnamen als kompakte Verfügbarkeits- & Social-Matrix | `domq-expose / domq-market / domq-matrix novapulse cloudwerk --social` |
| **6** | **`domq-set`** `[--dach|--tech|--biz|--short|--short-modern|--eu-countries|--europe|--americas|--asia|--africa|--all] <name1> [name2 ...]`<br>Prüft TLD-Sets (Standard, DACH, Tech, Business, Short, All = 35 TLDs) | `domq-set --dach meinefirma` |

### 🛡️  -> Analyse & Sicherheit (8)

| Nr. | Befehl & Funktion | Beispiel-Aufruf |
| :--- | :--- | :--- |
| **7** | **`domq-dns`** `<domain1.tld> [domain2 ...]`<br>Prüft DNS-Records (A, AAAA, MX, NS) & SSL/TLS-Zertifikat | `domq-dns domquery.de` |
| **8** | **`domq-dpma`** `<marke1> [marke2 ...] [--open]`<br>Marken- & Registerrecherche für DPMA (DE), EUIPO (EU), WIPO (Int.) & Handelsregister | `domq-dpma meinefirma --all --open` |
| **9** | **`domq-info`** `<domain1[.de|.tld]> [domain2 ...]`<br>Zeigt RDAP-Status, Zeitstempel und Nameserver an | `domq-info domquery.de denic.de` |
| **10** | **`domq-price`** `[--dach|--tech|--biz|--short|--short-modern|--eu-countries|--europe|--americas|--asia|--africa|--all] <tld|domain>`<br>Vergleicht DE/EU-Marktpreise (EUR) und US-Richtwerte (USD) | `domq-price de com eu io ai` |
| **11** | **`domq-social`** `<name1|@handle> [name2 ...]`<br>Prüft Social-Media-Handles auf GitHub, Instagram, X, TikTok, YouTube, Reddit & LinkedIn | `domq-social domquery @meinefirma` |
| **12** | **`domq-ssl`** `<domain1.tld> [domain2 ...]`<br>Prüft HTTP->HTTPS Redirect-Kette, TLS-Protokoll/Cipher, CA-Aussteller, SANs & Zertifikats-Restlaufzeit | `domq-ssl domquery.de github.com` |
| **13** | **`domq-typo`** `<domain1.tld> [domain2 ...] [--limit <n>]`<br>Prüft Typosquatting- & Phishing-Varianten (Dreher, Auslassungen, Tastatur-Nachbarn) | `domq-typo domquery.de --limit 25` |
| **14** | **`domq-whois`** `<domain1.tld> [domain2 ...] [--raw]`<br>Klassischer Port-43-WHOIS-Lookup (inkl. Registrar, DNSSEC & RDAP-Fallback) | `domq-whois domquery.de github.com` |

### 🧬  -> Generator & Serien (3)

| Nr. | Befehl & Funktion | Beispiel-Aufruf |
| :--- | :--- | :--- |
| **15** | **`domq-combo`** `"<w1,w2>" "<w3,w4>" "<tld>" [--all] [--delay <sek>]`<br>Kombiniert Wortlisten und prüft alle Varianten | `domq-combo "smart,cloud,pro" "app,hub,lab" "de"` |
| **16** | **`domq-gen`** `<länge> [anzahl] [tld] [--word <stamm>] [--real] [--check]`<br>Generiert deutsche Kunstwörter oder Wortergänzungen & prüft sie | `domq-gen --word dom 10 de --check` |
| **17** | **`domq-th`** `"<präfix>" "<suffix>" "<tld>" [--all] [--delay <sek>]`<br>Serienabfrage mit Fortschritt und Export nach ~/_/DomQuery | `domq-th "{{a..z},{0..9}}" "th" "de"` |

### 👁️  -> Watchlist & Automation (4)

| Nr. | Befehl & Funktion | Beispiel-Aufruf |
| :--- | :--- | :--- |
| **18** | **`domq-diff`** `[--watch|--reset] [name1 ...]`<br>Vergleicht aktuelle Prüfungen mit früheren Läufen & zeigt neu freie/belegte Domains | `domq-diff --watch` |
| **19** | **`domq-expire`** `[TAGE] [--all] [--json]`<br>Expiry- & Drop-Radar für Watchlist-Domains via RDAP & WHOIS-Fallback | `domq-expire 30 --all` |
| **20** | **`domq-export`** `<csv|json|md|html> <domq-befehl ...>`<br>Speichert Prüfergebnisse als CSV, JSON, Markdown oder interaktiven HTML-Pitch-Report (inkl. Frei/Belegt-Filter) nach ~/_/DomQuery | `domq-export html domq-set meinefirma` |
| **21** | **`domq-fav`** `<add|list|check|watch|schedule|unschedule|del|clear> [domain ...]`<br>Verwaltet & prüft deine dauerhafte Domain-Merkliste (favorites.txt) | `domq-fav add wunschname.de && domq-fav check` |

### ⚙️  -> Verwaltung & System (10)

| Nr. | Befehl & Funktion | Beispiel-Aufruf |
| :--- | :--- | :--- |
| **22** | **`domq-help`**<br>Zeigt die farbige Befehlsübersicht im Terminal | `domq-help` |
| **23** | **`domq-history`** `[suchbegriff|--free|--open]`<br>Durchsucht lokale Protokolle (~/_/DomQuery/), listet freie Treffer (--free) & öffnet Log-Ordner | `domq-history --free` |
| **24** | **`domq-release`** `<version> [nachricht]`<br>*(Entwicklungs-Mac)* Aktualisiert Version/Doku, pusht & archiviert | `domq-release v3.9.1 "Release-Notiz"` |
| **25** | **`domq-rollback`** `[version]`<br>Listet GitHub-Tags auf oder setzt auf eine frühere Version zurück | `domq-rollback v3.9.1` |
| **26** | **`domq-stats`** `[--export|--reset]`<br>Zeigt lokale Nutzungs-, Treffer- & Befehlsstatistiken aus den Protokollen | `domq-stats` |
| **27** | **`domq-test`** `[basisname | --live [befehl1 befehl2 ...|--all|--list]]`<br>Führt Selbsttest aller Befehle inkl. Fehler-Detailausgabe aus | `domq-test meinprojekt` |
| **28** | **`domq-ui` (verschachteltes 2-Ebenen-Menü mit 9 Kombi-Workflows & allen 33 Befehlen in 5 Kategorien; Tipp: `domq-` + `Tab` gruppiert alle Befehle nach Kategorien)**<br>Interaktives Terminal-Menü für Checks, Pitch-Reports & Watchlist | `domq-ui` |
| **29** | **`domq-uninstall`** `[-Purge | --purge]`<br>Entfernt ~/.domquery/ & Profil-Einträge (mit --purge auch Logs) | `domq-uninstall` |
| **30** | **`domq-update`** `[/pfad | --github | -Github]`<br>Aktualisiert ~/.domquery/ vom NAS/lokal (mit automatischem GitHub-Fallback) | `domq-update` |
| **31** | **`domq-version`**<br>Zeigt die installierte Toolkit-Version an | `domq-version` |

**Globale Parameter & Auto-Protokollierung:** Alle Domain-Meldungen (`✅ FREI`, `❌ BELEGT`, `⚠️`, `❓`) werden automatisch in `~/_/DomQuery/verlauf_<befehl>_YYYY-MM-DD_HH-MM-SS.log` protokolliert. Mit **`--belegt`** (`-Belegt`) werden `BELEGT`-Meldungen nur in der Protokolldatei ausgeblendet (im Terminal bleiben alle Meldungen sichtbar), mit **`--nolog`** (`-NoLog`) wird die Datei-Protokollierung deaktiviert. Jeder Befehlsaufruf beginnt zudem mit einem optischen Prompt-Header (`▶ domq-...`) samt Trennlinie (ideal bei verketteten Befehlen) und endet – ebenso wie jede Logdatei – mit einem kompakten Vorbehalts- und Rechtshinweis auf diese Bestimmungen.

> **⚖️ Hinweis zum Marken- & Namensrecht (Haftungsausschluss):** Dieses Toolkit prüft ausschließlich die **technische Verfügbarkeit** von Domains über RDAP-, WHOIS- und DNS-Schnittstellen. Eine als `✅ FREI` gemeldete Domain kann dennoch gegen bestehende **Marken-, Unternehmens-, Namens- oder Titelrechte** verstoßen. Vor einer Registrierung oder geschäftlichen Nutzung sollte stets eine eigenständige Recherche in einschlägigen Registern (z. B. **DPMA**, **EUIPO**, **WIPO** sowie Handelsregister) erfolgen. Alle Angaben und Abfrageergebnisse erfolgen ohne Gewähr.

> **📡 Hinweis zu Registry-Schnittstellen, Preisen & Datenschutz:** Alle Abfragen erfolgen direkt vom lokalen Endgerät an die offiziellen RDAP-, WHOIS- und DNS-Server; es werden keinerlei Daten an den Entwickler übertragen (Protokolle verbleiben lokal unter `~/_/DomQuery/`). Bei Serienabfragen (`domq-combo`, `domq-th`, `domq-file`, `domq-gen`) sind die jeweiligen **Nutzungsbedingungen und Rate-Limits der Registries** eigenverantwortlich einzuhalten. Alle Preisangaben in `domq-price` sind **unverbindliche Markt-Richtwerte** ohne Gewähr.

---


**⏱ Hinweis zu Watchlist, Scheduler & Register-Links:** Automatisierte Prüfungen (`domq-fav watch` / `schedule`) respektieren Registry-Rate-Limits und bieten **keine Reservierungs- oder Dropcatching-Garantie**. Recherchen über `domq-dpma` öffnen öffentliche Register-Links und ersetzen keine anwaltliche Ähnlichkeitsrecherche (Phonetik, Waren-/Dienstleistungsklassen). Auch HTML-Pitch-Reports (`domq-export html`) unterliegen der Transparenzpflicht gemäß **EU AI Act (Art. 50)**.

### ⚙️ Multi-OS-Build, GitHub Actions CI & SHA256-Integrität (ab v4.17.0)

- **Single-Source-Build (`build.py`):** Erzeugt aus `domquery.zsh` automatisch die kompatiblen Varianten für macOS Bash 3.2 (`domquery.bash`) und Linux (`domquery_linux.bash`) inkl. Syntax-Check.
- **Automatisierte CI-Matrix:** Prüft jeden Push über GitHub Actions parallel auf **macOS**, **Ubuntu Linux** und **Windows PowerShell** (33 Befehle plattformübergreifend).
- **Kryptografische Update-Sicherheit (`SHA256SUMS`):** `domq-update` verifiziert alle 13 Toolkit-Dateien vor der Installation per SHA-256-Prüfsumme.

### 🧮 Marken- & Domain-Vergleichsmatrix in `domq-expose / domq-market / domq-matrix` (ab v4.14.0)

- **Mehrere Kandidaten nebeneinander:** Vergleicht beliebig viele Wunschnamen parallel über mehrere TLDs (`--tlds`, Standard: `de,com,eu,io,ai`).
- **Optionaler Social-Handle-Check (`--social`):** Prüft zusätzlich die Handle-Verfügbarkeit und bewertet die besten Gesamttreffer.

### 📜 Protokoll- & Treffer-Auswertung in `domq-history` (ab v4.13.0)

- **Alle freien Funde auf einen Blick (`--free`):** Extrahiert und dedupliziert sämtliche als `✅ FREI` gemeldeten Domains aus allen bisherigen Logdateien inkl. Fundzeitpunkt.
- **Verlauf, Volltextsuche & Finder/Explorer (`--open`):** Zeigt die letzten Prüfungen mit Treffer-Statistik, durchsucht Logs nach Stichwörtern oder öffnet `~/_/DomQuery/` direkt im Dateimanager.

### 📱 Social-Media-Handle-Check in domq-social (ab v4.10.0)

*   **7 Kern-Plattformen in Sekunden:** Prüft `@handle` gleichzeitig auf **GitHub**, **Instagram**, **X (Twitter)**, **TikTok**, **YouTube**, **Reddit** und **LinkedIn**.
*   **Smarte Eingabe:** Akzeptiert Markennamen (`meinefirma`), Handles (`@meinefirma`) oder Domains (`meinefirma.de`) und kennzeichnet Bot-Walls/Rate-Limits transparent zur manuellen Prüfung.

### 🔍 Typosquatting- & Phishing-Schutz-Check in domq-typo (ab v4.9.0)

- **Intelligente Varianten-Erzeugung:** Prüft Auslassungen, Buchstabendreher, Verdopplungen, Bindestrich-Varianten und Tastatur-Nachbarn (`--limit <n>`, Standard: 20).
- **Risiko-Bewertung:** Zeigt sofort registrierte Verwechslungsdomains (⚠️ Risiko) und freie Schutz-Domains (✅ Schutz möglich).

### 🛡 Erweiterter DNS-Audit in domq-dns (ab v4.8.0)

- **E-Mail- & Domain-Sicherheit:** Prüft neben SPF, DMARC & DKIM jetzt auch **CAA-Policy**, **MTA-STS** und **BIMI-Logo** (VMC/SVG).
- **Web-Security-Header:** Prüft HTTPS-Antwortheader auf **HSTS**, **CSP**, **X-Frame-Options** und **X-Content-Type-Options**.

### 🚦 Einheitliche Skript-Exit-Codes & HTTP-429-Backoff (ab v4.7.0)

- **Exit-Codes (`domq-de`, `domq-all`, `domq-set`, `domq-check`, `domq-combo`, `domq-th`, `domq-file`):** `0` = mindestens eine Domain frei (oder Erfolg), `1` = alle geprüften Domains belegt, `2` = technischer Fehler, ungültige Eingabe oder anhaltendes Rate-Limit.
- **Adaptiver HTTP-429-Retry:** Erkennt `Retry-After`-Header der Registries automatisch, kombiniert exponentielles Backoff (bis 4 Versuche, max. 15 s) mit Zufalls-Jitter und schont so Registry-Schnittstellen.

## 📄 Lizenz

Dieses Projekt steht unter der **MIT-Lizenz** (siehe Datei [`LICENSE`](LICENSE)).


## ⚡ Kompakte Fortschrittsanzeige (`--compact` / `--live`)
- **`--compact` / `-c`:** Zeigt bei Batch-Abfragen (`domq-set`, `domq-all`, `domq-combo`, `domq-file`, `domq-fav`, `domq-typo`, `domq-social`) einen kompakten, einzeiligen Fortschrittsbalken.
- **`--live`:** Erzwingt die Live-Statuszeile auch in nicht-interaktiven Umgebungen.
- **Projektstatus:** Siehe `ROADMAP.md`, `OFFENE_PUNKTE.md` und `MAENGELLISTE.md`.
