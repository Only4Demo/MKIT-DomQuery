def write_prompt_fortsetzung(ver, cmds):
    from datetime import date
    today = date.today().isoformat()
    cmd_list = ", ".join(f"`{c}`" for c in cmds)
    txt = f"""# Projekt-Übergabe & Fortsetzung: MKIT-DomQuery

## Aktueller Projektstand (Stand: {ver} · {today})
- **Repository:** `Only4Demo/MKIT-DomQuery` (lokal: `~/Developer/_MKIT-DomQuery` bzw. `_MKIT-DomQuery`)
- **Plattformen:** macOS (Zsh & Bash 3.2), Linux (Bash) & Windows (PowerShell 5.1 / 7+)
- **Funktionsumfang:** **{len(cmds)} einheitliche `domq-*`-Befehle** in 5 Kategorien (`🌐 Domain-Checks`, `🛡️ Analyse & Sicherheit`, `🧬 Generator & Serien`, `👁️ Watchlist & Automation`, `⚙️ Verwaltung & System`):
  {cmd_list}
- **Aktuelle Neuerungen (v4.28.x – v4.29.0):**
  - **Full-Service Domain-Exposé (`domq-expose <domain1..3>`):** Bündelt alle 7 Kern-Recherchen (Registry/RDAP, Preis-Richtwert, Kern-TLD-Abdeckung `.de/.com/.eu/.io/.ai`, DNS/Mail-Security-Audit, SSL/TLS- & Header-Audit, DPMA/EUIPO/WIPO-Markenvorabcheck, Handelsplätze & Social/Typo-Check) pro Domain (max. 3 Domains/Abfrage) und erzeugt **pro Domain ein eigenes repräsentatives HTML- & PDF-Exposé** inklusive rechtlich belastbarem Haftungs- & Prüfpflichten-Block.
  - **Handelsplätze & Aftermarket (`domq-market <domain|name> [--open]`):** Prüft & verlinkt Sedo, Afternic, Dan.com, GoDaddy Auctions, Dynadot Aftermarket, Namecheap Marketplace, Nicsell & DropCatch.
  - **Transponierte TLD-Matrix (`domq-matrix`):** TLDs vertikal, Kandidaten horizontal (max. 8 Namen), 5er-Trennlinien bei > 5 TLDs sowie 11 TLD-Presets (`--dach`, `--tech`, `--biz`, `--short`, `--short-modern`, `--eu-countries`, `--europe`, `--americas`, `--asia`, `--africa`, `--all`).
  - **Erweiterte Selbsttest- & Live-Test-Engine (`domq-test` / `domq-test --live`):** 35 automatisierte Selbsttests + Live-Szenarien für alle 33 Befehle mit optionaler eigener Wunschdomain/Wunschname (automatischer `.de`-Fallback ohne TLD).

## Zwingende Projekt-Regeln (bei jeder Code-Änderung einhalten!)
1. **Single-Source-Build:** `domquery.zsh` ist die einzige Unix-Quelle. Nach jeder Änderung immer `python3 build.py` ausführen, damit `domquery.bash`, `domquery_linux.bash`, `PROMPT_FORTSETZUNG.md` und `SHA256SUMS` synchronisiert werden.
2. **Plattform-Parität:** Neue Features, Befehle und Flags immer parallel in `domquery.zsh` und `domquery.ps1` pflegen.
3. **Selbsttest & Live-Tests:** Vor jedem Release `bash install.sh && source ~/.zshrc && domq-test` (alle 35 Checks grün) sowie `domq-test --live` ausführen; alle Syntax-Checks (`zsh -n`, `bash -n`, `node --check`) müssen 0 Fehler melden.
4. **Release-Automatisierung:** Neue Versionen immer mit `domq-release <patch|minor|major> "Release-Notiz"` bauen, taggen, auf GitHub pushen und lokal sichern.
5. **Recht & Compliance:** Bei neuen Netzwerk-/KI-Funktionen stets EU AI Act (Art. 50), Markenrechts- (DPMA/EUIPO/WIPO), Preisvorbehalts- und Datenschutz-Hinweise beibehalten.
6. **Kompakte Terminal-Blöcke:** Code-Änderungen immer in kleinen, übersichtlichen Einzeilern (~15–25 Zeilen) bereitstellen, damit kein Terminal-Paste-Puffer überläuft.

## 🗺️ Aktuelle Projekt-Roadmap & Offene Punkte (ab v4.30.0)
- ✅ **Abgeschlossen (v4.32.5):** `domq-expose` & `domq-market` in `domq-ui` sowie Zsh/Bash/PowerShell Tab-Completion integriert; `--compact`/`--live` ergänzt; PDF-Fußzeile & `target="_blank"` optimiert; 33 Befehle im Web-Konfigurator aktiv.
- **Landingpage & Befehls-Konfigurator (`landingpage_domquery/domq.html` & `index.html`):** Alle 33 Befehle im interaktiven Konfigurator, Showcase-Modal (`COMMANDS`-Array) und Beispiel-Exposé-Vorschau einpflegen.
- **Strukturierter `--json`-Support:** Native `--json`-Ausgabe auch für `domq-market` und `domq-expose` ergänzen.
- **CI/CD & Windows-Pester-Tests:** Automatisierte GitHub-Actions-Pipeline für Linux Bash + Windows PowerShell Syntax- & Unit-Checks.
"""
    pathlib.Path("PROMPT_FORTSETZUNG.md").write_text(txt, encoding="utf-8")

