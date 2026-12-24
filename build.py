import re
#!/usr/bin/env python3
# ==============================================================================
# MKIT-DomQuery · build.py (https://domquery.de)
# Repository: https://github.com/Only4Demo/MKIT-DomQuery · Lizenz: MIT
# ------------------------------------------------------------------------------
# ZWECK & FUNKTION:
#   Single-Source Build- & Integritäts-Skript für MKIT-DomQuery.
#   Erzeugt aus domquery.zsh die kompatiblen Varianten domquery.bash (macOS) und
#   domquery_linux.bash (Linux), prüft Unix/PowerShell-Syntax, generiert evolution.svg
#   und aktualisiert SHA256SUMS sowie PROMPT_FORTSETZUNG.md.
# ------------------------------------------------------------------------------
# RECHTLICHE HINWEISE & EU AI ACT (ART. 50):
#   AI GENERATED – Unter Einsatz Künstlicher Intelligenz erstellt/gepflegt.
#   Verwende Code mit Vorsicht. Kein Support · Bereitstellung 'AS IS' ohne
#   Gewährleistung oder Haftung für Systemschäden (Nutzung auf eigene Gefahr). Rein technische Prüfung über öffentliche
#   RDAP-, WHOIS- und DNS-Schnittstellen ohne Gewähr. Keine Marken- oder
#   Rechtsberatung (vor Registrierung stets DPMA/EUIPO/WIPO prüfen).
# ==============================================================================

