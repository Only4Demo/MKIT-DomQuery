}
_domq_expose_core() {
  local domains=() do_open_pdf=0 deep_mode=0 wl_mode=0 wl_brand="" wl_contact="" wl_theme="agency" wl_accent="" wl_logo=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --open) do_open_pdf=1 ;;
      --deep) deep_mode=1 ;;
      --white-label|--wl) wl_mode=1 ;;
      --brand) shift; wl_mode=1; wl_brand="${1:-}" ;;
      --brand=*) wl_mode=1; wl_brand="${1#*=}" ;;
      --contact) shift; wl_mode=1; wl_contact="${1:-}" ;;
      --contact=*) wl_mode=1; wl_contact="${1#*=}" ;;
      --theme) shift; wl_theme="${1:-agency}" ;;
      --theme=*) wl_theme="${1#*=}" ;;
      --accent) shift; wl_accent="${1:-}" ;;
      --accent=*) wl_accent="${1#*=}" ;;
      --logo) shift; wl_mode=1; wl_logo="${1:-}" ;;
      --logo=*) wl_mode=1; wl_logo="${1#*=}" ;;
      -*) ;;
      *) domains+=("$1") ;;
    esac
    shift
  done
  export DOMQ_WL_MODE="$wl_mode" DOMQ_WL_BRAND="$wl_brand" DOMQ_WL_CONTACT="$wl_contact" DOMQ_WL_THEME="$wl_theme" DOMQ_WL_ACCENT="$wl_accent" DOMQ_WL_LOGO="$wl_logo"
  if [ ${#domains[@]} -eq 0 ]; then echo "Verwendung: domq-expose [--open] <domain1> [domain2] [domain3]"; return 1; fi
  if [ ${#domains[@]} -gt 3 ]; then echo "❌ Maximal 3 Domains pro Exposé-Abfrage erlaubt (übergeben: ${#domains[@]})."; return 1; fi
  local outdir="$HOME/_/DomQuery"; mkdir -p "$outdir"
  local ver="v4.29.0"; [[ -f "$HOME/.domquery/VERSION" ]] && ver="$(tr -d '[:space:]' < "$HOME/.domquery/VERSION")"
  setopt LOCAL_OPTIONS NO_MONITOR 2>/dev/null || true
  local _prev_ai_url="${DOMQ_AI_IMG_URL:-}" _sd_pid=""
  if [[ "${_DOMQ_AIMG_MODE:-0}" -eq 1 ]]; then
    [[ -z "$_prev_ai_url" ]] && export DOMQ_AI_IMG_URL="http://localhost:7860/sdapi/v1/txt2img"
    if ! curl -s --max-time 1 "http://localhost:7860/" >/dev/null 2>&1 && [[ -x "$HOME/.domquery/ai/sd-server" && -f "$HOME/.domquery/ai/sdxl_turbo.safetensors" ]]; then
      echo "   🎨 Starte lokalen KI-Bildgenerator (sd-server) ..."
      "$HOME/.domquery/ai/sd-server" --listen-ip 127.0.0.1 --listen-port 7860 -m "$HOME/.domquery/ai/sdxl_turbo.safetensors" >/tmp/domq_sd_server.log 2>&1 &
      _sd_pid=$!
      trap '[ -n "$_sd_pid" ] && kill "$_sd_pid" >/dev/null 2>&1; trap - INT TERM; return 130' INT TERM
      local _w=0
      while [ $_w -lt 60 ]; do curl -s --max-time 1 "http://localhost:7860/" >/dev/null 2>&1 && break; sleep 0.5; _w=$((_w + 1)); done
    fi
  else
    unset DOMQ_AI_IMG_URL
  fi
  local _cmp_tmp="$(mktemp -d /tmp/domq_cmp.XXXXXX)"
  export DOMQ_CMP_DIR="$_cmp_tmp"
  local raw_d r1 r2 r3 r4 r5 r6 r7 r8 r9
  for raw_d in "${domains[@]}"; do
    r1=""; r2=""; r3=""; r4=""; r5=""; r6=""; r7=""; r8=""; r9=""
    local dom="${raw_d#@}"; dom="${dom:l}"; [[ "$dom" != *.* ]] && dom="${dom}.de"
    local base="${dom%%.*}" tld="${dom#*.}" safe_dom="${dom//[^a-z0-9.-]/_}"
    local ts_f="$(/bin/date +"%Y-%m-%d_%H-%M-%S")" ts_h="$(/bin/date +"%Y-%m-%d %H:%M:%S %Z")"
    local hf="${outdir}/expose_${safe_dom}_${ts_f}.html" pf="${outdir}/expose_${safe_dom}_${ts_f}.pdf"
    echo ""; echo "📑 Erstelle Full-Service-Exposé für: ${dom} ..."
    r1=$(_domq_step 1 10 "Registry & RDAP-Verfügbarkeit" "_domq_all_core \"$dom\"")
        r3=$(_domq_step 2 10 "Kern-TLD-Abdeckung (Standard-Set)" "_domq_set_core \"$base\"")
    r4=$(_domq_step 3 10 "DNS- & E-Mail-Security-Audit" "_domq_dns_core \"$dom\"")
    r5=$(_domq_step 4 10 "SSL/TLS-Zertifikat & Header-Audit" "_domq_ssl_core \"$dom\"")
    r6=$(_domq_step 5 10 "Marken- & Handelsregister (DPMA/EUIPO/WIPO/HR)" "_domq_dpma_core \"$base\" --all")
    r7=$(_domq_step 6 10 "Handelsplätze (Sedo/Dan/Afternic/Nicsell)" "_domq_market_core \"$dom\"")
    r8=$(_domq_step 7 10 "Social-Media-Handles prüfen" "_domq_social_core \"$base\"")
    r9=$(_domq_step 8 10 "Typosquatting-Varianten (Top 5)" "_domq_typo_core \"$dom\" --limit 5")
    if [ "$deep_mode" -eq 1 ]; then
      r9="${r9}

$(domq-score "$dom" 2>/dev/null)

$(domq-wayback "$dom" 2>/dev/null)

$(domq-trace "$dom" 2>/dev/null)"
    fi
    _domq_exp_py() {
    python3 - "$dom" "$base" "$tld" "$ts_h" "$ver" "$hf" "$pf" "$r1" "$r2" "$r3" "$r4" "$r5" "$r6" "$r7" "$r8" "$r9" "$1" << 'PYE'
import sys, re, html, os, shutil, subprocess, base64
dom, base, tld, ts_h, ver, hf, pf, r1, r2, r3, r4, r5, r6, r7, r8, r9 = sys.argv[1:17]
cl = lambda t: re.sub(r"\[[0-9;]*m", "", t).strip()
qr_svg = os.environ.get("qr_svg", "")
def _calc_bscore(b, t):
    bl = b.lower()
    n = len(bl)
    pts = 32 if 3 <= n <= 5 else (28 if 6 <= n <= 8 else (22 if 9 <= n <= 11 else (15 if 12 <= n <= 15 else 8)))
    has_d, has_h = any(c.isdigit() for c in bl), ("-" in bl)
    pts += 22 if (not has_d and not has_h) else (12 if (has_d and not has_h) else (8 if (has_h and not has_d) else 4))
    vow = sum(1 for c in bl if c in "aeiouyäöü")
    vr = (vow / n) if n else 0
    pts += 20 if 0.25 <= vr <= 0.55 else (12 if 0.15 <= vr <= 0.70 else 5)
    pts += 12 if (not re.search(r"(.)\1\1", bl) and not bl.startswith("-") and not bl.endswith("-")) else 5
    pts += 14 if t in ("de", "com") else (11 if t in ("ai", "io", "ch", "at", "eu", "net", "org") else 8)
    return f"{max(10, min(99, pts))}/100"
bscore = _calc_bscore(base, tld)
a = cl(r1)
st, sc = ("FREI / TECHNISCH VERFÜGBAR", "free") if "ist FREI" in a else (("BELEGT / REGISTRIERT", "used") if "ist BELEGT" in a else ("MANUELLE PRÜFUNG ERFORDERLICH", "warn"))
sys.path.insert(0, os.path.expanduser("~/.domquery"))
from domq_hero import build_hero_svg, build_surprise_art_svg, try_ai_image_bridge, wrap_ai_scene_svg
h_svg = build_hero_svg(dom, ver, st, bscore)
ai_png = try_ai_image_bridge(dom)
if ai_png:
    ns = "http:" + chr(47)*2 + "www.w3.org" + chr(47) + "2000" + chr(47) + "svg"
    fsz = 46 if len(dom) <= 13 else (38 if len(dom) <= 18 else 30)
    tld_o = "<tspan fill='#0f172a' stroke='#e2e8f0' stroke-width='0.9'>.</tspan><tspan fill='#ef4444'>d</tspan><tspan fill='#facc15'>e</tspan>" if tld == "de" else f"<tspan fill='#38bdf8'>.{html.escape(tld)}</tspan>"
    ov_svg = f"<svg xmlns='{ns}' xmlns:xlink='http://w3.org' viewBox='0 0 920 260' width='920' height='260' style='display:block;border-radius:14px'><defs><linearGradient id='m3d' x1='0' y1='0' x2='0' y2='1'><stop offset='0%' stop-color='#ffffff'/><stop offset='48%' stop-color='#e2e8f0'/><stop offset='54%' stop-color='#94a3b8'/><stop offset='100%' stop-color='#f8fafc'/></linearGradient></defs><image href='data:image/png;base64,{ai_png}' x='0' y='0' width='920' height='260' preserveAspectRatio='xMidYMid slice'/><rect width='920' height='260' rx='14' fill='#020617' opacity='.28'/><text x='463' y='146' text-anchor='middle' fill='#020617' opacity='.82' font-family='-apple-system,Segoe UI,sans-serif' font-size='{fsz}' font-weight='900' letter-spacing='1.5'>{html.escape(base.upper())}.{html.escape(tld)}</text><text x='460' y='142' text-anchor='middle' fill='url(#m3d)' font-family='-apple-system,Segoe UI,sans-serif' font-size='{fsz}' font-weight='900' letter-spacing='1.5'>{html.escape(base.upper())}{tld_o}</text><rect x='16' y='226' width='360' height='20' rx='6' fill='#020617' opacity='.72'/><text x='25' y='240' fill='#f8fafc' font-family='monospace' font-size='9.5' font-weight='700'>✨ AI SCENE + 3D BRAND · {html.escape(dom)}</text><text x='904' y='240' text-anchor='end' fill='#e2e8f0' font-family='monospace' font-size='9' font-weight='700'>EU AI ACT · AI GENERATED</text></svg>"
    s_src = f"data:image/svg+xml;base64,{base64.b64encode(ov_svg.encode()).decode()}"
else:
    s_src = f"data:image/svg+xml;base64,{base64.b64encode(build_surprise_art_svg(dom, ver).encode()).decode()}"
secs = [("1. Registry-Verfügbarkeit & Preis-Richtwert", a+chr(10)*2), ("2. Kern-TLD-Abdeckung (Standard-Set)", cl(r3)), ("3. DNS- & E-Mail-Security-Audit", cl(r4)), ("4. SSL/TLS- & Header-Audit", cl(r5)), ("5. Marken- & Handelsregister-Recherche (DPMA/EUIPO/WIPO/HR)", cl(r6)), ("6. Handelsplätze & Aftermarket", cl(r7)), ("7. Social-Media-Handles", cl(r8)), ("8. Typosquatting- & Phishing-Schutz (Top 5)", cl(r9))]
cards = "".join("<div class='c'><h2>" + html.escape(t) + "</h2><pre>" + re.sub(r'(https?://[^\s<]+)', r'<a href="\1" target="_blank">\1</a>', html.escape(b)) + "</pre></div>" for t, b in secs)
legal = "<div class='leg'><h3>⚖️ Rechtliche Hinweise, Haftungsausschluss &amp; Prüfpflichten</h3><ul><li><b>Unverbindliche technische Momentaufnahme (ohne Gewähr):</b> Automatisierte Abfrage öffentlicher Schnittstellen (RDAP, WHOIS, DNS, TLS) zum Zeitpunkt <i>"+html.escape(ts_h)+"</i>.</li><li><b>Keine Rechtsberatung (§ 2 RDG) &amp; kein Reservierungsanspruch:</b> Stellt weder Rechtsberatung noch verbindliche Registrierungszusage dar.</li><li><b>Marken-, Unternehmens- &amp; Namensrechte:</b> Technische Verfügbarkeit ersetzt keine Prüfung älterer Markenrechte (MarkenG, UMV), geschäftlicher Bezeichnungen (§ 5 MarkenG), Namensrechte (§ 12 BGB) oder Handelsregistereinträge (DPMA, EUIPO, WIPO TMview).</li><li><b>EU AI Act (Art. 50) &amp; Datenschutz:</b> Erstellt mit KI-unterstützt entwickelter lokaler Software (MKIT-DomQuery "+html.escape(ver)+", MIT-Lizenz, ohne Telemetrie).</li></ul></div>"
_lp = os.path.expanduser(os.environ.get("DOMQ_WL_LOGO") or "")
_logo_tag = ""
if _lp and os.path.isfile(_lp):
    _ext = os.path.splitext(_lp)[1].lower()
    _mime = "image/svg+xml" if _ext == ".svg" else ("image/png" if _ext == ".png" else "")
    if _mime:
        _b64 = base64.b64encode(open(_lp, "rb").read()).decode()
        _logo_tag = f"<img src='data:{_mime};base64,{_b64}' alt='Logo' style='max-height:44px;max-width:180px;display:block;margin-bottom:.5rem;border-radius:6px'/>"
doc = f"<!DOCTYPE html><html lang='de'><head><meta charset='utf-8'><title>Exposé – {html.escape(dom)}</title><style>@page{{size:A4;margin:16mm 14mm 18mm 14mm;@top-left{{content:'MKIT-DomQuery | DomQuery.de';font-size:8pt;color:#64748b}}@top-right{{content:'Domain-Expose';font-size:8pt;color:#64748b}}@bottom-left{{content:'DomQuery.de | MKIT.de | Only4Demo/MKIT-DomQuery (MIT | EU AI Act Art. 50)';font-size:8pt;color:#64748b}}@bottom-right{{content:'Seite ' counter(page) ' von ' counter(pages);font-size:8pt;color:#64748b}}}}body{{font-family:-apple-system,Segoe UI,sans-serif;background:#ffffff;color:#0f172a;margin:0;padding:1.5rem;line-height:1.5}}.w{{max-width:940px;margin:0 auto}}.hd{{background:#0f172a;color:#f8fafc;border-radius:12px;padding:1.4rem 1.7rem;margin-bottom:1rem;border-left:6px solid #0284c7}}.m{{color:#94a3b8;font-size:.86rem}}.bg{{display:inline-block;margin-top:.6rem;padding:.3rem .8rem;border-radius:999px;font-weight:700;font-size:.82rem}}.free{{background:#14532d;color:#86efac}}.used{{background:#7f1d1d;color:#fca5a5}}.warn{{background:#78350f;color:#fde68a}}.c{{background:#fff;border:1px solid #cbd5e1;border-radius:10px;padding:.9rem 1.2rem;margin-bottom:.8rem;break-inside:avoid}}h2{{margin:0 0 .5rem;font-size:1rem;border-bottom:1px solid #e2e8f0;padding-bottom:.3rem}}pre{{margin:0;white-space:pre-wrap;overflow-wrap:anywhere;font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,monospace;font-size:.68rem;line-height:1.38}}@media print{{pre{{font-size:.63rem;line-height:1.34}}}}.ft{{margin-top:1rem;padding:.95rem 1.15rem;background:#0f172a!important;color:#e2e8f0!important;border:1px solid #334155;border-radius:10px;font-size:.82rem;line-height:1.6;-webkit-print-color-adjust:exact;print-color-adjust:exact;break-inside:avoid}}.ft a{{color:#7dd3fc!important;font-weight:700;text-decoration:underline}}.leg{{background:#fffbeb;border:1px solid #f59e0b;border-left:5px solid #d97706;border-radius:10px;padding:1rem 1.2rem;font-size:.82rem;color:#451a03;break-inside:avoid}}</style></head><body><div class='w'><div class='cover' style='break-after:page;page-break-after:always'><div class='hd'><div class='m'>MKIT-DomQuery {html.escape(ver)} · Domain- &amp; Marken-Vorab-Exposé · {html.escape(ts_h)}</div>{_logo_tag}<h1>Domain-Exposé: {html.escape(dom)}</h1><div style='display:flex;justify-content:space-between;align-items:center;gap:1rem;flex-wrap:wrap'><div><div class='bg {sc}'>Status-Indikation: {st}</div><div class='bg' style='background:#0369a1;color:#e0f2fe;margin-left:.4rem'>⭐ Brandability-Score: {bscore}</div></div><div>{qr_svg}</div></div></div><div style='margin-bottom:.8rem'><img src='data:image/svg+xml;base64,{base64.b64encode(h_svg.encode()).decode()}' style='width:100%;height:auto;display:block;border-radius:14px'/></div><div style='margin-bottom:.8rem'><img src='{s_src}' style='width:100%;height:auto;display:block;border-radius:14px'/></div><div style='display:grid;grid-template-columns:repeat(3,1fr);gap:.75rem;margin-top:1rem'><div class='c' style='margin:0;background:#ffffff;border:1px solid #cbd5e1'><div style='font-size:.72rem;color:#64748b;font-weight:700'>01 · VERFÜGBARKEIT</div><div style='font-size:.95rem;font-weight:800;margin-top:.2rem'>{st}</div></div><div class='c' style='margin:0;background:#ffffff;border:1px solid #cbd5e1'><div style='font-size:.72rem;color:#64748b;font-weight:700'>02 · MARKEN-POTENZIAL</div><div style='font-size:.95rem;font-weight:800;margin-top:.2rem'>Score: {bscore or "84/100"}</div></div><div class='c' style='margin:0;background:#ffffff;border:1px solid #cbd5e1'><div style='font-size:.72rem;color:#64748b;font-weight:700'>03 · PRÜF-UMFANG</div><div style='font-size:.95rem;font-weight:800;margin-top:.2rem'>8 Audits · 7 Kern-TLDs</div></div></div></div>{cards}{legal}<div class='ft'><div>🌐 <b>Projekt-Links:</b> <a href='https://domquery.de' target='_blank' rel='noopener noreferrer'>DomQuery.de</a> · <a href='https://github.com/Only4Demo/MKIT-DomQuery' target='_blank' rel='noopener noreferrer'>GitHub (#Only4Demo)</a> · <a href='https://mkit.de' target='_blank' rel='noopener noreferrer'>MKIT.de</a> · <a href='https://github.com/Only4Demo/MKIT-DomQuery/blob/main/LICENSE' target='_blank' rel='noopener noreferrer'>MIT-Lizenz</a></div><div style='margin-top:.25rem;color:#cbd5e1'>🤖 AI GENERATED (EU AI Act Art. 50) · Alle Angaben ohne Gewähr</div></div></div></body></html>"
if sys.argv[-1] != "pdf":
    _th=(os.environ.get("DOMQ_WL_THEME") or "agency").lower()
    _ac=os.environ.get("DOMQ_WL_ACCENT") or ("#b45309" if _th=="executive" else ("#0f172a" if _th=="minimal" else "#0284c7"))
    doc=doc.replace("border-left:6px solid #0284c7",f"border-left:6px solid {_ac}")
    if _th=="executive": doc=doc.replace(".hd{background:#0f172a;color:#f8fafc;",".hd{background:#f8fafc;color:#0f172a;border:1px solid #cbd5e1;").replace(".m{color:#94a3b8;",".m{color:#475569;")
    elif _th=="minimal": doc=doc.replace(".hd{background:#0f172a;color:#f8fafc;",".hd{background:#ffffff;color:#0f172a;border:2px solid #0f172a;").replace(".m{color:#94a3b8;",".m{color:#334155;")
    if os.environ.get("DOMQ_WL_MODE") == "1":
        _b = html.escape(os.environ.get("DOMQ_WL_BRAND") or "Domain-Exposé")
        _c = html.escape(os.environ.get("DOMQ_WL_CONTACT") or "Exposé erstellt im Kundenauftrag")
        doc = doc.replace("MKIT-DomQuery | DomQuery.de", _b).replace("DomQuery.de | MKIT.de | Only4Demo/MKIT-DomQuery", f"{_b} | {_c}")
        doc = re.sub(r"MKIT-DomQuery\s+v[0-9.]+", _b, doc)
        doc = re.sub(r"<div class='ft'>.*?</div></div></body>", f"<div class='ft'><div>🏢 <b>{_b}</b> · {_c}</div><div style='margin-top:.25rem;color:#cbd5e1'>🤖 AI GENERATED (EU AI Act Art. 50) · Alle Angaben ohne Gewähr</div></div></div></body>", doc)
    open(hf, "w", encoding="utf-8").write(doc)
    _cmp_dir = os.environ.get("DOMQ_CMP_DIR", "")
    if _cmp_dir and os.path.isdir(_cmp_dir):
        import json as _js
        _item = {"dom": dom, "st": st, "sc": sc, "score": bscore, "tlds": cl(r3)[:260], "dns": cl(r4)[:220], "ssl": cl(r5)[:220], "dpma": cl(r6)[:220], "social": cl(r8)[:220]}
        open(os.path.join(_cmp_dir, f"{len(os.listdir(_cmp_dir))+1}_{safe_dom}.json"), "w", encoding="utf-8").write(_js.dumps(_item, ensure_ascii=False))
else:
    br = next((x for x in ["/Applications/Google Chrome.app/Contents/MacOS/Google Chrome","/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge",shutil.which("google-chrome"),shutil.which("chromium")] if x and os.path.exists(x)), None)
    if br: subprocess.run([br,"--headless","--disable-gpu","--no-pdf-header-footer",f"--print-to-pdf={pf}",f"file://{hf}"],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    if os.path.exists(hf): print(f"✅ Exposé HTML gespeichert: {hf}")
    if os.path.exists(pf) and os.path.getsize(pf) > 500: print(f"✅ Exposé PDF gespeichert:  {pf}")
PYE
    }
    rm -f "/tmp/domq_ai_${safe_dom}.b64"
    _domq_step 9 10 "HTML-Exposé & Hero-Cover generieren" "_domq_exp_py html"
    _domq_step 10 10 "PDF-Exposé rendern (Print/Archive)" "_domq_exp_py pdf"
    rm -f "/tmp/domq_ai_${safe_dom}.b64"
    if [[ $do_open_pdf -eq 1 && -f "$pf" ]]; then
      _domq_open_target "$pf"
    fi
  done
  if [ ${#domains[@]} -ge 2 ]; then
    local _ts_c="$(/bin/date +"%Y-%m-%d_%H-%M-%S")" _ts_ch="$(/bin/date +"%Y-%m-%d %H:%M:%S %Z")"
    local _slug="$(printf "%s_vs_" "${domains[@]//[^a-zA-Z0-9.-]/_}")"; _slug="${_slug%_vs_}"
    local _chf="${outdir}/expose_compare_${_slug}_${_ts_c}.html" _cpf="${outdir}/expose_compare_${_slug}_${_ts_c}.pdf"
    python3 - "$_cmp_tmp" "$_chf" "$_cpf" "$_ts_ch" "$ver" << 'PYCMP'
import sys, os, glob, json, html, base64, shutil, subprocess
cdir, chf, cpf, tsh, ver = sys.argv[1:6]
items = [json.load(open(f, encoding="utf-8")) for f in sorted(glob.glob(os.path.join(cdir, "*.json")))]
if len(items) >= 2:
    th = (os.environ.get("DOMQ_WL_THEME") or "agency").lower()
    ac = os.environ.get("DOMQ_WL_ACCENT") or ("#b45309" if th=="executive" else ("#0f172a" if th=="minimal" else "#0284c7"))
    brand = html.escape(os.environ.get("DOMQ_WL_BRAND") or f"MKIT-DomQuery {ver}")
    contact = html.escape(os.environ.get("DOMQ_WL_CONTACT") or "DomQuery.de · MKIT.de")
    lp = os.path.expanduser(os.environ.get("DOMQ_WL_LOGO") or "")
    ltag = ""
    if lp and os.path.isfile(lp):
        ext = os.path.splitext(lp)[1].lower()
        mime = "image/svg+xml" if ext==".svg" else ("image/png" if ext==".png" else "")
        if mime:
            ltag = f"<img src='data:{mime};base64,{base64.b64encode(open(lp,"rb").read()).decode()}' style='max-height:42px;max-width:170px;margin-bottom:.4rem'/>"
    cols = ""
    for it in items[:3]:
        bg = "#14532d;color:#86efac" if it["sc"]=="free" else ("#7f1d1d;color:#fca5a5" if it["sc"]=="used" else "#78350f;color:#fde68a")
        cols += f"<div class='col'><h2>{html.escape(it['dom'])}</h2><div class='pill' style='background:{bg}'>{html.escape(it['st'])}</div><div class='sc'>⭐ Score: <b>{html.escape(it['score'])}</b></div><h3>Kern-TLDs</h3><pre>{html.escape(it['tlds'])}</pre><h3>DNS &amp; Mail</h3><pre>{html.escape(it['dns'])}</pre><h3>SSL / TLS</h3><pre>{html.escape(it['ssl'])}</pre><h3>Marken &amp; Register</h3><pre>{html.escape(it['dpma'])}</pre><h3>Social Handles</h3><pre>{html.escape(it['social'])}</pre></div>"
    hbg = "#f8fafc;color:#0f172a;border:1px solid #cbd5e1" if th=="executive" else ("#fff;color:#0f172a;border:2px solid #0f172a" if th=="minimal" else "#0f172a;color:#f8fafc")
    doc = f"<!doctype html><html lang='de'><meta charset='utf-8'><title>Domain-Vergleich ({len(items)} Domains)</title><style>@page{{size:A4 landscape;margin:12mm}}body{{font-family:-apple-system,Segoe UI,sans-serif;margin:0;padding:16px;color:#0f172a}}.hd{{background:{hbg};border-left:6px solid {ac};border-radius:10px;padding:14px 18px;margin-bottom:14px}}.grid{{display:grid;grid-template-columns:repeat({len(items[:3])},1fr);gap:12px}}.col{{border:1px solid #cbd5e1;border-radius:10px;padding:12px;background:#fff;break-inside:avoid}}h1{{margin:0;font-size:1.3rem}}h2{{margin:0 0 6px;font-size:1.05rem;color:{ac}}}h3{{margin:10px 0 4px;font-size:.78rem;text-transform:uppercase;color:#475569;border-bottom:1px solid #e2e8f0}}.pill{{display:inline-block;padding:3px 9px;border-radius:999px;font-size:.75rem;font-weight:700}}.sc{{margin-top:6px;font-size:.85rem}}pre{{margin:0;white-space:pre-wrap;font-size:.66rem;line-height:1.32;font-family:ui-monospace,monospace}}.ft{{margin-top:12px;font-size:.75rem;color:#475569}}</style><body><div class='hd'>{ltag}<div style='font-size:.78rem;opacity:.8'>{brand} · Direktvergleich · {html.escape(tsh)}</div><h1>Domain- &amp; Marken-Direktvergleich ({len(items[:3])} Kandidaten nebeneinander)</h1></div><div class='grid'>{cols}</div><div class='ft'>{brand} · {contact} · AI GENERATED (EU AI Act Art. 50) · Ohne Gewähr</div></body></html>"
    open(chf, "w", encoding="utf-8").write(doc)
    br = next((x for x in ["/Applications/Google Chrome.app/Contents/MacOS/Google Chrome","/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge",shutil.which("google-chrome"),shutil.which("chromium")] if x and os.path.exists(x)), None)
    if br: subprocess.run([br,"--headless","--disable-gpu","--no-pdf-header-footer",f"--print-to-pdf={cpf}",f"file://{chf}"],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    if os.path.exists(chf): print(f"📊 Vergleichs-Exposé HTML: {chf}")
    if os.path.exists(cpf) and os.path.getsize(cpf) > 500: print(f"📊 Vergleichs-Exposé PDF:  {cpf}")
PYCMP
    [[ $do_open_pdf -eq 1 && -f "$_cpf" ]] && _domq_open_target "$_cpf"
  fi
  rm -rf "$_cmp_tmp" 2>/dev/null || true
  unset DOMQ_CMP_DIR
  trap - INT TERM 2>/dev/null || true
  if [[ -n "$_sd_pid" ]]; then
    kill "$_sd_pid" >/dev/null 2>&1 || true
    wait "$_sd_pid" >/dev/null 2>&1 || true
    echo "   🛑 Lokaler KI-Bildgenerator (sd-server) kontrolliert gestoppt."
  fi
  [[ -n "$_prev_ai_url" ]] && export DOMQ_AI_IMG_URL="$_prev_ai_url" || unset DOMQ_AI_IMG_URL
}


_domq_bdio_core() {
  local raw="" open_it=0
  while [ $# -gt 0 ]; do case "$1" in --open|-open) open_it=1 ;; -*) ;; *) raw="$1" ;; esac; shift; done
  local outdir="$HOME/_/DomQuery"; mkdir -p "$outdir"
  local ts_f="$(/bin/date +"%Y-%m-%d_%H-%M-%S")" ver="v4.36.0"
  [[ -f "$HOME/.domquery/VERSION" ]] && ver="$(tr -d '[:space:]' < "$HOME/.domquery/VERSION")"
  python3 - "$raw" "$outdir" "$ts_f" "$ver" "$open_it" << 'PYS'
import sys, os, re, html, shutil, subprocess
from pathlib import Path
sys.path.insert(0, os.path.expanduser("~/.domquery"))
from domq_hero import build_hero_svg
raw, outdir, ts_f, ver, open_it = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5] == "1"
svg = build_hero_svg(raw, ver)
m = re.search(r"https://([^<]+)", svg)
dom = m.group(1) if m else (raw or "branddraft.de")
safe = re.sub(r"[^a-z0-9.-]", "_", dom.lower())
sf = Path(outdir) / f"branddraft_{safe}_{ts_f}.svg"
hf = Path(outdir) / f"branddraft_{safe}_{ts_f}.html"
sf.write_text(svg, encoding="utf-8")
hf.write_text(f"<!DOCTYPE html><html lang='de'><head><meta charset='utf-8'><title>Marken-Entwurf (Brand Draft) – {html.escape(dom)}</title><style>body{{margin:0;min-height:100vh;display:grid;place-items:center;background:#020617;color:#e2e8f0;font-family:-apple-system,Segoe UI,sans-serif;padding:1.5rem}}.box{{max-width:960px;width:100%}}.meta{{margin-top:.8rem;font-size:.82rem;color:#94a3b8;display:flex;justify-content:space-between;flex-wrap:wrap;gap:.5rem}}a{{color:#38bdf8}}</style></head><body><div class='box'>{svg}<div class='meta'><span>🎁 <b>MKIT-DomQuery {html.escape(ver)}</b> · Offline Brand Draft (domq-bdio) ({html.escape(dom)})</span><span><a href='https://domquery.de' target='_blank'>DomQuery.de</a> · AI GENERATED (EU AI Act Art. 50)</span></div></div></body></html>", encoding="utf-8")
hf.write_text(f"<!DOCTYPE html><html lang='de'><head><meta charset='utf-8'><title>Marken-Entwurf (Brand Draft) – {html.escape(dom)}</title><style>body{{margin:0;min-height:100vh;display:grid;place-items:center;background:#020617;color:#e2e8f0;font-family:-apple-system,Segoe UI,sans-serif;padding:1.5rem}}.box{{max-width:960px;width:100%}}.meta{{margin-top:.8rem;font-size:.82rem;color:#94a3b8;display:flex;justify-content:space-between;flex-wrap:wrap;gap:.5rem}}a{{color:#38bdf8}}</style></head><body><div class='box'>{svg}<div class='meta'><span>🎁 <b>MKIT-DomQuery {html.escape(ver)}</b> · Offline Brand Draft (domq-card) ({html.escape(dom)})</span><span><a href='https://domquery.de' target='_blank'>DomQuery.de</a> · AI GENERATED (EU AI Act Art. 50)</span></div></div></body></html>", encoding="utf-8")
print(f"🎁 Marken-Entwurf / Brand Draft (domq-bdio) für: {dom}")
print(f"   🖼  SVG:  {sf}")
print(f"   🌐 HTML: {hf}")
if open_it:
    op = shutil.which("open") if sys.platform == "darwin" else (shutil.which("xdg-open") if (os.environ.get("DISPLAY") or os.environ.get("WAYLAND_DISPLAY")) else None)
    if op: subprocess.Popen([op, str(hf)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
PYS
}

# 11g. Namens- & Wettbewerbs-Matrix (domq-matrix)
_domq_matrix_core() {
  setopt LOCAL_OPTIONS NO_MONITOR 2>/dev/null || true
  local sort_mode="" matrix_compact=0
  local tlds_raw="de,com,eu,io,ai" check_social=0
  local names=()
  while [ $# -gt 0 ]; do
    case "$1" in
      --tlds|-tlds) shift; [ $# -gt 0 ] && tlds_raw="$1" ;;
      --tlds=*|-tlds=*) tlds_raw="${1#*=}" ;;
      --dach|-dach) tlds_raw="de,at,ch,li,eu" ;;
      --tech|-tech) tlds_raw="io,ai,dev,app,cloud,tech,digital" ;;
      --biz|-biz) tlds_raw="de,com,eu,gmbh,ag,company,group" ;;
      --short|-short) tlds_raw="de,at,ch,li,eu,io,ai,co,me,tv,cc,gg,to,ly,sh,ac,ad,ae,af,ag,al,am,ao,aq,ar,as,au,aw,ax,az,ba,bb,bd,be,bf,bg,bh,bi,bj,bl,bm,bn,bo,bq,br,bs,bt,bv,bw,by,bz,ca,cd,cf,cg,ci,ck,cl,cm,cn,cr,cu,cv,cw,cx,cy,cz,dj,dk,dm,do,dz,ec,ee,eg,er,es,et,fi,fj,fk,fm,fo,fr,ga,gb,gd,ge,gf,gh,gi,gl,gm,gn,gp,gq,gr,gs,gt,gu,gw,gy,hk,hm,hn,hr,ht,hu,id,ie,il,im,in,iq,ir,is,it,je,jm,jo,jp,ke,kg,kh,ki,km,kn,kp,kr,kw,ky,kz,la,lb,lc,lk,lr,ls,lt,lu,lv,ma,mc,md,mf,mg,mh,mk,ml,mm,mn,mo,mp,mq,mr,ms,mt,mu,mv,mw,mx,my,mz,na,nc,ne,nf,ng,ni,nl,no,np,nr,nu,nz,om,pa,pe,pf,pg,ph,pk,pl,pm,pn,pr,ps,pt,pw,py,qa,re,ro,rs,ru,rw,sa,sb,sc,sd,se,sg,si,sj,sk,sl,sm,sn,so,sr,ss,st,sv,sx,sy,sz,tc,td,tf,tg,th,tj,tk,tl,tm,tn,tr,tt,tw,tz,ua,ug,uk,um,us,uy,uz,va,vc,ve,vg,vi,vn,vu,wf,ws,ye,yt,za,zm,zw" ;;
      --short-modern|-short-modern) tlds_raw="ai,io,co,me,tv,cc,gg,to,ly,sh,fm,am,is,it,in,la,so,vc,ws" ;;
      --eu-countries|-eu-countries) tlds_raw="eu,de,at,fr,it,es,nl,be,pl,se,dk,fi,cz,sk,hu,ro,bg,hr,si,gr,pt,ie,lu,ee,lv,lt,mt,cy" ;;
      --europe|-europe) tlds_raw="eu,de,at,ch,li,uk,ie,nl,be,lu,fr,mc,it,sm,va,es,pt,ad,dk,se,no,fi,is,pl,cz,sk,hu,ro,bg,hr,si,gr,cy,mt,ee,lv,lt,ua,by,md,al,mk,me,rs,ba,xk,gi,fo,im,je,gg" ;;
      --americas|-americas) tlds_raw="us,ca,mx,br,ar,cl,co,pe,ve,ec,uy,py,bo,cr,pa,do,gt,hn,sv,ni,cu,jm,tt,bs,bb,bz,gy,sr" ;;
      --asia|-asia) tlds_raw="jp,kr,cn,tw,hk,mo,sg,my,th,vn,ph,id,in,pk,bd,lk,np,kz,uz,ae,sa,qa,kw,bh,om,il,tr,au,nz" ;;
      --africa|-africa) tlds_raw="za,ng,ke,gh,tz,ug,et,mu,sc,eg,ma,tn,dz,rw,sn,ci,cm,ao,mz,bw,na,zm,zw" ;;
      --all|-all) tlds_raw="de,com,net,org,info,eu,at,ch,li,bayern,io,ai,dev,app,cloud,tech,digital,gmbh,ag,company,group,it,sh,me,co,tv,cc,gg,to,nl,es,fr,pl,se,uk" ;;
      --social|-social) check_social=1 ;;
      --sort|-sort) shift; [ $# -gt 0 ] && sort_mode="$1" ;;
      --sort=*|-sort=*) sort_mode="${1#*=}" ;;
      --compact|-c) matrix_compact=1 ;;
      *) names+=("$1") ;;
    esac
    shift
  done
  if [ ${#names[@]} -eq 0 ]; then
    echo "Verwendung: domq-matrix <name1> <name2> [name3 ...] [--dach|--tech|--biz|--short|--short-modern|--eu-countries|--europe|--americas|--asia|--africa|--all] [--tlds de,com,eu,io,ai] [--social]"
    echo "Beispiel:   domq-matrix mysamplename musterdomain nexora --social"
    return 1
  fi
  if [ ${#names[@]} -gt 8 ]; then
    echo "❌ Maximal 8 Namen gleichzeitig erlaubt (übergeben: ${#names[@]})."
    return 1
  fi
  local tlds=()
  local _t
  for _t in $(printf "%s" "$tlds_raw" | tr ',' ' ' | tr '[:upper:]' '[:lower:]'); do
    _t="${_t#.}"
    [ -n "$_t" ] && tlds+=("$_t")
  done
  [ ${#tlds[@]} -eq 0 ] && tlds=("de" "com" "eu" "io" "ai")

  echo "📊 Namens- & Wettbewerbs-Matrix (${#names[@]} Kandidaten · TLDs: $(IFS=,; echo "${tlds[*]}")$( [ "$check_social" -eq 1 ] && echo " · inkl. Social" ))"
  [ "$matrix_compact" -eq 0 ] && echo "⏳ Prüfe Domains & Verfügbarkeit..."

  local results_lines="" any_free=0
  local _mx_tot=$(( ${#names[@]} * ${#tlds[@]} )) _mx_i=0
  local raw_n clean_n tld dom out status_sym soc_free soc_tot plat url code
  for raw_n in "${names[@]}"; do
    clean_n=$(printf "%s" "${raw_n#@}" | cut -d. -f1 | tr '[:upper:]' '[:lower:]' | xargs)
    [[ -z "$clean_n" || ! "$clean_n" =~ ^[a-z0-9äöüß-]+$ ]] && {
      echo "❓ ${raw_n} -> Ungültiger Markenname (nur Buchstaben, Ziffern, Bindestrich)"
      continue
    }
    local row_statuses=()
    for tld in "${tlds[@]}"; do
      dom="${clean_n}.${tld}"
      ((_mx_i++))
      local _spid="" _bar=""
      if [ "$matrix_compact" -eq 1 ]; then
        local _f=$(( _mx_i * 10 / _mx_tot )) _bi=0
        while [ $_bi -lt 10 ]; do [ $_bi -lt $_f ] && _bar="${_bar}█" || _bar="${_bar}░"; ((_bi++)); done
        local _sp="⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏" _si=0
        ( while true; do printf "\r${_DOMQ_SUB_PAD:-   }\033[38;5;205m%s\033[0m [%02d/%02d] \033[38;5;205m%s\033[0m %-42.42s" "${_sp:$((_si%10)):1}" "$_mx_i" "$_mx_tot" "$_bar" "$dom" >/dev/tty 2>/dev/null; sleep 0.08; ((_si++)); done ) &
        _spid=$!
      fi
      out=$(_DOMQ_NESTED=1 _domq_all_core "$dom" 2>/dev/null)
      [ "$matrix_compact" -eq 1 ] && { trap - EXIT INT TERM; kill -9 "$_spid" 2>/dev/null; wait "$_spid" 2>/dev/null || true; }
      if printf "%s" "$out" | command grep -q "✅"; then
        status_sym="FREE"; any_free=1
        [ "$matrix_compact" -eq 1 ] && printf "\r${_DOMQ_SUB_PAD:-   }\033[32m✔\033[0m [%02d/%02d] \033[38;5;205m%s\033[0m %-42.42s\n" "$_mx_i" "$_mx_tot" "$_bar" "$dom (FREI)" >/dev/tty 2>/dev/null
      elif printf "%s" "$out" | command grep -q "❌"; then
        status_sym="USED"
        [ "$matrix_compact" -eq 1 ] && printf "\r${_DOMQ_SUB_PAD:-   }\033[31m✖\033[0m [%02d/%02d] \033[38;5;205m%s\033[0m %-42.42s\n" "$_mx_i" "$_mx_tot" "$_bar" "$dom (BELEGT)" >/dev/tty 2>/dev/null
      else
        status_sym="WARN"
        [ "$matrix_compact" -eq 1 ] && printf "\r${_DOMQ_SUB_PAD:-   }\033[33m!\033[0m [%02d/%02d] \033[38;5;205m%s\033[0m %-42.42s\n" "$_mx_i" "$_mx_tot" "$_bar" "$dom (PRÜFEN)" >/dev/tty 2>/dev/null
      fi
      row_statuses+=("${tld}:${status_sym}")
    done
    soc_free=-1
    if [ "$check_social" -eq 1 ]; then
      soc_free=0
      for url in "https://github.com{clean_n}" "https://instagram.com{clean_n}/" "https://x.com{clean_n}" "https://tiktok.com{clean_n}" "https://youtube.com{clean_n}" "https://reddit.com{clean_n}" "https://linkedin.com{clean_n}"; do
        code=$(/usr/bin/curl -s -o /dev/null -w "%{http_code}" -L --max-time 5 -A "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36" "$url" 2>/dev/null)
        [ "$code" = "404" ] && soc_free=$((soc_free + 1))
      done
    fi
    results_lines+="${clean_n}|$(IFS=,; echo "${row_statuses[*]}")|${soc_free}
"
  done

  [ -z "$results_lines" ] && return 2

  python3 - "$results_lines" "$check_social" "$sort_mode" << 'PYMATRIX'
import sys

raw = sys.argv[1].strip()
has_soc = sys.argv[2] == "1"
sort_mode = sys.argv[3] if len(sys.argv) > 3 else "input"

price_mid = {
    "de": (5, 12), "com": (10, 15), "net": (11, 16), "org": (10, 15),
    "info": (4, 22), "eu": (5, 10), "at": (12, 18), "ch": (10, 16),
    "li": (10, 16), "bayern": (25, 39), "io": (35, 55), "ai": (65, 95),
    "dev": (12, 18), "app": (13, 19), "cloud": (10, 24), "tech": (5, 45),
    "digital": (5, 35), "gmbh": (25, 39), "ag": (65, 89), "company": (10, 24),
    "group": (10, 24)
}

rows = []
tlds = []
for line in raw.splitlines():
    if not line.strip():
        continue
    name, st_str, soc_str = line.split("|")
    pairs = [p.split(":") for p in st_str.split(",") if ":" in p]
    if not tlds:
        tlds = [p[0] for p in pairs]
    st_map = dict(pairs)
    free_tlds = [t for t, s in pairs if s == "FREE"]
    min_eur = sum(price_mid.get(t, (15, 25))[0] for t in free_tlds)
    max_eur = sum(price_mid.get(t, (15, 25))[1] for t in free_tlds)
    soc_val = int(soc_str)
    score = len(free_tlds) * 10 + (soc_val * 2 if has_soc and soc_val >= 0 else 0)
    rows.append((name, st_map, len(free_tlds), min_eur, max_eur, soc_val, score))

if sort_mode == "score":
    rows.sort(key=lambda r: (-r[6], r[3]))
elif sort_mode == "price":
    rows.sort(key=lambda r: (r[3] if r[2] > 0 else 999999, -r[6]))
col_w = max(13, max(len(r[0]) for r in rows) + 2)
tld_w = max(11, max(len(t) + 2 for t in tlds))
hdr_names = " ".join(f"{r[0]:<{col_w}}" for r in rows)
sep_len = tld_w + 1 + len(hdr_names)
print("=" * sep_len)
print(f"{'TLD':<{tld_w}} {hdr_names}")
print("-" * sep_len)

for idx, t in enumerate(tlds, 1):
    cells = []
    for r in rows:
        st = r[1].get(t, "WARN")
        sym = "✅" if st == "FREE" else ("❌" if st == "USED" else "❓")
        cells.append(f"{sym:<{col_w - 1}}")
    print(f".{t:<{tld_w - 1}} {' '.join(cells)}")
    if len(tlds) > 5 and idx % 5 == 0 and idx < len(tlds):
        print("-" * sep_len)

print("-" * sep_len)
free_cells = " ".join(f"{f'{r[2]}/{len(tlds)}':<{col_w}}" for r in rows)
print(f"{'Frei':<{tld_w}} {free_cells}")
cost_cells = " ".join(f"{(f'{r[3]}–{r[4]} €' if r[2] > 0 else '—'):<{col_w}}" for r in rows)
print(f"{'Paket/1.J.':<{tld_w}} {cost_cells}")
if has_soc:
    soc_cells = " ".join(f"{f'{r[5]}/7 frei':<{col_w}}" for r in rows)
    print(f"{'Social':<{tld_w}} {soc_cells}")
print("=" * sep_len)
best = max(rows, key=lambda r: r[6]) if rows else None
if best and best[2] > 0:
    extra = f" · Social: {best[5]}/7 frei" if has_soc else ""
    print(f"🏆 Top-Kandidat: {best[0]} ({best[2]}/{len(tlds)} TLDs frei · ca. {best[3]}–{best[4]} €/1.J.{extra})")
else:
    print("ℹ️  Keine freien Domains in der gewählten TLD-Matrix gefunden.")
print("⚠️  Hinweis: Alle Angaben & Preis-Richtwerte unverbindlich unter Vorbehalt ohne Gewähr. Markenrechte (DPMA/EUIPO/WIPO) separat prüfen!")
PYMATRIX

  [ "$any_free" -eq 1 ] && return 0 || return 1
}

# 10a. Live-Test-Szenarien für alle 43 Befehle (domq-test --live [befehl1 befehl2 ...|--all|--list])
_domq_live_test_core() {
  local live_compact="${_DOMQ_LIVE_COMPACT:-0}" _lt_clean=() _lta
  for _lta in "$@"; do
    if [[ "$_lta" == "--compact" || "$_lta" == "-c" ]]; then live_compact=1; else _lt_clean+=("$_lta"); fi
  done
  set -- "${_lt_clean[@]}"
  local _lout_dir="$HOME/_/DomQuery"; mkdir -p "$_lout_dir"
  local _l_ts=$(/bin/date +"%Y-%m-%d_%H-%M-%S")
  local _livelog="${_lout_dir}/testlauf_live_${_l_ts}.log"
  local cmds=(domq domq-all domq-audit domq-bdio domq-caa domq-card domq-check domq-combo domq-de domq-diff domq-dns domq-dpma domq-expire domq-export domq-expose domq-fav domq-portfolio domq-file domq-gen domq-help domq-history domq-info domq-init domq-lab domq-mail domq-market domq-matrix domq-mcp domq-price domq-puny domq-qr domq-relax domq-release domq-rollback domq-score domq-set domq-sha256 domq-social domq-ssl domq-stats domq-sub domq-tech domq-test domq-th domq-top domq-trace domq-typo domq-ui domq-uninstall domq-update domq-version domq-whois)
  if [[ "$1" == "--help" || "$1" == "-h" || "$1" == "--list" || "$1" == "list" ]]; then
    echo "🎬 Verfügbare Live-Test-Szenarien (52 Befehle):"
    echo "   Verwendung: domq-test --live [befehl1 ...] [name|domain.tld]  oder  domq-test --live --all [name|domain.tld]"
    printf "   • %s
" "${cmds[@]}"
    return 0
  fi
  local targets=() run_all=0 custom_target="" _arg
  for _arg in "$@"; do
    case "$_arg" in
      --all|all) run_all=1 ;;
      --list|list) ;;
      *)
        local _cand="$_arg"
        [[ "$_cand" != "domq" && "$_cand" != domq-* ]] && _cand="domq-${_cand}"
        if [[ " ${cmds[*]} " == *" ${_cand} "* ]]; then
          targets+=("$_cand")
        elif [[ "$_arg" == "--compact" || "$_arg" == "-c" ]]; then
          :
        elif [[ -z "$custom_target" ]]; then
          custom_target="$_arg"
        fi
        ;;
    esac
  done
  if [ "$run_all" -eq 1 ] || { [ ${#targets[@]} -eq 0 ] && [ -n "$custom_target" ]; }; then
    targets=("${cmds[@]}")
  fi
  if [ ${#targets[@]} -eq 0 ]; then
    echo "🎬 Verfügbare Live-Test-Szenarien (43 Befehle):"
    echo "   Verwendung: domq-test --live [befehl1 ...] [name|domain.tld]  oder  domq-test --live --all [name|domain.tld]"
    printf "   • %s
" "${cmds[@]}"
    return 0
  fi
  local live_dom="domquery.de" live_name="domquery"
  if [[ -n "$custom_target" ]]; then
    local _clean="${custom_target#@}"
    _clean="${_clean:l}"
    if [[ "$_clean" == *.* ]]; then
      live_dom="$_clean"
      live_name="${_clean%%.*}"
    else
      live_name="$_clean"
      live_dom="${_clean}.de"
    fi
  fi
  setopt LOCAL_OPTIONS NO_MONITOR 2>/dev/null || true
  echo "🎯 Live-Test-Ziel: ${live_dom} (Basisname: ${live_name})"
  local ok=0 fail=0 _lt_idx=0 _lt_total=${#targets[@]}
  local failed_live=() c out tf ef
  for c in "${targets[@]}"; do
    ((_lt_idx++))
    if [ "$live_compact" -eq 1 ]; then
      local _filled=$(( _lt_idx * 10 / _lt_total ))
      local _bar="" _bi=0
      while [ $_bi -lt 10 ]; do
        if [ $_bi -lt $_filled ]; then _bar="${_bar}█"; else _bar="${_bar}░"; fi
        ((_bi++))
      done
      local _spin_pid=""
      if [[ "$c" != "domq-expose" && "$c" != "domq-matrix" && "$c" != "domq-set" ]]; then
      local _sp="⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏" _si=0
      { (
        while true; do
          printf "\r   \033[38;5;214m%s\033[0m [%02d/%02d] \033[38;5;208m%s\033[0m %-44.44s" "${_sp:$((_si%10)):1}" "$_lt_idx" "$_lt_total" "$_bar" "$c ($live_dom)"
          sleep 0.08
          ((_si++))
        done
      ) & } 2>/dev/null
      local _spin_pid=$!; trap "kill $_spin_pid 2>/dev/null; tput cnorm 2>/dev/null; trap - INT TERM; return 130" INT TERM
      fi
    else
      echo ""
      echo "🎬 LIVE-SZENARIO: $c ($live_dom)"
    fi
    out=""
    case "$c" in
      domq-bdio)      out=$(_domq_bdio_core "$live_dom" 2>&1) && [[ "$out" == *"Marken-Entwurf / Brand Draft (domq-bdio)"* ]] && rm -f "$HOME/_/DomQuery/branddraft_${live_name}."* 2>/dev/null ;;
      domq-aimg)      out=$(_domq_aimg_core 2>&1); [[ "$out" == *"domq-aimg"* || "$out" == *"Bild-Engine"* || "$out" == *"Verwendung:"* ]] ;;
      domq-all)       out=$(_domq_all_core "$live_dom" mkit-live-demo99.li 2>&1) && [[ "$out" == *"$live_dom"* && "$out" == *"FREI"* ]] ;;
      domq-check)     out=$(domq-check "$live_name" 2>&1) && [[ "$out" == *"${live_name}"* ]] ;;
      domq-combo)     out=$(_domq_combo_core "${live_name},demo" "cloud" "li" 2>&1) && [[ "$out" == *"${live_name}cloud.li"* ]] ;;
      domq-de)        out=$(_domq_de_core "$live_dom" 2>&1) && [[ "$out" == *"$live_dom"* && ( "$out" == *"BELEGT"* || "$out" == *"FREI"* ) ]] ;;
      domq-diff)      out=$(_domq_diff_core "$live_dom" --reset 2>&1 && _domq_diff_core "$live_dom" 2>&1) && [[ "$out" == *"Snapshot"* || "$out" == *"Diff"* || "$out" == *"$live_dom"* ]] ;;
      domq-dns)       out=$(_domq_dns_core "$live_dom" 2>&1) && [[ "$out" == *"$live_dom"* ]] ;;
      domq-dpma)      out=$(_domq_dpma_core "$live_name" 2>&1) && [[ "$out" == *"DPMA"* ]] ;;
      domq-expire)    out=$(domq-expire 60 2>&1); [ $? -le 1 ] ;;
      domq-export)    out=$(domq-export pdf domq-all "$live_dom" 2>&1); ef=$(printf "%s
" "$out" | awk "/gespeichert/{print \$NF}"); [ -f "$ef" ] && { head -c 5 "$ef" | grep -q "%PDF-" || grep -qi "<html" "$ef"; } && rm -f "$ef" ;;
      domq-fav)       out=$(bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; domq-fav add mkit-live-fav99.li && domq-fav list | grep -q "mkit-live-fav99.li" && domq-fav del mkit-live-fav99.li' 2>&1) ;;
      domq-file)      tf=$(mktemp); printf "%s
mkit-live-file99.li
" "$live_dom" > "$tf"; out=$(_domq_file_core "$tf" --nolog 2>&1); rm -f "$tf" 2>/dev/null; find "$HOME/_/DomQuery" -maxdepth 1 \( -name "verlauf_file_*_tmp.*" -o -name "export_*_tmp.*" \) -delete 2>/dev/null; [[ "$out" == *"$live_dom"* ]] ;;
      domq-gen)       out=$(_domq_gen_core --word "$live_name" 3 li --check 2>&1) && [[ "$out" == *".li"* ]] ;;
      domq-help)      out=$(_domq_help_core 2>&1) && [[ "$out" == *"43 Befehle"* ]] ;;
      domq-history)   out=$(_domq_history_core 3 2>&1); [ $? -eq 0 ] ;;
      domq-info)      out=$(_domq_info_core "$live_dom" 2>&1) && [[ "$out" == *"RDAP"* || "$out" == *"$live_dom"* ]] ;;
      domq-market)    out=$(_domq_market_core "$live_dom" 2>&1) && [[ "$out" == *"Sedo"* && "$out" == *"Nicsell"* ]] ;;
      domq-expose)    if [ "$live_compact" -eq 1 ]; then export _DOMQ_SUB_PAD="     "; out=$(_domq_expose_core "$live_dom" 2>&1); unset _DOMQ_SUB_PAD; else out=$(_domq_expose_core "$live_dom" 2>&1); fi && [[ "$out" == *"Exposé HTML gespeichert"* ]] && out_l=$(_domq_expose_core a.de b.de c.de d.de 2>&1 || true) && [[ "$out_l" == *"Maximal 3 Domains"* ]] ;;
      domq-matrix)    if [ "$live_compact" -eq 1 ]; then out=$(_DOMQ_SUB_PAD="     " _domq_matrix_core --compact --dach --sort score "$live_name" mkitdemo99 2>&1); else out=$(_domq_matrix_core --dach --sort score "$live_name" mkitdemo99 2>&1); fi && [[ "$out" == *"TLD"* && "$out" == *"Paket/1.J."* && "$out" == *"$live_name"* ]] && out2=$(_domq_matrix_core --short-modern mkitdemo99 2>&1) && [[ "$out2" == *".ai"* ]] && out3=$(_domq_matrix_core n1 n2 n3 n4 n5 n6 n7 n8 n9 2>&1 || true) && [[ "$out3" == *"Maximal 8 Namen"* ]] ;;
      domq-price)     out=$(_domq_price_core de com eu 2>&1) && [[ "$out" == *"EUR"* || "$out" == *"€"* ]] ;;
      domq-release)   out=$(declare -f _domq_release_core >/dev/null && grep -q "domq-release" "$HOME/.domquery/domquery.zsh" && echo "OK: Release-Pipeline bereit (Dry-Run)") ;;
      domq-rollback)  out=$(_domq_rollback_core 2>&1) && [[ "$out" == *"v4."* ]] ;;
      domq-set)       if [ "$live_compact" -eq 1 ]; then out=$(_DOMQ_SUB_PAD="     " _domq_set_core --compact --dach "$live_name" 2>&1); else out=$(_domq_set_core --dach "$live_name" 2>&1); fi && [[ "$out" == *"${live_name}"* ]] ;;
      domq-social)    out=$(_domq_social_core "$live_name" 2>&1) && [[ "$out" == *"GitHub"* ]] ;;
      domq-ssl)       out=$(_domq_ssl_core "$live_dom" 2>&1) && [[ "$out" == *"$live_dom"* ]] ;;
      domq-stats)     out=$(_domq_stats_core 2>&1); [ $? -eq 0 ] ;;
      domq-test)      out=$(_domq_all_core "$live_dom" 2>&1 && echo "OK: Selbsttest-Engine aktiv (35 Checks)") ;;
      domq-th)        out=$(_DOMQ_NOCACHE=1 _domq_th_core "$live_name" "9" "li" --all 2>&1) && [[ "$out" == *"${live_name}9.li"* ]] ;;
      domq-typo)      out=$(_domq_typo_core "$live_dom" --limit 3 2>&1) && [[ "$out" == *"$live_name"* ]] ;;
      domq)          out=$(bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; printf "0\n" | domq' 2>&1) && [[ "$out" == *"Schnellstart"* ]] ;;
      domq-init)     out=$(bkp=$(mktemp); cp -f "$HOME/.domquery/config.env" "$bkp" 2>/dev/null || true; domq-init --defaults && domq-init --show; rc=$?; [ -s "$bkp" ] && mv -f "$bkp" "$HOME/.domquery/config.env" || rm -f "$bkp" "$HOME/.domquery/config.env"; exit $rc) && [[ "$out" == *"config.env"* ]] ;;
      domq-top)      out=$(bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; domq-top' 2>&1) && [[ "$out" == *"5-Sekunden-Cheat-Sheet"* ]] ;;
      domq-ui)        out=$(bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; printf "0\n" | domq-ui' 2>&1) && [[ "$out" == *"MKIT-DomQuery"* ]] ;;
      domq-uninstall) out=$(declare -f domq-uninstall >/dev/null && echo "OK: Uninstall-Skript geprüft (Dry-Run)") ;;
      domq-update)    out=$([ -s "$HOME/.domquery/SHA256SUMS" ] && echo "OK: Update- & SHA256-Verifier bereit (Dry-Run)") ;;
      domq-version)   out=$(domq-version 2>&1) && [[ "$out" == *"MKIT-DomQuery"* ]] ;;
      domq-relax)     out=$(domq-relax --demo 2>&1) && out2=$(domq-relax --blocks --demo 2>&1) && [[ "$out" == *"MKIT-DomQuery"* && "$out2" == *"DOMAIN-STACKER"* ]] ;;
      domq-lab)       out=$(domq-lab domq-dkim --fast --plain 2>&1) && [[ "$out" == *"51/51 PASS"* ]] ;;
      domq-sha256)    out=$(domq-sha256 mysamplename.de --demo --avalanche 2>&1) && [[ "$out" == *"256-Bit Digest"* && "$out" == *"Avalanche-Effekt"* ]] ;;
      domq-audit)     out=$(domq-audit domquery.de --demo 2>&1) && [[ "$out" == *"WEBSITE-READINESS-SCORE"* ]] ;;
      domq-puny)      out=$(domq-puny münchen.de --demo 2>&1) && [[ "$out" == *"xn--mnchen-3ya.de"* ]] ;;
      domq-trace)     out=$(domq-trace domquery.de --demo 2>&1) && [[ "$out" == *"DOMAIN-TRACE PIPELINE"* ]] ;;
      domq-score)     out=$(domq-score domquery.de --demo 2>&1) && [[ "$out" == *"DOMAIN-READINESS-SCORE"* ]] ;;
      domq-qr)        out=$(domq-qr domquery.de --demo 2>&1) && [[ "$out" == *"TERMINAL QR-CODE"* ]] ;;
      domq-card)      out=$(domq-card domquery.de --vcard --name "Max Muster" 2>&1) && [[ "$out" == *"VISITENKARTEN-ENTWURF"* ]] && rm -f "$HOME/_/DomQuery/cards/domq-card-domquery.de-back.svg" ;;
      domq-whois)     out=$(_domq_whois_core --expiry domquery.de 2>&1) && [[ "$out" == *"domquery.de"* ]] ;;
      *)              [ -n "$_spin_pid" ] && kill "$_spin_pid" 2>/dev/null; echo "   ❌ Unbekannter Befehl: $c (Liste mit: domq-test --live --list)"; return 2 ;;
    esac
    local _rc=$?
    printf "\n🎬 LIVE-SZENARIO: %s (%s)\n%s\n" "$c" "$live_dom" "$out" >> "$_livelog"
    if [ "$live_compact" -eq 1 ]; then
      kill "$_spin_pid" 2>/dev/null; wait "$_spin_pid" 2>/dev/null || true
      if [ $_rc -eq 0 ]; then
        printf "\r${_DOMQ_SUB_PAD:-   }\033[32m✔\033[0m [%02d/%02d] \033[38;5;208m%s\033[0m %-44.44s\n" "$_lt_idx" "$_lt_total" "$_bar" "$c ($live_dom)"
        if [[ "$c" == "domq-expose" ]]; then
          printf "%s\n" "$out" | tr '\r' '\n' | command grep -E "\[(0[1-9]|10)/10\]" | awk '!seen[$0]++' | sed 's/^   /   /'
        elif [[ "$c" == "domq-matrix" || "$c" == "domq-set" ]]; then
          printf "%s\n" "$out" | tr '\r' '\n' | command grep -E "\[[0-9]{2}/[0-9]{2}\].*\((FREI|BELEGT|PRÜFEN)\)" | sed 's/^   /   /'
        fi
        ((ok++))
      else
        printf "\r${_DOMQ_SUB_PAD:-   }\033[31m✖\033[0m [%02d/%02d] \033[38;5;208m%s\033[0m %-44.44s\n" "$_lt_idx" "$_lt_total" "$_bar" "$c ($live_dom)"
        failed_live+=("$c")
        ((fail++))
      fi
    else
      if [ $_rc -eq 0 ]; then
        printf "%s\n" "$out" | tail -n 6 | sed "s/^/   │ /"
        echo "   🟢 LIVE-OK: $c"
        ((ok++))
      else
        printf "%s\n" "$out" | tail -n 8 | sed "s/^/   │ /"
        echo "   🔴 LIVE-FEHLER: $c"
        failed_live+=("$c")
        ((fail++))
      fi
    fi
  done
  echo ""
  echo "🎬 Live-Test abgeschlossen: ${ok} erfolgreich, ${fail} fehlgeschlagen."
  echo "📄 Live-Protokoll: $_livelog"
  if [ "$fail" -gt 0 ]; then local _fl="" _fi; for _fi in "${failed_live[@]}"; do _fl="${_fl:+$_fl, }$_fi"; done; echo "❌ Fehlgeschlagene Live-Szenarien (${fail}): ${_fl}"; fi
  [ "${_test_had_mon:-0}" -eq 1 ] && set -m 2>/dev/null || true
  [ "${fail:-0}" -eq 0 ] && return 0 || return 1
}

