"""What a convenience store stands full of (WP-204): shelves, coolers, the counter with its till, the coffee machine, the steamer, tea eggs, the
cash machine, the ticket kiosk, a magazine rack, stools, bins. As modules.py: metres; the front to +z, the foot at y 0, the middle of the
footprint at x 0, z 0. "tint" takes the brand's colour."""
import math
import numpy as np
from modules import module, FAR, bar, M
import modules_home as H
from modules_home import shift
T, TM, TP = "tint", "tint_metal", "tint_plastic"
M.update({"shopwhite": ((.60, .61, .60), .45, 0, None), "shopgrey": ((.36, .37, .38), .5, .1, None), "tag": ((.72, .70, .62), .6, 0, None), "tag_y": ((.75, .52, .05), .6, 0, None), "tag_r": ((.62, .04, .03), .6, 0, None), "scr": ((.012, .020, .035), .12, 0, None), "broth_t": ((.16, .07, .02), .15, 0, None), "bunw": ((.74, .70, .62), .75, 0, None)})
LEVELS = (.12, .55, .98, 1.41)


def rail(i, y, w, z, seed):
    """A shelf's edge: the brand's strip, price tags on it."""
    i.box(w, .045, .008, T, (0, y - .008, z), bevel=0); g = np.random.default_rng(seed)
    if FAR(i): i.box(w * .9, .022, .002, "tag", (0, y - .008, z + .005), bevel=0); return
    x = -w / 2 + .04
    while x < w / 2 - .05: t = g.random(); i.box(.055, .030, .002, "tag_y" if t < .12 else ("tag_r" if t < .2 else "tag"), (x + .03, y - .008, z + .0055), bevel=0); i.box(.030, .004, .001, "black", (x + .03, y - .004, z + .0068), bevel=0); x += g.uniform(.085, .15)


@module("st_shelf")   # one metre of gondola, one-sided: 1.0 x 1.8 x .4, four shelves with their price rails
def st_shelf(i):
    W = "shopwhite"; i.box(1.0, 1.74, .018, W, (0, .93, -.188), bevel=0); [i.box(.032, 1.8, .045, "shopgrey", (s * .484, .90, -.165), bevel=0) for s in (-1, 1)]; i.box(1.0, .085, .36, "shopgrey", (0, .045, -.015), bevel=0)
    if not FAR(i): [i.box(.94, .004, .003, "shopgrey", (0, .20 + k * .075, -.1775), bevel=0) for k in range(21)]; [i.box(.006, .010, .004, "inside", (s * .484, .16 + k * .10, -.141), bevel=0) for k in range(17) for s in (-1, 1)]
    for k, y in enumerate(LEVELS): i.box(.985, .022, .365, W, (0, y - .002, .005), bevel=.003, segs=1); rail(i, y, .985, .192, 3 + k); [i.slab([(0, 0), (.30, 0), (0, -.075)], .006, "shopgrey", "x", (s * .478, y - .013, -.17)) for s in (-1, 1)]
    i.box(1.0, .05, .05, "shopgrey", (0, 1.79, -.165), bevel=.006, segs=1)


@module("st_cooler")   # 1.2 x 2.0 x .75: a cooler with a glass door (the glass is the builder's): white inside, wire shelves, a lit head, a handle
def st_cooler(i):
    W = "shopwhite"; i.box(1.2, .10, .70, "black", (0, .05, -.02), bevel=0); i.box(1.2, 1.90, .03, W, (0, 1.05, -.36), bevel=0); [i.box(.03, 1.90, .70, W, (s * .585, 1.05, -.02), bevel=0) for s in (-1, 1)]; i.box(1.2, .03, .70, W, (0, 1.985, -.02), bevel=0); i.box(1.14, .05, .62, W, (0, .13, -.03), bevel=0)
    i.box(1.2, .19, .05, T, (0, 1.90, .345), bevel=.006, segs=1); i.box(1.05, .10, .004, "shopwhite", (0, 1.90, .372), bevel=0); i.box(1.2, .10, .05, "shopgrey", (0, .155, .345), bevel=.004, segs=1); [i.box(1.0, .008, .006, "black", (0, .125 + k * .018, .372), bevel=0) for k in range(4)]
    for x in (-.58, 0, .58): i.box(.04, 1.60, .045, "shopgrey", (x, 1.005, .355), bevel=.005, segs=1)
    for y in (.215, 1.795): i.box(1.2, .035, .045, "shopgrey", (0, y, .355), bevel=.004, segs=1)
    for s in (-1, 1): i.tube([(s * .045, .86, .378), (s * .045, .88, .415), (s * .045, 1.22, .415), (s * .045, 1.24, .378)], .010, "steel_i", 6)
    for k in range(4):
        y = .235 + k * .40
        if k: [i.rod((-.565, y, -.32 + j * .075), (.565, y, -.32 + j * .075), .0035, "steel_i", 4, 0) for j in range(8)] if not FAR(i) else i.box(1.13, .008, .55, "steel_i", (0, y, -.05), bevel=0)
        i.box(1.13, .030, .004, "tag", (0, y - .004, .238), bevel=0) if k else None
    i.box(.012, 1.50, .02, "bulb_w", (-.555, 1.0, .29), bevel=0); i.box(.012, 1.50, .02, "bulb_w", (.555, 1.0, .29), bevel=0)


