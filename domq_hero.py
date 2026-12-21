#!/usr/bin/env python3
# MKIT-DomQuery | Semantic Composite SVG & Optional AI Image Bridge (MIT, AI GENERATED - EU AI Act Art. 50)
import sys, os, re, html, json, base64, random, urllib.request
from pathlib import Path

MOTIFS = [
    (("natur","blatt","baum","wald","apfel","green","eco","bio","garten","blume"), "nature", "NATUR"),
    (("klang","musik","sound","audio","ton","beat","radio","voice","song"), "sound", "AUDIO"),
    (("werb","web","net","digital","online","seo","media","pixel","app","cloud","ai","ki","tech","code"), "web", "WEB & TECH"),
    (("zuhause","haus","heim","home","wohn","immo","villa","bau","architekt","loft"), "home", "ARCHITEKTUR"),
    (("berg","alpen","gipfel","reise","travel","meer","see","insel","welt","tour"), "peak", "HORIZONT"),
    (("kaffee","coffee","cafe","bistro","back","brot","food","koch","wein","genuss"), "cafe", "GENUSS"),
    (("auto","car","mobil","drive","motor","rad","bike","speed","bahn","flug","cargo"), "mobility", "MOBILITÄT"),
    (("fin","bank","geld","gold","invest","kapital","wert","tax","aktie","pay","trust"), "finance", "WACHSTUM"),
    (("med","health","arzt","praxis","pflege","care","vita","herz","fit","yoga","gesund"), "health", "VITALITÄT"),
    (("color","colour","farb","bunt","art","kunst","design","maler","grafik","studio"), "color", "FARBWELT"),
]

def _detect_motifs(base: str):
    b = base.lower()
    hits = []
    for kws, key, label in MOTIFS:
        if any(k in b for k in kws) and key not in [h[0] for h in hits]:
            hits.append((key, label))
        if len(hits) == 2:
            break
    return hits or [("composite", "BRAND IDENTITY")]

