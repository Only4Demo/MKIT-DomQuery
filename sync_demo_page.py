import threading, time
import sys, time, threading
import json, re, subprocess
from pathlib import Path

ROOT = Path(".")
meta = json.loads((ROOT / "cmd_meta.json").read_text(encoding="utf-8"))
ver = (ROOT / "VERSION").read_text(encoding="utf-8").strip().lstrip("v")
ansi = re.compile(r"\x1b\[[0-9;]*[a-zA-Z]")

def run_zsh(cmd_line):
    p = subprocess.run(["zsh", "-c", f"source ~/.domquery/domquery.zsh >/dev/null 2>&1 && {cmd_line}"], capture_output=True, text=True, timeout=35)
    out = ansi.sub("", (p.stdout or "") + (p.stderr or "")).strip()
    lines = [l for l in out.splitlines() if "Abfrageergebnisse unter Vorbehalt" not in l and "AI-unterstützte Software" not in l and "Hinweise zu Markenrecht" not in l]
    return "\n".join(lines[:22]).strip()

html_p = ROOT / "landingpage_domquery/demo-domq.html"
html = html_p.read_text(encoding="utf-8")
m = re.search(r"const COMMANDS = (\[.*?\]);", html, re.S)
old = {re.sub(r"^\d+\.\s*", "", x["id"]): x for x in json.loads(m.group(1))}

demo_args = {
    "domq-aimg": "domquery.de --demo",
    "domq-audit": "domquery.de --demo --compact",
    "domq-puny": "münchen.de --check --demo",
    "domq-mail": "domquery.de --demo",
    "domq-tech": "domquery.de --demo",
    "domq-wayback": "domquery.de --demo",
    "domq-trace": "domquery.de --demo",
    "domq-score": "mysamplename.de --demo",
    "domq-lab": "domq-dkim --fast",
    "domq-sha256": "mysamplename.de --avalanche",
    "domq-version": "",
    "domq-all": "mysamplename.com mysamplename.eu --nolog",
    "domq-de": "mysamplename.de --nolog",
    "domq-set": "--dach mysamplename --cache --nolog",
    "domq-check": "mysamplename --cache --nolog",
    "domq-dns": "domquery.de --nolog",
    "domq-ssl": "domquery.de --nolog",
    "domq-whois": "domquery.de --expiry --nolog",
    "domq-info": "domquery.de --nolog",
    "domq-social": "mysamplename --nolog",
    "domq-typo": "domquery.de --limit 5 --nolog",
    "domq-market": "mysamplename.de --nolog",
    "domq-dpma": "mysamplename --nolog",
    "domq-qr": "https://domquery.de",
    "domq-bdio": "mysamplename.de --nolog",
    "domq-card": "domquery.de --theme gold --nolog",
    "domq-expose": "mysamplename.de --cache --nolog",
    "domq-matrix": "mysamplename demo --nolog",
    "domq-help": "",
    "domq-stats": "--nolog",
    "domq-history": "--free",
    "domq-fav": "list",
    "domq-diff": "--watch",
    "domq-expire": "30 --nolog",
    "domq-relax": "--blocks",
    "domq-test": "--offline",

    "domq-price": "de com eu io ai",
    "domq-gen": "--word dom 5 de",
    "domq-combo": "\"smart,cloud\" \"app,lab\" de --nolog",
}

offline_fallbacks = {
    "domq-init": "✅ Konfiguration gespeichert: ~/.domquery/config.env (Set=dach · Modus=detail · Cache=1)",
    "domq-top": "⚡ MKIT-DomQuery · 5-Sekunden-Cheat-Sheet (Top-7-Alltagsbefehle)\n1. domq  2. domq-check  3. domq-de  4. domq-matrix  5. domq-gen  6. domq-expose  7. domq-ui",
    "domq": "--help",
    "domq": "🚀 MKIT-DomQuery v" + ver + " – Schnellstart (domq)\n1) Wunschname prüfen  2) Matrix  3) Namen erfinden  4) TUI-Cockpit (45 Befehle)",
    "domq-ui": "🌐 MKIT-DomQuery v" + ver + " · Interaktives 2-Ebenen-Menü\n1) Schnell-Check  2) Matrix  3) Marken/Social  4) Security\nAlle 43 Befehle in 5 Kategorien auswählbar.",
    "domq-release": "📋 Pre-Release-Checkliste [1/5]..[5/5] -> SemVer-Bump -> SHA256SUMS -> GitHub-Release & NAS-Staging OK",
    "domq-rollback": "🏷️ Verfügbare Releases: v" + ver + " (aktuell), v4.46.0, v4.45.0",
    "domq-uninstall": "🧹 Entfernt ~/.domquery/ & Shell-Profil-Einträge (Logs unter ~/_/DomQuery bleiben erhalten).",
    "domq-update": "🔄 Prüfe Quelle & SHA256SUMS (16 Dateien) -> Toolkit v" + ver + " ist aktuell.",
}

