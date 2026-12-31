"""What can be searched (WP-208): the containers' looks, each the size its box had (game/world/objects/containers). As modules.py: the front to +z, the
foot at y 0, the middle of the box at x 0, z 0. Their enamel takes the copy's own colour ("tint")."""
import math
import numpy as np
from modules import module, FAR, M, W
import modules_lab, modules_air
P, TM = "tint_plastic", "tint_metal"


def handle(i, x, y, z, w=.12): i.tube([(x - w / 2, y, z), (x - w / 2, y, z + .028), (x + w / 2, y, z + .028), (x + w / 2, y, z)], .006, "sst", 5)


@module("s_drawer_unit")   # three drawers on castors, the middle one not quite shut, .5 x .72 x .55
def s_drawer_unit(i):
    i.box(.48, .60, .50, TM, (0, .375, -.02), bevel=.006, segs=1); i.box(.50, .022, .55, "laminate", (0, .709, 0), bevel=.005, segs=1); i.box(.44, .54, .01, "inside", (0, .375, .232), bevel=0)
    for k, (y, h, o) in enumerate(((.605, .13, 0), (.455, .15, .045), (.225, .29, 0))): i.box(.455, h - .008, .018, TM, (0, y, .243 + o), bevel=.004, segs=1); handle(i, 0, y + h * .22, .252 + o, .14); i.box(.07, .03, .003, "paper", (-.15, y + h * .22, .2535 + o), bevel=0); (i.box(.43, .09, .28, "zinc", (0, y - .02, .12), bevel=0) if o else None)
    i.cyl(.011, .006, "sst", (.18, .645, .256), (90, 0, 0), 9, 0); [i.blob(.05, .06, .05, "tyre", (x, .035, z), nu=7, nv=5) for x in (-.19, .19) for z in (-.20, .18)]; i.box(.20, .014, .28, "paper", (.08, .727, -.06), (0, 13, 0), 0); i.box(.22, .02, .16, "blue", (-.10, .73, .08), (0, -8, 0), .003, 1)


@module("s_cabinet")   # an enamelled cupboard of two doors, .6 x .7 x .22, one ajar
def s_cabinet(i):
    i.box(.60, .70, .20, TM, (0, .35, -.01), bevel=.005, segs=1); i.box(.56, .66, .008, "inside", (0, .35, .090), bevel=0); i.box(.288, .672, .016, TM, (-.146, .35, .100), bevel=.004, segs=1); T = i.T.copy()
    import mathutils; from item_lib import rot
    i.T = T @ mathutils.Matrix.Translation((.290, 0, .100)) @ rot(0, 11, 0); i.box(.288, .672, .016, TM, (-.144, .35, 0), bevel=.004, segs=1); i.box(.012, .09, .02, "sst", (-.262, .37, .018), bevel=.003, segs=1); i.T = T; i.box(.012, .09, .02, "sst", (-.028, .37, .117), bevel=.003, segs=1)
    [i.box(.17, .007, .004, "inside", (-.146, .59 + k * .018, .1085), bevel=0) for k in range(4)]; i.box(.10, .045, .003, "paper", (-.17, .50, .1085), bevel=0); [i.cyl(.006, .06, "sst", (s * .290, y, .104), seg=6, bevel=0) for s in (-1, 1) for y in (.12, .58)]; i.box(.03, .10, .10, "card", (.10, .13, .04), bevel=0)


@module("s_fridge")   # a refrigerator of two doors, .7 x 1.8 x .7: magnets, a bill, a calendar page, old tape
def s_fridge(i):
    i.box(.68, 1.70, .60, P, (0, .93, -.045), bevel=.02, segs=2); i.box(.62, .07, .54, "black", (0, .05, -.03), bevel=0); i.box(.66, 1.68, .02, "clingrey", (0, .93, .262), bevel=0); [i.box(.69, h, .065, P, (0, y, .305), bevel=.022, segs=2) for y, h in ((1.505, .52), (.665, 1.13))]
    [i.tube([(-.27, y0, .335), (-.27, y0 + .02, .372), (-.27, y1 - .02, .372), (-.27, y1, .335)], .013, "clingrey", 6) for y0, y1 in ((1.30, 1.56), (.84, 1.16))]; i.box(.09, .022, .004, "sst", (.24, 1.70, .3385), bevel=0)
    i.box(.15, .21, .002, "paper", (.06, 1.02, .3385), (0, 0, 4), 0); i.box(.12, .10, .002, "yellow", (.20, .88, .3385), (0, 0, -7), 0); i.box(.17, .12, .002, "pink", (.02, .82, .3388), (0, 0, 2), 0); [i.cyl(.013, .008, m, (x, y, .342), (90, 0, 0), 9, 0) for x, y, m in ((.06, 1.10, "red"), (.20, .92, "blue"), (.02, .86, "green"), (.15, 1.52, "vermil"))]
    i.box(.62, 1.4, .02, "clingrey", (0, .95, -.355), bevel=0); i.box(.30, .10, .24, "card", (-.10, 1.83, -.08), (0, 12, 0), .004, 1) if False else None


