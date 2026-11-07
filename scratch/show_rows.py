from PIL import Image

for r in range(16, 24):
    im = Image.open(f'scratch/asm_row_{r}.png').convert('RGB')
    line = []
    for c in range(32):
        cell = im.crop((c*16, 0, (c+1)*16, 16))
        pxs = [p for p in cell.getdata() if max(p) > 20]
        if pxs:
            line.append('#')
        else:
            line.append(' ')
    s = "".join(line)
    print(f'Row {r}: {s}')
