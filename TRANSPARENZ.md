# Projekt-Transparenzbericht: Green IT, KI-Einsatz, Stack & Security

> **Motto:** *Tue Gutes und rede darüber – nachvollziehbar, ehrlich und ohne Marketing-Ballast.*  
> **Projekt:** MKIT-DomQuery (`v4.58.4`) · **Lizenz:** MIT · **Transparenz-Hinweis:** EU AI Act Art. 50

Dieser Bericht fasst zusammen, wie **MKIT-DomQuery** entwickelt wurde, welche Ressourcen es im Betrieb verbraucht und welche Sicherheits- und Qualitätsstandards im Alltag gelebt werden.

---

## 1. Green IT & Energiebilanz (Minimaler Fußabdruck im Betrieb)

Software verbraucht nicht nur beim Entwickeln, sondern vor allem im täglichen Betrieb Energie. MKIT-DomQuery ist konsequent nach dem Prinzip **„Zero-Runtime-Overhead“** gebaut:

* **Keine schweren Runtimes oder Container:** Im produktiven CLI-Betrieb laufen weder Docker-Daemon, Node.js-Server noch Python-Hintergrundprozesse. Das Toolkit nutzt ausschließlich ohnehin vorhandene Betriebssystem-Werkzeuge (`zsh`, `bash`, `PowerShell`, `curl`, `openssl`).
* **Intelligentes 15-Minuten-RDAP-Caching (`--cache`):** Wiederholte Domain-Abfragen werden lokal zwischengespeichert. Das vermeidet redundante TLS-Handshakes, DNS-Lookups und Last auf öffentlichen Registry-Servern (DENIC, Verisign, PIR, Google Registry).
* **Statisches Web-Frontend & schlanke On-Demand-Bridge:** Die Projekt-Website (`DomQuery.de`) besteht aus statischem HTML, CSS und Inline-SVG (ohne Tracking-Skripte oder Datenbank-Cluster). Das optionale Live-Cockpit arbeitet primär direkt im Browser (RDAP & DNS-over-HTTPS) und nutzt serverseitig nur eine zustandslose PHP-8-Bridge auf Anfrage.

---

## 2. KI-Einsatz & Rechenressourcen (Ehrliche Bilanz)

Im Sinne von **EU AI Act Art. 50** legen wir offen, wo Künstliche Intelligenz eingesetzt wurde – und wo bewusst nicht:

* **KI als Entwicklungs- & QA-Co-Pilot:** Große Sprachmodelle (LLMs) wurden während der iterativen Entwicklungs-Sessions eingesetzt für Architektur-Reviews, Cross-Shell-Portierungen (`Zsh` ↔ `Bash` ↔ `PowerShell`), Regex-Härtung (IDN/Punycode, DENIC-RDAP), Testfall-Generierung und Dokumentation.
* **0 % KI-Token-Verbrauch im laufenden Betrieb:** Sobald MKIT-DomQuery installiert ist (oder im Browser läuft), verbraucht **kein einziger der 52 Befehle** KI-Rechenzeit oder externe LLM-APIs. Alle Analysen, Bewertungen, Wortgeneratoren (`de_words.txt` / `en_words.txt`), Typo-Varianten und Brand-Draft-SVGs laufen **100 % deterministisch und lokal**.
* **Menschliche Endabnahme:** Jede Code-Änderung, Sicherheitsregel und Release-Freigabe wird durch den Projektleiter geprüft, in lokalen und Live-Testsuites verifiziert und erst danach freigegeben.

---

## 3. Eingesetzte Sprachen, Werkzeuge & Infrastruktur

