with open("DATA.BIN", "rb") as f:
    data_bin = f.read()

with open("SPRITE0.BIN", "rb") as f:
    spr0 = f.read()
with open("SPRITE1.BIN", "rb") as f:
    spr1 = f.read()
sprites_data = spr0 + spr1

guardian_names = [
    "LAMETTA", "SEGA", "UCCELLO", "RADAR", "UOVO", "UFO", "FACCIA", "SCIMMIA",
    "ROBOT", "PALLA", "DOUBLE_BALL", "SOLDATO", "MAIALE", "CANGURO", "FIORE", "FACCIA_PALLA",
    "CANDELABRO", "FRECCIA", "TRONCHESE", "PERISCOPIO", "NONNINO", "PARRUCCA", "FRATE", "FACE_HL",
    "FACE_HR", "FACE_LL", "FACE_LR", "PINZA_GHIACCIO", "RUOTA", "SALIERA", "GELATO", "PINGUINO",
    "MURO", "DIAVOLETTO", "VECCHIA", "PIEDE", "CHIP", "IPNOSI", "SWISSARMKIFE", "BOTTE",
    "ONDA", "PALAZZO", "VATER", "WC", "PACMAN", "BERSAGLIO", "STREGA", "PESCE",
    "MAGO", "SVEGLIA", "FANTASMA", "PIPISTRELLO", "GRANCHIO", "SCHELETRO", "PECORA", "RAGNO"
]

# Build a dictionary of (frame_bytes -> (guardian_name, direction, frame_idx))
frame_dict = {}
for gtype in range(56):
    r = 385 + gtype * 4
    mcol = data_bin[r] + data_bin[r+1] * 256
    nf = data_bin[r+2]
    for f in range(nf * 2):
        fb = bytes(sprites_data[mcol + f * 32 : mcol + f * 32 + 32])
        if fb != bytes(32): # non-blank
            frame_dict.setdefault(fb, []).append((guardian_names[gtype], "L" if f < nf else "R", f % nf))

print("Checking each guardian's Right frames vs Left frames and other guardians:")
for gtype in range(56):
    r = 385 + gtype * 4
    mcol = data_bin[r] + data_bin[r+1] * 256
    nf = data_bin[r+2]
    
    left_frames = [bytes(sprites_data[mcol + f * 32 : mcol + f * 32 + 32]) for f in range(nf)]
    right_frames = [bytes(sprites_data[mcol + (nf + f) * 32 : mcol + (nf + f) * 32 + 32]) for f in range(nf)]
    
    # Are left and right identical?
    identical = (left_frames == right_frames)
    
    # Check where right frames come from
    r_matches = []
    for f_idx, rf in enumerate(right_frames):
        matches = frame_dict.get(rf, [])
        # Filter to matches that are NOT (this guardian, R, f_idx)
        other_matches = [m for m in matches if not (m[0] == guardian_names[gtype] and m[1] == "R")]
        if other_matches:
            r_matches.append((f_idx, other_matches))
    
    note = "SAME (Left == Right)" if identical else "DIFFERENT"
    print(f"[{gtype:2d}] {guardian_names[gtype]:18} (nf={nf}) : {note}")
    if not identical:
        for f_idx, others in r_matches:
            # Does it match another guardian entirely?
            other_names = set(m[0] for m in others if m[0] != guardian_names[gtype])
            if other_names:
                print(f"     Right frame {f_idx} matches OTHER GUARDIAN: {other_names}")
