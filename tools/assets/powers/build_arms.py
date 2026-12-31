#!/usr/bin/env python3
"""WP-218 (D-291): Zhen's arms as the player sees them when he uses a power: a hand with a bone in every joint, so the fingers can close,
spread and hold (game/systems/powers/power_hands.gd poses them). Original, project-owned.
The hand and forearm are one smooth body: tapered capsules for the bones and the flesh over them, melted together (a signed distance field,
polygonised, thinned to a few thousand triangles). Its skin is painted per texel from the same field: knuckles, nails, creases, veins, grime,
and a normal map of the wrinkles. Then what he wears on them: a shirt sleeve pushed up, a long sleeve, a watch (left), a bandage (right: the bite).
  python3 tools/assets/powers/build_arms.py            -> assets/powers/arm_r.glb, arm_l.glb, zhen_skin.png, zhen_skin_n.png
Right hand, palm down: the wrist at the origin, fingers towards -Z, the back of the hand +Y, the thumb on -X. The left is its mirror image."""
import math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sdf_lib import *

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
OUT = os.environ.get("POWERS_OUT", os.path.join(ROOT, "assets/powers"))

# ---------------------------------------------------------------- the bones
FINGERS = {   # knuckle, spread (deg), lengths, radii at knuckle / joints / tip
    "Index": (V(-.0265, .0035, -.0930), 7.0, (.0430, .0265, .0215), (.0100, .0088, .0080, .0068)),
    "Middle": (V(-.0045, .0055, -.0965), 1.0, (.0470, .0300, .0225), (.0102, .0090, .0081, .0069)),
    "Ring": (V(.0170, .0040, -.0915), -6.0, (.0430, .0280, .0220), (.0097, .0085, .0077, .0066)),
    "Little": (V(.0365, -.0005, -.0820), -14.0, (.0335, .0205, .0195), (.0086, .0074, .0067, .0057)),
}
REST_FLEX = (6.0, 7.0, 5.0)
THUMB = [V(-.0200, -.0075, -.0190), V(-.0500, -.0150, -.0500), V(-.0700, -.0185, -.0765), V(-.0820, -.0200, -.1010)]
THUMB_R = (.0140, .0112, .0100, .0076)
THUMB_CURL = V(.74, -.58, -.18)      # the way its tip goes when it closes


def rot(axis, deg):
    a = axis / np.linalg.norm(axis); t = math.radians(deg); c, s = math.cos(t), math.sin(t); x, y, z = a
    return np.array([[c + x*x*(1-c), x*y*(1-c) - z*s, x*z*(1-c) + y*s], [y*x*(1-c) + z*s, c + y*y*(1-c), y*z*(1-c) - x*s], [z*x*(1-c) - y*s, z*y*(1-c) + x*s, c + z*z*(1-c)]])


def frame(d, curl):
    """A bone's axes (columns): -Z along [d], -Y the way it curls."""
    z = -d / np.linalg.norm(d); y = -curl; y = y - z * np.dot(y, z); y /= np.linalg.norm(y); return np.c_[np.cross(y, z), y, z]


BONES = []      # name, parent, origin, basis
BONES.append(("Forearm", -1, V(0, 0, 0), np.eye(3)))
BONES.append(("Hand", 0, V(0, 0, 0), np.eye(3)))
CHAINS = {}
for n, (k, spread, ln, rr) in FINGERS.items():
    b = rot(V(0, 1, 0), spread); p = k.copy(); pts = [p]; parent = 1
    for j in range(3):
        b = b @ rot(V(1, 0, 0), -REST_FLEX[j]); BONES.append((n + str(j + 1), parent, p.copy(), b.copy())); parent = len(BONES) - 1
        p = p + b @ V(0, 0, -ln[j]); pts.append(p)
    CHAINS[n] = (pts, rr, len(BONES) - 3)
parent = 1
for j in range(3):
    BONES.append(("Thumb" + str(j + 1), parent, THUMB[j].copy(), frame(THUMB[j + 1] - THUMB[j], THUMB_CURL))); parent = len(BONES) - 1
