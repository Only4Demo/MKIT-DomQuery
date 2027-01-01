#!/usr/bin/env bash
# ==============================================================================
# MKIT-DomQuery · install.sh (https://domquery.de)
# Repository: https://github.com/Only4Demo/MKIT-DomQuery · Lizenz: MIT
# ------------------------------------------------------------------------------
# ZWECK & FUNKTION:
#   Unix-Installationsskript für MKIT-DomQuery (macOS Zsh/Bash & Linux Bash).
#   Bereinigt Altversionen, kopiert alle Toolkit-Dateien nach ~/.domquery/, speichert
#   den Quellpfad (.source_path) und bindet das Toolkit in ~/.zshrc bzw. ~/.bashrc ein.
# ------------------------------------------------------------------------------
# RECHTLICHE HINWEISE & EU AI ACT (ART. 50):
#   AI GENERATED – Unter Einsatz Künstlicher Intelligenz erstellt/gepflegt.
#   Verwende Code mit Vorsicht. Kein Support · Bereitstellung 'AS IS' ohne
#   Gewährleistung oder Haftung für Systemschäden (Nutzung auf eigene Gefahr). Rein technische Prüfung über öffentliche
#   RDAP-, WHOIS- und DNS-Schnittstellen ohne Gewähr. Keine Marken- oder
#   Rechtsberatung (vor Registrierung stets DPMA/EUIPO/WIPO prüfen).
# ==============================================================================

set -e
# iPadOS / iSH (Alpine Linux) Paket-Check
if [ -f /etc/alpine-release ] && ! command -v bash >/dev/null 2>&1; then
  echo "📱 iPadOS / Alpine erkannt – installiere Basis-Pakete (bash, curl, python3, whois, openssl, git)..."
  apk add --no-cache bash curl ca-certificates python3 whois openssl git unzip 2>/dev/null || true
  grep -q ".bashrc" "$HOME/.profile" 2>/dev/null || echo "[ -f ~/.bashrc ] && . ~/.bashrc" >> "$HOME/.profile"
  sed -i "s|/bin/ash|/bin/bash|" /etc/passwd 2>/dev/null || true
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="$HOME/.domquery"

_domq_step() { if [ -t 1 ]; then local c1="" c0=""; [ -z "${NO_COLOR:-}" ] && c1="\033[36m" && c0="\033[0m"; if [ "$1" -eq 1 ]; then printf "\r\033[K  ${c1}▐██████                  ▌  25%%${c0} │ %s" "$3"; else printf "\r\033[K  ${c1}▐███████████             ▌  45%%${c0} │ %s" "$3"; fi; fi; }
_domq_step 1 "" "Bereinige Altlasten..."
mkdir -p "$TARGET_DIR"
if [ -f "$HOME/.domcheck/favorites.txt" ]; then
  touch "$TARGET_DIR/favorites.txt"
  cat "$HOME/.domcheck/favorites.txt" >> "$TARGET_DIR/favorites.txt"
  awk '!seen[$0]++' "$TARGET_DIR/favorites.txt" > "$TARGET_DIR/favorites.txt.tmp" && mv "$TARGET_DIR/favorites.txt.tmp" "$TARGET_DIR/favorites.txt"
fi
rm -rf "$HOME/.domcheck"
if [ -d "$HOME/_/DomCheck" ]; then
  mkdir -p "$HOME/_/DomQuery"
  mv -n "$HOME/_/DomCheck/"* "$HOME/_/DomQuery/" 2>/dev/null || true
  rmdir "$HOME/_/DomCheck" 2>/dev/null || true
fi
rm -f "$TARGET_DIR"/checkdom*.zsh "$TARGET_DIR"/domcheck*.zsh "$TARGET_DIR"/domain_check_toolkit.*

