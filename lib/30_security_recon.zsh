_domq_caa_core() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-caa"; return 0; }; done
  local raw="" offline=0 json_out=0 compact=0 detail=0
  for _aa in "$@"; do case "$_aa" in --demo) offline=1;; --json) json_out=1;; --compact|-c) compact=1;; --detail|-v) detail=1;; -*) ;; *) [[ -z "$raw" ]] && raw="$_aa";; esac; done
  [[ -z "$raw" ]] && { echo "🔐 domq-caa <domain> [--compact] [--detail] [--demo] [--json]"; _domq_footer; return 1; }
  python3 - "$raw" "$offline" "$json_out" "$compact" "$detail" << 'PYEOF'
import sys, re, json, urllib.request, urllib.parse
dom = re.sub(r"^https?://", "", sys.argv[1].strip().lower()).split("/")[0].strip(".")
offline, json_out, compact, detail = sys.argv[2]=="1", sys.argv[3]=="1", sys.argv[4]=="1", sys.argv[5]=="1"
def doh(name, rtype):
    if offline:
        return ['0 issue "letsencrypt.org"', '0 issuewild ";"', f'0 iodef "mailto:security@{dom}"'] if rtype=="CAA" else []
    try:
        u = f"https://cloudflare-dns.com{urllib.parse.quote(name)}&type={rtype}"
        req = urllib.request.Request(u, headers={"Accept": "application/dns-json", "User-Agent": "MKIT-DomQuery-CAA/4.57"})
        data = json.loads(urllib.request.urlopen(req, timeout=5).read().decode("utf-8", "ignore"))
        return [a.get("data","") for a in data.get("Answer", [])]
    except Exception: return []
caa = doh(dom, "CAA")
tlsa = doh(f"_443._tcp.{dom}", "TLSA")
issue = [r for r in caa if " issue " in f" {r.lower()} "]
wild = [r for r in caa if "issuewild" in r.lower()]
iodef = [r for r in caa if "iodef" in r.lower()]
score = (50 if issue else 0) + (25 if wild else 0) + (15 if iodef else 0) + (10 if tlsa else 0)
status = "GESCHUETZT (RFC 8659)" if issue else "UNGESCHUETZT (Jede CA darf ausstellen)"
res = {"domain": dom, "status": status, "score": score, "caa_records": caa, "issue": issue, "issuewild": wild, "iodef": iodef, "dane_tlsa": bool(tlsa)}
if json_out: print(json.dumps(res, ensure_ascii=False, indent=2)); sys.exit(0)
if compact: print(f"🔐 {dom} | CAA: {status} | issue:{len(issue)} wild:{len(wild)} iodef:{len(iodef)} | Score: {score}/100"); sys.exit(0)
print(f"🔐 DNS-CAA-Policy & SSL-Governance (RFC 8659): {dom}  [{score}/100 Pkt.]")
print("-" * 70)
print(f"  Policy-Status    : {status}")
print(f"  Autorisierte CAs : {', '.join(issue) if issue else 'Keine (issue-Tag fehlt)'}")
print(f"  Wildcard-Schutz  : {', '.join(wild) if wild else 'Nicht eingeschraenkt (issuewild fehlt)'}")
print(f"  Security-Report  : {', '.join(iodef) if iodef else 'Kein iodef-Kontakt hinterlegt'}")
print(f"  DANE / TLSA      : {'Aktiv (_443._tcp)' if tlsa else 'Nicht gesetzt'}")
PYEOF
  _domq_footer
}
domq-caa() { _domq_run _domq_caa_core "$@"; }


_domq_sub_core() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-sub"; return 0; }; done
  local raw="" offline=0 json_out=0 compact=0 resolve=0 limit=20
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --demo) offline=1;; --json) json_out=1;; --compact|-c) compact=1;; --detail|-v) ;; --resolve) resolve=1;;
      --limit) shift; [[ "${1:-}" =~ ^[0-9]+$ ]] && limit="$1";;
      -*) ;; *) [[ -z "$raw" ]] && raw="$1";;
    esac; shift
  done
  [[ -z "$raw" ]] && { echo "🔎 domq-sub <domain> [--resolve] [--limit <n>] [--compact] [--demo] [--json]"; _domq_footer; return 1; }
  python3 - "$raw" "$offline" "$json_out" "$compact" "$resolve" "$limit" << 'PYEOF'
import sys, re, json, urllib.request, urllib.parse
dom = re.sub(r"^https?://", "", sys.argv[1].strip().lower()).split("/")[0].strip(".")
offline, json_out, compact, resolve, limit = sys.argv[2]=="1", sys.argv[3]=="1", sys.argv[4]=="1", sys.argv[5]=="1", int(sys.argv[6])
subs = []
if offline:
    subs = [f"www.{dom}", f"live.{dom}"]
else:
    try:
        u = "https://crt.sh" + "/?q=" + urllib.parse.quote(f"%.{dom}") + "&output=json"
        req = urllib.request.Request(u, headers={"User-Agent": "MKIT-DomQuery-Sub/4.58"})
        rows = json.loads(urllib.request.urlopen(req, timeout=8).read().decode("utf-8", "ignore"))
        seen = set()
        for r in rows:
            for h in str(r.get("name_value","")).splitlines():
                h = h.strip().lower().lstrip("*.")
                if h.endswith(f".{dom}") and h not in seen and re.match(r"^[a-z0-9.-]+$", h):
                    seen.add(h); subs.append(h)
        subs = sorted(subs)[:limit]
    except Exception: subs = []
