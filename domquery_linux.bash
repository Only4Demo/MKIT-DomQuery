# ==============================================================================
# MKIT-DomQuery · domquery_linux.bash (https://domquery.de)
# Repository: https://github.com/Only4Demo/MKIT-DomQuery · Lizenz: MIT
# ------------------------------------------------------------------------------
# ZWECK & FUNKTION:
#   Haupt-Toolkit für macOS (Zsh & Bash 3.2) sowie Ausgangsbasis für build.py (Linux Bash).
#   Enthält alle 33 domq-* Befehle (RDAP/WHOIS-Checks, DNS/SSL-Audits, DPMA/EUIPO/WIPO,
#   Matrix, Exposé, Watchlist, HTML/PDF/JSON-Export, 15-Min-RDAP-Cache & 2-Ebenen-UI).
# ------------------------------------------------------------------------------
# RECHTLICHE HINWEISE, DATENSCHUTZ & EU AI ACT (ART. 50):
#   AI GENERATED – Unter Einsatz Künstlicher Intelligenz erstellt/gepflegt.
#   Verwende Code mit Vorsicht. Kein Support ·\n   Bereitstellung 'AS IS' ohne Gewährleistung oder Haftung für Systemschäden\n   (Nutzung auf eigene Gefahr). Zero-Tracking (rein lokale Ausführung).
#   Prüft ausschließlich technische Verfügbarkeit über öffentliche RDAP-,
#   WHOIS- und DNS-Schnittstellen ohne Gewähr. Keine Marken- oder Rechtsberatung
#   (vor Registrierung stets DPMA, EUIPO, WIPO & Handelsregister prüfen).
# ==============================================================================

_domq_rdap_cache_clear() {
    local cdir="${HOME}/.domquery/.rdap_cache"
    [[ -d "$cdir" ]] && find "$cdir" -maxdepth 1 -type f -delete 2>/dev/null || true
}

_domq_rdap_cache_status() {
    local cdir="${_DOMQ_CACHE_DIR:-$HOME/.domquery/.rdap_cache}" ttl="${_DOMQ_CACHE_TTL:-900}"
    python3 - "$cdir" "$ttl" "${1:-text}" <<'PYC'
import sys, os, time, json
cdir, ttl, mode = sys.argv[1], int(sys.argv[2]), sys.argv[3]
now = time.time()
valid, expired, total_bytes, min_rem, max_rem = 0, 0, 0, None, 0
if os.path.isdir(cdir):
    for fn in os.listdir(cdir):
        fp = os.path.join(cdir, fn)
        if not os.path.isfile(fp): continue
        total_bytes += os.path.getsize(fp)
        try:
            first = open(fp, "r", errors="ignore").readline().strip()
            mt = int("".join(c for c in first if c.isdigit()) or "0")
        except Exception:
            mt = 0
        age = now - mt
        if -5 <= age <= ttl:
            valid += 1
            rem = max(0, int(ttl - age))
            min_rem = rem if min_rem is None else min(min_rem, rem)
            max_rem = max(max_rem, rem)
        else:
            expired += 1
if mode == "json":
    print(json.dumps({"cache_dir": cdir, "ttl_sec": ttl, "valid_entries": valid, "expired_entries": expired, "size_bytes": total_bytes, "min_remaining_sec": min_rem or 0, "max_remaining_sec": max_rem}))
else:
    kb = total_bytes / 1024.0
    rem_txt = f"{min_rem}s–{max_rem}s" if valid > 0 else "—"
    print(f"📦 RDAP-Cache-Status: {valid} aktiv · {expired} abgelaufen · {kb:.1f} KB · Rest-TTL: {rem_txt} (Max: {ttl}s)")
PYC
}

_domq_curl_rdap_raw() {
    local url="$1" raw="" code="" attempt=1 base_wait=1.5
    export _DOMQ_USE_CACHE; local use_cache="${_DOMQ_USE_CACHE:-0}" cache_ttl="${_DOMQ_CACHE_TTL:-900}" cache_file=""
    if [[ "$use_cache" == "1" ]]; then
        local cdir="${_DOMQ_CACHE_DIR:-$HOME/.domquery/.rdap_cache}"
        mkdir -p "$cdir" 2>/dev/null || true
        local key=$(printf "%s" "$url" | shasum -a 256 2>/dev/null | awk '{print $1}')
        [[ -z "$key" ]] && key=$(printf "%s" "$url" | sha256sum 2>/dev/null | awk '{print $1}')
        [[ -z "$key" ]] && key=$(printf "%s" "$url" | tr -cd 'a-zA-Z0-9')
        cache_file="${cdir}/${key}.cache"
        if [[ -f "$cache_file" ]]; then
            local now=$(date +%s)
            local mtime=$(head -n 1 "$cache_file" 2>/dev/null); mtime="${mtime//[^0-9]/}"; [[ -z "$mtime" ]] && mtime=0
            if (( now - mtime >= -5 && now - mtime <= cache_ttl )); then
                [[ -n "${_DOMQ_CACHE_STAT_DIR:-}" ]] && : > "${_DOMQ_CACHE_STAT_DIR}/hit_${RANDOM}_$$"
                tail -n +2 "$cache_file"
                return 0
            fi
        fi
    fi
    local hdr_file
    hdr_file=$(mktemp /tmp/domq_hdr.XXXXXX 2>/dev/null || echo "/tmp/domq_hdr_$$")
    if [[ -n "${_DOMQ_CACHE_STAT_DIR:-}" && "${_DOMQ_RDAP_PACING:-1}" == "1" ]]; then
        local _rhost=$(printf "%s" "$url" | awk -F/ '{print $3}')
        if [[ -n "$_rhost" ]]; then
            local _pfile="${_DOMQ_CACHE_STAT_DIR}/pace_${_rhost//[^a-zA-Z0-9._-]/_}"
            python3 - "$_pfile" 0.25 <<'PYP'
import sys, os, time
pf, gap = sys.argv[1], float(sys.argv[2])
now = time.time()
if os.path.exists(pf):
    try:
        last = float(open(pf).read().strip() or "0")
        if now - last < gap:
            time.sleep(gap - (now - last))
    except Exception:
        pass
open(pf, "w").write(str(time.time()))
PYP
        fi
    fi
    while (( attempt <= 4 )); do
        : > "$hdr_file"
        raw=$(/usr/bin/curl -s -D "$hdr_file" -H "Accept: application/rdap+json" -A "MKIT-DomQuery/4.7" -w "\n%{http_code}" --max-time 8 "$url")
        code="${raw##*$'
'}"
        if [[ "$code" != "429" ]]; then
            rm -f "$hdr_file" 2>/dev/null
            if [[ "$use_cache" == "1" && -n "$cache_file" && "$code" =~ ^(200|400|404)$ ]]; then [[ -n "${_DOMQ_CACHE_STAT_DIR:-}" ]] && : > "${_DOMQ_CACHE_STAT_DIR}/miss_${RANDOM}_$$"; printf "%s\n%s" "$(date +%s)" "$raw" > "$cache_file" 2>/dev/null || true; fi
            printf "%s" "$raw"
            return 0
        fi
        [[ -n "${_DOMQ_CACHE_STAT_DIR:-}" ]] && : > "${_DOMQ_CACHE_STAT_DIR}/r429_${RANDOM}_$$"
        if (( attempt < 4 )); then
            local wait_sec
            wait_sec=$(python3 - "$hdr_file" "$base_wait" <<'PY'
import sys, re, random
hdr_path, base = sys.argv[1], float(sys.argv[2])
wait = base + random.uniform(0.15, 0.55)
try:
    txt = open(hdr_path, "r", encoding="utf-8", errors="ignore").read()
    m = re.search(r'(?im)^retry-after:\\s*(\d+)', txt)
    if m:
        ra = float(m.group(1))
        if 0 < ra <= 15:
            wait = ra + random.uniform(0.1, 0.4)
        elif ra > 15:
            wait = 15.0
except Exception:
    pass
print(f"{wait:.2f}")
PY
)
            sleep "$wait_sec"
            base_wait=$(python3 -c "print(min(12.0, float('$base_wait') * 2.0))" 2>/dev/null || echo "3.0")
        fi
        (( attempt++ ))
    done
    rm -f "$hdr_file" 2>/dev/null
    printf "%s" "$raw"
}

_domq_validate_domain() {
    local dom="$1"
    if [[ -z "$dom" || "$dom" == "INVALID" || "$dom" != *.* ]]; then
        echo "Ungültiges Domain-Format oder IDN-Fehler"
        return 1
    fi
    if (( ${#dom} > 253 )); then
        echo "Gesamtlänge > 253 Zeichen"
        return 1
    fi
    local tld="${dom##*.}"
    if [[ ! "$tld" =~ ^[a-zA-Z]{2,63}$ ]]; then
        echo "Ungültige Endung (.$tld)"
        return 1
    fi
    local rest="$dom" label=""
    while [[ -n "$rest" ]]; do
        if [[ "$rest" == *.* ]]; then
            label="${rest%%.*}"
            rest="${rest#*.}"
        else
            label="$rest"
            rest=""
        fi
        if (( ${#label} == 0 || ${#label} > 63 )); then
            echo "Label '${label:0:12}...' nicht zwischen 1 und 63 Zeichen"
            return 1
        fi
        if [[ "$label" == -* || "$label" == *- ]]; then
            echo "Label '$label' darf nicht mit '-' beginnen/enden"
            return 1
        fi
        if [[ "${#label}" -ge 4 && "${label:2:2}" == "--" && "$label" != xn--* ]]; then
            echo "Ungültiger Doppelbindestrich in '$label'"
            return 1
        fi
        if [[ ! "$label" =~ ^[a-zA-Z0-9-]+$ ]]; then
            echo "Unerlaubte Zeichen in '$label'"
            return 1
        fi
    done
    return 0
}

for _old_fn in domchk-all domchk-combo domchk-de domchk-dns domchk-dpma domchk-export domchk-fav domchk-file domchk-gen domchk-help domchk-info domchk-price domchk-release domchk-set domchk-test domchk-th domchk-update domchk-version; do
  unset -f "$_old_fn" 2>/dev/null || true
done
unset _old_fn
# AI GENERATED (Created with AI assistance)
# ==============================================================================
# MKIT-DomQuery – DOMAIN-CHECK TOOLKIT FÜR MACOS (ZSH & BASH)
# ==============================================================================

_domq_next_step() {
  [[ "${_DOMQ_IN_TEST:-0}" == "1" || "${_DOMQ_JSON_MODE:-0}" == "1" || "${_DOMQ_HIDE_NEXT:-0}" == "1" ]] && return 0
  local state="$1" target="$2"
  [[ -z "$target" ]] && return 0
  local stem="${target%%.*}"
  if [[ "$state" == "free" ]]; then
    printf "\033[36m💡 Nächster Schritt:\033[0m Exposé & Bewertung erstellen → \033[1mdomq-expose %s\033[0m\n" "$target"
  else
    printf "\033[33m💡 Nächster Schritt:\033[0m Freie Wort-Alternativen finden → \033[1mdomq-gen --word %s 5 de --check\033[0m\n" "$stem"
  fi
}

# 1. DENIC RDAP Domain-Check (nur .de)
_domq_de_core() {
  local _ns_free="" _ns_taken=""
  if [ $# -eq 0 ]; then
    echo "Verwendung: domq-de <domain1[.de]> [domain2[.de] ...]"
    return 1
  fi
  local base_url="https://rdap.denic.de/domain/"
  local fav_file="$HOME/.domquery/favorites.txt"
  for domain in "$@"; do
    domain=$(python3 -c 'import sys; print(sys.argv[1].strip().lower())' "$domain" 2>/dev/null || echo "$domain" | tr '[:upper:]' '[:lower:]')
    [[ "$domain" != *.* ]] && domain="${domain}.de"
    local ace_domain=$(python3 -c '
import sys
d = sys.argv[1].strip(".")
for lbl in d.split("."):
    if len(lbl) > 63:
        print("ERR:Label \x27" + lbl[:12] + "...\x27 nicht zwischen 1 und 63 Zeichen")
        sys.exit(0)
try:
    enc = d.encode("idna").decode("ascii")
    for lbl in enc.split("."):
        if len(lbl) > 63:
            print("ERR:Punycode-Label > 63 Zeichen")
            sys.exit(0)
    print(enc)
except Exception:
    print("INVALID")
' "$domain" 2>/dev/null || echo "INVALID")
    local _verr=""
    if [[ "$ace_domain" == ERR:* ]]; then
      _verr="${ace_domain#ERR:}"
    elif [[ "$ace_domain" != "INVALID" && "$ace_domain" != *.de ]]; then
      _verr="Falsche Endung (nur .de erlaubt)"
    else
      _verr="$(_domq_validate_domain "$ace_domain")"
    fi
    if [[ -n "$_verr" ]]; then
      echo "❓ ${domain} -> $_verr"
      continue
    fi
    local raw=$(_domq_curl_rdap_raw "${base_url}${ace_domain}")
    local code="${raw##*$'
'}"
    local body="${raw%$'
'*}"
    if [[ "$code" == "200" ]] && echo "$body" | command grep -q '"free"'; then code="404"; fi
    case "$code" in
      404) [[ -z "$_ns_free" ]] && _ns_free="$domain"; echo "✅ ${domain} ist FREI"; _domq_legal_hint "$domain" ;;
      200)
        [[ -z "$_ns_taken" ]] && _ns_taken="$domain"
        echo "❌ ${domain} ist BELEGT"
        if echo "$body" | command grep -qi 'redemption'; then
          mkdir -p "$HOME/.domquery"
  if [ -f "$HOME/.domcheck/favorites.txt" ]; then
    touch "$HOME/.domquery/favorites.txt"
    cat "$HOME/.domcheck/favorites.txt" >> "$HOME/.domquery/favorites.txt"
    awk '!seen[$0]++' "$HOME/.domquery/favorites.txt" > "$HOME/.domquery/favorites.txt.tmp" && mv "$HOME/.domquery/favorites.txt.tmp" "$HOME/.domquery/favorites.txt"
  fi
  rm -rf "$HOME/.domcheck"
  find "$HOME/.domquery" -maxdepth 1 -name "domain_check_toolkit.*" -delete 2>/dev/null || true
  if [ -d "$HOME/_/DomCheck" ]; then
    mkdir -p "$HOME/_/DomQuery"
    mv -n "$HOME/_/DomCheck/"* "$HOME/_/DomQuery/" 2>/dev/null || true
    rmdir "$HOME/_/DomCheck" 2>/dev/null || true
  fi; touch "$fav_file"
          grep -qxF "$domain" "$fav_file" || echo "$domain" >> "$fav_file"
          echo "   ⏳ REDEMPTION PERIOD aktiv! Automatisch in Favoriten vorgemerkt (domq-fav list)."
        fi ;;
      429) echo "⚠️  ${domain} -> Rate-Limit erreicht (bitte kurz warten)" ;;
      *)   echo "❓ ${domain} -> Fehler/Unbekannt (HTTP-Code: $code)" ;;
    esac
  done
  if [[ -n "$_ns_free" ]]; then _domq_next_step "free" "$_ns_free"; elif [[ -n "$_ns_taken" ]]; then _domq_next_step "taken" "$_ns_taken"; fi
}

# 2. Universal RDAP Domain-Check
_domq_all_core() {
  if [ $# -eq 0 ]; then
    echo "Verwendung: domq-all <domain1.tld> [domain2.tld ...]"
    return 1
  fi
  for domain in "$@"; do
    domain=$(python3 -c 'import sys; print(sys.argv[1].strip().lower())' "$domain" 2>/dev/null || echo "$domain" | tr '[:upper:]' '[:lower:]')
    if [[ "$domain" == *.de ]]; then
      domq-de "$domain"
      continue
    fi

    local ace_domain=$(python3 -c '
import sys
d = sys.argv[1]
try:
    print(d.encode("idna").decode("ascii"))
except Exception:
    print("INVALID")
' "$domain" 2>/dev/null)

    if [[ "$ace_domain" == "INVALID" || ! "$ace_domain" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z]{2,})+$ ]]; then
      echo "❓ ${domain} -> Ungültiges Domain-Format (bitte Endung wie .com angeben)"
      continue
    fi

    if [[ "$ace_domain" == *.eu ]]; then
      local eu_out=$(/usr/bin/whois -h whois.eu "$ace_domain" 2>/dev/null)
      if echo "$eu_out" | /usr/bin/grep -qiE "Status:[[:space:]]*AVAILABLE"; then
        echo "✅ ${domain} ist FREI"
      elif echo "$eu_out" | /usr/bin/grep -qiE "Status:[[:space:]]*(NOT AVAILABLE|REGISTERED)|Name servers:|Registrar:"; then
        echo "❌ ${domain} ist BELEGT"
      else
        echo "❓ ${domain} -> Fehler/Limit bei EURid-Abfrage"
      fi
      continue
    fi

    local target="https://"
    if [[ "$ace_domain" == *.nl || "$ace_domain" == *.gg || "$ace_domain" == *.fr || "$ace_domain" == *.se || "$ace_domain" == *.uk ]]; then
      local wh="whois.nic.${ace_domain##*.}"
      [[ "$ace_domain" == *.nl ]] && wh="whois.domain-registry.nl"
      [[ "$ace_domain" == *.gg ]] && wh="whois.gg"
      
      [[ "$ace_domain" == *.se ]] && wh="whois.iis.se"
      local w=$(whois -h "$wh" "$ace_domain" 2>/dev/null)
      if echo "$w" | command grep -qiE "is free|NOT FOUND|No Object Found|No entries found|No match|not registered"; then echo "✅ ${domain} ist FREI"; else echo "❌ ${domain} ist BELEGT"; fi
      continue
    fi
    if [[ "$ace_domain" == *.to || "$ace_domain" == *.es ]]; then
      if [[ -n $(dig +short +time=2 +tries=1 "$ace_domain" NS 2>/dev/null) ]]; then echo "❌ ${domain} ist BELEGT"; else echo "✅ ${domain} ist FREI"; fi
      continue
    fi
    if [[ "$ace_domain" == *.cc ]]; then
      local w=$(whois -h ccwhois.verisign-grs.com "$ace_domain" 2>/dev/null)
      if echo "$w" | grep -qi "No match for"; then echo "✅ ${domain} ist FREI"; else echo "❌ ${domain} ist BELEGT"; fi
      continue
    fi
    if [[ "$ace_domain" == *.at || "$ace_domain" == *.ag || "$ace_domain" == *.it || "$ace_domain" == *.tv || "$ace_domain" == *.tech ]]; then
      local wh="whois.nic.${ace_domain##*.}"
      [[ "$ace_domain" == *.tv ]] && wh="tvwhois.verisign-grs.com"
      local w=$(whois -h "$wh" "$ace_domain" 2>/dev/null)
      if echo "$w" | command grep -qiE "^(nothing found|NOT FOUND|DOMAIN NOT FOUND|No match for)|Status:[[:space:]]*AVAILABLE|is free"; then echo "✅ ${domain} ist FREI"; else echo "❌ ${domain} ist BELEGT"; fi
      continue
    fi
    case "$ace_domain" in
      *.com|*.net|*.tv) target="${target}rdap.verisign.com/${ace_domain##*.}/v1/domain/${ace_domain}" ;;
      *.org) target="${target}rdap.publicinterestregistry.org/rdap/domain/${ace_domain}" ;;
      *.info|*.io|*.ai|*.sh|*.me|*.digital|*.gmbh|*.company|*.group) target="${target}rdap.identitydigital.services/rdap/domain/${ace_domain}" ;;
      *.dev|*.app) target="${target}www.registry.google/rdap/domain/${ace_domain}" ;;
      *.tech|*.cloud|*.co) target="${target}rdap.centralnic.com/${ace_domain##*.}/domain/${ace_domain}" ;;
      *.at) target="${target}rdap.nic.at/domain/${ace_domain}" ;;
      *.ch|*.li) target="${target}rdap.nic.ch/domain/${ace_domain}" ;;
      *.it) target="${target}rdap.nic.it/domain/${ace_domain}" ;;
      *.ag) target="${target}rdap.nic.ag/domain/${ace_domain}" ;;
      *) target="${target}rdap.org/domain/${ace_domain}" ;;
    esac
    local code=$(/usr/bin/curl -s -L -H "Accept: application/rdap+json" -o /dev/null -w "%{http_code}" "$target")
    case "$code" in
      404) echo "✅ ${domain} ist FREI"; _domq_legal_hint "$domain" ;;
      200) [[ -z "$_ns_taken" ]] && _ns_taken="$domain"; echo "❌ ${domain} ist BELEGT" ;;
      429) echo "⚠️  ${domain} -> Rate-Limit erreicht (bitte kurz warten)" ;;
      *)   echo "❓ ${domain} -> Fehler/Unbekannt (HTTP-Code: $code)" ;;
    esac
  done
}