@module("st_chiller")   # 1.2 x 1.6 x .75: an open chiller for lunch boxes and rice balls: stepped shelves, a canopy, a bumper, its night blind rolled up
def st_chiller(i):
    W = "shopwhite"; i.box(1.2, .30, .72, T, (0, .16, 0), bevel=.012, segs=1); i.box(1.2, .035, .05, "shopgrey", (0, .13, .375), bevel=.012, segs=2); i.box(1.2, 1.28, .04, W, (0, .94, -.34), bevel=0)
    for s in (-1, 1): i.slab([(-.36, .30), (.36, .30), (.36, .42), (.02, 1.44), (.02, 1.58), (-.36, 1.58)], .025, W, "x", (s * .588, 0, 0), bevel=.004, segs=1)
    i.box(1.2, .05, .42, T, (0, 1.575, -.16), bevel=.008, segs=1); i.box(1.2, .15, .03, T, (0, 1.49, .045), bevel=.006, segs=1); i.box(1.10, .07, .004, "shopwhite", (0, 1.495, .062), bevel=0); i.box(1.10, .015, .03, "bulb_w", (0, 1.42, .01), bevel=0); i.cyl(.028, 1.12, "shopgrey", (0, 1.43, .062), (0, 0, 90), 9, 0)
    for y, d, z in ((.42, .60, 0.02), (.80, .42, -.10), (1.12, .32, -.15)): i.box(1.14, .016, d, "shopgrey", (0, y, z), (4, 0, 0), .003, 1); rail(i, y - .018, 1.14, z + d / 2 + .004, int(y * 100))
    i.box(1.14, .02, .08, "black", (0, .325, .325), bevel=0); [i.box(.010, .024, .07, "shopgrey", (-.54 + k * .06, .328, .325), bevel=0) for k in range(19)] if not FAR(i) else None


