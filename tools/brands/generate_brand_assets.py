#!/usr/bin/env python3
"""Generates the 7GO and FamiWay brand assets (WP-113, D-035): logos, sign faces, facade bands,
awning, shelf labels, hours signs, posters, product labels, floor tiles and door chimes.

All designs are original. Fonts: Montserrat (OFL, in assets/Fonts) and Noto Sans CJK TC (OFL,
system package fonts-noto-cjk); text is rendered into the textures, no font file is added.
Usage: python3 tools/brands/generate_brand_assets.py   (from the project root)
Requires Pillow and numpy. Output: game/world/stores/brand_assets/<brand>/.
"""
import math, os, wave, struct
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "game/world/stores/brand_assets")
MONT = os.path.join(ROOT, "assets/Fonts/Montserrat/Montserrat-%s.ttf")
CJK = "/usr/share/fonts/opentype/noto/NotoSansCJK-%s.ttc"
CJK_TC = 3  # face index of Noto Sans CJK TC in the collection


def mont(size, weight="Black"):
    return ImageFont.truetype(MONT % weight, size)


def cjk(size, weight="Bold"):
    return ImageFont.truetype(CJK % weight, size, index=CJK_TC)


def hexc(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


BRANDS = {
    "7go": {
        "name": "7GO", "zh": "柒購便利商店", "slogan": "Go Anytime. Go Anywhere.", "slogan_zh": "隨時出發 處處都到",
        "green": hexc("1f5e3b"), "orange": hexc("f28c1e"), "red": hexc("d8312a"), "white": (250, 250, 248),
        "products": [
            ("Jade Leaf", "Green Tea", "玉葉綠茶", "bottle", hexc("2f7d4a")),
            ("Formosa", "Milk Tea", "福爾摩沙奶茶", "bottle", hexc("b07a4a")),
            ("Uncle Lin's", "Beef Noodles", "林伯牛肉麵", "bowl", hexc("c23b22")),
            ("GO! Cup", "Noodles", "走走杯麵", "bowl", hexc("f2a01e")),
            ("Night Owl", "Coffee", "夜貓咖啡", "can", hexc("3b2a20")),
            ("Crispy", "Seaweed", "香脆海苔", "bag", hexc("2c4a2a")),
            ("Mountain", "Spring Water", "山泉水", "bottle", hexc("4aa3d8")),
            ("Hot Bento", "Pork Rice", "排骨便當", "box", hexc("d8312a")),
        ],
    },
    "famiway": {
        "name": "FamiWay", "zh": "家路便利商店", "slogan": "Your Everyday Stop.", "slogan_zh": "每天的好鄰居",
        "blue": hexc("1c6fb8"), "green": hexc("3fae5a"), "white": (252, 253, 255), "sky": hexc("d9ecf8"),
        "products": [
            ("Cloud", "Pudding", "雲朵布丁", "cup", hexc("f4d27a")),
            ("Mango", "Jelly Cup", "芒果果凍", "cup", hexc("f7a531")),
            ("Morning", "Onigiri", "早安飯糰", "triangle", hexc("2d6a3e")),
            ("Garden", "Salad", "田園沙拉", "box", hexc("6cbf5a")),
            ("Way", "Latte", "家路拿鐵", "can", hexc("8a5a3c")),
            ("Lychee", "Fruit Tea", "荔枝果茶", "bottle", hexc("e86a8a")),
            ("Matcha", "Roll Cake", "抹茶蛋糕捲", "box", hexc("7fa34a")),
            ("Sesame", "Bun", "芝麻包", "bag", hexc("c9a36a")),
        ],
    },
}


def centered(d, xy, text, font, fill):
    l, t, r, b = d.textbbox((0, 0), text, font=font)
    d.text((xy[0] - (r - l) / 2 - l, xy[1] - (b - t) / 2 - t), text, font=font, fill=fill)


# ---------------------------------------------------------------- 7GO
def logo_7go(b, size=512):
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    s = size / 512
    d.ellipse([8 * s, 8 * s, 504 * s, 504 * s], fill=b["green"] + (255,))
    d.ellipse([28 * s, 28 * s, 484 * s, 484 * s], outline=b["white"] + (255,), width=int(8 * s))
    centered(d, (256 * s, 222 * s), "7GO", mont(int(170 * s)), b["white"])
    # Forward arrow swoosh (orange) with a red tip.
    d.polygon([(110 * s, 330 * s), (360 * s, 318 * s), (360 * s, 292 * s), (420 * s, 340 * s), (360 * s, 388 * s),
               (360 * s, 362 * s), (110 * s, 352 * s)], fill=b["orange"] + (255,))
    d.polygon([(380 * s, 308 * s), (420 * s, 340 * s), (380 * s, 372 * s)], fill=b["red"] + (255,))
    return im


def band_7go(b):
    # Forward-leaning chevron speed stripes (tileable, 1024x128): green, orange, red on white.
    w, h = 1024, 128
    im = Image.new("RGB", (w, h), b["white"])
    d = ImageDraw.Draw(im)
    rows = [(14, 54, b["green"]), (62, 88, b["orange"]), (96, 110, b["red"])]
    seg, gap, slant = 112, 16, 28
    for y0, y1, col in rows:
        x = 0
        while x < w + seg:
            for off in (-w, 0):
                xx = x + off
                d.polygon([(xx + slant, y0), (xx + seg + slant, y0), (xx + seg, y1), (xx, y1)], fill=col)
            x += seg + gap
    return im


def sign_7go(b):
    w, h = 1024, 256
    im = Image.new("RGB", (w, h), b["white"])
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, w, 22], fill=b["green"])
    d.rectangle([0, h - 22, w, h], fill=b["green"])
    lg = logo_7go(b, 200)
    im.paste(lg, (24, 28), lg)
    d.text((246, 34), "7GO", font=mont(116), fill=b["green"])
    d.text((560, 44), b["zh"], font=cjk(60), fill=b["red"])
    d.text((560, 128), b["slogan"], font=mont(29, "Bold"), fill=b["orange"])
    d.text((250, 172), "OPEN 24H", font=mont(30, "Bold"), fill=b["red"])
    d.text((560, 172), b["slogan_zh"], font=cjk(30, "Medium"), fill=b["green"])
    return im


