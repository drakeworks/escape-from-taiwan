"""The coast's parts (WP-208): an old street's brick fronts, a fort's turrets and gun, boats, breakwaters, what lies about a quay.
As modules.py: metres; fronts look along +z; boats lie along x, the bow at +x, y 0 their waterline."""
import math
import numpy as np
from modules import module, FAR, bar, tri, M, K, W
M.update({"washstone": ((.40, .37, .31), .90, 0, None), "washstone_d": ((.27, .25, .21), .92, 0, None), "oldbrick": ((.30, .095, .055), .90, 0, None), "fortred": ((.36, .055, .030), .88, 0, None), "hullblue": ((.035, .12, .30), .50, 0, None), "metroblue": ((.035, .17, .42), .45, 0, None), "hullwhite": ((.62, .62, .58), .50, 0, None),
    "hullred": ((.28, .045, .035), .80, 0, None), "hullgreen": ((.03, .20, .14), .5, 0, None), "deckpaint": ((.10, .19, .15), .80, 0, None), "net_g": ((.035, .16, .10), .95, 0, None), "net_b": ((.03, .08, .15), .95, 0, None), "float_o": ((.62, .17, .02), .55, 0, None), "drift": ((.24, .20, .155), .95, 0, None), "weed": ((.02, .055, .015), .95, 0, None), "boot": ((.012, .013, .015), .6, 0, None), "lampglass": ((.80, .82, .74), .10, 0, None), "sailcloth": ((.47, .44, .37), .95, 0, None), "gumboot": ((.66, .66, .61), .45, 0, None), "gumsole": ((.30, .26, .17), .8, 0, None), "holddark": ((.016, .015, .013), .95, 0, None), "wishpaper": ((.80, .52, .20), .85, 0, None), "wishred": ((.52, .05, .035), .85, 0, None)})


# ================================================================ an old street's brick houses
@module("win_old")   # a tall timber window of 1920, 1.0 x 1.9, a brick arch and stone keystone over it, a stone sill
def win_old(i):
    w, h, f = 1.0, 1.9, .055
    for a, b in (((-w / 2, f / 2, -.10), (w / 2, f / 2, -.10)), ((-w / 2, h - f / 2, -.10), (w / 2, h - f / 2, -.10)), ((-w / 2, 1.32, -.10), (w / 2, 1.32, -.10))): bar(i, a, b, f, "wood_dark")
    [bar(i, (x, 0, -.10), (x, h, -.10), f, "wood_dark") for x in (-w / 2 + f / 2, 0, w / 2 - f / 2)]; [bar(i, (x, .05, -.095), (x, h - .05, -.095), .026, "wood_dark") for x in (-.245, .245)]; [bar(i, (-w / 2, y, -.095), (w / 2, y, -.095), .026, "wood_dark") for y in (.45, .88, 1.62)]
    i.box(.44, 1.26, .006, "pane", (-.245, .68, -.105), bevel=0); i.box(.44, 1.26, .006, "pane2", (.245, .68, -.105), bevel=0); i.box(.92, .48, .006, "frost", (0, 1.60, -.105), bevel=0); i.box(.40, 1.20, .004, "curtain", (-.26, .68, -.112), bevel=0)
    i.box(w + .34, .10, .17, "washstone", (0, -.05, .045), bevel=.012, segs=1); [i.box(.12, .14, .10, "washstone", (s * .46, -.16, .03), bevel=.01, segs=1) for s in (-1, 1)]
    n = 6 if FAR(i) else 13; R = .92; cy = h + .07 - math.sqrt(R * R - .25)      # a flat arch of bricks on end
    for k in range(n): a = math.radians(90 + 33 * (1 - 2 * (k + .5) / n)); i.box(66 / 57.3 * R / n * .86, .23, .07, "oldbrick", (math.cos(a) * (R + .115), cy + math.sin(a) * (R + .115), .018), (0, 0, math.degrees(a) - 90), .004, 1)
    i.slab([(-.075, 0), (.075, 0), (.11, .33), (-.11, .33)], .13, "washstone", "z", (0, h + .055, .035), bevel=.01, segs=1); [i.box(.13, h + .08, .05, "washstone", (s * (w / 2 + .075), h / 2, .012), bevel=.006, segs=1) for s in (-1, 1)]


@module("gable_old")   # a parapet's pediment in washed stone, 4.2 m wide, 2.3 high: scrolls, urns, a plaque with the family's shop name
def gable_old(i):
    S = "washstone"; D = "washstone_d"; T = .24
    half = [(2.10, 0), (2.10, .62), (1.62, .62)] + [(1.62 - .30 * math.sin(t), .62 + .42 * (1 - math.cos(t))) for t in np.linspace(.2, 1.57, 5)] + [(1.05, 1.04), (1.05, 1.30)] + [(1.02 * math.cos(t), 1.30 + .62 * math.sin(t)) for t in np.linspace(.12, 1.571, 8)]
    i.slab([(x, y) for x, y in half] + [(-x, y) for x, y in half[::-1][1:]], T, S, "z", bevel=0 if FAR(i) else .018, segs=1)
    i.tube([(x, y + .02, .10) for x, y in half[2:]] , .055, S, 6); i.tube([(-x, y + .02, .10) for x, y in half[2:]], .055, S, 6); i.box(4.36, .13, .40, S, (0, .06, .02), bevel=.02, segs=1); i.box(4.30, .06, .34, D, (0, .155, .02), bevel=0)
    i.box(2.02, .74, .05, D, (0, .82, .125), bevel=.012, segs=1); i.sticker("oldname", 1.84, .58, 300, lambda p: (p.fill((.60, .55, .44)), p.rect(6, 6, p.w - 12, p.h - 12, (.46, .41, .32)), p.rect(11, 11, p.w - 22, p.h - 22, (.63, .58, .47)), p.text("記 源 泰 林", p.w / 2, p.h / 2, 44, (.20, .13, .09), font="SignKai")), (0, .82, .152), (0, 0, 0), .9)
    i.lathe([(.27, 0), (.31, .03), (.22, .055), (.20, .02), (0, .02)], S, (0, 1.50, .11), (90, 0, 0), 16); i.blob(.20, .20, .10, D, (0, 1.50, .15), p=2, nu=10, nv=6)
    for a in range(0 if FAR(i) else 8): i.blob(.15, .10, .07, S, (math.cos(a * .785) * .19, 1.50 + math.sin(a * .785) * .19, .15), (0, 0, a * 45), nu=7, nv=4)      # a flower
    for s in (-1, 1):
        i.arc(.17, -100, 200, .045, S, (s * 1.36, .80, .13), (0, 0 if s > 0 else 180, 0), 10, 5); [i.blob(.18, .11, .07, S, (s * (1.32 + .16 * k), .42 - .05 * math.sin(k * 1.4), .13), (0, 0, s * 20 * k), nu=7, nv=4) for k in range(4)]
        i.box(.46, .16, .46, S, (s * 1.88, .70, 0), bevel=.02, segs=1); i.lathe([(.10, .78), (.13, .82), (.07, .90), (.19, 1.08), (.20, 1.18), (.10, 1.27), (.12, 1.31), (.05, 1.38), (.07, 1.46), (0, 1.54)], S, (s * 1.88, 0, 0), seg=12)
    i.lathe([(.09, 1.90), (.13, 1.95), (.06, 2.02), (.15, 2.14), (.10, 2.26), (0, 2.36)], S, (0, 0, 0), seg=12)


@module("baluster_old")   # 1 m of a parapet of green glazed balusters between stone rails, 0.9 high
def baluster_old(i):
    [i.box(1.0, h, .26, "washstone", (0, y, 0), bevel=.012, segs=1) for y, h in ((.07, .14), (.83, .14))]; [i.lathe([(.045, .14), (.075, .20), (.085, .32), (.045, .45), (.085, .58), (.075, .70), (.045, .76)], "tile_g", (-.40 + k * .20, 0, 0), seg=8) for k in range(5)]


