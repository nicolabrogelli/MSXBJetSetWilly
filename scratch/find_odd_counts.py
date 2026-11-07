import json

with open("assets/MSXDevJestSetWilly.zxproj", "r", encoding="utf-8-sig") as f:
    zxproj = json.load(f)

# Map sprite names in zxproj to count of frames
zx_counts = {}
for s in zxproj["sprites"]:
    name = s["name"]
    base = name.rsplit("_", 1)[0]
    zx_counts[base] = zx_counts.get(base, 0) + 1

guardian_names = [
    "LAMETTA", "SEGA", "UCCELLO", "RADAR", "UOVO", "UFO", "FACCIA", "SCIMMIA",
    "ROBOT", "PALLA", "DOUBLE_BALL", "SOLDATO", "MAIALE", "CANGURO", "FIORE", "FACCIA_PALLA",
    "CANDELABRO", "FRECCIA", "TRONCHESE", "PERISCOPIO", "NONNINO", "PARRUCCA", "FRATE", "FACE_HL",
    "FACE_HR", "FACE_LL", "FACE_LR", "PINZA_GHIACCIO", "RUOTA", "SALIERA", "GELATO", "PINGUINO",
    "MURO", "DIAVOLETTO", "VECCHIA", "PIEDE", "CHIP", "IPNOSI", "SWISSARMKIFE", "BOTTE",
    "ONDA", "PALAZZO", "VATER", "WC", "PACMAN", "BERSAGLIO", "STREGA", "PESCE",
    "MAGO", "SVEGLIA", "FANTASMA", "PIPISTRELLO", "GRANCHIO", "SCHELETRO", "PECORA", "RAGNO"
]

print("Sprite counts in MSXDevJestSetWilly.zxproj:")
for base, count in zx_counts.items():
    if count != 4 and count != 8:
        print(f"  {base:30} : {count} frames")
