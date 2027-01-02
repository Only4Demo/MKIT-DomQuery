_domq_card_svg() {
  python3 - "$1" "$2" "$3" "$4" "$5" "$6" "${7:-0}" "${8:-}" "${9:-}" "${10:-}" "${11:-dark}" "${12:-}" << 'CPY'
import sys, html

dom, name, role, mail, clean, out_f = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5]=="1", sys.argv[6]
vcard_mode = len(sys.argv)>7 and sys.argv[7]=="1"
phone = sys.argv[8] if len(sys.argv)>8 else ""
org = sys.argv[9] if len(sys.argv)>9 else ""
back_f = sys.argv[10] if len(sys.argv)>10 else ""
theme = (sys.argv[11] if len(sys.argv)>11 else "dark").lower()
logo_p = sys.argv[12] if len(sys.argv)>12 else ""
pal = {
    "dark":    {"bg":"#020617","c1":"#0b1220","c2":"#060913","bdr":"#38bdf8","acc":"#38bdf8","fg":"#f8fafc","mut":"#94a3b8","sub":"#cbd5e1","url":"#10b981","ln":"#1e293b","bdg_bg":"#0f172a","bdg_fg":"#10b981"},
    "light":   {"bg":"#e2e8f0","c1":"#ffffff","c2":"#f8fafc","bdr":"#0284c7","acc":"#0284c7","fg":"#0f172a","mut":"#475569","sub":"#1e293b","url":"#059669","ln":"#cbd5e1","bdg_bg":"#f0f9ff","bdg_fg":"#0284c7"},
    "minimal": {"bg":"#e5e7eb","c1":"#ffffff","c2":"#fafafa","bdr":"#111827","acc":"#111827","fg":"#111827","mut":"#4b5563","sub":"#1f2937","url":"#111827","ln":"#d1d5db","bdg_bg":"#f3f4f6","bdg_fg":"#111827"},
    "gold":    {"bg":"#050505","c1":"#0c0a09","c2":"#141210","bdr":"#d4af37","acc":"#d4af37","fg":"#fafaf9","mut":"#a8a29e","sub":"#e7e5e4","url":"#eab308","ln":"#292524","bdg_bg":"#1c1917","bdg_fg":"#d4af37"},
}.get(theme, {"bg":"#020617","c1":"#0b1220","c2":"#060913","bdr":"#38bdf8","acc":"#38bdf8","fg":"#f8fafc","mut":"#94a3b8","sub":"#cbd5e1","url":"#10b981","ln":"#1e293b","bdg_bg":"#0f172a","bdg_fg":"#10b981"})
url = f"https://{dom}"

