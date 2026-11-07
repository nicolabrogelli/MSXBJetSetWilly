with open("data/datasprite.asm", "r") as f:
    text = f.read()

# Let's inspect other sprites in datasprite.asm
# Let's see all sprites with comments (page ..., sprites ...)
import re
for m in re.finditer(r"([A-Za-z0-9_]+):?.*?(page\s*\d+,\s*sprites\s*[\d-]+)", text, re.IGNORECASE):
    print(f"{m.group(1):25} : {m.group(2)}")