def _motif_icon(key: str, cx: int, cy: int, rng: random.Random) -> str:
    if key == "nature":
        return f"<path d='M{cx} {cy+24} C{cx-28} {cy+4} {cx-24} {cy-26} {cx+6} {cy-30} C{cx+26} {cy-6} {cx+20} {cy+18} {cx} {cy+24} Z' fill='#22c55e' opacity='.9'/><path d='M{cx-2} {cy+26} Q{cx} {cy} {cx+4} {cy-22}' stroke='#dcfce7' stroke-width='2' fill='none'/>"
    if key == "sound":
        return "".join(f"<rect x='{cx-26+i*8}' y='{cy-(h:=rng.randint(10,28))}' width='5' height='{h*2}' rx='2.5' fill='#38bdf8'/>" for i in range(7))
    if key == "web":
        return f"<circle cx='{cx}' cy='{cy}' r='26' fill='none' stroke='#38bdf8' stroke-width='2.2'/><ellipse cx='{cx}' cy='{cy}' rx='12' ry='26' fill='none' stroke='#7dd3fc' stroke-width='1.6'/><line x1='{cx-26}' y1='{cy}' x2='{cx+26}' y2='{cy}' stroke='#7dd3fc' stroke-width='1.6'/><path d='M{cx-22} {cy+22} L{cx+26} {cy-24} M{cx+12} {cy-24} L{cx+26} {cy-24} L{cx+26} {cy-10}' stroke='#fbbf24' stroke-width='3.5' fill='none' stroke-linecap='round'/>"
    if key == "home":
        return f"<polygon points='{cx-28},{cy} {cx},{cy-24} {cx+28},{cy}' fill='#f97316'/><rect x='{cx-20}' y='{cy}' width='40' height='24' rx='2' fill='#f8fafc'/><rect x='{cx-6}' y='{cy+8}' width='12' height='16' fill='#78350f'/>"
    if key == "peak":
        return f"<polygon points='{cx-30},{cy+22} {cx-6},{cy-22} {cx+18},{cy+22}' fill='#64748b'/><polygon points='{cx-6},{cy-22} {cx-14},{cy-6} {cx-6},{cy-10} {cx+2},{cy-6}' fill='#f8fafc'/><polygon points='{cx-4},{cy+22} {cx+16},{cy-14} {cx+34},{cy+22}' fill='#38bdf8'/>"
    if key == "cafe":
        return f"<path d='M{cx-18} {cy-6} L{cx+18} {cy-6} L{cx+14} {cy+20} Q{cx} {cy+25} {cx-14} {cy+20} Z' fill='#f8fafc'/><path d='M{cx+17} {cy-2} Q{cx+28} {cy-2} {cx+28} {cy+8} Q{cx+28} {cy+16} {cx+15} {cy+15}' fill='none' stroke='#f8fafc' stroke-width='3.5'/>"
    if key == "mobility":
        return f"<path d='M{cx-28} {cy+12} L{cx-18} {cy-6} L{cx+14} {cy-6} L{cx+28} {cy+12} Z' fill='#38bdf8'/><circle cx='{cx-15}' cy='{cy+14}' r='6' fill='#facc15'/><circle cx='{cx+15}' cy='{cy+14}' r='6' fill='#facc15'/>"
    if key == "finance":
        return f"<rect x='{cx-22}' y='{cy+4}' width='9' height='18' rx='2' fill='#38bdf8'/><rect x='{cx-8}' y='{cy-6}' width='9' height='28' rx='2' fill='#34d399'/><rect x='{cx+6}' y='{cy-18}' width='9' height='40' rx='2' fill='#fbbf24'/>"
    if key == "health":
        return f"<path d='M{cx} {cy+20} C{cx} {cy+20} {cx-24} {cy+4} {cx-24} {cy-10} C{cx-24} {cy-20} {cx-14} {cy-25} {cx-6} {cy-18} L{cx} {cy-12} L{cx+6} {cy-18} C{cx+14} {cy-25} {cx+24} {cy-20} {cx+24} {cy-10} C{cx+24} {cy+4} {cx} {cy+20} {cx} {cy+20} Z' fill='#f43f5e'/>"
    cols = rng.sample(["#ef4444","#facc15","#22c55e","#38bdf8","#a855f7","#f97316"], 4)
    return "".join(f"<rect x='{cx-22+(i%2)*24}' y='{cy-22+(i//2)*24}' width='20' height='20' rx='5' fill='{c}'/>" for i, c in enumerate(cols))

def try_ai_image_bridge(dom: str) -> str:
    """Optional: Fragt lokalen M4-Image-Server oder externe API ab, falls DOMQ_AI_IMG_URL gesetzt ist."""
    ep = os.environ.get("DOMQ_AI_IMG_URL", "").strip()
    if not ep:
        return ""
    try:
        prompt = f"Photorealistic 3D metallic brand typography '{dom}' standing on a sleek architectural stage with semantic visual elements matching '{dom.split('.')[0]}', cinematic daylight, depth of field, high detail, clean composition"
        payload = json.dumps({"prompt": prompt, "width": 1024, "height": 576}).encode("utf-8")
        req = urllib.request.Request(ep, data=payload, headers={"Content-Type": "application/json"}, method="POST")
        with urllib.request.urlopen(req, timeout=25) as resp:
            data = json.loads(resp.read().decode("utf-8", errors="ignore"))
            b64 = data.get("image") or (data.get("images")[0] if isinstance(data.get("images"), list) and data.get("images") else "")
            if b64:
                return b64.split(",", 1)[-1]
    except Exception:
        pass
    return ""