CHAINS["Thumb"] = (THUMB, THUMB_R, len(BONES) - 3)


# ---------------------------------------------------------------- the body
FORE = [(0.0, .0290, .0205), (.03, .0290, .0205), (.07, .0315, .0245), (.12, .0385, .0325), (.17, .0440, .0390), (.22, .0465, .0430), (.30, .0460, .0445)]


def fore_section(z):
    zs, w, h = zip(*FORE); return np.interp(z, zs, w), np.interp(z, zs, h)


def body(P):
    """The signed distance of the hand and the forearm (m)."""
    x, y, z = P[..., 0], P[..., 1], P[..., 2]
    w, h = fore_section(np.clip(z, 0, .3)); cy = -.0015 - .10 * np.clip(z - .06, 0, .2) * .35
    k = 1 - .62 * np.clip(-(z - .020) / .062, 0, 1) ** 2                       # it narrows into the hand
    e = np.sqrt((x / (w * k)) ** 2 + ((y - cy) / (h * k)) ** 2 + 1e-9); arm = np.maximum((e - 1) * np.minimum(w, h) * .92, np.maximum(-z - .042, z - .262))
    # the palm: one bone to each knuckle, the flesh at the thumb and along the little finger's side, a hollow in the middle
    p = None
    for n, (k, *_r) in FINGERS.items():
        a = V(k[0] * .46, -.0005, -.004); d = cone(P, a, k + V(0, -.0035, .002), .0140, .0116 if n != "Little" else .0104); p = d if p is None else smin(p, d, .010)
    p = smin(p, cone(P, V(-.016, -.0115, -.016), V(-.038, -.0145, -.053), .0150, .0125), .010)
    p = smin(p, cone(P, V(.021, -.0100, -.014), V(.034, -.0085, -.066), .0125, .0100), .010)
    p = smin(p, cone(P, V(-.026, -.0080, -.086), V(.032, -.0085, -.077), .0078, .0066), .007)
    hollow = np.sqrt(((x - .000) / 1.0) ** 2 + ((y + .030) / .62) ** 2 + ((z + .054) / 1.5) ** 2) - .0165; p = -smin(-p, hollow, .008)
    d = smin(arm, p, .020)
    # the web between thumb and first finger
    d = smin(d, cone(P, V(-.030, -.0085, -.040), V(-.0385, -.0065, -.0635), .0080, .0052, .8), .010)
    fs = []
    for n, (pts, rr, first) in CHAINS.items():
        f = None
        for j in range(3):
            a, b = pts[j], pts[j + 1]; B = BONES[first + j][3]; dn = -B[:, 1]
            s = cone(P, a, b, rr[j], rr[j + 1]); f = s if f is None else smin(f, s, .0025)
            f = smin(f, cone(P, a + (b - a) * .30 + dn * .0022, a + (b - a) * .72 + dn * .0022, rr[j + 1] * .92, rr[j + 1] * .90), .003)     # the pad under each bone
            if n != "Thumb" or j: f = smin(f, np.sqrt(((P - a + dn * rr[j] * .30) ** 2).sum(-1)) - rr[j] * .90, .0035)                      # the knuckle
        t = pts[3]; B = BONES[first + 2][3]; f = smin(f, np.sqrt(((P - (t - B[:, 2] * .000 + B[:, 1] * -.0010)) ** 2).sum(-1)) - rr[3] * 1.02, .003); fs.append((n, f))
    for n, f in fs: d = np.minimum(d, smin(d, f, .0055 if n != "Thumb" else .010))
    if True:      # neighbours touch only at the root
        pass
    # tendons over the back of the hand
    for n, (k, *_r) in FINGERS.items(): d = smin(d, cone(P, V(k[0] * .35, .0135, -.020), k + V(0, .0062, .004), .0016, .0030), .0060)
    return d


# ---------------------------------------------------------------- the skin
def local(P, bone):
    n, par, o, B = BONES[bone]; return (P - o) @ B