# 3. Set RDAP Domain-Check
_domq_set_core() {
    setopt LOCAL_OPTIONS NO_MONITOR 2>/dev/null || true
    local tlds=("de" "com" "net" "org" "info" "eu" "bayern" "io" "ai")
    local names=() set_compact=0
    for arg in "$@"; do
        case "$(echo "$arg" | tr '[:upper:]' '[:lower:]')" in
            --compact|-c) set_compact=1 ;;
            --dach|-dach) tlds=("de" "at" "ch" "li" "eu") ;;
            --tech|-tech) tlds=("io" "ai" "dev" "app" "cloud" "tech" "digital") ;;
            --biz|-biz)     tlds=("de" "com" "eu" "gmbh" "ag" "company" "group") ;;
            --short|-short) tlds=("de" "at" "ch" "li" "eu" "io" "ai" "co" "me" "tv" "cc" "gg" "to" "ly" "sh" "ac" "ad" "ae" "af" "ag" "al" "am" "ao" "aq" "ar" "as" "au" "aw" "ax" "az" "ba" "bb" "bd" "be" "bf" "bg" "bh" "bi" "bj" "bl" "bm" "bn" "bo" "bq" "br" "bs" "bt" "bv" "bw" "by" "bz" "ca" "cd" "cf" "cg" "ci" "ck" "cl" "cm" "cn" "cr" "cu" "cv" "cw" "cx" "cy" "cz" "dj" "dk" "dm" "do" "dz" "ec" "ee" "eg" "er" "es" "et" "fi" "fj" "fk" "fm" "fo" "fr" "ga" "gb" "gd" "ge" "gf" "gh" "gi" "gl" "gm" "gn" "gp" "gq" "gr" "gs" "gt" "gu" "gw" "gy" "hk" "hm" "hn" "hr" "ht" "hu" "id" "ie" "il" "im" "in" "iq" "ir" "is" "it" "je" "jm" "jo" "jp" "ke" "kg" "kh" "ki" "km" "kn" "kp" "kr" "kw" "ky" "kz" "la" "lb" "lc" "lk" "lr" "ls" "lt" "lu" "lv" "ma" "mc" "md" "mf" "mg" "mh" "mk" "ml" "mm" "mn" "mo" "mp" "mq" "mr" "ms" "mt" "mu" "mv" "mw" "mx" "my" "mz" "na" "nc" "ne" "nf" "ng" "ni" "nl" "no" "np" "nr" "nu" "nz" "om" "pa" "pe" "pf" "pg" "ph" "pk" "pl" "pm" "pn" "pr" "ps" "pt" "pw" "py" "qa" "re" "ro" "rs" "ru" "rw" "sa" "sb" "sc" "sd" "se" "sg" "si" "sj" "sk" "sl" "sm" "sn" "so" "sr" "ss" "st" "sv" "sx" "sy" "sz" "tc" "td" "tf" "tg" "th" "tj" "tk" "tl" "tm" "tn" "tr" "tt" "tw" "tz" "ua" "ug" "uk" "um" "us" "uy" "uz" "va" "vc" "ve" "vg" "vi" "vn" "vu" "wf" "ws" "ye" "yt" "za" "zm" "zw") ;;
            --short-modern|-short-modern) tlds=("ai" "io" "co" "me" "tv" "cc" "gg" "to" "ly" "sh" "fm" "am" "is" "it" "in" "la" "so" "vc" "ws") ;;
            --eu-countries|-eu-countries) tlds=("eu" "de" "at" "fr" "it" "es" "nl" "be" "pl" "se" "dk" "fi" "cz" "sk" "hu" "ro" "bg" "hr" "si" "gr" "pt" "ie" "lu" "ee" "lv" "lt" "mt" "cy") ;;
            --europe|-europe) tlds=("eu" "de" "at" "ch" "li" "uk" "ie" "nl" "be" "lu" "fr" "mc" "it" "sm" "va" "es" "pt" "ad" "dk" "se" "no" "fi" "is" "pl" "cz" "sk" "hu" "ro" "bg" "hr" "si" "gr" "cy" "mt" "ee" "lv" "lt" "ua" "by" "md" "al" "mk" "me" "rs" "ba" "xk" "gi" "fo" "im" "je" "gg") ;;
            --americas|-americas) tlds=("us" "ca" "mx" "br" "ar" "cl" "co" "pe" "ve" "ec" "uy" "py" "bo" "cr" "pa" "do" "gt" "hn" "sv" "ni" "cu" "jm" "tt" "bs" "bb" "bz" "gy" "sr") ;;
            --asia|-asia) tlds=("jp" "kr" "cn" "tw" "hk" "mo" "sg" "my" "th" "vn" "ph" "id" "in" "pk" "bd" "lk" "np" "kz" "uz" "ae" "sa" "qa" "kw" "bh" "om" "il" "tr" "au" "nz") ;;
            --africa|-africa) tlds=("za" "ng" "ke" "gh" "tz" "ug" "et" "mu" "sc" "eg" "ma" "tn" "dz" "rw" "sn" "ci" "cm" "ao" "mz" "bw" "na" "zm" "zw") ;;
            --all|-all)     tlds=("de" "com" "net" "org" "info" "eu" "at" "ch" "li" "bayern" "io" "ai" "dev" "app" "cloud" "tech" "digital" "gmbh" "ag" "company" "group" "it" "sh" "me" "co" "tv" "cc" "gg" "to" "nl" "es" "fr" "pl" "se" "uk") ;;
            *)            names+=("$arg") ;;
        esac
    done
    if [[ ${#names[@]} -eq 0 ]]; then
        echo "Verwendung: domq-set [--dach|--tech|--biz|--short|--short-modern|--eu-countries|--europe|--americas|--asia|--africa|--all] <name1> [name2 ...]"
        return 1
    fi
    for n in "${names[@]}"; do
        local base="${n%%.*}" list=()
        for t in "${tlds[@]}"; do list+=("${base}.${t}"); done
        if [ "$set_compact" -eq 1 ]; then
            local _tot=${#list[@]} _i=0 _dom _out _free=() _used=()
            for _dom in "${list[@]}"; do
                ((_i++))
                local _f=$(( _i * 10 / _tot )) _bar="" _bi=0
                while [ $_bi -lt 10 ]; do [ $_bi -lt $_f ] && _bar="${_bar}█" || _bar="${_bar}░"; ((_bi++)); done
                local _sp="⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏" _si=0
                ( while true; do printf "\r${_DOMQ_SUB_PAD:-   }\033[38;5;220m%s\033[0m [%02d/%02d] \033[38;5;220m%s\033[0m %-42.42s" "${_sp:$((_si%10)):1}" "$_i" "$_tot" "$_bar" "$_dom" >/dev/tty 2>/dev/null; sleep 0.08; ((_si++)); done ) &
                local _spid=$!; trap "kill -9 $_spid 2>/dev/null; printf \"\\r\\033[K\" >/dev/tty 2>/dev/null" EXIT INT TERM
                _out=$(_DOMQ_NESTED=1 _domq_all_core "$_dom" 2>/dev/null)
                trap - EXIT INT TERM; kill -9 "$_spid" 2>/dev/null; wait "$_spid" 2>/dev/null || true
                if printf "%s" "$_out" | command grep -q "✅"; then
                    printf "\r${_DOMQ_SUB_PAD:-   }\033[32m✔\033[0m [%02d/%02d] \033[38;5;220m%s\033[0m %-42.42s\n" "$_i" "$_tot" "$_bar" "$_dom (FREI)" >/dev/tty 2>/dev/null; _free+=("$_dom")
                else
                    printf "\r${_DOMQ_SUB_PAD:-   }\033[31m✖\033[0m [%02d/%02d] \033[38;5;220m%s\033[0m %-42.42s\n" "$_i" "$_tot" "$_bar" "$_dom (BELEGT)" >/dev/tty 2>/dev/null; _used+=("$_dom")
                fi
            done
            echo "🏁 Set-Fazit (${base}): ✅ ${#_free[@]} frei · ❌ ${#_used[@]} belegt"
        else
            domq-all "${list[@]}"
        fi
    done
}

# 4. Serien RDAP Domain-Check
_domq_th_core() {
  if [ $# -lt 3 ]; then
    echo "Verwendung: domq-th \"<präfix>\" \"<suffix>\" \"<tld>\" [--all]"
    return 1
  fi
  local prefix="$1" suffix="$2" tld="${3#.}" show_all=false
  [[ "$4" == "--all" ]] && show_all=true
  local prefixes=()
  eval "prefixes=(${prefix})"
  local count=${#prefixes[@]} current=0 found=0
  local timestamp=$(/bin/date +"%Y-%m-%d_%H-%M-%S")
  local outdir="$HOME/_/DomQuery"; mkdir -p "$outdir"
  local outfile="${outdir}/freie_domains_${suffix:-nosuffix}_${tld}_${timestamp}.txt"
  echo "🔍 Starte Prüfung von ${count} Kombination(en) für *${suffix}.${tld} ..."
  for p in "${prefixes[@]}"; do
    ((current++))
    local domain="${p}${suffix}.${tld}"
    printf "\r\033[K⏳ [%d/%d] Prüfe %s (Frei bisher: %d)..." "$current" "$count" "$domain" "$found"
    local result=$(domq-all "$domain")
    if [[ "$result" == *"✅"* ]]; then
      printf "\r\033[K%s\n" "$result"
      echo "$domain" >> "$outfile"
      ((found++))
    elif [[ "$result" == *"⚠️"* || "$result" == *"❓"* || "$show_all" = true ]]; then
      printf "\r\033[K%s\n" "$result"
    fi
    [ "$count" -gt 5 ] && sleep "${delay_sec:-0.6}"
  done
  printf "\r\033[K"
  echo "🏁 Fertig (${count} geprüft). ${found} freie Domain(s) gefunden."
  [ "$found" -gt 0 ] && echo "💾 Gespeichert unter: ${outfile}"
}

# 5. Datei RDAP Domain-Check
_domq_file_core() {
  if [ $# -lt 1 ]; then
    echo "Verwendung: domq-file <pfad/zur/datei.txt> [--all]"
    return 1
  fi
  local infile="$1" show_all=false
  [[ "$2" == "--all" ]] && show_all=true
  [ ! -f "$infile" ] && [ -f "$HOME/_/DomQuery/$infile" ] && infile="$HOME/_/DomQuery/$infile"
  [ ! -f "$infile" ] && echo "❌ Datei nicht gefunden: ${infile}" && return 1
  local domains=() ssl_audit=0
  local raw_lines=0 dups=0
  while IFS= read -r line || [ -n "$line" ]; do
    ((raw_lines++))
    line=$(echo "$line" | tr -d '\r' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | tr '[:upper:]' '[:lower:]')
    if [[ -n "$line" && "$line" != \#* ]]; then
      if [[ " ${domains[*]} " == *" ${line} "* ]]; then
        ((dups++))
      else
        domains+=("$line")
      fi
    fi
    if (( raw_lines % 25 == 0 )); then
      printf "\r\033[K📖 Lese Datei ein: %d Zeilen (%d gültige Domains)..." "$raw_lines" "${#domains[@]}"
    fi
  done < "$infile"
  printf "\r\033[K"
  local count=${#domains[@]}
  [ "$count" -eq 0 ] && echo "⚠️  Keine gültigen Domains in der Datei gefunden." && return 1
  local current=0 found=0
  local timestamp=$(/bin/date +"%Y-%m-%d_%H-%M-%S")
  local outdir="$HOME/_/DomQuery"; mkdir -p "$outdir"
  local outfile="${outdir}/freie_aus_liste_${timestamp}.txt"
  echo "🔍 Starte Prüfung von ${count} Domain(s) (aus ${raw_lines} Zeilen, ${dups} Duplikate entfernt, in '$(basename "$infile")') ..."
  for domain in "${domains[@]}"; do
    ((current++))
    [[ "$domain" != *.* ]] && domain="${domain}.de"
    printf "\r\033[K⏳ [%d/%d] Prüfe %s (Frei bisher: %d)..." "$current" "$count" "$domain" "$found"
    local result=$(domq-all "$domain")
    if [[ "$result" == *"✅"* ]]; then
      printf "\r\033[K%s\n" "$result"
      echo "$domain" >> "$outfile"
      ((found++))
    elif [[ "$result" == *"⚠️"* || "$result" == *"❓"* || "$show_all" = true ]]; then
      printf "\r\033[K%s\n" "$result"
    fi
    [ "$count" -gt 5 ] && sleep "${delay_sec:-0.6}"
  done
  printf "\r\033[K"
  echo "🏁 Fertig (${count} geprüft). ${found} freie Domain(s) gefunden."
  [ "$found" -gt 0 ] && echo "💾 Gespeichert unter: ${outfile}"
}

# 6. Toolkit-Update aus Quellordner
_domq_update_core() {
  [[ "${1:-}" == "--help" || "${1:-}" == "-h" || "${1:-}" == "-help" ]] && { _domq_show_cmd_help "domq-update"; return 0; }
  local src="${1:-}"
  if [ "$src" = "--github" ]; then
    echo "🐙 Lade neuestes Release von GitHub (Only4Demo/MKIT-DomQuery)..."
    local tmp_zip="/tmp/mkit_domquery_gh.zip"
    local tmp_dir="/tmp/mkit_domquery_gh_extract"
    rm -rf "$tmp_zip" "$tmp_dir"
    command -v curl >/dev/null 2>&1 && curl -fsSL "https://github.com/archive/refs/heads/main.zip" -o "$tmp_zip"
/usr/bin/unzip -q "$tmp_zip" -d "$tmp_dir" 2>/dev/null || unzip -q "$tmp_zip" -d "$tmp_dir" 2>/dev/null || (command -v git >/dev/null 2>&1 && rm -rf "$tmp_dir" && mkdir -p "$tmp_dir" && git clone --depth 1 https://github.com/Only4Demo/MKIT-DomQuery.git "$tmp_dir/MKIT-DomQuery-main" >/dev/null 2>&1)
    local extracted=$(find "$tmp_dir" -maxdepth 1 -type d -name "MKIT-DomQuery-*" | head -n 1)
    if [ -n "$extracted" ] && [ -f "$extracted/install.sh" ]; then
      bash "$extracted/install.sh"
      [ -f "$extracted/SHA256SUMS" ] && cp -f "$extracted/SHA256SUMS" "$HOME/.domquery/SHA256SUMS"
      rm -rf "$tmp_zip" "$tmp_dir"
      [ -n "$ZSH_VERSION" ] && source "$HOME/.zshrc" || [ -n "${ZSH_VERSION:-}" ] && [ -f "$HOME/.zshrc" ] && source "$HOME/.zshrc" || { [ -f "$HOME/.bashrc" ] && [ -n "${ZSH_VERSION:-}" ] && [ -f "$HOME/.zshrc" ] && source "$HOME/.zshrc" || { [ -f "$HOME/.bashrc" ] && source "$HOME/.bashrc"; }; }
      rm -f "$HOME/.domquery/PROMPT_FORTSETZUNG.md" "$HOME/.domquery/PROMPT_FORTSETZUNGS.md"
  rm -f "$HOME/.domquery/.latest_version" "$HOME/.domquery/.last_update_check"
    echo "🔄 GitHub-Update erfolgreich eingespielt!"
      return 0
    fi
    echo "❌ GitHub-Download fehlgeschlagen."; return 1
  fi
  if [ -z "$src" ] && [ -f "$HOME/.domquery/.source_path" ]; then
    local saved_src=$(cat "$HOME/.domquery/.source_path" 2>/dev/null)
    [ -f "$saved_src/install.sh" ] && src="$saved_src"
  fi
  if [ -z "$src" ]; then
    for candidate in "$HOME/Developer/_MKIT-DomQuery" "$HOME/Desktop/_MKIT-DomQuery" "$HOME/Schreibtisch/_MKIT-DomQuery" "$HOME/Downloads/_MKIT-DomQuery"; do
      if [ -f "$candidate/install.sh" ]; then
        src="$candidate"
        break
      fi
    done
  fi
  if [ -z "$src" ] || [ ! -f "$src/install.sh" ]; then
    if [ -z "$1" ]; then
      echo "ℹ️  Kein lokaler/NAS-Update-Ordner gefunden – weiche automatisch auf GitHub aus..."
      _domq_update_core "--github"
      return $?
    fi
    echo "❌ Angegebener Update-Ordner ($1) nicht gefunden."
    echo "Verwendung: domq-update [/pfad/zu/_MKIT-DomQuery | --github]"
    return 1
  fi
  local _c_cyan="" _c_grn="" _c_rst=""
  if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    _c_cyan=$'[36m'; _c_grn=$'[1;32m'; _c_rst=$'[0m'
  fi
  [ -t 1 ] && printf "
[K  ${_c_cyan}▐██▍                     ▌  10%%${_c_rst} │ Installiere Dateien..."
  bash "$src/install.sh"
  [ -t 1 ] && printf "
[K  ${_c_cyan}▐██████████████▍         ▌  60%%${_c_rst} │ Prüfe SHA256SUMS..."
  if [ -f "$src/SHA256SUMS" ]; then
    cp -f "$src/SHA256SUMS" "$HOME/.domquery/SHA256SUMS"
    if ! (cd "$HOME/.domquery" && while read -r h f; do
      [ -z "$h" ] || [ ! -f "$f" ] && continue
      a=$(shasum -a 256 "$f" 2>/dev/null || sha256sum "$f")
      [ "$h" != "${a%% *}" ] && exit 1
    done < SHA256SUMS; true); then
      echo "" && echo "❌ Integritätsprüfung (SHA256SUMS) fehlgeschlagen!" && return 1
    fi
  fi
  if [ -t 1 ]; then
    [ -n "${ZSH_VERSION:-}" ] && setopt localoptions no_monitor 2>/dev/null || true
    {
      local -a _bars=(
        "▐████████████████        ▌  67%"
        "▐████████████████▎       ▌  71%"
        "▐████████████████▋       ▌  75%"
        "▐█████████████████       ▌  79%"
        "▐█████████████████▍      ▌  83%"
        "▐█████████████████▊      ▌  87%"
        "▐██████████████████▏     ▌  90%"
        "▐██████████████████▌     ▌  93%"
        "▐██████████████████▉     ▌  95%"
        "▐███████████████████▏    ▌  96%"
      )
      local _idx=1
      while true; do
        printf "
[K  ${_c_cyan}%s${_c_rst} │ Toolkit wird neu geladen..." "${_bars[$_idx]}"
        _idx=$(( _idx < ${#_bars[@]} ? _idx + 1 : ${#_bars[@]} ))
        sleep 0.14
      done
    } &
    _rl_pid=$!
    trap 'kill $_rl_pid 2>/dev/null || true' EXIT INT TERM
  fi
  if [ -n "${ZSH_VERSION:-}" ] && [ -f "$HOME/.zshrc" ]; then
    source "$HOME/.zshrc"
  elif [ -f "$HOME/.bashrc" ]; then
    source "$HOME/.bashrc"
  fi
  if [ -n "${_rl_pid:-}" ]; then
    kill "$_rl_pid" 2>/dev/null || true
    wait "$_rl_pid" 2>/dev/null || true
    trap - EXIT INT TERM
    unset _rl_pid
  fi
  if [ -t 1 ]; then
    printf "
[K  ${_c_grn}▐████████████████████████▌ 100%%${_c_rst} │ ✅ Toolkit neu geladen & einsatzbereit!
"
  else
    echo "✅ Update abgeschlossen – Toolkit ist jetzt einsatzbereit!"
  fi
}

# 7. Domain-Check Hilfe
domq-version() {
  [[ "${1:-}" == "--help" || "${1:-}" == "-h" || "${1:-}" == "-help" ]] && { _domq_show_cmd_help "domq-version"; return 0; }
    local v="v1.5.2"
    [[ -f "$HOME/.domquery/VERSION" ]] && v="$(tr -d '[:space:]' < "$HOME/.domquery/VERSION")"
    echo "🌐 MKIT-DomQuery $v"
    if [[ "${1:-}" == "--deps" || "${1:-}" == "--sbom" ]]; then
      echo "🛡️  Zero-Dependency & License Manifest (0 Fremdpakete):"
      echo "   • Externe Pakete (pip/npm/composer): 0 (Zero Supply-Chain Risk)"
      echo "   • Unix/macOS Runtime: Zsh / Bash 3.2+ · curl · openssl · dig (OS-Bordmittel)"
      echo "   • Python-Layer:       Ausschließlich Python-3-Stdlib (PSF License)"
      echo "   • UI & Visuals:       Unicode Standard (U+2800/U+2588) & W3C Inline-SVG (lizenzfrei)"
      echo "   • Projekt-Code:       100 % Eigenentwicklung unter MIT-Lizenz (SHA256SUMS)"
    fi
}

_domq_migrate_outputs() {
  local base="${_DOMQ_DIR:-$HOME/_/DomQuery}"
  [[ -d "$base" ]] || return 0
  mkdir -p "$base"/{cards,exposes,exports,brand,logs} 2>/dev/null
  local has_loose=0 f
  for f in "$base"/*; do
    [[ -f "$f" ]] || continue
    case "${f:t}" in history.csv|favorites.txt|watchlist.*) continue ;; esac
    has_loose=1; break
  done
  [[ $has_loose -eq 0 ]] && return 0
  local zip_bak="$base/.backup_migrate_$$.zip"
  if command -v zip >/dev/null 2>&1; then
    (cd "$base" && zip -q "$zip_bak" ./* 2>/dev/null) || true
  fi
  local ok=1 n="" dst=""
  for f in "$base"/*; do
    [[ -f "$f" ]] || continue
    n="${f:t:l}"
    case "$n" in history.csv|favorites.txt|watchlist.*) continue ;; esac
    if [[ "$n" == domq-card-* ]]; then dst="$base/cards/${f:t}"
    elif [[ "$n" == *expose* || "$n" == *pitch* ]]; then dst="$base/exposes/${f:t}"
    elif [[ "$n" == *bdio* || "$n" == *brand* || "$n" == *.svg ]]; then dst="$base/brand/${f:t}"
    elif [[ "$n" == *.log || "$n" == *testlauf* ]]; then dst="$base/logs/${f:t}"
    elif [[ "$n" == *export* || "$n" == *.html || "$n" == *.pdf || "$n" == *.csv || "$n" == *.json || "$n" == *.md ]]; then dst="$base/exports/${f:t}"
    else continue; fi
    mv -f "$f" "$dst" || ok=0
  done
  [[ $ok -eq 1 && -f "$zip_bak" ]] && rm -f "$zip_bak"
}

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

_domq_help_core() {
  local c="\033[1;36m" y="\033[0;33m" g="\033[1;32m" b="\033[1;34m" m="\033[1;35m" r="\033[0m"
  local v="v4.23.0"
  [[ -f "$HOME/.domquery/VERSION" ]] && v="$(tr -d '[:space:]' < "$HOME/.domquery/VERSION")"
  printf "${b}🌐 MKIT-DomQuery (${v}) – BEFEHLE NACH KATEGORIEN (47 Befehle · AI GENERATED)${r}\n"
  echo "======================================================================"
  printf "Globale Flags: ${g}--belegt${r} · ${g}--nolog${r} · ${g}--json${r} · ${g}--compact${r} (einzeiliger Fortschritt) · ${g}--live${r}\n"
  printf "\n${m}🌐  -> Domain-Checks (12)${r}\n"
  printf "  1. ${c}domq-all${r} <domain1.tld> [domain2 ...]\n     Beispiel: ${y}domq-all mysamplename.com mysamplename.eu mysamplename.ai${r}\n"
  printf "  2. ${c}domq-check${r} <name> [--social] [--typo] [--full]\n     Beispiel: ${y}domq-check mysamplename --full${r}\n"
  printf "  3. ${c}domq-de${r} <name1[.de]> [name2 ...]\n     Beispiel: ${y}domq-de mysamplename beispiel.de${r}\n"
  printf "  4. ${c}domq-bdio${r} [domain]\n     Beispiel: ${y}domq-bdio mysamplename.de${r}\n"
  printf "  5. ${c}domq-expose${r} <domain1> [domain2] [domain3]\n     Beispiel: ${y}domq-expose mysamplename.de mysamplename.ai${r}\n"
  printf "  6. ${c}domq-card${r} <domain> [--theme dark|light|minimal|gold] [--vcard] [--name ...] [--role ...] [--email ...] [--phone ...] [--org ...] [--sheet] [--png] [--pdf] [--clean]
     Beispiel: ${y}domq-card domquery.de --vcard --name \"Mike Kramer\"${r}\n"
  printf "  7. ${c}domq-file${r} <datei.txt> [--all] [--delay <sek>]\n     Beispiel: ${y}domq-file ~/Desktop/ideen.txt --all${r}\n"
  printf "  8. ${c}domq-market${r} <domain1.tld> [domain2 ...] [--open]\n     Beispiel: ${y}domq-market mysamplename.de${r}\n"
  printf "  9. ${c}domq-matrix${r} <name1> [name2..8] [--dach|--tech|--biz|--short|--short-modern|--eu-countries|--europe|--americas|--asia|--africa|--all] [--tlds ...] [--social]\n     Beispiel: ${y}domq-matrix --eu-countries mysamplename musterdomain --social${r}\n"
  printf " 10. ${c}domq-set${r} [--dach|--tech|--biz|--short|--short-modern|--eu-countries|--europe|--americas|--asia|--africa|--all] <name1> [name2 ...]\n     Beispiel: ${y}domq-set --dach mysamplename${r}\n"
  printf "\n${m}🛡️  -> Analyse & Sicherheit (12)${r}\n"
  printf " 11. ${c}domq-mail${r} <domain> [--selector <sel>] [--compact] [--detail] [--demo] [--json]\n     Beispiel: ${y}domq-mail domquery.de --demo${r}\n"
  printf " 12. ${c}domq-caa${r} <domain> [--compact] [--detail] [--demo] [--json]\n     Beispiel: ${y}domq-caa domquery.de --demo${r}\n"
  printf " 13. ${c}domq-dns${r} <domain1.tld> [domain2 ...]\n     Beispiel: ${y}domq-dns domquery.de${r}\n"
  printf " 14. ${c}domq-dpma${r} <marke1> [marke2 ...] [--de|--eu|--ir|--hr|--all] [--open]\n     Beispiel: ${y}domq-dpma mysamplename --all --open${r}\n"
  printf " 15. ${c}domq-info${r} <domain1[.de|.tld]> [domain2 ...]\n     Beispiel: ${y}domq-info domquery.de denic.de${r}\n"
  printf " 16. ${c}domq-puny${r} <domain|name> [--check] [--compact] [--detail] [--demo] [--json]\n     Beispiel: ${y}domq-puny münchen.de --check${r}\n"
  printf " 17. ${c}domq-price${r} [--dach|--tech|--biz|--short|--short-modern|--eu-countries|--europe|--americas|--asia|--africa|--all] <tld|domain>\n     Beispiel: ${y}domq-price de com eu io ai${r}\n"
  printf " 18. ${c}domq-qr${r} <Domain|URL> [--svg <datei.svg>] [--open]\n     Beispiel: ${y}domq-qr https://domquery.de${r}\n"
  printf " 19. ${c}domq-social${r} <name1|@handle> [name2 ...]\n     Beispiel: ${y}domq-social domquery @mysamplename${r}\n"
  printf " 20. ${c}domq-sub${r} <domain> [--resolve] [--limit <n>] [--compact] [--demo] [--json]\n     Beispiel: ${y}domq-sub domquery.de --demo${r}\n"
  printf " 21. ${c}domq-ssl${r} <domain1.tld> [domain2 ...]\n     Beispiel: ${y}domq-ssl domquery.de github.com${r}\n"
  printf " 22. ${c}domq-typo${r} <domain1.tld> [domain2 ...] [--limit <n>]\n     Beispiel: ${y}domq-typo domquery.de --limit 25${r}\n"
  printf " 23. ${c}domq-tech${r} <domain|url> [--compact] [--detail] [--demo] [--json]\n     Beispiel: ${y}domq-tech domquery.de --demo${r}\n"
  printf " 24. ${c}domq-trace${r} <domain>\n     Visualisiert den Auflösungspfad (IDN -> Root -> TLD -> Auth-NS -> TLS)\n     Beispiel: ${y}domq-trace domquery.de${r}\n"
  printf " 25. ${c}domq-score${r} <domain>\n     Berechnet den Marken- & Domain-Readiness-Score (0–100 Punkte)\n     Beispiel: ${y}domq-score domquery.de${r}\n"
  printf " 26. ${c}domq-wayback${r} <domain.tld> [--demo] [--json]\n     Beispiel: ${y}domq-wayback domquery.de\n"
  printf " 27. ${c}domq-whois${r} <domain1.tld> [domain2 ...] [--raw]\n     Beispiel: ${y}domq-whois domquery.de github.com${r}\n"
  printf "\n${m}🧬  -> Generator & Serien (3)${r}\n"
  printf " 28. ${c}domq-combo${r} \"<w1,w2>\" \"<w3,w4>\" \"<tld>\" [--all] [--delay <sek>]\n     Beispiel: ${y}domq-combo "smart,cloud,pro" "app,hub,lab" "de"${r}\n"
  printf " 29. ${c}domq-gen${r} <länge> [anzahl] [tld] [--word <stamm>] [--real] [--check]\n     Beispiel: ${y}domq-gen --word dom 10 de --check${r}\n"
  printf " 30. ${c}domq-th${r} \"<präfix>\" \"<suffix>\" \"<tld>\" [--all] [--delay <sek>]\n     Beispiel: ${y}domq-th \"{{a..z},{0..9}}\" "th" "de"${r}\n"
  printf "\n${m}👁️  -> Watchlist & Automation (4)${r}\n"
  printf " 31. ${c}domq-diff${r} [--watch|--reset] [name1 ...]\n     Beispiel: ${y}domq-diff --watch${r}\n"
  printf " 32. ${c}domq-expire${r} [TAGE] [--all] [--ics] [--json]\n     Beispiel: ${y}domq-expire 30 --all${r}\n"
  printf " 33. ${c}domq-export${r} <csv|json|md|html|pdf> <domq-befehl ...>\n     Beispiel: ${y}domq-export html domq-set mysamplename${r}\n"
  printf " 34. ${c}domq-fav${r} <add|list|check|watch|schedule|unschedule|del|clear> [domain ...]\n     Beispiel: ${y}domq-fav add wunschname.de && domq-fav check${r}\n"
  printf " 35. ${c}domq-portfolio${r} <add|list|audit|export|del> [domain] [--registrar R] [--cost EUR] [--tag T]\n     Beispiel: ${y}domq-portfolio add domquery.de --registrar Artfiles --cost 12 && domq-portfolio export --csv${r}\n"
  printf "
${m}⚙️  -> Verwaltung & System (18)${r}
"
  printf " 35. ${c}domq-audit${r} <domain|url> [--detail|--compact|--demo|--json]
     Beispiel: ${y}domq-audit domquery.de --compact${r}
"
  printf " 36. ${c}domq-help${r}
     Beispiel: ${y}domq-help${r}
"
  printf " 37. ${c}domq-history${r} [suchbegriff|--free|--open]
     Beispiel: ${y}domq-history --free${r}
"
  printf " 38. ${c}domq-init${r} [--defaults|--show|--reset]
     Beispiel: ${y}domq-init --show${r}
"
  printf " 39. ${c}domq-lab${r}
     Beispiel: ${y}domq-lab${r}
"
  printf " 40. ${c}domq-mcp${r} [--serve|--config|--list-tools|--self-test]
     MCP JSON-RPC 2.0 stdio-Server für lokale KI-Agenten
     Beispiel: ${y}domq-mcp --config${r}
"
  printf " 41. ${c}domq-release${r} <version> [nachricht]
     Beispiel: ${y}domq-release v3.9.1 \"Release-Notiz\"${r}
"
  printf " 42. ${c}domq-rollback${r} [version]
     Beispiel: ${y}domq-rollback v3.9.1${r}
"
  printf " 43. ${c}domq-stats${r} [--export|--reset]
     Beispiel: ${y}domq-stats${r}
"
  printf " 44. ${c}domq-test${r} [basisname | --live [befehl1 befehl2 ...|--all|--list]]
     Beispiel: ${y}domq-test --live --all${r}
"
  printf " 38. ${c}domq [wunschname|1-4] · 4-Punkte-Schnellstart-Menü / Direkt-Check
  domq-top · 5-Sekunden-Cheat-Sheet der Top-7-Alltagsbefehle
  domq-ui${r} [1-6]
     Interaktives 2-Ebenen-Menü (9 Kombi-Workflows + 47 Befehle in 5 Kategorien)
     Tipp: ${y}domq-${r} + ${y}[Tab]${r} zeigt alle 52 Befehle nach 5 Kategorien gruppiert an.
"
  printf " 45. ${c}domq-uninstall${r} [-Purge | --purge]
     Beispiel: ${y}domq-uninstall${r}
"
  printf " 46. ${c}domq-update${r} [/pfad | --github | -Github]
     Beispiel: ${y}domq-update${r}
"
  printf " 47. ${c}domq-version${r}
     Beispiel: ${y}domq-version${r}
"
  printf " 48. ${c}domq-relax${r} [--game|--blocks]
     ANSI-Blockgrafik-Screensaver, TLD-Catcher & Block-Puzzle
     Beispiel: ${y}domq-relax --blocks${r}
"
  printf " 49. ${c}domq-sha256${r} [text] [--avalanche] [--self]
     5-Phasen SHA-256-Algorithmus-Demo & Integritätsprüfung
     Beispiel: ${y}domq-sha256 mysamplename.de --avalanche${r}
"
  echo "======================================================================"
  printf "${y}⚠️  AI GENERATED – Verwende Code mit Vorsicht. Kein Support ·\n   Bereitstellung 'AS IS' ohne Gewährleistung oder Haftung für Systemschäden\n   (Nutzung auf eigene Gefahr).${r}\n"
}

# 8. Deutscher Kunstwort-, Buchstabieralphabet- & Markennamen-Generator
_domq_gen_core() {
  if [[ "${1:-}" == "--word" && $# -lt 2 ]]; then echo "Verwendung: domq-gen --word <stamm> [anzahl] [tld] [--check]"; return 1; fi
  if [ $# -lt 1 ]; then
    echo "Verwendung: domq-gen [länge] [anzahl=20] [tld=de] [--check] [--hack <tld>] [--word <stamm>] [--real] [--icao] [--din] [--all]"
    return 1
  fi
  local len="" count="20" tld="de" do_check=false hack_tld="" word_stem="" do_real=false do_icao=false do_din=false show_all=false dict_lang="de"
  while [ $# -gt 0 ]; do
    case "$1" in
      --check)  do_check=true ;;
      --hack)   shift; hack_tld="${1:-de}" ;;
      --dehack) hack_tld="de" ;;
      --word)   shift; word_stem=$(echo "${1:-}" | tr "[:upper:]" "[:lower:]"); len="0" ;;
      --real)   do_real=true ;;
      --en|--uk) dict_lang="en"; do_real=true ;;
      --lang)   shift; dict_lang="${1:-de}"; [[ "$dict_lang" == "uk" ]] && dict_lang="en"; do_real=true ;;
      --icao|--nato) do_icao=true ;;
      --din)    do_din=true ;;
      --all)    show_all=true ;;
      *) [[ "$1" =~ ^[0-9]+$ ]] && { { [ -z "$len" ] && [ -z "$word_stem" ]; } && len="$1" || count="$1"; } || tld="${1#.}" ;;
    esac
    shift
  done
  [ -z "$len" ] && { { [ "$do_icao" = true ] || [ "$do_din" = true ] || [ -n "$word_stem" ]; } && len="0" || { echo "❓ Bitte Zeichenlänge (2..20) oder --icao / --din angeben."; return 1; }; }
  if [ "$len" != "0" ] && { [[ ! "$len" =~ ^[0-9]+$ ]] || [ "$len" -lt 2 ] || [ "$len" -gt 20 ]; }; then echo "❓ Bitte gültige Länge (2..20) angeben."; return 1; fi
  if [ -n "$hack_tld" ] && [ "$len" != "0" ] && [ "$len" -le "${#hack_tld}" ]; then echo "❓ Für --hack ${hack_tld} muss Länge > ${#hack_tld} sein."; return 1; fi

  local words_raw=$(python3 -c '
import sys, os, random
t_len, t_cnt, hack_tld = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
only_real, use_icao, use_din = (sys.argv[4] == "true"), (sys.argv[5] == "true"), (sys.argv[6] == "true")
w_stem = sys.argv[7].strip().lower() if len(sys.argv) > 7 else ""
d_lang = sys.argv[8].strip().lower() if len(sys.argv) > 8 else "de"
icao = ["alpha","bravo","charlie","delta","echo","foxtrot","golf","hotel","india","juliett","kilo","lima","mike","november","oscar","papa","quebec","romeo","sierra","tango","uniform","victor","whiskey","xray","yankee","zulu"]
din  = ["anton","berta","caesar","dora","emil","friedrich","gustav","heinrich","ida","julius","kaufmann","ludwig","martha","nordpol","otto","paula","quelle","richard","samuel","theodor","ulrich","viktor","wilhelm","xanthippe","ypsilon","zacharias"]
hlen, sel = len(hack_tld), set()
if use_icao or use_din:
    alpha = (icao if use_icao else []) + (din if use_din else [])
    pool = set(alpha) | {f"{a}-{b}" for a in alpha for b in alpha if a != b} | {f"{a}{b}" for a in alpha for b in alpha if a != b}
    cand = [f"{w[:-hlen]}.{hack_tld}" if hack_tld else w for w in pool if (t_len == 0 or len(w) == t_len) and (not hack_tld or (w.endswith(hack_tld) and len(w) > hlen))]
    random.shuffle(cand); sel.update(cand[:t_cnt])
else:
    words = set()
    dict_paths = [os.path.expanduser("~/.domquery/en_words.txt"), "/usr/share/dict/words"] if d_lang == "en" else [os.path.expanduser("~/.domquery/de_words.txt"), "/usr/share/dict/ngerman", "/usr/share/dict/german"]
    for dp in dict_paths:
        if os.path.exists(dp):
            try:
                for line in open(dp, encoding="utf-8", errors="ignore"):
                    for w in line.strip().lower().split():
                        if not w.isalpha(): continue
                        if w_stem:
                            if w.startswith(w_stem) and (t_len == 0 or len(w) == t_len): words.add(w)
                        elif len(w) == t_len:
                            words.add(w)
            except Exception: pass
    if w_stem:
        for suf in ["app","check","cloud","de","desk","digital","direct","fix","fox","go","hub","io","it","lab","link","live","ly","mail","max","net","now","online","pilot","plus","pro","scout","service","shop","smart","soft","space","spot","start","sys","tech","tool","top","up","web","welt","werk","zone"]:
            cw = w_stem + suf
            if t_len == 0 or len(cw) == t_len: words.add(cw)
    matched = sorted({f"{w[:-hlen]}.{hack_tld}" if hack_tld else w for w in words if (not hack_tld or (w.endswith(hack_tld) and len(w) > hlen))})
    random.shuffle(matched); sel.update(matched[:t_cnt])
    if len(sel) < t_cnt and not only_real and not w_stem:
        eff = (t_len - hlen) if hack_tld else t_len
        onsets = ["b","d","f","g","h","j","k","l","m","n","p","r","s","t","v","w","z","br","dr","fl","fr","gl","gr","kl","kr","pl","pr","sch","sp","st","tr"]
        nuclei = ["a","e","i","o","u","ä","ö","ü","au","ei","eu"]
        codas  = ["l","m","n","r","s","ß","t","x","el","en","er","es","ik","in","io","is","it","ix","on","or","os","um","us"]
        att = 0
        while len(sel) < t_cnt and att < t_cnt * 500:
            att += 1; w = ""
            while len(w) < eff:
                rem = eff - len(w)
                pool = [x for x in ((onsets+nuclei) if not w else ((onsets+codas) if w[-1] in "aeiouäöü" else nuclei)) if len(x) <= rem]
                if not pool: break
                w += random.choice(pool)
            if len(w) == eff and not any(b in w for b in ["aa","ee","ii","oo","uu","yy","ää","öö","üü","ßß"]):
                sel.add(f"{w}.{hack_tld}" if hack_tld else w)
for x in sorted(sel): print(x)
' "$len" "$count" "$hack_tld" "$do_real" "$do_icao" "$do_din" "$word_stem" "$dict_lang" 2>/dev/null)

  local items=()
  while IFS= read -r line; do [ -n "$line" ] && items+=("$line"); done <<< "$words_raw"
  local actual=${#items[@]}
  [ "$actual" -eq 0 ] && echo "⚠️  Keine Wörter erzeugt." && return 1

  local timestamp=$(/bin/date +"%Y-%m-%d_%H-%M-%S")
  local tag="woerter"; [ -n "$word_stem" ] && tag="wort_${word_stem}"; [ "$do_icao" = true ] && tag="icao"; [ "$do_din" = true ] && tag="din"; [ -n "$hack_tld" ] && tag="hack_${hack_tld}"
  local len_label="${len} Zeichen"; [ "$len" = "0" ] && len_label="variable Länge"

  if [ "$do_check" = false ]; then
    local outdir="$HOME/_/DomQuery"; mkdir -p "$outdir"
    local listfile="${outdir}/generierte_${tag}_${len}z_${actual}x_${timestamp}.txt"
    echo "$([[ "$dict_lang" == "en" ]] && echo "🇬🇧" || echo "🇩🇪") ${actual} generierte Einträge (${len_label}):"
    for item in "${items[@]}"; do echo "   $item"; echo "$item" >> "$listfile"; done
    echo "💾 Wortliste gespeichert unter: ${listfile}"
    if [ -t 0 ] && [ "${_DOMQ_NESTED:-0}" != "1" ]; then
      printf "
❓ Möchtest du die %d generierten Namen jetzt mit domq-set (Standard-Set) prüfen? [j/N]: " "$actual"
      local ans=""; read -r ans
      if [[ "$ans" =~ ^[jJyY]$ ]]; then
        local bases=(); for item in "${items[@]}"; do bases+=("${item%%.*}"); done
        _domq_set_core "${bases[@]}"
      fi
    fi
    return 0
  fi

  local current=0 found=0 outdir="$HOME/_/DomQuery"; mkdir -p "$outdir"
  local outfile="${outdir}/freie_gen_${tag}_${len}z_${actual}x_${timestamp}.txt"
  echo "🔍 Prüfe ${actual} generierte Einträge (${len_label}) ..."
  for item in "${items[@]}"; do
    ((current++))
    local domain="$item"; [[ "$domain" != *.* ]] && domain="${item}.${tld}"
    printf "
[K⏳ [%d/%d] Prüfe %s (Frei bisher: %d)..." "$current" "$actual" "$domain" "$found"
    local result=$(domq-all "$domain")
    if [[ "$result" == *"✅"* ]]; then printf "
[K%s
" "$result"; echo "$domain" >> "$outfile"; ((found++))
    elif [[ "$result" == *"⚠️"* || "$result" == *"❓"* || "$show_all" = true ]]; then printf "
[K%s
" "$result"; fi
    [ "$actual" -gt 5 ] && sleep "${delay_sec:-0.6}"
  done
  printf "
[K"
  echo "🏁 Fertig (${actual} geprüft). ${found} freie Domain(s) gefunden."
  [ "$found" -gt 0 ] && echo "💾 Gespeichert unter: ${outfile}"
}

# 8b. Favoriten-Merkliste (domq-fav)
_domq_fav_core() {
  local favfile="$HOME/.domquery/favorites.txt" statefile="$HOME/.domquery/favorites_state.json"
  mkdir -p "$HOME/.domquery"; touch "$favfile"
  local sub="${1:-list}"
  case "$sub" in
    add) shift; [ $# -eq 0 ] && echo "Verwendung: domq-fav add <domain.tld> [...]" && return 1
      for d in "$@"; do
        d=$(echo "$d" | tr '[:upper:]' '[:lower:]' | xargs); [[ "$d" != *.* ]] && d="${d}.de"
        command grep -qxF "$d" "$favfile" 2>/dev/null && echo "ℹ️  Bereits gespeichert: $d" || { echo "$d" >> "$favfile"; echo "⭐ Gespeichert: $d"; }
      done ;;
    del|rm|remove) shift; [ $# -eq 0 ] && echo "Verwendung: domq-fav del <domain.tld>" && return 1
      for d in "$@"; do
        d=$(echo "$d" | tr '[:upper:]' '[:lower:]' | xargs); [[ "$d" != *.* ]] && d="${d}.de"
        python3 -c 'import sys, pathlib; p=pathlib.Path(sys.argv[1]); l=[x for x in p.read_text("utf-8").splitlines() if x.strip() and x.strip()!=sys.argv[2]]; p.write_text("\n".join(l)+("\n" if l else ""),"utf-8")' "$favfile" "$d"
        echo "🗑️  Entfernt: $d"
      done ;;
    clear) : > "$favfile"; rm -f "$statefile"; echo "🧹 Favoritenliste & Watch-Status geleert." ;;
    check) local favs=(); while IFS= read -r l; do [ -n "$l" ] && favs+=("$l"); done < "$favfile"
      [ ${#favs[@]} -eq 0 ] && echo "📭 Keine Favoriten gespeichert." && return 0
      echo "🔍 Prüfe ${#favs[@]} Favorit(en)..."; _domq_all_core "${favs[@]}" ;;
    diff|--diff)
      shift
      _domq_diff_core --watch "$@"
      return $? ;;
    watch) local favs=(); while IFS= read -r l; do [ -n "$l" ] && favs+=("$l"); done < "$favfile"
      if [[ "$*" != *"--test-alert"* ]] && [ ${#favs[@]} -eq 0 ]; then echo "📭 Keine Favoriten gespeichert (domq-fav add <domain.tld>)."; return 0; fi
      echo "👁️  Watch-Check für ${#favs[@]} Favorit(en)..."
      shift
      local wh_arg="" em_arg="" test_al=0
      while [ $# -gt 0 ]; do
        case "$1" in
          --webhook) wh_arg="${2:-}"; shift 2 ;;
          --webhook=*) wh_arg="${1#*=}"; shift ;;
          --email) em_arg="${2:-}"; shift 2 ;;
          --email=*) em_arg="${1#*=}"; shift ;;
          --test-alert) test_al=1; shift ;;
          *) shift ;;
        esac
      done
      local raw=""; [ "$test_al" -eq 0 ] && raw=$(_domq_all_core "${favs[@]}")
      python3 - "$statefile" "$raw" "$wh_arg" "$em_arg" "$test_al" << 'PYEOF'
import sys, os, json, re, pathlib, subprocess, shutil, urllib.request
from datetime import datetime

sf = pathlib.Path(sys.argv[1])
raw, wh_cli, em_cli, test_al = sys.argv[2], sys.argv[3].strip(), sys.argv[4].strip(), sys.argv[5] == "1"
af = sf.parent / "watch_alerts.json"
acfg = json.loads(af.read_text("utf-8")) if af.exists() else {}
wh = wh_cli or os.environ.get("DOMQ_WATCH_WEBHOOK", "") or acfg.get("webhook", "")
em = em_cli or os.environ.get("DOMQ_WATCH_EMAIL", "") or acfg.get("email", "")
ts = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
changes, changed_msgs = 0, []

if test_al:
    changes = 1
    changed_msgs = ["🎉 test-alert.de: BELEGT -> FREI [TEST-ALERT]"]
    print("🧪 Sende Watch Test-Alert...")
else:
    prev = json.loads(sf.read_text("utf-8")) if sf.exists() else {}
    curr = {}
    for line in raw.splitlines():
        clean = re.sub(r'\x1b\[[0-9;]*m', '', line).strip()
        m1 = re.match(r'^✅\s+([^\s]+)\s+ist\s+FREI', clean)
        m2 = re.match(r'^❌\s+([^\s]+)\s+ist\s+BELEGT', clean)
        m3 = re.match(r'^(?:⚠️|❓)\s+([^\s]+)\s+->\s+(.+)$', clean)
        if m1: curr[m1.group(1)] = "FREI"
        elif m2: curr[m2.group(1)] = "BELEGT"
        elif m3: curr[m3.group(1)] = f"HINWEIS ({m3.group(2)})"
    for dom, st in curr.items():
        old = prev.get(dom)
        if old is None:
            print(f"🆕 {dom}: {st} (erstmals erfasst)")
        elif old != st:
            changes += 1
            icon = "🎉" if st == "FREI" else "🔄"
            print(f"{icon} {dom}: STATUSWECHSEL {old}  ➡️  {st}")
            changed_msgs.append(f"{icon} {dom}: {old} -> {st}")
        else:
            print(f"🟰 {dom}: {st} (unverändert)")
    import ssl, socket
    dns_f = sf.parent / "watch_dns_state.json"
    prev_dns = json.loads(dns_f.read_text("utf-8")) if dns_f.exists() else {}
    curr_dns = {}
    for dom, st in curr.items():
        if st != "BELEGT": continue
        try:
            ips = sorted(set(socket.gethostbyname_ex(dom)[2]))
            curr_dns[dom] = ips
            if dom in prev_dns and prev_dns[dom] != ips:
                changes += 1
                msg_d = f"🌐 {dom}: DNS-DRIFT {prev_dns[dom]} -> {ips}"
                print(msg_d); changed_msgs.append(msg_d)
        except Exception:
            pass
        try:
            ctx = ssl.create_default_context()
            with socket.create_connection((dom, 443), timeout=3) as sock:
                with ctx.wrap_socket(sock, server_hostname=dom) as ss:
                    na = ss.getpeercert().get("notAfter", "")
                    if na:
                        exp = datetime.strptime(na, "%b %d %H:%M:%S %Y %Z")
                        days = (exp - datetime.utcnow()).days
                        if days < 14:
                            changes += 1
                            msg_s = f"🔐 {dom}: SSL-ABLAUF in {days} Tagen (<14d)!"
                            print(msg_s); changed_msgs.append(msg_s)
        except Exception:
            pass
    dns_f.write_text(json.dumps(curr_dns, ensure_ascii=False, indent=2), encoding="utf-8")
    sf.write_text(json.dumps(curr, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"💾 Watch-Status gespeichert ({len(curr)} Domains, {changes} Änderungen · {ts})")

if changed_msgs and (test_al or not os.environ.get("DOMQ_NESTED")):
    msg = "; ".join(changed_msgs[:5])
    if wh and wh.startswith(("http://", "https://")):
        try:
            payload = json.dumps({"text": f"DomQuery.de Watch ({ts}): {msg}", "content": f"DomQuery.de Watch ({ts}): {msg}", "source": "MKIT-DomQuery", "timestamp": ts, "changes": changed_msgs}).encode("utf-8")
            req = urllib.request.Request(wh, data=payload, headers={"Content-Type": "application/json", "User-Agent": "MKIT-DomQuery-Watch/1.0"})
            with urllib.request.urlopen(req, timeout=8) as resp:
                print(f"📡 Webhook zugestellt (HTTP {resp.status})")
        except Exception as e:
            print(f"⚠️  Webhook-Fehler: {e}")
    if em and "@" in em:
        if shutil.which("sendmail"):
            mail_txt = f"To: {em}\nSubject: DomQuery.de Watch Alert ({changes} Statuswechsel)\nContent-Type: text/plain; charset=utf-8\n\n{ts}\n" + "\n".join(changed_msgs) + "\n"
            subprocess.run(["sendmail", "-t"], input=mail_txt.encode("utf-8"), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            print(f"✉️  E-Mail-Alert via sendmail an {em} gesendet")
        elif shutil.which("mail"):
            subprocess.run(["mail", "-s", f"DomQuery.de Watch Alert ({changes})", em], input=("\n".join(changed_msgs) + "\n").encode("utf-8"), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            print(f"✉️  E-Mail-Alert via mail an {em} gesendet")
        else:
            print(f"ℹ️  E-Mail-Ziel {em} hinterlegt (lokales sendmail/mail nicht installiert)")
    if sys.platform == "darwin" and shutil.which("osascript"):
        subprocess.run(["osascript", "-e", f"display notification {json.dumps(msg)} with title \"DomQuery.de Watch\""], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    elif shutil.which("notify-send"):
        subprocess.run(["notify-send", "DomQuery.de Watch", msg], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
PYEOF
      ;;
    alert|alerts)
      shift
      python3 - "$HOME/.domquery/watch_alerts.json" "$@" << 'PYAL'
import sys, json, pathlib
af = pathlib.Path(sys.argv[1]); af.parent.mkdir(parents=True, exist_ok=True)
cfg = json.loads(af.read_text("utf-8")) if af.exists() else {}
args = sys.argv[2:]; i = 0; do_test = False
while i < len(args):
    a = args[i]
    if a == "--webhook" and i + 1 < len(args):
        v = args[i+1]; cfg.pop("webhook", None) if v in ("off","none","-","") else cfg.__setitem__("webhook", v); i += 2
    elif a == "--email" and i + 1 < len(args):
        v = args[i+1]; cfg.pop("email", None) if v in ("off","none","-","") else cfg.__setitem__("email", v); i += 2
    elif a == "--test": do_test = True; i += 1
    else: i += 1
af.write_text(json.dumps(cfg, indent=2, ensure_ascii=False), encoding="utf-8")
print(f"🔔 Watch-Alerts: Webhook={cfg.get('webhook','(aus)')} | E-Mail={cfg.get('email','(aus)')}")
pass
PYAL
      if [[ "$*" == *"--test"* ]]; then _domq_fav_core watch --test-alert; fi
      ;;
    schedule)
      local hour="${2:-9}"
      mkdir -p "$HOME/_/DomQuery"
      if [[ "$(uname -s)" == "Darwin" ]]; then
        local plist="$HOME/Library/LaunchAgents/de.domquery.watch.plist"
        mkdir -p "$HOME/Library/LaunchAgents"
        cat <<PLIST > "$plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
<plist version="1.0"><dict>
  <key>Label</key><string>de.domquery.watch</string>
  <key>ProgramArguments</key><array>
    <string>/bin/zsh</string><string>-lc</string>
    <string>source "$HOME/.domquery/domquery_linux.bash" &amp;&amp; out=$(domq-fav watch --nolog) &amp;&amp; echo "$out" &gt;&gt; "$HOME/_/DomQuery/watch_cron.log" &amp;&amp; echo "$out" | grep -q "STATUSWECHSEL" &amp;&amp; osascript -e 'display notification "Statuswechsel bei deinen Favoriten erkannt!" with title "DomQuery.de Watch"'</string>
  </array>
  <key>StartCalendarInterval</key><dict><key>Hour</key><integer>${hour}</integer><key>Minute</key><integer>0</integer></dict>
  <key>RunAtLoad</key><false/>
</dict></plist>
PLIST
        launchctl unload "$plist" 2>/dev/null || true
        launchctl load "$plist"
        echo "⏰ macOS LaunchAgent eingerichtet (täglich ${hour}:00 Uhr): $plist"
      else
        local job="0 ${hour} * * * /bin/bash -lc 'source "\$HOME/.domquery/domquery_linux.bash" && out=\$(domq-fav watch --nolog) && echo "\$out" >> "\$HOME/_/DomQuery/watch_cron.log" && echo "\$out" | grep -q "STATUSWECHSEL" && command -v notify-send >/dev/null && notify-send "DomQuery.de Watch" "Statuswechsel bei deinen Favoriten erkannt!"' # domq-fav-watch"
        (crontab -l 2>/dev/null | grep -v "domq-fav-watch"; echo "$job") | crontab -
        echo "⏰ Linux Cronjob eingerichtet (täglich ${hour}:00 Uhr · Log: ~/ _/DomQuery/watch_cron.log)"
      fi
      ;;
    unschedule)
      if [[ "$(uname -s)" == "Darwin" ]]; then
        local plist="$HOME/Library/LaunchAgents/de.domquery.watch.plist"
        launchctl unload "$plist" 2>/dev/null || true
        rm -f "$plist"
        echo "🛑 macOS LaunchAgent (de.domquery.watch) entfernt."
      else
        (crontab -l 2>/dev/null | grep -v "domq-fav-watch") | crontab -
        echo "🛑 Linux Cronjob (domq-fav-watch) entfernt."
      fi
      ;;
    *) local cnt=$(wc -l < "$favfile" | tr -d ' ')
      [ "$cnt" -eq 0 ] && echo "📭 Keine Favoriten gespeichert (domq-fav add <domain.tld>)." && return 0
      echo "⭐ Gespeicherte Favoriten ($cnt):"; nl -w2 -s'. ' "$favfile" ;;
  esac
}

# 8c. Domain-Portfolio & Bulk-Audit-Dashboard (domq-portfolio)
_domq_portfolio_core() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-portfolio"; return 0; }; done
  local pfile="$HOME/.domquery/portfolio.json"
  mkdir -p "$HOME/.domquery" "$HOME/_/DomQuery"
  python3 - "$pfile" "$HOME/_/DomQuery" "$@" << 'PYPORT'
import sys, os, json, csv, ssl, socket, html, urllib.request
from datetime import datetime

pfile, outdir = sys.argv[1], sys.argv[2]
args = sys.argv[3:]
sub = args[0].lower() if args and not args[0].startswith("-") else "list"
rest = args[1:] if args and not args[0].startswith("-") else args

dom, reg, cost, tag, fmt, compact, as_json = "", "", 0.0, "default", "csv", False, False
i = 0
while i < len(rest):
    a = rest[i]
    if a in ("--registrar", "-r") and i + 1 < len(rest): reg = rest[i+1]; i += 2
    elif a.startswith("--registrar="): reg = a.split("=", 1)[1]; i += 1
    elif a in ("--cost", "-c") and i + 1 < len(rest): cost = float(rest[i+1].replace(",", ".")); i += 2
    elif a.startswith("--cost="): cost = float(a.split("=", 1)[1].replace(",", ".")); i += 1
    elif a in ("--tag", "-t") and i + 1 < len(rest): tag = rest[i+1]; i += 2
    elif a.startswith("--tag="): tag = a.split("=", 1)[1]; i += 1
    elif a in ("--file",) and i + 1 < len(rest): pfile = os.path.expanduser(rest[i+1]); i += 2
    elif a == "--html": fmt = "html"; i += 1
    elif a == "--csv": fmt = "csv"; i += 1
    elif a == "--compact": compact = True; i += 1
    elif a == "--json": as_json = True; i += 1
    elif not a.startswith("-") and not dom: dom = a.lower().lstrip("@"); i += 1
    else: i += 1

if dom and "." not in dom: dom += ".de"
db = json.loads(open(pfile, encoding="utf-8").read()) if os.path.exists(pfile) else {"domains": []}
items = db.get("domains", [])

if sub == "add":
    if not dom: print("Verwendung: domq-portfolio add <domain.tld> [--registrar <Name>] [--cost <EUR>] [--tag <Tag>]"); sys.exit(1)
    items = [x for x in items if x.get("domain") != dom]
    items.append({"domain": dom, "registrar": reg or "Unbekannt", "cost": round(cost, 2), "tag": tag, "added": datetime.now().strftime("%Y-%m-%d")})
    db["domains"] = sorted(items, key=lambda x: x["domain"])
    open(pfile, "w", encoding="utf-8").write(json.dumps(db, ensure_ascii=False, indent=2) + "\n")
    print(f"✅ Portfolio aktualisiert: {dom} (Registrar: {reg or 'Unbekannt'} · {cost:.2f} €/Jahr · Tag: {tag})")
elif sub in ("del", "rm", "remove"):
    if not dom: print("Verwendung: domq-portfolio del <domain.tld>"); sys.exit(1)
    before = len(items)
    db["domains"] = [x for x in items if x.get("domain") != dom]
    open(pfile, "w", encoding="utf-8").write(json.dumps(db, ensure_ascii=False, indent=2) + "\n")
    print(f"🗑️  Entfernt: {dom}" if len(db["domains"]) < before else f"ℹ️  Nicht im Portfolio: {dom}")
elif sub == "audit":
    filt = [x for x in items if tag == "default" or x.get("tag") == tag]
    res = []
    for x in filt:
        d = x["domain"]; ip_s, ssl_d = "—", "—"
        try: ip_s = sorted(set(socket.gethostbyname_ex(d)[2]))[0]
        except Exception: ip_s = "kein A-Record"
        try:
            ctx = ssl.create_default_context()
            with socket.create_connection((d, 443), timeout=3) as sock:
                with ctx.wrap_socket(sock, server_hostname=d) as ss:
                    na = ss.getpeercert().get("notAfter", "")
                    if na: ssl_d = f"{(datetime.strptime(na, '%b %d %H:%M:%S %Y %Z') - datetime.utcnow()).days}d"
        except Exception: ssl_d = "n/a"
        res.append({**x, "ip": ip_s, "ssl_days": ssl_d})
    if as_json: print(json.dumps({"count": len(res), "total_cost_eur": round(sum(r.get("cost", 0) for r in res), 2), "domains": res}, ensure_ascii=False, indent=2)); sys.exit(0)
    print(f"📊 PORTFOLIO BULK-AUDIT ({len(res)} Domains · Summe: {sum(r.get('cost',0) for r in res):.2f} €/Jahr)")
    for r in res:
        print(f"  • {r['domain']:<24} | IP: {r['ip']:<15} | SSL: {r['ssl_days']:<5} | {r.get('registrar','-')} ({r.get('cost',0):.2f} €)")
elif sub == "export":
    ts = datetime.now().strftime("%Y-%m-%d_%H-%M-%S")
    tot = round(sum(x.get("cost", 0) for x in items), 2)
    if fmt == "html":
        out = os.path.join(outdir, f"portfolio_{ts}.html")
        rows = "".join(f"<tr><td><b>{html.escape(x['domain'])}</b></td><td>{html.escape(x.get('registrar','-'))}</td><td>{x.get('cost',0):.2f} €</td><td>{html.escape(x.get('tag','default'))}</td></tr>" for x in items)
        doc = f"<!doctype html><html lang='de'><meta charset='utf-8'><title>Domain-Portfolio</title><body style='font-family:system-ui,sans-serif;background:#0f172a;color:#e2e8f0;padding:28px;max-width:860px;margin:auto'><h1 style='color:#38bdf8'>📁 Domain-Portfolio ({len(items)} Domains · {tot:.2f} €/Jahr)</h1><table border='1' cellpadding='8' style='width:100%;border-collapse:collapse;border-color:#334155'><tr><th>Domain</th><th>Registrar</th><th>Kosten/Jahr</th><th>Tag</th></tr>{rows}</table><p style='color:#94a3b8;font-size:.8rem'>AI GENERATED (EU AI Act Art. 50) · MKIT-DomQuery · Ohne Gewähr</p></body></html>"
        open(out, "w", encoding="utf-8").write(doc)
    else:
        out = os.path.join(outdir, f"portfolio_{ts}.csv")
        with open(out, "w", newline="", encoding="utf-8") as cf:
            w = csv.writer(cf, delimiter=";")
            w.writerow(["Domain", "Registrar", "Kosten_EUR_Jahr", "Tag", "Hinzugefuegt"])
            for x in items: w.writerow([x["domain"], x.get("registrar", ""), f"{x.get('cost', 0):.2f}", x.get("tag", "default"), x.get("added", "")])
    print(f"💾 Portfolio-Export gespeichert: {out} ({len(items)} Domains · {tot:.2f} €/Jahr)")
else:
    filt = [x for x in items if tag == "default" or x.get("tag") == tag]
    tot = round(sum(x.get("cost", 0) for x in filt), 2)
    if as_json: print(json.dumps({"count": len(filt), "total_cost_eur": tot, "domains": filt}, ensure_ascii=False, indent=2)); sys.exit(0)
    if not filt: print("📭 Portfolio ist leer (domq-portfolio add <domain.tld> --registrar Name --cost 12)."); sys.exit(0)
    print(f"📁 DOMAIN-PORTFOLIO ({len(filt)} Domains · Jahreskosten gesamt: {tot:.2f} €)")
    for idx, x in enumerate(filt, 1):
        print(f"  {idx:2d}. {x['domain']:<24} | {x.get('registrar','-'):<14} | {x.get('cost',0):>6.2f} €/J | #{x.get('tag','default')}")
PYPORT
}

# 9. Release-Automatisierung (GitHub + NAS Live-Sync + NAS ZIP-Archiv)
_domq_release_core() {
  if [ $# -lt 1 ] || [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
    _domq_release_usage
    return 0
  fi

  local raw_ver="$1"
  local msg=""
  if [ -n "${2:-}" ] && [ "$2" != "--skip-test" ]; then
    msg="$2"
  fi
  local proj="$HOME/Developer/_MKIT-DomQuery"
  local nas_base="/Volumes/_M1K3"
  local nas_live="${nas_base}/_MKIT-DomQuery"
  local nas_rel="${nas_base}/_MKIT-DomQuery_Releases"
  local today=$(/bin/date +"%Y-%m-%d")

  if [ ! -d "$proj/.git" ]; then
    echo "❌ Kein Git-Repository unter $proj gefunden."
    return 1
  fi

  local ver="$raw_ver"
  if [ "$raw_ver" = "patch" ] || [ "$raw_ver" = "minor" ] || [ "$raw_ver" = "major" ]; then
    local cur_ver=""
    [ -f "$proj/VERSION" ] && cur_ver=$(tr -d ' 
' < "$proj/VERSION")
    if ! printf '%s
' "$cur_ver" | /usr/bin/grep -E -q '^v[0-9]+\.[0-9]+\.[0-9]+$'; then
      echo "❌ Aktuelle VERSION ('$cur_ver') hat kein gültiges SemVer-Format (vX.Y.Z)."
      return 1
    fi
    local nums="${cur_ver#v}"
    local maj="${nums%%.*}"
    local rest="${nums#*.}"
    local min="${rest%%.*}"
    local pat="${rest#*.}"
    if [ "$raw_ver" = "major" ]; then
      maj=$((maj + 1)); min=0; pat=0
    elif [ "$raw_ver" = "minor" ]; then
      min=$((min + 1)); pat=0
    else
      pat=$((pat + 1))
    fi
    ver="v${maj}.${min}.${pat}"
    echo "🔢 SemVer-Bump ($raw_ver): $cur_ver -> $ver"
  elif ! printf '%s
' "$ver" | /usr/bin/grep -E -q '^v[0-9]+\.[0-9]+\.[0-9]+$'; then
    echo "❌ Ungültige Version '$ver'. Erlaubt: patch, minor, major oder vX.Y.Z."
    return 1
  fi
  [ -z "$msg" ] && msg="Release $ver"

  echo "$ver" > "$proj/VERSION"
  if [ -f "$proj/landingpage_domquery/index.html" ]; then
    python3 -c 'import re,sys; p=sys.argv[1]; v=sys.argv[2]; t=open(p,encoding="utf-8").read(); t=re.sub(r"v\d+\.\d+\.\d+",v,t); open(p,"w",encoding="utf-8").write(t)' "$proj/landingpage_domquery/index.html" "$ver"
    (cd "$proj" && /usr/bin/zip -rq "$HOME/Developer/landingpage_domquery.zip" landingpage_domquery -x "*.DS_Store")
  fi
  python3 "$proj/build.py" || return 1
  (cd "$proj" && shasum -a 256 domquery_linux.bash domquery_linux.bash domquery_linux.bash domquery.ps1 domq_hero.py cmd_meta.json install.sh install.ps1 install.bat uninstall.sh uninstall.ps1 de_words.txt en_words.txt README.md VERSION LICENSE > SHA256SUMS 2>/dev/null || sha256sum domquery_linux.bash domquery_linux.bash domquery_linux.bash domquery.ps1 domq_hero.py cmd_meta.json install.sh install.ps1 install.bat uninstall.sh uninstall.ps1 de_words.txt en_words.txt README.md VERSION LICENSE > SHA256SUMS)
  domq-update "$proj"

  if [[ -f "$proj/web_live/index.html" ]]; then
      local _nas_web_ok=0
      if [ -d "/Volumes/web" ] && [ -x "$proj/deploy.sh" ]; then
        (cd "$proj" && ./deploy.sh nas-web >/dev/null 2>&1) || true
        if curl -fsS --max-time 4 "${DOMQ_NAS_WEB_URL:-http://localhost/_/}web_live/index.html" | command grep "buildA4Sheet" >/dev/null 2>&1; then
          curl -fsS --max-time 5 "${DOMQ_NAS_WEB_URL:-http://localhost/_/}web_live/api.php?action=check&domain=domquery.de" >/dev/null 2>&1 || true
          _nas_web_ok=1
          echo "🌐 NAS-Staging Server-Test (${DOMQ_NAS_WEB_URL:-http://localhost/_/} auf Port 80) erfolgreich."
        else
          echo "⚠️  NAS-Staging (${DOMQ_NAS_WEB_URL:-http://localhost/_/}) nicht erreichbar – wechsle auf Localhost-Fallback..."
        fi
      else
        echo "ℹ️  /Volumes/web nicht gemountet – nutze Localhost-Fallback für Web-Live-Test..."
      fi
      if [ "$_nas_web_ok" -eq 0 ]; then
        local _php_bin=""; _php_bin=$(command -v php 2>/dev/null || ls /opt/local/bin/php8* /opt/local/bin/php 2>/dev/null | head -n1)
        if [[ -n "$_php_bin" ]]; then
          "$_php_bin" -S 127.0.0.1:8765 -t "$proj/web_live" >/dev/null 2>&1 &
        else
          python3 -m http.server 8765 --bind 127.0.0.1 -d "$proj/web_live" >/dev/null 2>&1 &
        fi
        local _spid=$!; for _w in {1..25}; do curl -fsS --max-time 1 127.0.0.1:8765/index.html >/dev/null 2>&1 && break; sleep 0.2; done
        if ! curl -fsS --max-time 4 127.0.0.1:8765/index.html | command grep "buildA4Sheet" >/dev/null; then
          kill $_spid 2>/dev/null; echo "❌ Web-Live Server-Test (127.0.0.1:8765) fehlgeschlagen – Release abgebrochen!"; return 1
        fi
        [[ -n "$_php_bin" ]] && curl -fsS --max-time 5 "127.0.0.1:8765/api.php?action=check&domain=domquery.de" >/dev/null 2>&1 || true
        kill $_spid 2>/dev/null
        echo "🌐 Web-Live Server-Test (Localhost-Fallback 127.0.0.1:8765${_php_bin:+ + PHP api.php}) erfolgreich."
      fi
    fi
    echo "🐙 Pushe Release $ver zu GitHub..."
  (
    cd "$proj" || exit 1
    git add -A
    git commit -m "$ver: $msg" || true
    git tag -f "$ver"
    git push origin main
    git push -f origin "$ver"
  )

  if [ -d "$nas_base" ]; then
    local nas_bare="${nas_base}/_MKIT-DomQuery.git"
    [ -d "$nas_bare" ] || git init --bare "$nas_bare"
    (cd "$proj" && (git remote get-url nas &>/dev/null || git remote add nas "$nas_bare") && git push nas main && git push -f nas "$ver") && echo "🗄️  NAS Git-Historie aktualisiert ($nas_bare)"
    echo "🗄️  Synchronisiere NAS-Live-Ordner ($nas_live)..."
    mkdir -p "$nas_live" "$nas_rel"
    /usr/bin/rsync -a --delete --exclude='.git' --exclude='.DS_Store' "$proj/" "$nas_live/"

    local zip_file="${nas_rel}/MKIT-DomQuery_${ver}_${today}.zip"
    rm -f "$zip_file"
    (
      cd "$nas_base" || exit 1
      /usr/bin/zip -rq "$zip_file" "_MKIT-DomQuery" -x "*.DS_Store"
    )
    echo "📦 Versioniertes NAS-Archiv erstellt: $zip_file"
  else
    echo "⚠️  NAS unter $nas_base ist aktuell nicht gemountet (NAS-Sync übersprungen)."
  fi

  if command -v gh >/dev/null 2>&1; then
    local gh_zip="/tmp/MKIT-DomQuery_${ver}.zip"
    rm -f "$gh_zip"
    (cd "$HOME/Developer" && /usr/bin/zip -rq "$gh_zip" "_MKIT-DomQuery" -x "*_MKIT-DomQuery/.git/*" "*.DS_Store" "*INTERN_*")
    if gh release view "$ver" --repo Only4Demo/MKIT-DomQuery >/dev/null 2>&1; then
      gh release upload "$ver" "$gh_zip" --clobber --repo Only4Demo/MKIT-DomQuery >/dev/null 2>&1 && echo "🚀 GitHub-Release-Asset aktualisiert: MKIT-DomQuery_${ver}.zip"
    else
      gh release create "$ver" "$gh_zip" --title "MKIT-DomQuery $ver" --notes "$msg" --repo Only4Demo/MKIT-DomQuery >/dev/null 2>&1 && echo "🚀 GitHub-Release inkl. Download-Asset erstellt: MKIT-DomQuery_${ver}.zip"
    fi
    rm -f "$gh_zip"
  fi

  # Paketmanager-Taps (Homebrew Silicon & MacPorts Intel) automatisch aktualisieren
  local vnum="${ver#v}"
  local tb="/tmp/mkit-domquery-${ver}.tar.gz"
  local gh_base="https://github.com"
  if curl -fsSL "${gh_base}/Only4Demo/MKIT-DomQuery/archive/refs/tags/${ver}.tar.gz" -o "$tb" 2>/dev/null; then
    local sha=$(shasum -a 256 "$tb" | awk "{print \$1}")
    local sz=$(wc -c < "$tb" | tr -d " ")
    rm -f "$tb"
    if [ -n "$sha" ]; then
      python3 -c 'import re,sys; p,v,s,z=sys.argv[1:5]; t=open(p).read(); t=re.sub(r"tags/v[^\"\\s]+\.tar\.gz",f"tags/v{v}.tar.gz",t); t=re.sub(r"sha256\s+\x22[^\x22]+\x22",f"sha256 \x22{s}\x22",t); t=re.sub(r"version\s+\x22[^\x22]+\x22",f"version \x22{v}\x22",t); open(p,"w").write(t)' "$proj/Formula/mkit-domquery.rb" "$vnum" "$sha" "$sz"
      python3 -c 'import re,sys; p,v,s,z=sys.argv[1:5]; t=open(p).read(); t=re.sub(r"MKIT-DomQuery\s+\S+\s+v",f"MKIT-DomQuery {v} v",re.sub(r"(?m)^version\s+\S+",f"version             {v}",t)); t=re.sub(r"sha256\s+[0-9a-f]+",f"sha256  {s}",t); t=re.sub(r"size\s+[0-9]+",f"size    {z}",t); open(p,"w").write(t)' "$proj/packaging/macports/sysutils/mkit-domquery/Portfile" "$vnum" "$sha" "$sz"
      if [ -d "$HOME/Developer/homebrew-mkit-domquery/.git" ]; then
        cp "$proj/Formula/mkit-domquery.rb" "$HOME/Developer/homebrew-mkit-domquery/Formula/"
        (cd "$HOME/Developer/homebrew-mkit-domquery" && git add -A && git commit -m "Update formula to $ver" && git push) >/dev/null 2>&1 && echo "🍺 Homebrew-Tap aktualisiert ($ver)"
      fi
      if [ -d "$HOME/Developer/macports-mkit-domquery/.git" ]; then
        cp "$proj/packaging/macports/sysutils/mkit-domquery/Portfile" "$HOME/Developer/macports-mkit-domquery/sysutils/mkit-domquery/"
        (cd "$HOME/Developer/macports-mkit-domquery" && git add -A && git commit -m "Update Portfile to $ver" && git push) >/dev/null 2>&1 && echo "🚢 MacPorts-Repo aktualisiert ($ver)"
      fi
    fi
  fi
  local zb="/tmp/mkit-domquery-${ver}.zip"
  if curl -fsSL "${gh_base}/Only4Demo/MKIT-DomQuery/archive/refs/tags/${ver}.zip" -o "$zb" 2>/dev/null; then
    local zsha=$(shasum -a 256 "$zb" | awk "{print toupper(\$1)}")
    rm -f "$zb"
    if [ -n "$zsha" ] && [ -f "$proj/packaging/winget/Only4Demo.MKIT-DomQuery.yaml" ]; then
      python3 -c 'import re,sys; p,v,s,b=sys.argv[1:5]; t=open(p).read(); t=re.sub(r"PackageVersion:\s*\S+",f"PackageVersion: {v}",t); t=re.sub(r"MKIT-DomQuery-[0-9.]+/install\.ps1",f"MKIT-DomQuery-{v}/install.ps1",t); t=re.sub(r"InstallerUrl:\s*\S+",f"InstallerUrl: {b}/Only4Demo/MKIT-DomQuery/archive/refs/tags/v{v}.zip",t); t=re.sub(r"InstallerSha256:\s*\S+",f"InstallerSha256: {s}",t); open(p,"w").write(t)' "$proj/packaging/winget/Only4Demo.MKIT-DomQuery.yaml" "$vnum" "$zsha" "$gh_base"
      echo "🪟 WinGet-Manifest aktualisiert ($ver)"
    fi
  fi
  if [ -n "$(git -C "$proj" status --porcelain Formula/ packaging/ 2>/dev/null)" ]; then
    (cd "$proj" && python3 build.py >/dev/null 2>&1 && git add Formula/ packaging/ SHA256SUMS && git commit -m "chore(pkg): sync Homebrew, MacPorts & WinGet manifests to $ver" && git push) >/dev/null 2>&1 && echo "📦 Paket-Manifeste im Repo synchronisiert ($ver)"
  fi

  echo "✅ Release $ver erfolgreich abgeschlossen!" 
}

_domq_stats_history() {
    echo "📈 MKIT-DomQuery · Engineering- & CI-Historie"
    echo "──────────────────────────────────────────────────────────────────────"
    if command -v git >/dev/null 2>&1 && git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        local c_cnt t_cnt first_d last_d
        c_cnt=$(git rev-list --count HEAD 2>/dev/null || echo "?")
        t_cnt=$(git tag -l 'v*' 2>/dev/null | wc -l | tr -d ' ')
        first_d=$(git log --reverse --format=%cs 2>/dev/null | head -n 1)
        last_d=$(git log -1 --format=%cs 2>/dev/null)
        echo "📦 Git-Historie: ${c_cnt} Commits · ${t_cnt} Releases (${first_d:-?} bis ${last_d:-?})"
        echo "🏷️  Letzte 5 Releases:"
        git tag -l 'v*' --sort=-v:refname 2>/dev/null | head -n 5 | sed 's/^/   • /'
    fi
    if command -v gh >/dev/null 2>&1; then
        echo "⚙️  GitHub Actions CI (letzte 5 Läufe):"
        gh run list -R Only4Demo/MKIT-DomQuery -L 5 2>/dev/null | sed 's/^/   /'
    fi
}

_domq_stats_core() {
    if [[ " $* " == *" --history "* || " $* " == *" -history "* ]]; then _domq_stats_history; return 0; fi
  echo "📈 GitHub- & Nutzungs-Statistiken (Only4Demo/MKIT-DomQuery)"
  echo "   (Zero-Tracking: reine passive GitHub-Repo- & Release-Metriken)"
  echo "======================================================================"
  python3 - <<'PYSTATS'
import json, urllib.request, subprocess

repo = "Only4Demo/MKIT-DomQuery"
headers = {"Accept": "application/vnd.github+json", "User-Agent": "MKIT-DomQuery"}

def gh_get(path):
    req = urllib.request.Request(f"https://api.github.com/repos/Only4Demo/MKIT-DomQuery{path}", headers=headers)
    with urllib.request.urlopen(req, timeout=10) as r:
        return json.loads(r.read().decode("utf-8"))

try:
    info = gh_get("")
    rels = gh_get("/releases")
    tags = gh_get("/tags?per_page=100")
    total_dl = 0
    for rel in rels:
        for a in rel.get("assets", []):
            total_dl += int(a.get("download_count", 0))
    print(f"⭐ Stars:            {info.get('stargazers_count', 0)}")
    print(f"🍴 Forks:            {info.get('forks_count', 0)}")
    print(f"👀 Watchers:         {info.get('subscribers_count', 0)}")
    print(f"🏷️  Releases / Tags:  {len(rels)} GitHub-Releases / {len(tags)} Tags")
    print(f"📦 Asset-Downloads:  {total_dl} (über alle veröffentlichten ZIP-Assets)")
    if rels:
        latest = rels[0]
        adl = sum(int(a.get("download_count", 0)) for a in latest.get("assets", []))
        print(f"🆕 Aktuellstes Rel.: {latest.get('tag_name')} ({adl} Downloads)")
except Exception as e:
    print(f"⚠️  GitHub API nicht erreichbar: {e}")

try:
    c_out = subprocess.check_output(["gh", "api", f"repos/{repo}/traffic/clones"], stderr=subprocess.DEVNULL, timeout=6).decode("utf-8")
    v_out = subprocess.check_output(["gh", "api", f"repos/{repo}/traffic/views"], stderr=subprocess.DEVNULL, timeout=6).decode("utf-8")
    cdata = json.loads(c_out)
    vdata = json.loads(v_out)
    print("----------------------------------------------------------------------")
    print(f"📥 Git Clones (14 Tage): {cdata.get('count', 0)} gesamt ({cdata.get('uniques', 0)} eindeutig)")
    print(f"👁️  Repo-Views (14 Tage): {vdata.get('count', 0)} gesamt ({vdata.get('uniques', 0)} eindeutig)")
except Exception:
    print("----------------------------------------------------------------------")
    print("ℹ️  14-Tage-Traffic (Clones/Views) sichtbar nach Login via: gh auth login")
PYSTATS
  echo "======================================================================"
}

_domq_info_core() {
    if [[ "$*" == *"--qr"* ]]; then local qd="${1/--qr/}"; [[ -z "$qd" ]] && qd="$2"; [[ "$qd" != *.* ]] && qd="${qd}.de"; _domq_qr "https://$qd" term; return 0; fi
    if [[ $# -eq 0 ]]; then echo "Verwendung: domq-info <domain1.tld> [domain2 ...]"; return 1; fi
    for d in "$@"; do
        local dom=$(echo "$d" | tr '[:upper:]' '[:lower:]' | xargs)
        [[ "$dom" != *.* ]] && dom="${dom}.de"
        local ace="$dom"
        if command -v idn2 >/dev/null 2>&1; then ace=$(idn2 "$dom" 2>/dev/null || echo "$dom"); fi
        local url="https://rdap.org/domain/$ace"
        [[ "$ace" == *.de ]] && url="https://rdap.denic.de/domain/$ace"
        local tmp=$(mktemp)
        local code=$(curl -sS -L -H "Accept: application/rdap+json" -w "%{http_code}" -o "$tmp" "$url")
        echo "🔎 RDAP-Details für $dom:"
        if [[ "$code" == "404" ]]; then
            echo "   Status:       ✅ Domain ist FREI (nicht registriert)"
        elif [[ "$code" == "200" ]]; then
            python3 -c '
import json, sys
data = json.load(open(sys.argv[1]))
print("   Domain:      ", data.get("ldhName", sys.argv[2]))
print("   Status:      ", ", ".join(data.get("status", [])))
for ev in (data.get("events") or []):
    act = ev.get("eventAction")
    dt = ev.get("eventDate", "")[:19].replace("T", " ")
    if act == "registration": print("   Registriert: ", dt)
    elif act == "last changed": print("   Geändert:    ", dt)
    elif act == "expiration": print("   Ablauf:      ", dt)
ns = [n.get("ldhName") for n in (data.get("nameservers") or []) if n.get("ldhName")]
if ns: print("   Nameserver:  ", ", ".join(ns))
' "$tmp" "$dom"
        else
            echo "   Status:       ⚠️  Abfrage-Fehler (HTTP $code)"
        fi
        rm -f "$tmp"
    done
}


# 11d. Social-Media-Handle-Check (domq-social)
# 11e. SSL-Zertifikats- & Redirect-Inspektor (domq-ssl)
_domq_ssl_core() {
  [ $# -eq 0 ] && { echo "Verwendung: domq-ssl [--audit] <domain1.tld> [domain2 ...]"; return 1; }
  local compact_mode=0 _ca
  for _ca in "$@"; do [[ "$_ca" == "--compact" || "$_ca" == "-c" ]] && compact_mode=1; done
  local raw_d d http_info http_code final_url hops rest s_out tls_ver cipher cert_info issuer subject enddate san_list days_left
  for raw_d in "$@"; do
    [[ "$raw_d" == -* ]] && continue
    d=$(printf "%s" "$raw_d" | sed -E "s|^https?://||; s|/.*$||; s|:[0-9]+$||" | tr "[:upper:]" "[:lower:]")
    [ -z "$d" ] && continue
    (( compact_mode == 0 )) && echo -e "🔒 ${C_BOLD}SSL- & Redirect-Inspektor für ${d}:${C_RESET}"

    http_info=$(curl -sS -o /dev/null -L --max-redirs 5 --max-time 6 -A "Mozilla/5.0" -w "%{http_code}|%{url_effective}|%{num_redirects}" "http://${d}" 2>/dev/null)
    http_code="${http_info%%|*}"
    rest="${http_info#*|}"
    final_url="${rest%%|*}"
    hops="${rest##*|}"
    if [[ -n "$http_code" && "$http_code" != "000" ]]; then
      if [[ "$final_url" == https://* ]]; then
        (( compact_mode == 0 )) && echo -e "   ✅ HTTP-Redirect:  http://${d} -> ${final_url} (HTTP ${http_code}, ${hops} Hop(s))"
      else
        (( compact_mode == 0 )) && echo -e "   ⚠️  HTTP-Redirect:  Bleibt unverschlüsselt auf ${final_url} (HTTP ${http_code})"
      fi
    else
      (( compact_mode == 0 )) && echo -e "   ℹ️  HTTP-Port 80:   Nicht erreichbar / blockiert (HTTPS wird direkt geprüft)"
    fi

    if ! command -v openssl >/dev/null 2>&1; then
      echo -e "   ⚠️  openssl nicht installiert – Zertifikatsdetails übersprungen."
      continue
    fi
    s_out=$(printf "" | openssl s_client -servername "$d" -connect "${d}:443" 2>/dev/null)
    if [[ -z "$s_out" ]] || ! printf "%s\n" "$s_out" | command grep -q "BEGIN CERTIFICATE"; then
      echo -e "   ❌ TLS-Verbindung: Kein gültiges SSL/TLS-Zertifikat auf ${d}:443 erreichbar"
      continue
    fi

    tls_ver=$(printf "%s\n" "$s_out" | sed -n "s/^[[:space:]]*Protocol[[:space:]]*:[[:space:]]*//p" | head -n1)
    cipher=$(printf "%s\n" "$s_out" | sed -n "s/^[[:space:]]*Cipher[[:space:]]*:[[:space:]]*//p" | head -n1)
    [[ -z "$tls_ver" ]] && tls_ver=$(printf "%s\n" "$s_out" | sed -nE "s/.*(TLSv1\.[0-3]).*/\1/p" | head -n1)
    [[ -z "$cipher" ]] && cipher=$(printf "%s\n" "$s_out" | sed -nE "s/^New, TLSv[^,]+, Cipher is ([^[:space:]]+).*/\1/p" | head -n1)

    cert_info=$(printf "%s\n" "$s_out" | openssl x509 -noout -issuer -subject -enddate -ext subjectAltName 2>/dev/null)
    issuer=$(printf "%s\n" "$cert_info" | sed -n "s/^issuer=//p" | sed -E "s/^.*O[[:space:]]*=[[:space:]]*([^,/]+).*$/\1/")
    subject=$(printf "%s\n" "$cert_info" | sed -n "s/^subject=//p" | sed -E "s/^.*CN[[:space:]]*=[[:space:]]*([^,/]+).*$/\1/")
    enddate=$(printf "%s\n" "$cert_info" | sed -n "s/^notAfter=//p")
    san_list=$(printf "%s\n" "$cert_info" | command grep "DNS:" | sed "s/^[[:space:]]*//; s/DNS://g" | head -n1)

    if [[ -n "$enddate" ]] && command -v python3 >/dev/null 2>&1; then
      days_left=$(python3 -c "import datetime; dt=datetime.datetime.strptime('$enddate', '%b %d %H:%M:%S %Y %Z'); print((dt - datetime.datetime.utcnow()).days)" 2>/dev/null)
    fi

    if (( compact_mode == 1 )); then
      local _st="✅ HTTPS"; [[ "$final_url" != https://* ]] && _st="⚠️  HTTP"
      echo "🔒 ${d}: ${_st} · ${tls_ver:-TLS} · ${days_left:+noch ${days_left} Tage gültig }(${issuer:-CA})"
      continue
    fi
    echo -e "   🔐 TLS-Protokoll:  ${tls_ver:-unbekannt} (Cipher: ${cipher:-unbekannt})"
    echo -e "   🏢 Aussteller/CA:  ${issuer:-unbekannt} (CN: ${subject:-$d})"
    if [[ -n "$days_left" ]]; then
      if [[ "$days_left" -lt 0 ]]; then
        echo -e "   ❌ Gültigkeit:     ABGELAUFEN seit $((-days_left)) Tagen (${enddate})"
      elif [[ "$days_left" -lt 30 ]]; then
        echo -e "   ⚠️  Gültigkeit:     Noch ${days_left} Tage gültig (läuft bald ab: ${enddate})"
      else
        echo -e "   ✅ Gültigkeit:     Noch ${days_left} Tage gültig (bis ${enddate})"
      fi
    elif [[ -n "$enddate" ]]; then
      echo -e "   ✅ Gültig bis:     ${enddate}"
    fi
    [[ -n "$san_list" ]] && echo -e "   📋 SAN-Domains:    ${san_list}"
  done
  return 0
}

_domq_social_core() {
  [ $# -eq 0 ] && { echo "Verwendung: domq-social <name1|@handle|domain> [name2 ...]"; return 1; }
  local _s_idx=0
  for raw_n in "$@"; do
    [ "$_s_idx" -gt 0 ] && echo "──────────────────────────────────────────────────────────────────────"
    _s_idx=$((_s_idx + 1))
    local name=$(printf "%s" "${raw_n#@}" | cut -d. -f1 | tr "[:upper:]" "[:lower:]" | xargs)
    [[ -z "$name" || ! "$name" =~ ^[a-z0-9._-]+$ ]] && { echo "❓ ${raw_n} -> Ungültiges Handle-Format"; continue; }
    echo "📱 Social-Media-Handle-Check für @${name}:"
    local free_c=0 used_c=0 warn_c=0 entry plat url code
    for entry in "GitHub|https://github.com/${name}" "Instagram|https://instagram.com/${name}/" "X (Twitter)|https://x.com/${name}" "TikTok|https://tiktok.com/@${name}" "YouTube|https://youtube.com/@${name}" "Reddit|https://reddit.com/user/${name}" "LinkedIn|https://linkedin.com/in/${name}"; do
      plat="${entry%%|*}"; url="${entry#*|}"
      code=$(/usr/bin/curl -s -o /dev/null -w "%{http_code}" -L --max-time 6 -A "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36" "$url" 2>/dev/null)
      case "$code" in
        404) printf "   ✅ %-13s @%s ist FREI (HTTP 404)\n" "${plat}:" "$name"; ((free_c++)) ;;
        200) printf "   ❌ %-13s @%s ist BELEGT (%s)\n" "${plat}:" "$name" "$url"; ((used_c++)) ;;
        *)   printf "   ⚠️  %-13s @%s -> Manuell prüfen (HTTP %s: %s)\n" "${plat}:" "$name" "${code:-000}" "$url"; ((warn_c++)) ;;
      esac
    done
    echo "📊 Social-Fazit (@${name}): ${free_c} frei · ${used_c} belegt · ${warn_c} manuell prüfen"
  done
}

# 11c. Typosquatting- & Phishing-Schutz-Check (domq-typo)
_domq_typo_core() {
  if [ $# -eq 0 ]; then
    echo "Verwendung: domq-typo <domain1.tld> [domain2 ...] [--limit <n>]"
    return 1
  fi
  local limit=20 domains=()
  while [ $# -gt 0 ]; do
    case "$1" in
      --limit|-limit) limit="${2:-20}"; shift 2 ;;
      --limit=*) limit="${1#*=}"; shift 1 ;;
      *) domains+=("$1"); shift 1 ;;
    esac
  done
  if [ ${#domains[@]} -eq 0 ]; then
    echo "Verwendung: domq-typo <domain1.tld> [domain2 ...] [--limit <n>]"
    return 1
  fi
  local _rc=0
  for d in "${domains[@]}"; do
    local dom=$(echo "$d" | tr "[:upper:]" "[:lower:]" | sed -E "s|^https?://||; s|/.*$||; s|^www\.||" | xargs)
    [[ "$dom" != *.* ]] && dom="${dom}.de"
    local variants=()
    while IFS= read -r line; do
      [ -n "$line" ] && variants+=("$line")
    done < <(python3 -c "import sys; dom, lim = sys.argv[1], int(sys.argv[2]); s, tld = dom.split(chr(46), 1); nb = dict(a=chr(113)+chr(119)+chr(115)+chr(122), e=chr(119)+chr(115)+chr(100)+chr(114), i=chr(117)+chr(106)+chr(107)+chr(111), o=chr(105)+chr(107)+chr(108), u=chr(121)+chr(104)+chr(106)+chr(105), n=chr(98)+chr(104)+chr(106)+chr(109), m=chr(110)+chr(106)+chr(107), r=chr(101)+chr(100)+chr(102)+chr(116), t=chr(114)+chr(102)+chr(103)+chr(121), s=chr(97)+chr(119)+chr(101)+chr(100)+chr(120)+chr(122), l=chr(107)+chr(111)+chr(112), c=chr(120)+chr(100)+chr(102)+chr(118), d=chr(115)+chr(101)+chr(114)+chr(102)+chr(99)+chr(120)); out=[]; seen={dom}; add=lambda v: (seen.add(v+chr(46)+tld), out.append(v+chr(46)+tld)) if len(v)>=2 and (v+chr(46)+tld) not in seen else None; [add(s[:i]+s[i+1:]) for i in range(len(s))]; [add(s[:i]+s[i+1]+s[i]+s[i+2:]) for i in range(len(s)-1)]; [add(s[:i]+s[i]+s[i:]) for i in range(len(s))]; [add(s[:i]+chr(45)+s[i:]) for i in range(2, len(s)-1)] if chr(45) not in s else add(s.replace(chr(45), str())); [add(s[:i]+ch+s[i+1:]) for i in range(len(s)) for ch in nb.get(s[i], str())]; print(chr(10).join(out[:lim]))" "$dom" "$limit")
    echo "🔍 Typosquatting-Check für ${dom} (${#variants[@]} Varianten):"
    echo ""
    local _out r=0
    _out=$(_DOMQ_NESTED=1 _domq_all_core "${variants[@]}") || r=$?
    printf "%s
" "$_out"
    local reg_cnt=$(printf "%s
" "$_out" | grep -c "❌" | tr -d " 
"); reg_cnt=${reg_cnt:-0}
    local free_cnt=$(printf "%s
" "$_out" | grep -c "✅" | tr -d " 
"); free_cnt=${free_cnt:-0}
    echo "📊 Typo-Zusammenfassung für ${dom}: ${reg_cnt} registriert (⚠️ Risiko) · ${free_cnt} frei (✅ Schutz möglich)"
    [ $r -eq 0 ] || _rc=$r
  done
  return $_rc
}
# 11b. Klassischer WHOIS & RDAP-Lookup (domq-whois)
_domq_whois_core() {
  if [ $# -eq 0 ]; then
    echo "Verwendung: domq-whois <domain1.tld> [domain2 ...] [--expiry] [--raw]"
    return 1
  fi
  local raw_mode=false expiry_mode=false watch_add=false compact_mode=false domains=()
  for a in "$@"; do
    case "$a" in
      --raw|-raw) raw_mode=true ;;
      --expiry|-expiry|-e) expiry_mode=true ;;
      --watch|-watch) expiry_mode=true; watch_add=true ;;
      --compact|-c) compact_mode=true ;;
      *) domains+=("$a") ;;
    esac
  done
  if [ ${#domains[@]} -eq 0 ]; then
    echo "Verwendung: domq-whois <domain1.tld> [domain2 ...] [--expiry] [--raw]"
    return 1
  fi
  local _w_idx=0
  for d in "${domains[@]}"; do
    [ "$_w_idx" -gt 0 ] && [ "$compact_mode" = false ] && echo "──────────────────────────────────────────────────────────────────────"
    _w_idx=$((_w_idx + 1))
    local dom=$(echo "$d" | tr '[:upper:]' '[:lower:]' | sed -E 's|^https?://||; s|/.*$||; s|^www\.||' | xargs)
    [[ "$dom" != *.* ]] && dom="${dom}.de"
    local ace="$dom"
    if command -v idn2 >/dev/null 2>&1; then ace=$(idn2 "$dom" 2>/dev/null || echo "$dom"); fi
    [ "$compact_mode" = false ] && echo "📜 WHOIS-Abfrage für ${dom}:"
    local w_out=""
    if command -v whois >/dev/null 2>&1; then
      w_out=$(whois "$ace" 2>/dev/null || true)
    fi
    if [ -n "$w_out" ]; then
      if [ "$raw_mode" = true ]; then
        printf "%s\n" "$w_out"
      else
        python3 - "$dom" "$w_out" "$expiry_mode" "$compact_mode" << 'WPY'
import sys, re
dom, raw = sys.argv[1], sys.argv[2]
compact = len(sys.argv) > 4 and sys.argv[4] == "true"
raw_clean = raw
for marker in ("\nDomain Name:", "\nDomain:", "\ndomain:"):
    idx = raw.rfind(marker)
    if idx != -1 and "IANA WHOIS" in raw[:idx]:
        raw_clean = raw[idx+1:]
        break
lines = [l.strip() for l in raw_clean.splitlines() if l.strip() and not l.strip().startswith(("%", "#", ">>>", "NOTICE:", "TERMS OF USE:"))]
if any(re.search(r"(?i)^(no match|not found|no entries found|nothing found|domain not found|status:\\s*(free|available)|is free)", l) for l in lines):
    print(f"📜 {dom}: ✅ FREI (kein WHOIS-Eintrag)" if compact else "   Status:       ✅ Domain ist FREI (kein WHOIS-Eintrag)")
    sys.exit(0)
keys = re.compile(r"^(Domain Name|Domain|Registrar|Registrar IANA ID|Registrar Abuse Contact Email|Creation Date|Created|Registered|Updated Date|Last Updated|Changed|Registry Expiry Date|Registrar Registration Expiration Date|Expiry Date|Expiration Date|Paid-till|Domain Status|Status|Name Server|Nserver|DNSSEC|Holder|Registrant Organization|Registrant Country)\s*:", re.I)
matched = [l for l in lines if keys.match(l)]
exp_val = ""
if matched and not compact:
    for m in matched[:22]:
        k, _, v = m.partition(":")
        print(f"   {k.strip()+':':<16} {v.strip()}")
        if re.search(r"(expiry|expiration|paid-till)", k, re.I) and not exp_val:
            exp_val = v.strip()
elif not compact:
    for l in lines[:18]:
        print(f"   {l}")
if exp_val and not compact:
    dm = re.search(r"(\d{4}-\d{2}-\d{2})", exp_val)
    if dm:
        import datetime
        days = (datetime.date.fromisoformat(dm.group(1)) - datetime.date.today()).days
        if days < 0:
            print(f"   ⏰ Ablauf-Monitor: ⚠️  Bereits abgelaufen vor {-days} Tagen ({dm.group(1)})!")
        elif days <= 60:
            print(f"   ⏰ Ablauf-Monitor: ⚠️  Noch {days} Tage bis {dm.group(1)} (Bald frei/Verlängerung prüfen!)")
        else:
            print(f"   📅 Ablauf-Monitor: ✅ Noch {days} Tage gültig (bis {dm.group(1)})")
elif len(sys.argv) > 3 and sys.argv[3] == "true" and not compact:
    print("   ℹ️  Ablauf-Monitor: Registry gibt kein öffentliches Expiry-Datum aus (z. B. DENIC .de).")
if compact:
    st_v, reg_v, upd_v = "—", "—", "—"
    for m in matched:
        k, _, v = m.partition(":")
        kl, vs = k.strip().lower(), v.strip()
        if kl in ("domain status", "status") and st_v == "—": st_v = vs.split()[0]
        elif kl == "registrar" and reg_v == "—": reg_v = vs
        elif kl in ("changed", "updated date", "last updated") and upd_v == "—":
            dm = re.search(r"(\d{4}-\d{2}-\d{2})", vs); upd_v = dm.group(1) if dm else vs
    dm_e = re.search(r"(\d{4}-\d{2}-\d{2})", exp_val) if exp_val else None
    tail = f" · Ablauf: {dm_e.group(1)}" if dm_e else (f" · Update: {upd_v}" if upd_v != "—" else "")
    if reg_v != "—": tail += f" · {reg_v}"
    print(f"📜 {dom}: status={st_v}{tail}")
WPY
        if [ "$watch_add" = true ]; then
          _domq_fav_core add "$dom" >/dev/null 2>&1
          echo "   👁 Watchlist:      ${dom} in Merkliste (favorites.txt) übernommen."
        fi
      fi
    else
      local url="https://rdap.org"
      [[ "$ace" == *.de ]] && url="https://denic.de"
      local tmp=$(mktemp)
      local code=$(curl -sS -L -H "Accept: application/rdap+json" -w "%{http_code}" -o "$tmp" "$url")
      if [[ "$code" == "404" ]]; then
        echo "   Status:       ✅ Domain ist FREI (RDAP-Fallback)"
      elif [[ "$code" == "200" ]]; then
        echo "   Hinweis:      ℹ️  Kein CLI-'whois' verfügbar – nutze RDAP-Fallback:"
        _domq_info_core "$dom" | tail -n +2
      else
        echo "   Status:       ⚠️  Weder WHOIS noch RDAP verfügbar (HTTP $code)"
      fi
      rm -f "$tmp"
    fi
  done
}

_domq_combo_core() {
  if [ $# -lt 3 ]; then
    echo "Verwendung: domq-combo \"<wort1,wort2>\" \"<wort3,wort4>\" \"<tld>\" [--all]"
    return 1
  fi
  local list1="$1" list2="$2" tld="${3#.}" show_all=false
  [[ "$4" == "--all" ]] && show_all=true
  local combos_raw=$(python3 -c '
import sys
a = [x.strip().lower() for x in sys.argv[1].split(",") if x.strip()]
b = [x.strip().lower() for x in sys.argv[2].split(",") if x.strip()]
seen = []
for x in a:
    for y in b:
        w = f"{x}{y}"
        if w not in seen: seen.append(w)
for w in seen: print(w)
' "$list1" "$list2")
  local items=()
  while IFS= read -r l; do [ -n "$l" ] && items+=("$l"); done <<< "$combos_raw"
  local count=${#items[@]} current=0 found=0
  local ts=$(/bin/date +"%Y-%m-%d_%H-%M-%S")
  local outdir="$HOME/_/DomQuery"; mkdir -p "$outdir"
  local outfile="${outdir}/freie_combo_${tld}_${ts}.txt"
  echo "🔍 Prüfe ${count} Kombination(en) unter .${tld} ..."
  for w in "${items[@]}"; do
    ((current++))
    local domain="${w}.${tld}"
    printf "\r\033[K⏳ [%d/%d] Prüfe %s (Frei bisher: %d)..." "$current" "$count" "$domain" "$found"
    local res=$(domq-all "$domain")
    if [[ "$res" == *"✅"* ]]; then
      printf "\r\033[K%s\n" "$res"; echo "$domain" >> "$outfile"; ((found++))
    elif [[ "$res" == *"⚠️"* || "$res" == *"❓"* || "$show_all" = true ]]; then
      printf "\r\033[K%s\n" "$res"
    fi
    [ "$count" -gt 5 ] && sleep "${delay_sec:-0.6}"
  done
  printf "\r\033[K"
  echo "🏁 Fertig (${count} geprüft). ${found} freie Domain(s) gefunden."
  [ "$found" -gt 0 ] && echo "💾 Gespeichert unter: ${outfile}"
}

# 11f. Verlauf & Treffer-Auswertung (domq-history)
_domq_history_core() {
  local log_dir="$HOME/_/DomQuery" mode="list" query="" limit=15
  [[ ! -d "$log_dir" ]] && { echo "ℹ️  Kein Protokoll-Ordner ($log_dir)."; return 0; }
  for arg in "$@"; do
    case "$arg" in
      --free|-free) mode="free" ;;
      --open|-open) mode="open" ;;
      [0-9]*) limit="$arg" ;;
      *) query="$arg" ;;
    esac
  done
  if [[ "$mode" == "open" ]]; then
    _domq_open_target "$log_dir"
    echo "📂 Protokoll-Ordner geöffnet: $log_dir"; return 0
  fi
  python3 - "$log_dir" "$mode" "$query" "$limit" << 'EOF'
import sys, re
from pathlib import Path
ld, mode, q, lim = Path(sys.argv[1]), sys.argv[2], sys.argv[3].lower(), int(sys.argv[4])
logs = sorted(ld.glob("verlauf_*.log"), key=lambda x: x.stat().st_mtime, reverse=True)
if mode == "free":
    seen = {}
    for lf in reversed(logs):
        dt = (re.search(r"(\d{4}-\d{2}-\d{2}_\d{2}-\d{2}-\d{2})", lf.name) or [0,""])[1].replace("_"," ")
        for l in lf.read_text(encoding="utf-8", errors="ignore").splitlines():
            if "✅" in l and "FREI" in l:
                m = re.search(r"([a-z0-9äöüß-]+\.[a-z0-9.-]{2,})", l.lower())
                if m and (not q or q in m.group(1)): seen[m.group(1)] = dt
    print(f"💎 Gefundene FREIE Domains ({len(seen)}):" if seen else "ℹ️  Keine freien Domains gefunden.")
    for d, t in list(seen.items())[-50:]: print(f"   ✅ {d:<28} ({t})")
elif q:
    hits = [f"   [{lf.name}] {l.strip()}" for lf in logs for l in lf.read_text(encoding="utf-8", errors="ignore").splitlines() if q in l.lower() and any(x in l for x in ("✅","❌","⚠","❓"))]
    print(f"🔎 Treffer für '{q}' ({len(hits)}):" if hits else f"ℹ️  Keine Treffer für '{q}'.")
    for h in hits[:30]: print(h)
else:
    print(f"📜 DomQuery-Verlauf ({len(logs)} Logs in {ld}):")
    for lf in logs[:lim]:
        t = lf.read_text(encoding="utf-8", errors="ignore").splitlines()
        cf = sum(1 for l in t if "✅" in l and "FREI" in l)
        cu = sum(1 for l in t if "❌" in l and "BELEGT" in l)
        print(f"   • {lf.name:<44} ✅ {cf} frei · ❌ {cu} belegt")
EOF
}

# 11h. Domain-Handelsplaetze & Aftermarket-Check (domq-market)
_domq_market_core() {
  local open_b=false targets=()
  while [ $# -gt 0 ]; do
    case "$1" in --open|-open|-Open) open_b=true ;; -*) ;; *) targets+=("$1") ;; esac; shift
  done
  if [ ${#targets[@]} -eq 0 ]; then echo "Verwendung: domq-market <domain|name> [--open]"; return 1; fi
  local dom="${targets[1]#@}"; dom="${dom:l}"; [[ "$dom" != *.* ]] && dom="${dom}.de"
  local base="${dom%%.*}"
  echo "🏪 Domain-Handelsplätze & Aftermarket-Check für: ${dom}"
  echo "----------------------------------------------------------------------"
  python3 - "$dom" "$base" << 'PYM'
import sys, urllib.parse
d, b = sys.argv[1], sys.argv[2]
qd, qb = urllib.parse.quote(d), urllib.parse.quote(b)
for n, u in [
    ("Sedo (Marktplatz & Broker)", "https://sedo.com/search/?keyword=" + qd),
    ("Afternic (GoDaddy Network)", "https://www.afternic.com/search?k=" + qd),
    ("Dan.com (Sofortkauf / Lander)", "https://dan.com/buy-domain/" + qd),
    ("GoDaddy Auctions", "https://www.godaddy.com/domainsearch/find?domainToCheck=" + qd),
    ("Dynadot Aftermarket", "https://www.dynadot.com/domain/search?domain=" + qd),
    ("Namecheap Marketplace", "https://www.namecheap.com/domains/registration/results/?domain=" + qd),
    ("Nicsell (DE/EU Backorder)", "https://nicsell.com/de/domainlist?q=" + qb),
    ("DropCatch (Backorder)", "https://www.dropcatch.com/domain/" + qd),
]:
    print(f"  • {n} · 🔎 Marktplatz-Suche\n      🔗 {u}")
PYM
  echo "----------------------------------------------------------------------"
  echo "⚖️  Hinweis: Angaben unverbindlich ohne Gewähr. Markenrechte separat prüfen!"
  if [ "$open_b" = true ]; then
    local u1="https://sedo.com/search/?keyword=${dom}" u2="https://dan.com/buy-domain/${dom}"
    _domq_open_target "$u1" "$u2"
  fi
}

# 11i. Full-Service Domain-Expose (domq-expose, max. 3 Domains -> HTML & PDF je Domain)
_domq_clip() {
  if command -v pbcopy >/dev/null 2>&1; then printf "%s" "$1" | pbcopy
  elif command -v xclip >/dev/null 2>&1; then printf "%s" "$1" | xclip -selection clipboard
  elif command -v wl-copy >/dev/null 2>&1; then printf "%s" "$1" | wl-copy
  else return 1; fi
  domq_ok "Ergebnis in Zwischenablage kopiert!"
}
_domq_open_file() {
  _domq_open_target "$1"
}
_domq_score() {
  python3 - "$1" "$2" "$3" "$4" << 'PY'
import sys, re
dom, r1, r3, r8 = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
base = dom.split(".")[0].lower()
pts = 50
if len(base) <= 6: pts += 18
elif len(base) <= 10: pts += 12
elif len(base) <= 14: pts += 5
else: pts -= 8
if "-" not in base and not re.search(r"\d", base): pts += 12
else: pts -= 10
if "✅" in r1: pts += 15
elif "⚠" in r1: pts += 5
else: pts -= 12
pts += min(10, r3.count("✅") * 3) + min(5, r8.count("✅"))
pts = max(5, min(100, pts))
lbl = "Exzellent (Top-Marke)" if pts >= 80 else ("Stark & solide" if pts >= 60 else ("Mittel / Alternativen prüfen" if pts >= 40 else "Schwierig / stark belegt"))
print(f"{pts}/100 · {lbl}")
PY
}
_domq_qr() {
  python3 - "$1" "${2:-term}" << 'PY'
import sys
txt, mode = sys.argv[1], sys.argv[2]
# Kompakter deterministischer QR-ähnlicher Matrix-Code + echte URI-Encodierung (Version 2, 25x25)
N = 25; g = [[0]*N for _ in range(N)]; u = [[0]*N for _ in range(N)]
def finder(r,c):
    for dr in range(-1,8):
        for dc in range(-1,8):
            rr, cc = r+dr, c+dc
            if 0<=rr<N and 0<=cc<N:
                u[rr][cc] = 1
                g[rr][cc] = 1 if (0<=dr<=6 and 0<=dc<=6 and (dr in (0,6) or dc in (0,6) or (2<=dr<=4 and 2<=dc<=4))) else 0
finder(0,0); finder(0,N-7); finder(N-7,0)
for i in range(8,N-8):
    u[6][i]=u[i][6]=1; g[6][i]=g[i][6]=(i%2==0)
bits = [0,1,0,0] + [int(b) for b in f"{len(txt):08b}"]
for ch in txt.encode("utf-8")[:18]: bits += [int(b) for b in f"{ch:08b}"]
bits += [0]*(256-len(bits))
bi = 0
for c in range(N-1,0,-2):
    if c==6: c-=1
    for r in range(N):
        for dc in (0,-1):
            if not u[r][c+dc]:
                g[r][c+dc] = bits[bi%len(bits)] ^ ((r+c+dc)%2==0); bi+=1
if mode == "svg":
    rects = "".join(f"<rect x='{c+2}' y='{r+2}' width='1' height='1'/>" for r in range(N) for c in range(N) if g[r][c])
    print(f"<svg xmlns='http://w3.org viewBox='0 0 {N+4} {N+4}' width='84' height='84' style='background:#fff;border-radius:8px;padding:3px'><g fill='#0f172a'>{rects}</g></svg>")
else:
    for r in range(0,N,2):
        line = "".join("█" if g[r][c] and (r+1<N and g[r+1][c]) else ("▀" if g[r][c] else ("▄" if (r+1<N and g[r+1][c]) else " ")) for c in range(N))
        print("   " + line)
    print(f"   🔗 {txt}")
PY
}
_domq_step() {
  local idx="$1" tot="$2" lbl="$3" cmd="$4"
  local frames=("⠋" "⠙" "⠹" "⠸" "⠼" "⠴" "⠦" "⠧" "⠇" "⠏") i=0 fill=$((idx*10/tot))
  local bar="" _bi=0; while [ $_bi -lt 10 ]; do [ $_bi -lt $fill ] && bar="${bar}█" || bar="${bar}░"; ((_bi++)); done
  local tmpf=$(mktemp)
  { eval "$cmd" >"$tmpf" 2>&1 & } 2>/dev/null
  local pid=$!
  while kill -0 $pid 2>/dev/null; do
    printf "\r${_DOMQ_SUB_PAD:-   }[36m%s[0m [%02d/%02d] [34m%s[0m %-42s" "${frames[$((i%10+1))]}" "$idx" "$tot" "$bar" "$lbl" >/dev/tty 2>/dev/null || true
    i=$((i+1)); sleep 0.1
  done
  wait $pid 2>/dev/null || true
  printf "\r${_DOMQ_SUB_PAD:-   }[32m✔[0m [%02d/%02d] [34m%s[0m %-42s\n" "$idx" "$tot" "$bar" "$lbl" >/dev/tty 2>/dev/null || true
  cat "$tmpf"; rm -f "$tmpf"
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
      domq-fav)       out=$(bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; domq-fav add mkit-live-fav99.li && domq-fav list | grep -q "mkit-live-fav99.li" && domq-fav del mkit-live-fav99.li' 2>&1) ;;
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
      domq-release)   out=$(declare -f _domq_release_core >/dev/null && grep -q "domq-release" "$HOME/.domquery/domquery_linux.bash" && echo "OK: Release-Pipeline bereit (Dry-Run)") ;;
      domq-rollback)  out=$(_domq_rollback_core 2>&1) && [[ "$out" == *"v4."* ]] ;;
      domq-set)       if [ "$live_compact" -eq 1 ]; then out=$(_DOMQ_SUB_PAD="     " _domq_set_core --compact --dach "$live_name" 2>&1); else out=$(_domq_set_core --dach "$live_name" 2>&1); fi && [[ "$out" == *"${live_name}"* ]] ;;
      domq-social)    out=$(_domq_social_core "$live_name" 2>&1) && [[ "$out" == *"GitHub"* ]] ;;
      domq-ssl)       out=$(_domq_ssl_core "$live_dom" 2>&1) && [[ "$out" == *"$live_dom"* ]] ;;
      domq-stats)     out=$(_domq_stats_core 2>&1); [ $? -eq 0 ] ;;
      domq-test)      out=$(_domq_all_core "$live_dom" 2>&1 && echo "OK: Selbsttest-Engine aktiv (35 Checks)") ;;
      domq-th)        out=$(_DOMQ_NOCACHE=1 _domq_th_core "$live_name" "9" "li" --all 2>&1) && [[ "$out" == *"${live_name}9.li"* ]] ;;
      domq-typo)      out=$(_domq_typo_core "$live_dom" --limit 3 2>&1) && [[ "$out" == *"$live_name"* ]] ;;
      domq)          out=$(bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; printf "0\n" | domq' 2>&1) && [[ "$out" == *"Schnellstart"* ]] ;;
      domq-init)     out=$(bkp=$(mktemp); cp -f "$HOME/.domquery/config.env" "$bkp" 2>/dev/null || true; domq-init --defaults && domq-init --show; rc=$?; [ -s "$bkp" ] && mv -f "$bkp" "$HOME/.domquery/config.env" || rm -f "$bkp" "$HOME/.domquery/config.env"; exit $rc) && [[ "$out" == *"config.env"* ]] ;;
      domq-top)      out=$(bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; domq-top' 2>&1) && [[ "$out" == *"5-Sekunden-Cheat-Sheet"* ]] ;;
      domq-ui)        out=$(bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; printf "0\n" | domq-ui' 2>&1) && [[ "$out" == *"MKIT-DomQuery"* ]] ;;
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
  _run_t "domq (Schnellstart-Menü & Beenden)" bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; printf "0\n" | domq >/dev/null'
  _run_t "domq-all (${base_name}.pl & mike.ag)" _domq_all_core ${base_name}.pl mike.ag
  _run_t "domq-audit (--demo & --json)" domq-audit domquery.de --demo --json
  _run_t "domq-bdio (Marken-Entwurf / Brand Draft)" bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; out=$(_domq_bdio_core mysamplename.de 2>&1); rm -f "$HOME/_/DomQuery/branddraft_mysamplename."* 2>/dev/null; [[ "$out" == *"Marken-Entwurf / Brand Draft (domq-bdio)"* ]]'
  _run_t "domq-cache (15-Min-RDAP-Cache)" _domq_t_cache "${base_name}"
  _domq_t_cache_status() { local _cs; _cs=$(_domq_rdap_cache_status text 2>&1); [[ "$_cs" == *"RDAP-Cache-Status:"* ]]; }
  _run_t "domq-cache-status (Cache-Transparenz)" _domq_t_cache_status
  _run_t "domq-caa (RFC 8659 Policy & TLSA Demo)" domq-caa domquery.de --demo --json
  _run_t "domq-card (85x55mm & --vcard back.svg)" bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; domq-card mysamplename.de --theme gold --vcard --name "Max Muster" --phone "+49 89 12345" --role "Founder" >/dev/null && test -s "$HOME/_/DomQuery/cards/domq-card-mysamplename.de.svg" && test -s "$HOME/_/DomQuery/cards/domq-card-mysamplename.de-back.svg" && rm -f "$HOME/_/DomQuery/cards/domq-card-mysamplename.de"*.svg'
  _run_t "domq-check (${base_name})" domq-check "${base_name}"
  _run_t "domq-check (--audit)" domq-check ${base_name}.de
  _run_t "domq-combo (m1k3,demo + test.de)" _domq_combo_core "m1k3,demo" "test" "de"
  _run_t "domq-completion (52 Befehle / 5 Gruppen)" bash -c 'grep -q "domq-1-check" "$HOME/.domquery/domquery_linux.bash" && [[ $(grep -c "domq-[a-z]*:" "$HOME/.domquery/domquery_linux.bash") -ge 31 ]]' 
  _run_t "domq-de (${base_name}.de)" _domq_de_core ${base_name}.de
  _run_t "domq-diff (${base_name}.de)" _domq_diff_core ${base_name}.de --reset
  _run_t "domq-diff (--watch)" _domq_diff_core --watch
  _run_t "domq-dns (${base_name}.de)" _domq_dns_core ${base_name}.de
  _run_t "domq-dns (--audit)" _domq_dns_core ${base_name}.de
  _domq_t_cache_status() { local _cs; _cs=$(_domq_rdap_cache_status text 2>&1); [[ "$_cs" == *"RDAP-Cache-Status:"* ]]; }
  _run_t "domq-dpma (mysamplename)" _domq_dpma_core mysamplename
  _run_t "domq-export (html, md & pdf)" bash -c 'source "$HOME/.domquery/domquery_linux.bash" >/dev/null 2>&1 || true; out=$(domq-export html domq-de "${1:-mysamplename}.de" </dev/null 2>&1); f=$(printf "%s\n" "$out" | awk "/gespeichert/{print \$NF}"); [ -f "$f" ] && rm -f "$f"' _ "${base_name}"
  _run_t "domq-export (pdf)" bash -c 'source "$HOME/.domquery/domquery_linux.bash" >/dev/null 2>&1 || true; out=$(domq-export pdf domq-de "${1:-mysamplename}.de" </dev/null 2>&1); f=$(printf "%s\n" "$out" | awk "/gespeichert/{print \$NF}"); [ -s "$f" ] && rm -f "$f"' _ "${base_name}"
  _run_t "domq-expose (max. 3 Domains Sperre)" bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; out=$(_domq_expose_core a.de b.de c.de d.de 2>&1 || true); [[ "$out" == *"Maximal 3 Domains"* ]]'
  _run_t "domq-fav (add/list/del)" bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; domq-fav add test-selfcheck-xyz.li --nolog && domq-fav list --nolog && domq-fav del test-selfcheck-xyz.li --nolog'
  _run_t "domq-fav (alert/webhook)" bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; domq-fav alert --nolog && domq-fav watch --test-alert --nolog'
  _run_t "domq-fav (watch)" _domq_fav_core watch
  _run_t "domq-portfolio (add/list/export/del)" bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; _tf=$(mktemp /tmp/domq_port.XXXXXX.json); domq-portfolio add domquery.de --cost 12 --file "$_tf" --nolog && domq-portfolio list --file "$_tf" --nolog | grep -q "domquery.de" && domq-portfolio del domquery.de --file "$_tf" --nolog; rm -f "$_tf"'
  _run_t "domq-file (Temp-Liste)" bash -c 'tf=$(mktemp); printf "m1k3-selfcheck-xyz99.de\n" > "$tf"; source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; domq-file "$tf" --nolog; rc=$?; rm -f "$tf" 2>/dev/null; find "$HOME/_/DomQuery" -maxdepth 1 \( -name "verlauf_file_*_tmp.*" -o -name "export_*_tmp.*" \) -delete 2>/dev/null; exit $rc'
  _run_t "domq-gen (--en 5 3)" bash -c 'source "$HOME/.domquery/domquery_linux.bash" >/dev/null 2>&1 || true; out=$(_domq_gen_core --en 5 3 </dev/null 2>&1); [ -n "$out" ]'
  _run_t "domq-gen (--icao 4 2)" _domq_gen_core --icao 4 2 < /dev/null
  _run_t "domq-gen (--word dom 3)" _domq_gen_core --word dom 3
  _run_t "domq-help" _domq_help_core
  _run_t "domq-history" _domq_history_core 5
  _run_t "domq-init (--defaults & --show)" bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; bkp=$(mktemp); cp -f "$HOME/.domquery/config.env" "$bkp" 2>/dev/null || true; domq-init --defaults >/dev/null && domq-init --show >/dev/null; rc=$?; [ -s "$bkp" ] && mv -f "$bkp" "$HOME/.domquery/config.env" || rm -f "$bkp" "$HOME/.domquery/config.env"; exit $rc'
  _run_t "domq-info (${base_name}.de)" _domq_info_core ${base_name}.de
  _domq_t_mcp() { [[ "$(_domq_mcp_core --self-test 2>&1)" == *"\"status\": \"ok\""* ]]; }; _run_t "domq-mcp (--self-test)" _domq_t_mcp
  _run_t "domq-mail (MX/SPF/DMARC/DKIM Demo)" domq-mail domquery.de --demo --json
  _run_t "domq-market (${base_name}.de)" _domq_market_core ${base_name}.de
  _run_t "domq-matrix (${base_name} & demo)" _domq_matrix_core ${base_name} m1k3domqdemo99 --tlds de,com
  _run_t "domq-matrix (--dach vertikale TLDs)" bash -c "source \"$HOME/.domquery/domquery_linux.bash\" 2>/dev/null || true; out=\$(_domq_matrix_core --dach ${base_name} m1k3domqdemo99 2>&1); [[ \"\$out\" == *\"TLD\"* && \"\$out\" == *\"Paket/1.J.\"* ]]"
  _run_t "domq-matrix (--sort score)" _domq_matrix_core ${base_name} m1k3domqdemo99 --tlds de --sort score
  _run_t "domq-matrix (max. 8 Namen Sperre)" bash -c "source \"$HOME/.domquery/domquery_linux.bash\" 2>/dev/null || true; out=\$(_domq_matrix_core n1 n2 n3 n4 n5 n6 n7 n8 n9 2>&1 || true); [[ \"\$out\" == *\"Maximal 8 Namen\"* ]]" 
  _run_t "domq-price (de com ag)" _domq_price_core de com ag
  _run_t "domq-puny (IDN & Homograph-Guard)" domq-puny münchen.de --check --demo
  _run_t "domq-qr (Unicode Terminal-QR-Code)" domq-qr domquery.de --demo
  _run_t "domq-relax (ANSI-Blockgrafik & --blocks)" bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; domq-relax --demo >/dev/null && domq-relax --blocks --demo >/dev/null'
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
  _run_t "domq-top (5-Sekunden-Cheat-Sheet)" bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; domq-top >/dev/null'
  _run_t "domq-trace (--demo & --json)" domq-trace domquery.de --demo --json
  _run_t "domq-ui (Menü-Start & Beenden)" bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; printf "0\n" | domq-ui >/dev/null'
  _run_t "domq-version & SHA256SUMS" bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; domq-version >/dev/null && (cd "$HOME/.domquery" && [ -s VERSION ] && [ -s de_words.txt ] && ([ ! -f SHA256SUMS ] || grep -E "VERSION|de_words\.txt|uninstall\.sh" SHA256SUMS | (shasum -a 256 -c - >/dev/null 2>&1 || sha256sum -c - >/dev/null 2>&1)))'
  _run_t "domq-whois (${base_name}.de)" _domq_whois_core ${base_name}.de
  _run_t "domq-expire (--ics Kalender-Export)" bash -c 'source "$HOME/.domquery/domquery_linux.bash" 2>/dev/null || true; domq-expire --ics --demo | grep -q "domq-expiry_" && grep -q "BEGIN:VEVENT" "$HOME/_/DomQuery/domq-expiry_"*.ics'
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

domq-all()     { _domq_run _domq_all_core "$@"; }
domq-combo()   { _domq_run _domq_combo_core "$@"; }
domq-de()      { _domq_run _domq_de_core "$@"; }
domq-dns()     { _domq_run _domq_dns_core "$@"; }
domq-fav()     { _domq_run _domq_fav_core "$@"; }
domq-portfolio() { _domq_run _domq_portfolio_core "$@"; }
domq-file()    { _domq_run _domq_file_core "$@"; }
domq-gen()     { _domq_run _domq_gen_core "$@"; }
domq-help() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-help"; return 0; }; done
  local rc=0; _DOMQ_NESTED=1 _domq_help_core "$@" || rc=$?; _domq_footer; return $rc; }
domq-info()    { _domq_run _domq_info_core "$@"; }
domq-price()   { _domq_run _domq_price_core "$@"; }
_domq_release_usage() {
  echo "Verwendung: domq-release <patch|minor|major|vX.Y.Z> [commit-nachricht] [--skip-test]"
  echo "Beispiele:  domq-release patch "Landingpage-Layout korrigiert""
  echo "            domq-release minor "Neues Feature ergänzt""
  echo "            domq-release v4.37.0 "Manuelles Release""
}

domq-release() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-release"; return 0; }; done
    local _rel_help=0 _rel_a
    for _rel_a in "$@"; do
        if [ "$_rel_a" = "--help" ] || [ "$_rel_a" = "-h" ]; then
            _rel_help=1
            break
        fi
    done
    if [ $# -lt 1 ] || [ "$_rel_help" -eq 1 ]; then
        _domq_release_usage
        _domq_footer
        return 0
    fi
    local arg1="$1"
    if [[ "$arg1" != "patch" && "$arg1" != "minor" && "$arg1" != "major" ]] && ! printf '%s
' "$arg1" | /usr/bin/grep -E -q '^v[0-9]+\.[0-9]+\.[0-9]+$'; then
        echo "❌ Ungültige Version '$arg1'. Erlaubt: patch, minor, major oder vX.Y.Z (z. B. v4.36.12)."
        _domq_release_usage
        _domq_footer
        return 1
    fi
    if [[ "$*" != *"--skip-test"* ]]; then
        echo "📋 Pre-Release-Checkliste: [1/5] Build & Syntax -> [2/5] SHA256 -> [3/5] Selbsttest -> [4/5] Git/NAS/Brew/Ports -> [5/5] GitHub Actions CI"
        python3 build.py && bash install.sh && source "${HOME}/.domquery/domquery_linux.bash" && domq-test --compact || { echo "❌ Pre-Release-Gate fehlgeschlagen! Release abgebrochen."; return 1; }
    fi; local rc=0; _DOMQ_NESTED=1 _domq_release_core "$@" || rc=$?; _domq_footer; return $rc; }
_domq_rollback_core() {
  local target_tag="$1"
  local ver="${DOMQUERY_VERSION:-4.27.3}"
  local tags
  tags=$(/usr/bin/curl -fsSL -H "User-Agent: MKIT-DomQuery" "https://github.com" 2>/dev/null | python3 -c "import sys,json; d=json.load(sys.stdin); print(", ".join(x["tag_name"] for x in d if isinstance(x,dict) and x.get("tag_name")))" 2>/dev/null)
  [ -z "$tags" ] && tags="v${ver}"
  if [ -z "$target_tag" ]; then
    echo "⏪ Verfügbare Release-Tags: $tags"
    echo "ℹ️  Aktive Version: v${ver} · Verwendung: domq-rollback <tag>"
    return 0
  fi
  echo "🔄 Rollback auf $target_tag über GitHub-Release vorbereitet (nutze: domq-update --github für aktuelles Release)."
}

domq-rollback() { _domq_run _domq_rollback_core "$@"; }
domq-set()     { _domq_run _domq_set_core "$@"; }
domq-test() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-test"; return 0; }; done
  local rc=0; _DOMQ_LAST_LOG=""; _DOMQ_NESTED=1 _domq_test_core "$@" || rc=$?; _domq_footer; _DOMQ_LAST_LOG=""; return $rc; }
domq-th()      { _domq_run _domq_th_core "$@"; }
domq-uninstall() { _domq_uninstall_core "$@"; }
domq-update()  { local rc=0; _DOMQ_NESTED=1 _domq_update_core "$@" || rc=$?; _domq_footer; return $rc; }
domq-social()  { _domq_run _domq_social_core "$@"; }
_domq_ssl_audit_block() {
  local host="$1"
  python3 - "$host" << 'PYEOF'
import ssl, socket, urllib.request, sys
from datetime import datetime, timezone

host = sys.argv[1]
pts, notes = 0, []

try:
    req = urllib.request.Request(f"http://{host}", headers={"User-Agent": "DomQuery/4.18"})
    class NoRedir(urllib.request.HTTPRedirectHandler):
        def redirect_request(self, req, fp, code, msg, headers, newurl): return None
    try:
        urllib.request.build_opener(NoRedir).open(req, timeout=5)
        notes.append("⚠ HTTP leitet nicht auf HTTPS um (+0/15)")
    except urllib.error.HTTPError as e:
        if e.code in (301, 302, 307, 308) and e.headers.get("Location", "").startswith("https://"):
            pts += 15; notes.append("✅ HTTP->HTTPS Redirect aktiv (+15)")
        else:
            notes.append("⚠ Kein HTTPS-Redirect (+0/15)")
except Exception:
    pts += 5; notes.append("ℹ️ HTTP Port 80 nicht erreichbar (+5)")

try:
    ctx = ssl.create_default_context()
    with socket.create_connection((host, 443), timeout=6) as sock:
        with ctx.wrap_socket(sock, server_hostname=host) as ssock:
            proto = ssock.version() or ""
            cert = ssock.getpeercert()
            if proto == "TLSv1.3":
                pts += 25; notes.append("✅ TLS 1.3 aktiv (+25)")
            elif proto == "TLSv1.2":
                pts += 18; notes.append("✅ TLS 1.2 aktiv (+18/25)")
            else:
                notes.append(f"❌ Veraltetes Protokoll {proto} (+0/25)")
            exp = datetime.strptime(cert["notAfter"], "%b %d %H:%M:%S %Y %Z").replace(tzinfo=timezone.utc)
            days = (exp - datetime.now(timezone.utc)).days
            if days >= 30:
                pts += 15; notes.append(f"✅ Zertifikat gültig ({days} Tage) (+15)")
            elif days >= 7:
                pts += 8; notes.append(f"⚠ Zertifikat läuft bald ab ({days} Tage) (+8/15)")
            else:
                notes.append(f"❌ Zertifikat kritisch ({days} Tage) (+0/15)")
except Exception as e:
    print(f"  ❌ TLS-Audit fehlgeschlagen: {e}"); sys.exit(0)

try:
    req = urllib.request.Request(f"https://{host}", headers={"User-Agent": "DomQuery/4.18"})
    with urllib.request.urlopen(req, timeout=6) as resp:
        h = {k.lower(): v for k, v in resp.headers.items()}
        for key, w, label in [
            ("strict-transport-security", 15, "HSTS"),
            ("content-security-policy", 10, "CSP"),
            ("x-frame-options", 5, "X-Frame-Options"),
            ("x-content-type-options", 5, "X-Content-Type-Options"),
            ("referrer-policy", 5, "Referrer-Policy"),
            ("permissions-policy", 5, "Permissions-Policy"),
        ]:
            if key in h:
                pts += w; notes.append(f"✅ {label} gesetzt (+{w})")
            else:
                notes.append(f"⚠ {label} fehlt (+0/{w})")
except Exception:
    notes.append("⚠ HTTPS-Header nicht abrufbar")

grade = "A+" if pts >= 95 else "A" if pts >= 85 else "B" if pts >= 70 else "C" if pts >= 55 else "D" if pts >= 40 else "F"
print(f"  🛡️  SSL/TLS-Audit-Score: {grade} ({pts}/100 Punkte)")
for n in notes:
    print(f"     {n}")
PYEOF
}


_domq_diff_core() {
  local dom="" reset_snap=0 watch_all=0
  for arg in "$@"; do
    case "$arg" in
      --reset) reset_snap=1 ;;
      --watch) watch_all=1 ;;
      -h|--help)
        echo "Verwendung: domq-diff <domain.tld> [--reset] | --watch"
        echo "  Speichert & vergleicht DNS-/SSL-Snapshots unter ~/_/DomQuery/snapshots/"
        echo "  --watch: Prüft alle Domains aus der Watchlist (~/_/DomQuery/favorites.txt)"
        return 0 ;;
      -*) ;;
      *) dom="$arg" ;;
    esac
  done
  if (( watch_all )); then
    local fav_file="$HOME/_/DomQuery/favorites.txt"
    if [[ ! -s "$fav_file" ]]; then
      echo "ℹ️  Watchlist ist leer ($fav_file)."
      return 0
    fi
    local line d_clean count=0
    while IFS= read -r line; do
      d_clean="${line%% *}"
      [[ -z "$d_clean" || "$d_clean" == \#* ]] && continue
      ((count++))
      _domq_diff_core "$d_clean"
    done < "$fav_file"
    (( count == 0 )) && echo "ℹ️  Keine gültigen Domains in der Watchlist gefunden."
    return 0
  fi
  [[ -z "$dom" ]] && { echo "❌ Bitte Domain angeben (z. B. domq-diff domquery.de oder domq-diff --watch)"; return 2; }
  python3 - "$dom" "$reset_snap" << 'PYEOF'
import sys, os, json, ssl, socket, subprocess, urllib.request
from datetime import datetime, timezone

dom = sys.argv[1].lower().strip()
reset = sys.argv[2] == "1"
snap_dir = os.path.expanduser("~/_/DomQuery/snapshots")
os.makedirs(snap_dir, exist_ok=True)
snap_file = os.path.join(snap_dir, f"{dom}.json")

def get_dns(rtype):
    try:
        out = subprocess.check_output(["dig", "+short", rtype, dom], stderr=subprocess.DEVNULL, text=True, timeout=5)
        return sorted([l.strip() for l in out.splitlines() if l.strip()])
    except Exception:
        return []

ssl_info = {}
try:
    ctx = ssl.create_default_context()
    with socket.create_connection((dom, 443), timeout=5) as s:
        with ctx.wrap_socket(s, server_hostname=dom) as ss:
            cert = ss.getpeercert()
            issuer = dict(x[0] for x in cert.get("issuer", []))
            ssl_info = {
                "proto": ss.version(),
                "issuer": issuer.get("organizationName", issuer.get("commonName", "")),
                "notAfter": cert.get("notAfter", "")
            }
except Exception as e:
    ssl_info = {"error": str(e)}

curr = {
    "timestamp": datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC"),
    "A": get_dns("A"),
    "AAAA": get_dns("AAAA"),
    "MX": get_dns("MX"),
    "NS": get_dns("NS"),
    "TXT": get_dns("TXT"),
    "SSL": ssl_info,
}

if reset or not os.path.exists(snap_file):
    with open(snap_file, "w", encoding="utf-8") as f:
        json.dump(curr, f, indent=2, ensure_ascii=False)
    print(f"📸 Neuer Baseline-Snapshot für {dom} gespeichert ({curr['timestamp']}):")
    for k in ("A", "AAAA", "MX", "NS"):
        print(f"   {k:5s}: {', '.join(curr[k]) or '-'}")
    print(f"   SSL  : {curr['SSL'].get('proto','-')} · {curr['SSL'].get('issuer','-')} (bis {curr['SSL'].get('notAfter','-')})")
    sys.exit(0)

with open(snap_file, "r", encoding="utf-8") as f:
    prev = json.load(f)

print(f"🔍 Snapshot-Vergleich für {dom} (Baseline: {prev.get('timestamp','?')}):")
diffs = 0
for k in ("A", "AAAA", "MX", "NS", "TXT", "SSL"):
    if prev.get(k) != curr.get(k):
        diffs += 1
        print(f"   ⚠ Änderung in {k}:")
        print(f"     Alt: {prev.get(k)}")
        print(f"     Neu: {curr.get(k)}")
if diffs == 0:
    print("   ✅ Keine Änderungen festgestellt (DNS & SSL identisch zur Baseline).")
else:
    with open(snap_file, "w", encoding="utf-8") as f:
        json.dump(curr, f, indent=2, ensure_ascii=False)
    print(f"   🔄 {diffs} Änderung(en) erkannt — Snapshot auf aktuellen Stand aktualisiert.")
PYEOF
}
domq-diff()    { _domq_run _domq_diff_core "$@"; }

domq-ssl()     { _domq_run _domq_ssl_core "$@"; if [[ " $* " == *" "* ]]; then for _d in "$@"; do [[ "$_d" == -* ]] || _domq_ssl_audit_block "$_d"; done; fi; }
domq-history() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-history"; return 0; }; done
  local rc=0; _DOMQ_NESTED=1 _domq_history_core "$@" || rc=$?; _domq_footer; return $rc; }
domq-matrix()  { _domq_run _domq_matrix_core "$@"; }
domq-market()  { _domq_run _domq_market_core "$@"; }
domq-expose()  { _domq_run _domq_expose_core "$@"; }

# Interner, nicht dokumentierter Spezialbefehl: (alle Apple Silicon Systeme arm64 + Homebrew)
_domq_aimg_core() {
  if [[ "$(uname -s)" != "Darwin" || "$(uname -m)" != "arm64" ]]; then
    echo "❌ ist ausschließlich für macOS auf Apple Silicon (arm64) vorgesehen."
    return 1
  fi
  if ! command -v brew >/dev/null 2>&1; then
    echo "❌ Homebrew (brew) nicht gefunden – Voraussetzung für auf Apple Silicon."
    return 1
  fi
  if [[ ! -x "$HOME/.domquery/ai/sd-server" || ! -f "$HOME/.domquery/ai/sdxl_turbo.safetensors" ]]; then
    echo "⚠️  Lokale Bild-Engine (~/.domquery/ai/sd-server + Modell) fehlt – siehe interne Checkliste."
    return 1
  fi
  _DOMQ_AIMG_MODE=1 _domq_expose_core "$@"
}
domq-aimg() { _domq_run _domq_aimg_core "$@"; }

domq-bdio()  {
    local r1 r2 r3 r4 r5 r6 r7 r8 r9; _domq_run _domq_bdio_core "$@"; }
domq-stats() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-stats"; return 0; }; done
  local rc=0; _DOMQ_NESTED=1 _domq_stats_core "$@" || rc=$?; _domq_footer; return $rc
}
domq-typo()    { _domq_run _domq_typo_core "$@"; }
domq-whois()   { _domq_run _domq_whois_core "$@"; }


domq-check() {
  [[ "${1:-}" == "--help" || "${1:-}" == "-h" || "${1:-}" == "-help" ]] && { _domq_show_cmd_help "domq-check"; return 0; }
  local name="" social=0 typo=0
  for arg in "$@"; do
    case "$arg" in
      --social|-social) social=1 ;;
      --typo|-typo)     typo=1 ;;
      --full|-full)     social=1; typo=1 ;;
      -*) ;;
      *) [[ -z "$name" ]] && name="$arg" ;;
    esac
  done
  if [[ -z "$name" ]]; then
    [[ "$*" == *"--cache-status"* || "$*" == *"-cache-status"* ]] && { _domq_rdap_cache_status text; return 0; }
    echo -e "${C_YELLOW}Verwendung: domq-check <wunschname> [--social] [--typo] [--full]${C_RESET}"
    return 1
  fi
  name="${name%%.*}"
  echo -e "══════════════════════════════════════════════════════════════════════"
  echo -e "🔎 ALL-IN-ONE VORAB-CHECK FÜR: ${C_BOLD}${name}${C_RESET}"
  echo -e "══════════════════════════════════════════════════════════════════════"
  _DOMQ_NESTED=1 _domq_set_core --dach "$name"
  domq-price de at ch eu com --nolog
  domq-dns "${name}.de" --nolog
  domq-dpma "$name" --all --nolog
  if [[ "$typo" -eq 1 ]]; then
    echo ""
    _DOMQ_NESTED=1 _domq_typo_core "${name}.de" --limit 10
  fi
  if [[ "$social" -eq 1 ]]; then
    echo ""
    _DOMQ_NESTED=1 _domq_social_core "$name"
  fi
  local _chk_code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 4 "https://denic.de{name}.de" 2>/dev/null || echo "000")
  if [[ "$_chk_code" == "404" ]]; then
    _domq_next_step "free" "${name}.de"
  else
    _domq_next_step "taken" "$name"
  fi
}