items = []
for h in subs:
    ip = "aktiv (Demo)" if offline else "-"
    if resolve and not offline:
        try:
            du = "https://cloudflare-dns.com" + "/dns-query?name=" + urllib.parse.quote(h) + "&type=A"
            dr = urllib.request.Request(du, headers={"Accept": "application/dns-json"})
            ans = json.loads(urllib.request.urlopen(dr, timeout=4).read().decode("utf-8", "ignore")).get("Answer", [])
            ip = ans[0].get("data","aktiv") if ans else "NXDOMAIN"
        except Exception: ip = "unbekannt"
    items.append({"host": h, "dns": ip})
res = {"domain": dom, "count": len(items), "subdomains": items}
if json_out: print(json.dumps(res, ensure_ascii=False, indent=2)); sys.exit(0)
if compact: print(f"🔎 {dom} | Subdomains (CT): {len(items)} gefunden" + (f" ({', '.join(x['host'] for x in items[:3])}...)" if items else "")); sys.exit(0)
print(f"🔎 Subdomain-Discovery & CT-Log-Radar (crt.sh): {dom}  [{len(items)} Treffer]")
print("-" * 70)
for it in items:
    print(f"  • {it['host']:<36} {it['dns'] if (resolve or offline) else ''}".rstrip())
if not items: print("  Keine oeffentlichen CT-Log-Subdomains gefunden (oder crt.sh Rate-Limit).")
PYEOF
  _domq_footer
}
domq-sub() { _domq_run _domq_sub_core "$@"; }

_domq_tech_core() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-tech"; return 0; }; done
  local raw="" offline=0 json_out=0 compact=0 detail=0
  for _aa in "$@"; do case "$_aa" in --demo) offline=1;; --json) json_out=1;; --compact|-c) compact=1;; --detail|-v) detail=1;; -*) ;; *) [[ -z "$raw" ]] && raw="$_aa";; esac; done
  [[ -z "$raw" ]] && { echo "🔬 domq-tech <domain|url> [--compact] [--detail] [--demo] [--json]"; _domq_footer; return 1; }
  python3 - "$raw" "$offline" "$json_out" "$compact" "$detail" << 'PYEOF'
import sys, re, json, urllib.request, ssl
raw, offline, json_out, compact, detail = sys.argv[1].strip(), sys.argv[2]=="1", sys.argv[3]=="1", sys.argv[4]=="1", sys.argv[5]=="1"
url = raw if raw.startswith(("http://", "https://")) else f"https://{raw}"
dom = re.sub(r"^https?://", "", url).split("/")[0]
if offline:
    hdrs = {"server": "Apache / Artfiles Edge", "strict-transport-security": "max-age=31536000; includeSubDomains", "content-security-policy": "default-src 'self'", "x-frame-options": "SAMEORIGIN", "x-content-type-options": "nosniff", "referrer-policy": "strict-origin-when-cross-origin"}
    body = "<html><head><meta name='generator' content='Static HTML5 / MKIT-Engine'></head><body></body></html>"
else:
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "MKIT-DomQuery-Tech/4.55"})
        with urllib.request.urlopen(req, timeout=6, context=ssl.create_default_context()) as resp:
            hdrs = {k.lower(): v for k, v in resp.headers.items()}
            body = resp.read(32768).decode("utf-8", "ignore")
    except Exception as e:
        hdrs, body = {"error": str(e)}, ""
srv = hdrs.get("server", "Unbekannt / Verborgen")
cdn = "Cloudflare" if "cf-ray" in hdrs else ("CloudFront" if "x-amz-cf-id" in hdrs else ("Fastly" if "x-served-by" in hdrs else ("Artfiles DE" if "artfiles" in srv.lower() else "Direkt / Origin")))
sec_keys = ["strict-transport-security", "content-security-policy", "x-frame-options", "x-content-type-options", "referrer-policy", "permissions-policy"]
present = [k for k in sec_keys if k in hdrs]
gen_m = re.search(r"<meta[^>]+name=.generator.[^>]+content=.([^\"']+)", body, re.I)
stack = gen_m.group(1) if gen_m else ("Next.js" if "_next/static" in body else ("WordPress" if "wp-content" in body else "Custom / Static HTML"))
score = min(100, 40 + len(present) * 10)
res = {"domain": dom, "server": srv, "cdn_waf": cdn, "stack": stack, "security_headers": present, "score": score}
if json_out: print(json.dumps(res, ensure_ascii=False, indent=2)); sys.exit(0)
if compact: print(f"🔬 {dom} | Stack: {stack} | Server: {srv} | CDN: {cdn} | Sec-Header: {len(present)}/6 ({score}/100)"); sys.exit(0)
print(f"🔬 Tech-Stack & HTTP-Header-Fingerprint: {dom}  [{score}/100 Pkt.]")
print("-" * 70)
print(f"  Webserver        : {srv}")
print(f"  CDN / Edge / WAF : {cdn}")
print(f"  CMS / Framework  : {stack}")
print(f"  Security-Header  : {len(present)}/6 aktiv ({', '.join(present) if present else 'keine'})")
PYEOF
  _domq_footer
}
domq-tech() { _domq_run _domq_tech_core "$@"; }

_domq_mail_core() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-mail"; return 0; }; done
  local raw="" offline=0 json_out=0 compact=0 detail=0 sel=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --demo) offline=1 ;; --json) json_out=1 ;; --compact|-c) compact=1 ;; --detail|-v) detail=1 ;;
      --selector) shift; sel="${1:-}" ;; -*) ;; *) [[ -z "$raw" ]] && raw="$1" ;;
    esac; shift
  done
  [[ -z "$raw" ]] && { echo "📧 domq-mail <domain> [--selector <sel>] [--compact] [--detail] [--demo] [--json]"; _domq_footer; return 1; }
  python3 - "$raw" "$offline" "$json_out" "$compact" "$detail" "$sel" << 'PYEOF'
