#!/usr/bin/env python3
"""The tiles Taiwanese walls wear (WP-208): two pictures a pattern, 1024 x 1024, that repeat. <name>_tile.png: red, how light the
tile is; green, tile (white) or joint (black); blue, how rough. <name>_relief.png: the normals (OpenGL).
Usage (project root): python3 tools/textures/make_walls.py"""
import os
import numpy as np, cv2
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "assets", "street", "walls"); N = 1024
# name: tiles across, up, joint width as a part of a tile (across, up), laid in bond, how much tiles differ
KINDS = {"long": (4, 14, .030, .115, False, .10), "square": (20, 20, .10, .10, False, .08), "brick": (8, 14, .06, .11, True, .16), "mosaic": (40, 40, .11, .11, False, .13), "upright": (14, 4, .115, .030, False, .10)}


def noise(g, k): a = g.random((k, k)).astype('f4'); a = np.pad(a, 2, mode='wrap'); s = N / k; b = cv2.resize(a, None, fx=s, fy=s, interpolation=cv2.INTER_CUBIC); o = int(2 * s); return b[o:o + N, o:o + N]


def make(name, nx, ny, jx, jy, bond, vary):
    g = np.random.default_rng(len(name) * 31 + nx); y, x = np.mgrid[0:N, 0:N].astype('f4') / N; v = y * ny; r = np.floor(v).astype(int) % ny; u = x * nx + (.5 * (r % 2) if bond else 0); c = np.floor(u).astype(int) % nx
    off = g.normal(0, .02, (ny, nx)); fu, fv = u - np.floor(u) + off[r, c] * jx * 6, v - np.floor(v) + g.normal(0, .02, (ny, nx))[r, c] * jy * 4
    ex = np.minimum(fu, 1 - fu) / jx; ey = np.minimum(fv, 1 - fv) / jy; e = np.minimum(ex, ey) * 2; tile = np.clip((e - .75) * 2.2, 0, 1); dome = np.clip((e - .75) / 1.6, 0, 1)
    light = .72 + g.normal(0, vary, (ny, nx))[r, c] + (noise(g, 12) - .5) * .10 + (noise(g, 160) - .5) * .06; gone = (g.random((ny, nx)) < .0035)[r, c]; tile = np.where(gone, .0, tile)
    h = np.where(gone, .25 + noise(g, 90) * .2, dome) * 5 + noise(g, 200) * .25 + g.normal(0, .25, (ny, nx))[r, c] * tile
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)); dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)); n = np.dstack([-dx, dy, np.full_like(h, 2.4)]); n /= np.linalg.norm(n, axis=2, keepdims=True)
    rough = np.where(tile > .5, .38 + (noise(g, 60) - .5) * .25 + g.normal(0, .05, (ny, nx))[r, c], .92); b8 = lambda a: (np.clip(a, 0, 1) * 255).astype('u1')
    cv2.imwrite(os.path.join(OUT, name + "_tile.png"), np.dstack([b8(rough), b8(tile), b8(light)])); cv2.imwrite(os.path.join(OUT, name + "_relief.png"), b8(n * .5 + .5)[..., ::-1]); print(name)


def tin():
    """Corrugated steel sheet: ten ribs and two rows of sheets to a picture, screwed on every other rib; joint = the rust at laps and screws."""
    g = np.random.default_rng(77); y, x = np.mgrid[0:N, 0:N].astype('f4') / N; u = (x * 10) % 1; h = np.clip((.5 - np.abs(u - .5) - .16) / .10, 0, 1) * 9; lap = (y * 2) % 1
    n1 = noise(g, 40); edge = (lap < .012 + n1 * .03) | (lap > .994); sy = (y * 8) % 1; screw = (np.hypot((u - .5) / 10, (sy - .5) / 8) < .0042) & ((np.floor(x * 10) % 2) == 0); run = (np.abs(u - .5) < .035 + .03 * n1) & (sy > .5) & (sy < .5 + .35 * noise(g, 24)) & ((np.floor(x * 10) % 2) == 0)
    rust = np.clip(edge * .9 + screw * 1. + run * .55 * noise(g, 120), 0, 1); light = .72 + (noise(g, 7) - .5) * .16 + (noise(g, 200) - .5) * .05; b8 = lambda a: (np.clip(a, 0, 1) * 255).astype('u1')
    h = h + screw * 3 + (lap < .02) * 1.5; dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)); dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)); n = np.dstack([-dx, dy, np.full_like(h, 1.5)]); n /= np.linalg.norm(n, axis=2, keepdims=True)
    cv2.imwrite(os.path.join(OUT, "tin_tile.png"), np.dstack([b8(.52 + rust * .4), b8(1 - rust), b8(light)])); cv2.imwrite(os.path.join(OUT, "tin_relief.png"), b8(n * .5 + .5)[..., ::-1]); print("tin")


