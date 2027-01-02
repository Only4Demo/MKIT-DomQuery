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
        python3 build.py && bash install.sh && source "${HOME}/.domquery/domquery.zsh" && domq-test --compact || { echo "❌ Pre-Release-Gate fehlgeschlagen! Release abgebrochen."; return 1; }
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
