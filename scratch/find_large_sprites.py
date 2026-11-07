with open("data/datasprite.asm", "r") as f:
    text = f.read()

import re
lines = text.splitlines()

labels_sizes = []
cur_label = None
cur_bytes = 0

for line in lines:
    clean = line.split(";")[0].strip()
    if not clean:
        continue
    m = re.match(r"^([A-Za-z0-9_]+):", clean)
    if not m:
        parts = clean.split()
        if len(parts) == 1 and parts[0] not in ["db", "dw", "ds", "org", "disp", "ent"]:
            m = re.match(r"^([A-Za-z0-9_]+)$", parts[0])
    if m:
        if cur_label:
            labels_sizes.append((cur_label, cur_bytes))
        cur_label = m.group(1)
        cur_bytes = 0
        rest = clean.split(":", 1)[1].strip() if ":" in clean else ""
        if rest.startswith("db"):
            cur_bytes += len([x for x in rest[2:].split(",") if x.strip()])
    elif clean.startswith("db") and cur_label:
        cur_bytes += len([x for x in clean[2:].split(",") if x.strip()])

if cur_label:
    labels_sizes.append((cur_label, cur_bytes))

for name, size in labels_sizes:
    if size > 128:
        print(f"Sprite > 128 bytes: {name:25} = {size} bytes ({size/32:.1f} frames)")
