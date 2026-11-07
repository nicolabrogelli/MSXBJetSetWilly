with open("ROOMS0.BIN", "rb") as f: r = f.read()
with open("ROOMS1.BIN", "rb") as f: r += f.read()
with open("ROOMS2.BIN", "rb") as f: r += f.read()

max_enemies = 0
for r_id in range(59):
    cnt = 0
    for e in range(8):
        k = r_id * 294 + 240 + e * 5
        if r[k] & 128:
            cnt += 1
    if cnt > max_enemies:
        max_enemies = cnt
    if cnt > 4:
        r_name = r[r_id * 294 + 128 : r_id * 294 + 160].decode("ascii", errors="replace").strip()
        print(f"Room {r_id} ({r_name}) has {cnt} enemies!")

print(f"Max active enemies in any room: {max_enemies}")