# ================================================================ Fort San Domingo
@module("bartizan")   # a watch turret on a corner, 1.7 across, its foot at y 0 on a corbel, slits, a cap
def bartizan(i):
    F = "fortred"; i.lathe([(.12, -1.30), (.38, -1.0), (.62, -.55), (.86, -.12), (.92, 0), (.92, .16), (.82, .20), (.82, 1.95), (.95, 2.02), (.95, 2.20), (0, 2.20)], F, seg=16, smooth=30); i.lathe([(.98, 2.20), (1.0, 2.28), (.60, 2.62), (.20, 2.90), (.10, 3.02), (.13, 3.12), (0, 3.22)], "washstone_d", seg=16, smooth=50); [i.box(.16, .62, .10, "inside", (math.cos(a) * .80, 1.12, math.sin(a) * .80), (0, 90 - math.degrees(a), 0), 0) for a in np.arange(.39, 6.4, .785)]


@module("cannon")   # an iron gun of the Jiaqing years on its timber bed, 2.6 m
def cannon(i):
    i.lathe([(0, -.16), (.06, -.13), (.05, -.06), (.17, 0), (.20, .05), (.19, .50), (.21, .52), (.21, .58), (.18, .60), (.165, 1.25), (.185, 1.27), (.185, 1.32), (.16, 1.34), (.125, 2.05), (.16, 2.14), (.16, 2.22), (.07, 2.24), (.07, 2.0), (0, 2.0)], "iron", (-.95, .62, 0), (0, 0, -84), 16)
    i.rod((-.02, .70, -.34), (-.02, .70, .34), .06, "iron", 10, 0); [i.slab([(-.95, 0), (.75, 0), (.75, .30), (.35, .66), (-.25, .66), (-.55, .42), (-.95, .34)], .11, "wood_dark", "z", (0, .08, s * .27), bevel=.012, segs=1) for s in (-1, 1)]; [i.box(.14, .12, .64, "wood_dark", (x, .16, 0), bevel=.01, segs=1) for x in (-.8, 0, .6)]; i.box(2.2, .10, 1.0, "stone_g", (-.1, .03, 0), bevel=.02, segs=1)


@module("flag")   # a flag on a white staff, 7.2 m, hanging in folds: the copy's own colour
def flag(i):
    i.rod((0, 0, 0), (0, 7.2, 0), .045, "white", 8, 0, .028); i.blob(.13, .13, .13, "goldleaf", (0, 7.24, 0), nu=8, nv=6); i.box(.42, .20, .42, "washstone", (0, .10, 0), bevel=.02, segs=1); i.rod((.05, 5.0, 0), (.05, 7.05, 0), .006, "rope", 4, 0); X = np.linspace(0, 1, 8); Y = np.linspace(0, 1, 5)
    def q(u, v): return (.05 + 1.45 * u * (1 - .10 * v), 7.0 - 1.05 * v - .62 * u ** 1.4 - .10 * math.sin(u * 5) * v, .16 * math.sin(u * 8.5 + v * 1.4) * (.25 + u))
    for a, b in zip(X, X[1:]):
        for c, d in zip(Y, Y[1:]):
            for P in ((q(a, c), q(b, c), q(b, d)), (q(a, c), q(b, d), q(a, d))): cloth(i, P, "tint_cloth")


def cloth(i, P, mat):
    """A piece of cloth or a sail: seen from both sides."""
    P = [np.array(p, float) for p in P]; n = np.cross(P[1] - P[0], P[2] - P[0]); n /= max(np.linalg.norm(n), 1e-9); col, ro, me, _ = M[mat]; rm = np.array(i.T.to_3x3()); of = np.array(i.T.translation)
    for s, Q in ((1, P), (-1, P[::-1])): i.parts.append(([rm @ (p + n * s * .004) + of for p in Q], [rm @ (n * s)] * 3, [col] * 3, [(ro, me)] * 3, [(.004, .004)] * 3))


# ================================================================ boats
def loft(i, X, prof, mats, side=0, smooth=42):
    """A hull's plating: X the stations from the stern; prof(x) its outline from the keel up [(x, y, half-beam)...]; mats a paint for each strake.
    side 0: both; 1 or -1: that side only."""
    import bmesh
    R = [prof(x) for x in X]
    for s in ((1, -1) if side == 0 else (side,)):
        for k, m in enumerate(mats):
            bm = bmesh.new(); A = [bm.verts.new((r[k][0], r[k][1], s * r[k][2])) for r in R]; B = [bm.verts.new((r[k + 1][0], r[k + 1][1], s * r[k + 1][2])) for r in R]
            for j in range(len(R) - 1):
                q = [A[j], A[j + 1], B[j + 1], B[j]]; bm.faces.new(q)
            face(i, bm, m, (0, .3, s), smooth)


def face(i, bm, mat, out, smooth=42):
    """Keeps an open sheet, its faces turned towards `out`, lit smoothly along it."""
    col, ro, me, _ = M[mat]; rm = np.array(i.T.to_3x3()); of = np.array(i.T.translation); out = np.array(out, float); bm.normal_update()
    for f in bm.faces:
        if np.array(f.normal[:]) @ out < 0: f.normal_flip()
    bm.normal_update(); V, N = [], []
    for f in bm.faces:
        fn = np.array(f.normal[:]); L = f.loops
        for a, b, c in ((0, 1, 2), (0, 2, 3)):
            P = [np.array(L[t].vert.co[:]) for t in (a, b, c)]
            if np.linalg.norm(np.cross(P[1] - P[0], P[2] - P[0])) < 1e-9: continue
            for t, p in zip((a, b, c), P): n = np.array(L[t].vert.normal[:]); n = n if n @ fn > math.cos(math.radians(smooth)) else fn; V.append(rm @ p + of); N.append(rm @ n)
    bm.free(); i.parts.append((V, N, [col] * len(V), [(ro, me)] * len(V), [(.004, .004)] * len(V)))


def sheet(i, P, mat, up=(0, 1, 0)):
    """A flat piece with corners P (four), seen from above."""
    import bmesh
    bm = bmesh.new(); bm.faces.new([bm.verts.new(p) for p in P]); face(i, bm, mat, up)


def beam_at(x, L, B, stern=.84, bow=.52):
    """Half the breadth at x of a hull L long, B broad: a transom, full amidships, a sharp bow."""
    t = (x + L / 2) / L; return B / 2 * ((stern + (1 - stern) * math.sin(min(t / .35, 1) * math.pi / 2)) if t < .35 else 1. if t < bow else max(1 - ((t - bow) / (1 - bow)) ** 2.2, .012))


def bulbs_row(i, x0, x1, y, z, n, sag=.10):
    """The squid lamps: glass pears under a wire."""
    X = np.linspace(x0, x1, n); f = lambda x: y - sag * 4 * ((x - x0) / (x1 - x0)) * (1 - (x - x0) / (x1 - x0)); i.tube([(x, f(x), z) for x in np.linspace(x0, x1, 9)], .014, "cable", 5)
    for x in X: i.cyl(.045, .09, "zinc", (x, f(x) - .05, z), seg=8, bevel=0); i.lathe([(0, -.34), (.07, -.31), (.105, -.23), (.095, -.15), (.045, -.09)], "lampglass", (x, f(x), z), seg=8 if not FAR(i) else 6)


def ring_buoy(i, at, r=(0, 0, 0)): i.arc(.26, 0, 360, .055, "float_o", at, r, 15, 6)


def tyre_fender(i, at): i.lathe([(.17, -.09), (.27, -.095), (.30, -.05), (.30, .05), (.27, .095), (.17, .09), (.155, 0), (.17, -.09)], "tyre", at, (90, 0, 0), 14)


HOLD = (2.48, 4.12, .78)      # the squid boat's hold: its mouth's x from .. to, its half width


@module("hatch_cover")   # the hold's cover, 1.80 x 1.70: boards in a frame, two rings, two beams laid across it and lashed down; its foot on the coaming
def hatch_cover(i):
    [i.box(1.72, .045, .200, "wood_dark" if k % 3 == 1 else "drift", (0, .035, -.735 + k * .210), (0, 0, 0), .006, 1) for k in range(8)]; [i.box(.09, .05, 1.70, "wood_dark", (x, .075, 0), bevel=.008, segs=1) for x in (-.78, .78)]
    [i.arc(.055, 0, 360, .009, "iron", (x, .070, .02), (80, 0, 0), 14, 5) for x in (-.45, .45)]


