import re, html, math, shutil, subprocess
from pathlib import Path

ver = Path("VERSION").read_text(encoding="utf-8").strip()
src_path = Path("lib/70_wrappers_ui_comp.zsh") if Path("lib/70_wrappers_ui_comp.zsh").exists() else Path("domquery.zsh")
src = src_path.read_text(encoding="utf-8")

import json
valid_cmds = {k for k in json.loads(Path("cmd_meta.json").read_text(encoding="utf-8")) if k != "domq-aimg"}

def parse_group(var_name):
    m = re.search(rf"{var_name}=\((.*?)\n\s*\)", src, re.S)
    if not m:
        return []
    return sorted(c for c in re.findall(r"'(domq(?:-[a-z0-9]+)?):", m.group(1)) if c in valid_cmds)

g_check = parse_group("g_check")
g_sec   = parse_group("g_sec")
g_gen   = parse_group("g_gen")
g_watch = parse_group("g_watch")
g_sys   = parse_group("g_sys")

cols = [
    ("LAYER 5 · DOMAIN-CHECKS", "#38bdf8", g_check),
    ("LAYER 4 · ANALYSE & SECURITY", "#34d399", g_sec),
    ("LAYER 3 · GENERATOR & WATCH", "#fbbf24", sorted(g_gen + g_watch)),
    ("LAYER 2 · SYSTEM & COCKPIT", "#c084fc", g_sys),
]
total_cmds = sum(len(c[2]) for c in cols)

blocks = []
for i, (title, col, clist) in enumerate(cols):
    x = 30 + i * 392
    rows_per_col = max(10, math.ceil(len(clist) / 2))
    dy = min(36, int(370 / rows_per_col))
    items = "".join(
        f"<text x='{x+14+(j//rows_per_col)*182}' y='{376+(j%rows_per_col)*dy}' fill='#e2e8f0' font-size='12.5' font-family='monospace'>{j+1:02d} {html.escape(c)}</text>"
        for j, c in enumerate(clist)
    )
    blocks.append(
        f"<rect x='{x}' y='315' width='376' height='485' rx='8' fill='#09111e' stroke='{col}' stroke-width='1.5'/>"
        f"<rect x='{x}' y='315' width='376' height='32' rx='8' fill='{col}' fill-opacity='0.18'/>"
        f"<text x='{x+14}' y='336' fill='{col}' font-size='12' font-weight='700' font-family='monospace'>{html.escape(f'{title} ({len(clist)})')}</text>{items}"
    )

protos = [
    ("RDAP · RFC 7480–7484", "HTTPS/443 JSON · Bootstrap IANA"),
    ("DNS / DoH · RFC 8484", "A/AAAA/MX/TXT/NS · SPF/DMARC/DKIM"),
    ("WHOIS · RFC 3912", "TCP Port 43 · .eu / Legacy Fallback"),
    ("TLS / HTTP · RFC 8446", "X.509 Chain · HSTS/CSP/Tech-Stack"),
    ("IDNA2008 · RFC 5891", "xn-- ACE <-> Unicode · UTS #39 Guard"),
    ("MCP · JSON-RPC 2.0", "stdio Bridge · KI-Agenten & --json"),
]
p_svg = "".join(
    f"<rect x='{30+i*261}' y='185' width='248' height='74' rx='6' fill='#0b1526' stroke='#334155'/>"
    f"<text x='{42+i*261}' y='212' fill='#38bdf8' font-size='12' font-weight='700' font-family='monospace'>{html.escape(p[0])}</text>"
    f"<text x='{42+i*261}' y='236' fill='#94a3b8' font-size='11' font-family='monospace'>{html.escape(p[1])}</text>"
    for i, p in enumerate(protos)
)

svg = f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 900" style="width:100%;height:auto;max-width:100vw;display:block;background:#040812">
<rect width="1600" height="900" fill="#040812"/>
<rect x="16" y="16" width="1568" height="868" rx="12" fill="none" stroke="#1e293b" stroke-width="2"/>
<text x="32" y="56" fill="#38bdf8" font-size="24" font-weight="800" font-family="monospace">MKIT-DOMQUERY PROTOCOL &amp; ARCHITECTURE WALLCHART · PUBLIC EDITION ({html.escape(ver)})</text>
<text x="32" y="80" fill="#94a3b8" font-size="13" font-family="monospace">TCP/IP-STYLE REFERENCE POSTER · {total_cmds} PUBLIC COMMANDS · ZSH / BASH / POWERSHELL · ZERO-TELEMETRY · AI GENERATED</text>
<rect x="30" y="102" width="1540" height="64" rx="6" fill="#0b1526" stroke="#38bdf8"/>
<text x="46" y="128" fill="#f8fafc" font-size="13" font-weight="700" font-family="monospace">PIPELINE: [CLI INPUT] -&gt; [IDNA2008 NORMALIZER] -&gt; [15-MIN RDAP CACHE] -&gt; [PARALLEL RDAP / DoH / PORT-43 / TLS] -&gt; [SCORING] -&gt; [TEXT | --JSON | HTML/PDF | MCP]</text>
<text x="46" y="150" fill="#64748b" font-size="11.5" font-family="monospace">GLOBAL FLAGS: --cache | --cache-clear | --compact | --detail | --demo | --json | --belegt | --nolog | --live | --help</text>
{p_svg}
<text x="32" y="296" fill="#f8fafc" font-size="14" font-weight="700" font-family="monospace">COMMAND MATRIX · {total_cmds} PUBLIC CLI MODULES (BY PROTOCOL LAYER)</text>
{''.join(blocks)}
<text x="32" y="836" fill="#64748b" font-size="11.5" font-family="monospace">STORAGE: ~/.domquery/ (Binaries, cmd_meta.json, .rdap_cache/, SHA256SUMS)  |  OUTPUT: ~/_/DomQuery/ (logs/, exports/, exposes/, cards/, brand/)</text>
<text x="32" y="860" fill="#475569" font-size="11" font-family="monospace">DomQuery.de · live.domquery.de · MIT License · EU AI Act Art. 50 (AI GENERATED) · Ohne Gewaehr</text>
</svg>"""

Path("assets/poster-public-protocol.svg").write_text(svg, encoding="utf-8")
if Path("landingpage_domquery/assets").is_dir():
    shutil.copy2("assets/poster-public-protocol.svg", "landingpage_domquery/assets/poster-public-protocol.svg")
if shutil.which("rsvg-convert"):
    subprocess.run(["rsvg-convert", "-f", "pdf", "-o", "assets/poster-public-protocol.pdf", "assets/poster-public-protocol.svg"], check=True)
    if Path("landingpage_domquery/assets").is_dir():
        shutil.copy2("assets/poster-public-protocol.pdf", "landingpage_domquery/assets/poster-public-protocol.pdf")
print(f"OK: Dynamisches Public-Poster erzeugt ({ver} · {total_cmds} Befehle: {', '.join(str(len(c[2])) for c in cols)}).")