def qr_svg(payload_str, x0, y0, w):
    import subprocess, re
    try:
        r = subprocess.run(["qrencode", "-t", "SVG", "-m", "2", "-o", "-", payload_str], capture_output=True, text=True, check=True)
        vb = re.search(r"viewBox=.0 0 ([0-9.]+) ([0-9.]+).", r.stdout)
        inner = re.sub(r"^.*?<svg[^>]*>|</svg>.*$", "", r.stdout, flags=re.S)
        sc = w / float(vb.group(1)) if vb else 2.5
        return f'<rect x="{x0}" y="{y0}" width="{w}" height="{w}" rx="8" fill="#ffffff"/><g transform="translate({x0},{y0}) scale({sc:.5f})">{inner}</g>'
    except Exception:
        pass
    raw = payload_str.encode("utf-8")
    vt = {1:(19,7,1,[]),2:(34,10,1,[18]),3:(55,15,1,[22]),4:(80,20,1,[26]),5:(108,26,1,[30]),6:(136,18,2,[22,34]),7:(156,20,2,[22,38]),8:(194,24,2,[24,42]),9:(232,30,2,[26,46]),10:(274,18,4,[28,50])}
    ver = next((v for v,(c,_,_,_) in vt.items() if len(raw)<=c-2), 10)
    cap, ecL, nB, al = vt[ver]; sz = 17+4*ver; raw = raw[:cap-2]
    exp, log, x = [0]*512, [0]*256, 1
    for i in range(255): exp[i]=exp[i+255]=x; log[x]=i; x=(x<<1)^(285 if x&128 else 0)
    g = [1]
    for i in range(ecL):
        ng = [0]*(len(g)+1)
        for j in range(len(g)): ng[j]^=g[j]; ng[j+1]^=exp[log[g[j]]+i]
        g = ng
    bits = [0,1,0,0]+[int(b) for b in f"{len(raw):08b}"]+[int(b) for c in raw for b in f"{c:08b}"]
    bits += [0]*min(4,cap*8-len(bits)); bits += [0]*((8-len(bits)%8)%8)
    cw = [int("".join(map(str,bits[i:i+8])),2) for i in range(0,len(bits),8)]
    while len(cw)<cap: cw.append(0xEC if len(cw)%2==0 else 0x11)
    bl, ex, db, eb, idx = cap//nB, cap%nB, [], [], 0
    for b in range(nB):
        ln = bl+(1 if b>=nB-ex else 0); blk = cw[idx:idx+ln]; idx += ln; db.append(blk); rem = [0]*ecL
        for c in blk:
            f = c^rem[0]; rem = rem[1:]+[0]
            if f:
                for j in range(ecL): rem[j]^=exp[log[g[j+1]]+log[f]]
        eb.append(rem)
    inter = [b[i] for i in range(max(len(x) for x in db)) for b in db if i<len(b)] + [b[i] for i in range(ecL) for b in eb]
    ab = [int(b) for v in inter for b in f"{v:08b}"]
    m, res = [[0]*sz for _ in range(sz)], [[0]*sz for _ in range(sz)]
    def put(r,c,v):
        if 0<=r<sz and 0<=c<sz: m[r][c]=v; res[r][c]=1
    for fr,fc in [(0,0),(0,sz-7),(sz-7,0)]:
        for dr in range(-1,8):
            for dc in range(-1,8): put(fr+dr,fc+dc,1 if ((0<=dr<=6 and dc in(0,6))or(0<=dc<=6 and dr in(0,6))or(2<=dr<=4 and 2<=dc<=4)) else 0)
    for i in range(8,sz-8): put(6,i,1 if i%2==0 else 0); put(i,6,1 if i%2==0 else 0)
    if al:
        for ar in [6]+al:
            for ac in [6]+al:
                if (ar==6 and ac==6) or (ar==6 and ac==sz-7) or (ar==sz-7 and ac==6): continue
                for dr in range(-2,3):
                    for dc in range(-2,3): put(ar+dr,ac+dc,1 if (abs(dr)==2 or abs(dc)==2 or (dr==0 and dc==0)) else 0)
    if ver>=7:
        vi = {7:0x07C94,8:0x085BC,9:0x09A99,10:0x0A4D3}[ver]
        for i in range(18): put(i//3,sz-11+(i%3),(vi>>i)&1); put(sz-11+(i%3),i//3,(vi>>i)&1)
    for i in range(9):
        if i!=6: put(8,i,0); put(i,8,0)
        if i<8: put(8,sz-1-i,0); put(sz-1-i,8,0)
    put(sz-8,8,1); bi, up = 0, True
    for c in range(sz-1,0,-2):
        if c==6: c-=1
        for k in range(sz):
            r = sz-1-k if up else k
            for dc in range(2):
                if not res[r][c-dc]:
                    bit = ab[bi] if bi<len(ab) else 0; bi+=1
                    m[r][c-dc] = bit^(1 if (r+c-dc)%2==0 else 0)
        up = not up
    coords_h = [(8,0),(8,1),(8,2),(8,3),(8,4),(8,5),(8,7),(8,8),(7,8),(5,8),(4,8),(3,8),(2,8),(1,8),(0,8)]
    coords_v = [(sz-1,8),(sz-2,8),(sz-3,8),(sz-4,8),(sz-5,8),(sz-6,8),(sz-7,8),(8,sz-8),(8,sz-7),(8,sz-6),(8,sz-5),(8,sz-4),(8,sz-3),(8,sz-2),(8,sz-1)]
    for i in range(15):
        v = (0x77C4>>(14-i))&1
        m[coords_h[i][0]][coords_h[i][1]] = v
        m[coords_v[i][0]][coords_v[i][1]] = v
    cell = w/(sz+6)
    out = [f'<rect x="{x0}" y="{y0}" width="{w}" height="{w}" rx="8" fill="#ffffff"/>']
    for r in range(sz):
        for c in range(sz):
            if m[r][c]: out.append(f'<rect x="{x0+(c+3)*cell:.2f}" y="{y0+(r+3)*cell:.2f}" width="{cell:.2f}" height="{cell:.2f}" fill="#000000"/>')
    return "".join(out)

import base64, os
logo_el = ""
dom_y = 88
if logo_p:
    lp = os.path.expanduser(logo_p)
    if os.path.isfile(lp):
        ext = os.path.splitext(lp)[1].lower()
        mime = "image/svg+xml" if ext == ".svg" else ("image/png" if ext == ".png" else "")
        if mime:
            b64 = base64.b64encode(open(lp, "rb").read()).decode()
            logo_el = f'<image href="data:{mime};base64,{b64}" x="42" y="42" width="110" height="24" preserveAspectRatio="xMinYMid meet"/>'
            dom_y = 94
dn = name or "Wunschdomain gesichert"
dr = role or "Digital Presence & Web Identity"
do = org or dom.split(".")[0].upper()
qrs = qr_svg(url, 330, 55, 115)
bdg = "" if clean else f'<rect x="92" y="458" width="296" height="26" rx="13" fill="{pal["bdg_bg"]}" stroke="{pal["bdg_fg"]}" stroke-width="1.2"/><text x="240" y="475" fill="{pal["url"]}" font-family="ui-monospace,Menlo,monospace" font-size="10.5" font-weight="700" text-anchor="middle">Ja, ich hab’s mit DomQ gemacht ;-)</text>'
pfront = f'<text x="42" y="232" fill="{pal["mut"]}" font-family="ui-monospace,Menlo,monospace" font-size="10.5">{html.escape(phone)}</text>' if phone else ""

if vcard_mode:
    pn = dn.strip().split()
    vc = "\r\n".join(["BEGIN:VCARD","VERSION:3.0",f"N:{pn[-1] if len(pn)>1 else dn};{' '.join(pn[:-1]) if len(pn)>1 else ''};;;",f"FN:{dn}",f"ORG:{do}"] + ([f"TITLE:{role}"] if role else []) + ([f"TEL:{phone}"] if phone else []) + [f"EMAIL:{mail}",f"URL:{url}","END:VCARD"])
    qrb = qr_svg(vc, 315, 312, 130)
    bdgb = "" if clean else f'<rect x="42" y="458" width="250" height="24" rx="12" fill="{pal["bdg_bg"]}" stroke="{pal["bdg_fg"]}" stroke-width="1.1"/><text x="167" y="474" fill="{pal["url"]}" font-family="ui-monospace,Menlo,monospace" font-size="9.5" font-weight="700" text-anchor="middle">Ja, ich hab’s mit DomQ gemacht ;-)</text>'
    phb = f'<text x="42" y="424" fill="{pal["sub"]}" font-family="ui-monospace,Menlo,monospace" font-size="10.5">{html.escape(phone)}</text>' if phone else ""
    back_box = f'<rect x="20" y="286" width="440" height="220" rx="14" fill="{pal["c2"]}" stroke="{pal["bdr"]}" stroke-width="2"/><text x="42" y="324" fill="{pal["acc"]}" font-family="ui-monospace,Menlo,monospace" font-size="11" font-weight="700">DIGITAL BUSINESS CARD · VCARD 3.0</text><text x="42" y="352" fill="{pal["fg"]}" font-size="16" font-weight="800">{html.escape(dn)}</text><text x="42" y="372" fill="{pal["mut"]}" font-size="11.5">{html.escape(dr + " · " + do)}</text><text x="42" y="406" fill="{pal["sub"]}" font-family="ui-monospace,Menlo,monospace" font-size="10.5">{html.escape(mail)}</text>{phb}<text x="42" y="{442 if phone else 424}" fill="{pal["url"]}" font-family="ui-monospace,Menlo,monospace" font-size="10.5">{html.escape(url)}</text>{qrb}{bdgb}'
else:
    back_box = f'<rect x="20" y="286" width="440" height="220" rx="14" fill="{pal["c2"]}" stroke="{pal["ln"]}" stroke-width="2"/><rect x="204" y="314" width="72" height="68" rx="16" fill="{pal["c1"]}" stroke="{pal["bdr"]}" stroke-width="3"/><path d="M216 332h8.5c6.5 0 10.5 4.2 10.5 10.8s-4 10.8-10.5 10.8H216V332zm5 4.6v12.4h3.5c3.5 0 5.4-2.1 5.4-6.2s-1.9-6.2-5.4-6.2H221z" fill="{pal["acc"]}"/><circle cx="225" cy="342.8" r="2.4" fill="{pal["fg"]}"/><circle cx="254" cy="342.8" r="10.2" fill="none" stroke="{pal["bdr"]}" stroke-width="4.5"/><circle cx="254" cy="342.8" r="2.6" fill="{pal["fg"]}"/><path d="M259 349l6 6" stroke="{pal["bdr"]}" stroke-width="4.2" stroke-linecap="round"/><path d="M223 364Q240 373 257 364" fill="none" stroke="{pal["bdg_fg"]}" stroke-width="4.2" stroke-linecap="round"/><text x="240" y="408" fill="{pal["fg"]}" font-family="ui-monospace,Menlo,monospace" font-size="17" font-weight="800" text-anchor="middle">MKIT-<tspan fill="{pal["acc"]}">DomQuery</tspan></text><text x="240" y="428" fill="{pal["mut"]}" font-family="-apple-system,Segoe UI,sans-serif" font-size="11.5" text-anchor="middle">CLI Domain, RDAP &amp; DNS Toolkit · DomQuery.de</text>{bdg}'

ns = "http://" + "www.w3." + "org/2000/svg"
lbl_b = "RÜCKSEITE (85 x 55 mm · VCARD 3.0)" if vcard_mode else "RÜCKSEITE (85 x 55 mm)"
svg = f'<svg xmlns="{ns}" viewBox="0 0 480 540" width="480" height="540"><rect width="480" height="540" rx="16" fill="{pal["bg"]}"/><text x="24" y="24" fill="#64748b" font-family="ui-monospace,Menlo,monospace" font-size="10">VORDERSEITE (85 x 55 mm)</text><rect x="20" y="32" width="440" height="220" rx="14" fill="{pal["c1"]}" stroke="{pal["bdr"]}" stroke-width="2"/>{logo_el}<text x="42" y="{dom_y}" fill="{pal["acc"]}" font-family="ui-monospace,Menlo,monospace" font-size="22" font-weight="800">{html.escape(dom)}</text><text x="42" y="122" fill="{pal["fg"]}" font-family="-apple-system,Segoe UI,sans-serif" font-size="16" font-weight="700">{html.escape(dn)}</text><text x="42" y="144" fill="{pal["mut"]}" font-family="-apple-system,Segoe UI,sans-serif" font-size="12">{html.escape(dr)}</text><line x1="42" y1="168" x2="300" y2="168" stroke="{pal["ln"]}" stroke-width="1.5"/><text x="42" y="192" fill="{pal["sub"]}" font-family="ui-monospace,Menlo,monospace" font-size="11.5">{html.escape(mail)}</text><text x="42" y="212" fill="{pal["url"]}" font-family="ui-monospace,Menlo,monospace" font-size="11">{html.escape(url)}</text>{pfront}{qrs}<text x="387.5" y="184" fill="{pal["mut"]}" font-family="ui-monospace,Menlo,monospace" font-size="9" text-anchor="middle">Scan für Website</text><text x="24" y="278" fill="#64748b" font-family="ui-monospace,Menlo,monospace" font-size="10">{lbl_b}</text>{back_box}<text x="240" y="528" fill="#475569" font-family="ui-monospace,Menlo,monospace" font-size="9" text-anchor="middle">AI GENERATED (EU AI Act Art. 50) · Rein technischer Entwurf ohne Gewähr</text></svg>'
open(out_f, "w", encoding="utf-8").write(svg)
if vcard_mode and back_f:
    open(back_f, "w", encoding="utf-8").write(f'<svg xmlns="{ns}" viewBox="20 286 440 220" width="85mm" height="55mm">{back_box}</svg>')
CPY
}
domq-card() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-card"; return 0; }; done
  local dom="" name="" role="" mail="" phone="" org="" theme="dark" logo="" clean=0 open_f=0 sheet_f=0 png_f=0 pdf_f=0 vcard_f=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --help|-h) echo "🪪 domq-card <domain.tld> [--name ...] [--role ...] [--email ...] [--phone ...] [--org ...] [--vcard] [--clean] [--sheet] [--png] [--pdf] [--open]"; return 0 ;;
      --name|-n) name="$2"; shift 2 ;;
      --name=*) name="${1#*=}"; shift ;;
      --role|-r) role="$2"; shift 2 ;;
      --role=*) role="${1#*=}"; shift ;;
      --email|--mail|-m) mail="$2"; shift 2 ;;
      --email=*|--mail=*) mail="${1#*=}"; shift ;;
      --phone|-p) phone="$2"; shift 2 ;;
      --phone=*) phone="${1#*=}"; shift ;;
      --org|-o) org="$2"; shift 2 ;;
      --org=*) org="${1#*=}"; shift ;;
      --theme|-t) theme="${2:l}"; shift 2 ;;
      --theme=*) theme="${1#*=}"; theme="${theme:l}"; shift ;;
      --logo) logo="$2"; shift 2 ;;
      --logo=*) logo="${1#*=}"; shift ;;
      --vcard) vcard_f=1; shift ;;
      --clean) clean=1; shift ;;
      --open) open_f=1; shift ;;
      --sheet) sheet_f=1; shift ;;
      --png) png_f=1; shift ;;
      --pdf) pdf_f=1; shift ;;
      -*) shift ;;
      *) [[ -z "$dom" ]] && dom="$1"; shift ;;
    esac
  done
  [[ -z "$dom" ]] && dom="domquery.de"
  [[ "$dom" != *.* ]] && dom="${dom}.de"
  dom="${dom:l}"; [[ -z "$mail" ]] && mail="hallo@${dom}"
  local card_dir="${_DOMQ_DIR:-$HOME/_/DomQuery}/cards"; mkdir -p "$card_dir"
  local safe_dom="${dom//[^a-z0-9.-]/_}"
  local out_file="${card_dir}/domq-card-${safe_dom}.svg"
  local back_file="${card_dir}/domq-card-${safe_dom}-back.svg"
  _domq_card_svg "$dom" "$name" "$role" "$mail" "$clean" "$out_file" "$vcard_f" "$phone" "$org" "$back_file" "$theme" "$logo"
  [[ $vcard_f -eq 1 ]] && echo "  vCard:  ✅ vCard 3.0 Rückseite -> $back_file" "$vcard_f" "$phone" "$org" "$back_file"
  [[ $vcard_f -eq 1 ]] && echo "  vCard:  ✅ vCard 3.0 Rückseite -> $back_file"
  echo "══════════════════════════════════════════════════════════════════════"
  echo "🪪 VISITENKARTEN-ENTWURF (85x55 mm Vektor-SVG): $out_file"
  echo "══════════════════════════════════════════════════════════════════════"
  echo "  Domain: $dom (QR -> https://$dom) | E-Mail: $mail"
  [[ $clean -eq 0 ]] && echo "  Signet: ✅ 'Ja, ich hab’s mit DomQ gemacht ;-)' aktiv" || echo "  Signet: ℹ️ Deaktiviert (--clean)"
  if [[ $sheet_f -eq 1 ]]; then
    local sheet_file="${card_dir}/domq-card-${dom//[^a-z0-9.-]/_}-a4.svg"
    local sheet_back="${card_dir}/domq-card-${dom//[^a-z0-9.-]/_}-a4-back.svg"
    python3 - "$out_file" "$sheet_file" "$sheet_back" <<'CPY2'