@module("hatch_beams")   # what keeps it shut: two beams across the cover, lashed to the coaming, a net weight on top
def hatch_beams(i):
    [i.box(.13, .11, 2.06, "wood", (x, .055, .02 * s), (0, 4 * s, 0), .012, 1) for x, s in ((-.42, 1), (.40, -1))]
    [[i.tube([(x - .09, -.02, z), (x - .08, .125, z + .01), (x + .08, .125, z - .01), (x + .09, -.02, z)], .014, "rope", 5) for z in (e * .84 - .03, e * .84, e * .84 + .03)] for x in (-.42, .40) for e in (-1, 1)]
    i.tube([(-.42, .13, -.80), (-.20, .10, -.3), (.05, .06, .1), (.25, .11, .5), (.40, .13, .82)], .014, "rope", 5); i.lathe([(0, 0), (.13, 0), (.15, .05), (.15, .20), (.12, .25), (.03, .27), (.03, .32), (0, .33)], "iron", (.02, .05, -.42), seg=14)


@module("boots_four")   # four pairs of a fisherman's white rubber boots, set out in a row, 1.5 m along x, toes to +z; the last pair is a small one
def boots_four(i):
    for k in range(4):
        q = .86 if k == 3 else 1.0
        for s in (-1, 1):
            a = (4 * s, -2, 3)[k % 3] + 5 * s; i.at(-.57 + .38 * k + s * .068 * q, 0, (.012 * k * s), 0, a, 0)
            i.blob(.100 * q, .085 * q, .270 * q, "gumboot", (0, .045 * q, .055 * q), p=2.6, nu=12, nv=7); i.box(.094 * q, .022, .262 * q, "gumsole", (0, .011, .055 * q), bevel=.008, segs=1)
            i.lathe([(.046 * q, .035 * q), (.047 * q, .12 * q), (.056 * q, .24 * q), (.062 * q, .315 * q), (.066 * q, .325 * q), (.057 * q, .325 * q), (.050 * q, .22 * q), (0, .20 * q)], "gumboot", (0, 0, -.030 * q), (-3 - 2 * (k == 1), 0, 2 * s), 14)
    i.at()


@module("bowls_four")   # a board with four bowls of rice gone cold, chopsticks laid across them, 1.0 x .3
def bowls_four(i):
    i.box(1.02, .022, .30, "drift", (0, .011, 0), bevel=.004, segs=1); g = np.random.default_rng(5)
    for k in range(4):
        x = -.375 + .25 * k; i.lathe([(.030, .022), (.033, .034), (.055, .052), (.066, .078), (.069, .084), (.063, .084), (.050, .060), (0, .050)], "porc_w", (x, 0, .01), seg=16); i.blob(.118, .046, .118, "rice", (x, .080, .01), rough=.006, seed=k, nu=12, nv=6)
        [i.rod((x - .10, .0905, .015 + d + .012 * k), (x + .10, .0905, .022 + d * 1.6 - .010 * k), .0035, "wood_pale", 5, 0) for d in (-.005, .007)]


@module("shroud")   # somebody sewn into sailcloth and bound with rope, 1.78 m along x, the head to +x
def shroud(i):
    from modules_air import ring_loft      # that file uses this one
    ring_loft(i, [(-.89, .10, .05, .10), (-.84, .11, .085, .14), (-.66, .115, .105, .17), (-.42, .115, .110, .19), (-.10, .135, .130, .235), (.16, .145, .140, .255), (.40, .150, .145, .262), (.54, .135, .120, .19), (.62, .130, .115, .15), (.76, .130, .125, .145), (.86, .105, .085, .10), (.895, .09, .03, .05)], "sailcloth", 10 if FAR(i) else 18, 65)
    for x, ry, rz, y in ((-.70, .112, .168, .115), (-.36, .118, .200, .115), (.02, .142, .250, .135), (.36, .156, .270, .150), (.60, .124, .160, .130)):
        n = 8 if FAR(i) else 18; [i.tube([(x + d + .008 * math.sin(3 * t), y + ry * math.sin(t), rz * math.cos(t)) for t in np.linspace(0, 6.283, n)], .010, "rope", 4) for d in (-.012, .012)]
    i.tube([(-.70, .228, .0), (-.36, .235, .012), (.02, .280, -.008), (.36, .308, .006), (.60, .256, 0)], .009, "rope", 4)


@module("rope_coil")   # forty metres of new rope in a coil, tied, its price tag on: .62 across, .27 high
def rope_coil(i):
    n = 3 if FAR(i) else 6
    [i.arc(.225 + .045 * (c % 2) + .012 * math.sin(2.1 * k), 0, 360, .024, "rope", (.008 * math.sin(k * 1.7), .025 + k * .044 * (6 / n) * .98, .008 * math.cos(k * 2.3)), (90, 0, 0), 26, 6) for k in range(n) for c in range(2)]
    [i.tube([(.17 * math.cos(a), .0, .17 * math.sin(a)), (.165 * math.cos(a), .27, .165 * math.sin(a)), (.315 * math.cos(a), .275, .315 * math.sin(a)), (.325 * math.cos(a), .0, .325 * math.sin(a))], .008, "float_o", 5) for a in (.4, 2.5, 4.6)]
    i.tube([(.26, .05, .10), (.42, .03, .20), (.55, .025, .05), (.68, .025, .12)], .024, "rope", 6); i.box(.075, .002, .045, "card", (-.24, .286, .10), (0, 24, 4), 0)


@module("water_lantern")   # 水燈: a paper house on a float, sent out on the water to light the way for the dead; its walls let the light through: .30 x .40 x .24
def water_lantern(i):
    i.box(.36, .045, .28, "foam", (0, .022, 0), bevel=.008, segs=1); i.box(.30, .010, .22, "wood_pale", (0, .050, 0), bevel=0)
    [i.box(.012, .19, .012, "wishred", (x, .15, z), bevel=0) for x in (-.125, .125) for z in (-.085, .085)]; [i.box(.26, .012, .012, "wishred", (0, y, z), bevel=0) for y in (.062, .24) for z in (-.085, .085)]; [i.box(.012, .012, .17, "wishred", (x, y, 0), bevel=0) for y in (.062, .24) for x in (-.125, .125)]
    for s in (-1, 1): i.box(.36, .006, .17, "wishred", (0, .295, s * .072), (s * 38, 0, 0), 0); i.tube([(s * .18, .345, 0), (s * .205, .360, 0), (s * .215, .385, 0)], .008, "goldleaf", 5)
    i.rod((-.18, .345, 0), (.18, .345, 0), .009, "goldleaf", 6, 0); [i.box(.05, .10, .002, "goldleaf", (x, .15, .0925), bevel=0) for x in (-.07, .07)]