@module("s_locker")   # a steel locker, .5 x 1.9 x .5: vents, a hasp, a name slip, the door sprung
def s_locker(i):
    i.box(.50, 1.84, .46, TM, (0, .96, -.02), bevel=.005, segs=1); i.box(.46, 1.80, .008, "inside", (0, .96, .211), bevel=0); i.box(.47, 1.80, .018, TM, (0, .96, .226), (0, 1.6, 0), .004, 1); [i.box(.24, .010, .006, "inside", (0, y0 + k * .030, .2385), (0, 1.6, 0), 0) for y0 in (1.60, .22) for k in range(3 if FAR(i) else 5)]
    i.box(.026, .15, .022, "sst", (-.185, 1.02, .240), bevel=.004, segs=1); i.arc(.020, 0, 180, .005, "sst", (-.185, .955, .262), (0, 90, 0), 9, 5); i.box(.040, .042, .016, "brass" if "brass" in M else "goldleaf", (-.185, .925, .262), (0, 20, 0), .004, 1); i.box(.11, .045, .003, "paper", (.06, 1.40, .2375), (0, 1.6, 0), 0); i.box(.09, .09, .003, "vermil", (.07, 1.16, .2378), (0, 1.6, 45), 0); [i.box(.05, .04, .05, "gunmetal", (x, .02, z), bevel=0) for x in (-.21, .21) for z in (-.20, .17)]


@module("s_shelf")   # a rack of four shelves, 1.2 x 1.6 x .4, half emptied: boxes, tins, bottles, a carton fallen over
def s_shelf(i):
    [i.box(.035, 1.6, .035, TM, (x, .80, z), bevel=0) for x in (-.582, .582) for z in (-.18, .18)]; Y = (.08, .48, .88, 1.28, 1.585); [i.box(1.17, .022, .39, TM, (0, y, 0), bevel=.003, segs=1) for y in Y]; [i.box(1.17, .035, .006, "paper" if k == 2 else "clinwhite", (0, y - .012, .198), bevel=0) for k, y in enumerate(Y)]; [i.rod((s * .582, .1, -.18), (s * .582, 1.5, .18), .006, "zinc", 4, 0) for s in (-1, 1)]
    g = np.random.default_rng(21); C = ("card", "red", "blue", "clinwhite", "teal", "yellow", "vermil", "green", "cream")
    for r in range(4):
        x = -.54
        while x < .50:
            u = g.random(); y = Y[r] + .011; z = g.uniform(-.04, .08)
            if u < .26: x += g.uniform(.08, .22); continue
            if u < .52: w, h, d = g.uniform(.12, .24), g.uniform(.10, .26), g.uniform(.16, .28); m = C[int(g.integers(0, 9))]; i.box(w, h, d, m, (x + w / 2, y + h / 2, z - .02), (0, g.uniform(-9, 9), 0), .003, 1); (i.box(w * .7, h * .4, .002, "paper", (x + w / 2, y + h * .5, z - .02 + d / 2 + .012), bevel=0) if g.random() < .5 and not FAR(i) else None); x += w + .02
            elif u < .78 or FAR(i): n = int(g.integers(2, 5)); m = C[int(g.integers(1, 9))]; [(i.cyl(.036, .11, m, (x + .04 + k * .078, y + .055, z + g.uniform(-.02, .02)), seg=9, bevel=0), i.cyl(.034, .006, "zinc", (x + .04 + k * .078, y + .113, z), seg=9, bevel=0) if not FAR(i) else None) for k in range(n)]; x += n * .078 + .03
            else: modules_lab.bottles(i, x, x + .24, y, z, 3, int(g.integers(0, 99))); x += .26
    i.box(.20, .16, .28, "card", (.30, .175, .06), (0, 34, 90), .004, 1)


@module("s_bag")   # somebody's travel bag, .45 x .3 x .25, zipped, its handles fallen over
def s_bag(i):
    n = 8 if FAR(i) else 12; ring = [(x, .125 + .012 * math.sin(x * 9), .125 * q, .120 * q) for x, q in ((-.225, .45), (-.215, .82), (-.17, 1.0), (-.06, 1.03), (.06, .98), (.17, 1.0), (.215, .84), (.225, .45))]; modules_air.ring_loft(i, ring, "tint_cloth", n, 60)
    i.tube([(-.19, .249, -.005), (-.06, .262, .004), (.06, .252, -.004), (.19, .246, .005)], .006, "zinc", 5); [i.cyl(.134, .014, "black", (s * .165, .125, 0), (0, 0, 90), 14, .003) for s in (-1, 1)]
    for z in (-1, 1): i.tube([(-.10, .04, z * .108), (-.10, .12, z * .133), (-.10, .20, z * .118), (-.09, .27, z * .085), (-.05, .315, z * (.07 if z > 0 else .12)), (.05, .315, z * (.07 if z > 0 else .12)), (.09, .27, z * .085), (.10, .20, z * .118), (.10, .12, z * .133), (.10, .04, z * .108)], .008, "black", 6)
    i.box(.15, .10, .012, "tint_cloth", (0, .10, .124), (-6, 0, 0), .004, 1); i.box(.04, .07, .003, "yellow", (.14, .19, .117), (-24, 0, 12), 0)
