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
    "domq-audit": "domquery.de --demo",
    "domq-wayback": "domquery.de --demo",
    "domq-trace": "domquery.de --demo",
    "domq-score": "mysamplename.de --demo",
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
    "domq-ui": "🌐 MKIT-DomQuery v" + ver + " · Interaktives 2-Ebenen-Menü\n1) Schnell-Check  2) Matrix  3) Marken/Social  4) Security\nAlle 43 Befehle in 5 Kategorien auswählbar.",
    "domq-release": "📋 Pre-Release-Checkliste [1/5]..[5/5] -> SemVer-Bump -> SHA256SUMS -> GitHub-Release & NAS-Staging OK",
    "domq-rollback": "🏷️ Verfügbare Releases: v" + ver + " (aktuell), v4.46.0, v4.45.0",
    "domq-uninstall": "🧹 Entfernt ~/.domquery/ & Shell-Profil-Einträge (Logs unter ~/_/DomQuery bleiben erhalten).",
    "domq-update": "🔄 Prüfe Quelle & SHA256SUMS (16 Dateien) -> Toolkit v" + ver + " ist aktuell.",
}

items = []
for cid in sorted(meta.keys()):
    info = meta[cid]
    prev = old.get(cid, {})
    args = demo_args.get(cid, prev.get("args", "mysamplename.de"))
    cat = info[0] if isinstance(info, list) and len(info) > 0 else prev.get("cat", "Allgemein")
    desc = info[1] if isinstance(info, list) and len(info) > 1 else prev.get("desc", "")
    if cid in offline_fallbacks:
        out = offline_fallbacks[cid]
    elif cid in demo_args:
        out = run_zsh(f"{cid} {args}") or f"▶ {cid} {args}\n✅ Ausführung erfolgreich (v{ver})."
    else:
        out = run_zsh(f"{cid} --help") or f"▶ {cid} {args}\n✅ {desc}"
    items.append({"id": cid, "cat": cat, "name": cid, "win": cid, "args": args, "desc": desc, "out": out})

new_html = html[:m.start(1)] + json.dumps(items, ensure_ascii=False) + html[m.end(1):]
new_html = re.sub(r'version:"[0-9.]+"', f'version:"{ver}"', new_html)
html_p.write_text(new_html, encoding="utf-8")
print(f"✅ demo-domq.html auf {len(items)} Befehle (v{ver}) ohne statische Nummerierung aktualisiert.")
