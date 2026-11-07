import json
import re

with open("assets/MSXDevJestSetWilly.zxproj", "r", encoding="utf-8-sig") as f:
    zxproj = json.load(f)

# Group sprites by groupName or base name
groups = {}
for s in zxproj["sprites"]:
    name = s["name"]
    # name is usually BaseName_Index
    base = name.rsplit("_", 1)[0]
    data = bytes.fromhex(s["dataHex"])
    groups.setdefault(base, []).append((name, data))

print(f"Total sprite groups in zxproj: {len(groups)}")
for gname, frames in groups.items():
    print(f"  {gname:25} : {len(frames)} frames")
