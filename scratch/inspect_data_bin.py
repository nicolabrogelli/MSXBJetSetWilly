with open("DATA.BIN", "rb") as f:
    data = f.read()

print(f"DATA.BIN length: {len(data)}")

# Let's inspect the table at offset 385
table_offset = 385
for c in range(56):
    r = table_offset + c * 4
    if r + 4 <= len(data):
        mcol = data[r] + data[r+1] * 256
        n = data[r+2]
        extra = data[r+3]
        print(f"Enemy {c:2d}: mcol={mcol:5d}, n={n:2d}, extra={extra:2d} -> n*2={n*2} frames ({n*2*32} bytes)")
