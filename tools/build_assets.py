#!/usr/bin/env python3
"""
tools/build_assets.py
Extracts assets from out/WakeUpWilly.rom into binary files for the SamPr Basic port:
  - ROOMS0.BIN (Rooms 00..19, 20 * 294 bytes = 5880 bytes)
  - ROOMS1.BIN (Rooms 20..39, 20 * 294 bytes = 5880 bytes)
  - ROOMS2.BIN (Rooms 40..58, 19 * 294 bytes = 5586 bytes)
  - ITEMS.BIN  (77 items * 5 bytes = 385 bytes)
  - SPRITE0.BIN, SPRITE1.BIN (Willy, Barrel, Foot, Maria, and all guardians in MSX 16x16 sprite format)
  - DATA.BIN   (Items + Guardian Info Table)
"""
import os
import struct
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
ROM_PATH = os.path.join(ROOT, "out", "WakeUpWilly.rom")

def convert_spectrum_16x16_to_msx(data):
    """
    Converts 32 bytes of Spectrum 16x16 bitmap (16 lines of 2 bytes)
    into 32 bytes of MSX TMS9918A 16x16 hardware sprite pattern:
      - 8 bytes top-left
      - 8 bytes bottom-left
      - 8 bytes top-right
      - 8 bytes bottom-right
    """
    top_left = bytes(data[y * 2] for y in range(8))
    bot_left = bytes(data[(y + 8) * 2] for y in range(8))
    top_right = bytes(data[y * 2 + 1] for y in range(8))
    bot_right = bytes(data[(y + 8) * 2 + 1] for y in range(8))
    return top_left + bot_left + top_right + bot_right

def convert_willy_8x16_to_msx(head, body):
    top_left = bytes(head)
    bot_left = bytes(body)
    top_right = bytes(8)
    bot_right = bytes(8)
    return top_left + bot_left + top_right + bot_right

