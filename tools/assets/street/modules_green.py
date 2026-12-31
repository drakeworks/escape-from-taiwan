"""Everything that grows (WP-225): trees, hedges, bushes, creepers, pots and weeds, their leaves cut out of leaves.png (foliage.py) on squares and on
lumps, lit as the round crown they make up and darker towards its heart. The shader (leaf.gdshader) doubles the vertex's colour: .5 is the leaf's own."""
import math, random
import numpy as np
from modules import module, MODULES, bar, M, K
from foliage import CELLS
M["leaf_own"] = ((.5, .5, .5), .62, 0, None); M["soil"] = ((.052, .036, .022), .97, 0, None); Y = np.array((0, 1., 0))
unit = lambda v: np.asarray(v, float) / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)


def put(i, V, N, S, U, cell):
    """Triangles V (n*3, 3) with normals N, light S (1 = the leaf's own; one a vertex or with a hue, n*3 x 3) and places U (0..1, up is 1) in a cell."""
    V, N, S, U = np.asarray(V, float), np.asarray(N, float), np.asarray(S, float), np.asarray(U, float); rm = np.array(i.T.to_3x3()); of = np.array(i.T.translation); cx, cy = CELLS[cell]; S = S[:, None] * np.ones(3) if S.ndim == 1 else S; e = .036 if cell == "camphor" else .012; u = e + (.988 - e) * np.clip(U[:, 0], 0, 1); v = e + (.988 - e) * (1 - np.clip(U[:, 1], 0, 1))   # the sheet's first corner is the plain white
    if not hasattr(i, "green"): i.green = set()
    i.green.add(len(i.parts)); i.parts.append((V @ rm.T + of, unit(N) @ rm.T, np.clip(S * .5, 0, 1), np.tile((.62, 0.), (len(V), 1)), np.c_[(cx + u) / 4, (cy + v) / 4]))


def far(i): return getattr(i, "simple", False)


class Lit:
    """How a crown is lit: as a ball round mid with half sizes size, dark within and below."""
    def __init__(self, mid, size, low=.50, top=1.12, own=.25): self.mid, self.size, self.low, self.top, self.own = np.array(mid, float), np.array(size, float), low, top, own
    def __call__(self, V, own=None):
        q = (np.asarray(V, float) - self.mid) / self.size; d = np.linalg.norm(q, axis=1); n = unit(q / self.size + 1e-6) + (0, .30, 0)
        if own is not None: n = n + self.own * own
        s = self.low + (self.top - self.low) * np.clip(.62 * np.clip(d, 0, 1.1) ** 1.6 + .38 * (q[:, 1] * .5 + .5), 0, 1.1); return unit(n), s


def cards(i, P, size, cells, lit, seed, out=None, tilt=.5, light=1.0, hue=.05, thin=3, puff=.12):
    """A square of leaves at each point of P, about size metres, facing away from `out` (a point) more or less; near ones bulge."""
    g = np.random.default_rng(seed); P = np.atleast_2d(np.asarray(P, float)); f = 1.0
    if far(i) and len(P) > 8 and thin > 1: P = P[::thin]; f = 1.0 + .22 * thin
    V, N, S, U, by = [], [], [], [], {}
    for p in P:
        d = unit(p - np.array(out, float)) if out is not None else unit(g.normal(0, 1, 3)); n = unit(d + g.normal(0, tilt, 3)); a = unit(np.cross(n, unit(g.normal(0, 1, 3)))); b = np.cross(n, a); h = size * f * g.uniform(.8, 1.2) / 2; h2 = h * g.uniform(.85, 1.0); q = [p - a * h - b * h2, p + a * h - b * h2, p + a * h + b * h2, p - a * h + b * h2]; t = [(0, 0), (1, 0), (1, 1), (0, 1)]; c = cells[int(g.integers(0, len(cells)))]
        if far(i): F = [(0, 1, 2), (0, 2, 3)]
        else: q.append(p + n * h * 2 * puff); t.append((.5, .5)); F = [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)]
        x = np.array([q[k] for w in F for k in w]); nn, s = lit(x, n * np.sign(n @ d or 1)); k = light * g.uniform(.86, 1.14); y = g.normal(0, hue); by.setdefault(c, []).append((x, nn, s[:, None] * k * np.array((1 + y * 1.6, 1 + y * .4, 1 - y)), np.array([t[j] for w in F for j in w], float)))
    for c, L in by.items(): put(i, *[np.concatenate([l[k] for l in L]) for k in range(4)], c)


