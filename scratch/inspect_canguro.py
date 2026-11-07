import json

with open("assets/MSXDevJestSetWilly.zxproj", "r", encoding="utf-8-sig") as f:
    zxproj = json.load(f)

for s in zxproj["sprites"]:
    if "Canguro" in s["name"]:
        print(f"{s['name']:25} hex={s['dataHex'][:32]}...")
