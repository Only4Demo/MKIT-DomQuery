# 📋 MKIT-DomQuery — Architektur- & Qualitäts-Steckbrief

> **🤖 Transparenzhinweis gemäß EU AI Act (Verordnung (EU) 2024/1689, Art. 50):**  
> Code, Build-Skripte und Dokumentation wurden unter Einsatz von Künstlicher Intelligenz (**AI GENERATED**) entwickelt. **Verwende Code mit Vorsicht.** Alle Abfragen erfolgen rein technisch ohne Gewähr (keine Marken- oder Rechtsberatung).

---

## 🎯 Projektidee & Entstehung (Zero-Budget Engineering)
**MKIT-DomQuery** ([DomQuery.de](https://domquery.de)) wurde als Privatprojekt in einer beruflichen Übergangsphase konzipiert, entwickelt und veröffentlicht – als praktischer Nachweis für saubere Software-Architektur, Automatisierung und hohen Qualitätsanspruch.
- **Budget:** **0 €** (keine Kapitalmittel, keine bezahlten KI-Abos – lediglich Strom & Internetanschluss auf über Jahrzehnte gewachsener Bestandshardware).
- **Alltagstauglichkeit & Dogfooding:** Einheitliche Flag-Ergonomie (`--compact`, `--detail`, `--json`, `--demo`, `--help`) und täglicher Praxiseinsatz zur Qualitätssicherung eigener Web- und Domain-Projekte.
- **Ergebnis:** Ein produktionsreifes Open-Source-CLI-Toolkit mit **43 Befehlen**, **46 automatisierten Selbsttests**, kryptografischer Update-Verifikation und Paketmanager-Integration.

---

## 🖥️ Verifizierte Test- & Zielplattformen (10 Umgebungen)
- **macOS (Apple Silicon & Intel):** Zsh (`/bin/zsh`), Apple-Bash 3.2 (`/bin/bash`), eigene Paketquellen für **Homebrew Tap** & **MacPorts Repository**.
- **Windows:** Natives PowerShell-Modul für **PowerShell 5.1 & PowerShell 7+** ohne Drittanbieter-Abhängigkeiten (inkl. UNC-Pfad-Support).
- **Linux / Unix:** Getestet auf **Debian**, **Ubuntu**, **Kali Linux**, **ChromeOS (Crostini Linux)**, **Linux Mint**, **Raspberry Pi OS (ARM)** und **Mageia**.

---

## 🏗️ Technische Architektur & Qualitätssicherung
- **Single-Source-Build (`build.py`):** Erzeugt aus `domquery.zsh` automatisiert die kompatiblen Bash-Varianten (`domquery.bash`, `domquery_linux.bash`), prüft Unix- und PowerShell-Syntax, berechnet `SHA256SUMS` und generiert das lokale SVG-Evolutions-Chart (`evolution.svg`).
- **CI/CD & Pre-Release-Gate (`domq-release`):** Kein Release ohne bestandene 51 Selbsttests (`domq-test`), SHA-256-Prüfsummen und grüne **4-Plattform-Welten-Matrix (macOS, Linux, Windows, iPadOS)** (macOS, Unix, Windows).
- **Privacy by Design (DSGVO):** 100 % lokale Ausführung, keinerlei Telemetrie oder Tracking, direkter Kontakt ausschließlich zu offiziellen RDAP-, WHOIS- und DNS-Servern.

---

## 🔗 Direktlinks
- **Website & Live-Konfigurator:** [https://domquery.de](https://domquery.de)
- **GitHub Repository:** [https://github.com/Only4Demo/MKIT-DomQuery](https://github.com/Only4Demo/MKIT-DomQuery)
- **5-Folien Pitch-Deck:** [https://github.com/Only4Demo/MKIT-DomQuery/blob/main/PITCH.md](https://github.com/Only4Demo/MKIT-DomQuery/blob/main/PITCH.md)


### Phase 8 · Live-Website-Audit & Zukunfts-Check (`domq-audit`)
- Prüft produktive Websites auf HTTPS, Antwortzeit, Semantik (`lang`, `<h1>`), Mobile Viewport, SEO (`og:*`, `canonical`), Schema.org `JSON-LD`, Security-Header (`HSTS`, `CSP`, `X-Frame-Options`), Barrierefreiheit (`alt`-Texte) sowie EU AI Act Art. 50 Transparenz (0–100 Punkte).
| **MacBook & MacBook Air** | `MacBookAir9,1`, `7,2`, `MacBook10,1`, `8,1`, `4,1` (2008–2020) | **6** | 4 – 16 GB RAM, 256 – 512 GB SSD | OS X 10.7 bis macOS 15.8 / 13.7, mobile Test- & OCLP-Systeme |

## 🤝 Human-in-the-Loop & 0-€-KI-Glaubwürdigkeitsnachweis
* **KI als Tipp-Assistent, Mensch als Architekt:** Fachlogik (DENIC-RDAP, DPMA-Shortcuts, Apple-Bash-3.2, iSH-Portierung fürs iPad Pro) stammt aus eigener IT-Praxis.
* **0 € API-Budget ≠ 0 € Arbeit:** Kostenlose KI-Free-Tiers im Dialog kombiniert mit echter Test-Hardware und über **510+ datierten Git-Commits** auf [`Only4Demo/MKIT-DomQuery`](https://github.com).

![Human-in-the-Loop und 0-Euro-KI-Entwicklungsmodell](assets/human-in-the-loop.svg)

![MKIT-DomQuery 4 Plattform-Welten inkl. iPadOS](assets/platforms-matrix.svg)

## 🏗️ Architektur-Ausblick · Vom Open-Source-CLI zur internen Blueprint-Suite

**MKIT-DomQuery** bildet den frei zugänglichen Open-Source-Kern (MIT-Lizenz, 0 €). Darauf aufbauend existiert eine erweiterte interne **Architecture & Portfolio Blueprint-Umgebung** (automatisierte Batch-Pipelines, Multi-Domain-Governance, Audit-Matrix & Release-Orchestrierung), die im Rahmen von **Fachgesprächen, Architektur-Reviews oder Entscheider-Demos** gerne live vorgestellt wird – rein nicht-kommerziell und im persönlichen Austausch.
