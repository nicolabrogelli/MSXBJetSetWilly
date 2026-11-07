with open("ROOMS0.BIN", "rb") as f: r = f.read()
with open("ROOMS1.BIN", "rb") as f: r += f.read()
with open("ROOMS2.BIN", "rb") as f: r += f.read()

for r_id in range(59):
    r_data = r[r_id * 294 : (r_id + 1) * 294]
    la = r_data[286]
    hla = r_data[290]
    if la > 0 or hla > 0:
        r_name = r_data[128:160].decode("ascii", errors="replace").strip()
        cnt_enemies = sum(1 for e in range(8) if r_data[240 + e * 5] & 128)
        print(f"Room {r_id:2d} ({r_name}): V-Lift={la}, H-Lift={hla}, Enemies={cnt_enemies}")