@module("st_counter")   # 2.5 x 1.0 x .8 (customers at +z): the brand's front, a till with two screens, a scanner, sweets, a lucky cat, tea eggs in their pot, a clear screen
def st_counter(i):
    i.box(2.46, .10, .70, "black", (0, .05, 0), bevel=0); i.box(2.5, .84, .76, T, (0, .52, 0), bevel=.006, segs=1); i.box(2.5, .10, .02, "shopwhite", (0, .80, .388), bevel=0); i.box(2.52, .05, .84, "shopwhite", (0, .965, 0), bevel=.012, segs=2)
    [i.box(.004, .62, .004, "black", (x, .42, .3815), bevel=0) for x in (-.62, 0, .62)]; i.box(1.10, .16, .14, "shopgrey", (-.55, .70, .44), bevel=.008, segs=1)
    # sweets in the rack under the edge
    g = np.random.default_rng(5); [i.box(.075, .05, .10, m, (-1.05 + k * .10, .80, .445), (g.uniform(-6, 6), g.uniform(-8, 8), 0), .004, 1) for k, m in enumerate(("red", "yellow", "teal", "green", "pink", "orange", "blue", "white", "vermil", "purple", "yellow"))]
    # the till
    i.box(.40, .10, .40, "black", (.45, 1.04, -.12), bevel=.008, segs=1); i.box(.36, .070, .006, "gunmetal", (.45, 1.04, -.323), bevel=0); i.box(.36, .26, .025, "black", (.45, 1.26, -.20), (-14, 0, 0), .006, 1); i.box(.33, .23, .003, "scr", (.45, 1.258, -.2145), (-14, 0, 0), 0); i.box(.06, .14, .06, "black", (.45, 1.15, -.15), bevel=0); i.box(.20, .10, .02, "black", (.45, 1.38, .02), (10, 0, 0), .005, 1); i.box(.17, .07, .003, "led_g", (.45, 1.381, .032), (10, 0, 0), 0); i.rod((.45, 1.09, 0), (.45, 1.34, .01), .012, "black", 6, 0)
    i.box(.10, .11, .15, "black", (.76, 1.045, -.12), bevel=.012, segs=1); i.box(.075, .002, .05, "paper", (.76, 1.115, -.08), (-24, 0, 0), 0); i.box(.09, .04, .13, "shopgrey", (.18, 1.01, .22), bevel=.008, segs=1); i.box(.06, .10, .035, "black", (.12, 1.10, -.05), (-20, 0, 0), .010, 1); i.tube([(.12, 1.05, -.06), (.16, 1.0, -.14), (.26, .995, -.16)], .005, "black", 5)
    i.box(.16, .22, .002, "paper", (1.10, .62, .3905), (0, 0, 2), 0)
    # tea eggs in their pot
    i.lathe([(.15, 0), (.17, .02), (.175, .17), (.185, .18), (.170, .176), (.166, .10), (0, .10)], "steel_i", (-.55, .990, 0), seg=20); i.cyl(.166, .012, "broth_t", (-.55, 1.135, 0), seg=18, bevel=0); [i.blob(.052, .044, .044, "tea_egg", (-.55 + math.cos(a) * q, 1.146, math.sin(a) * q), nu=8, nv=6) for a, q in ((.2, .10), (1.3, .11), (2.4, .09), (3.5, .11), (4.7, .10), (5.6, .05), (0, 0))]; i.rod((-.45, 1.12, .05), (-.32, 1.30, .14), .007, "steel_i", 5, 0); i.lathe([(.178, 0), (.184, .006), (.176, .014), (.10, .030), (0, .038)], "steel_i", (-.97, .990, -.17), seg=20); i.cyl(.020, .028, "black", (-.97, 1.040, -.17), seg=10, bevel=.005); i.box(.20, .12, .005, T, (-.55, 1.06, .20), (-10, 0, 0), 0); i.box(.17, .035, .002, "shopwhite", (-.55, 1.07, .2025), (-10, 0, 0), 0)
    # a lucky cat, straws, a box for coins, bags
    i.blob(.11, .13, .10, "clinwhite", (-1.02, 1.05, .10), p=2.4, nu=12, nv=8); i.blob(.095, .085, .085, "clinwhite", (-1.02, 1.145, .11), p=2.2, nu=11, nv=8); [i.blob(.026, .035, .015, "clinwhite", (-1.02 + s * .030, 1.19, .11), nu=6, nv=5) for s in (-1, 1)]; i.blob(.030, .10, .030, "clinwhite", (-.965, 1.165, .13), (0, 0, -10), nu=7, nv=6); i.box(.07, .014, .075, "vermil", (-1.02, 1.103, .11), bevel=.004, segs=1); i.cyl(.018, .010, "goldleaf", (-1.02, 1.085, .155), (90, 0, 0), 9, 0); [i.cyl(.006, .004, "black", (-1.02 + s * .018, 1.150, .1515), (90, 0, 0), 6, 0) for s in (-1, 1)]
    i.box(.12, .13, .10, "acryl", (-.20, 1.055, .24), bevel=.004, segs=1); i.box(.09, .05, .002, "vermil", (-.20, 1.06, .2915), bevel=0); i.lathe([(.045, 0), (.05, .13), (.046, .13), (.04, .01), (0, .01)], "acryl", (1.10, .990, .20), seg=12); [i.rod((1.10 + math.cos(k) * .025, 1.0, .20 + math.sin(k) * .025), (1.10 + math.cos(k) * .035, 1.21, .20 + math.sin(k) * .035), .004, ("clinwhite", "vermil", "green")[k % 3], 4, 0) for k in range(9)]


@module("st_coffee")   # .5 x .62 x .42 on the worktop, its front to +z: hopper, two spouts, a screen, a drip tray, paper cups stacked beside
def st_coffee(i):
    i.box(.34, .46, .38, "iron_i", (-.05, .23, -.01), bevel=.012, segs=2); i.box(.30, .13, .02, "steel_i", (-.05, .385, .185), bevel=.004, segs=1); i.box(.15, .09, .003, "screen_b", (-.05, .39, .1965), bevel=0); i.box(.30, .21, .02, "inside", (-.05, .20, .182), bevel=0); i.box(.12, .06, .07, "steel_i", (-.05, .285, .20), bevel=.008, segs=1); [i.cyl(.009, .03, "chrome_i", (-.05 + s * .025, .245, .21), seg=7, bevel=0) for s in (-1, 1)]; i.box(.30, .035, .13, "steel_i", (-.05, .02, .22), bevel=.004, segs=1); [i.box(.26, .004, .006, "black", (-.05, .040, .18 + k * .018), bevel=0) for k in range(5)]
    i.slab([(-.11, 0), (.11, 0), (.14, .13), (-.14, .13)], .26, "glass_st", "x", (-.05, .46, -.03), bevel=.004, segs=1); i.box(.22, .06, .20, "wood_dark", (-.05, .50, -.03), bevel=0); i.box(.29, .015, .30, "black", (-.05, .597, -.03), bevel=.004, segs=1); H.cup(i, -.05, .040, .22, .036, .085, "clinwhite")
    [i.lathe([(.032, 0), (.043, .10 + .05 * k), (0, .10 + .05 * k)], "clinwhite", (.18, 0, .08 - k * .12), seg=11) for k in range(2)]; [i.cyl(.044, .004, T, (.18, .06 + j * .022, .08), seg=11, bevel=0) for j in range(2)]


