#!/usr/bin/env python3
"""WP-223 (D-296): smoke, fire, froth, splashes, paper and grit for the sheets of the powers' particles (make_fx.py), worked out as solid things and not
drawn as flat ones: a cloud is a block of density with light let into it, so that every puff has a lit side, a shaded side and folds, and a lamp, a rocket
or the vortex beside it lights it from there. Each function gives four channels, 0..1:
  r, g  which way its surface looks (x to the right, y up; .5 is towards the eye)
  b     how much light gets into that place (.5 plain; more for the wet shine of a drop)
  a     how thick it is
All of it is this package's own work, from numbers (seeds): nothing to credit."""
import math
import numpy as np, cv2
from scipy import ndimage as ni


def grid(n, d):
    a = (np.arange(n) + .5) / n * 2 - 1; z = (np.arange(d) + .5) / d * 2 - 1; return np.meshgrid(z, -a, a, indexing="ij")     # z towards the eye, y up, x right
def noise3(g, n, d, cells):
    q = g.normal(0, 1, (cells + 3,) * 3).astype(np.float32); s = [np.linspace(1, cells + 1, k) for k in (d, n, n)]; o = np.meshgrid(*s, indexing="ij"); return ni.map_coordinates(q, o, order=3, mode="nearest").astype(np.float32)
def fbm(g, n, d, cells, octaves=4, ridge=False):
    t = np.zeros((d, n, n), np.float32); k = 1.0
    for _ in range(octaves):
        q = noise3(g, n, d, cells); t += (1 - np.abs(q) * 1.6 if ridge else q) * k; k *= .52; cells = int(cells * 1.9)
    return t
def pack(nx, ny, b, a): return np.dstack([np.clip(nx * .5 + .5, 0, 1), np.clip(ny * .5 + .5, 0, 1), np.clip(b, 0, 1), np.clip(a, 0, 1)]).astype(np.float32)
def fit(im, c):
    """Down (or up) to a cell of c: colours weighted by thickness, so that what is not there does not bleed in."""
    a = im[..., 3:]; k = cv2.resize(np.dstack([im[..., :3] * (a + 1e-3), a + 1e-3]), (c, c), interpolation=cv2.INTER_AREA if c <= im.shape[0] else cv2.INTER_CUBIC); return np.dstack([np.clip(k[..., :3] / np.maximum(k[..., 3:], 1e-4), 0, 1), np.clip(k[..., 3] - 1e-3, 0, 1)])


def smoke(seed, n=320, balls=13, fine=1.0, thick=17.0, spread=.52, c=512):
    """A puff: some balls of it rolled into one another, their skin broken up finer and finer, thin at the edge."""
    d = n // 2; g = np.random.default_rng(seed); z, y, x = [k.astype(np.float32) for k in grid(n, d)]; z = z * .72; f = np.full((d, n, n), -9.0, np.float32)
    for i in range(balls):
        a, q = g.uniform(0, 6.283), spread * math.sqrt(g.uniform(0, 1)); r = g.uniform(.20, .38) * (1.15 - q * .8); p = (math.cos(a) * q, math.sin(a) * q * .9, g.uniform(-.28, .28)); f = np.maximum(f, 1 - np.sqrt((x - p[0]) ** 2 + (y - p[1]) ** 2 + (z - p[2]) ** 2) / r) if i else 1 - np.sqrt(x ** 2 + y ** 2 + z ** 2) / .42
    f = ni.gaussian_filter(f, 2.2); q = fbm(g, n, d, 4, 5); q -= q.mean(); q /= q.std(); lumps = np.zeros_like(f); k = 1.0; cells = 6
    for _ in range(4): lumps += np.abs(noise3(g, n, d, cells)) * k; k *= .60; cells = int(cells * 1.95)      # round heads, sharp folds between them, each with smaller ones on it
    lumps -= lumps.mean(); lumps /= lumps.std(); f = f + (q * .20 + lumps * .19) * fine; rim = np.clip((.97 - np.sqrt(x ** 2 + y ** 2)) / .18, 0, 1); rho = np.clip(f * 2.0 + .20, 0, 1) ** 1.5 * rim
    step = 1.44 / d; tau = np.cumsum(rho[::-1], 0)[::-1] * step * thick; T = np.exp(-tau); w = T * rho; W = w.sum(0) + 1e-6      # the eye is at +z
    s = ni.gaussian_filter(rho, 2.4); gz, gy, gx = np.gradient(s); nx, ny, nz = [-(k * w).sum(0) / W for k in (gx, -gy, gz)]; nz = np.abs(nz) + .010; m = np.sqrt(nx ** 2 + ny ** 2 + nz ** 2); nx, ny = nx / m, ny / m
    near, far = ni.gaussian_filter(rho, 5), ni.gaussian_filter(rho, 16); let = np.exp(-2.6 * np.clip(near - .28, 0, 1) - 1.5 * far); sky = np.exp(-np.cumsum(ni.gaussian_filter(rho, 2), 1) * (2.0 / n) * 3.2); b = ((let * .62 + sky * .38) * w).sum(0) / W; a = 1 - np.exp(-(rho.sum(0) * step * thick * .42)); lo, hi = np.percentile(b[a > .3], [3, 97])
    return fit(pack(nx * .82, ny * .82, .16 + .72 * (b - lo) / (hi - lo), a), c)


