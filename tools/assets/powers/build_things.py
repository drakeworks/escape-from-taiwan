#!/usr/bin/env python3
"""WP-218 (D-291): what the powers use: Grandpa's slipper and Uncle Kao's stool, each one field with its surface painted on it (sdf_lib.py). Original, project-owned.
  python3 tools/assets/powers/build_things.py [slipper] [stool]     -> assets/powers/<name>.glb and its pictures
The slipper: the blue-and-white rubber slipper with the H across the foot, a little too big; its toes towards -Z, the top of the sole at y 0.
The stool: red plastic, round, a hole in the seat, four legs cut out of one skirt; its feet at y 0, the seat at .45."""
import math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sdf_lib import *

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
OUT = os.environ.get("POWERS_OUT", os.path.join(ROOT, "assets/powers"))
lin = lambda c: np.asarray(c, float) ** 2.2


def mix(c, t, a): return c + (lin(t) - c) * np.clip(a, 0, 1)[:, None]
def bump(x, w): return np.exp(-(x / w) ** 2)
def words(text, font, size, w, h, y=None, bold=True, turn=0.0):
    """Lettering as a picture, 0..1 (h x w)."""
    import cairocffi as cairo
    s = cairo.ImageSurface(cairo.FORMAT_A8, w, h); c = cairo.Context(s); c.translate(w / 2, h / 2); c.rotate(math.radians(turn)); c.select_font_face(font, cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD if bold else cairo.FONT_WEIGHT_NORMAL); c.set_font_size(size)
    e = c.text_extents(text); c.move_to(-e[0] - e[2] / 2, -e[1] - e[3] / 2); c.show_text(text); s.flush(); return np.frombuffer(s.get_data(), "u1").reshape(h, s.get_stride())[:, :w] / 255.0
def sample(im, u, v):
    """A picture at 0..1 places (nothing outside)."""
    from scipy.ndimage import map_coordinates
    h, w = im.shape; return map_coordinates(im, [v * h - .5, u * w - .5], order=1, mode="constant")


# ---------------------------------------------------------------- the slipper
S = 1.14                                  # a little bigger than any foot
SOLE = np.array([(-.012, -.140), (-.034, -.131), (-.047, -.108), (-.0505, -.080), (-.0490, -.045), (-.0435, -.005), (-.0385, .040), (-.0375, .080), (-.0370, .108), (-.0290, .130), (-.0120, .141), (.0080, .1415), (.0260, .132), (.0360, .110), (.0385, .080), (.0405, .040), (.0450, -.005), (.0510, -.045), (.0535, -.080), (.0490, -.108), (.0360, -.129), (.0140, -.140)]) * S
def smooth_ring(p, n=6):
    q = [];
    for i in range(len(p)):
        a, b, c, d = p[i - 1], p[i], p[(i + 1) % len(p)], p[(i + 2) % len(p)]
        for k in range(n): t = k / n; q.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.array(q)
SOLE = smooth_ring(SOLE)
THICK = .0265                             # white .0115 over blue .015
def lift(z): return .0125 * np.clip((-z - .060) / .10, 0, 1) ** 2 + .0045 * np.clip((z - .060) / .10, 0, 1) ** 2
def half_width(z):
    zs = np.linspace(-.13, .13, 40) * S; w = [np.abs(np.interp(k, *zip(*sorted((q[1], q[0]) for q in SOLE if q[0] > 0)))) + np.abs(np.interp(k, *zip(*sorted((q[1], q[0]) for q in SOLE if q[0] < 0)))) for k in zs]; return np.interp(z, zs, np.array(w) / 2), 0.0
_HW = None
def arch(P):
    """The strap's own sheet: (distance off it, along it across the foot from the top, z)."""
    global _HW
    x, y, z = P[..., 0], P[..., 1], P[..., 2]
    if _HW is None: zs = np.linspace(-.15, .15, 80); _HW = (zs, half_width(zs)[0])
    a = np.interp(z, *_HW) - .0030; h = (.0490 + .15 * np.clip(z / S + .075, 0, .12)) * S; yy = y - lift(z) + .012; e = np.sqrt((x / a) ** 2 + (np.maximum(yy, 0) / (h + .012)) ** 2 + 1e-9); g = np.sqrt((x / a ** 2) ** 2 + (np.maximum(yy, 0) / (h + .012) ** 2) ** 2) / e + 1e-6
    ang = np.arctan2(x / a, np.maximum(yy, 1e-6) / (h + .012)); return (e - 1) / g, ang * (a + h) * .56, z