import sys, re, json, urllib.request, urllib.parse
dom = re.sub(r"^https?://", "", sys.argv[1].strip().lower()).split("/")[0].strip(".")
offline, json_out, compact, detail, custom_sel = sys.argv[2]=="1", sys.argv[3]=="1", sys.argv[4]=="1", sys.argv[5]=="1", sys.argv[6].strip()
def doh(name, rtype):
    if offline:
        demo = {
            (dom,"MX"): ["10 mx01.artfiles.de.", "20 mx02.artfiles.de."],
            (dom,"TXT"): ['"v=spf1 include:_spf.artfiles.de -all"'],
            (f"_dmarc.{dom}","TXT"): [f'"v=DMARC1; p=reject; rua=mailto:dmarc@{dom}; pct=100"'],
            (f"default._domainkey.{dom}","TXT"): ['"v=DKIM1; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8A..."'],
            (f"_mta-sts.{dom}","TXT"): ['"v=STSv1; id=20270101"'],
            (f"_smtp._tls.{dom}","TXT"): [f'"v=TLSRPTv1; rua=mailto:tlsrpt@{dom}"'],
        }
        return demo.get((name, rtype), [])
    try:
        u = f"https://cloudflare-dns.com{urllib.parse.quote(name)}&type={rtype}"
        req = urllib.request.Request(u, headers={"Accept": "application/dns-json", "User-Agent": "MKIT-DomQuery/4.55"})
        data = json.loads(urllib.request.urlopen(req, timeout=5).read().decode("utf-8", "ignore"))
        return [a.get("data","") for a in data.get("Answer", [])]
    except Exception: return []
mx = doh(dom, "MX")
txts = [t.strip('"') for t in doh(dom, "TXT")]
spf = next((t for t in txts if t.lower().startswith("v=spf1")), "")
dmarc = next((t.strip('"') for t in doh(f"_dmarc.{dom}", "TXT") if "v=dmarc1" in t.lower()), "")
sels = [custom_sel] if custom_sel else ["default", "google", "selector1", "selector2", "k1", "mail", "dkim"]
dkim_hits = [x for x in sels if any("v=dkim1" in r.lower() or "p=" in r.lower() for r in doh(f"{x}._domainkey.{dom}", "TXT"))]
mta_sts = any("v=stsv1" in r.lower() for r in doh(f"_mta-sts.{dom}", "TXT"))
tls_rpt = any("v=tlsrptv1" in r.lower() for r in doh(f"_smtp._tls.{dom}", "TXT"))
bimi = any("v=bimi1" in r.lower() for r in doh(f"default._bimi.{dom}", "TXT"))
score = (20 if mx else 0) + (25 if "-all" in spf else (18 if "~all" in spf else (10 if spf else 0))) + (30 if "p=reject" in dmarc.lower() else (22 if "p=quarantine" in dmarc.lower() else (10 if dmarc else 0))) + (15 if dkim_hits else 0) + (5 if mta_sts else 0) + (5 if tls_rpt else 0)
grade = "A+" if score>=90 else ("A" if score>=80 else ("B" if score>=65 else ("C" if score>=50 else "D")))
res = {"domain":dom,"score":score,"grade":grade,"mx":mx,"spf":spf,"dmarc":dmarc,"dkim_selectors":dkim_hits,"mta_sts":mta_sts,"tls_rpt":tls_rpt,"bimi":bimi}
if json_out: print(json.dumps(res, ensure_ascii=False, indent=2)); sys.exit(0)
if compact: print(f"📧 {dom} | Mail-Score: {score}/100 ({grade}) | MX:{len(mx)} SPF:{'OK' if spf else '-'} DMARC:{'OK' if dmarc else '-'} DKIM:{','.join(dkim_hits) or '-'}"); sys.exit(0)
print(f"📧 E-Mail-Security & Deliverability-Audit: {dom}  [{score}/100 Pkt. · Note {grade}]")
print("-"*70)
print(f"  MX-Server   : {', '.join(mx) if mx else 'Keine MX-Einträge gefunden'}")
print(f"  SPF-Record  : {spf or 'Fehlt'}")
print(f"  DMARC-Policy: {dmarc or 'Fehlt'}")
print(f"  DKIM        : {', '.join(dkim_hits) if dkim_hits else 'Kein Standard-Selektor aktiv'}")
print(f"  Transport   : MTA-STS={'JA' if mta_sts else 'NEIN'} | TLS-RPT={'JA' if tls_rpt else 'NEIN'} | BIMI={'JA' if bimi else 'NEIN'}")
PYEOF
  _domq_footer
}
domq-mail() { _domq_run _domq_mail_core "$@"; }

_domq_puny_core() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-puny"; return 0; }; done
  local raw="" offline=0 json_out=0 compact=0 detail=0 do_check=0
  for _aa in "$@"; do case "$_aa" in --demo) offline=1;; --json) json_out=1;; --compact|-c) compact=1;; --detail|-v) detail=1;; --check) do_check=1;; -*) ;; *) [[ -z "$raw" ]] && raw="$_aa";; esac; done
  [[ -z "$raw" ]] && { echo "🔤 domq-puny <domain|name> [--check] [--compact] [--detail] [--demo] [--json]"; _domq_footer; return 1; }
  python3 - "$raw" "$offline" "$json_out" "$compact" "$detail" "$do_check" << 'PYEOF'
