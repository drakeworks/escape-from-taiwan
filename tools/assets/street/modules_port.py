"""A harbour city's parts (WP-208, Keelung): ships, quay cranes, a goddess on a hill, lights on masts, tents, a station's glass, Miaokou's yellow
lanterns. As modules.py: metres. Ships lie along x, the bow at +x, y 0 their waterline."""
import math
import numpy as np
from modules import module, FAR, bar, tri, M, K, W
from modules_coast import loft, face, sheet, beam_at, ring_buoy
M.update({"shipwhite": ((.58, .60, .60), .55, 0, None), "shipblue": ((.02, .07, .22), .5, 0, None), "shipred": ((.42, .03, .025), .5, 0, None), "shipgrey": ((.21, .23, .24), .7, 0, None), "deckgrey": ((.13, .15, .15), .85, 0, None), "hullblack": ((.020, .024, .032), .6, 0, None), "marble": ((.66, .66, .63), .55, 0, None),
    "marble_s": ((.42, .42, .40), .7, 0, None), "canvas_g": ((.075, .095, .045), .95, 0, None), "canvas_d": ((.040, .050, .025), .95, 0, None), "miao": ((.74, .43, .035), .55, 0, None), "lampwhite": ((.84, .84, .78), .25, 0, None), "glass_st": ((.07, .10, .115), .06, .1, None), "ruststain": ((.085, .036, .020), .9, 0, None), "hatch": ((.30, .10, .05), .75, 0, None)})


def rows(i, x0, x1, y, z, n, w, h, s, mat="pane"):
    """n windows in a row on a side at z, looking to s."""
    for x in np.linspace(x0, x1, n): i.box(w, h, .05, mat, (x, y, z + s * .02), bevel=0)


def rail(i, P, h=1.05, n=None, m="shipwhite"):
    P = [np.array(p, float) for p in P]
    for a, b in zip(P, P[1:]):
        L = np.linalg.norm(b - a); k = max(int(L / 2.6), 1)
        for y in (h, h * .55): i.rod(tuple(a + (0, y, 0)), tuple(b + (0, y, 0)), .03, m, 4, 0)
        if not FAR(i): [i.rod(tuple(a + (b - a) * j / k), tuple(a + (b - a) * j / k + (0, h, 0)), .03, m, 4, 0) for j in range(k + 1)]


def big_hull(i, L, B, draft, mats, prof_y, sheer, n=9, flare=.0):
    """A ship's plating: prof_y the heights of its strakes amidships from the keel; returns prof and stations."""
    hb = lambda x: beam_at(x, L, B, .90, .70)
    def prof(x):
        t = max((x - L * .22) / (L * .28), 0); b = hb(x); k = -draft + draft * .82 * t ** 3; out = []
        for j, y in enumerate(prof_y):
            yy = max(y + (sheer(x) * j / (len(prof_y) - 1) if y > 0 else 0), k + .02 * j); q = min(max((yy - k) / (draft * .5), 0), 1) ** .45; f = (.93 - .55 * t) + (.07 + .55 * t) * min(max(yy, 0) / prof_y[-1], 1.1); out.append((x + L * .055 * t ** 2 * (yy - k) / (prof_y[-1] + draft), yy, max(b * q * f, .02)))
        return out
    X = list(np.linspace(-L / 2, L * .22, 5)) + list(np.linspace(L * .22, L * .5 - .1, n + 1))[1:]; loft(i, X, prof, mats); P = prof(X[0])
    [sheet(i, [(X[0], P[k][1], -P[k][2]), (X[0], P[k][1], P[k][2]), (X[0], P[k + 1][1], P[k + 1][2]), (X[0], P[k + 1][1], -P[k + 1][2])], m, (-1, 0, 0)) for k, m in enumerate(mats)]
    D = [(prof(x)[-1]) for x in X]; [sheet(i, [(a[0], a[1] - .05, -a[2]), (b[0], b[1] - .05, -b[2]), (b[0], b[1] - .05, b[2]), (a[0], a[1] - .05, a[2])], "deckgrey") for a, b in zip(D, D[1:])]
    return prof, X, hb


