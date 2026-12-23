#!/usr/bin/env python3
import math, struct
from pathlib import Path

def box(x0, y0, z0, x1, y1, z1):
    p = [(x0,y0,z0),(x1,y0,z0),(x1,y1,z0),(x0,y1,z0),(x0,y0,z1),(x1,y0,z1),(x1,y1,z1),(x0,y1,z1)]
    f = [(0,2,1),(0,3,2),(4,5,6),(4,6,7),(0,1,5),(0,5,4),(2,3,7),(2,7,6),(1,2,6),(1,6,5),(3,0,4),(3,4,7)]
    return [(p[a], p[b], p[c]) for a, b, c in f]

def write_stl(path, tris):
    hdr = b"MKIT-DomQuery 3D Merch (AI GENERATED - EU AI Act Art. 50)".ljust(80, b"\0")
    with open(path, "wb") as f:
        f.write(hdr + struct.pack("<I", len(tris)))
        for a, b, c in tris:
            f.write(struct.pack("<3f9fH", 0.0, 0.0, 1.0, *a, *b, *c, 0))

def dq_face(ox, oy, z0, z1, s=1.0):
    t = []
    # Rahmen-Rand (oben, unten, links, rechts)
    for r in [(0,0,38,2),(0,36,38,38),(0,0,2,38),(36,0,38,38)]:
        t += box(ox+r[0]*s, oy+r[1]*s, z0, ox+r[2]*s, oy+r[3]*s, z1)
    # Auge links: "D"
    for r in [(7,17,9.5,29),(7,26.5,14,29),(7,17,14,19.5),(13.5,19,16,27)]:
        t += box(ox+r[0]*s, oy+r[1]*s, z0, ox+r[2]*s, oy+r[3]*s, z1)
    # Auge rechts: "Q" + Schweif
    for r in [(21,17,23.5,29),(28.5,17,31,29),(21,26.5,31,29),(21,17,31,19.5),(27,14,32.5,17.5)]:
        t += box(ox+r[0]*s, oy+r[1]*s, z0, ox+r[2]*s, oy+r[3]*s, z1)
    # Schmunzelnder Mund
    for r in [(10,9,13,11.5),(13,7.5,25,10),(25,9,28,11.5)]:
        t += box(ox+r[0]*s, oy+r[1]*s, z0, ox+r[2]*s, oy+r[3]*s, z1)
    return t

out = Path("3d-print"); out.mkdir(exist_ok=True)
# 1. Laptop-Badge (38x38x2.2 mm)
write_stl(out / "domq-laptop-badge.stl", box(0,0,0,38,38,1.2) + dq_face(0,0,1.2,2.2,1.0))
# 2. Keychain / Pin (38x45x2.4 mm mit Oese oben)
kc = box(0,0,0,38,38,1.4) + box(13,38,0,25,45,1.4) + box(13,38,1.4,16,45,2.4) + box(22,38,1.4,25,45,2.4) + box(13,42,1.4,25,45,2.4) + dq_face(0,0,1.4,2.4,1.0)
write_stl(out / "domq-keychain.stl", kc)
# 3. Desk-Plate Aufsteller (90x32 mm Standfuss + schraege Frontplatte)
dp = box(0,0,0,90,26,2.0) + box(0,4,2.0,90,10,28.0) + dq_face(6,10.0,4.0,5.2,0.58)
# Schriftzug "DOMQ" rechts daneben
letters = [(34,9,36.5,21),(34,18.5,41,21),(34,9,41,11.5),(40.5,11,43,19),(46,9,48.5,21),(53.5,9,56,21),(46,18.5,56,21),(46,9,56,11.5),(59,9,61.5,21),(63.5,13,66,21),(68,9,70.5,21),(59,18.5,70.5,21),(73.5,9,76,21),(81,9,83.5,21),(73.5,18.5,83.5,21),(73.5,9,83.5,11.5),(79.5,6.5,85,10)]
for r in letters:
    dp += box(r[0], 10.0, r[1], r[2], 11.2, r[3])
write_stl(out / "domq-desk-plate.stl", dp)

(out / "README.md").write_text("# MKIT-DomQuery 3D-Druck-Vorlagen (Community Merch)\n\n- `domq-laptop-badge.stl` (38 x 38 x 2,2 mm) – Laptop- & Homelab-Plakette\n- `domq-keychain.stl` (38 x 45 x 2,4 mm) – Schlüsselanhänger & Rucksack-Tag mit Öse\n- `domq-desk-plate.stl` (90 x 26 x 28 mm) – Schreibtisch-Aufsteller ohne Stützstrukturen\n\n**Slicer-Tipp:** `0,2 mm` Schichthöhe, Filamentwechsel (M600 / Color Change) ab **1,2 mm** (Laptop-Badge) bzw. **1,4 mm** (Keychain) von Schwarz (`#060913`) auf Cyan (`#38bdf8`).\n\n*AI GENERATED (EU AI Act Art. 50) · MIT-Lizenz*\n", encoding="utf-8")
print("\u2705 3D-Druck-Vorlagen in 3d-print/ erfolgreich generiert!")
