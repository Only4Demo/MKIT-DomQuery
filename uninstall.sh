#!/usr/bin/env bash
# ==============================================================================
# MKIT-DomQuery · uninstall.sh (https://domquery.de)
# Repository: https://github.com/Only4Demo/MKIT-DomQuery · Lizenz: MIT
# ------------------------------------------------------------------------------
# ZWECK & FUNKTION:
#   Unix-Deinstallationsskript für MKIT-DomQuery (macOS & Unix).
#   Entfernt ~/.domquery/ sowie alle Shell-Profil-Einträge. Mit --purge werden
#   optional auch lokale Logdateien und Exports unter ~/_/DomQuery/ gelöscht.
# ------------------------------------------------------------------------------
# RECHTLICHE HINWEISE & EU AI ACT (ART. 50):
#   AI GENERATED – Unter Einsatz Künstlicher Intelligenz erstellt/gepflegt.
#   Verwende Code mit Vorsicht. Kein Support · Bereitstellung 'AS IS' ohne
#   Gewährleistung oder Haftung für Systemschäden (Nutzung auf eigene Gefahr). Rein technische Prüfung über öffentliche
#   RDAP-, WHOIS- und DNS-Schnittstellen ohne Gewähr. Keine Marken- oder
#   Rechtsberatung (vor Registrierung stets DPMA/EUIPO/WIPO prüfen).
# ==============================================================================

set -e

PURGE=false
[[ "$1" == "--purge" || "$1" == "-p" ]] && PURGE=true

echo "🧹 Starte Deinstallation von MKIT-DomQuery..."
rm -rf "$HOME/.domquery" "$HOME/.domcheck"

for rc in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile"; do
  if [ -f "$rc" ]; then
    sed -i.bak '/MKIT-DomQuery/d;/M1K3-DomCheck/d;/\.domquery/d;/\.domcheck/d;/domquery\./d;/domain_check_toolkit\./d' "$rc" 2>/dev/null || true
    rm -f "${rc}.bak"
  fi
done

if [ "$PURGE" = true ] && [ -d "$HOME/_/DomQuery" ]; then
  rm -rf "$HOME/_/DomQuery"
  echo "🗑️  Verlaufs- & Export-Ordner (~/_/DomQuery) entfernt."
else
  [ -d "$HOME/_/DomQuery" ] && echo "ℹ️  Deine Protokolle & Exports unter ~/_/DomQuery blieben erhalten (für Komplett-Löschung: --purge)."
fi

echo "✅ MKIT-DomQuery wurde vollständig entfernt. Bitte öffne ein neues Terminal (oder führe 'exec \$SHELL' aus)."
