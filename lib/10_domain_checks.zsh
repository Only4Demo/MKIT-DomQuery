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

