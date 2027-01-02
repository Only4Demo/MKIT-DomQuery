domq-relax() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-relax"; return 0; }; done
  local mode="saver" max_sec=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --game|-g) mode="game"; shift ;;
      --blocks|-b) mode="blocks"; shift ;;
      --demo) max_sec=1; shift ;;
      --seconds|-s) max_sec="${2:-5}"; shift 2 ;;
      --help|-h)
        echo "🎮 domq-relax [--game] [--blocks] [--demo] [--seconds <n>]"
        echo "   Standard:  ANSI-Blockgrafik-Screensaver (▀▄█░▒▓) · Beenden mit 'q'"
        echo "   --game:    TLD-Catcher (←/→ oder a/d, entspanntes Tempo)"
        echo "   --blocks:  Domain-Stacker Block-Puzzle (←/→ bewegen, ↑/w drehen, ↓/s fallen)"
        return 0 ;;
      *) shift ;;
    esac
  done
  local _prev_trap="$(trap -p INT TERM)" _prev_stty="$(stty -g 2>/dev/null || true)"
  printf '\033[?25l'; [[ -t 0 ]] && stty -echo 2>/dev/null || true
  trap '[[ -n "$_prev_stty" ]] && stty "$_prev_stty" 2>/dev/null || true; printf "\033[?25h\033[0m\n"; eval "${_prev_trap:-trap - INT TERM}"; return 0' INT TERM
  local cols=${COLUMNS:-$(tput cols 2>/dev/null || echo 76)}
  (( cols > 84 )) && cols=84; (( cols < 44 )) && cols=44
  local w=$((cols - 4))
  local blocks=(" " "▁" "▂" "▃" "▄" "▅" "▆" "▇" "█")
  local tlds=(".de" ".ai" ".io" ".com" ".eu" ".dev" ".app" ".tech")
  local frame=0 start_ts=$SECONDS score=0 lives=3 ship=$((w / 2)) tick=0
  local tx=$(( (RANDOM % (w - 10)) + 2 )) ty=1 tkind=0 tlbl=".de FREI"
  local bw=12 bh=14 board=() r c
  for ((r=0; r<bh; r++)); do board+=("............"); done
  local shapes=("0000111100000000" "0110011000000000" "0100111000000000" "1000111000000000" "0010111000000000" "0110110000000000" "1100011000000000")
  local cur_s="${shapes[$(( (RANDOM % 7) + 1 ))]}" px=4 py=0
  [[ $max_sec -eq 0 ]] && printf '\033[2J'

  _b_ok() {
    local nx=$1 ny=$2 sh=$3 rr cc gx gy row
    for ((rr=0; rr<4; rr++)); do
      for ((cc=0; cc<4; cc++)); do
        [[ "${sh:$((rr*4+cc)):1}" != "1" ]] && continue
        gx=$((nx + cc)); gy=$((ny + rr))
        (( gx < 0 || gx >= bw || gy >= bh )) && return 1
        if (( gy >= 0 )); then
          row="${board[$((gy+1))]}"
          [[ "${row:$gx:1}" == "#" ]] && return 1
        fi
      done
    done
    return 0
  }

  _b_rot() {
    local sh=$1 out="" rr cc
    for ((cc=0; cc<4; cc++)); do
      for ((rr=3; rr>=0; rr--)); do
        out+="${sh:$((rr*4+cc)):1}"
      done
    done
    echo "$out"
  }

  while true; do
    ((frame++)); ((tick++))
    if [[ "$mode" == "saver" ]]; then
      local line="" i idx col_code
      for ((i=0; i<w; i++)); do
        idx=$(( ( (i * 3 + frame * 2) % 16 ) )); (( idx > 8 )) && idx=$((16 - idx))
        col_code=$(( 32 + ((i + frame) % 5) ))
        line+=$'\033[1;'"${col_code}m${blocks[$((idx+1))]}"
      done
      local badge="${tlds[$(( ((frame / 4) % ${#tlds[@]}) + 1 ))]}"
      local top_bar="$(printf '═%.0s' $(seq 1 $((w+2))))"
      local h_txt="MKIT-DomQuery Relax | ANSI-Pulse [Fokus: ${badge}] (q = Ende)"
      local f_txt="Blockgrafik Frame #${frame} | Zero-Runtime | EU AI Act Art. 50"
      [[ $max_sec -eq 0 ]] && printf '\033[H'
      printf '\033[1;36m╔%s╗\033[0m\n' "$top_bar"
      printf '\033[1;36m║\033[0m \033[1;37m%-*s\033[0m \033[1;36m║\033[0m\n' "$w" "$h_txt"
      printf '\033[1;36m║\033[0m %b\033[0m \033[1;36m║\033[0m\n' "$line"
      printf '\033[1;36m║\033[0m \033[0;90m%-*s\033[0m \033[1;36m║\033[0m\n' "$w" "$f_txt"
      printf '\033[1;36m╚%s╝\033[0m\n' "$top_bar"
    elif [[ "$mode" == "game" ]]; then
      if (( tick % 5 == 0 )); then
        ((ty++))
        if (( ty >= 9 )); then
          if (( tx >= ship - 5 && tx <= ship + 5 )); then
            if (( tkind == 0 )); then ((score+=10)); else ((lives--)); fi
          fi
          ty=1; tx=$(( (RANDOM % (w - 10)) + 2 )); tkind=$((RANDOM % 3))
          if (( tkind == 0 )); then tlbl="${tlds[$(( (RANDOM % ${#tlds[@]}) + 1 ))]} FREI"; else tlbl="BELEGT"; fi
        fi
      fi
      printf '\033[H\033[1;35m🎮 TLD-CATCHER\033[0m · Punkte: \033[1;32m%d\033[0m · Leben: \033[1;31m%d\033[0m · [←/→ oder a/d, q = Ende]   \n' "$score" "$lives"
      for ((r=1; r<=9; r++)); do
        if (( r == ty )); then
          local c_obj='\033[1;32m'; (( tkind != 0 )) && c_obj='\033[1;31m'
          printf '│%*s%b%s\033[0m%*s│\n' "$tx" "" "$c_obj" "$tlbl" "$((w - tx - ${#tlbl}))" ""
        elif (( r == 9 )); then
          printf '│%*s\033[1;36m▀███▀\033[0m%*s│\n' "$((ship-2))" "" "$((w - ship - 3))" ""
        else
          printf '│%*s│\n' "$w" ""
        fi
      done
      (( lives <= 0 )) && { printf '\n🏁 Game Over! Endstand: %d Punkte\n' "$score"; break; }
    else
      if (( tick % 6 == 0 )); then
        if _b_ok "$px" "$((py+1))" "$cur_s"; then
          ((py++))
        else
          for ((rr=0; rr<4; rr++)); do
            for ((cc=0; cc<4; cc++)); do
              [[ "${cur_s:$((rr*4+cc)):1}" != "1" ]] && continue
              local gy=$((py+rr)) gx=$((px+cc))
              if (( gy >= 0 && gy < bh )); then
                local row="${board[$((gy+1))]}"
                board[$((gy+1))]="${row:0:$gx}#${row:$((gx+1))}"
              fi
            done
          done
          local nb=()
          for ((r=1; r<=bh; r++)); do
            if [[ "${board[$r]}" == "############" ]]; then ((score+=100)); else nb+=("${board[$r]}"); fi
          done
          while (( ${#nb[@]} < bh )); do nb=("............" "${nb[@]}"); done
          board=("${nb[@]}")
          cur_s="${shapes[$(( (RANDOM % 7) + 1 ))]}"; px=4; py=0
          if ! _b_ok "$px" "$py" "$cur_s"; then printf '\n🏁 Stack voll! Endstand: %d Punkte\n' "$score"; break; fi
        fi
      fi
      printf '\033[H\033[1;36m[::] DOMAIN-STACKER BLOCK-PUZZLE\033[0m · Punkte: \033[1;32m%d\033[0m · [←/→/↑/↓ oder WASD, q = Ende]   \n' "$score"
      printf '╔════════════════════════╗\n'
      for ((r=0; r<bh; r++)); do
        local row="${board[$((r+1))]}" out_r="║"
        for ((c=0; c<bw; c++)); do
          local cell="${row:$c:1}" pr=$((r-py)) pc=$((c-px))
          if (( pr >= 0 && pr < 4 && pc >= 0 && pc < 4 )) && [[ "${cur_s:$((pr*4+pc)):1}" == "1" ]]; then
            out_r+=$'\033[1;33m██\033[0m'
          elif [[ "$cell" == "#" ]]; then
            out_r+=$'\033[1;36m██\033[0m'
          else
            out_r+=" ·"
          fi
        done
        printf '%b║\n' "$out_r"
      done
      printf '╚════════════════════════╝\n'
    fi
    if (( max_sec > 0 && (SECONDS - start_ts) >= max_sec )); then break; fi
    local key="" seq=""
    if [[ -n "$ZSH_VERSION" ]]; then
      read -r -k 1 -t 0.07 key 2>/dev/null || true
      if [[ "$key" == $'\e' ]]; then read -r -k 2 -t 0.02 seq 2>/dev/null || true; key+="$seq"; fi
    else
      read -r -n 1 -t 0.07 key 2>/dev/null || true
      if [[ "$key" == $'\e' ]]; then read -r -n 2 -t 0.02 seq 2>/dev/null || true; key+="$seq"; fi
    fi
    case "$key" in
      q|Q) break ;;
      a|A|$'\e[D')
        if [[ "$mode" == "game" ]]; then (( ship > 3 )) && ((ship-=4))
        elif [[ "$mode" == "blocks" ]] && _b_ok "$((px-1))" "$py" "$cur_s"; then ((px--)); fi ;;
      d|D|$'\e[C')
        if [[ "$mode" == "game" ]]; then (( ship < w - 5 )) && ((ship+=4))
        elif [[ "$mode" == "blocks" ]] && _b_ok "$((px+1))" "$py" "$cur_s"; then ((px++)); fi ;;
      w|W|$'\e[A')
        if [[ "$mode" == "blocks" ]]; then local rot="$(_b_rot "$cur_s")"; _b_ok "$px" "$py" "$rot" && cur_s="$rot"; fi ;;
      s|S|$'\e[B')
        if [[ "$mode" == "blocks" ]] && _b_ok "$px" "$((py+1))" "$cur_s"; then ((py++)); fi ;;
    esac
  done
  [[ -n "$_prev_stty" ]] && stty "$_prev_stty" 2>/dev/null || true
  printf '\033[?25h\033[0m\n'
  eval "${_prev_trap:-trap - INT TERM}"
}