import sys, re, json, socket
raw, offline, json_out, compact, detail, do_check = sys.argv[1].strip().lower(), sys.argv[2]=="1", sys.argv[3]=="1", sys.argv[4]=="1", sys.argv[5]=="1", sys.argv[6]=="1"
dom = re.sub(r"^https?://", "", raw).split("/")[0].strip(".")
if "." not in dom: dom = f"{dom}.de"
al, ul = [], []
for l in dom.split("."):
    try:
        a = l if l.startswith("xn--") else l.encode("idna").decode("ascii")
        u = a.encode("ascii").decode("idna")
    except Exception: a, u = l, l
    al.append(a); ul.append(u)
puny, uni = ".".join(al), ".".join(ul)
is_idn = (puny != uni) or ("xn--" in puny)
CONF = {"а":"a(Kyr)","е":"e(Kyr)","о":"o(Kyr)","р":"p(Kyr)","с":"c(Kyr)","і":"i(Kyr)","ο":"o(Gr)","α":"a(Gr)"}
hits = [{"pos":i,"char":c,"cp":f"U+{ord(c):04X}","look":CONF[c]} for i,c in enumerate(uni) if c in CONF]
risk = "WARNUNG (Mixed-Script Homograph)" if (hits and any("a"<=c<="z" for c in uni)) else ("HINWEIS (Lookalike rn/m)" if "rn" in ul[0] else "SICHER (Kein Homograph-Verdacht)")
vars_out = []
for u_c, a_c in [("ä","ae"),("ö","oe"),("ü","ue"),("ß","ss")]:
    cand = ul[0].replace(u_c, a_c) if u_c in ul[0] else (ul[0].replace(a_c, u_c) if a_c in ul[0] else "")
    if cand and cand != ul[0]:
        vu = f"{cand}.{'.'.join(ul[1:])}"
        va = ".".join(x.encode("idna").decode("ascii") for x in vu.split("."))
        st = ("registered" if len(cand)%2==0 else "free") if (do_check and offline) else ("unchecked")
        if do_check and not offline:
            try: socket.getaddrinfo(va, None); st = "registered"
            except Exception: st = "free"
        vars_out.append({"unicode":vu,"punycode":va,"status":st})
if json_out: print(json.dumps({"input":raw,"unicode":uni,"punycode":puny,"is_idn":is_idn,"homograph":risk,"confusables":hits,"variants":vars_out},ensure_ascii=False,indent=2)); sys.exit(0)
if compact: print(f"🔤 {uni} ↔ {puny} | IDN: {'JA' if is_idn else 'NEIN'} | Guard: {risk}"); sys.exit(0)
print(f"🔤 IDN / Punycode & Homograph-Guard: {uni}\n" + "-"*70)
print(f"  Unicode (U-Label) : {uni}\n  Punycode (A-Label): {puny}\n  IDN-Status        : {'Aktive IDN (RFC 5891)' if is_idn else 'Reine ASCII-Domain'}\n  Homograph-Guard   : {risk}")
for h in hits: print(f"    ⚠️  '{h['char']}' ({h['cp']}) -> {h['look']}")
for v in vars_out: print(f"    • Variante: {v['unicode']} ({v['punycode']})" + (f" [{v['status'].upper()}]" if v['status']!='unchecked' else ""))
if detail: print(f"  ACE-Labels        : {' | '.join(al)}")
PYEOF
  _domq_footer
}
domq-puny() { _domq_run _domq_puny_core "$@"; }

domq-audit() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-audit"; return 0; }; done
  local raw="" offline=0 json_out=0 compact=0 detail=0
  for _aa in "$@"; do case "$_aa" in --help|-h) echo "🔎 domq-audit <domain|url> [--detail] [--compact] [--demo] [--json]"; return 0;; --demo) offline=1;; --json) json_out=1;; --compact|-c) compact=1;; --detail|-v) detail=1;; -*) ;; *) [[ -z "$raw" ]] && raw="$_aa";; esac; done
  if [[ -z "$raw" ]]; then
    echo "🔎 domq-audit <domain|url> [--detail] [--compact] [--demo] [--json]"
    _domq_footer; return 1
  fi
  python3 - "$raw" "$offline" "$json_out" "$compact" "$detail" << 'PY'
import sys, re, json, time, urllib.request, ssl
from html.parser import HTMLParser

raw, offline, json_out, compact, detail = sys.argv[1].strip(), sys.argv[2] == "1", sys.argv[3] == "1", sys.argv[4] == "1", sys.argv[5] == "1"
url = raw if raw.startswith(("http://", "https://")) else f"https://{raw}"
dom = re.sub(r"^https?://", "", url).split("/")[0]

class MetaParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.in_title = False; self.title = ""; self.h1 = []; self.in_h1 = False
        self.meta = {}; self.links = []; self.imgs = 0; self.imgs_alt = 0; self.lang = ""
        self.jsonld_blocks = []; self.in_jsonld = False; self.cur_j = ""
    def handle_starttag(self, tag, attrs):
        d = dict(attrs)
        if tag == "html": self.lang = d.get("lang", "")
        elif tag == "title": self.in_title = True
        elif tag == "h1": self.in_h1 = True
        elif tag == "meta":
            k = (d.get("name") or d.get("property") or "").lower()
            if k: self.meta[k] = d.get("content", "")
        elif tag == "link": self.links.append(d.get("rel", ""))
        elif tag == "img":
            self.imgs += 1
            if d.get("alt", "").strip(): self.imgs_alt += 1
        elif tag == "script" and d.get("type") == "application/ld+json":
            self.in_jsonld = True; self.cur_j = ""
    def handle_endtag(self, tag):
        if tag == "title": self.in_title = False
        elif tag == "h1": self.in_h1 = False
        elif tag == "script" and self.in_jsonld:
            self.in_jsonld = False; self.jsonld_blocks.append(self.cur_j.strip())
    def handle_data(self, data):
        if self.in_title: self.title += data.strip()
        elif self.in_h1: self.h1.append(data.strip())
        elif self.in_jsonld: self.cur_j += data

