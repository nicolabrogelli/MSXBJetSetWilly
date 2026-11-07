with open("DATA.BIN", "rb") as f:
    data_bin = f.read()
with open("SPRITE0.BIN", "rb") as f:
    spr0 = f.read()
with open("SPRITE1.BIN", "rb") as f:
    spr1 = f.read()
sprites = spr0 + spr1

for gtype in [23, 24, 25, 26]:
    r = 385 + gtype * 4
    mcol = data_bin[r] + data_bin[r+1] * 256
    nf = data_bin[r+2]
    print(f"FaceHell {gtype}: mcol={mcol}, nf={nf}")
    for f in range(nf * 2):
        fb = sprites[mcol + f * 32 : mcol + f * 32 + 32]
        print(f"  Frame {f}: {fb[:8].hex()}")
