# 🌐 MKIT-DomQuery

> **🚀 Sofort im Browser testen (ohne Installation):** **[live.domquery.de](https://live.domquery.de)** · Hybrid Web-Cockpit & Web-Terminal (52/52 Befehle)
 (`DomQuery.de`) — Projekt-Vorstellung & Pitch Deck

---

## Folie 1: Das Problem
* **Fragmentierte Recherche:** Domain-Verfügbarkeit, Preise, DNS/SSL, Markenregister (DPMA/EUIPO/WIPO) und Social-Media-Handles erfordern heute 6–8 verschiedene Websites.
* **Zeitverlust & Medienbrüche:** Jeder Namenskandidat kostet 15–20 Minuten manuelles Copy & Paste – ohne vergleichbare Gesamtsicht für Kunden oder Teams.
* **Datenschutz-Risiko:** Viele Online-Domain-Checker loggen Suchanfragen oder verkaufen Leads weiter.

---

## Folie 2: Die Lösung — MKIT-DomQuery (`v4.20.0`)
* **Ein Terminal-Toolkit für alles:** 40 spezialisierte Befehle für macOS (Zsh/Bash), Linux und Windows (PowerShell 5.1 & 7+).
* **Echtzeit & offiziell:** Direkte Abfragen gegen offizielle RDAP-, WHOIS- und DNS-Server – voller Umlaut-/IDN-Support (`ä, ö, ü, ß`).
* **Zero-Tracking:** 100 % lokale Ausführung, keinerlei Telemetrie oder Datenabfluss.

---

## Folie 3: Kern-Highlights in der Praxis
* **`domq-matrix`:** Vergleicht beliebig viele Namenskandidaten nebeneinander inkl. Paketpreis-Summierung & Social-Check.
* **`domq-check --full`:** All-in-One Audit für DACH-TLDs, Preise, DNS/E-Mail-Security (SPF/DMARC/DKIM/CAA/MTA-STS/BIMI), Marken & Typosquatting.
* **`domq-export html`:** Erzeugt auf Knopfdruck präsentationsfertige **HTML-Pitch-Reports** inkl. EU-AI-Act-Transparenzhinweis.

---

## Folie 4: Sicherheit, Integrität & Betrieb
* **Kryptografisch verifiziert:** Jedes Release wird per `SHA256SUMS` signiert und beim Update (`domq-update`) automatisch geprüft.
* **Selbsttest integriert:** `domq-test` prüft alle 46 Kernfunktionen vollautomatisch.
* **Nahtlose Updates:** Funktioniert sowohl aus GitHub als auch aus lokalen/NAS-Ordnern (inkl. Windows-UNC-Pfaden).

---

## Folie 5: Schnellstart & Links
* **Website & Live-Konfigurator:** [https://domquery.de](./assets/brand-evolution.svg)
* **GitHub Repository:** [https://github.com/Only4Demo/MKIT-DomQuery](https://github.com/Only4Demo/MKIT-DomQuery)
* **Installation (macOS / Linux):**
  ```bash
  git clone https://github.com/Only4Demo/MKIT-DomQuery.git /tmp/MKIT-DomQuery && bash /tmp/MKIT-DomQuery/install.sh && rm -rf /tmp/MKIT-DomQuery
  ```

* **Installation (Windows PowerShell):**
  ```powershell
  git clone https://github.com/Only4Demo/MKIT-DomQuery.git "$env:TEMP\MKIT-DomQuery"; & "$env:TEMP\MKIT-DomQuery\install.ps1"; Remove-Item "$env:TEMP\MKIT-DomQuery" -Recurse -Force
  ```



## Folie 6: Hinter dem Projekt — 0 € Budget, 100 % Qualitätsanspruch & Alltagstauglichkeit
- **Konsequente Alltagstauglichkeit:** Alle 43 Befehle folgen einer einheitlichen Bedienlogik (`--compact`, `--detail`, `--json`, `--help`) und werden im täglichen Einsatz selbst zur Qualitätssicherung genutzt.

- **Gelebte Eigeninitiative statt Stillstand:** Entstanden als Privatprojekt in einer beruflichen Übergangsphase – mit dem klaren Anspruch zu zeigen, was sich mit strukturierter Architektur und Ausdauer erreichen lässt.
- **0 € Kapital- & KI-Budget:** Entwicklung und KI-Unterstützung kamen komplett ohne bezahlte Lizenzen oder Kapital aus – die einzigen laufenden Kosten sind Strom und Internetanschluss.
- **Echtes Multi-Plattform-Testlabor (10 Umgebungen):** Getestet auf über Jahrzehnte gewachsener Bestandshardware unter **macOS** (Apple Silicon & Intel, Zsh/Bash, Homebrew & MacPorts), **Windows** (PowerShell 5.1 & 7+) sowie **Linux/Unix** (**Debian, Ubuntu, Kali Linux, ChromeOS (Crostini Linux), Linux Mint, Raspberry Pi OS & Mageia**).
- **Kontakt & Austausch:** Interesse an Zusammenarbeit, Projekten oder technischem Austausch? Alle Kontaktdaten finden sich auf [DomQuery.de](https://domquery.de).

## 📈 Engineering- & Release-Evolution
![MKIT-DomQuery Engineering & Release Evolution (AI GENERATED)](./assets/release-pipeline.svg)


### Phase 8 · Live-Website-Audit & Zukunfts-Check (`domq-audit`)
- Prüft produktive Websites auf HTTPS, Antwortzeit, Semantik (`lang`, `<h1>`), Mobile Viewport, SEO (`og:*`, `canonical`), Schema.org `JSON-LD`, Security-Header (`HSTS`, `CSP`, `X-Frame-Options`), Barrierefreiheit (`alt`-Texte) sowie EU AI Act Art. 50 Transparenz (0–100 Punkte).

## 🏗️ Architektur-Ausblick · Vom Open-Source-CLI zur internen Blueprint-Suite

**MKIT-DomQuery** bildet den frei zugänglichen Open-Source-Kern (MIT-Lizenz, 0 €). Darauf aufbauend existiert eine erweiterte interne **Architecture & Portfolio Blueprint-Umgebung** (automatisierte Batch-Pipelines, Multi-Domain-Governance, Audit-Matrix & Release-Orchestrierung), die im Rahmen von **Fachgesprächen, Architektur-Reviews oder Entscheider-Demos** gerne live vorgestellt wird – rein nicht-kommerziell und im persönlichen Austausch.

## 🚀 Jahresend-Bilanz 2026 · Von 0 auf 100 in 20 Tagen (0 € Budget)

Was am **12. Dezember 2026** als kleines Terminal-Skript begann, ist bis zum **31. Dezember 2026** in nur **20 Tagen (knapp 3 Wochen)** zu einer plattformübergreifenden Suite herangewachsen: **19.329 Codezeilen**, **570+ Commits**, **355+ Releases**, **44 einheitliche CLI-Befehle** sowie das installationsfreie Web-Cockpit (**live.domquery.de**) – entwickelt mit **0 € Kapital- und KI-Budget** auf Bestandshardware, damit das neue Jahr 2027 direkt mit einem Werkzeug startet, das im Alltag spürbar Arbeit abnimmt.
