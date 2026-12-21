#!/usr/bin/env python3
# MKIT-DomQuery | Hero-SVG & Surprise Studio (MIT License, AI GENERATED - EU AI Act Art. 50)
import sys, re, html, hashlib, random
from pathlib import Path

THEMES = [
    (("ai","ki","cloud","tech","cyber","data","net","dev","app","code","bit","byte","soft","sys","bot","lab","grid"),
     "TECH & DIGITAL ARCHITECTURE", "Next-Gen Cloud, KI & digitale Infrastruktur", "#020617", "#0f172a", "#38bdf8", "#818cf8"),
    (("eco","green","bio","solar","natur","wald","energy","wind","klima","clean","earth","aqua"),
     "CLEANTECH & SUSTAINABILITY", "Nachhaltige Innovation & grüne Zukunftstechnologie", "#022c22", "#064e3b", "#10b981", "#a3e635"),
    (("fin","pay","bank","invest","capital","tax","law","legal","consult","pro","wert","gold","trust"),
     "FINANCE, TRUST & ADVISORY", "Strategisches Kapital, Sicherheit & Präzision", "#090d16", "#1e293b", "#f59e0b", "#38bdf8"),
    (("studio","art","design","media","nova","pulse","flow","werk","form","kraft","pixel","vision"),
     "BRAND, DESIGN & CREATIVE LAB", "Markenidentität, Ästhetik & digitales Erlebnis", "#1e1b4b", "#311042", "#f43f5e", "#c084fc"),
    (("shop","store","markt","deal","trade","cargo","logistik","box","pack","buy","commerce"),
     "COMMERCE & SMART LOGISTICS", "Skalierbarer E-Commerce & vernetzte Warenströme", "#0f172a", "#1e293b", "#fb923c", "#2dd4bf"),
    (("med","health","care","vita","doc","praxis","fit","well","life","pharma"),
     "HEALTH, LIFE & CARE", "Moderne Gesundheit, Prävention & Lebensqualität", "#042f2e", "#115e59", "#2dd4bf", "#60a5fa"),
]