_domq_price_core() {
    if [[ $# -eq 0 ]]; then
        echo "Verwendung: domq-price [--dach|--tech|--biz|--short|--short-modern|--eu-countries|--europe|--americas|--asia|--africa|--all] <tld|domain> [tld2 ...]"
        echo "Beispiel:   domq-price de com eu io ai"
        return 1
    fi
    local args=()
    for a in "$@"; do
        case "$(echo "$a" | tr '[:upper:]' '[:lower:]')" in
            --dach|-dach) args+=("de" "at" "ch" "li" "eu") ;;
            --tech|-tech) args+=("io" "ai" "dev" "app" "cloud" "tech" "digital") ;;
            --biz|-biz)     args+=("de" "com" "eu" "gmbh" "ag" "company" "group") ;;
            --short|-short) args+=("it" "sh" "me" "co" "tv" "cc" "gg" "to" "nl" "es" "fr" "pl" "se" "uk") ;;
            --all|-all)     args+=("de" "com" "net" "org" "info" "eu" "at" "ch" "li" "bayern" "io" "ai" "dev" "app" "cloud" "tech" "digital" "gmbh" "ag" "company" "group" "it" "sh" "me" "co" "tv" "cc" "gg" "to" "nl" "es" "fr" "pl" "se" "uk") ;;
            *)            args+=("$a") ;;
        esac
    done
    python3 - "${args[@]}" << 'PYEOF'
import sys

