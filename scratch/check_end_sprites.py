with open("data/datasprite.asm", "r") as f:
    lines = f.readlines()

for i, line in enumerate(lines[640:], 641):
    if ":" in line and not line.strip().startswith("db"):
        print(f"Line {i:3d}: {line.strip()}")
