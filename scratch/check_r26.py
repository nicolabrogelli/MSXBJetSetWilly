with open("ROOMS0.BIN", "rb") as f: r = f.read()
with open("ROOMS1.BIN", "rb") as f: r += f.read()
with open("ROOMS2.BIN", "rb") as f: r += f.read()

r_data = r[26 * 294 : 27 * 294]
for e in range(8):
    k = 240 + e * 5
    if r_data[k] & 128:
        etype = r_data[k+1] & 127
        print(f"Slot {e}: type={etype}")
