import re

with open("inc/items.asm", "r") as f:
    lines = f.readlines()

count = 0
for i, line in enumerate(lines):
    clean = line.split(";")[0].strip()
    if clean.startswith("ITEM"):
        count += 1
        # Test item_re
        m = re.match(r"^\s*ITEM\s+RoomsListTable\.(\w+Layout),\s*(\d+),\s*(\d+),\s*([A-Za-z0-9_]+),\s*(\d+)", clean)
        if not m:
            print(f"Line {i+1} did not match: {clean}")

print(f"Total ITEM lines: {count}")
