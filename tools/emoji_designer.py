#!/usr/bin/env python3
"""Convert 11x11 ASCII pixel art to hex strings for PixelEmojiProvider.

Usage:
    python3 tools/emoji_designer.py

Enter emoji name, then 11 rows of 11 characters each.
Use '#' or 'x' for ON, '.' or ' ' for OFF.
Outputs the Dart list literal ready to paste.

Example:
    name: wifi
    row 0: ..#######..
    row 1: .##.....##.
    ...
"""

import sys

def row_to_hex(row: str) -> str:
    if len(row) != 11:
        raise ValueError(f"Row must be 11 chars, got {len(row)}: {row!r}")
    val = 0
    for i, ch in enumerate(row):
        if ch in ('#', 'x', 'X', '1'):
            val |= 1 << (10 - i)
    return f"{val:03x}"

def hex_to_row(h: str) -> str:
    val = int(h, 16)
    return ''.join('#' if (val >> (10 - i)) & 1 else '.' for i in range(11))

def design_emoji():
    name = input("name: ").strip()
    if not name:
        return None
    rows = []
    for i in range(11):
        raw = input(f"row {i:2d}: ").strip()
        raw = raw.replace(' ', '.').replace('0', '.')
        if len(raw) != 11:
            print(f"  ERROR: expected 11 chars, got {len(raw)}")
            return None
        rows.append(raw)

    hexes = [row_to_hex(r) for r in rows]

    print(f"\n  '{name}': [")
    print(f"    '{hexes[0]}', '{hexes[1]}', '{hexes[2]}', '{hexes[3]}', '{hexes[4]}', '{hexes[5]}', '{hexes[6]}', '{hexes[7]}', '{hexes[8]}', '{hexes[9]}',")
    print(f"    '{hexes[10]}',")
    print(f"  ],")

    print(f"\n  Preview:")
    for i, h in enumerate(hexes):
        print(f"  {hex_to_row(h)}  {h}")

    return name

def verify_existing():
    print("Paste hex values (11 per line, comma-separated, or one per line). Empty line to finish.")
    hexes = []
    while len(hexes) < 11:
        line = input().strip().strip("'\"[], ")
        if not line:
            break
        for part in line.split(","):
            part = part.strip().strip("'\"")
            if part:
                hexes.append(part)
    if len(hexes) != 11:
        print(f"ERROR: need 11 hex values, got {len(hexes)}")
        return
    for h in hexes:
        print(f"  {hex_to_row(h)}  {h}")

if __name__ == '__main__':
    if len(sys.argv) > 1 and sys.argv[1] == '--verify':
        verify_existing()
    else:
        print("Badge Magic emoji designer (11x11 grid)")
        print("Use # for ON, . for OFF. Enter empty name to quit.\n")
        while True:
            result = design_emoji()
            if result is None:
                break
            print()
