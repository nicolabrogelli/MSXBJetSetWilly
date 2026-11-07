import json

with open("assets/MSXDevJestSetWilly.zxproj", "r", encoding="utf-8-sig") as f:
    zxproj = json.load(f)

for name in ["SegaSprite", "PeriscopioSprite", "Frate", "Pinguino"]:
    print(f"\nChecking {name} in zxproj:")
    for s in zxproj["sprites"]:
        if name.lower() in s["name"].lower():
            print(f"  {s['name']:25} group={s.get('groupName', '')}")
