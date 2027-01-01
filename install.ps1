# ==============================================================================
# MKIT-DomQuery · install.ps1 (https://domquery.de)
# Repository: https://github.com/Only4Demo/MKIT-DomQuery · Lizenz: MIT
# ------------------------------------------------------------------------------
# ZWECK & FUNKTION:
#   Windows-Installationsskript für MKIT-DomQuery (PowerShell 5.1 & PowerShell 7+).
#   Installiert das Toolkit nach %USERPROFILE%\.domquery\, merkt sich den Quellpfad
#   (.source_path, inkl. UNC-Netzwerkpfaden) und richtet das PowerShell-Profil ein.
# ------------------------------------------------------------------------------
# RECHTLICHE HINWEISE & EU AI ACT (ART. 50):
#   AI GENERATED – Unter Einsatz Künstlicher Intelligenz erstellt/gepflegt.
#   Verwende Code mit Vorsicht. Kein Support · Bereitstellung 'AS IS' ohne
#   Gewährleistung oder Haftung für Systemschäden (Nutzung auf eigene Gefahr). Rein technische Prüfung über öffentliche
#   RDAP-, WHOIS- und DNS-Schnittstellen ohne Gewähr. Keine Marken- oder
#   Rechtsberatung (vor Registrierung stets DPMA/EUIPO/WIPO prüfen).
# ==============================================================================

Get-ChildItem Function:\domchk-* -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
# AI GENERATED (Created with AI assistance)
$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$TargetDir = Join-Path $env:USERPROFILE ".domquery"

Write-Host "🧹 Bereinige alte Dateien, Ordner und PowerShell-Profile..."
$oldDomChkDir = Join-Path $env:USERPROFILE ".domcheck"
    $newDomQDir   = Join-Path $env:USERPROFILE ".domquery"
    if (-not (Test-Path $newDomQDir)) { New-Item -ItemType Directory -Force -Path $newDomQDir | Out-Null }
    $oldFav = Join-Path $oldDomChkDir "favorites.txt"
    $newFav = Join-Path $newDomQDir "favorites.txt"
    if (Test-Path $oldFav) {
        if (-not (Test-Path $newFav)) { New-Item -ItemType File -Force -Path $newFav | Out-Null }
        $merged = @(Get-Content $newFav -Encoding UTF8 -ErrorAction SilentlyContinue) + @(Get-Content $oldFav -Encoding UTF8 -ErrorAction SilentlyContinue) | ForEach-Object { $_.Trim() } | Where-Object { $_ } | Select-Object -Unique
        Set-Content -Path $newFav -Value $merged -Encoding UTF8
    }
    if (Test-Path $oldDomChkDir) { Remove-Item $oldDomChkDir -Recurse -Force -ErrorAction SilentlyContinue }
    Remove-Item (Join-Path (Join-Path $HOME ".domquery") "domain_check_toolkit.*") -Force -ErrorAction SilentlyContinue
    $oldLogDir = Join-Path (Join-Path $env:USERPROFILE "_") "DomCheck"
    $newLogDir = Join-Path (Join-Path $env:USERPROFILE "_") "DomQuery"
    if (Test-Path $oldLogDir) {
        if (-not (Test-Path $newLogDir)) { New-Item -ItemType Directory -Force -Path $newLogDir | Out-Null }
        Get-ChildItem -Path $oldLogDir -File -ErrorAction SilentlyContinue | ForEach-Object {
            $dest = Join-Path $newLogDir $_.Name
            if (-not (Test-Path $dest)) { Move-Item -Path $_.FullName -Destination $dest -ErrorAction SilentlyContinue }
        }
        if ((Get-ChildItem -Path $oldLogDir -Force -ErrorAction SilentlyContinue).Count -eq 0) {
            Remove-Item -Path $oldLogDir -Force -ErrorAction SilentlyContinue
        }
    }