def out_(name, h, light, tile, rough, flat=2.4):
    b8 = lambda a: (np.clip(a, 0, 1) * 255).astype('u1'); dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)); dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)); n = np.dstack([-dx, dy, np.full_like(h, flat)]); n /= np.linalg.norm(n, axis=2, keepdims=True)
    cv2.imwrite(os.path.join(OUT, name + "_tile.png"), np.dstack([b8(rough), b8(tile), b8(light)])); cv2.imwrite(os.path.join(OUT, name + "_relief.png"), b8(n * .5 + .5)[..., ::-1]); print(name)


def rooftile():
    """A tiled roof looked at from above, down the picture is down the slope: eight rows of half-round tiles over flat ones, six courses."""
    g = np.random.default_rng(41); y, x = np.mgrid[0:N, 0:N].astype('f4') / N; u = (x * 8) % 1; c = np.floor(x * 8).astype(int) % 8; v = (y * 6) % 1; r = np.floor(y * 6).astype(int) % 6; d = np.abs(u - .5) * 2
    top = np.sqrt(np.clip(1 - (d / .56) ** 2, 0, 1)); cover = d < .56; lip = np.where(v > .93, 1., v * .35); tone = g.normal(0, .12, (6, 8, 2)); light = .70 + np.where(cover, tone[r, c, 0], tone[r, c, 1]) + (noise(g, 14) - .5) * .16 + (noise(g, 150) - .5) * .08
    light = np.where(cover, light * (.72 + .36 * top), light * .60 * (1 - .4 * (d < .66))) * np.where(v > .965, .45, 1); h = np.where(cover, top * 34 + lip * 5, lip * 6 + 2 * d) + noise(g, 120) * .5
    out_("rooftile", h, light, np.where(v > .975, .25, 1.), .62 + (noise(g, 50) - .5) * .3, 3.0)


def plank():
    """Boards of a deck or a pier, laid along x: ten to a picture, two lengths, nails, grain, split and grey."""
    g = np.random.default_rng(43); y, x = np.mgrid[0:N, 0:N].astype('f4') / N; v = (y * 10) % 1; r = np.floor(y * 10).astype(int) % 10; off = g.random(10); u = (x + off[r]) % 1 * 2; q = np.floor(u).astype(int) % 2; fu = u % 1
    grain = cv2.resize(g.random((512, 24)).astype('f4'), (N, N), interpolation=cv2.INTER_CUBIC); grain = cv2.GaussianBlur(grain, (0, 0), 1.0); knots = np.clip(noise(g, 22) - .78, 0, 1) * 3; gap = np.minimum(np.minimum(v, 1 - v) / .05, np.minimum(fu, 1 - fu) / .006); tile = np.clip(gap - .4, 0, 1)
    nail = (np.hypot((np.minimum(fu, 1 - fu) - .035) / 2, (np.abs(v - .5) - .28) / 10) < .0035); light = .66 + g.normal(0, .11, (10, 2))[r, q] + (grain - .5) * .42 - knots * .5 + (noise(g, 9) - .5) * .16; light = np.where(nail, .16, light)
    out_("plank", np.clip(gap, 0, 1.6) * 3 + grain * 2.6 - nail * 2, light, tile, .80 + (grain - .5) * .2, 2.4)


os.makedirs(OUT, exist_ok=True); [make(k, *v) for k, v in KINDS.items()]; tin(); rooftile(); plank()
# Rain and soot on a wall: red, streaks that start at the top; green, blotches; blue, fine dirt. 8 m x 8 m, repeats.
g = np.random.default_rng(5); y = np.linspace(0, 1, N, dtype='f4')[:, None]
def col(k, seed): a = np.random.default_rng(seed).random(k).astype('f4'); a = np.r_[a[-2:], a, a[:2]]; b = cv2.resize(a[None], None, fx=N / k, fy=1, interpolation=cv2.INTER_CUBIC)[0]; o = int(2 * N / k); return b[o:o + N][None]
st = np.clip(col(90, 1) * .8 + col(300, 2) * .6 - .62, 0, 1) * 1.8; ln = noise(g, 26); st = st * np.clip(.35 + ln * 1.1, 0, 1); blot = noise(g, 5) * .5 + noise(g, 14) * .3 + noise(g, 40) * .2; fine = noise(g, 90) * .6 + noise(g, 256) * .4; q = lambda a: (np.clip(a, 0, 1) * 255).astype('u1')
cv2.imwrite(os.path.join(OUT, "grime.png"), np.dstack([q(fine), q(blot), q(st)]))