def build_hero_svg(dom: str, ver: str = "v4.36.0", status: str = "", score: str = "") -> str:
    dom = dom.lstrip("@").strip().lower()
    if not dom:
        wf = Path(__file__).with_name("de_words.txt")
        words = [w.strip().lower() for w in wf.read_text(encoding="utf-8", errors="ignore").splitlines() if 4 <= len(w.strip()) <= 7 and w.strip().isalpha()] if wf.exists() else ["nova","pulse","cloud","werk","kraft","stern"]
        dom = random.choice(words) + random.choice(["lab","hub","pro","x","io","net","werk","studio"]) + ".de"
    if "." not in dom:
        dom += ".de"
    base, tld = dom.split(".", 1)
    h = int(hashlib.sha256(base.encode("utf-8")).hexdigest()[:8], 16)
    cat, claim, bg1, bg2, c1, c2 = ("EXECUTIVE BRAND IDENTITY", "Unverwechselbare digitale Markenidentität & Domain-Asset", "#090d16", "#172554", "#38bdf8", "#34d399")
    for kws, t_cat, t_claim, t_bg1, t_bg2, t_c1, t_c2 in THEMES:
        if any(k in base for k in kws):
            cat, claim, bg1, bg2, c1, c2 = t_cat, t_claim, t_bg1, t_bg2, t_c1, t_c2
            break
    mono = re.sub(r"[^A-Za-z0-9]", "", base)[:3].upper() or "DOM"
    w1, w2, r_orb = 120 + (h % 90), 210 + ((h >> 4) % 80), 68 + (h % 34)
    disp, btitle = html.escape(dom), html.escape(base.capitalize() + "." + tld)
    badge = f"STATUS: {html.escape(status)} · SCORE: {html.escape(score)}" if status else "SURPRISE BRAND STUDIO · 100 % OFFLINE CONCEPT"
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 920 330" width="920" height="330" style="display:block;border-radius:14px">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0%" stop-color="{bg1}"/><stop offset="100%" stop-color="{bg2}"/></linearGradient>
    <linearGradient id="ac" x1="0" y1="0" x2="1" y2="0"><stop offset="0%" stop-color="{c1}"/><stop offset="100%" stop-color="{c2}"/></linearGradient>
  </defs>
  <rect width="920" height="330" rx="14" fill="url(#bg)"/>
  <circle cx="810" cy="65" r="{r_orb}" fill="{c1}" opacity="0.14"/>
  <circle cx="860" cy="270" r="{r_orb+24}" fill="{c2}" opacity="0.12"/>
  <path d="M0 285 Q 240 {w1} 480 275 T 920 {w2}" fill="none" stroke="url(#ac)" stroke-width="2.5" opacity="0.45"/>
  <rect x="34" y="30" width="64" height="64" rx="16" fill="url(#ac)" opacity="0.18" stroke="{c1}" stroke-width="1.5"/>
  <text x="66" y="70" text-anchor="middle" fill="#f8fafc" font-family="ui-monospace,SFMono-Regular,Menlo,monospace" font-size="22" font-weight="800">{html.escape(mono)}</text>
  <text x="114" y="54" fill="{c1}" font-family="ui-monospace,SFMono-Regular,Menlo,monospace" font-size="11" font-weight="700" letter-spacing="1.5">{html.escape(cat)}</text>
  <text x="114" y="86" fill="#ffffff" font-family="-apple-system,Segoe UI,sans-serif" font-size="29" font-weight="800">{btitle}</text>
  <rect x="34" y="114" width="495" height="28" rx="14" fill="#0f172a" stroke="{c1}" stroke-width="1"/>
  <text x="50" y="132" fill="{c2}" font-family="ui-monospace,SFMono-Regular,Menlo,monospace" font-size="11" font-weight="700">{badge}</text>
  <text x="36" y="172" fill="#e2e8f0" font-family="-apple-system,Segoe UI,sans-serif" font-size="14" font-weight="600">{html.escape(claim)}</text>
  <text x="36" y="200" fill="#94a3b8" font-family="-apple-system,Segoe UI,sans-serif" font-size="12">• Primär-Domain: {disp} · TLD .{html.escape(tld)} · {len(base)} Zeichen</text>
  <text x="36" y="222" fill="#94a3b8" font-family="-apple-system,Segoe UI,sans-serif" font-size="12">• Signet-DNA: [{html.escape(mono)}] · Palette {c1} / {c2}</text>
  <text x="36" y="304" fill="#64748b" font-family="ui-monospace,SFMono-Regular,Menlo,monospace" font-size="10">MKIT-DomQuery {html.escape(ver)} · DomQuery.de · AI GENERATED (EU AI Act Art. 50)</text>
  <g transform="translate(555,34)">
    <rect width="330" height="260" rx="12" fill="#0f172a" stroke="#334155" stroke-width="1.5"/>
    <circle cx="18" cy="16" r="4.5" fill="#ef4444"/><circle cx="32" cy="16" r="4.5" fill="#f59e0b"/><circle cx="46" cy="16" r="4.5" fill="#22c55e"/>
    <rect x="64" y="8" width="248" height="16" rx="8" fill="#1e293b"/>
    <text x="188" y="19" text-anchor="middle" fill="#94a3b8" font-family="ui-monospace,SFMono-Regular,Menlo,monospace" font-size="9.5">https://{disp}</text>
    <rect x="18" y="42" width="294" height="112" rx="10" fill="url(#bg)" stroke="{c1}" stroke-width="1" stroke-opacity="0.4"/>
    <text x="34" y="76" fill="#ffffff" font-family="-apple-system,Segoe UI,sans-serif" font-size="18" font-weight="800">{html.escape(base.upper())}</text>
    <text x="34" y="98" fill="#cbd5e1" font-family="-apple-system,Segoe UI,sans-serif" font-size="10.5">{html.escape(claim if len(claim)<=42 else claim[:42].rsplit(" ",1)[0]+"…")}</text>
    <rect x="34" y="114" width="108" height="24" rx="6" fill="{c1}"/>
    <text x="88" y="130" text-anchor="middle" fill="#020617" font-family="-apple-system,Segoe UI,sans-serif" font-size="10" font-weight="800">Jetzt entdecken →</text>
    <rect x="18" y="168" width="90" height="72" rx="8" fill="#1e293b"/><text x="30" y="190" fill="{c1}" font-family="monospace" font-size="9" font-weight="700">01 · BRAND</text><text x="30" y="210" fill="#e2e8f0" font-family="sans-serif" font-size="10">.{html.escape(tld)} Fokus</text>
    <rect x="120" y="168" width="90" height="72" rx="8" fill="#1e293b"/><text x="132" y="190" fill="{c2}" font-family="monospace" font-size="9" font-weight="700">02 · TRUST</text><text x="132" y="210" fill="#e2e8f0" font-family="sans-serif" font-size="10">TLS &amp; DNS</text>
    <rect x="222" y="168" width="90" height="72" rx="8" fill="#1e293b"/><text x="234" y="190" fill="#f8fafc" font-family="monospace" font-size="9" font-weight="700">03 · REACH</text><text x="234" y="210" fill="#e2e8f0" font-family="sans-serif" font-size="10">Multi-TLD</text>
  </g>
