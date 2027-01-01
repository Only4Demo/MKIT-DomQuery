import json, html, subprocess, re
from pathlib import Path

ROOT = Path(".")
ver = (ROOT / "VERSION").read_text(encoding="utf-8").strip()
meta = json.loads((ROOT / "cmd_meta.json").read_text(encoding="utf-8"))
pub_cmds = sorted(k for k in meta if k != "domq-aimg")

CAT = {
    "domq-all":"Domain-Checks","domq-bdio":"Domain-Checks","domq-card":"Domain-Checks","domq-check":"Domain-Checks",
    "domq-de":"Domain-Checks","domq-expose":"Domain-Checks","domq-file":"Domain-Checks","domq-market":"Domain-Checks",
    "domq-matrix":"Domain-Checks","domq-qr":"Domain-Checks","domq-score":"Domain-Checks","domq-set":"Domain-Checks","domq-trace":"Domain-Checks",
    "domq-caa":"Analyse & Sicherheit","domq-dns":"Analyse & Sicherheit","domq-dpma":"Analyse & Sicherheit","domq-info":"Analyse & Sicherheit","domq-mail":"Analyse & Sicherheit",
    "domq-price":"Analyse & Sicherheit","domq-puny":"Analyse & Sicherheit","domq-social":"Analyse & Sicherheit","domq-ssl":"Analyse & Sicherheit","domq-sub":"Analyse & Sicherheit",
    "domq-tech":"Analyse & Sicherheit","domq-typo":"Analyse & Sicherheit","domq-wayback":"Analyse & Sicherheit","domq-whois":"Analyse & Sicherheit",
    "domq-combo":"Generator & Serien","domq-gen":"Generator & Serien","domq-th":"Generator & Serien",
    "domq-diff":"Watchlist & Automation","domq-expire":"Watchlist & Automation","domq-export":"Watchlist & Automation","domq-fav":"Watchlist & Automation",
}
FLAG_DESC = {
    "--help":"Zeigt die kompakte 4-Zeilen-Hilfebox im Terminal an",
    "--json":"Strukturierte JSON-Ausgabe für Skripte, Pipes & KI-Agenten",
    "--compact":"Einzeilige Kompakt-Ansicht mit Fortschrittsbalken",
    "--detail":"Erweiterte Detail- & Diagnose-Ausgabe",
    "--demo":"Deterministischer Offline-Demo-Modus ohne Netzwerklast",
    "--cache":"Nutzt den lokalen 15-Minuten-RDAP-Cache",
    "--cache-clear":"Leert den lokalen 15-Minuten-RDAP-Cache sofort",
    "--live":"Erzwingt Live-Statuszeilen auch bei Umleitung",
    "--belegt":"Blendet BELEGT-Zeilen in der Logdatei aus",
    "--nolog":"Deaktiviert die automatische Protokollierung unter ~/_/DomQuery/",
    "--check":"Prüft erzeugte Varianten direkt auf Verfügbarkeit",
    "--all":"Erweitert die Prüfung auf alle TLDs bzw. Register",
    "--open":"Öffnet erzeugte Dateien oder Register-Links direkt",
    "--audit":"Führt den erweiterten Sicherheits- & Readiness-Audit aus",
    "--full":"Aktiviert den vollständigen All-in-One-Prüfumfang",
}

md = [f"# MKIT-DomQuery Befehls-Glossar ({len(pub_cmds)} öffentliche Befehle · {ver})\n",
      "Vollständige Referenz aller öffentlichen CLI-Befehle mit Aufruf-Syntax, Parametern, Kernfunktionen und Output-Modi (AI GENERATED · Ohne Gewähr).\n",
      "## Schnellnavigation (A–Z)\n",
      " · ".join(f"[`{c}`](#{c})" for c in pub_cmds) + "\n"]
