import os
from PIL import Image

def render_frame_msx(data_32bytes):
    # MSX format: 8 bytes TL, 8 bytes BL, 8 bytes TR, 8 bytes BR
    img = Image.new("1", (16, 16), 0)
    pixels = img.load()
    tl, bl, tr, br = data_32bytes[0:8], data_32bytes[8:16], data_32bytes[16:24], data_32bytes[24:32]
    for y in range(8):
        b_l = tl[y]
        b_r = tr[y]
        for x in range(8):
            if (b_l >> (7 - x)) & 1:
                pixels[x, y] = 1
            if (b_r >> (7 - x)) & 1:
                pixels[x + 8, y] = 1
    for y in range(8):
        b_l = bl[y]
        b_r = br[y]
        for x in range(8):
            if (b_l >> (7 - x)) & 1:
                pixels[x, y + 8] = 1
            if (b_r >> (7 - x)) & 1:
                pixels[x + 8, y + 8] = 1
    return img

def render_frame_spectrum(data_32bytes):
    # Spectrum format: 16 lines of 2 bytes (left byte, right byte)
    img = Image.new("1", (16, 16), 0)
    pixels = img.load()
    for y in range(16):
        b_l = data_32bytes[y * 2]
        b_r = data_32bytes[y * 2 + 1]
        for x in range(8):
            if (b_l >> (7 - x)) & 1:
                pixels[x, y] = 1
            if (b_r >> (7 - x)) & 1:
                pixels[x + 8, y] = 1
    return img

# Let's inspect DATA.BIN and SPRITE0.BIN / SPRITE1.BIN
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

print(f"Total guardians: {len(guardian_names)}")

# Render an image with all guardians: Left frames (4) and Right frames (4)
# Image size: 56 rows. Each row has 8 frames of 16x16 = 128 width, plus margins.
sheet_w = 8 * 18 + 10
sheet_h = 56 * 18 + 10
sheet = Image.new("RGB", (sheet_w, sheet_h), (30, 30, 30))

for gtype in range(56):
    r = 385 + gtype * 4
    mcol = data_bin[r] + data_bin[r+1] * 256
    nf = data_bin[r+2]
    nframes = nf * 2 # usually 8
    
    y_pos = 5 + gtype * 18
    # extract frames from sprites_data
    for f in range(min(8, nframes)):
        frame_bytes = sprites_data[mcol + f * 32 : mcol + f * 32 + 32]
        if len(frame_bytes) == 32:
            f_img = render_frame_msx(frame_bytes).convert("RGB")
            # Draw frame
            x_pos = 5 + f * 18
            sheet.paste(f_img, (x_pos, y_pos))

sheet.save("scratch/all_guardians_basic.png")
print("Saved scratch/all_guardians_basic.png")