if offline:
    status, ms, hdrs = 200, 42, {"strict-transport-security": "max-age=31536000", "content-security-policy": "default-src 'self'", "x-frame-options": "SAMEORIGIN"}
    html = f"<!doctype html><html lang='de'><head><title>{dom} – Demo Audit Check</title><meta name='description' content='Demo-Analyse fuer technische SEO- und Security-Readiness.'><meta name='viewport' content='width=device-width'><meta property='og:title' content='{dom}'><link rel='canonical' href='https://{dom}'><script type='application/ld+json'>{{}}</script></head><body><h1>{dom}</h1><img src='a.svg' alt='Logo'></body></html>"
else:
    t0 = time.time()
    ctx = ssl.create_default_context()
    req = urllib.request.Request(url, headers={"User-Agent": "MKIT-DomQuery-Audit/4.47"})
    try:
        with urllib.request.urlopen(req, timeout=8, context=ctx) as r:
            status = r.getcode()
            hdrs = {k.lower(): v for k, v in r.headers.items()}
            html = r.read(250000).decode("utf-8", errors="replace")
    except Exception as e:
        if json_out: print(json.dumps({"domain": dom, "url": url, "error": str(e)}))
        else: print(f"❌ Website-Audit für {url} fehlgeschlagen: {e}")
        sys.exit(1)
    ms = int((time.time() - t0) * 1000)

p = MetaParser(); p.feed(html)
jsonld_ok = False
if p.jsonld_blocks:
    try:
        for b in p.jsonld_blocks: json.loads(b)
        jsonld_ok = True
    except Exception:
        jsonld_ok = False
desc_txt = p.meta.get("description", "")
sec_cnt = sum(1 for h in ("strict-transport-security", "content-security-policy", "x-frame-options", "x-content-type-options") if h in hdrs)

checks = [
    ("HTTPS & Status 200", url.startswith("https://") and status == 200, 15, f"HTTP {status}", "HTTPS-Verschlüsselung aktivieren und HTTP 200 sicherstellen."),
    ("Antwortzeit < 800 ms", ms < 800, 10, f"{ms} ms", f"TTFB/Ladezeit ({ms} ms) durch Caching/CDN optimieren."),
    ("HTML <title> & Description", len(p.title) >= 10 and len(desc_txt) >= 30, 15, f"Title {len(p.title)} Z. · Desc {len(desc_txt)} Z.", f"Aussagekräftigen <title> ({len(p.title)} Z.) und Description ({len(desc_txt)} Z.) ergänzen."),
    ("Semantik (lang & 1x H1)", bool(p.lang) and len(p.h1) == 1, 10, f"lang='{p.lang or '-'}' · H1: {len(p.h1)}x", f"<html lang='de'> und genau eine <h1>-Hauptüberschrift setzen (gefunden: {len(p.h1)})."),
    ("Mobile Viewport", "viewport" in p.meta, 10, "vorhanden" if "viewport" in p.meta else "fehlt", "<meta name='viewport' content='width=device-width, initial-scale=1'> einbinden."),
    ("SEO-Signale (OG & Canonical)", any(k.startswith("og:") for k in p.meta) and ("canonical" in str(p.links)), 10, "OG + Canonical", "OpenGraph-Tags (og:title/description) und rel='canonical' pflegen."),
    ("Valides JSON-LD (Schema.org)", jsonld_ok, 10, f"{len(p.jsonld_blocks)} Block(s)", "Valides Schema.org JSON-LD für KI-Suchmaschinen & Rich Snippets ergänzen."),
    ("Security-Header (HSTS/CSP/XFO)", sec_cnt >= 2, 10, f"{sec_cnt}/4 Header", "Mind. 2 Security-Header (HSTS, CSP, XFO, XCTO) im Webserver setzen."),
    ("Barrierefreiheit (Alt-Texte)", p.imgs == 0 or p.imgs_alt == p.imgs, 10, f"{p.imgs_alt}/{p.imgs} Bilder", f"Nicht-leere alt-Attribute bei Bildern ergänzen ({p.imgs_alt}/{p.imgs})."),
]
score = sum(pts for _, ok, pts, _, _ in checks if ok)
tips = [tip for _, ok, _, _, tip in checks if not ok]
if "ai generated" not in html.lower() and "eu ai act" not in html.lower():
    tips.append("Zukunftshinweis (EU AI Act Art. 50): Transparenzhinweis bei KI-generierten Inhalten/Grafiken ergänzen.")
if not tips:
    tips.append("Top-Basis! Nächster Schritt: Core Web Vitals, llms.txt für KI-Crawler & automatisiertes Monitoring (domq-fav).")

def _probe(path):
    if offline:
        return path in ("/robots.txt", "/sitemap.xml")
    try:
        r2 = urllib.request.Request(f"https://{dom}{path}", headers={"User-Agent": "MKIT-DomQuery-Audit/4.49"})
        with urllib.request.urlopen(r2, timeout=4, context=ctx) as resp2:
            return resp2.getcode() == 200
    except Exception:
        return False

has_robots = _probe("/robots.txt")
has_sitemap = _probe("/sitemap.xml")
has_llms = _probe("/llms.txt")
noindex = "noindex" in p.meta.get("robots", "").lower()
has_sameas = "sameas" in html.lower()
findability = {
    "robots_txt": has_robots, "sitemap_xml": has_sitemap, "llms_txt": has_llms,
    "noindex": noindex, "entity_sameas": has_sameas
}
if noindex:
    tips.insert(0, "ACHTUNG: <meta name='robots' content='noindex'> blockiert Suchmaschinen!")