def fire(seed, n=256, c=256, balls=10):
    """A ball of burning gas, one channel: how hot. Folded sheets of flame, white where they lie over one another, dark soot between, tongues at the edge."""
    d = n // 2; g = np.random.default_rng(seed); z, y, x = [k.astype(np.float32) for k in grid(n, d)]; z = z * .7; f = 1 - np.sqrt(x ** 2 + y ** 2 + z ** 2) / .50
    for i in range(balls): a, q = g.uniform(0, 6.283), .50 * math.sqrt(g.uniform(0, 1)); r = g.uniform(.15, .32); f = np.maximum(f, 1 - np.sqrt((x - math.cos(a) * q) ** 2 + (y - math.sin(a) * q) ** 2 + (z - g.uniform(-.25, .25)) ** 2) / r)
    f = ni.gaussian_filter(f, 2); lumps = np.zeros_like(f); k = 1.0; cells = 5
    for _ in range(4): lumps += np.abs(noise3(g, n, d, cells)) * k; k *= .62; cells = int(cells * 1.95)
    lumps = (lumps - lumps.mean()) / lumps.std(); f = f + lumps * .17; r2 = np.sqrt(x ** 2 + y ** 2); rim = np.clip((.95 - r2) / .2, 0, 1); rho = np.clip(f * 2.6 + .1, 0, 1) * rim; T = np.exp(-np.cumsum(rho[::-1], 0)[::-1] * (1.4 / d) * 9); w = T * rho
    hot = np.exp(-np.clip(f, 0, 2) * 2.6) * 1.25 + np.clip(.55 - r2, 0, 1) * .75; h = (hot * w).sum(0) / (w.sum(0) + 1e-6); h = (h - np.percentile(h[w.sum(0) > .5], 2)) / (np.percentile(h[w.sum(0) > .5], 98) - np.percentile(h[w.sum(0) > .5], 2)); a = 1 - np.exp(-rho.sum(0) * (1.4 / d) * 7); return cv2.resize((np.clip(.10 + .90 * np.clip(h, 0, 1) ** 1.25, 0, 1) * a).astype(np.float32), (c, c), interpolation=cv2.INTER_AREA)


def relief(h, a, steep, shine=0.0, soft=0.0, c=512):
    """A thing given by its height over the picture (0..1): lit as such; [shine]: how wet."""
    hs = ni.gaussian_filter(h, soft) if soft else h; gy, gx = np.gradient(hs * steep * h.shape[0] / 2); m = np.sqrt(gx ** 2 + gy ** 2 + 1); nx, ny = -gx / m, gy / m
    b = np.full_like(h, .5); L = np.array([-.42, .62, .66]); r = np.clip(nx * L[0] + ny * L[1] + L[2] / m, 0, 1); b = b + shine * r ** 38 - .20 * (1 - 1 / m) * (shine > 0); return fit(pack(nx, ny, b, a), c)


def _dome(n, balls):
    y, x = np.mgrid[0:n, 0:n]; x = (x + .5) / n * 2 - 1; y = (y + .5) / n * 2 - 1; h = np.zeros((n, n), np.float32)
    for bx, by, r in balls: h = np.maximum(h, np.sqrt(np.clip(r * r - (x - bx) ** 2 - (y - by) ** 2, 0, None)))
    return h
def drop(n=512): h = _dome(n, [(0, 0, .62)]); a = np.clip(h * 9, 0, 1); return relief(h, a, 1.0, .5)