def nail(P):
    """(inside 0..1, distance to its edge along it, across) of the nearest nail."""
    best = np.zeros(len(P)); u = np.zeros(len(P)); w = np.zeros(len(P))
    for n, (pts, rr, first) in CHAINS.items():
        L = local(P, first + 2); ln = np.linalg.norm(pts[3] - pts[2]); r = rr[3]; s = -L[:, 2] / ln; a = np.arctan2(L[:, 0], L[:, 1] + r * .25)
        half = .98 if n != "Thumb" else 1.05; s0, s1 = .50, 1.16; near = (s > .2) & (s < 1.5) & (np.linalg.norm(L[:, :2], axis=1) < .016)
        c = (s - s0) / (s1 - s0); lim = half * np.sqrt(np.clip(1 - np.clip((.38 - c) / .38, 0, 1) ** 2, 0, 1)); inside = np.clip((lim - np.abs(a)) / .10, 0, 1) * np.clip(c / .05, 0, 1) * np.clip((1 - c) / .05, 0, 1) * near
        m = inside > best; best[m] = inside[m]; u[m] = c[m]; w[m] = (a / half)[m]
    return best, u, w


def height(P, N=None):
    """The skin's own relief (m): pores, the wrinkles over the joints, the lines of the palm, the nails."""
    h = noise3(P, .0011, 1) * 4.5e-5 + noise3(P, .0030, 2) * 5e-5
    top = P[:, 1] if N is None else N[:, 1]
    for n, (pts, rr, first) in CHAINS.items():
        for j in (range(1, 3) if n != "Thumb" else (1, 2)):
            L = local(P, first + j); r = rr[j]; near = np.exp(-(np.maximum(np.linalg.norm(L[:, :2], axis=1) - r * 1.35, 0) / .002) ** 2); up = np.clip(L[:, 1] / r, -1, 1)
            wob = noise3(P, .004, 5 + j) * .0009
            for k in range(-2, 3):      # over the joint: a nest of short folds
                z = L[:, 2] - k * .0021 + wob + abs(k) * k * .0002 + (L[:, 0] / r) ** 2 * .0011 * np.sign(k); h -= near * np.clip(up * 1.6 - .1, 0, 1) * np.exp(-(z / .00042) ** 2) * (2.3e-4 - abs(k) * 4e-5)
            for k in (-.5, .5):          # under it: two folds
                z = L[:, 2] - k * .0024 + wob * .7; h -= near * np.clip(-up * 1.8, 0, 1) * np.exp(-(z / .00050) ** 2) * 3.0e-4
        if n != "Thumb":
            L = local(P, first); near = np.exp(-(np.maximum(np.linalg.norm(L[:, :2], axis=1) - rr[0] * 1.6, 0) / .003) ** 2); z = L[:, 2] + .0150 + noise3(P, .004, 9) * .0008; h -= near * np.clip(-L[:, 1] / rr[0] * 1.8, 0, 1) * np.exp(-(z / .00055) ** 2) * 3e-4
    down = np.clip(-(top) * 1.6, 0, 1) if N is not None else 0.0
    if N is not None:                     # the three lines of the palm
        x, z = P[:, 0], P[:, 2]; wob = noise3(P, .008, 14) * .0016
        for a in (lambda x: -.082 + 18 * (x - .036) ** 2 * .55 + .0 * x, lambda x: -.066 + .30 * (x + .026) + 4 * (x + .026) ** 2, ):
            d = z - a(x) + wob; h -= down * np.exp(-(d / .00055) ** 2) * 3.2e-4 * np.clip((x + .040) / .01, 0, 1) * np.clip((.044 - x) / .01, 0, 1) * (z < -.012)
        c = np.hypot(x + .046, (z + .032) * .86); h -= down * np.exp(-((c - .0345 + wob) / .0006) ** 2) * 3.4e-4 * (x > -.030) * (z < -.006) * (x < .010)
        wr = lambda z0: np.exp(-((z - z0 + wob * .8) / .0006) ** 2); h -= down * (wr(.004) * 2.6e-4 + wr(.012) * 1.6e-4)
    nl, u, w = nail(P); h += np.where(nl > 0, nl * 2.2e-4 + (nl > .9) * (-(w * w) * 8e-5), 0) - np.where((nl > 0) & (nl < .75), 1.6e-4 * (1 - np.abs(nl - .35) / .4).clip(0, 1), 0)
    return h