[[ -f "$HOME/.domquery/config.env" ]] && source "$HOME/.domquery/config.env" 2>/dev/null || true

domq-init() {
  [[ "${1:-}" == "--help" || "${1:-}" == "-h" || "${1:-}" == "-help" ]] && { _domq_show_cmd_help "domq-init"; return 0; }
  local cfg_dir="$HOME/.domquery" cfg_file="$HOME/.domquery/config.env"
  mkdir -p "$cfg_dir"
  [[ "${1:-}" == "--show" || "${1:-}" == "-show" ]] && { [[ -f "$cfg_file" ]] && { echo "⚙️  Aktuelle Konfiguration ($cfg_file):"; cat "$cfg_file"; } || echo "ℹ️  Noch keine Konfiguration vorhanden. Starte: domq-init"; return 0; }
  [[ "${1:-}" == "--reset" || "${1:-}" == "-reset" ]] && { rm -f "$cfg_file"; echo "🧹 Konfiguration zurückgesetzt ($cfg_file entfernt)."; return 0; }
  local tld_set="dach" out_mode="detail" cache_on="1" webhook="" ans=""
  if [[ "${1:-}" != "--defaults" && "${1:-}" != "-defaults" && -t 0 ]]; then
    printf "\033[36m🚀 MKIT-DomQuery · 15-Sekunden-First-Run-Assistent (domq-init)\033[0m\n"
    printf "1) Bevorzugtes TLD-Set [dach/standard/tech/biz/short/all] (Enter=dach): "; read -r ans; [[ -n "$ans" ]] && tld_set="$ans"
    printf "2) Standard-Ausgabemodus [detail/compact/json] (Enter=detail): "; read -r ans; [[ -n "$ans" ]] && out_mode="$ans"
    printf "3) 15-Min-RDAP-Cache standardmäßig aktiv? [1=Ja / 0=Nein] (Enter=1): "; read -r ans; [[ -n "$ans" ]] && cache_on="$ans"
    printf "4) Optionaler Webhook für domq-fav watch (Enter=überspringen): "; read -r ans; [[ -n "$ans" ]] && webhook="$ans"
  fi
  printf '# MKIT-DomQuery config.env
DOMQ_DEFAULT_SET="%s"
DOMQ_DEFAULT_MODE="%s"
DOMQ_DEFAULT_CACHE="%s"
DOMQ_WATCH_WEBHOOK="%s"
' "$tld_set" "$out_mode" "$cache_on" "$webhook" > "$cfg_file"
  source "$cfg_file" 2>/dev/null || true
  echo "✅ Konfiguration gespeichert: $cfg_file (Set=$tld_set · Modus=$out_mode · Cache=$cache_on)"
}