@module("st_microwaves")   # two shop microwaves one on the other, .5 x .62 x .42
def st_microwaves(i):
    for y in (0, .315): i.box(.50, .30, .40, "steel_i", (0, y + .155, -.01), bevel=.008, segs=1); i.box(.36, .24, .012, "black", (-.055, y + .155, .195), bevel=.004, segs=1); i.box(.28, .16, .003, "tv", (-.055, y + .155, .2025), bevel=0); i.box(.09, .24, .012, "iron_i", (.195, y + .155, .195), bevel=.003, segs=1); i.box(.06, .030, .003, "led_g", (.195, y + .235, .2025), bevel=0); [i.box(.018, .018, .003, "clingrey", (.175 + (k % 3) * .021, y + .19 - (k // 3) * .026, .2025), bevel=0) for k in range(12)] if not FAR(i) else None; i.rod((.128, y + .07, .222), (.128, y + .24, .222), .008, "steel_i", 6, 0)


@module("st_steamer")   # .42 x .66 x .40: a glass steamer of buns and yams
def st_steamer(i):
    i.box(.42, .14, .38, "steel_i", (0, .07, 0), bevel=.008, segs=1); i.box(.42, .05, .38, "steel_i", (0, .635, 0), bevel=.008, segs=1); [i.box(.018, .46, .018, "steel_i", (sx * .20, .37, sz * .18), bevel=0) for sx in (-1, 1) for sz in (-1, 1)]; i.box(.10, .04, .004, "led_a", (.12, .09, .192), bevel=0); i.box(.20, .06, .004, T, (-.08, .09, .192), bevel=0); g = np.random.default_rng(2)
    for r, y in enumerate((.155, .31, .465)):
        i.box(.40, .008, .36, "steel_i", (0, y, 0), bevel=0)
        for k in range(6): (i.blob(.10, .068, .10, "bunw", (-.125 + (k % 3) * .125, y + .037, -.08 + (k // 3) * .15), nu=9, nv=6) if r else i.blob(.12, .055, .06, "brick", (-.12 + (k % 3) * .12, y + .032, -.07 + (k // 3) * .13), (0, g.uniform(-20, 20), 0), nu=9, nv=6)) if g.random() < .72 else None


@module("st_kiosk")   # .6 x 1.6 x .5: a ticket and bill machine: a sloping screen, a printer's mouth, a shelf, a speaker
def st_kiosk(i):
    i.box(.60, .80, .44, T, (0, .43, -.02), bevel=.015, segs=2); i.box(.62, .03, .50, "shopwhite", (0, .845, 0), bevel=.008, segs=1); i.slab([(-.23, 0), (.20, 0), (-.02, .74), (-.23, .74)], .58, "shopwhite", "x", (0, .86, 0), bevel=.012, segs=1); i.box(.46, .34, .010, "black", (0, 1.17, .108), (-16.5, 0, 0), .004, 1); i.box(.42, .30, .003, "scr", (0, 1.17, .1145), (-16.5, 0, 0), 0); i.box(.50, .10, .010, T, (0, 1.45, .028), (-16.5, 0, 0), .003, 1); i.box(.20, .012, .02, "black", (-.12, .93, .183), bevel=0); i.box(.16, .10, .001, "paper", (-.12, .90, .225), (-70, 0, 0), 0); i.box(.08, .05, .015, "black", (.17, .94, .180), (-10, 0, 0), .003, 1); i.box(.40, .22, .004, "shopwhite", (0, .55, .203), bevel=0); [i.box(.30, .010, .001, "tag_r" if k == 0 else "black", (0, .62 - k * .035, .2055), bevel=0) for k in range(4)]; i.box(.56, .06, .40, "black", (0, .03, -.02), bevel=0)


@module("st_atm")   # .7 x 1.7 x .6: a cash machine: a hood, a screen, keys, the card's and the notes' mouths
def st_atm(i):
    i.box(.70, .86, .56, "shopgrey", (0, .45, -.02), bevel=.02, segs=2); i.slab([(-.30, 0), (.26, 0), (.06, .20), (.06, .62), (.22, .76), (.22, .82), (-.30, .82)], .70, T, "x", (0, .88, 0), bevel=.012, segs=1); i.box(.40, .30, .010, "black", (-.06, 1.31, .062), bevel=.004, segs=1); i.box(.35, .25, .003, "scr", (-.06, 1.31, .0685), bevel=0); [i.box(.03, .018, .010, "steel_i", (-.06 + s * .225, 1.22 + k * .05, .066), bevel=0) for s in (-1, 1) for k in range(4)]
    A = (-45, 0, 0); i.box(.22, .012, .17, "steel_i", (-.10, .985, .165), (45, 0, 0), .003, 1); [i.box(.030, .010, .022, "shopwhite" if k < 9 else ("tag_r", "tag_y", "led_g")[k - 9], (-.165 + (k % 3) * .042 + (0 if k < 9 else 0), 1.030 - (k // 3 if k < 9 else 0) * .024, .128 + (k // 3 if k < 9 else 0) * .024), (45, 0, 0), 0) if k < 9 else i.box(.04, .010, .022, ("tag_r", "tag_y", "led_g")[k - 9], (-.018, 1.030 - (k - 9) * .024, .128 + (k - 9) * .024), (45, 0, 0), 0) for k in range(12)]; i.box(.12, .016, .02, "black", (.20, 1.33, .066), bevel=0); i.box(.14, .05, .012, "steel_i", (.20, 1.33, .058), bevel=.003, segs=1); i.box(.30, .055, .02, "black", (0, .78, .262), bevel=.004, segs=1); i.box(.44, .13, .006, "shopwhite", (0, 1.635, .222), bevel=0); i.box(.20, .06, .002, T, (-.08, 1.635, .2262), bevel=0); i.box(.10, .06, .002, "tag_y", (.12, 1.635, .2262), bevel=0); i.box(.14, .20, .002, "tag_y", (.20, .55, .2612), bevel=0); i.box(.66, .05, .50, "black", (0, .025, -.02), bevel=0)


@module("st_magazines")   # .9 x 1.5 x .34: a magazine rack of three steps (its magazines are goods)
def st_magazines(i):
    [i.slab([(-.16, 0), (.16, 0), (.16, .16), (-.10, 1.5), (-.16, 1.5)], .02, "shopgrey", "x", (s * .44, 0, 0), bevel=.003, segs=1) for s in (-1, 1)]; [(i.box(.88, .012, .13, "shopgrey", (0, y, z), (6, 0, 0), 0), i.box(.88, .05, .008, T, (0, y + .025, z + .066), bevel=0), i.box(.88, .33, .008, "shopwhite", (0, y + .17, z - .06), (-12, 0, 0), 0)) for y, z in ((.18, .075), (.60, .0), (1.02, -.07))]


@module("st_rack")   # a stock rack in the back room, 1.2 x 2.0 x .5: cartons, crates of drinks, a roll of bags
def st_rack(i):
    [i.box(.035, 2.0, .035, "shopgrey", (sx * .58, 1.0, sz * .23), bevel=0) for sx in (-1, 1) for sz in (-1, 1)]; g = np.random.default_rng(12); [i.rod((s * .58, .10, -.23), (s * .58, 1.6, .23), .006, "zinc", 4, 0) for s in (-1, 1)]
    for r, y in enumerate((.12, .62, 1.12, 1.62)):
        i.box(1.18, .025, .48, "shopgrey", (0, y, 0), bevel=0); x = -.56
        while x < .40:
            w = g.uniform(.26, .40); h = g.uniform(.20, .33); u = g.random()
            if u < .16: x += w * .7; continue
            if u < .72: i.box(w, h, .38, "card", (x + w / 2, y + .013 + h / 2, g.uniform(-.03, .03)), (0, g.uniform(-5, 5), 0), .003, 1); i.box(.05, h * .4, .002, "tape_b", (x + w / 2, y + .013 + h * .78, .226), bevel=0) if not FAR(i) else None; i.box(w * .4, h * .28, .002, ("vermil", "blue", "green", "black")[int(g.integers(0, 4))], (x + w * .5, y + .013 + h * .4, .2255), bevel=0)
            else: i.box(.34, .20, .36, ("crate_b", "crate_r")[int(g.integers(0, 2))], (x + .17, y + .113, 0), bevel=.004, segs=1); [i.cyl(.028, .10, ("alu", "red", "glass_brown")[k % 3], (x + .06 + (k % 4) * .074, y + .24, -.10 + (k // 4) * .10), seg=8, bevel=0) for k in range(12)] if not FAR(i) else None; w = .36
            x += w + .02


@module("st_stool")   # a bar stool, .75 high: a steel foot, a round seat
def st_stool(i): i.lathe([(.18, 0), (.18, .012), (.05, .03), (.028, .05), (.028, .66), (.05, .69)], "steel_i", seg=16); i.lathe([(.05, .69), (.165, .70), (.175, .725), (.165, .750), (0, .755)], T, seg=18); i.arc(.13, 0, 360, .009, "steel_i", (0, .26, 0), (90, 0, 0), 17, 5); [i.rod((0, .26, 0), (math.cos(a) * .13, .26, math.sin(a) * .13), .006, "steel_i", 4, 0) for a in (0, 2.09, 4.19)]


@module("st_table")   # a square table of the seating corner, two chairs, a paper cup and a phone left
def st_table(i):
    i.box(.70, .03, .70, "wood_pale", (0, .735, 0), bevel=.010, segs=2); i.lathe([(.24, 0), (.24, .015), (.04, .05), (.03, .08), (.03, .70), (.12, .72)], "iron_i", seg=16)
    for s in (-1, 1): Q = shift(i, s * .64, 0, 0, s * -90); i.blob(.42, .045, .42, T, (0, .45, .02), p=4.4, nu=14, nv=5); i.blob(.40, .30, .035, T, (0, .72, -.20), (-10, 0, 0), p=4, nu=14, nv=7); [i.rod((sx * .15, .44, sz * .15), (sx * .19, 0, sz * .20), .011, "steel_i", 5, 0) for sx in (-1, 1) for sz in (-1, 1)]; [i.rod((sx * .13, .44, -.16), (sx * .13, .62, -.205), .010, "steel_i", 5, 0) for sx in (-1, 1)]; i.T = Q
    H.cup(i, .14, .750, -.10, .036, .10, "clinwhite"); i.cyl(.038, .008, "black", (.14, .853, -.10), seg=11, bevel=0); i.box(.075, .009, .15, "black", (-.10, .755, .12), (0, 24, 0), .003, 1)


@module("st_bar")   # a metre of the bar along the window: a wooden top on brackets, sockets
def st_bar(i): i.box(1.0, .04, .42, "wood_pale", (0, 1.03, 0), bevel=.008, segs=1); [i.slab([(0, 0), (.36, 0), (0, -.30)], .025, "iron_i", "x", (s * .40, 1.01, -.19)) for s in (-1, 1)]; i.box(.12, .075, .012, "clinwhite", (.20, .90, -.20), bevel=.003, segs=1)


@module("st_bins")   # three recycling bins under one hood, 1.2 x 1.0 x .4, a can on the lid
def st_bins(i): i.box(1.22, .06, .42, "shopgrey", (0, .97, 0), bevel=.012, segs=1); i.box(1.20, .06, .38, "black", (0, .03, 0), bevel=0); [(i.box(.385, .86, .38, m, (x, .49, 0), bevel=.010, segs=1), i.box(.24, .10, .01, "inside", (x, .80, .189), bevel=0), i.box(.20, .16, .004, "clinwhite", (x, .52, .1925), bevel=0), i.box(.08, .08, .002, m, (x, .53, .195), (0, 0, 45), 0)) for x, m in ((-.40, "green"), (0, "blue"), (.40, "shopgrey"))]; i.cyl(.033, .12, "red", (.36, 1.06, .05), seg=12, bevel=.002); i.blob(.10, .05, .09, "paper", (-.40, 1.02, 0), p=2, rough=.012, nu=8, nv=5)


@module("st_baskets")   # shopping baskets stacked by the door
def st_baskets(i): [(i.slab([(-.13, 0), (.13, 0), (.155, .20), (-.155, .20)], .42, T, "x", (0, .02 + k * .055, 0), bevel=.006, segs=1), i.box(.44, .02, .33, T, (0, .215 + k * .055, 0), bevel=.006, segs=1)) for k in range(4)]; i.box(.40, .01, .28, "inside", (0, .392, 0), bevel=0); i.tube([(-.20, .39, 0), (-.16, .46, .06), (.16, .46, .06), (.20, .39, 0)], .010, "black", 5)


@module("st_freezer")   # a chest of ice cream, 1.0 x .9 x .6: sliding glass lids, the brand's band
def st_freezer(i): i.box(1.0, .80, .60, "shopwhite", (0, .44, 0), bevel=.02, segs=2); i.box(1.004, .20, .604, T, (0, .60, 0), bevel=.006, segs=1); i.box(.96, .05, .56, "shopgrey", (0, .86, 0), bevel=.008, segs=1); [i.box(.46, .012, .50, "glass_st", (s * .23, .888 + .008 * (s > 0), 0), bevel=0) for s in (-1, 1)]; [i.box(.05, .02, .30, "shopgrey", (s * .02, .902, 0), bevel=0) for s in (-1, 1)]; i.box(.50, .10, .002, "shopwhite", (0, .60, .3035), bevel=0); [i.cyl(.03, .02, "tyre", (sx * .42, .025, sz * .22), (0, 0, 90), 8, 0) for sx in (-1, 1) for sz in (-1, 1)]


@module("st_parcels")   # parcels waiting on a metre of shelf (st_shelf's levels): boxes and soft bags with their labels out
def st_parcels(i):
    g = np.random.default_rng(31)
    for y in LEVELS[:3]:
        x = -.47
        while x < .30:
            w, h, d = g.uniform(.14, .30), g.uniform(.10, .30), g.uniform(.20, .32); u = g.random(); c = x + w / 2
            if u < .72: i.box(w, h, d, "card", (c, y + .010 + h / 2, .16 - d / 2), (0, g.uniform(-4, 4), 0), .003, 1); i.box(.045, .002, d, "tape_b", (c, y + .011 + h, .16 - d / 2), bevel=0)
            else: i.blob(w, h * .7, d * .8, ("clingrey", "tag", "black")[int(g.integers(0, 3))], (c, y + .010 + h * .35, .16 - d * .4), p=3, rough=.008, nu=10, nv=6)
            i.box(min(w * .7, .12), min(h * .5, .08), .002, "clinwhite", (c, y + .010 + h * .45, .170), bevel=0); [i.box(.004, .025, .001, "black", (c - .03 + k * .009, y + .010 + h * .42, .1715), bevel=0) for k in range(7)] if not FAR(i) else None
            x += w + g.uniform(.01, .05)


# --- the last shift (WP-258): what Zhen works with while they talk
@module("st_mop")   # a mop along y, its cords' ends at 0, 1.42 long
def st_mop(i):
    i.rod((0, .26, 0), (0, 1.38, 0), .0125, "blue", 9, 0); i.cyl(.0155, .07, "black", (0, 1.385, 0), seg=10, bevel=.004); i.box(.17, .035, .045, "shopgrey", (0, .265, 0), bevel=.008, segs=1); i.cyl(.020, .08, "shopgrey", (0, .315, 0), seg=10, bevel=.003)
    g = np.random.default_rng(258); n = 11 if FAR(i) else 72; i.blob(.17, .10, .075, "cloth_grey", (0, .215, 0), nu=10, nv=6)
    for k in range(n):      # cords out to every side of it, down and along the floor
        x = (-.5 + (k % 12 + .5) / 12) * .155; t = k * 2.39996 + g.uniform(-.2, .2); o = g.uniform(.05, .145); dx, dz = math.cos(t) * o, math.sin(t) * o
        i.tube([(x, .268, math.copysign(.012, dz)), (x + dx * .45, .19 + g.uniform(-.02, .02), dz * .55), (x + dx * .85, .075, dz * .95), (x + dx * 1.1, .010, dz * 1.2), (x + dx * 1.3, .008, dz * 1.45)], .0088 if not FAR(i) else .017, ("cloth_white", "cloth_grey", "cloth_white", "shopgrey")[k % 4], 5)


@module("st_bucket")   # its bucket on castors, .48 x .62 x .32, the wringer on one end, grey water in it
def st_bucket(i):
    Y = "yellow"; i.slab([(-.20, .07), (.20, .07), (.235, .37), (-.235, .37)], .25, Y, "z", (0, 0, 0), bevel=.02, segs=2); i.box(.42, .004, .22, "water", (0, .373, 0), bevel=0)
    [i.box(.48, .022, .022, Y, (0, .378, s * .130), bevel=.006, segs=1) for s in (-1, 1)]; [i.box(.022, .022, .26, Y, (s * .235, .378, 0), bevel=.006, segs=1) for s in (-1, 1)]
    [(i.cyl(.030, .022, "rubber", (sx * .16, .030, sz * .10), (0, 0, 90), 12, .003), i.box(.03, .04, .03, "shopgrey", (sx * .16, .065, sz * .10), bevel=0)) for sx in (-1, 1) for sz in (-1, 1)]
    i.slab([(.045, .36), (.235, .36), (.255, .60), (.025, .60)], .23, "shopgrey", "z", bevel=.010, segs=1); [i.box(.012, .17, .006, "black", (.075 + k * .030, .48, .1175), bevel=0) for k in range(5)]; i.box(.17, .004, .17, "black", (.14, .602, 0), bevel=0)
    i.cyl(.016, .030, "steel_i", (.14, .54, -.125), (90, 0, 0), 10, .003); i.rod((.14, .54, -.134), (.33, .78, -.134), .010, "steel_i", 7, 0); i.cyl(.016, .10, "black", (.348, .803, -.134), (0, 0, -38), 9, .004); i.tube([(-.235, .36, -.10), (-.33, .50, -.10), (-.33, .50, .10), (-.235, .36, .10)], .008, "steel_i", 6)


@module("st_wetsign")   # the folding board for a wet floor, .30 x .62 x .32: a triangle, and somebody slipping in it
def st_wetsign(i):
    for s in (-1, 1):
        c, a = math.cos(math.radians(13)), math.sin(math.radians(13)); P = lambda x, y, o=.0075: (x, y * c - s * 0 - o * a, s * (.148 - y * a + o * c)); r = (-13 * s, 0 if s > 0 else 180, 0)
        i.box(.30, .62, .012, "yellow", (0, .31 * c, s * (.148 - .31 * a)), (-13 * s, 0, 0), .006, 1)
        T3 = [(-.105, .20), (.105, .20), (0, .385)]; [i.rod(P(*T3[k]), P(*T3[(k + 1) % 3]), .0065, "black", 5, 0) for k in range(3)]
        i.blob(.030, .030, .012, "black", P(-.012, .325), nu=8, nv=6); [i.rod(P(*a_), P(*b_), .0075, "black", 5, 0) for a_, b_ in (((-.008, .307), (.018, .262)), ((.018, .262), (.052, .272)), ((.018, .262), (-.022, .232)), ((-.004, .300), (.034, .306)), ((-.004, .300), (-.040, .285)))]
        [i.box(.18 - k * .05, .014, .004, "black", P(0, .150 - k * .032), (-13 * s, 0, 0), 0) for k in range(2)]
    i.cyl(.012, .28, "yellow", (0, .606, 0), (0, 0, 90), 9, .002)


@module("st_carton")   # a delivery carton cut open, .46 x .22 x .36, its flaps out; what is in it lies on y .03
def st_carton(i):
    K_ = "card"; i.box(.46, .010, .36, K_, (0, .006, 0), bevel=0); [i.box(.46, .21, .007, K_, (0, .11, s * .177), bevel=.001, segs=1) for s in (-1, 1)]; [i.box(.007, .21, .35, K_, (s * .227, .11, 0), bevel=.001, segs=1) for s in (-1, 1)]
    [i.box(.44, .005, .15, K_, (0, .198, s * .247), (s * 14, 0, 0), .001, 1) for s in (-1, 1)]; [i.box(.14, .005, .33, K_, (s * .290, .190, 0), (0, 0, -s * 20), .001, 1) for s in (-1, 1)]; i.box(.20, .05, .002, "vermil", (-.08, .13, .1820), bevel=0); i.box(.10, .012, .002, "black", (.12, .15, .1820), bevel=0); i.box(.10, .012, .002, "black", (.12, .125, .1820), bevel=0); i.box(.045, .10, .002, "tape_pack" if "tape_pack" in M else "paper", (0, .15, -.1820), bevel=0)


@module("st_wallphone")   # a telephone on the wall (behind at z 0), its middle at y 0: .23 x .25 x .09, the handset on its hook, the cord down and up again
def st_wallphone(i):
    C = "cream"; i.box(.20, .24, .050, C, (.015, 0, .026), bevel=.012, segs=2); i.box(.105, .125, .006, "shopgrey", (.055, -.035, .053), bevel=.003, segs=1); [i.box(.024, .020, .008, "shopwhite", (.055 + (k % 3 - 1) * .032, .010 - (k // 3) * .029, .058), bevel=.002, segs=1) for k in range(12)]
    i.box(.10, .030, .004, "vermil", (.055, .075, .053), bevel=0); [i.box(.008, .016, .003, "shopwhite", (.055 + (k - 1) * .016, .075, .056), bevel=0) for k in range(3)]; i.box(.05, .018, .03, C, (-.060, .078, .055), bevel=.004, segs=1)
    i.tube([(-.062, .085, .078), (-.062, .045, .100), (-.062, -.045, .100), (-.062, -.085, .078)], .0135, C, 9); [i.cyl(.027, .030, C, (-.062, s * .088, .070), (90, 0, 0), 14, .006) for s in (-1, 1)]
    n = 28 if FAR(i) else 84; i.tube([(-.062 + .05 * t + math.cos(t * 2 * math.pi * 13) * .009, -.10 - .17 * math.sin(math.pi * t), .050 + math.sin(t * 2 * math.pi * 13) * .009) for t in np.linspace(0, 1, n)], .0026, C, 4)


@module("st_paper")   # yesterday's newspaper, folded: .27 x .20 lying, the headline up
def st_paper(i):
    [i.box(.27 - k * .004, .0045, .20 - k * .003, "paper", (0, .003 + k * .0042, k * .0008), (0, k * .8, 0), .001, 1) for k in range(4)]; y = .0182; i.box(.235, .0008, .020, "vermil", (0, y, -.078), (0, 2.4, 0), 0); i.box(.22, .0008, .016, "black", (-.004, y, -.050), (0, 2.4, 0), 0); i.box(.10, .0008, .075, "grey", (-.062, y, .010), (0, 2.4, 0), 0)
    [i.box(.105 - (k % 4 == 3) * .04, .0008, .0035, "grey_dark", (.062 - (k % 4 == 3) * .02, y, -.022 + k * .0092), (0, 2.4, 0), 0) for k in range(11)]; [i.box(.10, .0008, .0035, "grey_dark", (-.062, y, .060 + k * .0092), (0, 2.4, 0), 0) for k in range(3)]


@module("st_eggs")   # two tea eggs in a paper cup: .10 x .10
def st_eggs(i):
    i.lathe([(.036, 0), (.050, .062), (.052, .064), (.047, .060), (.034, .012), (0, .012)], "shopwhite", seg=16); i.lathe([(.0455, .030), (.0488, .046)], "blue", seg=16); [i.blob(.050, .058, .050, "tea_egg", (s * .019, .062, s * .009), (12 * s, 0, 18 * s), nu=11, nv=8) for s in (-1, 1)]