Remove-Item "$env:USERPROFILE\.domquery\PROMPT_FORTSETZUNG.md","$env:USERPROFILE\.domquery\PROMPT_FORTSETZUNGS.md" -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path (Join-Path $env:USERPROFILE "_\DomQuery") | Out-Null
Set-Content -Path (Join-Path $TargetDir ".source_path") -Value $ScriptDir -Encoding UTF8
Get-ChildItem -Path $ScriptDir -File | ForEach-Object { Copy-Item -Path $_.FullName -Destination (Join-Path $TargetDir $_.Name) -Force }

$Desktop = [Environment]::GetFolderPath("Desktop")
$Downloads = Join-Path $env:USERPROFILE "Downloads"
foreach ($base in @($env:USERPROFILE, $Desktop, $Downloads)) {
    if ($base -and (Test-Path $base)) {
        foreach ($old in @("Domain_Check_Backups", "_DomainCheckBackup", "_DomCheckSAFE", "_MKIT-DomQuery")) {
            $cand = Join-Path $base $old
            if ((Test-Path $cand) -and ($cand -ne $ScriptDir)) { Remove-Item -Path $cand -Recurse -Force -ErrorAction SilentlyContinue }
        }
    }
}

$Docs = [Environment]::GetFolderPath("MyDocuments")
$Profiles = @(
    $PROFILE,
    (Join-Path $Docs "WindowsPowerShell\Microsoft.PowerShell_profile.ps1"),
    (Join-Path $Docs "PowerShell\Microsoft.PowerShell_profile.ps1")
) | Select-Object -Unique

$ActivePs1 = Join-Path $TargetDir "domquery.ps1", "mcp_server.py"
$Block = "`r`n# >>> DOMCHECK TOOLKIT >>>`r`nif (Test-Path `"$ActivePs1`") { . `"$ActivePs1`" }`r`n# <<< DOMCHECK TOOLKIT <<<"

foreach ($prof in $Profiles) {
    $pDir = Split-Path -Parent $prof
    if (-not (Test-Path $pDir)) { New-Item -ItemType Directory -Force -Path $pDir | Out-Null }
    if (-not (Test-Path $prof)) { New-Item -ItemType File -Force -Path $prof | Out-Null }
    $Content = Get-Content -Path $prof -Raw -ErrorAction SilentlyContinue
    if ($null -eq $Content) { $Content = "" }
    $Content = [regex]::Replace($Content, "(?s)# >>> DOMCHECK TOOLKIT >>>.*?# <<< DOMCHECK TOOLKIT <<<\r?\n*", "").TrimEnd()
    Set-Content -Path $prof -Value ($Content + "`r`n" + $Block) -Encoding UTF8
    Write-Host "✅ Profil aktualisiert: $prof"
}
$dqOut = Join-Path $env:USERPROFILE "_\DomQuery"
if (Test-Path $dqOut) {
    foreach ($sub in @("brand","cards","exports","exposes","logs","snapshots")) { New-Item -ItemType Directory -Path (Join-Path $dqOut $sub) -Force | Out-Null }
    Get-ChildItem -Path $dqOut -File -Filter "expose_*" | Move-Item -Destination (Join-Path $dqOut "exposes") -ErrorAction SilentlyContinue
    Get-ChildItem -Path $dqOut -File -Filter "branddraft_*" | Move-Item -Destination (Join-Path $dqOut "brand") -ErrorAction SilentlyContinue
    Get-ChildItem -Path $dqOut -File -Filter "domq-card-*" | Move-Item -Destination (Join-Path $dqOut "cards") -ErrorAction SilentlyContinue
    Get-ChildItem -Path $dqOut -File | Where-Object { $_.Name -like "generierte_*" -or $_.Name -like "freie_*" } | Move-Item -Destination (Join-Path $dqOut "exports") -ErrorAction SilentlyContinue
    Get-ChildItem -Path $dqOut -File | Where-Object { $_.Name -like "verlauf_*" -or $_.Name -like "testlauf_*" } | Move-Item -Destination (Join-Path $dqOut "logs") -ErrorAction SilentlyContinue
    Get-ChildItem -Path (Join-Path $dqOut "logs") -Filter "testlauf_test_*.log" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -Skip 3 | Remove-Item -Force -ErrorAction SilentlyContinue
    Get-ChildItem -Path (Join-Path $dqOut "logs") -Filter "*mysamplename*" -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
}