def splash(seed, n=768, c=512):
    """Milk tea thrown against something: a body, tongues drawn out of it, drops that have come away; wet."""
    g = np.random.default_rng(seed); y, x = np.mgrid[0:n, 0:n]; x = (x + .5) / n * 2 - 1; y = (y + .5) / n * 2 - 1; f = np.zeros((n, n), np.float32)
    def ball(px, py, r): q = ((x - px) ** 2 + (y - py) ** 2) / (r * r); return np.clip(1 - q / 4, 0, 1) ** 2        # reaches twice its size, so that near ones flow into one
    lean = g.uniform(0, 6.283)                               # thrown more to one side than to the others
    for _ in range(12): a, q = g.uniform(0, 6.283), g.uniform(0, .26); f = f + ball(math.cos(a) * q, math.sin(a) * q, g.uniform(.09, .19))
    for k in range(9):
        a = 6.283 * k / 9 + g.uniform(-.38, .38); push = .62 + .38 * math.cos(a - lean); far = g.uniform(.34, .60) + .34 * push * g.uniform(.5, 1); bow = g.uniform(-.45, .45); r0 = g.uniform(.022, .070) * (.7 + .5 * push); q = np.linspace(.10, far, 60); w = a + bow * (q / far) ** 2; p = np.zeros((n, n), np.float32); thin = g.uniform(.25, .75); knot = g.uniform(.45, .8)
        for u, v, t in zip(np.cos(w) * q, np.sin(w) * q, q / far): p = np.maximum(p, ball(u, v, r0 * (2.1 - (2.1 - thin) * min(t / .85, 1) ** .7 + .35 * math.exp(-((t - knot) / .07) ** 2))))
        f = f + np.maximum(p, ball(math.cos(a + bow) * far, math.sin(a + bow) * far, r0 * g.uniform(.6, 1.3)) * 1.1) * 1.05
        for _ in range(g.integers(1, 6)): q = min(far * g.uniform(1.02, 1.35), .93); w = a + bow + g.uniform(-.22, .22); f = f + ball(math.cos(w) * q, math.sin(w) * q, g.uniform(.007, .034)) * 1.05
    a = np.clip((f - .50) / .10, 0, 1) * np.clip((.985 - np.maximum(np.abs(x), np.abs(y))) / .05, 0, 1); h = np.sqrt(np.clip((f - .50) / 1.0, 0, 1)) * .09 + np.clip(1 - np.hypot(x, y) / .42, 0, 1) ** 1.2 * .16; return relief(h, a, 1.5, .55, 2.5, c)


def froth(seed, n=768, c=512):
    """Froth: bubbles big and small packed one on another, their skins thin in the middle and bright where they meet."""
    g = np.random.default_rng(seed); y, x = np.mgrid[0:n, 0:n]; x = (x + .5) / n * 2 - 1; y = (y + .5) / n * 2 - 1; put = []
    for r0 in (.17, .12, .085, .06, .042, .03):
        for _ in range(1400):
            r = r0 * g.uniform(.8, 1.15); a, q = g.uniform(0, 6.283), .80 * math.sqrt(g.uniform(0, 1)); q *= .80 + .20 * math.cos(3 * a + 1) * math.sin(2 * a); px, py = math.cos(a) * q, math.sin(a) * q
            if all((px - bx) ** 2 + (py - by) ** 2 > ((r + br) * .86) ** 2 for bx, by, br in put): put.append((px, py, r))
    best = np.full((n, n), 9.0, np.float32); h = np.zeros((n, n), np.float32); rim = np.zeros((n, n), np.float32); near = np.zeros((n, n), np.float32)
    for bx, by, r in put: q = np.sqrt((x - bx) ** 2 + (y - by) ** 2) / r; m = q < best; best = np.where(m, q, best); h = np.where(m & (q < 1), np.sqrt(np.clip(1 - q * q, 0, 1)) * r, h); near = np.maximum(near, np.exp(-np.clip(q - .8, 0, 9) * r * 34))
    inside = best < 1; rim = np.exp(-((best - .93) / .09) ** 2) * inside; body = np.clip(ni.gaussian_filter((near > .35).astype(np.float32), 5) * 1.6 - .3, 0, 1); a = np.maximum(body * .70, np.maximum(rim * .95, inside * .62)) * np.clip((.97 - np.hypot(x, y)) / .08, 0, 1)
    o = relief(h, a, 1.1, .45, .8, n); o[..., 2] = np.clip(o[..., 2] + rim * .22 - (body > .2) * (~inside) * .10, 0, 1); return fit(o, c)


def grit(seed, n=1024, c=512):
    """Chips of the road and what lies on it: broken faces, a few big, many small."""
    g = np.random.default_rng(seed); H = np.zeros((n, n), np.float32); NX, NY, A, B = [np.zeros((n, n), np.float32) for _ in range(4)]; B += .5
    for k in range(120):
        r = .085 * g.uniform(0, 1) ** 3.0 + .009; a, q = g.uniform(0, 6.283), .90 * math.sqrt(g.uniform(0, 1)); px, py = math.cos(a) * q, math.sin(a) * q
        if abs(px) > .84 or abs(py) > .84: continue
        m = g.integers(5, 8); w = np.sort(g.uniform(0, 6.283, m)); p = np.c_[np.cos(w), np.sin(w)] * r * g.uniform(.55, 1.05, (m, 1)); mid = g.uniform(-.35, .35, 2) * r; at = lambda v: ((np.array([px, py]) + v) * .5 + .5) * n * 16
        for i in range(m):
            t = np.array([at(p[i]), at(p[(i + 1) % m]), at(mid)]).astype(np.int32); f = np.zeros((n, n), np.float32); cv2.fillPoly(f, [t], 1.0, cv2.LINE_AA, 4); e = (p[i] + p[(i + 1) % m]) / 2 - mid; e = e / (np.linalg.norm(e) + 1e-6) * g.uniform(.35, .8); k2 = f > .02; NX[k2], NY[k2] = e[0], -e[1]; B[k2] = .5 + g.uniform(-.16, .14); A = np.maximum(A, f)
    return fit(pack(NX, NY, B, A), c)