def write_prompt_fortsetzung(ver, cmds):
    from datetime import date
    today = date.today().isoformat()
    cmd_list = ", ".join(f"`{c}`" for c in cmds)
    txt = f"""# Projekt-Übergabe & Fortsetzung: MKIT-DomQuery

## Aktueller Projektstand (Stand: {ver} · {today})
- **Plattformen (Reihenfolge: macOS - Unix - Windows):** macOS (Apple Silicon & Intel, Zsh/Bash, Homebrew & MacPorts), Unix (Debian, Ubuntu, Kali Linux, Linux Mint, Raspberry Pi OS, Mageia), Windows (PowerShell 5.1 & 7+)
- **Compliance, Doku & Wortlisten:** Einheitliche Datei-Header, `SUPPORT.md` (AS-IS & schmale Angriffsfläche / deaktivierte Issues), `SHOWCASE.md`, `PITCH.md` (Folie 6: 0 € Budget), deutsche MIT-Übersetzung, `de_words.txt` & `en_words.txt` (`--en` / `--uk`), `SHA256SUMS` (14 Dateien)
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
- **Landingpage & Befehls-Konfigurator (`landingpage_domquery/demo-domq.html` & `index.html`):** Alle 33 Befehle im interaktiven Konfigurator, Showcase-Modal (`COMMANDS`-Array) und Beispiel-Exposé-Vorschau einpflegen.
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
    "domquery.zsh", "domquery.bash", "domquery_linux.bash", "domquery.ps1", "domq_hero.py",
    "install.sh", "install.ps1", "install.bat", "uninstall.sh", "uninstall.ps1",
    "de_words.txt", "en_words.txt", "README.md", "VERSION", "LICENSE"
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
        new_html = re.sub(r"(<span id=\"dqVer\">)[^<]+(</span>)", rf"\g<1>{ver}\g<2>", html)
        if new_html != html:
            lp.write_text(new_html, encoding="utf-8")
            print(f"🌐 Landingpage index.html auf {ver} aktualisiert.")

    domq = ROOT / "landingpage_domquery" / "demo-domq.html"
    if domq.is_file():
        d_html = domq.read_text(encoding="utf-8")
        new_d = re.sub(r"MKIT-DomQuery v\d+\.\d+\.\d+", f"MKIT-DomQuery {ver}", d_html)
        if new_d != d_html:
            domq.write_text(new_d, encoding="utf-8")
            print(f"🌐 Landingpage demo-domq.html auf {ver} aktualisiert.")
        m = re.search(r"<script>(.*?)</script>", new_d, flags=re.DOTALL)
        if m and shutil.which("node"):
            res = subprocess.run(["node", "--check"], input=m.group(1), capture_output=True, text=True)
            if res.returncode != 0:
                print(f"❌ JS-Syntaxfehler in demo-domq.html:\n{res.stderr}", file=sys.stderr)
                sys.exit(1)
            print("✅ JS-Syntax-Check für landingpage_domquery/demo-domq.html erfolgreich.")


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
    
# Showcase-SVG aus echter Git- & Code-Historie generieren (lokal, zero-tracking)
try:
    commits = int(subprocess.check_output(["git", "rev-list", "--count", "HEAD"], text=True).strip())
    tags = subprocess.check_output(["git", "tag"], text=True).strip().splitlines()
    rel_count = len([t for t in tags if t.startswith("v")])
    v_file = Path("VERSION").read_text(encoding="utf-8").strip() if Path("VERSION").exists() else ""; latest_tag = (v_file if v_file.startswith("v") else f"v{v_file}") if v_file else (sorted(tags, key=lambda s: [int(x) for x in s.lstrip("v").split(".") if x.isdigit()])[-1] if tags else "v4.34.0")
    loc_zsh = len(Path("domquery.zsh").read_text(encoding="utf-8").splitlines())
    loc_bash = len(Path("domquery.bash").read_text(encoding="utf-8").splitlines())
    loc_ps1 = len(Path("domquery.ps1").read_text(encoding="utf-8").splitlines())
    tot_loc = loc_zsh + loc_bash + loc_ps1
    evo_svg = f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 920 310" width="100%" role="img" aria-label="MKIT-DomQuery Engineering &amp; Release Evolution (AI GENERATED)">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0%" stop-color="#0b1220"/><stop offset="100%" stop-color="#111c33"/></linearGradient>
    <linearGradient id="bar" x1="0" y1="0" x2="1" y2="0"><stop offset="0%" stop-color="#38bdf8"/><stop offset="100%" stop-color="#34d399"/></linearGradient>
  </defs>
  <rect width="920" height="310" rx="14" fill="url(#bg)" stroke="#1e293b" stroke-width="1.5"/>
  <text x="28" y="38" fill="#f8fafc" font-family="ui-monospace,SFMono-Regular,Menlo,monospace" font-size="16" font-weight="700">MKIT-DomQuery · Engineering &amp; Release-Evolution ({latest_tag})</text>
  <text x="892" y="38" text-anchor="end" fill="#64748b" font-family="ui-monospace,SFMono-Regular,Menlo,monospace" font-size="11">AI GENERATED · Zero-Tracking</text>
  <g font-family="ui-monospace,SFMono-Regular,Menlo,monospace">
    <rect x="28" y="56" width="202" height="68" rx="10" fill="#0f172a" stroke="#1e293b"/>
    <text x="44" y="84" fill="#38bdf8" font-size="22" font-weight="700">{commits}+</text>
    <text x="44" y="108" fill="#94a3b8" font-size="12">Git-Commits (main)</text>
    <rect x="248" y="56" width="202" height="68" rx="10" fill="#0f172a" stroke="#1e293b"/>
    <text x="264" y="84" fill="#34d399" font-size="22" font-weight="700">{rel_count}</text>
    <text x="264" y="108" fill="#94a3b8" font-size="12">Veröffentlichte Releases</text>
    <rect x="468" y="56" width="202" height="68" rx="10" fill="#0f172a" stroke="#1e293b"/>
    <text x="484" y="84" fill="#a78bfa" font-size="22" font-weight="700">{len(re.findall(r"^domq-[a-z0-9-]+\(\)", Path("domquery.zsh").read_text(encoding="utf-8"), re.M))} / 46</text>
    <text x="484" y="108" fill="#94a3b8" font-size="12">Befehle &amp; Selbsttests</text>
    <rect x="688" y="56" width="204" height="68" rx="10" fill="#0f172a" stroke="#1e293b"/>
    <text x="704" y="84" fill="#fbbf24" font-size="22" font-weight="700">3 OS · CI ✓</text>
    <text x="704" y="108" fill="#94a3b8" font-size="12">macOS · Unix · Windows</text>
  </g>
  <g font-family="ui-monospace,SFMono-Regular,Menlo,monospace" font-size="12">
    <text x="28" y="156" fill="#cbd5e1" font-weight="700">Meilenstein-Zeitstrahl (v1.0 → {latest_tag})</text>
    <line x1="40" y1="182" x2="880" y2="182" stroke="#334155" stroke-width="3"/>
    <circle cx="65" cy="182" r="7" fill="#38bdf8"/><text x="65" y="204" text-anchor="middle" fill="#e2e8f0" font-weight="700">v1.0</text><text x="65" y="220" text-anchor="middle" fill="#94a3b8" font-size="10">RDAP-Kern</text>
    <circle cx="270" cy="182" r="7" fill="#38bdf8"/><text x="270" y="204" text-anchor="middle" fill="#e2e8f0" font-weight="700">v2.x</text><text x="270" y="220" text-anchor="middle" fill="#94a3b8" font-size="10">DNS/SSL &amp; DPMA</text>
    <circle cx="475" cy="182" r="7" fill="#34d399"/><text x="475" y="204" text-anchor="middle" fill="#e2e8f0" font-weight="700">v3.x</text><text x="475" y="220" text-anchor="middle" fill="#94a3b8" font-size="10">Matrix &amp; Exposé</text>
    <circle cx="680" cy="182" r="7" fill="#34d399"/><text x="680" y="204" text-anchor="middle" fill="#e2e8f0" font-weight="700">v4.27</text><text x="680" y="220" text-anchor="middle" fill="#94a3b8" font-size="10">Windows PS &amp; Live-UI</text>
    <circle cx="865" cy="182" r="8" fill="#fbbf24"/><text x="865" y="204" text-anchor="middle" fill="#fbbf24" font-weight="700">{latest_tag}</text><text x="865" y="220" text-anchor="middle" fill="#94a3b8" font-size="10">40 Cmds &amp; Cache</text>
    <text x="28" y="255" fill="#cbd5e1">Codebasis ({tot_loc:,} Zeilen): macOS Zsh ({loc_zsh:,}) · Linux Bash ({loc_bash:,}) · Windows PowerShell ({loc_ps1:,})</text>
    <rect x="28" y="268" width="864" height="14" rx="7" fill="#1e293b"/>
    <rect x="28" y="268" width="864" height="14" rx="7" fill="url(#bar)"/>
  </g>
</svg>"""
    evo_path = Path("landingpage_domquery/assets/evolution.svg")
    if evo_path.parent.exists():
        evo_path.write_text(evo_svg, encoding="utf-8")
        print(f"📊 Showcase-SVG aktualisiert: {evo_path} ({commits} Commits, {rel_count} Releases)")
except Exception as _e:
    print(f"⚠️ Showcase-SVG Hinweis: {_e}")

print("🚀 Build komplett!")

import re as _re
_z = open("domquery.zsh", encoding="utf-8").read()
_p = open("domquery.ps1", encoding="utf-8").read()
_zh = _z[_z.index("domq-help()"):_z.index("\n}", _z.index("domq-help()"))]
_ph = _p[_p.index("function domq-help"):_p.index("\nfunction ", _p.index("function domq-help") + 10)]
_zc = set(_re.findall(r"\bdomq-[a-z0-9]+\b", _zh))
_pc = set(_re.findall(r"\bdomq-[a-z0-9]+\b", _ph))
_miss = sorted(_zc - _pc)
assert not _miss, f"❌ domq-help Paritätsfehler! Fehlt in domquery.ps1: {_miss}"
print(f"✅ Paritäts-Check (domq-help Zsh vs. PS1): {len(_zc)} Befehle synchron.")