</svg>'''


def build_surprise_art_svg(dom: str, ver: str = "v4.36.17") -> str:
    import os
    rng = random.Random(int.from_bytes(os.urandom(8) + dom.encode("utf-8", "ignore"), "big"))
    dom = dom.lstrip("@").strip().lower()
    if "." not in dom: dom += ".de"
    base, tld = dom.split(".", 1)
    b = base.lower()
    W, H = 920, 210
    if any(k in b for k in ("apfel","apple","obst","kirsch","birne","baum","wald","natur","garten","blume","eco","green","bio")):
        lbl = "NATUR & APFELBAUM · MOTIV-INTERPRETATION"
        s1, s2 = rng.choice([("#0c4a6e","#38bdf8"),("#1e1b4b","#fb923c"),("#064e3b","#6ee7b7")])
        sx, tx = rng.randint(100,820), rng.randint(360,560)
        spots = [(tx-50,88),(tx-20,64),(tx+16,72),(tx+46,90),(tx-6,104),(tx+28,108),(tx-34,112)]
        rng.shuffle(spots)
        ap = "".join(f"<circle cx='{x}' cy='{y}' r='7' fill='{rng.choice(['#ef4444','#dc2626','#f97316','#eab308'])}'/><circle cx='{x-2}' cy='{y-2}' r='2' fill='#fef08a'/>" for x,y in spots[:6]) if any(k in b for k in ("apfel","apple","obst")) else ""
        art = f"<defs><linearGradient id='ss' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='{s1}'/><stop offset='100%' stop-color='{s2}'/></linearGradient></defs><rect width='{W}' height='{H}' rx='14' fill='url(#ss)'/><circle cx='{sx}' cy='48' r='22' fill='#fde047'/><path d='M0 158 Q 280 132 560 156 T {W} 142 L {W} {H} L 0 {H} Z' fill='#166534'/><path d='M0 178 Q 420 162 920 176 L {W} {H} L 0 {H} Z' fill='#14532d'/><rect x='{tx-10}' y='102' width='20' height='86' fill='#78350f'/><circle cx='{tx}' cy='80' r='54' fill='#15803d'/><circle cx='{tx-46}' cy='96' r='40' fill='#22c55e' opacity='.92'/><circle cx='{tx+46}' cy='94' r='40' fill='#16a34a' opacity='.95'/>{ap}"
    elif any(k in b for k in ("zuhause","haus","heim","home","wohn","immo","villa","dach","bau","architekt","loft")):
        lbl = "ZUHAUSE & ARCHITEKTUR · MOTIV-INTERPRETATION"
        night = rng.choice([True, False])
        s1, s2 = ("#090d16","#1e3a8a") if night else ("#0284c7","#bae6fd")
        wall, roof, win = rng.choice(["#f8fafc","#fef3c7","#fed7aa"]), rng.choice(["#dc2626","#9a3412","#1d4ed8"]), ("#facc15" if night else "#38bdf8")
        hx = rng.randint(360,440)
        deco = "".join(f"<circle cx='{rng.randint(30,890)}' cy='{rng.randint(16,75)}' r='1.5' fill='#fff' opacity='.8'/>" for _ in range(20)) if night else f"<circle cx='{rng.randint(120,800)}' cy='44' r='20' fill='#fde047'/>"
        art = f"<defs><linearGradient id='hs' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='{s1}'/><stop offset='100%' stop-color='{s2}'/></linearGradient></defs><rect width='{W}' height='{H}' rx='14' fill='url(#hs)'/>{deco}<path d='M0 166 Q 460 148 920 164 L {W} {H} L 0 {H} Z' fill='#15803d'/><rect x='{hx+108}' y='52' width='16' height='34' fill='#475569'/><circle cx='{hx+120}' cy='40' r='6' fill='#e2e8f0' opacity='.45'/><rect x='{hx}' y='96' width='144' height='74' rx='4' fill='{wall}'/><polygon points='{hx-16},98 {hx+72},44 {hx+160},98' fill='{roof}'/><rect x='{hx+59}' y='128' width='26' height='42' rx='3' fill='#78350f'/><rect x='{hx+16}' y='112' width='26' height='22' rx='3' fill='{win}' stroke='#334155' stroke-width='2'/><rect x='{hx+102}' y='112' width='26' height='22' rx='3' fill='{win}' stroke='#334155' stroke-width='2'/><circle cx='{hx-46}' cy='138' r='24' fill='#166534'/><rect x='{hx-49}' y='156' width='6' height='20' fill='#78350f'/><circle cx='{hx+190}' cy='142' r='20' fill='#22c55e'/><rect x='{hx+187}' y='158' width='6' height='18' fill='#78350f'/>"
    elif any(k in b for k in ("kaffee","coffee","cafe","bistro","back","brot","food","koch","kueche","küche","wein","bier","genuss")):
        lbl = "KAFFEE & KULINARIK · MOTIV-INTERPRETATION"
        cx = rng.randint(360,560)
        art = f"<rect width='{W}' height='{H}' rx='14' fill='#1c1917'/><circle cx='{cx}' cy='110' r='105' fill='#f59e0b' opacity='.14'/><ellipse cx='{cx}' cy='168' rx='92' ry='14' fill='#d6d3d1'/><path d='M{cx-52} 92 L{cx+52} 92 L{cx+40} 160 Q{cx} 172 {cx-40} 160 Z' fill='#f8fafc'/><path d='M{cx+50} 104 Q{cx+80} 104 {cx+80} 128 Q{cx+80} 150 {cx+44} 148' fill='none' stroke='#f8fafc' stroke-width='9'/><ellipse cx='{cx}' cy='92' rx='52' ry='10' fill='#78350f'/><path d='M{cx-20} 74 Q{cx-28} 56 {cx-16} 40 M{cx} 70 Q{cx+10} 52 {cx-2} 34 M{cx+20} 74 Q{cx+28} 56 {cx+16} 40' fill='none' stroke='#fde68a' stroke-width='3.5' stroke-linecap='round'/>"
    elif any(k in b for k in ("berg","alpen","gipfel","reise","travel","meer","see","insel","urlaub","welt","pfad","tour","strand")):
        lbl = "BERG, MEER & REISE · MOTIV-INTERPRETATION"
        sx, p1, p2 = rng.randint(140,780), rng.randint(260,360), rng.randint(520,640)
        art = f"<defs><linearGradient id='ms' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#0f172a'/><stop offset='100%' stop-color='#0284c7'/></linearGradient></defs><rect width='{W}' height='{H}' rx='14' fill='url(#ms)'/><circle cx='{sx}' cy='48' r='22' fill='#fde047'/><polygon points='160,162 {p1},48 480,162' fill='#334155'/><polygon points='{p1},48 {p1-26},84 {p1},76 {p1+26},84' fill='#f8fafc'/><polygon points='410,162 {p2},42 780,162' fill='#1e293b'/><polygon points='{p2},42 {p2-28},80 {p2},72 {p2+28},80' fill='#f8fafc'/><rect x='0' y='162' width='{W}' height='48' fill='#0369a1' opacity='.85'/>"
    elif any(k in b for k in ("auto","car","mobil","drive","motor","rad","bike","speed","bahn","flug","air","cargo","logistik")):
        lbl = "MOBILITÄT & DYNAMIK · MOTIV-INTERPRETATION"
        cc, cx = rng.choice(["#38bdf8","#f97316","#22c55e","#f43f5e","#facc15"]), rng.randint(320,520)
        art = f"<rect width='{W}' height='{H}' rx='14' fill='#090d16'/><rect x='0' y='162' width='{W}' height='48' fill='#1e293b'/><line x1='40' y1='184' x2='880' y2='184' stroke='#facc15' stroke-width='3' stroke-dasharray='26 18'/><path d='M{cx-95} 148 L{cx-75} 116 L{cx-32} 92 L{cx+46} 92 L{cx+84} 118 L{cx+105} 148 Z' fill='{cc}'/><circle cx='{cx-56}' cy='150' r='18' fill='#0f172a' stroke='#94a3b8' stroke-width='4'/><circle cx='{cx+62}' cy='150' r='18' fill='#0f172a' stroke='#94a3b8' stroke-width='4'/>"
    elif any(k in b for k in ("musik","music","sound","audio","ton","klang","beat","radio","podcast","voice","song")):
        lbl = "MUSIK & SOUND · MOTIV-INTERPRETATION"
        c1, c2 = rng.choice([("#38bdf8","#c084fc"),("#f43f5e","#fb923c"),("#34d399","#38bdf8")])
        bars = "".join(f"<rect x='{56+i*24}' y='{102-(h:=rng.randint(22,126))//2}' width='14' height='{h}' rx='7' fill='{c1 if i%2==0 else c2}'/>" for i in range(34))
        art = f"<rect width='{W}' height='{H}' rx='14' fill='#090d16'/>{bars}"
    elif any(k in b for k in ("fin","bank","geld","gold","invest","kapital","wert","tax","steuer","aktie","pay","crypto","coin","trust")):
        lbl = "FINANZEN & WACHSTUM · MOTIV-INTERPRETATION"
        bars = "".join(f"<rect x='{150+i*115}' y='{172-(h:=42+i*22)}' width='68' height='{h}' rx='8' fill='#38bdf8' opacity='{0.45+i*0.1}'/>" for i in range(6))
        art = f"<rect width='{W}' height='{H}' rx='14' fill='#090d16'/>{bars}<polyline points='184,136 299,114 414,96 529,72 644,48 759,28' fill='none' stroke='#fbbf24' stroke-width='4.5' stroke-linecap='round'/><circle cx='759' cy='28' r='8' fill='#fbbf24'/>"
    elif any(k in b for k in ("med","health","arzt","praxis","pflege","care","vita","herz","fit","yoga","well","life","gesund")):
        lbl = "GESUNDHEIT & BALANCE · MOTIV-INTERPRETATION"
        art = f"<rect width='{W}' height='{H}' rx='14' fill='#042f2e'/><circle cx='460' cy='102' r='78' fill='#2dd4bf' opacity='.16'/><path d='M460 156 C460 156 392 112 392 74 C392 52 410 38 430 38 C444 38 455 47 460 58 C465 47 476 38 490 38 C510 38 528 52 528 74 C528 112 460 156 460 156 Z' fill='#f43f5e' opacity='.9'/><polyline points='140,104 375,104 405,76 432,134 462,64 488,118 512,104 780,104' fill='none' stroke='#ffffff' stroke-width='4' stroke-linecap='round' stroke-linejoin='round'/>"
    elif any(k in b for k in ("color","colour","farb","bunt","art","kunst","design","maler","grafik","pixel","studio","galerie")):
        m = re.search(r"(\d+)", b)
        cnt = max(3, min(8, int(m.group(1)))) if m else 4
        lbl = f"{cnt} FARBFELDER · MOTIV-INTERPRETATION"
        cols = rng.sample(["#ef4444","#f97316","#facc15","#22c55e","#06b6d4","#3b82f6","#8b5cf6","#ec4899","#14b8a6","#f43f5e","#a3e635"], cnt)
        mode = rng.choice(["grid","circles","bars"])
        parts = [f"<rect width='{W}' height='{H}' rx='14' fill='#090d16'/>"]
        if mode == "grid" and cnt == 4:
            sx, sy = rng.randint(320,600), rng.randint(82,128)
            for (rx,ry,rw,rh), c in zip([(16,16,sx-21,sy-21),(sx+5,16,W-sx-21,sy-21),(16,sy+5,sx-21,H-sy-21),(sx+5,sy+5,W-sx-21,H-sy-21)], cols):
                parts.append(f"<rect x='{rx}' y='{ry}' width='{rw}' height='{rh}' rx='10' fill='{c}'/><text x='{rx+14}' y='{ry+25}' fill='#090d16' font-family='monospace' font-size='11' font-weight='800'>{c.upper()}</text>")
        elif mode == "circles":
            for i, c in enumerate(cols):
                cx, cy, r = 130 + i*((W-260)//max(1,cnt-1)) + rng.randint(-18,18), rng.randint(70,138), rng.randint(40,62)
                parts.append(f"<circle cx='{cx}' cy='{cy}' r='{r}' fill='{c}' opacity='.9'/><text x='{cx}' y='{cy+4}' text-anchor='middle' fill='#090d16' font-family='monospace' font-size='10' font-weight='800'>{c.upper()}</text>")
        else:
            bw = (W - 32 - (cnt-1)*10) // cnt
            for i, c in enumerate(cols):
                rx, ry = 16 + i*(bw+10), rng.randint(16,42)
                parts.append(f"<rect x='{rx}' y='{ry}' width='{bw}' height='{H-ry-rng.randint(16,42)}' rx='10' fill='{c}'/><text x='{rx+12}' y='{ry+24}' fill='#090d16' font-family='monospace' font-size='11' font-weight='800'>{c.upper()}</text>")
        art = "".join(parts)
    else:
        lbl = f"UNIKAT-MARKENBILD · {b.upper()}"
        bg, c1, c2, c3 = rng.choice([("#0f172a","#38bdf8","#34d399","#f59e0b"),("#1e1b4b","#f43f5e","#c084fc","#38bdf8"),("#022c22","#10b981","#a3e635","#facc15")])
        items = [f"<rect width='{W}' height='{H}' rx='14' fill='{bg}'/>", f"<path d='M0 {rng.randint(140,175)} Q 300 {rng.randint(90,140)} 600 {rng.randint(135,170)} T {W} 145 L {W} {H} L 0 {H} Z' fill='{c1}' opacity='.22'/>"]
        for i, ch in enumerate(b[:10]):
            v = ord(ch) + rng.randint(1, 120)
            cx, cy, r, c = 75 + i*82 + rng.randint(-15,15), 45 + (v%110), 16 + (v%25), [c1,c2,c3][i%3]
            items.append(f"<circle cx='{cx}' cy='{cy}' r='{r}' fill='{c}' opacity='.75'/>" if i%2==0 else f"<rect x='{cx-r}' y='{cy-r}' width='{r*2}' height='{r*2}' rx='8' fill='{c}' opacity='.7' transform='rotate({(v%45)-22} {cx} {cy})'/>")
        art = "".join(items)
    return f"<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 {W} {H}' width='{W}' height='{H}' style='display:block;border-radius:14px'>{art}<rect x='16' y='174' width='450' height='22' rx='7' fill='#020617' opacity='.75'/><text x='26' y='189' fill='#f8fafc' font-family='monospace' font-size='10' font-weight='700'>✨ {html.escape(lbl)} · {html.escape(dom)}</text></svg>"

if __name__ == "__main__":
    d = sys.argv[1] if len(sys.argv) > 1 else ""
    v = sys.argv[2] if len(sys.argv) > 2 else "v4.36.0"
    s = sys.argv[3] if len(sys.argv) > 3 else ""
    sc = sys.argv[4] if len(sys.argv) > 4 else ""
    print(build_hero_svg(d, v, s, sc))