def paper(seed, n=512, burnt=False, c=512):
    """A scrap of paper: torn along two sides, cut along the others, creased; the red paper of a firework is scorched at its torn edge."""
    g = np.random.default_rng(seed); y, x = np.mgrid[0:n, 0:n]; x = (x + .5) / n * 2 - 1; y = (y + .5) / n * 2 - 1; w = g.uniform(-.14, .14); u, v = x * math.cos(w) + y * math.sin(w), -x * math.sin(w) + y * math.cos(w)
    q = [cv2.resize(g.normal(0, 1, (k, k)).astype(np.float32), (n, n), interpolation=cv2.INTER_CUBIC) for k in (5, 11, 26, 70)]; torn = q[0] * .07 + q[1] * .035 + q[2] * .018 + q[3] * .008; hx, hy = g.uniform(.60, .72), g.uniform(.36, .50); e = np.minimum.reduce([hx - u + torn, u + hx + torn * g.uniform(.6, 1), hy - v + torn * .12, v + hy + torn * .5])
    if g.uniform() < .8: e = np.minimum(e, (hx * .75 + hy * .9 - np.abs(u - .1) - v * 1.2) * .6 + torn)
    a = np.clip(e / .012, 0, 1); h = np.zeros((n, n), np.float32)
    for _ in range(7): t = g.uniform(0, 6.283); s = x * math.cos(t) + y * math.sin(t) - g.uniform(-.5, .5); h += np.abs(s) * g.uniform(-.20, .20)
    h += np.sin(u * 2.4 + g.uniform(0, 6)) * .10 + q[1] * .010; o = relief(h, a, 1.0, 0, 1.2, n); o[..., 2] = np.clip(.52 + .10 * np.clip(q[2], -1, 1) * .4 + np.clip(1 - e / .05, 0, 1) * (-.42 if burnt else .16), 0, 1); return fit(o, c)


def wisp(seed, n=288, c=512):
    """Dust that flies: dense at its head (on the right), drawn out and torn into threads behind."""
    d = n // 3; g = np.random.default_rng(seed); z, y, x = [k.astype(np.float32) for k in grid(n, d)]; z = z * .5; t = np.clip((x + .92) / 1.72, 0, 1); wide = .05 + .30 * t ** .8; q = np.sqrt(y ** 2 + z ** 2) / wide; u = np.clip((x - .42) / .48, 0, 1); head = np.clip(1 - u ** 2 - (q * wide / .42) ** 2 * u, 0, 1) ** .7; i = np.meshgrid(np.linspace(1, 6, d), np.linspace(1, 12, n), np.linspace(1, 6, n), indexing="ij"); v = np.zeros((d, n, n), np.float32); k = 1.0
    for s in (1, 2, 4): r = g.normal(0, 1, (8 * s + 4, 14 * s + 4, 7 * s + 4)).astype(np.float32); v += ni.map_coordinates(r, [p * s for p in i], order=3, mode="nearest") * k; k *= .6
    v = (v - v.mean()) / v.std(); rho = np.clip((1 - q) * 1.5 + v * .50 * (1.25 - .6 * t) - .22 - (1 - head) * 1.2, 0, 1) ** 1.4 * t ** .55; step = 1.0 / d; w = np.exp(-np.cumsum(rho[::-1], 0)[::-1] * step * 14) * rho; W = w.sum(0) + 1e-6; s = ni.gaussian_filter(rho, 1.8); gz, gy, gx = np.gradient(s); nx, ny, nz = [-(k * w).sum(0) / W for k in (gx, -gy, gz)]; nz = np.abs(nz) + .004; m = np.sqrt(nx ** 2 + ny ** 2 + nz ** 2); near = ni.gaussian_filter(rho, 6); b = (np.exp(-2.4 * near) * w).sum(0) / W; a = 1 - np.exp(-rho.sum(0) * step * 7.5); lo, hi = np.percentile(b[a > .3], [3, 97]); edge = np.clip((.98 - np.abs(np.linspace(-1, 1, n)))[None, :] / .06, 0, 1) * np.clip((.98 - np.abs(np.linspace(-1, 1, n)))[:, None] / .06, 0, 1)
    return fit(pack(nx / m, ny / m, .18 + .70 * (b - lo) / (hi - lo), a * edge), c)