| Ebene | Technologien & Standards | Begründung |
| :--- | :--- | :--- |
| **CLI-Core (Unix/macOS)** | `Zsh` (Single Source of Truth), `Bash 3.2+` | Maximale Kompatibilität auf macOS (inkl. Apple-Bash), Linux und BSD ohne Zusatzpakete |
| **CLI-Core (Windows)** | `PowerShell 5.1` & `PowerShell 7+` | Native Windows-Integration ohne WSL- oder Cygwin-Zwang |
| **Build, QA & Visuals** | `Python 3` (`build.py`, `domq_hero.py`), `SVG` | Deterministische Code-Generierung, SHA-256-Prüfsummen & verlustfreie Vektorgrafiken |
| **Web & Hybrid-Bridge** | `HTML5`, `CSS3`, `Vanilla ES6`, `PHP 8.3` | Null Framework-Abhängigkeiten, schnelle Ladezeiten, direkte Socket-/TLS-Diagnose |
| **Paketmanager & CI** | `Homebrew`, `MacPorts`, `GitHub Actions` | Saubere Installation, reproduzierbare Prüfsummen (`SHA256SUMS`) & Rollback-Fähigkeit |

---

## 4. Security & Privacy by Design

Auch ohne formale ISO-27001-Zertifizierung orientiert sich die Architektur an etablierten Sicherheitsprinzipien:

* **SSRF-Schutz & strikte Allowlists:** Die optionale PHP-Bridge blockiert konsequent private IP-Bereiche (`FILTER_FLAG_NO_PRIV_RANGE | FILTER_FLAG_NO_RES_RANGE`), `localhost`/`.local`-Domains und erlaubt Port-43-WHOIS ausschließlich gegen eine kuratierte Liste offizieller Registry-Server.
* **Input-Validierung & Rate-Limiting:** Alle Domain- und Handle-Eingaben werden per IDN-Normalisierung und strikten Regex-Mustern geprüft; ein datensparsames IP-Hash-Rate-Limit (`50 Anfragen/Min`) schützt vor Missbrauch.
* **Datensparsamkeit (Privacy First):** Keine Cookies, keine Analytics-Tracker, keine serverseitige Nutzerdatenbank. Merklisten (`domq-fav`), Verlauf (`domq-history`) und Cache verbleiben ausschließlich lokal auf dem Gerät des Nutzers.
* **Integrität & Rollback:** Alle Release-Artefakte sind über `SHA256SUMS` abgesichert; `domq-rollback` und versionierte `.local.tar.gz`-Snapshots ermöglichen jederzeit eine sofortige Wiederherstellung.

---

## 5. Nachweisbare Qualitätssicherung

* **41 automatisierte Selbsttests (`domq-test`):** Prüfen alle Kernfunktionen inklusive PDF-Export, 15-Min-RDAP-Cache und DE/EN-Wortgenerator plattformübergreifend auf macOS, Linux und Windows.
* **34 Echtzeit-Live-Szenarien (`domq-test --live`):** Verifizieren das Zusammenspiel mit realen RDAP-, DNS-, TLS/SSL- und WHOIS-Endpunkten.
---

## 6. Cybersicherheit vs. Nachhaltigkeit in der IT (Bestandshardware & Testlabor)

![Cybersicherheit vs. Nachhaltigkeit in der IT – Bestandshardware & Multi-OS-Labor](./assets/sustainability-architecture.svg)

Ein zentrales Leitmotiv dieses Low-Budget-Projekts lautet: **„Cybersicherheit vs. Nachhaltigkeit in der IT“**. Wer sich heute sicher im Internet bewegen möchte, stößt bei älterer Hardware schnell an harte Grenzen. Mit dem Ende des offiziellen Hersteller-Supports veralten nicht nur Leistung, Energieeffizienz und Thermik (Hitzeentwicklung, laute Lüfter), sondern vor allem die Software-Kette – von BIOS und Bootloader über das Betriebssystem bis hin zu Browsern und Apps. Fehlen aktuelle TLS/HTTPS-Zertifikate, moderne Verschlüsselungsprotokolle und Sicherheitsupdates, wird selbst alltägliches Arbeiten (Surfen, E-Mail, Messaging) im Netz zum Sicherheitsrisiko oder schlicht unmöglich.

### Bestandshardware statt Neukauf

Ein Großteil der Hardware, die in diesem Projekt sowohl für die tägliche Arbeit als auch für plattformübergreifende Tests eingesetzt wird, besteht aus älteren Apple-Computern (`MacBook`, `MacBook Air`, `MacBook Pro`, `Mac mini`, `iMac`, `Mac Pro`), die herstellerseitig längst aus dem macOS-Support gefallen sind.

