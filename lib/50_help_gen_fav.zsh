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
    <string>source "$HOME/.domquery/domquery.zsh" &amp;&amp; out=$(domq-fav watch --nolog) &amp;&amp; echo "$out" &gt;&gt; "$HOME/_/DomQuery/watch_cron.log" &amp;&amp; echo "$out" | grep -q "STATUSWECHSEL" &amp;&amp; osascript -e 'display notification "Statuswechsel bei deinen Favoriten erkannt!" with title "DomQuery.de Watch"'</string>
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
  (cd "$proj" && shasum -a 256 domquery.zsh domquery.bash domquery_linux.bash domquery.ps1 domq_hero.py cmd_meta.json install.sh install.ps1 install.bat uninstall.sh uninstall.ps1 de_words.txt en_words.txt README.md VERSION LICENSE > SHA256SUMS 2>/dev/null || sha256sum domquery.zsh domquery.bash domquery_linux.bash domquery.ps1 domq_hero.py cmd_meta.json install.sh install.ps1 install.bat uninstall.sh uninstall.ps1 de_words.txt en_words.txt README.md VERSION LICENSE > SHA256SUMS)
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