BASE = V(.851, .655, .520)
def colour(P, N):
    lin = lambda c: np.asarray(c, float) ** 2.2
    n1, n2, n3 = noise3(P, .016, 21), noise3(P, .005, 22), noise3(P, .0013, 23)
    c = np.repeat(lin(BASE)[None], len(P), 0) * (1 + .055 * n1 + .035 * n2 + .030 * n3)[:, None]
    mix = lambda c, t, a: c + (lin(t) - c) * np.clip(a, 0, 1)[:, None]
    down = np.clip(-N[:, 1] * 1.4 + .1, 0, 1); hand = np.clip((.03 - P[:, 2]) / .04, 0, 1)
    c = mix(c, (.925, .725, .620), down * hand * .62); c = mix(c, (.90, .60, .53), down * hand * np.clip(n1 * .5 + .15, 0, .4))
    c = mix(c, (.80, .585, .445), np.clip(N[:, 1] * 1.1, 0, 1) * (1 - hand) * .35)                          # the sun is on the top of his forearm
    red = np.zeros(len(P))
    for n, (pts, rr, first) in CHAINS.items():
        for j in range(3):
            if n == "Thumb" and j == 0: continue
            L = local(P, first + j); d = np.linalg.norm(L * np.array([1, 1, .75]), axis=1); red = np.maximum(red, np.exp(-(np.maximum(d - rr[j] * .55, 0) / .0062) ** 2) * np.clip(L[:, 1] / rr[j] + .15, 0, 1) * (.62 if j else .50))
        tip = np.linalg.norm(P - pts[3], axis=1); red = np.maximum(red, np.exp(-(np.maximum(tip - rr[3], 0) / .006) ** 2) * .40)
    c = mix(c, (.80, .475, .395), red)
    # veins under the back of the hand and the inner wrist, faint
    x, z = P[:, 0], P[:, 2]; up = np.clip(N[:, 1] * 1.5 - .3, 0, 1); wob = noise3(P, .012, 31) * .004
    for a, b, s in ((.012, -.10, .0022), (-.010, .16, .0020), (.028, .22, .0018)): d = x - (a + b * (z + .04)) + wob; c = mix(c, (.60, .53, .50), up * np.exp(-(d / s) ** 2) * .22 * (z < .02) * (z > -.082))
    for a, s in ((-.006, .0018), (.008, .0020)): d = x - a + wob * .7; c = mix(c, (.62, .55, .55), np.clip(-N[:, 1] * 1.5 - .3, 0, 1) * np.exp(-(d / s) ** 2) * .26 * (z > .0) * (z < .10))
    h = height(P, N); smooth = noise3(P, .0030, 2) * 5e-5 + noise3(P, .0011, 1) * 4.5e-5; c = mix(c, (.52, .315, .240), np.clip(-(h - smooth) / 3.2e-4, 0, 1) * (.42 - .16 * down * (P[:, 2] > -.080)))                          # folds are darker
    nl, u, w = nail(P); nc = lin((.930, .735, .680)) * (1 + .05 * n2)[:, None]; moon = np.clip((.20 - u - (w * w) * .1) / .05, 0, 1); nc = nc + (lin((.955, .870, .820)) - nc) * (moon * .7)[:, None]; edge = np.clip((u - .885 - .02 * n2) / .03, 0, 1); nc = nc + (lin((.900, .860, .790)) - nc) * (edge * .85)[:, None]; nc *= (1 - .22 * np.clip((u - .96) / .03, 0, 1))[:, None]
    c = c + (nc - c) * np.clip(nl * 1.3, 0, 1)[:, None]; rim = np.clip(1 - np.abs(nl - .22) / .22, 0, 1) * (nl > .01); c = mix(c, (.50, .30, .23), rim * .55)
    # a fortnight without hot water: grime in the folds, on the knuckles, along the nails
    g = np.clip(noise3(P, .011, 41) * .8 + noise3(P, .0035, 42) * .45 - .32, 0, 1); c = mix(c, (.40, .32, .25), g * (.20 + .22 * red) * (.4 + .6 * hand))
    rough = .60 + .06 * n2 + .05 * n3 - .10 * down * hand - .26 * np.clip(nl * 1.3, 0, 1) + .10 * g
    return np.clip(c, 0, 1) ** (1 / 2.2), np.clip(rough, .2, .95), h