@module("ship_cutter")   # a coast guard cutter that takes people off, 140 m: white, a red and a blue band on the bow, a helicopter deck aft
def ship_cutter(i):
    S = "shipwhite"; sh = lambda x: 2.6 * max((x - 8) / 62, 0) ** 2; prof, X, hb = big_hull(i, 140., 17.6, 4.6, ["shipred", "hullblack", S, S, S], [-4.6, -.3, .25, 3.0, 5.6, 7.4], sh, 9)
    for s in (-1, 1):   # the bands, slanting forward; draught marks; portholes; the anchor
        for x0, w, m in ((40, 3.6, "shipred"), (45, 1.5, "shipblue")):
            for a, b in ((0, 1), (1, 2), (2, 3)):
                f = lambda x, t: (lambda P: (np.interp(t, (0, 1, 2, 3), [P[k][0] for k in (2, 3, 4, 5)]), np.interp(t, (0, 1, 2, 3), [P[k][1] for k in (2, 3, 4, 5)]), s * (np.interp(t, (0, 1, 2, 3), [P[k][2] for k in (2, 3, 4, 5)]) + .05)))(prof(x))
                sheet(i, [f(x0 + a * 2.2, a), f(x0 + w + a * 2.2, a), f(x0 + w + b * 2.2, b), f(x0 + b * 2.2, b)], m, (0, .1, s))
        for x in np.arange(-60, 40, 7.5 if FAR(i) else 3.75): i.cyl(.22, .10, "pane", (x, 4.4, s * (np.interp(4.4, [p[1] for p in prof(x)], [p[2] for p in prof(x)]) + .01)), (90, 0, 0), 8, 0)
        i.box(1.5, 1.6, .3, "iron", (60.5, 5.6, s * 3.05), (0, s * 24, 0), .05, 1)
        i.sticker("cutter_no", 9.0, 2.2, 260, lambda p: (p.fill((.79, .80, .80)), p.text("海巡 CG 128", p.w / 2, p.h / 2, 44, (.10, .14, .30))), (28, 4.0, s * (np.interp(4.0, [q[1] for q in prof(28)], [q[2] for q in prof(28)]) + .07)), (0, 0 if s > 0 else 180, 0), .5)
    # Superstructure in tiers; the bridge; a hangar; the flight deck with its circle
    for x0, x1, y0, y1, z in ((-34, 34, 7.3, 10.2, 7.6), (-24, 30, 10.2, 12.9, 6.6), (4, 28, 12.9, 15.6, 6.0), (10, 26, 15.6, 18.4, 7.4)): i.box(x1 - x0, y1 - y0, z * 2, S, ((x0 + x1) / 2, (y0 + y1) / 2, 0), bevel=.15, segs=1); i.box(x1 - x0 + .6, .12, z * 2 + .6, "deckgrey", ((x0 + x1) / 2, y1 + .02, 0), bevel=0)
    for s in (-1, 1):
        rows(i, -31, 31, 8.9, s * 7.6, 14 if FAR(i) else 26, .9, .8, s); rows(i, -21, 27, 11.7, s * 6.6, 11 if FAR(i) else 20, .9, .8, s); rows(i, 6, 26, 14.4, s * 6.0, 9, 1.1, .9, s); rows(i, 11, 25, 17.3, s * 7.4, 7, 1.75, 1.1, s); [i.box(1.0, 2.1, .06, "shipgrey", (x, 8.4, s * 7.62), bevel=0) for x in (-26.8, -8.2, 12.4)]
        rail(i, [(-34, 10.2, s * 7.5), (30, 10.2, s * 7.5)]); rail(i, [(-24, 12.95, s * 6.6), (28, 12.95, s * 6.6)]); rail(i, [(p[0], p[1], s * (p[2] - .2)) for p in (prof(x)[-1] for x in X)])
        for x in (-18, -8):   # boats in their davits
            i.blob(7.6, 2.4, 2.6, "float_o", (x, 12.0, s * 8.6), p=2.6, nu=14, nv=8); i.box(6.4, .8, 1.8, "shipwhite", (x, 13.0, s * 8.6), bevel=.2, segs=1); [i.tube([(x + d, 10.3, s * 7.2), (x + d, 13.8, s * 7.6), (x + d, 14.4, s * 8.7), (x + d, 13.4, s * 8.7)], .14, S, 6) for d in (-3, 3)]
        [i.cyl(.42, 1.3, S, (x, 10.9, s * 7.1), (0, 0, 90), 10, .05) for x in (6, 9.5, 13)]
    i.box(.06, 1.2, 13.8, "pane", (26.02, 17.3, 0), bevel=0); [i.box(.10, 1.3, .18, S, (26.03, 17.3, z), bevel=0) for z in np.linspace(-6.9, 6.9, 9)]; i.box(15.4, .10, 15.6, "deckgrey", (18, 18.5, 0), bevel=0)
    i.lathe([(2.6, 12.9), (2.5, 17.2), (2.2, 18.6), (2.2, 18.2), (0, 18.2)], S, (-8, 0, 0), seg=16); i.lathe([(2.56, 15.4), (2.51, 16.8)], "shipblue", (-8, 0, 0), seg=16); i.lathe([(2.24, 18.0), (2.23, 18.7), (0, 18.7)], "hullblack", (-8, 0, 0), seg=16)
    # The mast: a lattice, radars, aerials, a flag
    [i.rod((14 + sx * 1.6, 18.4, sz * 1.6), (14 + sx * .4, 29.5, sz * .4), .14, S, 6, 0) for sx in (-1, 1) for sz in (-1, 1)]; [i.box(3.4 - k * .32, .10, 3.4 - k * .32, S, (14, 19.9 + k * 1.9, 0), bevel=0) for k in range(5)]; i.box(.5, .5, 5.2, S, (15.2, 24.2, 0), (0, 20, 0), .1, 1); i.box(.4, .4, 3.4, S, (14.6, 27.2, 0), (0, -40, 0), .1, 1); i.blob(2.6, 2.7, 2.6, S, (4, 17.2, 3.0), nu=14, nv=9); i.blob(2.0, 2.1, 2.0, S, (4, 16.8, -3.2), nu=12, nv=8); [i.rod((x, 18.5, z), (x, 26.5, z), .05, S, 5, 0) for x, z in ((20, 6), (20, -6), (11, 6.4))]
    # Aft: the hangar's door, the flight deck, its circle and H, nets; forward: a crane's post, a water gun, bollards, the chain
    i.box(.10, 4.6, 8.0, "shipgrey", (-34.02, 9.6, 0), bevel=0); i.box(33, .20, 16.4, "deckgrey", (-52, 7.75, 0), bevel=0); i.arc(5.2, 0, 360, .16, "lampwhite", (-52, 7.86, 0), (90, 0, 0), 28, 4, .3); [i.box(3.6, .03, .5, "lampwhite", (-52, 7.87, z), bevel=0) for z in (-1.3, 1.3)]; i.box(.5, .03, 2.6, "lampwhite", (-52, 7.87, 0), bevel=0)
    i.lathe([(1.5, 0), (1.4, 1.0), (.8, 1.4), (.7, 2.3), (0, 2.4)], S, (40, 7.9, 0), seg=12); i.rod((40.4, 9.7, 0), (43.8, 10.4, 0), .16, "shipgrey", 8, 0); [i.cyl(.28, .9, "hullblack", (x, 8.5 + sh(x), z), seg=8, bevel=0) for x in (50, 58) for z in (-2.2, 2.2)]; i.cyl(.9, 1.6, "shipgrey", (54, 9.6, 0), (90, 0, 0), 12, .05); i.rod((-31, 10.2, 5.4), (-31, 15.0, 5.4), .28, S, 8, 0); i.rod((-31, 14.6, 5.4), (-39, 17.6, 6.8), .18, S, 7, 0)


