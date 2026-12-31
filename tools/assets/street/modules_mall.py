"""Taipei 101's mall, lobby and offices (WP-204): shop fittings, dressed dummies, racks and shelves of clothes, bags and shoes, glass cases, the food
court's counters, benches and planters, banners, the lobby's gates and desk, office desks as they were left. As modules.py: metres, the front to +z, the
foot at y 0, the middle of the footprint at x 0, z 0. "tint_cloth" and "tint" take each copy's colour. Every brand and advertisement is invented."""
import math
import numpy as np
from modules import module, FAR, bar, M, K, W
INK = (.12, .12, .14); PALE = (.95, .94, .91); GOLD = (.80, .62, .30)
M.update({"skin_d": ((.60, .55, .49), .5, 0, None), "marble": ((.62, .60, .56), .22, 0, None), "marble_d": ((.055, .055, .06), .18, 0, None), "oak": ((.36, .24, .13), .5, 0, None), "walnut": ((.13, .07, .035), .42, 0, None), "champ": ((.52, .42, .28), .32, .6, None), "velvet": ((.035, .025, .06), .95, 0, None), "linen": ((.56, .53, .47), .95, 0, None),
    "denim": ((.035, .065, .14), .95, 0, None), "knit_w": ((.62, .59, .53), .95, 0, None), "knit_c": ((.36, .20, .10), .95, 0, None), "knit_k": ((.028, .028, .032), .95, 0, None), "knit_r": ((.34, .03, .04), .95, 0, None), "knit_g": ((.07, .12, .08), .95, 0, None), "tan_l": ((.36, .18, .075), .45, 0, None), "bag_r": ((.36, .02, .03), .35, 0, None), "bag_c": ((.60, .50, .38), .45, 0, None),
    "leaf_i": ((.035, .13, .04), .5, 0, None), "leaf_i2": ((.06, .20, .05), .5, 0, None), "vanity": ((.72, .60, .60), .4, 0, None), "tray": ((.24, .03, .03), .5, 0, None)})
CLOTH = ("knit_w", "knit_k", "knit_c", "denim", "knit_r", "knit_g", "linen", "cloth_grey", "cloth_navy")


def folded(i, x, y, z, n, g, w=.26, d=.32):
    """A stack of folded clothes; from afar one block with a stripe for the front edge of each."""
    if FAR(i):
        C = [(g.uniform(-.012, .012), CLOTH[g.integers(len(CLOTH))], g.uniform(-.008, .008), g.uniform(-3, 3)) for k in range(n)]; i.box(w, n * .034, d - .004, C[-1][1], (x, y + n * .017, z), (0, 0, 0), 0)
        for k in range(n - 1): i.strip((x - w / 2, y + .017 + k * .034, z + d / 2), (x + w / 2, y + .017 + k * .034, z + d / 2), .033, C[k][1])
        return
    for k in range(n): i.box(w + g.uniform(-.012, .012), .032, d, CLOTH[g.integers(len(CLOTH))], (x + g.uniform(-.008, .008), y + .016 + k * .034, z), (0, g.uniform(-3, 3), 0), 0 if FAR(i) else .010, 1)


def bag(i, x, y, z, m, s=1.0, a=0, kind=0):
    """A handbag: its body, flap, clasp and handle."""
    i.slab([(-.15 * s, 0), (.15 * s, 0), (.125 * s, .20 * s), (-.125 * s, .20 * s)] if kind == 0 else [(-.13 * s, 0), (.13 * s, 0), (.16 * s, .24 * s), (-.16 * s, .24 * s)], .10 * s, m, "z", (x, y, z), (0, a, 0), .012 * s, 1)
    if FAR(i): return
    c, q = math.cos(math.radians(a)), math.sin(math.radians(a)); P = lambda u, v, w=0: (x + u * c + w * q, y + v, z - u * q + w * c)
    i.box(.22 * s, .10 * s, .006, m, P(0, .15 * s, .054 * s), (0, a, 0), .004, 1); i.box(.03 * s, .025 * s, .008, "gold", P(0, .11 * s, .060 * s), (0, a, 0), 0); i.tube([P(-.075 * s, .20 * s), P(-.065 * s, .30 * s), P(0, .335 * s), P(.065 * s, .30 * s), P(.075 * s, .20 * s)], .006 * s, m, 5)


def shoe(i, x, y, z, m, a, high=False):
    c, q = math.cos(math.radians(a)), math.sin(math.radians(a)); P = lambda u, v, w: (x + u * c + w * q, y + v, z - u * q + w * c)
    i.slab([(-.13, 0), (.13, 0), (.13, .03), (.03, .075), (-.05, .10), (-.13, .105)] if not high else [(-.12, .07), (-.10, .07), (-.02, .03), (.05, 0), (.12, 0), (.12, .02), (.05, .045), (-.05, .10), (-.12, .125)], .085, m, "x", (x, y, z), (0, a, 0), .010, 1)
    if high: i.rod(P(0, .075, -.11), P(0, 0, -.105), .006, m, 5, 0)


# ---------------------------------------------------------------- shops
@module("mall_portal")   # a shop's way in: 3.6 m clear between two posts, 3.6 high to the lintel: metal jambs, a header with the sliding doors' track, the mat inside; the glass is the builder's
def mall_portal(i):
    for s in (-1, 1): i.box(.10, 3.6, .22, "champ", (s * 1.83, 1.8, 0), bevel=.006, segs=1); i.box(.05, 2.30, .05, "steel_i", (s * 1.70, 1.15, -.13), bevel=0)
    i.box(3.76, .20, .24, "champ", (0, 3.50, 0), bevel=.006, segs=1); i.box(3.5, .16, .10, "steel_dark", (0, 2.40, -.13), bevel=.004, segs=1); i.box(.10, .06, .05, "black", (0, 2.40, -.065), bevel=0); i.box(3.2, .012, 1.0, "rubber", (0, .006, -.75), bevel=0); i.box(3.56, .010, .16, "steel_i", (0, .005, 0), bevel=0)


@module("mall_plinth")   # a shop window's floor: 3.4 x .18 x 1.0, a backdrop behind it 2.9 high, its spots; the dummies stand on it
def mall_plinth(i): i.box(3.4, .18, 1.0, "marble", (0, .09, 0), bevel=.006, segs=1); i.box(2.2, 2.7, .05, "tint", (0, 1.55, -.46), bevel=.004, segs=1); i.box(2.26, .04, .07, "champ", (0, 2.92, -.46), bevel=0); [(i.cyl(.035, .10, "black", (x, 3.42, .20), (35, 0, 0), 10, 0), i.rod((x, 3.45, .16), (x, 3.58, .12), .008, "black", 5, 0)) for x in (-.9, 0, .9)]


def dummy(i, dress):
    """A shop's dummy, 1.80 high, without a face, on its glass foot."""
    s = "skin_d"; i.cyl(.17, .012, "steel_i", (0, .006, 0), seg=18); i.rod((-.09, 0, 0), (-.09, .30, 0), .008, "steel_i", 5, 0)
    i.blob(.155, .225, .19, s, (0, 1.685, .015), p=2.2, nu=12, nv=9); i.lathe([(.048, 0), (.045, .10), (.055, .13)], s, (0, 1.49, 0), seg=10)
    [i.tube([(q * .09, .07, .0), (q * .092, .48, .012), (q * .095, .90, 0)], .055, s if dress in (0, 3) else ("knit_k" if dress == 1 else "denim"), 8) for q in (-1, 1)]; [i.slab([(-.05, 0), (.15, 0), (.14, .03), (.02, .08), (-.05, .085)], .075, "black" if dress != 0 else "bag_r", "x", (q * .09, .012, .0), (0, q * 8, 0), .012, 1) for q in (-1, 1)]
    arms = lambda m, r: [i.tube([(q * .185, 1.42, 0), (q * .235, 1.18, -.02), (q * .245, .98, .05)] if q * (1 if dress != 2 else -1) > 0 else [(q * .185, 1.42, 0), (q * .27, 1.20, -.04), (q * .17, 1.02, .10)], r, m, 7) for q in (-1, 1)]; [i.blob(.07, .15, .05, s, (q * (.245 if q * (1 if dress != 2 else -1) > 0 else .15), .915 if q * (1 if dress != 2 else -1) > 0 else 1.0, .065 if q * (1 if dress != 2 else -1) > 0 else .13), nu=7, nv=5) for q in (-1, 1)]
    if dress == 0:     # a dress
        arms(s, .036); n0 = len(i.parts); i.lathe([(.27, .55), (.245, .62), (.185, .95), (.128, 1.10), (.165, 1.30), (.175, 1.42), (.10, 1.50), (.052, 1.51)], "tint_cloth", (0, 0, 0), seg=18); i.lathe([(.135, 1.075), (.138, 1.115)], "black", seg=16)
    elif dress == 1:   # a man's coat, open over a pullover
        arms("tint_cloth", .055); n0 = len(i.parts); i.lathe([(.20, .72), (.19, .95), (.165, 1.10), (.195, 1.32), (.20, 1.43), (.10, 1.52), (.06, 1.53)], "tint_cloth", (0, 0, 0), seg=16); i.slab([(-.05, .74), (.05, .74), (.055, 1.40), (0, 1.50), (-.055, 1.40)], .02, "knit_w", "z", (0, 0, .182), (-3, 0, 0), .004, 1); [i.slab([(0, 1.18), (.075, 1.34), (.05, 1.48), (.0, 1.42)] if q > 0 else [(0, 1.18), (0, 1.42), (-.05, 1.48), (-.075, 1.34)], .012, "tint_cloth", "z", (q * .055, 0, .198), (-3, 0, 0), .003, 1) for q in (-1, 1)]
    elif dress == 2:   # a knitted top and jeans, a scarf
        arms("tint_cloth", .050); n0 = len(i.parts); i.lathe([(.175, .86), (.165, .98), (.150, 1.10), (.180, 1.32), (.185, 1.42), (.09, 1.51), (.055, 1.52)], "tint_cloth", (0, 0, 0), seg=16); i.lathe([(.085, 1.46), (.105, 1.49), (.095, 1.55), (.06, 1.56)], "knit_r", seg=12); i.box(.09, .42, .03, "knit_r", (.05, 1.28, .185), (-6, 0, 5), .008, 1)
    else:              # a skirt and a short jacket
        arms("tint_cloth", .046); n0 = len(i.parts); i.lathe([(.23, .62), (.20, .78), (.165, 1.02), (.14, 1.10)], "knit_k", seg=16); i.lathe([(.168, 1.02), (.155, 1.10), (.180, 1.32), (.185, 1.43), (.09, 1.51), (.055, 1.52)], "tint_cloth", seg=16); [i.cyl(.010, .008, "gold", (.0, 1.10 + k * .09, .162 + k * .010), (90, 0, 0), 8, 0) for k in range(4)]
    flat = np.array((1, 1, .70)); i.parts[n0:] = [([np.array(v) * flat for v in V], [np.array(n) / flat / np.linalg.norm(np.array(n) / flat) for n in N], C, R, U) for V, N, C, R, U in i.parts[n0:]]     # a body is wider than it is deep
    if dress == 3: bag(i, .27, .72, .08, "tan_l", .85, 80)