def hshape(s, z):
    """The H across the foot, flat: two bands and the plate that joins them."""
    z = z / S; k = np.abs(s) / S; lean = .0085 * np.clip(k / .075, 0, 1.3) ** 2
    a = np.abs(z + .0610 - lean * .4) - .0155; b = np.abs(z + .0030 + lean * .55) - .0175; c = rbox2(k, z + .032, .0215, .034, .010); w = smin(np.minimum(a, b) if False else smin(a, b, .001), c, .016); return w * S
def slipper(P):
    x, y, z = P[..., 0], P[..., 1], P[..., 2]; d2 = outline(np.stack([x, z], -1), SOLE); yy = y - lift(z) + THICK / 2; sole = slab(d2 + .0012 * np.clip(-yy / THICK * 2, 0, 1), yy, THICK / 2, .0042)
    bed = slab(d2 + .0052, y - lift(z), .0024, .0015); sole = -smin(-sole, bed, .0012)          # the bed lies a little lower than its rim
    sole = -smin(-sole, np.sqrt(d2 ** 2 + (yy - .0020) ** 2) - .0011, .0008)     # the line between the white and the blue
    off, s, zz = arch(P); w = hshape(s, zz); t = .0021 + .0009 * bump(w + .0030, .0016); band = np.maximum(np.abs(off) - t, w); r = .0011; q = np.maximum(np.abs(off) - t + r, 0) ** 2 + np.maximum(w + r, 0) ** 2; band = np.minimum(np.maximum(np.abs(off) - t + r, w + r), 0) + np.sqrt(q) - r
    band = np.maximum(band, -(y - lift(z) + THICK * .80)); return smin(sole, band, .0028)
