with open("ROOMS0.BIN", "rb") as f: r = f.read()
with open("ROOMS1.BIN", "rb") as f: r += f.read()
with open("ROOMS2.BIN", "rb") as f: r += f.read()
found = False
for r_id in range(59):
    for e in range(8):
        k = r_id * 294 + 240 + e * 5
        if r[k] & 128:
            etype = r[k+1] & 127
            if etype == 17:
                print(f"Room {r_id} has FRECCIA in slot {e}!")
                found = True
if not found:
    print("FRECCIA is NOT used in any room.")