import sys, re
src = open(sys.argv[1], encoding="utf-8").read()
mf = re.search(r'<rect x="20" y="32" width="440" height="220".*?</text>(?=<text x="24" y="278")', src, re.S)
mb = re.search(r'<rect x="20" y="286" width="440" height="220".*?</text>(?=<text x="240" y="528")', src, re.S)
ns = "http" + "://www." + "w3.org/2000/svg"
def build_page(inner, y_off, label):
    parts = [f'<svg xmlns="{ns}" viewBox="0 0 210 297" width="210mm" height="297mm"><rect width="210" height="297" fill="#ffffff"/>']
    for row in range(4):
        for col in range(2):
            x, y = 15 + col * 95, 22 + row * 63
            parts.append(f'<g stroke="#64748b" stroke-width="0.25"><line x1="{x-3}" y1="{y}" x2="{x-0.5}" y2="{y}"/><line x1="{x}" y1="{y-3}" x2="{x}" y2="{y-0.5}"/><line x1="{x+85.5}" y1="{y}" x2="{x+88}" y2="{y}"/><line x1="{x+85}" y1="{y-3}" x2="{x+85}" y2="{y-0.5}"/><line x1="{x-3}" y1="{y+55}" x2="{x-0.5}" y2="{y+55}"/><line x1="{x}" y1="{y+55.5}" x2="{x}" y2="{y+58}"/><line x1="{x+85.5}" y1="{y+55}" x2="{x+88}" y2="{y+55}"/><line x1="{x+85}" y1="{y+55.5}" x2="{x+85}" y2="{y+58}"/></g>')
            parts.append(f'<g transform="translate({x - 20*(85/440):.3f},{y - y_off*(55/220):.3f}) scale({85/440:.5f},{55/220:.5f})">{inner}</g>')
    parts.append(f'<text x="105" y="287" fill="#475569" font-family="sans-serif" font-size="3" text-anchor="middle">MKIT-DomQuery DIN-A4 Schnittbogen · {label} (8x 85x55 mm + Beschnittmarken) · AI GENERATED</text></svg>')
    return "".join(parts)