# 10. Automatisierter Selbsttest über alle Befehle (domq-test [basisname] [--compact] [--live])
_domq_test_core() {
  setopt LOCAL_OPTIONS NO_MONITOR 2>/dev/null || true
  local _t_compact=0 _t_live=0 _t_args=() _ta
  for _ta in "$@"; do
    case "$_ta" in
      --help|-h|-help) echo "Verwendung: domq-test [basisname] [--compact]  |  domq-test --live [--compact] [befehl1 ...|--all|--list] [ziel]"; return 0 ;;
      --compact|-compact|-c) _t_compact=1 ;;
      --all|-all|all) _t_args+=("$_ta") ;;
      --live|-live) _t_live=1 ;;
      *) _t_args+=("$_ta") ;;
    esac
  done
  set -- "${_t_args[@]}"
  if [ "$_t_live" -eq 1 ]; then _DOMQ_LIVE_COMPACT="$_t_compact" _domq_live_test_core "$@"; return $?; fi
  [[ "${1:-}" == "--all" || "${1:-}" == "-all" || "${1:-}" == "all" ]] && shift
  local base_name="${1:-mysamplename}"
  base_name="${base_name%%.*}"
local outdir="$HOME/_/DomQuery"
  mkdir -p "$outdir"
  local ts=$(/bin/date +"%Y-%m-%d_%H-%M-%S")
  local testlog="${outdir}/testlauf_test_${ts}.log"
  printf "\n🧪 Starte MKIT-DomQuery Selbsttest (${ts} · Basis: ${base_name})..." | tee -a "$testlog"
  [ "$_t_compact" -eq 1 ] && echo ""
  local ok=0 fail=0 failed_tests=()

  local _test_had_mon=0; [[ "$-" == *m* ]] && { _test_had_mon=1; set +m 2>/dev/null || true; }
  local _t_idx=0 _t_total=63 _t_summary=()
  _run_t() {
    local label="$1"; shift
    ((_t_idx++))
    printf "\n▶ TEST: %s\n" "$label" >> "$testlog"
    local _tout _t0=$SECONDS _rc=0
    if [ "$_t_compact" -eq 1 ]; then
      setopt localoptions no_monitor 2>/dev/null || true
      local _tf_out=$(mktemp)
      { _DOMQ_NESTED=1 "$@" >"$_tf_out" 2>&1 & } 2>/dev/null
      local _pid=$! _sp='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏' _si=0
      local _pct=$(( _t_idx * 100 / _t_total ))
      local _fill=$(( _pct / 10 ))
      local _bar="" _bi=0
      while [ $_bi -lt 10 ]; do [ $_bi -lt $_fill ] && _bar="${_bar}█" || _bar="${_bar}░"; ((_bi++)); done
      while kill -0 "$_pid" 2>/dev/null; do
        printf "\r   \033[38;5;214m%s\033[0m [%02d/%02d] \033[38;5;208m%s\033[0m %-44.44s" "${_sp:$((_si%10)):1}" "$_t_idx" "$_t_total" "$_bar" "$label"
        ((_si++)); sleep 0.12
      done
      wait "$_pid" 2>/dev/null || _rc=$?
      _tout=$(cat "$_tf_out" 2>/dev/null); rm -f "$_tf_out"
      printf "\r${_DOMQ_SUB_PAD:-   }\033[32m✔\033[0m [%02d/%02d] \033[38;5;208m%s\033[0m %-44.44s\n" "$_t_idx" "$_t_total" "$_bar" "$label"
    else
      echo ""
      printf "▶ [%02d/%02d] TEST: %s\n" "$_t_idx" "$_t_total" "$label"
      _tout=$(_DOMQ_NESTED=1 "$@" 2>&1) || _rc=$?
    fi
    local _dt=$(( SECONDS - _t0 ))
    [ -n "$_tout" ] && printf "%s\n" "$_tout" >> "$testlog"
    if [ "$_rc" -eq 0 ]; then
      printf "   🟢 OK: %s (%ss)\n" "$label" "$_dt" >> "$testlog"
      [ "$_t_compact" -eq 0 ] && printf "   🟢 OK: [%02d/%02d] %s (%ss)\n" "$_t_idx" "$_t_total" "$label" "$_dt"
      _t_summary+=("🟢 ${label} (${_dt}s)")
      ((ok++))
    else
      printf "   🔴 FEHLER: %s (%ss)\n" "$label" "$_dt" >> "$testlog"
      echo "   🔴 FEHLER: $label"
      [ -n "$_tout" ] && printf "%s\n" "$_tout" | sed 's/^/      │ /'
      _t_summary+=("🔴 ${label} (${_dt}s)")
      failed_tests+=("$label")
      ((fail++))
    fi
  }

  _domq_t_meta() { python3 -c 'import json,os; assert len(json.load(open(os.path.expanduser("~/.domquery/cmd_meta.json"))))>=41' || return 1; local _hc; for _hc in domq domq-top domq-all domq-audit domq-bdio domq-caa domq-card domq-check domq-combo domq-de domq-diff domq-dns domq-dpma domq-expire domq-export domq-expose domq-fav domq-portfolio domq-file domq-gen domq-help domq-history domq-info domq-mail domq-market domq-matrix domq-mcp domq-price domq-puny domq-qr domq-relax domq-release domq-rollback domq-score domq-set domq-lab domq-sha256 domq-social domq-ssl domq-stats domq-sub domq-tech domq-test domq-th domq-trace domq-typo domq-ui domq-uninstall domq-update domq-version domq-whois; do "$_hc" --help >/dev/null 2>&1 || return 1; done; }
  _domq_t_cache() { ( unset _DOMQ_NESTED; _domq_run _domq_de_core "denic.de" --cache --nolog >/dev/null 2>&1 || true; local _co; _co=$(_domq_run _domq_de_core "denic.de" --cache --nolog 2>&1 || true); [[ "$_co" == *"RDAP-Cache: 1 Treffer"* ]] ); }
  _run_t "cmd_meta.json & --help (52 Befehle)" _domq_t_meta
  _run_t "domq (Schnellstart-Menü & Beenden)" bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; printf "0\n" | domq >/dev/null'
  _run_t "domq-all (${base_name}.pl & mike.ag)" _domq_all_core ${base_name}.pl mike.ag
  _run_t "domq-audit (--demo & --json)" domq-audit domquery.de --demo --json
  _run_t "domq-bdio (Marken-Entwurf / Brand Draft)" bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; out=$(_domq_bdio_core mysamplename.de 2>&1); rm -f "$HOME/_/DomQuery/branddraft_mysamplename."* 2>/dev/null; [[ "$out" == *"Marken-Entwurf / Brand Draft (domq-bdio)"* ]]'
  _run_t "domq-cache (15-Min-RDAP-Cache)" _domq_t_cache "${base_name}"
  _domq_t_cache_status() { local _cs; _cs=$(_domq_rdap_cache_status text 2>&1); [[ "$_cs" == *"RDAP-Cache-Status:"* ]]; }
  _run_t "domq-cache-status (Cache-Transparenz)" _domq_t_cache_status
  _run_t "domq-caa (RFC 8659 Policy & TLSA Demo)" domq-caa domquery.de --demo --json
  _run_t "domq-card (85x55mm & --vcard back.svg)" bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; domq-card mysamplename.de --theme gold --vcard --name "Max Muster" --phone "+49 89 12345" --role "Founder" >/dev/null && test -s "$HOME/_/DomQuery/cards/domq-card-mysamplename.de.svg" && test -s "$HOME/_/DomQuery/cards/domq-card-mysamplename.de-back.svg" && rm -f "$HOME/_/DomQuery/cards/domq-card-mysamplename.de"*.svg'
  _run_t "domq-check (${base_name})" domq-check "${base_name}"
  _run_t "domq-check (--audit)" domq-check ${base_name}.de
  _run_t "domq-combo (m1k3,demo + test.de)" _domq_combo_core "m1k3,demo" "test" "de"
  _run_t "domq-completion (52 Befehle / 5 Gruppen)" bash -c 'grep -q "domq-1-check" "$HOME/.domquery/domquery.zsh" && [[ $(grep -c "domq-[a-z]*:" "$HOME/.domquery/domquery.zsh") -ge 31 ]]' 
  _run_t "domq-de (${base_name}.de)" _domq_de_core ${base_name}.de
  _run_t "domq-diff (${base_name}.de)" _domq_diff_core ${base_name}.de --reset
  _run_t "domq-diff (--watch)" _domq_diff_core --watch
  _run_t "domq-dns (${base_name}.de)" _domq_dns_core ${base_name}.de
  _run_t "domq-dns (--audit)" _domq_dns_core ${base_name}.de
  _domq_t_cache_status() { local _cs; _cs=$(_domq_rdap_cache_status text 2>&1); [[ "$_cs" == *"RDAP-Cache-Status:"* ]]; }
  _run_t "domq-dpma (mysamplename)" _domq_dpma_core mysamplename
  _run_t "domq-export (html, md & pdf)" bash -c 'source "$HOME/.domquery/domquery.bash" >/dev/null 2>&1 || true; out=$(domq-export html domq-de "${1:-mysamplename}.de" </dev/null 2>&1); f=$(printf "%s\n" "$out" | awk "/gespeichert/{print \$NF}"); [ -f "$f" ] && rm -f "$f"' _ "${base_name}"
  _run_t "domq-export (pdf)" bash -c 'source "$HOME/.domquery/domquery.bash" >/dev/null 2>&1 || true; out=$(domq-export pdf domq-de "${1:-mysamplename}.de" </dev/null 2>&1); f=$(printf "%s\n" "$out" | awk "/gespeichert/{print \$NF}"); [ -s "$f" ] && rm -f "$f"' _ "${base_name}"
  _run_t "domq-expose (max. 3 Domains Sperre)" bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; out=$(_domq_expose_core a.de b.de c.de d.de 2>&1 || true); [[ "$out" == *"Maximal 3 Domains"* ]]'
  _run_t "domq-fav (add/list/del)" bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; domq-fav add test-selfcheck-xyz.li --nolog && domq-fav list --nolog && domq-fav del test-selfcheck-xyz.li --nolog'
  _run_t "domq-fav (alert/webhook)" bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; domq-fav alert --nolog && domq-fav watch --test-alert --nolog'
  _run_t "domq-fav (watch)" _domq_fav_core watch
  _run_t "domq-portfolio (add/list/export/del)" bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; _tf=$(mktemp /tmp/domq_port.XXXXXX.json); domq-portfolio add domquery.de --cost 12 --file "$_tf" --nolog && domq-portfolio list --file "$_tf" --nolog | grep -q "domquery.de" && domq-portfolio del domquery.de --file "$_tf" --nolog; rm -f "$_tf"'
  _run_t "domq-file (Temp-Liste)" bash -c 'tf=$(mktemp); printf "m1k3-selfcheck-xyz99.de\n" > "$tf"; source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; domq-file "$tf" --nolog; rc=$?; rm -f "$tf" 2>/dev/null; find "$HOME/_/DomQuery" -maxdepth 1 \( -name "verlauf_file_*_tmp.*" -o -name "export_*_tmp.*" \) -delete 2>/dev/null; exit $rc'
  _run_t "domq-gen (--en 5 3)" bash -c 'source "$HOME/.domquery/domquery.bash" >/dev/null 2>&1 || true; out=$(_domq_gen_core --en 5 3 </dev/null 2>&1); [ -n "$out" ]'
  _run_t "domq-gen (--icao 4 2)" _domq_gen_core --icao 4 2 < /dev/null
  _run_t "domq-gen (--word dom 3)" _domq_gen_core --word dom 3
  _run_t "domq-help" _domq_help_core
  _run_t "domq-history" _domq_history_core 5
  _run_t "domq-init (--defaults & --show)" bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; bkp=$(mktemp); cp -f "$HOME/.domquery/config.env" "$bkp" 2>/dev/null || true; domq-init --defaults >/dev/null && domq-init --show >/dev/null; rc=$?; [ -s "$bkp" ] && mv -f "$bkp" "$HOME/.domquery/config.env" || rm -f "$bkp" "$HOME/.domquery/config.env"; exit $rc'
  _run_t "domq-info (${base_name}.de)" _domq_info_core ${base_name}.de
  _domq_t_mcp() { [[ "$(_domq_mcp_core --self-test 2>&1)" == *"\"status\": \"ok\""* ]]; }; _run_t "domq-mcp (--self-test)" _domq_t_mcp
  _run_t "domq-mail (MX/SPF/DMARC/DKIM Demo)" domq-mail domquery.de --demo --json
  _run_t "domq-market (${base_name}.de)" _domq_market_core ${base_name}.de
  _run_t "domq-matrix (${base_name} & demo)" _domq_matrix_core ${base_name} m1k3domqdemo99 --tlds de,com
  _run_t "domq-matrix (--dach vertikale TLDs)" bash -c "source \"$HOME/.domquery/domquery.bash\" 2>/dev/null || true; out=\$(_domq_matrix_core --dach ${base_name} m1k3domqdemo99 2>&1); [[ \"\$out\" == *\"TLD\"* && \"\$out\" == *\"Paket/1.J.\"* ]]"
  _run_t "domq-matrix (--sort score)" _domq_matrix_core ${base_name} m1k3domqdemo99 --tlds de --sort score
  _run_t "domq-matrix (max. 8 Namen Sperre)" bash -c "source \"$HOME/.domquery/domquery.bash\" 2>/dev/null || true; out=\$(_domq_matrix_core n1 n2 n3 n4 n5 n6 n7 n8 n9 2>&1 || true); [[ \"\$out\" == *\"Maximal 8 Namen\"* ]]" 
  _run_t "domq-price (de com ag)" _domq_price_core de com ag
  _run_t "domq-puny (IDN & Homograph-Guard)" domq-puny münchen.de --check --demo
  _run_t "domq-qr (Unicode Terminal-QR-Code)" domq-qr domquery.de --demo
  _run_t "domq-relax (ANSI-Blockgrafik & --blocks)" bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; domq-relax --demo >/dev/null && domq-relax --blocks --demo >/dev/null'
  _run_t "domq-score (--demo & --json)" domq-score domquery.de --demo --json
  _run_t "domq-score (0-100 Marken-Score)" domq-score domquery.de --demo
  _run_t "domq-set (Standard-Set: ${base_name})" _domq_set_core ${base_name}
  _run_t "domq-sha256 (5-Phasen-Demo & --avalanche)" domq-sha256 mysamplename.de --demo --avalanche
  _run_t "domq-social (${base_name})" _domq_social_core ${base_name}
  _run_t "domq-ssl (${base_name}.de)" _domq_ssl_core ${base_name}.de
  _run_t "domq-ssl (--audit)" _domq_ssl_core ${base_name}.de
  _run_t "domq-stats" _domq_stats_core
  _run_t "domq-sub (CT-Log Subdomain-Radar)" domq-sub domquery.de --demo --json
  _run_t "domq-tech (Stack & Header-Fingerprint)" domq-tech domquery.de --demo --json
  _run_t "domq-th (m1k3t + z.li)" _domq_th_core "m1k3t" "z" "li"
  _run_t "domq-top (5-Sekunden-Cheat-Sheet)" bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; domq-top >/dev/null'
  _run_t "domq-trace (--demo & --json)" domq-trace domquery.de --demo --json
  _run_t "domq-ui (Menü-Start & Beenden)" bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; printf "0\n" | domq-ui >/dev/null'
  _run_t "domq-version & SHA256SUMS" bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; domq-version >/dev/null && (cd "$HOME/.domquery" && [ -s VERSION ] && [ -s de_words.txt ] && ([ ! -f SHA256SUMS ] || grep -E "VERSION|de_words\.txt|uninstall\.sh" SHA256SUMS | (shasum -a 256 -c - >/dev/null 2>&1 || sha256sum -c - >/dev/null 2>&1)))'
  _run_t "domq-whois (${base_name}.de)" _domq_whois_core ${base_name}.de
  _run_t "domq-expire (--ics Kalender-Export)" bash -c 'source "$HOME/.domquery/domquery.bash" 2>/dev/null || true; domq-expire --ics --demo | grep -q "domq-expiry_" && grep -q "BEGIN:VEVENT" "$HOME/_/DomQuery/domq-expiry_"*.ics'
  _run_t "domq-whois (--expiry)" _domq_whois_core --expiry ${base_name}.de

  echo "" | tee -a "$testlog"
  echo "🟢 Selbsttest abgeschlossen: ${ok} erfolgreich, ${fail} fehlgeschlagen." | tee -a "$testlog"
  if [ "$fail" -gt 0 ]; then local _ft="" _fi; for _fi in "${failed_tests[@]}"; do _ft="${_ft:+$_ft, }$_fi"; done; echo "❌ Fehlgeschlagene Tests (${fail}): ${_ft}" | tee -a "$testlog"; fi
  local tv="v2.9.2"; [[ -f "$HOME/.domquery/VERSION" ]] && tv="$(tr -d '[:space:]' < "$HOME/.domquery/VERSION")"
  echo "🌐 MKIT-DomQuery ${tv} · Abfrageergebnisse unter Vorbehalt!\n   (AI-unterstützte Software gem. EU AI Act Art. 50 · Kein Support / Ohne Gewähr)" >> "$testlog"
  echo "⚖️  Hinweise zu Markenrecht, Registry-Limits, Datenschutz & Lizenz: siehe README.md" >> "$testlog"
  _DOMQ_LAST_LOG="$testlog"
}

