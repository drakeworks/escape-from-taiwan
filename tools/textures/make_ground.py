#!/usr/bin/env python3
"""Ground that is not paved, and water (WP-208): assets/street/walls/ grass.png, sand.png (colour) and grass_relief.png, sand_relief.png,
water_relief.png (normals, OpenGL), 1024 x 1024, all repeat.
Usage (project root): python3 tools/textures/make_ground.py"""
import math, os
import numpy as np, cv2
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "assets", "street", "walls"); N = 1024
b8 = lambda a: (np.clip(a, 0, 1) * 255).astype('u1')


def noise(g, k): a = g.random((k, k)).astype('f4'); a = np.pad(a, 2, mode='wrap'); s = N / k; b = cv2.resize(a, None, fx=s, fy=s, interpolation=cv2.INTER_CUBIC); o = int(2 * s); return b[o:o + N, o:o + N]
def relief(name, h, flat): dx = np.roll(h, -1, 1) - np.roll(h, 1, 1); dy = np.roll(h, -1, 0) - np.roll(h, 1, 0); n = np.dstack([-dx, dy, np.full_like(h, flat)]); n /= np.linalg.norm(n, axis=2, keepdims=True); cv2.imwrite(os.path.join(OUT, name + "_relief.png"), b8(n * .5 + .5)[..., ::-1])


def grass():
    """A mown lawn from above, 1.8 m: thirty thousand blades one over another, clover, dead ones, bare earth between."""
    g = np.random.default_rng(3); img = np.empty((N, N, 3), 'u1'); img[:] = (22, 34, 40); hgt = np.zeros((N, N), 'u1'); S = 4; n = 30000; P = g.uniform(0, N, (n, 2)); A = g.uniform(0, 6.283, n); L = g.uniform(14, 40, n); v = np.linspace(.35, 1.0, n) * g.uniform(.8, 1.15, n); kind = g.random(n); W = g.integers(1, 4, n)
    for k in range(n):
        base = (38, 118, 84) if kind[k] < .55 else ((30, 98, 60) if kind[k] < .86 else ((78, 146, 150) if kind[k] < .95 else (62, 112, 128))); col = tuple(int(min(c * v[k] * 1.12, 255)) for c in base); d = np.array((math.cos(A[k]), math.sin(A[k]))) * L[k]; b = d * .5 + np.array((-d[1], d[0])) * g.uniform(-.2, .2)
        for ox in (0, N) if P[k][0] < 40 else ((0, -N) if P[k][0] > N - 40 else (0,)):
            for oy in (0, N) if P[k][1] < 40 else ((0, -N) if P[k][1] > N - 40 else (0,)):
                p = P[k] + (ox, oy); pts = np.array([[p, p + b, p + d]]) * (1 << S); cv2.polylines(img, pts.round().astype('i4'), False, col, int(W[k]), cv2.LINE_AA, S); cv2.polylines(hgt, pts.round().astype('i4'), False, int(60 + 190 * k / n), int(W[k]), cv2.LINE_AA, S)
    f = img.astype('f4') / 255 * (.80 + .4 * noise(g, 6))[..., None]; cv2.imwrite(os.path.join(OUT, "grass.png"), b8(f)); relief("grass", cv2.GaussianBlur(hgt.astype('f4') / 40, (0, 0), .8), 3.2); print("grass")


def sand():
    """Dry sand with the wind's ripples, 3 m, shells and grit in it."""
    g = np.random.default_rng(9); y, x = np.mgrid[0:N, 0:N].astype('f4') / N * 2 * math.pi; w = noise(g, 5) * 2.2 + noise(g, 9) * 1.2; rip = np.sin(x * 14 + 3 * np.sin(y + w) + w * 2.4); rip = np.where(rip > 0, rip ** 1.4 if False else np.abs(rip) ** 1.3, -np.abs(rip) ** .8); rip *= np.clip(noise(g, 4) * 1.6 - .25, 0, 1)
    grit = g.normal(0, 1, (N, N)).astype('f4'); v = .84 + rip * .045 + grit * .030 + (noise(g, 7) - .5) * .12 + (noise(g, 40) - .5) * .07; dark = (g.random((N, N)) < .004); dark = cv2.dilate(dark.astype('u1'), np.ones((2, 2), 'u1')); col = np.dstack([v * .52, v * .66, v * .76]) * (1 - .55 * dark[..., None]); shell = cv2.dilate((g.random((N, N)) < .00006).astype('u1'), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (7, 5)))
    col = np.where(shell[..., None] > 0, (.74, .80, .84), col); cv2.imwrite(os.path.join(OUT, "sand.png"), b8(col)); relief("sand", rip * 5 + cv2.GaussianBlur(grit, (0, 0), .9) * .9 + shell * 2.0 + noise(g, 12) * 6, 4.0); print("sand")


def water():
    """Small waves: sixty sine waves whose lengths fit the picture, steeper crests."""
    g = np.random.default_rng(21); y, x = np.mgrid[0:N, 0:N].astype('f4') / N * 2 * math.pi; h = np.zeros((N, N), 'f4')
    for k in range(60):
        a = g.normal(.5, .75); f = g.uniform(3, 26); fx, fy = round(f * math.cos(a)), round(f * math.sin(a)); f = math.hypot(fx, fy)
        if f < 2: continue
        s = np.sin(x * fx + y * fy + g.uniform(0, 6.28)); h += (1 - np.abs(s)) ** 1.5 * 60 / f ** 1.35 if k % 3 == 0 else s * 34 / f ** 1.35
    relief("water", h, 5.0); print("water")


if __name__ == "__main__": grass(); sand(); water()