def label_7go(b):
    w, h = 256, 64
    im = Image.new("RGB", (w, h), b["white"])
    d = ImageDraw.Draw(im)
    d.polygon([(0, 0), (90, 0), (70, h), (0, h)], fill=b["green"])
    d.polygon([(92, 0), (104, 0), (84, h), (72, h)], fill=b["orange"])
    d.text((10, 10), "7GO", font=mont(30), fill=b["white"])
    d.text((120, 4), "$ 35", font=mont(40, "Bold"), fill=b["red"])
    return im


def hours_7go(b):
    im = Image.new("RGB", (256, 256), b["red"])
    d = ImageDraw.Draw(im)
    d.rectangle([12, 12, 244, 244], fill=b["green"])
    centered(d, (128, 92), "24H", mont(96), b["white"])
    centered(d, (128, 172), "全天營業", cjk(40), b["orange"])
    centered(d, (128, 218), "OPEN ALL DAY", mont(20, "Bold"), b["white"])
    return im


# ---------------------------------------------------------------- FamiWay
def logo_famiway(b, size=512):
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    s = size / 512
    d.rounded_rectangle([8 * s, 8 * s, 504 * s, 504 * s], radius=int(96 * s), fill=b["white"] + (255,),
                        outline=b["blue"] + (255,), width=int(14 * s))
    # A winding path (the "way") in green, ending at a small blue house roof.
    r = 20 * s
    for i in range(400):
        t = i / 399
        x = 110 * s + t * 270 * s
        y = 405 * s - t * 215 * s + math.sin(t * math.pi * 2.0) * 34 * s
        d.ellipse([x - r, y - r, x + r, y + r], fill=b["green"] + (255,))
    d.polygon([(330 * s, 150 * s), (410 * s, 86 * s), (490 * s, 150 * s)], fill=b["blue"] + (255,))
    d.rectangle([350 * s, 150 * s, 470 * s, 210 * s], fill=b["blue"] + (255,))
    return im


def band_famiway(b):
    # Wave "path" band (tileable, 1024x128): blue line over a green wave on white.
    w, h = 1024, 128
    im = Image.new("RGB", (w, h), b["white"])
    d = ImageDraw.Draw(im)
    d.rectangle([0, 10, w, 30], fill=b["blue"])
    pts = [(x, 78 + math.sin(x / w * math.pi * 4) * 18) for x in range(0, w + 1, 4)]
    d.line(pts, fill=b["green"], width=22)
    for x in range(64, w, 128):
        d.ellipse([x - 7, 108, x + 7, 122], fill=b["blue"])
    return im


