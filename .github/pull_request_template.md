## Beschreibung der Änderung
Was wurde geändert, ergänzt oder behoben?

## Art der Änderung
- [ ] Bugfix (behebt ein Problem ohne Breaking Changes)
- [ ] Neues Feature oder Flag
- [ ] Dokumentation / Community-Dateien / Landingpage

## Pflicht-Checkliste (Projekt-Regeln)
- [ ] **Single-Source-Build:** Unix-Änderungen wurden ausschließlich in `domquery.zsh` vorgenommen (`domquery.bash` und `domquery_linux.bash` wurden nicht direkt editiert).
- [ ] **Build ausgeführt:** `python3 build.py` wurde ausgeführt und aktualisierte Dateien sind enthalten.
- [ ] **Plattform-Parität:** Falls ein CLI-Befehl oder Flag betroffen ist, wurde `domquery.ps1` (Windows PowerShell) synchron angepasst.
- [ ] **Tests & Syntax:** `domq-test` sowie `zsh -n` / `bash -n` laufen ohne Fehler durch.
- [ ] **Compliance:** Rate-Limiting und rechtliche Hinweise bleiben unverändert aktiv.
