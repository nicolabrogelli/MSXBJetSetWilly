import json

with open("assets/MSXDevJestSetWilly.zxproj", "r", encoding="utf-8-sig") as f:
    zxproj = json.load(f)

s0 = zxproj["sprites"][0]
print("Keys in sprite 0:", s0.keys())
for k, v in s0.items():
    if k != "pixels" and k != "data":
        print(f"  {k}: {v}")
    else:
        print(f"  {k}: {type(v)} len={len(v)}")