@module("ship_freighter")   # a tired container ship, 150 m, black over red, rust down her sides, the bridge aft, her own cranes
def ship_freighter(i):
    sh = lambda x: 2.4 * max((x - 30) / 45, 0) ** 2; prof, X, hb = big_hull(i, 150., 19.6, 5.0, ["hatch", "hatch", "hullblack", "hullblack", "hullblack"], [-5.0, -.4, .8, 3.0, 5.2, 7.0], sh, 9); g = np.random.default_rng(14)
    for s in (-1, 1):
        for k in range(26 if not FAR(i) else 9):   # rust running from the scuppers
            x = g.uniform(-70, 46); P = prof(x); h = g.uniform(1.2, 4.6); f = lambda y, x=x: s * (np.interp(y, [p[1] for p in prof(x)], [p[2] for p in prof(x)]) + .035); w = g.uniform(.05, .20); y1 = 6.6; sheet(i, [(x - w, y1, f(y1)), (x + w, y1, f(y1)), (x + w * .35, y1 - h, f(y1 - h)), (x - w * .35, y1 - h, f(y1 - h))], "ruststain", (0, .1, s))
        rail(i, [(p[0], p[1], s * (p[2] - .2)) for p in (prof(x)[-1] for x in X)], m="shipgrey"); i.box(1.6, 1.8, .4, "iron", (63.5, 5.4, s * 4.0), (0, s * 26, 0), .05, 1)
    # Hatches and what is left on them, stowed out of true
    ms = ("container_r", "container_b", "container_g", "container_o")
    M.update({"container_r": ((.32, .035, .02), .6, .1, None), "container_b": ((.02, .07, .22), .6, .1, None), "container_g": ((.02, .15, .07), .6, .1, None), "container_o": ((.42, .13, .02), .6, .1, None)})
    for bay in range(6):
        x = -36 + bay * 15.2; i.box(13.4, 1.3, 15.2, "hatch", (x, 7.6, 0), bevel=.08, segs=1); n = (3, 2, 3, 1, 2, 1)[bay]
        for lay in range(n):
            for c in range(6):
                if g.random() < (.06 + .28 * (lay == n - 1)): continue
                m = ms[int(g.integers(0, 4))]; z = -6.2 + c * 2.48; y = 8.28 + 1.3 + lay * 2.6; i.box(12.1, 2.55, 2.40, m, (x + g.uniform(-.05, .05), y, z), bevel=0)
                if not FAR(i) and (c in (0, 5) or lay == n - 1): [i.box(.16, 2.6, .10, "zinc", (x + sx * 6.0, y, z + sz * 1.2), bevel=0) for sx in (-1, 1) for sz in (-1, 1)]; [i.box(.42, 2.3, .05, m, (x - 5.4 + r * 1.2, y, z + (1.215 if c == 5 else -1.215)), bevel=0) for r in range(10)]
    for x in (-28.4, 17.2):   # her cranes, booms laid down
        i.lathe([(1.4, 7.0), (1.3, 15.6), (1.9, 16.0), (1.9, 18.6), (0, 18.9)], "cream", (x, 0, 0), seg=12); i.box(2.6, 2.6, 2.4, "cream", (x + .6, 17.6, 1.6), bevel=.1, segs=1); i.box(.05, 1.2, 1.8, "pane", (x + 1.93, 17.9, 1.6), bevel=0); [i.rod((x + 1.2, 16.6, z), (x + 21, 17.6, z * .4), .20, "cream", 6, 0) for z in (-.9, .9)]; [i.rod((x + 1.2 + 3.3 * k, 16.6 + .17 * k, .9 - .09 * k), (x + 4.5 + 3.3 * k, 16.8 + .17 * k, -.9 + .09 * k), .08, "cream", 4, 0) for k in range(6)]; i.tube([(x, 19.4, 0), (x + 20.6, 17.8, 0)], .05, "cable", 4)
    # The house aft: five decks, wings, a funnel
    S = "shipwhite"; i.box(14, 9.0, 16.4, S, (-57, 11.4, 0), bevel=.1, segs=1); i.box(12.4, 3.0, 13.0, S, (-56.6, 17.4, 0), bevel=.1, segs=1); i.box(6.0, 2.4, 20.4, S, (-53.6, 17.5, 0), bevel=.08, segs=1); i.box(.08, 1.2, 19.6, "pane", (-50.58, 17.9, 0), bevel=0); [i.box(.12, 1.3, .22, S, (-50.57, 17.9, z), bevel=0) for z in np.linspace(-9.8, 9.8, 12)]
    [i.box(14.8, .14, 17.4, "deckgrey", (-57, 7.05 + 2.9 * k, 0), bevel=0) for k in range(1, 4)]; [i.box(.06, .75, .75, "pane", (-49.97, 9.1 + 2.9 * f, z), bevel=0) for f in range(3) for z in np.linspace(-7, 7, 9)]; [rows(i, -62.5, -51.5, 9.1 + 2.9 * f, s * 8.2, 6, .75, .75, s) for f in range(3) for s in (-1, 1)]
    for s in (-1, 1): [rail(i, [(-64.4, 7.12 + 2.9 * k, s * 8.6), (-49.7, 7.12 + 2.9 * k, s * 8.6)]) for k in (1, 2, 3)]; i.blob(7.4, 2.4, 2.4, "float_o", (-60, 14.6, s * 9.9), p=2.6, nu=14, nv=8); [i.tube([(-60 + d, 13.2, s * 8.2), (-60 + d, 16.2, s * 8.8), (-60 + d, 16.6, s * 9.9)], .13, S, 6) for d in (-2.8, 2.8)]
    i.box(4.6, 6.0, 5.0, "shipblue", (-65.4, 18.6, 0), bevel=.4, segs=2); i.box(4.7, 1.4, 5.1, "cream", (-65.4, 19.2, 0), bevel=.1, segs=1); i.cyl(.7, 1.4, "hullblack", (-65.6, 22.2, .9), seg=10, bevel=0); i.cyl(.7, 1.4, "hullblack", (-65.6, 22.2, -.9), seg=10, bevel=0); i.rod((-55, 18.9, 0), (-55, 27, 0), .22, S, 8, 0); i.box(.3, .3, 4.4, S, (-55, 24.6, 0), (0, 30, 0), .06, 1); i.box(.2, .2, 6.0, S, (-55, 25.8, 0), bevel=0); i.rod((66, 9.4, 0), (66, 18, 0), .2, "cream", 8, 0)