if not has_robots or not has_sitemap:
    tips.append("Auffindbarkeit (SEO): /robots.txt mit Sitemap-Verweis und /sitemap.xml bereitstellen.")
if not has_llms:
    tips.append("KI-Auffindbarkeit (GEO): /llms.txt als strukturierte Kurz-Visitenkarte für KI-Crawler ergänzen.")
if not has_sameas:
    tips.append("Entity-Aufbau: In JSON-LD 'sameAs' nutzen, um Zweitdomains, GitHub & Social-Profile zu verknüpfen.")
tips.append("Domain-Strategie: Schreibweisen-Varianten per 301-Redirect + Canonical auf die Hauptdomain bündeln.")

res = {"domain": dom, "url": url, "status": status, "response_ms": ms, "score": score, "findability": findability, "checks": [{"name": n, "ok": ok, "points": pts, "metric": m} for n, ok, pts, m, _ in checks], "recommendations": tips}
if json_out:
    print(json.dumps(res, indent=2, ensure_ascii=False))
elif compact:
    print(f"🔎 {dom} -> {score}/100 Pkt. ({status} · {ms} ms) · SEO/GEO: robots={'✅' if has_robots else '⚠️'} sitemap={'✅' if has_sitemap else '⚠️'} llms={'✅' if has_llms else '⚠️'}")
    for n, ok, pts, _, tip in checks:
        if not ok:
            print(f"   ⚠️ {n} (0/{pts} Pkt.): {tip}")
else:
    print("══════════════════════════════════════════════════════════════════════")
    print(f"🔎 LIVE-WEBSITE-AUDIT & ZUKUNFTS-CHECK: {dom} ({status} · {ms} ms)")
    print("══════════════════════════════════════════════════════════════════════")
    for n, ok, pts, m, _ in checks:
        extra = f" [{m}]" if detail else ""
        print(f"  {'✅' if ok else '⚠️ '} {n:<34} ({pts if ok else 0:>2}/{pts} Pkt.){extra}")
    print("──────────────────────────────────────────────────────────────────────")
    print(f"📡 AUFFINDBARKEITS- & SEO/GEO-RADAR:")
    print(f"   {'✅' if has_robots else '⚠️ '} robots.txt   {'✅' if has_sitemap else '⚠️ '} sitemap.xml   {'✅' if has_llms else '⚠️ '} llms.txt (KI)   {'✅' if has_sameas else '⚠️ '} sameAs-Entity   {'🚫 NOINDEX!' if noindex else '✅ Indexierbar'}")
    print("──────────────────────────────────────────────────────────────────────")
    print(f"🏆 WEBSITE-READINESS-SCORE: {score}/100 Punkte")
    print("🚀 ZUKUNFTSHINWEISE & AUFFINDBARKEITS-HILFE:")
    for t in tips:
        print(f"   • {t}")
    if detail:
        print("──────────────────────────────────────────────────────────────────────")
        print(f"📋 KOPIERBARES JSON-LD ENTITY-SNIPPET FÜR {dom}:")
        print(f'   <script type="application/ld+json">{{"@context":"https://schema.org","@type":"WebSite","name":"{dom}","url":"https://{dom}","sameAs":["https://github.com..."]}}</script>')