def awning_famiway(b):
    # Vertical blue / white stripes with a scalloped green edge (alpha), tileable 512x256.
    w, h = 512, 256
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    stripe = 64
    for i in range(w // stripe):
        d.rectangle([i * stripe, 0, (i + 1) * stripe, 196], fill=(b["blue"] if i % 2 == 0 else b["white"]) + (255,))
    d.rectangle([0, 180, w, 200], fill=b["green"] + (255,))
    for i in range(w // stripe):
        d.pieslice([i * stripe, 168, (i + 1) * stripe, 240], 0, 180, fill=b["green"] + (255,))
    return im


def sign_famiway(b):
    w, h = 1024, 256
    im = Image.new("RGB", (w, h), b["white"])
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, w, h], outline=b["blue"], width=14)
    d.rectangle([14, h - 46, w - 14, h - 14], fill=b["green"])
    lg = logo_famiway(b, 190)
    im.paste(lg, (28, 22), lg)
    d.text((240, 22), "FamiWay", font=mont(104, "ExtraBold"), fill=b["blue"])
    d.text((244, 150), b["zh"] + "  ·  " + b["slogan"], font=cjk(36, "Medium"), fill=b["blue"])
    centered(d, (w / 2, h - 30), b["slogan_zh"], cjk(22, "Medium"), b["white"])
    return im


def label_famiway(b):
    w, h = 256, 64
    im = Image.new("RGB", (w, h), b["sky"])
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([4, 6, 104, 58], radius=12, fill=b["blue"])
    d.text((14, 14), "Fami", font=mont(28, "ExtraBold"), fill=b["white"])
    d.rectangle([0, 0, w, 5], fill=b["green"])
    d.text((128, 6), "$ 39", font=mont(40, "Bold"), fill=b["blue"])
    return im


def hours_famiway(b):
    im = Image.new("RGB", (256, 256), b["white"])
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([10, 10, 246, 246], radius=40, outline=b["blue"], width=12)
    centered(d, (128, 88), "24h", mont(92, "ExtraBold"), b["blue"])
    centered(d, (128, 166), "全天營業", cjk(40, "Medium"), b["green"])
    centered(d, (128, 214), "always open", mont(22, "Bold"), b["blue"])
    return im


# ---------------------------------------------------------------- shared
def product_label(b, brand_key, p, accent):
    head, sub, zh, shape, col = p
    im = Image.new("RGB", (256, 256), col)
    d = ImageDraw.Draw(im)
    light = tuple(min(255, int(c + (255 - c) * 0.75)) for c in col)
    dark = tuple(int(c * 0.55) for c in col)
    d.rectangle([0, 150, 256, 256], fill=light)
    c = (255, 255, 255)
    # Simple pictogram of the pack shape.
    if shape == "bottle":
        d.rounded_rectangle([104, 40, 152, 140], radius=12, fill=c); d.rectangle([118, 22, 138, 42], fill=c)
    elif shape == "bowl":
        d.chord([70, 40, 186, 150], 0, 180, fill=c); d.line([(90, 70), (170, 30)], fill=c, width=6)
    elif shape == "can":
        d.rounded_rectangle([96, 34, 160, 140], radius=8, fill=c)
    elif shape == "cup":
        d.polygon([(84, 50), (172, 50), (156, 140), (100, 140)], fill=c)
    elif shape == "triangle":
        d.polygon([(128, 34), (190, 140), (66, 140)], fill=c); d.rectangle([100, 110, 156, 140], fill=(30, 30, 30))
    elif shape == "bag":
        d.polygon([(80, 40), (176, 40), (168, 140), (88, 140)], fill=c); d.line([(80, 52), (176, 52)], fill=col, width=4)
    else:
        d.rounded_rectangle([64, 60, 192, 136], radius=10, fill=c)
    d.text((10, 6), head, font=mont(22, "Bold"), fill=c if sum(col) < 520 else dark)
    centered(d, (128, 178), sub, mont(26, "ExtraBold"), dark)
    centered(d, (128, 222), zh, cjk(30), dark)
    d.rectangle([196, 4, 252, 24], fill=accent)
    centered(d, (224, 14), "7GO" if brand_key == "7go" else "Fami", mont(13, "Black"), (255, 255, 255))
    return im


def poster(b, brand_key, p, colors):
    w, h = 512, 768
    top, mid = colors
    im = Image.new("RGB", (w, h), top)
    d = ImageDraw.Draw(im)
    d.polygon([(0, 420), (w, 340), (w, h), (0, h)], fill=mid)
    lab = product_label(b, brand_key, p, top).resize((300, 300))
    im.paste(lab, (106, 150))
    centered(d, (w / 2, 70), "NEW!" if brand_key == "7go" else "Fresh today", mont(64, "Black"), (255, 255, 255))
    centered(d, (w / 2, 530), p[0] + " " + p[1], mont(36, "ExtraBold"), (255, 255, 255))
    centered(d, (w / 2, 600), p[2], cjk(48), (255, 255, 255))
    centered(d, (w / 2, 690), b["slogan"], mont(26, "Bold"), (255, 255, 255))
    return im


