# MKIT-DomQuery Befehls-Glossar (52 öffentliche Befehle · v4.57.3)
Vollständige Referenz aller öffentlichen CLI-Befehle mit Aufruf-Syntax, Parametern, Kernfunktionen und Output-Modi (AI GENERATED · Ohne Gewähr).
## Schnellnavigation (A–Z)
[`domq`](#domq) · [`domq-all`](#domq-all) · [`domq-audit`](#domq-audit) · [`domq-bdio`](#domq-bdio) · [`domq-caa`](#domq-caa) · [`domq-card`](#domq-card) · [`domq-check`](#domq-check) · [`domq-combo`](#domq-combo) · [`domq-de`](#domq-de) · [`domq-diff`](#domq-diff) · [`domq-dns`](#domq-dns) · [`domq-dpma`](#domq-dpma) · [`domq-expire`](#domq-expire) · [`domq-export`](#domq-export) · [`domq-expose`](#domq-expose) · [`domq-fav`](#domq-fav) · [`domq-file`](#domq-file) · [`domq-gen`](#domq-gen) · [`domq-help`](#domq-help) · [`domq-history`](#domq-history) · [`domq-info`](#domq-info) · [`domq-init`](#domq-init) · [`domq-lab`](#domq-lab) · [`domq-mail`](#domq-mail) · [`domq-market`](#domq-market) · [`domq-matrix`](#domq-matrix) · [`domq-mcp`](#domq-mcp) · [`domq-price`](#domq-price) · [`domq-puny`](#domq-puny) · [`domq-qr`](#domq-qr) · [`domq-relax`](#domq-relax) · [`domq-release`](#domq-release) · [`domq-rollback`](#domq-rollback) · [`domq-score`](#domq-score) · [`domq-set`](#domq-set) · [`domq-sha256`](#domq-sha256) · [`domq-social`](#domq-social) · [`domq-ssl`](#domq-ssl) · [`domq-stats`](#domq-stats) · [`domq-sub`](#domq-sub) · [`domq-tech`](#domq-tech) · [`domq-test`](#domq-test) · [`domq-th`](#domq-th) · [`domq-top`](#domq-top) · [`domq-trace`](#domq-trace) · [`domq-typo`](#domq-typo) · [`domq-ui`](#domq-ui) · [`domq-uninstall`](#domq-uninstall) · [`domq-update`](#domq-update) · [`domq-version`](#domq-version) · [`domq-wayback`](#domq-wayback) · [`domq-whois`](#domq-whois)

---

### 1. `domq`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq [wunschname|1-4]`
- **Funktion:** Interaktives 4-Punkte-Schnellstart-Menü oder Direkt-Check (domq <name>)
- **Praxisbeispiel:** `domq`
- **Parameter & Flags:**
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 2. `domq-all`
- **Kategorie:** Domain-Checks
- **Aufruf:** `domq-all <Name> [--cache] [--compact] [--json]`
- **Funktion:** Universal-Check über Kern-TLDs (.de .com .eu .io .ai ...)
- **Praxisbeispiel:** `domq-all`
- **Parameter & Flags:**
  - `--cache`: Nutzt den lokalen 15-Minuten-RDAP-Cache
  - `--cache-clear`: Leert den lokalen 15-Minuten-RDAP-Cache sofort
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--live`: Erzwingt Live-Statuszeilen auch bei Umleitung
  - `--belegt`: Blendet BELEGT-Zeilen in der Logdatei aus
  - `--nolog`: Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 3. `domq-audit`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-audit <domain|url> [--detail|--compact|--demo|--json]`
- **Funktion:** Live-Website-Audit (100 Pkt.): HTTP/TTFB, Title/Desc-Länge, 1x H1, JSON-LD-Validierung, Security-Header & Alt-Texte
- **Praxisbeispiel:** `domq-audit domquery.de --demo`
- **Parameter & Flags:**
  - `--detail`: Erweiterte Detail- & Diagnose-Ausgabe
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--demo`: Deterministischer Offline-Demo-Modus ohne Netzwerklast
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 4. `domq-bdio`
- **Kategorie:** Domain-Checks
- **Aufruf:** `domq-bdio <Domain|Marke> [--open] [--clean]`
- **Funktion:** Brand Draft I/O: SVG-Logo & HTML-Markenblatt offline
- **Praxisbeispiel:** `domq-bdio mysamplename.de`
- **Parameter & Flags:**
  - `--open`: Öffnet erzeugte Dateien oder Register-Links direkt
  - `--clean`: Befehlsspezifische Option `--clean` für `domq-bdio`
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 5. `domq-caa`
- **Kategorie:** Analyse & Sicherheit
- **Aufruf:** `domq-caa <domain> [--compact] [--detail] [--demo] [--json]`
- **Funktion:** DNS-CAA-Zertifikatsaussteller-Policy (RFC 8659), Wildcard-Schutz & DANE/TLSA-Governance
- **Praxisbeispiel:** `domq-caa domquery.de --demo`
- **Parameter & Flags:**
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--detail`: Erweiterte Detail- & Diagnose-Ausgabe
  - `--demo`: Deterministischer Offline-Demo-Modus ohne Netzwerklast
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 6. `domq-card`
- **Kategorie:** Domain-Checks
- **Aufruf:** `domq-card <Domain> [--theme dark|light|minimal|gold] [--vcard] [--sheet] [--png] [--pdf]`
- **Funktion:** Visitenkarte 85x55 mm inkl. vCard-QR & DIN-A4-Bogen
- **Praxisbeispiel:** `domq-card mysamplename.de`
- **Parameter & Flags:**
  - `--theme`: Befehlsspezifische Option `--theme` für `domq-card`
  - `--name`: Befehlsspezifische Option `--name` für `domq-card`
  - `--role`: Befehlsspezifische Option `--role` für `domq-card`
  - `--email`: Befehlsspezifische Option `--email` für `domq-card`
  - `--phone`: Befehlsspezifische Option `--phone` für `domq-card`
  - `--org`: Befehlsspezifische Option `--org` für `domq-card`
  - `--vcard`: Befehlsspezifische Option `--vcard` für `domq-card`
  - `--sheet`: Befehlsspezifische Option `--sheet` für `domq-card`
  - `--png`: Befehlsspezifische Option `--png` für `domq-card`
  - `--pdf`: Befehlsspezifische Option `--pdf` für `domq-card`
  - `--clean`: Befehlsspezifische Option `--clean` für `domq-card`
  - `--open`: Öffnet erzeugte Dateien oder Register-Links direkt
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 7. `domq-check`
- **Kategorie:** Domain-Checks
- **Aufruf:** `domq-check <Name> [--social] [--typo] [--full]`
- **Funktion:** All-in-One Schnell-Check inkl. Social & Typo
- **Praxisbeispiel:** `domq-check`
- **Parameter & Flags:**
  - `--social`: Befehlsspezifische Option `--social` für `domq-check`
  - `--typo`: Befehlsspezifische Option `--typo` für `domq-check`
  - `--full`: Aktiviert den vollständigen All-in-One-Prüfumfang
  - `--cache`: Nutzt den lokalen 15-Minuten-RDAP-Cache
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--nolog`: Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 8. `domq-combo`
- **Kategorie:** Generator & Serien
- **Aufruf:** `domq-combo <Liste1> <Liste2> [--tld de,com]`
- **Funktion:** Zwei Wortlisten kombinieren & Verfügbarkeit prüfen
- **Praxisbeispiel:** `domq-combo`
- **Parameter & Flags:**
  - `--tld`: Befehlsspezifische Option `--tld` für `domq-combo`
  - `--cache`: Nutzt den lokalen 15-Minuten-RDAP-Cache
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--belegt`: Blendet BELEGT-Zeilen in der Logdatei aus
  - `--nolog`: Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 9. `domq-de`
- **Kategorie:** Domain-Checks
- **Aufruf:** `domq-de <Name> [--cache] [--compact] [--json]`
- **Funktion:** DENIC .de Schnell-Check via RDAP/WHOIS
- **Praxisbeispiel:** `domq-de`
- **Parameter & Flags:**
  - `--cache`: Nutzt den lokalen 15-Minuten-RDAP-Cache
  - `--cache-clear`: Leert den lokalen 15-Minuten-RDAP-Cache sofort
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--live`: Erzwingt Live-Statuszeilen auch bei Umleitung
  - `--belegt`: Blendet BELEGT-Zeilen in der Logdatei aus
  - `--nolog`: Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 10. `domq-diff`
- **Kategorie:** Watchlist & Automation
- **Aufruf:** `domq-diff <Domain> [--watch] [--json]`
- **Funktion:** DNS- & SSL-Snapshot vergleichen
- **Praxisbeispiel:** `domq-diff mysamplename.de`
- **Parameter & Flags:**
  - `--watch`: Befehlsspezifische Option `--watch` für `domq-diff`
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--nolog`: Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 11. `domq-dns`
- **Kategorie:** Analyse & Sicherheit
- **Aufruf:** `domq-dns <Domain> [--json] [--nolog]`
- **Funktion:** DNS-, Mail- (SPF/DMARC/DKIM) & HTTP-Header-Check
- **Praxisbeispiel:** `domq-dns mysamplename.de`
- **Parameter & Flags:**
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--nolog`: Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/

---

### 12. `domq-dpma`
- **Kategorie:** Analyse & Sicherheit
- **Aufruf:** `domq-dpma <Begriff> [--de] [--eu] [--ir] [--hr] [--open]`
- **Funktion:** Marken- & Register-Vorabcheck (DPMA/EUIPO/WIPO/HR)
- **Praxisbeispiel:** `domq-dpma`
- **Parameter & Flags:**
  - `--de`: Befehlsspezifische Option `--de` für `domq-dpma`
  - `--eu`: Befehlsspezifische Option `--eu` für `domq-dpma`
  - `--ir`: Befehlsspezifische Option `--ir` für `domq-dpma`
  - `--hr`: Befehlsspezifische Option `--hr` für `domq-dpma`
  - `--open`: Öffnet erzeugte Dateien oder Register-Links direkt
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 13. `domq-expire`
- **Kategorie:** Watchlist & Automation
- **Aufruf:** `domq-expire [TAGE] [--all] [--json]`
- **Funktion:** Ablauf-Radar für Watchlist-Domains (Standard <= 60 Tage)
- **Praxisbeispiel:** `domq-expire`
- **Parameter & Flags:**
  - `--all`: Erweitert die Prüfung auf alle TLDs bzw. Register
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 14. `domq-export`
- **Kategorie:** Watchlist & Automation
- **Aufruf:** `domq-export <html|pdf|csv|json|md> <Quelle|Domain> [--open]`
- **Funktion:** Pitch-Report exportieren
- **Praxisbeispiel:** `domq-export`
- **Parameter & Flags:**
  - `--open`: Öffnet erzeugte Dateien oder Register-Links direkt
  - `--clean`: Befehlsspezifische Option `--clean` für `domq-export`
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 15. `domq-expose`
- **Kategorie:** Domain-Checks
- **Aufruf:** `domq-expose <domain1> [domain2] [domain3] [--deep] [--white-label] [--brand <Name>] [--contact <Kontakt>]`
- **Funktion:** Erstellt ein kompaktes Pitch- & Agentur-Exposé (max. 3 Domains, inkl. White-Label-Branding, Bewertung & Marktcheck)
- **Praxisbeispiel:** `domq-expose mysamplename.de`
- **Parameter & Flags:**
  - `--deep`: Befehlsspezifische Option `--deep` für `domq-expose`
  - `--white-label`: Befehlsspezifische Option `--white-label` für `domq-expose`
  - `--brand`: Befehlsspezifische Option `--brand` für `domq-expose`
  - `--contact`: Befehlsspezifische Option `--contact` für `domq-expose`
  - `--open`: Öffnet erzeugte Dateien oder Register-Links direkt
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 16. `domq-fav`
- **Kategorie:** Watchlist & Automation
- **Aufruf:** `domq-fav <add|rm|list|watch> [Domain]`
- **Funktion:** Watchlist / Favoriten verwalten & überwachen
- **Praxisbeispiel:** `domq-fav`
- **Parameter & Flags:**
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 17. `domq-file`
- **Kategorie:** Domain-Checks
- **Aufruf:** `domq-file <Datei.txt> [--cache] [--compact]`
- **Funktion:** Domains aus Textdatei stapelweise prüfen
- **Praxisbeispiel:** `domq-file`
- **Parameter & Flags:**
  - `--cache`: Nutzt den lokalen 15-Minuten-RDAP-Cache
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--belegt`: Blendet BELEGT-Zeilen in der Logdatei aus
  - `--nolog`: Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 18. `domq-gen`
- **Kategorie:** Generator & Serien
- **Aufruf:** `domq-gen [Anzahl] [--word] [--en] [--uk] [--icao] [--check]`
- **Funktion:** Kunstwort-, Wortstamm- (DE/EN) & ICAO-Generator
- **Praxisbeispiel:** `domq-gen`
- **Parameter & Flags:**
  - `--word`: Befehlsspezifische Option `--word` für `domq-gen`
  - `--en`: Befehlsspezifische Option `--en` für `domq-gen`
  - `--uk`: Befehlsspezifische Option `--uk` für `domq-gen`
  - `--lang`: Befehlsspezifische Option `--lang` für `domq-gen`
  - `--icao`: Befehlsspezifische Option `--icao` für `domq-gen`
  - `--check`: Prüft erzeugte Varianten direkt auf Verfügbarkeit
  - `--tld`: Befehlsspezifische Option `--tld` für `domq-gen`
  - `--limit`: Befehlsspezifische Option `--limit` für `domq-gen`
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 19. `domq-help`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-help [Suchbegriff]`
- **Funktion:** Alle 41 Befehle & Kategorien anzeigen
- **Praxisbeispiel:** `domq-help`
- **Parameter & Flags:**
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 20. `domq-history`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-history [--free] [--limit N]`
- **Funktion:** Abfrage-Verlauf & gefundene freie Domains anzeigen
- **Praxisbeispiel:** `domq-history`
- **Parameter & Flags:**
  - `--free`: Befehlsspezifische Option `--free` für `domq-history`
  - `--limit`: Befehlsspezifische Option `--limit` für `domq-history`
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 21. `domq-info`
- **Kategorie:** Analyse & Sicherheit
- **Aufruf:** `domq-info <Domain> [--raw] [--json]`
- **Funktion:** RDAP-Status, Registrar & Nameserver-Details
- **Praxisbeispiel:** `domq-info mysamplename.de`
- **Parameter & Flags:**
  - `--raw`: Befehlsspezifische Option `--raw` für `domq-info`
  - `--cache`: Nutzt den lokalen 15-Minuten-RDAP-Cache
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--nolog`: Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 22. `domq-init`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-init`
- **Funktion:** 15-Sekunden-First-Run-Assistent für ~/.domquery/config.env (TLD-Set, Modus, Cache, Webhook)
- **Praxisbeispiel:** `domq-init`
- **Parameter & Flags:**
  - `--defaults`: Befehlsspezifische Option `--defaults` für `domq-init`
  - `--show`: Befehlsspezifische Option `--show` für `domq-init`
  - `--reset`: Befehlsspezifische Option `--reset` für `domq-init`
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 23. `domq-lab`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-lab [befehl] [--brand <name>] [--fast] [--plain] [--json]`
- **Funktion:** Architektur- & Build-Simulator für neue Befehle & White-Labeling
- **Praxisbeispiel:** `domq-lab`
- **Parameter & Flags:**
  - `--brand`: Befehlsspezifische Option `--brand` für `domq-lab`
  - `--fast`: Befehlsspezifische Option `--fast` für `domq-lab`
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--plain`: Befehlsspezifische Option `--plain` für `domq-lab`

---

### 24. `domq-mail`
- **Kategorie:** Analyse & Sicherheit
- **Aufruf:** `domq-mail <domain> [--selector <sel>] [--compact] [--detail] [--demo] [--json]`
- **Funktion:** E-Mail-Security- & Deliverability-Audit (100 Pkt.): MX, SPF, DMARC, DKIM, MTA-STS, TLS-RPT & BIMI
- **Praxisbeispiel:** `domq-mail domquery.de --demo`
- **Parameter & Flags:**
  - `--selector`: Befehlsspezifische Option `--selector` für `domq-mail`
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--detail`: Erweiterte Detail- & Diagnose-Ausgabe
  - `--demo`: Deterministischer Offline-Demo-Modus ohne Netzwerklast
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 25. `domq-market`
- **Kategorie:** Domain-Checks
- **Aufruf:** `domq-market <Domain|Name> [--open] [--json]`
- **Funktion:** Domain-Handelsplätze & Aftermarket-Check (Sedo/Dan/Afternic/Nicsell)
- **Praxisbeispiel:** `domq-market mysamplename.de`
- **Parameter & Flags:**
  - `--open`: Öffnet erzeugte Dateien oder Register-Links direkt
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--nolog`: Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 26. `domq-matrix`
- **Kategorie:** Domain-Checks
- **Aufruf:** `domq-matrix <Name1..8> [--dach|--tech|--biz|--short|--all] [--social]`
- **Funktion:** Transponierte Namens- & Wettbewerbs-Matrix (max. 8 Namen) (A11y/Screenreader: --compact / -c oder --json / -j)
- **Praxisbeispiel:** `domq-matrix`
- **Parameter & Flags:**
  - `--dach`: Befehlsspezifische Option `--dach` für `domq-matrix`
  - `--tech`: Befehlsspezifische Option `--tech` für `domq-matrix`
  - `--biz`: Befehlsspezifische Option `--biz` für `domq-matrix`
  - `--short`: Befehlsspezifische Option `--short` für `domq-matrix`
  - `--short-modern`: Befehlsspezifische Option `--short-modern` für `domq-matrix`
  - `--eu-countries`: Befehlsspezifische Option `--eu-countries` für `domq-matrix`
  - `--europe`: Befehlsspezifische Option `--europe` für `domq-matrix`
  - `--americas`: Befehlsspezifische Option `--americas` für `domq-matrix`
  - `--asia`: Befehlsspezifische Option `--asia` für `domq-matrix`
  - `--africa`: Befehlsspezifische Option `--africa` für `domq-matrix`
  - `--all`: Erweitert die Prüfung auf alle TLDs bzw. Register
  - `--social`: Befehlsspezifische Option `--social` für `domq-matrix`
  - `--cache`: Nutzt den lokalen 15-Minuten-RDAP-Cache
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 27. `domq-mcp`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-mcp [--serve|--config|--list-tools|--self-test]`
- **Funktion:** MCP-Server-Wrapper (JSON-RPC 2.0 stdio) für lokale KI-Agenten (Claude, Cursor, Gemini CLI)
- **Praxisbeispiel:** `domq-mcp`
- **Parameter & Flags:**
  - `--serve`: Befehlsspezifische Option `--serve` für `domq-mcp`
  - `--config`: Befehlsspezifische Option `--config` für `domq-mcp`
  - `--list-tools`: Befehlsspezifische Option `--list-tools` für `domq-mcp`
  - `--self-test`: Befehlsspezifische Option `--self-test` für `domq-mcp`
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 28. `domq-price`
- **Kategorie:** Analyse & Sicherheit
- **Aufruf:** `domq-price <Domain|TLD> [--json]`
- **Funktion:** TLD-Preisvergleich (DE/EU/USD-Richtwerte ohne Gewähr)
- **Praxisbeispiel:** `domq-price mysamplename.de`
- **Parameter & Flags:**
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 29. `domq-puny`
- **Kategorie:** Analyse & Sicherheit
- **Aufruf:** `domq-puny <domain|name> [--check] [--compact] [--detail] [--demo] [--json]`
- **Funktion:** IDN / Punycode-Konverter (xn-- <-> Unicode), Homograph-Radar & Umlaut-Varianten
- **Praxisbeispiel:** `domq-puny domquery.de --demo`
- **Parameter & Flags:**
  - `--check`: Prüft erzeugte Varianten direkt auf Verfügbarkeit
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--detail`: Erweiterte Detail- & Diagnose-Ausgabe
  - `--demo`: Deterministischer Offline-Demo-Modus ohne Netzwerklast
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 30. `domq-qr`
- **Kategorie:** Domain-Checks
- **Aufruf:** `domq-qr <Domain|URL> [--demo]`
- **Funktion:** ISO-verifizierter Unicode-QR-Code im Terminal
- **Praxisbeispiel:** `domq-qr domquery.de --demo`
- **Parameter & Flags:**
  - `--demo`: Deterministischer Offline-Demo-Modus ohne Netzwerklast
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 31. `domq-relax`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-relax [--game|--blocks]`
- **Funktion:** ANSI-Screensaver, TLD-Catcher & Domain-Stacker
- **Praxisbeispiel:** `domq-relax`
- **Parameter & Flags:**
  - `--game`: Befehlsspezifische Option `--game` für `domq-relax`
  - `--blocks`: Befehlsspezifische Option `--blocks` für `domq-relax`
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 32. `domq-release`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-release <patch|minor|major> "Notiz" [--skiptest]`
- **Funktion:** Release bauen, testen, taggen & auf GitHub/NAS sichern
- **Praxisbeispiel:** `domq-release`
- **Parameter & Flags:**
  - `--skiptest`: Befehlsspezifische Option `--skiptest` für `domq-release`
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 33. `domq-rollback`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-rollback [Tag]`
- **Funktion:** Auf frühere Version zurücksetzen
- **Praxisbeispiel:** `domq-rollback`
- **Parameter & Flags:**
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 34. `domq-score`
- **Kategorie:** Domain-Checks
- **Aufruf:** `domq-score <Domain> [--demo] [--json]`
- **Funktion:** 0-100 Marken- & Domain-Readiness-Score mit Balken
- **Praxisbeispiel:** `domq-score domquery.de --demo`
- **Parameter & Flags:**
  - `--demo`: Deterministischer Offline-Demo-Modus ohne Netzwerklast
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 35. `domq-set`
- **Kategorie:** Domain-Checks
- **Aufruf:** `domq-set [--dach|--tech|--biz|--short|--all] <Name>`
- **Funktion:** TLD-Paket prüfen (11 Presets)
- **Praxisbeispiel:** `domq-set`
- **Parameter & Flags:**
  - `--dach`: Befehlsspezifische Option `--dach` für `domq-set`
  - `--tech`: Befehlsspezifische Option `--tech` für `domq-set`
  - `--biz`: Befehlsspezifische Option `--biz` für `domq-set`
  - `--short`: Befehlsspezifische Option `--short` für `domq-set`
  - `--short-modern`: Befehlsspezifische Option `--short-modern` für `domq-set`
  - `--eu-countries`: Befehlsspezifische Option `--eu-countries` für `domq-set`
  - `--europe`: Befehlsspezifische Option `--europe` für `domq-set`
  - `--americas`: Befehlsspezifische Option `--americas` für `domq-set`
  - `--asia`: Befehlsspezifische Option `--asia` für `domq-set`
  - `--africa`: Befehlsspezifische Option `--africa` für `domq-set`
  - `--all`: Erweitert die Prüfung auf alle TLDs bzw. Register
  - `--cache`: Nutzt den lokalen 15-Minuten-RDAP-Cache
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--belegt`: Blendet BELEGT-Zeilen in der Logdatei aus
  - `--nolog`: Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 36. `domq-sha256`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-sha256 <Text|Domain|Datei> [--avalanche] [--self]`
- **Funktion:** 5-Phasen SHA-256-Demo & Integritätsprüfung
- **Praxisbeispiel:** `domq-sha256`
- **Parameter & Flags:**
  - `--avalanche`: Befehlsspezifische Option `--avalanche` für `domq-sha256`
  - `--self`: Befehlsspezifische Option `--self` für `domq-sha256`
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 37. `domq-social`
- **Kategorie:** Analyse & Sicherheit
- **Aufruf:** `domq-social <Handle> [--open] [--json]`
- **Funktion:** Social-Media-Handle-Check (7 Plattformen)
- **Praxisbeispiel:** `domq-social`
- **Parameter & Flags:**
  - `--open`: Öffnet erzeugte Dateien oder Register-Links direkt
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--nolog`: Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 38. `domq-ssl`
- **Kategorie:** Analyse & Sicherheit
- **Aufruf:** `domq-ssl <Domain> [--json] [--nolog]`
- **Funktion:** SSL/TLS-Zertifikat, Security-Header & Redirect-Inspektor
- **Praxisbeispiel:** `domq-ssl mysamplename.de`
- **Parameter & Flags:**
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--nolog`: Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/

---

### 39. `domq-stats`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-stats [--json]`
- **Funktion:** GitHub- & Download-Statistiken anzeigen
- **Praxisbeispiel:** `domq-stats`
- **Parameter & Flags:**
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 40. `domq-sub`
- **Kategorie:** Analyse & Sicherheit
- **Aufruf:** `domq-sub <domain> [--resolve] [--limit <n>] [--compact] [--detail] [--demo] [--json]`
- **Funktion:** Subdomain-Discovery via Certificate Transparency (crt.sh) & optionale DNS-Auflösung
- **Praxisbeispiel:** `domq-sub domquery.de --demo`
- **Parameter & Flags:**
  - `--resolve`: Befehlsspezifische Option `--resolve` für `domq-sub`
  - `--limit`: Befehlsspezifische Option `--limit` für `domq-sub`
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--detail`: Erweiterte Detail- & Diagnose-Ausgabe
  - `--demo`: Deterministischer Offline-Demo-Modus ohne Netzwerklast
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 41. `domq-tech`
- **Kategorie:** Analyse & Sicherheit
- **Aufruf:** `domq-tech <domain|url> [--compact] [--detail] [--demo] [--json]`
- **Funktion:** Tech-Stack-, CDN/WAF-, Generator- & Security-Header-Fingerprint einer Live-Website
- **Praxisbeispiel:** `domq-tech domquery.de --demo`
- **Parameter & Flags:**
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--detail`: Erweiterte Detail- & Diagnose-Ausgabe
  - `--demo`: Deterministischer Offline-Demo-Modus ohne Netzwerklast
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 42. `domq-test`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-test [--compact] [--live] [--all]`
- **Funktion:** 46 automatisierte Selbsttests & Live-Szenarien
- **Praxisbeispiel:** `domq-test`
- **Parameter & Flags:**
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--live`: Erzwingt Live-Statuszeilen auch bei Umleitung
  - `--all`: Erweitert die Prüfung auf alle TLDs bzw. Register
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 43. `domq-th`
- **Kategorie:** Generator & Serien
- **Aufruf:** `domq-th <Muster> [--tld de] [--cache]`
- **Funktion:** Präfix-/Suffix-Serie prüfen (z.B. app{a..z})
- **Praxisbeispiel:** `domq-th`
- **Parameter & Flags:**
  - `--tld`: Befehlsspezifische Option `--tld` für `domq-th`
  - `--cache`: Nutzt den lokalen 15-Minuten-RDAP-Cache
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--belegt`: Blendet BELEGT-Zeilen in der Logdatei aus
  - `--nolog`: Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 44. `domq-top`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-top`
- **Funktion:** Kompaktes 5-Sekunden-Cheat-Sheet der Top-7-Alltagsbefehle (12-Zeilen-Karte)
- **Praxisbeispiel:** `domq-top`
- **Parameter & Flags:**
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 45. `domq-trace`
- **Kategorie:** Domain-Checks
- **Aufruf:** `domq-trace <Domain> [--demo] [--json]`
- **Funktion:** DNS-, IDN/Punycode-, Redirect- & TLS-Auflösungspfad
- **Praxisbeispiel:** `domq-trace domquery.de --demo`
- **Parameter & Flags:**
  - `--demo`: Deterministischer Offline-Demo-Modus ohne Netzwerklast
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 46. `domq-typo`
- **Kategorie:** Analyse & Sicherheit
- **Aufruf:** `domq-typo <Domain> [--real] [--json]`
- **Funktion:** Typosquatting- & Phishing-Schutz-Check
- **Praxisbeispiel:** `domq-typo mysamplename.de`
- **Parameter & Flags:**
  - `--real`: Befehlsspezifische Option `--real` für `domq-typo`
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--nolog`: Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 47. `domq-ui`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-ui`
- **Funktion:** Interaktives 2-Ebenen-Terminal-Menü starten
- **Praxisbeispiel:** `domq-ui`
- **Parameter & Flags:**
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 48. `domq-uninstall`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-uninstall [--purge]`
- **Funktion:** MKIT-DomQuery sauber deinstallieren
- **Praxisbeispiel:** `domq-uninstall`
- **Parameter & Flags:**
  - `--purge`: Befehlsspezifische Option `--purge` für `domq-uninstall`
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 49. `domq-update`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-update [Pfad|--github]`
- **Funktion:** Auf neueste Version aktualisieren (NAS oder GitHub)
- **Praxisbeispiel:** `domq-update`
- **Parameter & Flags:**
  - `--github`: Befehlsspezifische Option `--github` für `domq-update`
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 50. `domq-version`
- **Kategorie:** Verwaltung & System
- **Aufruf:** `domq-version`
- **Funktion:** Installierte MKIT-DomQuery Version anzeigen
- **Praxisbeispiel:** `domq-version`
- **Parameter & Flags:**
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 51. `domq-wayback`
- **Kategorie:** Analyse & Sicherheit
- **Aufruf:** `domq-wayback <domain.tld> [--demo] [--json]`
- **Funktion:** Wayback-Machine-Historie & Snapshot-Check
- **Praxisbeispiel:** `domq-wayback domquery.de --demo`
- **Parameter & Flags:**
  - `--demo`: Deterministischer Offline-Demo-Modus ohne Netzwerklast
  - `--json`: Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an

---

### 52. `domq-whois`
- **Kategorie:** Analyse & Sicherheit
- **Aufruf:** `domq-whois <Domain> [--raw]`
- **Funktion:** Klassischer Port-43 WHOIS-Lookup
- **Praxisbeispiel:** `domq-whois mysamplename.de`
- **Parameter & Flags:**
  - `--compact`: Einzeilige Kompakt-Ansicht mit Fortschrittsbalken
  - `--help`: Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an
  - `--nolog`: Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/
  - `--raw`: Befehlsspezifische Option `--raw` für `domq-whois`