ref = {
    "de":      ("5,00 – 12,00 €",  "6,00 – 12,00 €",  "$6.50 / $6.50",   "DENIC (z.B. Hetzner, INWX, Netcup)"),
    "com":     ("10,00 – 15,00 €", "12,00 – 17,00 €", "$11.08 / $11.08", "Verisign (z.B. Cloudflare, Porkbun, INWX)"),
    "net":     ("11,00 – 16,00 €", "13,00 – 18,00 €", "$12.50 / $12.50", "Verisign (z.B. Cloudflare, Porkbun, INWX)"),
    "org":     ("10,00 – 15,00 €", "12,00 – 17,00 €", "$10.73 / $10.73", "PIR (z.B. Cloudflare, Porkbun, INWX)"),
    "info":    ("4,00 – 22,00 €",  "18,00 – 26,00 €", "$3.99 / $21.99",  "Identity Digital (Promo im 1. Jahr)"),
    "eu":      ("5,00 – 10,00 €",  "7,00 – 12,00 €",  "$7.50 / $7.50",   "EURid (z.B. Hetzner, INWX, Netcup)"),
    "at":      ("12,00 – 18,00 €", "14,00 – 20,00 €", "$14.50 / $14.50", "nic.at (z.B. Hetzner, INWX, World4You)"),
    "ch":      ("10,00 – 16,00 €", "11,00 – 17,00 €", "$11.90 / $11.90", "SWITCH (z.B. Infomaniak, Hostpoint, INWX)"),
    "li":      ("10,00 – 16,00 €", "11,00 – 17,00 €", "$11.90 / $11.90", "SWITCH (z.B. Infomaniak, INWX)"),
    "bayern":  ("25,00 – 39,00 €", "29,00 – 42,00 €", "$29.00 / $29.00", "Bayern Connect / Neustar (z.B. INWX)"),
    "io":      ("35,00 – 55,00 €", "45,00 – 65,00 €", "$39.00 / $49.00", "Identity Digital (z.B. Porkbun, Cloudflare)"),
    "ai":      ("65,00 – 95,00 €", "70,00 – 99,00 €", "$72.00 / $72.00", "Offshore/Identity Digital (meist 2J. Laufzeit)"),
    "dev":     ("12,00 – 18,00 €", "14,00 – 20,00 €", "$12.87 / $12.87", "Google Registry (HTTPS-Pflicht / HSTS)"),
    "app":     ("13,00 – 19,00 €", "15,00 – 21,00 €", "$14.00 / $14.00", "Google Registry (HTTPS-Pflicht / HSTS)"),
    "cloud":   ("10,00 – 24,00 €", "18,00 – 26,00 €", "$9.99 / $21.50",  "Aruba / CentralNic (Promo im 1. Jahr)"),
    "tech":    ("5,00 – 45,00 €",  "38,00 – 55,00 €", "$4.99 / $44.00",  "Radix / CentralNic (1.-Jahr-Rabatte)"),
    "digital": ("5,00 – 35,00 €",  "28,00 – 39,00 €", "$3.99 / $31.00",  "Identity Digital (Promo im 1. Jahr)"),
    "gmbh":    ("25,00 – 39,00 €", "29,00 – 42,00 €", "$28.50 / $28.50", "Identity Digital (für GmbHs)"),
    "ag":      ("65,00 – 89,00 €", "69,00 – 95,00 €", "$72.00 / $72.00", "NIC.ag / Identity Digital"),
    "company": ("10,00 – 24,00 €", "18,00 – 26,00 €", "$9.99 / $21.50",  "Identity Digital"),
    "group":   ("10,00 – 24,00 €", "18,00 – 26,00 €", "$9.99 / $21.50",  "Identity Digital"),
}

print("💶 TLD-Preisvergleich (DE/EU-Marktpreise & US-Registrar-Richtwerte):")
print("==============================================================================================")
print(f"{'TLD':<10} {'Reg. (1. Jahr)':<18} {'Verlängerung/J.':<18} {'USD-Ref (Reg/Ren)':<18} {'Registry / Hinweis'}")
print("----------------------------------------------------------------------------------------------")
seen = set()
for item in sys.argv[1:]:
    tld = item.lower().strip().lstrip(".")
    if "." in tld: tld = tld.split(".")[-1]
    if not tld or tld in seen: continue
    seen.add(tld)
    r_p, n_p, u_p, note = ref.get(tld, ("auf Anfrage", "auf Anfrage", "—", "ICANN / Registry-abhängig"))
    print(f".{tld:<9} {r_p:<18} {n_p:<18} {u_p:<18} {note}")
print("==============================================================================================")
print("⚠️  Hinweis: Alle Preisangaben sind unverbindliche Richtwerte unter Vorbehalt und ohne Gewähr. Preisänderungen möglich!")
PYEOF
}

