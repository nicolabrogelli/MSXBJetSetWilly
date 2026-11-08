for seg, fname in enumerate(['ROOMS0.BIN', 'ROOMS1.BIN', 'ROOMS2.BIN']):
    with open(fname, 'rb') as f:
        d = f.read()
    n_rooms = len(d) // 294
    for r in range(n_rooms):
        idx = seg * 20 + r
        chunk = d[r*294:(r+1)*294]
        title = chunk[128:160].decode('latin1', errors='ignore').strip()
        ramp_dir = chunk[218]
        ramp_loc = chunk[219] + chunk[220] * 256
        ramp_len = chunk[221]
        willy_x = chunk[280]
        willy_y = chunk[281]
        if ramp_len > 0:
            k = ramp_loc - 24064 if ramp_loc >= 24064 else 0
            c = k % 32
            row = k // 32
            print(f'Room {idx:02d}: "{title}" | Ramp: dir={ramp_dir}, len={ramp_len}, col={c}, row={row} | Willy at ({willy_x},{willy_y})')
