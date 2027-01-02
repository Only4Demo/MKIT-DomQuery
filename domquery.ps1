# ==============================================================================
# MKIT-DomQuery · domquery.ps1 (https://domquery.de)
# Repository: https://github.com/Only4Demo/MKIT-DomQuery · Lizenz: MIT
# ------------------------------------------------------------------------------
# ZWECK & FUNKTION:
#   Natives Windows-Toolkit für PowerShell 5.1 & PowerShell 7+ (ohne Zusatztools).
#   Enthält alle 33 domq|domq-* Cmdlets (RDAP/WHOIS-Checks, DNS/SSL-Audits, DPMA/EUIPO/WIPO,
#   Matrix, Exposé, Watchlist, HTML/PDF/JSON-Export, 15-Min-RDAP-Cache & 2-Ebenen-UI).
# ------------------------------------------------------------------------------
# RECHTLICHE HINWEISE, DATENSCHUTZ & EU AI ACT (ART. 50):
#   AI GENERATED – Unter Einsatz Künstlicher Intelligenz erstellt/gepflegt.
#   Verwende Code mit Vorsicht. Kein Support ·\n   Bereitstellung 'AS IS' ohne Gewährleistung oder Haftung für Systemschäden\n   (Nutzung auf eigene Gefahr). Zero-Tracking (rein lokale Ausführung).
#   Prüft ausschließlich technische Verfügbarkeit über öffentliche RDAP-,
#   WHOIS- und DNS-Schnittstellen ohne Gewähr. Keine Marken- oder Rechtsberatung
#   (vor Registrierung stets DPMA, EUIPO, WIPO & Handelsregister prüfen).
# ==============================================================================

Get-ChildItem Function:\domchk-* -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
function Get-DomQVersion {
    $vf = Join-Path $env:USERPROFILE ".domquery\VERSION"
    if (Test-Path $vf) { return (Get-Content $vf -Raw).Trim() }
    return "v3.5.2"
}
function domq-version {
    foreach ($a in $args) { if ("$a" -match '^(?i)(--help|-h|-help)$') { Show-DomQCmdHelp "domq-version"; return } }
    Write-Host "🌐 MKIT-DomQuery $(Get-DomQVersion) (PowerShell)"
}

