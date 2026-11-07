# Search for the bytes of PalazzoSprite: [3,0,4,128,5,192,11,160...] in the SNA or elsewhere
with open(r"C:\Users\87003101\Documents\Progetti\asm\ZXSPECTRUM-JETSETWILLY\jet set willy.sna", "rb") as f:
    sna = f.read()

ram = sna[27:]
target = bytes([3,0,4,128,5,192,11,160])
pos = ram.find(target)
if pos != -1:
    print(f"Found PalazzoSprite in SNA at 0x{0x4000 + pos:04X}")
else:
    print("Not found as raw bytes in SNA")

# Let's search in the lst/list file of ZXSPECTRUM-JETSETWILLY
with open(r"C:\Users\87003101\Documents\Progetti\asm\ZXSPECTRUM-JETSETWILLY\jet set willy.lst", "r", errors="ignore") as f:
    for line in f:
        if "PalazzoSprite" in line:
            print(line.strip())
