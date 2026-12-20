# ==============================================================================
# MKIT-DomQuery · uninstall.ps1 (https://domquery.de)
# Repository: https://github.com/Only4Demo/MKIT-DomQuery · Lizenz: MIT
# ------------------------------------------------------------------------------
# ZWECK & FUNKTION:
#   Windows-Deinstallationsskript für MKIT-DomQuery (PowerShell 5.1 & PowerShell 7+).
#   Entfernt %USERPROFILE%\.domquery\ sowie den Profil-Eintrag. Mit -Purge werden
#   optional auch lokale Protokolle und Exports unter %USERPROFILE%\_\DomQuery\ gelöscht.
# ------------------------------------------------------------------------------
# RECHTLICHE HINWEISE & EU AI ACT (ART. 50):
#   AI GENERATED – Unter Einsatz Künstlicher Intelligenz erstellt/gepflegt.
#   Verwende Code mit Vorsicht. Kein Support · Bereitstellung 'AS IS' ohne
#   Gewährleistung oder Haftung für Systemschäden (Nutzung auf eigene Gefahr). Rein technische Prüfung über öffentliche
#   RDAP-, WHOIS- und DNS-Schnittstellen ohne Gewähr. Keine Marken- oder
#   Rechtsberatung (vor Registrierung stets DPMA/EUIPO/WIPO prüfen).
# ==============================================================================

param([switch]$Purge)

Write-Host "🧹 Starte Deinstallation von MKIT-DomQuery..." -ForegroundColor Cyan
$dirs = @((Join-Path $HOME ".domquery"), (Join-Path $HOME ".domcheck"))
foreach ($d in $dirs) { if (Test-Path $d) { Remove-Item $d -Recurse -Force -ErrorAction SilentlyContinue } }

$profiles = @(
    $PROFILE,
    (Join-Path $HOME "Documents\PowerShell\Microsoft.PowerShell_profile.ps1"),
    (Join-Path $HOME "Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1")
) | Select-Object -Unique

foreach ($p in $profiles) {
    if ($p -and (Test-Path $p)) {
        $lines = Get-Content $p -Encoding UTF8 | Where-Object { $_ -notmatch 'MKIT-DomQuery|M1K3-DomCheck|\.domquery|\.domcheck|domquery\.ps1|domain_check_toolkit\.ps1' }
        Set-Content -Path $p -Value $lines -Encoding UTF8
    }
}

Get-ChildItem Function:\domq-* -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
Get-ChildItem Function:\domchk-* -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue

$logDir = Join-Path (Join-Path $HOME "_") "DomQuery"
if ($Purge -and (Test-Path $logDir)) {
    Remove-Item $logDir -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "🗑️  Verlaufs- & Export-Ordner (~\_\DomQuery) entfernt." -ForegroundColor Yellow
} elseif (Test-Path $logDir) {
    Write-Host "ℹ️  Deine Protokolle & Exports unter ~\_\DomQuery blieben erhalten (für Komplett-Löschung: -Purge)."
}

Write-Host "✅ MKIT-DomQuery wurde vollständig entfernt." -ForegroundColor Green