for _k in range(4):
    def _dm(k=_k):
        @module("mall_dummy_%d" % k)
        def f(i): dummy(i, k)
    _dm()


@module("mall_rack")   # a free-standing rail of clothes on hangers: 1.40 x 1.45 x .50
def mall_rack(i):
    for s in (-1, 1): i.tube([(s * .70, .02, -.24), (s * .70, .02, .24)], .014, "black", 6); i.rod((s * .70, .02, 0), (s * .70, 1.45, 0), .013, "black", 7, 0)
    i.rod((-.70, 1.44, 0), (.70, 1.44, 0), .013, "black", 7, 0); i.rod((-.70, .22, 0), (.70, .22, 0), .010, "black", 6, 0); g = np.random.default_rng(6); x = -.60
    while x < .62:
        L = g.uniform(.62, 1.02); m = "tint_cloth" if g.random() < .4 else CLOTH[g.integers(len(CLOTH))]; t = g.uniform(.022, .045)
        if not FAR(i) or g.random() < .5: i.slab([(-.21, 1.24), (-.07, 1.345), (.07, 1.345), (.21, 1.24), (.225, 1.0), (.17, 1.0), (.185, 1.33 - L), (-.185, 1.33 - L), (-.17, 1.0), (-.225, 1.0)], t if not FAR(i) else .08, m, "x", (x, 0, 0), (0, g.uniform(-7, 7), 0), .006, 1); i.rod((x, 1.34, 0), (x, 1.43, 0), .003, "steel_i", 4, 0) if not FAR(i) else None
        x += t + g.uniform(.012, .055)