def build_surprise_art_svg(dom: str, ver: str = "v4.36.17") -> str:
    rng = random.Random(int.from_bytes(os.urandom(8) + dom.encode("utf-8", "ignore"), "big"))
    dom = dom.lstrip("@").strip().lower()
    if "." not in dom: dom += ".de"
    base, tld = dom.split(".", 1)
    W, H = 920, 230
    ns = "http:" + chr(47)*2 + "www.w3.org" + chr(47) + "2000" + chr(47) + "svg"
    motifs = _detect_motifs(base)
    lbl = " + ".join(m[1] for m in motifs) + " · 3D BRAND STAGE"

    sky1, sky2 = rng.choice([("#020617","#0f172a"),("#090d16","#1e3a8a"),("#022c22","#064e3b"),("#1e1b4b","#311042")])
    icons = []
    if len(motifs) == 2:
        icons.append(f"<circle cx='460' cy='58' r='44' fill='#0f172a' stroke='#38bdf8' stroke-width='2' opacity='.92'/>")
        icons.append(_motif_icon(motifs[0][0], 442, 58, rng))
        icons.append(_motif_icon(motifs[1][0], 478, 58, rng))
    else:
        icons.append(f"<circle cx='460' cy='58' r='40' fill='#0f172a' stroke='#38bdf8' stroke-width='2' opacity='.92'/>")
        icons.append(_motif_icon(motifs[0][0], 460, 58, rng))

    fsize = 44 if len(dom) <= 13 else (36 if len(dom) <= 18 else 28)
    b_disp = html.escape(base[:6].upper() + base[6:]) if len(base) > 6 else html.escape(base.capitalize())
    if tld == "de":
        tld_svg = "<tspan fill='#0f172a' stroke='#94a3b8' stroke-width='0.8'>.</tspan><tspan fill='#dc2626'>d</tspan><tspan fill='#facc15'>e</tspan>"
    else:
        tld_svg = f"<tspan fill='#38bdf8'>.{html.escape(tld)}</tspan>"

    return f"""<svg xmlns='{ns}' viewBox='0 0 {W} {H}' width='{W}' height='{H}' style='display:block;border-radius:14px'>
  <defs>
    <linearGradient id='st_bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='{sky1}'/><stop offset='100%' stop-color='{sky2}'/></linearGradient>
    <linearGradient id='metal' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#ffffff'/><stop offset='45%' stop-color='#cbd5e1'/><stop offset='55%' stop-color='#64748b'/><stop offset='100%' stop-color='#f1f5f9'/></linearGradient>
    <linearGradient id='stage' x1='0' y1='0' x2='1' y2='0'><stop offset='0%' stop-color='#1e293b'/><stop offset='50%' stop-color='#475569'/><stop offset='100%' stop-color='#1e293b'/></linearGradient>
  </defs>
  <rect width='{W}' height='{H}' rx='14' fill='url(#st_bg)'/>
  <circle cx='{rng.randint(120,800)}' cy='45' r='95' fill='#38bdf8' opacity='.10'/>
  <path d='M120 175 Q 460 110 800 175' fill='none' stroke='#38bdf8' stroke-width='2.5' opacity='.45'/>
  {''.join(icons)}
  <ellipse cx='460' cy='182' rx='355' ry='22' fill='url(#stage)' stroke='#38bdf8' stroke-width='1.5' stroke-opacity='.55'/>
  <text x='462' y='168' text-anchor='middle' fill='#020617' opacity='.65' font-family='-apple-system,Segoe UI,sans-serif' font-size='{fsize}' font-weight='900' letter-spacing='1'>{b_disp}.{html.escape(tld)}</text>
  <text x='460' y='165' text-anchor='middle' fill='url(#metal)' font-family='-apple-system,Segoe UI,sans-serif' font-size='{fsize}' font-weight='900' letter-spacing='1'>{b_disp}{tld_svg}</text>
  <rect x='16' y='196' width='480' height='22' rx='7' fill='#020617' opacity='.78'/>
  <text x='26' y='211' fill='#f8fafc' font-family='monospace' font-size='10' font-weight='700'>✨ {html.escape(lbl)} · {html.escape(dom)}</text>
  <text x='904' y='211' text-anchor='end' fill='#94a3b8' font-family='monospace' font-size='9.5' font-weight='700'>EU AI ACT · AI GENERATED</text>
</svg>"""