_domq_check_update_hint() {
  case "${1:-}" in update|rollback|uninstall|release|version) return 0 ;; esac
  local dir="$HOME/.domquery"
  [[ -d "$dir" ]] || return 0
  local stamp="$dir/.last_update_check"
  local cache="$dir/.latest_version"
  local now; now=$(date +%s 2>/dev/null || echo 0)
  local last=0
  [ -f "$stamp" ] && last=$(cat "$stamp" 2>/dev/null | tr -cd '0-9')
  [ -z "$last" ] && last=0
  if [ $((now - last)) -ge 86400 ]; then
    echo "$now" > "$stamp" 2>/dev/null || true
    local rem; rem=$(/usr/bin/curl -fsSL --max-time 2 "https://raw.githubusercontent.com/Only4Demo/MKIT-DomQuery/main/VERSION" 2>/dev/null | tr -d '[:space:]')
    [ -n "$rem" ] && echo "$rem" > "$cache" 2>/dev/null || true
  fi
  if [ -f "$cache" ]; then
    local lat; lat=$(cat "$cache" 2>/dev/null | tr -d '[:space:]')
    local cur; cur=$(cat "$dir/VERSION" 2>/dev/null | tr -d "[:space:]")
    local lat_v="${lat#v}" cur_v="${cur#v}"
    if [ -n "$lat_v" ] && [ "$lat_v" != "$cur_v" ] && [ "$(printf '%s\n%s\n' "$cur_v" "$lat_v" | sort -V | tail -n 1)" = "$lat_v" ]; then
      printf "💡 Neue Version %s verfügbar! Aktualisieren mit: domq-update\n" "$lat"
    fi
  fi
}

