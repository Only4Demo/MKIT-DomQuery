@echo off
:: ==============================================================================
:: MKIT-DomQuery · install.bat (https://domquery.de)
:: Repository: https://github.com/Only4Demo/MKIT-DomQuery · Lizenz: MIT
:: ------------------------------------------------------------------------------
:: ZWECK & FUNKTION:
::   Windows-Starter (Doppelklick-Wrapper) für install.ps1.
::   Wechselt in das Skriptverzeichnis (auch bei UNC-Pfaden) und startet install.ps1
::   mit ExecutionPolicy Bypass unter UTF-8-Konsolenkodierung (chcp 65001).
:: ------------------------------------------------------------------------------
:: RECHTLICHE HINWEISE & EU AI ACT (ART. 50):
::   AI GENERATED – Unter Einsatz Künstlicher Intelligenz erstellt/gepflegt.
::   Verwende Code mit Vorsicht. Kein Support · Bereitstellung 'AS IS' ohne
::   Gewährleistung oder Haftung für Systemschäden (Nutzung auf eigene Gefahr). Rein technische Prüfung über öffentliche
::   RDAP-, WHOIS- und DNS-Schnittstellen ohne Gewähr. Keine Marken- oder
::   Rechtsberatung (vor Registrierung stets DPMA/EUIPO/WIPO prüfen).
:: ==============================================================================

chcp 65001 >nul
pushd "%~dp0"
echo MKIT-DomQuery - Windows Installation
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\install.ps1"
popd
echo.
pause