@module("squid_boat")   # a Keelung squid boat, 22 m: origin amidships, y 0 the box hull's waterline, the deck at 1.46 (the Golden Harvest's own measures)
def squid_boat(i):
    L, B = 21.0, 5.4; hb = lambda x: beam_at(min(x, 11.0), 22.0, B); rise = lambda x: 1.55 * max((x - 1.5) / 9.5, 0) ** 2.0 + .22 * max((-x - 7) / 4, 0) ** 2
    def prof(x):
        t = max((x - 4) / 7, 0); k = -1.0 + 1.1 * t ** 2.2; b = hb(x); rk = lambda y: x + .42 * max(y - k, 0) * t ** 1.5; top = rise(x)
        return [(x, k, .10 * (1 - t)), (rk(-.35), max(-.45, k + .05), b * (.80 - .45 * t)), (rk(.05), max(.0, k + .1), b * (.93 - .36 * t)), (rk(.16), max(.14, k + .14), b * (.95 - .34 * t)), (rk(.95), .98 + top * .5, b * (.99 - .17 * t)), (rk(1.2), 1.18 + top * .7, b * (1.0 - .11 * t)), (rk(1.46), 1.46 + top, b)]
    X = list(np.linspace(-11, 4, 7)) + list(np.linspace(5.2, 10.98, 7)); loft(i, X, prof, ["hullred", "hullred", "boot", "hullblue", "hullwhite", "hullblue"])
    # The transom, the deck, the bulwarks (gap for the plank on +z at x -1.0 .. 0.4)
    P = prof(-11.0); [sheet(i, [(-11, P[k][1], -P[k][2]), (-11, P[k][1], P[k][2]), (-11, P[k + 1][1], P[k + 1][2]), (-11, P[k + 1][1], -P[k + 1][2])], m, (-1, 0, 0)) for k, m in enumerate(["hullred", "hullred", "boot", "hullblue", "hullwhite", "hullblue"])]
    deck = np.unique(np.r_[np.linspace(-11, 8.4, 12), HOLD[0], HOLD[1]]); D = lambda a, b, za, zb, zc, zd: sheet(i, [(a, 1.465, za), (b, 1.465, zb), (b, 1.465, zc), (a, 1.465, zd)], "deckpaint")
    for a, b in zip(deck, deck[1:]):
        if a < HOLD[0] - .01 or b > HOLD[1] + .01: D(a, b, -hb(a) + .02, -hb(b) + .02, hb(b) - .02, hb(a) - .02)
        else: D(a, b, -hb(a) + .02, -hb(b) + .02, -HOLD[2], -HOLD[2]); D(a, b, HOLD[2], HOLD[2], hb(b) - .02, hb(a) - .02)      # beside the hold's mouth (WP-210: it is a real hole, its cover a part of its own)
    fd = np.linspace(6.6, 11.0, 6); [sheet(i, [(a + .5 * (a > 9), 1.52 + rise(a) * .92, -hb(a) * .97), (b + .5 * (b > 9), 1.52 + rise(b) * .92, -hb(b) * .97), (b + .5 * (b > 9), 1.52 + rise(b) * .92, hb(b) * .97), (a + .5 * (a > 9), 1.52 + rise(a) * .92, hb(a) * .97)], "deckpaint") for a, b in zip(fd, fd[1:])]
    y0 = 1.465; y1 = 1.52 + rise(6.6) * .92; sheet(i, [(6.6, y0, -hb(6.6)), (6.6, y0, hb(6.6)), (6.6, y1, hb(6.6)), (6.6, y1, -hb(6.6))], "hullwhite", (-1, 0, 0)); i.box(.05, .50, .62, "wood_dark", (6.575, 1.72, 0), bevel=0)
    def wall(x): t = max((x - 4) / 7, 0); q = x + .62 * t ** 1.5; return [(q, 1.46 + rise(x), hb(x)), (q + .10 * t, 1.94 + rise(x) * 1.10, hb(x) * 1.012 + .06 * t), (q + .13 * t, 2.08 + rise(x) * 1.12, hb(x) * 1.02 + .07 * t)]
    def inner(x): return [(a, b, max(c - .09, .004)) for a, b, c in wall(x)]
    segs = {-1: [np.r_[np.linspace(-11, 4, 7), np.linspace(5.2, 10.98, 7)]], 1: [np.linspace(-11, -1.0, 5), np.r_[.4, 2.2, 4, np.linspace(5.2, 10.98, 7)]]}
    for s, runs in segs.items():
        for r in runs:
            loft(i, r, wall, ["hullwhite", "hullblue"], s); loft(i, r[::-1], inner, ["deckpaint", "deckpaint"], s)
            i.tube([(wall(x)[2][0], wall(x)[2][1] + .02, s * (wall(x)[2][2] - .045)) for x in r], .075, "hullwhite", 6, flat=.6)
            for x in np.arange(r[0] + .5, min(r[-1], 6.4), 1.25): i.box(.05, .60, .16, "hullwhite", (x, 1.76, s * (hb(x) - .15)), (s * 9, 0, 0), 0)
    sheet(i, [(-11, 1.46, -hb(-11)), (-11, 1.46, hb(-11)), (-11.05, 2.10, hb(-11)), (-11.05, 2.10, -hb(-11))], "hullwhite", (-1, 0, 0)); i.box(.10, .12, 4.6, "hullwhite", (-11.02, 2.12, 0), bevel=.02, segs=1); [i.tube([(prof(x)[4][0], prof(x)[4][1] + .04, s * (prof(x)[4][2] + .035)) for x in X], .055, "boot", 5) for s in (-1, 1)]
    # The wheelhouse: x -7.7 .. -3.3, a second storey set back, windows round the front
    i.box(4.4, 2.35, 3.4, "hullwhite", (-5.5, 2.64, 0), bevel=.05, segs=1); i.box(4.9, .10, 4.0, "hullwhite", (-5.4, 3.86, 0), bevel=.03, segs=1); i.box(4.42, .16, 3.42, "hullblue", (-5.5, 1.62, 0), bevel=0); i.box(2.3, 1.55, 2.7, "hullwhite", (-5.0, 4.68, 0), bevel=.05, segs=1); i.box(2.9, .09, 3.2, "hullblue", (-4.85, 5.50, 0), bevel=.03, segs=1)
    for z in (-1.02, -.34, .34, 1.02): i.box(.03, .62, .56, "pane", (-3.845, 4.92, z), bevel=0); i.box(.02, .72, .66, "frame_dark", (-3.85, 4.92, z), bevel=0)
    for s in (-1, 1): [(i.box(.62, .55, .03, "pane", (x, 4.92, s * 1.355), bevel=0), i.box(.72, .65, .02, "frame_dark", (x, 4.92, s * 1.352), bevel=0)) for x in (-5.6, -4.5)]; [(i.cyl(.19, .04, "pane", (x, 2.95, s * 1.70), (90, 0, 0), 14, 0), i.arc(.21, 0, 360, .03, "bronze", (x, 2.95, s * 1.71), n=13, seg=5)) for x in (-6.9, -6.0, -4.2)]; i.box(.70, 1.75, .05, "wood", (-5.1, 2.38, s * 1.70), bevel=0); ring_buoy(i, (-3.75, 3.2, s * 1.74)); i.rod((-7.3, 3.9, s * 1.9), (-7.3, 4.75, s * 1.9), .022, "zinc", 6, 0); i.rod((-6.3, 3.9, s * 1.9), (-6.3, 4.75, s * 1.9), .022, "zinc", 6, 0); i.rod((-7.7, 4.75, s * 1.9), (-6.2, 4.75, s * 1.9), .022, "zinc", 6, 0)
    i.box(.90, 1.75, .05, "hullblue", (-3.29, 2.38, -.7), (0, 90, 0), 0); [i.box(.03, .55, .62, "pane", (-3.285, 3.05, z), bevel=0) for z in (.25, 1.05)]; i.lathe([(.32, 0), (.34, .9), (.30, 1.1), (.24, 1.1), (.24, .9)], "boot", (-7.0, 3.9, 0), seg=14); i.cyl(.345, .28, "hullred", (-7.0, 4.45, 0), seg=14, bevel=0)
    # Radar, aerials, the horn, a flag's staff
    i.rod((-4.7, 5.5, 0), (-4.7, 7.6, 0), .05, "white", 8, 0); i.box(.16, .14, 1.5, "white", (-4.7, 7.1, 0), (0, 24, 0), .04, 1); i.blob(.46, .30, .46, "white", (-5.4, 5.75, .7), p=2.6, nu=12, nv=7); [i.rod((x, 5.5, z), (x + .1, 5.5 + h, z), .012, "white", 5, 0) for x, z, h in ((-5.9, 1.0, 2.6), (-5.9, -1.0, 3.1), (-4.0, 1.2, 1.8))]
    # Masts fore and aft, stays, the lamps in two rows from the one to the other
    for x, h in ((1.0, 9.6), (8.2, 6.2)): i.rod((x, 1.46 + rise(x), 0), (x, h, 0), .11, "white", 10, 0, .06); i.box(.10, .10, 3.4, "white", (x, 4.45 if x < 5 else 4.9, 0), bevel=0)
    for z in (-1.9, 1.9): i.rod((-7.6, 3.9, z), (-7.6, 5.2, z), .035, "white", 6, 0)
    for s in (-1, 1): bulbs_row(i, -9.4, 1.0, 4.55, s * 1.62, 11 if not FAR(i) else 7); bulbs_row(i, 1.0, 8.2, 4.55, s * 1.62, 8 if not FAR(i) else 5, .06); i.tube([(1.0, 9.4, 0), (-10.6, 2.2, s * 2.0)], .012, "cable", 4); i.tube([(1.0, 9.4, 0), (1.6, 2.1, s * 2.62)], .012, "cable", 4)
    i.rod((-9.4, 1.5, -1.62), (-9.4, 4.6, -1.62), .05, "white", 7, 0); i.rod((-9.4, 1.5, 1.62), (-9.4, 4.6, 1.62), .05, "white", 7, 0); i.tube([(1.0, 9.4, 0), (8.2, 6.1, 0), (11.4, 3.5, 0)], .014, "cable", 4)
    # Jigging reels along the rails, a winch, hatches, baskets and nets, fenders
    for x in (-9.6, -8.3, 2.4, 4.0, 5.4):
        for s in (-1, 1):
            if s > 0 and x == 2.4: continue
            i.box(.30, .34, .26, "gasblue", (x, 2.32, s * (hb(x) - .30)), bevel=.02, segs=1); i.cyl(.20, .30, "zinc", (x, 2.42, s * (hb(x) - .02)), (90, 0, 0), 9, 0); i.rod((x, 2.5, s * hb(x)), (x, 2.36, s * (hb(x) + .75)), .018, "zinc", 5, 0); i.cyl(.07, .26, "zinc", (x, 2.36, s * (hb(x) + .75)), (0, 0, 90), 8, 0)
    xa, xb, hz = HOLD; ym, yb = 1.79, -.42      # the hold: a coaming round its mouth, dark boards down to its floor, a ladder
    [i.box(xb - xa + .12, ym - 1.45, .06, "hullwhite", ((xa + xb) / 2, (ym + 1.45) / 2, s * (hz + .03)), bevel=.012, segs=1) for s in (-1, 1)]; [i.box(.06, ym - 1.45, hz * 2, "hullwhite", (x, (ym + 1.45) / 2, 0), bevel=.012, segs=1) for x in (xa - .03, xb + .03)]
    [sheet(i, [(xa, 1.47, s * hz), (xb, 1.47, s * hz), (xb, yb, s * hz), (xa, yb, s * hz)], "holddark", (0, 0, -s)) for s in (-1, 1)]; [sheet(i, [(x, 1.47, -hz), (x, 1.47, hz), (x, yb, hz), (x, yb, -hz)], "holddark", (n, 0, 0)) for x, n in ((xa, 1), (xb, -1))]; sheet(i, [(xa, yb, -hz), (xb, yb, -hz), (xb, yb, hz), (xa, yb, hz)], "holddark")
    [i.rod((xa + .07, yb, z), (xa + .07, ym + .02, z), .022, "iron", 6, 0) for z in (-.20, .20)]; [i.rod((xa + .07, y, -.20), (xa + .07, y, .20), .016, "iron", 6, 0) for y in np.arange(-.15, 1.7, .30)]
    i.cyl(.26, .9, "rust", (-1.6, 1.95, -.9), (90, 0, 0), 12, 0); [i.box(.10, .75, .10, "iron", (-1.6, 1.85, z), bevel=0) for z in (-1.4, -.4)]; i.box(.5, .5, .4, "gasgrey", (-1.6, 1.72, -1.75), bevel=.03, segs=1)
    for k, (x, z) in enumerate(((5.0, -.9), (5.0, -.3), (5.05, .35), (5.6, -.6))): i.box(.58, .30, .42, ("crate_b", "stool_red", "crate_b", "foam")[k], (x, 1.62 + (.31 if k == 3 else 0), z), (0, 8 * k - 9, 0), .015, 1)
    i.blob(1.5, .62, 1.2, "net_g", (1.9, 1.70, -1.55), rough=.05, seed=5, nu=14, nv=7); [i.blob(.20, .16, .16, "float_o", (1.4 + .22 * k, 1.98 - .05 * (k % 2), -1.5 + .14 * (k % 3)), nu=8, nv=5) for k in range(5)]; i.arc(.32, 0, 1000, .035, "rope", (7.4, 1.63 + rise(7.4), .1), (90, 0, 0), 40, 5)
    for x in (-8.8, -4.6, 3.0): tyre_fender(i, (x, 1.02, hb(x) + .14)); tyre_fender(i, (x, 1.02, -hb(x) - .14))
    i.tube([(9.6, 2.35, 1.13), (9.75, 1.55, 1.05), (9.7, 1.25, 1.02)], .05, "iron", 5); i.box(.12, .5, .5, "iron", (9.75, 1.15, 1.05), (0, 20, 12), .02, 1)
    for s in (-1, 1): i.sticker("ctno", 1.9, .30, 170, lambda p: (p.fill((.10, .235, .40)), p.text("CT3-5817", p.w / 2, p.h / 2, 24, W)), (-8.6, .62, s * (hb(-8.6) * .985 + .012)), (0, 0 if s > 0 else 180, 0), .6)