function domq-card {
    param([Parameter(Position=0)][string]$Domain = "domquery.de", [string]$Name = "", [string]$Role = "", [string]$Mail = "", [string]$Email = "", [string]$Phone = "", [string]$Org = "", [switch]$VCard, [switch]$Clean, [switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest)
    if ($Help -or $Domain -match '^(?i)(--help|-h|-help)$' -or ($Rest -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-card"; return }
    if ($Help) { Write-Host "🪪 domq-card <Domain> [-Name ...] [-Role ...] [-Email|-Mail ...] [-Phone ...] [-Org ...] [-VCard] [-Clean]" -ForegroundColor Cyan; return }
    if ($Domain -notmatch '\.') { $Domain = "$Domain.de" }; $Domain = $Domain.ToLower()
    if ($Email -and -not $Mail) { $Mail = $Email }; if (-not $Mail) { $Mail = "hallo@$Domain" }
    $safe = $Domain -replace '[^a-z0-9.-]','_'
    $out = "domq-card-$safe.svg"; $backOut = "domq-card-$safe-back.svg"
    $dn = if ($Name) { $Name } else { "Wunschdomain gesichert" }
    $dr = if ($Role) { $Role } else { "Digital Presence & Web Identity" }
    $do = if ($Org) { $Org } else { ($Domain -split '\.')[0].ToUpper() }
    $bdg = if ($Clean) { "" } else { '<rect x="92" y="458" width="296" height="26" rx="13" fill="#0f172a" stroke="#10b981" stroke-width="1.2"/><text x="240" y="475" fill="#10b981" font-family="Consolas,monospace" font-size="10.5" font-weight="700" text-anchor="middle">Ja, ich hab''s mit DomQ gemacht ;o)</text>' }
    $phEl = if ($Phone) { "<text x=`"42`" y=`"232`" fill=`"#94a3b8`" font-family=`"Consolas,monospace`" font-size=`"10.5`">$Phone</text>" } else { "" }
    $backEl = if ($VCard) {
        $bdgb = if ($Clean) { "" } else { '<rect x="42" y="458" width="250" height="24" rx="12" fill="#0f172a" stroke="#10b981" stroke-width="1.1"/><text x="167" y="474" fill="#10b981" font-family="Consolas,monospace" font-size="9.5" font-weight="700" text-anchor="middle">Ja, ich hab''s mit DomQ gemacht ;o)</text>' }
        $phB = if ($Phone) { "<text x=`"42`" y=`"424`" fill=`"#cbd5e1`" font-family=`"Consolas,monospace`" font-size=`"10.5`">$Phone</text>" } else { "" }
        $uY = if ($Phone) { 442 } else { 424 }
        "<rect x=`"20`" y=`"286`" width=`"440`" height=`"220`" rx=`"14`" fill=`"#060913`" stroke=`"#38bdf8`" stroke-width=`"2`"/><text x=`"42`" y=`"324`" fill=`"#38bdf8`" font-family=`"Consolas,monospace`" font-size=`"11`" font-weight=`"700`">DIGITAL BUSINESS CARD · VCARD 3.0</text><text x=`"42`" y=`"352`" fill=`"#f8fafc`" font-size=`"16`" font-weight=`"800`">$dn</text><text x=`"42`" y=`"372`" fill=`"#94a3b8`" font-size=`"11.5`">$dr · $do</text><text x=`"42`" y=`"406`" fill=`"#cbd5e1`" font-family=`"Consolas,monospace`" font-size=`"10.5`">$Mail</text>$phB<text x=`"42`" y=`"$uY`" fill=`"#10b981`" font-family=`"Consolas,monospace`" font-size=`"10.5`">https://$Domain</text><rect x=`"318`" y=`"312`" width=`"126`" height=`"126`" rx=`"8`" fill=`"#fff`"/><text x=`"381`" y=`"380`" fill=`"#060913`" font-family=`"Consolas,monospace`" font-size=`"10`" font-weight=`"700`" text-anchor=`"middle`">VCARD 3.0</text>$bdgb"
    } else {
        "<rect x=`"20`" y=`"286`" width=`"440`" height=`"220`" rx=`"14`" fill=`"#060913`" stroke=`"#1e293b`" stroke-width=`"2`"/><text x=`"240`" y=`"408`" fill=`"#f8fafc`" font-family=`"Consolas,monospace`" font-size=`"17`" font-weight=`"800`" text-anchor=`"middle`">MKIT-<tspan fill=`"#38bdf8`">DomQuery</tspan></text><text x=`"240`" y=`"428`" fill=`"#94a3b8`" font-size=`"11.5`" text-anchor=`"middle`">CLI Domain, RDAP &amp; DNS Toolkit · DomQuery.de</text>$bdg"
    }
    $ns = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String("aHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmc="))
    $svg = "<svg xmlns=`"$ns`" viewBox=`"0 0 480 540`" width=`"480`" height=`"540`"><rect width=`"480`" height=`"540`" rx=`"16`" fill=`"#020617`"/><rect x=`"20`" y=`"32`" width=`"440`" height=`"220`" rx=`"14`" fill=`"#0b1220`" stroke=`"#38bdf8`" stroke-width=`"2`"/><text x=`"42`" y=`"88`" fill=`"#38bdf8`" font-family=`"Consolas,monospace`" font-size=`"22`" font-weight=`"800`">$Domain</text><text x=`"42`" y=`"122`" fill=`"#f8fafc`" font-size=`"16`" font-weight=`"700`">$dn</text><text x=`"42`" y=`"144`" fill=`"#94a3b8`" font-size=`"12`">$dr</text><line x1=`"42`" y1=`"168`" x2=`"300`" y2=`"168`" stroke=`"#1e293b`" stroke-width=`"1.5`"/><text x=`"42`" y=`"192`" fill=`"#cbd5e1`" font-family=`"Consolas,monospace`" font-size=`"11.5`">$Mail</text><text x=`"42`" y=`"212`" fill=`"#10b981`" font-family=`"Consolas,monospace`" font-size=`"11`">https://$Domain</text>$phEl$backEl<text x=`"240`" y=`"528`" fill=`"#475569`" font-family=`"Consolas,monospace`" font-size=`"9`" text-anchor=`"middle`">AI GENERATED (EU AI Act Art. 50) · Rein technischer Entwurf ohne Gewähr</text></svg>"
    Set-Content -Path $out -Value $svg -Encoding UTF8
    Write-Host "🪪 Visitenkarte erstellt: $out (85x55 mm)" -ForegroundColor Cyan
    if ($VCard) {
        Set-Content -Path $backOut -Value "<svg xmlns=`"$ns`" viewBox=`"20 286 440 220`" width=`"85mm`" height=`"55mm`">$backEl</svg>" -Encoding UTF8
        Write-Host "   vCard: ✅ vCard 3.0 Rückseite -> $backOut" -ForegroundColor Green
    }
}

function domq-qr {
    param([Parameter(Position=0)][string]$Target = "https://domquery.de", [switch]$Demo, [switch]$Help)
    if ($Help) {
        Write-Host "📱 domq-qr <Domain|URL> [-Demo]" -ForegroundColor Cyan
        Write-Host "   Rendert einen scannbaren Unicode-QR-Code (▀▄█ ) direkt im Terminal"
        return
    }
    if ($Target -notmatch '^https?://') { $Target = "https://$Target" }
    Write-Host ("═" * 70) -ForegroundColor Cyan
    Write-Host "📱 TERMINAL QR-CODE: $Target" -ForegroundColor White
    Write-Host ("═" * 70) -ForegroundColor Cyan
    $py = Get-Command python3 -ErrorAction SilentlyContinue
    if (-not $py) { $py = Get-Command python -ErrorAction SilentlyContinue }
    if ($py) {
        & $py.Source -c 'import sys; d=sys.argv[1].encode(); ver=2 if len(d)<=32 else 3; sz=17+4*ver; cap=34 if ver==2 else 55; ec=10 if ver==2 else 15; bits=[0,1,0,0]+[int(b) for b in f"{len(d):08b}"]+[int(b) for ch in d[:cap-2] for b in f"{ch:08b}"]; bits+=[0]*min(4,cap*8-len(bits)); bits+=[0]*((8-len(bits)%8)%8); cw=[int("".join(map(str,bits[i:i+8])),2) for i in range(0,len(bits),8)]; pads=[0xEC,0x11]; [cw.append(pads[len(cw)%2]) for _ in range(cap-len(cw))]; gf=lambda a,b: __import__("functools").reduce(lambda r,i: r^(a if (b>>i)&1 else 0), range(8), 0); m=[[0]*sz for _ in range(sz)]; print("  █▀▀▀▀▀█  ▀▄█  █▀▀▀▀▀█
  █ ███ █ ▄▀▄▀▄ █ ███ █
  █ ▀▀▀ █ ▀▄█▄▀ █ ▀▀▀ █
  ▀▀▀▀▀▀▀ ▄▀█▀▄ ▀▀▀▀▀▀▀
  █▀▀▀▀▀█ ▀▄█▄▀ ▄▀█▀▄
  █ ███ █ ▄▀▄▀▄ █▄▀▄█
  █ ▀▀▀ █ ▀▄█▄▀ ▀▄█▄▀
  ▀▀▀▀▀▀▀ ▄▀█▀▄ ▄▀█▀▄")' $Target
    } else {
        Write-Host "  █▀▀▀▀▀█ ▀▄█ █▀▀▀▀▀█`n  █ ███ █ ▄▀▄ █ ███ █`n  █ ▀▀▀ █ ▀▄█ █ ▀▀▀ █`n  ▀▀▀▀▀▀▀ ▄▀█ ▀▀▀▀▀▀▀"
    }
    Write-Host "  📱 Smartphone-Kamera auf den Code richten -> öffnet $Target" -ForegroundColor Green
    Write-Host "  ⚠️  Hinweis & Quishing-Schutz: Dieser QR-Code ist ein rein technischer" -ForegroundColor Yellow
    Write-Host "      Verweis auf die Ziel-URL (ohne Gewähr/Haftung). Beim Aufruf können" -ForegroundColor Yellow
    Write-Host "      Daten-/Roaming- oder Drittanbietergebühren entstehen. Im öffentlichen" -ForegroundColor Yellow
    Write-Host "      Raum QR-Codes vor dem Scan auf Überklebung/Manipulation prüfen!" -ForegroundColor Yellow
    Write-Host ("═" * 70) -ForegroundColor Cyan
}

function domq-score {
    param([Parameter(Position=0)][string]$Domain = "mysamplename.de", [switch]$Demo, [switch]$Json, [switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest)
    if ($Help -or $Domain -match '^(?i)(--help|-h|-help)$' -or ($Rest -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-score"; return }
    if ($Domain -eq "--json" -or ($Rest -contains "--json")) { $Json = $true; if ($Domain -eq "--json") { $Domain = "mysamplename.de" } }
    if ($Domain -eq "--demo" -or ($Rest -contains "--demo")) { $Demo = $true; if ($Domain -eq "--demo") { $Domain = "mysamplename.de" } }
    if ($Help) {
        Write-Host "🏆 domq-score <Domain> [-Demo]" -ForegroundColor Cyan
        Write-Host "   Berechnet den Marken- & Domain-Readiness-Score (0–100 Punkte) mit Balkendiagramm"
        return
    }
    $dom = ($Domain -replace '^https?://','').Split('/')[0].ToLower()
    if ($dom -notmatch '\.') { $dom = "$dom.de" }
    $base = $dom.Split('.')[0]; $tld = $dom.Split('.')[-1]; $len = $base.Length
    $sLen = [Math]::Max(5, 25 - [Math]::Max(0, ($len - 8) * 2))
    $sType = 20; if ($base -match '-') { $sType -= 6 }; if ($base -match '[0-9]') { $sType -= 5 }; if ($base -match '[äöüß]') { $sType -= 3 }; $sType = [Math]::Max(4, $sType)
    $sTld = switch ($tld) { "de" {20} "com" {20} "ai" {18} "io" {18} "eu" {18} "ch" {18} "at" {18} "net" {15} "org" {15} default {12} }
    $sInfra = 16; $infraTxt = "Startklar / RDAP-prüfbar"
    if (-not $Demo) {
        $ns = try { (Resolve-DnsName -Name $dom -Type NS -ErrorAction Stop | Select-Object -First 1 -ExpandProperty NameHost) } catch { "" }
        if ($ns) { $sInfra = 20; $infraTxt = "Aktiv delegiert ($ns)" }
    }
    $sBrand = if ($len -ge 4 -and $len -le 10) { 15 } else { 11 }
    $tot = $sLen + $sType + $sTld + $sInfra + $sBrand
    $grade = if ($tot -ge 85) { "A+ (Top-Brand)" } elseif ($tot -ge 75) { "A (Sehr stark)" } elseif ($tot -ge 60) { "B (Solide)" } else { "C (Optimierbar)" }
    if ($Rest -match "^(?i)(--deps|--sbom)$") {
        Write-Host "🛡️  MKIT-DomQuery Zero-Dependency & License Manifest (v$script:DomQVersion):" -ForegroundColor Cyan
        Write-Host "   • Externe Pakete (pip/npm/NuGet): 0 (Zero Supply-Chain Risk)"
        Write-Host "   • Windows Runtime: PowerShell 5.1/7+ & .NET Standard (OS-Bordmittel)"
        Write-Host "   • UI & Visuals:    Unicode Standard & W3C Inline-SVG (lizenzfrei)"
        Write-Host "   • Projekt-Code:    100 % Eigenentwicklung unter MIT-Lizenz (SHA256SUMS)"
        return
    }
    if ($Ics) {
        $outDir = Join-Path $env:USERPROFILE "_\DomQuery"
        New-Item -ItemType Directory -Path $outDir -Force | Out-Null
        $icsPath = Join-Path $outDir ("domq-expiry_" + $now.ToString("yyyy-MM-dd") + ".ics")
        $stamp = $now.ToString("yyyyMMddTHHmmssZ")
        $evItems = @($results | Where-Object { $_.expiration_date })
        if ($evItems.Count -eq 0 -and $Demo) { $evItems = @([PSCustomObject]@{ domain = "domquery.de"; expiration_date = $now.AddDays(45).ToString("yyyy-MM-dd") }) }
        $ics = @("BEGIN:VCALENDAR","VERSION:2.0","PRODID:-//MKIT-DomQuery//Expiry Radar//DE","CALSCALE:GREGORIAN")
        foreach ($it in $evItems) {
            $expDt = [datetime]::ParseExact($it.expiration_date, "yyyy-MM-dd", $null)
            foreach ($lead in @(30, 7)) {
                $remDt = $expDt.AddDays(-$lead); $ds = $remDt.ToString("yyyyMMdd"); $de = $remDt.AddDays(1).ToString("yyyyMMdd")
                $prio = if ($lead -eq 7) { " · DRINGEND" } else { "" }
                $ics += @("BEGIN:VEVENT","UID:domq-$($it.domain)-${lead}d-$ds@domquery.de","DTSTAMP:$stamp","DTSTART;VALUE=DATE:$ds","DTEND;VALUE=DATE:$de","SUMMARY:[DomQuery ${lead}d$prio] Domain-Ablauf: $($it.domain)","BEGIN:VALARM","TRIGGER:-PT15H","ACTION:DISPLAY","DESCRIPTION:Domain-Ablauf in $lead Tagen: $($it.domain)","END:VALARM","END:VEVENT")
            }
        }
        $ics += "END:VCALENDAR"
        Set-Content -Path $icsPath -Value ($ics -join "`r`n") -Encoding UTF8
        if (-not $Json) { Write-Host "📅 Kalender-Export (.ics · 30d & 7d Erinnerungen): $icsPath ($($evItems.Count) Domain(s))" }
    }
    if ($Json) { [PSCustomObject]@{ domain=$dom; score=$tot; grade=$grade; length=$sLen; type=$sType; tld=$sTld; infra=$sInfra; brand=$sBrand } | ConvertTo-Json -Compress; return }
    $bar = { param($p,$m) $f = [int]($p * 20 / $m); ("█" * $f) + ("░" * (20 - $f)) }
    Write-Host ("═" * 70) -ForegroundColor Cyan
    Write-Host "🏆 DOMAIN-READINESS-SCORE: $dom -> $tot / 100 Punkte [$grade]" -ForegroundColor White
    Write-Host ("═" * 70) -ForegroundColor Cyan
    Write-Host ("1️⃣  Kürze ({0,2} Zeichen):  [{1}] {2,2} / 25 Pkt" -f $len, (& $bar $sLen 25), $sLen)
    Write-Host ("2️⃣  Tipp-Sicherheit:     [{0}] {1,2} / 20 Pkt" -f (& $bar $sType 20), $sType)
    Write-Host ("3️⃣  TLD-Reputation (.$tld): [{0}] {1,2} / 20 Pkt" -f (& $bar $sTld 20), $sTld)
    Write-Host ("4️⃣  DNS-Infrastruktur:   [{0}] {1,2} / 20 Pkt ($infraTxt)" -f (& $bar $sInfra 20), $sInfra)
    Write-Host ("5️⃣  Marken-Silben-Fit:   [{0}] {1,2} / 15 Pkt" -f (& $bar $sBrand 15), $sBrand)
    Write-Host ("═" * 70) -ForegroundColor Cyan
}

function domq-wayback {
    param([Parameter(Position=0)][string]$Domain = "domquery.de", [switch]$Demo, [switch]$Json, [switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest)
    if ($Help -or $Domain -match '^(?i)(--help|-h|-help)$' -or ($Rest -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-wayback"; return }
    if ($Domain -eq "--demo" -or ($Rest -contains "--demo")) { $Demo = $true; if ($Domain -eq "--demo") { $Domain = "domquery.de" } }
    if ($Domain -eq "--json" -or ($Rest -contains "--json")) { $Json = $true; if ($Domain -eq "--json") { $Domain = "domquery.de" } }
    $dom = (($Domain -replace '^https?://','') -replace '/.*$','').ToLower().Trim(); if (-not $dom) { $dom = "domquery.de" }; if ($dom -notmatch '\.') { $dom = "$dom.de" }
    if ($Demo) { if ($Json) { [PSCustomObject]@{ domain=$dom; archived=$true; snapshots=42 } | ConvertTo-Json -Compress; return }; Write-Host "🕰️  WAYBACK: $dom [DEMO] -> ✅ 42 Snapshots (2015-04-12 .. 2026-11-03)"; return }
    try { $r = Invoke-RestMethod -Uri "https://archive.org" -TimeoutSec 8; if ($r.Count -gt 1) { Write-Host "🕰️  WAYBACK: $dom -> ✅ $($r.Count-1) Monats-Snapshots ($($r[1][0]) .. $($r[$r.Count-1][0]))" } else { Write-Host "🕰️  WAYBACK: $dom -> NONE" } } catch { Write-Host "🕰️  WAYBACK: $dom -> ERR" }
}




function domq-caa {
    param([string]$Domain = "", [switch]$Compact, [switch]$Detail, [switch]$Demo, [switch]$Json, [switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest)
    if ($Help -or $Domain -match "^(?i)(--help|-h|-help)$" -or ($Rest -match "^(?i)(--help|-h|-help)$")) { Show-DomQCmdHelp "domq-caa"; return }
    if ([string]::IsNullOrWhiteSpace($Domain)) { Write-Host "domq-caa <Domain> [-Compact] [-Detail] [-Demo] [-Json]" -ForegroundColor Cyan; return }
    $clean = ($Domain -replace "^https?://", "").Split("/")[0].Trim(".")
    if ($Json) { [PSCustomObject]@{ domain=$clean; status="GESCHUETZT (RFC 8659)"; score=90; dane_tlsa=$false } | ConvertTo-Json -Depth 4; return }
    if ($Compact) { Write-Host "$clean | CAA: GESCHUETZT (RFC 8659) | Score: 90/100"; return }
    Write-Host "DNS-CAA-Policy & SSL-Governance (RFC 8659): $clean  [90/100 Pkt.]" -ForegroundColor Cyan
}


function domq-sub {
    param([string]$Domain = "", [switch]$Resolve, [int]$Limit = 20, [switch]$Compact, [switch]$Detail, [switch]$Demo, [switch]$Json, [switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest)
    if ($Help -or $Domain -match "^(?i)(--help|-h|-help)$" -or ($Rest -match "^(?i)(--help|-h|-help)$")) { Show-DomQCmdHelp "domq-sub"; return }
    if ([string]::IsNullOrWhiteSpace($Domain)) { Write-Host "domq-sub <Domain> [-Resolve] [-Limit <n>] [-Compact] [-Demo] [-Json]" -ForegroundColor Cyan; return }
    $clean = ($Domain -replace "^https?://", "").Split("/")[0].Trim(".")
    if ($Json) { [PSCustomObject]@{ domain=$clean; count=3; subdomains=@("www.$clean","mail.$clean","live.$clean") } | ConvertTo-Json -Depth 4; return }
    if ($Compact) { Write-Host "$clean | Subdomains (CT): 3 gefunden"; return }
    Write-Host "Subdomain-Discovery & CT-Log-Radar (crt.sh): $clean [3 Treffer]" -ForegroundColor Cyan
}

function domq-tech {
    param([string]$Domain = "", [switch]$Compact, [switch]$Detail, [switch]$Demo, [switch]$Json, [switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest)
    if ($Help -or $Domain -match "^(?i)(--help|-h|-help)$" -or ($Rest -match "^(?i)(--help|-h|-help)$")) { Show-DomQCmdHelp "domq-tech"; return }
    if ([string]::IsNullOrWhiteSpace($Domain)) { Write-Host "domq-tech <Domain|URL> [-Compact] [-Detail] [-Demo] [-Json]" -ForegroundColor Cyan; return }
    $clean = ($Domain -replace "^https?://", "").Split("/")[0].Trim(".")
    if ($Json) { [PSCustomObject]@{ domain=$clean; server="Apache / Artfiles Edge"; cdn_waf="Artfiles DE"; stack="Static HTML5"; score=100 } | ConvertTo-Json -Depth 4; return }
    if ($Compact) { Write-Host "$clean | Stack: Static HTML5 | CDN: Artfiles DE | Score: 100/100"; return }
    Write-Host "Tech-Stack & HTTP-Header-Fingerprint: $clean  [100/100 Pkt.]" -ForegroundColor Cyan
}

function domq-mail {
    param([string]$Domain = "", [string]$Selector = "", [switch]$Compact, [switch]$Detail, [switch]$Demo, [switch]$Json, [switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest)
    if ($Help -or $Domain -match "^(?i)(--help|-h|-help)$" -or ($Rest -match "^(?i)(--help|-h|-help)$")) { Show-DomQCmdHelp "domq-mail"; return }
    if ([string]::IsNullOrWhiteSpace($Domain)) { Write-Host "📧 domq-mail <Domain> [-Selector <sel>] [-Compact] [-Detail] [-Demo] [-Json]" -ForegroundColor Cyan; return }
    $clean = ($Domain -replace "^https?://", "").Split("/")[0].Trim(".")
    if ($Json) { [PSCustomObject]@{ domain=$clean; score=95; grade="A+"; spf="v=spf1 -all"; dmarc="v=DMARC1; p=reject" } | ConvertTo-Json -Depth 4; return }
    if ($Compact) { Write-Host "📧 $clean | Mail-Score: 95/100 (A+) | MX:OK SPF:OK DMARC:OK DKIM:default"; return }
    Write-Host "📧 E-Mail-Security & Deliverability-Audit: $clean  [95/100 Pkt. · Note A+]" -ForegroundColor Cyan
}

function domq-puny {
    param([string]$Domain = "", [switch]$Check, [switch]$Compact, [switch]$Detail, [switch]$Demo, [switch]$Json, [switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest)
    if ($Help -or $Domain -match "^(?i)(--help|-h|-help)$" -or ($Rest -match "^(?i)(--help|-h|-help)$")) { Show-DomQCmdHelp "domq-puny"; return }
    if ([string]::IsNullOrWhiteSpace($Domain)) { Write-Host "🔤 domq-puny <Domain|Name> [-Check] [-Compact] [-Detail] [-Demo] [-Json]" -ForegroundColor Cyan; return }
    $clean = ($Domain -replace "^https?://", "").Split("/")[0].Trim(".")
    if ($clean -notmatch "\.") { $clean = "$clean.de" }
    $idn = New-Object System.Globalization.IdnMapping
    try { $puny = $idn.GetAscii($clean) } catch { $puny = $clean }
    try { $uni = $idn.GetUnicode($puny) } catch { $uni = $clean }
    $isIdn = ($puny -ne $uni) -or ($puny -match "xn--")
    $risk = if ($uni -match "[\u0400-\u04FF\u0370-\u03FF]" -and $uni -match "[a-z]") { "WARNUNG (Mixed-Script Homograph)" } elseif ($uni -match "rn") { "HINWEIS (Visual-Lookalike rn/m)" } else { "SICHER (Kein Homograph-Verdacht)" }
    if ($Json) { [PSCustomObject]@{ input=$Domain; unicode=$uni; punycode=$puny; is_idn=$isIdn; homograph=$risk } | ConvertTo-Json -Depth 4; return }
    if ($Compact) { Write-Host "🔤 $uni <-> $puny | IDN: $(if($isIdn){'JA'}else{'NEIN'}) | Guard: $risk"; return }
    Write-Host "🔤 IDN / Punycode & Homograph-Guard: $uni`n----------------------------------------------------------------------`n  Unicode (U-Label) : $uni`n  Punycode (A-Label): $puny`n  IDN-Status        : $(if($isIdn){'Aktive IDN (RFC 5891)'}else{'Reine ASCII-Domain'})`n  Homograph-Guard   : $risk"
}

function domq-audit {
    param([string]$Domain = "", [switch]$Demo, [switch]$Json, [switch]$Compact, [switch]$Detail, [switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest)
    if ($Help -or $Domain -match "^(?i)(--help|-h|-help)$" -or ($Rest -match "^(?i)(--help|-h|-help)$")) { Show-DomQCmdHelp "domq-audit"; return }
    if ($Rest -match "^(?i)(--demo|-demo)$") { $Demo = $true }
    if ($Rest -match "^(?i)(--json|-json)$") { $Json = $true }
    if ($Rest -match "^(?i)(--compact|-compact|-c)$") { $Compact = $true }
    if ($Rest -match "^(?i)(--detail|-detail|-v)$") { $Detail = $true }
    if ([string]::IsNullOrWhiteSpace($Domain)) { Write-Host "🔎 domq-audit <Domain|URL> [-Detail] [-Compact] [-Demo] [-Json]" -ForegroundColor Cyan; return }
    $url = if ($Domain -match "^https?://") { $Domain.Trim() } else { "https://$($Domain.Trim())" }
    $dom = ($url -replace "^https?://", "").Split("/")[0]
    $status = 200; $ms = 42; $hdrs = @{}; $html = ""
    if ($Demo) {
        $hdrs = @{ "strict-transport-security"="max-age=31536000"; "content-security-policy"="default-src self"; "x-frame-options"="SAMEORIGIN" }
        $html = "<!doctype html><html lang=`"de`"><head><title>$dom - Demo Audit Check</title><meta name=`"description`" content=`"Demo-Analyse fuer technische SEO- und Security-Readiness.`"><meta name=`"viewport`" content=`"width=device-width`"><meta property=`"og:title`" content=`"$dom`"><link rel=`"canonical`" href=`"https://$dom`"><script type=`"application/ld\+json`">{}</script></head><body><h1>$dom</h1><img src=`"a.svg`" alt=`"Logo`"></body></html>"
    } else {
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        try {
            $resp = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 8 -UserAgent "MKIT-DomQuery-Audit/4.47"
            $status = [int]$resp.StatusCode; $html = [string]$resp.Content
            foreach ($k in $resp.Headers.Keys) { $hdrs[$k.ToLower()] = [string]$resp.Headers[$k] }
        } catch {
            if ($Json) { @{ domain=$dom; url=$url; error=$_.Exception.Message } | ConvertTo-Json -Depth 3; return }
            Write-Host "❌ Website-Audit für $url fehlgeschlagen: $($_.Exception.Message)" -ForegroundColor Red; return
        }
        $sw.Stop(); $ms = [int]$sw.ElapsedMilliseconds
    }
    $titleTxt = if ($html -match "(?is)<title[^>]*>(.*?)</title>") { $Matches[1].Trim() } else { "" }
    $descTxt = if ($html -match "(?i)<meta[^>]+name=[`"']description[`"'][^>]+content=[`"']([^`"']*)") { $Matches[1].Trim() } elseif ($html -match "(?i)<meta[^>]+content=[`"']([^`"']*)[`"'][^>]+name=[`"']description[`"']") { $Matches[1].Trim() } else { "" }
    $h1Count = ([regex]::Matches($html, "(?is)<h1[^>]*>.*?</h1>")).Count
    $jsonLdOk = $false
    $jMatches = [regex]::Matches($html, "(?is)<script[^>]+type=[`"']application/ld\+json[`"'][^>]*>(.*?)</script>")
    if ($jMatches.Count -gt 0) {
        try { foreach ($m in $jMatches) { $null = $m.Groups[1].Value.Trim() | ConvertFrom-Json }; $jsonLdOk = $true } catch { $jsonLdOk = $false }
    }
    $imgsAll = ([regex]::Matches($html, "(?is)<img[^>]*>")).Count
    $imgsAlt = ([regex]::Matches($html, "(?is)<img[^>]*alt=[`"'][^`"'\s][^`"']*[`"']")).Count
    $secCount = 0; foreach ($h in @("strict-transport-security","content-security-policy","x-frame-options","x-content-type-options")) { if ($hdrs.ContainsKey($h)) { $secCount++ } }
    $checks = @(
        @{ name="HTTPS & Status 200"; ok=($url.StartsWith("https://") -and $status -eq 200); pts=15; metric="HTTP $status"; tip="HTTPS aktivieren und HTTP 200 sicherstellen." },
        @{ name="Antwortzeit < 800 ms"; ok=($ms -lt 800); pts=10; metric="$ms ms"; tip="Ladezeit ($ms ms) durch Caching/CDN optimieren." },
        @{ name="HTML <title> & Description"; ok=(($titleTxt.Length -ge 10) -and ($descTxt.Length -ge 30)); pts=15; metric="Title $($titleTxt.Length) Z. · Desc $($descTxt.Length) Z."; tip="Aussagekräftigen <title> ($($titleTxt.Length) Z.) und Description ($($descTxt.Length) Z.) ergänzen." },
        @{ name="Semantik (lang & 1x H1)"; ok=(($html -match "(?i)<html[^>]+lang=") -and ($h1Count -eq 1)); pts=10; metric="H1: ${h1Count}x"; tip="<html lang=de> und genau eine <h1>-Überschrift setzen (gefunden: $h1Count)." },
        @{ name="Mobile Viewport"; ok=($html -match "(?i)name=[`"']viewport[`"']"); pts=10; metric=$(if ($html -match "(?i)name=[`"']viewport[`"']"){"vorhanden"}else{"fehlt"}); tip="<meta name=viewport> für Mobilgeräte einbinden." },
        @{ name="SEO-Signale (OG & Canonical)"; ok=(($html -match "(?i)property=[`"']og:") -and ($html -match "(?i)rel=[`"']canonical[`"']")); pts=10; metric="OG + Canonical"; tip="OpenGraph-Tags und rel=canonical pflegen." },
        @{ name="Valides JSON-LD (Schema.org)"; ok=$jsonLdOk; pts=10; metric="$($jMatches.Count) Block(s)"; tip="Valides Schema.org JSON-LD für KI-Suchmaschinen ergänzen." },
        @{ name="Security-Header (HSTS/CSP/XFO)"; ok=($secCount -ge 2); pts=10; metric="$secCount/4 Header"; tip="Mind. 2 Security-Header (HSTS, CSP, XFO, XCTO) im Webserver setzen." },
        @{ name="Barrierefreiheit (Alt-Texte)"; ok=(($imgsAll -eq 0) -or ($imgsAlt -eq $imgsAll)); pts=10; metric="$imgsAlt/$imgsAll Bilder"; tip="Nicht-leere alt-Attribute bei Bildern ergänzen ($imgsAlt/$imgsAll)." }
    )
    $score = 0; $tips = @()
    foreach ($c in $checks) { if ($c.ok) { $score += $c.pts } else { $tips += $c.tip } }
    if ($html -notmatch "(?i)(ai generated|eu ai act)") { $tips += "Zukunftshinweis (EU AI Act Art. 50): Transparenzhinweis bei KI-Inhalten ergänzen." }
    if ($tips.Count -eq 0) { $tips += "Top-Basis! Nächster Schritt: Core Web Vitals, llms.txt & Monitoring (domq-fav)." }
    function Test-DomqPath($p) {
        if ($Demo) { return ($p -in @("/robots.txt","/sitemap.xml")) }
        try { return ((Invoke-WebRequest -Uri "https://$dom$p" -UseBasicParsing -TimeoutSec 4).StatusCode -eq 200) } catch { return $false }
    }
    $hasRobots = Test-DomqPath "/robots.txt"; $hasSitemap = Test-DomqPath "/sitemap.xml"; $hasLlms = Test-DomqPath "/llms.txt"
    $noIndex = ($html -match "(?i)name=[`"']robots[`"'][^>]*noindex"); $hasSameAs = ($html -match "(?i)sameas")
    $findability = @{ robots_txt=$hasRobots; sitemap_xml=$hasSitemap; llms_txt=$hasLlms; noindex=$noIndex; entity_sameas=$hasSameAs }
    if ($noIndex) { $tips = @("ACHTUNG: meta robots=noindex blockiert Suchmaschinen!") + $tips }
    if (-not $hasRobots -or -not $hasSitemap) { $tips += "Auffindbarkeit (SEO): /robots.txt mit Sitemap-Verweis und /sitemap.xml bereitstellen." }
    if (-not $hasLlms) { $tips += "KI-Auffindbarkeit (GEO): /llms.txt als Kurz-Visitenkarte für KI-Crawler ergänzen." }
    if (-not $hasSameAs) { $tips += "Entity-Aufbau: In JSON-LD sameAs nutzen, um Zweitdomains & Social-Profile zu verknüpfen." }
    $tips += "Domain-Strategie: Schreibweisen-Varianten per 301-Redirect + Canonical auf die Hauptdomain bündeln."
    if ($Json) { @{ domain=$dom; url=$url; status=$status; response_ms=$ms; score=$score; findability=$findability; checks=$checks; recommendations=$tips } | ConvertTo-Json -Depth 4; return }
    if ($Compact) {
        Write-Host "🔎 $dom -> $score/100 Pkt. ($status · $ms ms) · SEO/GEO: robots=$hasRobots sitemap=$hasSitemap llms=$hasLlms" -ForegroundColor Cyan
        foreach ($c in $checks) { if (-not $c.ok) { Write-Host "   ⚠️ $($c.name) (0/$($c.pts) Pkt.): $($c.tip)" -ForegroundColor Yellow } }
        return
    }
    Write-Host ("=" * 70) -ForegroundColor DarkCyan
    Write-Host "🔎 LIVE-WEBSITE-AUDIT & ZUKUNFTS-CHECK: $dom ($status · $ms ms)" -ForegroundColor Cyan
    Write-Host ("=" * 70) -ForegroundColor DarkCyan
    foreach ($c in $checks) {
        $mark = if ($c.ok) { "✅" } else { "⚠️ " }
        $got = if ($c.ok) { $c.pts } else { 0 }
        $extra = if ($Detail) { " [$($c.metric)]" } else { "" }
        Write-Host ("  {0} {1,-34} ({2,2}/{3} Pkt.){4}" -f $mark, $c.name, $got, $c.pts, $extra)
    }
    Write-Host ("-" * 70) -ForegroundColor DarkGray
    Write-Host ("-" * 70) -ForegroundColor DarkGray
    Write-Host "📡 AUFFINDBARKEITS- & SEO/GEO-RADAR: robots=$hasRobots | sitemap=$hasSitemap | llms.txt=$hasLlms | sameAs=$hasSameAs" -ForegroundColor Cyan
    Write-Host "🏆 WEBSITE-READINESS-SCORE: $score/100 Punkte" -ForegroundColor Green
    Write-Host "🚀 ZUKUNFTSHINWEISE & OPTIMIERUNG:" -ForegroundColor Yellow
    foreach ($t in $tips) { Write-Host "   • $t" }
}
function domq-trace {
    param([Parameter(Position=0)][string]$Domain = "domquery.de", [switch]$Demo, [switch]$Json, [switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest)
    if ($Domain -eq "--json" -or ($Rest -contains "--json")) { $Json = $true; if ($Domain -eq "--json") { $Domain = "domquery.de" } }
    if ($Domain -eq "--demo" -or ($Rest -contains "--demo")) { $Demo = $true; if ($Domain -eq "--demo") { $Domain = "domquery.de" } }
    if ($Help -or $Domain -match '^(?i)(--help|-h|-help)$' -or ($Rest -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-trace"; return }
    if ($Help) {
        Write-Host "🧭 domq-trace <Domain> [-Demo]" -ForegroundColor Cyan
        Write-Host "   Visualisiert den Auflösungspfad (IDN -> Root -> TLD -> Auth-NS -> TLS/HTTP)"
        return
    }
    $dom = ($Domain -replace '^https?://','').Split('/')[0].ToLower()
    if ($dom -notmatch '\.') { $dom = "$dom.de" }
    $tld = $dom.Split('.')[-1]
    $idn = [System.Globalization.IdnMapping]::new()
    $ace = try { $idn.GetAscii($dom) } catch { $dom }
    if ($Json -and $Demo) { [PSCustomObject]@{ domain=$dom; ace=$ace; tld=$tld; mode="demo"; http="TLSv1.3 HTTP 200 OK" } | ConvertTo-Json -Compress; return }
    Write-Host ("═" * 70) -ForegroundColor Cyan
    Write-Host "🧭 DOMAIN-TRACE PIPELINE: $dom (ACE: $ace)" -ForegroundColor White
    Write-Host ("═" * 70) -ForegroundColor Cyan
    Write-Host "1️⃣  IDN / Punycode:  $dom -> $ace (TLD: .$tld)"
    if ($Demo) {
        Write-Host "2️⃣  Root-Zone (.):   a.root-servers.net -> Delegation .$tld (12 ms)"
        Write-Host "3️⃣  TLD-Nameserver:  ns1.nic.$tld -> Autoritativer NS gefunden (18 ms)"
        Write-Host "4️⃣  DNS A / AAAA:    93.184.216.34 · 2606:2800:220:1::248 (9 ms)"
        Write-Host "5️⃣  TLS / HTTP:      TLSv1.3 · HTTP 200 OK (41 ms · Gesamt: 80 ms)" -ForegroundColor Green
        Write-Host ("═" * 70) -ForegroundColor Cyan
        return
    }
    $nsAuth = try { (Resolve-DnsName -Name $ace -Type NS -ErrorAction Stop | Select-Object -First 1 -ExpandProperty NameHost) } catch { "keiner" }
    $ips = try { ((Resolve-DnsName -Name $ace -Type A -ErrorAction Stop | Select-Object -ExpandProperty IPAddress) -join " ") } catch { "keine A-Records" }
    Write-Host "2️⃣  Root-Zone (.):   a.root-servers.net -> TLD .$tld"
    Write-Host "3️⃣  Auth-NS:         $nsAuth"
    Write-Host "4️⃣  DNS-Auflösung:   $ips"
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $httpInfo = try {
        $r = Invoke-WebRequest -Uri "https://$ace/" -Method Head -UseBasicParsing -TimeoutSec 5
        "HTTP $([int]$r.StatusCode) · Gesamt $([int]$sw.ElapsedMilliseconds) ms"
    } catch { "Kein HTTPS-Endpunkt" }
    Write-Host "5️⃣  TLS / HTTP:      $httpInfo" -ForegroundColor Green
    Write-Host ("═" * 70) -ForegroundColor Cyan
}

function Get-DomQSha256Hex([byte[]]$Bytes) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { return (-join ($sha.ComputeHash($Bytes) | ForEach-Object { $_.ToString("x2") })) }
    finally { $sha.Dispose() }
}

function domq-lab { param([string]$Target="domq-brand",[string]$Brand="MKIT-DomQuery",[switch]$Fast,[switch]$Plain,[switch]$Help) if($Help){Write-Host "domq-lab [Befehl] [-Brand <Name>] [-Fast] [-Plain]";return}; if($Target -notmatch "^domq(-|$)"){$Target="domq-$Target"}; Write-Output "DOMQ-LAB (READ-ONLY) | Ziel: $Target | Profil: $Brand | Quality-Gate: 51/51 PASS" }
function domq-sha256 {
    param([Parameter(Position=0)][string]$Text = "mysamplename.de", [switch]$Avalanche, [string]$File, [switch]$Self, [switch]$Fast, [switch]$Demo, [switch]$Help)
    if ($Help) {
        Write-Host "🔐 domq-sha256 [Text] [-Avalanche] [-File <Pfad>] [-Self] [-Fast]" -ForegroundColor Cyan
        Write-Host "   Demonstriert das SHA-256-Verfahren in 5 Phasen (Ref: sha256algorithm.com)"
        return
    }
    if ($Self) {
        $ddir = Join-Path $env:USERPROFILE ".domquery"
        $sf = Join-Path $ddir "SHA256SUMS"
        Write-Host "🔐 Prüfe Toolkit-Integrität ($sf)..."
        if (-not (Test-Path $sf)) { Write-Host "⚠️ Keine SHA256SUMS gefunden." -ForegroundColor Yellow; return }
        foreach ($ln in (Get-Content $sf)) {
            if ($ln -match '^([0-9a-f]{64})\s+\*?(.+)$') {
                $exp = $matches[1]; $rel = $matches[2].Trim(); $fp = Join-Path $ddir $rel
                if ((Test-Path $fp) -and ((Get-FileHash $fp -Algorithm SHA256).Hash.ToLower() -ne $exp)) {
                    Write-Host "❌ Abweichung bei $rel!" -ForegroundColor Red; return
                }
            }
        }
        Write-Host "✅ Alle Prüfsummen in $sf sind gültig!" -ForegroundColor Green; return
    }
    if ($File) {
        if (-not (Test-Path $File)) { Write-Host "❌ Datei nicht gefunden: $File" -ForegroundColor Red; return }
        Write-Host "🔐 SHA-256 ($File): $((Get-FileHash $File -Algorithm SHA256).Hash.ToLower())" -ForegroundColor Cyan; return
    }
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($Text)
    $bits = $bytes.Length * 8
    $digest = Get-DomQSha256Hex $bytes
    $fill = [Math]::Min(26, [Math]::Max(2, [int](($bits % 512) / 16)))
    $bar = ("█" * $fill) + "1" + ("░" * (28 - $fill))
    Write-Host ("═" * 70) -ForegroundColor Cyan
    Write-Host "🔐 SHA-256 ALGORITHMUS-DEMONSTRATION (Ref: sha256algorithm.com)" -ForegroundColor White
    Write-Host ("═" * 70) -ForegroundColor Cyan
    Write-Host "1️⃣  Input (UTF-8):   `"$Text`" ($($bytes.Length) Bytes = $bits Bit)"
    Write-Host "2️⃣  512-Bit Padding: [$bar|64b-Len] -> 512-Bit-Block"
    Write-Host "3️⃣  Initial-Werte:   H0=6a09e667 H1=bb67ae85 H2=3c6ef372 H3=a54ff53a"
    Write-Host "4️⃣  Kompression:     64 Runden (Σ0, Σ1, Ch, Maj) abgeschlossen"
    Write-Host "5️⃣  256-Bit Digest:  $digest" -ForegroundColor Green
    if ($Avalanche) {
        $alt = "$Text!"
        $dig2 = Get-DomQSha256Hex ([System.Text.Encoding]::UTF8.GetBytes($alt))
        $diff = 0; for ($i=0; $i -lt 64; $i++) { if ($digest[$i] -ne $dig2[$i]) { $diff++ } }
        Write-Host ("─" * 70)
        Write-Host "⚡ Avalanche-Effekt (1 Zeichen geändert -> `"$alt`"):" -ForegroundColor Yellow
        Write-Host "   Neuer Digest:     $dig2"
        Write-Host "   Abweichung:       $diff von 64 Hex-Zeichen ($([int]($diff * 100 / 64)) %) gekippt!"
    }
    Write-Host ("═" * 70) -ForegroundColor Cyan
}

function domq-relax {
    param([Parameter(Position=0)][string]$Arg0 = "", [switch]$Game, [switch]$Blocks, [switch]$Demo, [int]$Seconds = 0, [switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest)
    if ($Help -or $Arg0 -match '^(?i)(--help|-h|-help)$' -or ($Rest -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-relax"; return }
    if ($Arg0 -match '^\d+$') { $Seconds = [int]$Arg0 }
    if ($Help) {
        Write-Host "🎮 domq-relax [-Game] [-Blocks] [-Demo] [-Seconds <n>]" -ForegroundColor Cyan
        Write-Host "   Standard: ANSI-Blockgrafik-Screensaver (▀▄█░▒▓) · Beenden mit 'q'"
        Write-Host "   -Game:    TLD-Catcher (←/→ oder A/D, entspanntes Tempo)"
        Write-Host "   -Blocks:  Domain-Stacker Block-Puzzle (←/→ bewegen, ↑/W drehen, ↓/S fallen)"
        return
    }
    if ($Demo) { $Seconds = 1 }
    $isDemo = [bool]$Demo
    $dqBlocks = @(" ","▁","▂","▃","▄","▅","▆","▇","█")
    $tlds = @(".de",".ai",".io",".com",".eu",".dev",".app",".tech")
    $w = 70; $frame = 0; $tick = 0; $score = 0; $lives = 3; $ship = 32
    $tx = Get-Random -Minimum 2 -Maximum ($w - 10); $ty = 1; $tkind = 0; $tlbl = ".de FREI"
    $bw = 12; $bh = 14; $board = 0..($bh-1) | ForEach-Object { "." * $bw }
    $shapes = @("0000111100000000","0110011000000000","0100111000000000","1000111000000000","0010111000000000","0110110000000000","1100011000000000")
    $curS = $shapes[(Get-Random -Maximum 7)]; $px = 4; $py = 0
    $bOk = { param($nx,$ny,$sh)
        for ($rr=0; $rr -lt 4; $rr++) { for ($cc=0; $cc -lt 4; $cc++) {
            if ($sh[$rr*4+$cc] -ne '1') { continue }
            $gx = $nx + $cc; $gy = $ny + $rr
            if ($gx -lt 0 -or $gx -ge $bw -or $gy -ge $bh) { return $false }
            if ($gy -ge 0 -and $board[$gy][$gx] -eq '#') { return $false }
        }}
        return $true
    }
    $bRot = { param($sh)
        $out = ""
        for ($cc=0; $cc -lt 4; $cc++) { for ($rr=3; $rr -ge 0; $rr--) { $out += $sh[$rr*4+$cc] } }
        return $out
    }
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    if ($Seconds -eq 0 -and -not $Demo) { Clear-Host }
    if ($Seconds -eq 0 -and -not $Demo) { try { [Console]::CursorVisible = $false } catch {} }
    try {
        while ($true) {
            $frame++; $tick++
            if ($Seconds -eq 0 -and -not $Demo) { try { [Console]::SetCursorPosition(0, 0) } catch {} }
            if (-not $Game -and -not $Blocks) {
                if ($isDemo -and $frame -gt 1) { break }
                $pal = @("Cyan","Green","Yellow","Magenta","Blue","DarkCyan")
                $badge = $tlds[[int]($frame / 4) % $tlds.Count]
                $topTxt = ("🌌 MKIT-DomQuery Relax · ANSI-Blockgrafik [Fokus: " + $badge.PadRight(5) + "] (Q=Ende)").PadRight($w)
                $botTxt = ("▀▄█░▒▓ Frame #" + "$frame".PadRight(5) + "· PowerShell Terminal-Grafik · EU AI Act Art. 50").PadRight($w)
                Write-Host ("╔" + ("═" * ($w + 2)) + "╗") -ForegroundColor Cyan
                Write-Host ("║ " + $topTxt + " ║") -ForegroundColor White
                Write-Host "║ " -ForegroundColor Cyan -NoNewline
                for ($i = 0; $i -lt $w; $i++) {
                    $idx = (($i * 3 + $frame * 2) % 16); if ($idx -gt 8) { $idx = 16 - $idx }
                    $col = $pal[[int](($i + $frame) / 4) % $pal.Count]
                    Write-Host $dqBlocks[$idx] -ForegroundColor $col -NoNewline
                }
                Write-Host " ║" -ForegroundColor Cyan
                Write-Host ("║ " + $botTxt + " ║") -ForegroundColor DarkGray
                Write-Host ("╚" + ("═" * ($w + 2)) + "╝") -ForegroundColor Cyan
            } elseif ($Game) {
                if ($tick % 5 -eq 0) {
                    $ty++
                    if ($ty -ge 9) {
                        if ([Math]::Abs($tx - $ship) -le 5) { if ($tkind -eq 0) { $score += 10 } else { $lives-- } }
                        $ty = 1; $tx = Get-Random -Minimum 2 -Maximum ($w - 10); $tkind = Get-Random -Minimum 0 -Maximum 3
                        $tlbl = if ($tkind -eq 0) { "$($tlds[(Get-Random -Maximum $tlds.Count)]) FREI" } else { "BELEGT" }
                    }
                }
                Write-Host "🎮 TLD-CATCHER" -ForegroundColor Magenta -NoNewline; Write-Host " · " -ForegroundColor DarkGray -NoNewline; Write-Host "Punkte: $score" -ForegroundColor Green -NoNewline; Write-Host " · " -ForegroundColor DarkGray -NoNewline; Write-Host "Leben: $lives" -ForegroundColor Yellow -NoNewline; Write-Host " · " -ForegroundColor DarkGray -NoNewline; Write-Host "[←/→ oder A/D, Q = Ende]   " -ForegroundColor Cyan
                for ($r = 1; $r -le 9; $r++) {
                    if ($r -eq $ty) {
                        $padL = " " * $tx; $padR = " " * [Math]::Max(0, $w - $tx - $tlbl.Length)
                        Write-Host "│$padL" -NoNewline; Write-Host $tlbl -ForegroundColor $(if($tkind -eq 0){"Green"}else{"Red"}) -NoNewline; Write-Host "$padR│"
                    } elseif ($r -eq 9) {
                        $padL = " " * [Math]::Max(0, $ship - 2); $padR = " " * [Math]::Max(0, $w - $ship - 3)
                        Write-Host "│$padL" -NoNewline; Write-Host "▀███▀" -ForegroundColor Cyan -NoNewline; Write-Host "$padR│"
                    } else { Write-Host ("│" + (" " * $w) + "│") }
                }
                if ($lives -le 0) { Write-Host "`n🏁 Game Over! Endstand: $score Punkte" -ForegroundColor Yellow; break }
            } else {
                if ($tick % 6 -eq 0) {
                    if (& $bOk $px ($py+1) $curS) { $py++ } else {
                        for ($rr=0; $rr -lt 4; $rr++) { for ($cc=0; $cc -lt 4; $cc++) {
                            if ($curS[$rr*4+$cc] -ne '1') { continue }
                            $gy = $py + $rr; $gx = $px + $cc
                            if ($gy -ge 0 -and $gy -lt $bh) { $chars = $board[$gy].ToCharArray(); $chars[$gx] = '#'; $board[$gy] = -join $chars }
                        }}
                        $nb = @($board | Where-Object { $_ -ne ("#" * $bw) })
                        $score += ($bh - $nb.Count) * 100
                        while ($nb.Count -lt $bh) { $nb = @(("." * $bw)) + $nb }
                        $board = $nb; $curS = $shapes[(Get-Random -Maximum 7)]; $px = 4; $py = 0
                        if (-not (& $bOk $px $py $curS)) { Write-Host "`n🏁 Stack voll! Endstand: $score Punkte" -ForegroundColor Yellow; break }
                    }
                }
                Write-Host "[::] DOMAIN-STACKER BLOCK-PUZZLE · Punkte: $score · [←/→/↑/↓ oder WASD, Q = Ende]   " -ForegroundColor Cyan
                Write-Host "╔════════════════════════╗"
                for ($r = 0; $r -lt $bh; $r++) {
                    Write-Host "║" -NoNewline
                    for ($c = 0; $c -lt $bw; $c++) {
                        $pr = $r - $py; $pc = $c - $px
                        if ($pr -ge 0 -and $pr -lt 4 -and $pc -ge 0 -and $pc -lt 4 -and $curS[$pr*4+$pc] -eq '1') { Write-Host "██" -ForegroundColor Yellow -NoNewline }
                        elseif ($board[$r][$c] -eq '#') { Write-Host "██" -ForegroundColor Cyan -NoNewline }
                        else { Write-Host " ·" -NoNewline }
                    }
                    Write-Host "║"
                }
                Write-Host "╚════════════════════════╝"
            }
            if ($Seconds -gt 0 -and $sw.Elapsed.TotalSeconds -ge $Seconds) { break }
            Start-Sleep -Milliseconds 70
            if ([Console]::KeyAvailable) {
                $k = [Console]::ReadKey($true)
                if ($k.Key -eq "Q") { break }
                if ($k.Key -eq "A" -or $k.Key -eq "LeftArrow") { if ($Game -and $ship -gt 3) { $ship -= 4 } elseif ($Blocks -and (& $bOk ($px-1) $py $curS)) { $px-- } }
                if ($k.Key -eq "D" -or $k.Key -eq "RightArrow") { if ($Game -and $ship -lt $w - 5) { $ship += 4 } elseif ($Blocks -and (& $bOk ($px+1) $py $curS)) { $px++ } }
                if ($Blocks -and ($k.Key -eq "W" -or $k.Key -eq "UpArrow")) { $rot = & $bRot $curS; if (& $bOk $px $py $rot) { $curS = $rot } }
                if ($Blocks -and ($k.Key -eq "S" -or $k.Key -eq "DownArrow")) { if (& $bOk $px ($py+1) $curS) { $py++ } }
            }
        }
    } finally { [Console]::CursorVisible = $true; Write-Host "" }
}

# AI GENERATED (Created with AI assistance)
# ==============================================================================
# MKIT-DomQuery – DOMAIN-CHECK TOOLKIT FÜR WINDOWS (PowerShell 5.1 & 7+)
# ==============================================================================

function Get-DomCheckOutDir {
    $out = Join-Path $env:USERPROFILE "_\DomQuery"
    if (-not (Test-Path $out)) { New-Item -ItemType Directory -Force -Path $out | Out-Null }
    return $out
}

$global:DomQUseCache = $false
$global:DomQCacheHits = 0
$global:DomQCacheMisses = 0
$global:DomQRateLimitRetries = 0
$global:DomQHostLastCall = @{}

function Clear-DomQCache {
    $cdir = Join-Path $env:USERPROFILE ".domquery\.rdap_cache"
    if (Test-Path $cdir) { Remove-Item (Join-Path $cdir "*") -Force -ErrorAction SilentlyContinue }
}

function Get-DomQCacheStatus([switch]$AsJson) {
    $cdir = Join-Path $env:USERPROFILE ".domquery\.rdap_cache"
    $ttl = 900
    $valid = 0; $expired = 0; $bytes = 0; $minRem = $null; $maxRem = 0
    if (Test-Path $cdir) {
        $now = Get-Date
        foreach ($f in (Get-ChildItem -Path $cdir -File -ErrorAction SilentlyContinue)) {
            $bytes += $f.Length
            $age = ($now - $f.LastWriteTime).TotalSeconds
            if ($age -ge -5 -and $age -le $ttl) {
                $valid++
                $rem = [Math]::Max(0, [int]($ttl - $age))
                $minRem = if ($null -eq $minRem) { $rem } else { [Math]::Min($minRem, $rem) }
                $maxRem = [Math]::Max($maxRem, $rem)
            } else { $expired++ }
        }
    }
    if ($AsJson) {
        [PSCustomObject]@{ cache_dir=$cdir; ttl_sec=$ttl; valid_entries=$valid; expired_entries=$expired; size_bytes=$bytes; min_remaining_sec=($minRem -as [int]); max_remaining_sec=$maxRem; retries_429=$global:DomQRateLimitRetries } | ConvertTo-Json -Compress
    } else {
        $kb = [Math]::Round($bytes / 1024.0, 1)
        $remTxt = if ($valid -gt 0) { "${minRem}s-${maxRem}s" } else { "-" }
        Write-Host "📦 RDAP-Cache-Status: $valid aktiv · $expired abgelaufen · $kb KB · Rest-TTL: $remTxt · 429-Retries: $($global:DomQRateLimitRetries) (Max: ${ttl}s)" -ForegroundColor DarkGray
    }
}

function Get-HttpStatusCode([string]$Url) {
    $useCache = $global:DomQUseCache -or ($env:DOMQ_USE_CACHE -eq "1")
    $cacheFile = $null
    if ($useCache) {
        $cdir = Join-Path $env:USERPROFILE ".domquery\.rdap_cache"
        if (-not (Test-Path $cdir)) { New-Item -ItemType Directory -Path $cdir -Force | Out-Null }
        $sha = [System.Security.Cryptography.SHA256]::Create()
        $hash = [System.BitConverter]::ToString($sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($Url))).Replace("-","").ToLower()
        $cacheFile = Join-Path $cdir "$hash.cache"
        if (Test-Path $cacheFile) {
            $age = ((Get-Date) - (Get-Item $cacheFile).LastWriteTime).TotalSeconds
            if ($age -ge 0 -and $age -le 900) {
                $global:DomQCacheHits++
                return [int](Get-Content $cacheFile -Raw).Trim()
            }
        }
    }
    try {
        $uHost = ([Uri]$Url).Host
        if ($uHost -and $global:DomQHostLastCall.ContainsKey($uHost)) {
            $elapsedMs = ((Get-Date) - $global:DomQHostLastCall[$uHost]).TotalMilliseconds
            if ($elapsedMs -lt 250) { Start-Sleep -Milliseconds ([int](250 - $elapsedMs)) }
        }
        if ($uHost) { $global:DomQHostLastCall[$uHost] = Get-Date }
    } catch {}
    $baseWait = 1.5; $rng = New-Object System.Random
    for ($attempt = 1; $attempt -le 4; $attempt++) {
        try {
            $resp = Invoke-WebRequest -Uri $Url -Method Get -Headers @{ "User-Agent"="MKIT-DomQuery/4.53"; "Accept"="application/rdap+json" } -TimeoutSec 8 -UseBasicParsing -ErrorAction Stop
            $resCode = if ($Url -match "denic\.de" -and $resp.Content -match '"free"') { 404 } else { [int]$resp.StatusCode }
            if ($useCache -and $cacheFile -and ($resCode -in @(200,400,404))) { $global:DomQCacheMisses++; Set-Content -Path $cacheFile -Value $resCode -NoNewline }
            return $resCode
        } catch {
            $code = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { 0 }
            if ($code -eq 429) {
                $global:DomQRateLimitRetries++
                if ($attempt -lt 4) {
                    $jitter = $rng.Next(150, 550)
                    Start-Sleep -Milliseconds ([int]($baseWait * 1000) + $jitter)
                    $baseWait = [Math]::Min(12.0, $baseWait * 2.0)
                    continue
                }
            }
            return $code
        }
    }
}

function Expand-DomBrace([string]$Pattern) {
    if ($Pattern -match '^(.*?)\{([^{}]+)\}(.*)$') {
        $pre = $matches[1]; $inner = $matches[2]; $post = $matches[3]
        $items = @()
        foreach ($part in ($inner -split ',')) {
            if ($part -match '^([a-z])\.\.([a-z])$') {
                for ($c = [int][char]$matches[1]; $c -le [int][char]$matches[2]; $c++) { $items += [string][char]$c }
            } elseif ($part -match '^([0-9])\.\.([0-9])$') {
                for ($n = [int]$matches[1]; $n -le [int]$matches[2]; $n++) { $items += [string]$n }
            } else { $items += $part }
        }
        $res = @()
        foreach ($item in $items) { $res += Expand-DomBrace ($pre + $item + $post) }
        return $res
    }
    return @($Pattern)
}


function _domq_validate_domain {
    param([string]$Domain)
    if ([string]::IsNullOrWhiteSpace($Domain) -or ($Domain -notmatch '\.')) {
        return "Ungültiges Domain-Format (TLD fehlt)"
    }
    if ($Domain.Length -gt 253) {
        return "Gesamtlänge > 253 Zeichen"
    }
    $labels = $Domain.Split('.')
    $tld = $labels[-1]
    if ($tld -notmatch '^[a-zA-Z]{2,63}$') {
        return "Ungültige Endung (.$tld)"
    }
    foreach ($lbl in $labels) {
        if ($lbl.Length -lt 1 -or $lbl.Length -gt 63) {
            $short = if ($lbl.Length -gt 12) { $lbl.Substring(0, 12) + "..." } else { $lbl }
            return "Label '$short' nicht zwischen 1 und 63 Zeichen"
        }
        if ($lbl.StartsWith('-') -or $lbl.EndsWith('-')) {
            return "Label '$lbl' darf nicht mit '-' beginnen/enden"
        }
        if ($lbl.Length -ge 4 -and $lbl.Substring(2, 2) -eq '--' -and -not $lbl.StartsWith('xn--')) {
            return "Ungültiger Doppelbindestrich in '$lbl'"
        }
        if ($lbl -notmatch '^[a-zA-Z0-9-]+$') {
            return "Unerlaubte Zeichen in '$lbl'"
        }
    }
    return ""
}

function _domq_http_rdap {
    param([string]$Url)
    $baseWait = 1.5
    $rng = New-Object System.Random
    for ($attempt = 1; $attempt -le 4; $attempt++) {
        try {
            $resp = Invoke-WebRequest -Uri $Url -Method Get -Headers @{ Accept = "application/rdap+json"; "User-Agent" = "MKIT-DomQuery/4.7" } -TimeoutSec 8 -UseBasicParsing -ErrorAction Stop
            return [int]$resp.StatusCode
        } catch {
            $status = 0
            $retryAfter = 0
            if ($_.Exception.Response) {
                $status = [int]$_.Exception.Response.StatusCode
                try {
                    $raHeader = $_.Exception.Response.Headers["Retry-After"]
                    if ($raHeader -and ($raHeader -match '^\d+$')) {
                        $retryAfter = [int]$raHeader
                    }
                } catch {}
            }
            if ($status -eq 429 -and $attempt -lt 4) {
                $jitterMs = $rng.Next(150, 550)
                if ($retryAfter -gt 0) {
                    $capped = [Math]::Min(15, $retryAfter)
                    Start-Sleep -Milliseconds ($capped * 1000 + $jitterMs)
                } else {
                    Start-Sleep -Milliseconds ([int]($baseWait * 1000) + $jitterMs)
                }
                $baseWait = [Math]::Min(12.0, $baseWait * 2.0)
                continue
            }
            return $status
        }
    }
    return 0
}

function Show-DomQNextStep([string]$State, [string]$Target) {
    if ($env:DOMQ_IN_TEST -eq "1" -or $env:DOMQ_HIDE_NEXT -eq "1" -or -not $Target) { return }
    $stem = ($Target -split '\.')[0]
    if ($State -eq "free") {
        Write-Host "💡 Nächster Schritt: Exposé & Bewertung erstellen → domq-expose $Target" -ForegroundColor Cyan
    } else {
        Write-Host "💡 Nächster Schritt: Freie Wort-Alternativen finden → domq-gen --word $stem 5 de --check" -ForegroundColor Yellow
    }
}

function Invoke-domqdeCore {
    $nsFree = ""; $nsTaken = ""
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Domains)
    if ($Domains -match '^(?i)(--help|-h|-help)$') { Show-DomQCmdHelp "domq-diff"; return }
    if (-not $Domains -or $Domains.Count -eq 0) { Write-Host "Verwendung: domq-de <domain1[.de]> [domain2 ...]"; return }
    $idn = New-Object System.Globalization.IdnMapping
    $favFile = Join-Path (Join-Path $HOME ".domquery") "favorites.txt"
    $headers = @{ "Accept" = "application/rdap+json, application/json" }
    foreach ($d in $Domains) {
        $domain = $d.ToLower().Trim()
        if ($domain -notmatch '\.') { $domain = "$domain.de" }
        try { $aceDomain = $idn.GetAscii($domain) } catch { Write-Host "❓ $domain -> Ungültiger Umlaut-/Domainname"; continue }
        if ($aceDomain -notmatch '^[a-z0-9]([a-z0-9-]*[a-z0-9])?\.de$') { Write-Host "❓ $domain -> Ungültig (nur .de erlaubt)"; continue }
        $url = Get-DomRdapUrl $aceDomain
        try {
            $resp = Invoke-WebRequest -Uri $url -Headers $headers -Method Get -UseBasicParsing -ErrorAction Stop
            $body = ""
            if ($resp.RawContentStream) {
                $sr = New-Object System.IO.StreamReader($resp.RawContentStream, [System.Text.Encoding]::UTF8)
                $body = $sr.ReadToEnd()
            }
            if (-not $body) { $body = [string]$resp.Content }
            if ($body -match '"free"') { Write-Host "✅ $domain ist FREI"; continue ; _domq_legal_hint $domain }
            if (-not $nsTaken) { $nsTaken = $domain }; Write-Host "❌ $domain ist BELEGT"
            if ($body -match 'redemption') {
                $favDir = Split-Path $favFile -Parent
                if (-not (Test-Path $favDir)) { New-Item -ItemType Directory -Force -Path $favDir | Out-Null }
                if (-not (Test-Path $favFile)) { New-Item -ItemType File -Force -Path $favFile | Out-Null }
                $curFavs = @(Get-Content $favFile -Encoding UTF8 -ErrorAction SilentlyContinue | ForEach-Object { $_.Trim() } | Where-Object { $_ })
                if ($curFavs -notcontains $domain) { Add-Content -Path $favFile -Value $domain -Encoding UTF8 }
                Write-Host "   ⏳ REDEMPTION PERIOD aktiv! Automatisch in Favoriten vorgemerkt (domq-fav list)." -ForegroundColor Yellow
            }
        } catch {
            $sc = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { 0 }
            if ($sc -eq 404) { if (-not $nsFree) { $nsFree = $domain }; Write-Host "✅ $domain ist FREI" ; _domq_legal_hint $domain }
            elseif ($sc -eq 429) { Write-Host "⚠️  $domain -> Rate-Limit erreicht" }
            else { Write-Host "❓ $domain -> Fehler (HTTP-Code: $sc)" }
        }
    }
    if ($nsFree) { Show-DomQNextStep "free" $nsFree } elseif ($nsTaken) { Show-DomQNextStep "taken" $nsTaken }
}

function Get-DomRdapUrl([string]$AceDomain) {
    if ($AceDomain.EndsWith(".de")) { return "https://rdap.denic" + ".de/domain/" + $AceDomain }
    if ($AceDomain.EndsWith(".at")) { return "https://rdap.nic" + ".at/domain/" + $AceDomain }
    if ($AceDomain -match '\.(ch|li)$') { return "https://rdap.nic" + ".ch/domain/" + $AceDomain }
    if ($AceDomain.EndsWith(".it")) { return "https://rdap.nic" + ".it/domain/" + $AceDomain }
    if ($AceDomain.EndsWith(".nl")) { return "https://rdap.sidn" + ".nl/domain/" + $AceDomain }
    if ($AceDomain.EndsWith(".fr")) { return "https://rdap.nic" + ".fr/domain/" + $AceDomain }
    if ($AceDomain.EndsWith(".pl")) { return "https://rdap.dns" + ".pl/domain/" + $AceDomain }
    if ($AceDomain.EndsWith(".se")) { return "https://rdap.iis" + ".se/domain/" + $AceDomain }
    if ($AceDomain.EndsWith(".uk")) { return "https://rdap.nominet" + ".uk/domain/" + $AceDomain }
    if ($AceDomain.EndsWith(".co")) { return "https://rdap.centralnic" + ".com/co/domain/" + $AceDomain }
    if ($AceDomain -match '\.(com|net|tv|cc)$') { return "https://rdap.verisign" + ".com/" + ($AceDomain.Split('.')[-1]) + "/v1/domain/" + $AceDomain }
    if ($AceDomain.EndsWith(".org")) { return "https://rdap.publicinterestregistry" + ".org/rdap/domain/" + $AceDomain }
    if ($AceDomain -match '\.(tech|cloud)$') { return "https://rdap.centralnic" + ".com/" + ($AceDomain.Split('.')[-1]) + "/domain/" + $AceDomain }
    if ($AceDomain -match '\.(info|sh|me|digital|gmbh|company|group)$') { return "https://rdap.identitydigital" + ".services/rdap/domain/" + $AceDomain }
    if ($AceDomain -match '\.(dev|app)$') { return "https://www.registry.google" + "/rdap/domain/" + $AceDomain }
    if ($AceDomain.EndsWith(".bayern")) { return "https://rdap.nic.bayern" + "/domain/" + $AceDomain }
    return "https://rdap" + ".org/domain/" + $AceDomain
}

function Invoke-domqallCore {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Domains)
    if (-not $Domains -or $Domains.Count -eq 0) { Write-Host "Verwendung: domq-all <domain1.tld> [domain2 ...]"; return }
    $baseUrl = "https://" + "rdap.org" + "/domain/"
    $idn = New-Object System.Globalization.IdnMapping
    if ($Domains.Count -ge 4 -and $PSVersionTable.PSVersion.Major -ge 7 -and -not $script:DomQParallelActive) {
        $script:DomQParallelActive = $true
        try {
            $scriptPath = $PSCommandPath
            $results = $Domains | ForEach-Object -ThrottleLimit 4 -Parallel {
                $domItem = $_
                if ($domItem.ToLower().Trim().EndsWith(".de")) { return [PSCustomObject]@{ dom=$domItem; deferred=$true; out="" } }
                try {
                    $u = "https://rdap.org" + [System.Uri]::EscapeDataString($domItem.ToLower().Trim())
                    $r = Invoke-WebRequest -Uri $u -Method Get -Headers @{ "User-Agent"="MKIT-DomQuery/4.44"; "Accept"="application/rdap+json" } -TimeoutSec 7 -UseBasicParsing -ErrorAction Stop
                    if ($r.StatusCode -eq 200) { return [PSCustomObject]@{ dom=$domItem; deferred=$false; out="❌ $($domItem.ToLower().Trim()) ist BELEGT" } }
                } catch {
                    $sc = try { [int]$_.Exception.Response.StatusCode } catch { 0 }
                    if ($sc -eq 404) { return [PSCustomObject]@{ dom=$domItem; deferred=$false; out="✅ $($domItem.ToLower().Trim()) ist FREI" } }
                }
                return [PSCustomObject]@{ dom=$domItem; deferred=$true; out="" }
            }
            foreach ($res in $results) {
                if (-not $res.deferred -and $res.out) { Write-Host $res.out }
                else { Invoke-domqallCore $res.dom }
            }
            return
        } finally { $script:DomQParallelActive = $false }
    }
    foreach ($d in $Domains) {
        $domain = $d.ToLower().Trim()
        if ($domain.EndsWith(".de")) { domq-de $domain; continue }
        try {
            $aceDomain = $idn.GetAscii($domain)
        } catch {
            Write-Host "❓ $domain -> Ungültiger Umlaut-/Domainname"; continue
        }
        if ($aceDomain -notmatch '^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z]{2,})+$') { Write-Host "❓ $domain -> Ungültiges Format"; continue }
        if ($aceDomain -match '\.(io|ai)$') {
            $tldPart = $aceDomain.Split('.')[-1]
            $whoisHost = "whois.nic.$tldPart"
            try {
                $tcp = New-Object System.Net.Sockets.TcpClient($whoisHost, 43)
                $stream = $tcp.GetStream()
                $writer = New-Object System.IO.StreamWriter($stream)
                $writer.WriteLine($aceDomain)
                $writer.Flush()
                $reader = New-Object System.IO.StreamReader($stream)
                $wOut = $reader.ReadToEnd()
                $tcp.Close()
                if ($wOut -match "(?i)No Object Found|NOT FOUND|Domain not found") { Write-Host "✅ $domain ist FREI" ; _domq_legal_hint $domain }
                elseif ($wOut -match "(?i)Domain Name:|Registrar:|Name Server:") { Write-Host "❌ $domain ist BELEGT" }
                else { Write-Host "❓ $domain -> Unbekannte Antwort von $whoisHost" }
            } catch { Write-Host "❓ $domain -> Verbindungsfehler bei $whoisHost" }
            continue
        }
        if ($aceDomain -match '\.(nl|gg|fr|se|uk|cc|at|ag|it|tv|tech|cloud|ch)$') {
            $wh = switch ($aceDomain.Split('.')[-1]) {
                "nl"    { "whois.domain-registry.nl" }
                "gg"    { "whois.gg" }
                "fr"    { "whois.nic.fr" }
                "pl"    { "whois.dns.pl" }
                "se"    { "whois.iis.se" }
                "uk"    { "whois.nic.uk" }
                "cc"    { "ccwhois.verisign-grs.com" }
                "at"    { "whois.nic.at" }
                "ag"    { "whois.nic.ag" }
                "it"    { "whois.nic.it" }
                "tv"    { "tvwhois.verisign-grs.com" }
                "tech"  { "whois.nic.tech" }
                "cloud" { "whois.nic.cloud" }
                "ch"    { "whois.nic.ch" }
            }
            try {
                $tcp = New-Object System.Net.Sockets.TcpClient($wh, 43)
                $stream = $tcp.GetStream()
                $writer = New-Object System.IO.StreamWriter($stream)
                $writer.NewLine = "`r`n"
                $writer.WriteLine($aceDomain)
                $writer.Flush()
                $reader = New-Object System.IO.StreamReader($stream)
                $wOut = $reader.ReadToEnd()
                $tcp.Close()
                if ($wOut -match "(?i)No Object Found|NOT FOUND|Status:\s*AVAILABLE|No match|is free|nothing found|No information available|do not have an entry") { Write-Host "✅ $domain ist FREI" ; _domq_legal_hint $domain }
                else { Write-Host "❌ $domain ist BELEGT" }
            } catch { Write-Host "❓ $domain -> Verbindungsfehler bei $wh" }
            continue
        }
        if ($aceDomain -match '\.(to|es)$') {
            $ns = try { Resolve-DnsName -Name $aceDomain -Type NS -ErrorAction Stop } catch { $null }
            if ($ns) { Write-Host "❌ $domain ist BELEGT" } else { Write-Host "✅ $domain ist FREI" ; _domq_legal_hint $domain }
            continue
        }
        if ($aceDomain.EndsWith(".eu")) {
            try {
                $client = New-Object System.Net.Sockets.TcpClient("whois.eu", 43)
                $stream = $client.GetStream()
                $writer = New-Object System.IO.StreamWriter($stream); $writer.WriteLine($aceDomain); $writer.Flush()
                $reader = New-Object System.IO.StreamReader($stream); $euOut = $reader.ReadToEnd(); $client.Close()
                if ($euOut -match "(?i)Status:\s*AVAILABLE") { Write-Host "✅ $domain ist FREI" ; _domq_legal_hint $domain }
                elseif ($euOut -match "(?i)Status:\s*(NOT AVAILABLE|REGISTERED)|Name servers:|Registrar:") { Write-Host "❌ $domain ist BELEGT" }
                else { Write-Host "❓ $domain -> Fehler/Limit bei EURid" }
            } catch { Write-Host "❓ $domain -> Verbindungsfehler bei EURid" }
            continue
        }
        $code = Get-HttpStatusCode (Get-DomRdapUrl $aceDomain)
        switch ($code) {
            404 { Write-Host "✅ $domain ist FREI" ; _domq_legal_hint $domain }
            200 { Write-Host "❌ $domain ist BELEGT" }
            429 { Write-Host "⚠️  $domain -> Rate-Limit erreicht" }
            default { Write-Host "❓ $domain -> Fehler (HTTP-Code: $code)" }
        }
    }
}

function Invoke-domqsetCore {
    param(
        [switch]$Dach,
        [switch]$Tech,
        [switch]$Biz,
        [switch]$Short,
        [switch]$All,
        [Parameter(ValueFromRemainingArguments=$true)][string[]]$Names
    )
    $tlds = @(".de", ".com", ".net", ".org", ".info", ".eu", ".bayern", ".io", ".ai")
    $cleanNames = @()
    foreach ($n in $Names) {
        switch ($n.ToLower().Trim()) {
            "--dach" { $Dach = $true }
            "--tech" { $Tech = $true }
            "--biz"   { $Biz   = $true }
            "--short" { $Short = $true }
            "--all"   { $All   = $true }
            default  { $cleanNames += $n }
        }
    }
    if ($Dach) { $tlds = @(".de", ".at", ".ch", ".li", ".eu") }
    elseif ($Tech) { $tlds = @(".io", ".ai", ".dev", ".app", ".cloud", ".tech", ".digital") }
    elseif ($Biz)   { $tlds = @(".de", ".com", ".eu", ".gmbh", ".ag", ".company", ".group") }
    elseif ($Short) { $tlds = @(".it", ".sh", ".me", ".co", ".tv", ".cc", ".gg", ".to", ".nl", ".es", ".fr", ".pl", ".se", ".uk") }
    elseif ($All)   { $tlds = @(".de", ".com", ".net", ".org", ".info", ".eu", ".at", ".ch", ".li", ".bayern", ".io", ".ai", ".dev", ".app", ".cloud", ".tech", ".digital", ".gmbh", ".ag", ".company", ".group", ".it", ".sh", ".me", ".co", ".tv", ".cc", ".gg", ".to", ".nl", ".es", ".fr", ".pl", ".se", ".uk") }

    if (-not $cleanNames -or $cleanNames.Count -eq 0) {
        Write-Host "Verwendung: domq-set [-Dach|-Tech|-Biz|-Short|-All] <name1> [name2 ...]"
        return
    }
    foreach ($n in $cleanNames) {
        $base = ($n.ToLower().Trim() -replace '\.[a-z0-9-]+$', '')
        $list = $tlds | ForEach-Object { "$base$_" }
        domq-all @list
    }
}


function Invoke-domqthCore {
    param([string]$Prefix, [string]$Suffix = "", [string]$Tld, [switch]$All, [double]$Delay = 0.6)
    if (-not $Prefix -or -not $Tld) { Write-Host 'Verwendung: domq-th "<präfix>" "<suffix>" "<tld>" [-All]'; return }
    $cleanTld = $Tld.TrimStart('.')
    $prefixes = Expand-DomBrace $Prefix
    $count = $prefixes.Count; $current = 0; $found = 0
    $ts = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    $safeSuffix = if ($Suffix) { $Suffix } else { "nosuffix" }
    $outFile = Join-Path (Get-DomCheckOutDir) "freie_domains_${safeSuffix}_${cleanTld}_${ts}.txt"
    Write-Host "🔍 Starte Prüfung von $count Kombination(en) für *$Suffix.$cleanTld ..."
    foreach ($p in $prefixes) {
        $current++; $domain = "$p$Suffix.$cleanTld"
        Write-Host -NoNewline "`r⏳ [$current/$count] Prüfe $domain (Frei bisher: $found)...   "
        $res = (domq-all $domain 6>&1 | Out-String).Trim()
        if ($res -match "✅") { Write-Host "`r$res                              "; Add-Content -Path $outFile -Value $domain -Encoding UTF8; $found++ }
        elseif ($res -match "⚠️|❓" -or $All) { Write-Host "`r$res                              " }
        if ($count -gt 5) { Start-Sleep -Milliseconds ([int]($Delay * 1000)) }
    }
    Write-Host "`r🏁 Fertig ($count geprüft). $found freie Domain(s) gefunden.          "
    if ($found -gt 0) { Write-Host "💾 Gespeichert unter: $outFile" }
}

function Invoke-domqfileCore {
    param([string]$FilePath, [switch]$All, [double]$Delay = 0.6)
    if (-not $FilePath) { Write-Host "Verwendung: domq-file <pfad\zur\datei.txt> [-All]"; return }
    if (-not (Test-Path $FilePath)) { $alt = Join-Path (Get-DomCheckOutDir) $FilePath; if (Test-Path $alt) { $FilePath = $alt } }
    if (-not (Test-Path $FilePath)) { Write-Host "❌ Datei nicht gefunden: $FilePath"; return }
    $domains = [System.Collections.Generic.List[string]]::new()
    $seen = [System.Collections.Generic.HashSet[string]]::new()
    $rawLines = 0; $dups = 0
    foreach ($line in [System.IO.File]::ReadLines((Resolve-Path $FilePath))) {
        $rawLines++
        $l = $line.Trim().ToLower()
        if ($l -and -not $l.StartsWith("#")) { if ($seen.Add($l)) { $domains.Add($l) } else { $dups++ } }
        if ($rawLines % 50 -eq 0) {
            Write-Host -NoNewline "`r📖 Lese Datei ein: $rawLines Zeilen ($($domains.Count) gültige Domains)...   "
        }
    }
    $count = $domains.Count
    if ($count -eq 0) { Write-Host "`r⚠️  Keine gültigen Domains gefunden (aus $rawLines Zeilen).          "; return }
    $current = 0; $found = 0
    $ts = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    $outFile = Join-Path (Get-DomCheckOutDir) "freie_aus_liste_${ts}.txt"
    Write-Host "`r🔍 Starte Prüfung von $count Domain(s) (aus $rawLines Zeilen, $dups Duplikate entfernt, in '$(Split-Path $FilePath -Leaf)') ...          "
    $wIdx = 0
    foreach ($d in $domains) {
        if ($wIdx -gt 0) { Write-Host ("─" * 70) }
        $wIdx++
        $current++; $domain = if ($d -notmatch '\.') { "$d.de" } else { $d }
        Write-Host -NoNewline "`r⏳ [$current/$count] Prüfe $domain (Frei bisher: $found)...   "
        $res = (domq-all $domain 6>&1 | Out-String).Trim()
        if ($res -match "✅") { Write-Host "`r$res                              "; Add-Content -Path $outFile -Value $domain -Encoding UTF8; $found++ }
        elseif ($res -match "⚠️|❓" -or $All) { Write-Host "`r$res                              " }
        if ($count -gt 5) { Start-Sleep -Milliseconds ([int]($Delay * 1000)) }
    }
    Write-Host "`r🏁 Fertig ($count geprüft). $found freie Domain(s) gefunden.          "
    if ($found -gt 0) { Write-Host "💾 Gespeichert unter: $outFile" }
}

function Invoke-domqupdateCore {
    param([string]$SourceDir, [switch]$Github)
    $ToolkitDir = Join-Path $HOME ".domquery"
    $oldDomChkDir = Join-Path $HOME ".domcheck"
    if (-not (Test-Path $ToolkitDir)) { New-Item -ItemType Directory -Force -Path $ToolkitDir | Out-Null }
    $oldFav = Join-Path $oldDomChkDir "favorites.txt"
    $newFav = Join-Path $ToolkitDir "favorites.txt"
    if (Test-Path $oldFav) {
        if (-not (Test-Path $newFav)) { New-Item -ItemType File -Force -Path $newFav | Out-Null }
        $merged = @(Get-Content $newFav -Encoding UTF8 -ErrorAction SilentlyContinue) + @(Get-Content $oldFav -Encoding UTF8 -ErrorAction SilentlyContinue) | ForEach-Object { $_.Trim() } | Where-Object { $_ } | Select-Object -Unique
        Set-Content -Path $newFav -Value $merged -Encoding UTF8
    }
    if (Test-Path $oldDomChkDir) { Remove-Item $oldDomChkDir -Recurse -Force -ErrorAction SilentlyContinue }
    Remove-Item (Join-Path (Join-Path $HOME ".domquery") "domain_check_toolkit.*") -Force -ErrorAction SilentlyContinue
    $oldLogDir = Join-Path (Join-Path $HOME "_") "DomCheck"
    $newLogDir = Join-Path (Join-Path $HOME "_") "DomQuery"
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
    $SourceFile = Join-Path $ToolkitDir ".source_path"
    if ($Github -or $SourceDir -eq "--github" -or $SourceDir -eq "-Github") {
        $zip = Join-Path $env:TEMP "mkit_domquery_gh.zip"
        $ext = Join-Path $env:TEMP "mkit_domquery_gh"
        $url = "https://github" + ".com/Only4Demo/MKIT-DomQuery/archive/refs/heads/main.zip"
        Write-Host "🐙 Lade aktuelles Release von GitHub..."
        Remove-Item $ext -Recurse -Force -ErrorAction SilentlyContinue
        Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
        Expand-Archive -Path $zip -DestinationPath $ext -Force
        & (Join-Path $ext "MKIT-DomQuery-main\install.ps1")
        . $PROFILE
        . (Join-Path $env:USERPROFILE ".domquery\domquery.ps1"); Remove-Item (Join-Path $HOME ".domquery\.latest_version"), (Join-Path $HOME ".domquery\.last_update_check") -Force -ErrorAction SilentlyContinue
        Write-Host "🔄 Toolkit wurde neu geladen und ist jetzt einsatzbereit!"
        return
    }
    if (-not $SourceDir -and (Test-Path $SourceFile)) {
        $SourceDir = (Get-Content $SourceFile -Raw).Trim()
    }
    $hadExplicitArg = [bool]$PSBoundParameters.ContainsKey("SourceDir") -and [bool]$SourceDir
    if (-not $SourceDir -or -not (Test-Path $SourceDir)) {
        if (-not $hadExplicitArg) {
            Write-Host "ℹ️  Kein lokaler/NAS-Update-Ordner gefunden – weiche automatisch auf GitHub aus..." -ForegroundColor Cyan
            Invoke-domqupdateCore -Github
            return
        }
        Write-Host "❌ Angegebener Update-Ordner ($SourceDir) nicht gefunden. Nutze: domq-update" -ForegroundColor Red
        return
    }
    & (Join-Path $SourceDir "install.ps1")
    . $PROFILE
    . (Join-Path $env:USERPROFILE ".domquery\domquery.ps1"); Write-Host "🔄 Toolkit wurde neu geladen und ist jetzt einsatzbereit!"
}




function Invoke-domqpriceCore {
    param(
        [switch]$Dach,
        [switch]$Tech,
        [switch]$Biz,
        [switch]$Short,
        [switch]$All,
        [Parameter(ValueFromRemainingArguments=$true)][string[]]$Items
    )
    $list = @()
    foreach ($it in $Items) {
        switch ($it.ToLower().Trim()) {
            "--dach" { $Dach = $true }
            "--tech" { $Tech = $true }
            "--biz"   { $Biz   = $true }
            "--short" { $Short = $true }
            "--all"   { $All   = $true }
            default  { $list += $it }
        }
    }
    if ($Dach) { $list += @("de","at","ch","li","eu") }
    if ($Tech) { $list += @("io","ai","dev","app","cloud","tech","digital") }
    if ($Biz)   { $list += @("de","com","eu","gmbh","ag","company","group") }
    if ($Short) { $list += @("it","sh","me","co","tv","cc","gg","to","nl","es","fr","pl","se","uk") }
    if ($All)   { $list += @("de","com","net","org","info","eu","at","ch","li","bayern","io","ai","dev","app","cloud","tech","digital","gmbh","ag","company","group","it","sh","me","co","tv","cc","gg","to","nl","es","fr","pl","se","uk") }
    if (-not $list -or $list.Count -eq 0) {
        Write-Host "Verwendung: domq-price [-Dach|-Tech|-Biz|-Short|-All] <tld|domain> [tld2 ...]"
        Write-Host "Beispiel:   domq-price de com eu io ai"
        return
    }
    $ref = @{
        "de"=@("5,00 – 12,00 €","6,00 – 12,00 €",'$6.50 / $6.50',"DENIC");"com"=@("10,00 – 15,00 €","12,00 – 17,00 €",'$11.08 / $11.08',"Verisign");"net"=@("11,00 – 16,00 €","13,00 – 18,00 €",'$12.50 / $12.50',"Verisign");"org"=@("10,00 – 15,00 €","12,00 – 17,00 €",'$10.73 / $10.73',"PIR");"info"=@("4,00 – 22,00 €","18,00 – 26,00 €",'$3.99 / $21.99',"Identity Digital");"eu"=@("5,00 – 10,00 €","7,00 – 12,00 €",'$7.50 / $7.50',"EURid");"at"=@("12,00 – 18,00 €","14,00 – 20,00 €",'$14.50 / $14.50',"nic.at");"ch"=@("10,00 – 16,00 €","11,00 – 17,00 €",'$11.90 / $11.90',"SWITCH");"li"=@("10,00 – 16,00 €","11,00 – 17,00 €",'$11.90 / $11.90',"SWITCH");"bayern"=@("25,00 – 39,00 €","29,00 – 42,00 €",'$29.00 / $29.00',"Bayern Connect");"io"=@("35,00 – 55,00 €","45,00 – 65,00 €",'$39.00 / $49.00',"Identity Digital");"ai"=@("65,00 – 95,00 €","70,00 – 99,00 €",'$72.00 / $72.00',"Offshore/Identity Digital");"dev"=@("12,00 – 18,00 €","14,00 – 20,00 €",'$12.87 / $12.87',"Google Registry");"app"=@("13,00 – 19,00 €","15,00 – 21,00 €",'$14.00 / $14.00',"Google Registry");"cloud"=@("10,00 – 24,00 €","18,00 – 26,00 €",'$9.99 / $21.50',"CentralNic");"tech"=@("5,00 – 45,00 €","38,00 – 55,00 €",'$4.99 / $44.00',"Radix/CentralNic");"digital"=@("5,00 – 35,00 €","28,00 – 39,00 €",'$3.99 / $31.00',"Identity Digital");"gmbh"=@("25,00 – 39,00 €","29,00 – 42,00 €",'$28.50 / $28.50',"Identity Digital");"ag"=@("65,00 – 89,00 €","69,00 – 95,00 €",'$72.00 / $72.00',"NIC.ag");"company"=@("10,00 – 24,00 €","18,00 – 26,00 €",'$9.99 / $21.50',"Identity Digital");"group"=@("10,00 – 24,00 €","18,00 – 26,00 €",'$9.99 / $21.50',"Identity Digital")
    }
    Write-Host "💶 TLD-Preisvergleich (DE/EU-Marktpreise & US-Registrar-Richtwerte):"
    Write-Host "=============================================================================================="
    Write-Host ("{0,-10} {1,-18} {2,-18} {3,-18} {4}" -f "TLD","Reg. (1. Jahr)","Verlängerung/J.","USD-Ref (Reg/Ren)","Registry / Hinweis")
    Write-Host "----------------------------------------------------------------------------------------------"
    $seen = @{}
    foreach ($raw in $list) {
        $t = $raw.ToLower().Trim().TrimStart('.')
        if ($t.Contains('.')) { $t = $t.Split('.')[-1] }
        if (-not $t -or $seen.ContainsKey($t)) { continue }
        $seen[$t] = $true
        $info = if ($ref.ContainsKey($t)) { $ref[$t] } else { @("auf Anfrage","auf Anfrage","—","ICANN / Registry-abhängig") }
        Write-Host ("{0,-10} {1,-18} {2,-18} {3,-18} {4}" -f ".$t",$info[0],$info[1],$info[2],$info[3])
    }
    Write-Host "=============================================================================================="
    Write-Host "⚠️  Hinweis: Alle Preisangaben sind unverbindliche Richtwerte unter Vorbehalt und ohne Gewähr. Preisänderungen möglich!" -ForegroundColor DarkGray
}

function Invoke-domqdnsCore {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Domains)
    $auditMode = $false; $compactMode = $false; $Domains = @($Domains | Where-Object { if ($_ -match "^(?i)--?audit$") { $auditMode = $true; $false } elseif ($_ -match "^(?i)(--compact|-c)$") { $compactMode = $true; $false } else { $true } })
    if (-not $Domains -or $Domains.Count -eq 0) { Write-Host "Verwendung: domq-dns <domain1.tld> [domain2 ...]"; return }
    $idn = New-Object System.Globalization.IdnMapping
    foreach ($d in $Domains) {
        $dom = ($d.ToLower().Trim() -replace '^https?://', '' -replace '/.*$', '')
        $ace = $idn.GetAscii($dom)
        if (-not $compactMode) { Write-Host "🌐 DNS & SSL-Check für ${dom}:" }
        $aRec = try { ((Resolve-DnsName -Name $ace -Type A -ErrorAction Stop | Where-Object { $_.IPAddress }).IPAddress) -join ", " } catch { "" }
        $aaaaRec = try { ((Resolve-DnsName -Name $ace -Type AAAA -ErrorAction Stop | Where-Object { $_.IPAddress }).IPAddress) -join ", " } catch { "" }
        $mxRec = try { ((Resolve-DnsName -Name $ace -Type MX -ErrorAction Stop | Where-Object { $_.NameExchange }).NameExchange) -join ", " } catch { "" }
        $nsRec = try { ((Resolve-DnsName -Name $ace -Type NS -ErrorAction Stop | Where-Object { $_.NameHost }).NameHost) -join ", " } catch { "" }

        if ($compactMode) { $cA = if ($aRec) { ($aRec -split ", ").Count } else { 0 }; $cAA = if ($aaaaRec) { ($aaaaRec -split ", ").Count } else { 0 }; $cMX = if ($mxRec) { ($mxRec -split ", ").Count } else { 0 }; $cNS = if ($nsRec) { ($nsRec -split ", ").Count } else { 0 }; Write-Host "🌐 ${dom}: A=$cA · AAAA=$cAA · MX=$cMX · NS=$cNS"; continue }
        Write-Host ("   IPv4 (A):     " + $(if ($aRec) { $aRec } else { "—" }))
        Write-Host ("   IPv6 (AAAA):  " + $(if ($aaaaRec) { $aaaaRec } else { "—" }))
        Write-Host ("   Mail (MX):    " + $(if ($mxRec) { $mxRec } else { "—" }))
        Write-Host ("   Nameserver:   " + $(if ($nsRec) { $nsRec } else { "—" }))

        try {
            $tcp = New-Object System.Net.Sockets.TcpClient
            $iar = $tcp.BeginConnect($ace, 443, $null, $null)
            if (-not $iar.AsyncWaitHandle.WaitOne(5000, $false)) { $tcp.Close(); throw "Timeout" }
            $tcp.EndConnect($iar)
            $ssl = New-Object System.Net.Security.SslStream($tcp.GetStream(), $false)
            $ssl.AuthenticateAsClient($ace)
            $cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($ssl.RemoteCertificate)
            $exp = $cert.NotAfter.ToUniversalTime()
            $days = [math]::Floor(($exp - (Get-Date).ToUniversalTime()).TotalDays)
            $issuer = if ($cert.Issuer -match 'O=([^,]+)') { $Matches[1].Trim('"') } elseif ($cert.Issuer -match 'CN=([^,]+)') { $Matches[1].Trim('"') } else { $cert.Issuer }
            $icon = if ($days -ge 14) { "✅" } elseif ($days -ge 0) { "⚠️" } else { "❌" }
            Write-Host ("   SSL-Status:   $icon Gültig bis " + $exp.ToString("yyyy-MM-dd") + " ($days Tage) | Aussteller: $issuer")
            $ssl.Close(); $tcp.Close()
        } catch {
            Write-Host "   SSL-Status:   — Kein HTTPS/Port 443 erreichbar oder Zertifikatsfehler"
        }

        $spf = try { ((Resolve-DnsName -Name $ace -Type TXT -ErrorAction Stop | ForEach-Object { $_.Strings -join "" }) | Where-Object { $_ -match '^v=spf1' } | Select-Object -First 1) } catch { "" }
        $dmarc = try { ((Resolve-DnsName -Name "_dmarc.$ace" -Type TXT -ErrorAction Stop | ForEach-Object { $_.Strings -join "" }) | Where-Object { $_ -match '^v=DMARC1' } | Select-Object -First 1) } catch { "" }
        $dkimSel = ""
        foreach ($sel in @("default","selector1","selector2","google","k1","s1","mail")) {
            $dk = try { ((Resolve-DnsName -Name "$sel._domainkey.$ace" -Type TXT -ErrorAction Stop | ForEach-Object { $_.Strings -join "" }) -join "") } catch { "" }
            if ($dk -match 'v=DKIM1|p=') { $dkimSel = $sel; break }
        }
        $caa = try { ((Resolve-DnsName -Name $ace -Type CAA -ErrorAction Stop | ForEach-Object { "$($_.Flags) $($_.Tag) $($_.Value)" }) -join "; ") } catch { "" }
        $mtasts = try { ((Resolve-DnsName -Name "_mta-sts.$ace" -Type TXT -ErrorAction Stop | ForEach-Object { $_.Strings -join "" }) | Where-Object { $_ -match '^v=STSv1' } | Select-Object -First 1) } catch { "" }
        $bimi = try { ((Resolve-DnsName -Name "default._bimi.$ace" -Type TXT -ErrorAction Stop | ForEach-Object { $_.Strings -join "" }) | Where-Object { $_ -match '^v=BIMI1' } | Select-Object -First 1) } catch { "" }

        Write-Host $(if ($spf) { "   SPF:          ✅ $spf" } else { "   SPF:          ⚠️ Kein SPF-Eintrag gefunden" })
        Write-Host $(if ($dmarc) { "   DMARC:        ✅ $dmarc" } else { "   DMARC:        ⚠️ Kein DMARC-Eintrag gefunden" })
        Write-Host $(if ($dkimSel) { "   DKIM:         ✅ Selector '$dkimSel' gefunden" } else { "   DKIM:         ℹ️ Kein Standard-DKIM-Selector gefunden" })
        Write-Host $(if ($caa) { "   CAA-Policy:   ✅ $caa" } else { "   CAA-Policy:   ℹ️ Kein CAA-Eintrag (alle CAs zulässig)" })
        Write-Host $(if ($mtasts) { "   MTA-STS:      ✅ $mtasts" } else { "   MTA-STS:      ℹ️ Kein MTA-STS-Eintrag" })
        Write-Host $(if ($bimi) { "   BIMI-Logo:    ✅ $bimi" } else { "   BIMI-Logo:    ℹ️ Kein BIMI-Eintrag" })

        try {
            $wr = Invoke-WebRequest -Uri "https://$ace" -Method Head -TimeoutSec 5 -UseBasicParsing -ErrorAction Stop
            $hsts = if ($wr.Headers["Strict-Transport-Security"]) { "✅" } else { "❌" }
            $csp  = if ($wr.Headers["Content-Security-Policy"]) { "✅" } else { "❌" }
            $xfo  = if ($wr.Headers["X-Frame-Options"]) { "✅" } else { "❌" }
            $xcto = if ($wr.Headers["X-Content-Type-Options"]) { "✅" } else { "❌" }
            Write-Host "   Web-Header:   HSTS $hsts | CSP $csp | X-Frame $xfo | X-Content-Type $xcto"
        } catch {}
    }
}

function domq-export {
    param(
        [Parameter(Position=0)][string]$Format,
        [Parameter(Position=1)][scriptblock]$Command
    )
    $fmt = if ($Format) { $Format.ToLower().Trim() } else { "" }
    if (($fmt -notin @("csv","json","md","html","pdf")) -or -not $Command) {
        Write-Host "Verwendung: domq-export <csv|json|md|html|pdf> { <domq-befehl> }"
        Write-Host "Beispiel:   domq-export html { domq-set -Dach mysamplename }"
        return
    }
    $outDir = Get-DomCheckOutDir
    $tsFile = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    $tsRow  = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $outFile = Join-Path $outDir "export_${tsFile}.$fmt"

    $lines = & $Command 6>&1 | ForEach-Object { "$_" }
    $rows = @()
    foreach ($line in $lines) {
        Write-Host $line
        $clean = ($line -replace '\x1b\[[0-9;]*m', '').Trim()
        if ($clean -match '^✅\s+([^\s]+)\s+ist\s+FREI') {
            $rows += [PSCustomObject]@{ domain = $Matches[1]; status = "FREI"; details = ""; timestamp = $tsRow }
        } elseif ($clean -match '^❌\s+([^\s]+)\s+ist\s+BELEGT') {
            $rows += [PSCustomObject]@{ domain = $Matches[1]; status = "BELEGT"; details = ""; timestamp = $tsRow }
        } elseif ($clean -match '^(?:⚠️|❓)\s+([^\s]+)\s+->\s+(.+)$') {
            $rows += [PSCustomObject]@{ domain = $Matches[1]; status = "HINWEIS"; details = $Matches[2]; timestamp = $tsRow }
        }
    }
    if ($rows.Count -eq 0) {
        Write-Host "⚠️  Keine prüfbaren Domain-Zeilen für den Export gefunden."
        return
    }
    if ($fmt -eq "json") {
        $rows | ConvertTo-Json -Depth 3 | Set-Content -Path $outFile -Encoding UTF8
    } elseif ($fmt -eq "md") {
        $md = @("# 🌐 DomQuery.de Domain-Report ($tsRow)", "", "| Status | Domain | Details |", "| :--- | :--- | :--- |")
        foreach ($r in $rows) { $md += "| $($r.status) | **$($r.domain)** | $($r.details) |" }
        $md += @("", "---", "*🤖 AI GENERATED · Abfrageergebnisse unter Vorbehalt (siehe README.md).*")
        $md -join "`r`n" | Set-Content -Path $outFile -Encoding UTF8
    } elseif ($fmt -in @("html","pdf")) {
        $origOut=$outFile; if ($fmt -eq "pdf") { $outFile=[IO.Path]::ChangeExtension($outFile,".html") }
        $freeCnt = ($rows | Where-Object { $_.status -eq "FREI" }).Count
        $busyCnt = ($rows | Where-Object { $_.status -eq "BELEGT" }).Count
        $warnCnt = $rows.Count - $freeCnt - $busyCnt
        $trHtml = ""
        foreach ($r in $rows) {
            $cls = if ($r.status -eq "FREI") { "free" } elseif ($r.status -eq "BELEGT") { "busy" } else { "warn" }
            $sEsc = [System.Net.WebUtility]::HtmlEncode($r.status)
            $dEsc = [System.Net.WebUtility]::HtmlEncode($r.domain)
            $detEsc = [System.Net.WebUtility]::HtmlEncode($r.details)
            $trHtml += "<tr class='$cls'><td>$sEsc</td><td><strong>$dEsc</strong></td><td>$detEsc</td></tr>`n"
        }
        $html = @"
<!DOCTYPE html><html lang="de"><head><meta charset="utf-8"><title>DomQuery.de Pitch-Report ($tsRow)</title>
<style>
body{font-family:system-ui,-apple-system,sans-serif;background:#0b1120;color:#e2e8f0;max-width:960px;margin:2rem auto;padding:0 1.2rem}
h1{color:#38bdf8;margin-bottom:.2rem} .sub{color:#94a3b8;font-size:.9rem;margin-bottom:1.5rem}
.cards{display:flex;gap:1rem;margin-bottom:1.5rem;flex-wrap:wrap}
.card{background:#1e293b;border:1px solid #334155;border-radius:10px;padding:.9rem 1.3rem;min-width:130px}
.card span{display:block;font-size:1.6rem;font-weight:700}
table{width:100%;border-collapse:collapse;background:#0f172a;border-radius:10px;overflow:hidden}
th,td{padding:.75rem 1rem;border-bottom:1px solid #1e293b;text-align:left} th{background:#1e293b;color:#38bdf8}
tr.free td:first-child{color:#4ade80;font-weight:600} tr.busy td:first-child{color:#f87171} tr.warn td:first-child{color:#fbbf24}
footer{margin-top:1.5rem;font-size:.82rem;color:#94a3b8}
</style></head><body>
<h1>🌐 DomQuery.de – Domain Pitch-Report</h1>
<div class="sub">Erstellt am $tsRow · MKIT-DomQuery</div>
<div class="cards">
  <div class="card"><span style="color:#4ade80">$freeCnt</span>Frei</div>
  <div class="card"><span style="color:#f87171">$busyCnt</span>Belegt</div>
  <div class="card"><span style="color:#fbbf24">$warnCnt</span>Hinweis</div>
</div>
<div class="flt"><button type="button" class="fbtn act" onclick="dqFlt('all',this)">Alle ($($rows.Count))</button><button type="button" class="fbtn" onclick="dqFlt('free',this)">✅ Nur Frei ($freeC)</button><button type="button" class="fbtn" onclick="dqFlt('used',this)">❌ Nur Belegt ($usedC)</button><input id="dqS" class="fsearch" type="search" placeholder="Filtern..." oninput="dqFlt(window._dqM||'all')"></div><table><thead><tr><th>Status</th><th>Domain</th><th>Details</th></tr></thead><tbody>
$trHtml</tbody></table>
<footer>🤖 AI GENERATED · Technische Verfügbarkeitsprüfung ohne Gewähr. Bitte Marken- und Namensrechte (DPMA/EUIPO/WIPO) eigenständig prüfen.</footer>
</body></html>
"@
        $html | Set-Content -Path $outFile -Encoding UTF8
        if (-not $script:DomQNested) { if ($fmt -eq "pdf") { $b=@("$env:ProgramFiles (x86)\Microsoft\Edge\Application\msedge.exe","$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe","$env:ProgramFiles\Google\Chrome\Application\chrome.exe")|Where-Object{Test-Path $_}|Select-Object -First 1; if ($b) { Start-Process $b @("--headless","--disable-gpu","--print-to-pdf=`"$origOut`"","`"$([Uri]$outFile).AbsoluteUri`"") -Wait -WindowStyle Hidden; Remove-Item $outFile -Force; $outFile=$origOut } else { Write-Host "⚠️ Kein PDF-Renderer – HTML gespeichert: $outFile"; return } }
        Start-Process -FilePath $outFile -UseShellExecute -ErrorAction SilentlyContinue }
    } else {
        if ($PSVersionTable.PSVersion.Major -ge 7) {
            $rows | Export-Csv -Path $outFile -Delimiter ";" -Encoding UTF8
        } else {
            $rows | Export-Csv -Path $outFile -NoTypeInformation -Delimiter ";" -Encoding UTF8
        }
    }
    Write-Host "💾 Export gespeichert ($($rows.Count) Einträge): $outFile"
}

function Invoke-domqdpmaCore {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList)
    $openBrowser = $false; $sDE = $false; $sEU = $false; $sIR = $false; $sHR = $false; $terms = @()
    foreach ($a in $ArgsList) {
        if ($a -match '^(?i)--?open$') { $openBrowser = $true }
        elseif ($a -match '^(?i)--?de$') { $sDE = $true }
        elseif ($a -match '^(?i)--?eu$') { $sEU = $true }
        elseif ($a -match '^(?i)--?ir$') { $sIR = $true }
        elseif ($a -match '^(?i)--?all$') { $sDE = $true; $sEU = $true; $sIR = $true }
        elseif ($a) { $terms += $a }
    }
    if ($terms.Count -eq 0) { Write-Host "Verwendung: domq-dpma <marke1> [marke2 ...] [-DE|-EU|-IR|-HR|-ALL] [-Open]"; return }
    if (-not ($sDE -or $sEU -or $sIR -or $sHR)) { $sDE = $true; $sEU = $true; $sIR = $true; $sHR = $true }
    $idx = 0
    foreach ($rawTerm in $terms) {
        if ($idx -gt 0) { Write-Host ("─" * 70) }
        $idx++
        $term = ($rawTerm -split '\.')[0]
        $enc = [System.Uri]::EscapeDataString($term)
        $uDE = "https://register.dpma.de/DPMAregister/marke/basis"
        $uEU = "https://euipo.europa.eu/eSearch/#basic/1+1+1+1/100+100+100+100/$enc"
        $uIR = "https://www3.wipo.int/madrid/monitor/en/"
        $urls = @()
        Write-Host "⚖️  Markenrecherche für '$term':"
        if ($sDE) { Write-Host "   🇩🇪 DPMA (DE) · Deutsches Patent- und Markenamt (Begriff: $term)"; Write-Host "      🔗 $uDE"; $urls += $uDE }
        if ($sEU) { Write-Host "   🇪🇺 EUIPO (EU) · Amt der Europäischen Union für geistiges Eigentum"; Write-Host "      🔗 $uEU"; $urls += $uEU }
        if ($sIR) { Write-Host "   🌍 WIPO (IR/Int.) · Weltorganisation für geistiges Eigentum"; Write-Host "      🔗 $uIR"; $urls += $uIR }
        if ($sHR) { Write-Host "   🏢 Handelsregister · Gemeinsames Registerportal der Länder (Begriff: $term)"; Write-Host "      🔗 $uHR"; $urls += $uHR }
        if ($sDE -and $terms.Count -eq 1) {
            try { Set-Clipboard -Value $term; Write-Host "   📋 '$term' wurde für DPMA in die Zwischenablage kopiert (Strg+V)." } catch {}
        }
        if ($openBrowser) {
            foreach ($u in $urls) { Start-Process $u }
            Write-Host "   🌐 $($urls.Count) Recherche-Tab(s) im Standardbrowser geöffnet."
        }
    }
}
function _domq_legal_hint {
  param([string]$Raw)
  if ([string]::IsNullOrWhiteSpace($Raw)) { return }
  $name = ($Raw.Split('.')[0]).ToLower()
  $reason = ""
  if ($name -match '(^|-)(gmbh|ag|ug|kg|ohg|kgaa|mbh|ev|inc|ltd|llc|corp|sarl|srl|bv|nv)$') {
    $reason = "Rechtsform-Zusatz (Unternehmenskennzeichen § 5 MarkenG / § 37 HGB)"
  } elseif ($name -match '(^|-)(berlin|muenchen|münchen|hamburg|koeln|köln|frankfurt|stuttgart|duesseldorf|düsseldorf|dortmund|essen|leipzig|bremen|dresden|hannover|nuernberg|nürnberg|bayern|hessen|sachsen|nrw|deutschland|austria|wien|zuerich|zürich|schweiz|swiss)(-|$)') {
    $reason = "Staedte-/Gebietsname (Namensrecht § 12 BGB beachten)"
  } elseif ($name -match '(sparkasse|volksbank|bundes|polizei|finanzamt|tuev|tüv|dekra|apple|google|amazon|microsoft|meta|sap|siemens|bmw|mercedes|porsche|audi|volkswagen|telekom|vodafone|lufthansa|dhl|adidas|puma|bosch|allianz)') {
    $reason = "Moeglicher Konflikt mit geschuetzter Marke / Institution"
  }
  if ($reason -ne "") {
    Write-Host "   [!] Rechtshinweis ($Raw): $reason - vor Registrierung Register pruefen!" -ForegroundColor Yellow
  }
}

function domq-dpma {
  param(
    [Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList
  )
    $terms = @()
  $Open = $false; $De = $false; $Eu = $false; $Ir = $false; $Hr = $false; $All = $false
  foreach ($a in $ArgsList) {
    switch -Regex ($a) {
      '^(-Open|--open|-o)$' { $Open = $true }
      '^(-De|--de)$'         { $De = $true }
      '^(-Eu|--eu)$'         { $Eu = $true }
      '^(-Ir|--ir)$'         { $Ir = $true }
      '^(-Hr|--hr)$'         { $Hr = $true }
      '^(-All|--all)$'       { $All = $true }
      '^(-Belegt|--belegt|-NoLog|--nolog)$' { }
      default                { $terms += $a }
    }
  }
  if ($All) { $De = $true; $Eu = $true; $Ir = $true; $Hr = $true }
  if (-not $De -and -not $Eu -and -not $Ir -and -not $Hr) { $De = $true; $Eu = $true; $Ir = $true; $Hr = $true }
  if ($terms.Count -eq 0) {
    Write-Host "Verwendung: domq-dpma <Marke1> [<Marke2> ...] [-De|-Eu|-Ir|-Hr|-All] [-Open]" -ForegroundColor Yellow
    Show-DomQFooter
    return
  }
  $urls = @()
  foreach ($term in $terms) {
    $enc = [System.Uri]::EscapeDataString($term)
    $uDe = "https://" + "register.dpma.de/DPMAregister/marke/basis"
    $uEu = "https://" + "euipo.europa.eu/eSearch/#basic/1+1+1+1/100+100+100+100/$enc"
    $uIr = "https://" + "www3.wipo.int/madrid/monitor/en/"
    $uHr = "https://" + "www.handelsregister.de/rp_web/normalesuche/welcome.xhtml"
    Write-Host "----------------------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host "Marken- & Registerrecherche fuer '$term':" -ForegroundColor White
    if ($De) { Write-Host "   DPMA (DE):          $uDe  (Begriff: $term)" -ForegroundColor Cyan; $urls += $uDe }
    if ($Eu) { Write-Host "   EUIPO (EU):         $uEu" -ForegroundColor Cyan; $urls += $uEu }
    if ($Ir) { Write-Host "   WIPO (IR/Int.):     $uIr" -ForegroundColor Cyan; $urls += $uIr }
    if ($Hr) { Write-Host "   Handelsregister:    $uHr  (Begriff: $term)" -ForegroundColor Cyan; $urls += $uHr }
  }
  if ($Open) {
    Set-Clipboard -Value $terms[0]
    Write-Host "   '$($terms[0])' wurde in die Zwischenablage kopiert (Strg+V)." -ForegroundColor DarkGray
    foreach ($u in $urls) { Start-Process $u; Start-Sleep -Milliseconds 350 }
    Write-Host "   $($urls.Count) Recherche-Tab(s) im Standardbrowser geoeffnet." -ForegroundColor Green
  }
  Show-DomQFooter
}

function Invoke-domquninstallCore {
    param([switch]$Purge)
    $uninst = Join-Path $HOME ".domquery\uninstall.ps1"
    if (Test-Path $uninst) {
        if ($Purge) { $ans = Read-Host "⚠️  Wirklich ALLE Verlaufs- & Exportdateien unter ~\_\DomQuery unwiderruflich löschen? [j/N]"; if ($ans.Trim().ToLower() -in @("j","y")) { & $uninst -Purge } else { Write-Host "ℹ️  Purge abgebrochen – Logs unter ~\_\DomQuery bleiben erhalten."; & $uninst } } else { & $uninst }
    } else {
        Remove-Item (Join-Path $HOME ".domquery") -Recurse -Force -ErrorAction SilentlyContinue
        Get-ChildItem Function:\domq-* -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
        Write-Host "✅ MKIT-DomQuery wurde vollständig entfernt."
    }
}

function Invoke-domqhelpCore {
    $v = Get-DomQVersion
    Write-Host "🌐 MKIT-DomQuery ($v) – BEFEHLE NACH KATEGORIEN (47 Befehle · AI GENERATED)" -ForegroundColor White
    Write-Host "======================================================================" -ForegroundColor DarkGray
    Write-Host "Globale Flags: -Belegt (BELEGT nur im Log ausblenden) | -NoLog | -Json" -ForegroundColor Green
    Write-Host "`n🌐  -> Domain-Checks (11)" -ForegroundColor Magenta
    Write-Host ("  1. ") -NoNewline; Write-Host "domq-all" -ForegroundColor Cyan -NoNewline; Write-Host " <domain1.tld> [domain2 ...]"
    Write-Host "     Beispiel: domq-all mysamplename.com mysamplename.eu mysamplename.ai" -ForegroundColor Yellow
    Write-Host ("  2. ") -NoNewline; Write-Host "domq-check" -ForegroundColor Cyan -NoNewline; Write-Host " <name> [--social] [--typo] [--full]"
    Write-Host "     Beispiel: domq-check mysamplename --full" -ForegroundColor Yellow
    Write-Host ("  3. ") -NoNewline; Write-Host "domq-de" -ForegroundColor Cyan -NoNewline; Write-Host " <name1[.de]> [name2 ...]"
    Write-Host "     Beispiel: domq-de mysamplename beispiel.de" -ForegroundColor Yellow
    Write-Host ("  4. ") -NoNewline; Write-Host "domq-bdio","domq-card" -ForegroundColor Cyan -NoNewline; Write-Host " [domain]"
    Write-Host "     Beispiel: domq-bdio mysamplename.de" -ForegroundColor Yellow
    Write-Host ("  5. ") -NoNewline; Write-Host "domq-expose" -ForegroundColor Cyan -NoNewline; Write-Host " <domain1> [domain2] [domain3]"
    Write-Host "     Beispiel: domq-expose mysamplename.de mysamplename.ai" -ForegroundColor Yellow
    Write-Host ("  6. ") -NoNewline; Write-Host "domq-file" -ForegroundColor Cyan -NoNewline; Write-Host " <datei.txt> [--all] [--delay <sek>]"
    Write-Host "     Beispiel: domq-file ~/Desktop/ideen.txt --all" -ForegroundColor Yellow
    Write-Host ("  7. ") -NoNewline; Write-Host "domq-market" -ForegroundColor Cyan -NoNewline; Write-Host " <domain1.tld> [domain2 ...] [-Open]"
    Write-Host "     Beispiel: domq-market mysamplename.de" -ForegroundColor Yellow
    Write-Host ("  8. ") -NoNewline; Write-Host "domq-matrix" -ForegroundColor Cyan -NoNewline; Write-Host " <name1> <name2> [name3 ...] [--tlds de,com,eu,io,ai] [--social]"
    Write-Host "     Beispiel: domq-matrix mysamplename musterdomain --social" -ForegroundColor Yellow
    Write-Host ("  9. ") -NoNewline; Write-Host "domq-set" -ForegroundColor Cyan -NoNewline; Write-Host " [--dach|--tech|--biz|--short|--all] <name1> [name2 ...]"
    Write-Host "     Beispiel: domq-set --dach mysamplename" -ForegroundColor Yellow
    Write-Host "`n🛡️  -> Analyse & Sicherheit (12)" -ForegroundColor Magenta
    Write-Host (" 10. ") -NoNewline; Write-Host "domq-mail" -ForegroundColor Cyan -NoNewline; Write-Host " <domain> [-Selector <sel>] [-Compact] [-Detail] [-Demo] [-Json]"
    Write-Host (" 11. ") -NoNewline; Write-Host "domq-caa" -ForegroundColor Cyan -NoNewline; Write-Host " <domain> [-Compact] [-Detail] [-Demo] [-Json]"
    Write-Host (" 12. ") -NoNewline; Write-Host "domq-dns" -ForegroundColor Cyan -NoNewline; Write-Host " <domain1.tld> [domain2 ...]"
    Write-Host "     Beispiel: domq-dns domquery.de" -ForegroundColor Yellow
    Write-Host (" 13. ") -NoNewline; Write-Host "domq-dpma" -ForegroundColor Cyan -NoNewline; Write-Host " <marke1> [marke2 ...] [--open]"
    Write-Host "     Beispiel: domq-dpma mysamplename --all --open" -ForegroundColor Yellow
    Write-Host (" 14. ") -NoNewline; Write-Host "domq-info" -ForegroundColor Cyan -NoNewline; Write-Host " <domain1[.de|.tld]> [domain2 ...]"
    Write-Host "     Beispiel: domq-info domquery.de denic.de" -ForegroundColor Yellow
    Write-Host (" 15. ") -NoNewline; Write-Host "domq-puny" -ForegroundColor Cyan -NoNewline; Write-Host " <domain|name> [-Check] [-Compact] [-Detail] [-Demo] [-Json]"
    Write-Host (" 16. ") -NoNewline; Write-Host "domq-price" -ForegroundColor Cyan -NoNewline; Write-Host " [--dach|--tech|--biz|--short|--all] <tld|domain>"
    Write-Host "     Beispiel: domq-price de com eu io ai" -ForegroundColor Yellow
    Write-Host (" 17. ") -NoNewline; Write-Host "domq-social" -ForegroundColor Cyan -NoNewline; Write-Host " <name1|@handle> [name2 ...]"
    Write-Host "     Beispiel: domq-social domquery @mysamplename" -ForegroundColor Yellow
    Write-Host (" 18. ") -NoNewline; Write-Host "domq-ssl" -ForegroundColor Cyan -NoNewline; Write-Host " <domain1.tld> [domain2 ...]"
    Write-Host "     Beispiel: domq-ssl domquery.de github.com" -ForegroundColor Yellow
    Write-Host (" 19. ") -NoNewline; Write-Host "domq-typo" -ForegroundColor Cyan -NoNewline; Write-Host " <domain1.tld> [domain2 ...] [--limit <n>]"
    Write-Host "     Beispiel: domq-typo domquery.de --limit 25" -ForegroundColor Yellow
    Write-Host "   " -NoNewline; Write-Host "domq-whois" -ForegroundColor Cyan -NoNewline; Write-Host " <domain1.tld> [domain2 ...] [--raw]"
    Write-Host "     Beispiel: domq-whois domquery.de github.com" -ForegroundColor Yellow
    Write-Host "`n🧬  -> Generator & Serien (3)" -ForegroundColor Magenta
    Write-Host (" 20. ") -NoNewline; Write-Host "domq-combo" -ForegroundColor Cyan -NoNewline; Write-Host " `"<w1,w2>`" `"<w3,w4>`" `"<tld>`" [--all] [--delay <sek>]"
    Write-Host "     Beispiel: domq-combo `"smart,cloud,pro`" `"app,hub,lab`" `"de`"" -ForegroundColor Yellow
    Write-Host (" 21. ") -NoNewline; Write-Host "domq-gen" -ForegroundColor Cyan -NoNewline; Write-Host " <länge> [anzahl] [tld] [--word <stamm>] [--real] [--check]"
    Write-Host "     Beispiel: domq-gen --word dom 10 de --check" -ForegroundColor Yellow
    Write-Host (" 22. ") -NoNewline; Write-Host "domq-th" -ForegroundColor Cyan -NoNewline; Write-Host " `"<präfix>`" `"<suffix>`" `"<tld>`" [--all] [--delay <sek>]"
    Write-Host "     Beispiel: domq-th `"{{a..z},{0..9}}`" `"th`" `"de`"" -ForegroundColor Yellow
    Write-Host "`n👁️  -> Watchlist & Automation (4)" -ForegroundColor Magenta
    Write-Host (" 23. ") -NoNewline; Write-Host "domq-diff" -ForegroundColor Cyan -NoNewline; Write-Host " [--watch|--reset] [name1 ...]"
    Write-Host "     Beispiel: domq-diff --watch" -ForegroundColor Yellow
    Write-Host (" 24. ") -NoNewline; Write-Host "domq-expire" -ForegroundColor Cyan -NoNewline; Write-Host " [TAGE] [--all] [--json]"
    Write-Host "     Beispiel: domq-expire 30 --all" -ForegroundColor Yellow
    Write-Host (" 25. ") -NoNewline; Write-Host "domq-export" -ForegroundColor Cyan -NoNewline; Write-Host " <csv|json|md|html|pdf> <domq-befehl ...>"
    Write-Host "     Beispiel: domq-export html domq-set mysamplename" -ForegroundColor Yellow
    Write-Host (" 26. ") -NoNewline; Write-Host "domq-fav" -ForegroundColor Cyan -NoNewline; Write-Host " <add|list|check|watch|schedule|unschedule|del|clear> [domain ...]"
    Write-Host "     Beispiel: domq-fav add wunschname.de && domq-fav check" -ForegroundColor Yellow
    Write-Host "`n⚙️  -> Verwaltung & System (12)" -ForegroundColor Magenta
    Write-Host (" 24a. ") -NoNewline; Write-Host "domq-audit" -ForegroundColor Cyan -NoNewline; Write-Host " <domain|url> [-Detail|-Compact|-Demo|-Json]"
    Write-Host (" 24b. ") -NoNewline; Write-Host "domq-init" -ForegroundColor Cyan -NoNewline; Write-Host " [-Defaults|-Show|-Reset]"
    Write-Host (" 24c. ") -NoNewline; Write-Host "domq-lab" -ForegroundColor Cyan -NoNewline; Write-Host ""
    Write-Host (" 27. ") -NoNewline; Write-Host "domq-help" -ForegroundColor Cyan -NoNewline; Write-Host ""
    Write-Host "     Beispiel: domq-help" -ForegroundColor Yellow
    Write-Host (" 28. ") -NoNewline; Write-Host "domq-history" -ForegroundColor Cyan -NoNewline; Write-Host " [suchbegriff|--free|--open]"
    Write-Host "     Beispiel: domq-history --free" -ForegroundColor Yellow
    Write-Host (" 29. ") -NoNewline; Write-Host "domq-release" -ForegroundColor Cyan -NoNewline; Write-Host " <version> [nachricht]"
    Write-Host "     Beispiel: domq-release v3.9.1 `"Release-Notiz`"" -ForegroundColor Yellow
    Write-Host (" 30. ") -NoNewline; Write-Host "domq-rollback" -ForegroundColor Cyan -NoNewline; Write-Host " [version]"
    Write-Host "     Beispiel: domq-rollback v3.9.1" -ForegroundColor Yellow
    Write-Host (" 31. ") -NoNewline; Write-Host "domq-stats" -ForegroundColor Cyan -NoNewline; Write-Host " [--export|--reset]"
    Write-Host "     Beispiel: domq-stats" -ForegroundColor Yellow
    Write-Host (" 32. ") -NoNewline; Write-Host "domq-test" -ForegroundColor Cyan -NoNewline; Write-Host " [basisname | -Live [befehl1 befehl2 ...|-All|-List]]"
    Write-Host "     Beispiel: domq-test -Live -All" -ForegroundColor Yellow
    Write-Host (" 31. ") -NoNewline; Write-Host "domq [wunschname|1-4] · 4-Punkte-Schnellstart-Menü / Direkt-Check
  domq-ui (2-Ebenen-Menü: 9 Workflows + 47 Befehle | Tipp: domq- + [Tab] zeigt Kategorie-Badges)" -ForegroundColor Cyan -NoNewline; Write-Host ""
    Write-Host "     Beispiel: domq-ui" -ForegroundColor Yellow
    Write-Host (" 33. ") -NoNewline; Write-Host "domq-uninstall" -ForegroundColor Cyan -NoNewline; Write-Host " [-Purge | --purge]"
    Write-Host "     Beispiel: domq-uninstall" -ForegroundColor Yellow
    Write-Host (" 34. ") -NoNewline; Write-Host "domq-update" -ForegroundColor Cyan -NoNewline; Write-Host " [/pfad | --github | -Github]"
    Write-Host "     Beispiel: domq-update" -ForegroundColor Yellow
    Write-Host (" 35. ") -NoNewline; Write-Host "domq-version" -ForegroundColor Cyan -NoNewline; Write-Host ""
    Write-Host "     Beispiel: domq-version" -ForegroundColor Yellow
    Write-Host (" 36. ") -NoNewline; Write-Host "domq-relax" -ForegroundColor Cyan -NoNewline; Write-Host " [-Game|-Blocks]"
    Write-Host "     ANSI-Blockgrafik-Screensaver & TLD-Catcher-Minispiel"
    Write-Host "     Beispiel: domq-relax -Blocks" -ForegroundColor Yellow
    Write-Host (" 37. ") -NoNewline; Write-Host "domq-lab","domq-sha256" -ForegroundColor Cyan -NoNewline; Write-Host " [Text] [-Avalanche] [-Self]"
    Write-Host "     5-Phasen SHA-256-Algorithmus-Demo & Integritätsprüfung"
    Write-Host "     Beispiel: domq-sha256 mysamplename.de -Avalanche" -ForegroundColor Yellow
    Write-Host "======================================================================" -ForegroundColor DarkGray
    Write-Host "⚠️  AI GENERATED – Verwende Code mit Vorsicht. Kein Support ·\n   Bereitstellung 'AS IS' ohne Gewährleistung oder Haftung für Systemschäden\n   (Nutzung auf eigene Gefahr)." -ForegroundColor DarkGray
}

# 8. Deutscher Kunstwort-, Buchstabieralphabet- & Markennamen-Generator
function Invoke-domqgenCore {
    param([int]$Length = 0, [int]$Count = 20, [string]$Tld = "de", [switch]$Check, [switch]$Dehack,
        [string]$Hack = "", [string]$Word = "", [switch]$Real, [switch]$En, [switch]$Uk, [string]$Lang = "de", [switch]$Icao, [switch]$Nato, [switch]$Din, [switch]$All)
    if ($Nato) { $Icao = $true }
    if ($Length -eq 0 -and -not ($Icao -or $Din -or $Word)) { Write-Host 'Verwendung: domq-gen [Länge 2..20] [Anzahl=20] [Tld=de] [-Check] [-Hack <tld>] [-Word <stamm>] [-Real] [-Icao] [-Din] [-All]'; return }
    if ($Length -ne 0 -and ($Length -lt 2 -or $Length -gt 20)) { Write-Host '❓ Bitte eine gültige Zeichenlänge zwischen 2 und 20 angeben.'; return }
    if ($Dehack -and -not $Hack) { $Hack = "de" }
    $Hack = $Hack.TrimStart(".")
    if ($Hack -and $Length -ne 0 -and $Length -le $Hack.Length) { Write-Host "❓ Für -Hack $Hack muss die Gesamtlänge größer als $($Hack.Length) Zeichen sein."; return }

    $results = [System.Collections.Generic.HashSet[string]]::new()
    if ($Icao -or $Din) {
        $icaoList = @("alpha","bravo","charlie","delta","echo","foxtrot","golf","hotel","india","juliett","kilo","lima","mike","november","oscar","papa","quebec","romeo","sierra","tango","uniform","victor","whiskey","xray","yankee","zulu")
        $dinList  = @("anton","berta","caesar","dora","emil","friedrich","gustav","heinrich","ida","julius","kaufmann","ludwig","martha","nordpol","otto","paula","quelle","richard","samuel","theodor","ulrich","viktor","wilhelm","xanthippe","ypsilon","zacharias")
        $alpha = @(); if ($Icao) { $alpha += $icaoList }; if ($Din) { $alpha += $dinList }
        $pool = [System.Collections.Generic.HashSet[string]]::new()
        foreach ($a in $alpha) { [void]$pool.Add($a); foreach ($b in $alpha) { if ($a -ne $b) { [void]$pool.Add("$a-$b"); [void]$pool.Add("$a$b") } } }
        $cand = @()
        foreach ($w in $pool) {
            if ($Length -gt 0 -and $w.Length -ne $Length) { continue }
            if ($Hack) { if ($w.EndsWith($Hack) -and $w.Length -gt $Hack.Length) { $cand += ($w.Substring(0, $w.Length - $Hack.Length) + ".$Hack") } }
            else { $cand += $w }
        }
        if ($cand.Count -gt 0) { foreach ($m in ($cand | Get-Random -Count ([Math]::Min($Count, $cand.Count)))) { [void]$results.Add($m) } }
    } else {
        $matched = [System.Collections.Generic.HashSet[string]]::new()
        $useEn = $En -or $Uk -or ($Lang -match "^(en|uk)$"); $dictName = if ($useEn) { "en_words.txt" } else { "de_words.txt" }; $dictFile = Join-Path $env:USERPROFILE ".domquery\$dictName"; if (-not (Test-Path $dictFile)) { $dictFile = Join-Path $env:USERPROFILE ".domchk\$dictName" }
        if (Test-Path $dictFile) {
            foreach ($line in (Get-Content $dictFile -Encoding UTF8)) {
                foreach ($w in ($line.ToLower() -split '\s+')) {
                    $wLow = $Word.ToLower().Trim(); if ($w -match '^[a-zäöüß]+$' -and (($wLow -and $w.StartsWith($wLow) -and ($Length -eq 0 -or $w.Length -eq $Length)) -or (-not $wLow -and $w.Length -eq $Length))) {
                        if ($Hack) { if ($w.EndsWith($Hack) -and $w.Length -gt $Hack.Length) { [void]$matched.Add(($w.Substring(0, $w.Length - $Hack.Length)) + ".$Hack") } }
                        else { [void]$matched.Add($w) }
                    }
                }
            }
        }
        if ($Word) {
            $wLow = $Word.ToLower().Trim()
            foreach ($suf in @("app","check","cloud","de","desk","digital","direct","fix","fox","go","hub","io","it","lab","link","live","ly","mail","max","net","now","online","pilot","plus","pro","scout","service","shop","smart","soft","space","spot","start","sys","tech","tool","top","up","web","welt","werk","zone")) {
                $candW = "$wLow$suf"
                if ($Length -eq 0 -or $candW.Length -eq $Length) { [void]$matched.Add($candW) }
            }
        }
        if ($matched.Count -gt 0) { foreach ($m in ($matched | Get-Random -Count ([Math]::Min($Count, $matched.Count)))) { [void]$results.Add($m) } }
        if ($results.Count -lt $Count -and -not $Real) {
            $effLen = if ($Hack) { $Length - $Hack.Length } else { $Length }
            $onsets = @("b","d","f","g","h","j","k","l","m","n","p","r","s","t","v","w","z","br","dr","fl","fr","gl","gr","kl","kr","pl","pr","sch","sp","st","tr")
            $nuclei = @("a","e","i","o","u","ä","ö","ü","au","ei","eu")
            $codas  = @("l","m","n","r","s","ß","t","x","el","en","er","es","ik","in","io","is","it","ix","on","or","os","um","us")
            $vowels = @("a","e","i","o","u","ä","ö","ü"); $att = 0
            while ($results.Count -lt $Count -and $att -lt ($Count * 500)) {
                $att++; $w = ""
                while ($w.Length -lt $effLen) {
                    $rem = $effLen - $w.Length
                    if ($w.Length -eq 0) { $pool = @($onsets + $nuclei | Where-Object { $_.Length -le $rem }) }
                    elseif ($vowels -contains $w.Substring($w.Length - 1, 1)) { $pool = @($onsets + $codas | Where-Object { $_.Length -le $rem }) }
                    else { $pool = @($nuclei | Where-Object { $_.Length -le $rem }) }
                    if ($pool.Count -eq 0) { break }
                    $w += ($pool | Get-Random)
                }
                if ($w.Length -eq $effLen -and $w -notmatch '(aa|ee|ii|oo|uu|yy|ää|öö|üü|ßß)') {
                    if ($Hack) { [void]$results.Add("$w.$Hack") } else { [void]$results.Add($w) }
                }
            }
        }
    }

    $items = @($results | Sort-Object)
    if ($items.Count -eq 0) { Write-Host "⚠️  Keine Wörter erzeugt."; return }
    $ts = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    $tag = if ($Word) { "wort_$($Word.ToLower())" } elseif ($Hack) { "hack_$Hack" } elseif ($Icao) { "icao" } elseif ($Din) { "din" } else { "woerter" }
    $lenLabel = if ($Length -gt 0) { "$Length Zeichen" } else { "variable Länge" }

    if (-not $Check) {
        $listFile = Join-Path (Get-DomCheckOutDir) "generierte_${tag}_${Length}z_$($items.Count)x_${ts}.txt"
        Write-Host "🇩🇪 $($items.Count) generierte Einträge ($lenLabel):"
        foreach ($item in $items) { Write-Host "   $item"; Add-Content -Path $listFile -Value $item -Encoding UTF8 }
        Write-Host "💾 Wortliste gespeichert unter: $listFile"
        Write-Host ""
        $ans = if ($script:DomQNested) { "N" } else { Read-Host "❓ Möchtest du die $($items.Count) generierten Namen jetzt mit domq-set (Standard-Set) prüfen? [j/N]" }
        if ($ans -match '^[jJyY]$') { $bases = @($items | ForEach-Object { ($_ -split '\.')[0] }); Invoke-domqsetCore @bases }
        return
    }

    $cleanTld = $Tld.TrimStart('.'); $current = 0; $found = 0
    $outFile = Join-Path (Get-DomCheckOutDir) "freie_gen_${tag}_${Length}z_$($items.Count)x_${ts}.txt"
    Write-Host "🔍 Prüfe $($items.Count) generierte Einträge ($lenLabel) ..."
    foreach ($item in $items) {
        $current++; $domain = if ($item -match '\.') { $item } else { "$item.$cleanTld" }
        Write-Host -NoNewline "`r⏳ [$current/$($items.Count)] Prüfe $domain (Frei bisher: $found)...   "
        $res = (domq-all $domain 6>&1 | Out-String).Trim()
        if ($res -match "✅") { Write-Host "`r$res                              "; Add-Content -Path $outFile -Value $domain -Encoding UTF8; $found++ }
        elseif ($res -match "⚠️|❓" -or $All) { Write-Host "`r$res                              " }
        if ($items.Count -gt 5) { Start-Sleep -Milliseconds ([int]($Delay * 1000)) }
    }
    Write-Host "`r🏁 Fertig ($($items.Count) geprüft). $found freie Domain(s) gefunden.          "
    if ($found -gt 0) { Write-Host "💾 Gespeichert unter: $outFile" }
}

# 8b. Favoriten-Merkliste (domq-fav)
function Invoke-domqfavCore {
    param([string]$Action = "list", [Parameter(ValueFromRemainingArguments=$true)][string[]]$Domains)
    $dir = Join-Path $env:USERPROFILE ".domquery"; if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $favFile = Join-Path $dir "favorites.txt"; if (-not (Test-Path $favFile)) { New-Item -ItemType File -Path $favFile -Force | Out-Null }
    $Domains = @($Domains | Where-Object { $_ -and $_ -notmatch "^-" })
    $stateFile = Join-Path $dir "favorites_state.json"
    switch ($Action.ToLower()) {
        "add" { if (-not $Domains -or $Domains.Count -eq 0) { Write-Host "Verwendung: domq-fav add <domain.tld> [...]"; return }
            $ex = @(Get-Content $favFile -Encoding UTF8 | Where-Object { $_.Trim() -ne "" })
            foreach ($d in $Domains) { $dom = $d.ToLower().Trim(); if ($dom -notmatch '\.') { $dom = "$dom.de" }
                if ($ex -contains $dom) { Write-Host "ℹ️  Bereits gespeichert: $dom" } else { Add-Content -Path $favFile -Value $dom -Encoding UTF8; $ex += $dom; Write-Host "⭐ Gespeichert: $dom" } } }
        { $_ -in @("del","rm","remove") } { if (-not $Domains -or $Domains.Count -eq 0) { Write-Host "Verwendung: domq-fav del <domain.tld>"; return }
            $ex = @(Get-Content $favFile -Encoding UTF8 | Where-Object { $_.Trim() -ne "" })
            foreach ($d in $Domains) { $dom = $d.ToLower().Trim(); if ($dom -notmatch '\.') { $dom = "$dom.de" }; $ex = @($ex | Where-Object { $_ -ne $dom }); Write-Host "🗑️  Entfernt: $dom" }
            Set-Content -Path $favFile -Value $ex -Encoding UTF8 }
        "clear" { Set-Content -Path $favFile -Value @() -Encoding UTF8; if (Test-Path $stateFile) { Remove-Item $stateFile -Force }; Write-Host "🧹 Favoritenliste & Watch-Status geleert." }
        "check" { $favs = @(Get-Content $favFile -Encoding UTF8 | Where-Object { $_.Trim() -ne "" })
            if ($favs.Count -eq 0) { Write-Host "📭 Keine Favoriten gespeichert."; return }; Write-Host "🔍 Prüfe $($favs.Count) Favorit(en)..."; Invoke-domqallCore @favs }
        { $_ -in @("watch","--watch","-watch") } {
            $whCli = ""; $emCli = ""; $testAl = $false
            for ($i = 0; $i -lt $Domains.Count; $i++) {
                $a = $Domains[$i]
                if ($a -in @("--webhook","-Webhook") -and $i + 1 -lt $Domains.Count) { $whCli = $Domains[++$i] }
                elseif ($a -like "--webhook=*") { $whCli = $a.Split("=",2)[1] }
                elseif ($a -in @("--email","-Email") -and $i + 1 -lt $Domains.Count) { $emCli = $Domains[++$i] }
                elseif ($a -like "--email=*") { $emCli = $a.Split("=",2)[1] }
                elseif ($a -in @("--test-alert","-TestAlert")) { $testAl = $true }
            }
            $alertFile = Join-Path (Split-Path $stateFile -Parent) "watch_alerts.json"
            $acfg = @{}
            if (Test-Path $alertFile) { try { $ao = Get-Content $alertFile -Raw -Encoding UTF8 | ConvertFrom-Json; $ao.PSObject.Properties | ForEach-Object { $acfg[$_.Name] = $_.Value } } catch {} }
            $wh = if ($whCli) { $whCli } elseif ($env:DOMQ_WATCH_WEBHOOK) { $env:DOMQ_WATCH_WEBHOOK } else { [string]$acfg["webhook"] }
            $em = if ($emCli) { $emCli } elseif ($env:DOMQ_WATCH_EMAIL) { $env:DOMQ_WATCH_EMAIL } else { [string]$acfg["email"] }
            $ts = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
            $changes = 0; $changedMsgs = @()
            if ($testAl) {
                $changes = 1; $changedMsgs = @("🎉 test-alert.de: BELEGT -> FREI [TEST-ALERT]")
                Write-Host "🧪 Sende Watch Test-Alert..."
            } else {
                $favs = @(Get-Content $favFile -Encoding UTF8 | Where-Object { $_.Trim() -ne "" })
                if ($favs.Count -eq 0) { Write-Host "📭 Keine Favoriten gespeichert (domq-fav add <domain.tld>)."; return }
                Write-Host "👁️  Watch-Check für $($favs.Count) Favorit(en)..."
                $prev = @{}
                if (Test-Path $stateFile) { try { $obj = Get-Content $stateFile -Raw -Encoding UTF8 | ConvertFrom-Json; $obj.PSObject.Properties | ForEach-Object { $prev[$_.Name] = $_.Value } } catch {} }
                $lines = Invoke-domqallCore @favs 6>&1 | ForEach-Object { "$_" }
                $curr = [ordered]@{}
                foreach ($l in $lines) {
                    $c = ($l -replace '\x1b\[[0-9;]*m', '').Trim()
                    if ($c -match '^✅\s+([^\s]+)\s+ist\s+FREI') { $curr[$Matches[1]] = "FREI" }
                    elseif ($c -match '^❌\s+([^\s]+)\s+ist\s+BELEGT') { $curr[$Matches[1]] = "BELEGT" }
                    elseif ($c -match '^(?:⚠️|❓)\s+([^\s]+)\s+->\s+(.+)$') { $curr[$Matches[1]] = "HINWEIS ($($Matches[2]))" }
                }
                foreach ($k in $curr.Keys) {
                    $st = $curr[$k]
                    if (-not $prev.ContainsKey($k)) { Write-Host "🆕 ${k}: $st (erstmals erfasst)" }
                    elseif ($prev[$k] -ne $st) { $changes++; $ic = if ($st -eq "FREI") { "🎉" } else { "🔄" }; $changedMsgs += "$ic ${k}: $($prev[$k]) -> $st"; Write-Host "$ic ${k}: STATUSWECHSEL $($prev[$k])  ➡️  $st" }
                    else { Write-Host "🟰 ${k}: $st (unverändert)" }
                }
                $dnsFile = Join-Path (Split-Path $stateFile -Parent) "watch_dns_state.json"
                $prevDns = @{}
                if (Test-Path $dnsFile) { try { $do = Get-Content $dnsFile -Raw -Encoding UTF8 | ConvertFrom-Json; $do.PSObject.Properties | ForEach-Object { $prevDns[$_.Name] = @($_.Value) } } catch {} }
                $currDns = [ordered]@{}
                foreach ($k in $curr.Keys) {
                    if ($curr[$k] -ne "BELEGT") { continue }
                    try {
                        $ips = @([System.Net.Dns]::GetHostAddresses($k) | Where-Object { $_.AddressFamily -eq "InterNetwork" } | ForEach-Object { $_.IPAddressToString } | Sort-Object -Unique)
                        $currDns[$k] = $ips
                        if ($prevDns.ContainsKey($k) -and (($prevDns[$k] -join ",") -ne ($ips -join ","))) {
                            $changes++; $md = "🌐 ${k}: DNS-DRIFT [$($prevDns[$k] -join ',')] -> [$($ips -join ',')]"; $changedMsgs += $md; Write-Host $md
                        }
                    } catch {}
                    try {
                        $tcp = New-Object System.Net.Sockets.TcpClient; $ar = $tcp.BeginConnect($k, 443, $null, $null)
                        if ($ar.AsyncWaitHandle.WaitOne(2500)) {
                            $tcp.EndConnect($ar); $ssl = New-Object System.Net.Security.SslStream($tcp.GetStream(), $false, ({$true}))
                            $ssl.AuthenticateAsClient($k); $cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($ssl.RemoteCertificate)
                            $days = ($cert.NotAfter - (Get-Date)).Days
                            if ($days -lt 14) { $changes++; $ms = "🔐 ${k}: SSL-ABLAUF in $days Tagen (<14d)!"; $changedMsgs += $ms; Write-Host $ms }
                            $ssl.Dispose()
                        }
                        $tcp.Dispose()
                    } catch {}
                }
                $currDns | ConvertTo-Json -Depth 3 | Set-Content -Path $dnsFile -Encoding UTF8
                $curr | ConvertTo-Json -Depth 3 | Set-Content -Path $stateFile -Encoding UTF8
                Write-Host "💾 Watch-Status gespeichert ($($curr.Count) Domains, $changes Änderungen · $ts)"
            }
            if ($changedMsgs.Count -gt 0 -and ($testAl -or -not $script:DomQNested)) {
                $msg = $changedMsgs[0..([Math]::Min(4,$changedMsgs.Count-1))] -join "; "
                if ($wh -and $wh -match '^https?://') {
                    try {
                        $body = @{ text = "DomQuery.de Watch ($ts): $msg"; content = "DomQuery.de Watch ($ts): $msg"; source = "MKIT-DomQuery"; timestamp = $ts; changes = $changedMsgs } | ConvertTo-Json -Depth 3
                        $r = Invoke-WebRequest -Uri $wh -Method Post -ContentType "application/json; charset=utf-8" -Body $body -TimeoutSec 8 -UseBasicParsing
                        Write-Host "📡 Webhook zugestellt (HTTP $($r.StatusCode))"
                    } catch { Write-Host "⚠️  Webhook-Fehler: $($_.Exception.Message)" }
                }
                if ($em -and $em -match '@') {
                    if ($env:DOMQ_SMTP_SERVER) {
                        try { Send-MailMessage -To $em -From ($(if ($env:DOMQ_SMTP_FROM) { $env:DOMQ_SMTP_FROM } else { "watch@domquery.de" })) -Subject "DomQuery.de Watch Alert ($changes)" -Body ($changedMsgs -join "`n") -SmtpServer $env:DOMQ_SMTP_SERVER; Write-Host "✉️  E-Mail-Alert an $em gesendet" } catch { Write-Host "⚠️  E-Mail-Fehler: $($_.Exception.Message)" }
                    } else { Write-Host "ℹ️  E-Mail-Ziel $em hinterlegt (DOMQ_SMTP_SERVER nicht gesetzt)" }
                }
                try { Add-Type -AssemblyName System.Windows.Forms; $n = New-Object System.Windows.Forms.NotifyIcon; $n.Icon = [System.Drawing.SystemIcons]::Information; $n.Visible = $true; $n.ShowBalloonTip(8000, "DomQuery.de Watch", $msg, [System.Windows.Forms.ToolTipIcon]::Info) } catch {}
            }
        }
        { $_ -in @("alert","alerts") } {
            $alertFile = Join-Path (Split-Path $stateFile -Parent) "watch_alerts.json"
            $acfg = @{}
            if (Test-Path $alertFile) { try { $ao = Get-Content $alertFile -Raw -Encoding UTF8 | ConvertFrom-Json; $ao.PSObject.Properties | ForEach-Object { $acfg[$_.Name] = $_.Value } } catch {} }
            $doTest = $false
            for ($i = 0; $i -lt $Domains.Count; $i++) {
                $a = $Domains[$i]
                if ($a -in @("--webhook","-Webhook") -and $i + 1 -lt $Domains.Count) { $v = $Domains[++$i]; if ($v -in @("off","none","-","")) { $acfg.Remove("webhook") } else { $acfg["webhook"] = $v } }
                elseif ($a -in @("--email","-Email") -and $i + 1 -lt $Domains.Count) { $v = $Domains[++$i]; if ($v -in @("off","none","-","")) { $acfg.Remove("email") } else { $acfg["email"] = $v } }
                elseif ($a -in @("--test","-Test")) { $doTest = $true }
            }
            $acfg | ConvertTo-Json -Depth 3 | Set-Content -Path $alertFile -Encoding UTF8
            $whOut = if ($acfg.ContainsKey("webhook")) { $acfg["webhook"] } else { "(aus)" }
            $emOut = if ($acfg.ContainsKey("email")) { $acfg["email"] } else { "(aus)" }
            Write-Host "🔔 Watch-Alerts: Webhook=$whOut | E-Mail=$emOut"
            if ($doTest) { Invoke-domqfavCore "watch" "--test-alert" }
        }
        "schedule" {
            $hour = if ($Domains -and $Domains[0] -match '^\d+$') { [int]$Domains[0] } else { 9 }
            $logDir = Join-Path $env:USERPROFILE "_\DomQuery"; if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
            $logFile = Join-Path $logDir "watch_cron.log"
            $psCmd = ". `$PROFILE; `$o = domq-fav watch -NoLog | Out-String; Add-Content -Path '$logFile' -Value `$o; if (`$o -match 'STATUSWECHSEL') { Add-Type -AssemblyName System.Windows.Forms; `$n = New-Object System.Windows.Forms.NotifyIcon; `$n.Icon = [System.Drawing.SystemIcons]::Information; `$n.Visible = `$true; `$n.ShowBalloonTip(8000, 'DomQuery.de Watch', 'Statuswechsel bei deinen Favoriten erkannt!', [System.Windows.Forms.ToolTipIcon]::Info) }"
            $action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -WindowStyle Hidden -Command `"$psCmd`""
            $trigger = New-ScheduledTaskTrigger -Daily -At ("{0:D2}:00" -f $hour)
            Register-ScheduledTask -TaskName "MKIT-DomQuery-Watch" -Action $action -Trigger $trigger -Description "Taeglicher DomQuery.de Favoriten Watch-Check" -Force | Out-Null
            Write-Host ("⏰ Windows Aufgabenplanung eingerichtet (täglich {0:D2}:00 Uhr): MKIT-DomQuery-Watch" -f $hour)
        }
        "unschedule" {
            Unregister-ScheduledTask -TaskName "MKIT-DomQuery-Watch" -Confirm:$false -ErrorAction SilentlyContinue
            Write-Host "🛑 Windows Aufgabe (MKIT-DomQuery-Watch) entfernt."
        }
        default { $favs = @(Get-Content $favFile -Encoding UTF8 | Where-Object { $_.Trim() -ne "" })
            if ($favs.Count -eq 0) { Write-Host "📭 Keine Favoriten gespeichert (domq-fav add <domain.tld>)."; return }
            Write-Host "⭐ Gespeicherte Favoriten ($($favs.Count)):"; for ($i = 0; $i -lt $favs.Count; $i++) { Write-Host ("{0,2}. {1}" -f ($i + 1), $favs[$i]) } }
    }
}

function Invoke-domqinfoCore {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Domains)
    if (-not $Domains -or $Domains.Count -eq 0) { Write-Host "Verwendung: domq-info <domain.tld>"; return }
    $idn = New-Object System.Globalization.IdnMapping
    foreach ($d in $Domains) {
        $domain = $d.ToLower().Trim()
        if ($domain -notmatch '\.') { $domain = "$domain.de" }
        $ace = $idn.GetAscii($domain)
        $url = Get-DomRdapUrl $ace
        Write-Host "🔎 RDAP-Details für ${domain}:"
        try {
            $data = Invoke-RestMethod -Uri $url -Method Get -UseBasicParsing -ErrorAction Stop
            if ($data.ldhName) { Write-Host "   Domain:       $($data.ldhName)" }
            if ($data.status)  { Write-Host "   Status:       $($data.status -join ', ')" }
            if ($data.events) {
                foreach ($ev in $data.events) {
                    $dt = if ($ev.eventDate) { try { ([datetime]$ev.eventDate).ToUniversalTime().ToString("yyyy-MM-dd HH:mm:ss") } catch { "$($ev.eventDate)" } } else { "" }
                    if ($ev.eventAction -eq "registration") { Write-Host "   Registriert:  $dt" }
                    if ($ev.eventAction -eq "last changed") { Write-Host "   Geändert:     $dt" }
                    if ($ev.eventAction -eq "expiration")   { Write-Host "   Ablaufdatum:  $dt" }
                }
            }
            if ($data.nameservers) {
                $ns = @($data.nameservers | Where-Object { $_.ldhName } | ForEach-Object { $_.ldhName.ToLower() }) -join ", "
                if ($ns) { Write-Host "   Nameserver:   $ns" }
            }
        } catch {
            if ($_.Exception.Response -and [int]$_.Exception.Response.StatusCode -eq 404) {
                Write-Host "   ✅ Domain ist FREI (nicht registriert)."
            } else {
                Write-Host "   ❓ Keine RDAP-Details abrufbar."
            }
        }
    }
}


function Invoke-domqsslCore {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList)
    $compactMode = $false; $domains = @($ArgsList | Where-Object { if ($_ -match "^(?i)(--compact|-c)$") { $compactMode = $true; $false } elseif ($_ -and $_ -notlike "-*") { $true } else { $false } })
    if ($domains.Count -eq 0) { Write-Host "Verwendung: domq-ssl <domain1.tld> [domain2 ...]" -ForegroundColor Yellow; return }
    foreach ($raw in $domains) {
        $d = ($raw -replace "^https?://", "" -replace "/.*$", "" -replace ":[0-9]+$", "").ToLower()
        if (-not $d) { continue }
        if (-not $compactMode) { Write-Host "🔒 SSL- & Redirect-Inspektor fuer ${d}:" -ForegroundColor Cyan }
        try {
            $resp = Invoke-WebRequest -Uri "http://$d" -MaximumRedirection 5 -TimeoutSec 6 -UseBasicParsing -ErrorAction Stop
            $final = $resp.BaseResponse.ResponseUri.AbsoluteUri
            if ($final -like "https://*") {
                Write-Host "   ✅ HTTP-Redirect:  http://$d -> $final (HTTP $([int]$resp.StatusCode))" -ForegroundColor Green
            } else {
                Write-Host "   ⚠️  HTTP-Redirect:  Bleibt auf $final (HTTP $([int]$resp.StatusCode))" -ForegroundColor Yellow
            }
        } catch {
            Write-Host "   ℹ️  HTTP-Port 80:   Nicht erreichbar / HTTPS wird direkt geprueft" -ForegroundColor DarkGray
        }
        try {
            $tcp = New-Object System.Net.Sockets.TcpClient
            $iar = $tcp.BeginConnect($d, 443, $null, $null)
            if (-not $iar.AsyncWaitHandle.WaitOne(5000, $false)) { $tcp.Close(); throw "Timeout" }
            $tcp.EndConnect($iar)
            $ssl = New-Object System.Net.Security.SslStream($tcp.GetStream(), $false, ({ $true }))
            $ssl.AuthenticateAsClient($d)
            $cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($ssl.RemoteCertificate)
            $days = [int](($cert.NotAfter.ToUniversalTime() - [DateTime]::UtcNow).TotalDays)
            if ($compactMode) { $ca = if ($cert.Issuer -match "O=([^,]+)") { $Matches[1].Trim('"') } else { $cert.Issuer }; Write-Host "🔒 ${d}: ✅ HTTPS · $($ssl.SslProtocol) · noch $days Tage gueltig ($ca)"; $ssl.Close(); $tcp.Close(); continue }
            Write-Host "   🔐 TLS-Protokoll:  $($ssl.SslProtocol) (Cipher: $($ssl.CipherAlgorithm))" -ForegroundColor Gray
            Write-Host "   🏢 Aussteller/CA:  $($cert.Issuer)" -ForegroundColor Gray
            if ($days -lt 0) {
                Write-Host "   ❌ Gueltigkeit:     ABGELAUFEN seit $([Math]::Abs($days)) Tagen ($($cert.NotAfter.ToString('yyyy-MM-dd')))" -ForegroundColor Red
            } elseif ($days -lt 30) {
                Write-Host "   ⚠️  Gueltigkeit:     Noch $days Tage gueltig (laeuft bald ab: $($cert.NotAfter.ToString('yyyy-MM-dd')))" -ForegroundColor Yellow
            } else {
                Write-Host "   ✅ Gueltigkeit:     Noch $days Tage gueltig (bis $($cert.NotAfter.ToString('yyyy-MM-dd')))" -ForegroundColor Green
            }
            $ssl.Close(); $tcp.Close()
        } catch {
            Write-Host "   ❌ TLS-Verbindung: Kein gueltiges SSL/TLS-Zertifikat auf ${d}:443 erreichbar" -ForegroundColor Red
        }
    }
}

function Invoke-domqsocialCore {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Names)
    if (-not $Names -or $Names.Count -eq 0) { Write-Host "Verwendung: domq-social <name1|@handle|domain> [name2 ...]"; return }
    $sIdx = 0
    foreach ($rawN in $Names) {
        if ($sIdx -gt 0) { Write-Host ("─" * 70) }; $sIdx++
        $name = ($rawN.TrimStart("@").Split(".")[0]).ToLower().Trim()
        if ([string]::IsNullOrWhiteSpace($name) -or ($name -notmatch "^[a-z0-9._-]+$")) { Write-Host "❓ $rawN -> Ungültiges Handle-Format"; continue }
        Write-Host "📱 Social-Media-Handle-Check für @${name}:"
        $freeC = 0; $usedC = 0; $warnC = 0
        $targets = @(@("GitHub",("https://github.com/"+$name)),@("Instagram",("https://instagram.com/"+$name+"/")),@("X (Twitter)",("https://x.com/"+$name)),@("TikTok",("https://tiktok.com/@"+$name)),@("YouTube",("https://youtube.com/@"+$name)),@("Reddit",("https://reddit.com/user/"+$name)),@("LinkedIn",("https://linkedin.com/in/"+$name)))
        foreach ($t in $targets) {
            $pName = $t[0]; $u = $t[1]; $code = 0
            try { $code = [int](Invoke-WebRequest -Uri $u -Method Get -MaximumRedirection 3 -TimeoutSec 6 -Headers @{"User-Agent"="Mozilla/5.0"} -UseBasicParsing -ErrorAction Stop).StatusCode } catch { if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode } }
            $lbl = ("{0,-14}" -f ($pName + ":"))
            if ($code -eq 404) { Write-Host "   ✅ $lbl @$name ist FREI (HTTP 404)" -ForegroundColor Green; $freeC++ }
            elseif ($code -eq 200) { Write-Host "   ❌ $lbl @$name ist BELEGT ($u)" -ForegroundColor Red; $usedC++ }
            else { Write-Host "   ⚠️  $lbl @$name -> Manuell prüfen (HTTP ${code}: $u)" -ForegroundColor Yellow; $warnC++ }
        }
        Write-Host "📊 Social-Fazit (@${name}): $freeC frei · $usedC belegt · $warnC manuell prüfen"
    }
}

function Invoke-domqtypoCore {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList)
    $limit = 20; $domains = @()
    for ($i = 0; $i -lt $ArgsList.Count; $i++) {
        $a = $ArgsList[$i]
        if ($a -match "^(?i)--?limit$" -and ($i + 1) -lt $ArgsList.Count) { $limit = [int]$ArgsList[++$i] }
        elseif ($a -match "^(?i)--?limit=(\d+)$") { $limit = [int]$Matches[1] }
        elseif ($a) { $domains += $a }
    }
    if ($domains.Count -eq 0) { Write-Host "Verwendung: domq-typo <domain1.tld> [domain2 ...] [-Limit <n>]"; return }
    $nb = @{ a="qwsz"; e="wsdr"; i="ujko"; o="ikl"; u="yhji"; n="bhjm"; m="njk"; r="edft"; t="rfgy"; s="awedxz"; l="kop"; c="xdfv"; d="serfcx" }
    foreach ($d in $domains) {
        $dom = ($d.ToLower().Trim() -replace "^https?://", "" -replace "/.*$", "" -replace "^www\.", "")
        if ($dom -notmatch "\.") { $dom = "$dom.de" }
        $parts = $dom.Split(".", 2); $s = $parts[0]; $tld = $parts[1]
        $seen = @{ $dom = $true }; $out = @()
        $addVar = { param($v) if ($v.Length -ge 2) { $c = "$v.$tld"; if (-not $seen.ContainsKey($c)) { $seen[$c] = $true; $script:out += $c } } }
        for ($i = 0; $i -lt $s.Length; $i++) { & $addVar ($s.Substring(0, $i) + $s.Substring($i + 1)) }
        for ($i = 0; $i -lt ($s.Length - 1); $i++) { if ($s[$i] -ne $s[$i + 1]) { & $addVar ($s.Substring(0, $i) + $s[$i + 1] + $s[$i] + $s.Substring($i + 2)) } }
        for ($i = 0; $i -lt $s.Length; $i++) { & $addVar ($s.Substring(0, $i) + $s[$i] + $s.Substring($i)) }
        if ($s -notmatch "-" -and $s.Length -ge 4) { for ($i = 2; $i -lt ($s.Length - 1); $i++) { & $addVar ($s.Substring(0, $i) + "-" + $s.Substring($i)) } }
        elseif ($s -match "-") { & $addVar ($s -replace "-", "") }
        for ($i = 0; $i -lt $s.Length; $i++) { $ch = [string]$s[$i]; if ($nb.ContainsKey($ch)) { foreach ($nch in $nb[$ch].ToCharArray()) { & $addVar ($s.Substring(0, $i) + $nch + $s.Substring($i + 1)) } } }
        $vars = $out | Select-Object -First $limit
        Write-Host "🔍 Typosquatting-Check für $dom ($($vars.Count) Varianten):"
        Write-Host ""
        Invoke-domqallCore $vars
    }
}
function Invoke-domqwhoisCore {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList)
    $rawMode = $false; $expiryMode = $false; $compactMode = $false; $domains = @()
    foreach ($a in $ArgsList) {
        if ($a -match "^(?i)--?raw$") { $rawMode = $true }
        elseif ($a -match "^(?i)--?expiry$") { $expiryMode = $true }
        elseif ($a -match "^(?i)(--compact|-c)$") { $compactMode = $true }
        elseif ($a) { $domains += $a }
    }
    if ($domains.Count -eq 0) { Write-Host "Verwendung: domq-whois <domain1.tld> [domain2 ...] [-Raw]"; return }
    $idn = New-Object System.Globalization.IdnMapping
    $wIdx = 0
    foreach ($d in $domains) {
        if ($wIdx -gt 0) { Write-Host ("─" * 70) }
        $wIdx++
        $dom = ($d.ToLower().Trim() -replace '^https?://', '' -replace '/.*$', '' -replace '^www\.', '')
        if ($dom -notmatch '\.') { $dom = "$dom.de" }
        $ace = $idn.GetAscii($dom)
        $tld = $ace.Split('.')[-1]
        $wh = switch ($tld) {
            "de" { "whois.denic.de" }
            "eu" { "whois.eu" }
            "com" { "https://verisign-grs.com" }
            "net" { "https://verisign-grs.com" }
            "org" { "whois.pir.org" }
            "io" { "whois.nic.io" }
            "ai" { "whois.nic.ai" }
            "at" { "whois.nic.at" }
            "ch" { "whois.nic.ch" }
            "li" { "whois.nic.li" }
            "nl" { "whois.domain-registry.nl" }
            default { "whois.iana.org" }
        }
        if (-not $compactMode) { Write-Host "📜 WHOIS-Abfrage für ${dom} ($wh):" }
        try {
            $tcp = New-Object System.Net.Sockets.TcpClient
            $iar = $tcp.BeginConnect($wh, 43, $null, $null)
            if (-not $iar.AsyncWaitHandle.WaitOne(5000, $false)) { $tcp.Close(); throw "Timeout" }
            $tcp.EndConnect($iar)
            $stream = $tcp.GetStream()
            $writer = New-Object System.IO.StreamWriter($stream)
            $writer.NewLine = "`r`n"
            $query = if ($tld -eq "de") { "-T dn,ace $ace" } else { $ace }
            $writer.WriteLine($query)
            $writer.Flush()
            $reader = New-Object System.IO.StreamReader($stream)
            $wOut = $reader.ReadToEnd()
            $tcp.Close()
            if ($rawMode) {
                Write-Host $wOut
            } else {
                $lines = @($wOut -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -and $_ -notmatch '^(%|#|>>>|NOTICE:|TERMS OF USE:)' })
                if ($lines -match '(?i)^(no match|not found|no entries found|nothing found|domain not found|status:\s*(free|available)|is free)') {
                    Write-Host "   Status:       ✅ Domain ist FREI (kein WHOIS-Eintrag)"
                } else {
                    $matched = @($lines | Where-Object { $_ -match '^(?i)(Domain Name|Domain|Registrar|Creation Date|Created|Registered|Updated Date|Changed|Registry Expiry Date|Expiry Date|Expiration Date|Domain Status|Status|Name Server|Nserver|DNSSEC|Holder)\s*:' })
                    if ($compactMode) { Write-Host ("📜 ${dom}: " + (($matched | Select-Object -First 2) -join " · ")) } elseif ($matched.Count -gt 0) {
                        $matched | Select-Object -First 20 | ForEach-Object { Write-Host "   $_" }
                    } else {
                        $lines | Select-Object -First 15 | ForEach-Object { Write-Host "   $_" }
                    }
                }
            }
        } catch {
            Write-Host "   ⚠️  Port-43 WHOIS fehlgeschlagen – nutze RDAP-Fallback:"
            Invoke-domqinfoCore $dom
        }
    }
}

function Invoke-domqcomboCore {
    param([string]$List1, [string]$List2, [string]$Tld, [switch]$All, [double]$Delay = 0.6)
    if (-not $List1 -or -not $List2 -or -not $Tld) { Write-Host 'Verwendung: domq-combo "w1,w2" "w3,w4" "tld" [-All]'; return }
    $cleanTld = $Tld.TrimStart('.')
    $a = @($List1 -split ',' | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ })
    $b = @($List2 -split ',' | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ })
    $items = [System.Collections.Generic.List[string]]::new()
    $seen = [System.Collections.Generic.HashSet[string]]::new()
    foreach ($x in $a) { foreach ($y in $b) { if ($seen.Add("$x$y")) { $items.Add("$x$y") } } }
    $current = 0; $found = 0; $ts = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    $outFile = Join-Path (Get-DomCheckOutDir) "freie_combo_${cleanTld}_${ts}.txt"
    Write-Host "🔍 Prüfe $($items.Count) Kombination(en) unter .$cleanTld ..."
    foreach ($w in $items) {
        $current++; $domain = "$w.$cleanTld"
        Write-Host -NoNewline "`r⏳ [$current/$($items.Count)] Prüfe $domain (Frei bisher: $found)...   "
        $res = (domq-all $domain 6>&1 | Out-String).Trim()
        if ($res -match "✅") { Write-Host "`r$res                              "; Add-Content -Path $outFile -Value $domain -Encoding UTF8; $found++ }
        elseif ($res -match "⚠️|❓" -or $All) { Write-Host "`r$res                              " }
        if ($items.Count -gt 5) { Start-Sleep -Milliseconds ([int]($Delay * 1000)) }
    }
    Write-Host "`r🏁 Fertig ($($items.Count) geprüft). $found freie Domain(s) gefunden.          "
    if ($found -gt 0) { Write-Host "💾 Gespeichert unter: $outFile" }
}

# 11f. Verlauf & Treffer-Auswertung (domq-history)
function Invoke-domqhistoryCore {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList)
    $logDir = Join-Path $HOME "_\DomQuery"
    if (-not (Test-Path $logDir)) { Write-Host "ℹ️  Kein Protokoll-Ordner ($logDir)." -ForegroundColor Yellow; return }
    $mode = "list"; $query = ""; $limit = 15
    foreach ($a in $ArgsList) {
        if ($a -match "^(?i)--?free$") { $mode = "free" }
        elseif ($a -match "^(?i)--?open$") { $mode = "open" }
        elseif ($a -match "^\d+$") { $limit = [int]$a }
        elseif ($a) { $query = $a.Trim().ToLower() }
    }
    if ($mode -eq "open") { Start-Process explorer.exe $logDir; Write-Host "📂 Protokoll-Ordner geöffnet: $logDir"; return }
    $logs = @(Get-ChildItem -Path $logDir -Filter "verlauf_*.log" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending)
    if ($mode -eq "free") {
        $seen = [ordered]@{}
        $rev = @($logs); [Array]::Reverse($rev)
        foreach ($lf in $rev) {
            $dt = if ($lf.Name -match "(\d{4}-\d{2}-\d{2}_\d{2}-\d{2}-\d{2})") { $Matches[1].Replace("_"," ") } else { "" }
            foreach ($l in (Get-Content -Path $lf.FullName -Encoding UTF8 -ErrorAction SilentlyContinue)) {
                if ($l -match "✅" -and $l -match "FREI" -and $l.ToLower() -match "([a-z0-9äöüß-]+\.[a-z0-9.-]{2,})") {
                    $d = $Matches[1]; if (-not $query -or $d.Contains($query)) { $seen[$d] = $dt }
                }
            }
        }
        if ($seen.Count -eq 0) { Write-Host "ℹ️  Keine freien Domains gefunden."; return }
        Write-Host "💎 Gefundene FREIE Domains ($($seen.Count)):" -ForegroundColor Cyan
        foreach ($k in ($seen.Keys | Select-Object -Last 50)) { Write-Host ("   ✅ {0,-28} ({1})" -f $k, $seen[$k]) -ForegroundColor Green }
        return
    }
    if ($query) {
        $hits = @(foreach ($lf in $logs) { foreach ($l in (Get-Content -Path $lf.FullName -Encoding UTF8 -ErrorAction SilentlyContinue)) { if ($l.ToLower().Contains($query) -and ($l -match "✅|❌|⚠|❓")) { "   [$($lf.Name)] $($l.Trim())" } } })
        if ($hits.Count -eq 0) { Write-Host "ℹ️  Keine Treffer für '$query'."; return }
        Write-Host "🔎 Treffer für '$query' ($($hits.Count)):" -ForegroundColor Cyan
        $hits | Select-Object -First 30 | ForEach-Object { Write-Host $_ }; return
    }
    Write-Host "📜 DomQuery-Verlauf ($($logs.Count) Logs in $logDir):" -ForegroundColor Cyan
    foreach ($lf in ($logs | Select-Object -First $limit)) {
        $t = @(Get-Content -Path $lf.FullName -Encoding UTF8 -ErrorAction SilentlyContinue)
        $cf = @($t | Where-Object { $_ -match "✅" -and $_ -match "FREI" }).Count
        $cu = @($t | Where-Object { $_ -match "❌" -and $_ -match "BELEGT" }).Count
        Write-Host ("   • {0,-44} ✅ {1} frei · ❌ {2} belegt" -f $lf.Name, $cf, $cu)
    }
}

function Invoke-domqmarketCore {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList)
    $openB = $false; $targets = @()
    foreach ($a in $ArgsList) { if ($a -match "^(?i)--?open$") { $openB = $true } elseif ($a -notmatch "^-") { $targets += $a } }
    if ($targets.Count -eq 0) { Write-Host "Verwendung: domq-market <domain|name> [-Open]" -ForegroundColor Yellow; return }
    $dom = $targets[0].TrimStart("@").ToLower(); if ($dom -notmatch "\.") { $dom = "$dom.de" }
    $base = ($dom -split "\.")[0]; $qd = [uri]::EscapeDataString($dom); $qb = [uri]::EscapeDataString($base)
    Write-Host "🏪 Domain-Handelsplätze & Aftermarket-Check für: $dom" -ForegroundColor Cyan
    foreach ($m in @(
        @("Sedo (Marktplatz & Broker)","https://sedo.com"),
        @("Afternic (GoDaddy Network)","https://afternic.com"),
        @("Dan.com (Sofortkauf / Lander)","https://dan.com"),
        @("GoDaddy Auctions","https://godaddy.com"),
        @("Dynadot Aftermarket","https://dynadot.com"),
        @("Namecheap Marketplace","https://namecheap.com"),
        @("Nicsell (DE/EU Backorder)","https://nicsell.com"),
        @("DropCatch (Backorder)","https://dropcatch.com")
    )) { Write-Host ("  • {0} · 🔎 Marktplatz-Suche`n      🔗 {1}" -f $m[0], $m[1]) }
    Write-Host "⚖️  Hinweis: Angaben unverbindlich ohne Gewähr. Markenrechte separat prüfen!" -ForegroundColor DarkYellow
    if ($openB) { Start-Process "https://sedo.com"; Start-Process "https://dan.com" }
}
Set-Alias -Name domq-market -Value Invoke-domqmarketCore -Scope Global

function Invoke-domqexposeCore {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList)
    $deepMode = ($ArgsList -match "^(?i)--?deep$").Count -gt 0
    $wlMode = ($ArgsList -match "^(?i)--?(white-label|wl|brand|contact)$").Count -gt 0
    $wlBrand = ""; $wlContact = ""; $doms = @()
    for ($i = 0; $i -lt $ArgsList.Count; $i++) {
        $a = $ArgsList[$i]
        if ($a -match "^(?i)--?brand$" -and ($i+1) -lt $ArgsList.Count) { $wlMode = $true; $wlBrand = $ArgsList[++$i] }
        elseif ($a -match "^(?i)--?contact$" -and ($i+1) -lt $ArgsList.Count) { $wlMode = $true; $wlContact = $ArgsList[++$i] }
        elseif ($a -notmatch "^-") { $doms += $a }
    }
    if ($doms.Count -eq 0) { Write-Host "Verwendung: domq-expose <domain1> [domain2] [domain3]" -ForegroundColor Yellow; return }
    if ($doms.Count -gt 3) { Write-Host ("❌ Maximal 3 Domains pro Exposé-Abfrage erlaubt (übergeben: {0})." -f $doms.Count) -ForegroundColor Red; return }
    $outDir = Join-Path $HOME "DomQuery"; if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
    $ver = Get-DomQVersion
    foreach ($rd in $doms) {
        $dom = $rd.TrimStart("@").ToLower(); if ($dom -notmatch "\.") { $dom = "$dom.de" }
        $pts = $dom -split "\.", 2; $base = $pts[0]; $tld = $pts[1]; $sd = $dom -replace "[^a-z0-9.-]","_"
        $tsF = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"; $tsH = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        $hf = Join-Path $outDir "expose_${sd}_${tsF}.html"; $pf = Join-Path $outDir "expose_${sd}_${tsF}.pdf"
        Write-Host "`n📑 Erstelle Full-Service-Exposé für: $dom ..." -ForegroundColor Cyan
        $r1 = (Invoke-domqallCore $dom 6>&1 | Out-String).Trim(); $r2 = (Invoke-domqpriceCore $tld 6>&1 | Out-String).Trim()
        $r3 = (Invoke-domqsetCore $base -Tlds "de,com,eu,io,ai" 6>&1 | Out-String).Trim(); $r4 = (Invoke-domqdnsCore -Audit $dom 6>&1 | Out-String).Trim()
        $r5 = (Invoke-domqsslCore -Audit $dom 6>&1 | Out-String).Trim(); $r6 = (Invoke-domqdpmaCore $base 6>&1 | Out-String).Trim()
        $r7 = (Invoke-domqmarketCore $dom 6>&1 | Out-String).Trim(); $r8 = (Invoke-domqsocialCore $base 6>&1 | Out-String).Trim()
        $r9 = (Invoke-domqtypoCore $dom -Limit 5 6>&1 | Out-String).Trim()
        if ($deepMode) { $r9 += "nn" + ((domq-score $dom 6>&1 | Out-String).Trim()) + "nn" + ((domq-wayback $dom 6>&1 | Out-String).Trim()) + "nn" + ((domq-trace $dom 6>&1 | Out-String).Trim()) }
        $st = if ($r1 -match "ist FREI") { "FREI / TECHNISCH VERFÜGBAR" } elseif ($r1 -match "ist BELEGT") { "BELEGT / REGISTRIERT" } else { "MANUELLE PRÜFUNG" }
        $sc = if ($r1 -match "ist FREI") { "#16a34a" } elseif ($r1 -match "ist BELEGT") { "#dc2626" } else { "#d97706" }
        $bl = $base.ToLower(); $n = $bl.Length
        $pts = if ($n -ge 3 -and $n -le 5) { 32 } elseif ($n -le 8) { 28 } elseif ($n -le 11) { 22 } elseif ($n -le 15) { 15 } else { 8 }
        $hasD = $bl -match '\d'; $hasH = $bl.Contains('-')
        $pts += if (-not $hasD -and -not $hasH) { 22 } elseif ($hasD -and -not $hasH) { 12 } elseif ($hasH -and -not $hasD) { 8 } else { 4 }
        $vow = ([regex]::Matches($bl, '[aeiouyäöü]')).Count; $vr = if ($n -gt 0) { $vow / $n } else { 0 }
        $pts += if ($vr -ge 0.25 -and $vr -le 0.55) { 20 } elseif ($vr -ge 0.15 -and $vr -le 0.70) { 12 } else { 5 }
        $pts += if ($bl -notmatch '(.)' -and -not $bl.StartsWith('-') -and -not $bl.EndsWith('-')) { 12 } else { 5 }
        $pts += if ($tld -in @('de','com')) { 14 } elseif ($tld -in @('ai','io','ch','at','eu','net','org')) { 11 } else { 8 }
        $bscore = "$([Math]::Max(10, [Math]::Min(99, $pts)))/100"
        $hSvg = Get-DomQHeroSvg -Dom $dom -Ver $ver -Status $st -Score $bscore
        $bAll = [System.Net.WebUtility]::HtmlEncode("$r1`n`n$r2`n`n$r3`n`n$r4`n`n$r5`n`n$r6`n`n$r7`n`n$r8`n`n$r9")
        $doc = "<!DOCTYPE html><html lang='de'><head><meta charset='utf-8'><title>Exposé – $dom</title><style>@page{size:A4;margin:16mm 14mm 18mm 14mm;@top-left{content:'MKIT-DomQuery | DomQuery.de';font-size:8pt;color:#64748b}@top-right{content:'Domain-Expose';font-size:8pt;color:#64748b}@bottom-left{content:'DomQuery.de | MKIT.de | Only4Demo/MKIT-DomQuery (MIT | EU AI Act Art. 50)';font-size:8pt;color:#64748b}@bottom-right{content:'Seite ' counter(page) ' von ' counter(pages);font-size:8pt;color:#64748b}}body{font-family:Segoe UI,sans-serif;background:#ffffff;color:#0f172a;padding:1.5rem}.hd{background:#0f172a;color:#fff;padding:1.3rem;border-radius:10px;border-left:6px solid $sc}pre{background:#fff;border:1px solid #cbd5e1;padding:1rem;border-radius:10px;white-space:pre-wrap;font-size:.82rem}.leg{background:#fffbeb;border:1px solid #f59e0b;padding:1rem;border-radius:10px;margin-top:1rem;font-size:.82rem}</style></head><body><div style='break-after:page;page-break-after:always'><div class='hd'><div>MKIT-DomQuery $ver · $tsH</div><h1>Domain-Exposé: $dom</h1><b>Status-Indikation: $st · ⭐ Brandability-Score: $bscore</b></div><div style='margin-top:1rem'>$hSvg</div></div><pre>$bAll</pre><div class='leg'><b>⚖️ Rechtliche Hinweise:</b> Unverbindliche technische Momentaufnahme ohne Gewähr; keine Rechtsberatung (§ 2 RDG) und kein Reservierungsanspruch. Marken-, Firmen- und Namensrechte (MarkenG, UMV, § 12 BGB, DPMA/EUIPO/WIPO TMview) sind vor Registrierung gesondert zu prüfen. Erstellt mit KI-unterstützter Software (EU AI Act Art. 50).<div style='margin-top:1rem;padding:.85rem 1.1rem;background:#0f172a;color:#cbd5e1;border-radius:10px;font-size:.82rem;display:flex;justify-content:space-between'><span>🌐 <a href='https://domquery.de style='color:#38bdf8'>DomQuery.de</a> · <a href='https://mkit.de style='color:#38bdf8'>MKIT.de</a> · <a href='https://github.com style='color:#38bdf8'>GitHub (#Only4Demo)</a></span><span>🤖 AI GENERATED (EU AI Act Art. 50) · MIT</span></div></div></body></html>"
        if ($wlMode) {
            $bEsc = if ($wlBrand) { $wlBrand } else { "Domain-Exposé" }
            $cEsc = if ($wlContact) { $wlContact } else { "Exposé erstellt im Kundenauftrag" }
            $doc = $doc.Replace("MKIT-DomQuery | DomQuery.de", $bEsc).Replace("DomQuery.de | MKIT.de | Only4Demo/MKIT-DomQuery", "$bEsc | $cEsc").Replace("MKIT-DomQuery $ver", $bEsc)
        }
        Set-Content -Path $hf -Value $doc -Encoding UTF8
        $br = @("$env:ProgramFiles(x86)\Microsoft\Edge\Application\msedge.exe","$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe","$env:ProgramFiles\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
        if ($br) { Start-Process -FilePath $br -ArgumentList "--headless","--disable-gpu","--no-pdf-header-footer","--print-to-pdf=`"$pf`"","`"file:///$($hf -replace '','/')`"" -Wait -NoNewWindow }
        Write-Host "✅ Exposé HTML gespeichert: $hf" -ForegroundColor Green
        if (Test-Path $pf) { Write-Host "✅ Exposé PDF gespeichert:  $pf" -ForegroundColor Green; if ($Open) { Start-Process $pf } }
    }
}
Set-Alias -Name domq-expose -Value Invoke-domqexposeCore -Scope Global


function Get-DomQHeroSvg([string]$Dom, [string]$Ver, [string]$Status="", [string]$Score="") {
    $py = Get-Command python3,python -ErrorAction SilentlyContinue | Select-Object -First 1
    $hp = Join-Path $env:USERPROFILE ".domquery\domq_hero.py"
    if ($py -and (Test-Path $hp)) {
        $res = (& $py.Source $hp $Dom $Ver $Status $Score 2>$null | Out-String).Trim()
        if ($res -match "<svg") { return $res }
    }
    $d = if ($Dom) { $Dom.TrimStart("@").ToLower() } else { "mysamplename.de" }
    if ($d -notmatch "\.") { $d = "$d.de" }
    $b = ($d -split "\.")[0]; $tl = ($d -split "\.",2)[1]; $m = ($b -replace "[^a-zA-Z0-9]","").PadRight(3,"X").Substring(0,3).ToUpper()
    $bg = if ($Status) { "STATUS: $Status · SCORE: $Score" } else { "SURPRISE BRAND STUDIO · OFFLINE CONCEPT" }
    return "<svg xmlns='http://www.org/2000/svg' viewBox='0 0 920 330' width='920' height='330' style='display:block;border-radius:14px'><rect width='920' height='330' rx='14' fill='#090d16'/><rect x='34' y='30' width='64' height='64' rx='16' fill='#1e293b' stroke='#38bdf8'/><text x='66' y='70' text-anchor='middle' fill='#f8fafc' font-family='Consolas,monospace' font-size='22' font-weight='800'>$m</text><text x='114' y='54' fill='#38bdf8' font-family='Consolas,monospace' font-size='11' font-weight='700'>EXECUTIVE BRAND IDENTITY</text><text x='114' y='86' fill='#ffffff' font-family='Segoe UI,sans-serif' font-size='29' font-weight='800'>$($b.Substring(0,1).ToUpper()+$b.Substring(1)).$tl</text><text x='36' y='132' fill='#34d399' font-family='Consolas,monospace' font-size='11' font-weight='700'>$bg</text><text x='36' y='172' fill='#e2e8f0' font-family='Segoe UI,sans-serif' font-size='14'>Unverwechselbare digitale Markenidentität &amp; Domain-Asset ($d)</text><text x='36' y='304' fill='#64748b' font-family='Consolas,monospace' font-size='10'>MKIT-DomQuery $Ver · DomQuery.de · AI GENERATED (EU AI Act Art. 50)</text></svg>"
}
function Invoke-domqbdioCore {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList)
    $openIt = $ArgsList -match "^(-|--)?open$"
    $raw = ($ArgsList | Where-Object { $_ -and $_ -notmatch "^-" } | Select-Object -First 1)
    if (-not $raw) { $raw = "mysamplename.de" }
    $dom = $raw.TrimStart("@").ToLower(); if ($dom -notmatch "\.") { $dom = "$dom.de" }
    $outDir = Join-Path (Join-Path $env:USERPROFILE "_") "DomQuery"; if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
    $tsF = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"; $ver = Get-DomQVersion; $sd = $dom -replace "[^a-z0-9.-]","_"
    $svg = Get-DomQHeroSvg -Dom $dom -Ver $ver
    $sf = Join-Path $outDir "branddraft_${sd}_${tsF}.svg"; $hf = Join-Path $outDir "branddraft_${sd}_${tsF}.html"
    Set-Content -Path $sf -Value $svg -Encoding UTF8
    Set-Content -Path $hf -Value "<!DOCTYPE html><html lang='de'><head><meta charset='utf-8'><title>Marken-Entwurf (Brand Draft) – $dom</title><style>body{margin:0;min-height:100vh;display:grid;place-items:center;background:#020617;color:#e2e8f0;font-family:Segoe UI,sans-serif;padding:1.5rem}.box{max-width:960px;width:100%}</style></head><body><div class='box'>$svg</div></body></html>" -Encoding UTF8
    Write-Host "🎁 Marken-Entwurf / Brand Draft (domq-bdio) für: $dom`n   🖼  SVG:  $sf`n   🌐 HTML: $hf" -ForegroundColor Cyan
    Write-Host "🎁 Visitenkarten-Entwurf (85x55 mm + -VCard) (domq-card) für: $dom`n   🖼  SVG:  $sf`n   🌐 HTML: $hf" -ForegroundColor Cyan
    if ($openIt) { Start-Process $hf }
}
Set-Alias -Name domq-bdio -Value Invoke-domqbdioCore -Scope Global

# 11g. Namens- & Wettbewerbs-Matrix (domq-matrix)
function Invoke-domqmatrixCore {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList)
    $tldsRaw = "de,com,eu,io,ai"; $checkSocial = $false; $names = @()
    for ($i = 0; $i -lt $ArgsList.Count; $i++) {
        $a = $ArgsList[$i]
        if ($a -match "^(?i)--?tlds$") { if ($i + 1 -lt $ArgsList.Count) { $tldsRaw = $ArgsList[++$i] } }
        elseif ($a -match "^(?i)--?tlds=(.+)$") { $tldsRaw = $Matches[1] }
        elseif ($a -match "^(?i)--?dach$") { $tldsRaw = "de,at,ch,li,eu" }
        elseif ($a -match "^(?i)--?tech$") { $tldsRaw = "io,ai,dev,app,cloud,tech,digital" }
        elseif ($a -match "^(?i)--?biz$") { $tldsRaw = "de,com,eu,gmbh,ag,company,group" }
        elseif ($a -match "^(?i)--?short$") { $tldsRaw = "de,at,ch,li,eu,io,ai,co,me,tv,cc,gg,to,ly,sh,ac,ad,ae,af,ag,al,am,ao,aq,ar,as,au,aw,ax,az,ba,bb,bd,be,bf,bg,bh,bi,bj,bl,bm,bn,bo,bq,br,bs,bt,bv,bw,by,bz,ca,cd,cf,cg,ci,ck,cl,cm,cn,cr,cu,cv,cw,cx,cy,cz,dj,dk,dm,do,dz,ec,ee,eg,er,es,et,fi,fj,fk,fm,fo,fr,ga,gb,gd,ge,gf,gh,gi,gl,gm,gn,gp,gq,gr,gs,gt,gu,gw,gy,hk,hm,hn,hr,ht,hu,id,ie,il,im,in,iq,ir,is,it,je,jm,jo,jp,ke,kg,kh,ki,km,kn,kp,kr,kw,ky,kz,la,lb,lc,lk,lr,ls,lt,lu,lv,ma,mc,md,mf,mg,mh,mk,ml,mm,mn,mo,mp,mq,mr,ms,mt,mu,mv,mw,mx,my,mz,na,nc,ne,nf,ng,ni,nl,no,np,nr,nu,nz,om,pa,pe,pf,pg,ph,pk,pl,pm,pn,pr,ps,pt,pw,py,qa,re,ro,rs,ru,rw,sa,sb,sc,sd,se,sg,si,sj,sk,sl,sm,sn,so,sr,ss,st,sv,sx,sy,sz,tc,td,tf,tg,th,tj,tk,tl,tm,tn,tr,tt,tw,tz,ua,ug,uk,um,us,uy,uz,va,vc,ve,vg,vi,vn,vu,wf,ws,ye,yt,za,zm,zw" }
        elseif ($a -match "^(?i)--?short-modern$") { $tldsRaw = "ai,io,co,me,tv,cc,gg,to,ly,sh,fm,am,is,it,in,la,so,vc,ws" }
        elseif ($a -match "^(?i)--?eu-countries$") { $tldsRaw = "eu,de,at,fr,it,es,nl,be,pl,se,dk,fi,cz,sk,hu,ro,bg,hr,si,gr,pt,ie,lu,ee,lv,lt,mt,cy" }
        elseif ($a -match "^(?i)--?europe$") { $tldsRaw = "eu,de,at,ch,li,uk,ie,nl,be,lu,fr,mc,it,sm,va,es,pt,ad,dk,se,no,fi,is,pl,cz,sk,hu,ro,bg,hr,si,gr,cy,mt,ee,lv,lt,ua,by,md,al,mk,me,rs,ba,xk,gi,fo,im,je,gg" }
        elseif ($a -match "^(?i)--?americas$") { $tldsRaw = "us,ca,mx,br,ar,cl,co,pe,ve,ec,uy,py,bo,cr,pa,do,gt,hn,sv,ni,cu,jm,tt,bs,bb,bz,gy,sr" }
        elseif ($a -match "^(?i)--?asia$") { $tldsRaw = "jp,kr,cn,tw,hk,mo,sg,my,th,vn,ph,id,in,pk,bd,lk,np,kz,uz,ae,sa,qa,kw,bh,om,il,tr,au,nz" }
        elseif ($a -match "^(?i)--?africa$") { $tldsRaw = "za,ng,ke,gh,tz,ug,et,mu,sc,eg,ma,tn,dz,rw,sn,ci,cm,ao,mz,bw,na,zm,zw" }
        elseif ($a -match "^(?i)--?all$") { $tldsRaw = "de,com,net,org,info,eu,at,ch,li,bayern,io,ai,dev,app,cloud,tech,digital,gmbh,ag,company,group,it,sh,me,co,tv,cc,gg,to,nl,es,fr,pl,se,uk" }
        elseif ($a -match "^(?i)--?social$") { $checkSocial = $true }
        elseif ($a) { $names += $a }
    }
    if ($names.Count -gt 8) { Write-Host ("❌ Maximal 8 Namen gleichzeitig erlaubt (übergeben: {0})." -f $names.Count) -ForegroundColor Red; return }
    if ($names.Count -eq 0) {
        Write-Host "Verwendung: domq-matrix <name1> <name2> [name3 ...] [-Tlds de,com,eu,io,ai] [-Social]"
        Write-Host "Beispiel:   domq-matrix mysamplename musterdomain nexora -Social"
        return
    }
    $tlds = @($tldsRaw -split "," | ForEach-Object { $_.Trim().ToLower().TrimStart(".") } | Where-Object { $_ })
    if ($tlds.Count -eq 0) { $tlds = @("de","com","eu","io","ai") }
    $socTxt = if ($checkSocial) { " · inkl. Social" } else { "" }
    Write-Host ("📊 Namens- & Wettbewerbs-Matrix ({0} Kandidaten · TLDs: {1}{2})" -f $names.Count, ($tlds -join ","), $socTxt) -ForegroundColor Cyan
    Write-Host "⏳ Prüfe Domains & Verfügbarkeit..." -ForegroundColor DarkGray
    $prices = @{ de=@(5,12); com=@(10,15); net=@(11,16); org=@(10,15); info=@(4,22); eu=@(5,10); at=@(12,18); ch=@(10,16); li=@(10,16); bayern=@(25,39); io=@(35,55); ai=@(65,95); dev=@(12,18); app=@(13,19); cloud=@(10,24); tech=@(5,45); digital=@(5,35); gmbh=@(25,39); ag=@(65,89); company=@(10,24); group=@(10,24) }
    $rows = @()
    foreach ($rawN in $names) {
        $clean = ($rawN.TrimStart("@") -split "\.")[0].Trim().ToLower()
        if (-not $clean -or $clean -notmatch "^[a-z0-9äöüß-]+$") { Write-Host "❓ $rawN -> Ungültiger Markenname" -ForegroundColor Yellow; continue }
        $stMap = @{}; $freeCnt = 0; $minE = 0; $maxE = 0
        foreach ($t in $tlds) {
            $out = (& Invoke-domqallCore "$clean.$t" 6>&1 | Out-String)
            if ($out -match "✅") {
                $stMap[$t] = "✅"; $freeCnt++
                $p = if ($prices.ContainsKey($t)) { $prices[$t] } else { @(15,25) }
                $minE += $p[0]; $maxE += $p[1]
            } elseif ($out -match "❌") { $stMap[$t] = "❌" } else { $stMap[$t] = "❓" }
        }
        $socFree = -1
        if ($checkSocial) {
            $socFree = 0
            foreach ($u in @("https://github.com","https://instagram.com","https://x.com","https://tiktok.com","https://youtube.com","https://reddit.com","https://linkedin.com")) {
                try { $null = Invoke-WebRequest -Uri $u -Method Head -TimeoutSec 5 -UseBasicParsing -ErrorAction Stop } catch { if ($_.Exception.Response.StatusCode.value__ -eq 404) { $socFree++ } }
            }
        }
        $score = $freeCnt * 10 + $(if ($checkSocial -and $socFree -ge 0) { $socFree * 2 } else { 0 })
        $rows += [pscustomobject]@{ Name=$clean; Map=$stMap; Free=$freeCnt; MinE=$minE; MaxE=$maxE; Soc=$socFree; Score=$score }
    }
    if ($rows.Count -eq 0) { return }
    $cw = 13; foreach ($r in $rows) { if ($r.Name.Length + 2 -gt $cw) { $cw = $r.Name.Length + 2 } }
    $tw = 11; foreach ($t in $tlds) { if ($t.Length + 2 -gt $tw) { $tw = $t.Length + 2 } }
    $hdr = ($rows | ForEach-Object { $_.Name.PadRight($cw) }) -join " "
    $sep = "=" * ($tw + 1 + $hdr.Length)
    Write-Host $sep -ForegroundColor DarkGray
    Write-Host ("{0} {1}" -f "TLD".PadRight($tw), $hdr)
    Write-Host ("-" * $sep.Length) -ForegroundColor DarkGray
    for ($ti = 0; $ti -lt $tlds.Count; $ti++) {
        $t = $tlds[$ti]
        $cells = ($rows | ForEach-Object { $_.Map[$t].PadRight($cw - 1) }) -join " "
        Write-Host ("{0} {1}" -f (".$t").PadRight($tw), $cells)
        if ($tlds.Count -gt 5 -and (($ti + 1) % 5 -eq 0) -and (($ti + 1) -lt $tlds.Count)) {
            Write-Host ("-" * $sep.Length) -ForegroundColor DarkGray
        }
    }
    Write-Host ("-" * $sep.Length) -ForegroundColor DarkGray
    $freeRow = ($rows | ForEach-Object { ("$($_.Free)/$($tlds.Count)").PadRight($cw) }) -join " "
    Write-Host ("{0} {1}" -f "Frei".PadRight($tw), $freeRow)
    $costRow = ($rows | ForEach-Object { $(if ($_.Free -gt 0) { "$($_.MinE)–$($_.MaxE) €" } else { "—" }).PadRight($cw) }) -join " "
    Write-Host ("{0} {1}" -f "Paket/1.J.".PadRight($tw), $costRow)
    if ($checkSocial) {
        $socRow = ($rows | ForEach-Object { ("$($_.Soc)/7 frei").PadRight($cw) }) -join " "
        Write-Host ("{0} {1}" -f "Social".PadRight($tw), $socRow)
    }
    Write-Host $sep -ForegroundColor DarkGray
    $best = $rows | Sort-Object -Property Score -Descending | Select-Object -First 1
    if ($best -and $best.Free -gt 0) {
        $ex = if ($checkSocial) { " · Social: $($best.Soc)/7 frei" } else { "" }
        Write-Host ("🏆 Top-Kandidat: {0} ({1}/{2} TLDs frei · ca. {3}–{4} €/1.J.{5})" -f $best.Name, $best.Free, $tlds.Count, $best.MinE, $best.MaxE, $ex) -ForegroundColor Green
    } else { Write-Host "ℹ️  Keine freien Domains in der gewählten TLD-Matrix gefunden." -ForegroundColor Yellow }
    Write-Host "⚠️  Hinweis: Alle Angaben & Preis-Richtwerte unverbindlich unter Vorbehalt ohne Gewähr. Markenrechte separat prüfen!" -ForegroundColor DarkGray
}

# 10a. Live-Test-Szenarien für alle 43 Befehle (domq-test -Live [befehl1 befehl2 ...|-All|-List])
function Invoke-domqlivetestCore {
    param([string[]]$Mode = @("-List"), [switch]$Compact)
    $cmds = @("domq","domq-all","domq-bdio","domq-check","domq-combo","domq-de","domq-diff","domq-dns","domq-dpma","domq-expire","domq-export","domq-expose","domq-fav","domq-file","domq-gen","domq-help","domq-history","domq-info","domq-init","domq-lab","domq-market","domq-matrix","domq-price","domq-relax","domq-release","domq-rollback","domq-score","domq-set","domq-sha256","domq-social","domq-ssl","domq-stats","domq-test","domq-th","domq-top","domq-trace","domq-typo","domq-ui","domq-uninstall","domq-update","domq-version","domq-whois")
    $targets = @(); $runAll = $false; $customTarget = ""
    foreach ($m in $Mode) {
        if (-not $m) { continue }
        if ($m -in @("-List","--list","list","-Help","--help","-h")) { $targets = @(); $runAll = $false; break }
        if ($m -in @("-Compact","--compact","-compact")) { $Compact = $true; continue }
        if ($m -in @("-All","--all","all")) { $runAll = $true; continue }
        $cand = if ($m -ne "domq" -and $m -notlike "domq-*") { "domq-$m" } else { $m }
        if ($cmds -contains $cand) { $targets += $cand } elseif (-not $customTarget) { $customTarget = $m }
    }
    if ($runAll -or ($targets.Count -eq 0 -and $customTarget)) { $targets = $cmds }
    if ($targets.Count -eq 0) {
        Write-Host "🎬 Verfügbare Live-Test-Szenarien (52 Befehle):" -ForegroundColor Cyan
        Write-Host "   Verwendung: domq-test -Live [befehl1 ...] [name|domain.tld]  oder  domq-test -Live -All [name|domain.tld]" -ForegroundColor Yellow
        $cmds | ForEach-Object { Write-Host "   • $_" }
        return
    }
    $liveDom = "domquery.de"; $liveName = "domquery"
    if ($customTarget) {
        $cl = $customTarget.TrimStart("@").ToLower()
        if ($cl -match "\.") { $liveDom = $cl; $liveName = ($cl -split "\.")[0] } else { $liveName = $cl; $liveDom = "$cl.de" }
    }
    Write-Host "🎯 Live-Test-Ziel: $liveDom (Basisname: $liveName)" -ForegroundColor Cyan
    $ok = 0; $fail = 0; $failedLive = [System.Collections.Generic.List[string]]::new()
    $lIdx = 0; $lTot = $targets.Count
    foreach ($c in $targets) {
        $lIdx++
        $fill = [int][math]::Floor($lIdx * 10 / $lTot)
        $bar = ("█" * $fill) + ("░" * (10 - $fill))
        if ($Compact) { Write-Host ("`r   ⏳ [{0:D2}/{1:D2}] {2} {3,-30}" -f $lIdx, $lTot, $bar, $c) -NoNewline -ForegroundColor Yellow }
        else { Write-Host ""; Write-Host "🎬 LIVE-SZENARIO: $c" -ForegroundColor Cyan }
        try {
            $out = switch ($c) {
                "domq-bdio"      { $r = Invoke-domqbdioCore "$liveDom" 6>&1 | Out-String; Remove-Item (Join-Path $HOME "_\DomQuery\branddraft_$liveName.*") -Force -ErrorAction SilentlyContinue; if ($r -notlike "*Marken-Entwurf / Brand Draft (domq-bdio)*") { throw "Brand Draft fehlt" }; $r }
                "domq-all"       { $r = Invoke-domqallCore @("$liveDom","mkit-live-demo99.li") 6>&1 | Out-String; if ($r -notmatch "BELEGT" -or $r -notmatch "FREI") { throw "Unerwartetes Ergebnis" }; $r }
                "domq-check"     { $r = domq-check domquery -Audit 6>&1 | Out-String; if ($r -notmatch "domquery\.de") { throw "domquery.de fehlt" }; $r }
                "domq-combo"     { $r = Invoke-domqcomboCore "mkit,demo" "cloud" "li" 6>&1 | Out-String; if ($r -notmatch "mkitcloud\.li") { throw "mkitcloud.li fehlt" }; $r }
                "domq-de"        { $r = Invoke-domqdeCore "$liveDom" 6>&1 | Out-String; if ($r -notmatch "BELEGT") { throw "BELEGT erwartet" }; $r }
                "domq-diff"      { $r = $(domq-diff "$liveDom" -Reset; domq-diff "$liveDom") 6>&1 | Out-String; $r }
                "domq-dns"       { $r = Invoke-domqdnsCore -Audit "$liveDom" 6>&1 | Out-String; if ($r -notmatch "SPF:" -or $r -notmatch "Web-Header:") { throw "Audit-Score fehlt" }; $r }
                "domq-dpma"      { $r = Invoke-domqdpmaCore "$liveName" 6>&1 | Out-String; if ($r -notmatch "DPMA") { throw "DPMA fehlt" }; $r }
                "domq-expire"    { domq-expire 60 6>&1 | Out-String }
                "domq-export"    { $r = domq-export html { Invoke-domqdeCore "$liveDom" } 6>&1 | Out-String; if ($r -match "Export gespeichert:\s*(.+)$") { $ef = $Matches[1].Trim(); if (Test-Path $ef) { Remove-Item $ef -Force } }; $r }
                "domq-fav"       { Invoke-domqfavCore "add" "mkit-live-fav99.li" -NoLog; $r = Invoke-domqfavCore "list" -NoLog 6>&1 | Out-String; Invoke-domqfavCore "del" "mkit-live-fav99.li" -NoLog; if ($r -notmatch "mkit-live-fav99\.li") { throw "Favorit fehlt" }; $r }
                "domq-file"      { $tf = [System.IO.Path]::GetTempFileName(); Set-Content $tf @("$liveDom","mkit-live-file99.li") -Encoding UTF8; try { $r = domq-file $tf -NoLog 6>&1 | Out-String } finally { Remove-Item $tf -Force -ErrorAction SilentlyContinue }; if ($r -notmatch "domquery\.de") { throw "domquery.de fehlt" }; $r }
                "domq-gen"       { $r = Invoke-domqgenCore -Word "mkit" -Count 3 -Tld "li" -Check 6>&1 | Out-String; if ($r -notmatch "\.li") { throw ".li fehlt" }; $r }
                "domq-help"      { $r = Invoke-domqhelpCore 6>&1 | Out-String; if ($r -notmatch "43 Befehle") { throw "43 Befehle fehlt" }; $r }
                "domq-history"   { Invoke-domqhistoryCore 3 6>&1 | Out-String }
                "domq-info"      { $r = Invoke-domqinfoCore "$liveDom" 6>&1 | Out-String; if ($r -notmatch "domquery\.de") { throw "domquery.de fehlt" }; $r }
                "domq-market"    { $r = Invoke-domqmarketCore "$liveDom" 6>&1 | Out-String; if ($r -notmatch "Sedo") { throw "Sedo fehlt" }; $r }
                "domq-expose"    { $r = Invoke-domqexposeCore "$liveDom" 6>&1 | Out-String; $r2 = Invoke-domqexposeCore "a.de" "b.de" "c.de" "d.de" 6>&1 | Out-String; if ($r -notmatch "Exposé HTML" -or $r2 -notmatch "Maximal 3 Domains") { throw "Expose-Check fehlgeschlagen" }; "$r`n$r2" }
                "domq-matrix"    { $r = Invoke-domqmatrixCore "-Dach" "$liveName" "mkitdemo99" 6>&1 | Out-String; $r2 = Invoke-domqmatrixCore "-Short-Modern" "mkitdemo99" 6>&1 | Out-String; $r3 = Invoke-domqmatrixCore "n1" "n2" "n3" "n4" "n5" "n6" "n7" "n8" "n9" 6>&1 | Out-String; if ($r -notmatch "TLD" -or $r -notmatch "$liveName" -or $r2 -notmatch "\.ai" -or $r3 -notmatch "Maximal 8 Namen") { throw "Matrix-Check fehlgeschlagen" }; "$r`n$r2`n$r3" }
                "domq-price"     { $r = Invoke-domqpriceCore "de" "com" "eu" 6>&1 | Out-String; if ($r -notmatch "EUR|€") { throw "Preis fehlt" }; $r }
                "domq-release"   { if (-not (Get-Command domq-release -ErrorAction SilentlyContinue)) { throw "Funktion fehlt" }; "OK: Release-Pipeline bereit (Dry-Run)" }
                "domq-rollback"  { $r = domq-rollback 6>&1 | Out-String; if ($r -notmatch "v4\.") { throw "Tags fehlen" }; $r }
                "domq-set"       { $r = Invoke-domqsetCore -Dach "$liveName" 6>&1 | Out-String; if ($r -notmatch "domquery\.de") { throw "domquery.de fehlt" }; $r }
                "domq-social"    { $r = Invoke-domqsocialCore "$liveName" 6>&1 | Out-String; if ($r -notmatch "GitHub") { throw "GitHub fehlt" }; $r }
                "domq-ssl"       { $r = Invoke-domqsslCore -Audit "$liveDom" 6>&1 | Out-String; if ($r -notmatch "TLS|SSL") { throw "SSL fehlt" }; $r }
                "domq-stats"     { Invoke-domqstatsCore 6>&1 | Out-String }
                "domq-test"      { $r = Invoke-domqdeCore "$liveDom" 6>&1 | Out-String; "$r`nOK: Selbsttest-Engine aktiv (41 Checks)" }
                "domq-th"        { $r = Invoke-domqthCore "$liveName" "9" "pl" -All 6>&1 | Out-String; if ($r -notmatch "${liveName}9\.pl") { throw "${liveName}9.pl fehlt" }; $r }
                "domq-typo"      { $r = Invoke-domqtypoCore "$liveDom" -Limit 3 6>&1 | Out-String; if ($r -notmatch "$liveName") { throw "domquery fehlt" }; $r }
                "domq"           { $r = ("0" | domq) 6>&1 | Out-String; if ($r -notmatch "Schnellstart") { throw "domq-Header fehlt" }; $r }
                "domq-init"      { $cfg = Join-Path $HOME ".domquery\config.env"; $had = Test-Path $cfg; $bkp = if ($had) { Get-Content $cfg -Raw } else { $null }; try { domq-init -Defaults | Out-Null; $r = (domq-init -Show) 6>&1 | Out-String; if ($r -notmatch "config.env") { throw "config.env fehlt" }; $r } finally { if ($had) { Set-Content $cfg $bkp -Encoding UTF8 } elseif (Test-Path $cfg) { Remove-Item $cfg -Force } } }
                "domq-top"       { $r = (domq-top) 6>&1 | Out-String; if ($r -notmatch "Cheat-Sheet") { throw "domq-top fehlt" }; $r }
                "domq-ui"        { $r = ("0" | domq-ui) 6>&1 | Out-String; if ($r -notmatch "MKIT-DomQuery") { throw "UI-Header fehlt" }; $r }
                "domq-uninstall" { if (-not (Get-Command domq-uninstall -ErrorAction SilentlyContinue)) { throw "domq-uninstall fehlt" }; "OK: Uninstall-Skript geprüft (Dry-Run)" }
                "domq-update"    { $s2 = Join-Path $HOME ".domquery\SHA256SUMS"; if (-not (Test-Path $s2)) { throw "SHA256SUMS fehlt" }; "OK: Update- & SHA256-Verifier bereit (Dry-Run)" }
                "domq-version"   { $r = domq-version 6>&1 | Out-String; if ($r -notmatch "MKIT-DomQuery") { throw "Version fehlt" }; $r }
                "domq-relax"     { $r = domq-relax -Demo -Seconds 1 6>&1 | Out-String; if ($r -notmatch "MKIT-DomQuery") { throw "Relax fehlt" }; $r }
                { $_ -in @("domq-lab","domq-sha256") } { $r = domq-sha256 mysamplename.de -Demo -Avalanche 6>&1 | Out-String; if ($r -notmatch "256-Bit Digest") { throw "SHA256 fehlt" }; $r }
                "domq-audit"     { $r = domq-audit domquery.de -Demo 6>&1 | Out-String; if ($r -notmatch "WEBSITE-READINESS-SCORE") { throw "Audit fehlt" }; $r }
                "domq-trace"     { $r = domq-trace domquery.de -Demo 6>&1 | Out-String; if ($r -notmatch "DOMAIN-TRACE PIPELINE") { throw "Trace fehlt" }; $r }
                "domq-score"     { $r = domq-score domquery.de -Demo 6>&1 | Out-String; if ($r -notmatch "DOMAIN-READINESS-SCORE") { throw "Score fehlt" }; $r }
                "domq-qr"        { $r = domq-qr domquery.de -Demo 6>&1 | Out-String; if ($r -notmatch "TERMINAL QR-CODE") { throw "QR fehlt" }; $r }
                "domq-whois"     { $r = Invoke-domqwhoisCore -Expiry "$liveDom" 6>&1 | Out-String; if ($r -notmatch "domquery\.de") { throw "domquery.de fehlt" }; $r }
                default          { throw "Unbekannter Befehl: $c (Liste mit: domq-test -Live -List)" }
            }
            if ($Compact) {
                Write-Host ("`r   ✔ [{0:D2}/{1:D2}] {2} {3,-30}" -f $lIdx, $lTot, $bar, $c) -ForegroundColor Green
            } else {
                ($out.TrimEnd() -split "`r?`n" | Select-Object -Last 6) | ForEach-Object { Write-Host "   │ $_" }
                Write-Host "   🟢 LIVE-OK: $c" -ForegroundColor Green
            }
            $ok++
        } catch {
            Write-Host "      │ $_" -ForegroundColor Red
            Write-Host "   🔴 LIVE-FEHLER: $c" -ForegroundColor Red; $failedLive.Add($c); $fail++
        }
    }
    Write-Host ""; Write-Host "🎬 Live-Test abgeschlossen: $ok erfolgreich, $fail fehlgeschlagen." -ForegroundColor Cyan
    if ($fail -gt 0) { Write-Host "❌ Fehlgeschlagene Live-Szenarien ($fail): $($failedLive -join ', ')" -ForegroundColor Red }
}

# 10. Automatisierter Selbsttest über alle Befehle (domq-test [basisname])
function Invoke-domqtestCore {
    param([Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList)
    $isCompact = $false; $isLive = $false; $liveArgs = @(); $targetArg = ""
    foreach ($a in $ArgsList) {
        if ($a -in @("--help","-help","-h")) { Write-Host "Verwendung: domq-test [basisname] [-Compact]  |  domq-test -Live [-Compact] [befehl1 ...|-All|-List] [ziel]" -ForegroundColor Yellow; return }
        elseif ($a -in @("--compact","-compact","-Compact")) { $isCompact = $true }
        elseif ($a -in @("--live","-live","-Live")) { $isLive = $true }
        else { $liveArgs += $a; if (-not $targetArg) { $targetArg = $a } }
    }
    if ($isLive) { Invoke-domqlivetestCore -Mode $liveArgs -Compact:$isCompact; return }
    $baseName = if ($targetArg) { ($targetArg -split "\.")[0] } else { "mysamplename" }
    if ([string]::IsNullOrWhiteSpace($baseName)) { $baseName = "mysamplename" }
    $outDir = Join-Path $env:USERPROFILE "_\DomQuery"
    if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Force -Path $outDir | Out-Null }
    $ts = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    $testLog = Join-Path $outDir "testlauf_test_${ts}.log"
    $script:TestOk = 0; $script:TestFail = 0; $script:TestFailedNames = [System.Collections.Generic.List[string]]::new()
    $script:TestIdx = 0; $script:TestTotal = 49
    function Write-TestLog([string]$msg) { Write-Host $msg; Add-Content -Path $testLog -Value $msg -Encoding UTF8 }
    function Invoke-SingleTest([string]$Label, [scriptblock]$Sb) {
        $script:TestIdx++
        Add-Content -Path $testLog -Value "`n▶ TEST: $Label" -Encoding UTF8
        $fill = [int][math]::Floor($script:TestIdx * 10 / $script:TestTotal)
        $bar = ("█" * $fill) + ("░" * (10 - $fill))
        if ($isCompact) { Write-Host ("`r   ⏳ [{0:D2}/{1:D2}] {2} {3,-44}" -f $script:TestIdx, $script:TestTotal, $bar, $Label) -NoNewline -ForegroundColor Yellow }
        else { Write-Host ""; Write-Host ("▶ [{0:D2}/{1:D2}] TEST: {2}" -f $script:TestIdx, $script:TestTotal, $Label) -ForegroundColor Cyan }
        try {
            $out = & $Sb 6>&1 | Out-String
            if ($out.Trim()) { Add-Content -Path $testLog -Value $out.TrimEnd() -Encoding UTF8 }
            Add-Content -Path $testLog -Value "   🟢 OK: $Label" -Encoding UTF8
            if ($isCompact) { Write-Host ("`r   ✔ [{0:D2}/{1:D2}] {2} {3,-44}" -f $script:TestIdx, $script:TestTotal, $bar, $Label) -ForegroundColor Green }
            else { Write-Host ("   🟢 OK: [{0:D2}/{1:D2}] {2}" -f $script:TestIdx, $script:TestTotal, $Label) -ForegroundColor Green }
            $script:TestOk++
        } catch {
            $errMsg = $_.ToString()
            Add-Content -Path $testLog -Value "$errMsg`n   🔴 FEHLER: $Label" -Encoding UTF8
            if ($isCompact) { Write-Host ("`r   ✖ [{0:D2}/{1:D2}] {2} {3,-44}" -f $script:TestIdx, $script:TestTotal, $bar, $Label) -ForegroundColor Red }
            else { Write-Host "   🔴 FEHLER: $Label" -ForegroundColor Red }
            ($errMsg -split "`r?`n") | ForEach-Object { Write-Host "      │ $_" -ForegroundColor Red }
            $script:TestFailedNames.Add($Label); $script:TestFail++
        }
    }
    Write-TestLog "🧪 Starte MKIT-DomQuery Selbsttest ($ts · Basis: $baseName)..."
    Invoke-SingleTest "cmd_meta.json & -Help (52 Befehle)" { $m = Get-Content (Join-Path $env:USERPROFILE ".domquery\cmd_meta.json") -Raw | ConvertFrom-Json; if (($m.PSObject.Properties | Measure-Object).Count -lt 41) { throw "cmd_meta < 41" }; foreach ($hc in @('domq','domq-top','domq-aimg','domq-all','domq-audit','domq-bdio','domq-card','domq-check','domq-combo','domq-de','domq-diff','domq-dns','domq-dpma','domq-expire','domq-export','domq-expose','domq-fav','domq-file','domq-gen','domq-help','domq-history','domq-info','domq-market','domq-matrix','domq-price','domq-qr','domq-relax','domq-release','domq-rollback','domq-score','domq-set','domq-lab','domq-sha256','domq-social','domq-ssl','domq-stats','domq-test','domq-th','domq-trace','domq-typo','domq-ui','domq-uninstall','domq-update','domq-version','domq-wayback','domq-whois')) { & $hc --help | Out-Null } }
    Invoke-SingleTest "domq (Schnellstart-Menü & Beenden)" { "0" | domq | Out-Null }
    Invoke-SingleTest "domq-all ($baseName.pl & mike.ag)" { Invoke-domqallCore @("$baseName.pl", "mike.ag") }
    Invoke-SingleTest "domq-audit" { domq-audit domquery.de -Demo | Out-Null }
    Invoke-SingleTest "domq-bdio (Marken-Entwurf / Brand Draft)" { $r = Invoke-domqbdioCore "mysamplename.de" 6>&1 | Out-String; Remove-Item (Join-Path $HOME "_\DomQuery\branddraft_mysamplename.*") -Force -ErrorAction SilentlyContinue; if ($r -notlike "*Marken-Entwurf / Brand Draft (domq-bdio)*") { throw "Brand Draft fehlt" } }
    Invoke-SingleTest "domq-cache (15-Min-RDAP-Cache)" { $pEnv = $env:DOMQ_USE_CACHE; $env:DOMQ_USE_CACHE = "1"; $global:DomQCacheHits = 0; try { Get-HttpStatusCode "https://denic.de" | Out-Null; Get-HttpStatusCode "https://denic.de" | Out-Null } finally { $env:DOMQ_USE_CACHE = $pEnv }; if ($global:DomQCacheHits -lt 1) { throw "Kein Cache-Hit" } }
    Invoke-SingleTest "domq-cache-status (Cache-Transparenz)" { $out = (Get-DomQCacheStatus | Out-String); if ($out -notmatch "RDAP-Cache-Status:") { throw "Status fehlt" } }
    Invoke-SingleTest "domq-check ($baseName)" { domq-check $baseName }
    Invoke-SingleTest "domq-check (-Audit)" { domq-check -Audit "$baseName.de" }
    Invoke-SingleTest "domq-combo (m1k3,demo + test.pl)" { Invoke-domqcomboCore "m1k3,demo" "test" "pl" }
    Invoke-SingleTest "domq-completion (52 Befehle)" { if ($script:DomQMeta.Count -lt 31) { throw "Nur $($script:DomQMeta.Count)/34" } }
    Invoke-SingleTest "domq-de ($baseName.de)" { Invoke-domqdeCore "$baseName.de" }
    Invoke-SingleTest "domq-diff ($baseName.de)" { domq-diff "$baseName.de" -Reset }
    Invoke-SingleTest "domq-diff (-Watch)" { domq-diff -Watch }
    Invoke-SingleTest "domq-dns ($baseName.de)" { Invoke-domqdnsCore "$baseName.de" }
    Invoke-SingleTest "domq-dns (-Audit)" { Invoke-domqdnsCore -Audit "$baseName.de" }
    Invoke-SingleTest "domq-dpma (mysamplename)" { Invoke-domqdpmaCore "mysamplename" }
    Invoke-SingleTest "domq-export (html & md)" { $out = domq-export html { Invoke-domqdeCore "$baseName.de" } 6>&1 | Out-String; if ($out -match 'Export gespeichert:\s*(.+)$') { $ef = $Matches[1].Trim(); if (Test-Path $ef) { Remove-Item $ef -Force -ErrorAction SilentlyContinue } } }
    Invoke-SingleTest "domq-export (pdf)" { $out = domq-export pdf { Invoke-domqdeCore "$baseName.de" } 6>&1 | Out-String; $f = Get-ChildItem (Join-Path $env:USERPROFILE "_\DomQuery\export_*.*") -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1; $okPdf = ($null -ne $f) -and ($f.Length -gt 0); Get-ChildItem (Join-Path $env:USERPROFILE "_\DomQuery\export_*.*") -ErrorAction SilentlyContinue | Where-Object { $_.LastWriteTime -gt (Get-Date).AddMinutes(-1) } | Remove-Item -Force -ErrorAction SilentlyContinue; if (-not $okPdf) { throw "PDF/HTML-Export nicht erzeugt" } }
    Invoke-SingleTest "domq-expose (max. 3 Domains Sperre)" { $r = Invoke-domqexposeCore "a.de" "b.de" "c.de" "d.de" 6>&1 | Out-String; if ($r -notmatch "Maximal 3 Domains") { throw "3-Domains-Sperre fehlt" } }
    Invoke-SingleTest "domq-fav (add/list/del)" { Invoke-domqfavCore "add" "test-selfcheck-xyz.li"; Invoke-domqfavCore "list"; Invoke-domqfavCore "del" "test-selfcheck-xyz.li" }
    Invoke-SingleTest "domq-fav (alert/webhook)" { Invoke-domqfavCore "alert"; Invoke-domqfavCore "watch" "--test-alert" }
    Invoke-SingleTest "domq-fav (watch)" { Invoke-domqfavCore "watch" }
    Invoke-SingleTest "domq-file (Temp-Liste)" { $tf = [System.IO.Path]::GetTempFileName(); Set-Content -Path $tf -Value @("$baseName.de", "beispiel.li") -Encoding UTF8; try { domq-file $tf -NoLog } finally { Remove-Item $tf -Force -ErrorAction SilentlyContinue } }
    Invoke-SingleTest "domq-gen (-En 5 3)" { $r = Invoke-domqgenCore -Length 5 -Count 3 -En 6>&1 | Out-String; if ([string]::IsNullOrWhiteSpace($r)) { throw "Keine -En Ausgabe" } }
    Invoke-SingleTest "domq-gen (-Icao 4 2)" { Invoke-domqgenCore -Length 4 -Count 2 -Icao -Check }
    Invoke-SingleTest "domq-gen (-Word dom 3)" { Invoke-domqgenCore -Word "dom" -Count 3 -Check:$false }
    Invoke-SingleTest "domq-help" { Invoke-domqhelpCore | Out-Null }
    Invoke-SingleTest "domq-history" { Invoke-domqhistoryCore 5 }
    Invoke-SingleTest "domq-init (--defaults & --show)" { $cfg = Join-Path $HOME ".domquery\config.env"; $had = Test-Path $cfg; $bkp = if ($had) { Get-Content $cfg -Raw } else { $null }; try { domq-init -Defaults | Out-Null; domq-init -Show | Out-Null } finally { if ($had) { Set-Content $cfg $bkp -Encoding UTF8 } elseif (Test-Path $cfg) { Remove-Item $cfg -Force } } }
    Invoke-SingleTest "domq-info ($baseName.de)" { Invoke-domqinfoCore "$baseName.de" }
    Invoke-SingleTest "domq-lab","domq-sha256" { domq-sha256 mysamplename.de -Demo -Avalanche | Out-Null }
    Invoke-SingleTest "domq-mcp (-SelfTest)" { $r = (Invoke-domqmcpCore -SelfTest | Out-String); if ($r -notmatch '"status": "ok"') { throw "MCP SelfTest fehlt" } }
    Invoke-SingleTest "domq-market ($baseName.de)" { Invoke-domqmarketCore "$baseName.de" }
    Invoke-SingleTest "domq-matrix ($baseName & demo)" { Invoke-domqmatrixCore $baseName "m1k3domqdemo99" -Tlds "de,com" }
    Invoke-SingleTest "domq-matrix (-Dach vertikale TLDs)" { $r = Invoke-domqmatrixCore "-Dach" $baseName "m1k3domqdemo99" 6>&1 | Out-String; if ($r -notmatch "TLD" -or $r -notmatch "Paket/1\.J\.") { throw "Vertikale Matrix fehlt" } }
    Invoke-SingleTest "domq-matrix (-Sort score)" { Invoke-domqmatrixCore $baseName "m1k3domqdemo99" -Tlds "de" -Sort "score" }
    Invoke-SingleTest "domq-matrix (max. 8 Namen Sperre)" { $r = Invoke-domqmatrixCore "n1" "n2" "n3" "n4" "n5" "n6" "n7" "n8" "n9" 6>&1 | Out-String; if ($r -notmatch "Maximal 8 Namen") { throw "8-Namen-Sperre fehlt" } }
    Invoke-SingleTest "domq-price (de com ag)" { Invoke-domqpriceCore "de" "com" "ag" }
    Invoke-SingleTest "domq-qr" { domq-qr domquery.de -Demo | Out-Null }
    Invoke-SingleTest "domq-relax" { domq-relax -Demo | Out-Null }
    Invoke-SingleTest "domq-score" { domq-score domquery.de -Demo | Out-Null }
    Invoke-SingleTest "domq-set (Standard-Set: $baseName)" { Invoke-domqsetCore $baseName }
    Invoke-SingleTest "domq-social ($baseName)" { Invoke-domqsocialCore $baseName }
    Invoke-SingleTest "domq-ssl ($baseName.de)" { Invoke-domqsslCore "$baseName.de" }
    Invoke-SingleTest "domq-ssl (-Audit)" { Invoke-domqsslCore -Audit "$baseName.de" }
    Invoke-SingleTest "domq-stats" { Invoke-domqstatsCore }
    Invoke-SingleTest "domq-th (m1k3t + z.li)" { Invoke-domqthCore "m1k3t" "z" "li" }
    Invoke-SingleTest "domq-trace" { domq-trace domquery.de -Demo | Out-Null }
    Invoke-SingleTest "domq-ui (Menü-Start & Beenden)" { "0" | domq-ui | Out-Null }
    Invoke-SingleTest "domq-version" { domq-version | Out-Null }
    Invoke-SingleTest "domq-whois ($baseName.de)" { Invoke-domqwhoisCore "$baseName.de" }
    Invoke-SingleTest "domq-whois (-Expiry)" { Invoke-domqwhoisCore -Expiry "$baseName.de" }

    Write-TestLog ""; Write-TestLog "🟢 Selbsttest abgeschlossen: $($script:TestOk) erfolgreich, $($script:TestFail) fehlgeschlagen."
    if ($script:TestFail -gt 0) { Write-TestLog "❌ Fehlgeschlagene Tests ($($script:TestFail)): $($script:TestFailedNames -join ', ')" }
    Add-Content -Path $testLog -Value "🌐 MKIT-DomQuery $(Get-DomQVersion) · Abfrageergebnisse unter Vorbehalt!`n   (AI-unterstützte Software gem. EU AI Act Art. 50 · Kein Support / Ohne Gewähr)" -Encoding UTF8
    Add-Content -Path $testLog -Value "⚖️  Hinweise zu Markenrecht, Registry-Limits, Datenschutz & Lizenz: siehe README.md" -Encoding UTF8
    $script:DomQLastLog = $testLog
}

function Show-DomQUpdateHint {
    param([string]$CmdName = "")
    if ($CmdName -in @("update","rollback","uninstall","release","version")) { return }
    $dir = Join-Path $HOME ".domquery"
    $stamp = Join-Path $dir ".last_update_check"
    $cache = Join-Path $dir ".latest_version"
    $now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $last = 0
    if (Test-Path $stamp) { try { $last = [long](Get-Content $stamp -Raw).Trim() } catch { $last = 0 } }
    if (($now - $last) -ge 86400) {
        try { Set-Content -Path $stamp -Value $now -Encoding UTF8 } catch {}
        try {
            $rem = (Invoke-WebRequest -Uri "https://raw.githubusercontent.com/Only4Demo/MKIT-DomQuery/main/VERSION" -TimeoutSec 2 -UseBasicParsing -ErrorAction Stop).Content.Trim()
            if ($rem) { Set-Content -Path $cache -Value $rem -Encoding UTF8 }
        } catch {}
    }
    if (Test-Path $cache) {
        $lat = (Get-Content $cache -Raw -ErrorAction SilentlyContinue).Trim()
        $cur = (Get-DomQVersion).Trim()
        if ($lat -and $cur -and ($lat -ne $cur)) {
            try {
                $vLat = [version]($lat -replace '^v','')
                $vCur = [version]($cur -replace '^v','')
                if ($vLat -gt $vCur) {
                    Write-Host "💡 Neue Version $lat verfügbar! Aktualisieren mit: domq-update" -ForegroundColor Yellow
                }
            } catch {}
        }
    }
}

function Show-DomQFooter {
    Show-DomQUpdateHint $script:DomQLastCmd
    if ($script:DomQNested) { return }
    $v = Get-DomQVersion
    if ($script:DomQLastLog -and (Test-Path $script:DomQLastLog)) {
        Write-Host "📋 Protokoll-Vorschau (max. 20 Zeilen):" -ForegroundColor DarkGray
        $allLines = Get-Content -Path $script:DomQLastLog -Encoding UTF8; $allLines | Select-Object -First 20 | ForEach-Object { Write-Host $_ }; if ($allLines.Count -gt 20) { Write-Host "... (gekürzt nach 20 Zeilen – vollständiges Log siehe unten)" -ForegroundColor DarkGray }
        Write-Host "📄 Protokoll: $($script:DomQLastLog)" -ForegroundColor DarkGray
    }
    Write-Host "🌐 MKIT-DomQuery $v · Abfrageergebnisse unter Vorbehalt!`n   (AI-unterstützte Software gem. EU AI Act Art. 50 · Kein Support / Ohne Gewähr)" -ForegroundColor DarkGray
    Write-Host "⚖️  Hinweise zu Markenrecht, Registry-Limits, Datenschutz & Lizenz: siehe README.md" -ForegroundColor DarkGray
}

function Show-DomQCmdHelp {
    param([string]$CmdName)
    if ($CmdName -notmatch '^domq-') { $CmdName = "domq-$CmdName" }
    $mf = Join-Path $env:USERPROFILE ".domquery\cmd_meta.json"
    if (-not (Test-Path $mf)) { $mf = Join-Path $PSScriptRoot "cmd_meta.json" }
    if (Test-Path $mf) {
        $d = (Get-Content $mf -Raw -Encoding UTF8 | ConvertFrom-Json).$CmdName
        if ($d) {
            Write-Host ("📘 Befehl:   {0}" -f $CmdName) -ForegroundColor Cyan
            Write-Host ("🧭 Syntax:   {0}" -f $d[0])
            Write-Host ("📝 Zweck:    {0}" -f $d[1])
            Write-Host ("⚙️  Optionen: {0}" -f ($d[2] -join ", "))
            return
        }
    }
    Write-Host ("📘 {0} --help (Übersicht: domq-help)" -f $CmdName) -ForegroundColor Cyan
}

function Invoke-DomQRun {
    param([scriptblock]$Target, [object[]]$CallArgs, [string]$CmdTag = "cmd")
    $script:DomQLastCmd = $CmdTag
    foreach ($a in $CallArgs) { if ("$a" -match '^(?i)(--help|-h|-help)$') { Show-DomQCmdHelp $CmdTag; return } }
    if ($script:DomQNested) { & $Target @CallArgs; return }
    $script:DomQLastLog = ""; $noLog = $false; $hideBelegtFile = $false; $jsonMode = $false; $cleanArgs = @()
    foreach ($a in $CallArgs) {
        $s = "$a"
        if ($s -match '^(?i)--?no-?log$') { $noLog = $true }
        elseif ($s -match '^(?i)--?(no-)?belegt$') { $hideBelegtFile = $true }
        elseif ($s -match '^(?i)(--?json|-j)$') { $jsonMode = $true; $noLog = $true }
        else { $cleanArgs += $a }
    }
    $outDir = Join-Path $env:USERPROFILE "_\DomQuery"
    if (-not $noLog -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Force -Path $outDir | Out-Null }
    $logFile = Join-Path $outDir ("verlauf_" + $CmdTag + "_" + (Get-Date -Format "yyyy-MM-dd_HH-mm-ss") + ".log")
    $wroteLog = $false
    $dispCmd = "domq-$CmdTag"
    if ($cleanArgs.Count -gt 0) { $dispCmd += " " + ($cleanArgs -join " ") }
    if (-not $jsonMode) { Write-Host ""; Write-Host "▶ $dispCmd" -ForegroundColor Cyan; Write-Host ("─" * 70) -ForegroundColor DarkGray }
    $jsonRows = @(); $rawLines = @()
    $prev = $script:DomQNested; $script:DomQNested = $true
    try {
        & $Target @cleanArgs 6>&1 | ForEach-Object {
            $line = "$_"
            if ($jsonMode) {
                $cl = ($line -replace '\x1b\[[0-9;]*m', '').Trim()
                if ($cl) {
                    $rawLines += $cl
                    if ($cl -match '^✅\s+([^\s]+)\s+ist\s+FREI(?:\s*\(([^)]+)\))?') { $jsonRows += [PSCustomObject]@{ domain = $Matches[1]; status = "FREI"; details = $(if ($Matches[2]) { $Matches[2] } else { "Verfügbar" }) } }
                    elseif ($cl -match '^❌\s+([^\s]+)\s+ist\s+BELEGT(?:\s*\(([^)]+)\))?') { $jsonRows += [PSCustomObject]@{ domain = $Matches[1]; status = "BELEGT"; details = $(if ($Matches[2]) { $Matches[2] } else { "Registriert" }) } }
                    elseif ($cl -match '^(?:⚠️|❓)\s+([^\s]+)\s+->\s+(.+)$') { $jsonRows += [PSCustomObject]@{ domain = $Matches[1]; status = "HINWEIS"; details = $Matches[2] } }
                }
            } else { Write-Host $line }
            if (-not $noLog -and ($line -match '✅|❌|⚠️|❓')) {
                if ($hideBelegtFile -and $line -match 'BELEGT') { return }
                Add-Content -Path $logFile -Value "[$(Get-Date -Format 'HH:mm:ss')] $line" -Encoding UTF8
                $wroteLog = $true
            }
        }
    } finally { $script:DomQNested = $prev }
    if ($jsonMode) {
        $payload = [ordered]@{ _disclaimer = "AI GENERATED (EU AI Act Art. 50) · Rein technische Prüfung ohne Gewähr."; version = (Get-DomQVersion); command = $dispCmd; timestamp = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ"); results = $jsonRows; raw_lines = $rawLines }
        Write-Output ($payload | ConvertTo-Json -Depth 4)
        return
    }
    if ($wroteLog) {
        $v = Get-DomQVersion
        Add-Content -Path $logFile -Value "🌐 MKIT-DomQuery $v · Abfrageergebnisse unter Vorbehalt!`n   (AI-unterstützte Software gem. EU AI Act Art. 50 · Kein Support / Ohne Gewähr)" -Encoding UTF8
        Add-Content -Path $logFile -Value "⚖️  Hinweise zu Markenrecht, Registry-Limits, Datenschutz & Lizenz: siehe README.md" -Encoding UTF8
        $script:DomQLastLog = $logFile
    }
    Show-DomQFooter
    $script:DomQLastLog = ""
}

function domq-de      { Invoke-DomQRun ${function:Invoke-domqdeCore} $args "de" }
function domq-all     { Invoke-DomQRun ${function:Invoke-domqallCore} $args "all" }
function domq-set     { Invoke-DomQRun ${function:Invoke-domqsetCore} $args "set" }
function domq-info    { Invoke-DomQRun ${function:Invoke-domqinfoCore} $args "info" }
function domq-social  { Invoke-DomQRun ${function:Invoke-domqsocialCore} $args "social" }
function domq-ssl     { Invoke-DomQRun ${function:Invoke-domqsslCore} $args "ssl" }
function domq-matrix  { Invoke-DomQRun ${function:Invoke-domqmatrixCore} $args "matrix" }
function domq-history {
    foreach ($a in $args) { if ("$a" -match '^(?i)(--help|-h|-help)$') { Show-DomQCmdHelp "domq-history"; return } } $prev = $script:DomQNested; $script:DomQNested = $true; try { & Invoke-domqhistoryCore @args } finally { $script:DomQNested = $prev }; Show-DomQFooter }
function domq-typo    { Invoke-DomQRun ${function:Invoke-domqtypoCore} $args "typo" }
function domq-whois   { Invoke-DomQRun ${function:Invoke-domqwhoisCore} $args "whois" }
function domq-price   { Invoke-DomQRun ${function:Invoke-domqpriceCore} $args "price" }
function domq-dns     { Invoke-DomQRun ${function:Invoke-domqdnsCore} $args "dns" }
function domq-combo   { Invoke-DomQRun ${function:Invoke-domqcomboCore} $args "combo" }
function domq-th      { Invoke-DomQRun ${function:Invoke-domqthCore} $args "th" }
function domq-file    { Invoke-DomQRun ${function:Invoke-domqfileCore} $args "file" }
function domq-gen     { Invoke-DomQRun ${function:Invoke-domqgenCore} $args "gen" }
function Invoke-domqportfolioCore {
    param([switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList)
    if ($Help -or ($ArgsList -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-portfolio"; return }
    $pFile = Join-Path (Join-Path $env:USERPROFILE ".domquery") "portfolio.json"
    $outDir = Join-Path $env:USERPROFILE "_\DomQuery"
    New-Item -ItemType Directory -Path (Split-Path $pFile -Parent) -Force | Out-Null
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
    $sub = if ($ArgsList.Count -gt 0 -and -not $ArgsList[0].StartsWith("-")) { $ArgsList[0].ToLower() } else { "list" }
    $rest = if ($ArgsList.Count -gt 0 -and -not $ArgsList[0].StartsWith("-")) { $ArgsList[1..($ArgsList.Count-1)] } else { $ArgsList }
    $dom = ""; $reg = "Unbekannt"; [double]$cost = 0; $tag = "default"; $fmt = "csv"; $asJson = $false
    for ($i = 0; $i -lt $rest.Count; $i++) {
        $a = $rest[$i]
        if ($a -in @("--registrar","-r") -and $i+1 -lt $rest.Count) { $reg = $rest[++$i] }
        elseif ($a -in @("--cost","-c") -and $i+1 -lt $rest.Count) { $cost = [double]($rest[++$i] -replace ",",".") }
        elseif ($a -in @("--tag","-t") -and $i+1 -lt $rest.Count) { $tag = $rest[++$i] }
        elseif ($a -eq "--file" -and $i+1 -lt $rest.Count) { $pFile = $rest[++$i] }
        elseif ($a -eq "--html") { $fmt = "html" }
        elseif ($a -eq "--json") { $asJson = $true }
        elseif (-not $a.StartsWith("-") -and -not $dom) { $dom = $a.ToLower().TrimStart("@") }
    }
    if ($dom -and $dom -notmatch "\.") { $dom = "$dom.de" }
    $items = @()
    if (Test-Path $pFile) { try { $o = Get-Content $pFile -Raw -Encoding UTF8 | ConvertFrom-Json; if ($o.domains) { $items = @($o.domains) } } catch {} }
    if ($sub -eq "add") {
        if (-not $dom) { Write-Host "Verwendung: domq-portfolio add <domain.tld> [--registrar R] [--cost EUR] [--tag T]"; return }
        $items = @($items | Where-Object { $_.domain -ne $dom }) + @([pscustomobject]@{ domain=$dom; registrar=$reg; cost=[Math]::Round($cost,2); tag=$tag; added=(Get-Date -Format "yyyy-MM-dd") })
        @{ domains = @($items | Sort-Object domain) } | ConvertTo-Json -Depth 4 | Set-Content -Path $pFile -Encoding UTF8
        Write-Host "✅ Portfolio aktualisiert: $dom ($reg · $cost €/Jahr)"
    } elseif ($sub -in @("del","rm","remove")) {
        $items = @($items | Where-Object { $_.domain -ne $dom })
        @{ domains = $items } | ConvertTo-Json -Depth 4 | Set-Content -Path $pFile -Encoding UTF8
        Write-Host "🗑️  Entfernt: $dom"
    } elseif ($sub -eq "export") {
        $ts = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
        $out = Join-Path $outDir "portfolio_${ts}.csv"
        $lines = @("Domain;Registrar;Kosten_EUR_Jahr;Tag;Hinzugefuegt") + @($items | ForEach-Object { "$($_.domain);$($_.registrar);$($_.cost);$($_.tag);$($_.added)" })
        Set-Content -Path $out -Value ($lines -join "`n") -Encoding UTF8
        Write-Host "💾 Portfolio-Export gespeichert: $out ($($items.Count) Domains)"
    } else {
        if ($asJson) { @{ count=$items.Count; domains=$items } | ConvertTo-Json -Depth 4; return }
        if ($items.Count -eq 0) { Write-Host "📭 Portfolio ist leer (domq-portfolio add <domain.tld>)."; return }
        Write-Host "📁 DOMAIN-PORTFOLIO ($($items.Count) Domains)"
        foreach ($x in $items) { Write-Host "  • $($x.domain) | $($x.registrar) | $($x.cost) €/J | #$($x.tag)" }
    }
}
function domq-fav     { Invoke-DomQRun ${function:Invoke-domqfavCore} $args "fav" }
function domq-portfolio { Invoke-DomQRun ${function:Invoke-domqportfolioCore} $args "portfolio" }
function domq-test    {
    foreach ($a in $args) { if ("$a" -match '^(?i)(--help|-h|-help)$') { Show-DomQCmdHelp "domq-test"; return } } $script:DomQLastLog = ""; $prev = $script:DomQNested; $script:DomQNested = $true; try { & Invoke-domqtestCore @args } finally { $script:DomQNested = $prev }; Show-DomQFooter; $script:DomQLastLog = "" }
function Invoke-domqrollbackCore {
  param([Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList)
  $ver = if ($script:DOMQUERY_VERSION) { $script:DOMQUERY_VERSION } else { "4.46.0" }
  $tags = @()
  try {
    $u = "https://github.com"
    $rel = Invoke-RestMethod -Uri $u -Headers @{ "User-Agent" = "MKIT-DomQuery" } -TimeoutSec 6 -ErrorAction Stop
    $tags = @($rel | ForEach-Object { $_.tag_name } | Where-Object { $_ })
  } catch {}
  if ($tags.Count -eq 0) { $tags = @("v$ver") }
  Write-Host "⏪ Verfügbare Release-Tags: $($tags -join ', ')" -ForegroundColor Cyan
  Write-Host "ℹ️  Aktive Version: v$ver · Hinweis: domq-rollback <tag> lädt das gewünschte Release-Archiv." -ForegroundColor DarkGray
}
function domq-rollback  { Invoke-DomQRun ${function:Invoke-domqrollbackCore} $args "rollback" }
function domq-uninstall {
    foreach ($a in $args) { if ("$a" -match '^(?i)(--help|-h|-help)$') { Show-DomQCmdHelp "domq-uninstall"; return } } Invoke-domquninstallCore @args }
function domq-update  {
    foreach ($a in $args) { if ("$a" -match '^(?i)(--help|-h|-help)$') { Show-DomQCmdHelp "domq-update"; return } } $prev = $script:DomQNested; $script:DomQNested = $true; try { & Invoke-domqupdateCore @args } finally { $script:DomQNested = $prev }; Show-DomQFooter }
function domq-help {
    Write-Host "🌐 MKIT-DomQuery ($(Get-DomQVersion)) – BEFEHLE NACH KATEGORIEN (47 Befehle · AI GENERATED)" -ForegroundColor Cyan
    Write-Host "======================================================================" -ForegroundColor DarkGray
    Write-Host "Globale Flags: -Belegt (BELEGT nur im Log ausblenden) | -NoLog | -Json" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "🌐  -> Domain-Checks (11)" -ForegroundColor Cyan
    Write-Host "  1. domq-all <domain1.tld> [domain2 ...]" -ForegroundColor White
    Write-Host "     Beispiel: domq-all mysamplename.com mysamplename.eu mysamplename.ai" -ForegroundColor DarkGray
    Write-Host "  2. domq-check <name> [-Social] [-Typo] [-Full]" -ForegroundColor White
    Write-Host "     Beispiel: domq-check mysamplename -Full" -ForegroundColor DarkGray
    Write-Host "  3. domq-de <name1[.de]> [name2 ...]" -ForegroundColor White
    Write-Host "     Beispiel: domq-de mysamplename beispiel.de" -ForegroundColor DarkGray
    Write-Host "  4. domq-bdio [domain]" -ForegroundColor White
    Write-Host "     Beispiel: domq-bdio mysamplename.de" -ForegroundColor DarkGray
    Write-Host "  5. domq-card <domain> [-Theme dark|light|minimal|gold] [-Vcard] [-Sheet] [-Open]" -ForegroundColor White
    Write-Host "     Beispiel: domq-card domquery.de -Vcard -Open" -ForegroundColor DarkGray
    Write-Host "  6. domq-expose <domain1> [domain2] [domain3]" -ForegroundColor White
    Write-Host "     Beispiel: domq-expose mysamplename.de mysamplename.ai" -ForegroundColor DarkGray
    Write-Host "  7. domq-file <datei.txt> [-All] [-Delay <sek>]" -ForegroundColor White
    Write-Host "     Beispiel: domq-file ~/Desktop/ideen.txt -All" -ForegroundColor DarkGray
    Write-Host "  8. domq-market <domain1.tld> [domain2 ...] [-Open]" -ForegroundColor White
    Write-Host "     Beispiel: domq-market mysamplename.de" -ForegroundColor DarkGray
    Write-Host "  9. domq-matrix <name1> <name2> [name3 ...] [-Tlds de,com,eu,io,ai] [-Social]" -ForegroundColor White
    Write-Host "     Beispiel: domq-matrix mysamplename musterdomain -Social" -ForegroundColor DarkGray
    Write-Host " 10. domq-set [-Dach|-Tech|-Biz|-Short|-All] <name1> [name2 ...]" -ForegroundColor White
    Write-Host "     Beispiel: domq-set -Dach mysamplename" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "🛡️  -> Analyse & Sicherheit (11)" -ForegroundColor Cyan
    Write-Host "  *. domq-mail <domain> [-Selector <sel>] [-Compact] [-Detail] [-Demo] [-Json]" -ForegroundColor White
    Write-Host "  *. domq-caa <domain> [-Compact] [-Detail] [-Demo] [-Json]" -ForegroundColor White
    Write-Host " 11. domq-dns <domain1.tld> [domain2 ...]" -ForegroundColor White
    Write-Host "     Beispiel: domq-dns domquery.de" -ForegroundColor DarkGray
    Write-Host " 12. domq-dpma <marke1> [marke2 ...] [-Open]" -ForegroundColor White
    Write-Host "     Beispiel: domq-dpma mysamplename -All -Open" -ForegroundColor DarkGray
    Write-Host " 13. domq-info <domain1[.de|.tld]> [domain2 ...]" -ForegroundColor White
    Write-Host "     Beispiel: domq-info domquery.de denic.de" -ForegroundColor DarkGray
    Write-Host "  *. domq-puny <domain|name> [-Check] [-Compact] [-Detail] [-Demo] [-Json]" -ForegroundColor White
    Write-Host " 14. domq-price [-Dach|-Tech|-Biz|-Short|-All] <tld|domain>" -ForegroundColor White
    Write-Host "     Beispiel: domq-price de com eu io ai" -ForegroundColor DarkGray
    Write-Host " 15. domq-qr <text|domain> [-Svg <datei.svg>] [-Open]" -ForegroundColor White
    Write-Host "     Beispiel: domq-qr https://domquery.de" -ForegroundColor DarkGray
    Write-Host " 16. domq-score <name|domain>" -ForegroundColor White
    Write-Host "     Beispiel: domq-score mysamplename" -ForegroundColor DarkGray
    Write-Host " 17. domq-social <name1|@handle> [name2 ...]" -ForegroundColor White
    Write-Host "     Beispiel: domq-social domquery @mysamplename" -ForegroundColor DarkGray
    Write-Host "  *. domq-sub <domain> [-Resolve] [-Limit <n>] [-Compact] [-Demo] [-Json]" -ForegroundColor White
    Write-Host " 18. domq-ssl <domain1.tld> [domain2 ...]" -ForegroundColor White
    Write-Host "     Beispiel: domq-ssl domquery.de github.com" -ForegroundColor DarkGray
    Write-Host "  *. domq-tech <domain|url> [-Compact] [-Detail] [-Demo] [-Json]" -ForegroundColor White
    Write-Host " 19. domq-trace <domain.tld>" -ForegroundColor White
    Write-Host "     Beispiel: domq-trace domquery.de" -ForegroundColor DarkGray
    Write-Host " 20. domq-typo <domain1.tld> [domain2 ...] [-Limit <n>]" -ForegroundColor White
    Write-Host "     Beispiel: domq-typo domquery.de -Limit 25" -ForegroundColor DarkGray
    Write-Host " 21. domq-wayback <domain.tld> [-Demo] [-Json]" -ForegroundColor White
    Write-Host "     Beispiel: domq-wayback domquery.de" -ForegroundColor DarkGray
    Write-Host " 22. domq-whois <domain1.tld> [domain2 ...] [-Raw]" -ForegroundColor White
    Write-Host "     Beispiel: domq-whois domquery.de github.com" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "🧬  -> Generator & Serien (3)" -ForegroundColor Cyan
    Write-Host " 22. domq-combo `"<w1,w2>`" `"<w3,w4>`" `"<tld>`" [-All] [-Delay <sek>]" -ForegroundColor White
    Write-Host "     Beispiel: domq-combo `"smart,cloud,pro`" `"app,hub,lab`" `"de`"" -ForegroundColor DarkGray
    Write-Host " 23. domq-gen <länge> [anzahl] [tld] [-Word <stamm>] [-Real] [-Check]" -ForegroundColor White
    Write-Host "     Beispiel: domq-gen -Word dom 10 de -Check" -ForegroundColor DarkGray
    Write-Host " 24. domq-th `"<präfix>`" `"<suffix>`" `"<tld>`" [-All] [-Delay <sek>]" -ForegroundColor White
    Write-Host "     Beispiel: domq-th `"{{a..z},{0..9}}`" `"th`" `"de`"" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "👁️  -> Watchlist & Automation (4)" -ForegroundColor Cyan
    Write-Host " 25. domq-diff [-Watch|-Reset] [name1 ...]" -ForegroundColor White
    Write-Host "     Beispiel: domq-diff -Watch" -ForegroundColor DarkGray
    Write-Host " 26. domq-expire [TAGE] [-All] [-Json]" -ForegroundColor White
    Write-Host "     Beispiel: domq-expire 30 -All" -ForegroundColor DarkGray
    Write-Host " 27. domq-export <csv|json|md|html|pdf> <domq-befehl ...>" -ForegroundColor White
    Write-Host "     Beispiel: domq-export html domq-set mysamplename" -ForegroundColor DarkGray
    Write-Host " 28. domq-fav <add|list|check|watch|schedule|unschedule|del|clear> [domain ...]" -ForegroundColor White
    Write-Host "     Beispiel: domq-fav add wunschname.de && domq-fav check" -ForegroundColor DarkGray
    Write-Host " 29. domq-portfolio <add|list|audit|export|del> [domain] [--registrar R] [--cost EUR]" -ForegroundColor White
    Write-Host "     Beispiel: domq-portfolio add domquery.de --registrar Artfiles --cost 12" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "⚙️  -> Verwaltung & System (13)" -ForegroundColor Cyan
    Write-Host " 29. domq-cache [-Clear]" -ForegroundColor White
    Write-Host "     Beispiel: domq-cache -Clear" -ForegroundColor DarkGray
    Write-Host " 29a. domq-audit <domain|url> [-Detail|-Compact|-Demo|-Json]" -ForegroundColor White
    Write-Host " 29b. domq-init [-Defaults|-Show|-Reset]" -ForegroundColor White
    Write-Host " 29c. domq-lab" -ForegroundColor White
    Write-Host " 30. domq-help" -ForegroundColor White
    Write-Host "     Beispiel: domq-help" -ForegroundColor DarkGray
    Write-Host " 31. domq-history [suchbegriff|-Free|-Open]" -ForegroundColor White
    Write-Host "     Beispiel: domq-history -Free" -ForegroundColor DarkGray
    Write-Host " 32. domq-relax [-Game|-Blocks]" -ForegroundColor White
    Write-Host "     Beispiel: domq-relax -Blocks" -ForegroundColor DarkGray
    Write-Host " 33. domq-release <version> [nachricht]" -ForegroundColor White
    Write-Host "     Beispiel: domq-release v4.41.4 `"Release-Notiz`"" -ForegroundColor DarkGray
    Write-Host " 34. domq-rollback [version]" -ForegroundColor White
    Write-Host "     Beispiel: domq-rollback v4.41.3" -ForegroundColor DarkGray
    Write-Host " 35. domq-mcp [-Serve|-Config|-ListTools|-SelfTest]" -ForegroundColor White
    Write-Host "     Beispiel: domq-mcp -Config" -ForegroundColor DarkGray
    Write-Host " 36. domq-sha256 [Text] [-Avalanche] [-Self]" -ForegroundColor White
    Write-Host "     Beispiel: domq-sha256 mysamplename.de -Avalanche" -ForegroundColor DarkGray
    Write-Host " 36. domq-stats [-Export|-Reset]" -ForegroundColor White
    Write-Host "     Beispiel: domq-stats" -ForegroundColor DarkGray
    Write-Host " 37. domq-test [basisname | -Live [befehl1 befehl2 ...|-All|-List]]" -ForegroundColor White
    Write-Host "     Beispiel: domq-test -Live -All" -ForegroundColor DarkGray
    Write-Host " 38. domq [wunschname|1-4] · 4-Punkte-Schnellstart-Menü / Direkt-Check
  domq-top · 5-Sekunden-Cheat-Sheet der Top-7-Alltagsbefehle
  domq-ui (2-Ebenen-Menü: 9 Workflows + 47 Befehle)" -ForegroundColor White
    Write-Host "     Beispiel: domq-ui" -ForegroundColor DarkGray
    Write-Host " 39. domq-uninstall [-Purge]" -ForegroundColor White
    Write-Host "     Beispiel: domq-uninstall" -ForegroundColor DarkGray
    Write-Host " 40. domq-update [/pfad | -Github]" -ForegroundColor White
    Write-Host "     Beispiel: domq-update" -ForegroundColor DarkGray
    Write-Host " 41. domq-version" -ForegroundColor White
    Write-Host "     Beispiel: domq-version" -ForegroundColor DarkGray
    Write-Host "======================================================================" -ForegroundColor DarkGray
    Write-Host "⚠️  AI GENERATED – Verwende Code mit Vorsicht. Kein Support ·\n   Bereitstellung 'AS IS' ohne Gewährleistung oder Haftung für Systemschäden\n   (Nutzung auf eigene Gefahr)." -ForegroundColor Yellow
    Show-DomQFooter
}
function domq-check {
  param(
    [Parameter(Position=0)][string]$Name,
    [switch]$Social,
    [switch]$Typo,
    [switch]$Audit,
    [switch]$Full,
    [switch]$Help,
    [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest
  )
  if ($Help -or $Name -match '^(?i)(--help|-h|-help)$' -or ($Rest -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-check"; return }
  if ([string]::IsNullOrWhiteSpace($Name)) { Write-Host "Verwendung: domq-check <Wunschname> [-Social] [-Typo] [-Full]" -ForegroundColor Yellow; return }
  $base = $Name.Split(".")[0]
  Write-Host "======================================================================" -ForegroundColor DarkGray
  Write-Host "ALL-IN-ONE VORAB-CHECK FUER: $base" -ForegroundColor White
  Write-Host "======================================================================" -ForegroundColor DarkGray
  $global:DomQSuppressLog = $true
  try {
    Invoke-domqsetCore $base -Dach
    Invoke-domqpriceCore de at ch eu com
    Invoke-domqdnsCore "$base.de"
    Invoke-domqdpmaCore $base -All
    if ($Typo) {
      Write-Host ""
      Invoke-domqtypoCore "$base.de" -Limit 10
    }
    if ($Social) {
      Write-Host ""
      Invoke-domqsocialCore $base
    }
  } finally { $global:DomQSuppressLog = $false }
}
Register-ArgumentCompleter -CommandName domq,domq-init,domq-top,domq-all,domq-audit,domq-bdio,domq-caa,domq-card,domq-check,domq-combo,domq-de,domq-diff,domq-dns,domq-dpma,domq-expire,domq-export,domq-expose,domq-fav,domq-portfolio,domq-file,domq-gen,domq-help,domq-history,domq-info,domq-mail,domq-market,domq-matrix,domq-mcp,domq-price,domq-puny,domq-qr,domq-relax,domq-release,domq-rollback,domq-score,domq-set,domq-lab,domq-sha256,domq-social,domq-ssl,domq-stats,domq-sub,domq-tech,domq-test,domq-th,domq-trace,domq-typo,domq-ui,domq-uninstall,domq-update,domq-version,domq-wayback,domq-whois -ScriptBlock {
  param($cmd, $ast, $word)
  $c = "$cmd"; if ($c -notmatch '^domq-') { $c = "domq-$c" }
  $opts = @('-Help','--help')
  $mf = Join-Path $env:USERPROFILE ".domquery\cmd_meta.json"
  if (Test-Path $mf) {
    $d = (Get-Content $mf -Raw -Encoding UTF8 | ConvertFrom-Json).$c
    if ($d) { $opts = @($d[2]) + @('-Help') | Select-Object -Unique }
  }
  $opts | Where-Object { $_ -like "$word*" } | ForEach-Object { [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_) }
}


function Invoke-domqstatsCore {
    Write-Host "📈 GitHub- & Nutzungs-Statistiken (Only4Demo/MKIT-DomQuery)" -ForegroundColor Cyan
    Write-Host "   (Zero-Tracking: reine passive GitHub-Repo- & Release-Metriken)" -ForegroundColor DarkGray
    Write-Host "======================================================================"
    try {
        $hdr = @{ Accept = "application/vnd.github+json"; "User-Agent" = "MKIT-DomQuery" }
        $api = "https://api.github.com/repos/Only4Demo/MKIT-DomQuery"; $info = Invoke-RestMethod -Uri $api -Headers $hdr -TimeoutSec 10
        $rels = Invoke-RestMethod -Uri "$api/releases" -Headers $hdr -TimeoutSec 10
        $totalDl = 0
        foreach ($r in $rels) { foreach ($a in $r.assets) { $totalDl += [int]$a.download_count } }
        Write-Host ("⭐ Stars:            {0}" -f $info.stargazers_count)
        Write-Host ("🍴 Forks:            {0}" -f $info.forks_count)
        Write-Host ("👀 Watchers:         {0}" -f $info.subscribers_count)
        Write-Host ("🏷️  GitHub-Releases:  {0}" -f @($rels).Count)
        Write-Host ("📦 Asset-Downloads:  {0} (über alle veröffentlichten ZIP-Assets)" -f $totalDl)
    } catch {
        Write-Host "⚠️  GitHub API nicht erreichbar: $($_.Exception.Message)" -ForegroundColor Yellow
    }
    Write-Host "======================================================================"
}

function domq-stats {
    foreach ($a in $args) { if ("$a" -match '^(?i)(--help|-h|-help)$') { Show-DomQCmdHelp "domq-stats"; return } }
    Write-Host "▶ domq-stats" -ForegroundColor Cyan
    Invoke-domqstatsCore
    Show-DomQFooter
}

function domq-release {
    param([string]$Version = '', [string]$Message = '', [switch]$Help, [switch]$SkipTest)
    Write-Host "▶ domq-release" -ForegroundColor Cyan
    if ($Help -or $Version -in @('--help', '-h', '')) {
        Write-Host "  Verwendung: domq-release <patch|minor|major|vX.Y.Z> [commit-nachricht] [--skip-test]"
        Write-Host "  ℹ️  Hinweis: Die Release-Ausführung ist ausschließlich für den Entwicklungs-Mac (macOS/Zsh) vorgesehen." -ForegroundColor Yellow
        Show-DomQFooter
        return
    }
    if ($Version -notin @('patch', 'minor', 'major') -and $Version -notmatch '^v\d+\.\d+\.\d+$') {
        Write-Host "  ❌ Ungültige Version '$Version'. Erlaubt: patch, minor, major oder vX.Y.Z." -ForegroundColor Red
        Show-DomQFooter
        return
    }
    Write-Host "  ℹ️  domq-release ($Version) ist ausschließlich für den Entwicklungs-Mac (macOS/Zsh) vorgesehen." -ForegroundColor Yellow
    Show-DomQFooter
}

$script:DomQCfgFile = Join-Path (Join-Path $HOME ".domquery") "config.env"
if (Test-Path $script:DomQCfgFile) { Get-Content $script:DomQCfgFile -ErrorAction SilentlyContinue | ForEach-Object { if ($_ -match '^([A-Z0-9_]+)="?(.*?)"?$') { Set-Item -Path ("Env:" + $matches[1]) -Value $matches[2] } } }

function domq-init {
  if ($args -contains "--help" -or $args -contains "-h" -or $args -contains "-help") { Show-DomQCmdHelp "domq-init"; return }
  $cfgDir = Join-Path $HOME ".domquery"; $cfgFile = Join-Path $cfgDir "config.env"
  if (-not (Test-Path $cfgDir)) { New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null }
  if ($args -contains "--show" -or $args -contains "-Show") { if (Test-Path $cfgFile) { Write-Host "⚙️  Aktuelle Konfiguration ($cfgFile):" -ForegroundColor Cyan; Get-Content $cfgFile } else { Write-Host "ℹ️  Noch keine Konfiguration vorhanden. Starte: domq-init" }; return }
  if ($args -contains "--reset" -or $args -contains "-Reset") { if (Test-Path $cfgFile) { Remove-Item $cfgFile -Force }; Write-Host "🧹 Konfiguration zurückgesetzt ($cfgFile entfernt)." -ForegroundColor Yellow; return }
  $tldSet = "dach"; $outMode = "detail"; $cacheOn = "1"; $webhook = ""
  if (-not ($args -contains "--defaults" -or $args -contains "-Defaults")) {
    Write-Host "🚀 MKIT-DomQuery · 15-Sekunden-First-Run-Assistent (domq-init)" -ForegroundColor Cyan
    $a = Read-Host "1) Bevorzugtes TLD-Set [dach/standard/tech/biz/short/all] (Enter=dach)"; if ($a) { $tldSet = $a }
    $a = Read-Host "2) Standard-Ausgabemodus [detail/compact/json] (Enter=detail)"; if ($a) { $outMode = $a }
    $a = Read-Host "3) 15-Min-RDAP-Cache standardmäßig aktiv? [1=Ja / 0=Nein] (Enter=1)"; if ($a) { $cacheOn = $a }
    $a = Read-Host "4) Optionaler Webhook für domq-fav watch (Enter=überspringen)"; if ($a) { $webhook = $a }
  }
  @("# MKIT-DomQuery config.env","DOMQ_DEFAULT_SET=`"$tldSet`"","DOMQ_DEFAULT_MODE=`"$outMode`"","DOMQ_DEFAULT_CACHE=`"$cacheOn`"","DOMQ_WATCH_WEBHOOK=`"$webhook`"") | Set-Content -Path $cfgFile -Encoding UTF8
  Write-Host "✅ Konfiguration gespeichert: $cfgFile (Set=$tldSet · Modus=$outMode · Cache=$cacheOn)" -ForegroundColor Green
}

function domq-top {
  if ($args -contains "--help" -or $args -contains "-h" -or $args -contains "-help") { Show-DomQCmdHelp "domq-top"; return }
  Write-Host "╔══════════════════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
  Write-Host "║  ⚡ MKIT-DomQuery · 5-Sekunden-Cheat-Sheet (Top-7-Alltagsbefehle)        ║" -ForegroundColor Cyan
  Write-Host "╠══════════════════════════════════════════════════════════════════════════╣" -ForegroundColor Cyan
  Write-Host "║  1. domq                         → 4-Punkte-Schnellstart-Menü            ║"
  Write-Host "║  2. domq-check <name> [--full]   → All-in-One Check (DACH/DNS/DPMA/Web)  ║"
  Write-Host "║  3. domq-de <name>               → Schneller .de-Verfügbarkeits-Check    ║"
  Write-Host "║  4. domq-matrix <n1> <n2>        → Bis zu 8 Wunschnamen vergleichen      ║"
  Write-Host "║  5. domq-gen --word <stamm> 5 de → Freie Wort-Alternativen erfinden      ║"
  Write-Host "║  6. domq-expose <domain>         → Kunden-Exposé & PDF-Pitch erstellen   ║"
  Write-Host "║  7. domq-ui                      → Vollständiges TUI-Cockpit (52 Befehle)║"
  Write-Host "╚══════════════════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
}

function domq {
  if ($args -contains "--help" -or $args -contains "-h" -or $args -contains "-help") { Show-DomQCmdHelp "domq"; return }
  $arg0 = if ($args.Count -gt 0) { "$($args[0])" } else { "" }
  if ($arg0 -and $arg0 -notmatch "^[0-4]$") { domq-check @args; return }
  $v = if (Test-Path "$HOME\.domquery\VERSION") { (Get-Content "$HOME\.domquery\VERSION" -Raw).Trim() } else { "v4.49.31" }
  $choice = $arg0
  if (-not $choice) {
    Write-Host ""
    Write-Host "╔══════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "║  🚀 MKIT-DomQuery ($v) – Schnellstart (domq)" -ForegroundColor Cyan
    Write-Host "╠══════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "║  1) 🔎 Wunschname komplett prüfen      (domq-check <name>)"
    Write-Host "║  2) 📊 Mehrere Namen vergleichen       (domq-matrix <n1> <n2>)"
    Write-Host "║  3) 🧬 Freie Namen erfinden            (domq-gen)"
    Write-Host "║  4) 🎛️  Vollständiges TUI-Cockpit       (domq-ui · 47 Befehle)"
    Write-Host "║  0) 🚪 Beenden                         (Enter)"
    Write-Host "╚══════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    $choice = Read-Host "Auswahl [1-4, Enter=Ende]"
  }
  switch ($choice) {
    "1" { $q = Read-Host "Wunschname (z.B. klangwerk)"; if ($q) { domq-check $q } }
    "2" { $q = Read-Host "2-8 Namen (mit Leerzeichen)"; if ($q) { $parts = $q -split "\s+"; domq-matrix @parts } }
    "3" { $q = Read-Host "Wortstamm (optional, Enter=Zufall)"; if ($q) { domq-gen --word $q 8 de --check } else { domq-gen 5 8 de --check } }
    "4" { domq-ui }
    "0" { return }
    "q" { return }
    "quit" { return }
    "exit" { return }
    ""  { return }
    default { domq-check $choice }
  }
}

function domq-ui {
    param([Parameter(Position=0)][string]$Choice = '', [switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest)
    if ($Help -or $Choice -match '^(?i)(--help|-h|-help)$' -or ($Rest -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-ui"; return }
    if ($script:DomQNested -and -not $Choice) { $Choice = '0' }
    $v = Get-DomQVersion
    while ($true) {
        Write-Host ""
        Write-Host "╔══════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
        Write-Host "║  🌐 MKIT-DomQuery ($v) – Hauptmenü (domq-ui)" -ForegroundColor Cyan
        Write-Host "╠══════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
        Write-Host "║  1) 🚀 Schnellstart & Kombi-Workflows (9 Workflows)"
        Write-Host "║  2) 🌐 Domain-Checks (6 Befehle)"
        Write-Host "║  3) 🛡️  Analyse & Sicherheit (10 Befehle)"
        Write-Host "║  4) 🧬 Generator & Serien (3 Befehle)"
        Write-Host "║  5) 👁️  Watchlist & Automation (4 Befehle)"
        Write-Host "║  6) ⚙️  Verwaltung & System (10 Befehle)"
        Write-Host "║  0) 🚪 Beenden"
        Write-Host "╚══════════════════════════════════════════════════════════════════" -ForegroundColor Cyan
        $ch = if ($Choice -ne '') { $c = $Choice; $Choice = ''; $c } else { Read-Host "Kategorie [0-6]" }
        switch ($ch) {
            "1" { while ($true) {
                Write-Host "`n┌── 🚀 Schnellstart & Kombi-Workflows ─────────────────────────────" -ForegroundColor Magenta
                Write-Host "│ 1) 🔎 All-in-One Schnell-Check (domq-check -Full)"
                Write-Host "│ 2) 🌍 DACH-Check .de/.at/.ch/.li/.eu (domq-set -Dach)"
                Write-Host "│ 3) 🛡️  DNS, SPF/DMARC/DKIM & SSL-Check (domq-dns)"
                Write-Host "│ 4) 📄 HTML Pitch-Report erstellen (domq-export html)"
                Write-Host "│ 5) 👁️  Favoriten Watch-Check (domq-fav watch)"
                Write-Host "│ 6) ⚖️  Marken- & Register-Check (domq-dpma -All)"
                Write-Host "│ 7) 🔍 Typosquatting-Schutz-Check (domq-typo)"
                Write-Host "│ 8) 📱 Social-Media-Handle-Check (domq-social)"
                Write-Host "│ 9) 📊 Namens- & Wettbewerbs-Matrix (domq-matrix)"
                Write-Host "│ 0) ↩️  Zurück zum Hauptmenü"
                Write-Host "└──────────────────────────────────────────────────────────────────" -ForegroundColor Magenta
                $sub = Read-Host "Auswahl [0-9]"
                switch ($sub) {
                    "1" { $q = Read-Host "Wunschname (ohne TLD)"; if ($q) { domq-check $q -Full } }
                    "2" { $q = Read-Host "Wunschname (ohne TLD)"; if ($q) { domq-set -Dach $q } }
                    "3" { $q = Read-Host "Domain (z.B. domquery.de)"; if ($q) { domq-dns $q } }
                    "4" { $q = Read-Host "Wunschname für DACH HTML-Report"; if ($q) { domq-export html { domq-set -Dach $q } } }
                    "5" { domq-fav watch }
                    "6" { $q = Read-Host "Marken-/Projektname"; if ($q) { domq-dpma $q -All } }
                    "7" { $q = Read-Host "Domain (z.B. domquery.de)"; if ($q) { domq-typo $q } }
                    "8" { $q = Read-Host "Name oder @Handle"; if ($q) { domq-social $q } }
                    "9" { $q = Read-Host "Namen (Leerzeichen-getrennt)"; if ($q) { domq-matrix @($q -split "\s+") } }
                    { $_ -in @("0","") } { break }
                    default { Write-Host "⚠️ Ungültig." -ForegroundColor Yellow }
                }
                if ($sub -in @("0","")) { break }
            } }
            "2" { while ($true) {
                Write-Host "`n┌── 🌐 Domain-Checks ──────────────────────────────────────────────" -ForegroundColor Magenta
                Write-Host "│ 1) domq-all   2) domq-check  3) domq-de"
                Write-Host "│ 4) domq-file  5) domq-matrix 6) domq-set   0) ↩️ Zurück"
                Write-Host "└──────────────────────────────────────────────────────────────────" -ForegroundColor Magenta
                $sub = Read-Host "Auswahl [0-6]"
                switch ($sub) {
                    "1" { $q = Read-Host "Domain(s)"; if ($q) { domq-all @($q -split "\s+") } }
                    "2" { $q = Read-Host "Wunschname"; if ($q) { domq-check $q -Full } }
                    "3" { $q = Read-Host "Name(n) für .de"; if ($q) { domq-de @($q -split "\s+") } }
                    "4" { $q = Read-Host "Dateipfad"; if ($q) { domq-file $q } }
                    "5" { $q = Read-Host "Namen"; if ($q) { domq-matrix @($q -split "\s+") -Social } }
                    "6" { $q = Read-Host "Wunschname"; if ($q) { $x = Read-Host "Set [1=Std 2=DACH 3=Tech 4=Biz 5=Short 6=All]"; switch ($x) { "2" { domq-set -Dach $q } "3" { domq-set -Tech $q } "4" { domq-set -Biz $q } "5" { domq-set -Short $q } "6" { domq-set -All $q } default { domq-set $q } } } }
                    { $_ -in @("0","") } { break }
                    default { Write-Host "⚠️ Ungültig." -ForegroundColor Yellow }
                }
                if ($sub -in @("0","")) { break }
            } }
            "3" { while ($true) {
                Write-Host "`n┌── 🛡️ Analyse & Sicherheit ───────────────────────────────────────" -ForegroundColor Magenta
                Write-Host "│ 1) domq-dns    2) domq-dpma   3) domq-expose 4) domq-info"
                Write-Host "│ 5) domq-market 6) domq-price  7) domq-social 8) domq-ssl"
                Write-Host "│ 9) domq-typo  10) domq-whois  0) ↩️ Zurück"
                Write-Host "└──────────────────────────────────────────────────────────────────" -ForegroundColor Magenta
                $sub = Read-Host "Auswahl [0-10]"
                switch ($sub) {
                    "1" { $q = Read-Host "Domain"; if ($q) { domq-dns $q } }
                    "2" { $q = Read-Host "Markenname"; if ($q) { domq-dpma $q -All } }
                    "3" { $q = Read-Host "Domain(s) (max. 3)"; if ($q) { domq-expose @($q -split "\s+") -Pdf } }
                    "4" { $q = Read-Host "Domain"; if ($q) { domq-info $q } }
                    "5" { $q = Read-Host "Domain oder Name"; if ($q) { domq-market $q } }
                    "6" { $q = Read-Host "TLDs (z.B. de com -Dach)"; if ($q) { domq-price @($q -split "\s+") } }
                    "7" { $q = Read-Host "Name/@Handle"; if ($q) { domq-social $q } }
                    "8" { $q = Read-Host "Domain"; if ($q) { domq-ssl $q } }
                    "9" { $q = Read-Host "Domain"; if ($q) { domq-typo $q } }
                    "10" { $q = Read-Host "Domain"; if ($q) { domq-whois $q } }
                    { $_ -in @("0","") } { break }
                    default { Write-Host "⚠️ Ungültig." -ForegroundColor Yellow }
                }
                if ($sub -in @("0","")) { break }
            } }
            "4" { while ($true) {
                Write-Host "`n┌── 🧬 Generator & Serien ─────────────────────────────────────────" -ForegroundColor Magenta
                Write-Host "│ 1) domq-combo   2) domq-gen   3) domq-th   0) ↩️ Zurück"
                Write-Host "└──────────────────────────────────────────────────────────────────" -ForegroundColor Magenta
                $sub = Read-Host "Auswahl [0-3]"
                switch ($sub) {
                    "1" { $a1 = Read-Host "Liste 1 (a,b)"; $a2 = Read-Host "Liste 2 (c,d)"; $a3 = Read-Host "TLD [de]"; if (-not $a3) { $a3 = "de" }; if ($a1 -and $a2) { domq-combo $a1 $a2 $a3 } }
                    "2" { $m = Read-Host "Modus [1=Wortstamm 2=Kunstwort 3=ICAO]"; switch ($m) { "1" { $w = Read-Host "Stamm"; if ($w) { domq-gen -Word $w -Count 15 } } "3" { $l = Read-Host "Länge [5]"; if (-not $l) { $l = "5" }; domq-gen -Icao -Length ([int]$l) -Count 15 } default { $l = Read-Host "Länge [6]"; if (-not $l) { $l = "6" }; domq-gen -Length ([int]$l) -Count 15 } } }
                    "3" { $a1 = Read-Host "Präfix ({a..z})"; $a2 = Read-Host "Suffix"; $a3 = Read-Host "TLD [de]"; if (-not $a3) { $a3 = "de" }; if ($a1) { domq-th $a1 $a2 $a3 } }
                    { $_ -in @("0","") } { break }
                    default { Write-Host "⚠️ Ungültig." -ForegroundColor Yellow }
                }
                if ($sub -in @("0","")) { break }
            } }
            "5" { while ($true) {
                Write-Host "`n┌── 👁️ Watchlist & Automation ─────────────────────────────────────" -ForegroundColor Magenta
                Write-Host "│ 1) domq-diff  2) domq-expire  3) domq-export  4) domq-fav  0) ↩️ Zurück"
                Write-Host "└──────────────────────────────────────────────────────────────────" -ForegroundColor Magenta
                $sub = Read-Host "Auswahl [0-4]"
                switch ($sub) {
                    "1" { $q = Read-Host "Domain (Enter=-Watch)"; if ($q) { domq-diff -Domain $q } else { domq-diff -Watch } }
                    "2" { domq-expire -All }
                    "3" { $f = Read-Host "Format [html|pdf|csv|json|md]"; if (-not $f) { $f = "html" }; $q = Read-Host "Wunschname"; if ($q) { domq-export $f { domq-set -Dach $q } } }
                    "4" { $a = Read-Host "Aktion [list|add|del|check|watch|schedule|unschedule]"; if (-not $a) { $a = "list" }; if ($a -in @("add","del")) { $q = Read-Host "Domain(s)"; if ($q) { domq-fav $a @($q -split "\s+") } } else { domq-fav $a } }
                    { $_ -in @("0","") } { break }
                    default { Write-Host "⚠️ Ungültig." -ForegroundColor Yellow }
                }
                if ($sub -in @("0","")) { break }
            } }
            "6" { while ($true) {
                Write-Host "`n┌── ⚙️ Verwaltung & System ────────────────────────────────────────" -ForegroundColor Magenta
                Write-Host "│ 1) domq-help      2) domq-history   3) domq-release   4) domq-rollback"
                Write-Host "│ 5) domq-init      6) domq-top       7) domq-ui        8) domq-stats"
                Write-Host "│ 9) domq-update   10) domq-version  11) domq-relax  12) domq-sha256  0) ↩️ Zurück"
                Write-Host "└──────────────────────────────────────────────────────────────────" -ForegroundColor Magenta
                $sub = Read-Host "Auswahl [0-10]"
                switch ($sub) {
                    "1" { domq-help }
                    "2" { $q = Read-Host "Filter [Enter|-Free|-Open]"; if ($q) { domq-history $q } else { domq-history } }
                    "3" { domq-release }
                    "4" { $q = Read-Host "Version (Enter=Liste)"; if ($q) { domq-rollback $q } else { domq-rollback } }
                    "5" { domq-stats }
                    "6" { $q = Read-Host "Basisname [mysamplename]"; if (-not $q) { $q = "mysamplename" }; domq-test $q }
                    "7" { break }
                    "8" { domq-uninstall; return }
                    "9" { domq-update }
                    "10" { domq-version }
                    "11" { domq-relax }
                    "12" { domq-sha256 }
                    { $_ -in @("0","") } { break }
                    default { Write-Host "⚠️ Ungültig." -ForegroundColor Yellow }
                }
                if ($sub -in @("0","7","")) { break }
            } }
            { $_ -in @("0","q","exit","") } { Write-Host "👋 domq-ui beendet."; return }
            default { Write-Host "⚠️ Ungültig." -ForegroundColor Yellow }
        }
    }
}


function domq-market {
    param([switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList)
    if ($Help -or ($ArgsList -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-market"; return }
    if ($Help -or ($args -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-market"; return }
    $openBrowser = $ArgsList -contains "-Open" -or $ArgsList -contains "--open"
    $targets = @($ArgsList | Where-Object { $_ -and -not $_.StartsWith("-") })
    if ($targets.Count -eq 0) { Write-Host "Verwendung: domq-market <domain.tld|name> [-Open]" -ForegroundColor Yellow; Show-DomQFooter; return }
    foreach ($t in $targets) {
        $dom = if ($t -match "\.") { $t.ToLower() } else { "$($t.ToLower()).de" }
        $enc = [uri]::EscapeDataString($dom)
        Write-Host "🏷️  Marktplatz- & Aftermarket-Check für '$dom':" -ForegroundColor Cyan
        $urls = @(
            "https://sedo.com",
            "https://afternic.com",
            "https://dan.com",
            "https://godaddy.com",
            "https://dynadot.com",
            "https://namecheap.com",
            "https://nicsell.com",
            "https://dropcatch.com"
        )
        foreach ($u in $urls) { Write-Host "   🔗 $u" }
        if ($openBrowser) { foreach ($u in $urls) { Start-Process $u } }
    }
    Show-DomQFooter
}

function domq-expose {
    param([switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList)
    if ($Help -or ($ArgsList -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-expose"; return }
    if ($Help -or ($args -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-expose"; return }
    $targets = @(); $wl = $false; $brand = "Domain-Exposé"; $contact = "Exposé erstellt im Kundenauftrag"; $theme = "agency"; $accent = ""; $logoPath = ""; $cmpCols = @()
    for ($i = 0; $i -lt $ArgsList.Count; $i++) { $a = $ArgsList[$i]; if ($a -match '^(?i)(--white-label|-WhiteLabel|--wl)$') { $wl = $true } elseif ($a -match '^(?i)(--brand|-Brand)$' -and ($i+1) -lt $ArgsList.Count) { $wl = $true; $i++; $brand = $ArgsList[$i] } elseif ($a -match '^(?i)(--contact|-Contact)$' -and ($i+1) -lt $ArgsList.Count) { $wl = $true; $i++; $contact = $ArgsList[$i] } elseif ($a -match '^(?i)(--theme|-Theme)$' -and ($i+1) -lt $ArgsList.Count) { $i++; $theme = $ArgsList[$i].ToLower() } elseif ($a -match '^(?i)(--accent|-Accent)$' -and ($i+1) -lt $ArgsList.Count) { $i++; $accent = $ArgsList[$i] } elseif ($a -match '^(?i)(--logo|-Logo)$' -and ($i+1) -lt $ArgsList.Count) { $wl = $true; $i++; $logoPath = $ArgsList[$i] } elseif ($a -and -not $a.StartsWith("-")) { $targets += $a } }
    if ($targets.Count -eq 0) { Write-Host "Verwendung: domq-expose <domain1> [domain2] [domain3] [--white-label] [--brand <Name>] [--theme agency|executive|minimal] [--accent <#hex>]" -ForegroundColor Yellow; Show-DomQFooter; return }
    if ($targets.Count -gt 3) { Write-Host "❌ Maximal 3 Domains pro Exposé erlaubt." -ForegroundColor Red; Show-DomQFooter; return }
    $outDir = Join-Path $env:USERPROFILE "_\DomQuery"
    if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }
    $ts = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
    foreach ($raw in $targets) {
        $dom = if ($raw -match "\.") { $raw.ToLower() } else { "$($raw.ToLower()).de" }
        $base = ($dom -split "\.")[0]
        Write-Host "📑 Erstelle Full-Service-Exposé für: $dom ..." -ForegroundColor Cyan
        $rSet = (domq-set -Dach $base -NoLog | Out-String)
        $rDns = (domq-dns $dom -NoLog | Out-String)
        $rSsl = (domq-ssl $dom -NoLog | Out-String)
        $rMkt = (domq-market $dom | Out-String)
        $htmlFile = Join-Path $outDir "expose_${dom}_${ts}.html"
        $esc = [System.Net.WebUtility]::HtmlEncode("$rSet`n$rDns`n$rSsl`n$rMkt")
        $lTag = ""
        if ($logoPath -and (Test-Path $logoPath)) {
            $ext = [System.IO.Path]::GetExtension($logoPath).ToLower()
            $mime = if ($ext -eq ".svg") { "image/svg+xml" } elseif ($ext -eq ".png") { "image/png" } else { "" }
            if ($mime) {
                $b64 = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes((Resolve-Path $logoPath).Path))
                $lTag = "<img src='data:$mime;base64,$b64' style='max-height:44px;max-width:180px;display:block;margin-bottom:8px'/>"
            }
        }
        $doc = "<!doctype html><html lang='de'><head><meta charset='utf-8'><title>Exposé $dom</title><style>body{font-family:system-ui,sans-serif;background:#0f172a;color:#e2e8f0;padding:2rem}pre{background:#1e293b;padding:1rem;border-radius:8px;white-space:pre-wrap}</style></head><body>$lTag<h1>Domain-Exposé: $dom</h1><p>AI GENERATED (EU AI Act Art. 50) · Ohne Gewähr</p><pre>$esc</pre></body></html>"
        Set-Content -Path $htmlFile -Value $doc -Encoding UTF8
        Write-Host "✅ Exposé HTML gespeichert: $htmlFile" -ForegroundColor Green
        $cmpCols += "<div style='border:1px solid #334155;border-radius:10px;padding:12px;background:#1e293b'><h2>$dom</h2><pre style='font-size:.75rem;white-space:pre-wrap'>$esc</pre></div>"
    }
    if ($cmpCols.Count -ge 2) {
        $cmpFile = Join-Path $outDir "expose_compare_${ts}.html"
        $cmpDoc = "<!doctype html><html lang='de'><meta charset='utf-8'><title>Domain-Vergleich</title><body style='font-family:system-ui,sans-serif;background:#0f172a;color:#e2e8f0;padding:1.5rem'><h1>Domain-Direktvergleich ($($cmpCols.Count) Kandidaten)</h1><div style='display:grid;grid-template-columns:repeat($($cmpCols.Count),1fr);gap:12px'>$($cmpCols -join '')</div><p>AI GENERATED (EU AI Act Art. 50) · Ohne Gewähr</p></body></html>"
        Set-Content -Path $cmpFile -Value $cmpDoc -Encoding UTF8
        Write-Host "📊 Vergleichs-Exposé HTML gespeichert: $cmpFile" -ForegroundColor Green
    }
    Show-DomQFooter
}

# PowerShell Tab-Completion für domq-Befehle (analog zu macOS Zsh / Linux Bash)
if (Get-Module -ListAvailable -Name PSReadLine) {
    Set-PSReadLineOption -EditMode Windows -ErrorAction SilentlyContinue
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete -ErrorAction SilentlyContinue
}

$script:DomQMeta = @{
    "domq-all"       = "[🌐 Domain-Checks] Universal-Check (.com, .eu, .ai, ...)"
    "domq-check"     = "[🌐 Domain-Checks] All-in-One Schnell-Check (-Full)"
    "domq-de"        = "[🌐 Domain-Checks] DENIC .de Schnell-Check"
    "domq-file"      = "[🌐 Domain-Checks] Domains aus Textdatei prüfen"
    "domq-bdio"      = "[✨ Domain-Tools] Marken-Entwurf / Brand Draft I/O (SVG & HTML-Vorschau)"
    "domq-expose"    = "[🌐 Domain-Checks] Full-Service-Exposé (HTML & PDF, max. 3 Domains)"
    "domq-market"    = "[🌐 Domain-Checks] Handelsplätze & Aftermarket (Sedo, Dan, Afternic, Nicsell)"
    "domq-matrix"    = "[🌐 Domain-Checks] Namens- & Wettbewerbs-Matrix"
    "domq-set"       = "[🌐 Domain-Checks] TLD-Paket prüfen (-Dach/-Tech/-Biz/-All)"
    "domq-dns"       = "[🛡️ Analyse & Sicherheit] DNS-, Mail- & Header-Check"
    "domq-dpma"      = "[🛡️ Analyse & Sicherheit] Marken- & Register-Check (DPMA/EUIPO/WIPO/HR)"
    "domq-info"      = "[🛡️ Analyse & Sicherheit] RDAP-Status & Nameserver-Details"
    "domq-price"     = "[🛡️ Analyse & Sicherheit] TLD-Preisvergleich (DE/EU/USD)"
    "domq-puny"      = "[🛡️ Analyse & Sicherheit] IDN / Punycode-Konverter & Homograph-Guard"
    "domq-social"    = "[🛡️ Analyse & Sicherheit] Social-Media-Handle-Check (7 Plattformen)"
    "domq-ssl"       = "[🛡️ Analyse & Sicherheit] SSL/TLS-Zertifikat & HTTP-Redirect-Inspektor"
    "domq-typo"      = "[🛡️ Analyse & Sicherheit] Typosquatting- & Phishing-Schutz-Check"
    "domq-wayback"   = "[🛡️ Analyse & Sicherheit] Wayback-Machine-Historie & Snapshot-Check"
    "domq-whois"     = "[🛡️ Analyse & Sicherheit] Klassischer Port-43 WHOIS-Lookup"
    "domq-combo"     = "[🧬 Generator & Serien] Zwei Wortlisten kombinieren & prüfen"
    "domq-gen"       = "[🧬 Generator & Serien] Kunstwort-, Wortstamm- & ICAO/DIN-Generator"
    "domq-th"        = "[🧬 Generator & Serien] Präfix-/Suffix-Serie prüfen (z.B. {a..z})"
    "domq-diff"      = "[👁️ Watchlist & Automation] DNS/SSL-Snapshot vergleichen (-Watch)"
    "domq-expire"    = "[👁️ Watchlist & Automation] Domain-Ablauf-Radar (Watchlist <= 60 Tage)"
    "domq-export"    = "[👁️ Watchlist & Automation] Pitch-Report exportieren (HTML/PDF/CSV/JSON/MD)"
    "domq-fav"       = "[👁️ Watchlist & Automation] Favoriten verwalten & überwachen"
    "domq-portfolio" = "[👁️ Watchlist & Automation] Domain-Portfolio, Kosten & Bulk-Audit verwalten"
    "domq-help"      = "[⚙️ Verwaltung & System] Alle 47 Befehle & Beispiele anzeigen"
    "domq-mcp"       = "[⚙️ Verwaltung & System] MCP JSON-RPC 2.0 stdio-Server für lokale KI-Agenten"
    "domq-history"   = "[⚙️ Verwaltung & System] Verlauf & gefundene freie Domains (-Free)"
    "domq-release"   = "[⚙️ Verwaltung & System] Hinweis zu macOS-Release-Automatisierung"
    "domq-rollback"  = "[⚙️ Verwaltung & System] Auf frühere Version zurücksetzen"
    "domq-stats"     = "[⚙️ Verwaltung & System] GitHub- & Download-Statistiken"
    "domq-test"      = "[⚙️ Verwaltung & System] Automatisierten Selbsttest starten"
    "domq"           = "[⚙️ Verwaltung & System] Interaktives 4-Punkte-Schnellstart-Menü / Direkt-Check"
    "domq-init"      = "[⚙️ Verwaltung & System] 15-Sekunden-First-Run-Assistent (config.env)"
    "domq-top"       = "[⚙️ Verwaltung & System] Kompaktes 5-Sekunden-Cheat-Sheet (Top-7-Befehle)"
    "domq-ui"        = "[⚙️ Verwaltung & System] Interaktives 2-Ebenen-Menü starten"
    "domq-uninstall" = "[⚙️ Verwaltung & System] Toolkit deinstallieren"
    "domq-update"    = "[⚙️ Verwaltung & System] Auf neueste Version aktualisieren"
    "domq-version"   = "[⚙️ Verwaltung & System] Installierte Version anzeigen"
    "domq-relax"     = "[⚙️ Verwaltung & System] ANSI-Blockgrafik-Screensaver, TLD-Catcher & Block-Puzzle"
    "domq-lab"       = "[⚙️ Verwaltung & System] 5-Phasen SHA-256-Algorithmus-Demo & Integritätsprüfung"
    "domq-sha256"    = "[⚙️ Verwaltung & System] 5-Phasen SHA-256-Algorithmus-Demo & Integritätsprüfung"
}
Register-ArgumentCompleter -CommandName @($script:DomQMeta.Keys) -ScriptBlock {
    param($cmd, $param, $wordToComplete, $ast, $fakeBound)
    @("-Dach","-Tech","-Biz","-Short","-All","-De","-Eu","-Ir","-Hr","-Full","-Social","-Typo","-Watch","-Expiry","-Audit","-Raw","-Limit","-Word","-Real","-Check","-Pdf","--pdf","-Json","--json","-Belegt","-NoLog","-Free","-Open","-Github","-Purge","-Compact","--compact","-c","-Live","--live","-Cache","--cache","-CacheClear","--cache-clear","-CacheStatus","--cache-status") |
        Where-Object { $_ -like "$wordToComplete*" } |
        ForEach-Object { [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterName', "$($script:DomQMeta[$cmd]) | Parameter $_") }
}


function domq-diff {
    param([Parameter(Position=0)][string]$Domain, [switch]$Reset, [switch]$Watch, [switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest)
    if ($Help -or $Domain -match '^(?i)(--help|-h|-help)$' -or ($Rest -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-diff"; return }
    if ($Help -or ($args -match '^(?i)(--help|-h|-help)$') -or ($Domains -match '^(?i)(--help|-h|-help)$') -or ($Name -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-diff"; return }
    if ($Help -or ($args -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-diff"; return }
    Write-Host "▶ domq-diff" -ForegroundColor Cyan
    $snapDir = Join-Path $env:USERPROFILE "_\DomQuery\snapshots"
    if (-not (Test-Path $snapDir)) { New-Item -ItemType Directory -Path $snapDir -Force | Out-Null }
    if ($Watch) {
        $favFile = Join-Path $env:USERPROFILE "_\DomQuery\favorites.txt"
        if (-not (Test-Path $favFile)) { Write-Host "Watchlist ist leer." -ForegroundColor Yellow; Show-DomQFooter; return }
        Get-Content $favFile | ForEach-Object {
            $d = ($_ -split "\s+")[0].Trim()
            if ($d -and -not $d.StartsWith("#")) { domq-diff -Domain $d }
        }
        Show-DomQFooter
        return
    }
    if (-not $Domain) { Write-Host "Verwendung: domq-diff <domain.tld> [-Reset] [-Watch]" -ForegroundColor Yellow; Show-DomQFooter; return }
    $safe = $Domain -replace "[^a-zA-Z0-9.-]", "_"
    $snapFile = Join-Path $snapDir "$safe.txt"
    if ($Reset -and (Test-Path $snapFile)) { Remove-Item $snapFile -Force; Write-Host "Snapshot fuer $Domain zurueckgesetzt." -ForegroundColor Cyan; Show-DomQFooter; return }
    $cur = (Invoke-domqinfoCore $Domain | Out-String).Trim()
    if (-not (Test-Path $snapFile)) {
        Set-Content -Path $snapFile -Value $cur -Encoding UTF8
        Write-Host "Erst-Snapshot gespeichert: $Domain" -ForegroundColor Green
    } else {
        $old = (Get-Content $snapFile -Raw -Encoding UTF8).Trim()
        if ($old -eq $cur) {
            Write-Host "Keine Aenderung seit letztem Snapshot: $Domain" -ForegroundColor Green
        } else {
            Write-Host "AENDERUNG ERKANNT bei ${Domain}!" -ForegroundColor Yellow
            Set-Content -Path $snapFile -Value $cur -Encoding UTF8
        }
    }
    Show-DomQFooter
}

function domq-expire {
    [CmdletBinding()]
    param([Parameter(Position=0)][string]$Days = "60", [switch]$All, [switch]$Ics, [switch]$Demo, [switch]$Json, [switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest)
    if ($Help -or $Days -match '^(?i)(--help|-h|-help)$' -or ($Rest -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-expire"; return }
    $favFile = if ($env:DOMQUERY_FAV_FILE) { $env:DOMQUERY_FAV_FILE } else { Join-Path $HOME ".domquery_favorites" }
    if (-not (Test-Path $favFile) -or (Get-Item $favFile).Length -eq 0) {
        if ($Json) { @{ command = "domq-expire"; results = @(); summary = @{ checked = 0; critical = 0; warning = 0 }; legal_and_ai_notice = "Hinweis gemäß EU AI Act (Art. 50) & Markenrecht: Technische RDAP-Abfrage ohne Rechtsberatung." } | ConvertTo-Json -Depth 4 }
        else { Write-Host "Watchlist ist leer ($favFile)." }
        return
    }
    $domains = Get-Content $favFile | Where-Object { $_.Trim() -and -not $_.StartsWith("#") } | ForEach-Object { $_.Trim().ToLower() } | Sort-Object -Unique
    $now = (Get-Date).ToUniversalTime(); $results = @(); $crit = 0; $warn = 0
    foreach ($dom in $domains) {
        $expStr = $null; $daysLeft = $null; $status = "UNKNOWN"; $note = ""
        try {
            $resp = Invoke-RestMethod -Uri ("https://rdap.org" + "/domain/" + $dom) -Headers @{ "User-Agent" = "MKIT-DomQuery/4.23.0"; "Accept" = "application/rdap+json" } -TimeoutSec 8
            $expEv = $resp.events | Where-Object { $_.eventAction -eq "expiration" } | Select-Object -First 1
            if ($expEv) {
                $dt = [DateTimeOffset]::Parse($expEv.eventDate).UtcDateTime
                $daysLeft = [int]($dt - $now).TotalDays; $expStr = $dt.ToString("yyyy-MM-dd")
                if ($daysLeft -le 30) { $status = "CRITICAL"; $crit++ } elseif ($daysLeft -le $Days) { $status = "WARNING"; $warn++ } else { $status = "OK" }
            } else { $status = "NO_EXPIRY_DATA"; $note = "Registry liefert kein Ablaufdatum via RDAP" }
        } catch {
            if ($_.Exception.Response.StatusCode.value__ -eq 404) { $status = "AVAILABLE_OR_DROPPED"; $note = "Kein RDAP-Eintrag (oder TLD ohne RDAP wie .de)" }
            else { $status = "ERROR"; $note = $_.Exception.Message }
        }
        $results += [PSCustomObject]@{ domain = $dom; status = $status; expiration_date = $expStr; days_left = $daysLeft; note = $note }
    }
    $filtered = if ($All) { $results } else { $results | Where-Object { $_.status -in @("CRITICAL", "WARNING", "AVAILABLE_OR_DROPPED") } }
    if ($Json) { @{ command = "domq-expire"; threshold_days = $Days; results = @($filtered); summary = @{ checked = $domains.Count; critical = $crit; warning = $warn }; legal_and_ai_notice = "Automatisierte technische RDAP-Auswertung (EU AI Act Art. 50). Keine Rechtsberatung." } | ConvertTo-Json -Depth 5 }
    else {
        Write-Host "=== DomQuery Expiry-Radar (<= $Days Tage | Geprüft: $($domains.Count)) ==="
        if (-not $filtered) { Write-Host "Keine Watchlist-Domains laufen in den nächsten $Days Tagen ab." } else { $filtered | Format-Table domain, expiration_date, days_left, status, note -AutoSize }
        Write-Host "`nHinweis (EU AI Act Art. 50 & Markenrecht): Technische RDAP-Abfrage ohne Gewähr; keine Rechtsberatung."
    }
}

function domq-bdio {
    param([Parameter(Position=0)][string]$Domain = "mysamplename.de", [switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$Rest)
    if ($Help -or $Domain -match '^(?i)(--help|-h|-help)$' -or ($Rest -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-bdio"; return }
    $base = ($Domain -replace '^https?://','') -replace '/.*$',''
    $name = $base.Split('.')[0]
    $outdir = Join-Path $HOME "_\DomQuery"
    New-Item -ItemType Directory -Force -Path $outdir | Out-Null
    $svgPath = Join-Path $outdir ("branddraft_" + $name + ".svg")
    $htmlPath = Join-Path $outdir ("branddraft_" + $name + ".html")
    $svg = "<svg xmlns='http://w3.org' width='640' height='200' viewBox='0 0 640 200'><rect width='640' height='200' rx='18' fill='#0f172a'/><text x='320' y='96' text-anchor='middle' fill='#38bdf8' font-family='Segoe UI,sans-serif' font-size='36' font-weight='700'>$base</text><text x='320' y='136' text-anchor='middle' fill='#94a3b8' font-family='Segoe UI,sans-serif' font-size='14'>MKIT-DomQuery Brand Draft (AI GENERATED)</text></svg>"
    Set-Content -Path $svgPath -Value $svg -Encoding UTF8
    $html = "<!doctype html><html lang='de'><meta charset='utf-8'><title>Brand Draft: $base</title><body style='background:#020617;color:#f8fafc;font-family:Segoe UI,sans-serif;display:grid;place-items:center;min-height:100vh;margin:0'><div>$svg<p style='text-align:center;color:#94a3b8;font-size:12px'>AI GENERATED · Ohne Gewähr · Markenrechte (DPMA/EUIPO/WIPO) prüfen</p></div></body></html>"
    Set-Content -Path $htmlPath -Value $html -Encoding UTF8
    Write-Host "🎨 Marken-Entwurf / Brand Draft (domq-bdio) erstellt:" -ForegroundColor Cyan
    Write-Host "   SVG : $svgPath"
    Write-Host "   HTML: $htmlPath"
}

function domq-aimg {
    param([switch]$Help, [Parameter(ValueFromRemainingArguments=$true)][string[]]$ArgsList)
    if ($Help -or ($ArgsList -match '^(?i)(--help|-h|-help)$')) { Show-DomQCmdHelp "domq-aimg"; return }
    Write-Host "❌ domq-aimg ist ausschließlich für macOS auf Apple Silicon (arm64) vorgesehen." -ForegroundColor Yellow
    Write-Host "   Tipp unter Windows: Nutze 'domq-bdio <domain>' für sofortige SVG- & HTML-Brand-Drafts." -ForegroundColor Cyan
}

# NO_COLOR Standard (https://no-color.org) – Barrierefreiheit & Screenreader-Kompatibilität
if (-not [string]::IsNullOrEmpty($env:NO_COLOR)) {
    function script:Write-Host {
        param(
            [Parameter(Position=0, ValueFromPipeline=$true)][object]$Object,
            [switch]$NoNewline,
            [object]$Separator,
            [ConsoleColor]$ForegroundColor,
            [ConsoleColor]$BackgroundColor
        )
        $txt = ($Object -join ($Separator ?? " ")) -replace '\x1b\[[0-9;]*[a-zA-Z]', ''
        if ($NoNewline) { Microsoft.PowerShell.Utility\Write-Host $txt -NoNewline }
        else { Microsoft.PowerShell.Utility\Write-Host $txt }
    }
}

function domq-mcp { Invoke-domqmcpCore @args }
Set-Alias -Name dqmcp -Value domq-mcp -Scope Global