import shutil
#!/usr/bin/env python3
"""Zentraler Build-Generator für MKIT-DomQuery (Unix-Targets + SHA256SUMS)."""
from pathlib import Path
import subprocess, hashlib, sys, re

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "domquery.zsh"

HASH_FILES = [
    "domquery.zsh", "domquery.bash", "domquery_linux.bash", "domquery.ps1",
    "install.sh", "install.ps1", "install.bat", "uninstall.sh", "uninstall.ps1",
    "de_words.txt", "README.md", "VERSION", "LICENSE"
]

def build_unix():
    zsh_code = SRC.read_text(encoding="utf-8")

    # macOS Bash 3.2 Variante ableiten
    bash_code = zsh_code.replace("domquery.zsh", "domquery.bash")
    bash_code = bash_code.replace("domain_check_toolkit.*(N)", "domain_check_toolkit.*")
    (ROOT / "domquery.bash").write_text(bash_code, encoding="utf-8")

    # Linux Bash Variante ableiten
    linux_code = bash_code.replace("domquery.bash", "domquery_linux.bash")
    (ROOT / "domquery_linux.bash").write_text(linux_code, encoding="utf-8")

def verify_syntax():
    checks = [
        *( [ (["zsh", "-n", str(ROOT / "domquery.zsh")], "domquery.zsh") ] if shutil.which("zsh") else [] ),
        (["bash", "-n", str(ROOT / "domquery.bash")], "domquery.bash"),
        (["bash", "-n", str(ROOT / "domquery_linux.bash")], "domquery_linux.bash"),
    ]
    for cmd, label in checks:
        res = subprocess.run(cmd, capture_output=True, text=True)
        if res.returncode != 0:
            print(f"❌ Syntaxfehler in {label}:\n{res.stderr}", file=sys.stderr)
            sys.exit(1)
    print("✅ Syntax-Check (zsh -n / bash -n) für alle 3 Unix-Skripte erfolgreich.")

def write_sha256sums():
    lines = []
    for rel in HASH_FILES:
        fp = ROOT / rel
        if fp.is_file():
            digest = hashlib.sha256(fp.read_bytes()).hexdigest()
            lines.append(f"{digest}  {rel}")
    (ROOT / "SHA256SUMS").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"🔐 SHA256SUMS aktualisiert ({len(lines)} Dateien).")