@module("boat_fishing")   # an inshore fishing boat, 11 m: white over blue, a wheelhouse aft, lamps
def boat_fishing(i):
    B = 3.3; hb = lambda x: beam_at(x, 11.0, B, .86, .50); rise = lambda x: .95 * max((x + .5) / 6, 0) ** 2
    def prof(x): t = max((x - 1.5) / 4, 0); b = hb(x); rk = lambda y: x + .45 * (y + .6) * t ** 1.4; top = rise(x); k = -.6 + .55 * t ** 2; return [(x, k, .06), (rk(-.1), max(-.12, k + .05), b * (.84 - .4 * t)), (rk(0), max(.0, k + .1), b * (.90 - .35 * t)), (rk(.5), .52 + top * .5, b * (.98 - .15 * t)), (rk(.8), .80 + top * .8, b), (rk(1.), 1.02 + top, b * 1.02)]
    X = list(np.linspace(-5.5, 1.5, 5)) + list(np.linspace(2.3, 5.48, 6)); mats = ["hullred", "boot", "hullblue", "hullwhite", "tint_metal"]; loft(i, X, prof, mats); P = prof(-5.5); [sheet(i, [(-5.5, P[k][1], -P[k][2]), (-5.5, P[k][1], P[k][2]), (-5.5, P[k + 1][1], P[k + 1][2]), (-5.5, P[k + 1][1], -P[k + 1][2])], m, (-1, 0, 0)) for k, m in enumerate(mats)]
    d = np.linspace(-5.5, 5.2, 8); [sheet(i, [(a, .62 + rise(a) * .8, -hb(a) * .96), (b, .62 + rise(b) * .8, -hb(b) * .96), (b, .62 + rise(b) * .8, hb(b) * .96), (a, .62 + rise(a) * .8, hb(a) * .96)], "deckpaint") for a, b in zip(d, d[1:])]
    for s in (-1, 1): i.tube([(prof(x)[5][0], prof(x)[5][1], s * prof(x)[5][2]) for x in X], .055, "hullwhite", 6)
    i.box(2.3, 1.75, 1.9, "hullwhite", (-2.9, 1.45, 0), bevel=.05, segs=1); i.box(2.7, .08, 2.3, "tint_metal", (-2.8, 2.36, 0), bevel=.02, segs=1); [i.box(.03, .55, .50, "pane", (-1.74, 1.85, z), bevel=0) for z in (-.58, 0, .58)]; [i.box(1.6, .50, .03, "pane", (-2.8, 1.85, s * .955), bevel=0) for s in (-1, 1)]; i.box(.03, 1.45, .62, "wood", (-4.06, 1.40, .2), bevel=0)
    i.rod((-1.9, 2.4, 0), (-1.9, 4.6, 0), .045, "white", 8, 0); i.box(.12, .10, 1.0, "white", (-1.9, 3.9, 0), (0, 30, 0), .02, 1); [i.rod((-3.6, 2.4, z), (-3.6, 4.2 + z * .4, z), .01, "white", 5, 0) for z in (-.8, .8)]; i.rod((3.6, 1.1, 0), (3.6, 3.4, 0), .04, "white", 7, 0); i.tube([(-1.9, 4.5, 0), (3.6, 3.3, 0), (5.7, 2.0, 0)], .010, "cable", 4); bulbs_row(i, -1.9, 3.6, 3.35, 0, 6, .05)
    i.blob(1.1, .42, .9, "net_b", (1.2, .82, .4), rough=.04, seed=8, nu=11, nv=6); [i.blob(.18, .15, .15, "float_o", (.9 + .2 * k, 1.02, .3 + .12 * (k % 2)), nu=7, nv=5) for k in range(4)]; i.box(.56, .30, .40, "crate_b", (.3, .80, -.7), (0, 12, 0), .012, 1); i.box(.56, .30, .40, "foam", (.95, .80, -.72), (0, -6, 0), .012, 1); ring_buoy(i, (-2.0, 1.35, .99)); [tyre_fender(i, (x, .5, s * (hb(x) + .12))) for x in (-4.0, -.6, 2.0) for s in (-1, 1)]
    [i.sticker("ctno2", 1.2, .20, 130, lambda p: (p.fill((.62, .62, .58)), p.text("CT2-3306", p.w / 2, p.h / 2, 18, (.05, .10, .25))), (-4.3, .69, s * (hb(-4.3) * 1.0 + .012)), (0, 0 if s > 0 else 180, 0), .6) for s in (-1, 1)]


