from PIL import Image

# Read bios font or print 8x8 character bitmaps
im = Image.open('scratch/hud_asm.png').convert('L')
# 512x128 -> 256x128 (scale factor 2x horizontal and 1x vertical? Wait!)
# Let's check aspect ratio: 512 wide, 128 high. 
# 32 characters wide * 16 pixels = 512 pixels. So each character is 16 pixels wide!
# 8 rows * 16 pixels = 128 pixels. So each character is 16x16 pixels!
# That means openMSX screenshot is scaled 2x in both X and Y: 8x8 character -> 16x16 pixels!

for r in range(8):
    row_num = 16 + r
    print(f"\n=== ROW {row_num} ===")
    for y in range(0, 16, 2):
        line = ""
        for c in range(32):
            for x in range(0, 16, 2):
                p = im.getpixel((c*16 + x, r*16 + y))
                line += "*" if p > 50 else "."
        print(line[:128]) # print first 16 chars