def sync_landingpage():
    ver = (ROOT / "VERSION").read_text(encoding="utf-8").strip()
    lp = ROOT / "landingpage_domquery" / "index.html"
    if lp.is_file():
        html = lp.read_text(encoding="utf-8")
        new_html = re.sub(r"(<span id=\"dqVer\">)[^<]+(</span>)", rf"\\g<1>{ver}\\g<2>", html)
        if new_html != html:
            lp.write_text(new_html, encoding="utf-8")
            print(f"🌐 Landingpage index.html auf {ver} aktualisiert.")

    domq = ROOT / "landingpage_domquery" / "domq.html"
    if domq.is_file():
        d_html = domq.read_text(encoding="utf-8")
        new_d = re.sub(r"MKIT-DomQuery v\d+\.\d+\.\d+", f"MKIT-DomQuery {ver}", d_html)
        if new_d != d_html:
            domq.write_text(new_d, encoding="utf-8")
            print(f"🌐 Landingpage domq.html auf {ver} aktualisiert.")
        m = re.search(r"<script>(.*?)</script>", new_d, flags=re.DOTALL)
        if m and shutil.which("node"):
            res = subprocess.run(["node", "--check"], input=m.group(1), capture_output=True, text=True)
            if res.returncode != 0:
                print(f"❌ JS-Syntaxfehler in domq.html:\n{res.stderr}", file=sys.stderr)
                sys.exit(1)
            print("✅ JS-Syntax-Check für landingpage_domquery/domq.html erfolgreich.")


def sync_prompt_fortsetzung():
    from datetime import date
    ver = (ROOT / "VERSION").read_text(encoding="utf-8").strip()
    cmds = sorted(set(re.findall(r"^(domq-[a-z0-9-]+)\(\)", SRC.read_text(encoding="utf-8"), flags=re.M)))
    lines = [
        f"# Projekt-Kontext & Arbeitsanweisungen: MKIT-DomQuery ({ver})", "",
        f"**Repository:** `Only4Demo/MKIT-DomQuery` (lokal: `_MKIT-DomQuery`)",
        f"**Aktueller Release-Stand:** `{ver}` (Stand: {date.today().isoformat()})",
        f"**Verfügbare Befehle ({len(cmds)}):** " + ", ".join(f"`{c}`" for c in cmds), "",
        "## Zwingende Projekt-Regeln (Arbeitsanweisungen)",
        "1. **Single-Source-Build:** `domquery.zsh` ist die einzige Unix-Quelle. Nach jeder Änderung zwingend `python3 build.py && bash install.sh` ausführen (`domquery.bash` und `domquery_linux.bash` niemals direkt editieren).",
        "2. **Plattform-Parität:** Jedes Feature und jedes Flag muss identisch in `domquery.zsh` (via `build.py` auch für macOS Bash 3.2 & Linux Bash) sowie in `domquery.ps1` (Windows PowerShell) umgesetzt werden.",
        "3. **Selbsttest & Live-Tests:** Nach jedem Build `domq-test` sowie gezielte `domq-test --live <befehle>` ausführen; alle Syntax-Checks (`zsh -n`, `bash -n`, `node --check`) müssen grün sein.",
        "4. **Release-Automatisierung:** Versionen werden ausschließlich über `domq-release <patch|minor|major>` gepflegt (aktualisiert `VERSION`, `README.md`, `landingpage_domquery/*`, `PROMPT_FORTSETZUNG.md`, `SHA256SUMS`, Git-Tag und GitHub-Release).",
        "5. **Recht & Compliance:** Disclaimer-Footer (Markenrecht, Registry-Limits, Datenschutz & Lizenz) sowie Rate-Limiting / Whois-Schutz bleiben unverändert aktiv.",
        "6. **Kontext-Sicherung:** `PROMPT_FORTSETZUNG.md` wird bei jedem `python3 build.py` automatisch mit aktueller Version, Befehlsliste und diesen Regeln generiert.",
    ]
    (ROOT / "PROMPT_FORTSETZUNG.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"📝 PROMPT_FORTSETZUNG.md auf {ver} ({len(cmds)} Befehle) aktualisiert.")

if __name__ == "__main__":
    build_unix()
    sync_prompt_fortsetzung()
    sync_landingpage()
    verify_syntax()
    write_sha256sums()
    print("🚀 Build komplett!")