@module("boat_small")   # a sampan with an outboard, 6 m, painted inside and out by its owner
def boat_small(i):
    B = 1.9; hb = lambda x: beam_at(x, 6.0, B, .80, .45) if x < 2.95 else .28; rise = lambda x: .50 * max((x + .3) / 3.3, 0) ** 2 + .14 * max((-x - 1.5) / 1.5, 0) ** 2
    def prof(x): b = max(hb(x), .26); top = rise(x); return [(x, -.20 + top * .75, b * .72), (x + .02, .10 + top * .85, b * .92), (x + .05, .34 + top, b), (x + .06, .46 + top, b * 1.02)]
    X = np.linspace(-3, 3, 9); loft(i, X, prof, ["hullred", "tint_metal", "hullwhite"])
    def inn(x): return [(a, b + .02, max(c - .05, .01)) for a, b, c in prof(x)]
    loft(i, X[::-1], inn, ["hullgreen", "hullgreen", "hullgreen"])
    for x, s in ((-3, -1), (3, 1)): P = prof(x); sheet(i, [(P[0][0], P[0][1], -P[0][2]), (P[0][0], P[0][1], P[0][2]), (P[3][0], P[3][1], P[3][2]), (P[3][0], P[3][1], -P[3][2])], "tint_metal", (s, 0, 0)); sheet(i, [(P[0][0] - s * .05, P[0][1], -P[0][2]), (P[0][0] - s * .05, P[0][1], P[0][2]), (P[3][0] - s * .05, P[3][1], P[3][2]), (P[3][0] - s * .05, P[3][1], -P[3][2])], "hullgreen", (-s, 0, 0))
    [sheet(i, [(a, .045 + rise(a) * .75, -hb(a) * .855), (b, .045 + rise(b) * .75, -hb(b) * .855), (b, .045 + rise(b) * .75, hb(b) * .855), (a, .045 + rise(a) * .75, hb(a) * .855)], "drift") for a, b in zip(X, X[1:])]; [i.tube([(x + .06, prof(x)[3][1], s * prof(x)[3][2]) for x in X], .035, "wood", 5) for s in (-1, 1)]; [i.box(.24, .04, 1.62, "wood", (x, .43, 0), bevel=.005, segs=1) for x in (-1.9, -.3, 1.2)]
    i.box(.34, .46, .26, "boot", (-3.18, .92, 0), (0, 0, -8), .05, 2); i.box(.16, .8, .12, "boot", (-3.16, .30, 0), (0, 0, -8), .02, 1); i.rod((-3.0, .86, 0), (-2.3, .98, .12), .018, "black", 6, 0); i.box(.36, .28, .28, "red", (-2.4, .20, .3), bevel=.03, segs=1); i.rod((-1.6, .42, -.62), (2.0, .62, -.45), .022, "wood_pale", 6, 0); i.blob(.7, .22, .6, "net_g", (.5, .13, .1), rough=.03, seed=3, nu=10, nv=5)


@module("ferry")   # the river ferry to Bali, 18 m: a long low cabin, rows of windows, a wheelhouse on the roof, a rail round it
def ferry(i):
    B = 5.4; hb = lambda x: beam_at(x, 18.0, B, .92, .66); rise = lambda x: .75 * max((x - 2) / 7, 0) ** 2
    def prof(x): t = max((x - 4) / 5, 0); b = hb(x); rk = lambda y: x + .4 * (y + .5) * t ** 1.4; top = rise(x); return [(x, -.5 + .35 * t * t, .1), (rk(0), .02, b * (.92 - .4 * t)), (rk(.12), .14, b * (.94 - .36 * t)), (rk(.7), .78 + top * .6, b * (.99 - .12 * t)), (rk(1.), 1.10 + top, b)]
    X = list(np.linspace(-9, 3, 6)) + list(np.linspace(4.2, 8.98, 7)); mats = ["hullred", "boot", "hullblue", "hullwhite"]; loft(i, X, prof, mats); P = prof(-9.0); [sheet(i, [(-9, P[k][1], -P[k][2]), (-9, P[k][1], P[k][2]), (-9, P[k + 1][1], P[k + 1][2]), (-9, P[k + 1][1], -P[k + 1][2])], m, (-1, 0, 0)) for k, m in enumerate(mats)]
    d = np.linspace(-9, 8.6, 10); [sheet(i, [(a, 1.06 + rise(a), -hb(a) * .98), (b, 1.06 + rise(b), -hb(b) * .98), (b, 1.06 + rise(b), hb(b) * .98), (a, 1.06 + rise(a), hb(a) * .98)], "deckpaint") for a, b in zip(d, d[1:])]; [i.tube([(prof(x)[4][0], prof(x)[4][1], s * prof(x)[4][2]) for x in X], .07, "boot", 6) for s in (-1, 1)]
    i.box(11.6, .62, 4.4, "hullwhite", (-1.8, 1.38, 0), bevel=.04, segs=1); i.box(11.6, .34, 4.4, "hullwhite", (-1.8, 2.92, 0), bevel=.04, segs=1); i.box(11.5, 1.10, 4.3, "pane2", (-1.8, 2.20, 0), bevel=0); [i.box(.14, 1.15, .06, "hullwhite", (x, 2.2, s * 2.18), bevel=0) for x in np.linspace(-7.5, 3.9, 9) for s in (-1, 1)]; [i.box(.06, 1.15, .14, "hullwhite", (x, 2.2, z), bevel=0) for x in (-7.58, 3.98) for z in (-2.1, -.8, .8, 2.1)]
    i.box(12.4, .10, 5.0, "hullblue", (-1.7, 3.13, 0), bevel=.02, segs=1); i.box(2.4, 1.6, 2.4, "hullwhite", (2.4, 3.95, 0), bevel=.05, segs=1); i.box(2.8, .08, 2.8, "hullblue", (2.4, 4.80, 0), bevel=.02, segs=1); i.box(.04, .70, 2.1, "pane", (3.61, 4.25, 0), bevel=0); [i.box(1.9, .70, .04, "pane", (2.4, 4.25, s * 1.21), bevel=0) for s in (-1, 1)]
    for s in (-1, 1): [i.rod((x, 3.15, s * 2.35), (x, 4.05, s * 2.35), .022, "white", 6, 0) for x in np.linspace(-7.6, .8, 7)]; [i.rod((-7.6, y, s * 2.35), (.8, y, s * 2.35), .02, "white", 6, 0) for y in (3.6, 4.05)]; [ring_buoy(i, (x, 3.55, s * 2.40)) for x in (-6.2, -3.4, -.6)]; [tyre_fender(i, (x, .72, s * (hb(x) + .12))) for x in (-7, -3, 1, 4.5)]
    [i.box(1.6, .05, .42, "stool_blue", (x, 3.62, z), bevel=.01, segs=1) for x in (-6.4, -4.4, -2.4) for z in (-1.2, 0, 1.2)]; [i.box(1.6, .40, .05, "stool_blue", (x, 3.86, z - .2), bevel=.01, segs=1) for x in (-6.4, -4.4, -2.4) for z in (-1.2, 0, 1.2)]; i.rod((2.0, 4.84, 0), (2.0, 6.6, 0), .04, "white", 7, 0); i.box(.10, .10, 1.0, "white", (2.0, 5.9, 0), (0, 40, 0), .02, 1)
    [i.sticker("ferryname", 3.0, .46, 300, lambda p: (p.fill((.10, .235, .42)), p.text("滬尾二號  淡水 ⇄ 八里", p.w / 2, p.h / 2, 25, W)), (-4.6, 2.92, s * 2.212), (0, 0 if s > 0 else 180, 0), .5) for s in (-1, 1)]


# ================================================================ a quay, a beach
@module("tetrapod")   # 消波塊: a four-footed block of a breakwater, 2.6 m
def tetrapod(i):
    A = [(0, 1, 0)] + [(math.cos(a) * .943, -.333, math.sin(a) * .943) for a in (0, 2.094, 4.189)]; c = (0, .92, 0); m = "conc"
    for k, d in enumerate(A): i.rod(c, tuple(c[j] + d[j] * 1.62 for j in range(3)), .56, m, 12, .05, .36)
    i.blob(1.18, 1.18, 1.18, m, c, nu=12, nv=8); i.blob(1.4, .5, 1.4, "weed", (0, .28, 0), rough=.06, seed=2, nu=9, nv=5)