def under(P, N):
    """What REGENERATE lights under his skin (WP-223), one picture more on the same coordinates: r the veins, big ones with small ones off them, drawn along
    the arm; g the way the blood goes (0 at the elbow, 1 at the finger tips); b how far it is to the nearest of three claw marks across the inside of
    the forearm (0 in the cut, 1 clear of it)."""
    q = P * V(1, 1, .36); q = q + np.stack([noise3(q, .016, 95 + k) for k in range(3)], 1) * .0035
    big, small, fine = [np.exp(-(noise3(q * f, c, sd) / w) ** 2) for f, c, sd, w in ((1, .021, 91, .085), (1, .0105, 92, .080), (V(1, 1, 1.6), .0058, 93, .085))]
    where = np.clip(noise3(P, .026, 94) * .9 + .75, 0, 1); hand = np.clip((.03 - P[:, 2]) / .05, 0, 1); r = np.maximum.reduce([big, small * .62 * where, fine * .34 * where * (.4 + .6 * hand)]); nl, _, _ = nail(P); r = r * (1 - np.clip(nl * 2, 0, 1) * .8)
    g = np.clip((.26 - P[:, 2]) / .46, 0, 1); x, z = P[:, 0], P[:, 2]; wob = noise3(P, .012, 97) * .0016 + noise3(P, .004, 98) * .0005; d = np.full(len(P), 1.0)
    for i, (at, l) in enumerate(((.052, .028), (.069, .036), (.085, .030))):
        t = x + .003 * (i - 1); across = z - at - t * .42 + wob; end = np.abs(t) / l; d = np.minimum(d, np.abs(across) / .0075 + np.clip(end - .55, 0, 9) ** 2 * 3.2)
    d = np.where(N[:, 1] < .25, d, 1.0); return np.stack([r, g, np.clip(d, 0, 1)], 1), np.zeros(len(P)), None


def weights(P):
    """Which bones carry each point: four at most."""
    n = len(P); W = np.zeros((n, len(BONES))); sm = lambda t: np.clip(t, 0, 1) ** 2 * (3 - 2 * np.clip(t, 0, 1))
    hand = sm((.022 - P[:, 2]) / .040); W[:, 0] = 1 - hand; W[:, 1] = hand
    dist = {}
    for c, (pts, rr, first) in CHAINS.items(): dist[c] = np.min([cone(P, pts[j], pts[j + 1], rr[j], rr[j + 1]) for j in range(3)], 0)
    order = np.array([dist[c] for c in CHAINS]); names = list(CHAINS)
    for i, (c, (pts, rr, first)) in enumerate(CHAINS.items()):
        others = np.min(np.delete(order, i, 0), 0); own = sm(.5 + (others - order[i]) / .006)
        L = local(P, first); reach = .012 if c != "Thumb" else .020; f = sm((-L[:, 2] + reach * .55) / reach) * own
        if c == "Thumb": f *= sm(1.25 - np.maximum(order[i], 0) / .010)
        else: f *= (order[i] < .010)
        j2 = sm((-local(P, first + 1)[:, 2] + .0050) / .0100) if c != "Thumb" else sm((-local(P, first + 1)[:, 2] + .0065) / .0130); j3 = sm((-local(P, first + 2)[:, 2] + .0045) / .0090); j2 = np.maximum(j2, j3)
        w = np.stack([f * (1 - j2), f * (j2 - j3), f * j3], 1); base = 1 - f
        W[:, :] *= base[:, None]; W[:, first:first + 3] += w
    idx = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, idx, 1); w /= w.sum(1, keepdims=True); return idx, w


