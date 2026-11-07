with open("ROOMS0.BIN", "rb") as f: r = f.read()
with open("ROOMS1.BIN", "rb") as f: r += f.read()
with open("ROOMS2.BIN", "rb") as f: r += f.read()

guardian_names = [
    "LAMETTA", "SEGA", "UCCELLO", "RADAR", "UOVO", "UFO", "FACCIA", "SCIMMIA",
    "ROBOT", "PALLA", "DOUBLE_BALL", "SOLDATO", "MAIALE", "CANGURO", "FIORE", "FACCIA_PALLA",
    "CANDELABRO", "FRECCIA", "TRONCHESE", "PERISCOPIO", "NONNINO", "PARRUCCA", "FRATE", "FACE_HL",
    "FACE_HR", "FACE_LL", "FACE_LR", "PINZA_GHIACCIO", "RUOTA", "SALIERA", "GELATO", "PINGUINO",
    "MURO", "DIAVOLETTO", "VECCHIA", "PIEDE", "CHIP", "IPNOSI", "SWISSARMKIFE", "BOTTE",
    "ONDA", "PALAZZO", "VATER", "WC", "PACMAN", "BERSAGLIO", "STREGA", "PESCE",
    "MAGO", "SVEGLIA", "FANTASMA", "PIPISTRELLO", "GRANCHIO", "SCHELETRO", "PECORA", "RAGNO"
]

used_guardians = {}
for r_id in range(59):
    r_data = r[r_id * 294 : (r_id + 1) * 294]
    room_name = r_data[128:160].decode("ascii", errors="replace").strip()
    for e in range(8):
        k = 240 + e * 5
        if r_data[k] & 128:
            etype = r_data[k+1] & 127
            is_vert = bool(r_data[k] & 64)
            sx = r_data[k+2]
            sy = r_data[k+3]
            lim = r_data[k+4]
            moves = (lim != (sy if is_vert else sx))
            used_guardians.setdefault(etype, []).append((r_id, room_name, e, is_vert, moves))

print(f"Used guardian types: {len(used_guardians)} out of 56\n")
for etype in sorted(used_guardians.keys()):
    rooms_list = used_guardians[etype]
    ename = guardian_names[etype]
    moving_rooms = [f"R{r[0]} ({'V' if r[3] else 'H'})" for r in rooms_list if r[4]]
    static_rooms = [f"R{r[0]}" for r in rooms_list if not r[4]]
    print(f"Type {etype:2d} ({ename:16}): {len(rooms_list):2d} instances. Moving: {', '.join(moving_rooms) if moving_rooms else 'NONE'}")