@module("bollard")   # an iron bollard on a quay, a turn of rope about it
def bollard(i): i.lathe([(.26, 0), (.26, .05), (.15, .08), (.13, .34), (.20, .42), (.21, .50), (.15, .56), (0, .57)], "iron", seg=14); [i.arc(.16, 0, 360, .028, "rope", (0, y, 0), (90 + 3 * k, 0, 0), 14, 5) for k, y in enumerate((.12, .175, .23))]; i.tube([(.16, .12, 0), (.45, .03, .10), (.75, .03, .35), (.70, .03, .70), (.35, .03, .72), (.25, .03, .45), (.5, .03, .3)], .028, "rope", 5)


@module("net_heap")   # nets heaped on a quay, floats, a pile of fish boxes, a coil of rope
def net_heap(i):
    i.blob(2.1, .82, 1.4, "net_g", (0, .28, 0), rough=.07, seed=11, nu=20, nv=10); i.blob(1.2, .55, 1.0, "net_b", (.75, .30, .35), rough=.06, seed=12, nu=14, nv=8); g = np.random.default_rng(4)
    for k in range(14): i.blob(.20, .15, .15, "float_o" if k % 3 else "foam", (g.uniform(-.8, 1.1), .52 + g.uniform(-.12, .14), g.uniform(-.4, .55)), (0, g.uniform(0, 180), 0), nu=8, nv=5)
    [i.box(.58, .28, .40, m, (-1.45 + dx, .14 + y * .285, .1), (0, a, 0), .015, 1) for y, m, a, dx in ((0, "crate_b", 4, 0), (1, "crate_b", -5, .02), (2, "foam", 9, 0))]; i.arc(.34, 0, 1080, .035, "rope", (.1, .05, 1.0), (90, 0, 0), 36, 5); i.tube([(.75, .55, .2), (1.4, .35, .8), (1.9, .03, .9)], .02, "rope", 5)


@module("driftwood")   # a trunk and branches bleached by the sea, bottles, a float, a slipper
def driftwood(i):
    i.tube([(-1.3, .10, 0), (-.5, .15, .08), (.4, .13, .0), (1.3, .20, -.12), (1.7, .42, -.10)], .12, "drift", 8); i.tube([(.3, .14, 0), (.7, .32, .35), (1.0, .38, .7)], .05, "drift", 6); i.tube([(-.6, .15, .05), (-.8, .40, -.25), (-.75, .62, -.5)], .045, "drift", 6); [i.tube([(x, .05, z), (x + .5 * math.cos(a), .05, z + .5 * math.sin(a))], .028, "drift", 5) for x, z, a in ((-1.6, .6, .3), (.2, .8, 1.2), (.9, -.7, 2.6))]
    [i.lathe([(.035, 0), (.036, .15), (.014, .20), (.014, .23), (0, .23)], m, (x, .036, z), (90, 0, a), 9) for m, x, z, a in (("glass_green", -.9, .55, 20), ("clear", .5, .5, 130), ("glass_brown", 1.3, .5, 70))]; i.blob(.30, .28, .28, "float_o", (-.2, .13, .62), nu=11, nv=7); i.blob(.26, .05, .10, "stool_blue", (.05, .03, -.55), (0, 40, 0), p=3, nu=10, nv=4); i.blob(1.0, .10, .5, "weed", (-.4, .03, -.35), rough=.03, seed=6, nu=12, nv=4)


@module("lifebuoy")   # a lifebuoy on its white post by the water
def lifebuoy(i): i.rod((0, 0, 0), (0, 1.85, 0), .035, "white", 8, 0); i.box(.72, .82, .03, "white", (0, 1.38, .02), bevel=.01, segs=1); i.arc(.27, 0, 360, .06, "float_o", (0, 1.34, .08), n=19, seg=7); [i.arc(.27, a - 12, a + 12, .064, "white", (0, 1.34, .08), n=4, seg=7) for a in (45, 135, 225, 315)]; i.sticker("lifeb", .60, .13, 110, lambda p: (p.fill((.80, .12, .08)), p.text("水深危險 救生圈", 55, 12, 13, W)), (0, 1.72, .037), (0, 0, 0), .6)


@module("lamp_river")   # a promenade's lamp, black iron, two globes, 4.0 m
def lamp_river(i): B = "gunmetal"; i.lathe([(.20, 0), (.21, .10), (.13, .16), (.15, .30), (.09, .42), (.075, .9), (.055, 1.0), (.050, 3.3), (.075, 3.36), (.05, 3.45), (.03, 3.9), (.05, 3.95), (0, 4.02)], B, seg=12); [(i.tube([(0, 3.35, 0), (s * .22, 3.30, 0), (s * .42, 3.42, 0), (s * .44, 3.56, 0)], .022, B, 6), i.lathe([(.05, 3.55), (.09, 3.58), (.04, 3.62)], B, (s * .44, 0, 0), seg=10), i.blob(.34, .36, .34, "bulb_w", (s * .44, 3.79, 0), nu=14, nv=9), i.cyl(.05, .05, B, (s * .44, 3.99, 0), seg=8, bevel=0)) for s in (-1, 1)]


@module("kiosk")   # a snack kiosk of painted boards, 3.0 x 2.2: hatch to +z, an awning of the copy's own colour, a menu
def kiosk(i):
    i.box(3.0, .10, 2.2, "conc", (0, .05, 0), bevel=0); i.box(3.0, .95, .06, "wood", (0, .575, 1.07), bevel=0); i.box(3.0, 2.3, .06, "wood", (0, 1.25, -1.07), bevel=0); [i.box(.06, 2.3, 2.2, "wood", (s * 1.47, 1.25, 0), bevel=0) for s in (-1, 1)]; [i.box(.012, .012, 2.2, "wood_dark", (s * 1.502, .3 + .2 * k, 0), bevel=0) for s in (-1, 1) for k in range(11)]; [i.box(3.0, .012, .012, "wood_dark", (0, .3 + .2 * k, 1.102), bevel=0) for k in range(4)]
    i.box(3.2, .06, .44, "wood_pale", (0, 1.08, 1.16), bevel=.008, segs=1); i.box(3.0, .30, .06, "wood", (0, 2.26, 1.07), bevel=0); i.box(2.9, .02, 2.1, "inside", (0, .12, 0), bevel=0); i.box(2.86, 1.2, .02, "inside", (0, 1.6, -1.02), bevel=0); i.box(1.4, .9, .5, "stainless", (-.6, .56, -.75), bevel=.01, segs=1); i.box(.7, 1.75, .6, "acwhite", (1.0, .98, -.70), bevel=.02, segs=1); [i.box(1.3, .02, .28, "wood_pale", (-.65, y, -.88), bevel=0) for y in (1.45, 1.78)]; [i.lathe([(.05, 0), (.05, .14), (.03, .18), (.03, .20), (0, .20)], m, (-1.2 + k * .16, 1.46 if k < 7 else 1.79, -.88), seg=8) for k, m in enumerate(("fruit_r", "fruit_g", "fruit_y", "pink", "teal", "fruit_o", "cream"))]
    i.box(3.5, .08, 2.7, "tint_metal", (0, 2.47, 0), bevel=.01, segs=1)
    for k in range(10): x = -1.575 + k * .35; m = "tint_cloth" if k % 2 == 0 else "cloth_white"; i.box(.35, .015, 1.0, m, (x, 2.24, 1.55), (20, 0, 0), 0); i.box(.33, .17, .012, m, (x, 1.99, 2.02), bevel=0)
    [i.rod((s * 1.6, 1.98, 2.0), (s * 1.48, 1.30, 1.10), .014, "zinc", 5, 0) for s in (-1, 1)]; i.sticker("kioskmenu", 1.16, .62, 230, lambda p: (p.fill((.95, .90, .76)), p.rect(0, 0, p.w, 30, (.72, .16, .12)), p.text("現烤魷魚  飲料", p.w / 2, 15, 22, W), [(p.text(t, 12, 48 + k * 21, 17, K, left=True), p.text(c, p.w - 30, 48 + k * 21, 17, (.72, .14, .10))) for k, (t, c) in enumerate((("烤魷魚", "80"), ("魚酥", "50"), ("酸梅湯", "35")))]), (-.75, .62, 1.115), (0, 0, 0), .7)
    i.sticker("kioskice", .42, .56, 100, lambda p: (p.fill((.30, .62, .78)), p.text("冰", p.w / 2, p.h * .42, 62, W), p.text("淇淋 60", p.w / 2, p.h * .84, 18, (.98, .92, .4))), (.95, .60, 1.115), (0, 0, 0), .6)