Durch die gezielte Kombination aus gebrauchter, hochwertiger Bestandshardware, geringfügigen Hardware-Upgrades (Arbeitsspeicher-Erweiterung, Wechsel von mechanischen Festplatten auf SSD-Technik) und dem Einsatz des **OpenCore Legacy Patcher (OCLP)** als aktiver Projekt-Unterstützer lassen sich aktuelle macOS-Versionen stabil betreiben. Dadurch bleiben moderne Sicherheitsstandards gewahrt, ohne auf teure Neuanschaffungen ausweichen zu müssen:

* **75 % bis 90 % Kostenersparnis:** Durch den gezielten Zukauf und die eigene Aufrüstung über die letzten fünf Jahre konnten gegenüber vergleichbarer Neuware rund **75 % bis 90 % der Investitionskosten** eingespart werden.
* **100 % eigenes Elektronik-Know-how:** Durch eine abgeschlossene Ausbildung im Elektronikbereich konnten sämtliche Hardware-Umbauten, Diagnosen und Systemanpassungen vollständig in Eigenregie umgesetzt werden – ohne Zukauf externer Dienstleistungen.

### Multi-OS-Architektur & Real-World-Testumgebung

Auf nahezu jedem dieser mindestens **zehn Jahre alten** Geräte läuft weit mehr als nur ein einzelnes Betriebssystem, was sie zu idealen Test- und Entwicklungsplattformen für `Zsh`, `Bash` und `PowerShell` macht:

| Plattform / System | Hardware- & Refit-Ausstattung | Betriebssysteme & Einsatzzweck |
| :--- | :--- | :--- |
| **Apple iMac10,1 (2009 · Non-Metal)** | **16 GB RAM** (Vollausbau), Umbau von `3,5"-HDD` auf `2,5"-SSD` | **macOS Sequoia** (via OpenCore Legacy Patcher) – ältestes Produktivsystem im Dauereinsatz: gemächlich, aber absolut stabil |
| **Apple Bestands-Macs (> 10 Jahre)** | `MacBook`, `Air`, `Pro`, `mini`, `Mac Pro` mit RAM- & SSD-Upgrade | **macOS** (OCLP) + natives Dual-Boot **Windows 11** (Boot Camp, Testlizenz) + kostenfreie Linux-VMs (**Debian, Ubuntu, Kali Linux, Mageia, Linux Mint**) |
| **Single-Board & x86-Systeme** | **Raspberry Pi** (seit der 1. Generation) sowie diverse **Intel- & AMD-Notebooks** | Native Linux- & Windows-Tests für Paketmanager, Shell-Kompatibilität und Netzwerk-Diagnose |
### Inventarisierte Mac-Testflotte (44 Systeme, anonymisiert)

Aus der eigenen Hardware-Inventarisierung stammen **44 Mac-Systeme** (Baujahre **2007 bis 2024**, davon **40 Intel-Macs**), die vollständig ohne Seriennummern oder Personenbezug als reale Testmatrix dienen:

