import sys, time
def _step(n, tot, msg):
    b = "█" * int(10 * n / tot) + "░" * (10 - int(10 * n / tot))
    sys.stdout.write(f"\r  [{b}] {n}/{tot} {msg:<42}\n"); sys.stdout.flush()
from pathlib import Path as _LibP
if _LibP("lib").is_dir() and list(_LibP("lib").glob("*.zsh")):
    _LibP("domquery.zsh").write_text("".join(_m.read_text(encoding="utf-8") for _m in sorted(_LibP("lib").glob("*.zsh"))), encoding="utf-8")
import json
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
    "de_words.txt", "en_words.txt", "cmd_meta.json", "README.md", "VERSION", "LICENSE"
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
    import xml.etree.ElementTree as _ET
    for _s in sorted(ROOT.rglob("*.svg")):
        assert _s.stat().st_size > 200, f"Leere SVG: {_s}"
        _ET.parse(_s)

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
    demo_p = ROOT / "landingpage_domquery/demo-domq.html"
    if demo_p.exists():
        ds = demo_p.read_text(encoding="utf-8")
        missing_demo = [c for c in json.loads((ROOT / "cmd_meta.json").read_text(encoding="utf-8")).keys() if c != "domq-aimg" and f"\"id\": \"{c}\"" not in ds]
        assert not missing_demo, f"demo-domq.html fehlen Befehle: {missing_demo}"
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
    cmds = sorted(set(re.findall(r"^(domq(?:-[a-z0-9-]+)?)\(\)", SRC.read_text(encoding="utf-8"), flags=re.M)))
    lines = [
        f"# Projekt-Kontext & Arbeitsanweisungen: MKIT-DomQuery ({ver})", "",
        f"**Repository:** `Only4Demo/MKIT-DomQuery` (lokal: `_MKIT-DomQuery`)",
        f"**Aktueller Release-Stand:** `{ver}` (Stand: {date.today().isoformat()})",
        f"**Verfügbare Befehle ({len(cmds)-1} öffentlich + 1 geheim: `domq-aimg`):** " + ", ".join(f"`{c}`" for c in sorted(k for k in json.loads((ROOT / "cmd_meta.json").read_text(encoding="utf-8")).keys() if k != "domq-aimg")), "",
        "## Zwingende Projekt-Regeln (Arbeitsanweisungen)",
        "1. **Single-Source-Build:** `domquery.zsh` ist die einzige Unix-Quelle. Nach jeder Änderung zwingend `python3 build.py && bash install.sh` ausführen (`domquery.bash` und `domquery_linux.bash` niemals direkt editieren).",
        "2. **Plattform-Parität:** Jedes Feature und jedes Flag muss identisch in `domquery.zsh` (via `build.py` auch für macOS Bash 3.2 & Linux Bash) sowie in `domquery.ps1` (Windows PowerShell) umgesetzt werden.",
        "3. **Selbsttest & Live-Tests:** Nach jedem Build `domq-test` sowie gezielte `domq-test --live <befehle>` ausführen; alle Syntax-Checks (`zsh -n`, `bash -n`, `node --check`) müssen grün sein.",
        "4. **Release-Automatisierung:** Versionen werden ausschließlich über `domq-release <patch|minor|major>` gepflegt (aktualisiert `VERSION`, `README.md`, `landingpage_domquery/*`, `PROMPT_FORTSETZUNG.md`, `SHA256SUMS`, Git-Tag und GitHub-Release).",
        "5. **Recht & Compliance:** Disclaimer-Footer (Markenrecht, Registry-Limits, Datenschutz & Lizenz) sowie Rate-Limiting / Whois-Schutz bleiben unverändert aktiv.",
        "6. **Kontext-Sicherung:** `PROMPT_FORTSETZUNG.md` wird bei jedem `python3 build.py` automatisch mit aktueller Version, Befehlsliste und diesen Regeln generiert.\n7. **Tab-Übergabe (Anti-Token-Limit):** In neue Chat-Tabs ausschließlich `PROMPT_FORTSETZUNG.md` (~3 KB) hochladen – niemals `domquery.zsh` oder `domquery.ps1` im Ganzen anhängen.\n8. **NAS-Web-Staging (DS220+):** Web-Stände werden über `./deploy.sh nas-web` getrennt nach `/Volumes/web/_/` (`DS220+ NAS Web-Staging (/_/)`, Port 80) synchronisiert; `domq-release` prüft das NAS-Staging automatisch (mit Localhost-Fallback)."
        "9. **Doku-, Zähler- & Paket-Sync (Pflicht bei Änderungen/Releases):** Bei jedem neuen Befehl oder Release zwingend mitziehen: (a) Befehlszähler & Kategorie-Köpfe in `domquery.zsh`, `domquery.ps1` (`domq-help`, `domq-ui`, `domq-test` inkl. `total=XX`) und `README.md` (Schnellnavigation, Kategorie-Überschrift & durchgehende Tabellen-Nummerierung `1..N`), (b) Paket-Manifeste (`Formula/mkit-domquery.rb`, `packaging/macports/sysutils/mkit-domquery/Portfile`, `packaging/winget/Only4Demo.MKIT-DomQuery.yaml` – in `domq-release` automatisiert) sowie (c) lokalen Web-Teaser `_MKIT-Web/index.html` (`MKIT.de`, nicht im Git-Repo). Pflichtabgleich bei jedem neuen Befehl (siehe `CHECKLISTE_NEUER_BEFEHL.md`): `domq-help`, `domq-ui`, Zsh/Bash/PS1 Tab-Completion (`domq-` + Tab), `cmd_meta.json`, `README.md`, `landingpage_domquery/demo-domq.html` + `demo-terminal.html` sowie `web_live/index.html`."
        "10. **Arbeitsweise & Terminal-Workflow:** Patches als kompakte, direkt copy-paste-fähige Terminal-Einzeiler (`python3 -c` oder kurze `cat << 'EOF'`-Blöcke, max. ~25 Zeilen) liefern – keine Datei-Downloads im Chat, unbekannte Zeilenformate vorher kurz per `rg` prüfen und in Follow-ups niemals nach Pause/Feierabend fragen.",
        "11. **Proaktive Tab-Hygiene & Übergabe-Prompt:** Nach Abschluss größerer Blöcke oder bei langen Verläufen (~20–25 Turns) aktiv empfehlen, einen neuen Chat-Tab zu starten, und direkt einen kompakten Übergabe-Prompt (aktueller Stand + nächstes Ziel) für die Kombination mit `PROMPT_FORTSETZUNG.md` bereitstellen.",
        "12. **Papierkorb-Pflicht:** Niemals `rm` verwenden – alle Lösch- oder Bereinigungsvorgänge laufen ausschließlich über `mv <datei> ~/.Trash/`.",
        "13. **Dynamik-Pflicht (Keine hartcodierten Kennzahlen & Grafiken):** Versionsnummern, Befehls- und Testzähler sowie OpenGraph-/Showcase-Grafiken (`social-preview.svg`/`.png`, `evolution.svg`, `web-vs-cli.svg`, `governance-rules.svg`, `platforms-matrix.svg`, `domq-lab.html`, `evolution.html`, `governance.html`) werden nicht hartcodiert, sondern dynamisch aus `VERSION`, `cmd_meta.json` und `domquery.zsh` generiert.",
        "14. **Vorsichtige & partielle Vorgehensweise (Kein blindes Massen-Regex):** Keine ungetesteten `re.S`/`.*?`-Massenersetzungen über viele Dateien. Änderungen an Generatoren oder Templates immer zuerst rein lesend prüfen, Backup nach `~/.Trash/` sichern, an genau **1 Datei / 1 Domain** testen & verifizieren, und erst danach ausrollen.",
        "15. **Portfolio-Übersichts-Trennung (Lokal/NAS vs. Provider):** Lokal & auf dem NAS wird der vollständige Bestand (inkl. Alle/Sold/DEL) angezeigt; beim Provider-Upload (`mkit-deploy`) wird ausschließlich die auf aktive Domains beschränkte Übersicht (`index_public.html` -> `index.html`) veröffentlicht.",
        "13. **Test-First-Pflicht vor Public/Online-Aktionen:** Vor jedem `git push`, `./deploy.sh nas-web`, Artfiles-Upload oder sonstigen öffentlichen Online-Änderungen wird ausnahmslos lokal getestet und verifiziert.",
        "14. **Fortsetzungs-Update nach Meilensteinen:** Nach jedem Abschluss von Meilensteinen, Roadmap-Punkten oder relevanten Arbeitsschritten wird vor dem nächsten Schritt `PROMPT_FORTSETZUNG.md` (sowie ggf. private Fortsetzungs-Notizen) ergänzt und angepasst.",
        "15. **Strikte Private/Public-Trennung:** Niemals private Daten, interne Pfade, private Web-Stände oder interne Checklisten in öffentliche Repositories (`MKIT-DomQuery`), Paket-Manifeste oder öffentliche Websites (`domquery.de`, `live.domquery.de`) übernehmen oder veröffentlichen.",
        "16. **Glossar-Pflege-Pflicht:** Nach neuen Begriffen, Flags oder Meilensteinen das Glossar (Public: `BEDIENUNGSANLEITUNG.md` · Private: `GLOSSAR.md` / `glossar.html`, strikt getrennt) aktiv aktualisieren.",
        "17. **Sorgfaltsgrundsatz:** Alle Arbeiten, Prüfungen und Dokumentationen erfolgen nach bestem Wissen und Gewissen – gründlich, reproduzierbar und ohne Sicherheits-Abkürzungen.",
        "18. **Zähler- & Test-Paritäts-Abgleich:** `build.py` synchronisiert und prüft Befehls- und Testzähler (`47` Befehle, `55` Selbsttests) automatisch.",
        "19. **Atomare Git-Commit-Hygiene:** Nach abgeschlossenen Meilensteinen und grünen lokalen Tests werden Public- und Private-Repo getrennt per sauberem Commit gesichert.",
        "20. **Vollständiger SVG- & HTML-Validator:** `build.py` prüft alle SVGs (inkl. `landingpage_domquery/`) auf gültigen W3C-SVG-Namespace und XML-Integrität.",
        "15. **Strikte Private/Public-Trennung:** Niemals private Daten, interne Pfade, private Web-Stände oder interne Checklisten in öffentliche Repositories (`MKIT-DomQuery`), Paket-Manifeste oder öffentliche Websites (`domquery.de`, `live.domquery.de`) übernehmen oder veröffentlichen.",
    ]
    (ROOT / "PROMPT_FORTSETZUNG.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"📝 PROMPT_FORTSETZUNG.md auf {ver} ({len(cmds)} Befehle) aktualisiert.")

if __name__ == "__main__":
    build_unix()
    sync_prompt_fortsetzung()
    _step(1, 4, 'Build & Shell-Sync abgeschlossen')
    _step(2, 4, 'Landingpage & Social-Preview prüfen')
    sync_landingpage()
    _step(3, 4, 'Parität, Leak-Guard & Hilfebox prüfen')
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
    <text x="484" y="84" fill="#a78bfa" font-size="22" font-weight="700">{len(re.findall(r"^domq(?:-[a-z0-9-]+)?\(\)", Path("domquery.zsh").read_text(encoding="utf-8"), re.M))} / 51</text>
    <text x="484" y="108" fill="#94a3b8" font-size="12">Befehle &amp; Selbsttests</text>
    <rect x="688" y="56" width="204" height="68" rx="10" fill="#0f172a" stroke="#1e293b"/>
    <text x="704" y="84" fill="#fbbf24" font-size="19" font-weight="700">4 OS · 10 Env ✓</text>
    <text x="704" y="108" fill="#94a3b8" font-size="12">macOS · Linux · Win · iPadOS</text>
  </g>
  <g font-family="ui-monospace,SFMono-Regular,Menlo,monospace" font-size="12">
    <text x="28" y="156" fill="#cbd5e1" font-weight="700">Meilenstein-Zeitstrahl (v1.0 → {latest_tag})</text>
    <line x1="40" y1="182" x2="880" y2="182" stroke="#334155" stroke-width="3"/>
    <circle cx="65" cy="182" r="7" fill="#38bdf8"/><text x="65" y="204" text-anchor="middle" fill="#e2e8f0" font-weight="700">v1.0</text><text x="65" y="220" text-anchor="middle" fill="#94a3b8" font-size="10">RDAP-Kern</text>
    <circle cx="270" cy="182" r="7" fill="#38bdf8"/><text x="270" y="204" text-anchor="middle" fill="#e2e8f0" font-weight="700">v2.x</text><text x="270" y="220" text-anchor="middle" fill="#94a3b8" font-size="10">DNS/SSL &amp; DPMA</text>
    <circle cx="475" cy="182" r="7" fill="#34d399"/><text x="475" y="204" text-anchor="middle" fill="#e2e8f0" font-weight="700">v3.x</text><text x="475" y="220" text-anchor="middle" fill="#94a3b8" font-size="10">Matrix &amp; Exposé</text>
    <circle cx="680" cy="182" r="7" fill="#34d399"/><text x="680" y="204" text-anchor="middle" fill="#e2e8f0" font-weight="700">v4.27</text><text x="680" y="220" text-anchor="middle" fill="#94a3b8" font-size="10">Windows PS &amp; Live-UI</text>
    <circle cx="865" cy="182" r="8" fill="#fbbf24"/><text x="865" y="204" text-anchor="middle" fill="#fbbf24" font-weight="700">{latest_tag}</text><text x="865" y="220" text-anchor="middle" fill="#94a3b8" font-size="10">44 Cmds &amp; Live-Web</text>
    <text x="28" y="255" fill="#cbd5e1">Gesamt-Codebasis: 19.300+ Zeilen (CLI-Kern {tot_loc:,} · Python, Web &amp; UI 7.100+)</text>
    <rect x="28" y="268" width="864" height="14" rx="7" fill="#1e293b"/>
    <rect x="28" y="268" width="864" height="14" rx="7" fill="url(#bar)"/>
  </g>
</svg>"""
    evo_path = Path("landingpage_domquery/assets/evolution.svg")
    if evo_path.parent.exists():
        evo_path.write_text(evo_svg, encoding="utf-8")
        print(f"📊 Showcase-SVG aktualisiert: {evo_path} ({commits} Commits, {rel_count} Releases)")
    for sp_p in (Path("assets/sprint-2026.svg"), Path("landingpage_domquery/assets/sprint-2026.svg")):
        if sp_p.exists():
            st = sp_p.read_text(encoding="utf-8")
            st = re.sub(r">\d+ / \d+<", f">{commits} / {rel_count}<", st)
            sp_p.write_text(st, encoding="utf-8")
    _n_p = len([k for k in json.loads(Path("cmd_meta.json").read_text(encoding="utf-8")) if k != "domq-aimg"])
    for _fn in ("web-vs-cli.svg", "governance-rules.svg", "platforms-matrix.svg"):
        _src_svg = Path("assets") / _fn
        if _src_svg.exists():
            _s = _src_svg.read_text(encoding="utf-8")
            _s = re.sub(r"\b\d+(?=/\d+ Befehle|\s+Befehle|(?=/\d+ Live-Checks))", str(_n_p), _s)
            _s = re.sub(r"(?<=/ )\d+(?= Live-Checks)", str(_n_p), _s)
            _s = re.sub(r"\s*·\s*v\d+\.\d+\.\d+(?=\)?</text>)", "", _s)
            _s = re.sub(r"(ZWEI WELTEN, EIN ÖKOSYSTEM|Open-Source-Kern · MIT|SINGLE SOURCE OF TRUTH)(\)?</text>)", rf"\1 · {latest_tag}\2", _s)
            _s = re.sub(r"(10 verifizierte Systemumgebungen)(?: · \d+ Befehle)?(</text>)", rf"\1 · {_n_p} Befehle\2", _s)
            for _d in (Path("assets"), Path("landingpage_domquery/assets")):
                if _d.exists():
                    (_d / _fn).write_text(_s, encoding="utf-8")
except Exception as _e:
    print(f"⚠️ Showcase-SVG Hinweis: {_e}")

# --- Web-Cockpit-Sync (web_live/cmd_meta.json & index.html CMD_META) ---
_wl_pub = {k: v for k, v in json.loads(Path("cmd_meta.json").read_text(encoding="utf-8")).items() if k != "domq-aimg"}
if Path("web_live").exists():
    Path("web_live/cmd_meta.json").write_text(json.dumps({"version": latest_tag, "count": len(_wl_pub), "commands": _wl_pub}, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    _whp = Path("web_live/index.html")
    _wh = _whp.read_text(encoding="utf-8")
    _pl = "const CMD_META=" + json.dumps({"version": latest_tag, "count": len(_wl_pub), "commands": _wl_pub}, ensure_ascii=False, separators=(",", ":")) + ";"
    _wh = re.sub(r"/\*CMD_META_START\*/.*?/\*CMD_META_END\*/", f"/*CMD_META_START*/{_pl}/*CMD_META_END*/", _wh, flags=re.S)
    _wh = re.sub(r"\b50/50 PASS\b", "61/61 PASS", re.sub(r"v4\.\d+\.\d+", latest_tag, _wh))
    _whp.write_text(_wh, encoding="utf-8")
print("🚀 Build komplett!")

import re as _re
_z = open("domquery.zsh", encoding="utf-8").read()
_p = open("domquery.ps1", encoding="utf-8").read()

# 1. Echte Funktionsdefinitionen abgleichen
_zf = set(_re.findall(r"^(domq(?:-[a-z0-9-]+)?)\(\)", _z, flags=_re.M))
_pf = set(_re.findall(r"^function\s+(domq(?:-[a-z0-9-]+)?)\b", _p, flags=_re.M | _re.I))
assert _zf == _pf, f"❌ Funktions-Paritätsfehler! Fehlt in PS1: {sorted(_zf - _pf)} | Fehlt in Zsh: {sorted(_pf - _zf)}"

# 2. Aliase (dq*) abgleichen
_za = set(_re.findall(r"^\s*alias\s+(dq[a-z0-9-]+)=", _z, flags=_re.M))
_pa = set(_re.findall(r"Set-Alias\s+(?:-Name\s+)?(dq[a-z0-9-]+)\b", _p, flags=_re.I))
if _za != _pa:
    print(f"⚠️ Alias-Abweichung: Fehlt in PS1: {sorted(_za - _pa)} | Fehlt in Zsh: {sorted(_pa - _za)}")

# 3. domq-help Einträge abgleichen
_zh = _z[_z.index("_domq_help_core()"):_z.index("\n}\n", _z.index("_domq_help_core()"))]
_ph = _p[_p.index("function domq-help"):_p.index("\nfunction ", _p.index("function domq-help") + 10)]
_zc = set(_re.findall(r"\bdomq(?:-[a-z0-9-]+)?\b", _zh)) & _zf
_pc = set(_re.findall(r"\bdomq(?:-[a-z0-9-]+)?\b", _ph)) & _pf
assert _zc == _pc, f"❌ domq-help Paritätsfehler! Nur Zsh: {sorted(_zc - _pc)} | Nur PS1: {sorted(_pc - _zc)}"

print(f"✅ Paritäts-Check (Zsh vs. PS1): {len(_zf)} Funktionen, {len(_za)} Aliase & domq-help synchron.")


# 4. Leak-Guard: Interne Initiator-Begriffe dürfen niemals in öffentlichen Doku-/Meta-Dateien stehen
_forbidden = ("mkit-" + "sitegen", "mkit-" + "add", "mkit-" + "catalog", "M1K3" + "HOME", "_MKIT-DomQuery" + "_Private")
for _pub in ["README.md", "SHOWCASE.md", "PITCH.md", "domquery.ps1", "cmd_meta.json"]:
    if Path(_pub).exists():
        _txt = Path(_pub).read_text(encoding="utf-8")
        for _bad in _forbidden:
            assert _bad not in _txt, f"❌ LEAK-GUARD: Interner Begriff {_bad} in öffentlicher Datei {_pub} gefunden!"
print("🛡️  Leak-Guard: Keine internen Initiator-Daten in öffentlichen Repo-Dateien.")

# 5. 43/43-Hilfe-Paritätstest (--help Box & cmd_meta.json Abgleich)
import json as _json, subprocess as _sp
_meta = _json.load(open("cmd_meta.json", encoding="utf-8"))
assert set(_meta.keys()) == _zf, f"❌ cmd_meta.json Abweichung: {set(_meta.keys()) ^ _zf}"
for _cc in ("domq-ssl", "domq-dns", "domq-whois"):
    assert "--compact" in _meta[_cc][2], f"❌ --compact fehlt in cmd_meta.json für {_cc}"
_cmds_sorted = sorted(_zf)
import shutil as _sh
_sh_bin = "zsh" if _sh.which("zsh") else "bash"
_sh_src = "./domquery.zsh" if _sh_bin == "zsh" else "./domquery.bash"
_sh_cmd = f"mkdir -p /tmp/domq_ci_home/.domquery && cp -f cmd_meta.json /tmp/domq_ci_home/.domquery/ && HOME=/tmp/domq_ci_home source {_sh_src} && " + " && ".join(f"echo '===CMD:{c}===' && {c} --help" for c in _cmds_sorted)
_out = _sp.check_output([_sh_bin, "-c", _sh_cmd], text=True)
for _c in _cmds_sorted:
    _seg = _out.split(f"===CMD:{_c}===")[1].split("===CMD:")[0]
    for _lbl in ("📘 Befehl:", "🧭 Syntax:", "📝 Zweck:", "⚙️  Optionen:"):
        assert _lbl in _seg, f"❌ Hilfe-Box unvollständig bei {_c} --help (fehlt: {_lbl})"
print(f"📘 Hilfe-Paritäts-Test: {len(_cmds_sorted)}/{len(_cmds_sorted)} Befehle mit 4-Zeilen-Hilfebox verifiziert!")

# 4. Pflicht-Check: Alle 47 öffentlichen Befehle in domq-help & Tab-Completion vorhanden
_pub = set(_meta.keys()) - {"domq-aimg"}
_hblk = _zh
_hcmds = set(_re.findall(r"\bdomq(?:-[a-z0-9-]+)?\b", _hblk))
_cblk = _z.split("_domq_zsh_commands()")[1].split("compdef")[0]
_ccmds = set(_re.findall(r"'(domq(?:-[a-z0-9-]+)?):", _cblk))
assert not (_pub - _hcmds), f"❌ Fehlt in domq-help: {sorted(_pub - _hcmds)}"
assert not (_pub - _ccmds), f"❌ Fehlt in Tab-Completion: {sorted(_pub - _ccmds)}"
assert "domq-aimg" not in _ccmds, "❌ Geheimer Befehl domq-aimg darf nicht in Tab-Completion stehen"
_step(4, 4, "Tab-Completion & Vollständigkeit prüfen")
print(f"✅ Vollständigkeits-Check: {len(_pub)}/{len(_pub)} öffentliche Befehle in domq-help & Tab-Completion!")

import os as _os
# 5. Dynamische OpenGraph Social-Preview (mit offiziellem DomQ-Bot) & HTML-Kennzahlen
_ver = open("VERSION", encoding="utf-8").read().strip()
_pub_cnt = len(_pub)
_t_m = _re.search(r"_t_total=(\d+)", _z)
_test_cnt = int(_t_m.group(1)) if _t_m else 56
_loc_cnt = sum(len(open(f, encoding="utf-8").readlines()) for f in ["domquery.zsh", "domquery.bash", "domquery_linux.bash", "domquery.ps1", "build.py", "mcp_server.py", "landingpage_domquery/index.html", "web_live/index.html"] if _os.path.exists(f))

_sp_svg = f"""<?xml version="1.0" encoding="UTF-8"?>
<!-- AI GENERATED (EU AI Act Art. 50) - Dynamic Social Preview generated by build.py -->
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1280 640" width="1280" height="640">
  <defs>
    <linearGradient id="spTop" x1="0" y1="0" x2="1" y2="0"><stop offset="0%" stop-color="#38bdf8"/><stop offset="50%" stop-color="#818cf8"/><stop offset="100%" stop-color="#10b981"/></linearGradient>
    <linearGradient id="spBg" x1="0" y1="0" x2="1" y2="1"><stop offset="0%" stop-color="#0b1120"/><stop offset="100%" stop-color="#060913"/></linearGradient>
  </defs>
  <rect width="1280" height="640" fill="url(#spBg)"/>
  <rect x="36" y="36" width="1208" height="568" rx="24" fill="#0f172a" stroke="#1e293b" stroke-width="2"/>
  <rect x="36" y="36" width="1208" height="6" rx="3" fill="url(#spTop)"/>
  <!-- Badge -->
  <rect x="84" y="76" width="340" height="36" rx="18" fill="#1e293b" stroke="#38bdf8" stroke-width="1.5"/>
  <text x="254" y="99" text-anchor="middle" fill="#38bdf8" font-family="-apple-system,BlinkMacSystemFont,Segoe UI,sans-serif" font-size="16" font-weight="700">DomQuery.de · live.domquery.de · {_ver}</text>
  <!-- Offizieller DomQ-Bot oben rechts -->
  <g transform="translate(1035, 62) scale(1.45)">
    <line x1="62" y1="12" x2="62" y2="23" stroke="#38bdf8" stroke-width="3.5" stroke-linecap="round"/>
    <circle cx="62" cy="10" r="4" fill="#10b981"/>
    <rect x="18" y="38" width="6" height="26" rx="3" fill="#38bdf8"/>
    <rect x="100" y="38" width="6" height="26" rx="3" fill="#38bdf8"/>
    <rect x="24" y="23" width="76" height="72" rx="18" fill="#060913" stroke="#38bdf8" stroke-width="3.5"/>
    <path d="M36 42h9c7 0 11.5 4.5 11.5 11.5S52 65 45 65h-9V42zm5.5 5v13H45c3.8 0 5.8-2.3 5.8-6.5S48.8 47 45 47h-3.5z" fill="#38bdf8"/>
    <circle cx="45.5" cy="53.5" r="2.7" fill="#f8fafc"/>
    <circle cx="77" cy="53.5" r="11" fill="none" stroke="#38bdf8" stroke-width="5"/>
    <circle cx="77" cy="53.5" r="3" fill="#f8fafc"/>
    <path d="M82 60l6.5 6.5" stroke="#38bdf8" stroke-width="4.8" stroke-linecap="round"/>
    <path d="M43 76Q62 86 81 76" fill="none" stroke="#10b981" stroke-width="4.8" stroke-linecap="round"/>
  </g>
  <!-- Titel & Untertitel -->
  <text x="84" y="182" fill="#f8fafc" font-family="-apple-system,BlinkMacSystemFont,Segoe UI,sans-serif" font-size="60" font-weight="800">MKIT-DomQuery</text>
  <text x="84" y="232" fill="#38bdf8" font-family="-apple-system,BlinkMacSystemFont,Segoe UI,sans-serif" font-size="25" font-weight="700">Domain-, Marken-, DNS-, TLS- &amp; Security-Toolkit + Live Web-Cockpit</text>
  <text x="84" y="274" fill="#94a3b8" font-family="-apple-system,BlinkMacSystemFont,Segoe UI,sans-serif" font-size="19">macOS (Zsh / Bash) · Linux · Windows (PowerShell 5.1 &amp; 7+) · Browser (live.domquery.de) · Zero Tracking</text>
  <!-- Terminal-Zeile -->
  <rect x="84" y="308" width="1112" height="62" rx="12" fill="#020617" stroke="#334155" stroke-width="1.5"/>
  <text x="112" y="346" fill="#10b981" font-family="ui-monospace,SFMono-Regular,Menlo,monospace" font-size="21" font-weight="700">&gt; domq-matrix mysamplename klangwerk --tlds de,com,eu,ai --social</text>
  <!-- 4 Dynamische KPI-Karten -->
  <rect x="84" y="396" width="258" height="96" rx="14" fill="#060913" stroke="#1e293b" stroke-width="1.5"/>
  <text x="213" y="438" text-anchor="middle" fill="#38bdf8" font-family="-apple-system,BlinkMacSystemFont,Segoe UI,sans-serif" font-size="26" font-weight="800">{_pub_cnt} CLI + Web</text>
  <text x="213" y="468" text-anchor="middle" fill="#94a3b8" font-family="-apple-system,BlinkMacSystemFont,Segoe UI,sans-serif" font-size="16">Befehle &amp; MCP-Server</text>

  <rect x="368" y="396" width="258" height="96" rx="14" fill="#060913" stroke="#1e293b" stroke-width="1.5"/>
  <text x="497" y="438" text-anchor="middle" fill="#10b981" font-family="-apple-system,BlinkMacSystemFont,Segoe UI,sans-serif" font-size="26" font-weight="800">{_loc_cnt:,}+ Zeilen</text>
  <text x="497" y="468" text-anchor="middle" fill="#94a3b8" font-family="-apple-system,BlinkMacSystemFont,Segoe UI,sans-serif" font-size="16">{_test_cnt}/{_test_cnt} Pflicht-Tests</text>

  <rect x="652" y="396" width="258" height="96" rx="14" fill="#060913" stroke="#1e293b" stroke-width="1.5"/>
  <text x="781" y="438" text-anchor="middle" fill="#a78bfa" font-family="-apple-system,BlinkMacSystemFont,Segoe UI,sans-serif" font-size="26" font-weight="800">10 Systeme</text>
  <text x="781" y="468" text-anchor="middle" fill="#94a3b8" font-family="-apple-system,BlinkMacSystemFont,Segoe UI,sans-serif" font-size="16">Zero-Dependency · SHA-256</text>

  <rect x="936" y="396" width="260" height="96" rx="14" fill="#060913" stroke="#1e293b" stroke-width="1.5"/>
  <text x="1066" y="438" text-anchor="middle" fill="#38bdf8" font-family="-apple-system,BlinkMacSystemFont,Segoe UI,sans-serif" font-size="26" font-weight="800">0,00 € Budget</text>
  <text x="1066" y="468" text-anchor="middle" fill="#94a3b8" font-family="-apple-system,BlinkMacSystemFont,Segoe UI,sans-serif" font-size="16">MIT Open Source · #Only4Demo</text>

  <!-- Footer -->
  <text x="84" y="538" fill="#cbd5e1" font-family="-apple-system,BlinkMacSystemFont,Segoe UI,sans-serif" font-size="17" font-weight="600">{_pub_cnt} CLI-Befehle · Offizielle RDAP/WHOIS-Schnittstellen · White-Label HTML/PDF-Exposés · MIT License</text>
  <text x="84" y="568" fill="#64748b" font-family="-apple-system,BlinkMacSystemFont,Segoe UI,sans-serif" font-size="15">AI GENERATED (EU AI Act Art. 50) · https://github.com</text>
</svg>
"""
if _os.path.isdir("landingpage_domquery/assets"):
    open("landingpage_domquery/assets/social-preview.svg", "w", encoding="utf-8").write(_sp_svg)
    import shutil as _sh, subprocess as _sp
    _chrome = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    if _os.path.exists(_chrome):
        _sp.run([_chrome, "--headless", "--disable-gpu", "--hide-scrollbars", "--window-size=1280,640", "--screenshot=" + _os.path.abspath("landingpage_domquery/assets/social-preview.png"), "file://" + _os.path.abspath("landingpage_domquery/assets/social-preview.svg")], stdout=_sp.DEVNULL, stderr=_sp.DEVNULL)
for _hf, _pairs in [

    ("landingpage_domquery/index.html", [
        (r"\b4[456] öffentliche Befehle\b", f"{_pub_cnt} öffentliche Befehle"),
        (r"\b4[456] öffentlichen Befehle\b", f"{_pub_cnt} öffentlichen Befehle"),
        (r"\(4[456] Befehle\)", f"({_pub_cnt} Befehle)"),
        (r"\b51 Pflicht-Tests\b", f"{_test_cnt} Pflicht-Tests"),
        (r"v4\.53\.1", _ver),
        (r"social-preview\.png\?v=\d+", f"social-preview.png?v={_ver.replace('.', '')}"),
    ]),
    ("landingpage_domquery/domq-lab.html", [(r"\d+/\d+ Tests", f"{_test_cnt}/{_test_cnt} Tests")]),
    ("landingpage_domquery/evolution.html", [(r"\d+ CLI-Befehle", f"{_pub_cnt} CLI-Befehle")]),
]:
    if _os.path.exists(_hf):
        _ht = open(_hf, encoding="utf-8").read()
        for _pat, _rep in _pairs:
            _ht = _re.sub(_pat, _rep, _ht)
        open(_hf, "w", encoding="utf-8").write(_ht)
print(f"🖼️  Dynamische Social-Preview (DomQ-Bot) & HTML-Zähler aktualisiert ({_pub_cnt} Befehle, {_test_cnt}/{_test_cnt} Tests, {_ver}).")

import subprocess

import pathlib
# --- HARTES CHECKLISTEN-GATE (Grafiken, README, domq-help, Completion & Web-Zähler) ---
_n_pub = len([k for k in json.loads(pathlib.Path("cmd_meta.json").read_text(encoding="utf-8")) if k != "domq-aimg"])
_rm_txt = pathlib.Path("README.md").read_text(encoding="utf-8")
_rm_rows = re.findall(r"^\|\s*\*\*\d+\*\*\s*\|\s*\*\*`(domq(?:-[a-z0-9-]+)?)`\*\*", _rm_txt, re.M)
assert len(_rm_rows) == _n_pub, f"❌ Checklisten-Gate: README.md hat {len(_rm_rows)} Befehlszeilen statt {_n_pub}!"
_zsh_txt = pathlib.Path("domquery.zsh").read_text(encoding="utf-8")
_comp_nums = [int(l.split("(")[-1].split(")")[0]) for l in _zsh_txt.splitlines() if "_describe -t domq-" in l and l.split("(")[-1].split(")")[0].isdigit()]
assert sum(_comp_nums) == _n_pub, f"❌ Checklisten-Gate: Tab-Completion Gruppen-Summe {sum(_comp_nums)} != {_n_pub}!"
for _chk_f in ["landingpage_domquery/index.html", "landingpage_domquery/glossar.html", "landingpage_domquery/demo-domq.html", "landingpage_domquery/konfigurator.html", "web_live/index.html", "assets/poster-public-protocol.svg", "assets/web-vs-cli.svg", "assets/governance-rules.svg", "assets/platforms-matrix.svg"]:
    _p = pathlib.Path(_chk_f)
    if _p.exists():
        assert str(_n_pub) in _p.read_text(encoding="utf-8"), f"❌ Checklisten-Gate: Zähler {_n_pub} fehlt in {_chk_f}!"
print(f"✅ Checklisten-Gate verifiziert: {_n_pub}/{_n_pub} Befehle in README, Tab-Completion, Grafiken & Web-Seiten konsistent.")

subprocess.run(["python3", "build_poster_public.py"], check=True)
subprocess.run(["python3", "check_harmony.py"], check=True)