@module("mall_wall_clothes")   # a wall of a clothes shop, the wall behind at z 0: 2.4 wide, 2.45 high, .45 deep: shelves of folded things, a rail with hangers, a lit strip above
def mall_wall_clothes(i):
    [i.box(.04, 2.45, .42, "oak", (x, 1.225, .21), bevel=0) for x in (-1.18, 0, 1.18)]; i.box(2.4, 2.45, .02, "shopwhite", (0, 1.225, .01), bevel=0); i.box(2.4, .07, .44, "oak", (0, 2.42, .22), bevel=0); i.box(2.3, .012, .03, "bulb_w", (0, 2.378, .36), bevel=0); g = np.random.default_rng(16)
    for y in (.10, .50, .90, 1.30, 1.70): i.box(1.14, .03, .40, "oak", (-.59, y, .21), bevel=0); [folded(i, -1.0 + k * .275, y + .015, .22, int(g.integers(4, 8)), g) for k in range(4)]
    i.rod((.03, 1.95, .24), (1.16, 1.95, .24), .013, "steel_i", 7, 0); i.box(1.14, .03, .40, "oak", (.59, .10, .21), bevel=0); [i.box(.30, .115, .19, ("card", "shopwhite", "knit_k")[k % 3], (.22 + (k % 3) * .34, .175 + (k // 3) * .12, .22), (0, g.uniform(-4, 4), 0), .003, 1) for k in range(6)]; x = .12
    while x < 1.12:
        L = g.uniform(.7, 1.1); t = g.uniform(.024, .045); m = "tint_cloth" if g.random() < .45 else CLOTH[g.integers(len(CLOTH))]
        if not FAR(i) or g.random() < .5: i.slab([(-.17, 1.76), (-.05, 1.86), (.05, 1.86), (.17, 1.76), (.16, 1.85 - L), (-.16, 1.85 - L)], t if not FAR(i) else .08, m, "x", (x, 0, .24), (0, g.uniform(-6, 6), 0), .005, 1)
        x += t + g.uniform(.01, .05)


@module("mall_wall_shoes")   # a wall of shoes and bags, the wall behind at z 0: 2.4 x 2.45 x .36: lit glass shelves
def mall_wall_shoes(i):
    i.box(2.4, 2.45, .04, "walnut", (0, 1.225, .02), bevel=0); i.box(2.4, .07, .36, "champ", (0, 2.42, .18), bevel=0); i.box(2.4, .10, .34, "champ", (0, .05, .17), bevel=0); g = np.random.default_rng(26); [i.box(.03, 2.3, .34, "champ", (x, 1.22, .17), bevel=0) for x in (-1.185, 1.185)]
    for r, y in enumerate((.42, .76, 1.10, 1.46, 1.90)):
        i.box(2.32, .014, .28, "lampglass", (0, y, .18), bevel=0); i.box(2.32, .01, .012, "bulb_w", (0, y - .012, .05), bevel=0); n = 6 if r < 3 else 4
        for k in range(n):
            x = -1.0 + 2.0 * k / (n - 1)
            if g.random() < .14: continue
            if r < 3: [shoe(i, x + s * .05, y + .007, .19, ("knit_k", "tan_l", "bag_r", "shopwhite", "denim", "knit_c")[(k + r * 2) % 6], g.uniform(-8, 8), (k + r) % 3 == 0) for s in ((-1, 1) if not FAR(i) else (1,))]
            else: bag(i, x, y + .007, .19, ("bag_r", "tan_l", "knit_k", "bag_c")[(k + r) % 4], g.uniform(.85, 1.1), g.uniform(-14, 14), int(g.integers(2)))
    [i.box(.30, .115, .19, "card" if k % 2 else "shopwhite", (-.95 + k * .38, .16, .18), (0, g.uniform(-5, 5), 0), .003, 1) for k in range(6)]


@module("mall_wall_goods")   # a wall of boxes, vases, cushions and lamps for the home, the wall behind at z 0: 2.4 x 2.45 x .42
def mall_wall_goods(i):
    i.box(2.4, 2.45, .03, "linen", (0, 1.225, .015), bevel=0); [i.box(.035, 2.45, .40, "oak", (x, 1.225, .20), bevel=0) for x in (-1.18, -.39, .39, 1.18)]; [i.box(2.36, .03, .40, "oak", (0, y, .20), bevel=0) for y in (.08, .56, 1.04, 1.48, 1.92, 2.43)]; g = np.random.default_rng(36)
    for r, y in enumerate((.095, .575, 1.055, 1.495, 1.935)):
        for c in range(3):
            x = -.785 + c * .785; q = (r * 3 + c) % 5
            if FAR(i) and q == 0: [i.lathe([(.055, 0), (.085, .10), (.035, .28)], ("porc_w", "teal", "pot")[k], (x - .2 + k * .2, y, .21), seg=5) for k in range(3)]
            elif FAR(i) and q == 3: i.strip((x - .16, y, .20), (x - .16, y + .22, .20), .04, "champ"); i.lathe([(.12, .20), (.075, .36)], "linen", (x - .16, y, .20), seg=6); [i.strip((x + .06 + k * .11, y, .26), (x + .06 + k * .11, y + .10, .26), .085, m) for k, m in enumerate(("shopwhite", "knit_c", "vanity"))]
            elif q == 0: [i.lathe([(0, 0), (.055, 0), (.085, .10), (.05, .22), (.03, .27), (.045, .30), (0, .30)], ("porc_w", "teal", "pot")[k], (x - .2 + k * .2, y, .21), seg=14 if not FAR(i) else 5) for k in range(3)]
            elif q == 1: [i.blob(.36, .30, .14, m, (x - .14 + k * .27, y + .16, .20), (-12, g.uniform(-9, 9), 0), 3.2, nu=12 if not FAR(i) else 6, nv=8 if not FAR(i) else 4) for k, m in enumerate(("tint_cloth", "knit_c"))]
            elif q == 2: [i.box(.20, .20, .20, m, (x - .22 + (k % 3) * .22, y + .10 + (k // 3) * .20, .20), (0, g.uniform(-6, 6), 0), .003, 1) for k, m in enumerate(("card", "tint", "shopwhite", "tint", "card"))]
            elif q == 3: i.lathe([(0, 0), (.07, 0), (.075, .02), (.015, .04), (.015, .22), (0, .22)], "champ", (x - .16, y, .20), seg=12 if not FAR(i) else 4); i.lathe([(.12, .20), (.075, .36)], "linen", (x - .16, y, .20), seg=14 if not FAR(i) else 6); [i.lathe([(0, 0), (.045, 0), (.045, .10), (0, .10)], m, (x + .06 + k * .11, y, .22), seg=12 if not FAR(i) else 5) for k, m in enumerate(("shopwhite", "knit_c", "vanity"))]
            elif FAR(i): i.box(.54, .20, .18, "knit_k", (x - .03, y + .10, .20), bevel=0); [i.strip((x - .28 + k * .045, y, .305), (x - .28 + k * .045, y + g.uniform(.20, .30), .305), .036, CLOTH[g.integers(9)]) for k in range(12)]
            else: [i.box(.028 + g.uniform(0, .02), g.uniform(.20, .30), .20, CLOTH[g.integers(9)], (x - .28 + k * .045, y + .13, .20), bevel=0) for k in range(12)]


@module("mall_wall_vanity")   # a wall of perfumes and creams, the wall behind at z 0: 2.4 x 2.45 x .30: lit shelves, a mirror, a lit picture
def mall_wall_vanity(i):
    i.box(2.4, 2.45, .04, "shopwhite", (0, 1.225, .02), bevel=0); i.box(2.4, .55, .30, "shopwhite", (0, .275, .15), bevel=.004, segs=1); [i.box(1.10, .004, .004, "shopgrey", (s * .59, y, .302), bevel=0) for s in (-1, 1) for y in (.20, .38)]; i.box(2.4, .06, .30, "champ", (0, 2.42, .15), bevel=0); g = np.random.default_rng(46)
    i.sticker("vanity_ad", .95, 1.55, 220, lambda p: (p.fill((.93, .86, .84)), p.disc(110, 150, 74, (.86, .70, .66)), p.disc(110, 132, 50, (.93, .80, .74)), p.poly([(60, 118), (74, 70), (150, 66), (162, 122), (146, 92), (84, 94)], (.20, .12, .10)), p.line([(92, 134), (104, 131)], (.20, .12, .10), 3), p.line([(120, 131), (132, 134)], (.20, .12, .10), 3), p.poly([(100, 162), (112, 157), (124, 162), (112, 168)], (.74, .16, .20)), p.text("晨露", 110, 262, 56, (.45, .22, .24)), p.text("CHENLU SKIN", 110, 304, 19, (.45, .22, .24), False), p.text("給肌膚一個好早晨", 110, 334, 17, (.45, .22, .24), False)), (-.64, 1.52, .0425), rough=.3)
    i.box(.55, .75, .012, "mirror_i", (.05, 1.60, .046), bevel=0); i.box(.59, .79, .006, "champ", (.05, 1.60, .042), bevel=0)
    for y in (.80, 1.15, 1.50, 1.85, 2.15): i.box(.75, .014, .22, "lampglass", (.78, y, .15), bevel=0); i.box(.75, .01, .012, "bulb_w", (.78, y - .012, .05), bevel=0); [i.lathe([(0, 0), (q, 0), (q, h), (q * .4, h + .008), (q * .4, h + .03), (0, h + .03)], m, (.46 + k * .075, y + .007, .15 + (k % 2) * .05), seg=8 if k % 2 else 4) for k in range(9) for q, h, m in ((g.uniform(.014, .028), g.uniform(.05, .13), ("vanity", "champ", "shopwhite", "glass_brown", "teal", "bag_r")[g.integers(6)]),) if g.random() > .15 and (not FAR(i) or k % 3 == 0)]
    for k in range(14): i.lathe([(0, 0), (.017, 0), (.017, .06), (.010, .065), (.010, .09), (0, .09)], ("vanity", "bag_r", "champ", "knit_k")[k % 4], (-1.05 + k * .155, .55, .16 + (k % 3) * .04), seg=8) if not FAR(i) else None


@module("mall_table")   # a table of folded clothes with a smaller one under it: 1.6 x .82 x .9
def mall_table(i):
    i.box(1.6, .05, .9, "oak", (0, .78, 0), bevel=.004, segs=1); [i.box(.05, .76, .05, "black", (sx * .75, .38, sz * .40), bevel=0) for sx in (-1, 1) for sz in (-1, 1)]; i.box(1.2, .04, .6, "oak", (.1, .40, .12), bevel=.004, segs=1); [i.box(.04, .38, .04, "black", (.1 + sx * .55, .19, .12 + sz * .26), bevel=0) for sx in (-1, 1) for sz in (-1, 1)]; g = np.random.default_rng(56)
    [folded(i, -.60 + a * .30, .805, -.22 + b * .40, int(g.integers(2, 6)), g) for a in range(5) for b in range(2) if g.random() > .12]; [folded(i, -.28 + a * .32, .42, .16, int(g.integers(3, 6)), g) for a in range(3)]; i.box(.16, .20, .006, "shopwhite", (.70, .92, .30), (-14, 0, 0), 0); i.sticker("mall_sale", .15, .19, 60, lambda p: (p.fill((.80, .12, .12)), p.text("週年慶", 30, 22, 17, W), p.text("5折起", 30, 50, 19, W)), (.70, .92, .3045), (-14, 0, 0), .5)


@module("mall_case")   # a jeweller's counter: 1.6 x 1.0 x .6: walnut below, a lit glass case above with watches, rings and necklaces on velvet
def mall_case(i):
    i.box(1.6, .62, .58, "walnut", (0, .31, 0), bevel=.004, segs=1); i.box(1.62, .03, .60, "champ", (0, .635, 0), bevel=0); i.box(1.54, .02, .54, "velvet", (0, .66, 0), bevel=0); [i.box(.018, .36, .018, "champ", (sx * .79, .82, sz * .29), bevel=0) for sx in (-1, 1) for sz in (-1, 1)]; i.box(1.62, .02, .60, "clear", (0, 1.0, 0), bevel=0); [i.box(1.62, .016, .016, "champ", (0, .995, s * .295), bevel=0) for s in (-1, 1)]; i.box(1.50, .012, .02, "bulb_w", (0, .982, .27), bevel=0); g = np.random.default_rng(66)
    for a in range(9):
        x = -.68 + a * .17
        if a % 3 == 0: i.lathe([(0, 0), (.045, 0), (.05, .10), (.02, .15), (0, .16)], "velvet", (x, .67, -.08), seg=10); i.arc(.036, 0, 360, .004, "gold", (x, .79, -.06), (70, 0, 0), 14, 4) if not FAR(i) else None
        else:
            i.box(.075, .05, .075, "linen", (x, .69, -.10), (-20, 0, 0), .006, 1)
            if not FAR(i): i.arc(.030, 0, 360, .006, "steel_i" if a % 2 else "tan_l", (x, .715, -.09), (0, 90, 0), 12, 4, 1.4); i.cyl(.017, .008, "champ" if a % 2 else "steel_i", (x, .742, -.085), (0, 0, 0), 12, .001)
        i.box(.12, .012, .10, "velvet", (x, .676, .12), bevel=0); [i.cyl(.006, .006, ("gold", "chrome_i", "jade", "ledr")[g.integers(4)], (x - .035 + k * .035, .686, .12), seg=6) for k in range(3)] if not FAR(i) else None


@module("mall_gadgets")   # a table of telephones and tablets on their stands: 1.8 x .92 x .8
def mall_gadgets(i):
    i.box(1.8, .06, .8, "oak", (0, .87, 0), bevel=.006, segs=1); [i.box(.08, .84, .72, "oak", (s * .82, .42, 0), bevel=.004, segs=1) for s in (-1, 1)]
    for a in range(5):
        for s in (-1, 1):
            x = -.68 + a * .34; big = (a + (s > 0)) % 2; w, h = (.17, .24) if big else (.075, .155); i.box(.05, .05, .05, "steel_i", (x, .92, s * .20), bevel=.006, segs=1); i.box(w, h, .010, "black", (x, .99, s * .235), (-28 if s > 0 else 28, 0, 0), .004, 1); i.box(w - .012, h - .014, .002, "scr", (x, .992, s * .2415), (-28 if s > 0 else 28, 0, 0), 0); i.box(.07, .045, .004, "shopwhite", (x + .12, .905, s * .30), (-35 if s > 0 else 35, 0, 0), 0)


@module("mall_books")   # a wall of books and magazines, the wall behind at z 0: 2.4 x 2.45 x .34
def mall_books(i):
    i.box(2.4, 2.45, .02, "walnut", (0, 1.225, .01), bevel=0); [i.box(.035, 2.45, .32, "walnut", (x, 1.225, .16), bevel=0) for x in (-1.18, -.39, .39, 1.18)]; [i.box(2.36, .028, .32, "walnut", (0, y, .16), bevel=0) for y in (.08, .44, .80, 1.16, 1.52, 1.88, 2.43)]; g = np.random.default_rng(76); C = ("red", "blue", "teal", "cream", "white", "black", "olive", "orange", "yellow", "knit_c", "vanity", "purple")
    for r, y in enumerate((.094, .454, .814, 1.174, 1.534, 1.894)):
        for c in range(3):
            x = -1.15 + c * .785; i.box(.72, .20, .16, "black", (x + .36, y + .10, .20), bevel=0) if FAR(i) else None
            while x < -.42 + c * .785:
                t = g.uniform(.014, .040) if not FAR(i) else g.uniform(.05, .08); h = g.uniform(.19, .29)
                if FAR(i): (i.strip((x + t / 2, y, .29), (x + t / 2, y + h, .29), t * .9, C[g.integers(12)]) if g.random() > .07 else None)
                elif g.random() > .07: i.box(t * .96, h, g.uniform(.15, .20), C[g.integers(12)], (x + t / 2, y + h / 2, .20), (0, 0, g.uniform(-1, 1) if g.random() < .9 else 9), 0)
                x += t


@module("mall_till")   # a shop's cash desk: 1.8 x 1.05 x .7: stone and brass, a screen, a card machine, tissue paper and carrier bags, a vase
def mall_till(i):
    i.box(1.76, .10, .64, "black", (0, .05, 0), bevel=0); i.box(1.8, .90, .68, "marble", (0, .55, 0), bevel=.006, segs=1); i.box(1.84, .04, .72, "walnut", (0, 1.02, 0), bevel=.006, segs=1); [i.box(.012, .88, .004, "champ", (-.75 + k * .25, .55, .342), bevel=0) for k in range(7)]; i.box(.34, .24, .02, "black", (-.45, 1.25, -.10), (-12, 180, 0), .005, 1); i.box(.08, .12, .08, "black", (-.45, 1.09, -.10), bevel=0); i.box(.08, .03, .15, "black", (-.05, 1.06, .16), (14, 0, 0), .008, 1); i.box(.055, .003, .05, "scr", (-.05, 1.079, .13), (14, 0, 0), 0)
    for k, (x, m) in enumerate(((.35, "tint"), (.50, "shopwhite"))): i.box(.22, .28, .10, m, (x, 1.18, -.08 + k * .16), (0, 12 - k * 20, 0), .003, 1); i.tube([(x - .05, 1.32, -.08 + k * .16), (x - .04, 1.40, -.08 + k * .16), (x + .04, 1.40, -.08 + k * .16), (x + .05, 1.32, -.08 + k * .16)], .003, "black", 4)
    i.lathe([(0, 0), (.04, 0), (.055, .08), (.03, .18), (.035, .20)], "porc_w", (.75, 1.04, -.1), seg=12); [i.tube([(.75, 1.2, -.1), (.75 + a, 1.42, -.1 + b), (.75 + a * 2.2, 1.55 + c, -.1 + b * 2)], .004, "leaf_dark", 4) for a, b, c in ((.03, .02, .03), (-.04, .01, .0), (.0, -.04, .06))]; [i.blob(.05, .05, .05, "bloom", (.75 + a * 2.2, 1.56 + c, -.1 + b * 2), nu=7, nv=5) for a, b, c in ((.03, .02, .03), (-.04, .01, .0), (.0, -.04, .06))]


@module("mall_fitting")   # two fitting rooms' curtains on a rail, the wall behind at z 0: 2.4 x 2.3 x .95: a mirror between
def mall_fitting(i):
    i.box(2.4, .06, .06, "champ", (0, 2.25, .92), bevel=0); [i.box(.05, 2.28, .92, "shopwhite", (x, 1.14, .46), bevel=0) for x in (-1.18, -.24, .24, 1.18)]; i.box(.46, 2.0, .02, "champ", (0, 1.05, .925), bevel=0); i.box(.40, 1.94, .01, "mirror_i", (0, 1.05, .938), bevel=0)
    for c, (a, b) in enumerate(((-1.14, -.42), (.28, 1.14))): n = 11 if not FAR(i) else 4; [i.box((b - a) / n * .98, 2.08, .022 + .018 * (k % 2), "tint_cloth", (a + (b - a) * (k + .5) / n, 1.16, .92 - .02 * (k % 2)), (0, 0, 0), .006, 1) for k in range(n)]; [i.arc(.018, 0, 360, .003, "champ", (a + (b - a) * (k + .5) / n, 2.235, .92), (0, 90, 0), 8, 4) for k in range(n)] if not FAR(i) else None


@module("mall_pouf")   # a round velvet seat: .9 across, .44 high
def mall_pouf(i): i.lathe([(.40, 0), (.42, .03), (.42, .06), (.45, .08), (.46, .36), (.42, .43), (0, .445)], "tint_cloth", seg=24); i.lathe([(.41, 0), (.425, .0), (.425, .055), (.41, .06)], "champ", seg=24)


@module("mall_shutter")   # a shop's grille let down over its way in: 3.6 x 3.0, seen through; its foot at y 0
def mall_shutter(i):
    i.box(3.6, .10, .06, "steel_i", (0, .05, 0), bevel=.004, segs=1); [i.rod((-1.8, .18 + k * .115, 0), (1.8, .18 + k * .115, 0), .0065, "steel_i", 4, 0) for k in range(25 if not FAR(i) else 8)]; [i.box(.014, 2.85, .008, "steel_i", (-1.8 + k * .18, 1.50, .004), bevel=0) for k in range(21 if not FAR(i) else 6)]


SHOPS = (("晨露", "CHENLU", 5, (.95, .90, .88), (.45, .20, .24)), ("極光女裝", "AURORA", 0, (.12, .12, .14), PALE), ("青玉珠寶", "JADE & CO.", 2, (.10, .22, .18), GOLD), ("步行者", "WALKER SHOES", 1, (.90, .88, .82), (.36, .20, .10)), ("北風外衣", "NORTHWIND", 0, (.16, .22, .30), W), ("蘭之屋", "ORCHID HOME", 4, PALE, (.42, .26, .46)),
    ("時刻鐘錶", "MERIDIAN WATCHES", 2, (.07, .07, .08), GOLD), ("字裡行間", "BETWEEN LINES", 3, (.24, .14, .08), (.94, .86, .68)), ("子午電子", "QUARTZ DIGITAL", 6, W, (.10, .34, .62)), ("柳木皮件", "WILLOW LEATHER", 1, (.34, .19, .10), (.96, .90, .78)), ("珊瑚童裝", "CORAL KIDS", 0, (.98, .72, .64), W), ("雲朵寢具", "NIMBUS HOME", 4, (.80, .87, .92), (.16, .28, .40)),
    ("墨與紙", "INK & PAPER", 3, (.93, .92, .88), INK), ("番紅花", "SAFFRON", 0, (.86, .44, .12), W), ("峰頂戶外", "SUMMIT OUTDOOR", 0, (.14, .30, .20), W), ("聲道音響", "AUDIO LANE", 6, (.13, .13, .15), (.92, .40, .24)), ("梅子化妝品", "PLUM BEAUTY", 5, (.42, .12, .28), (.98, .90, .92)), ("丹寧工坊", "DENIM WORKS", 0, (.12, .20, .36), (.96, .94, .86)))


def shopsign(k, zh, en, bg, fg):
    @module("mall_sign_%d" % k)   # a shop's name over its way in, the wall behind at z 0: 4.4 x .95, its middle at y 0
    def f(i): i.box(4.4, .95, .10, "champ", (0, 0, .05), bevel=.008, segs=1); i.sticker("ms_%d" % k, 4.30, .85, 440, lambda p: (p.fill(bg), p.text(zh, p.w * .5 if len(en) < 1 else p.w * .32, p.h * .5, p.h * (.58 if len(zh) < 5 else .48), fg), p.text(en, p.w * .73, p.h * .52, p.h * (.27 if len(en) < 11 else .21), fg, False)), (0, 0, .1015), rough=.3)


[shopsign(k, zh, en, bg, fg) for k, (zh, en, kind, bg, fg) in enumerate(SHOPS)]


# ---------------------------------------------------------------- the food court
FOODS = (("阿婆牛肉麵", "Beef Noodles", (.62, .10, .08), (("紅燒牛肉麵", 160), ("清燉牛肉麵", 150), ("半筋半肉麵", 180), ("牛肉湯餃", 130)), "bowl"), ("小籠包之家", "Dumpling House", (.86, .56, .14), (("鮮肉小籠包", 120), ("蝦仁燒賣", 140), ("酸辣湯", 60), ("菜肉蒸餃", 110)), "steam"),
    ("古早味便當", "Rice Boxes", (.16, .40, .24), (("排骨飯", 100), ("雞腿飯", 110), ("控肉飯", 100), ("鱈魚飯", 120)), "box"), ("茶日子", "Tea Days", (.36, .20, .10), (("珍珠奶茶", 60), ("四季春", 35), ("冬瓜檸檬", 50), ("黑糖鮮奶", 70)), "cup"), ("石頭火鍋", "Stone Hot Pot", (.24, .12, .30), (("石頭鍋套餐", 220), ("泡菜豬肉鍋", 190), ("海鮮鍋", 240), ("蔬菜鍋", 160)), "bowl"), ("港都鐵板燒", "Teppanyaki", (.14, .22, .36), (("鐵板牛排", 200), ("鐵板豬柳", 150), ("鐵板麵", 90), ("鮭魚排", 210)), "plate"))


def dish(p, x, y, s, kind):
    if kind == "bowl": p.disc(x, y, s, (.90, .88, .82)); p.disc(x, y, s * .84, (.44, .16, .06)); [p.disc(x + s * .5 * math.cos(a), y + s * .5 * math.sin(a), s * .20, c) for a, c in ((.4, (.36, .15, .08)), (2.0, (.90, .74, .38)), (3.6, (.36, .15, .08)), (5.0, (.24, .50, .16)))]
    elif kind == "steam": p.disc(x, y, s, (.62, .44, .22)); p.disc(x, y, s * .86, (.78, .62, .38)); [p.disc(x + s * .48 * math.cos(a), y + s * .48 * math.sin(a), s * .27, (.95, .92, .84)) for a in np.arange(0, 6.2, 1.05)]; p.disc(x, y, s * .26, (.95, .92, .84))
    elif kind == "box": p.rect(x - s * 1.2, y - s * .8, s * 2.4, s * 1.6, (.14, .10, .09), s * .15); p.rect(x - s * 1.1, y - s * .7, s * 1.0, s * 1.4, (.95, .94, .90), s * .1); p.rect(x, y - s * .7, s * 1.1, s * .75, (.62, .34, .12), s * .1); p.rect(x, y + s * .12, s * .5, s * .58, (.26, .48, .16), s * .1); p.rect(x + s * .58, y + s * .12, s * .52, s * .58, (.92, .72, .22), s * .1)
    elif kind == "cup": p.poly([(x - s * .62, y - s), (x + s * .62, y - s), (x + s * .44, y + s), (x - s * .44, y + s)], (.72, .50, .32)); p.rect(x - s * .68, y - s * 1.12, s * 1.36, s * .2, W, s * .08); [p.disc(x - s * .3 + (k % 4) * s * .2, y + s * (.8 - .2 * (k // 4)), s * .09, (.10, .05, .03)) for k in range(8)]
    else: p.disc(x, y, s * 1.05, (.12, .12, .12)); p.rect(x - s * .6, y - s * .35, s * .9, s * .62, (.40, .18, .09), s * .2); p.disc(x + s * .5, y - s * .2, s * .26, (.94, .90, .82)); p.disc(x + s * .5, y - s * .2, s * .12, (.96, .70, .16)); p.disc(x + s * .15, y + s * .5, s * .22, (.26, .50, .16))


def foodstall(k, zh, en, col, items, kind):
    @module("food_front_%d" % k)   # one food stall's front, 5.0 wide: a tiled counter with trays under a glass screen (0 to 1.35), the menu's lit board above (2.35 to 3.05), the name over it (to 3.65); customers at +z, .8 deep
    def f(i):
        i.box(5.0, .98, .62, "shopwhite", (0, .49, -.05), bevel=0); i.box(5.0, .10, .60, "black", (0, .05, -.03), bevel=0); i.box(5.0, .74, .02, "tint", (0, .55, .268), bevel=0); i.box(5.06, .05, .80, "stainless", (0, 1.0, 0), bevel=.008, segs=1); i.box(4.9, .02, .22, "steel_i", (0, .88, .46), bevel=0); [i.rod((-2.4, .895 + .0, .38 + j * .06), (2.4, .895, .38 + j * .06), .008, "steel_i", 5, 0) for j in range(4)]; [i.box(.03, .10, .18, "steel_i", (x, .83, .38), bevel=0) for x in (-2.2, 0, 2.2)]
        for j in range(5): x = -1.85 + j * .62; i.box(.54, .05, .40, "steel_i", (x, 1.030, -.08), bevel=0); i.box(.48, .03, .34, ("broth", "meat", "leafy", "rice", "fried")[(j + k) % 5], (x, 1.046, -.08), (0, 0, 0), .010, 1)
        [i.rod((x, 1.02, .10), (x, 1.40, .06), .010, "steel_i", 6, 0) for x in (-2.2, -.6, 1.0)]; i.box(3.3, .012, .34, "clear", (-.6, 1.40, -.06), (8, 0, 0), 0); i.box(.34, .24, .02, "black", (1.75, 1.22, -.12), (-10, 180, 0), .005, 1); i.box(.10, .10, .10, "black", (1.75, 1.08, -.12), bevel=0); i.lathe([(0, 0), (.05, 0), (.06, .14), (0, .14)], "steel_i", (2.25, 1.025, .05), seg=10); [i.rod((2.24 + .012 * j, 1.05, .05), (2.20 + .03 * j, 1.28, .04 + .01 * j), .003, "wood_pale", 4, 0) for j in range(5)]
        [i.box(.32, .018 , .24, "tray", (-2.3 + .0, 1.035 + j * .020, .16), (0, j * 2 - 6, 0), .006, 1) for j in range(6)]
        i.box(5.0, .72, .10, "black", (0, 2.70, -.10), bevel=.006, segs=1); i.box(5.0, .62, .14, "tint", (0, 3.36, -.08), bevel=.008, segs=1); [i.box(.08, 3.7, .10, "shopgrey", (s * 2.47, 1.85, -.30), bevel=0) for s in (-1, 1)]
        i.sticker("fm_%d" % k, 4.9, .64, 620, lambda p: (p.fill((.97, .94, .86)), [(dish(p, 34 + j * 155, 40, 27, kind), p.text(t, 112 + j * 155, 26, 19 if len(t) < 5 else 16, INK), p.text("%d" % c, 112 + j * 155, 56, 25, (.78, .12, .08))) for j, (t, c) in enumerate(items)]), (0, 2.70, -.0485), rough=.25)
        i.sticker("fn_%d" % k, 4.6, .54, 440, lambda p: (p.fill(col), p.text(zh, p.w * .34, p.h * .52, p.h * .66, W), p.text(en, p.w * .78, p.h * .54, p.h * .32, W, False)), (0, 3.36, -.0085), rough=.3)


[foodstall(k, *a) for k, a in enumerate(FOODS)]


@module("food_kitchen")   # a stall's back line, the wall behind at z 0: 5.0 x 2.5 x 1.1: gas range with woks, a steamer, a sink, the hood, a shelf of bowls, tiles
def food_kitchen(i):
    i.box(5.0, 2.5, .03, "tiles_grey", (0, 1.25, .015), bevel=0); i.box(4.96, .84, .80, "stainless", (0, .47, .44), bevel=.004, segs=1); i.box(4.96, .05, .84, "steel_i", (0, .90, .44), bevel=0); i.slab([(.05, 1.95), (1.05, 1.95), (1.05, 2.12), (.70, 2.45), (.05, 2.45)], 3.4, "stainless", "x", (-.75, 0, 0), bevel=.006, segs=1)
    for x in (-1.9, -1.0, -.1): i.lathe([(.24, 0), (.26, .04), (.20, .05)], "iron_i", (x, .92, .48), seg=16); i.lathe([(0, .02), (.10, .025), (.20, .08), (.27, .15), (.262, .155), (.19, .09), (.09, .04), (0, .035)], "iron_i", (x, .955, .48), seg=18); i.rod((x, 1.09, .74), (x + .04, 1.13, .98), .013, "wood", 6, 0); [i.cyl(.022, .03, "black", (x - .1 + j * .1, .74, .85), (90, 0, 0), 10, .002) for j in range(3)]
    for j in range(4): i.lathe([(.22, 0), (.22, .10), (.20, .10), (.20, .02)], "bambooware", (.75, .925 + j * .10, .44), seg=18)
    i.lathe([(0, 0), (.21, 0), (.215, .02), (.06, .07), (0, .075)], "bambooware", (.75, 1.325, .44), seg=18); i.box(.80, .02, .52, "steel_i", (1.80, .93, .44), bevel=0); i.box(.70, .012, .42, "inside", (1.80, .942, .44), bevel=0); i.tube([(1.80, .92, .10), (1.80, 1.22, .10), (1.80, 1.28, .22), (1.80, 1.20, .32)], .014, "steel_i", 7)
    i.box(1.6, .03, .30, "steel_i", (1.65, 1.60, .17), bevel=0); g = np.random.default_rng(9); [i.lathe([(0, 0), (.04, 0), (.075, .05), (.07, .055), (0, .012)], ("porc_w", "tint", "melamine")[j % 3], (1.0 + (j % 7) * .20, 1.615 + (j // 7) * .03, .17), seg=12) for j in range(14 if not FAR(i) else 5)]; [i.lathe([(0, 0), (.035, 0), (.035, .16), (.015, .20), (.015, .23), (0, .23)], ("glass_brown", "red", "yellow", "glass_green")[j % 4], (.15 + j * .085, .925, .14), seg=9) for j in range(4)]


@module("food_table")   # a table for four: .72 x .75 x 1.16, bolted stools... four chairs drawn up to it, a tray left on it: 1.9 deep in all (the chairs at -x and +x)
def food_table(i):
    i.box(.74, .035, 1.18, "tint", (0, .735, 0), bevel=.008, segs=1); i.box(.70, .02, 1.14, "ply", (0, .71, 0), bevel=0); i.cyl(.035, .70, "steel_dark", (0, .36, 0), seg=12); i.lathe([(0, 0), (.27, 0), (.26, .02), (.05, .04)], "steel_dark", seg=18)
    for s in (-1, 1):
        for z in (-.30, .30): chair(i, s * .62, z, 90 * s + (7 if z > 0 else -4) * s)


def chair(i, x, z, a):
    c, q = math.cos(math.radians(a)), math.sin(math.radians(a)); P = lambda u, v, w: (x + u * c + w * q, v, z - u * q + w * c)   # its back towards +w
    i.box(.40, .025, .40, "tint_plastic", P(0, .45, 0), (4, a, 0), .008, 1); i.box(.40, .30, .022, "tint_plastic", P(0, .70, .205), (12, a, 0), .008, 1); [i.tube([P(u * .18, 0, w * .20), P(u * .17, .44, w * .17)], .011, "steel_i", 5) for u in (-1, 1) for w in (-1, 1)]; [i.tube([P(u * .16, .44, .18), P(u * .16, .82, .225)], .010, "steel_i", 5) for u in (-1, 1)]


@module("food_chair")   # one chair by itself, tipped over by whoever ran
def food_chair(i): i.at(0, .21, 0, 88, 20, 0); chair(i, 0, 0, 0); i.at()


@module("food_trays")   # the stand where trays go back: 1.5 x 1.3 x .6
def food_trays(i): i.box(1.5, 1.05, .56, "oak", (0, .525, 0), bevel=.006, segs=1); i.box(1.54, .04, .60, "stainless", (0, 1.07, 0), bevel=0); [i.box(.40, .24, .01, "inside", (x, .78, .284), bevel=0) for x in (-.45, .15)]; [i.sticker("tray_%d" % k, .40, .12, 120, (lambda t: lambda p: (p.fill((.22, .42, .28)), p.text(t, 60, 18, 18, W)))(t), (x, .96, .2835), rough=.5) for k, (x, t) in enumerate(((-.45, "一般垃圾"), (.15, "廚餘回收")))]; [i.box(.42, .016, .31, "tray", (.40 - .8 * (k > 7), 1.10 + (k % 8) * .018, 0), (0, (k * 37) % 7 - 3, 0), .004, 1) for k in range(14 if not FAR(i) else 4)]; [i.lathe([(0, 0), (.04, 0), (.075, .05), (.07, .055), (0, .012)], "porc_w", (-.38 + .1 * k, 1.245, .05 * k), seg=10) for k in range(2)]


# ---------------------------------------------------------------- between the shops
@module("mall_bench")   # a long seat round a planter: 3.6 x 1.3 (the plants 2.2) x 1.1
def mall_bench(i):
    i.box(1.5, .62, .90, "marble_d", (0, .31, 0), bevel=.02, segs=2); i.box(1.40, .02, .80, "soil", (0, .625, 0), bevel=0); [i.box(*((1.50, .05, .05) if z else (.05, .05, .80)), "marble_d", (x * .725, .64, z * .425), bevel=.006, segs=1) for x, z in ((0, 1), (0, -1), (1, 0), (-1, 0))]
    for s in (-1, 1): i.box(1.04, .07, .72, "oak", (s * 1.27, .43, 0), bevel=.012, segs=2); i.box(.92, .30, .56, "marble_d", (s * 1.27, .24, 0), bevel=.01, segs=1); [i.box(1.02, .004, .006, "walnut", (s * 1.27, .467, -.24 + k * .12), bevel=0) for k in range(5)]


@module("mall_planter")   # a tall square planter with a palm: .62 x 2.2
def mall_planter(i): i.slab([(-.31, 0), (.31, 0), (.27, .70), (-.27, .70)], .58, "marble_d", "z", bevel=.012, segs=1); i.box(.47, .02, .47, "soil", (0, .70, 0), bevel=0); [i.box(*((.54, .04, .035) if z else (.035, .04, .47)), "marble_d", (x * .2525, .715, z * .2525), bevel=.004, segs=1) for x, z in ((0, 1), (0, -1), (1, 0), (-1, 0))]


@module("mall_totem")   # the mall's directory: 1.0 x 2.3 x .22, both sides
def mall_totem(i):
    i.box(1.0, 2.3, .20, "marble_d", (0, 1.15, 0), bevel=.012, segs=1); i.box(1.04, .06, .26, "champ", (0, .03, 0), bevel=0); i.box(1.02, .03, .22, "champ", (0, 2.305, 0), bevel=0)
    L = (("5F", "觀景台售票・書店", "Observatory tickets, books"), ("4F", "餐廳・家居", "Restaurants, home"), ("3F", "女裝・珠寶", "Women, jewellery"), ("2F", "男裝・天橋往世貿", "Men, bridge to the TWTC"), ("1F", "化妝品・服務台", "Beauty, information"), ("B1", "美食街・超市", "Food court, market"))
    for s in (-1, 1): i.sticker("totem", .90, 2.0, 300, lambda p: (p.fill((.09, .09, .10)), p.text("樓層簡介", 90, 40, 34, GOLD), p.text("Directory", 226, 44, 22, GOLD, False), p.line([(20, 72), (280, 72)], GOLD, 2), [(p.text(f, 40, 118 + k * 76, 36, GOLD), p.text(z, 82, 106 + k * 76, 25, PALE, left=True), p.text(e, 82, 134 + k * 76, 16, (.70, .69, .66), False, left=True), p.line([(20, 154 + k * 76), (280, 154 + k * 76)], (.24, .23, .21), 1)) for k, (f, z, e) in enumerate(L)], p.text("您在此 1F", 150, 600, 24, (.90, .30, .20))), (0, 1.22, s * .1015), (0, 0 if s > 0 else 180, 0), .2)


@module("mall_info")   # the round information desk: 4.8 across, 1.1 high, open at the back (-z), its ring of light above it on rods: 3.2 high
def mall_info(i):
    n = 20 if not FAR(i) else 10; R = 2.3
    for k in range(n):
        a = -140 + 280 * (k + .5) / n; r = math.radians(a); w = 2 * R * math.tan(math.radians(140 / n)) * 1.01; i.box(w, 1.0, .10, "marble", (R * math.sin(r), .55, R * math.cos(r)), (0, a, 0), 0); i.box(w, .10, .08, "black", (R * math.sin(r) * .99, .05, R * math.cos(r) * .99), (0, a, 0), 0); i.box(w * 1.02, .05, .52, "walnut", ((R - .12) * math.sin(r), 1.07, (R - .12) * math.cos(r)), (0, a, 0), 0); i.box(w, .02, .012, "champ", ((R + .055) * math.sin(r), .82, (R + .055) * math.cos(r)), (0, a, 0), 0)
        if k % 2 == 0: b = 360 * k / n; q = math.radians(b); i.box(1.55, .16, .10, "champ", (1.9 * math.sin(q * 1.0), 3.1, 1.9 * math.cos(q * 1.0)), (0, b, 0), 0) if n == 10 else None
    i.arc(1.9, 0, 360, .085, "champ", (0, 3.05, 0), (90, 0, 0), 36 if not FAR(i) else 14, 6, 1.0) if n != 10 else None; [i.rod((1.9 * math.sin(a), 3.1, 1.9 * math.cos(a)), (1.9 * math.sin(a), 4.6, 1.9 * math.cos(a)), .008, "steel_i", 5, 0) for a in (0, 2.09, 4.19)]
    for a in (0, 62, -62): r = math.radians(a); i.at(R * 1.075 * math.sin(r), .52, R * 1.075 * math.cos(r), 0, a, 0); i.box(1.36, .48, .05, "marble_d", (0, 0, -.028), bevel=.004, segs=1); i.sticker("info_i", 1.3, .42, 220, lambda p: (p.fill((.62, .60, .56)), p.disc(36, 35, 24, INK), p.text("i", 36, 35, 34, W), p.text("服務台", 118, 26, 34, INK), p.text("Information", 122, 54, 17, INK, False)), (0, 0, .004), rough=.3); i.at()
    for x, z, a in ((-.9, 1.55, 30), (1.0, 1.45, -34)): i.box(.40, .26, .02, "black", (x, 1.30, z), (-8, 180 + a, 0), .005, 1); i.box(.08, .16, .08, "black", (x, 1.16, z), bevel=0)


def banner(k, bg, top, mid, low, fg):
    @module("mall_banner_%d" % k)   # a cloth banner hung in the atrium: 1.6 x 5.0, its top at y 0, both sides
    def f(i): i.rod((-.86, 0, 0), (.86, 0, 0), .02, "champ", 8, 0); i.rod((-.82, -5.0, 0), (.82, -5.0, 0), .018, "champ", 8, 0); [i.rod((x, 0, 0), (0, .9, 0), .004, "steel_i", 4, 0) for x in (-.8, .8)]; [i.sticker("ban_%d" % k, 1.6, 5.0, 170, lambda p: (p.fill(bg), p.rect(8, 8, 154, 515, fg, 0), p.rect(12, 12, 146, 507, bg, 0), p.column(top, 85, 60, 62, fg), p.text(mid, 85, 380, 21 if len(mid) > 8 else 30, fg), p.text(low, 85, 420, 15, fg, False), p.disc(85, 480, 22, fg), p.text("101", 85, 480, 19, bg)), (0, -2.5, s * .004), (0, 0 if s > 0 else 180, 0), .9) for s in (-1, 1)]


banner(0, (.66, .06, .08), "週年慶", "11.05 – 12.02", "Anniversary Sale", (.97, .88, .66)); banner(1, (.10, .22, .20), "迎新年", "12.31", "New Year Fireworks", (.93, .86, .66)); banner(2, (.94, .90, .82), "秋冬新裝", "全館 9 折", "Autumn / Winter", (.42, .16, .12))


# ---------------------------------------------------------------- the tower's lobby and offices
@module("lobby_gate")   # a security gate's cabinet, walked past along x: 1.4 x 1.0 x .22, its glass wing folded in: stone top, a reader, a light
def lobby_gate(i): i.slab([(-.70, 0), (.70, 0), (.70, .96), (.66, 1.0), (-.66, 1.0), (-.70, .96)], .20, "steel_i", "z", bevel=.01, segs=1); i.box(1.36, .02, .22, "marble_d", (0, 1.01, 0), bevel=.004, segs=1); [i.box(.14, .012, .12, "black", (s * .48, 1.026, 0), bevel=.004, segs=1) for s in (-1, 1)]; [i.box(.50, .02, .004, "champ", (0, .80, s * .102), bevel=0) for s in (-1, 1)]; [i.box(.016, .74, .30, "clear", (x, .52, s * .13), bevel=0) for x, s in ((-.1, 1), (.1, -1))]; [i.box(.004, .10, .10, "ledr" if s > 0 else "ledg", (s * .702, .84, 0), bevel=0) for s in (-1, 1)]


@module("lobby_desk")   # the tower's reception: 6.0 x 1.15 x 1.0 (visitors at +z): dark stone, a brass line, the building's name, screens behind the ledge, a visitors' book
def lobby_desk(i):
    i.box(6.0, 1.10, .16, "marble_d", (0, .55, .42), bevel=.008, segs=1); [i.box(.16, 1.10, .96, "marble_d", (s * 2.92, .55, 0), bevel=.008, segs=1) for s in (-1, 1)]; i.box(6.04, .05, .34, "walnut", (0, 1.12, .38), bevel=.008, segs=1); i.box(5.7, .04, .60, "walnut", (0, .75, .02), bevel=.004, segs=1); i.box(5.9, .025, .012, "champ", (0, .22, .505), bevel=0)
    i.sticker("lobby_name", 3.4, .46, 520, lambda p: (p.fill((.085, .085, .095)), p.text("台北101大樓", 146, 36, 40, GOLD), p.text("TAIPEI 101 TOWER", 398, 38, 23, GOLD, False)), (0, .66, .5035), rough=.25)
    for x in (-1.8, 0, 1.8): i.box(.52, .32, .02, "black", (x, 1.02, .0), (-8, 180, 0), .005, 1); i.box(.10, .14, .10, "black", (x, .84, .04), bevel=0); i.box(.42, .018, .14, "black", (x, .78, -.18), bevel=.004, segs=1)
    i.box(.30, .03, .22, "bag_r", (2.3, 1.16, .38), (0, 8, 0), .004, 1); i.box(.28, .006, .20, "paper", (2.3, 1.178, .38), (0, 8, 0), 0); i.rod((2.45, 1.18, .36), (2.52, 1.18, .46), .004, "gold", 5, 0); i.box(.16, .12, .10, "black", (-2.3, .84, .05), (-20, 180, 0), .01, 1)


@module("lobby_sofa")   # a lounge seat: 2.2 x .78 x .86 in leather on steel legs
def lobby_sofa(i): i.box(2.2, .16, .80, "tint_cloth", (0, .30, 0), bevel=.03, segs=2); [i.box(.70, .16, .66, "tint_cloth", (x, .43, .04), bevel=.045, segs=3) for x in (-.71, 0, .71)]; [i.box(.70, .36, .18, "tint_cloth", (x, .62, -.31), (-10, 0, 0), .05, 3) for x in (-.71, 0, .71)]; [i.box(.10, .34, .80, "tint_cloth", (s * 1.06, .46, 0), bevel=.03, segs=2) for s in (-1, 1)]; [i.tube([(s * .95, .22, -.34), (s * .95, .01, -.34), (s * .95, .01, .34), (s * .95, .22, .34)], .014, "steel_i", 6) for s in (-1, 1)]


@module("office_station")   # a desk as someone left it: 1.6 x 1.2 x .8 (its user at +z): the top, a cloth screen at the back, two monitors, keyboard, mouse, a mug, papers, sticky notes, a drawer unit
def office_station(i):
    i.box(1.6, .03, .8, "melamine", (0, .735, 0), bevel=.004, segs=1); [i.box(.04, .72, .72, "shopgrey", (s * .77, .36, 0), bevel=0) for s in (-1, 1)]; i.box(1.6, .42, .03, "tint_cloth", (0, .95, -.41), bevel=.006, segs=1); i.box(1.62, .015, .04, "alu", (0, 1.165, -.41), bevel=0); i.box(.40, .56, .52, "shopgrey", (.52, .30, .02), bevel=.006, segs=1); [i.box(.36, .006, .004, "black", (.52, y, .282), bevel=0) for y in (.22, .40)]; [i.box(.12, .012, .012, "steel_i", (.52, y, .288), bevel=0) for y in (.16, .33, .50)]
    for x, a in ((-.32, 10), (.24, -8)): i.box(.54, .33, .022, "black", (x, 1.06, -.20), (0, a, 0), .005, 1); i.box(.51, .30, .002, "scr", (x + .012 * a / 10, 1.063, -.188), (0, a, 0), 0); i.box(.05, .16, .04, "black", (x, .84, -.23), bevel=0); i.box(.22, .012, .18, "black", (x, .757, -.20), bevel=.004, segs=1)
    i.box(.43, .018, .14, "black", (-.05, .76, .10), (0, 3, 0), .004, 1); i.blob(.06, .035, .10, "black", (.27, .765, .12), nu=8, nv=5); i.lathe([(0, 0), (.036, 0), (.040, .09), (.034, .09), (.030, .01), (0, .01)], "porc_w", (-.62, .75, -.02), seg=12); i.arc(.024, -90, 90, .005, "porc_w", (-.58, .798, -.02), (0, 0, 0), 7, 4) if not FAR(i) else None
    g = np.random.default_rng(31); [i.box(.21, .0015 + .002 * k, .297, "paper", (-.56 + g.uniform(-.03, .03), .752 + k * .003, .20), (0, g.uniform(-14, 14), 0), 0) for k in range(4)]; i.box(.23, .06, .30, "blue", (.66, .78, -.18), (0, -6, 0), .004, 1); [i.box(.06, .06, .001, m, (-.68 + k * .075, 1.05 + .03 * (k % 2), -.394), (0, 0, g.uniform(-8, 8)), 0) for k, m in enumerate(("tag_y", "pink", "tag_y", "leaf_light"))]
    i.sticker("desk_cal", .15, .11, 70, lambda p: (p.fill(PALE), p.rect(0, 0, 70, 14, (.78, .14, .12)), p.text("11 月", 35, 7, 10, W), [p.disc(8 + (k % 7) * 9, 22 + (k // 7) * 8, 1.6, INK) for k in range(30)]), (.62, .815, .10), (-18, -20, 0), .8); i.box(.09, .06, .012, "oak", (-.70, .78, -.26), (-12, 20, 0), .002, 1)


@module("office_chair")   # a swivel chair: .64 x 1.05 x .64, its back at -z... the sitter faces +z
def office_chair(i):
    [i.tube([(0, .09, 0), (.29 * math.cos(a), .055, .29 * math.sin(a))], .016, "black", 5, False, .8) for a in np.arange(.3, 6.4, 1.2566)]; [i.blob(.055, .055, .055, "black", (.29 * math.cos(a), .028, .29 * math.sin(a)), nu=7, nv=5) for a in np.arange(.3, 6.4, 1.2566)] if not FAR(i) else None; i.rod((0, .08, 0), (0, .40, 0), .024, "steel_i", 8, 0); i.box(.48, .07, .47, "tint_cloth", (0, .46, 0), bevel=.03, segs=2)
    i.box(.44, .54, .045, "tint_cloth", (0, .83, -.235), (-8, 0, 0), .03, 2); i.tube([(0, .42, -.08), (0, .44, -.24), (0, .70, -.27)], .020, "black", 6); [i.tube([(s * .20, .43, .02), (s * .29, .46, .02), (s * .29, .66, .0)], .013, "black", 5) for s in (-1, 1)]; [i.box(.06, .028, .24, "black", (s * .29, .67, .02), bevel=.010, segs=1) for s in (-1, 1)]


@module("office_copier")   # a big copier: 1.1 x 1.15 x .7
def office_copier(i): i.box(.72, .92, .66, "shopwhite", (0, .47, 0), bevel=.016, segs=1); i.box(.74, .14, .68, "shopgrey", (0, 1.0, 0), bevel=.02, segs=1); i.box(.70, .06, .60, "shopwhite", (0, 1.10, -.02), bevel=.014, segs=1); [i.box(.62, .16, .012, "shopgrey", (0, .16 + k * .19, .334), bevel=.006, segs=1) for k in range(3)]; [i.box(.20, .018, .02, "black", (0, .20 + k * .19, .344), bevel=0) for k in range(3)]; i.box(.62, .13, .02, "inside", (0, .80, .325), bevel=0); i.box(.36, .015, .30, "shopgrey", (.52, .74, 0), (0, 0, 8), .004, 1); i.box(.26, .03, .16, "black", (.22, 1.06, .34), (28, 0, 0), .006, 1); i.box(.14, .004, .10, "scr", (.18, 1.078, .345), (28, 0, 0), 0); i.box(.21, .01, .297, "paper", (.52, .757, 0), (0, 6, 8), 0)


@module("office_cooler")   # the water machine: .34 x 1.35 x .36 with its bottle, a stack of cups
def office_cooler(i): i.box(.32, .95, .34, "shopwhite", (0, .475, 0), bevel=.014, segs=1); i.box(.24, .22, .02, "shopgrey", (0, .74, .166), bevel=0); [i.lathe([(.012, 0), (.012, .03)], m, (x, .80, .18), (90, 0, 0), 8) for x, m in ((-.06, "blue"), (.06, "red"))]; i.box(.20, .012, .09, "black", (0, .60, .20), bevel=0); i.lathe([(.03, 0), (.05, .03), (.135, .08), (.135, .34), (.12, .37), (0, .37)], "jug", (0, .95, 0), seg=16); i.lathe([(.028, 0), (.036, .22), (0, .22)], "paper", (.19, .72, .06), seg=9)


@module("office_partition")   # a cloth screen between desks: 1.6 x 1.4 x .06 on feet, a pinned sheet or two
def office_partition(i): i.box(1.56, 1.24, .045, "tint_cloth", (0, .74, 0), bevel=.006, segs=1); [i.box(.04, 1.32, .055, "alu", (s * .79, .72, 0), bevel=0) for s in (-1, 1)]; i.box(1.62, .03, .055, "alu", (0, 1.38, 0), bevel=0); [i.box(.05, .02, .40, "alu", (s * .74, .03, 0), bevel=0) for s in (-1, 1)]; [i.box(.21, .297, .001, m, (x, y, .0245), (0, 0, a), 0) for x, y, a, m in ((-.42, 1.02, 3, "paper"), (-.14, .98, -4, "tag_y"), (.36, 1.05, 2, "paper"))]


@module("office_lamp")   # a square of the ceiling with its light set in, seen from below: 1.2 x .6, its underside at y 0
def office_lamp(i): i.box(1.20, .06, .60, "shopwhite", (0, .032, 0), bevel=0); i.box(1.12, .012, .52, "lampglass", (0, -.002, 0), bevel=0); [i.box(.012, .02, .52, "alu", (-.42 + k * .21, -.008, 0), bevel=0) for k in range(5)]


# ---------------------------------------------------------------- more for the shops' windows and tables
def cubes(i): [i.box(w, h, w, "shopwhite", (x, h / 2, z), bevel=.004, segs=1) for x, h, z, w in ((-1.0, .55, 0, .55), (0, .95, -.12, .55), (1.0, .40, .05, .60))]


@module("mall_cubes_bags")   # three cubes in a window with bags and shoes on them: 2.6 x 1.3 x .6
def mall_cubes_bags(i): cubes(i); bag(i, -1.0, .55, 0, "bag_r", 1.25, 14); bag(i, 0, .95, -.12, "tan_l", 1.3, -10, 1); [shoe(i, 1.0 + s * .06, .40, .05, "knit_k", 20, True) for s in (-1, 1)]; [shoe(i, -.42 + s * .055, 0, .22, "tan_l", -18) for s in (-1, 1)]; bag(i, .52, 0, .24, "knit_k", 1.1, 24)


@module("mall_cubes_things")   # three cubes in a window with vases, books and a lamp: 2.6 x 1.5 x .6
def mall_cubes_things(i):
    cubes(i); [i.lathe([(0, 0), (q * .5, 0), (q * .9, h * .35), (q * .5, h * .8), (q * .6, h), (0, h)], m, (x, y, z), seg=16) for q, h, m, x, y, z in ((.13, .36, "teal", -1.08, .55, .02), (.09, .22, "porc_w", -.88, .55, .06), (.11, .30, "pot", .95, .40, .0))]; i.lathe([(0, 0), (.08, 0), (.085, .02), (.014, .04), (.014, .34), (0, .34)], "champ", (.04, .95, -.12), seg=14); i.lathe([(.15, .30), (.09, .50)], "linen", (.04, .95, -.12), seg=16)
    [i.box(.24, .035, .17, m, (-.10 + .01 * k, .97 + k * .036, .06), (0, k * 9 - 12, 0), .002, 1) for k, m in enumerate(("red", "cream", "blue"))]; [i.box(.17, .035, .24, m, (1.12, .418 + k * .036, .14), (0, k * 12, 0), .002, 1) for k, m in enumerate(("olive", "white", "orange", "black"))]


@module("mall_table_books")   # a bookshop's table: 1.6 x .9 x .9, books in piles, some standing
def mall_table_books(i):
    i.box(1.6, .05, .9, "walnut", (0, .74, 0), bevel=.004, segs=1); i.box(1.4, .62, .7, "walnut", (0, .40, 0), bevel=0); i.box(1.36, .08, .66, "black", (0, .04, 0), bevel=0); g = np.random.default_rng(86); C = ("red", "blue", "teal", "cream", "white", "black", "olive", "orange", "yellow", "knit_c", "vanity", "purple")
    for a in range(6):
        for b in range(3):
            m = C[(a * 3 + b * 5) % 12]; n = int(g.integers(2, 7)); x = -.66 + a * .264; z = -.29 + b * .29
            [i.box(.17, .024, .24, m if k % 5 else "paper", (x + g.uniform(-.006, .006), .777 + k * .025, z), (0, g.uniform(-5, 5), 0), 0) for k in range(n if not FAR(i) else 1)]
            if (a + b) % 4 == 0: i.box(.17, .24, .022, m, (x, .90 + n * .025, z), (-14, 0, 0), 0)


# ---------------------------------------------------------------- the upper floors
@module("meeting_table")   # 1.6 m of a long meeting table along x: 1.6 x .74 x 1.25, a socket lid, papers, a glass
def meeting_table(i): i.box(1.6, .04, 1.25, "walnut", (0, .72, 0), bevel=.006, segs=1); i.box(1.6, .012, .05, "champ", (0, .745, 0), bevel=0); i.box(.10, .68, .70, "black", (0, .35, 0), bevel=.004, segs=1); i.box(.9, .03, .06, "black", (0, .68, 0), bevel=0); i.box(.21, .003, .297, "paper", (-.45, .7425, .36), (0, 6, 0), 0); i.box(.21, .003, .297, "paper", (.35, .7425, -.38), (0, 172, 0), 0); i.box(.30, .018, .21, "gunmetal", (.42, .75, .36), (0, -4, 0), .004, 1); i.lathe([(0, 0), (.03, 0), (.034, .11), (.030, .11), (.027, .01), (0, .01)], "clear", (-.15, .741, .36), seg=10)


@module("meeting_chair")   # a chair for it on a sled of steel: .56 x .95 x .58, the sitter faces +z
def meeting_chair(i): [i.tube([(s * .25, .46, .20), (s * .25, .012, .24), (s * .25, .012, -.22), (s * .25, .46, -.18), (s * .24, .66, -.20)], .011, "steel_i", 6) for s in (-1, 1)]; i.box(.48, .06, .46, "tint_cloth", (0, .46, 0), bevel=.022, segs=2); i.box(.46, .44, .05, "tint_cloth", (0, .74, -.22), (-9, 0, 0), .022, 2); [i.box(.045, .025, .26, "black", (s * .265, .67, -.05), bevel=.008, segs=1) for s in (-1, 1)]; [i.rod((s * .25, .46, .07), (s * .265, .66, .06), .010, "steel_i", 5, 0) for s in (-1, 1)]


@module("office_reception")   # a tenant's reception: 3.0 x 1.12 x .8 (visitors at +z): walnut, a stone ledge, a screen, a bell, flowers
def office_reception(i): i.box(3.0, 1.06, .10, "walnut", (0, .53, .34), bevel=.004, segs=1); [i.box(.10, 1.06, .74, "walnut", (s * 1.45, .53, 0), bevel=.004, segs=1) for s in (-1, 1)]; i.box(3.04, .045, .32, "marble", (0, 1.085, .27), bevel=.006, segs=1); i.box(2.8, .035, .52, "melamine", (0, .74, .0), bevel=0); [i.box(.012, 1.0, .004, "champ", (-1.2 + k * .4, .53, .392), bevel=0) for k in range(7)]; i.box(.50, .30, .02, "black", (-.5, 1.0, .0), (-8, 180, 0), .005, 1); i.box(.42, .018, .14, "black", (-.5, .765, -.16), bevel=.004, segs=1); i.lathe([(0, 0), (.04, 0), (.036, .012), (.03, .03), (0, .036)], "champ", (.4, 1.108, .30), seg=12); i.lathe([(0, 0), (.05, 0), (.07, .10), (.04, .20), (0, .20)], "porc_w", (1.1, 1.108, .28), seg=12); [i.tube([(1.1, 1.30, .28), (1.1 + a, 1.46, .28 + b)], .004, "leaf_dark", 4) for a, b in ((.05, .02), (-.05, .03), (.0, -.05))]; [i.blob(.07, .06, .07, "shopwhite", (1.1 + a, 1.49, .28 + b), nu=8, nv=6) for a, b in ((.05, .02), (-.05, .03), (.0, -.05))]


@module("office_pantry")   # a pantry's run, the wall behind at z 0: 5.0 x 2.35 x .68: cupboards, a sink, a kettle, a coffee machine, a microwave, mugs, a refrigerator at +x
def office_pantry(i):
    i.box(4.2, .86, .60, "shopwhite", (-.40, .47, .30), bevel=.004, segs=1); i.box(4.2, .06, .54, "black", (-.40, .03, .28), bevel=0); i.box(4.24, .04, .64, "marble_d", (-.40, .92, .32), bevel=.004, segs=1); [i.box(.004, .78, .004, "shopgrey", (-2.5 + k * .60, .50, .601), bevel=0) for k in range(1, 7)]; [i.box(.012, .12, .018, "steel_i", (-2.44 + k * .60, .74, .61), bevel=0) for k in range(7)]
    i.box(4.2, .70, .34, "shopwhite", (-.40, 2.0, .17), bevel=.004, segs=1); [i.box(.004, .68, .004, "shopgrey", (-2.5 + k * .60, 2.0, .342), bevel=0) for k in range(1, 7)]; i.box(4.2, .70, .01, "tiles_grey", (-.40, 1.30, .005), bevel=0); i.box(.52, .014, .38, "steel_i", (-1.7, .942, .32), bevel=0); i.box(.44, .006, .30, "inside", (-1.7, .950, .33), bevel=0); i.tube([(-1.7, .94, .09), (-1.7, 1.20, .09), (-1.7, 1.25, .18), (-1.7, 1.18, .26)], .012, "steel_i", 7)
    i.box(.48, .28, .36, "black", (.55, 1.08, .28), bevel=.01, segs=1); i.box(.32, .20, .004, "scr", (.49, 1.08, .462), bevel=0); i.box(.26, .38, .34, "gunmetal", (-.35, 1.13, .28), bevel=.012, segs=1); i.box(.16, .06, .10, "steel_i", (-.35, 1.10, .47), bevel=.006, segs=1); i.lathe([(0, 0), (.075, 0), (.07, .14), (.05, .20), (0, .205)], "steel_i", (-.95, .94, .30), seg=14); g = np.random.default_rng(96); [i.lathe([(0, 0), (.036, 0), (.040, .09), (.034, .09), (.030, .01), (0, .01)], ("porc_w", "teal", "yellow", "bag_r")[g.integers(4)], (-2.3 + k * .10, .94, .16 + (k % 2) * .09), seg=10) for k in range(4)]
    i.box(.72, 1.85, .66, "shopgrey", (2.10, .94, .34), bevel=.012, segs=1); i.box(.70, .006, .006, "black", (2.10, 1.28, .672), bevel=0); [i.box(.02, h, .03, "steel_i", (1.80, y, .69), bevel=.004, segs=1) for y, h in ((1.55, .30), (.95, .45))]; [i.box(.10, .13, .001, m, (2.1 + dx, 1.5 + dy, .6725), (0, 0, a), 0) for dx, dy, a, m in ((.0, .05, 4, "tag_y"), (.16, -.08, -6, "paper"))]


@module("rest_table")   # a restaurant's table for two: a round of 1.1 under a cloth, two places laid, glasses, a candle; its chairs at -x and +x: 2.2 x .9
def rest_table(i):
    i.lathe([(.50, .30), (.545, .60), (.55, .745), (.54, .757), (0, .76)], "porc_w", seg=26 if not FAR(i) else 12); i.lathe([(0, 0), (.26, 0), (.25, .02), (.04, .04), (.04, .5)], "black", seg=16)
    for s in (-1, 1): i.lathe([(0, .762), (.10, .764), (.13, .776), (.128, .78), (.09, .770), (0, .768)], "porc_w", (s * .32, 0, 0), seg=18); i.box(.012, .003, .19, "steel_i", (s * .32, .763, -.17), bevel=0); i.box(.012, .003, .19, "steel_i", (s * .32, .763, .17), bevel=0); i.lathe([(0, 0), (.032, 0), (.030, .004), (.004, .008), (.004, .08), (.03, .11), (.036, .15), (.028, .19)], "clear", (s * .20, .76, .24 * s), seg=10)
    i.lathe([(0, 0), (.032, 0), (.034, .07), (0, .07)], "candle_e", (0, .76, 0), seg=10); [dining(i, s * .86, 0, 90 * s) for s in (-1, 1)]


def dining(i, x, z, a):
    c, q = math.cos(math.radians(a)), math.sin(math.radians(a)); P = lambda u, v, w: (x + u * c + w * q, v, z - u * q + w * c); i.box(.46, .07, .44, "tint_cloth", P(0, .46, 0), (0, a, 0), .022, 2); i.box(.45, .50, .055, "tint_cloth", P(0, .76, .215), (9, a, 0), .022, 2); [i.tube([P(u * .19, .44, w * .18), P(u * .21, 0, w * .21)], .016, "walnut", 5) for u in (-1, 1) for w in (-1, 1)]


@module("bar_back")   # a wall of bottles, the wall behind at z 0: 2.4 x 2.3 x .36: lit shelves over a dark cupboard
def bar_back(i):
    i.box(2.4, 2.3, .03, "mirror_i", (0, 1.15, .015), bevel=0); i.box(2.4, .85, .36, "walnut", (0, .425, .18), bevel=.004, segs=1); [i.box(.04, 2.3, .30, "walnut", (x, 1.15, .15), bevel=0) for x in (-1.18, 0, 1.18)]; i.box(2.4, .08, .34, "walnut", (0, 2.27, .17), bevel=0); g = np.random.default_rng(106)
    for y in (.86, 1.22, 1.58, 1.92):
        if y > .9: i.box(2.32, .02, .24, "lampglass", (0, y - .01, .14), bevel=0); i.box(2.32, .008, .01, "bulb_w", (0, y - .024, .04), bevel=0)
        for k in range(20 if not FAR(i) else 8):
            if g.random() < .12: continue
            q = g.uniform(.026, .038); h = g.uniform(.15, .20); i.lathe([(0, 0), (q, 0), (q, h), (.012, h + .05), (.012, h + .10), (0, h + .10)], ("glass_brown", "glass_green", "clear", "tea", "bag_r", "black", "champ")[g.integers(7)], (-1.10 + k * (2.2 / (20 if not FAR(i) else 8)) + .04, y, .13 + (k % 2) * .05), seg=8)


@module("bar_front")   # 2.4 m of a bar along x: 1.12 high, .75 deep (guests at +z): walnut panels, a brass foot rail, a stone top, two stools
def bar_front(i):
    i.box(2.4, 1.06, .50, "walnut", (0, .53, -.08), bevel=.004, segs=1); i.box(2.4, .05, .72, "marble_d", (0, 1.085, 0), bevel=.008, segs=1); [i.box(1.04, .70, .012, "oak", (x, .58, .176), bevel=.004, segs=1) for x in (-.6, .6)]; i.rod((-1.2, .18, .30), (1.2, .18, .30), .022, "champ", 9, 0); [i.box(.03, .05, .14, "champ", (x, .18, .24), bevel=0) for x in (-1.0, 0, 1.0)]
    for x in (-.6, .6): i.lathe([(0, 0), (.20, 0), (.19, .02), (.025, .05), (.025, .70), (0, .70)], "steel_i", (x, 0, .72), seg=16); i.lathe([(0, .70), (.17, .70), (.19, .74), (.18, .79), (0, .80)], "tint_cloth", (x, 0, .72), seg=18); i.arc(.13, 0, 360, .010, "steel_i", (x, .30, .72), (90, 0, 0), 14, 5) if not FAR(i) else None
    i.lathe([(0, 0), (.034, 0), (.038, .10), (.034, .10), (.030, .01), (0, .01)], "clear", (.25, 1.11, .12), seg=10); i.box(.10, .012, .10, "leather_black", (-.3, 1.116, .16), bevel=0)


@module("cafe_front")   # 3.0 m of a cafe's counter: 1.3 high, .8 deep (guests at +z): a glass case of cakes, an espresso machine, a till, cups
def cafe_front(i):
    i.box(3.0, .95, .66, "oak", (0, .475, -.04), bevel=.004, segs=1); i.box(3.04, .045, .78, "marble", (0, .97, 0), bevel=.008, segs=1); [i.box(.012, .90, .004, "walnut", (-1.4 + k * .20, .47, .292), bevel=0) for k in range(15)] if not FAR(i) else None
    i.box(1.2, .03, .50, "shopwhite", (-.80, 1.005, .05), bevel=0); i.box(1.2, .34, .012, "clear", (-.80, 1.18, .30), (-10, 0, 0), 0); i.box(1.2, .012, .40, "clear", (-.80, 1.36, .07), bevel=0); g = np.random.default_rng(116)
    for a in range(6): x = -1.30 + a * .20; i.lathe([(0, 0), (.06, 0), (.065, .045), (0, .055)], ("caramel", "custard", "vanity", "bun", "knit_c", "porc_w")[a], (x, 1.02, .14), seg=12); i.box(.13, .05, .09, ("bun", "caramel", "custard")[a % 3], (x, 1.045, -.06), bevel=.012, segs=1)
    i.box(.66, .40, .46, "steel_i", (.45, 1.20, -.08), bevel=.02, segs=1); i.box(.64, .10, .30, "black", (.45, 1.36, .02), bevel=.01, segs=1); [i.tube([(.45 + s * .16, 1.16, .16), (.45 + s * .16, 1.14, .28)], .016, "black", 6) for s in (-1, 1)]; [i.lathe([(0, 0), (.030, 0), (.036, .06), (0, .06)], "porc_w", (.25 + (k % 5) * .085, 1.41 + (k // 5) * .06, -.08), seg=9) for k in range(10 if not FAR(i) else 3)]; i.box(.32, .22, .02, "black", (1.15, 1.16, -.06), (-10, 180, 0), .005, 1); [i.lathe([(.030, 0), (.036, .24), (0, .24)], "paper", (1.32, .99, .10 + k * .09), seg=9) for k in range(2)]


@module("scope")   # a coin telescope on its post: .5 x 1.45 x .7, looking to +z
def scope(i): i.lathe([(0, 0), (.20, 0), (.19, .03), (.07, .06), (.055, .95), (.085, 1.0), (.085, 1.04), (0, 1.05)], "gasblue", seg=16); i.slab([(-.10, 1.05), (.10, 1.05), (.10, 1.12), (-.10, 1.12)], .10, "steel_i", "z", (0, 0, 0), bevel=.01, segs=1); [i.rod((s * .075, 1.22, -.24), (s * .075, 1.26, .26), .058, "steel_i", 14, .006) for s in (-1, 1)]; [i.rod((s * .075, 1.262, .255), (s * .075, 1.263, .275), .048, "pane", 14, 0) for s in (-1, 1)]; [i.rod((s * .055, 1.215, -.24), (s * .055, 1.208, -.32), .026, "black", 10, 0) for s in (-1, 1)]; i.box(.26, .10, .22, "steel_i", (0, 1.17, .0), bevel=.02, segs=1); i.box(.10, .16, .07, "gunmetal", (0, .86, .075), bevel=.01, segs=1); i.box(.004, .035, .01, "inside", (0, .89, .112), bevel=0); i.sticker("scope", .08, .05, 50, lambda p: (p.fill((.95, .80, .16)), p.text("投幣 10元", 25, 16, 10, INK)), (0, .83, .1115), rough=.4)


@module("hall_seat")   # an auditorium's seat: .56 x .98 x .62, its cushion folded up, the sitter faces +z
def hall_seat(i): [i.slab([(-.22, 0), (.10, 0), (.14, .60), (.16, .64), (-.24, .64), (-.20, .50)], .05, "black", "x", (s * .27, 0, 0), bevel=.008, segs=1) for s in (-1, 1)]; i.box(.47, .62, .08, "tint_cloth", (0, .67, -.20), (-12, 0, 0), .028, 2); i.box(.46, .42, .10, "tint_cloth", (0, .48, -.04), (-14, 0, 0), .028, 2); [i.box(.06, .03, .34, "walnut", (s * .27, .655, -.04), bevel=.008, segs=1) for s in (-1, 1)]


@module("gift_shelf")   # the observatory's gift shop: 2.0 x 1.5 x .55, both sides: models of the tower, mugs, plush clouds, postcards
def gift_shelf(i):
    i.box(2.0, .12, .55, "black", (0, .06, 0), bevel=0); [i.box(2.0, .03, .55, "oak", (0, y, 0), bevel=0) for y in (.135, .55, .95)]; i.box(2.0, 1.40, .03, "oak", (0, .80, 0), bevel=0); [i.box(.03, 1.40, .55, "oak", (x, .80, 0), bevel=0) for x in (-.985, .985)]; g = np.random.default_rng(126)
    def tower(x, y, z, h):
        w = h * .13; i.box(w * 1.3, h * .12, w * 1.3, "jadeg", (x, y + h * .06, z), bevel=0); [i.slab([(-w * .40, 0), (w * .40, 0), (w * .5, h * .085), (-w * .5, h * .085)], w, "jadeg", "z", (x, y + h * (.12 + k * .088), z), bevel=0) for k in range(8 if not FAR(i) else 3)]; i.rod((x, y + h * .82, z), (x, y + h, z), w * .10, "jadeg", 5, 0)
    for s in (-1, 1):
        [tower(-.80 + k * .22, .965, s * .14, .22 + .05 * (k % 3)) for k in range(4)]; [i.lathe([(0, 0), (.036, 0), (.040, .09), (.034, .09), (.030, .01), (0, .01)], ("porc_w", "jadeg", "bag_r")[k % 3], (.15 + (k % 6) * .13, .965, s * (.10 + .10 * (k // 6))), seg=9) for k in range(12 if not FAR(i) else 4)]; [i.blob(.20, .15, .14, ("porc_w", "vanity", "jug")[k % 3], (-.78 + k * .26, .645, s * .15), p=2.4, nu=10, nv=7) for k in range(7)]
        [i.box(.10, .14, .02 + .01 * (k % 2), ("blue", "orange", "teal", "red")[k % 4], (-.85 + k * .155, .225, s * .16), (s * -10, 0, 0), 0) for k in range(12)]
