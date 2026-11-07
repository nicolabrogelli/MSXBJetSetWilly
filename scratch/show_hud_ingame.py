from PIL import Image

im = Image.open('scratch/hud_asm_ingame.png').convert('L')

for r in range(8):
    row_num = 16 + r
    print(f"\n=== ROW {row_num} ===")
    for y in range(0, 16, 2):
        line = ""
        for c in range(32):
            char_bits = ""
            for x in range(0, 16, 2):
                p = im.getpixel((c*16 + x, r*16 + y))
                char_bits += "*" if p > 50 else " "
            line += char_bits + "|"
        print(line[:128])