@module("crane_quay")   # a quay crane, 44 m to its girder: x across the quay, the water at -x; the portal's middle at the origin; own colour
def crane_quay(i):
    C = "tint_metal"; D = "tint_dark"; H = 42.5
    for sx in (-1, 1):
        for sz in (-1, 1):
            i.box(1.5, H, 1.1, C, (sx * 7.5, H / 2, sz * 8), bevel=.06, segs=1); i.box(2.0, 1.0, 1.4, C, (sx * 7.5, 1.5, sz * 8), bevel=.05, segs=1); [i.cyl(.42, .30, "iron", (sx * 7.5, .42, sz * 8 + d), (0, 0, 90), 12, 0) for d in (-2.1, -.8, .8, 2.1)]; i.box(.8, .7, 5.4, D, (sx * 7.5, .98, sz * 8), bevel=.04, segs=1)
        i.box(1.3, 1.6, 17.0, C, (sx * 7.5, 3.0, 0), bevel=.06, segs=1); i.box(1.2, 1.5, 17.0, C, (sx * 7.5, H - .6, 0), bevel=.06, segs=1); i.rod((sx * 7.5, 16, -7.6), (sx * 7.5, H - 1.4, 7.6), .30, C, 8, 0); i.rod((sx * 7.5, 16, 7.6), (sx * 7.5, H - 1.4, -7.6), .30, C, 8, 0)
    for sz in (-1, 1): i.box(16.0, 1.6, 1.0, C, (0, 15.0, sz * 8), bevel=.06, segs=1); i.rod((-7.2, 15.6, sz * 8), (7.2, H - 1.2, sz * 8), .30, C, 8, 0); i.box(16.2, 1.4, 1.0, C, (0, H - .6, sz * 8), bevel=.06, segs=1)
    # The girder and the boom out over the ship: two beams, lattice between them
    for sz in (-1, 1): i.box(70, 2.1, .9, C, (-15.5, H + 1.6, sz * 2.4), bevel=.05, segs=1); rail(i, [(-50, H + 2.6, sz * 3.3), (19, H + 2.6, sz * 3.3)], m="yellow"); i.box(69, .06, .8, "deckgrey", (-15.5, H + 2.55, sz * 3.1), bevel=0)
    n = 7 if FAR(i) else 14; [i.box(.35, .5, 4.6, C, (-49.5 + k * 69 / (n - 1), H + 1.2, 0), bevel=0) for k in range(n)]
    for sz in (-1, 1):   # the A-frame over the seaward legs, its stays
        i.rod((-7.5, H + .4, sz * 6), (-5.5, H + 21, sz * 1.2), .42, C, 9, 0); i.rod((7.5, H + .4, sz * 5), (-5.0, H + 20.6, sz * 1.2), .28, C, 8, 0); [i.rod((-5.5, H + 20.8, sz * 1.2), (x, H + 2.6, sz * 2.4), .09, D, 5, 0) for x in (-27, -45, 14)]
    i.box(1.2, .8, 3.4, C, (-5.5, H + 21, 0), bevel=0); i.box(9.0, 3.6, 6.4, "shipwhite", (9.6, H + 4.6, 0), bevel=.08, segs=1); [i.box(1.0, .9, .05, "pane", (7 + k * 2.6, H + 5.0, s * 3.22), bevel=0) for k in range(3) for s in (-1, 1)]; i.sticker("crane_no", 5.2, 1.5, 160, lambda p: (p.fill((.79, .80, .80)), p.text("東岸 3", p.w / 2, p.h / 2, 38, (.10, .14, .30))), (13.0, H + 4.2, 3.24), (0, 0, 0), .6)
    i.box(2.6, 2.4, 2.4, "shipwhite", (-10.8, H - 1.0, 1.4), bevel=.06, segs=1); i.box(.05, 1.5, 2.1, "pane", (-12.12, H - 1.0, 1.4), bevel=0); i.box(2.0, .05, 2.0, "pane", (-10.9, H - 2.22, 1.4), bevel=0)      # the cab
    [i.rod((-15.4 + dx, H + .6, dz), (-15.4 + dx, 24.4, dz), .05, "cable", 4, 0) for dx in (-1.0, 1.0) for dz in (-1.0, 1.0)]; i.box(2.4, .7, 6.4, "yellow", (-15.4, 24.1, 0), bevel=.05, segs=1); [i.box(2.44, .35, .3, "yellow", (-15.4, 23.7, z), bevel=0) for z in (-6.0, 6.0)]; i.box(.5, .4, 12.1, "yellow", (-15.4, 23.95, 0), bevel=0)
    for k in range(5 if FAR(i) else 9): z0, z1 = (-6.6, 6.6) if k % 2 == 0 else (6.6, -6.6); y = 4 + k * 4.2; i.box(.9, .12, 13.9, "deckgrey", (8.75, y + 2.1, 0), (17.6 * (1 if k % 2 == 0 else -1) * -1, 0, 0), 0); i.rod((9.2, y + 1.0, z0), (9.2, y + 5.2, z1), .035, "yellow", 4, 0)


