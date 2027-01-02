# ==============================================================================
# MKIT-DomQuery · domquery.zsh (https://domquery.de)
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
