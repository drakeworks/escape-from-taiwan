#!/usr/bin/env python3
"""WP-149, WP-230: the main menu's backdrop, made of the game's own Taipei: Zhen at the railing of a lookout over Xinyi, the city burning below him. Lays the pictures that
tools/branding/title_scene.gd takes from one place (day, dusk, night, how far everything is) over each other as a night with fires, smoke and haze.
    TITLE_OUT=/tmp/title godot ... res://tools/qa/test_runner.tscn -- res://tools/branding/title_scene.gd       (1920x1080)
    python3 tools/branding/make_menu_backdrop.py [/tmp/title]
Writes game/assets/branding/menu_backdrop.png and menu_beam.png (the searchlight's beam, swept over it by MenuBackdrop). Project-owned: nothing in it is from elsewhere."""
import os, sys
import numpy as np
from PIL import Image, ImageFilter
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../..'); OUT = ROOT + '/game/assets/branding/'; SRC = sys.argv[1] if len(sys.argv) > 1 else '/tmp/title'
W, H = 1920, 1080; rng = np.random.default_rng(230)
lin = lambda n: (np.asarray(Image.open('%s/%s.png' % (SRC, n)).convert('RGB').resize((W, H), Image.LANCZOS), np.float32) / 255) ** 2.2
day, dusk, night = lin('day'), lin('dusk'), lin('night'); far = np.asarray(Image.open(SRC + '/far.png').convert('L').resize((W, H), Image.NEAREST), np.float32) / 255; far = np.exp(far * np.log(5000.0))
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); step = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1)); mix = lambda a, b, t: a + (b - a) * t
def blur(a, r):
    if a.ndim == 3: return np.stack([blur(a[..., k], r) for k in range(a.shape[2])], -1)
    s = max(int(r / 6), 1); im = Image.fromarray(a.astype(np.float32)); im = im.resize((W // s, H // s), Image.BOX) if s > 1 else im; k = int(max(r / s, .5) * 3) | 1; x = np.arange(-k, k + 1); g = np.exp(-x * x / (2 * (max(r / s, .5)) ** 2)); g /= g.sum(); q = np.asarray(im)
    q = np.pad(q, ((k, k), (0, 0)), 'edge'); q = np.apply_along_axis(lambda v: np.convolve(v, g, 'valid'), 0, q); q = np.pad(q, ((0, 0), (k, k)), 'edge'); q = np.apply_along_axis(lambda v: np.convolve(v, g, 'valid'), 1, q); return np.asarray(Image.fromarray(q.astype(np.float32)).resize((W, H), Image.BICUBIC))
def fbm(w, h, cells, seed, octaves=6):
    g = np.random.default_rng(seed); o = np.zeros((h, w), np.float32); a = 1.0; t = 0
    for k in range(octaves): n = max(int(cells * 2 ** k), 2); o += a * np.asarray(Image.fromarray(g.random((max(int(n * h / w) + 2, 3), n + 2)).astype(np.float32)).resize((w, h), Image.BICUBIC)); t += a; a *= .55
    return o / t
cover = lambda n: np.clip(1 - (lin(n + '_w') - lin(n + '_b')).mean(-1) / .98, 0, 1)          # how much of the ground behind each point hides: the same taken on white and on black
sky = 1 - cover('all'); near = cover('lookout'); near = np.where(near > .97, 1, near); sky = np.where(sky < .03, 0, sky); shut = np.asarray(Image.fromarray((near * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(19)).filter(ImageFilter.MinFilter(19)), np.float32) / 255; near = np.where(yy > 904, shut, near)      # no light through the boards' joints
glass = (np.abs(xx - 1220) < 62) & (yy > 40) & (yy < 780)
lum = day @ np.array((.3, .55, .15)); albedo = day / (1.0 + .5 * lum[..., None]); D = np.where(sky > .5, 5000, far); D = np.where(glass & (sky < .8) & (far > 1500), 590, D)
# ---------------------------------------------------------------- where it burns: x, y at its foot, how large, how far
FIRES = [(702, 668, 1.5, 900), (905, 640, .8, 1500), (1100, 690, 1.05, 640), (1372, 655, 1.35, 820), (1818, 640, 1.2, 1000), (560, 716, .55, 520), (828, 722, .45, 430), (1480, 742, .5, 380), (300, 640, .8, 1300), (1660, 660, .5, 700)]
# ---------------------------------------------------------------- the sky
t = np.clip(yy / 640, 0, 1)[..., None]; air = mix(np.array((.0035, .0060, .0145)), np.array((.0150, .0165, .0270)), t ** 1.6); glow = np.zeros((H, W), np.float32)
for x, y, s, d in FIRES: glow += s * (.55 * np.exp(-(((xx - x) / (330 * s ** .4)) ** 2 + ((yy - y + 40) / (190 * s ** .4)) ** 2)) + .22 * np.exp(-(((xx - x) / 720) ** 2 + ((yy - y + 60) / 330) ** 2)))
cloud = fbm(W, H, 3.2, 5); cloud = step(.40, .74, cloud * (.65 + .35 * fbm(W, H, 9, 6)) + .10); orange = np.array((1.0, .33, .075)); red = np.array((.75, .13, .035))
heaven = air * (1 - .35 * cloud[..., None]) + (orange * .060 * glow[..., None] + red * .045 * glow[..., None] ** 1.5) * (.45 + .85 * cloud[..., None]); stars = np.zeros((H, W), np.float32)
for _ in range(170): a, b = int(rng.uniform(0, W)), int(rng.uniform(0, 420) ** 1.0); stars[b, a] = rng.uniform(.05, .5) ** 1.6 * (1 - cloud[b, a]) * (1 - b / 480)
heaven += blur(stars, .7)[..., None] * 3 * np.array((.8, .9, 1.0))
# ---------------------------------------------------------------- the city: what the night leaves of it, its few lights, the fires on its walls
lights = np.clip(night - .030, 0, None) * (1 - sky)[..., None] * (near < .5)[..., None]; tower = glass & (sky < .8); lights = np.where(tower[..., None], np.clip(lights - .10, 0, None) ** 1.25 * np.array((.95, .74, .42)) * .62 + lights * np.array((.10, .11, .12)), lights * np.array((1.3, 1.0, .7)) * 1.6)
base = albedo * np.array((.030, .042, .066)); burn = np.zeros((H, W), np.float32)
for x, y, s, d in FIRES: r = np.sqrt(((xx - x) / (150 * s * (700 / d) ** .5)) ** 2 + ((yy - y - 6) / (62 * s * (700 / d) ** .5)) ** 2); burn += s * np.exp(-r * 1.5) * np.exp(-np.abs(np.log(np.maximum(D, 1) / d)) * 1.1)
city = base + albedo * orange * (burn * 1.5)[..., None] + lights
# a scatter of lamps still burning, brought by no picture: too few to be a city's
for _ in range(120):
    a, b = int(rng.uniform(0, W - 2)), int(rng.uniform(650, 905))
    if 250 < D[b, a] < 2500 and near[b, a] < .5: city[b:b + 2, a:a + 2] += np.array([(1.0, .62, .25), (.75, .9, 1.0), (1.0, .8, .5)][int(rng.integers(0, 3))]) * rng.uniform(.10, .5)
haze = 1 - np.exp(-np.clip(D - 250, 0, None) / 1900.0); haze = haze * np.clip(1.05 - (640 - yy) / 900, .25, 1); thick = air * 1.0 + np.array((.010, .0125, .0165)) + orange * .036 * glow[..., None]
city = city * (1 - haze[..., None] * .86) + thick * haze[..., None]
pic = heaven * sky[..., None] + city * (1 - sky[..., None])
# ---------------------------------------------------------------- smoke, then flames
wind = .34
for n, (x, y, s, d) in enumerate(FIRES):
    if s < .5: continue
    tall = 560 * s ** .7; up = np.clip((y - yy) / tall, 0, 2.2); mid = x + wind * (y - yy) * (.35 + .65 * up) + 26 * s * np.sin(up * 5.1 + n * 1.7) * up; wide = (13 + 118 * up ** .82) * s ** .75; q = (xx - mid) / wide
    rag = fbm(W, H, 11, 40 + n, 6); q = q + (rag - .5) * 2.3 * (.35 + .65 * up); body = np.exp(-(np.abs(q) ** 2.4)) * (yy < y) * np.clip(1.25 - up, 0, 1) ** .8 * step(0, .03, up); puffs = step(.24, .68, fbm(W, H, 17, 60 + n, 5) * .75 + rag * .35); a = np.clip(body * (.30 + .70 * puffs), 0, 1) * .90
    lit_ = np.exp(-up * 3.0) * (1.0 - .55 * np.clip(q, -1, 1)) ; col = np.array((.0105, .0110, .0135)) * (.7 + .8 * puffs[..., None]) + orange * (.105 * s ** .5 * lit_ * (.45 + .75 * puffs))[..., None]; hidden = ((D < d * .9) & (yy > 300)) | (near > .5); a = a * (1 - blur(hidden.astype(np.float32), 1.0)); pic = pic * (1 - a[..., None]) + col * a[..., None]
flame = np.zeros((H, W, 3), np.float32)
for n, (x, y, s, d) in enumerate(FIRES):       # tongues torn out of noise that is drawn upwards; far off a fire is a lump of light more than a shape
    k = s * (700 / d) ** .4; g = np.random.default_rng(90 + n); wide = 24 * k; X = xx + 2.2 * k * np.sin((y - yy) / (5.5 * k) + n) + 1.2 * k * np.sin((y - yy) / (2.6 * k) + n * 2.3); tongues = np.zeros((H, W), np.float32)
    for j in range(int(8 + 7 * s)):
        c = x + g.normal(0, .42) * wide * 1.5; h = k * g.uniform(7, 24) * np.exp(-((c - x) / (wide * 1.25)) ** 2) + 2; w = k * g.uniform(2.0, 5.2); u = np.clip((y + 1 - yy) / h, 0, 1.3); side = (X - c - (y - yy) * .22) / (w * np.clip(1.0 - u, .02, 1) ** .7); tongues = np.maximum(tongues, np.exp(-side ** 2 * 1.2) * np.clip(1.15 - u, 0, 1) ** .8 * (yy <= y + 2) * g.uniform(.6, 1.0))
    bed = np.exp(-((xx - x) / (wide * 1.1)) ** 2 - ((yy - y) / (3.2 * k)) ** 2) * .8; m = np.clip(tongues + bed, 0, 1.2); u = np.clip((y - yy) / (20 * k), 0, 1); flame += blur(m, .8)[..., None] * mix(np.array((1.0, .52, .15)), np.array((1.0, .22, .03)), u[..., None]) * 1.35
pic += flame * (1 - near[..., None])
# ---------------------------------------------------------------- the lookout and who stands on it: dark against it all, the city's light on their edges
fg = near[..., None]; bat = ((xx > 1222) & (xx < 1296) & (yy > 748) & (yy < 932) & (day[..., 2] > day[..., 0] * 1.6))[..., None]; albedo = np.where(bat, albedo.mean(-1, keepdims=True) * np.array((1.5, .95, .55)), albedo); dusk = np.where(bat, dusk.mean(-1, keepdims=True), dusk); body = albedo * np.array((.020, .027, .040)) + dusk * .045; soft = blur(near, 2.2); up_ = np.clip(soft - np.roll(soft, 3, 0), 0, None); rim = np.clip(near - blur(near, 2.6), 0, 1) * near; shine = np.clip(up_ * 2.2 + rim * .55, 0, 1) * (yy < 905); near_glow = np.interp(np.arange(W), [0, 500, 900, 1300, 1920], [.10, .45, .9, 1.25, .85])[None, :]
body = body + (albedo * .6 + .10) * orange * (.30 * shine * near_glow)[..., None] + albedo * orange * (.020 * near_glow)[..., None]
pic = pic * (1 - fg) + body * fg
# ---------------------------------------------------------------- the lens: bloom, the dark side where the menu stands, the corners, grain
b = np.clip(pic - .16, 0, None); pic = pic + blur(b, 5) * .55 + blur(b, 22) * .50 + blur(b, 90) * .55
for a, b_, r, c in ((1216, 118, 2.6, 1.0), (1216, 46, 1.8, .8), (1640, 372, 2.0, .6)): pic += (np.exp(-((xx - a) ** 2 + (yy - b_) ** 2) / (2 * r * r)) * .9 + np.exp(-np.hypot(xx - a, yy - b_) / 16) * .16)[..., None] * np.array((1.0, .06, .04)) * c      # the towers' red lamps
shade = mix(.17, 1.0, step(420, 1060, xx)) * mix(1.0, .52, step(860, 1080, yy)) * (1 - .30 * np.clip(np.hypot((xx - W * .62) / W, (yy - H * .5) / H) * 1.5 - .45, 0, 1)); pic = pic * shade[..., None]
pic = pic * 1.75; q = pic.mean(-1, keepdims=True); pic = pic * np.clip(1 - .0032 / np.maximum(q, 1e-5), .12, 1); pic = pic * (1 + pic / 9) / (1 + pic); out = np.clip(pic, 0, 1) ** (1 / 2.2); out += rng.normal(0, 1, (H, W, 1)) * .0055 + (rng.random((H, W, 3)) - .5) / 255
Image.fromarray((np.clip(out, 0, 1) * 255 + .5).astype(np.uint8)).save(OUT + 'menu_backdrop.png', optimize=True)
# ---------------------------------------------------------------- the searchlight: narrow and bright at its foot, thinning out along its way
bw, bh = 1400, 340; by, bx = np.mgrid[0:bh, 0:bw].astype(np.float32); u = bx / bw; w = 5 + u * 118; q = np.abs(by - bh / 2) / w; a = np.exp(-(q ** 2.2) * 1.4) * (.62 * np.exp(-u * 2.6) + .16 * (1 - u)) * step(0, .012, u) * step(1.0, .55, u) * np.clip(12 / (w * .55), .25, 1) ** .35; a *= .86 + .28 * np.asarray(Image.fromarray(rng.random((18, 60)).astype(np.float32)).resize((bw, bh), Image.BICUBIC))
beam = np.dstack([np.full_like(a, .80), np.full_like(a, .90), np.ones_like(a), np.clip(a + (rng.random(a.shape) - .5) / 255, 0, 1)]); Image.fromarray((beam * 255 + .5).astype(np.uint8), 'RGBA').save(OUT + 'menu_beam.png', optimize=True)
print('backdrop', os.path.getsize(OUT + 'menu_backdrop.png'), 'beam', os.path.getsize(OUT + 'menu_beam.png'))
