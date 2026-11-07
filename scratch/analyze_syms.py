import struct
import re

symbols = {}
with open("out/jsw_msx.sym", "r") as f:
    for line in f:
        line = line.strip()
        if not line or line.startswith(";"):
            continue
        m = re.match(r"^([A-Za-z0-9_.]+):\s+EQU\s+0x([0-9A-Fa-f]+)", line)
        if m:
            symbols[m.group(1)] = int(m.group(2), 16)

# Find all sprite symbols in 0x8000..0xBFFF
sprite_syms = [(name, addr) for name, addr in symbols.items() if 0x8000 <= addr < 0xC000]
sprite_syms.sort(key=lambda x: x[1])

print("Sprite symbols in memory:")
for i in range(len(sprite_syms)):
    name, addr = sprite_syms[i]
    next_addr = sprite_syms[i+1][1] if i + 1 < len(sprite_syms) else None
    diff = (next_addr - addr) if next_addr else None
    diff_str = f"{diff:4d} B ({diff/32:.1f} fr)" if diff is not None else "???"
    print(f"0x{addr:04X} : {name:30} size ~ {diff_str}")

# Now check EnemySpriteTable
with open("inc/enemy.asm", "r") as f:
    enemy_asm = f.read()

m = re.search(r"EnemySpriteTable:\s*\n(.*?)\n\s*Enemy_DrawSingleSlot:", enemy_asm, re.DOTALL)
table_lines = [line.strip() for line in m.group(1).splitlines() if line.strip().startswith("dw")]

print("\n" + "="*80)
print("ANALYSIS OF EnemySpriteTable:")
print("="*80)

def resolve(expr):
    if "+" in expr:
        base, offset = expr.split("+")
        base = base.strip()
        offset = int(offset.strip())
        addr = symbols.get(base, None)
        return (addr + offset) if addr is not None else None
    return symbols.get(expr, None)

# Map addr to symbol name
addr_to_name = {}
for name, addr in sprite_syms:
    addr_to_name[addr] = name

for idx, line in enumerate(table_lines):
    clean = line.split(";")[0].replace("dw", "").strip()
    parts = [p.strip() for p in clean.split(",")]
    comment = line.split(";")[1].strip() if ";" in line else ""
    left_expr, right_expr = parts[0], parts[1]
    
    l_addr = resolve(left_expr)
    r_addr = resolve(right_expr)
    
    # What symbol is at l_addr and r_addr?
    # Find matching symbol in sprite_syms
    def find_sym_at(addr):
        if addr is None: return "NOT FOUND"
        # Exact match or offset from previous
        for i in range(len(sprite_syms)-1, -1, -1):
            sname, saddr = sprite_syms[i]
            if saddr == addr:
                return sname
            elif saddr < addr:
                return f"{sname} + {addr - saddr}"
        return "UNKNOWN"

    l_sym = find_sym_at(l_addr)
    r_sym = find_sym_at(r_addr)
    
    # Is r_addr pointing inside another sprite?
    print(f"[{idx:2d}] {comment:25} | L: {left_expr:25} -> 0x{l_addr:04X} ({l_sym}) | R: {right_expr:25} -> 0x{r_addr:04X} ({r_sym})")