# ---------------------------------------------------------------- what he wears
def grid(rows):
    """A tube from rings of points: (positions, triangles, the ring and turn of each)."""
    R = np.array(rows); a, b = R.shape[:2]; P = R.reshape(-1, 3); F = []
    for i in range(a - 1):
        for k in range(b - 1): q = i * b + k; F += [(q, q + 1, q + b), (q + 1, q + b + 1, q + b)]
    return P, np.array(F)


def shade(P, F, seam=0):
    fn = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]); N = np.zeros_like(P)
    for k in range(3): np.add.at(N, F[:, k], fn)
    if seam:                                    # the tube's first and last column are the same line
        a = np.arange(0, len(P), seam); s = N[a] + N[a + seam - 1]; N[a] = s; N[a + seam - 1] = s
    return N / (np.linalg.norm(N, axis=1, keepdims=True) + 1e-12)


def sleeve(z0, z1, loose, seed, rings=44, seg=41):
    """A shirt sleeve from its hem at z0 to z1: soft folds that run round and pull towards the elbow, the hem turned up."""
    rows = []; col = []
    for i in range(rings):
        t = i / (rings - 1); z = z0 + (z1 - z0) * t ** .9; w, h = fore_section(min(z, .26)); ring = []
        for k in range(seg):
            a = 2 * math.pi * k / (seg - 1); q = V(math.cos(a) * .05, math.sin(a) * .05, z); grow = min(1, max(0, (z - z0) / .02))
            f = (noise3(V(q[0] * 1.1, q[1] * 1.1, z * 3.0 + math.sin(a + 1) * .016)[None], .024, seed)[0] * .0052 + noise3(V(q[0], q[1], z * 4.6 + math.cos(a * 2) * .012)[None], .013, seed + 1)[0] * .0026) * (.25 + .75 * grow)
            r = 1 + (loose + f) / w; hem = .0018 if z < z0 + .017 else 0.0; sag = -.0045 * grow * (.5 - .5 * math.sin(a)); ring.append((math.cos(a) * (w * r + hem), -.0015 - .035 * max(0, min(z, .26) - .06) + math.sin(a) * (h * r + hem) + sag, z)); col.append(np.clip(.80 + f * 60 + (.0 if hem == 0 else .05), .55, 1.05))
        rows.append(ring)
    inner = [[(x * .955, y * .955 - .0001, z0 + .012) for x, y, z in rows[0]], [(x * .965, y * .965, z0 + .0005) for x, y, z in rows[0]]]; P, F = grid(inner + rows); return P, F, shade(P, F, seg), np.r_[np.full(2 * seg, .45), np.array(col)]


def band(z0, z1, off, seg=33, rings=5, seed=0, wrinkle=0.0, turns=0):
    rows = []; col = []
    prof = [(0, -.004)] + [(i / (rings - 1), 0.0) for i in range(rings)] + [(1, -.004)]
    for t, inn in prof:
        ring = []
        for k in range(seg):
            a = 2 * math.pi * k / (seg - 1); z = z0 + (z1 - z0) * t; w, h = fore_section(z); f = 0.0; c = 1.0
            if turns: s = (t * turns + k / (seg - 1)) % 1.0; f = -.0012 * math.exp(-((s - .04) / .06) ** 2); c = .74 if s < .07 else 1.0
            f += wrinkle * noise3(V(math.cos(a) * .04, math.sin(a) * .04, z * 2.2)[None], .010, seed)[0]; g = V(w + off + inn + f, h + off + inn + f); ring.append((math.cos(a) * g[0], -.0015 - .035 * max(0, z - .06) + math.sin(a) * g[1], z)); col.append(c * (1 + 8 * f))
        rows.append(ring)
    P, F = grid(rows); return P, F, shade(P, F, seg), np.array(col)