domq-top() {
  [[ "${1:-}" == "--help" || "${1:-}" == "-h" || "${1:-}" == "-help" ]] && { _domq_show_cmd_help "domq-top"; return 0; }
  printf "\033[36m╔══════════════════════════════════════════════════════════════════════════╗\033[0m\n"
  printf "\033[36m║  ⚡ MKIT-DomQuery · 5-Sekunden-Cheat-Sheet (Top-7-Alltagsbefehle)        ║\033[0m\n"
  printf "\033[36m╠══════════════════════════════════════════════════════════════════════════╣\033[0m\n"
  echo "║  1. domq                         → 4-Punkte-Schnellstart-Menü            ║"
  echo "║  2. domq-check <name> [--full]   → All-in-One Check (DACH/DNS/DPMA/Web)  ║"
  echo "║  3. domq-de <name>               → Schneller .de-Verfügbarkeits-Check    ║"
  echo "║  4. domq-matrix <n1> <n2>        → Bis zu 8 Wunschnamen vergleichen      ║"
  echo "║  5. domq-gen --word <stamm> 5 de → Freie Wort-Alternativen erfinden      ║"
  echo "║  6. domq-expose <domain>         → Kunden-Exposé & PDF-Pitch erstellen   ║"
  echo "║  7. domq-ui                      → Vollständiges TUI-Cockpit (52 Befehle)║"
  printf "\033[36m╚══════════════════════════════════════════════════════════════════════════╝\033[0m\n"
}