@module("guanyin")   # the white Guanyin of Zhongzheng Park, 24 m, on her lotus: robes in folds, a veil, a vase in her hand
def guanyin(i):
    A, B = "marble", "marble_s"; i.lathe([(4.8, 0), (5.0, .3), (4.3, .7), (3.6, 1.2), (4.4, 1.5), (4.4, 1.9), (0, 1.9)], A, seg=24)
    for r, y, n, s in ((4.3, 1.9, 14, 1.0), (3.6, 2.5, 12, .92)): [i.blob(1.7 * s, 1.5 * s, .75, A, (math.cos(a) * r, y, math.sin(a) * r), (0, 90 - math.degrees(a), 0), p=2.2, nu=9, nv=6) for a in np.arange(0, 6.28, 6.2832 / n)]
    # The robe: a leaning oval column whose hem spreads; folds run down it
    prof = [(3.0, 2.6), (2.75, 4.0), (2.45, 7.0), (2.35, 10.0), (2.45, 13.0), (2.60, 15.0), (2.35, 17.0), (1.6, 18.4), (.95, 19.0)]; n = 12 if FAR(i) else 26; R = []
    for q, y in prof: R.append([(q * 1.0 * math.cos(a) * (1 + .045 * math.sin(a * 9 + y * .25)), y, q * .80 * math.sin(a) * (1 + .06 * math.sin(a * 11 + y * .2)) + .12 * (y - 10) * .1) for a in np.linspace(0, 2 * math.pi, n, endpoint=False)])
    import bmesh
    bm = bmesh.new(); V = [[bm.verts.new(p) for p in r] for r in R]; [bm.faces.new((V[j][k], V[j + 1][k], V[j + 1][(k + 1) % n], V[j][(k + 1) % n])) for j in range(len(V) - 1) for k in range(n)]; i._keep(bm, A, 0, 1, 40)
    for k in range(5 if FAR(i) else 11): t = (k - 5) / 5 if not FAR(i) else (k - 2) / 2; i.tube([(t * 1.9, 3.0, 2.25 - .55 * t * t), (t * 1.7, 7.0, 1.98 - .5 * t * t), (t * 1.45, 11.0, 1.95 - .5 * t * t), (t * .9, 13.6, 2.1 - .4 * t * t)], .11, B, 5)
    # Sleeves that fall from the arms, a scarf across, hands: one raised, one with the vase
    for s in (-1, 1): i.tube([(s * 1.9, 16.8, .1), (s * 2.7, 15.0, .5), (s * 2.2, 13.7, 1.5), (s * .9, 13.8 if s > 0 else 14.6, 2.3)], .62, A, 9); i.tube([(s * 2.5, 14.4, .9), (s * 2.5, 11.6, 1.2), (s * 2.3, 8.6, 1.1), (s * 2.6, 6.6, 1.0)], .55, A, 7, flat=.45); i.tube([(s * 1.3, 18.2, .8), (s * 1.0, 16.2, 1.95), (0, 14.9, 2.35)], .16, B, 6)
    i.blob(.55, .95, .45, A, (-.75, 15.4, 2.45), nu=8, nv=6); i.tube([(-.75, 15.7, 2.5), (-.70, 16.5, 2.45)], .12, A, 5); i.blob(.75, .5, .6, A, (.85, 13.7, 2.45), nu=8, nv=6); i.lathe([(.18, 0), (.36, .30), (.40, .60), (.16, 1.0), (.24, 1.2), (0, 1.2)], A, (.85, 13.8, 2.7), seg=10)
    # The head, the veil over her topknot, a face
    i.cyl(.62, 1.2, A, (0, 19.3, .25), seg=12, bevel=0); i.blob(2.0, 2.6, 2.1, A, (0, 20.9, .45), p=2.2, nu=16, nv=11); i.blob(1.2, 1.4, 1.1, A, (0, 22.6, .0), nu=12, nv=8); i.blob(.5, .6, .4, A, (0, 22.9, .55), nu=8, nv=6)
    bm = bmesh.new(); rs = []
    for q, y, z in ((.35, 23.75, -.1), (1.0, 23.3, -.1), (1.28, 22.2, -.1), (1.36, 20.9, -.15), (1.55, 19.6, -.1), (2.35, 18.2, -.1), (2.85, 16.4, -.05)): rs.append([bm.verts.new((q * math.cos(a), y, z + q * .95 * math.sin(a))) for a in np.linspace(math.radians(148), math.radians(392), 13)])
    [bm.faces.new((a[k], b[k], b[k + 1], a[k + 1])) for a, b in zip(rs, rs[1:]) for k in range(12)]; face2(i, bm, A)
    i.tube([(-.55, 21.05, 1.32), (-.32, 21.16, 1.44), (-.12, 21.05, 1.48)], .035, B, 4); i.tube([(.55, 21.05, 1.32), (.32, 21.16, 1.44), (.12, 21.05, 1.48)], .035, B, 4); i.blob(.20, .55, .22, A, (0, 20.8, 1.5), nu=6, nv=5); i.blob(.46, .12, .12, B, (0, 20.32, 1.38), nu=8, nv=4); [i.blob(.22, .70, .35, A, (s * .98, 20.6, .45), nu=6, nv=6) for s in (-1, 1)]


