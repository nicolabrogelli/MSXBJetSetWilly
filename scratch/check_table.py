import struct
import re

with open("inc/enemy.asm", "r") as f:
    enemy_asm = f.read()

# Extract EnemySpriteTable entries
m = re.search(r"EnemySpriteTable:\s*\n(.*?)\n\s*Enemy_DrawSingleSlot:", enemy_asm, re.DOTALL)
if not m:
    print("Could not find EnemySpriteTable in enemy.asm")
    exit(1)

table_lines = [line.strip() for line in m.group(1).splitlines() if line.strip().startswith("dw")]

table_entries = []
for idx, line in enumerate(table_lines):
    clean = line.split(";")[0].replace("dw", "").strip()
    parts = [p.strip() for p in clean.split(",")]
    comment = line.split(";")[1].strip() if ";" in line else ""
    table_entries.append((idx, parts[0], parts[1], comment))

print(f"Found {len(table_entries)} table entries:")

# Read out/jsw_msx.sym to get exact addresses of labels
symbols = {}
with open("out/jsw_msx.sym", "r") as f:
    for line in f:
        line = line.strip()
        if not line or line.startswith(";"):
            continue
        parts = line.split()
        if len(parts) >= 2:
            name = parts[0].rstrip(":")
            addr = int(parts[1], 16) if parts[1].startswith("0x") else int(parts[1], 16)
            symbols[name] = addr

print("\nChecking each sprite:")
for idx, left_expr, right_expr, comment in table_entries:
    def eval_expr(expr):
        if "+" in expr:
            base, offset = expr.split("+")
            base = base.strip()
            offset = int(offset.strip())
            return symbols.get(base, None), offset, symbols.get(base, None) + offset if base in symbols else None
        else:
            return symbols.get(expr, None), 0, symbols.get(expr, None)
    
    l_base, l_off, l_addr = eval_expr(left_expr)
    r_base, r_off, r_addr = eval_expr(right_expr)
    
    print(f"[{idx:2d}] {comment:25} | L: {left_expr:25} (0x{l_addr:04X} if l_addr else 0) | R: {right_expr:25} (0x{r_addr:04X} if r_addr else 0)")
