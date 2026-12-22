# Contributing to MKIT-DomQuery

Vielen Dank für dein Interesse an **MKIT-DomQuery**! Damit alle Plattformen konsistent bleiben, beachte bitte bei Änderungen und Pull Requests zwingend folgende Architektur-Regeln:

## 1. Single-Source-Build (Unix)
* `domquery.zsh` ist die **einzige Unix-Quelle**.
* Die Dateien `domquery.bash` und `domquery_linux.bash` dürfen **niemals direkt editiert** werden.
* Nach jeder Änderung an `domquery.zsh` muss zwingend `python3 build.py` ausgeführt werden.

## 2. Plattform-Parität (macOS, Linux & Windows)
* Jedes neue Feature, jedes Flag und jeder Bugfix muss identisch umgesetzt werden in:
  * `domquery.zsh` (generiert via `build.py` auch die Bash-Varianten)
  * `domquery.ps1` (Windows PowerShell)

## 3. Tests & Syntax-Checks
Vor jedem Pull Request müssen alle lokalen Prüfungen erfolgreich durchlaufen:
* `domq-test` (sowie gezielte Live-Tests mit `domq-test --live <befehle>`)
* `zsh -n domquery.zsh`
* `bash -n domquery.bash` und `bash -n domquery_linux.bash`
* `node --check` (falls JavaScript in `landingpage_domquery/` geändert wurde)

## 4. Recht & Rate-Limiting
* Bestehende Rate-Limits zum Schutz der WHOIS-/RDAP-Registries sowie die rechtlichen Hinweise (Markenrecht, Registry-Limits, Datenschutz & Lizenz) dürfen nicht entfernt oder umgangen werden.

## Neue Befehle einbetten
Bitte nutze vor jedem Pull Request mit neuen CLI-Befehlen die [CHECKLISTE_NEUER_BEFEHL.md](CHECKLISTE_NEUER_BEFEHL.md).