| Modellfamilie | Identifier (Baujahre) | Anzahl | RAM- & SSD-Ausbau | OS-Spektrum & Einsatz |
| :--- | :--- | :---: | :--- | :--- |
| **Apple Silicon (M2 / M4 Max)** | `Mac16,6`, `Mac14,3`, `Mac14,2` (2022–2024) | **4** | 8 – 36 GB RAM, 512 GB – 2 TB SSD | Aktuelles macOS, Hauptentwicklung & Linux-VMs |
| **MacBook Pro (16" i9 & Touch Bar)** | `MacBookPro16,1`, `14,3`, `14,1` (2017–2019) | **5** | 8 – 64 GB RAM, 256 GB – 1 TB SSD | macOS + Dual-Boot Windows 11 (Boot Camp) & Linux-VMs |
| **MacBook Pro (Unibody & Retina)** | `MacBookPro11,1`, `10,2`, `9,2`, `8,1` (2011–2013) | **13** | 8 – 16 GB RAM, 128 GB – 1 TB SSD | macOS + OCLP & Apple-Bash-3.2-Kompatibilitätstests |
| **Mac mini (Core 2 Duo bis Haswell)** | `Macmini7,1`, `6,2`, `6,1`, `5,2`, `4,1`, `2,1` (2007–2014) | **10** | 4 – 16 GB RAM, 256 GB – 1 TB SSD | OS X 10.7 Server bis macOS 12.7 / OCLP-Dauerläufer |
| **iMac (2009 bis Late 2013)** | `iMac14,3`, `14,2`, `12,1`, `10,1` (2009–2013) | **6** | 16 – 32 GB RAM, 128 GB – 2 TB SSD | macOS 10.13 / 10.15 bis **macOS Sequoia via OCLP** (`iMac10,1`) |
| **MacBook & MacBook Air** | `MacBookAir9,1`, `7,2`, `MacBook10,1`, `8,1`, `4,1` (2008–2020) | **6** | 4 – 16 GB RAM, 256 – 512 GB SSD | OS X 10.7 bis macOS 15.8 / 13.7, mobile Test- & OCLP-Systeme |

## 🤝 Human-in-the-Loop & 0-€-KI-Glaubwürdigkeitsnachweis
* **KI als Tipp-Assistent, Mensch als Architekt:** Fachlogik (DENIC-RDAP, DPMA-Shortcuts, Apple-Bash-3.2, iSH-Portierung fürs iPad Pro) stammt aus eigener IT-Praxis.
* **0 € API-Budget ≠ 0 € Arbeit:** Kostenlose KI-Free-Tiers im Dialog kombiniert mit echter Test-Hardware und über **510+ datierten Git-Commits** auf [`Only4Demo/MKIT-DomQuery`](https://github.com).

![Human-in-the-Loop und 0-Euro-KI-Entwicklungsmodell](assets/human-in-the-loop.svg)

![MKIT-DomQuery 4 Plattform-Welten inkl. iPadOS](assets/platforms-matrix.svg)

## 7. Zero-Dependency-Nachweis & Supply-Chain-Härtung (0 Fremdpakete)

Im Sinne maximaler Transparenz und einer **minimalen Angriffsfläche (Zero Supply-Chain Risk)** verzichtet **MKIT-DomQuery** im laufenden Betrieb vollständig auf externe Paketmanager (`pip`, `npm`, `composer`, `gem`) und Drittanbieter-Bibliotheken:

| Komponente / Schicht | Eingesetzte Technik | Lizenz / Standard | Angriffsfläche / Hinweis |
| :--- | :--- | :--- | :--- |
| **CLI-Core (Unix/macOS)** | Zsh, Bash 3.2+, `curl`, `openssl`, `dig` | OS-Bordmittel (BSD / GPLv3 / Apache-2.0) | Keine Nachinstallationen, rein lokal |
| **CLI-Core (Windows)** | PowerShell 5.1 / 7+, .NET Standard-Klassen | Microsoft MIT / OS-Bordmittel | Kein WSL/Cygwin erforderlich |
| **JSON, HTML & Crypto** | Python 3 Standardbibliothek (`urllib`, `ssl`, `json`, `html.parser`, `zlib`, `hashlib`, `shutil`) | PSF License (Open Source) | 0 externe PyPI-Pakete |
| **Fortschritt & Visuals** | Unicode Braille/Block (`U+2800`, `U+2588`), Inline-SVG | Unicode-Standard / W3C SVG 1.1 | Lizenzfrei, kein Canvas/WebGL-Framework |
| **Web-Cockpit & Bridge** | HTML5, Vanilla ES6, PHP 8.3 (Sockets/cURL) | W3C / PHP License 3.01 | 0 JS-Frameworks, SSRF-Allowlist |
| **Eigener Code & Doku** | `MKIT-DomQuery` (`SHA256SUMS`-signiert) | **MIT-Lizenz** (`LICENSE`) | Jede Datei per `domq-version` prüfbar |

Direkt im Terminal abrufbar über **`domq-version --deps`**.
