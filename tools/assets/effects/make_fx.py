"""WP-206: python3 tools/assets/effects/make_fx.py: the pictures of what a hit leaves, drawn here (project-owned), to assets/VFX/fx/:
splat_0..3 (blood on the ground), spatter_0..3 (blood on a wall behind, its drips running down the picture), pool (what gathers under a body),
hole_concrete, hole_metal, hole_wood, hole_glass (what a bullet leaves), drop (a speck of anything), wet (roughness for fresh blood); and smoke_a..c, clods, hurt:
pictures of Kenney's particle pack (CC0, assets/open/effects) with their black taken into the alpha, so that thin smoke is not dark smoke."""
import math, os
import cv2, numpy as np
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'assets', 'VFX', 'fx'); os.makedirs(OUT, exist_ok=True); S = 4


def noise(n, cells, g):
    a = np.zeros((n, n), 'f4'); w = 0
    for k, c in enumerate(cells): b = cv2.resize(g.random((c + 3, c + 3)).astype('f4'), (n + 3 * n // c, n + 3 * n // c), interpolation=cv2.INTER_CUBIC)[n // c:n // c + n, n // c:n // c + n]; a += b * .5 ** k; w += .5 ** k
    return a / w


def blob(m, x, y, r, g, rough=.18, stretch=1.0, ang=0.0):
    """An uneven drop: radius [r], drawn out [stretch] times along [ang]."""
    k = max(12, int(r * 1.2)); a = np.linspace(0, 2 * math.pi, k, endpoint=False); w = sum(g.normal(0, rough / (i + 1)) * np.cos(a * (i + 2) + g.uniform(0, 6.28)) for i in range(4)); q = r * np.clip(1 + w, .55, 1.6); u, v = np.cos(a) * q * stretch, np.sin(a) * q
    P = np.stack([x + u * math.cos(ang) - v * math.sin(ang), y + u * math.sin(ang) + v * math.cos(ang)], 1); cv2.fillPoly(m, [np.round(P * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)


def blood(m, g, name, n, fresh=1.0):
    """The mask as blood: thick in the middle, a darker rim where it dries, thin specks lighter."""
    big = m.astype('f4') / 255; a = cv2.resize(big, (n, n), interpolation=cv2.INTER_AREA); d = cv2.distanceTransform((a > .5).astype('u1'), cv2.DIST_L2, 5); deep = np.clip(d / (n * .035), 0, 1); rim = np.exp(-((d - 2.0) / 1.6) ** 2) * (d > 0)
    t = noise(n, (9, 21), g); c = np.array([.0055, .0065, .165]) * (1 - deep[..., None] * .42) * (1 - rim[..., None] * .35) * (.82 + .36 * t[..., None]) * fresh; al = np.clip(a * (.80 + .20 * deep), 0, 1); save(name, c, al)


def save(name, c, a): e = np.where(c <= .0031308, c * 12.92, 1.055 * np.power(np.clip(c, 0, 1), 1 / 2.4) - .055); cv2.imwrite(os.path.join(OUT, name + '.png'), np.dstack([np.clip(e * 255, 0, 255), np.clip(a * 255, 0, 255)]).astype('u1')); print(name, c.shape[0])


def splat(k):
    g = np.random.default_rng(100 + k); n = 256; N = n * S; m = np.zeros((N, N), 'u1'); c = N / 2
    for _ in range(5): blob(m, c + g.normal(0, N * .045), c + g.normal(0, N * .045), N * g.uniform(.07, .125), g, .30)
    for _ in range(46):
        a = g.uniform(0, 6.28); d = N * abs(g.normal(.16, .12)) + N * .05
        if d > N * .46: continue
        r = N * g.uniform(.004, .022) * (1.25 - d / (N * .5)); blob(m, c + math.cos(a) * d, c + math.sin(a) * d, max(r, 3), g, .15, g.uniform(1.0, 2.4), a)
        if g.random() < .30: cv2.line(m, (int(c + math.cos(a) * d * .55), int(c + math.sin(a) * d * .55)), (int(c + math.cos(a) * d), int(c + math.sin(a) * d)), 255, max(2, int(r * .55)), cv2.LINE_AA)
    blood(m, g, 'splat_%d' % k, n)


def spatter(k):
    g = np.random.default_rng(200 + k); n = 256; N = n * S; m = np.zeros((N, N), 'u1'); cx, cy = N * .5, N * .40; lean = g.uniform(-.5, .5)
    for _ in range(4): blob(m, cx + g.normal(0, N * .03), cy + g.normal(0, N * .03), N * g.uniform(.02, .055), g, .35)
    drops = []
    for _ in range(150):
        a = g.uniform(0, 6.28); d = N * abs(g.normal(0, .17)) * (1 + .5 * math.cos(a - lean + 1.57)); x, y = cx + math.cos(a) * d, cy + math.sin(a) * d
        if not (N * .03 < x < N * .97 and N * .03 < y < N * .97): continue
        r = N * g.exponential(.0045) + 3; blob(m, x, y, min(r, N * .022), g, .12, 1 + 2.2 * d / (N * .4), a); drops.append((r, x, y))
    for r, x, y in sorted(drops, reverse=True)[:5] + [(N * .02, cx + g.normal(0, N * .03), cy) for _ in range(2)]:   # what runs down
        L = N * g.uniform(.08, .40); w = max(3, r * .42); X = x
        for i in range(int(L / 6)): X += g.normal(0, .8); cv2.circle(m, (int(X), int(y + i * 6)), int(w * (1 - .35 * i * 6 / L)), 255, -1, cv2.LINE_AA)
        cv2.ellipse(m, (int(X), int(min(y + L, N * .985))), (int(w * 1.15), int(w * 1.9)), 0, 0, 360, 255, -1, cv2.LINE_AA)
    blood(m, g, 'spatter_%d' % k, n, .92)


def pool():
    g = np.random.default_rng(300); n = 256; N = n * 2; yy, xx = np.mgrid[0:N, 0:N].astype('f4') / N - .5; r = np.hypot(xx, yy); e = noise(N, (4, 9, 19), g); m = ((r + (e - .5) * .26) < .34).astype('u1') * 255
    for _ in range(9): a = g.uniform(0, 6.28); blob(m, N / 2 + math.cos(a) * N * .41, N / 2 + math.sin(a) * N * .41, N * g.uniform(.006, .02), g)
    blood(cv2.GaussianBlur(m, (0, 0), 1.2), g, 'pool', n, .78)


def hole(kind):
    g = np.random.default_rng({'concrete': 1, 'metal': 2, 'wood': 3, 'glass': 4}[kind]); n = 128; yy, xx = (np.mgrid[0:n, 0:n].astype('f4') + .5) / n * 2 - 1; e = noise(n, (7, 15, 31), g); r = np.hypot(xx, yy); t = np.arctan2(yy, xx)
    if kind == 'concrete':
        chip = r + (e - .5) * .55; a = np.clip((.66 - chip) * 9, 0, 1) * .92; core = np.clip((.20 - r - (e - .5) * .12) * 14, 0, 1); lum = np.where(chip < .6, .34 + (e - .5) * .30 + np.clip(xx * -.10 - yy * .16, -.1, .16), .2); c = np.dstack([lum * .94, lum * .98, lum]); c = c * (1 - core[..., None]) + .012 * core[..., None]; dust = np.clip((.95 - r) * 1.6, 0, 1) * .22 * e; a = np.maximum(a, dust)
    elif kind == 'metal':
        core = np.clip((.22 - r) * 18, 0, 1); ring = np.exp(-((r - .30) / .07) ** 2); bare = np.clip((.52 - r - (e - .5) * .42) * 14, 0, 1); lum = .20 + .42 * ring * (.6 + .4 * np.cos(t - 2.2)) + (e - .5) * .10; c = np.dstack([lum * 1.02, lum, lum * .97]) * (1 - core[..., None]) + .008 * core[..., None]; a = np.maximum(bare, core)
    elif kind == 'wood':
        s = xx * 1.9 + (e - .5) * .5; q = np.hypot(s, yy * .72); torn = np.clip((.62 - q - (np.abs(np.sin(xx * 31 + e * 5)) * .22)) * 10, 0, 1); core = np.clip((.20 - np.hypot(xx * 1.4, yy)) * 14, 0, 1); lum = .30 + .22 * np.sin(xx * 40 + e * 7) * .5; c = np.dstack([lum * .46, lum * .74, lum]) * (1 - core[..., None]) + .012 * core[..., None]; a = np.maximum(torn, core)
    else:
        m = np.zeros((n * S, n * S), 'u1'); c0 = n * S / 2
        for i in range(17):
            A = i / 17 * 6.283 + g.normal(0, .12); L = n * S * g.uniform(.22, .48); p = np.array([c0, c0]); 
            for j in range(5): q = p + np.array([math.cos(A), math.sin(A)]) * L / 5; cv2.line(m, tuple(int(v) for v in p), tuple(int(v) for v in q), 235 - 30 * j, 3 if j < 2 else 2, cv2.LINE_AA); p = q; A += g.normal(0, .16)
        for R in (.10, .19, .30): pts = np.array([[c0 + math.cos(a) * n * S * R * g.uniform(.86, 1.12), c0 + math.sin(a) * n * S * R * g.uniform(.86, 1.12)] for a in np.linspace(0, 6.283, 18)[:-1]]); cv2.polylines(m, [pts.astype(int)], True, 170, 2, cv2.LINE_AA)
        a = cv2.resize(m, (n, n), interpolation=cv2.INTER_AREA).astype('f4') / 255; core = np.clip((.10 - r) * 20, 0, 1); white = np.clip((.26 - r) * 5, 0, 1) * .55 * (.5 + e); a = np.maximum(np.maximum(a * .85, white), core); c = np.full((n, n, 3), .72, 'f4') * (1 - core[..., None]) + .01
    save('hole_' + kind, c.astype('f4'), a * np.clip((1 - r) * 8, 0, 1))


def drop(): n = 32; yy, xx = (np.mgrid[0:n, 0:n].astype('f4') + .5) / n * 2 - 1; r = np.hypot(xx, yy); lum = .62 + .38 * np.clip(-yy * .7 - xx * .3, -1, 1); save('drop', np.dstack([lum] * 3).astype('f4'), np.clip((.92 - r) * 5, 0, 1))


def clear(src, name):
    a = cv2.imread(os.path.join(OUT, '..', '..', 'open', 'effects', src + '.png'), -1).astype('f4') / 255; lum = a[..., :3].max(2) * a[..., 3]; top = np.percentile(lum[lum > .02], 98); al = np.clip(lum / top, 0, 1); soft = cv2.GaussianBlur(al, (0, 0), 14); shade = np.clip(.80 + .55 * (al - soft), .55, 1.0); yy = np.linspace(1.04, .86, al.shape[0])[:, None]
    save(name, np.dstack([shade * yy] * 3).astype('f4') ** 1.6, al ** .85)


for k in range(4): splat(k); spatter(k)
clear('smoke_04', 'smoke_a'); clear('smoke_05', 'smoke_b'); clear('smoke_02', 'smoke_c'); clear('dirt_02', 'clods')
def hurt():   # 1up Indie's overlay (CC0), darker, thick at the edge, clear in the middle
    a = cv2.resize(cv2.imread(os.path.join(OUT, '..', '..', 'open', 'effects', 'blood_overlay.png'), -1).astype('f4') / 255, (960, 540), interpolation=cv2.INTER_AREA); yy, xx = np.mgrid[0:540, 0:960].astype('f4'); e = np.maximum(np.abs(xx / 479.5 - 1) ** 1.6, np.abs(yy / 269.5 - 1) ** 1.6); al = a[..., 3] * np.clip((e - .42) / .5, 0, 1) ** .8; t = noise(960, (12, 40), np.random.default_rng(9))[:540]
    save('hurt', (np.array([.006, .006, .17]) * (1.25 - .7 * np.clip((e - .6) / .4, 0, 1))[..., None] * (.7 + .6 * t[..., None])).astype('f4'), al * .95)


hurt(); pool(); [hole(k) for k in ('concrete', 'metal', 'wood', 'glass')]; drop(); cv2.imwrite(os.path.join(OUT, 'wet.png'), np.full((4, 4, 3), (0, 46, 255), 'u1'))   # blue 0 metal, green .18 rough, red 1 open
