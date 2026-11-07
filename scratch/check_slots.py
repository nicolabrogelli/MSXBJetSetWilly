with open("ROOMS0.BIN", "rb") as f: r = f.read()
with open("ROOMS1.BIN", "rb") as f: r += f.read()
with open("ROOMS2.BIN", "rb") as f: r += f.read()

used_slots = set()
for r_id in range(59):
    for e in range(8):
        k = r_id * 294 + 240 + e * 5
        if r[k] & 128:
            used_slots.add(e)
            if e >= 6:
                r_name = r[r_id * 294 + 128 : r_id * 294 + 160].decode("ascii", errors="replace").strip()
                print(f"Room {r_id} ({r_name}) uses slot {e}!")

print(f"All used slots: {sorted(list(used_slots))}")
