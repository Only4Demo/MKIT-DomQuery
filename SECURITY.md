# Security Policy

## Unterstützte Versionen

Sicherheitsupdates werden für das jeweils aktuelle Release von **MKIT-DomQuery** bereitgestellt.

| Version | Unterstützt |
| ------- | ----------- |
| v4.36.x | :white_check_mark: Ja |
| < v4.36 | :x: Nein |

## Sicherheitslücke melden

Bitte melde Sicherheitslücken **nicht** über öffentliche GitHub-Issues, um andere Nutzer nicht zu gefährden.

1. Nutze stattdessen die Funktion **„Report a vulnerability“** im Tab **Security** dieses Repositories (GitHub Private Vulnerability Reporting).
2. Beschreibe das Problem möglichst genau (betroffener `domq-*`-Befehl, Betriebssystem/Shell, Schritte zur Reproduktion).

## Sicherheitshinweise zur Nutzung

* **Lokaler Cache & Verlauf:** Gespeicherte Favoriten, Verlauf und RDAP-Cache-Daten liegen lokal im Benutzerverzeichnis und werden nicht an Dritte übertragen.
* **Netzwerk-Abfragen:** RDAP-, DNS-, WHOIS-, SSL- und Marken-Checks kommunizieren direkt mit den jeweiligen öffentlichen Registries und Schnittstellen.