def lump(i, c, r, lit, seed, cell="hedge", light=.55, nu=8, nv=4, rough=.12, tile=1.5, low=-1.0):
    """The dense inside of a crown: a rough ball of leaves (half sizes r round c), so that one never looks right through."""
    g = np.random.default_rng(seed); c, r = np.array(c, float), np.array(r, float) * np.ones(3)
    if far(i): nu, nv = max(nu * 2 // 3, 5), max(nv - 1, 3)
    nu += nu % 2; th = np.linspace(math.acos(np.clip(low, -1, 1)), 0, nv + 1); ph = np.arange(nu + 1) * 2 * math.pi / nu; R = 1 + g.uniform(-rough, rough, (nv + 1, nu + 1)); R[:, -1] = R[:, 0]; R[-1] = R[-1, 0]; D = np.stack([np.sin(th)[:, None] * np.cos(ph), np.cos(th)[:, None] * np.ones(nu + 1), np.sin(th)[:, None] * np.sin(ph)], -1); W = c + D * R[..., None] * r; ku = max(round(2 * math.pi * max(r[0], r[2]) / tile / 2) * 2, 2) / nu; kv = max(math.pi * r[1] / tile, .8) / nv
    fold = lambda x: abs((x + 1) % 2 - 1); V, U = [], []
    for a in range(nv):
        for b in range(nu):
            q = [(a, b), (a + 1, b), (a + 1, b + 1), (a, b + 1)]; u0, v0 = b * ku, a * kv; fu = math.floor(u0 + 1e-6); fv = math.floor(v0 + 1e-6)
            for k in (0, 1, 2, 0, 2, 3): y, x = q[k]; V.append(W[y, x]); U.append((fold(min(x * ku, fu + 1)), fold(min(y * kv, fv + 1))))
    n, s = lit(np.array(V)); put(i, V, n, s * light, U, cell)


def limb(i, P, r0, r1, mat="bark", seg=8, rough=.10, seed=1, flare=0.0):
    """A stem through the points P, thinning from r0 to r1, uneven as wood is; flare: how much wider its foot."""
    g = np.random.default_rng(seed); P = np.array(P, float); n = len(P)
    if far(i): seg = max(seg // 2, 3)
    m = (n - 1) * (1 if far(i) else 3 if r0 > .05 else 2) + 1; t = np.linspace(0, n - 1, m); k = np.minimum(t.astype(int), n - 2); f = (t - k)[:, None]; E = np.concatenate([[2 * P[0] - P[1]], P, [2 * P[-1] - P[-2]]]); a, b, c, d = E[k], E[k + 1], E[k + 2], E[k + 3]; C = .5 * (2 * b + (c - a) * f + (2 * a - 5 * b + 4 * c - d) * f ** 2 + (3 * b - a - 3 * c + d) * f ** 3)
    T = unit(np.gradient(C, axis=0)); s = unit(np.cross(T[0], (0, 0, 1) if abs(T[0][2]) < .9 else (1, 0, 0))); rad = r0 + (r1 - r0) * np.linspace(0, 1, m) ** .85; rad = rad * (1 + flare * np.exp(-np.linspace(0, 1, m) * 9)); ph = np.arange(seg) * 2 * math.pi / seg; ridge = g.uniform(-rough, rough, seg); rings, norms = [], []
    for j in range(m): s = unit(s - T[j] * (s @ T[j])); w = np.cross(T[j], s); D = np.cos(ph)[:, None] * s + np.sin(ph)[:, None] * w; rings.append(C[j] + D * (rad[j] * (1 + ridge + g.uniform(-rough, rough, seg) * .35))[:, None]); norms.append(D)
    V, N = [], []
    for j in range(m - 1):
        for q in range(seg): e = (q + 1) % seg; o = ((j, q), (j + 1, q), (j + 1, e), (j, q), (j + 1, e), (j, e)); V += [rings[x][y] for x, y in o]; N += [norms[x][y] for x, y in o]
    V = np.array(V); N = np.array(N); f = np.cross(V[1::3] - V[::3], V[2::3] - V[::3]); turn = np.sum(f * N[::3], 1) < 0; V = V.reshape(-1, 3, 3); N = N.reshape(-1, 3, 3); V[turn] = V[turn][:, ::-1]; N[turn] = N[turn][:, ::-1]; V, N = V.reshape(-1, 3), N.reshape(-1, 3)
    col, ro, me, _ = M[mat] if isinstance(mat, str) else mat; rm = np.array(i.T.to_3x3()); getattr(i, "made", {}).update({len(i.parts): mat if isinstance(mat, str) else "bark"}); i.parts.append((V @ rm.T + np.array(i.T.translation), N @ rm.T, np.tile(col, (len(V), 1)), np.tile((ro, me), (len(V), 1)).astype(float), np.full((len(V), 2), .004)))


def stand(i, p, w, h, cell, turn, lean=0.0, bend=0.0, light=1.0, low=.45, n=3, side=None):
    """What grows up from p: a sheet w wide and h high, its foot at p, turned about the upright, leaning and bending over (radians)."""
    p = np.array(p, float); s = np.array((math.cos(turn), 0, math.sin(turn))); d = np.array((-math.sin(turn), 0, math.cos(turn))); n = 1 if far(i) else n; a = lean; C = [p]
    for k in range(n): C.append(C[-1] + (Y * math.cos(a) + d * math.sin(a)) * h / n); a += bend / n
    V, U, S = [], [], []
    for k in range(n):
        for x, y in ((-1, 0), (1, 0), (1, 1), (-1, 0), (1, 1), (-1, 1)): V.append(C[k + y] + s * x * w / 2); U.append((x * .5 + .5, (k + y) / n)); S.append(light * (low + (1.08 - low) * min((k + y) / n * 1.5, 1)))
    put(i, V, np.tile(Y * .9 + d * .35 + (0 if side is None else np.array(side, float)), (len(V), 1)), S, U, cell)


def frond(i, foot, turn, long, wide, rise, fall, light=1.0, cell="areca", n=7, vee=.35):
    """A palm's leaf: a folded sheet along an arch from foot, rising and then hanging."""
    d = np.array((math.cos(turn), 0, math.sin(turn))); s = np.array((-math.sin(turn), 0, math.cos(turn))); n = 3 if far(i) else n; a = rise; P = [np.array(foot, float)]
    for k in range(n): P.append(P[-1] + (d * math.cos(a) + Y * math.sin(a)) * long / n); a -= fall / n * (.5 + k / n)
    T = unit(np.gradient(np.array(P), axis=0)); up = np.cross(s, T); up = up * np.sign(up[:, 1:2] + 1e-6); V, N, S, U = [], [], [], []
    for k in range(n):
        for o in (-1, 1):
            e = lambda j, x: P[j] + x * o * s * wide / 2 - up[j] * abs(x) * wide / 2 * vee
            for j, x in ((k, 0), (k, 1), (k + 1, 1), (k, 0), (k + 1, 1), (k + 1, 0)): V.append(e(j, x)); N.append(up[j] + o * s * .45 * vee + Y * .35); S.append(light * (.62 + .42 * (.3 + .7 * j / n)) * (1.0 if x else .9)); U.append((.5 + o * x * .5, j / n))
    put(i, V, N, S, U, cell)


def leaf(i, foot, turn, long, wide, lean, cell="taro", light=1.0, stalk=0.0, stem="leaf_dark"):
    """One big leaf on its stalk, held slantwise."""
    foot = np.array(foot, float); d = np.array((math.cos(turn), 0, math.sin(turn))); s = np.array((-math.sin(turn), 0, math.cos(turn))); top = foot + Y * stalk + d * stalk * .28
    if stalk and not far(i): limb(i, [foot, foot + Y * stalk * .6 + d * stalk * .08, top], .009, .005, stem, 4, .02)
    a = lean; h = d * math.cos(a) + Y * math.sin(a); h2 = d * math.cos(a - .55) + Y * math.sin(a - .55); q0 = top - h * long * .32; q1 = top + h * long * .22; q2 = q1 + h2 * long * .46; n = np.cross(s, h); n *= np.sign(n[1]) or 1; V, U = [], []; C = [q0, q1, q2]; w = [(0, 0), (.5, .54), (1, 1)]
    for k in range(2):
        for o in (-1, 1):
            for j, x in ((k, 0), (k, 1), (k + 1, 1), (k, 0), (k + 1, 1), (k + 1, 0)): V.append(C[j] + s * o * x * wide / 2 + n * x * wide * .10); U.append((.5 + o * x * .5, w[j][1]))
    put(i, V, np.tile(n + Y * .3, (len(V), 1)), np.full(len(V), light), U, cell)


def litter(i, r, seed, n=4):
    if far(i): return
    g = np.random.default_rng(seed)
    for k in range(n): a = k * 6.283 / n + g.uniform(-.4, .4); q = g.uniform(.3, .8) * r; h = g.uniform(.45, .7) * r; t = g.uniform(0, 6.28); s = np.array((math.cos(t), 0, math.sin(t))) * h; d = np.array((-math.sin(t), 0, math.cos(t))) * h; p = np.array((math.cos(a) * q, .012 + .004 * k, math.sin(a) * q)); put(i, [p - s - d, p + s - d, p + s + d, p - s - d, p + s + d, p - s + d], np.tile(Y, (6, 1)), np.full(6, .9), [(0, 0), (1, 0), (1, 1), (0, 0), (1, 1), (0, 1)], "litter")


def heap(i, cl, lit, size, cells, seed, dens, flat=.78, core=.62, edge=None, light=1.0, tile=1.5, tilt=.55):
    """A crown of clumps (x, y, z, r): each a dense dark inside, sprays over it and, at the crown's rim, twigs that stand out."""
    g = np.random.default_rng(seed)
    for k, (x, y, z, r) in enumerate(cl):
        c = np.array((x, y, z)); lump(i, c, (r * core, r * core * flat, r * core), lit, seed + k, light=.62 * light, nu=8 if r > .5 else 6, nv=4 if r > .5 else 3, tile=tile); n = max(int(r * r * dens), 10); D = unit(g.normal(0, 1, (n, 3))); D[:, 1] = np.where((D[:, 1] < -.55) & (g.random(n) < .6), -D[:, 1], D[:, 1]); cards(i, c + D * g.uniform(.72, 1.0, (n, 1)) * (r, r * flat, r), size, cells, lit, seed * 31 + k, c - (0, r * .3, 0), tilt, light)
        if edge and not far(i):
            e = max(int(n * .30), 4); D = unit(g.normal(0, 1, (e, 3)) + unit(c - lit.mid) * 1.1); cards(i, c + D * (r, r * flat, r) * 1.04, size * .95, edge, lit, seed * 57 + k, c, 1.2, light * 1.06, puff=.10)


# ================================================================ trees
@module("tree_camphor")   # 樟樹: a street tree, 7 m, its crown in heaps on rising limbs
def tree_camphor(i):
    g = np.random.default_rng(31); limb(i, [(0, -.06, 0), (.04, .8, .02), (.0, 1.7, .06), (.08, 2.6, .0), (.04, 3.5, .06), (.10, 4.8, .02)], .165, .06, seg=12, flare=.55, seed=2); cl = []
    for k in range(5): a = k * 1.257 + .3; limb(i, [(math.cos(a) * .36, -.05, math.sin(a) * .36), (math.cos(a) * .20, .10, math.sin(a) * .20), (math.cos(a) * .09, .42, math.sin(a) * .09)], .055, .05, seg=6, seed=k)
    for k in range(7):
        a = k * .8976 + g.uniform(-.22, .22); r = g.uniform(1.25, 1.95); h = g.uniform(4.0, 5.0); q = np.array((math.cos(a), 0, math.sin(a))); s = np.array((-math.sin(a), 0, math.cos(a))) * g.uniform(-.25, .25); y0 = 2.2 + .14 * k; limb(i, [(.05, y0, .02), q * r * .35 + s + (0, y0 + .65, 0), q * r * .72 + s * .6 + (0, h - .35, 0), q * r + (0, h + .1, 0)], .062, .018, seg=7, seed=10 + k); cl.append((*(q * r + (0, h + .28, 0)), g.uniform(.82, 1.12))); e = q * r * .72 + s * .6 + (0, h - .35, 0)
        for o in (-1, 1): z = np.array((-math.sin(a), 0, math.cos(a))) * o; limb(i, [e, e + z * .4 + (0, .30, 0), e + z * .75 + (0, .42, 0) + q * .2], .024, .008, seg=5, seed=30 + k)
    cl += [(.1, 6.05, .0, 1.12), (-.75, 5.55, .62, .95), (.82, 5.62, -.42, .95), (.05, 4.75, .05, 1.0)]; heap(i, cl, Lit((0, 4.7, 0), (2.9, 2.2, 2.9)), .92, ("camphor", "camphor", "camphor2"), 90, 20, edge=("twig", "fringe", "camphor2")); litter(i, .62, 3, 3)


@module("tree_camphor_dot")   # the same tree from 230 m on: the avenues stand there by the hundred
def tree_camphor_dot(i):
    i.simple = True; lit = Lit((0, 4.7, 0), (2.9, 2.2, 2.9)); limb(i, [(0, -.05, 0), (.08, 3.6, .02)], .16, .09, seg=6); cl = [(1.35, 4.6, .3, 1.3), (.2, 4.7, 1.45, 1.3), (-1.3, 4.6, .4, 1.3), (-.4, 4.6, -1.35, 1.3), (.9, 4.9, -1.0, 1.2), (.05, 5.9, .0, 1.35)]
    for k, (x, y, z, r) in enumerate(cl): lump(i, (x, y, z), (r * .66, r * .55, r * .66), lit, k, light=.80, nu=6, nv=3, tile=2.6); cards(i, [(x * 1.2, y - .25, z * 1.2), (x * 1.25 - z * .4, y + .25, z * 1.25 + x * .4), (x * .8, y + r * .55, z * .8), (x * 1.1 + z * .5, y, z * 1.1 - x * .5)], 2.0, ("camphor", "banyan"), lit, 300 + k, (0, 4.4, 0), thin=1)


@module("tree_slim")   # a younger tree, 5 m, still tied to its stakes
def tree_slim(i):
    limb(i, [(0, -.05, 0), (.03, 1.1, .02), (-.02, 2.2, .0), (.03, 3.2, .02), (0, 4.4, 0)], .065, .02, seg=9, flare=.35, seed=4); cl = [(.0, 4.55, .0, .68), (.50, 3.95, .28, .58), (-.50, 3.85, -.22, .60), (.12, 3.45, -.55, .54), (-.17, 3.35, .55, .54), (.0, 3.9, .0, .58)]
    for k, (x, y, z, r) in enumerate(cl[1:5]): limb(i, [(0, y - 1.05, 0), (x * .45, y - .62, z * .45), (x * .85, y - .15, z * .85), (x, y + .15, z)], .026, .007, seg=6, seed=k)
    heap(i, cl, Lit((0, 3.9, 0), (1.15, 1.35, 1.15), .55), .60, ("camphor2", "camphor2", "camphor"), 130, 42, core=.55, edge=("twig", "fringe"), light=1.12, tile=1.1); P = [(math.cos(a) * .55, math.sin(a) * .55) for a in (0, 2.09, 4.19)]; [i.rod((x, 0, z), (x * .22, 1.75, z * .22), .026, "bamboo", 8, 0) for x, z in P]
    i.lathe([(.095, 1.58), (.115, 1.60), (.118, 1.66), (.112, 1.72), (.095, 1.74)], ((.33, .25, .13), .95, 0, None), seg=12); litter(i, .55, 5, 3)


@module("palm")   # a royal palm of the riverside and the station squares, 9 m
def palm(i):
    g = np.random.default_rng(41); st = ((.30, .29, .26), .9, 0, None); Z = np.linspace(0, 6.8, 7 if far(i) else 20); w = np.interp(Z, (0, .3, 1.2, 3.2, 5.6, 6.8), (.29, .245, .20, .235, .20, .155)); prof = []
    for k, (y, r) in enumerate(zip(Z, w)): prof += [(r, y)] if far(i) else [(r * 1.015, y), (r * .985, y + .012), (r * .99, y + .20)]
    i.lathe([(a, min(b, 6.8)) for a, b in prof[:-2] or prof] + [(0, 6.8)], st, seg=11, smooth=70); i.lathe([(.150, 6.75), (.175, 6.95), (.165, 7.3), (.12, 7.9), (.05, 8.2), (0, 8.2)], ((.085, .17, .040), .5, 0, None), seg=16, smooth=70); [i.lathe([(.29 + .02 * math.sin(k), .0), (.27, .05), (0, .06)], "bark", seg=12) for k in range(1)]
    for k in range(17): a = k * 2.399; z = k / 16; frond(i, (math.cos(a) * .05, 7.75 + .35 * z, math.sin(a) * .05), a, g.uniform(2.5, 2.95), 1.25, -.15 + 1.45 * z + g.uniform(-.1, .1), 1.35 + .6 * z, g.uniform(.85, 1.1) * (.80 + .3 * z))
    i.rod((0, 8.1, 0), (.05, 9.3, .02), .022, "leaf_light", 6, 0)


@module("banyan")   # 6 m high: knotted trunks, hanging roots, a wide dark crown
def banyan(i):
    g = np.random.default_rng(17); cl = []
    for k in range(8): a = k * .785; limb(i, [(math.cos(a) * .72, -.08, math.sin(a) * .72), (math.cos(a) * .42, .22, math.sin(a) * .42), (math.cos(a + .2) * .26, .9, math.sin(a + .2) * .26), (math.cos(a + .6) * .20, 1.7, math.sin(a + .6) * .20), (math.cos(a + 1) * .30, 2.7, math.sin(a + 1) * .30)], .13, .13, seg=7, rough=.16, seed=k)
    for k in range(9):
        a = k * .698 + g.uniform(-.2, .2); r = g.uniform(1.7, 2.7); h = g.uniform(3.6, 4.7); q = np.array((math.cos(a), 0, math.sin(a))); s = np.array((-q[2], 0, q[0])) * g.uniform(-.4, .4); limb(i, [q * .22 + (0, 2.2, 0), q * r * .42 + s + (0, 3.0, 0), q * r * .75 + s * .5 + (0, h - .4, 0), q * r + (0, h, 0)], .10, .03, seg=8, rough=.14, seed=20 + k); cl.append((*(q * r + (0, h + .25, 0)), g.uniform(1.0, 1.35)))
    cl += [(0, 5.25, 0, 1.45), (.85, 4.95, -.75, 1.15), (-.85, 5.05, .65, 1.15)]; heap(i, cl, Lit((0, 4.3, 0), (3.9, 2.3, 3.9), .46, 1.08), .98, ("banyan",), 60, 18, .66, core=.66, edge=("banyan", "fringe", "twig"), tile=1.7)
    for k in range(22 if not far(i) else 6):   # the roots it lets down, in bunches; some have reached the ground
        a = g.uniform(0, 6.28); r = g.uniform(.6, 2.3); x, z = math.cos(a) * r, math.sin(a) * r; y1 = -.05 if k < 4 else g.uniform(1.3, 2.8)
        for j in range(1 if far(i) else 3): u, v = g.normal(0, .05, 2); limb(i, [(x, 3.7, z), (x + u * .5, (3.7 + y1) / 2, z + v * .5), (x + u, y1 + (g.uniform(0, .5) if y1 > 0 else 0), z + v)], .020 if y1 < 0 else .009, .012 if y1 < 0 else .004, "bark", 5, .05, k * 3 + j)
    litter(i, 1.5, 9, 5)


@module("tree_roof")   # a small tree that found its place on a ledge or a roof
def tree_roof(i):
    limb(i, [(0, -.05, 0), (.08, .55, .1), (.02, 1.05, .3), (.15, 1.6, .5)], .055, .018, seg=8, flare=.6, seed=3); cl = [(.15, 1.72, .5, .52), (-.42, 1.42, .5, .42), (.62, 1.32, .35, .42), (.1, 1.2, .9, .38)]; [limb(i, [(0, 0, 0), (math.cos(a) * .12, -.02, abs(math.sin(a)) * .12), (math.cos(a) * .3, -.05, abs(math.sin(a)) * .3)], .022, .008, seg=5) for a in (.3, 1.4, 2.7)]
    for k, (x, y, z, r) in enumerate(cl): limb(i, [(.05, .95, .25), (.05 + (x - .05) * .5, (y + 1.0) / 2 - .06, .25 + (z - .25) * .5), (x, y, z)], .020, .007, seg=5, seed=k)
    heap(i, cl, Lit((.1, 1.3, .5), (1.15, .85, 1.0)), .46, ("banyan", "camphor2"), 30, 74, core=.42, edge=("fringe", "twig"), tile=.9)


# ================================================================ hedges, bushes, creepers, weeds
def sheet(i, o, a, b, n, lit, cell, light, nu, nv, tile, seed, swell=.03):
    """A clipped face: a grid of leaves from o along a and b (vectors), uneven by swell along n."""
    g = np.random.default_rng(seed); o, a, b, n = (np.array(q, float) for q in (o, a, b, n)); nu, nv = (max(nu // 2, 1), max(nv // 2, 1)) if far(i) else (nu, nv); La, Lb = np.linalg.norm(a), np.linalg.norm(b); ku, kv = max(round(La / tile * 2) / 2, .5) , max(Lb / tile, .3); nu = max(nu, math.ceil(ku)); nv = max(nv, math.ceil(kv)); W = [[o + a * x / nu + b * y / nv + n * g.uniform(-swell, swell) for x in range(nu + 1)] for y in range(nv + 1)]; fold = lambda q: abs((q + 1) % 2 - 1); V, U = [], []
    for y in range(nv):
        for x in range(nu):
            fu, fv = math.floor(x * ku / nu + 1e-6), math.floor(y * kv / nv + 1e-6)
            for p, q in ((0, 0), (1, 0), (1, 1), (0, 0), (1, 1), (0, 1)): V.append(W[y + q][x + p]); U.append((fold(min((x + p) * ku / nu, fu + 1)), fold(min((y + q) * kv / nv, fv + 1))))
    nn, s = lit(np.array(V), np.tile(n, (len(V), 1))); put(i, V, nn, s * light, U, cell)


@module("hedge")   # a clipped hedge, 2 m
def hedge(i):
    g = np.random.default_rng(43); lit = lambda V, own=None: (unit((own if own is not None else 0) + np.c_[V[:, 0] * .15, np.full(len(V), .45), V[:, 2] * 1.2]), .55 + .50 * np.clip(V[:, 1] / .8, 0, 1) ** .8); X, H, D = 1.0, .80, .29
    for q, l in ((.045, .42), (0, 1.0)):   # a dark layer within, the leaves without
        x, h, d = X - q, H - q, D - q
        for s in (-1, 1): sheet(i, (-x, .03, s * d), (2 * x, 0, 0), (0, h - .03, 0), (0, 0, s), lit, "hedge", l, 8, 3, .72, 5 + s); sheet(i, (s * x, .03, -d), (0, 0, 2 * d), (0, h - .03, 0), (s, 0, 0), lit, "hedge", l, 2, 3, .72, 8 + s)
        sheet(i, (-x, h, -d), (2 * x, 0, 0), (0, 0, 2 * d), (0, 1, 0), lit, "hedge", l * 1.05, 8, 2, .72, 11)
    P = np.r_[np.c_[g.uniform(-.98, .98, 26), np.full(26, .80), g.uniform(-.28, .28, 26)], np.c_[g.uniform(-.98, .98, 22), g.uniform(.25, .78, 22), np.where(np.arange(22) % 2, .30, -.30)], [(s * 1.0, y, z) for s in (-1, 1) for y, z in ((.3, .1), (.6, -.12), (.72, .15), (.2, .29), (.5, .29), (.2, -.29), (.5, -.29))]]; cards(i, P, .34, ("fringe", "camphor2"), lit, 9, (0, .3, 0), .9, 1.05, thin=4)
    [limb(i, [(x, -.03, 0), (x + .02, .2, .01), (x + .04, .5, .03)], .018, .010, seg=5) for x in np.linspace(-.85, .85, 6)]


def planter(i, w=1.3): i.box(w, .50, .62, "tiles_grey", (0, .25, 0), bevel=.01, segs=1); i.box(w - .10, .02, .52, "soil", (0, .50, 0), bevel=0)


@module("bush")   # a planter of white tile with a bush, 1.3 m
def bush(i):
    planter(i); lit = Lit((0, .72, 0), (.85, .60, .52), .5); heap(i, [(-.36, .82, 0, .36), (.02, .90, .02, .42), (.40, .80, -.02, .34)], lit, .30, ("camphor2", "camphor", "fringe"), 50, 190, .9, .62, ("fringe",), tile=.62); [limb(i, [(x, .48, 0), (x + .02, .7, .02), (x, .95, 0)], .016, .008, seg=5) for x in (-.36, .02, .40)]; g = np.random.default_rng(2); [stand(i, (x, .5, z), .34, .20, "weed", t, .1, .3, .9) for x, z, t in ((-.45, .2, .2), (.12, .22, -.3), (.46, .16, .5), (-.1, -.22, 3.0))]


@module("bush_bloom")   # the same with a bougainvillea
def bush_bloom(i):
    planter(i); lit = Lit((0, .75, 0), (.9, .75, .6), .55); heap(i, [(-.34, .86, 0, .36), (.06, 1.02, .02, .42), (.42, .84, -.02, .34)], lit, .46, ("bougain", "bougain", "camphor2"), 53, 95, .95, .55, ("bougain", "twig"), tile=.62); [limb(i, [(x, .48, 0), (x * .8, .75, .03), (x * 1.1, 1.05, 0)], .020, .008, seg=5) for x in (-.30, .04, .38)]


@module("bush_taro")   # and one of elephant's ears and ferns, as damp corners have them
def bush_taro(i):
    planter(i); g = np.random.default_rng(4)
    for k in range(13): a = k * 2.4 + g.uniform(-.3, .3); r = g.uniform(.02, .20); leaf(i, (g.uniform(-.42, .42), .50, math.sin(a) * r), a, g.uniform(.34, .52), g.uniform(.28, .40), g.uniform(-.5, .35), light=g.uniform(.75, 1.2), stalk=g.uniform(.25, .72))
    [stand(i, (x, .50, z), .62, .42, "fern", t, .15, .5, .95) for x, z, t in ((-.42, .10, .2), (.05, .16, -.2), (.45, .08, .3), (-.2, -.14, 2.9), (.3, -.14, 3.4))]


def creeper(i, w, drop, cell, seed, lit, light=1.0, z0=.0):
    """Strands over an edge: a mound on it and sheets that hang from it, one before the other."""
    g = np.random.default_rng(seed); S_ = ((-.10, .52, 1.0), (.27, .46, .74), (-.36, .34, .60), (.12, .40, .50), (-.12, .74, .34), (.40, .26, .42), (.02, .96, .22))   # middle, width, length of each hanging sheet: no straight curtain
    S_ = [S_[k] for k in ((0, 1, 2, 6) if far(i) or w < .7 else range(7))]; n = len(S_)
    for k in range(n):
        W = w * S_[k][1]; x0 = w * S_[k][0] - W / 2; L = drop * S_[k][2] * g.uniform(.92, 1.06); z = z0 + .035 + .022 * k; m = 1 if far(i) else 2 if L < .6 * drop else 3; c = max(int(round(W / max(L, .5))), 1); V, U = [], []; flip = k % 2; ys = np.linspace(0, 1, m + 1); wave = g.uniform(-.03, .03, (m + 1, c + 1))
        for q in range(c):
            for j in range(m):
                for x, y in ((0, 0), (1, 0), (1, 1), (0, 0), (1, 1), (0, 1)): t = ys[j + y]; V.append((x0 + (q + x) * W / c, .08 - L * t, z + .05 * math.sin(min(t * 3, 1) * 1.57) + wave[j + y][q + x])); U.append(((1 - x if (q + flip) % 2 else x), 1 - t))
        V = np.array(V); put(i, V, np.tile((0, .45, 1.0), (len(V), 1)), light * (.62 + .46 * k / max(n - 1, 1)) * (1.06 - .22 * (.08 - V[:, 1]) / drop), U, cell)


@module("vine")   # hanging over a parapet or from a roof: 1.8 m wide, 1.6 down
def vine(i):
    lit = Lit((0, -.1, -.05), (1.1, .45, .34), .6); creeper(i, 1.8, 1.6, "creeper", 9, lit); g = np.random.default_rng(9); P = np.c_[np.linspace(-.86, .86, 26), g.uniform(-.02, .20, 26), g.uniform(-.10, .12, 26)]; cards(i, P, .42, ("creeper", "camphor2", "fringe"), lit, 7, (0, -.5, -.3), .6); [limb(i, [(x, .06, -.08), (x + .06, .12, .05), (x + .10, -.4, .08), (x + .04, -.9, .07)], .009, .004, seg=4) for x in (-.6, -.1, .45)]


@module("vine_bloom")   # a bougainvillea pouring over a parapet, 1.8 m wide
def vine_bloom(i):
    lit = Lit((0, -.2, -.1), (1.15, .75, .55), .58); creeper(i, 1.7, .95, "creeper", 19, lit, .85); g = np.random.default_rng(19); n = 52; P = np.c_[g.uniform(-.88, .88, n), .22 - np.abs(g.normal(0, .38, n)), np.zeros(n)]; P[:, 2] = .10 + .16 * np.sin(np.clip((.25 - P[:, 1]) * 2.2, 0, 1.57)) + g.uniform(-.06, .06, n); cards(i, P, .44, ("bougain", "bougain", "bougain", "camphor2"), lit, 21, (0, -.3, -.6), .55, 1.05); [limb(i, [(x, .02, -.1), (x + .1, .16, .06), (x + .2, -.2, .16)], .014, .006, seg=5) for x in (-.6, .1)]


@module("weeds")   # weeds along the foot of a wall, 1.2 m
def weeds(i):
    g = np.random.default_rng(17)
    for k, x in enumerate(np.linspace(-.52, .52, 7)): c = ("weed", "grass", "weed", "fern", "grass", "weed", "grass")[k]; h = {"weed": .52, "grass": .36, "fern": .30}[c] * g.uniform(.7, 1.2); [stand(i, (x + g.uniform(-.05, .05), -.01, .07 + .05 * j), h * 1.05, h, c, g.uniform(-.5, .5), .08 + .10 * j, .35, g.uniform(.85, 1.1), side=(0, .2, .3)) for j in range(1 if far(i) else 2)]


@module("grass_tuft")   # a tuft of long grass, knee high
def grass_tuft(i): g = np.random.default_rng(3); [stand(i, (math.cos(a) * .06, -.03, math.sin(a) * .06), .62, .50 * g.uniform(.8, 1.15), "grass", a + 1.57, .10, .35, g.uniform(.9, 1.1), .40, 2) for a in (np.arange(3) * 2.094 if not far(i) else (0, 1.57))]


@module("grass_mat")   # a rough patch of lawn gone wild, 1.3 m across, ankle high
def grass_mat(i):
    g = np.random.default_rng(5)
    for k in range(11 if not far(i) else 5):
        a = k * 2.399; r = .60 * math.sqrt((k + .5) / 11); h = g.uniform(.15, .30); t = g.uniform(0, 3.14); q = g.uniform(.8, 1.1); [stand(i, (math.cos(a) * r, -.035, math.sin(a) * r), h * g.uniform(1.3, 1.7), h, "grass" if k % 5 else "weed", t + 1.57 * j, g.uniform(-.08, .08), .2, q, .55, 1) for j in range(2)]


@module("fern_tuft")   # ferns at the foot of a rock or a wall, 0.9 m across
def fern_tuft(i): g = np.random.default_rng(6); [stand(i, (0, -.03, 0), .95, .62, "fern", a, .30, .65, g.uniform(.85, 1.1), .45) for a in (np.arange(5) * 1.257 if not far(i) else (0, 1.57, 3.9))]


@module("taro_tuft")   # elephant's ears growing wild by a ditch or under trees, 1.1 m
def taro_tuft(i): g = np.random.default_rng(8); [leaf(i, (math.cos(a) * .08, -.03, math.sin(a) * .08), a, s * 1.15, s * .95, l, light=q, stalk=h) for a, s, l, h, q in ((k * 2.399, g.uniform(.42, .72), g.uniform(-.5, .2), g.uniform(.35, .95), g.uniform(.75, 1.15)) for k in range(9))]


@module("scrub")   # the hillside's undergrowth: a wild bush among ferns and grass, 1.8 m high
def scrub(i):
    lit = Lit((0, .7, 0), (1.35, 1.2, 1.35), .42); cl = [(.05, 1.15, 0, .62), (-.62, .75, .25, .52), (.60, .70, -.22, .55), (.12, .62, .62, .46), (-.1, .60, -.62, .48)]; heap(i, cl, lit, .66, ("camphor", "banyan", "camphor2"), 71, 34, .85, .60, ("fringe", "twig"), tile=1.0); [limb(i, [(0, -.1, 0), (x * .5, y * .5, z * .5), (x, y, z)], .028, .010, seg=5, seed=k) for k, (x, y, z, r) in enumerate(cl)]
    [stand(i, (math.cos(a) * .85, -.05, math.sin(a) * .85), .85, .60, c, a - 1.57, .25, .5, .95) for a, c in ((.4, "fern"), (1.7, "grass"), (2.9, "fern"), (4.0, "grass"), (5.2, "fern"))]


# ================================================================ pots
def pot(i, at, q, h, mat):
    x, y, z = at; i.lathe([(q * .70, 0), (q * .74, .012), (q * .98, h * .82), (q * 1.00, h * .84), (q * 1.12, h * .85), (q * 1.14, h * .98), (q * 1.10, h), (q * .97, h), (q * .94, h * .9), (0, h * .9)], mat, (x, y, z), seg=11); i.lathe([(q * .93, h * .905), (0, h * .93)], "soil", (x, y, z), seg=12)


def plant(i, kind, at, q, seed):
    """What grows in a pot whose earth is at `at` and q wide."""
    g = np.random.default_rng(seed); x, y, z = at; o = np.array(at, float); t = g.uniform(0, 6.28)
    if kind == "round": lit = Lit(o + (0, .02, 0), (.30, .28, .30), .5); lump(i, o + (0, .10, 0), (.15, .11, .15), lit, seed, "round", .6, 6, 3, tile=.5); D = unit(g.normal(0, 1, (12, 3))); D[:, 1] = np.abs(D[:, 1]) * .8; cards(i, o + (0, .07, 0) + D * (.19, .17, .19), .27, ("round",), lit, seed, o - (0, .1, 0), .45, thin=2); [i.blob(.035, .025, .035, "bloom", tuple(o + (math.cos(a) * .10, .27 + .02 * math.sin(a * 3), math.sin(a) * .10)), nu=6, nv=4) for a in np.arange(0, 6, 1.6)] if not far(i) else None
    elif kind == "blade": [stand(i, o - (0, .02, 0), .50, g.uniform(.55, .72), "blade", t + k * 1.047, .02, .03, 1.0, .6, 1) for k in range(3 if not far(i) else 2)]
    elif kind == "tree": H = g.uniform(.45, .72); limb(i, [o - (0, .03, 0), o + (.02, H * .5, .01), o + (.03, H, 0)], .014, .009, seg=6); lit = Lit(o + (.03, H + .05, 0), (.32, .32, .32), .5); heap(i, [(x + .03, y + H + .12, z, .24)], lit, .30, ("camphor2", "fringe"), seed, 330, .95, .55, ("fringe",), tile=.5); [i.blob(.045, .042, .045, "fruit_o", tuple(o + (.03 + math.cos(a) * .20, H + .10 + .10 * math.sin(a * 2.3), math.sin(a) * .20)), nu=8, nv=6) for a in np.arange(0, 6.2, .8)] if not far(i) and seed % 2 else None
    elif kind == "fern": [stand(i, o - (0, .02, 0), .66, .46, "fern", t + k * 1.257, .25, .6, g.uniform(.9, 1.1), .55) for k in range(5 if not far(i) else 2)]
    elif kind == "areca": [frond(i, o + (math.cos(a) * .03, 0, math.sin(a) * .03), a, g.uniform(.65, .95), .36, 1.35 - .10 * (k % 4), 1.3, g.uniform(.95, 1.2), n=4) for k, a in ((k, k * 2.399 + t) for k in range(8))]
    elif kind == "taro": [leaf(i, o + (math.cos(a) * .03, -.02, math.sin(a) * .03), a, g.uniform(.24, .36), g.uniform(.19, .28), g.uniform(-.5, .3), light=g.uniform(.8, 1.2), stalk=g.uniform(.15, .48)) for a in np.arange(8) * 2.399 + t]
    elif kind == "bloom": lit = Lit(o + (0, .22, 0), (.36, .36, .36), .55); limb(i, [o, o + (.02, .15, 0), o + (0, .32, 0)], .012, .008, seg=5); heap(i, [(x, y + .34, z, .24)], lit, .34, ("bougain",), seed, 260, 1, .5, ("bougain",), tile=.5)
    elif kind == "grass": [stand(i, o - (0, .02, 0), .42, g.uniform(.24, .34), "grass", t + k * 1.047, .05, .3, 1.05, .5, 2) for k in range(3)]


KINDS = ("round", "blade", "tree", "fern", "areca", "taro", "bloom", "grass"); GLAZE = {"blue": ((.030, .075, .16), .22, 0, None), "jade": ((.05, .14, .10), .22, 0, None), "brown": ((.085, .042, .022), .30, 0, None), "white": ((.55, .54, .50), .35, 0, None)}


def pots(i, at, seed, kinds):
    g = np.random.default_rng(seed)
    for k, (x, y, z) in enumerate(at):
        kind = kinds[k % len(kinds)]; q = {"areca": .15, "tree": .145, "taro": .14}.get(kind, g.uniform(.10, .135)); h = q * g.uniform(1.45, 1.9); mat = ("pot", GLAZE["blue"], "pot_dark", "pot", GLAZE["jade"], GLAZE["brown"], GLAZE["white"])[int(g.integers(0, 7))]; pot(i, (x, y, z), q, h, mat); plant(i, kind, (x, y + h * .92, z), q, seed * 7 + k)
        if g.random() < .5: i.lathe([(q * 1.0, 0), (q * 1.22, .025), (q * 1.18, .028), (0, .012)], mat, (x, y, z), seg=9)


@module("pots_row")
def pots_row(i): pots(i, [(-.85, 0, .0), (-.52, 0, .08), (-.16, 0, -.02), (.18, 0, .10), (.52, 0, 0), (.86, 0, .06)], 11, ("tree", "round", "blade", "fern", "areca", "bloom"))


@module("pots_corner")
def pots_corner(i): pots(i, [(-.25, 0, .0), (.10, 0, .22), (.32, 0, -.06), (-.05, .0, -.24)], 5, ("taro", "round", "blade", "areca")); i.box(.52, .24, .34, "foam", (.05, .12, .56), bevel=.012, segs=1); i.box(.46, .02, .28, "soil", (.05, .235, .56), bevel=0); [stand(i, (x, .23, z), .26, .24, "weed" if k % 2 else "grass", t, .05, .3, 1.1, .55, 2) for k, (x, z, t) in enumerate(((-.12, .50, .2), (.0, .60, -.3), (.10, .50, .4), (.21, .61, 0), (-.04, .55, 1.7)))]


@module("pots_sill")   # along a balcony's or a cage's floor, 1.5 m
def pots_sill(i): pots(i, [(-.62, 0, 0), (-.34, 0, .03), (-.04, 0, -.02), (.28, 0, .02), (.60, 0, 0)], 21, ("round", "fern", "bloom", "blade", "round")); lit = Lit((0, .1, -.1), (.8, .5, .4), .6); i.at(-.34, .19, .07); creeper(i, .34, .46, "creeper", 23, lit, z0=.02); i.at()


@module("tree_pot")   # a small tree in a big glazed pot, by a gate
def tree_pot(i):
    i.lathe([(.20, 0), (.215, .015), (.30, .10), (.335, .24), (.33, .36), (.30, .455), (.33, .48), (.33, .50), (.27, .505), (.255, .44), (0, .44)], GLAZE["jade"], seg=26, smooth=70); i.lathe([(.26, .445), (.1, .47), (0, .475)], "soil", seg=14); [limb(i, [(math.cos(a) * .035, .40, math.sin(a) * .035), (math.cos(a + 1.2) * .03, .80, math.sin(a + 1.2) * .03), (math.cos(a + 2.6) * .028, 1.2, math.sin(a + 2.6) * .028), (math.cos(a + 3.5) * .05, 1.62, math.sin(a + 3.5) * .05)], .026, .018, seg=7, seed=int(a)) for a in (0, 2.09, 4.19)]
    lit = Lit((0, 1.68, 0), (.66, .56, .66), .5); heap(i, [(.0, 1.95, .0, .36), (.27, 1.66, .13, .29), (-.28, 1.63, -.1, .30), (.0, 1.55, .27, .26), (.02, 1.60, -.27, .26)], lit, .34, ("banyan", "camphor2"), 170, 165, .85, .58, ("fringe", "twig"), tile=.6); [stand(i, (math.cos(a) * .16, .45, math.sin(a) * .16), .24, .14, "weed", a, .1, .2, .9) for a in (.5, 2.4, 4.4)]


# ---- what grows in parts that take their own colour stands beside them as a part of its own (StreetKit.WITH)
@module("cage_deep_green")
def cage_deep_green(i): pots(i, [(-.62, -.17, .38), (-.30, -.17, .30), (.02, -.17, .42)], 3, ("round", "taro", "blade")); lit = Lit((0, -.1, .4), (1, .5, .3), .6); i.at(-.30, .02, .38); creeper(i, .34, .48, "creeper", 29, lit, z0=.02); i.at()


@module("veg_bed_green")   # cabbages, spring onions, tomatoes on their canes
def veg_bed_green(i):
    g = np.random.default_rng(61)
    for r in range(8):
        z = -1.72 + r * .49
        for k in range(4):
            x = -.54 + k * .36 + g.uniform(-.04, .04); kind = 0 if r < 4 else (1 if r < 6 else 2); o = (x, .25, z)
            if kind == 0: [leaf(i, (x + math.cos(a) * .05, .27, z + math.sin(a) * .05), a, .22, .21, l, "taro", q) for a, l, q in ((j * 1.05 + r, g.uniform(.1, .8), g.uniform(1.0, 1.4)) for j in range(6 if not far(i) else 3))]
            elif kind == 1: [stand(i, o, .26, g.uniform(.28, .38), "grass", a, .03, .15, 1.15, .7, 2) for a in ((.4, 1.9) if not far(i) else (.4,))]
            elif k % 2 == 0: lit = Lit((x, .75, z), (.3, .6, .3), .55); cards(i, np.c_[x + g.normal(0, .06, 9), np.linspace(.35, 1.2, 9), z + g.normal(0, .06, 9)], .30, ("camphor2", "weed", "fringe"), lit, r * 4 + k, (x, .6, z), .6, thin=2)


@module("wood_crown")   # a piece of the woods on a hill as one sees it from the town: a tree's crown and the darkness under it, 6 m across
def wood_crown(i):
    i.simple = True; g = np.random.default_rng(77); lit = Lit((0, 2.4, 0), (3.6, 3.4, 3.6), .34, 1.12); lump(i, (.3, 2.1, -.2), (1.95, 1.95, 1.95), lit, 1, light=.62, nu=6, nv=3, tile=3.4); lump(i, (-1.3, 1.5, 1.2), (1.3, 1.2, 1.3), lit, 2, light=.6, nu=6, nv=3, tile=3.4)
    P = [(math.cos(a) * r, y, math.sin(a) * r) for a, r, y in ((.2, 2.3, 2.5), (1.2, 2.5, 1.9), (2.3, 2.7, 2.3), (3.3, 2.3, 2.7), (4.3, 2.4, 2.0), (5.3, 2.3, 2.6), (.8, 1.4, 3.9), (2.9, 1.3, 3.7), (4.9, 1.2, 4.1), (0, .1, 4.5), (.7, 2.5, .8), (1.75, 2.6, .7), (2.8, 2.7, .9), (3.8, 2.5, .8), (4.8, 2.6, .7), (5.8, 2.5, .9))]; cards(i, P, 2.7, ("camphor", "banyan", "camphor2"), lit, 5, (0, 1.2, 0), .35, thin=1)


# ================================================================ indoors
def parlour_palm(i, at, high, seed, stems=4, spread=.10):
    """An areca palm in a pot, as offices and malls have them: some thin stems, their leaves arching out at different heights."""
    g = np.random.default_rng(seed); x, y, z = at; t = g.uniform(0, 6.28)
    for k in range(stems):
        a = t + k * 6.283 / stems; h = high * g.uniform(.30, .52); p = np.array((x + math.cos(a) * spread * .4, y, z + math.sin(a) * spread * .4)); q = p + (math.cos(a) * spread * .7, h, math.sin(a) * spread * .7); limb(i, [p, (p + q) / 2 + (0, .02, 0), q], .013, .008, ((.16, .19, .06), .5, 0, None), 6, .04, seed + k)
        for j in range(5): b = a + (j - 2) * 1.15 + g.uniform(-.25, .25); L = high * g.uniform(.36, .50); frond(i, q - (0, .03 * j, 0), b, L, .34 + .10 * high / 1.6, 1.38 - .13 * j, 1.25 + .1 * j, g.uniform(.85, 1.15), n=6, vee=.30)


@module("office_plant")   # an areca palm in a white pot: .9 x 1.7
def office_plant(i): i.lathe([(0, 0), (.15, 0), (.158, .012), (.205, .35), (.205, .362), (.188, .362), (.175, .33), (0, .33)], ((.62, .62, .60), .3, 0, None), seg=20); i.lathe([(.178, .325), (0, .34)], "soil", seg=12); parlour_palm(i, (0, .33, 0), 1.30, 34)


@module("mall_planter_green")   # in the mall's square planter
def mall_planter_green(i): parlour_palm(i, (0, .69, 0), 1.75, 24, 5, .16); [stand(i, (math.cos(a) * .15, .67, math.sin(a) * .15), .50, .34, "fern", a + 1.57, .45, .7, 1.0, .5) for a in np.arange(5) * 1.257]


@module("mall_bench_green")   # in the planter between the mall's seats
def mall_bench_green(i):
    for k, (x, z, h) in enumerate(((-.42, .02, 1.45), (.45, .06, 1.6))): parlour_palm(i, (x, .60, z), h, 50 + k, 4)
    [leaf(i, (.02 + math.cos(a) * .06, .58, -.02 + math.sin(a) * .06), a, s, s * .8, .2, light=q, stalk=h) for a, s, h, q in ((k * 2.399, .30 + .02 * (k % 4), .20 + .05 * (k % 5), .85 + .1 * (k % 3)) for k in range(8))]; [stand(i, (x, .58, z), .46, .28, "fern", t, .4, .7, 1.0, .5) for k, (x, z, t) in enumerate(((-.62, -.24, .3), (-.15, .26, -.4), (.18, -.28, .5), (.62, -.22, -.2), (.60, .26, .9), (-.60, .27, 2.0)))]