@module("bus_shelter")   # a bus shelter, 5.2 m: steel, glass, a bench, a map, a lit advertisement
def bus_shelter(i):
    [i.box(.12, 2.55, .12, "gunmetal", (x, 1.275, -.62), bevel=0) for x in (-2.5, 0, 2.5)]; i.box(5.4, .10, 1.7, "gunmetal", (0, 2.60, 0), bevel=.02, segs=1); i.box(5.3, .02, 1.6, "frost", (0, 2.54, 0), bevel=0); [i.box(2.3, 1.75, .014, "pane2", (x, 1.35, -.62), bevel=0) for x in (-1.25, 1.25)]; i.box(2.2, .05, .36, "stainless", (-1.2, .46, -.28), bevel=.01, segs=1); [i.box(.05, .44, .28, "gunmetal", (x, .22, -.28), bevel=0) for x in (-2.0, -.4)]
    i.box(.14, 2.05, 1.25, "gunmetal", (2.5, 1.15, .02), bevel=.01, segs=1); [i.sticker("busad", 1.10, 1.75, 150, lambda p: (p.fill((.92, .88, .74)), p.rect(0, p.h * .62, p.w, p.h * .38, (.10, .34, .46)), p.disc(p.w * .5, p.h * .42, 44, (.92, .54, .16)), p.text("夏日", p.w / 2, p.h * .16, 40, (.10, .28, .38)), p.text("冰茶", p.w / 2, p.h * .42, 34, W), p.text("清涼一夏", p.w / 2, p.h * .78, 26, W)), (2.5 + s * .073, 1.18, .02), (0, 90 * s, 0), .3) for s in (-1, 1)]
    i.sticker("busmap", .70, .95, 120, lambda p: (p.fill((.94, .94, .90)), p.rect(0, 0, p.w, 24, (.08, .36, .56)), p.text("公車路線圖", p.w / 2, 12, 17, W), [p.line([(12 + 8 * k, 40), (20 + 14 * k, 80 + 10 * k), (100 - 6 * k, 120 + 6 * k)], c, 3) for k, c in enumerate(((.8, .15, .1), (.1, .5, .25), (.1, .3, .7), (.9, .6, .1)))]), (.75, 1.45, -.605), (0, 0, 0), .4)


@module("bike_share")   # a city bicycle for hire in its dock: a low frame, broad mudguards, a basket, the post it locks to at +x
def bike_share(i):
    q = .31
    for x in (-.52, .52): i.arc(q, 0, 360, .021, "tyre", (x, q, 0), n=23, seg=5); i.arc(q - .03, 0, 360, .010, "alu", (x, q, 0), n=21, seg=4); [i.rod((x, q, 0), (x + math.cos(a) * (q - .03), q + math.sin(a) * (q - .03), 0), .002, "alu", 3, 0) for a in np.linspace(0, 2 * math.pi, 11)[:-1]]; i.arc(q + .04, 25 if x < 0 else 35, 185 if x < 0 else 165, .026, "tint_metal", (x, q, 0), n=10, seg=5, flat=.7); i.cyl(.045, .09, "gunmetal", (x, q, 0), (90, 0, 0), 9, 0)
    i.tube([(.40, .74, 0), (.30, .46, 0), (.10, .33, 0), (-.12, .30, 0)], .030, "white", 8); [i.rod(a, b, r, m, 7, 0) for a, b, r, m in (((-.12, .30, 0), (-.22, .80, 0), .022, "white"), ((-.54, q, .05), (-.12, .30, .04), .014, "white"), ((-.54, q, -.05), (-.12, .30, -.04), .014, "white"), ((-.54, q, .05), (-.19, .66, .02), .012, "white"), ((-.54, q, -.05), (-.19, .66, -.02), .012, "white"), ((.36, .90, 0), (.42, .62, 0), .024, "white"), ((.42, .64, .045), (.52, q, .05), .014, "white"), ((.42, .64, -.045), (.52, q, -.05), .014, "white"))]
    i.box(.44, .13, .035, "tint_metal", (-.32, .305, .055), (0, 0, -1), .02, 1); i.rod((-.22, .78, 0), (-.235, .93, 0), .014, "alu", 7, 0); i.blob(.26, .08, .19, "black", (-.25, .96, 0), rough=0, nu=12, nv=6); i.tube([(.16, 1.04, -.29), (.30, 1.06, -.22), (.36, 1.00, 0), (.30, 1.06, .22), (.16, 1.04, .29)], .013, "gunmetal", 6); [i.rod((.10, 1.035, s * .30), (.20, 1.047, s * .275), .018, "black", 7, 0) for s in (-1, 1)]
    i.box(.30, .02, .34, "gunmetal", (.58, .74, 0), bevel=.004, segs=1); [i.box(.02, .22, .34, "gunmetal", (x, .85, 0), bevel=.003, segs=1) for x in (.44, .73)]; [i.box(.30, .22, .012, "gunmetal", (.58, .85, s * .17), bevel=.003, segs=1) for s in (-1, 1)]; i.box(.012, .17, .28, "tint_metal", (.745, .85, 0), bevel=.003, segs=1); i.cyl(.028, .03, "bulb_w", (.76, .66, 0), (0, 0, 90), 9, 0)
    i.box(.16, .80, .22, "acwhite", (.98, .40, 0), bevel=.03, segs=2); i.box(.17, .10, .23, "tint_metal", (.98, .74, 0), bevel=.02, segs=1); i.box(.02, .08, .10, "black", (.895, .60, 0), bevel=0); i.cyl(.018, .01, "bulb_w", (.98, .796, .04), seg=9, bevel=0); i.box(.20, .02, .26, "conc", (.98, .01, 0), bevel=0); i.rod((-.12, .30, .03), (-.05, .20, .10), .010, "alu", 5, 0); i.box(.09, .02, .06, "black", (-.05, .19, .13), bevel=0)


@module("metro_totem")   # the blue pillar before a metro station's exit, 3.6 m
def metro_totem(i):
    i.box(.62, .10, .40, "gunmetal", (0, .05, 0), bevel=.01, segs=1); i.box(.56, 3.45, .30, "metroblue", (0, 1.82, 0), bevel=.02, segs=1); i.box(.58, .05, .32, "stainless", (0, 1.05, 0), bevel=0)
    for s in (-1, 1): i.sticker("metro", .50, 2.30, 110, lambda p: (p.fill((.035, .17, .42)), p.disc(p.w / 2, 44, 24, W), p.text("M", p.w / 2, 44, 34, (.035, .17, .42)), p.column("捷運", p.w / 2, 100, 40, W), p.text("Metro", p.w / 2, 186, 15, W), p.rect(6, 208, p.w - 12, 3, (.80, .12, .10)), p.text("2", p.w / 2, 230, 30, W)), (0, 2.30, s * .152), (0, 0 if s > 0 else 180, 0), .35)
    i.box(.40, .50, .012, "black", (0, .70, .152), bevel=0)


@module("parasol")   # a café's parasol over a round table, four stools: own colour
def parasol(i):
    i.cyl(.40, .03, "wood_pale", (0, .72, 0), seg=18, bevel=.004); i.rod((0, 0, 0), (0, 2.45, 0), .022, "white", 8, 0); i.lathe([(.28, 0), (.28, .07), (.05, .10), (0, .10)], "conc", seg=14)
    for k in range(8):
        a, b = k * .785, (k + 1) * .785; m = "tint_cloth" if k % 2 else "cloth_white"; p, q, t = (math.cos(a) * 1.25, 1.98, math.sin(a) * 1.25), (math.cos(b) * 1.25, 1.98, math.sin(b) * 1.25), (0, 2.45, 0); cloth(i, (t, p, q), m); cloth(i, (p, (p[0], 1.82, p[2]), (q[0], 1.82, q[2])), m); cloth(i, (p, (q[0], 1.82, q[2]), q), m); i.rod((0, 2.43, 0), p, .008, "zinc", 4, 0)
    [i.lathe([(.15, 0), (.13, .40), (.16, .43), (0, .44)], ("stool_red", "stool_blue")[k % 2], (math.cos(k * 1.57 + .5) * .82, 0, math.sin(k * 1.57 + .5) * .82), seg=10) for k in range(4)]


