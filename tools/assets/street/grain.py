#!/usr/bin/env python3
"""What things are made of, close up (WP-227): assets/street/grain.png, sixteen squares of 512 dots, one a material. r, g: the lie of the surface
(a normal, .5 flat); b: how much paler or darker than the thing's own colour (.5: the same); a: how much duller or shinier (.5: the same). The grain
runs up the picture. part.gdshader picks the square by the number build_street.py lays on each vertex (kinds.py).
Usage (project root): python3 tools/assets/street/grain.py [folder with Metal009 (ambientCG, CC0) and the oak bark in ez-tree (bark_brown_02 of Poly Haven, CC0)]"""
import os, sys
import cv2, numpy as np
N = 512; HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))


def noise(seed, fx, fy, hard=1.0):
    """Noise that joins at its edges, its waves about N / fx dots across and N / fy up; mean 0, about -1..1."""
    g = np.random.default_rng(seed); k = np.fft.fft2(g.normal(size=(N, N))); u = np.fft.fftfreq(N) * N; X, Y = np.meshgrid(u, u); q = (X / fx) ** 2 + (Y / fy) ** 2; k *= np.exp(-q) * (q > 0)
    n = np.real(np.fft.ifft2(k)); n /= n.std() * 2; return np.sign(n) * np.abs(n) ** hard


def cells(seed, n, jitter=1.0):
    """The distances to the nearest and the next of n x n points that join at the edges, in cells."""
    g = np.random.default_rng(seed); s = N / n; P = np.array([((i + .5 + jitter * g.uniform(-.5, .5)) * s, (j + .5 + jitter * g.uniform(-.5, .5)) * s) for i in range(n) for j in range(n)]); Q = np.concatenate([P + (a * N, b * N) for a in (-1, 0, 1) for b in (-1, 0, 1)])
    from scipy.spatial import cKDTree
    X, Y = np.meshgrid(np.arange(N) + .5, np.arange(N) + .5); d, i = cKDTree(Q).query(np.c_[X.ravel(), Y.ravel()], k=2); return d[:, 0].reshape(N, N) / s, d[:, 1].reshape(N, N) / s, (i[:, 0] % len(P)).reshape(N, N)


def square(high, steep, pale, dull):
    """high: the surface's height (any), steep: how hard it bends the light; pale, dull: about -1..1."""
    dx = (np.roll(high, -1, 1) - np.roll(high, 1, 1)) * .5 * steep; dy = (np.roll(high, -1, 0) - np.roll(high, 1, 0)) * .5 * steep; l = np.sqrt(dx * dx + dy * dy + 1)
    return np.dstack([.5 - .5 * dx / l, .5 + .5 * dy / l, np.clip(.5 + .5 * pale, 0, 1), np.clip(.5 + .5 * dull, 0, 1)])


def scratches(seed, n, long, wide=1, bent=.3, upright=None):
    g = np.random.default_rng(seed); a = np.zeros((N * 3, N * 3), 'f4')
    for _ in range(n):
        x, y = g.uniform(N, 2 * N, 2); t = g.uniform(0, 6.28) if upright is None else np.pi / 2 + g.normal(0, upright); L = long * g.uniform(.3, 1.3); P = []
        for k in range(9): P.append((x + np.cos(t) * L * k / 8, y + np.sin(t) * L * k / 8)); t += g.normal(0, bent / 8)
        b = np.zeros_like(a); cv2.polylines(b, [np.array(P, 'f4').reshape(-1, 1, 2).astype('i4')], False, float(g.uniform(.3, 1)), wide, cv2.LINE_AA); a = np.maximum(a, b)
    return sum(a[i * N:(i + 1) * N, j * N:(j + 1) * N] for i in range(3) for j in range(3)).clip(0, 1)


def photo(path, turn=False):
    i = cv2.imread(path); i = cv2.resize(i, (N, N), interpolation=cv2.INTER_AREA).astype('f4') / 255; i = np.rot90(i).copy() if turn else i; v = i.mean(2); big = cv2.GaussianBlur(np.tile(v, (3, 3)), (0, 0), 60)[N:2 * N, N:2 * N]; v = v - big; return v / (v.std() * 2 + 1e-6)