def slipper_paint():
    logo = words("台灣", "SignSerifTC", 60, 160, 90); foot = {}
    def parts(P, N):
        x, y, z = P[:, 0], P[:, 1], P[:, 2]; yy = y - lift(z); off, s, zz = arch(P); w = hshape(s, zz); strap = (np.abs(off) < .0050) & (w < .0016) & (yy > -.0010); d2 = outline(np.stack([x, z], -1), SOLE); return x, y, z, yy, s, w, strap, d2
    def height(P, N):
        x, y, z, yy, s, w, strap, d2 = parts(P, N); h = noise3(P, .0016, 3) * 2.0e-5
        bed = ~strap & (N[:, 1] > .5) & (yy > -.006); c = .0052; u, v = (x + z) / c, (x - z) / c; dots = np.clip(1 - np.hypot((u % 1) - .5, (v % 1) - .5) / .33, 0, 1) ** .6; h += bed * (d2 < -.0095) * dots * 4.5e-4            # the bed's pimples
        rib = np.clip(np.cos(z / .0019 * math.pi), 0, 1) ** .7; plate = strap & (np.abs(s) < .017 * S) & (w < -.0065); h += plate * rib * 3.0e-4
        h -= strap * bump(w + .0062, .0007) * 3.5e-4                                                                             # the line inside the strap's edge
        under = N[:, 1] < -.5; zig = np.abs(((z + np.abs((x / .012) % 2 - 1) * .006) / .0075) % 1 - .5) * 2; h += under * np.clip((zig - .42) * 4, 0, 1) * 8e-4 * (d2 < -.004)
        side = ~strap & (np.abs(N[:, 1]) < .5); h += side * (yy < -.0125) * np.clip(np.sin(z / .0016 * math.pi) * 2, -1, 1) * 1.1e-4
        h += bed * sample(logo, .5 + x / .046, .5 + (z - .098 * S) / .026) * -5e-4; return h
    def colour(P, N):
        x, y, z, yy, s, w, strap, d2 = parts(P, N); n1, n2, n3 = noise3(P, .022, 21), noise3(P, .006, 22), noise3(P, .0016, 23)
        white = lin((.905, .900, .865)); blue = lin((.070, .205, .560)); c = np.where((strap | (yy < -.0115))[:, None], blue, white) * (1 + .05 * n1 + .04 * n2)[:, None]
        bed = ~strap & (N[:, 1] > .5) & (yy > -.006); side = ~strap & (np.abs(N[:, 1]) <= .5)
        # thirty years of one old man's foot: heel, ball, five toes
        q = lambda cx, cz, rx, rz: np.clip(1.25 - np.hypot((x - cx * S) / (rx * S), (z - cz * S) / (rz * S)), 0, 1); f = np.maximum.reduce([q(0, .088, .029, .036), q(-.014, -.062, .025, .034), q(.018, -.056, .026, .034), q(.012, .02, .017, .055) * .6, q(-.026, -.112, .0115, .0135), q(-.007, -.118, .0085, .0105), q(.009, -.115, .0080, .0100), q(.0235, -.107, .0075, .0095), q(.036, -.094, .0070, .0085)])
        c = mix(c, (.50, .44, .36), bed * f * (.52 + .16 * n2)); c = mix(c, (.60, .56, .46), bed * np.clip(.16 + .20 * n1 + .10 * n3, 0, 1)); c = mix(c, (.42, .37, .30), (bed | side) * bump(d2 + .0062, .0022) * (.35 + .2 * n2))
        c = mix(c, (.52, .47, .39), side * (yy > -.0115) * np.clip(.18 + .30 * n2 + .15 * n3, 0, 1)); c = mix(c, (.30, .27, .24), (N[:, 1] < -.4) * np.clip(.30 + .25 * n2, 0, 1)); c = mix(c, (.28, .26, .24), side * (yy < -.0115) * np.clip(-(yy + .014) / .012, 0, 1) * (.35 + .25 * n2))
        c = mix(c, (.30, .45, .76), strap * np.clip(bump(w + .0010, .0016) * .8 + np.abs(n3) * .10, 0, 1) * .55); c = mix(c, (.05, .13, .36), strap * bump(w + .0062, .0008) * .7); c = mix(c, (.46, .42, .36), strap * np.clip(n2 * .5 - .22, 0, 1)); c = mix(c, (.45, .42, .36), bed * sample(logo, .5 + x / .046, .5 + (z - .098 * S) / .026) * .55)
        rough = np.where(strap, .42, .62) + .07 * n2 + .05 * n3 + bed * f * -.10; return np.clip(c, 0, 1) ** (1 / 2.2), np.clip(rough, .2, .95), None
    return colour, height


# ---------------------------------------------------------------- the stool
SEAT = .450
def cone_r(y): return .186 - .052 * np.clip(y / SEAT, 0, 1.1)       # the skirt: wide at the floor
def closed(sections, first):
    """A body from closed sections of points, one after another, its ends shut between the section's outer points (the [first] ones) and its inner ones: (points, triangles)."""
    R = np.array(sections); m, n = R.shape[:2]; P = R.reshape(-1, 3); F = []
    for i in range(m - 1):
        for k in range(n): a, b = i * n + k, i * n + (k + 1) % n; F += [(a, b, a + n), (b, b + n, a + n)]
    for i, flip in ((0, 1), (m - 1, 0)):
        o = i * n; q = [(k, n - 1 - k) for k in range(first)]; q = [(a, max(b, first)) for a, b in q]
        for (a, b), (c, d) in zip(q, q[1:]):
            for f in ((a, c, b), (c, d, b)):
                if len(set(f)) == 3: F.append(tuple(o + k for k in (f if flip else f[::-1])))
    F = np.array(F); v = np.einsum("ij,ij->i", P[F[:, 0]], np.cross(P[F[:, 1]], P[F[:, 2]])).sum(); return P, (F if v > 0 else F[:, ::-1])
def rounded(P, F, cos=.62):
    """Smooth normals, but a crease stays where the faces turn sharply: (points, normals, triangles)."""
    fn = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]); ln = np.linalg.norm(fn, axis=1, keepdims=True) + 1e-15; u = fn / ln; at = [[] for _ in P]
    for f, t in enumerate(F): [at[v].append(f) for v in t]
    Q, N, G, key = [], [], np.zeros_like(F), {}
    for f, t in enumerate(F):
        for c, v in enumerate(t):
            near = [g for g in at[v] if u[g] @ u[f] > cos]; n = fn[near].sum(0); n /= np.linalg.norm(n) + 1e-15; k = (v,) + tuple(np.round(n, 2))
            if k not in key: key[k] = len(Q); Q.append(P[v]); N.append(n)
            G[f, c] = key[k]
    return np.array(Q), np.array(N), G