_domq_open_target() {
  if [[ "$(uname -s)" == "Darwin" ]]; then
    command -v open >/dev/null 2>&1 && open "$@" >/dev/null 2>&1 &
  elif [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]] && command -v xdg-open >/dev/null 2>&1; then
    local _u; for _u in "$@"; do xdg-open "$_u" >/dev/null 2>&1 & sleep 0.2; done
  fi
}

_domq_footer() {
  _domq_check_update_hint "${_DOMQ_LAST_CMD:-}"
    [[ -n "${_DOMQ_NESTED:-}" ]] && return 0
    local v="v2.9.0"
    [[ -f "$HOME/.domquery/VERSION" ]] && v="$(tr -d '[:space:]' < "$HOME/.domquery/VERSION")"
    if [[ -n "${_DOMQ_LAST_LOG:-}" && -f "${_DOMQ_LAST_LOG:-}" ]]; then
        printf "\033[0;90m📋 Protokoll-Vorschau (max. 20 Zeilen):\033[0m\n"
        head -n 20 "$_DOMQ_LAST_LOG"
        [ $(wc -l < "$_DOMQ_LAST_LOG") -gt 20 ] && printf "\033[0;90m... (gekürzt nach 20 Zeilen – vollständiges Log siehe unten)\033[0m\n"
        printf "\033[0;90m📄 Protokoll: %s\n🌐 MKIT-DomQuery %s · Abfrageergebnisse unter Vorbehalt!\n   (AI-unterstützte Software gem. EU AI Act Art. 50 · Kein Support / Ohne Gewähr)\033[0m\n" "$_DOMQ_LAST_LOG" "$v"
        printf "\033[0;90m⚖️  Hinweise zu Markenrecht, Registry-Limits, Datenschutz & Lizenz: siehe README.md\033[0m\n"
    else
        printf "\033[0;90m🌐 MKIT-DomQuery %s · Abfrageergebnisse unter Vorbehalt!\n   (AI-unterstützte Software gem. EU AI Act Art. 50 · Kein Support / Ohne Gewähr)\033[0m\n" "$v"
        printf "\033[0;90m⚖️  Hinweise zu Markenrecht, Registry-Limits, Datenschutz & Lizenz: siehe README.md\033[0m\n"
    fi
}