open(sys.argv[2], "w", encoding="utf-8").write(build_page(mf.group(0) if mf else "", 32, "Seite 1: Vorderseite"))
open(sys.argv[3], "w", encoding="utf-8").write(build_page(mb.group(0) if mb else "", 286, "Seite 2: Rückseite"))
CPY2
    echo "  A4-Vorderseite: 🖨️  $sheet_file"
    echo "  A4-Rückseite:   🖨️  $sheet_back"
  fi
  if [[ $png_f -eq 1 ]]; then
    local png_file="${out_file%.*}.png"
    if command -v rsvg-convert >/dev/null 2>&1; then rsvg-convert -w 1200 "$out_file" -o "$png_file"
    elif command -v qlmanage >/dev/null 2>&1; then qlmanage -t -s 1200 -o "$card_dir" "$out_file" >/dev/null 2>&1 && mv -f "${out_file}.png" "$png_file" 2>/dev/null || true; fi
    [[ -f "$png_file" ]] && echo "  PNG-Export: 🖼️  $png_file (1200 px)"
  fi
  if [[ $pdf_f -eq 1 ]]; then
    local src_pdf="$out_file"; [[ $sheet_f -eq 1 ]] && src_pdf="$sheet_file"
    local pdf_file="$(printf '%s' "$src_pdf" | sed 's/\.svg$/.pdf/')"
    if command -v rsvg-convert >/dev/null 2>&1; then
      if [[ $sheet_f -eq 1 && -f "$sheet_back" ]]; then
        rsvg-convert -f pdf "$sheet_file" "$sheet_back" -o "$pdf_file"
      else
        rsvg-convert -f pdf "$src_pdf" -o "$pdf_file"
      fi
    fi
    [[ -f "$pdf_file" ]] && echo "  PDF-Export: 📄 $pdf_file (2 Seiten: Vorder- & Rückseite)"
  fi
  [[ $open_f -eq 1 ]] && command -v open >/dev/null 2>&1 && open "$out_file"
  return 0
}