def main():
    with open(ROM_PATH, "rb") as f:
        rom = f.read()

    # 1. Extract Rooms
    # Read RoomsListTable and RoomsBankTable addresses from out/jsw_msx.sym
    symbols = {}
    with open(os.path.join(ROOT, "out", "jsw_msx.sym"), "r") as sf:
        for line in sf:
            line = line.strip()
            if not line or line.startswith(";"):
                continue
            m = re.match(r"^([A-Za-z0-9_.]+):\s+EQU\s+0x([0-9A-Fa-f]+)", line)
            if m:
                symbols[m.group(1)] = int(m.group(2), 16)

    table_addr = symbols["RoomsListTable"]
    bank_addr = symbols["RoomsBankTable"]
    table_off = table_addr - 0x4000
    bank_off = bank_addr - 0x4000

    rooms = []
    for i in range(59):
        addr = struct.unpack("<H", rom[table_off + i * 2 : table_off + i * 2 + 2])[0]
        bank = rom[bank_off + i]
        file_off = 0x4000 + (addr - 0x8000) if bank == 1 else 0x8000 + (addr - 0x8000)
        room_data = rom[file_off : file_off + 294]
        assert len(room_data) == 294, f"Room {i} wrong length {len(room_data)}"
        rooms.append(room_data)

    rooms0 = b"".join(rooms[0:20])
    rooms1 = b"".join(rooms[20:40])
    rooms2 = b"".join(rooms[40:59])

    with open(os.path.join(ROOT, "ROOMS0.BIN"), "wb") as f:
        f.write(rooms0)
    with open(os.path.join(ROOT, "ROOMS1.BIN"), "wb") as f:
        f.write(rooms1)
    with open(os.path.join(ROOT, "ROOMS2.BIN"), "wb") as f:
        f.write(rooms2)
    print(f"Extracted ROOMS0.BIN ({len(rooms0)} B), ROOMS1.BIN ({len(rooms1)} B), ROOMS2.BIN ({len(rooms2)} B)")

    # 2. Extract Items from inc/items.asm
    items_path = os.path.join(ROOT, "inc", "items.asm")
    item_re = re.compile(r"^\s*ITEM\s+RoomsListTable\.(\w+Layout),\s*(\d+),\s*(\d+),\s*(.*?),\s*(\d+)\s*$")
    
    room_layout_names = [
        "TheOffLicenceLayout", "TheBridgeLayout", "UnderTheMegaTreeLayout", "AtTheFootTheMegaTreeLayout",
        "TheDriveLayout", "TheSecurityGuardLayout", "CuckoosNestLayout", "InsideTheMegaTrunkLayout",
        "OnABranchOverTheDriveLayout", "TheFrontDoorLayout", "TheHallLayout", "TreeTopLayout",
        "OutALimbLayout", "RescueEsmereldaLayout", "IAmSureIHaveSeenThiBeforeLayout", "WeMustPerformQuirkafleegLayout",
        "UpOnTheBattlementsLayout", "OntheRoofLayout", "TheForgottenAbbeyLayout", "BallRoomEastLayout",
        "BallRoomWestLayout", "TotheKitchensMainStairwayLayout", "TheKitchenLayout", "WestOfKitchenLayout",
        "ColdStoreLayout", "EastWallBaseLayout", "TheChapelLayout", "FirstLandingLayout",
        "TheNightmareRoomLayout", "TheBanyanTreeLayout", "SwimmingPoolLayout", "HalfwayUpTheEastWallLayout",
        "TheBathroomLayout", "TopLandingLayout", "MastreBedRoomLayout", "ABitOfTreeLayout",
        "OrangeryLayout", "PriestsHoleLayout", "EmergencyGeneratorLayout", "DrJonesWillNeverBelieveThisLayout",
        "TheAtticLayout", "UnderTheRoofLayout", "ConservatoryRoofLayout", "OnTopOfTheHouseLayout",
        "UnderTheDriveLayout", "TreeRootLayout", "NomenLuniLayout", "TheWineCellarLayout",
        "WatchTowerLayout", "ToolShedLayout", "BackStairwayLayout", "BackDoorLayout",
        "WestWingLayout", "WestBedroomLayout", "WestWingRoofLayout", "AbovetheWestBedroomLayout",
        "TheBeachLayout", "TheYachtLayout", "TheBowLayout"
    ]
    name_to_id = {name: i for i, name in enumerate(room_layout_names)}

    color_map = {
        "NONE": 0, "BLUE": 1, "RED": 2, "MAGENTA": 3, "GREEN": 4, "CYAN": 5, "YELLOW": 6, "WHITE": 7
    }

    items_data = bytearray()
    with open(items_path, "r", encoding="utf-8") as f:
        for line in f:
            clean_l = line.split(";")[0].strip()
            m = item_re.match(clean_l)
            if m:
                layout_name, col_s, row_s, col_expr, status_s = m.groups()
                rid = name_to_id[layout_name]
                col = int(col_s)
                row = int(row_s)
                col_val = eval(col_expr.strip(), {}, color_map)
                color = col_val & 0xFF
                status = int(status_s)
                items_data.extend([rid, col, row, color, status])

    print(f"Extracted {len(items_data) // 5} items ({len(items_data)} B)")

    # 3. Extract Sprites into MSX format
    # Patterns 0..7: Willy Standard (4 right, 4 left)
    # Patterns 8..15: Willy Pyjama (4 right, 4 left)
    # Pattern 16: Botte
    # Pattern 17: Piede
    # Pattern 18: Vecchia (Maria)
    # Patterns 19+: Guardians
    sprites_bin = bytearray()

    # Willy Pyjama at 0x8000 in Bank 3 (file offset 0xC000)
    willy_pyjama_off = 0xC000 + (symbols["WillySpritePyjama"] - 0x8000)
    pyjama_bytes = rom[willy_pyjama_off : willy_pyjama_off + 64]
    pyjama_heads_bodies = [pyjama_bytes[i*8 : (i+1)*8] for i in range(8)]
    
    # Willy Standard at 0x8040 in Bank 3 (file offset 0xC040)
    willy_std_off = 0xC000 + (symbols["WillySpriteStandard"] - 0x8000)
    std_bytes = rom[willy_std_off : willy_std_off + 64]
    std_heads_bodies = [std_bytes[i*8 : (i+1)*8] for i in range(8)]

    # Standard Willy heads and bodies
    head_std_r = std_heads_bodies[0]
    head_std_l = std_heads_bodies[4]
    std_frames = [
        convert_willy_8x16_to_msx(head_std_r, std_heads_bodies[1]),
        convert_willy_8x16_to_msx(head_std_r, std_heads_bodies[2]),
        convert_willy_8x16_to_msx(head_std_r, std_heads_bodies[3]),
        convert_willy_8x16_to_msx(head_std_r, std_heads_bodies[2]),
        convert_willy_8x16_to_msx(head_std_l, std_heads_bodies[5]),
        convert_willy_8x16_to_msx(head_std_l, std_heads_bodies[6]),
        convert_willy_8x16_to_msx(head_std_l, std_heads_bodies[7]),
        convert_willy_8x16_to_msx(head_std_l, std_heads_bodies[6]),
    ]
    for frame in std_frames:
        sprites_bin.extend(frame)

    # Pyjama Willy heads and bodies
    head_pyj_r = pyjama_heads_bodies[0]
    head_pyj_l = pyjama_heads_bodies[4]
    pyj_frames = [
        convert_willy_8x16_to_msx(head_pyj_r, pyjama_heads_bodies[1]),
        convert_willy_8x16_to_msx(head_pyj_r, pyjama_heads_bodies[2]),
        convert_willy_8x16_to_msx(head_pyj_r, pyjama_heads_bodies[3]),
        convert_willy_8x16_to_msx(head_pyj_r, pyjama_heads_bodies[2]),
        convert_willy_8x16_to_msx(head_pyj_l, pyjama_heads_bodies[5]),
        convert_willy_8x16_to_msx(head_pyj_l, pyjama_heads_bodies[6]),
        convert_willy_8x16_to_msx(head_pyj_l, pyjama_heads_bodies[7]),
        convert_willy_8x16_to_msx(head_pyj_l, pyjama_heads_bodies[6]),
    ]
    for frame in pyj_frames:
        sprites_bin.extend(frame)

    # Pattern 16: BotteSprite
    botte_off = 0xC000 + (symbols["BotteSprite"] - 0x8000)
    sprites_bin.extend(convert_spectrum_16x16_to_msx(rom[botte_off : botte_off + 32]))

    # Pattern 17: PiedeSprite
    piede_off = 0xC000 + (symbols["PiedeSprite"] - 0x8000)
    sprites_bin.extend(convert_spectrum_16x16_to_msx(rom[piede_off : piede_off + 32]))

    # Pattern 18: VecchiaSprite
    vecchia_off = 0xC000 + (symbols["VecchiaSprite"] - 0x8000)
    sprites_bin.extend(convert_spectrum_16x16_to_msx(rom[vecchia_off : vecchia_off + 32]))

    # Patterns 19+: Enemy Sprite Table entries
    est_addr = symbols["EnemySpriteTable"]
    est_off = est_addr - 0x4000

    guardian_offsets = []
    for gtype in range(56):
        left_addr, right_addr = struct.unpack("<HH", rom[est_off + gtype * 4 : est_off + gtype * 4 + 4])
        left_file_off = 0xC000 + (left_addr - 0x8000)
        right_file_off = 0xC000 + (right_addr - 0x8000)
        
        nframes = 1 if 23 <= gtype <= 26 else 4
        
        g_start = len(sprites_bin)
        guardian_offsets.append(g_start)

        # Write Left frames (in MSX format)
        for f in range(nframes):
            frame_raw = rom[left_file_off + f * 32 : left_file_off + f * 32 + 32]
            sprites_bin.extend(convert_spectrum_16x16_to_msx(frame_raw))
        
        # Write Right frames (in MSX format)
        for f in range(nframes):
            frame_raw = rom[right_file_off + f * 32 : right_file_off + f * 32 + 32]
            sprites_bin.extend(convert_spectrum_16x16_to_msx(frame_raw))

    spr0 = bytes(sprites_bin[:7264])
    spr1 = bytes(sprites_bin[7264:])
    with open(os.path.join(ROOT, "SPRITE0.BIN"), "wb") as f:
        f.write(spr0)
    with open(os.path.join(ROOT, "SPRITE1.BIN"), "wb") as f:
        f.write(spr1)
    print(f"Extracted SPRITE0.BIN: {len(spr0)} B, SPRITE1.BIN: {len(spr1)} B (total 16x16 frames: {len(sprites_bin) // 32})")

    # Data bank: 77 items (385 B) + 56 guardian info records (224 B)
    guardian_table = bytearray()
    for gtype in range(56):
        goff = guardian_offsets[gtype]
        nf = 1 if 23 <= gtype <= 26 else 4
        guardian_table.extend(struct.pack("<HBB", goff, nf, 0))
    
    with open(os.path.join(ROOT, "DATA.BIN"), "wb") as f:
        f.write(items_data + guardian_table)
    print(f"Extracted DATA.BIN: items={len(items_data)} B, guardians={len(guardian_table)} B (total {len(items_data) + len(guardian_table)} B)")

if __name__ == "__main__":
    main()