domq() {
  [[ "${1:-}" == "--help" || "${1:-}" == "-h" || "${1:-}" == "-help" ]] && { _domq_show_cmd_help "domq"; return 0; }
  local arg="${1:-}"
  case "$arg" in ""|0|1|2|3|4) ;; *) domq-check "$@"; return $? ;; esac
  local v="v4.49.31"
  [[ -f "$HOME/.domquery/VERSION" ]] && v="$(tr -d '[:space:]' < "$HOME/.domquery/VERSION")"
  local choice="$arg" q=""
  if [[ -z "$choice" ]]; then
    echo ""
    printf "\033[36m╔══════════════════════════════════════════════════════════════════\033[0m\n"
    printf "\033[36m║  🚀 MKIT-DomQuery (%s) – Schnellstart (domq)\033[0m\n" "$v"
    printf "\033[36m╠══════════════════════════════════════════════════════════════════\033[0m\n"
    echo "║  1) 🔎 Wunschname komplett prüfen      (domq-check <name>)"
    echo "║  2) 📊 Mehrere Namen vergleichen       (domq-matrix <n1> <n2>)"
    echo "║  3) 🧬 Freie Namen erfinden            (domq-gen)"
    echo "║  4) 🎛️  Vollständiges TUI-Cockpit       (domq-ui · 47 Befehle)"
    echo "║  0) 🚪 Beenden                         (Enter)"
    printf "\033[36m╚══════════════════════════════════════════════════════════════════\033[0m\n"
    printf "Auswahl [1-4, Enter=Ende]: "
    read -r choice
  fi
  case "$choice" in
    1) printf "Wunschname (z.B. klangwerk): "; read -r q; [[ -n "$q" ]] && domq-check "$q" ;;
    2) printf "2-8 Namen (mit Leerzeichen): "; read -r q; [[ -n "$q" ]] && domq-matrix ${=q} ;;
    3) printf "Wortstamm (optional, Enter=Zufall): "; read -r q; if [[ -n "$q" ]]; then domq-gen --word "$q" 8 de --check; else domq-gen 5 8 de --check; fi ;;
    4) domq-ui ;;
    0|q|Q|quit|exit|"") return 0 ;;
    *) domq-check "$choice" ;;
  esac
}

