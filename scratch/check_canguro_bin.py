with open("DATA.BIN", "rb") as f:
    data_bin = f.read()
with open("SPRITE0.BIN", "rb") as f:
    spr0 = f.read()
with open("SPRITE1.BIN", "rb") as f:
    spr1 = f.read()
sprites = spr0 + spr1

# Canguro is type 13
r = 385 + 13 * 4
mcol = data_bin[r] + data_bin[r+1] * 256
nf = data_bin[r+2]
print(f"Canguro: mcol={mcol}, nf={nf}")

for f in range(8):
    fb = sprites[mcol + f * 32 : mcol + f * 32 + 32]
    print(f"Frame {f} (hex start): {fb[:8].hex()}")
