with open("DATA.BIN", "rb") as f:
    data_bin = f.read()
with open("SPRITE0.BIN", "rb") as f:
    spr0 = f.read()
with open("SPRITE1.BIN", "rb") as f:
    spr1 = f.read()
sprites = spr0 + spr1

guardian_names = [
    "LAMETTA", "SEGA", "UCCELLO", "RADAR", "UOVO", "UFO", "FACCIA", "SCIMMIA",
    "ROBOT", "PALLA", "DOUBLE_BALL", "SOLDATO", "MAIALE", "CANGURO", "FIORE", "FACCIA_PALLA",
    "CANDELABRO", "FRECCIA", "TRONCHESE", "PERISCOPIO", "NONNINO", "PARRUCCA", "FRATE", "FACE_HL",
    "FACE_HR", "FACE_LL", "FACE_LR", "PINZA_GHIACCIO", "RUOTA", "SALIERA", "GELATO", "PINGUINO",
    "MURO", "DIAVOLETTO", "VECCHIA", "PIEDE", "CHIP", "IPNOSI", "SWISSARMKIFE", "BOTTE",
    "ONDA", "PALAZZO", "VATER", "WC", "PACMAN", "BERSAGLIO", "STREGA", "PESCE",
    "MAGO", "SVEGLIA", "FANTASMA", "PIPISTRELLO", "GRANCHIO", "SCHELETRO", "PECORA", "RAGNO"
]

short_guardians = [11, 16, 20, 21, 29] # SOLDATO, CANDELABRO, NONNINO, PARRUCCA, SALIERA
for gtype in short_guardians:
    r = 385 + gtype * 4
    mcol = data_bin[r] + data_bin[r+1] * 256
    nf = data_bin[r+2]
    print(f"\nGuardian {gtype:2d} ({guardian_names[gtype]}): mcol={mcol}, nf={nf}")
    for f in range(8):
        fb = sprites[mcol + f * 32 : mcol + f * 32 + 32]
        print(f"  Frame {f}: {fb[:8].hex()}")