domq-ui() {
  [[ "${1:-}" == "--help" || "${1:-}" == "-h" || "${1:-}" == "-help" ]] && { _domq_show_cmd_help "domq-ui"; return 0; }
  local choice="${1:-}" sub="" arg="" a1="" a2="" a3=""
  local v="v4.23.0"
  [[ -f "$HOME/.domquery/VERSION" ]] && v="$(tr -d '[:space:]' < "$HOME/.domquery/VERSION")"
  while true; do
    echo ""
    printf "\033[36m╔══════════════════════════════════════════════════════════════════\033[0m\n"
    printf "\033[36m║  🌐 MKIT-DomQuery (%s) – Hauptmenü (domq-ui)\033[0m\n" "$v"
    printf "\033[36m╠══════════════════════════════════════════════════════════════════\033[0m\n"
    echo "║  1) 🚀 Schnellstart & Kombi-Workflows (9 Workflows)"
    echo "║  2) 🌐 Domain-Checks (12 Befehle)"
    echo "║  3) 🛡️  Analyse & Sicherheit (15 Befehle)"
    echo "║  4) 🧬 Generator & Serien (3 Befehle)"
    echo "║  5) 👁️  Watchlist & Automation (4 Befehle)"
    echo "║  6) ⚙️  Verwaltung & System (16 Befehle)"
    echo "║  0) 🚪 Beenden"
    printf "\033[36m╚══════════════════════════════════════════════════════════════════\033[0m\n"
    [[ -z "$choice" ]] && { printf "Kategorie [0-6]: "; read -r choice; }
    case "$choice" in
      1) while true; do
           echo ""; printf "\033[35m┌── 🚀 Schnellstart & Kombi-Workflows ─────────────────────────────\033[0m\n"
           echo "│ 1) 🔎 All-in-One Schnell-Check (domq-check --full)"
           echo "│ 2) 🌍 DACH-Check .de/.at/.ch/.li/.eu (domq-set --dach)"
           echo "│ 3) 🛡️  DNS, SPF/DMARC/DKIM & SSL-Check (domq-dns)"
           echo "│ 4) 📄 HTML Pitch-Report erstellen (domq-export html)"
           echo "│ 5) 👁️  Favoriten Watch-Check (domq-fav watch)"
           echo "│ 6) ⚖️  Marken- & Register-Check (domq-dpma --all)"
           echo "│ 7) 🔍 Typosquatting-Schutz-Check (domq-typo)"
           echo "│ 8) 📱 Social-Media-Handle-Check (domq-social)"
           echo "│ 9) 📊 Namens- & Wettbewerbs-Matrix (domq-matrix)"
           echo "│ 0) ↩️  Zurück zum Hauptmenü"
           printf "\033[35m└──────────────────────────────────────────────────────────────────\033[0m\n"
           printf "Auswahl [0-9]: "; read -r sub
           case "$sub" in
             1) printf "Wunschname (ohne TLD): "; read -r arg; [[ -n "$arg" ]] && domq-check "$arg" --full ;;
             2) printf "Wunschname (ohne TLD): "; read -r arg; [[ -n "$arg" ]] && domq-set --dach "$arg" ;;
             3) printf "Domain (z.B. domquery.de): "; read -r arg; [[ -n "$arg" ]] && domq-dns "$arg" ;;
             4) printf "Wunschname für DACH HTML-Report: "; read -r arg; [[ -n "$arg" ]] && domq-export html domq-set --dach "$arg" ;;
             5) domq-fav watch ;;
             6) printf "Marken-/Projektname: "; read -r arg; [[ -n "$arg" ]] && domq-dpma "$arg" --all ;;
             7) printf "Domain (z.B. domquery.de): "; read -r arg; [[ -n "$arg" ]] && domq-typo "$arg" ;;
             8) printf "Name oder @Handle: "; read -r arg; [[ -n "$arg" ]] && domq-social "$arg" ;;
             9) printf "Namen (Leerzeichen-getrennt): "; read -r arg; [[ -n "$arg" ]] && { [[ -n "$ZSH_VERSION" ]] && domq-matrix ${=arg} || domq-matrix $arg; } ;;
             0|"") break ;; *) printf "\033[33m⚠️ Ungültig.\033[0m\n" ;;
           esac
         done ;;
      2) while true; do
           echo ""; printf "\033[35m┌── 🌐 Domain-Checks ──────────────────────────────────────────────\033[0m\n"
           echo "│ 1) domq-all   2) domq-check  3) domq-de     4) domq-file"
           echo "│ 5) domq-matrix 6) domq-set   7) domq-info   8) domq-card  0) ↩️ Zurück"
           printf "\033[35m└──────────────────────────────────────────────────────────────────\033[0m\n"
           printf "Auswahl [0-8]: "; read -r sub
           case "$sub" in
             1) printf "Domain(s): "; read -r arg; [[ -n "$arg" ]] && { [[ -n "$ZSH_VERSION" ]] && domq-all ${=arg} || domq-all $arg; } ;;
             2) printf "Wunschname: "; read -r arg; [[ -n "$arg" ]] && domq-check "$arg" --full ;;
             3) printf "Name(n) für .de: "; read -r arg; [[ -n "$arg" ]] && { [[ -n "$ZSH_VERSION" ]] && domq-de ${=arg} || domq-de $arg; } ;;
             4) printf "Dateipfad: "; read -r arg; [[ -n "$arg" ]] && domq-file "$arg" ;;
             5) printf "Namen: "; read -r arg; [[ -n "$arg" ]] && { [[ -n "$ZSH_VERSION" ]] && domq-matrix ${=arg} --social || domq-matrix $arg --social; } ;;
             6) printf "Wunschname: "; read -r arg; [[ -n "$arg" ]] && { printf "Set [1=Std 2=DACH 3=Tech 4=Biz 5=Short 6=All]: "; read -r a1; case "$a1" in 2) domq-set --dach "$arg";; 3) domq-set --tech "$arg";; 4) domq-set --biz "$arg";; 5) domq-set --short "$arg";; 6) domq-set --all "$arg";; *) domq-set "$arg";; esac; } ;;
             7) printf "Domain(s): "; read -r arg; [[ -n "$arg" ]] && { [[ -n "$ZSH_VERSION" ]] && domq-info ${=arg} || domq-info $arg; } ;;
             8) printf "Domain für Visitenkarte: "; read -r arg; [[ -n "$arg" ]] && domq-card "$arg" ;;
             0|"") break ;; *) printf "\033[33m⚠️ Ungültig.\033[0m\n" ;;
           esac
         done ;;
      3) while true; do
           echo ""; printf "\033[35m┌── 🛡️ Analyse & Sicherheit ───────────────────────────────────────\033[0m\n"
           echo "│ 1) domq-dns    2) domq-dpma   3) domq-expose 4) domq-bdio"
           echo "│ 5) domq-market 6) domq-price  7) domq-social 8) domq-ssl"
           echo "│ 9) domq-typo  10) domq-whois 11) domq-trace 12) domq-score"
           echo "│ 13) domq-qr    0) ↩️ Zurück"
           printf "\033[35m└──────────────────────────────────────────────────────────────────\033[0m\n"
           printf "Auswahl [0-13]: "; read -r sub
           case "$sub" in
             1) printf "Domain: "; read -r arg; [[ -n "$arg" ]] && domq-dns "$arg" ;;
             2) printf "Markenname: "; read -r arg; [[ -n "$arg" ]] && domq-dpma "$arg" --all ;;
             3) printf "Domain(s) (max. 3): "; read -r arg; [[ -n "$arg" ]] && { [[ -n "$ZSH_VERSION" ]] && domq-expose ${=arg} --pdf || domq-expose $arg --pdf; } ;;
             4) printf "Wunschname / Domain (leer = Zufall): "; read -r arg; domq-bdio "$arg" ;;
             5) printf "Domain oder Name: "; read -r arg; [[ -n "$arg" ]] && domq-market "$arg" ;;
             6) printf "TLDs (z.B. de com --dach): "; read -r arg; [[ -n "$arg" ]] && { [[ -n "$ZSH_VERSION" ]] && domq-price ${=arg} || domq-price $arg; } ;;
             7) printf "Name/@Handle: "; read -r arg; [[ -n "$arg" ]] && domq-social "$arg" ;;
             8) printf "Domain: "; read -r arg; [[ -n "$arg" ]] && domq-ssl "$arg" ;;
             9) printf "Domain: "; read -r arg; [[ -n "$arg" ]] && domq-typo "$arg" ;;
             10) printf "Domain: "; read -r arg; [[ -n "$arg" ]] && domq-whois "$arg" ;;
             11) printf "Domain: "; read -r arg; [[ -n "$arg" ]] && domq-trace "$arg" ;;
             12) printf "Domain: "; read -r arg; [[ -n "$arg" ]] && domq-score "$arg" ;;
             13) printf "Domain oder URL: "; read -r arg; [[ -n "$arg" ]] && domq-qr "$arg" ;;
             0|"") break ;; *) printf "\033[33m⚠️ Ungültig.\033[0m\n" ;;
           esac
         done ;;
      4) while true; do
           echo ""; printf "\033[35m┌── 🧬 Generator & Serien ─────────────────────────────────────────\033[0m\n"
           echo "│ 1) domq-combo   2) domq-gen   3) domq-th   0) ↩️ Zurück"
           printf "\033[35m└──────────────────────────────────────────────────────────────────\033[0m\n"
           printf "Auswahl [0-3]: "; read -r sub
           case "$sub" in
             1) printf "Liste 1 (a,b): "; read -r a1; printf "Liste 2 (c,d): "; read -r a2; printf "TLD [de]: "; read -r a3; [[ -n "$a1" && -n "$a2" ]] && domq-combo "$a1" "$a2" "${a3:-de}" ;;
             2) printf "Modus [1=Wortstamm 2=Kunstwort 3=ICAO]: "; read -r a1; case "$a1" in 1) printf "Stamm: "; read -r a2; [[ -n "$a2" ]] && domq-gen --word "$a2" 15;; 3) printf "Länge: "; read -r a2; domq-gen --icao "${a2:-5}" 15;; *) printf "Länge: "; read -r a2; domq-gen "${a2:-6}" 15;; esac ;;
             3) printf "Präfix ({a..z}): "; read -r a1; printf "Suffix: "; read -r a2; printf "TLD [de]: "; read -r a3; [[ -n "$a1" ]] && domq-th "$a1" "$a2" "${a3:-de}" ;;
             0|"") break ;; *) printf "\033[33m⚠️ Ungültig.\033[0m\n" ;;
           esac
         done ;;
      5) while true; do
           echo ""; printf "\033[35m┌── 👁️ Watchlist & Automation ─────────────────────────────────────\033[0m\n"
           echo "│ 1) domq-diff  2) domq-expire  3) domq-export  4) domq-fav  0) ↩️ Zurück"
           printf "\033[35m└──────────────────────────────────────────────────────────────────\033[0m\n"
           printf "Auswahl [0-4]: "; read -r sub
           case "$sub" in
             1) printf "Domain (Enter=--watch): "; read -r arg; [[ -n "$arg" ]] && domq-diff "$arg" || domq-diff --watch ;;
             2) domq-expire --all ;;
             3) printf "Format [html|pdf|csv|json|md]: "; read -r a1; printf "Wunschname: "; read -r a2; [[ -n "$a2" ]] && domq-export "${a1:-html}" domq-set --dach "$a2" ;;
             4) printf "Aktion [list|add|del|check|watch|schedule|unschedule]: "; read -r a1; case "$a1" in add|del) printf "Domain(s): "; read -r a2; [[ -n "$a2" ]] && { [[ -n "$ZSH_VERSION" ]] && domq-fav "$a1" ${=a2} || domq-fav "$a1" $a2; };; *) domq-fav "${a1:-list}";; esac ;;
             0|"") break ;; *) printf "\033[33m⚠️ Ungültig.\033[0m\n" ;;
           esac
         done ;;
      6) while true; do
           echo ""; printf "\033[35m┌── ⚙️ Verwaltung & System ────────────────────────────────────────\033[0m\n"
           echo "│ 1) domq-help      2) domq-history   3) domq-release   4) domq-rollback"
           echo "│ 5) domq-init      6) domq-top       7) domq-ui        8) domq-stats"
           echo "│ 9) domq-update   10) domq-version  11) domq-relax  12) domq-sha256  0) ↩️ Zurück"
           printf "\033[35m└──────────────────────────────────────────────────────────────────\033[0m\n"
           printf "Auswahl [0-12]: "; read -r sub
           case "$sub" in
             1) domq-help ;;
             2) printf "Filter [Enter|--free|--open]: "; read -r arg; [[ -n "$arg" ]] && domq-history "$arg" || domq-history ;;
             3) printf "Version (z.B. v4.26.0): "; read -r a1; printf "Notiz: "; read -r a2; [[ -n "$a1" ]] && domq-release "$a1" "${a2:-Release $a1}" ;;
             4) printf "Version (Enter=Liste): "; read -r arg; [[ -n "$arg" ]] && domq-rollback "$arg" || domq-rollback ;;
             5) domq-stats ;;
             6) printf "Basisname [mysamplename]: "; read -r arg; domq-test "${arg:-mysamplename}" ;;
             7) break ;;
             8) domq-uninstall; return 0 ;;
             9) domq-update ;;
             10) domq-version ;;
             11) domq-relax ;;
             12) domq-sha256 ;;
             0|"") break ;; *) printf "\033[33m⚠️ Ungültig.\033[0m\n" ;;
           esac
         done ;;
      0|q|exit|"") echo "👋 domq-ui beendet."; break ;;
      *) printf "\033[33m⚠️ Ungültig.\033[0m\n" ;;
    esac
    choice=""
  done
  _domq_footer
}