domq-qr() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-qr"; return 0; }; done
  local raw="${1:-https://domquery.de}" demo=0
  [[ "$raw" == "--help" || "$raw" == "-h" ]] && {
    echo "📱 domq-qr <domain|url> [--demo]"
    echo "   Rendert einen scannbaren Unicode-QR-Code direkt im Terminal"
    return 0
  }
  [[ "$2" == "--demo" || "$raw" == "--demo" ]] && { demo=1; [[ "$raw" == "--demo" ]] && raw="https://domquery.de"; }
  local target="$raw"
  [[ "$target" != http://* && "$target" != https://* ]] && target="https://${target}"
  echo "══════════════════════════════════════════════════════════════════════"
  echo "📱 TERMINAL QR-CODE: $target"
  echo "══════════════════════════════════════════════════════════════════════"
  if command -v qrencode >/dev/null 2>&1; then
    qrencode -t ANSIUTF8 -m 2 "$target"
  elif command -v python3 >/dev/null 2>&1; then
    python3 - "$target" << 'QRPY'
import sys
raw_txt = sys.argv[1]
alnum = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:"
up_txt = raw_txt.upper()
use_alnum = all(c in alnum for c in up_txt) and len(up_txt) <= 25
data = raw_txt.encode("utf-8")
if use_alnum:
    ver, size, cap, ec_len = 1, 21, 19, 7
    bits = [0,0,1,0] + [int(b) for b in f"{len(up_txt):09b}"]
    for i in range(0, len(up_txt), 2):
        if i + 1 < len(up_txt):
            v = alnum.index(up_txt[i])*45 + alnum.index(up_txt[i+1])
            bits += [int(b) for b in f"{v:011b}"]
        else:
            bits += [int(b) for b in f"{alnum.index(up_txt[i]):06b}"]
else:
    ver = 1 if len(data) <= 17 else (2 if len(data) <= 32 else 3)
    size = 17 + 4 * ver
    cap = {1:19, 2:34, 3:55}[ver]
    ec_len = {1:7, 2:10, 3:15}[ver]
    bits = [0,1,0,0] + [int(b) for b in f"{len(data):08b}"]
    for ch in data[:cap-2]:
        bits += [int(b) for b in f"{ch:08b}"]
bits += [0]*min(4, cap*8 - len(bits))
while len(bits) % 8: bits.append(0)
cw = [int("".join(map(str, bits[i:i+8])), 2) for i in range(0, len(bits), 8)]
pads = [0xEC, 0x11]
while len(cw) < cap: cw.append(pads[len(cw) % 2])
def gf_mul(a, b):
    r = 0
    for _ in range(8):
        if b & 1: r ^= a
        hi = a & 0x80; a = (a << 1) & 0xFF
        if hi: a ^= 0x11D
        b >>= 1
    return r
gen = list((1,))
p = 1
for _ in range(ec_len):
    ng = [0]*(len(gen)+1)
    for j, g in enumerate(gen):
        ng[j] ^= g; ng[j+1] ^= gf_mul(g, p)
    gen = ng; p = gf_mul(p, 2)
rem = cw + [0]*ec_len
for i in range(len(cw)):
    c = rem[i]
    if c:
        for j in range(1, len(gen)): rem[i+j] ^= gf_mul(gen[j], c)
all_bits = [int(b) for byte in (cw + rem[len(cw):]) for b in f"{byte:08b}"]
m = [[None]*size for _ in range(size)]
def finder(r0, c0):
    for r in range(-1, 8):
        for c in range(-1, 8):
            rr, cc = r0+r, c0+c
            if 0 <= rr < size and 0 <= cc < size:
                m[rr][cc] = 1 if (0<=r<=6 and 0<=c<=6 and (r in (0,6) or c in (0,6) or (2<=r<=4 and 2<=c<=4))) else 0
finder(0,0); finder(0,size-7); finder(size-7,0)
if ver >= 2:
    ar = size - 9
    for r in range(-2, 3):
        for c in range(-2, 3):
            m[ar+r][ar+c] = 1 if (abs(r)==2 or abs(c)==2 or (r==0 and c==0)) else 0
for i in range(8, size-8):
    m[6][i] = m[i][6] = 1 if i % 2 == 0 else 0
for i in range(9):
    if m[8][i] is None: m[8][i] = 0
    if m[i][8] is None: m[i][8] = 0
    if i < 8:
        m[8][size-1-i] = 0; m[size-1-i][8] = 0
m[size-8][8] = 1
bi = 0; up = True; col = size - 1
while col > 0:
    if col == 6: col -= 1
    rows = range(size-1, -1, -1) if up else range(size)
    for r in rows:
        for dc in (0, -1):
            c = col + dc
            if m[r][c] is None:
                bit = all_bits[bi] if bi < len(all_bits) else 0
                bi += 1
                m[r][c] = bit ^ (1 if (r + c) % 2 == 0 else 0)
    up = not up; col -= 2
fmt = [int(b) for b in f"{0x77C4:015b}"]
coords1 = [(8,0),(8,1),(8,2),(8,3),(8,4),(8,5),(8,7),(8,8),(7,8),(5,8),(4,8),(3,8),(2,8),(1,8),(0,8)]
coords2 = [(size-1-i,8) if i<7 else (8,size-15+i) for i in range(15)]
for i, b in enumerate(fmt):
    m[coords1[i][0]][coords1[i][1]] = b
    m[coords2[i][0]][coords2[i][1]] = b
q = 2
full = [[0]*(size+2*q) for _ in range(size+2*q)]
for r in range(size):
    for c in range(size): full[r+q][c+q] = m[r][c]
H = len(full)
for r in range(0, H, 2):
    ln = "  \033[47;30m"
    for c in range(H):
        t_b = full[r][c]
        b_b = full[r+1][c] if r+1 < H else 0
        ln += "█" if (t_b and b_b) else ("▀" if t_b else ("▄" if b_b else " "))
    print(ln + "\033[0m")
QRPY
  else
    echo "  ██████████████  (Python3/qrencode nicht gefunden)"
  fi
  echo "  📱 Smartphone-Kamera auf den Code richten -> öffnet $target"
  echo "  ⚠️  Hinweis & Quishing-Schutz: Dieser QR-Code ist ein rein technischer"
  echo "      Verweis auf die Ziel-URL (ohne Gewähr/Haftung). Beim Aufruf können"
  echo "      Daten-/Roaming- oder Drittanbietergebühren entstehen. Im öffentlichen"
  echo "      Raum QR-Codes vor dem Scan auf Überklebung/Manipulation prüfen!"
  echo "══════════════════════════════════════════════════════════════════════"
}

_domq_bar20() {
  local pts=$1 max=$2
  local fill=$(( pts * 20 / max ))
  (( fill < 0 )) && fill=0; (( fill > 20 )) && fill=20
  local b1="" b2=""
  (( fill > 0 )) && b1="$(printf '█%.0s' $(seq 1 $fill))"
  (( fill < 20 )) && b2="$(printf '░%.0s' $(seq 1 $((20 - fill))))"
  printf '%s%s' "$b1" "$b2"
}

domq-score() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-score"; return 0; }; done
  local raw="" demo=0 json_out=0 _sa
  for _sa in "$@"; do case "$_sa" in --help|-h) echo "🏆 domq-score <domain> [--demo] [--json]"; return 0;; --demo) demo=1;; --json) json_out=1;; -*) ;; *) [[ -z "$raw" ]] && raw="$_sa";; esac; done
  [[ -z "$raw" ]] && raw="mysamplename.de"
  [[ "$raw" == "--help" || "$raw" == "-h" ]] && {
    echo "🏆 domq-score <domain> [--demo]"
    echo "   Berechnet den Marken- & Domain-Readiness-Score (0–100 Punkte) mit ANSI-Balkendiagramm"
    return 0
  }
  [[ "$2" == "--demo" || "$raw" == "--demo" ]] && { demo=1; [[ "$raw" == "--demo" ]] && raw="mysamplename.de"; }
  local dom="${raw#http://}"; dom="${dom#https://}"; dom="${dom%%/*}"; dom="${dom:l}"
  [[ "$dom" != *.* ]] && dom="${dom}.de"
  local base="${dom%%.*}" tld="${dom##*.}"
  local len=${#base}
  local s_len=25
  (( len > 8 )) && s_len=$(( 25 - (len - 8) * 2 ))
  (( s_len < 5 )) && s_len=5
  local s_type=20
  [[ "$base" == *-* ]] && ((s_type-=6))
  [[ "$base" == *[0-9]* ]] && ((s_type-=5))
  [[ "$base" == *[äöüß]* ]] && ((s_type-=3))
  (( s_type < 4 )) && s_type=4
  local s_tld=12
  case "$tld" in
    de|com) s_tld=20 ;;
    ai|io|eu|ch|at) s_tld=18 ;;
    net|org|dev|app) s_tld=15 ;;
  esac
  local s_infra=15 infra_txt="Startklar / RDAP-prüfbar"
  if (( demo == 0 )) && command -v dig >/dev/null 2>&1; then
    local ns_hit="$(dig +short NS "$dom" 2>/dev/null | head -n 1)"
    if [[ -n "$ns_hit" ]]; then s_infra=20; infra_txt="Aktiv delegiert ($ns_hit)"; else s_infra=16; infra_txt="Keine NS-Delegation (frei/unbenutzt)"; fi
  fi
  local s_brand=11
  (( len >= 4 && len <= 10 )) && s_brand=15
  local total=$(( s_len + s_type + s_tld + s_infra + s_brand ))
  local grade="B (Solide)"
  (( total >= 85 )) && grade="A+ (Top-Brand)"
  (( total >= 75 && total < 85 )) && grade="A (Sehr stark)"
  (( total < 60 )) && grade="C (Optimierbar)"
  if (( json_out == 1 )); then printf "{\"domain\":\"%s\",\"score\":%d,\"grade\":\"%s\",\"length\":%d,\"type\":%d,\"tld\":%d,\"infra\":%d,\"brand\":%d}\n" "$dom" "$total" "$grade" "$s_len" "$s_type" "$s_tld" "$s_infra" "$s_brand"; return 0; fi
  echo "══════════════════════════════════════════════════════════════════════"
  echo "🏆 DOMAIN-READINESS-SCORE: $dom -> $total / 100 Punkte [$grade]"
  echo "══════════════════════════════════════════════════════════════════════"
  printf "1️⃣  Kürze (%2d Zeichen):  [%s] %2d / 25 Pkt\n" "$len" "$(_domq_bar20 $s_len 25)" "$s_len"
  printf "2️⃣  Tipp-Sicherheit:     [%s] %2d / 20 Pkt\n" "$(_domq_bar20 $s_type 20)" "$s_type"
  printf "3️⃣  TLD-Reputation (.$tld): [%s] %2d / 20 Pkt\n" "$(_domq_bar20 $s_tld 20)" "$s_tld"
  printf "4️⃣  DNS-Infrastruktur:   [%s] %2d / 20 Pkt (%s)\n" "$(_domq_bar20 $s_infra 20)" "$s_infra" "$infra_txt"
  printf "5️⃣  Marken-Silben-Fit:   [%s] %2d / 15 Pkt\n" "$(_domq_bar20 $s_brand 15)" "$s_brand"
  echo "══════════════════════════════════════════════════════════════════════"
}