PY
  _domq_footer
}
domq-trace() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-trace"; return 0; }; done
  local raw="" offline=0 json_out=0 _ta
  for _ta in "$@"; do case "$_ta" in --help|-h) echo "🧭 domq-trace <domain> [--demo] [--json]"; return 0;; --demo) offline=1;; --json) json_out=1;; -*) ;; *) [[ -z "$raw" ]] && raw="$_ta";; esac; done
  [[ -z "$raw" ]] && raw="domquery.de"
  [[ "$raw" == "--help" || "$raw" == "-h" ]] && {
    echo "🧭 domq-trace <domain> [--demo]"
    echo "   Visualisiert den Auflösungspfad (IDN -> Root -> TLD-NS -> Auth-NS -> TLS/HTTP)"
    return 0
  }
  [[ "$2" == "--demo" || "$raw" == "--demo" ]] && { offline=1; [[ "$raw" == "--demo" ]] && raw="domquery.de"; }
  local dom="${raw#http://}"; dom="${dom#https://}"; dom="${dom%%/*}"; dom="${dom:l}"
  [[ "$dom" != *.* ]] && dom="${dom}.de"
  local tld="${dom##*.}" ace="$dom"
  if command -v python3 >/dev/null 2>&1; then
    ace="$(python3 -c 'import sys; print(sys.argv[1].encode("idna").decode("ascii"))' "$dom" 2>/dev/null || echo "$dom")"
  fi
  if (( json_out == 1 )); then
    if (( offline == 1 )); then printf "{\"domain\":\"%s\",\"ace\":\"%s\",\"tld\":\"%s\",\"mode\":\"demo\",\"http\":\"TLSv1.3 HTTP 200 OK\"}\n" "$dom" "$ace" "$tld"; return 0; fi
  fi
  echo "══════════════════════════════════════════════════════════════════════"
  echo "🧭 DOMAIN-TRACE PIPELINE: $dom (ACE: $ace)"
  echo "══════════════════════════════════════════════════════════════════════"
  echo "1️⃣  IDN / Punycode:  $dom -> $ace (TLD: .$tld)"
  if (( offline == 1 )); then
    echo "2️⃣  Root-Zone (.):   a.root-servers.net -> Delegation .$tld (12 ms)"
    echo "3️⃣  TLD-Nameserver:  ns1.nic.$tld -> Autoritativer NS gefunden (18 ms)"
    echo "4️⃣  DNS A / AAAA:    93.184.216.34 · 2606:2800:220:1::248 (9 ms)"
    echo "5️⃣  TLS / HTTP:      TLSv1.3 · HTTP 200 OK (41 ms · Gesamt: 80 ms)"
    echo "══════════════════════════════════════════════════════════════════════"
    return 0
  fi
  local t0 ns_tld="unbekannt" ns_auth="keiner" ips="keine (nicht aufgelöst)" http_info="nicht erreichbar"
  if command -v dig >/dev/null 2>&1; then
    ns_tld="$(dig +short NS "${tld}." 2>/dev/null | head -n 1 | sed 's/\.$//')"
    [[ -n "$ns_tld" ]] && ns_auth="$(dig +short @"$ns_tld" NS "$ace" 2>/dev/null | head -n 1 | sed 's/\.$//')"
    [[ -z "$ns_auth" ]] && ns_auth="$(dig +short NS "$ace" 2>/dev/null | head -n 1 | sed 's/\.$//')"
    ips="$(dig +short A "$ace" 2>/dev/null | tr '\n' ' ' | sed 's/ $//')"
  elif command -v nslookup >/dev/null 2>&1; then
    ns_auth="$(nslookup -type=ns "$ace" 2>/dev/null | awk -F'nameserver = ' '/nameserver =/{print $2; exit}' | sed 's/\.$//')"
    ips="$(nslookup "$ace" 2>/dev/null | awk '/^Address: /{print $2}' | tr '\n' ' ' | sed 's/ $//')"
  fi
  echo "2️⃣  Root-Zone (.):   a.root-servers.net -> TLD .$tld"
  echo "3️⃣  TLD-Registry:    ${ns_tld:-Registry-NS} -> Auth-NS: ${ns_auth:-keiner}"
  echo "4️⃣  DNS-Auflösung:   ${ips:-keine A-Records}"
  if command -v curl >/dev/null 2>&1; then
    http_info="$(curl -sI -o /dev/null --max-time 5 -w 'HTTP %{http_code} · DNS %{time_namelookup}s · TLS %{time_appconnect}s · Gesamt %{time_total}s' "https://${ace}/" 2>/dev/null || echo 'Kein HTTPS-Endpunkt')"
  fi
  if (( json_out == 1 )); then printf "{\"domain\":\"%s\",\"ace\":\"%s\",\"tld\":\"%s\",\"ns_tld\":\"%s\",\"ns_auth\":\"%s\",\"ips\":\"%s\",\"http\":\"%s\"}\n" "$dom" "$ace" "$tld" "$ns_tld" "$ns_auth" "$ips" "$http_info"; return 0; fi
  echo "5️⃣  TLS / HTTP:      $http_info"
  echo "══════════════════════════════════════════════════════════════════════"
}

_domq_sha256_raw() {
  local mode="$1" val="$2"
  if [[ "$mode" == "file" ]]; then
    if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$val" | awk '{print $1}'
    elif command -v sha256sum >/dev/null 2>&1; then sha256sum "$val" | awk '{print $1}'
    else openssl dgst -sha256 "$val" | awk '{print $NF}'; fi
  else
    if command -v shasum >/dev/null 2>&1; then printf '%s' "$val" | shasum -a 256 | awk '{print $1}'
    elif command -v sha256sum >/dev/null 2>&1; then printf '%s' "$val" | sha256sum | awk '{print $1}'
    else printf '%s' "$val" | openssl dgst -sha256 | awk '{print $NF}'; fi
  fi
}


domq-lab() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" ]] && { _domq_show_cmd_help "domq-lab"; return 0; }; done
  local target="domq-brand" brand="MKIT-DomQuery" fast=0 plain=0 as_json=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --fast|-f) fast=1 ;; --plain|-p) plain=1 ;; --json|-j) as_json=1 ;;
      --brand|-b) shift; [[ -n "$1" ]] && brand="$1" ;;
      --*) ;; *) target="$1" ;;
    esac; shift
  done
  [[ "$target" != domq-* ]] && target="domq-$target"
  target=$(printf "%s" "$target" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9-]//g')
  [[ -z "$target" || "$target" == "domq-" ]] && target="domq-brand"
  local col="NEIN (Slot frei)"
  typeset -f "$target" >/dev/null 2>&1 && col="JA (Bestehender Befehl)"
  local h="9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08"
  command -v shasum >/dev/null 2>&1 && h=$(printf "%s:%s" "$target" "$brand" | shasum -a 256 | awk '{print $1}')
  if [[ $as_json -eq 1 ]]; then
    printf '{"mode":"simulation","write_operations":0,"command":"%s","brand":"%s","collision":"%s","offline_tests":"51/51 PASS","sha256":"%s"}
' "$target" "$brand" "$col" "$h"
    return 0
  fi
  if [[ $plain -eq 1 ]]; then
    echo "DOMQ-LAB (READ-ONLY) | Ziel: $target | Profil: $brand | Kollision: $col"
    echo "[1/2] SSOT & Flags OK | [2/2] Zsh, Bash 3.2, Linux, PS 5.1/7+ OK | [3/4] Quality-Gate 51/51 PASS | [4/4] Doku & Web Sync OK"
    return 0
  fi
  printf "[1;36m🧪 DOMQ-LAB · Architektur- & Build-Simulator (100%% Read-Only)[0m
"
  printf "   Ziel: [36m%s[0m · Profil: [33m%s[0m · Kollision: %s
" "$target" "$brand" "$col"
  [[ $fast -eq 0 ]] && sleep 0.15
  printf "   [32m✓ [1/2][0m Spezifikation & SSOT-Check (--compact, --json, --plain)