# ---------------------------------------------------------------- the file
def write(side, parts, name):
    """[parts]: name -> list of surfaces {P, N, F, U, T, C, J, W, material}. [side] -1 mirrors everything in X."""
    g = Glb(); mir = np.array([side, 1, 1.0]); mats = []; meshes = []; nodes = []
    for n, par, o, B in BONES:
        po, pB = (BONES[par][2], BONES[par][3]) if par >= 0 else (V(0, 0, 0), np.eye(3)); lo, lB = pB.T @ (o - po), pB.T @ B
        if side < 0: M = np.diag([-1, 1, 1.0]); lo, lB = M @ lo, M @ lB @ M                     # both sides mirrored: still a turn
        nodes.append({"name": n, "translation": lo.tolist(), "rotation": quat(lB)})
    for i, (n, par, o, B) in enumerate(BONES):
        kids = [k for k, q in enumerate(BONES) if q[1] == i]
        if kids: nodes[i]["children"] = kids
    ibm = []
    for n, par, o, B in BONES:
        if side < 0: M = np.diag([-1, 1, 1.0]); o, B = M @ o, M @ B @ M
        T = np.eye(4); T[:3, :3] = B.T; T[:3, 3] = -B.T @ o; ibm.append(T.T.ravel())
    ib = g.add(np.array(ibm, np.float32), "MAT4"); first = len(nodes); names = {}
    for pn, surfaces in parts.items():
        prims = []
        for s in surfaces:
            F = s["F"] if side > 0 else s["F"][:, ::-1]; at = {"POSITION": g.add((s["P"] * mir).astype(np.float32), "VEC3", 34962, True), "NORMAL": g.add((s["N"] * mir).astype(np.float32), "VEC3", 34962)}
            if s.get("T") is not None: at["TANGENT"] = g.add((s["T"] * np.array([side, 1, 1, side])).astype(np.float32), "VEC4", 34962)
            if s.get("U") is not None: at["TEXCOORD_0"] = g.add(s["U"].astype(np.float32), "VEC2", 34962)
            if s.get("C") is not None: at["COLOR_0"] = g.add(np.c_[s["C"], np.ones(len(s["P"]))].astype(np.float32), "VEC4", 34962)
            at["JOINTS_0"] = g.add(s["J"].astype(np.uint8), "VEC4", 34962); at["WEIGHTS_0"] = g.add(s["W"].astype(np.float32), "VEC4", 34962)
            if s["material"] not in names: names[s["material"]] = len(mats); mats.append({"name": s["material"], "pbrMetallicRoughness": {"baseColorFactor": [1, 1, 1, 1], "metallicFactor": 0, "roughnessFactor": .8}})
            prims.append({"attributes": at, "indices": g.add(F.ravel().astype(np.uint16), "SCALAR", 34963), "material": names[s["material"]]})
        meshes.append({"name": pn, "primitives": prims}); nodes.append({"name": pn, "mesh": len(meshes) - 1, "skin": 0})
    root = len(nodes); nodes.append({"name": name, "children": [0] + list(range(first, root))})
    g.save(OUT + "/" + name + ".glb", {"asset": {"version": "2.0", "generator": "tools/assets/powers"}, "scene": 0, "scenes": [{"nodes": [root]}], "nodes": nodes, "meshes": meshes, "materials": mats, "skins": [{"joints": list(range(len(BONES))), "inverseBindMatrices": ib, "skeleton": 0}]})


def rigid(P, bone=0): return np.tile([bone, 0, 0, 0], (len(P), 1)), np.tile([1.0, 0, 0, 0], (len(P), 1))
def surf(P, F, N, C, mat, tint=(1, 1, 1)): J, W = rigid(P); return {"P": P, "F": F, "N": N, "C": np.asarray(C)[:, None] * np.array([tint]), "J": J, "W": W, "material": mat}