def face2(i, bm, mat):
    """An open sheet seen from both sides, smooth."""
    col, ro, me, _ = M[mat]; rm = np.array(i.T.to_3x3()); of = np.array(i.T.translation); bm.normal_update()
    for s in (1, -1):
        V, N = [], []
        for f in bm.faces:
            L = f.loops
            for t in ((0, 1, 2), (0, 2, 3)) if s > 0 else ((0, 2, 1), (0, 3, 2)):
                for k in t: n = np.array(L[k].vert.normal[:]) * s; V.append(rm @ (np.array(L[k].vert.co[:]) + n * .02) + of); N.append(rm @ n)
        i.parts.append((V, N, [col] * len(V), [(ro, me)] * len(V), [(.004, .004)] * len(V)))
    bm.free()


@module("mast_light")   # a floodlight mast, 18 m: a tapering pole, a ring of six lamps looking to +z, a ladder
def mast_light(i):
    i.rod((0, 0, 0), (0, 17.6, 0), .27, "zinc", 10, 0, .15); i.lathe([(.45, 0), (.45, .08), (.30, .12), (.28, .5)], "zinc", seg=10); i.box(3.0, .12, .5, "zinc", (0, 17.7, .1), bevel=0); i.box(3.0, .12, .5, "zinc", (0, 18.7, .1), bevel=0); [bar(i, (x, 17.6, .1), (x, 19.2, .1), .08, "zinc") for x in (-1.4, 0, 1.4)]
    for y in (17.95, 18.95): [(i.box(.78, .62, .28, "gunmetal", (x, y, .42), (28, 0, 0), .04, 1), i.box(.68, .52, .03, "lampwhite", (x, y - .065, .56), (28, 0, 0), 0)) for x in (-1.0, 0, 1.0)]
    [i.box(.36, .03, .03, "zinc", (0, .8 + k * .42, -.34), bevel=0) for k in range(0 if FAR(i) else 38)]; [i.rod((s * .18, .5, -.34), (s * .18, 17.2, -.26), .018, "zinc", 5, 0) for s in (-1, 1)]; i.box(.5, .8, .3, "gasgrey", (0, 1.3, .34), bevel=.02, segs=1)