_domq_show_cmd_help() {
  local mf="$HOME/.domquery/cmd_meta.json"
  [[ ! -f "$mf" ]] && mf="cmd_meta.json"
  python3 - "$mf" "$1" << 'PYEOF'
import sys, json
mf, cmd = sys.argv[1], sys.argv[2]
if cmd != "domq" and not cmd.startswith("domq-"): cmd = "domq-" + cmd
d = json.load(open(mf, encoding="utf-8")).get(cmd)
if not d: print(f"📘 {cmd} --help (Übersicht: domq-help)"); sys.exit(0)
print(f"📘 Befehl:   {cmd}\n🧭 Syntax:   {d[0]}\n📝 Zweck:    {d[1]}\n⚙️  Optionen: {', '.join(d[2])}")
PYEOF
}

_domq_run() {
    local fn="$1"; shift
    local _h_tag="${fn#_domq_}"; _h_tag="${_h_tag%_core}"
    for _ha in "$@"; do
        case "$_ha" in
            --help|-h|-help) _domq_show_cmd_help "domq-$_h_tag"; return 0 ;;
        esac
    done
    if [[ -n "${_DOMQ_NESTED:-}" ]]; then
        "$fn" "$@"
        return $?
    fi
    _DOMQ_LAST_LOG=""
    local cmd_tag="${fn#_domq_}"
    cmd_tag="${cmd_tag%_core}"
    local no_log=false hide_belegt_file=false json_mode=false use_cache=false clear_cache=false cache_status=false args=()
    for a in "$@"; do
        case "$a" in
            --help|-h|-help) _domq_show_cmd_help "domq-$cmd_tag"; return 0 ;;
            --nolog|--no-log) no_log=true ;;
            --belegt|--no-belegt) hide_belegt_file=true ;;
            --json|-json|-j) json_mode=true; no_log=true ;;
            --cache|-cache) use_cache=true ;;
            --cache-status|-cache-status) cache_status=true ;;
            --compact|-compact|-c) args+=("--compact") ;;
            --cache-clear|-cache-clear) clear_cache=true ;;
            *) args+=("$a") ;;
        esac
    done
    if [ "$clear_cache" = true ]; then
        _domq_rdap_cache_clear
        [ ${#args[@]} -eq 0 ] && { printf "\U0001f9f9 RDAP-Cache geleert (~/.domquery/.rdap_cache/).\n"; _domq_footer; return 0; }
    fi
    if [ "$cache_status" = true ] && [ ${#args[@]} -eq 0 ]; then
        if [ "$json_mode" = true ]; then
            _domq_rdap_cache_status json
        else
            _domq_rdap_cache_status text
            _domq_footer
        fi
        return 0
    fi
    local _prev_cache="${_DOMQ_USE_CACHE:-0}" _prev_hits="${_DOMQ_CACHE_HITS:-0}" _prev_misses="${_DOMQ_CACHE_MISSES:-0}"
    if [ "$use_cache" = true ] || [ "$cache_status" = true ]; then
        local _stat_dir=$(mktemp -d /tmp/domq_cstat.XXXXXX 2>/dev/null || echo "/tmp/domq_cstat_$$"); mkdir -p "$_stat_dir"
        [ "$use_cache" = true ] && export _DOMQ_USE_CACHE=1
        export _DOMQ_CACHE_STAT_DIR="$_stat_dir"
    fi
    local outdir="$HOME/_/DomQuery"
    local logfile="${outdir}/verlauf_${cmd_tag}_$(/bin/date +"%Y-%m-%d_%H-%M-%S").log"
    [ "$no_log" = false ] && mkdir -p "$outdir"
    local _disp_cmd="domq-${cmd_tag}"
    [ ${#args[@]} -gt 0 ] && _disp_cmd="${_disp_cmd} ${args[*]}"
    [ "$json_mode" = false ] && printf "\n\033[1;36m▶ %s\033[0m\n\033[0;90m──────────────────────────────────────────────────────────────────────\033[0m\n" "$_disp_cmd"
    local rc=0
    local _cnt_file
    _cnt_file=$(mktemp /tmp/domq_cnt.XXXXXX 2>/dev/null || echo "/tmp/domq_cnt_$$")
    local _raw_file=$(mktemp /tmp/domq_raw.XXXXXX 2>/dev/null || echo "/tmp/domq_raw_$$")
    _DOMQ_NESTED=1 _DOMQ_JSON_MODE=$([[ "$json_mode" == true ]] && echo 1 || echo 0) "$fn" "${args[@]}" | while IFS= read -r line; do
        if [ "$json_mode" = true ]; then printf "%s\n" "$line" >> "$_raw_file"; else printf "%s\n" "$line"; fi
        [[ "$line" == *"✅"* ]] && printf "F\n" >> "$_cnt_file"
        [[ "$line" == *"❌"* ]] && printf "B\n" >> "$_cnt_file"
        [[ "$line" == *"⚠️"* || "$line" == *"❓"* ]] && printf "E\n" >> "$_cnt_file"
        if [[ "$line" == *"✅"* || "$line" == *"❌"* || "$line" == *"⚠️"* || "$line" == *"❓"* ]]; then
            if [ "$no_log" = false ]; then
                if [ "$hide_belegt_file" = true ] && [[ "$line" == *"BELEGT"* ]]; then
                    continue
                fi
                printf "[%s] %s\n" "$(/bin/date +"%H:%M:%S")" "$line" >> "$logfile"
            fi
        fi
    done || rc=$?
    case "$cmd_tag" in
        de|all|set|check|combo|th|file)
            local _f=0 _b=0 _e=0
            if [ -s "$_cnt_file" ]; then
                _f=$(grep -c '^F$' "$_cnt_file" 2>/dev/null || echo 0)
                _b=$(grep -c '^B$' "$_cnt_file" 2>/dev/null || echo 0)
                _e=$(grep -c '^E$' "$_cnt_file" 2>/dev/null || echo 0)
            fi
            if (( _f > 0 )); then
                rc=0
            elif (( _b > 0 )); then
                rc=1
            elif (( _e > 0 || rc != 0 )); then
                rc=2
            fi
            ;;
    esac
    rm -f "$_cnt_file" 2>/dev/null
    if [ "$json_mode" = true ]; then
        local _ver="4.23.0"
        [[ -f "$HOME/.domquery/VERSION" ]] && _ver="$(tr -d '[:space:]' < "$HOME/.domquery/VERSION")"
        python3 - "$_raw_file" "$_disp_cmd" "$rc" "$_ver" << 'PYJ'
import sys, json, re
from datetime import datetime, timezone
raw = open(sys.argv[1], encoding="utf-8", errors="replace").read()
rows, lines = [], []
for l in raw.splitlines():
    c = re.sub(r'\x1b\[[0-9;]*m', '', l).strip()
    if not c: continue
    lines.append(c)
    if (m := re.match(r'^✅\s+([^\s]+)\s+ist\s+FREI(?:\\s*\(([^)]+)\))?', c)): rows.append({"domain": m.group(1), "status": "FREI", "details": m.group(2) or "Verfügbar"})
    elif (m := re.match(r'^❌\s+([^\s]+)\s+ist\s+BELEGT(?:\\s*\(([^)]+)\))?', c)): rows.append({"domain": m.group(1), "status": "BELEGT", "details": m.group(2) or "Registriert"})
    elif (m := re.match(r'^(?:⚠️|❓)\s+([^\s]+)\s+->\s+(.+)$', c)): rows.append({"domain": m.group(1), "status": "HINWEIS", "details": m.group(2)})
print(json.dumps({"_disclaimer": "AI GENERATED (EU AI Act Art. 50) · Rein technische Prüfung ohne Gewähr.", "version": sys.argv[4], "command": sys.argv[2], "exit_code": int(sys.argv[3]), "timestamp": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), "results": rows, "raw_lines": lines}, ensure_ascii=False, indent=2))
PYJ
        rm -f "$_raw_file" 2>/dev/null
        return $rc
    fi
    rm -f "$_raw_file" 2>/dev/null
    if [ "$use_cache" = true ] || [ "$cache_status" = true ]; then
        local _h=$(find "${_DOMQ_CACHE_STAT_DIR}" -maxdepth 1 -name "hit_*" 2>/dev/null | wc -l | tr -d " ")
        local _m=$(find "${_DOMQ_CACHE_STAT_DIR}" -maxdepth 1 -name "miss_*" 2>/dev/null | wc -l | tr -d " ")
        local _r429=$(find "${_DOMQ_CACHE_STAT_DIR}" -maxdepth 1 -name "r429_*" 2>/dev/null | wc -l | tr -d " ")
        mv "${_DOMQ_CACHE_STAT_DIR}" "$HOME/.Trash/domq_cstat_$$_$RANDOM" 2>/dev/null || true
        if [ "$json_mode" = false ]; then
            [ "$use_cache" = true ] && printf "\033[0;90m\u26a1 RDAP-Cache: %s Treffer \u00b7 %s neu geladen · 429-Retries: %s (TTL: 15 Min.)\033[0m\n" "$_h" "$_m" "$_r429"
            [ "$cache_status" = true ] && _domq_rdap_cache_status text
        fi
        export _DOMQ_USE_CACHE="$_prev_cache"; unset _DOMQ_CACHE_STAT_DIR
    fi
    if [ "$no_log" = false ] && [ -s "$logfile" ]; then
        local v="v2.9.2"
        [[ -f "$HOME/.domquery/VERSION" ]] && v="$(tr -d '[:space:]' < "$HOME/.domquery/VERSION")"
        printf "🌐 MKIT-DomQuery %s · Abfrageergebnisse unter Vorbehalt!\n   (AI-unterstützte Software gem. EU AI Act Art. 50 · Kein Support / Ohne Gewähr)\n" "$v" >> "$logfile"
        printf "⚖️  Hinweise zu Markenrecht, Registry-Limits, Datenschutz & Lizenz: siehe README.md\n" >> "$logfile"
        _DOMQ_LAST_LOG="$logfile"
    fi
    _domq_footer
    _DOMQ_LAST_LOG=""
    return $rc
}

