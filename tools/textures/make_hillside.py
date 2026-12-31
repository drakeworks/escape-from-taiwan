#!/usr/bin/env python3
"""WP-191 (D-259), WP-221: the woods on the hills at a region's edge, seen from the streets and roofs: tileable, 64 m a side, 2048 px. Crown beside crown of a subtropical
wood (camphor, fig, tree ferns, bamboo), each built of leaf clumps on a dome, shaded by how deep it lies between its neighbours; its relief as a normal picture. (Until WP-221 the
houses were painted in here too and lay flat on the slopes: they are built now, StreetKit.hill_houses.) Writes Hillside_Color.jpg and Hillside_Normal.jpg. Seeded.
Usage: python3 tools/textures/make_hillside.py <out_dir>   (numpy, OpenCV; project-owned)"""
import os, sys
import numpy as np, cv2
OUT = sys.argv[1] if len(sys.argv) > 1 else 'assets/Textures/Hillside'; N = 2048; M = 64.0; S = N / M; r = np.random.default_rng(191)
H = np.full((N, N), -3.0, np.float32); C = np.zeros((N, N, 3), np.float32); C[:] = (.055, .058, .030)
def noise(f, seed):
    a = np.random.default_rng(seed).normal(size=(N, N)).astype(np.float32); a = cv2.GaussianBlur(np.pad(a, 128, mode='wrap'), (0, 0), f)[128:-128, 128:-128]; return (a - a.mean()) / a.std()
wide = noise(110, 1); leaf = noise(1.6, 2) * .6 + noise(3.6, 3) * .5; fine = noise(.9, 4)
KINDS = [((.105, .165, .050), 1.0, 3.4, .62), ((.130, .185, .055), 1.0, 2.9, .55), ((.080, .135, .048), 1.1, 3.9, .7), ((.140, .178, .056), .8, 2.3, .5), ((.128, .190, .062), .6, 1.9, .42), ((.092, .148, .053), 1.0, 3.1, .6)]   # colour, height, radius (m), how lumpy
pts = []
for _ in range(9000):   # closer where it is thick, never two trunks in one place
    p = r.uniform(0, M, 2); k = KINDS[r.choice(len(KINDS), p=[.26, .22, .20, .10, .12, .10])]; R = k[2] * r.uniform(.72, 1.25)
    if all(np.hypot(*((np.abs(p - q[0]) + M / 2) % M - M / 2)) > .62 * (R + q[1]) * .82 for q in pts): pts.append((p, R, k))
print(len(pts), 'crowns')
def put(cx, cy, R, base, high, col, lumpy=False):
    x0, y0, n = int(np.floor((cx - R) * S)), int(np.floor((cy - R) * S)), int(np.ceil(2 * R * S)) + 2; ix, iy = np.arange(x0, x0 + n), np.arange(y0, y0 + n); X, Y = np.meshgrid((ix + .5) / S - cx, (iy + .5) / S - cy); a = np.arctan2(Y, X); d = np.hypot(X, Y) / R
    if lumpy: d = d / (1 + .10 * np.sin(a * 3 + cx) + .07 * np.sin(a * 7 + cy * 2))
    g = np.ix_(iy % N, ix % N); h = base + high * np.sqrt(np.clip(1 - d * d, 0, 1)); m = (d < 1) & (h + leaf[g] * .10 > H[g]); hh, cc = H[g], C[g]; hh[m] = (h + leaf[g] * .10)[m]; cc[m] = col * np.clip(1 + .20 * leaf[g] + .10 * fine[g], .4, 1.7)[m][:, None]; H[g], C[g] = hh, cc
for p, R, k in sorted(pts, key=lambda q: r.uniform()):
    base = 1.2 * wide[int(p[1] * S) % N, int(p[0] * S) % N] * .5 + r.uniform(-.6, .9); col = np.array(k[0], np.float32) * r.uniform(.70, 1.25) * (1 + r.uniform(-.045, .045, 3)); put(*p, R, base, k[1] * R * .75, col * .72, True)
    for _ in range(int(26 + R * 16)):   # its clumps, the more to the light the brighter
        a, q = r.uniform(0, 2 * np.pi), R * np.sqrt(r.uniform(0, 1)) * .96; s = R * r.uniform(.13, .30); z = np.sqrt(max(0, 1 - (q / R) ** 2)); put(p[0] + np.cos(a) * q, p[1] + np.sin(a) * q, s, base + k[1] * R * .75 * z - s * .35, s * (.9 + k[3] * .5), col * (.72 + .42 * z * r.uniform(.6, 1.1)))
    if r.uniform() < .07: put(p[0] + r.uniform(-.5, .5), p[1], R * .5, base + R * .7, .5, np.array((.20, .20, .065)) * r.uniform(.7, 1.1))   # a crown in new leaf
wrap = lambda a, f: cv2.GaussianBlur(np.pad(a, [(160, 160), (160, 160)], mode='wrap'), (0, 0), f)[160:-160, 160:-160]
ao = np.clip(1 + (H - wrap(H, 5)) * .80, .35, 1.4) * np.clip(1 + (H - wrap(H, 14)) * .55, .28, 1.4) * np.clip(1 + (H - wrap(H, 48)) * .36, .35, 1.3)
gy, gx = (np.roll(H, -1, 0) - np.roll(H, 1, 0)) * S / 2, (np.roll(H, -1, 1) - np.roll(H, 1, 1)) * S / 2; gx, gy = np.clip(gx, -2.2, 2.2), np.clip(gy, -2.2, 2.2)
col = C * ao[:, :, None] * (1 + .10 * wide)[:, :, None]; col = np.clip(col * .70, 0, 1); srgb = np.where(col < .0031308, col * 12.92, 1.055 * col ** (1 / 2.4) - .055)
n = np.dstack([-gx * .42, gy * .42, np.ones_like(H)]); n /= np.linalg.norm(n, axis=2, keepdims=True); os.makedirs(OUT, exist_ok=True)
cv2.imwrite(OUT + '/Hillside_Color.jpg', (srgb[:, :, ::-1] * 255 + .5).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 90]); cv2.imwrite(OUT + '/Hillside_Normal.jpg', ((n[:, :, ::-1] * .5 + .5) * 255 + .5).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 90])