def watch():
    """A cheap digital one: a rubber strap, a case on the back of the wrist, a grey display."""
    P, F, N, C = band(.030, .050, .0022, 33, 4); out = [surf(P, F, N, C, "strap", (.055, .055, .062))]
    def box(cx, cy, cz, sx, sy, sz, tint, mat):
        c = np.array([[a, b, d] for a in (-1, 1) for b in (-1, 1) for d in (-1, 1)], float); P = []; F = []; N = []
        for ax in range(3):
            for s in (-1, 1):
                u, v = (ax + 1) % 3, (ax + 2) % 3; q = []
                for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1)): p = np.zeros(3); p[ax] = s; p[u] = a * .93 if ax != 1 else a; p[v] = b * .93 if ax != 1 else b; q.append(p)
                if s < 0: q = q[::-1]
                i = len(P); P += q; n = np.zeros(3); n[ax] = s; N += [n] * 4; F += [(i, i + 1, i + 2), (i, i + 2, i + 3)]
        P = np.array(P) * np.array([sx, sy, sz]) / 2 + np.array([cx, cy, cz]); return surf(P, np.array(F), np.array(N), np.ones(len(P)), mat, tint)
    top = .0205 + .0045; out.append(box(0, top, .040, .034, .0085, .036, (.085, .085, .095), "case")); out.append(box(0, top + .0045, .040, .0250, .0012, .0190, (1, 1, 1), "lcd")); q = out[-1]; q["U"] = np.c_[(q["P"][:, 0] + .0125) / .0250, (q["P"][:, 2] - .040 + .0095) / .0190]
    [out.append(box(s * .0178, top - .001, .040 + t * .009, .003, .0035, .0045, (.25, .25, .27), "case")) for s in (-1, 1) for t in (-1, 1)]
    return out


def merge(ss):
    by = {}
    for s in ss: by.setdefault(s["material"], []).append(s)
    out = []
    for m, l in by.items():
        o = 0; F = []
        for s in l: F.append(s["F"] + o); o += len(s["P"])
        out.append({k: np.concatenate([s[k] for s in l]) for k in ("P", "N", "C", "J", "W", "U") if k in l[0]} | {"F": np.concatenate(F), "material": m})
    return out


def main():
    P, N, T, U, F = skin_of(body, V(-.100, -.052, -.205), V(.062, .042, .270), .0013, 7600, density=lambda c: np.where(c[:, 2] < -.02, .9, np.where(c[:, 2] < .05, .55, .3)), keep=lambda m: m[:, 2] < .258)
    print("skin", len(P), "points", len(F), "triangles")
    if "--nopaint" not in sys.argv: paint(P, N, T, U, F, colour, height, OUT + "/zhen_skin"); paint(P, N, T, U, F, under, lambda p, n: np.zeros(len(p)), OUT + "/zhen_veins"); [os.remove(OUT + "/zhen_veins%s.png" % k) for k in ("_n", "_r")]
    J, W = weights(P); hand = P[F].mean(1)[:, 2] < .026
    def part(sel, mat): used, inv = np.unique(F[sel], return_inverse=True); return {"P": P[used], "N": N[used], "T": T[used], "U": U[used], "J": J[used], "W": W[used], "F": inv.reshape(-1, 3), "material": mat}
    skin = {"Hand": [part(hand, "hand")], "Forearm": [part(~hand, "forearm")]}
    sl = sleeve(.165, .56, .0105, 61); ll = sleeve(.018, .56, .0085, 71, 60); bd = band(.118, .186, .0030, 41, 14, 81, .0016, 4)
    for s, side in (("r", 1), ("l", -1)):
        parts = dict(skin); parts["Sleeve"] = [surf(*sl[:3], sl[3], "cloth")]; parts["SleeveLong"] = [surf(*ll[:3], ll[3], "cloth")]
        if s == "l": parts["Watch"] = merge(watch())
        else:
            c = bd[3]; stain = np.exp(-(((bd[0][:, 2] - .150) / .014) ** 2 + ((bd[0][:, 0] + .018) / .016) ** 2)) * (bd[0][:, 1] > 0); parts["Bandage"] = [surf(*bd[:3], np.ones(len(c)), "gauze")]; parts["Bandage"][0]["C"] = c[:, None] * (np.array([[.86, .83, .76]]) * (1 - stain[:, None] * .75) + np.array([[.42, .10, .07]]) * stain[:, None] * .75)
        write(side, parts, "arm_" + s); print("arm_" + s, {k: sum(len(q["F"]) for q in v) for k, v in parts.items()})


if __name__ == "__main__": main()