def stool():
    """The seat is turned from its profile, the legs are drawn down from its skirt: exact edges, as a mould gives them."""
    seg = 56; prof = [(.0150, -.0040), (.0158, -.0012), (.0180, -.0002), (.030, -.0016), (.075, -.0030), (.120, -.0014), (.138, -.0002), (.1445, -.0006), (.1485, -.0030), (.1500, -.0075), (.1506, -.0330), (.1512, -.0365), (.1500, -.0385), (.1478, -.0380), (.1466, -.0350), (.1460, -.0105), (.1440, -.0085), (.120, -.0068), (.075, -.0084), (.030, -.0070), (.0222, -.0080), (.0212, -.0110), (.0210, -.0230), (.0196, -.0242), (.0172, -.0242), (.0156, -.0230)]
    P = np.array([(r * math.cos(2 * math.pi * k / seg), SEAT + y, r * math.sin(2 * math.pi * k / seg)) for r, y in prof for k in range(seg)]); n = len(prof); F = []
    for i in range(n):
        for k in range(seg): a, b, c, d = i * seg + k, i * seg + (k + 1) % seg, (i + 1) % n * seg + k, (i + 1) % n * seg + (k + 1) % seg; F += [(a, b, c), (b, d, c)]
    F = np.array(F); v = np.einsum("ij,ij->i", P[F[:, 0]], np.cross(P[F[:, 1]], P[F[:, 2]])).sum(); F = F if v > 0 else F[:, ::-1]; Ps, Fs = [P], [F]; o = len(P); T = .0022
    ys = [0, .0025, .0110, .0135, .040, .100, .160, .220, .280, .320, .345, .365, .380, .392, .402, .411, SEAT - .022, SEAT - .0080]
    for q in range(4):
        sec = []
        for y in ys:
            h = .0265 + .0125 * min(1, max(0, (y - .02) / .36)) + .062 * min(1, max(0, (y - .325) / .10)) ** 2.4; R = cone_r(y) - .0015; fat = .0030 if y < .012 else 0.0; h += fat * .6
            out = [(-1, -.0045), (-1, .0002), (-.93, .0016), (-.80, .0006), (-.36, 0), (-.20, .0052), (0, .0060), (.20, .0052), (.36, 0), (.80, .0006), (.93, .0016), (1, .0002), (1, -.0045)]; inn = [(1, -.0060), (.94, -.0068), (.92, -.0046), (.80, -.0024), (.36, -.0024), (.20, .0022), (-.20, .0022), (-.36, -.0024), (-.80, -.0024), (-.92, -.0046), (-.94, -.0068), (-1, -.0060)]
            ring = []
            for s, d in out + inn: a = q * math.pi / 2 + math.pi / 2 + s * h / R; rr = R + d + (fat if d > -.0015 else -fat * .6); ring.append((rr * math.cos(a), y, rr * math.sin(a)))
            sec.append(ring)
        p, f = closed(sec, len(out)); Ps.append(p); Fs.append(f + o); o += len(p)
    P, N, F = rounded(np.vstack(Ps), np.vstack(Fs)); P2, U, G, src = unwrap(P, F); N = N[src]; return P2, N, tangents(P2, N, U, G), U, G
