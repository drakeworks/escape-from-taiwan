#!/usr/bin/env python3
"""Controller glyph sheets (WP-098 stage 3, D-168; KI-027): one 10x10 sheet of 100 px cells per pad family, the
frame being Godot's JoyButton index (0 bottom face, 1 right, 2 left, 3 top, 4 back, 5 guide, 6 start, 7 left
stick, 8 right stick, 9 left shoulder, 10 right shoulder, 11-14 d-pad up/down/left/right) and 17/18 the left and
right triggers, as DynamicInputIcon reads them. Drawn here (project-owned, CC0 like the rest of our art).
Usage (from the project root): python3 tools/ui/make_pad_glyphs.py"""
import os
from PIL import Image, ImageDraw, ImageFont

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "assets/Graphics/InputIcons")
FONT = None
for f in ["/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", "/usr/share/fonts/dejavu/DejaVuSans-Bold.ttf"]:
    if os.path.exists(f):
        FONT = f
def font(size):
    return ImageFont.truetype(FONT, size) if FONT else ImageFont.load_default()

C = 100
WHITE = (245, 245, 245, 255)
DARK = (40, 40, 44, 255)
EDGE = (20, 20, 22, 255)


def cell(sheet, i):
    x, y = (i % 10) * C, (i // 10) * C
    return x, y


def text_center(d, cx, cy, s, size, fill=DARK, max_w=76):
    f = font(size)
    b = d.textbbox((0, 0), s, font=f)
    while b[2] - b[0] > max_w and size > 10:
        size -= 1
        f = font(size)
        b = d.textbbox((0, 0), s, font=f)
    d.text((cx - (b[2] - b[0]) / 2 - b[0], cy - (b[3] - b[1]) / 2 - b[1]), s, font=f, fill=fill)


def face(d, x, y, colour, label=None, shape=None):
    d.ellipse([x + 12, y + 12, x + 88, y + 88], fill=DARK, outline=EDGE, width=3)
    cx, cy = x + 50, y + 50
    if label:
        text_center(d, cx, cy, label, 44, fill=colour)
    elif shape == "cross":
        d.line([cx - 18, cy - 18, cx + 18, cy + 18], fill=colour, width=8)
        d.line([cx - 18, cy + 18, cx + 18, cy - 18], fill=colour, width=8)
    elif shape == "circle":
        d.ellipse([cx - 20, cy - 20, cx + 20, cy + 20], outline=colour, width=7)
    elif shape == "square":
        d.rectangle([cx - 17, cy - 17, cx + 17, cy + 17], outline=colour, width=7)
    elif shape == "triangle":
        d.polygon([(cx, cy - 21), (cx + 20, cy + 14), (cx - 20, cy + 14)], outline=colour, width=7)


def dots(d, x, y, which):
    """A generic pad's face button: the diamond of four, the pressed one filled (bottom, right, left, top)."""
    cx, cy = x + 50, y + 50
    pos = [(0, 26), (26, 0), (-26, 0), (0, -26)]
    for k, (dx, dy) in enumerate(pos):
        r = 13
        d.ellipse([cx + dx - r, cy + dy - r, cx + dx + r, cy + dy + r], fill=DARK if k == which else WHITE, outline=EDGE, width=3)


def pill(d, x, y, label, size=30):
    d.rounded_rectangle([x + 6, y + 26, x + 94, y + 74], radius=16, fill=WHITE, outline=EDGE, width=3)
    text_center(d, x + 50, y + 50, label, size, max_w=78)


def shoulder(d, x, y, label, trigger=False):
    if trigger:
        d.rounded_rectangle([x + 14, y + 10, x + 86, y + 90], radius=22, fill=WHITE, outline=EDGE, width=3)
    else:
        d.rounded_rectangle([x + 8, y + 24, x + 92, y + 76], radius=12, fill=WHITE, outline=EDGE, width=3)
    text_center(d, x + 50, y + 50, label, 34)


def stick(d, x, y, label):
    d.ellipse([x + 14, y + 14, x + 86, y + 86], fill=WHITE, outline=EDGE, width=3)
    d.ellipse([x + 22, y + 22, x + 78, y + 78], outline=(150, 150, 150, 255), width=2)
    text_center(d, x + 50, y + 50, label, 28, max_w=44)


def dpad(d, x, y, arm):
    cx, cy = x + 50, y + 50
    w = 14
    d.rectangle([cx - w, y + 12, cx + w, y + 88], fill=WHITE, outline=EDGE, width=3)
    d.rectangle([x + 12, cy - w, x + 88, cy + w], fill=WHITE, outline=EDGE, width=3)
    d.rectangle([cx - w + 3, cy - w + 3, cx + w - 3, cy + w - 3], fill=WHITE)
    box = {"up": [cx - w + 3, y + 15, cx + w - 3, cy - w], "down": [cx - w + 3, cy + w, cx + w - 3, y + 85],
           "left": [x + 15, cy - w + 3, cx - w, cy + w - 3], "right": [cx + w, cy - w + 3, x + 85, cy + w - 3]}[arm]
    d.rectangle(box, fill=DARK)


FAMILIES = {
    "xbox": {"faces": [("A", (110, 200, 80, 255)), ("B", (230, 70, 60, 255)), ("X", (70, 130, 230, 255)), ("Y", (240, 200, 50, 255))],
             "back": "VIEW", "guide": "XBOX", "start": "MENU", "ls": "LS", "rs": "RS", "lb": "LB", "rb": "RB", "lt": "LT", "rt": "RT"},
    "playstation": {"shapes": [("cross", (130, 170, 240, 255)), ("circle", (240, 110, 110, 255)), ("square", (230, 140, 200, 255)), ("triangle", (90, 210, 170, 255))],
             "back": "CREATE", "guide": "PS", "start": "OPTIONS", "ls": "L3", "rs": "R3", "lb": "L1", "rb": "R1", "lt": "L2", "rt": "R2"},
    "generic": {"dots": True,
             "back": "BACK", "guide": "GUIDE", "start": "START", "ls": "L3", "rs": "R3", "lb": "LB", "rb": "RB", "lt": "LT", "rt": "RT"},
    "nintendo": {"faces": [("B", WHITE), ("A", WHITE), ("Y", WHITE), ("X", WHITE)],
             "back": "\u2212", "guide": "HOME", "start": "+", "ls": "LS", "rs": "RS", "lb": "L", "rb": "R", "lt": "ZL", "rt": "ZR"},
}

for fam, spec in FAMILIES.items():
    im = Image.new("RGBA", (C * 10, C * 10), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for i in range(4):
        x, y = cell(im, i)
        if spec.get("dots"):
            dots(d, x, y, i)
        elif "faces" in spec:
            face(d, x, y, spec["faces"][i][1], label=spec["faces"][i][0])
        else:
            face(d, x, y, spec["shapes"][i][1], shape=spec["shapes"][i][0])
    for i, k in [(4, "back"), (5, "guide"), (6, "start")]:
        x, y = cell(im, i)
        lab = spec[k]
        pill(d, x, y, lab, 30)
    for i, k in [(7, "ls"), (8, "rs")]:
        x, y = cell(im, i)
        stick(d, x, y, spec[k])
    for i, k in [(9, "lb"), (10, "rb")]:
        x, y = cell(im, i)
        shoulder(d, x, y, spec[k])
    for i, arm in [(11, "up"), (12, "down"), (13, "left"), (14, "right")]:
        x, y = cell(im, i)
        dpad(d, x, y, arm)
    for i, k in [(17, "lt"), (18, "rt")]:
        x, y = cell(im, i)
        shoulder(d, x, y, spec[k], trigger=True)
    im.save(os.path.join(OUT, "PadGlyphs_%s.png" % fam))
print("ok")
