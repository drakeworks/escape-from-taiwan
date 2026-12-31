#!/usr/bin/env python3
"""WP-230: the title as Taiwan's green emergency-exit sign, lit: a runner leaving by a door, 逃離台灣, ESCAPE FROM TAIWAN. Project-owned drawing (the runner is drawn
here from circles and strokes); letters: Noto Sans TC Bold and Overpass ExtraBold (both OFL).   python3 tools/branding/make_title_sign.py
Writes game/assets/branding/title_sign.png (the box, lit) and title_glow.png (its light on the night round it, to be added)."""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../..'); OUT = ROOT + '/game/assets/branding/'
S = 2; W, H = 1160 * S, 296 * S                       # the picture is shown at half its size at 1920 x 1080
g = np.random.default_rng(230)
def layer(): return Image.new('L', (W, H), 0)
def rr(d, x0, y0, x1, y1, r, v=255): d.rounded_rectangle([x0 * S, y0 * S, x1 * S, y1 * S], r * S, fill=v)
def arr(im): return np.asarray(im, np.float32) / 255.0
def noise(n, seed):
    q = np.random.default_rng(seed).random((max(H // n, 2), max(W // n, 2))).astype(np.float32); return np.asarray(Image.fromarray(q).resize((W, H), Image.BICUBIC))
P = 26                                                # room round the box for its shadow
B = (P, P, 1160 - P, 296 - P)
box = layer(); rr(ImageDraw.Draw(box), *B, 9); face = layer(); rr(ImageDraw.Draw(face), B[0] + 11, B[1] + 11, B[2] - 11, B[3] - 11, 4); box, face = arr(box), arr(face)
# ---------------------------------------------------------------- what is white on it
ink = layer(); d = ImageDraw.Draw(ink)
def stroke(pts, w):
    pts = [(x * S, y * S) for x, y in pts]; d.line(pts, fill=255, width=int(w * S), joint='curve'); [d.ellipse([x - w * S / 2, y - w * S / 2, x + w * S / 2, y + w * S / 2], fill=255) for x, y in pts]
ox, oy = 62, 58                                       # the way out: a door, somebody running through it, the floor
d.rectangle([(ox + 96) * S, oy * S, (ox + 190) * S, (oy + 180) * S], fill=255); d.rectangle([(ox + 108) * S, (oy + 12) * S, (ox + 178) * S, (oy + 180) * S], fill=0)
def man(v):
    global d
    k = [(x * S, y * S) for x, y in ()]
    for pts, w in (([(ox + 98, oy + 62), (ox + 80, oy + 104)], 27), ([(ox + 80, oy + 106), (ox + 108, oy + 128), (ox + 100, oy + 168)], 17), ([(ox + 78, oy + 108), (ox + 60, oy + 142), (ox + 22, oy + 146)], 17), ([(ox + 100, oy + 58), (ox + 126, oy + 84), (ox + 148, oy + 74)], 13), ([(ox + 94, oy + 58), (ox + 60, oy + 62), (ox + 46, oy + 90)], 13)):
        q = [(x * S, y * S) for x, y in pts]; w = w + (13 if v == 0 else 0); d.line(q, fill=v, width=int(w * S), joint='curve'); [d.ellipse([x - w * S / 2, y - w * S / 2, x + w * S / 2, y + w * S / 2], fill=v) for x, y in q]
    r = 15 + (6 if v == 0 else 0); x, y = (ox + 113) * S, (oy + 32) * S; d.ellipse([x - r * S, y - r * S, x + r * S, y + r * S], fill=v)
man(0); man(255); d.rectangle([(ox - 4) * S, (oy + 174) * S, (ox + 190) * S, (oy + 180) * S], fill=255)
zh = ImageFont.truetype(ROOT + '/tools/fonts/source/NotoSansTC-Bold.otf', 160 * S); en = ImageFont.truetype(ROOT + '/assets/Fonts/Overpass/Overpass-ExtraBold.ttf', 58 * S)
x0, x1 = 292, 1160 - P - 38
def spaced(text, font, y, x0, x1, squeeze=1.0):       # the letters set out evenly from x0 to x1
    w = [font.getlength(c) for c in text]; gap = ((x1 - x0) * S - sum(w)) / (len(text) - 1); x = x0 * S
    for c, a in zip(text, w): d.text((x, y * S), c, font=font, fill=255, anchor='ls'); x += a + gap
spaced('逃離台灣', zh, 183, x0, x1); spaced('ESCAPE FROM TAIWAN', en, 245, x0 + 6, x1 - 5)
ink = arr(ink.filter(ImageFilter.GaussianBlur(.6 * S)))
# ---------------------------------------------------------------- lit from inside: two tubes, one of them tired
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); u, v = xx / W, yy / H
tube = np.exp(-((v - .34) / .20) ** 2) + np.exp(-((v - .68) / .20) ** 2); lit = .50 + .42 * tube / tube.max(); lit *= .72 + .28 * np.clip(np.minimum(u - .03, .97 - u) / .10, 0, 1); lit *= 1 - .38 * np.clip((u - .80) / .2, 0, 1) ** 1.4 * (.6 + .4 * np.clip((v - .4) * 5, 0, 1))
dirt = noise(90 * S, 1) * .5 + noise(28 * S, 2) * .3 + noise(8 * S, 3) * .2; lit *= .86 + .22 * dirt
drip = np.clip(noise(1, 4), 0, 1) * 0; run = np.random.default_rng(7).random((1, W // (7 * S))).astype(np.float32); run = np.asarray(Image.fromarray(np.repeat(run, 2, 0)).resize((W, H), Image.BICUBIC)); lit *= 1 - .20 * np.clip((run - .72) / .28, 0, 1) * np.clip(1 - v * 1.05, 0, 1)
fly = np.random.default_rng(12); specks = layer(); sd = ImageDraw.Draw(specks)      # dead insects lie in every such box
for _ in range(34): a, b, r = fly.uniform(B[0] + 20, B[2] - 20), B[3] - 13 - abs(fly.normal(0, 4)), fly.uniform(.7, 1.9); sd.ellipse([(a - r * 1.5) * S, (b - r) * S, (a + r * 1.5) * S, (b + r) * S], fill=170)
specks = arr(specks.filter(ImageFilter.GaussianBlur(.7 * S)))
green, white = np.array((.012, .62, .36), np.float32), np.array((.93, 1.0, .95), np.float32)
halo = arr(Image.fromarray((ink * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(7 * S)))[..., None]
col = green * lit[..., None] * (1 + .35 * halo) + np.array((.03, .07, .045)) * halo; col = col * (1 - ink[..., None]) + white * np.clip(lit * 1.10 + .06, 0, 1)[..., None] * ink[..., None]; col *= 1 - .75 * specks[..., None]
# the frame: pressed aluminium, light from above
edge = np.clip((box - face), 0, 1); hi = np.clip(1 - np.abs(yy / S - (B[1] + 2.5)) / 2.5, 0, 1) + .5 * np.clip(1 - np.abs(yy / S - (B[3] - 9)) / 2, 0, 1); alu = (.27 + .10 * noise(40 * S, 9) + .42 * hi)[..., None] * np.array((.86, .93, .92)) + np.array((.0, .10, .055)) * np.exp(-((face * 0 + np.minimum(np.abs(yy / S - (B[1] + 11)), np.abs(yy / S - (B[3] - 11)))) / 6) ** 2)[..., None]
rgb = col * face[..., None] + alu * edge[..., None]; inner = arr(Image.fromarray(((1 - face) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(5 * S))); rgb *= 1 - .55 * (inner * face)[..., None]
shade = arr(Image.fromarray((box * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(9 * S))); al = np.maximum(box, shade * .75 * (1 - box)); rgb = np.where(box[..., None] > .02, rgb, 0)
Image.fromarray((np.clip(np.dstack([rgb, al]), 0, 1) * 255 + .5).astype(np.uint8), 'RGBA').resize((1160, 296), Image.LANCZOS).save(OUT + 'title_sign.png', optimize=True)
# ---------------------------------------------------------------- its light on the air
GW, GH = 480, 240; gy, gx = np.mgrid[0:GH, 0:GW].astype(np.float32); X, Y = (gx / GW - .5) * 4.0, (gy / GH - .5) * 2.0; f = np.zeros_like(X)
for k in np.linspace(-1.05, 1.05, 22): f += np.exp(-((X - k) ** 2 + (Y * 1.25) ** 2) / .16) / 22 + .30 * np.exp(-((X - k) ** 2 + (Y * 1.1) ** 2) / .55) / 22      # a row of lamps, near and far light
f = f / f.max() * np.clip((1 - np.abs(X) / 2.0) * 4, 0, 1) * np.clip((1 - np.abs(Y)) * 4, 0, 1); f = np.clip(f + (np.random.default_rng(3).random(f.shape) - .5) / 90, 0, 1)
Image.fromarray((np.clip(f[..., None] * np.array((.03, .27, .165)), 0, 1) * 255 + .5).astype(np.uint8), 'RGB').save(OUT + 'title_glow.png', optimize=True)
print('sign', os.path.getsize(OUT + 'title_sign.png'), 'glow', os.path.getsize(OUT + 'title_glow.png'))