def tiles(base, grout, accent=None):
    im = Image.new("RGB", (256, 256), base)
    d = ImageDraw.Draw(im)
    for i in (0, 128):
        d.line([(i, 0), (i, 256)], fill=grout, width=3)
        d.line([(0, i), (256, i)], fill=grout, width=3)
    if accent:
        d.rectangle([60, 60, 68, 68], fill=accent)
        d.rectangle([188, 188, 196, 196], fill=accent)
    return im


def chime(notes, path, timbre):
    """notes: [(freq Hz, start s, length s, gain)]. Bell (inharmonic partials) or marimba (soft)."""
    sr = 44100
    total = max(s + l for _, s, l, _ in notes) + 0.6
    out = np.zeros(int(sr * total))
    for f, start, length, g in notes:
        n = int(sr * (length + 0.6))
        t = np.arange(n) / sr
        if timbre == "bell":
            parts = [(1.0, 1.0), (2.76, 0.35), (5.4, 0.12)]
            env = np.exp(-t * 3.2)
        else:
            parts = [(1.0, 1.0), (4.0, 0.18), (10.0, 0.04)]
            env = np.exp(-t * 5.0)
        attack = np.minimum(1.0, t / 0.006)
        sig = sum(a * np.sin(2 * np.pi * f * m * t) for m, a in parts) * env * attack * g
        i0 = int(sr * start)
        out[i0:i0 + n] += sig[: len(out) - i0]
    out = out / (np.max(np.abs(out)) + 1e-9) * 0.8
    fade = int(sr * 0.05)
    out[-fade:] *= np.linspace(1, 0, fade)
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr)
        w.writeframes(b"".join(struct.pack("<h", int(v * 32767)) for v in out))
    return total


def note(name):
    names = {"C": -9, "C#": -8, "D": -7, "D#": -6, "E": -5, "F": -4, "F#": -3, "G": -2, "G#": -1, "A": 0, "A#": 1, "B": 2}
    return 440.0 * 2 ** ((names[name[:-1]] + 12 * (int(name[-1]) - 4)) / 12)


def main():
    for key, b in BRANDS.items():
        out = os.path.join(OUT, key)
        os.makedirs(os.path.join(out, "products"), exist_ok=True)
        if key == "7go":
            logo_7go(b).save(os.path.join(out, "logo.png"))
            band_7go(b).save(os.path.join(out, "band.png"))
            sign_7go(b).save(os.path.join(out, "sign_face.png"))
            label_7go(b).save(os.path.join(out, "shelf_label.png"))
            hours_7go(b).save(os.path.join(out, "hours_sign.png"))
            accent, poster_cols = b["red"], [(b["green"], b["orange"]), (b["red"], b["green"]), (b["orange"], b["red"])]
            tiles((236, 236, 232), (200, 200, 196)).save(os.path.join(out, "floor_tiles.png"))
            # 7GO chime: bright, quick bell figure, rising then a fourth up (original).
            ln = chime([(note("D6"), 0.0, 0.18, 1.0), (note("A5"), 0.16, 0.18, 0.9), (note("D6"), 0.32, 0.18, 1.0),
                        (note("G6"), 0.5, 0.9, 1.0)], os.path.join(out, "chime.wav"), "bell")
        else:
            logo_famiway(b).save(os.path.join(out, "logo.png"))
            band_famiway(b).save(os.path.join(out, "band.png"))
            awning_famiway(b).save(os.path.join(out, "awning.png"))
            sign_famiway(b).save(os.path.join(out, "sign_face.png"))
            label_famiway(b).save(os.path.join(out, "shelf_label.png"))
            hours_famiway(b).save(os.path.join(out, "hours_sign.png"))
            accent, poster_cols = b["blue"], [(b["blue"], b["green"]), (b["green"], b["blue"]), (hexc("f7a531"), b["blue"])]
            tiles((244, 246, 248), (210, 214, 220), b["sky"]).save(os.path.join(out, "floor_tiles.png"))
            # FamiWay chime: soft marimba, gentle rising major-sixth figure (original).
            ln = chime([(note("A4"), 0.0, 0.3, 0.9), (note("C#5"), 0.26, 0.3, 0.85), (note("F#5"), 0.52, 0.3, 0.85),
                        (note("E5"), 0.78, 0.3, 0.8), (note("A5"), 1.04, 1.1, 0.95)], os.path.join(out, "chime.wav"), "marimba")
        for i, p in enumerate(b["products"]):
            product_label(b, key, p, accent).save(os.path.join(out, "products", "label_%02d.png" % (i + 1)))
        for i, cols in enumerate(poster_cols):
            poster(b, key, b["products"][i * 2], cols).save(os.path.join(out, "poster_%02d.png" % (i + 1)))
        print(key, "chime %.2f s" % ln)


if __name__ == "__main__":
    main()