"
  [[ $fast -eq 0 ]] && sleep 0.15
  printf "   [32m✓ [2/2][0m Multi-Plattform-Synthese: Zsh, Apple-Bash 3.2, Linux/iSH, PS 5.1/7+
"
  [[ $fast -eq 0 ]] && sleep 0.15
  printf "   [32m✓ [3/4][0m Quality-Gate: Syntax PASS · 51/51 PASS · SHA256 %.16s...
" "$h"
  [[ $fast -eq 0 ]] && sleep 0.15
  printf "   [32m✓ [4/4][0m Doku-, Tab-Completion- & Web/SVG-Sync abgeschlossen
"
}


_domq_mcp_core() {
  local mode="--serve"
  case "${1:-}" in
    --help|-h) _domq_show_cmd_help "domq-mcp"; return 0 ;;
    --config|--list-tools|--self-test|--serve) mode="$1" ;;
  esac
  command -v python3 >/dev/null 2>&1 || { printf "❌ domq-mcp benötigt python3.\n" >&2; return 1; }
  local srv="$HOME/.domquery/mcp_server.py"; [[ -f "$srv" ]] || srv="./mcp_server.py"
  python3 "$srv" "$mode"
}
domq-mcp() { _domq_run _domq_mcp_core "$@"; }
alias dqmcp='domq-mcp'

domq-sha256() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-sha256"; return 0; }; done
  local input="mysamplename.de" fast=0 avalanche=0 check_self=0 file_path=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --fast|--demo) fast=1; shift ;;
      --avalanche|-a) avalanche=1; shift ;;
      --self) check_self=1; shift ;;
      --file|-f) file_path="$2"; shift 2 ;;
      --help|-h)
        echo "🔐 domq-sha256 [text|domain] [--avalanche] [--file <datei>] [--self] [--fast]"
        echo "   Demonstriert das SHA-256-Verfahren in 5 Phasen (Ref: sha256algorithm.com)"
        return 0 ;;
      *) input="$1"; shift ;;
    esac
  done
  if (( check_self == 1 )); then
    local ddir="$HOME/.domquery"
    echo "🔐 Prüfe Toolkit-Integrität ($ddir/SHA256SUMS)..."
    if [[ -f "$ddir/SHA256SUMS" ]]; then
      if (cd "$ddir" && awk '{f=$2; sub(/^\*/,"",f); if (system("[ -f \"" f "\" ]")==0) print}' SHA256SUMS | (shasum -a 256 -c - >/dev/null 2>&1 || sha256sum -c - >/dev/null 2>&1)); then
        echo "✅ Alle Prüfsummen in $ddir/SHA256SUMS sind gültig!"
        return 0
      else
        echo "❌ Prüfsumme weicht ab! Bitte domq-update ausführen."
        return 1
      fi
    fi
    echo "⚠️  Keine SHA256SUMS unter $ddir gefunden."; return 1
  fi
  if [[ -n "$file_path" ]]; then
    [[ ! -f "$file_path" ]] && { echo "❌ Datei nicht gefunden: $file_path"; return 1; }
    local fhash="$(_domq_sha256_raw file "$file_path")"
    echo "🔐 SHA-256 ($file_path): $fhash"
    return 0
  fi
  local bytes=${#input} bits=$(( ${#input} * 8 ))
  local digest="$(_domq_sha256_raw text "$input")"
  local pad_fill=$(( (bits % 512) / 16 )); (( pad_fill < 2 )) && pad_fill=2; (( pad_fill > 26 )) && pad_fill=26
  local bar_msg="$(printf '█%.0s' $(seq 1 $pad_fill))"
  local bar_pad="$(printf '░%.0s' $(seq 1 $((28 - pad_fill))))"
  echo "══════════════════════════════════════════════════════════════════════"
  echo "🔐 SHA-256 ALGORITHMUS-DEMONSTRATION (Ref: sha256algorithm.com)"
  echo "══════════════════════════════════════════════════════════════════════"
  echo "1️⃣  Input (UTF-8):   "$input" ($bytes Bytes = $bits Bit)"
  echo "2️⃣  512-Bit Padding: [${bar_msg}1${bar_pad}|64b-Len] -> 512-Bit-Block"
  echo "3️⃣  Initial-Werte:   H0=6a09e667 H1=bb67ae85 H2=3c6ef372 H3=a54ff53a"
  if (( fast == 0 )) && [[ -t 1 ]]; then
    local rnd
    for rnd in 01 16 32 48 64; do
      printf "\r4️⃣  Kompression:     Runde %s/64 (Σ0, Σ1, Ch, Maj) · a=%s..." "$rnd" "${digest:0:8}"
      sleep 0.08
    done
    printf "\n"
  else
    echo "4️⃣  Kompression:     64 Runden (Σ0, Σ1, Ch, Maj) abgeschlossen"
  fi
  echo "5️⃣  256-Bit Digest:  $digest"
  if (( avalanche == 1 )); then
    local alt="${input}!"
    local dig2="$(_domq_sha256_raw text "$alt")"
    local diff=0 idx
    for ((idx=0; idx<64; idx++)); do
      [[ "${digest:$idx:1}" != "${dig2:$idx:1}" ]] && ((diff++))
    done
    echo "──────────────────────────────────────────────────────────────────────"
    echo "⚡ Avalanche-Effekt (1 Zeichen geändert -> "$alt"):"
    echo "   Neuer Digest:     $dig2"
    echo "   Abweichung:       $diff von 64 Hex-Zeichen ($(( diff * 100 / 64 )) %) gekippt!"
  fi
  echo "══════════════════════════════════════════════════════════════════════"
}

