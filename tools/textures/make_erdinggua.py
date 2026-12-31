#!/usr/bin/env python3
"""Generates 二丁掛 (er-ding-gua) facade tile textures: 227 x 60 mm glazed tiles in running bond with
8 mm grout, the cladding of most 1970s-90s Taiwanese walk-ups. Writes Color, NormalGL and Roughness
(1024 px = 1.14 m square, tileable). Usage: python3 make_erdinggua.py <out_dir>  (needs Pillow and numpy; WP-132, D-094)"""
import sys, os, random, math
from PIL import Image, ImageFilter, ImageDraw
import numpy as np

OUT = sys.argv[1]
PX = 1024
M = 1.14                      # metres per texture
S = PX / M                    # px per metre
TW, TH, G = 0.227 + 0.008, 0.060 + 0.008, 0.008
VARIANTS = {
    "ErDingGua_Red":   [(150, 72, 52), (134, 62, 46), (162, 84, 60), (120, 58, 44), (146, 78, 62)],
    "ErDingGua_Cream": [(214, 200, 172), (202, 186, 158), (222, 210, 186), (196, 182, 150), (210, 194, 162)],
}
GROUT = (178, 174, 166)

def make(name, palette, seed):
    rnd = random.Random(seed)
    cols = round(M / TW); rows = 2 * round(M / TH / 2)   # even, so the running bond tiles
    tw = PX / cols; th = PX / rows; g = G * S
    col = np.zeros((PX, PX, 3), np.float32); col[:] = GROUT
    height = np.zeros((PX, PX), np.float32)
    rough = np.full((PX, PX), 0.85, np.float32)
    yy, xx = np.mgrid[0:PX, 0:PX]
    for r in range(rows):
        off = (tw / 2) if r % 2 else 0.0
        for c in range(-1, cols + 1):
            x0 = c * tw + off + g / 2; x1 = x0 + tw - g
            y0 = r * th + g / 2; y1 = y0 + th - g
            base = np.array(rnd.choice(palette), np.float32) * rnd.uniform(0.93, 1.06)
            for (ax0, ax1) in [(x0, x1), (x0 - PX, x1 - PX), (x0 + PX, x1 + PX)]:
                ix0, ix1 = int(max(0, math.floor(ax0))), int(min(PX, math.ceil(ax1)))
                iy0, iy1 = int(max(0, math.floor(y0))), int(min(PX, math.ceil(y1)))
                if ix1 <= ix0 or iy1 <= iy0:
                    continue
                sub = (slice(iy0, iy1), slice(ix0, ix1))
                # a soft glaze gradient and speckle
                gy = (yy[sub] - y0) / max(1, (y1 - y0))
                shade = (1.0 + 0.05 * (0.5 - gy))[..., None]
                col[sub] = base * shade
                height[sub] = 1.0
                rough[sub] = rnd.uniform(0.32, 0.45)
    noise = np.random.default_rng(seed).normal(0, 6, (PX, PX, 1)).astype(np.float32)
    col = np.clip(col + noise, 0, 255)
    # grime: darker toward the bottom of each texture row band is avoided (tileable); light overall dirt
    dirt = np.array(Image.fromarray((np.random.default_rng(seed + 1).random((64, 64)) * 255).astype(np.uint8)).resize((PX, PX), Image.BICUBIC), np.float32) / 255.0
    col *= (0.95 + 0.05 * dirt)[..., None]
    h = Image.fromarray((height * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.6))
    hf = np.array(h, np.float32) / 255.0
    dx = (np.roll(hf, -1, 1) - np.roll(hf, 1, 1)) * 2.5
    dy = (np.roll(hf, -1, 0) - np.roll(hf, 1, 0)) * 2.5
    n = np.dstack([-dx, dy, np.ones_like(hf)])          # OpenGL convention (+Y up)
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    nrm = ((n * 0.5 + 0.5) * 255).astype(np.uint8)
    d = os.path.join(OUT, name); os.makedirs(d, exist_ok=True)
    Image.fromarray(col.astype(np.uint8)).save(os.path.join(d, name + "_1K-JPG_Color.jpg"), quality=90)
    Image.fromarray(nrm).save(os.path.join(d, name + "_1K-JPG_NormalGL.jpg"), quality=92)
    Image.fromarray((np.clip(rough, 0, 1) * 255).astype(np.uint8)).save(os.path.join(d, name + "_1K-JPG_Roughness.jpg"), quality=90)
    print("wrote", d)

for i, (k, v) in enumerate(VARIANTS.items()):
    make(k, v, 133 + i)
