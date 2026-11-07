with open("WILLY.ROM", "rb") as f:
    rom = f.read()

# Bank 12 is at offset 12 * 8192 = 98304
bank12 = rom[12 * 8192 : 13 * 8192]
# In Z80 space, Bank 12 is at 0x8000.
# Address 0x9015 -> offset 0x9015 - 0x8000 = 0x1015
off = 0x9015 - 0x8000
print("Bytes at 0x9015 (line 155 CALL draw_hud):")
for i in range(off - 5, off + 20):
    print(f"{0x8000 + i:04x}: {bank12[i]:02x}")