def main():
    src = sys.argv[1] if len(sys.argv) > 1 else "/home/claude/incoming/grain"; yy, xx = np.mgrid[0:N, 0:N] / N; S = {}
    fine = noise(1, 150, 150); soft = noise(2, 4, 4)
    S[0] = square(fine * .3, .25, soft * .10 + fine * .03, fine * .10 + soft * .12)                                          # nothing in particular
    # 1 wood, .6 m: rings cut lengthwise, pores, a few knots
    warp = noise(3, 3, 1.0) * 1.1 + noise(4, 8, 1.6) * .35; ring = np.sin(2 * np.pi * (xx * 12 + warp)); ring = np.sign(ring) * np.abs(ring) ** .7; pore = (noise(5, 170, 7) > .85) * 1.0; pore = cv2.GaussianBlur(pore, (0, 0), .7); streak = noise(6, 60, 1.6)
    S[1] = square(-pore * 1.2 + ring * .25 + streak * .15, .9, ring * .22 + streak * .20 - pore * .24 + noise(7, 2, 2) * .10, pore * .3 - ring * .12 + streak * .1)
    # 2 split bamboo, .30 m: strips side by side, a joint here and there
    n = 10; k = np.floor(xx * n).astype(int); f = xx * n - k; g = np.random.default_rng(8); tone = g.uniform(-.5, .5, n)[k]; node = np.zeros((N, N))
    for j in range(n):
        for y in g.uniform(0, 1, 1): d = np.abs((yy - y + .5) % 1 - .5) * N; node += (k == j) * np.exp(-(d / 5) ** 2)
    gap = np.exp(-(np.minimum(f, 1 - f) * N / n / 2.2) ** 2); S[2] = square((1 - (2 * f - 1) ** 2) * 6 - gap * 5 + node * 3 + noise(9, 120, 4) * .5, .55, tone * .35 - gap * .85 - node * .3 + noise(10, 90, 3) * .16, gap * .5 + noise(11, 60, 6) * .15)
    # 3 brushed metal, .5 m
    b = photo(os.path.join(src, "metal009", "Metal009_1K-PNG_Color.png"), True); S[3] = square(b * .5, .8, b * .10 + soft * .10, noise(12, 120, 3) * .28 + noise(13, 5, 5) * .22)
    # 4 painted sheet, .8 m: a skin like an orange, scratches, chips, streaks run down
    peel = noise(14, 70, 70); sc = scratches(15, 26, 90); chip = np.clip((noise(16, 30, 30) - 1.42) * 4, 0, 1) * (noise(17, 5, 5) > 0); run = np.clip(noise(18, 40, 2.0), 0, 2) * .5
    S[4] = square(peel * .35 - chip * 2.2 - sc * .8, .7, soft * .16 - run * .22 + sc * .22 - chip * .30, peel * .06 + run * .30 + sc * .3 + chip * .5 + noise(19, 6, 6) * .16)
    # 5 plastic, .5 m: fine grain, scuffs, dust in patches
    sc = scratches(20, 46, 60, 1, .8); S[5] = square(noise(21, 200, 200) * .35 - sc * .5, .5, sc * .24 + noise(22, 5, 5) * .13 + noise(23, 30, 30) * .04, sc * .55 + noise(24, 6, 6) * .28 + noise(25, 160, 160) * .10)
    # 6 cloth, .20 m: a plain weave, slubs, soft folds
    m = 64; u, v = xx * m, yy * m; over = ((np.floor(u) + np.floor(v)) % 2) == 0; h = np.where(over, np.sin(np.pi * (u % 1)) * (.6 + .4 * np.sin(np.pi * (v % 1))), np.sin(np.pi * (v % 1)) * (.6 + .4 * np.sin(np.pi * (u % 1)))); slub = np.where(over, noise(26, m, 6), noise(27, 6, m)); S[6] = square(h * 2.2 + noise(28, 5, 5) * 7, .55, (h - .55) * .42 + slub * .16 + noise(29, 4, 4) * .10, (h - .5) * .2)
    # 7 china and glass: dust and a few streaks, no more
    S[7] = square(noise(30, 9, 9) * .5, .12, noise(31, 3, 3) * .05, np.clip(noise(32, 12, 12), 0, 2) * .22 + np.clip(noise(33, 90, 90), 0, 2) * .06)
    # 8 card and paper, .4 m: fibres, the ribs of the board under them, scuffed
    fib = scratches(34, 260, 26, 1, 1.6); rib = np.sin(2 * np.pi * xx * 52); S[8] = square(rib * .30 + fib * .35 + noise(35, 9, 9) * 1.6, .5, rib * .035 + (fib - .15) * .16 + noise(36, 4, 4) * .16 + noise(37, 120, 120) * .06, fib * .1)
    # 9 stone and concrete, .7 m: pits, mottling
    pit = np.clip((noise(38, 44, 44) - 1.0) * 3, 0, 1); S[9] = square(noise(39, 90, 90) * .8 + noise(40, 22, 22) * 1.4 - pit * 3, .7, noise(41, 5, 5) * .20 + noise(42, 34, 34) * .15 - pit * .4 + noise(43, 150, 150) * .09, pit * .3 + noise(44, 20, 20) * .15)
    # 10 rubber, .25 m
    d1, d2, _ = cells(45, 60); S[10] = square(-d1 * 1.4, .7, (.5 - d1) * .14 + noise(46, 4, 4) * .18, noise(47, 8, 8) * .25)
    # 11 what is baked and fried, .10 m: bubbles, browned here and there
    d1, d2, _ = cells(48, 26); e1, e2, _ = cells(49, 9); S[11] = square(np.sqrt(np.clip(d1, 0, 1)) * -5 - e1 * 9 + noise(50, 100, 100) * 1.0, .45, noise(51, 7, 7) * .32 + (.45 - e1) * .5 - np.clip(.25 - d1, 0, 1) * .5, noise(52, 14, 14) * .4)
    # 12 basket weave, .16 m
    m = 12; u, v = xx * m, yy * m; over = ((np.floor(u) + np.floor(v)) % 2) == 0; pu, pv = np.sin(np.pi * (u % 1)), np.sin(np.pi * (v % 1)); h = np.where(over, pu ** .4 * (.45 + .55 * pv), pv ** .4 * (.45 + .55 * pu)); st = np.where(over, noise(53, 150, 9), noise(54, 9, 150)); S[12] = square(h * 13 + st * .5, .5, (h - .72) * .95 + st * .16, (.6 - h) * .4)
    # 13 leather and vinyl, .14 m: a grain of little fields with creases
    d1, d2, _ = cells(55, 34); edge = np.exp(-((d2 - d1) / .13) ** 2); cr = np.exp(-(noise(56, 7, 7) / .06) ** 2) * (noise(57, 3, 3) > 0); S[13] = square(-edge * 2.4 - cr * 2.4, .55, -edge * .22 - cr * .26 + noise(58, 4, 4) * .12, edge * .35 + cr * .4 + noise(59, 9, 9) * .15)
    # 14 bark, .8 m
    b = photo(os.path.join(src, "oak_color_1k.jpg")); S[14] = square(cv2.GaussianBlur(b, (0, 0), 1.0) * 3.2, .8, b * .42, -b * .1)
    # 15 foil, film and bags, .35 m: crushed into facets
    d1, d2, i1 = cells(60, 7); e1, e2, i2 = cells(61, 15); g = np.random.default_rng(62); t1, t2 = g.normal(0, 1, (49, 2)), g.normal(0, 1, (225, 2)); fx = t1[i1, 0] * .5 + t2[i2, 0] * .35; fy = t1[i1, 1] * .5 + t2[i2, 1] * .35; fx, fy = (cv2.GaussianBlur(np.tile(a, (3, 3)).astype('f4'), (0, 0), 3.0)[N:2 * N, N:2 * N] for a in (fx, fy)); l = np.sqrt(fx ** 2 + fy ** 2 + 1); ridge = np.exp(-((d2 - d1) / .10) ** 2)
    S[15] = np.dstack([.5 + .32 * fx / l, .5 + .32 * fy / l, np.clip(.5 + ridge * .10 + fx * .06, 0, 1), np.clip(.5 + noise(63, 8, 8) * .1, 0, 1)])
    A = np.concatenate([np.concatenate([S[r * 4 + c] for c in range(4)], 1) for r in range(4)]); A = np.clip(A, 0, 1); out = os.path.join(ROOT, "assets", "street", "grain.png"); cv2.imwrite(out, (A[..., [2, 1, 0, 3]] * 255 + .5).astype('u1')); print(out, A.shape, [round(float(S[k][..., 2].mean()), 2) for k in range(16)])
    if os.environ.get("SHOW"):
        L = np.array([-.5, .6, .62]); L /= np.linalg.norm(L); n = np.dstack([A[..., 0] * 2 - 1, A[..., 1] * 2 - 1]); nz = np.sqrt(np.clip(1 - (n ** 2).sum(2), 0, 1)); lit = np.clip(n[..., 0] * L[0] + n[..., 1] * L[1] + nz * L[2], 0, 1) / L[2]; cv2.imwrite(os.environ["SHOW"], np.clip(lit * A[..., 2] * 2 * .45 * 255, 0, 255).astype('u1'))


if __name__ == "__main__": main()