def stool_paint():
    kao = words("高伯", "SignBrush", 104, 256, 150, bold=False, turn=-5); made = words("台 灣 製 造  MADE IN TAIWAN  ·  ", "Montserrat", 21, 1024, 34); made2 = words("台灣製造", "Noto Sans CJK TC", 22, 130, 34)
    def place(P): return np.hypot(P[:, 0], P[:, 2]), np.arctan2(P[:, 2], P[:, 0])
    def height(P, N):
        r, a = place(P); up = (N[:, 1] > .6) * (P[:, 1] > SEAT - .02); h = noise3(P, .0022, 3) * 3.0e-5
        for q in (.040, .088, .126): h += up * bump(r - q, .0011) * 5e-4                                      # rings pressed into the seat
        h += up * (r > .094) * (r < .121) * np.clip(np.cos(a * 60) * 3, 0, 1) * 2.2e-4                         # its grip
        h += up * sample(made2, (((a + 1.2) % (2 * math.pi)) * .107 - .05) / .055, (r - .1005) / .014) * 0; low = (P[:, 1] < .32) * (np.abs(N[:, 1]) < .4); h += low * noise3(P * V(1, .12, 1), .0015, 5) * 2e-5; return h
    def colour(P, N):
        r, a = place(P); n1, n2, n3 = noise3(P, .030, 21), noise3(P, .008, 22), noise3(P, .0018, 23); y = P[:, 1]; up = (N[:, 1] > .5) * (y > SEAT - .02); red = lin((.735, .085, .062))
        c = np.repeat(red[None], len(P), 0) * (1 + .05 * n1 + .03 * n2)[:, None]; c = mix(c, (.90, .38, .30), up * np.clip(.26 - np.abs(r - .085) / .20 + .16 * n1, 0, .35))             # the sun and thirty years of trousers
        edge = np.clip(1 - np.abs(np.hypot(r - .150, y - (SEAT - .006))) / .006, 0, 1); c = mix(c, (.93, .52, .44), edge * (.35 + .35 * n2)); scr = np.clip(noise3(P * V(3.2, 1, .5), .006, 51) * 1.5 - .95, 0, 1) + np.clip(noise3(P * V(.5, 1, 3.4), .006, 52) * 1.5 - .95, 0, 1); c = mix(c, (.94, .60, .54), scr * .5)
        c = mix(c, (.27, .15, .12), np.clip((.075 - y) / .075, 0, 1) ** 1.5 * (.45 + .35 * n2)); c = mix(c, (.32, .13, .10), up * np.clip(n2 * .55 + n3 * .25 - .28, 0, 1) * .7); c = mix(c, (.30, .10, .08), (r < .026) * up * .35)
        for k in range(5): q = math.pi * 2 * k / 5 + .3; c = mix(c, (.10, .015, .012), up * np.clip((.0066 - np.hypot(P[:, 0] - math.cos(q) * .062, P[:, 2] - math.sin(q) * .062)) / .0008, 0, 1) * .95)      # five small holes
        ink = sample(kao, .5 + (P[:, 0]) / .150, .5 + (P[:, 2] - .088) / .088) * up; c = mix(c, (.045, .040, .050), ink * np.clip(.90 + .35 * n3 - scr, 0, 1))                                                     # 高伯, in marker pen
        rad = (N[:, 0] * P[:, 0] + N[:, 2] * P[:, 2]) / (r + 1e-6); inside = np.clip(-rad * 1.6, 0, 1) * (y < SEAT - .004); below = np.clip(-N[:, 1] * 1.4, 0, 1) * (y > .30); high = np.clip((y - .30) / .13, 0, 1)      # what the sky does not reach: under the seat, the legs' own backs, and where they meet it
        c = c * (1 - .62 * np.maximum(below, inside * (.35 + .55 * high)) - .30 * high * (y < SEAT - .040) * (rad > 0))[:, None]
        return np.clip(c, 0, 1) ** (1 / 2.2), np.clip(.30 + .08 * n2 + .05 * n3 + .18 * scr + .25 * np.clip((.08 - y) / .08, 0, 1), .2, .95), None
    return colour, height


THINGS = {
    "slipper": lambda: (slipper, V(-.066, -.036, -.166), V(.068, .078, .167), .00105, 7000, dict(angle=60), slipper_paint(), 1024),
    "stool": lambda: (None, None, None, 0, 0, {}, stool_paint(), 1024),
}
if __name__ == "__main__":
    for n in [a for a in sys.argv[1:] if not a.startswith("-")] or list(THINGS):
        f, lo, hi, step, tris, kw, (colour, height), size = THINGS[n](); P, N, T, U, F = skin_of(f, lo, hi, step, tris, **kw) if f else stool(); print(n, len(P), "points", len(F), "triangles", P.min(0).round(3), P.max(0).round(3)); paint(P, N, T, U, F, colour, height, OUT + "/" + n, size); write_plain(OUT + "/" + n + ".glb", {n: [{"P": P, "N": N, "T": T, "U": U, "F": F, "material": n}]})