def build_hero_svg(dom: str, ver: str = "v4.36.17", status: str = "", score: str = "") -> str:
    dom = dom.lstrip("@").strip().lower()
    if "." not in dom: dom += ".de"
    base, tld = dom.split(".", 1)
    ns = "http:" + chr(47)*2 + "www.w3.org" + chr(47) + "2000" + chr(47) + "svg"
    mono = re.sub(r"[^A-Za-z0-9]", "", base)[:3].upper() or "DOM"
    disp, btitle = html.escape(dom), html.escape(base.capitalize() + "." + tld)
    badge = f"STATUS: {html.escape(status)} · SCORE: {html.escape(score)}" if status else "BRAND IDENTITY CONCEPT"
    return f"""<svg xmlns='{ns}' viewBox='0 0 920 330' width='920' height='330' style='display:block;border-radius:14px'><defs><linearGradient id='bg' x1='0' y1='0' x2='1' y2='1'><stop offset='0%' stop-color='#090d16'/><stop offset='100%' stop-color='#172554'/></linearGradient></defs><rect width='920' height='330' rx='14' fill='url(#bg)'/><rect x='34' y='30' width='64' height='64' rx='16' fill='#38bdf8' opacity='.2' stroke='#38bdf8' stroke-width='1.5'/><text x='66' y='70' text-anchor='middle' fill='#f8fafc' font-family='monospace' font-size='22' font-weight='800'>{html.escape(mono)}</text><text x='114' y='54' fill='#38bdf8' font-family='monospace' font-size='11' font-weight='700'>EXECUTIVE BRAND IDENTITY</text><text x='114' y='86' fill='#fff' font-family='-apple-system,Segoe UI,sans-serif' font-size='29' font-weight='800'>{btitle}</text><rect x='34' y='114' width='495' height='28' rx='14' fill='#0f172a' stroke='#38bdf8' stroke-width='1'/><text x='50' y='132' fill='#34d399' font-family='monospace' font-size='11' font-weight='700'>{badge}</text><text x='36' y='172' fill='#e2e8f0' font-family='-apple-system,Segoe UI,sans-serif' font-size='14' font-weight='600'>Unverwechselbare digitale Markenidentität &amp; Domain-Asset</text><text x='36' y='200' fill='#94a3b8' font-family='-apple-system,Segoe UI,sans-serif' font-size='12'>• Primär-Domain: {disp} · TLD .{html.escape(tld)} · {len(base)} Zeichen</text><text x='36' y='304' fill='#64748b' font-family='monospace' font-size='10'>MKIT-DomQuery {html.escape(ver)} · DomQuery.de · AI GENERATED (EU AI Act Art. 50)</text><g transform='translate(555,34)'><rect width='330' height='260' rx='12' fill='#0f172a' stroke='#334155' stroke-width='1.5'/><circle cx='18' cy='16' r='4.5' fill='#ef4444'/><circle cx='32' cy='16' r='4.5' fill='#f59e0b'/><circle cx='46' cy='16' r='4.5' fill='#22c55e'/><rect x='64' y='8' width='248' height='16' rx='8' fill='#1e293b'/><text x='188' y='19' text-anchor='middle' fill='#94a3b8' font-family='monospace' font-size='9.5'>https://{disp}</text><rect x='18' y='42' width='294' height='112' rx='10' fill='url(#bg)' stroke='#38bdf8' stroke-width='1' stroke-opacity='.4'/><text x='34' y='76' fill='#fff' font-family='-apple-system,Segoe UI,sans-serif' font-size='18' font-weight='800'>{html.escape(base.upper())}</text><rect x='34' y='114' width='108' height='24' rx='6' fill='#38bdf8'/><text x='88' y='130' text-anchor='middle' fill='#020617' font-family='-apple-system,Segoe UI,sans-serif' font-size='10' font-weight='800'>Jetzt entdecken →</text></g></svg>"""
