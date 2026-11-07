# Let's inspect jet set willy.sna
# A .sna file starts with 27 bytes of header, then 48K of RAM from 0x4000 to 0xFFFF.
# In JSW ZX Spectrum:
# Rooms table is at 0xC000 (49152) or somewhere? Let's check constants.asm or search room names.

with open(r"C:\Users\87003101\Documents\Progetti\asm\ZXSPECTRUM-JETSETWILLY\jet set willy.sna", "rb") as f:
    sna = f.read()

ram = sna[27:] # 48KB RAM (0x4000 to 0xFFFF)
# Search for "West Bedroom"
idx = ram.find(b"West Bedroom")
if idx != -1:
    addr = 0x4000 + idx
    print(f"Found 'West Bedroom' at address 0x{addr:04X}")
    # Room header usually starts at addr - 32 or similar
    room_start = addr - 32
    print(f"Room start around 0x{room_start:04X}")
    # Let's inspect room bytes:
    # 128 bytes layout, 32 bytes name (at room_start + 128 = addr)
    # 256 bytes per room:
    # 0..127: layout
    # 128..159: name
    # 160..213: tile graphics
    # 214..221: conveyor & ramp
    # 222: border
    # 223..226: colors / unused
    # 227..234: item
    # 235..238: directions
    # 239: unused
    # 240..279: 8 enemies (5 bytes each)
    r_base = addr - 128
    print(f"r_base: 0x{r_base:04X}")
    for e in range(8):
        e_bytes = list(ram[r_base - 0x4000 + 240 + e*5 : r_base - 0x4000 + 240 + (e+1)*5])
        print(f"Enemy {e+1}: {e_bytes} (hex: {[hex(x) for x in e_bytes]})")
