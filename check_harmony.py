import re, sys
from pathlib import Path

targets = [
    Path("landingpage_domquery/index.html"),
    Path("landingpage_domquery/architektur.html"),
    Path("landingpage_domquery/glossar.html"),
    Path("/Volumes/_M1K3/_MKIT-DomQuery_Private/leitfaden.html"),
    Path("/Volumes/_M1K3/_MKIT-DomQuery_Private/glossar_private.html"),
]
issues = []
for p in targets:
    if not p.exists(): continue
    txt = p.read_text(encoding="utf-8")
    for m in re.finditer(r'<img\b[^>]*>', txt, re.I):
        tag = m.group(0)
        if ".svg" in tag and "max-height" not in tag and "mascot" not in tag and "favicon" not in tag:
            issues.append(f"{p.name}: SVG ohne max-height Deckelung -> {tag[:75]}...")
        if "alt=" not in tag:
            issues.append(f"{p.name}: <img> ohne alt-Attribut")
    if (p.parent / "assets").exists():
        for m in re.finditer(r'(?:src|href)="\./([^"#?]+)"', txt):
            rel = p.parent / m.group(1)
            if not rel.exists():
                issues.append(f"{p.name}: Fehlende Datei ./{m.group(1)}")

if issues:
    print("HARMONY-CHECK HINWEISE (" + str(len(issues)) + "):")
    for i in issues: print("  - " + i)
    sys.exit(1)
print("OK: Harmony-Check gruen (" + str(len(targets)) + " Seiten geprueft).")
