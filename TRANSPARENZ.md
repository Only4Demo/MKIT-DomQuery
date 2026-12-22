# Projekt-Transparenzbericht: Green IT, KI-Einsatz, Stack & Security

> **Motto:** *Tue Gutes und rede darüber – nachvollziehbar, ehrlich und ohne Marketing-Ballast.*  
> **Projekt:** MKIT-DomQuery (`v4.36.24`) · **Lizenz:** MIT · **Transparenz-Hinweis:** EU AI Act Art. 50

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
* **0 % KI-Token-Verbrauch im laufenden Betrieb:** Sobald MKIT-DomQuery installiert ist (oder im Browser läuft), verbraucht **kein einziger der 34 Befehle** KI-Rechenzeit oder externe LLM-APIs. Alle Analysen, Bewertungen, Wortgeneratoren (`de_words.txt` / `en_words.txt`), Typo-Varianten und Brand-Draft-SVGs laufen **100 % deterministisch und lokal**.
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
