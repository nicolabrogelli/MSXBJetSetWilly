import re

with open("data/datasprite.asm", "r") as f:
    lines = f.readlines()

# Collect labels and their line numbers
labels = []
for i, line in enumerate(lines):
    clean = line.split(";")[0].strip()
    # Match any label (with or without colon if line doesn't start with db/dw/include/etc)
    m = re.match(r"^([A-Za-z0-9_]+):", clean)
    if not m:
        # Check without colon
        parts = clean.split()
        if len(parts) == 1 and parts[0] not in ["db", "dw", "ds", "org", "disp", "ent"]:
            m = re.match(r"^([A-Za-z0-9_]+)$", parts[0])
    if m:
        labels.append((m.group(1), i))

print(f"Total labels found in datasprite.asm: {len(labels)}")

# Count bytes between labels
label_sizes = []
for idx in range(len(labels)):
    name, start_line = labels[idx]
    end_line = labels[idx+1][1] if idx + 1 < len(labels) else len(lines)
    
    bytes_count = 0
    for l_num in range(start_line, end_line):
        l_text = lines[l_num].split(";")[0].strip()
        # If there's an inline label, strip it
        if ":" in l_text:
            l_text = l_text.split(":", 1)[1].strip()
        elif l_text == name:
            l_text = ""
        
        if l_text.startswith("db"):
            bytes_count += len([x for x in l_text[2:].split(",") if x.strip()])
    
    label_sizes.append((name, bytes_count))

for name, size in label_sizes:
    print(f"{name:30} : {size:4d} bytes ({size/32:.1f} frames)")
