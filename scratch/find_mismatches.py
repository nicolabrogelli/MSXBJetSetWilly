import re

with open("inc/enemy.asm", "r") as f:
    enemy_asm = f.read()

m = re.search(r"EnemySpriteTable:\s*\n(.*?)\n\s*Enemy_DrawSingleSlot:", enemy_asm, re.DOTALL)
table_lines = [line.strip() for line in m.group(1).splitlines() if line.strip().startswith("dw")]

with open("data/datasprite.asm", "r") as f:
    lines = f.readlines()

# Parse datasprite labels and byte offsets
label_offsets = {}
cur_offset = 0
for i, line in enumerate(lines):
    clean = line.split(";")[0].strip()
    m = re.match(r"^([A-Za-z0-9_]+):?", clean)
    # Check if line is a label
    if m:
        name = m.group(1)
        # Check if it's an instruction
        if name.lower() not in ["db", "dw", "ds", "org", "disp", "ent"]:
            # If line is "Label:" or "Label" or "Label: db ..."
            if clean == name or clean == name + ":" or clean.startswith(name + ":"):
                label_offsets[name] = cur_offset
                if ":" in clean:
                    clean = clean.split(":", 1)[1].strip()
                else:
                    clean = ""
    if clean.startswith("db"):
        bytes_count = len([x for x in clean[2:].split(",") if x.strip()])
        cur_offset += bytes_count

print(f"Total datasprite bytes: {cur_offset}")

# Sort labels by offset
sorted_labels = sorted(label_offsets.items(), key=lambda x: x[1])

print("\n" + "="*80)
print(f"{'ID':2} | {'Name':22} | {'Left expr':25} (off) -> {'Right expr':25} (off)")
print("="*80)

def eval_expr(expr):
    if "+" in expr:
        base, off = expr.split("+")
        base = base.strip()
        off = int(off.strip())
        return label_offsets.get(base, None) + off if base in label_offsets else None
    return label_offsets.get(expr, None)

for idx, line in enumerate(table_lines):
    clean = line.split(";")[0].replace("dw", "").strip()
    parts = [p.strip() for p in clean.split(",")]
    comment = line.split(";")[1].strip() if ";" in line else ""
    left_expr, right_expr = parts[0], parts[1]
    
    l_off = eval_expr(left_expr)
    r_off = eval_expr(right_expr)
    
    l_str = f"{l_off:5d}" if l_off is not None else "NONE"
    r_str = f"{r_off:5d}" if r_off is not None else "NONE"
    
    # Check what labels are at l_off and r_off
    def find_label_at(offset):
        if offset is None: return "NOT FOUND"
        for i in range(len(sorted_labels)-1, -1, -1):
            lname, loff = sorted_labels[i]
            if loff == offset:
                return lname
            elif loff < offset:
                return f"{lname}+{offset-loff}"
        return "BEFORE START"

    print(f"{idx:2d} | {comment:22} | L: {left_expr:20} ({l_str} {find_label_at(l_off)}) | R: {right_expr:20} ({r_str} {find_label_at(r_off)})")
