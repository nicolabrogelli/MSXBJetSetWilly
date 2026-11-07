with open("ROOMS0.BIN", "rb") as f:
    r0 = f.read()
with open("ROOMS1.BIN", "rb") as f:
    r1 = f.read()
with open("ROOMS2.BIN", "rb") as f:
    r2 = f.read()
rooms = r0 + r1 + r2

guardian_names = [
    "LAMETTA", "SEGA", "UCCELLO", "RADAR", "UOVO", "UFO", "FACCIA", "SCIMMIA",
    "ROBOT", "PALLA", "DOUBLE_BALL", "SOLDATO", "MAIALE", "CANGURO", "FIORE", "FACCIA_PALLA",
    "CANDELABRO", "FRECCIA", "TRONCHESE", "PERISCOPIO", "NONNINO", "PARRUCCA", "FRATE", "FACE_HL",
    "FACE_HR", "FACE_LL", "FACE_LR", "PINZA_GHIACCIO", "RUOTA", "SALIERA", "GELATO", "PINGUINO",
    "MURO", "DIAVOLETTO", "VECCHIA", "PIEDE", "CHIP", "IPNOSI", "SWISSARMKIFE", "BOTTE",
    "ONDA", "PALAZZO", "VATER", "WC", "PACMAN", "BERSAGLIO", "STREGA", "PESCE",
    "MAGO", "SVEGLIA", "FANTASMA", "PIPISTRELLO", "GRANCHIO", "SCHELETRO", "PECORA", "RAGNO"
]

print("Enemies in all 59 rooms:")
for r_id in range(59):
    r_data = rooms[r_id * 294 : (r_id + 1) * 294]
    room_name = r_data[128:160].decode("ascii", errors="replace").strip()
    active_enemies = []
    for e in range(8):
        k = 240 + e * 5
        flags = r_data[k]
        if flags & 128:
            etype = r_data[k+1] & 127
            sx = r_data[k+2]
            sy = r_data[k+3]
            lim = r_data[k+4]
            is_vert = bool(flags & 64)
            ename = guardian_names[etype] if etype < len(guardian_names) else f"UNKNOWN_{etype}"
            active_enemies.append((e, etype, ename, is_vert, sx, sy, lim))
    if active_enemies:
        print(f"Room {r_id:2d} ({room_name}):")
        for e, etype, ename, is_vert, sx, sy, lim in active_enemies:
            v_str = "VERT" if is_vert else "HORIZ"
            print(f"   Slot {e}: {ename:16} (Type {etype:2d}) {v_str:5} Start=({sx},{sy}) Limit={lim}")