cards = []
for idx, cmd in enumerate(pub_cmds, 1):
    syntax, desc, flags = meta[cmd]
    cat = CAT.get(cmd, "Verwaltung & System")
    ex = f"{cmd} domquery.de --demo" if "--demo" in flags else (f"{cmd} mysamplename.de" if "<domain" in syntax.lower() else cmd)
    md += [f"\n---\n\n### {idx}. `{cmd}`\n", f"- **Kategorie:** {cat}\n", f"- **Aufruf:** `{syntax}`\n",
           f"- **Funktion:** {desc}\n", f"- **Praxisbeispiel:** `{ex}`\n", "- **Parameter & Flags:**\n"]
    f_html = []
    for fl in [x for x in flags if x.startswith('-')]:
        fd = FLAG_DESC.get(fl, f"Befehlsspezifische Option `{fl}` für `{cmd}`")
        md.append(f"  - `{fl}`: {fd}\n")
        f_html.append(f"<li><code>{html.escape(fl)}</code> – {html.escape(fd)}</li>")
    cards.append(f"<article class='card' data-q='{html.escape((cmd+' '+cat+' '+desc+' '+' '.join(flags)).lower())}'>"
                 f"<div class='top'><span class='badge'>{html.escape(cat)}</span><span class='num'>#{idx}</span></div>"
                 f"<h2><code>{html.escape(cmd)}</code></h2><p>{html.escape(desc)}</p>"
                 f"<pre><code>{html.escape(syntax)}</code></pre><ul>{''.join(f_html)}</ul>"
                 f"<div class='ex'>Beispiel: <code>{html.escape(ex)}</code></div></article>")

Path("GLOSSAR.md").write_text("".join(md), encoding="utf-8")
tpl = f"""<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>MKIT-DomQuery Glossar ({len(pub_cmds)} Befehle · {ver})</title>
<style>body{{font-family:-apple-system,Segoe UI,sans-serif;background:#0b1120;color:#e2e8f0;margin:0;padding:2rem}}
.wrap{{max-width:1200px;margin:auto}}h1{{color:#38bdf8}}input{{width:100%;padding:.8rem 1rem;border-radius:10px;border:1px solid #334155;background:#0f172a;color:#f8fafc;font-size:1rem;margin:1rem 0 1.5rem}}
.grid{{display:grid;grid-template-columns:repeat(auto-fill,minmax(340px,1fr));gap:1rem}}.card{{background:#0f172a;border:1px solid #1e293b;border-radius:14px;padding:1.1rem}}
.top{{display:flex;justify-content:space-between;font-size:.8rem;color:#94a3b8}}.badge{{background:#1e293b;color:#38bdf8;padding:.15rem .55rem;border-radius:999px}}
pre{{background:#020617;padding:.6rem;border-radius:8px;overflow-x:auto;color:#a7f3d0}}ul{{padding-left:1.1rem;font-size:.88rem;color:#cbd5e1}}.ex{{font-size:.85rem;color:#fde68a}}</style></head>
<body><div class="wrap"><h1>📖 MKIT-DomQuery Befehls-Glossar ({len(pub_cmds)} öffentliche Befehle · {ver})</h1>
<p><a href="./index.html" style="color:#38bdf8">← Startseite</a> · <a href="./demo-domq.html" style="color:#38bdf8">Demo-Befehle</a> · AI GENERATED (EU AI Act Art. 50) · Ohne Gewähr</p>
<input id="q" type="search" placeholder="Befehl, Flag oder Funktion filtern (z.B. domq-puny, DMARC, --json, RDAP)..." oninput="const v=this.value.toLowerCase();document.querySelectorAll('.card').forEach(c=>c.style.display=c.dataset.q.includes(v)?'':'none')">
<div class="grid">{''.join(cards)}</div></div></body></html>"""
Path("landingpage_domquery/glossar.html").write_text(tpl, encoding="utf-8")
print(f"OK: GLOSSAR.md & landingpage_domquery/glossar.html mit {len(pub_cmds)} Befehlen erzeugt.")
