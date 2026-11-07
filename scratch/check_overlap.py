import os, re, glob

with open('inc/items.asm', 'r', encoding='latin-1') as f:
    items_content = f.read()

# Pattern for items: ITEM RoomsListTable.<Room>Layout, X, Y, Color, State
item_re = re.compile(r'ITEM\s+RoomsListTable\.(\w+)Layout,\s*(\d+),\s*(\d+),\s*([^,\s]+)')

items_by_room = {}
for m in item_re.finditer(items_content):
    room, x, y, col = m.groups()
    x, y = int(x), int(y)
    items_by_room.setdefault(room, []).append((x, y, col))

print(f"Total rooms with items: {len(items_by_room)}")

# Check each room's enemies
enemy_re = re.compile(r'Enemy\d:\s+DEFB\s+([^,]+),\s*([^,]+),\s*([^,]+),\s*([^,]+),\s*([^,\r\n]+)')

for room, items in items_by_room.items():
    # Find room file
    found_files = glob.glob(f'rooms/{room}.asm')
    if not found_files:
        # try case insensitive
        for rf in glob.glob('rooms/*.asm'):
            if os.path.basename(rf).lower() == f'{room}.asm'.lower():
                found_files = [rf]
                break
    if not found_files:
        continue
    
    with open(found_files[0], 'r', encoding='latin-1') as f:
        r_content = f.read()
    
    enemies = []
    for em in enemy_re.finditer(r_content):
        flags, etype, b2, b3, b4 = [x.strip() for x in em.groups()]
        if flags == '0' and etype == '0':
            continue
        enemies.append((flags, etype, b2, b3, b4))
    
    if enemies:
        print(f"\n=== Room {room} ===")
        for it in items:
            print(f"  Item at Col={it[0]}, Row={it[1]} (X={it[0]*8}, Y={it[1]*8}), Color={it[2]}")
        for en in enemies:
            print(f"  Enemy: flags={en[0]}, type={en[1]}, b2={en[2]}, b3={en[3]}, b4={en[4]}")