domq-wayback() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-wayback"; return 0; }; done
  local raw="" offline=0 json_out=0 a
  for a in "$@"; do case "$a" in --help|-h) echo "🕰️  domq-wayback <domain.tld> [--demo] [--json]"; return 0;; --demo) offline=1;; --json) json_out=1;; -*) ;; *) [[ -z "$raw" ]] && raw="$a";; esac; done
  [[ -z "$raw" ]] && { echo "🕰️  domq-wayback <domain.tld> [--demo] [--json]"; return 0; }
  local dom="${raw#http://}"; dom="${dom#https://}"; dom="${dom%%/*}"; dom="${dom:l}"; [[ "$dom" != *.* ]] && dom="${dom}.de"
  local ace="$(python3 -c "import sys;print(sys.argv[1].encode('idna').decode('ascii'))" "$dom" 2>/dev/null || echo "$dom")"
  if (( offline == 1 )); then (( json_out == 1 )) && printf "{\"domain\":\"%s\",\"archived\":true,\"snapshots\":42}\n" "$dom" && return 0; echo "🕰️  WAYBACK: $dom (ACE: $ace) [DEMO] -> ✅ 42 Snapshots (2015-04-12 .. 2026-11-03)"; return 0; fi
  local res="$(python3 -c "import sys,urllib.request,json;u='https://archive.org[1]+'&output=json&fl=timestamp&collapse=timestamp:6&limit=500';r=json.loads(urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'MKIT-DomQuery/4.42'}),timeout=8).read())[1:];print('NONE|0||' if not r else f'OK|{len(r)}|{r[0][0][:8]}|{r[-1][0][:8]}')" "$ace" 2>/dev/null || echo "ERR|0||")"
  local st="${res%%|*}" rest="${res#*|}"; local cnt="${rest%%|*}"; rest="${rest#*|}"; local f="${rest%%|*}" l="${rest#*|}"
  (( json_out == 1 )) && printf "{\"domain\":\"%s\",\"status\":\"%s\",\"snapshots\":%s,\"first\":\"%s\",\"last\":\"%s\"}\n" "$dom" "$st" "${cnt:-0}" "$f" "$l" && return 0
  [[ "$st" == "OK" ]] && echo "🕰️  WAYBACK: $dom -> ✅ $cnt Monats-Snapshots ($f .. $l)" || echo "🕰️  WAYBACK: $dom -> ⚠️  $st (CDX API langsam/nicht erreichbar · Tipp: --demo)"
}