@module("lamp_road")   # a freeway's lamp, 10 m, an arm to each side (x)
def lamp_road(i):
    i.rod((0, 0, 0), (0, 9.4, 0), .12, "zinc", 9, 0, .07); i.lathe([(.24, 0), (.24, .06), (.14, .10), (.13, .9)], "zinc", seg=9)
    for s in (-1, 1): i.tube([(0, 9.0, 0), (s * .3, 9.6, 0), (s * 1.0, 9.95, 0), (s * 1.7, 10.0, 0)], .045, "zinc", 6); i.box(.85, .13, .30, "gasgrey", (s * 1.95, 10.0, 0), bevel=.04, segs=1); i.box(.62, .04, .22, "bulb_w", (s * 1.95, 9.925, 0), bevel=0)


@module("tent_army")   # a field tent, 6 x 4, its long side to z: sagging ridge, guys, a flap tied up at +x
def tent_army(i):
    from modules_coast import cloth
    G, D = "canvas_g", "canvas_d"; X = np.linspace(-3, 3, 7); r = lambda x: 2.75 - .10 * math.sin((x + 3) / 6 * math.pi * 2) ** 2; e = lambda x: 1.65 - .05 * math.sin((x + 3) / 6 * math.pi * 3) ** 2
    for a, b in zip(X, X[1:]):
        for s in (-1, 1): [cloth(i, P, G) for P in (((a, r(a), 0), (b, r(b), 0), (b, e(b), s * 2.15)), ((a, r(a), 0), (b, e(b), s * 2.15), (a, e(a), s * 2.15)))]; [cloth(i, P, D) for P in (((a, e(a), s * 2.0), (b, e(b), s * 2.0), (b, 0, s * 2.04)), ((a, e(a), s * 2.0), (b, 0, s * 2.04), (a, 0, s * 2.04)))]
    cloth(i, ((-3, 0, -2.04), (-3, 0, 2.04), (-3, 1.65, 2.0)), D); cloth(i, ((-3, 0, -2.04), (-3, 1.65, 2.0), (-3, 1.65, -2.0)), D); cloth(i, ((-3, 1.65, -2), (-3, 1.65, 2), (-3, 2.75, 0)), G); cloth(i, ((3, 1.65, -2), (3, 1.65, 2), (3, 2.75, 0)), G)
    for s in (-1, 1): cloth(i, ((3, 0, s * 2.04), (3, 0, s * .9), (3, 1.65, s * .9)), D); cloth(i, ((3, 0, s * 2.04), (3, 1.65, s * .9), (3, 1.65, s * 2.0)), D)
    i.tube([(3.05, 1.62, -.9), (3.05, 1.70, 0), (3.05, 1.62, .9)], .07, G, 6); [i.rod((x, 0, 0), (x, 2.8, 0), .03, "wood_pale", 6, 0) for x in (-2.9, 2.85)]; [(i.rod((x, 1.62, s * 2.1), (x * 1.06, .02, s * 3.2), .010, "rope", 4, 0), i.rod((x * 1.06, .14, s * 3.18), (x * 1.06, -.03, s * 3.24), .018, "wood", 5, 0)) for x in (-2.9, 0, 2.9) for s in (-1, 1)]; i.sticker("tentred", 1.0, 1.0, 90, lambda p: (p.fill((.84, .84, .80)), p.rect(32, 14, 26, 62, (.70, .06, .05)), p.rect(14, 32, 62, 26, (.70, .06, .05))), (-.2, 2.23, 1.09), (-62.6, 0, 0), .9)


@module("glazing")   # one bay of a hall's glass front, 4.0 wide, 7.0 high: steel fins, panes, what is dimly seen behind
def glazing(i):
    F = "frame"; [i.box(.09, 7.0, .34, F, (x, 3.5, .10), bevel=0) for x in (-2.0, 2.0)]; [i.box(3.92, .07, .14, F, (0, y, .04), bevel=0) for y in (.035, 1.75, 3.5, 5.25, 6.96)]; i.box(.06, 7.0, .12, F, (0, 3.5, .04), bevel=0); g = np.random.default_rng(5)
    for r in range(4):
        for s in (-1, 1): i.box(1.88, 1.68, .012, ("glass_st", "pane2", "glass_st", "pane")[(r + (s > 0)) % 4], (s * .98, .035 + 1.75 * r + .875, .0), bevel=0)
    if not FAR(i): [i.box(1.2, .9, .004, "frost", (-.9, 2.5, .010), bevel=0), i.sticker("st_notice", .62, .88, 110, lambda p: (p.fill((.95, .94, .88)), p.rect(6, 6, p.w - 12, 26, (.75, .10, .08)), p.text("停駛公告", p.w / 2, 19, 20, W), [p.rect(12, 44 + k * 14, p.w - 24 - (k % 3) * 14, 5, (.3, .3, .3)) for k in range(7)]), (.95, 1.35, .012), (0, 0, 0), .8)]