cp -f "$SCRIPT_DIR"/*.zsh "$SCRIPT_DIR"/*.bash "$SCRIPT_DIR"/*.ps1 "$SCRIPT_DIR"/*.bat "$SCRIPT_DIR"/*.md "$SCRIPT_DIR"/*.txt "$SCRIPT_DIR"/domq_hero.py "$SCRIPT_DIR"/cmd_meta.json mcp_server.py "$SCRIPT_DIR"/VERSION "$SCRIPT_DIR"/LICENSE "$SCRIPT_DIR"/SHA256SUMS "$SCRIPT_DIR"/install.sh "$SCRIPT_DIR"/uninstall.sh "$TARGET_DIR/" 2>/dev/null || true
rm -f "$TARGET_DIR/PROMPT_FORTSETZUNG.md" "$TARGET_DIR/PROMPT_FORTSETZUNGS.md"
chmod +x "$TARGET_DIR/install.sh" "$TARGET_DIR/uninstall.sh" 2>/dev/null || true
echo "$SCRIPT_DIR" > "$TARGET_DIR/.source_path"

# Alte Backup-Ordner & lose Skriptdateien auf dem System entfernen (außer dem aktuellen Quellordner)
for base in "$HOME" "$HOME/Desktop" "$HOME/Schreibtisch" "$HOME/Downloads"; do
  for old_item in "Domain_Check_Backups" "_DomainCheckBackup" "_DomCheckSAFE" "_MKIT-DomQuery" "domquery.zsh"; do
    candidate="$base/$old_item"
    if [ -e "$candidate" ] && [ "$candidate" != "$SCRIPT_DIR" ]; then
      rm -rf "$candidate"
      echo "🗑️  Altlast entfernt: $candidate"
    fi
  done
done

OS_TYPE="$(uname -s)"
if [ "$OS_TYPE" = "Darwin" ]; then
  ACTIVE_FILE="$TARGET_DIR/domquery.zsh"
else
  ACTIVE_FILE="$TARGET_DIR/domquery_linux.bash"
fi

# Alte Funktionsblöcke (sowohl checkdom* als auch domcheck*) aus allen RC-Dateien entfernen
for rc in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile"; do
  if [ -f "$rc" ]; then
    python3 -c '
import sys, re
p = sys.argv[1]
with open(p, "r", encoding="utf-8") as f: t = f.read()
t = re.sub(r"# ={10,}.*", "", t, flags=re.DOTALL)
t = re.sub(r"# >>> DOMCHECK TOOLKIT >>>.*?# <<< DOMCHECK TOOLKIT <<<\n*", "", t, flags=re.DOTALL)
for fn in ["checkdomain", "checkdomde", "checkdomall", "checkdomset", "checkdomth", "checkdomfile", "checkdomhelp", "checkdomupdate", "domcheckde", "domq-de", "domcheckall", "domq-all", "domcheckset", "domq-set", "domcheckth", "domq-th", "domcheckfile", "domq-file", "domcheckhelp", "domq-help", "domcheckupdate", "domq-update", "_get_domcheck_outdir"]:
    t = re.sub(rf"(#[^\n]*\n)?{fn}\(\) \{{.*?\n\}}\n*", "", t, flags=re.DOTALL)
with open(p, "w", encoding="utf-8") as f: f.write(t.rstrip() + "\n")
' "$rc" 2>/dev/null || true
  fi
done

if [ -n "$ZSH_VERSION" ] || [[ "$SHELL" == */zsh ]]; then
  RC_FILE="$HOME/.zshrc"
elif [ "$OS_TYPE" = "Darwin" ] && [ -f "$HOME/.bash_profile" ]; then
  RC_FILE="$HOME/.bash_profile"
else
  RC_FILE="$HOME/.bashrc"
fi

touch "$RC_FILE"
cat << RC_EOF >> "$RC_FILE"

# >>> DOMCHECK TOOLKIT >>>
[ -f "$ACTIVE_FILE" ] && source "$ACTIVE_FILE"
# <<< DOMCHECK TOOLKIT <<<
RC_EOF

# Auto-Organisation & Bereinigung in ~/_/DomQuery (Altlasten in Unterordner sortieren & alte Testlogs aufräumen)
DQ_OUT="$HOME/_/DomQuery"
if [ -d "$DQ_OUT" ]; then
  mkdir -p "$DQ_OUT"/{brand,cards,exports,exposes,logs,snapshots} 2>/dev/null || true
  for f in "$DQ_OUT"/expose_*; do [ -f "$f" ] && mv -n "$f" "$DQ_OUT/exposes/" 2>/dev/null || true; done
  for f in "$DQ_OUT"/branddraft_*; do [ -f "$f" ] && mv -n "$f" "$DQ_OUT/brand/" 2>/dev/null || true; done
  for f in "$DQ_OUT"/domq-card-*; do [ -f "$f" ] && mv -n "$f" "$DQ_OUT/cards/" 2>/dev/null || true; done
  for f in "$DQ_OUT"/generierte_* "$DQ_OUT"/freie_*; do [ -f "$f" ] && mv -n "$f" "$DQ_OUT/exports/" 2>/dev/null || true; done
  for f in "$DQ_OUT"/verlauf_* "$DQ_OUT"/testlauf_*; do [ -f "$f" ] && mv -n "$f" "$DQ_OUT/logs/" 2>/dev/null || true; done
  ls -t "$DQ_OUT/logs"/testlauf_test_*.log 2>/dev/null | tail -n +4 | xargs rm -f 2>/dev/null || true
  rm -f "$DQ_OUT/logs"/*mysamplename* 2>/dev/null || true
fi

_domq_step 2 "" "Dateien nach ~/.domquery kopiert"
