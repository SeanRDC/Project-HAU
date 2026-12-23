"""Makes lenox_spritesheet.png from Sasha's sheet: grey fur at Nonox's in-game shade,
light-cyan eyes, and no forehead stripes on the front poses.
Usage: python3 recolor_from_sasha.py sasha_spritesheet.png lenox_spritesheet.png"""
import sys
from PIL import Image

FUR = {  # Sasha -> Lenox (fur ramp, light to dark)
    (252, 220, 170): (155, 154, 156),  # cream highlight
    (250, 196, 130): (119, 118, 123),  # base fur
    (246, 164, 86): (103, 102, 108),
    (236, 132, 56): (90, 90, 95),
    (212, 98, 36): (77, 76, 82),
    (170, 64, 24): (63, 62, 70),
    (140, 70, 44): (56, 55, 63),
    (126, 52, 30): (47, 47, 54),
    (108, 50, 32): (42, 41, 49),
    (92, 40, 30): (34, 34, 42),        # outline
}
FACE = {
    (240, 150, 140): (240, 160, 172),  # blush
    (170, 60, 64): (196, 110, 128),    # nose / mouth
    (170, 164, 78): (110, 206, 224),   # iris, light cyan
    (214, 206, 118): (170, 236, 244),  # iris highlight
    (46, 34, 28): (28, 40, 56),        # pupil
    (52, 38, 30): (34, 44, 58),
    (255, 250, 236): (255, 255, 255),  # eye glint
}
MAP = {**FUR, **FACE}
BASE = FUR[(250, 196, 130)]
CYAN = {FACE[(170, 164, 78)], FACE[(214, 206, 118)]}
MARKS = {v for k, v in FUR.items() if v not in (BASE, FUR[(92, 40, 30)], FUR[(108, 50, 32)])}

src, dst = sys.argv[1], sys.argv[2]
im = Image.open(src).convert("RGBA")
px = im.load()
missing = set()
for y in range(im.height):
    for x in range(im.width):
        r, g, b, a = px[x, y]
        if a == 0:
            continue
        if (r, g, b) in MAP:
            px[x, y] = MAP[(r, g, b)] + (a,)
        else:
            missing.add((r, g, b))
if missing:
    sys.exit(f"unmapped colours: {missing}")

# Clear the forehead stripes on the three front poses (row 0, columns 0-2):
# between the eyes' outer edges, from below the head outline to just above the eyes.
for i in range(3):
    x0 = i * 48
    eye = min(y for y in range(48) for x in range(x0, x0 + 48) if px[x, y][:3] in CYAN)
    xs = [x for x in range(x0, x0 + 48) if px[x, eye][:3] in CYAN]
    left, right = min(xs), max(xs)
    top = min(y for y in range(48) for x in range(left, right + 1) if px[x, y][3])
    for y in range(top + 1, eye - 1):
        for x in range(left + 2, right - 1):
            if px[x, y][3] and px[x, y - 1][3] and px[x, y][:3] in MARKS:
                px[x, y] = BASE + (255,)

im.save(dst)
