import json

with open("assets/MSXDevJestSetWilly.zxproj", "r", encoding="utf-8-sig") as f:
    zxproj = json.load(f)

print(f"Title: {zxproj.get('title')}")
sprites = zxproj.get("sprites", [])
print(f"Number of sprites in zxproj: {len(sprites)}")
for i, s in enumerate(sprites):
    print(f"{i:3d}: {s.get('name', 'unnamed')}")