_domq_dns_core() {
  local audit_mode=0 compact_mode=0
  for _da in "$@"; do [[ "$_da" == "--compact" || "$_da" == "-c" ]] && compact_mode=1; done
  if [[ $# -eq 0 ]]; then echo "Verwendung: domq-dns [--audit] [--compact] <domain1.tld> [domain2 ...]"; return 1; fi
  for d in "$@"; do
    [[ "$d" == -* ]] && continue
        local dom=$(echo "$d" | tr '[:upper:]' '[:lower:]' | sed -E 's|^https?://||; s|/.*$||' | xargs)
        local ace="$dom"
        if command -v idn2 >/dev/null 2>&1; then ace=$(idn2 "$dom" 2>/dev/null || echo "$dom"); fi
        (( compact_mode == 0 )) && echo "🌐 DNS & SSL-Check für $dom:"
        python3 - "$ace" "$dom" "$compact_mode" << 'PYEOF'
import sys, socket, ssl, subprocess
from datetime import datetime, timezone

host, disp_dom, compact = sys.argv[1], sys.argv[2], sys.argv[3] == "1"

def dig_q(rtype):
    try:
        out = subprocess.check_output(["dig", "+short", "+time=3", "+tries=1", host, rtype], stderr=subprocess.DEVNULL, text=True).strip()
        lines = [l.strip().rstrip('.') for l in out.splitlines() if l.strip()]
        return ", ".join(lines) if lines else "—"
    except Exception:
        return "—"

a_rec = dig_q("A")
aaaa_rec = dig_q("AAAA")
mx_rec = dig_q("MX")
ns_rec = dig_q("NS")

if a_rec == "—" and aaaa_rec == "—":
    try:
        ips = sorted({info[4][0] for info in socket.getaddrinfo(host, None)})
        v4 = [ip for ip in ips if ":" not in ip]
        v6 = [ip for ip in ips if ":" in ip]
        if v4: a_rec = ", ".join(v4)
        if v6: aaaa_rec = ", ".join(v6)
    except Exception:
        pass

if compact:
    cnt = lambda r: 0 if r == "—" else len(r.split(", "))
    print(f"🌐 {disp_dom}: A={cnt(a_rec)} · AAAA={cnt(aaaa_rec)} · MX={cnt(mx_rec)} · NS={cnt(ns_rec)}")
    sys.exit(0)
print(f"   IPv4 (A):     {a_rec}")
print(f"   IPv6 (AAAA):  {aaaa_rec}")
print(f"   Mail (MX):    {mx_rec}")
print(f"   Nameserver:   {ns_rec}")

def get_ssl_ctx():
    ctx = ssl.create_default_context()
    try:
        import os
        if os.path.exists("/etc/ssl/cert.pem"):
            ctx.load_verify_locations(cafile="/etc/ssl/cert.pem")
        else:
            import certifi
            ctx.load_verify_locations(cafile=certifi.where())
    except Exception:
        pass
    return ctx

try:
    ctx = get_ssl_ctx()
    with socket.create_connection((host, 443), timeout=5) as sock:
        with ctx.wrap_socket(sock, server_hostname=host) as ssock:
            cert = ssock.getpeercert()
            issuer = dict(x[0] for x in cert.get("issuer", []))
            org = issuer.get("organizationName") or issuer.get("commonName") or "Unbekannt"
            not_after = datetime.strptime(cert["notAfter"], "%b %d %H:%M:%S %Y %Z").replace(tzinfo=timezone.utc)
            days = (not_after - datetime.now(timezone.utc)).days
            icon = "✅" if days >= 14 else ("⚠️" if days >= 0 else "❌")
            print(f"   SSL-Status:   {icon} Gültig bis {not_after.strftime('%Y-%m-%d')} ({days} Tage) | Aussteller: {org}")
except ssl.SSLCertVerificationError as e:
    print(f"   SSL-Status:   ❌ Zertifikatsfehler ({e.verify_message})")
except Exception:
    print("   SSL-Status:   — Kein HTTPS/Port 443 erreichbar")
PYEOF
        (( compact_mode == 1 )) && continue
        # SPF, DMARC, DKIM & Web-Header
        local spf="" dmarc="" dkim=""
        if command -v dig >/dev/null 2>&1; then
            spf=$(dig +short +time=3 +tries=1 TXT "$ace" 2>/dev/null | tr -d '"' | grep -i '^v=spf1' | head -n1)
            dmarc=$(dig +short +time=3 +tries=1 TXT "_dmarc.$ace" 2>/dev/null | tr -d '"' | grep -i '^v=DMARC1' | head -n1)
            for sel in default selector1 selector2 google k1 s1 mail; do
                local dk=$(dig +short +time=2 +tries=1 TXT "${sel}._domainkey.${ace}" 2>/dev/null | tr -d '"')
                if [[ "$dk" == *v=DKIM1* || "$dk" == *p=* ]]; then dkim="$sel"; break; fi
            done
        fi
        if [[ -n "$spf" ]]; then
            echo "   SPF:          ✅ $spf"
        else
            echo "   SPF:          ⚠️ Kein SPF-Eintrag gefunden"
        fi
        if [[ -n "$dmarc" ]]; then
            echo "   DMARC:        ✅ $dmarc"
        else
            echo "   DMARC:        ⚠️ Kein DMARC-Eintrag gefunden"
        fi
        if [[ -n "$dkim" ]]; then
            echo "   DKIM:         ✅ Selector '$dkim' gefunden"
        else
            echo "   DKIM:         ℹ️ Kein Standard-DKIM-Selector gefunden"
        fi
        local caa="" mtasts="" bimi=""
        if command -v dig >/dev/null 2>&1; then
            caa=$(dig +short +time=3 +tries=1 CAA "$ace" 2>/dev/null | tr '\n' '; ' | sed 's/; $//')
            mtasts=$(dig +short +time=3 +tries=1 TXT "_mta-sts.$ace" 2>/dev/null | tr -d '"' | grep -i '^v=STSv1' | head -n1)
            bimi=$(dig +short +time=3 +tries=1 TXT "default._bimi.$ace" 2>/dev/null | tr -d '"' | grep -i '^v=BIMI1' | head -n1)
        fi
        if [[ -n "$caa" ]]; then
            echo "   CAA-Policy:   ✅ $caa"
        else
            echo "   CAA-Policy:   ℹ️ Kein CAA-Eintrag (alle CAs zulässig)"
        fi
        if [[ -n "$mtasts" ]]; then
            echo "   MTA-STS:      ✅ $mtasts"
        else
            echo "   MTA-STS:      ℹ️ Kein MTA-STS-Eintrag"
        fi
        if [[ -n "$bimi" ]]; then
            echo "   BIMI-Logo:    ✅ $bimi"
        else
            echo "   BIMI-Logo:    ℹ️ Kein BIMI-Eintrag"
        fi
        local hdrs=$(curl -sI -L --max-time 5 "https://$ace" 2>/dev/null)
        local hsts="❌" csp="❌" xfo="❌" xcto="❌"
        echo "$hdrs" | grep -qi '^strict-transport-security:' && hsts="✅"
        echo "$hdrs" | grep -qi '^content-security-policy:' && csp="✅"
        echo "$hdrs" | grep -qi '^x-frame-options:' && xfo="✅"
        echo "$hdrs" | grep -qi '^x-content-type-options:' && xcto="✅"
        echo "   Web-Header:   HSTS $hsts | CSP $csp | X-Frame $xfo | X-Content-Type $xcto"
        if [ "$audit_mode" -eq 1 ]; then
            local pts=0 recs="" ds_rec=$(_domq_dns_lookup DS "$ace" | head -n 1)
            [ -n "$ds_rec" ] && pts=$((pts + 15)) || recs="${recs:+$recs · }DNSSEC"
            [ -n "$spf" ] && pts=$((pts + 15)) || recs="${recs:+$recs · }SPF"
            [ -n "$dmarc" ] && pts=$((pts + 15)) || recs="${recs:+$recs · }DMARC"
            [ -n "$dkim" ] && pts=$((pts + 10)) || recs="${recs:+$recs · }DKIM"
            [ -n "$caa" ] && pts=$((pts + 10)) || recs="${recs:+$recs · }CAA"
            [ -n "$mtasts" ] && pts=$((pts + 10)) || recs="${recs:+$recs · }MTA-STS"
            [ -n "$bimi" ] && pts=$((pts + 5)) || recs="${recs:+$recs · }BIMI"
            [ "$hsts" = "✅" ] && pts=$((pts + 10)) || recs="${recs:+$recs · }HSTS"
            [ "$csp" = "✅" ] && pts=$((pts + 5)) || recs="${recs:+$recs · }CSP"
            [ "$xcto" = "✅" ] && pts=$((pts + 5)) || recs="${recs:+$recs · }X-Content-Type"
            local grade="F"
            [ "$pts" -ge 90 ] && grade="A+" || { [ "$pts" -ge 80 ] && grade="A" || { [ "$pts" -ge 65 ] && grade="B" || { [ "$pts" -ge 50 ] && grade="C" || { [ "$pts" -ge 35 ] && grade="D"; }; }; }; }
            echo "   🛡 Audit-Score:  ${grade} (${pts}/100 Punkte)"
            [ -n "$recs" ] && echo "   💡 Empfehlung:   ${recs} ergänzen"
        fi
    done
}

domq-export() {
  [[ "${1:-}" == "--help" || "${1:-}" == "-h" || "${1:-}" == "-help" ]] && { _domq_show_cmd_help "domq-export"; return 0; }
    local fmt=$(echo "$1" | tr '[:upper:]' '[:lower:]')
    if [[ "$fmt" != "csv" && "$fmt" != "json" && "$fmt" != "md" && "$fmt" != "html" && "$fmt" != "pdf" ]] || [[ $# -lt 2 ]]; then
        echo "Verwendung: domq-export <csv|json|md|html|pdf> <domq-befehl ...>"
        echo "Beispiel:   domq-export html domq-set --dach mysamplename"
        return 1
    fi
    shift
    local cmd_str="$*"
    local outdir="$HOME/_/DomQuery"
    mkdir -p "$outdir"
    local outfile="$outdir/export_$(date +%Y-%m-%d_%H-%M-%S).$fmt"
    local raw
    if [ "${_DOMQ_NESTED:-0}" = "1" ]; then raw=$("$@"); else if [ "${_DOMQ_NESTED:-0}" = "1" ]; then raw=$("$@"); else if [ "${_DOMQ_NESTED:-0}" = "1" ]; then raw=$("$@"); else raw=$("$@" | tee /dev/tty); fi; fi; fi
    python3 - "$fmt" "$outfile" "$raw" "$cmd_str" << 'PYEOF'
import sys, json, csv, re, html
from datetime import datetime

fmt, outfile, raw, cmd_str = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
ts = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
rows = []

for line in raw.splitlines():
    clean = re.sub(r'\x1b\[[0-9;]*m', '', line).strip()
    m_free = re.match(r'^✅\s+([^\s]+)\s+ist\s+FREI', clean)
    m_used = re.match(r'^❌\s+([^\s]+)\s+ist\s+BELEGT', clean)
    m_warn = re.match(r'^(?:⚠️|❓)\s+([^\s]+)\s+->\s+(.+)$', clean)
    if m_free:
        rows.append({"domain": m_free.group(1), "status": "FREI", "details": "Verfügbar (RDAP/WHOIS)", "timestamp": ts})
    elif m_used:
        rows.append({"domain": m_used.group(1), "status": "BELEGT", "details": "Bereits registriert", "timestamp": ts})
    elif m_warn:
        rows.append({"domain": m_warn.group(1), "status": "HINWEIS", "details": m_warn.group(2), "timestamp": ts})

if not rows:
    print("⚠️  Keine prüfbaren Domain-Zeilen für den Export gefunden.")
    sys.exit(0)

disclaimer = "HINWEIS: Rein technische Verfügbarkeitsabfrage (RDAP/WHOIS/DNS) ohne Gewähr. Keine Prüfung auf Marken-, Firmen- oder Namensrechte (DPMA/EUIPO/WIPO/Handelsregister)."

if fmt == "json":
    with open(outfile, "w", encoding="utf-8") as f:
        json.dump({"_disclaimer": disclaimer, "query": cmd_str, "results": rows}, f, ensure_ascii=False, indent=2)
elif fmt == "md":
    with open(outfile, "w", encoding="utf-8") as f:
        f.write(f"# 🌐 DomQuery Report – `{cmd_str}`\n\n- **Erstellt:** {ts} | **Einträge:** {len(rows)}\n\n| Domain | Status | Details | Zeitstempel |\n| :--- | :--- | :--- | :--- |\n")
        for r in rows:
            icon = "✅" if r["status"] == "FREI" else ("❌" if r["status"] == "BELEGT" else "⚠️")
            f.write(f"| `{r['domain']}` | {icon} **{r['status']}** | {r['details']} | {r['timestamp']} |\n")
        f.write(f"\n> ⚖️ *{disclaimer}*\n")
elif fmt in ("html","pdf"):
    orig_out=outfile
    if fmt=="pdf": outfile=outfile[:-4]+".html"
    free_c = sum(1 for r in rows if r["status"] == "FREI")
    used_c = sum(1 for r in rows if r["status"] == "BELEGT")
    warn_c = len(rows) - free_c - used_c
    trs = "".join(
        f"<tr><td class='dom'>{html.escape(r['domain'])}</td><td><span class='badge {'free' if r['status']=='FREI' else ('used' if r['status']=='BELEGT' else 'warn')}'>{'✅ FREI' if r['status']=='FREI' else ('❌ BELEGT' if r['status']=='BELEGT' else '⚠️ HINWEIS')}</span></td><td>{html.escape(r['details'])}</td><td class='ts'>{html.escape(r['timestamp'])}</td></tr>"
        for r in rows
    )
    page = f"""<!DOCTYPE html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>DomQuery.de Pitch-Report – {html.escape(cmd_str)}</title><style>:root{{--bg:#0f172a;--card:#1e293b;--fg:#f8fafc;--muted:#94a3b8;--border:#334155}}@media print{{:root{{--bg:#fff;--card:#fff;--fg:#0f172a;--muted:#475569;--border:#cbd5e1}}body{{padding:0}}}}body{{font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif;background:var(--bg);color:var(--fg);margin:0;padding:2rem;line-height:1.5}}.wrap{{max-width:920px;margin:0 auto}}.head{{display:flex;justify-content:space-between;align-items:flex-end;border-bottom:2px solid var(--border);padding-bottom:1rem;margin-bottom:1.5rem}}.head h1{{margin:0;font-size:1.4rem}}.sub{{color:var(--muted);font-size:.9rem;margin-top:.25rem}}.kpis{{display:grid;grid-template-columns:repeat(4,1fr);gap:.75rem;margin-bottom:1.5rem}}.kpi{{background:var(--card);border:1px solid var(--border);border-radius:10px;padding:.85rem 1rem}}.kpi b{{display:block;font-size:1.4rem}}.kpi span{{color:var(--muted);font-size:.8rem}}table{{width:100%;border-collapse:collapse;background:var(--card);border:1px solid var(--border);border-radius:10px;overflow:hidden}}th,td{{padding:.7rem .9rem;text-align:left;border-bottom:1px solid var(--border);font-size:.92rem}}th{{background:rgba(148,163,184,.1);font-size:.8rem;text-transform:uppercase;letter-spacing:.04em;color:var(--muted)}}.dom{{font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,monospace;font-weight:600}}.ts{{color:var(--muted);font-size:.82rem}}.badge{{display:inline-block;padding:.2rem .55rem;border-radius:999px;font-size:.78rem;font-weight:700}}.free{{background:rgba(34,197,94,.18);color:#22c55e}}.used{{background:rgba(239,68,68,.18);color:#ef4444}}.warn{{background:rgba(245,158,11,.18);color:#f59e0b}}.flt{{display:flex;gap:.5rem;flex-wrap:wrap;margin-bottom:1rem}}@media print{{.flt{{display:none}}}}.fbtn{{background:var(--card);color:var(--fg);border:1px solid var(--border);border-radius:8px;padding:.4rem .8rem;font-size:.82rem;font-weight:600;cursor:pointer}}.fbtn.act{{background:#0284c7;border-color:#38bdf8;color:#fff}}.fsearch{{margin-left:auto;background:var(--card);color:var(--fg);border:1px solid var(--border);border-radius:8px;padding:.4rem .75rem;font-size:.84rem}}.foot{{margin-top:1.5rem;padding:1rem 1.2rem;background:#0f172a!important;color:#e2e8f0!important;border:1px solid #334155;border-radius:10px;font-size:.82rem;line-height:1.6;-webkit-print-color-adjust:exact;print-color-adjust:exact;break-inside:avoid}}.foot a{{color:#7dd3fc!important;font-weight:700;text-decoration:underline}}</style></head><body>
<script>document.addEventListener("DOMContentLoaded",()=>{{const p=document.body.innerText;const m=[...p.matchAll(/(DNS-Security-Audit-Score|SSL/TLS-Audit-Score):\\s*([A-F]\\+?)\s*\((\d+\/100)/g)];if(m.length){{const bar=document.createElement("div");bar.className="audit-badge-bar";bar.style.cssText="display:flex;gap:12px;flex-wrap:wrap;margin:14px 0;";m.forEach(x=>{{const c=document.createElement("div");const g=x[2];const col=g.startsWith("A")?"#10b981":g==="B"?"#3b82f6":g==="C"?"#f59e0b":"#ef4444";c.style.cssText="padding:10px 16px;border-radius:10px;background:"+col+"22;border:1px solid "+col+";font-weight:700;";c.textContent="🛡️ "+x[1]+": "+g+" ("+x[3]+" Punkte)";bar.appendChild(c);}});const h=document.querySelector("h1,header");if(h)h.after(bar);}}}});</script><div class="wrap"><div class="head"><div><h1>🌐 DomQuery.de – Domain-Verfügbarkeitsreport</h1><div class="sub">Abfrage: <code>{html.escape(cmd_str)}</code></div></div><div class="sub">{html.escape(ts)}</div></div><div class="kpis"><div class="kpi"><b>{len(rows)}</b><span>Geprüft gesamt</span></div><div class="kpi"><b style="color:#22c55e">{free_c}</b><span>Frei (verfügbar)</span></div><div class="kpi"><b style="color:#ef4444">{used_c}</b><span>Belegt</span></div><div class="kpi"><b style="color:#f59e0b">{warn_c}</b><span>Hinweise</span></div></div><div class="flt"><button type="button" class="fbtn act" onclick="dqFlt('all',this)">Alle ({len(rows)})</button><button type="button" class="fbtn" onclick="dqFlt('free',this)">✅ Nur Frei ({free_c})</button><button type="button" class="fbtn" onclick="dqFlt('used',this)">❌ Nur Belegt ({used_c})</button><input id="dqS" class="fsearch" type="search" placeholder="Filtern..." oninput="dqFlt(window._dqM||'all')"></div><table><thead><tr><th>Domain</th><th>Status</th><th>Details</th><th>Zeitstempel</th></tr></thead><tbody>{trs}</tbody></table><div class="foot">⚖️ {html.escape(disclaimer)}<br>🌐 <b>Projekt-Links:</b> <a href="https://domquery.de" target="_blank" rel="noopener noreferrer">DomQuery.de</a> · <a href="https://github.com/Only4Demo/MKIT-DomQuery" target="_blank" rel="noopener noreferrer">GitHub (#Only4Demo)</a> · <a href="https://mkit.de" target="_blank" rel="noopener noreferrer">MKIT.de</a> · <a href="https://github.com/Only4Demo/MKIT-DomQuery/blob/main/LICENSE" target="_blank" rel="noopener noreferrer">MIT-Lizenz</a><br>Generiert mit <b>MKIT-DomQuery</b> (AI GENERATED gem. EU AI Act Art. 50 · ohne Gewähr)</div></div><script>window._dqM="all";function dqFlt(m,b){{window._dqM=m;if(b){{document.querySelectorAll(".fbtn").forEach(x=>x.classList.remove("act"));b.classList.add("act")}}const q=(document.getElementById("dqS").value||"").toLowerCase();document.querySelectorAll("tbody tr").forEach(tr=>{{const c=tr.querySelector(".badge")?.className||"";const ok=(m==="all")||(m==="free"&&c.includes("free"))||(m==="used"&&c.includes("used"));tr.style.display=(ok&&(!q||tr.textContent.toLowerCase().includes(q)))?"":"none"}})}}</script></body></html>"""
    with open(outfile, "w", encoding="utf-8") as f:
        f.write(page)
    if fmt=="pdf":
        import shutil,subprocess,os;b=next((x for x in ["/Applications/Google Chrome.app/Contents/MacOS/Google Chrome","/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge",shutil.which("google-chrome"),shutil.which("chromium")] if x and os.path.exists(x)),None)
        if b: subprocess.run([b,"--headless","--disable-gpu",f"--print-to-pdf={orig_out}",f"file://{outfile}"],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL);os.unlink(outfile);outfile=orig_out
        else: print("⚠️ Kein PDF-Renderer – HTML gespeichert:",outfile);sys.exit(0)
else:
    with open(outfile, "w", newline="", encoding="utf-8-sig") as f:
        w = csv.DictWriter(f, fieldnames=["domain", "status", "details", "timestamp"], delimiter=";")
        w.writeheader()
        w.writerows(rows)

print(f"💾 Export gespeichert ({len(rows)} Einträge): {outfile}")
PYEOF
}

_domq_dpma_core() {
  local open_browser=false scope_de=false scope_eu=false scope_ir=false scope_hr=false terms=()
  while [ $# -gt 0 ]; do
    case "$1" in
      --open|-open|-Open) open_browser=true ;;
      --de|-de|-DE) scope_de=true ;;
      --eu|-eu|-EU) scope_eu=true ;;
      --ir|-ir|-IR) scope_ir=true ;;
      --hr|-hr|-HR) scope_hr=true ;;
      --all|-all|-ALL) scope_de=true; scope_eu=true; scope_ir=true; scope_hr=true ;;
      *) terms+=("$1") ;;
    esac
    shift
  done
  if [ ${#terms[@]} -eq 0 ]; then
    echo "Verwendung: domq-dpma <marke1> [marke2 ...] [--de|--eu|--ir|--hr|--all] [--open]"
    return 1
  fi
  if [ "$scope_de" = false ] && [ "$scope_eu" = false ] && [ "$scope_ir" = false ] && [ "$scope_hr" = false ]; then
    scope_de=true; scope_eu=true; scope_ir=true; scope_hr=true
  fi
  local _idx=0
  for raw_term in "${terms[@]}"; do
    [ "$_idx" -gt 0 ] && echo "──────────────────────────────────────────────────────────────────────"
    _idx=$((_idx + 1))
    local term="${raw_term%%.*}"
    local enc=$(python3 -c 'import urllib.parse, sys; print(urllib.parse.quote(sys.argv[1]))' "$term" 2>/dev/null || echo "$term")
    local url_dpma="https://register.dpma.de/DPMAregister/marke/basis"
    local url_eu="https://euipo.europa.eu/eSearch/#basic/1+1+1+1/100+100+100+100/${enc}"
    local url_wipo="https://www3.wipo.int/madrid/monitor/en/"
    local url_hr="https://handelsregister.de"
    local urls=()
    echo "⚖️  Markenrecherche für '${term}':"
    if [ "$scope_de" = true ]; then
      echo "   🇩🇪 DPMA (DE) · Deutsches Patent- und Markenamt (Begriff: ${term})"
      echo "      🔗 ${url_dpma}"
      urls+=("$url_dpma")
    fi
    if [ "$scope_eu" = true ]; then
      echo "   🇪🇺 EUIPO (EU) · Amt der Europäischen Union für geistiges Eigentum"
      echo "      🔗 ${url_eu}"
      urls+=("$url_eu")
    fi
    if [ "$scope_ir" = true ]; then
      echo "   🌍 WIPO (IR/Int.) · Weltorganisation für geistiges Eigentum"
      echo "      🔗 ${url_wipo}"
      urls+=("$url_wipo")
    fi
    if [ "$scope_hr" = true ]; then
      echo "   🏢 Handelsregister · Gemeinsames Registerportal der Länder (Begriff: ${term})"
      echo "      🔗 ${url_hr}"
      urls+=("$url_hr")
    fi
    if [ "$scope_de" = true ] && [ ${#terms[@]} -eq 1 ]; then
      if command -v pbcopy >/dev/null 2>&1; then
        printf "%s" "$term" | pbcopy
        echo "   📋 '${term}' wurde für DPMA automatisch in die Zwischenablage kopiert (Cmd+V)."
      elif command -v xclip >/dev/null 2>&1; then
        printf "%s" "$term" | xclip -selection clipboard 2>/dev/null || true
      fi
    fi
    if [ "$open_browser" = true ]; then
      if command -v open >/dev/null 2>&1; then
        for u in "${urls[@]}"; do open "$u" >/dev/null 2>&1; sleep 0.4; done
      elif command -v xdg-open >/dev/null 2>&1; then
        for u in "${urls[@]}"; do xdg-open "$u" >/dev/null 2>&1 & sleep 0.4; done
      fi
      echo "   🌐 ${#urls[@]} Recherche-Tab(s) im Standardbrowser geöffnet."
    fi
  done
}
_domq_legal_hint() {
  local raw="${1:-}"
  local name="${raw%%.*}"
  name=$(printf "%s" "$name" | tr '[:upper:]' '[:lower:]')
  [[ -z "$name" ]] && return 0

  local reason=""
  if [[ "$name" =~ (^|-)(gmbh|ag|ug|kg|ohg|kgaa|mbh|ev|inc|ltd|llc|corp|sarl|srl|bv|nv)$ ]]; then
    reason="Rechtsform-Zusatz (Unternehmenskennzeichen § 5 MarkenG / § 37 HGB)"
  elif [[ "$name" =~ (^|-)(berlin|muenchen|münchen|hamburg|koeln|köln|frankfurt|stuttgart|duesseldorf|düsseldorf|dortmund|essen|leipzig|bremen|dresden|hannover|nuernberg|nürnberg|bayern|hessen|sachsen|nrw|deutschland|austria|wien|zuerich|zürich|schweiz|swiss)(-|$) ]]; then
    reason="Städte-/Gebietsname (Namensrecht § 12 BGB beachten)"
  elif [[ "$name" =~ (sparkasse|volksbank|bundes|polizei|finanzamt|tuev|tüv|dekra|apple|google|amazon|microsoft|meta|sap|siemens|bmw|mercedes|porsche|audi|volkswagen|telekom|vodafone|lufthansa|dhl|adidas|puma|bosch|allianz) ]]; then
    reason="Möglicher Konflikt mit geschützter Marke / Institution"
  fi

  if [[ -n "$reason" ]]; then
    echo -e "   ⚠️  ${C_YELLOW}Rechtshinweis ($raw):${C_RESET} ${C_DIM}$reason – vor Registrierung Register prüfen!${C_RESET}"
  fi
}

domq-dpma() {
  [[ "${1:-}" == "--help" || "${1:-}" == "-h" || "${1:-}" == "-help" ]] && { _domq_show_cmd_help "domq-dpma"; return 0; }
    local terms=()
  local do_open=0
  local show_de=0 show_eu=0 show_ir=0 show_hr=0
  for arg in "$@"; do
    case "$arg" in
      --open|-o) do_open=1 ;;
      --de) show_de=1 ;;
      --eu) show_eu=1 ;;
      --ir) show_ir=1 ;;
      --hr) show_hr=1 ;;
      --all) show_de=1; show_eu=1; show_ir=1; show_hr=1 ;;
      --belegt|--nolog) ;;
      *) terms+=("$arg") ;;
    esac
  done
  if [[ $show_de -eq 0 && $show_eu -eq 0 && $show_ir -eq 0 && $show_hr -eq 0 ]]; then
    show_de=1; show_eu=1; show_ir=1; show_hr=1
  fi
  if [[ ${#terms[@]} -eq 0 ]]; then
    echo -e "${C_YELLOW}Verwendung: domq-dpma <marke1> [marke2 ...] [--de|--eu|--ir|--hr|--all] [--open]${C_RESET}"
    _domq_footer
    return 1
  fi
  local urls=()
  local first_term="${terms[0]}"
  [[ -n "${ZSH_VERSION:-}" ]] && first_term="${terms[1]}"

  for term in "${terms[@]}"; do
    local enc
    enc=$(python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))" "$term" 2>/dev/null || printf "%s" "$term")
    local u_de="https://"
    u_de="${u_de}register.dpma.de/DPMAregister/marke/basis"
    local u_eu="https://"
    u_eu="${u_eu}euipo.europa.eu/eSearch/#basic/1+1+1+1/100+100+100+100/${enc}"
    local u_ir="https://"
    u_ir="${u_ir}www3.wipo.int/madrid/monitor/en/"
    local u_hr="https://"
    u_hr="${u_hr}www.handelsregister.de/rp_web/normalesuche/welcome.xhtml"

    echo -e "──────────────────────────────────────────────────────────────────────"
    echo -e "⚖️  Marken- & Registerrecherche für '${C_BOLD}${term}${C_RESET}':"
    if [[ $show_de -eq 1 ]]; then
      echo -e "   🇩🇪 ${C_CYAN}DPMA (DE)${C_RESET} · Deutsches Patent- und Markenamt ${C_DIM}(Begriff: $term)${C_RESET}"
      echo -e "      🔗 $u_de"
      urls+=("$u_de")
    fi
    if [[ $show_eu -eq 1 ]]; then
      echo -e "   🇪🇺 ${C_CYAN}EUIPO (EU)${C_RESET} · Amt der Europäischen Union für geistiges Eigentum"
      echo -e "      🔗 $u_eu"
      urls+=("$u_eu")
    fi
    if [[ $show_ir -eq 1 ]]; then
      echo -e "   🌍 ${C_CYAN}WIPO (IR/Int.)${C_RESET} · Weltorganisation für geistiges Eigentum"
      echo -e "      🔗 $u_ir"
      urls+=("$u_ir")
    fi
    if [[ $show_hr -eq 1 ]]; then
      echo -e "   🏢 ${C_CYAN}Handelsregister${C_RESET} · Gemeinsames Registerportal der Länder ${C_DIM}(Begriff: $term)${C_RESET}"
      echo -e "      🔗 $u_hr"
      urls+=("$u_hr")
    fi
  done

  if [[ $do_open -eq 1 ]]; then
    if command -v pbcopy >/dev/null 2>&1; then
      printf "%s" "$first_term" | pbcopy
      echo -e "   📋 ${C_DIM}'$first_term' wurde in die Zwischenablage kopiert (Cmd+V).${C_RESET}"
    elif command -v xclip >/dev/null 2>&1; then
      printf "%s" "$first_term" | xclip -selection clipboard
      echo -e "   📋 ${C_DIM}'$first_term' wurde in die Zwischenablage kopiert (Strg+V).${C_RESET}"
    fi
    local opened=0
    for u in "${urls[@]}"; do
      if command -v open >/dev/null 2>&1; then
        open "$u" >/dev/null 2>&1
      elif command -v xdg-open >/dev/null 2>&1; then
        xdg-open "$u" >/dev/null 2>&1 &
      fi
      opened=$((opened + 1))
      sleep 0.35
    done
    echo -e "   🌐 ${C_GREEN}${opened} Recherche-Tab(s) im Standardbrowser geöffnet.${C_RESET}"
  fi
  _domq_footer
}

_domq_uninstall_core() {
  [[ "${1:-}" == "--help" || "${1:-}" == "-h" || "${1:-}" == "-help" ]] && { _domq_show_cmd_help "domq-uninstall"; return 0; }
  local purge_flag=""
  if [[ "${1:-}" == "--purge" ]]; then
    if [ -t 0 ]; then
      printf "⚠️  Wirklich ALLE Verlaufs- & Exportdateien unter ~/_/DomQuery unwiderruflich löschen? [j/N]: "
      local ans=""; read -r ans
      [[ "$ans" =~ ^[jJyY]$ ]] && purge_flag="--purge" || echo "ℹ️  Purge abgebrochen – Logs unter ~/_/DomQuery bleiben erhalten."
    else
      purge_flag="--purge"
    fi
  fi
  if [ -f "$HOME/.domquery/uninstall.sh" ]; then
    bash "$HOME/.domquery/uninstall.sh" $purge_flag
  else
    rm -rf "$HOME/.domquery" "$HOME/.domcheck"
    for rc in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile"; do
      [ -f "$rc" ] && sed -i.bak '/MKIT-DomQuery/d;/M1K3-DomCheck/d;/\.domquery/d;/domquery\./d' "$rc" 2>/dev/null && rm -f "${rc}.bak"
    done
    [ "$purge_flag" = "--purge" ] && [ -d "$HOME/_/DomQuery" ] && rm -rf "$HOME/_/DomQuery"
    echo "✅ MKIT-DomQuery wurde vollständig entfernt."
  fi
  for _fn in domq-all domq-audit domq-bdio domq-caa domq-card domq-combo domq-de domq-diff domq-dns domq-dpma domq-export domq-expose domq-fav domq-file domq-gen domq-help domq-history domq-info domq-mail domq-market domq-social domq-ssl domq-stats domq-sub domq-sub domq-tech domq-typo domq-whois domq-price domq-puny domq-card domq-qr domq-relax domq-release domq-rollback domq-score domq-set domq-test domq-th domq-trace domq-relax domq-sha256 domq-uninstall domq-update domq-version; do
    unset -f "$_fn" 2>/dev/null || true
  done
}

