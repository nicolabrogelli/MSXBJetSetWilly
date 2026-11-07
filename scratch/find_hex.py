import json

with open("assets/MSXDevJestSetWilly.zxproj", "r", encoding="utf-8-sig") as f:
    zxproj = json.load(f)

for s in zxproj["sprites"]:
    if s["dataHex"].startswith("040004000C00"):
        print(f"Matches {s['name']}")
