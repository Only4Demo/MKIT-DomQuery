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
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 920 330" width="920" height="330" style="display:block;border-radius:14px;box-shadow:0 12px 30px rgba(2,6,23,.25)">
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

if __name__ == "__main__":
    d = sys.argv[1] if len(sys.argv) > 1 else ""
    v = sys.argv[2] if len(sys.argv) > 2 else "v4.36.0"
    s = sys.argv[3] if len(sys.argv) > 3 else ""
    sc = sys.argv[4] if len(sys.argv) > 4 else ""
    print(build_hero_svg(d, v, s, sc))