@module("glazing_door")   # the bay with two pairs of doors
def glazing_door(i):
    F = "frame"; [i.box(.09, 7.0, .34, F, (x, 3.5, .10), bevel=0) for x in (-2.0, 2.0)]; [i.box(3.92, .07, .14, F, (0, y, .04), bevel=0) for y in (2.5, 4.0, 5.5, 6.96)]; [i.box(1.88, 1.42, .012, m, (s * .98, y, 0), bevel=0) for y, m in ((3.25, "glass_st"), (4.75, "pane2"), (6.22, "glass_st")) for s in (-1, 1)]; i.box(.06, 4.5, .12, F, (0, 4.75, .04), bevel=0)
    for k in range(4): x = -1.44 + k * .96; i.box(.88, 2.36, .012, "pane", (x, 1.24, .0), bevel=0); [i.box(.05, 2.44, .05, "frame_dark", (x + s * .44, 1.24, .01), bevel=0) for s in (-1, 1)]; i.box(.90, .10, .05, "frame_dark", (x, .06, .01), bevel=0); i.rod((x + (.34 if k % 2 == 0 else -.34), .9, .07), (x + (.34 if k % 2 == 0 else -.34), 1.5, .07), .018, "stainless", 6, 0)
    i.box(4.4, .10, 1.9, "gunmetal", (0, 2.62, .95), bevel=.02, segs=1); i.sticker("st_exit", 2.6, .34, 220, lambda p: (p.fill((.05, .22, .42)), p.text("入口  ENTRANCE", p.w / 2, p.h / 2, 20, W)), (0, 2.62, 1.905), (0, 0, 0), .4)


@module("lantern_miao")   # Miaokou's yellow lantern: a drum of oiled cloth, black hoops, a tassel; the stall's number is hung on it by the region
def lantern_miao(i): i.lathe([(.22, -.34), (.30, -.33), (.33, -.20), (.335, 0), (.33, .20), (.30, .33), (.22, .34)], "miao", seg=16); [i.lathe([(.245, y - .035), (.262, y), (.245, y + .035)], "vermil", seg=16) for y in (-.35, .35)]; i.rod((0, .35, 0), (0, .62, 0), .008, "cable", 4, 0); [i.tube([(math.cos(a) * .02, -.36, math.sin(a) * .02), (math.cos(a) * .03, -.58, math.sin(a) * .03)], .010, "miao", 3) for a in (0, 2.1, 4.2)]


@module("noise_wall")   # a freeway's sound barrier, one bay: 4 m by 4.5, grey slats between H posts, a clear strip on top
def noise_wall(i):
    i.box(.16, 4.6, .20, "zinc", (-2.0, 2.3, 0), bevel=0); i.box(3.84, .55, .16, "conc", (0, .275, 0), bevel=0); n = 5 if FAR(i) else 9
    for k in range(n): h = 2.75 / n; i.box(3.84, h * .86, .10, ("acwhite", "gasgrey")[k % 2], (0, .55 + h * (k + .5), 0), (6, 0, 0) if not FAR(i) else (0, 0, 0), 0)
    i.box(3.84, 1.15, .02, "frost", (0, 3.90, 0), bevel=0); i.box(3.84, .06, .10, "zinc", (0, 3.32, 0), bevel=0); i.box(4.0, .06, .12, "zinc", (0, 4.50, 0), bevel=0)


@module("guard_rail")   # 4 m of a jersey barrier, reflectors on it, rubbed by tyres
def guard_rail(i): i.slab([(-.30, 0), (.30, 0), (.28, .10), (.11, .34), (.08, .90), (-.08, .90), (-.11, .34), (-.28, .10)], 3.98, "conc", "x", bevel=0 if FAR(i) else .012, segs=1); [i.box(.10, .08, .06, "yellow", (x, .94, 0), bevel=0) for x in (-1.0, 1.0)]; [i.box(1.1, .10, .004, "conc_dark", (x, .52, z), (8 if z > 0 else -8, 0, 4), 0) for x, z in ((-.6, .102), (.9, -.102))]


@module("stools")   # three red plastic stools as they stand before a stall, one fallen over
def stools(i):
    for k, (x, z, a, fallen) in enumerate(((-.62, .02, 10, 0), (.10, .10, 40, 0), (.78, -.02, 0, 1))):
        i.at(x, .15 if fallen else 0, z, 0, a, 96 if fallen else 0); m = "stool_red" if k != 1 else "stool_blue"; i.box(.30, .025, .30, m, (0, .44, 0), bevel=.010, segs=1); [i.box(.045, .44, .045, m, (sx * .135, .22, sz * .135), (sz * -4, 0, sx * 4), .006, 1) for sx in (-1, 1) for sz in (-1, 1)]; [i.box(.24, .05, .012, m, (0, .20, s * .150), bevel=0) for s in (-1, 1)]; [i.box(.012, .05, .24, m, (s * .150, .20, 0), bevel=0) for s in (-1, 1)]
    i.at()