CATS = {"domq-aimg": "Domain-Checks", "domq-all": "Domain-Checks", "domq-bdio": "Domain-Checks", "domq-card": "Domain-Checks", "domq-check": "Domain-Checks", "domq-de": "Domain-Checks", "domq-expose": "Domain-Checks", "domq-file": "Domain-Checks", "domq-market": "Domain-Checks", "domq-matrix": "Domain-Checks", "domq-set": "Domain-Checks", "domq-dns": "Analyse & Sicherheit", "domq-dpma": "Analyse & Sicherheit", "domq-info": "Analyse & Sicherheit", "domq-price": "Analyse & Sicherheit", "domq-qr": "Analyse & Sicherheit", "domq-score": "Analyse & Sicherheit", "domq-social": "Analyse & Sicherheit", "domq-ssl": "Analyse & Sicherheit", "domq-trace": "Analyse & Sicherheit", "domq-typo": "Analyse & Sicherheit", "domq-wayback": "Analyse & Sicherheit", "domq-whois": "Analyse & Sicherheit", "domq-combo": "Generator & Serien", "domq-gen": "Generator & Serien", "domq-th": "Generator & Serien", "domq-diff": "Watchlist & Automation", "domq-expire": "Watchlist & Automation", "domq-export": "Watchlist & Automation", "domq-fav": "Watchlist & Automation"}
z_code = (ROOT / "domquery.zsh").read_text(encoding="utf-8")
p_code = (ROOT / "domquery.ps1").read_text(encoding="utf-8")
def get_flags(cid):
    w_s = z_code.find(cid + "()")
    w_e = z_code.find("\ndomq-", w_s + 10)
    w_blk = z_code[w_s:w_e] if w_s != -1 else ""
    via_run = "_domq_run " in w_blk
    c_fn = "_" + cid.replace("-", "_") + "_core"
    c_s = z_code.find(c_fn)
    c_e = z_code.find("\n_domq_", c_s + 10) if c_s != -1 else -1
    blk = w_blk + (z_code[c_s:c_e] if c_s != -1 else "")
    return {
        "help": via_run or ("--help" in blk),
        "json": via_run or ("--json" in blk),
        "compact": "--compact" in blk,
        "demo": ("--demo" in blk) or ("--offline" in blk),
        "cache": via_run or ("--cache" in blk),
        "nolog": via_run or ("--nolog" in blk),
        "ps1": ("function " + cid) in p_code
    }

items = []
cids = sorted([k for k in meta.keys() if k != 'domq-aimg'], key=str.lower)
_st = {"idx": 0, "cid": "", "run": True}
def _spin():
    f = "⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏"; t = 0
    while _st["run"]:
        i = _st["idx"]
        if i > 0 and _st["cid"] != "domq-expose":
            bar = "█" * int(i * 10 / len(cids)) + "░" * (10 - int(i * 10 / len(cids)))
            sys.stdout.write(f"\r\033[K{f[t%10]} sync_demo_page [{i:02d}/{len(cids)}] {bar} {_st['cid']:<16}")
            sys.stdout.flush()
        t += 1; time.sleep(0.08)
_thr = threading.Thread(target=_spin, daemon=True); _thr.start()
for idx, cid in enumerate(cids, 1):
    _st["idx"], _st["cid"] = idx, cid
    info = meta[cid]
    prev = old.get(cid, {})
    args = demo_args.get(cid, prev.get("args", "mysamplename.de"))
    cat = CATS.get(cid, "Verwaltung & System")
    desc = info[1] if isinstance(info, list) and len(info) > 1 else prev.get("desc", "")
    if cid in offline_fallbacks:
        out = offline_fallbacks[cid]
    elif cid in demo_args:
        out = run_zsh(f"{cid} {args}") or f"▶ {cid} {args}\n✅ Ausführung erfolgreich (v{ver})."
    else:
        out = run_zsh(f"{cid} --help") or f"▶ {cid} {args}\n✅ {desc}"
    items.append({"id": cid, "cat": cat, "name": cid, "win": cid, "args": args, "desc": desc, "out": out, "flags": get_flags(cid)})

_st["run"] = False; _thr.join(timeout=0.2)
sys.stdout.write("\r\033[K"); sys.stdout.flush()
new_html = html[:m.start(1)] + json.dumps(items, ensure_ascii=False) + html[m.end(1):]
new_html = re.sub(r'version:"[0-9.]+"', f'version:"{ver}"', new_html)
html_p.write_text(new_html, encoding="utf-8")
sys.stdout.write("\r\033[K"); sys.stdout.flush()
print(f"✅ demo-domq.html auf {len(items)} Befehle (v{ver}) ohne statische Nummerierung aktualisiert.")