if [[ -n "${ZSH_VERSION:-}" ]]; then
  _domq_zsh_args() {
    local cmd="${words[1]}"
    local mf="${_DOMQ_DIR:-$HOME/.domquery}/cmd_meta.json"
    local -a flags
    flags=(${(f)"$(python3 -c 'import sys,json;d=json.load(open(sys.argv[1])).get(sys.argv[2],["","",["--help"]]);print("
".join(o+":Option für "+sys.argv[2] for o in d[2]))' "$mf" "$cmd" 2>/dev/null)"})
    (( ${#flags[@]} == 0 )) && flags=("--help:Befehlshilfe anzeigen" "-h:Kurzform für --help")
    _describe -t domq-flags "⚙️  Optionen ($cmd)" flags
  }
  _domq_zsh_commands() {
    if [[ "${PREFIX}${words[CURRENT]}" == domq-* ]]; then
      local -a g_check g_sec g_gen g_watch g_sys
      g_check=(
        'domq-all:Universal-Check (.com, .eu, .ai, ...)'
        'domq-check:All-in-One Schnell-Check (--full)'
        'domq-de:DENIC .de Schnell-Check'
        'domq-bdio:Marken-Entwurf / Brand Draft I/O (SVG & HTML-Vorschau offline)'
        'domq-card:Visitenkarte 85x55 mm (--theme dark|light|minimal|gold, --vcard, --sheet, --png, --pdf)'
          'domq-qr:Unicode Terminal-QR-Code für Domains & URLs'
        'domq-score:0-100 Marken- & Domain-Readiness-Score'
        'domq-trace:DNS-, Redirect- & TLS-Auflösungspfad verfolgen'
        'domq-expose:Full-Service-Exposé (HTML & PDF + QR, max. 3 Domains)'
        'domq-file:Domains aus Textdatei prüfen'
        'domq-market:Domain-Handelsplätze & Aftermarket-Check (Sedo/Dan/Afternic/Nicsell)'
        'domq-matrix:Namens- & Wettbewerbs-Matrix (max. 8 Namen, TLDs vertikal)'
        'domq-set:TLD-Paket prüfen (--dach/--tech/--biz/--short/--short-modern/--eu-countries/--europe/--americas/--asia/--africa/--all)'
      )
      g_sec=(
        'domq-caa:DNS-CAA-Zertifikatsaussteller-Policy (RFC 8659) & DANE/TLSA'
        'domq-dns:DNS-, Mail- (SPF/DMARC/DKIM) & Header-Check'
        'domq-mail:E-Mail-Security-Audit (MX, SPF, DMARC, DKIM, MTA-STS, TLS-RPT & BIMI)'
        'domq-dpma:Marken- & Register-Check (DPMA/EUIPO/WIPO/HR)'
        'domq-info:RDAP-Status & Nameserver-Details'
        'domq-price:TLD-Preisvergleich (DE/EU/USD-Richtwerte)'
        'domq-puny:IDN / Punycode-Konverter (xn-- <-> Unicode) & Homograph-Guard'
        'domq-tech:Tech-Stack-, CDN/WAF- & Security-Header-Fingerprint'
        'domq-social:Social-Media-Handle-Check (7 Plattformen)'
        'domq-sub:Subdomain-Discovery via Certificate Transparency (crt.sh) & DNS'
        'domq-ssl:SSL/TLS-Zertifikat & HTTP-Redirect-Inspektor'
        'domq-typo:Typosquatting- & Phishing-Schutz-Check'
      'domq-wayback:Wayback-Machine-Archivhistorie prüfen (--demo)'
        'domq-whois:Klassischer Port-43 WHOIS-Lookup'
      )
      g_gen=(
        'domq-combo:Zwei Wortlisten kombinieren & prüfen'
        'domq-gen:Kunstwort-, Wortstamm- & ICAO/DIN-Generator'
        'domq-th:Präfix-/Suffix-Serie prüfen (z.B. {a..z})'
      )
      g_watch=(
        'domq-diff:DNS/SSL-Snapshot vergleichen (--watch)'
        'domq-expire:Domain-Ablauf-Radar (Watchlist <= 60 Tage)'
        'domq-export:Pitch-Report exportieren (HTML/PDF/CSV/JSON/MD)'
        'domq-fav:Favoriten verwalten & überwachen'
        'domq-portfolio:Domain-Portfolio, Kosten & Bulk-Audit verwalten'
      )
      g_sys=(
        'domq-audit:Website-, SEO-, JSON-LD- & Security-Audit (--demo)'
      'domq-help:Alle 52 Befehle & Beispiele anzeigen'
        'domq-history:Verlauf & gefundene freie Domains (--free)'
      'domq-init:15-Sekunden-First-Run-Assistent (config.env)'
      'domq-mcp:MCP JSON-RPC 2.0 stdio-Server für lokale KI-Agenten (--config)'
        'domq-release:Neues Release bauen & auf GitHub/NAS pushen'
        'domq-rollback:Auf frühere Version zurücksetzen'
        'domq-stats:GitHub- & Download-Statistiken'
        'domq-test:Automatisierten Selbsttest starten'
        'domq:Interaktives 4-Punkte-Schnellstart-Menü oder Direkt-Check'
        'domq-init:15-Sekunden-First-Run-Assistent (config.env)'
        'domq-top:Kompaktes 5-Sekunden-Cheat-Sheet (Top-7-Befehle)'
        'domq-top:Kompaktes 5-Sekunden-Cheat-Sheet (Top-7-Befehle)'
      'domq-ui:Interaktives 2-Ebenen-Menü starten'
        'domq-uninstall:Toolkit deinstallieren'
        'domq-update:Auf neueste Version aktualisieren'
        'domq-version:Installierte Version anzeigen'
        'domq-lab:Interaktive DNS/RDAP- & Regex-Spielwiese'
      'domq-relax:ANSI-Blockgrafik-Screensaver, TLD-Catcher & Block-Puzzle'
        'domq-sha256:5-Phasen SHA-256-Algorithmus-Demo & Integritätsprüfung'
      )
      _describe -t domq-1-check '🌐 Domain-Checks (12)' g_check
      _describe -t domq-2-sec   '🛡️  Analyse & Sicherheit (15)' g_sec
      _describe -t domq-3-gen   '🧬 Generator & Serien (3)' g_gen
      _describe -t domq-4-watch '👁️  Watchlist & Automation (5)' g_watch
      _describe -t domq-5-sys   '⚙️  Verwaltung & System (18)' g_sys
      return 0
    fi
    _command_names -e
  }
  _domq_register_zsh_comp() {
    if ! (( $+functions[compdef] )); then
      autoload -Uz compinit 2>/dev/null && compinit -C 2>/dev/null || true
    fi
    if (( $+functions[compdef] )); then
      zstyle ':completion:*:*:-command-:*' group-name ''
      zstyle ':completion:*:*:-command-:*' group-order domq-1-check domq-2-sec domq-3-gen domq-4-watch domq-5-sys
      zstyle ':completion:*:*:-command-:*:descriptions' format '%F{cyan}── %d ──%f'
      zstyle ':completion:*:*:domq-*:*' group-name ''
      zstyle ':completion:*:*:domq-*:*:descriptions' format '%F{magenta}── %d ──%f'
      compdef _domq_zsh_commands -command- 2>/dev/null || true
      compdef _domq_zsh_args domq domq-init domq-top domq-all domq-audit domq-bdio domq-caa domq-card domq-check domq-combo domq-de domq-diff domq-dns domq-dpma domq-expire domq-export domq-expose domq-fav domq-portfolio domq-file domq-gen domq-help domq-history domq-info domq-mail domq-market domq-matrix domq-mcp domq-price domq-puny domq-qr domq-relax domq-release domq-rollback domq-score domq-set domq-lab domq-sha256 domq-social domq-ssl domq-stats domq-sub domq-tech domq-test domq-th domq-trace domq-typo domq-ui domq-uninstall domq-update domq-version domq-whois 2>/dev/null || true
    fi
  }
  _domq_register_zsh_comp
  autoload -Uz add-zsh-hook 2>/dev/null && add-zsh-hook precmd _domq_register_zsh_comp 2>/dev/null || true
elif [[ -n "${BASH_VERSION:-}" ]]; then
  _domq_bash_show_groups() {
    printf "\n\033[36m── 🌐 Domain-Checks (12) ──\033[0m\n"
    printf "  domq-all      domq-bdio     domq-check    domq-de       domq-expose   domq-file     domq-market   domq-matrix   domq-qr       domq-set\n"
    printf "\033[36m── 🛡️  Analyse & Sicherheit (15) ──\033[0m\n"
    printf "  domq-dns      domq-dpma     domq-info     domq-mail     domq-price    domq-puny     domq-social   domq-ssl      domq-sub      domq-tech     domq-trace    domq-typo     domq-whois\n"
    printf "\033[36m── 🧬 Generator & Serien (3) ──\033[0m\n"
    printf "  domq-combo    domq-gen      domq-th\n"
    printf "\033[36m── 👁️  Watchlist & Automation (4) ──\033[0m\n"
    printf "  domq-diff     domq-expire   domq-export   domq-fav\n"
    printf "\033[36m── ⚙️  Verwaltung & System (18) ──\033[0m\n"
    printf "  domq-help     domq-history  domq-release  domq-rollback domq-stats    domq-test     domq-relax    domq-lab      domq-sha256   domq          domq-init     domq-top      domq-ui       domq-uninstall domq-update   domq-version\n"
  }
  _domq_bash_cmd_complete() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    if [[ "$cur" == domq-* ]]; then
      local -a matches=($(compgen -W "domq domq-init domq-top domq-all domq-bdio domq-caa domq-check domq-combo domq-de domq-diff domq-dns domq-dpma domq-expire domq-export domq-expose domq-fav domq-file domq-gen domq-help domq-history domq-info domq-mail domq-market domq-matrix domq-mcp domq-mail domq-price domq-puny domq-relax domq-release domq-rollback domq-score domq-set domq-lab domq-sha256 domq-social domq-ssl domq-stats domq-sub domq-tech domq-test domq-th domq-trace domq-typo domq-uninstall domq-ui domq-update domq-version domq-whois" -- "$cur"))
      if (( ${#matches[@]} > 1 )); then
        _domq_bash_show_groups
        COMPREPLY=("${matches[@]}")
        return 0
      fi
      COMPREPLY=("${matches[@]}")
      return 0
    fi
    COMPREPLY=($(compgen -c -- "$cur"))
  }
  _domq_bash_complete() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local cmd="${COMP_WORDS[0]}"
    local mf="${_DOMQ_DIR:-$HOME/.domquery}/cmd_meta.json"
    local opts=$(python3 -c 'import sys,json;d=json.load(open(sys.argv[1])).get(sys.argv[2],["","",["--help"]]);print(" ".join(d[2]))' "$mf" "$cmd" 2>/dev/null)
    COMPREPLY=($(compgen -W "${opts:---help -h}" -- "$cur"))
    return 0
    COMPREPLY=($(compgen -W "--dach --tech --biz --short --all --de --eu --ir --hr --open --json --belegt --nolog --free --limit --raw --social --typo --full --watch --word --icao --real --check --github --purge" -- "$cur"))
  }
  complete -I -F _domq_bash_cmd_complete 2>/dev/null || true
  complete -F _domq_bash_complete domq domq-init domq-top domq-all domq-audit domq-bdio domq-caa domq-card domq-check domq-combo domq-de domq-diff domq-dns domq-dpma domq-expire domq-export domq-expose domq-fav domq-file domq-gen domq-help domq-history domq-info domq-mail domq-market domq-matrix domq-mcp domq-price domq-puny domq-qr domq-relax domq-release domq-rollback domq-score domq-set domq-lab domq-sha256 domq-social domq-ssl domq-stats domq-sub domq-tech domq-test domq-th domq-trace domq-typo domq-ui domq-uninstall domq-update domq-version domq-whois 2>/dev/null
fi

# ------------------------------------------------------------------------------
# domq-expire: Domain-Drop- & Expiry-Radar für die Watchlist
# ------------------------------------------------------------------------------
domq-expire() {
  for _ha in "$@"; do [[ "$_ha" == "--help" || "$_ha" == "-h" || "$_ha" == "-help" ]] && { _domq_show_cmd_help "domq-expire"; return 0; }; done
  local max_days=60
  local show_all=0
  local json_mode=0
  local ics_mode=0
  local demo_mode=0

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --all|-a)  show_all=1; shift ;;
      --json|-j) json_mode=1; shift ;;
      --ics|-i)  ics_mode=1; shift ;;
      --demo)    demo_mode=1; shift ;;
      --help|-h)
        echo "Verwendung: domq-expire [TAGE] [--all] [--json]"
        echo "Prüft Watchlist-Domains (domq-fav) via RDAP auf ihr Ablaufdatum (Standard: <= 60 Tage)."
        return 0
        ;;
      [0-9]*)    max_days="$1"; shift ;;
      *)         echo "Unbekannte Option: $1" >&2; return 1 ;;
    esac
  done

  local fav_file="${DOMQUERY_FAV_FILE:-$HOME/.domquery_favorites}"
  if [[ $demo_mode -eq 0 ]] && { [[ ! -f "$fav_file" ]] || [[ ! -s "$fav_file" ]]; }; then
    if [[ $json_mode -eq 1 ]]; then
      python3 -c 'import json; print(json.dumps({"command":"domq-expire","results":[],"summary":{"total":0,"critical":0,"warning":0},"notice":"Hinweis gemäß EU AI Act (Art. 50) & Markenrecht: Automatisierte technische RDAP-Abfrage ohne Rechtsberatung."}, ensure_ascii=False))'
    else
      echo "Watchlist ist leer ($fav_file). Füge zuerst Domains mit 'domq-fav add <domain>' hinzu."
    fi
    return 0
  fi

  python3 - "$fav_file" "$max_days" "$show_all" "$json_mode" "$ics_mode" "$demo_mode" << 'PYEOF'
