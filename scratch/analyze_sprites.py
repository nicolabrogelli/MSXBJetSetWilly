import re

with open("data/datasprite.asm", "r") as f:
    lines = f.readlines()

labels = []
current_label = None
byte_count = 0

for line in lines:
    line_clean = line.split(";")[0].strip()
    if not line_clean:
        continue
    # Check if line contains a label definition
    m = re.match(r"^([A-Za-z0-9_]+):(.*)$", line_clean)
    if m:
        if current_label:
            labels.append((current_label, byte_count))
        current_label = m.group(1)
        byte_count = 0
        rest = m.group(2).strip()
        if rest.startswith("db"):
            bytes_in_line = len([x for x in rest[2:].split(",") if x.strip()])
            byte_count += bytes_in_line
    elif line_clean.startswith("db"):
        bytes_in_line = len([x for x in line_clean[2:].split(",") if x.strip()])
        byte_count += bytes_in_line

if current_label:
    labels.append((current_label, byte_count))

for lbl, count in labels:
    print(f"{lbl:30} : {count:4} bytes ({count/32:.1f} frames)")
