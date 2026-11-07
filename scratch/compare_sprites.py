import json
import re

with open("assets/MSXDevJestSetWilly.zxproj", "r", encoding="utf-8-sig") as f:
    zxproj = json.load(f)

zx_sprites = {s["name"]: s["data"] for s in zxproj["sprites"]}

# Read datasprite.asm and extract bytes for each label
with open("data/datasprite.asm", "r") as f:
    lines = f.readlines()

asm_labels = {}
cur_label = None
cur_bytes = []

for line in lines:
    clean = line.split(";")[0].strip()
    if not clean:
        continue
    # Label?
    m = re.match(r"^([A-Za-z0-9_]+):", clean)
    if m:
        if cur_label and cur_bytes:
            asm_labels[cur_label] = cur_bytes
        cur_label = m.group(1)
        cur_bytes = []
        rest = clean.split(":", 1)[1].strip()
        if rest.startswith("db"):
            cur_bytes.extend([int(x.strip(), 0) for x in rest[2:].split(",") if x.strip()])
    elif clean.startswith("db") and cur_label:
        cur_bytes.extend([int(x.strip(), 0) for x in clean[2:].split(",") if x.strip()])

if cur_label and cur_bytes:
    asm_labels[cur_label] = cur_bytes

print("Comparing sprites:")
# Check each sprite in zx_sprites
for zx_name, zx_data in zx_sprites.items():
    # In zxproj, data is a list of rows or bytes? Let's check format of zx_data
    pass

# Print sample of zx_data
sample_name = list(zx_sprites.keys())[0]
print(f"Sample {sample_name} type: {type(zx_sprites[sample_name])}")
if isinstance(zx_sprites[sample_name], list):
    print(f"Length: {len(zx_sprites[sample_name])}, first elem: {zx_sprites[sample_name][:5]}")