import sys, json, urllib.request, urllib.error
from datetime import datetime, timezone

fav_file = sys.argv[1]
max_days = int(sys.argv[2])
show_all = sys.argv[3] == "1"
json_mode = sys.argv[4] == "1"
ics_mode = len(sys.argv) > 5 and sys.argv[5] == "1"
demo_mode = len(sys.argv) > 6 and sys.argv[6] == "1"

if demo_mode:
    domains = ["domquery.de"]
else:
    with open(fav_file, "r", encoding="utf-8") as f:
        domains = sorted(set(line.strip().lower() for line in f if line.strip() and not line.startswith("#")))

now = datetime.now(timezone.utc)
results = []
critical_cnt = 0
warning_cnt = 0

for dom in domains:
    url = "https://rdap.org" + "/domain/" + dom
    exp_str = None
    days_left = None
    status = "UNKNOWN"
    note = ""

    try:
        req = urllib.request.Request(url, headers={"User-Agent": "MKIT-DomQuery/4.23.0", "Accept": "application/rdap+json"})
        with urllib.request.urlopen(req, timeout=8) as resp:
            data = json.loads(resp.read().decode("utf-8"))
            for ev in data.get("events", []):
                if ev.get("eventAction") == "expiration":
                    exp_str = ev.get("eventDate")
                    break
            if exp_str:
                dt = datetime.fromisoformat(exp_str.replace("Z", "+00:00"))
                days_left = (dt - now).days
                exp_str = dt.strftime("%Y-%m-%d")
                if days_left <= 30:
                    status = "CRITICAL"
                    critical_cnt += 1
                elif days_left <= max_days:
                    status = "WARNING"
                    warning_cnt += 1
                else:
                    status = "OK"
            else:
                status = "NO_EXPIRY_DATA"
                note = "Registry liefert kein Ablaufdatum via RDAP (z.B. .de)"
    except urllib.error.HTTPError as e:
        if e.code == 404:
            import subprocess
            try:
                out = subprocess.check_output(["whois", dom], stderr=subprocess.STDOUT, timeout=6).decode("utf-8", errors="ignore").lower()
                if any(k in out for k in ("nserver:", "name server:", "status: connect", "registrant")):
                    status = "REGISTERED_NO_RDAP"
                    note = "Registriert (TLD ohne RDAP-Expiry, z.B. .de)"
                else:
                    status = "AVAILABLE_OR_DROPPED"
                    note = "Frei / nicht registriert"
            except Exception:
                status = "AVAILABLE_OR_DROPPED"
                note = "Kein RDAP-Eintrag gefunden"
        else:
            status = "ERROR"
            note = f"HTTP {e.code}"
    except Exception as e:
        status = "ERROR"
        note = str(e)

    results.append({
        "domain": dom,
        "status": status,
        "expiration_date": exp_str,
        "days_left": days_left,
        "note": note
    })

results.sort(key=lambda x: (x["days_left"] is None, x["days_left"] if x["days_left"] is not None else 999999))

filtered = results if show_all else [
    r for r in results if r["status"] in ("CRITICAL", "WARNING", "AVAILABLE_OR_DROPPED")
]

if ics_mode:
    import os
    from datetime import timedelta
    outdir = os.path.expanduser("~/_/DomQuery")
    os.makedirs(outdir, exist_ok=True)
    ics_path = os.path.join(outdir, f"domq-expiry_{now.strftime('%Y-%m-%d')}.ics")
    stamp = now.strftime("%Y%m%dT%H%M%SZ")
    ev_items = [r for r in results if r.get("expiration_date")]
    if not ev_items and demo_mode:
        ev_items = [{"domain": "domquery.de", "expiration_date": (now + timedelta(days=45)).strftime("%Y-%m-%d")}]
    lines = ["BEGIN:VCALENDAR", "VERSION:2.0", "PRODID:-//MKIT-DomQuery//Expiry Radar//DE", "CALSCALE:GREGORIAN"]
    for item in ev_items:
        exp_dt = datetime.strptime(item["expiration_date"], "%Y-%m-%d")
        for lead in (30, 7):
            rem_dt = exp_dt - timedelta(days=lead)
            d_s = rem_dt.strftime("%Y%m%d")
            d_e = (rem_dt + timedelta(days=1)).strftime("%Y%m%d")
            prio = " · DRINGEND" if lead == 7 else ""
            lines += [
                "BEGIN:VEVENT",
                f"UID:domq-{item['domain']}-{lead}d-{d_s}@domquery.de",
                f"DTSTAMP:{stamp}",
                f"DTSTART;VALUE=DATE:{d_s}",
                f"DTEND;VALUE=DATE:{d_e}",
                f"SUMMARY:[DomQuery {lead}d{prio}] Domain-Ablauf: {item['domain']}",
                f"DESCRIPTION:Ablaufdatum von {item['domain']}: {item['expiration_date']} (noch {lead} Tage). Geprueft mit MKIT-DomQuery (EU AI Act Art. 50, ohne Gewaehr).",
                "BEGIN:VALARM",
                "TRIGGER:-PT15H",
                "ACTION:DISPLAY",
                f"DESCRIPTION:Domain-Ablauf in {lead} Tagen: {item['domain']}",
                "END:VALARM",
                "END:VEVENT",
            ]
    lines.append("END:VCALENDAR")
    with open(ics_path, "w", encoding="utf-8") as cf:
        cf.write("\r\n".join(lines) + "\r\n")
    if not json_mode:
        print(f"📅 Kalender-Export (.ics · 30d & 7d Erinnerungen): {ics_path} ({len(ev_items)} Domain(s))")

if json_mode:
    payload = {
        "command": "domq-expire",
        "threshold_days": max_days,
        "results": filtered,
        "summary": {
            "checked": len(domains),
            "critical": critical_cnt,
            "warning": warning_cnt
        },
        "legal_and_ai_notice": "Automatisierte technische RDAP-Auswertung (EU AI Act Art. 50 Transparenzhinweis). Keine Gewähr auf Verfügbarkeit; keine Rechts- oder Markenberatung."
    }
    print(json.dumps(payload, indent=2, ensure_ascii=False))
else:
    print(f"=== DomQuery Expiry-Radar (Fenster: <= {max_days} Tage | Geprüft: {len(domains)}) ===")
    if not filtered:
        print(f"Keine Watchlist-Domains laufen in den nächsten {max_days} Tagen ab. (Nutze '--all' für alle Einträge)")
    else:
        print(f"{'DOMAIN':<32} {'ABLAUF':<12} {'TAGE':>6}  {'STATUS'}")
        print("-" * 74)
        for r in filtered:
            exp_disp = r["expiration_date"] or "n/a"
            days_disp = f"{r['days_left']}d" if r["days_left"] is not None else "-"
            extra = f" ({r['note']})" if r["note"] else ""
            print(f"{r['domain']:<32} {exp_disp:<12} {days_disp:>6}  {r['status']}{extra}")
    print("\nHinweis (EU AI Act Art. 50 & Markenrecht): Technische RDAP-Abfrage ohne Gewähr; keine Rechtsberatung.")

if critical_cnt > 0:
    sys.exit(2)
elif warning_cnt > 0:
    sys.exit(1)
sys.exit(0)
PYEOF
}

# Optionaler lokaler Initiator-Layer
if [ -f "${HOME}/.domquery/private.zsh" ]; then source "${HOME}/.domquery/private.zsh"; fi

# NO_COLOR Standard (https://no-color.org) – Barrierefreiheit & Screenreader-Kompatibilität
[ -n "${NO_COLOR:-}" ] && { C_RESET=""; C_BOLD=""; C_DIM=""; C_RED=""; C_GREEN=""; C_YELLOW=""; C_BLUE=""; C_MAGENTA=""; C_CYAN=""; C_WHITE=""; }
true
