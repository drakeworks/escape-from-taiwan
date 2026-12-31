"""What stands in a Taiwanese flat (WP-204): the kitchen's steel worktop with its hob and rice cooker, the rosewood bench, the tea table, the
television, beds, a small shrine, the bathroom, and what lies about. As modules.py: metres; the back at -z, the front to +z, the foot at y 0;
what hangs on a wall has the wall at z 0. "tint" takes each copy's colour."""
import math
import numpy as np
from modules import module, FAR, bar, tri, M, K, W, RED
from modules_coast import cloth
from item_lib import rot
M.update({"enamel": ((.70, .70, .67), .22, 0, None), "rosewood": ((.115, .040, .022), .38, 0, None), "rosewood_d": ((.060, .022, .013), .45, 0, None), "ply_y": ((.42, .29, .16), .55, 0, None), "quilt_w": ((.58, .55, .49), .95, 0, None), "cook_red": ((.36, .022, .020), .30, 0, None), "tv": ((.008, .009, .011), .10, 0, None), "jug": ((.10, .24, .42), .16, 0, None), "bottle": ((.42, .52, .56), .12, 0, None), "candle_e": ((.95, .12, .05), .4, 0, None), "tatami": ((.42, .37, .21), .95, 0, None), "tape_b": ((.36, .27, .15), .4, 0, None), "melamine": ((.62, .64, .55), .3, 0, None), "chrome_i": ((.50, .52, .53), .20, .35, None), "steel_i": ((.40, .41, .41), .34, .35, None), "iron_i": ((.045, .047, .050), .45, .2, None), "mirror_i": ((.30, .33, .34), .05, .35, None), "marker": ((.02, .03, .10), .8, 0, None)})
import mathutils
def shift(i, x=0, y=0, z=0, ry=0): T = i.T.copy(); i.T = T @ mathutils.Matrix.Translation((x, y, z)) @ rot(0, ry, 0); return T


def bowl(i, x, y, z, q=.06, m="enamel"): i.lathe([(q * .45, 0), (q * .5, q * .12), (q, q * .75), (q * .94, q * .75), (q * .42, q * .2), (0, q * .2)], m, (x, y, z), seg=12)
def cup(i, x, y, z, q=.035, h=.08, m="enamel"): i.lathe([(q * .8, 0), (q, h), (q * .88, h), (q * .7, .01), (0, .01)], m, (x, y, z), seg=10)
def pot(i, x, y, z, q=.11, h=.10, m="steel_i", lid=True): i.lathe([(q * .92, 0), (q, .02), (q, h), (q * .96, h)] + ([(q * .5, h + .025), (0, h + .03)] if lid else [(q * .9, .02), (0, .02)]), m, (x, y, z), seg=18); (i.cyl(.016, .02, "black", (x, y + h + .04, z), seg=8, bevel=0) if lid else None); [i.box(.05, .012, .03, "black", (x + s * (q + .02), y + h * .75, z), bevel=0) for s in (-1, 1)]
def sauce(i, x, y, z, h, m, cap="red", band="paper"): i.lathe([(.030, 0), (.032, h * .62), (.014, h * .82), (.013, h)], m, (x, y, z), seg=9); i.cyl(.016, .022, cap, (x, y + h + .008, z), seg=8, bevel=0); i.cyl(.0328, h * .28, band, (x, y + h * .34, z), seg=9, bevel=0)


# ================================================================ the kitchen
@module("kitchen_run")   # 2.4 m of kitchen on its wall (z 0): cupboards, a steel worktop, the sink, a two-ring hob, a hood, cupboards above
def kitchen_run(i):
    i.box(2.40, .74, .52, "tint", (0, .47, .26), bevel=0); i.box(2.40, .10, .46, "black", (0, .05, .24), bevel=0)
    for k in range(5): i.box(.462, .56, .018, "tint", (-.96 + k * .48, .42, .529), bevel=.006, segs=1); i.box(.10, .014, .022, "steel_i", (-.96 + k * .48, .665, .545), bevel=0)
    [i.box(.462, .115, .018, "tint", (-.96 + k * .48, .770, .529), bevel=.006, segs=1) for k in range(5)]; i.box(2.42, .035, .60, "steel_i", (0, .862, .30), bevel=.006, segs=2); i.box(2.42, .09, .018, "steel_i", (0, .92, .012), bevel=.003, segs=1)
    i.box(.56, .004, .40, "iron_i", (-.50, .8805, .31), bevel=0); i.box(.50, .006, .34, "steel_i", (-.50, .8825, .31), bevel=0); [i.box(a, .012, b, "steel_i", (-.50 + x, .884, .31 + z), bevel=0) for a, b, x, z in ((.60, .02, 0, .21), (.60, .02, 0, -.21), (.02, .42, .29, 0), (.02, .42, -.29, 0))]; i.box(.46, .004, .30, "iron_i", (-.50, .8865, .31), bevel=0); i.cyl(.03, .006, "chrome_i", (-.50, .890, .31), seg=12, bevel=0)
    i.tube([(-.50, .88, .07), (-.50, 1.12, .07), (-.50, 1.19, .13), (-.50, 1.17, .22), (-.50, 1.12, .23)], .012, "chrome_i", 7); [i.cyl(.022, .03, "chrome_i", (-.50 + s * .09, .905, .07), seg=9, bevel=.003) for s in (-1, 1)]
    i.box(.70, .07, .40, "steel_i", (.62, .912, .33), bevel=.012, segs=2); i.box(.70, .06, .010, "black", (.62, .905, .533), bevel=0); [i.cyl(.026, .022, "iron_i", (.62 + s * .22, .905, .545), (90, 0, 0), 10, .003) for s in (-1, 1)]
    for s in (-1, 1): i.cyl(.055, .022, "iron_i", (.62 + s * .17, .958, .32), seg=14, bevel=.004); i.arc(.105, 0, 360, .007, "black", (.62 + s * .17, .978, .32), (90, 0, 0), 17, 5); [i.box(.08, .012, .010, "black", (.62 + s * .17 + math.cos(a) * .08, .978, .32 + math.sin(a) * .08), (0, -math.degrees(a), 0), 0) for a in (.4, 1.97, 3.54, 5.1)]
    i.lathe([(.06, 0), (.13, .03), (.18, .085), (.172, .085), (.12, .035), (0, .012)], "iron_i", (.45, .986, .32), seg=20); i.rod((.45, 1.055, .49), (.47, 1.10, .74), .013, "wood_dark", 7, 0); pot(i, .80, .986, .32, .10, .13)
    i.box(.76, .06, .46, "steel_i", (.62, 1.60, .25), bevel=.008, segs=1); i.slab([(0, 0), (.46, 0), (.30, .13), (0, .13)], .76, "steel_i", "x", (.62, 1.63, .02)); i.box(.22, .50, .20, "steel_i", (.62, 2.0, .12), bevel=0); [i.box(.30, .006, .34, "black", (.62 + s * .17, 1.568, .25), bevel=0) for s in (-1, 1)]; i.box(.10, .02, .006, "black", (.62, 1.60, .483), bevel=0)
    i.box(1.30, .62, .30, "tint", (-.55, 1.86, .15), bevel=0); [i.box(.418, .59, .016, "tint", (-.98 + k * .43, 1.86, .309), (0, -34 if k == 2 and False else 0, 0), .005, 1) for k in range(3)]; [i.box(.012, .09, .02, "steel_i", (-.98 + k * .43 + .16, 1.64, .325), bevel=0) for k in range(3)]
    # what stands on it
    i.box(.44, .012, .28, "chrome_i", (-1.00, .905, .28), bevel=0); [i.rod((-1.20 + k * .05, .91, .16), (-1.20 + k * .05, 1.02, .16), .0035, "chrome_i", 4, 0) for k in range(9)]; [i.lathe([(.02, 0), (.10, .012), (.098, .018), (0, .008)], ("enamel", "melamine")[k % 2], (-1.15 + k * .05, 1.005, .28), (0, 0, 84), 16) for k in range(5)]; [bowl(i, -.90 + k * .012, .915 + k * .022, .30, .058, ("enamel", "melamine", "enamel")[k]) for k in range(3)]
    i.lathe([(.135, 0), (.145, .015), (.145, .185), (.14, .195)], "tint_plastic" if False else "cook_red", (.02, .880, .25), seg=22, bevel=0); i.lathe([(.142, .195), (.138, .21), (.10, .235), (0, .245)], "steel_i", (.02, .880, .25), seg=22); i.cyl(.018, .025, "black", (.02, 1.135, .25), seg=9, bevel=0); [i.box(.025, .03, .06, "black", (.02 + s * .155, 1.02, .25), bevel=.004, segs=1) for s in (-1, 1)]; i.box(.05, .06, .012, "black", (.02, .935, .398), bevel=0); i.box(.02, .02, .008, "red", (.02, .93, .406), bevel=0)
    for k, (h, m, c) in enumerate(((.24, "glass_brown", "red"), (.21, "black", "yellow"), (.26, "broth", "green"), (.17, "amberglass", "red"))): sauce(i, 1.02 + (k % 2) * .075, .880, .10 + (k // 2) * .085, h, m, c)
    i.box(.30, .20, .016, "wood_pale", (-.14, .985, .035), (-9, 0, 0), .004, 1); i.box(.10, .17, .09, "wood_dark", (.215, .955, .10), (-12, 0, 0), .004, 1); [i.box(.012, .07, .018, "black", (.19 + k * .024, 1.07, .075 + .004 * k), (-12, 0, 0), 0) for k in range(3)]; i.rod((.05, 1.46, .015), (1.15, 1.46, .015), .005, "chrome_i", 5, 0)
    [(i.rod((x, 1.45, .025), (x, 1.45 - l, .03), .005, "steel_i", 5, 0), i.blob(.07, .02 if f else .05, .07, "steel_i", (x, 1.45 - l - .02, .035), (80, 0, 0), nu=9, nv=5)) for x, l, f in ((.20, .22, 1), (.29, .25, 0), (.38, .20, 1))]; i.box(.18, .30, .004, "mint", (-.22, .52, .562), (0, 0, 1.5), 0)


@module("table_home")   # a folding table with an oilcloth, stools pushed about it, a paper, the tea things, somebody's bowl
def table_home(i):
    i.box(.90, .022, .90, "ply_y", (0, .735, 0), bevel=.004, segs=1); i.box(.92, .004, .92, "melamine", (0, .748, 0), bevel=0); [i.box(.92, .11, .003, "melamine", (0, .695, s * .461), bevel=0) for s in (-1, 1)]; [i.box(.003, .11, .92, "melamine", (s * .461, .695, 0), bevel=0) for s in (-1, 1)]; [i.box(.90, .012, .0035, "teal", (0, .655, s * .4625), bevel=0) for s in (-1, 1)]
    [i.rod((sx * .40, 0, sz * .36), (-sx * .34, .72, sz * .36), .013, "zinc", 6, 0) for sx in (-1, 1) for sz in (-1, 1)]; [i.rod((s * .17, .36, -.36), (s * .17, .36, .36), .009, "zinc", 5, 0) for s in (0,)]
    for x, z, m, a in ((-.47, .10, "stool_red", 10), (.12, .46, "stool_blue", -16)):
        T = shift(i, x, 0, z, a); i.lathe([(.145, .43), (.15, .455), (.14, .462), (0, .458)], m, seg=16); [i.box(.040, .44, .020, m, (sx * .125, .22, sz * .125), (sz * -5, 45 if sx * sz > 0 else -45, sx * 5), 0) for sx in (-1, 1) for sz in (-1, 1)]; i.arc(.135, 0, 360, .008, m, (0, .20, 0), (90, 0, 0), 13, 4); i.T = T
    i.box(.40, .006, .28, "paper_old", (-.16, .753, -.14), (0, 14, 0), 0); [i.box(.17, .001, .012, "black", (-.24 + (k % 2) * .19, .7568, -.22 + (k // 2) * .045), (0, 14, 0), 0) for k in range(8)] if not FAR(i) else None
    i.lathe([(.055, 0), (.075, .05), (.065, .10), (.03, .115), (0, .12)], "rosewood", (.24, .750, -.18), seg=16); i.tube([(.31, .80, -.18), (.345, .825, -.18), (.365, .87, -.18)], .009, "rosewood", 6); i.arc(.035, -80, 80, .006, "rosewood", (.175, .80, -.18), (0, 180, 0), 8, 5); cup(i, .20, .750, .04, .028, .04); cup(i, .31, .750, .08, .028, .04); bowl(i, -.12, .750, .20, .062); [i.rod((-.24, .756, .14 + k * .012), (-.02, .803, .22 + k * .008), .0028, "vermil", 4, 0) for k in range(2)]


# ================================================================ the bathroom
@module("toilet")   # its back to the wall (z 0)
def toilet(i):
    i.box(.40, .36, .17, "enamel", (0, .60, .095), bevel=.025, segs=2); i.box(.42, .035, .19, "enamel", (0, .795, .097), bevel=.012, segs=2); i.cyl(.018, .012, "chrome_i", (0, .818, .10), seg=10, bevel=.002)
    ring = lambda y, a, b, z: [(math.cos(t) * a, y, z + math.sin(t) * b) for t in np.linspace(0, 6.283, 17)[:-1]]
    i.blob(.27, .38, .46, "enamel", (0, .20, .36), p=2.8, nu=16, nv=8); i.blob(.38, .16, .50, "enamel", (0, .345, .40), p=2.6, nu=18, nv=7); i.blob(.385, .035, .47, "clinwhite", (0, .432, .41), p=2.6, nu=18, nv=5); i.box(.30, .03, .05, "clinwhite", (0, .435, .185), bevel=.008, segs=1); i.box(.22, .05, .20, "enamel", (0, .025, .30), bevel=.01, segs=1)
    i.lathe([(.085, 0), (.10, .22), (.095, .22), (.08, .02), (0, .02)], "stool_blue", (.34, 0, .16), seg=12); [i.blob(.08, .06, .07, "paper", (.33 + .03 * k, .19 + .02 * k, .15 + .02 * (k % 2)), p=2, rough=.012, seed=k, nu=7, nv=5) for k in range(3)]; i.cyl(.045, .10, "clinwhite", (-.30, .05, .10), seg=10, bevel=.004); i.rod((-.30, .08, .10), (-.29, .42, .09), .008, "clinwhite", 6, 0); i.box(.14, .012, .11, "chrome_i", (-.32, .78, .055), bevel=.003, segs=1); i.cyl(.052, .10, "paper", (-.32, .71, .065), (0, 0, 90), 14, 0)


@module("basin")   # a washbasin on its foot, on the wall (z 0)
def basin(i):
    i.lathe([(.11, 0), (.085, .10), (.075, .55), (.11, .68)], "enamel", (0, 0, .17), seg=14); i.lathe([(.10, 0), (.19, .07), (.225, .155), (.228, .175), (.215, .182), (.195, .172), (.165, .09), (.07, .045), (0, .040)], "enamel", (0, .68, .235), seg=22); i.box(.44, .13, .11, "enamel", (0, .80, .055), bevel=.02, segs=2); i.cyl(.020, .004, "chrome_i", (0, .722, .235), seg=10, bevel=0)
    i.tube([(0, .87, .05), (0, .96, .055), (0, .98, .10), (0, .95, .16)], .011, "chrome_i", 7); i.box(.06, .012, .02, "chrome_i", (0, .995, .055), bevel=.003, segs=1); i.box(.075, .025, .05, "melamine", (.155, .878, .06), (0, 20, 0), .009, 2)


@module("mirror_bath")   # a mirror and a shelf with the brushes over a basin; on the wall (z 0), the floor at y 0
def mirror_bath(i):
    i.box(.50, .66, .012, "clinwhite", (0, 1.52, .008), bevel=.003, segs=1); i.box(.46, .62, .004, "mirror_i", (0, 1.52, .016), bevel=0); i.box(.52, .012, .12, "acryl", (0, 1.14, .065), bevel=.003, segs=1); [i.box(.012, .03, .10, "chrome_i", (s * .22, 1.125, .055), bevel=0) for s in (-1, 1)]
    cup(i, -.17, 1.146, .07, .032, .085, "stool_blue"); [i.rod((-.17 + .01 * k, 1.16, .07), (-.195 + .05 * k, 1.325, .06 + .02 * k), .004, ("red", "green")[k], 5, 0) for k in range(2)]; i.box(.035, .022, .13, "clinwhite", (.02, 1.158, .07), (0, 70, 0), .006, 1); i.lathe([(.026, 0), (.028, .12), (.012, .14), (.012, .165)], "teal", (.15, 1.146, .07), seg=10)


@module("towel_rail")   # a towel over its rail; on the wall (z 0), the floor at y 0
def towel_rail(i):
    i.rod((-.21, 1.24, .05), (.21, 1.24, .05), .008, "chrome_i", 6, 0); [i.rod((x, 1.24, 0), (x, 1.24, .05), .008, "chrome_i", 5, 0) for x in (-.20, .20)]; i.box(.30, .52, .010, "tint_cloth", (0, .985, .062), (1, 0, 0), .003, 1); i.box(.30, .38, .010, "tint_cloth", (0, 1.055, .037), (-1, 0, 0), .003, 1); i.cyl(.013, .30, "tint_cloth", (0, 1.243, .05), (0, 0, 90), 8, 0)


@module("shower")   # the wet corner on its wall (z 0): the mixer, the head on its hose, a bucket with a scoop, a stool, bottles
def shower(i):
    i.box(.24, .05, .06, "chrome_i", (0, 1.05, .05), bevel=.012, segs=2); [i.cyl(.026, .04, "chrome_i", (s * .15, 1.05, .05), (0, 0, 90), 10, .003) for s in (-1, 1)]; i.rod((.02, 1.20, .035), (.02, 1.95, .035), .011, "chrome_i", 7, 0); [i.box(.03, .03, .05, "chrome_i", (.02, y, .02), bevel=0) for y in (1.22, 1.93)]
    i.tube([(.02, 1.90, .06), (.02, 1.95, .12), (.02, 1.90, .20)], .013, "chrome_i", 7); i.lathe([(.02, 0), (.055, .03), (.055, .045), (0, .045)], "chrome_i", (.02, 1.905, .20), (150, 0, 0), 14); i.tube([(0, 1.02, .06), (.10, .72, .10), (.20, .70, .10), (.24, 1.1, .08), (.16, 1.6, .07), (.03, 1.86, .06)], .008, "steel_i", 6)
    i.lathe([(.12, 0), (.155, .27), (.165, .27), (.165, .285), (.150, .285), (.112, .01), (0, .01)], "stool_blue", (-.34, .02, .30), seg=18); i.arc(.155, 10, 170, .004, "zinc", (-.34, .29, .30), (62, 0, 0), 11, 4); i.lathe([(.06, 0), (.075, .08), (.068, .08), (.055, .01), (0, .01)], "stool_red", (-.31, .20, .32), (0, 0, 32), 12); i.box(.15, .012, .025, "stool_red", (-.19, .27, .32), (0, 0, 30), 0)
    i.lathe([(.12, .22), (.125, .245), (0, .242)], "stool_red", (.36, 0, .52), seg=14); [i.box(.03, .23, .016, "stool_red", (.36 + sx * .10, .115, .52 + sz * .10), (sz * -5, 45 if sx * sz > 0 else -45, sx * 5), 0) for sx in (-1, 1) for sz in (-1, 1)]
    i.box(.30, .012, .10, "steel_i", (.44, 1.22, .055), bevel=0); i.box(.30, .03, .004, "steel_i", (.44, 1.24, .105), bevel=0); [i.lathe([(.034, 0), (.034, .15), (.014, .17), (.014, .20)], m, (x, 1.228, .055), seg=10) for x, m in ((.34, "green"), (.42, "clinwhite"), (.51, "pink"))]; i.cyl(.06, .006, "steel_i", (.02, .015, .55), seg=14, bevel=0); [i.cyl(.006, .007, "black", (.02 + math.cos(a) * .035, .016, .55 + math.sin(a) * .035), seg=5, bevel=0) for a in np.arange(0, 6.2, 1.05)] if not FAR(i) else None


@module("heater_gas")   # the gas water heater out on the balcony, its flue and pipes; on the wall (z 0), its middle at 1.5
def heater_gas(i):
    i.box(.36, .60, .16, "enamel", (0, 1.5, .09), bevel=.012, segs=2); i.box(.30, .03, .004, "black", (0, 1.62, .1715), bevel=0); i.box(.14, .05, .004, "clingrey", (0, 1.36, .1715), bevel=0); i.cyl(.022, .02, "black", (.10, 1.29, .178), (90, 0, 0), 10, .003); i.tube([(0, 1.80, .09), (0, 1.98, .09), (0, 2.04, .16), (0, 2.04, .34)], .035, "zinc", 9); i.cyl(.05, .03, "zinc", (0, 2.04, .35), (90, 0, 0), 10, .004)
    for x, m in ((-.10, "steel_i"), (0, "yellow"), (.10, "steel_i")): i.tube([(x, 1.20, .09), (x, 1.02, .08), (x * 1.2, .90, .03), (x * 1.2, .55, .03)], .009, m, 6)


# ================================================================ the hall and the living room
@module("shoe_cabinet")   # tilting doors, 1.0 x 1.0 x .36: keys in a dish, a vase, slippers and shoes at its foot, an umbrella
def shoe_cabinet(i):
    C = "tint"; i.box(1.0, .94, .34, C, (0, .49, -.01), bevel=.004, segs=1); i.box(1.04, .025, .38, "ply_y", (0, .975, 0), bevel=.005, segs=1); [i.box(.475, .43, .016, C, (s * .245, .255 + r * .455, .172), (0 if (s, r) != (1, 0) else 7, 0, 0), .005, 1) for s in (-1, 1) for r in range(2)]; [i.box(.12, .014, .022, "steel_i", (s * .245, .43 + r * .455, .188), bevel=0) for s in (-1, 1) for r in range(2)]
    bowl(i, -.30, .988, .02, .075, "glass_green"); [i.arc(.014, 0, 360, .0025, "brass", (-.30 + k * .02, 1.012, .02), (70, k * 40, 0), 9, 4) for k in range(2)]; i.lathe([(.035, 0), (.06, .06), (.055, .15), (.025, .20), (.032, .22)], "jadeg", (.32, .988, -.04), seg=14); [i.rod((.32, 1.2, -.04), (.32 + math.cos(k) * .10, 1.44 + .03 * k, -.04 + math.sin(k * 2) * .06), .003, "bark", 4, 0) for k in range(4)]; i.box(.16, .003, .10, "paper", (-.05, .989, .05), (0, 18, 0), 0); i.box(.22, .001, .10, "paper", (0, .992, .02), (0, -30, 0), 0)
    for x, z, a, m in ((-.36, .34, 6, "stool_blue"), (-.24, .33, -4, "stool_blue"), (.06, .36, 20, "pink"), (.19, .30, 55, "pink")): T = shift(i, x, 0, z, a); i.box(.095, .018, .25, m, (0, .012, 0), bevel=.008, segs=2); i.arc(.045, 0, 180, .009, m, (0, .018, .05), n=8, seg=5); i.T = T
    for x, a in ((.38, -8), (.49, 4)): T = shift(i, x, 0, .33, a); i.blob(.095, .05, .27, "clinwhite", (0, .03, 0), p=3, nu=10, nv=5); i.blob(.09, .07, .19, "vinyl_b", (0, .065, .03), p=2.6, nu=10, nv=6); i.T = T
    i.rod((-.56, .02, .14), (-.52, .84, .0), .012, "vinyl_k", 7, 0, .022); i.arc(.035, 0, 180, .008, "wood_dark", (-.555, .86, 0), (0, 0, 0), 8, 5)


@module("sofa_home")   # a rosewood bench as in every grandmother's living room, 2.1 x .84: carved back, scrolled arms, seat cushions
def sofa_home(i):
    R = "rosewood"; i.box(2.02, .055, .62, R, (0, .335, .02), bevel=.008, segs=1); i.box(2.02, .07, .03, R, (0, .28, .33), bevel=.006, segs=1); [i.box(.075, .36, .075, R, (sx * .97, .18, z), bevel=.008, segs=1) for sx in (-1, 1) for z in (-.33, .33)]; i.box(.06, .33, .06, R, (0, .165, .32), bevel=.006, segs=1)
    [i.box(2.06, h, .045, R, (0, y, z), (-9, 0, 0), .010, 1) for y, h, z in ((.86, .09, -.375), (.44, .06, -.312))]; [i.box(.05, .48, .04, R, (x, .64, -.342), (-9, 0, 0), .005, 1) for x in (-1.0, -.34, .34, 1.0)]
    for s in (-1, 0, 1): i.box(.42, .30, .014, "rosewood_d", (s * .67, .645, -.343), (-9, 0, 0), .006, 1); i.arc(.10, 0, 360, .012, R, (s * .67, .655, -.332), (-9, 0, 0), 15, 5); [i.arc(.055, a, a + 200, .008, R, (s * .67 + math.cos(math.radians(a)) * .13, .655 + math.sin(math.radians(a)) * .09, -.334), (-9, 0, 0), 9, 4) for a in (45, 135, 225, 315)]
    i.box(.62, .055, .05, R, (0, .925, -.386), (-9, 0, 0), .014, 2)
    for s in (-1, 1): i.box(.06, .05, .60, R, (s * .985, .60, -.01), bevel=.014, segs=2); i.cyl(.045, .065, R, (s * .985, .585, .30), (0, 0, 90), 14, .006); i.cyl(.022, .070, "rosewood_d", (s * .985, .585, .30), (0, 0, 90), 10, 0); [i.box(.035, .24, .035, R, (s * .985, .47, z), bevel=.004, segs=1) for z in (-.20, 0, .20)]
    [i.blob(.63, .085, .60, "tint_cloth", (s * .66, .405, .03), p=5.0, nu=16, nv=6) for s in (-1, 0, 1)]; i.blob(.42, .40, .14, "cloth_red", (-.72, .62, -.20), (-22, 8, 12), p=3.4, nu=14, nv=8); i.blob(.40, .38, .13, "curtain", (.70, .61, -.20), (-20, -10, -8), p=3.4, nu=14, nv=8); i.box(.58, .014, .60, "quilt_w", (.30, .456, .085), (0, 8, 0), .005, 1); i.box(.56, .24, .012, "quilt_w", (.32, .335, .375), (0, 6, 0), .004, 1)


@module("tea_table")   # a low table of the same wood, 1.1 x .6 x .42, glass on it: a tea tray, the remote, a magazine, tissues, a fruit bowl
def tea_table(i):
    R = "rosewood"; i.box(1.10, .035, .60, R, (0, .385, 0), bevel=.008, segs=1); i.box(1.06, .008, .56, "glass_st", (0, .408, 0), bevel=0); i.box(.98, .02, .48, R, (0, .13, 0), bevel=.003, segs=1); [i.box(.06, .37, .06, R, (sx * .50, .185, sz * .25), bevel=.006, segs=1) for sx in (-1, 1) for sz in (-1, 1)]; [i.box(.94, .06, .02, R, (0, .34, s * .27), bevel=.003, segs=1) for s in (-1, 1)]
    i.box(.40, .030, .27, "wood_dark", (-.27, .430, .02), bevel=.006, segs=1); [i.box(.36, .004, .012, "black", (-.27, .4462, -.07 + k * .03), bevel=0) for k in range(7)]; i.lathe([(.03, 0), (.046, .025), (.042, .05), (.018, .06), (0, .068)], "brick", (-.33, .446, .0), seg=14); i.tube([(-.285, .47, 0), (-.262, .485, 0), (-.250, .505, 0)], .006, "brick", 5); i.arc(.022, 90, 270, .004, "brick", (-.374, .47, 0), n=8, seg=5); [cup(i, -.22 + (k % 2) * .06, .446, .02 + (k // 2) * .055, .018, .026) for k in range(4)]; i.lathe([(.03, 0), (.036, .055), (.033, .055), (0, .008)], "glass_st", (-.36, .446, .09), seg=12)
    i.box(.050, .018, .17, "black", (.06, .421, .10), (0, 24, 0), .004, 1); [i.cyl(.004, .003, ("clingrey", "red")[k == 0], (.045 + (k % 3) * .012, .4315, .06 + (k // 3) * .02), seg=5, bevel=0) for k in range(9)] if not FAR(i) else None; i.box(.21, .008, .28, "teal", (.36, .417, .06), (0, -12, 0), 0); i.box(.21, .007, .28, "pink", (.35, .4245, .05), (0, 6, 0), 0); i.box(.23, .085, .12, "vermil", (.14, .455, -.16), (0, 8, 0), .004, 1); i.blob(.09, .07, .05, "paper", (.14, .515, -.16), p=2, rough=.012, nu=8, nv=5)
    bowl(i, -.02, .412, -.10 + .02, .0001) if False else None; bowl(i, .42, .412, -.17, .095, "bambooware"); [i.blob(.065, .06, .065, m, (.42 + x, .465 + y, -.17 + z), nu=9, nv=6) for x, y, z, m in ((-.03, 0, .02, "fruit_o"), (.035, 0, -.015, "fruit_o"), (0, .035, 0, "rot"))]; [i.box(.30, .02 + .01 * k, .22, m, (-.15 + .42 * k, .15 + .005 * k, .02), (0, 6 - 14 * k, 0), 0) for k, m in enumerate(("paper_old", "blue"))]


@module("tv_home")   # a low cabinet, 1.6 x .4, a flat television on it, the set-top box, a router, small things
def tv_home(i):
    C = "ply_y"; i.box(1.60, .42, .38, C, (0, .25, 0), bevel=.005, segs=1); i.box(1.64, .025, .42, "rosewood", (0, .472, 0), bevel=.005, segs=1); [i.box(.50, .34, .014, "rosewood", (s * .53, .25, .195), bevel=.004, segs=1) for s in (-1, 1)]; [i.cyl(.012, .02, "brass", (s * .33, .25, .208), (90, 0, 0), 8, .002) for s in (-1, 1)]; i.box(.50, .15, .01, "inside", (0, .34, .191), bevel=0); i.box(.50, .14, .01, "inside", (0, .165, .191), bevel=0); i.box(.36, .05, .02, "black", (-.03, .295, .19), bevel=0); i.box(.04, .012, .003, "led_g", (.08, .30, .202), bevel=0); [i.box(.05, .11, .02, m, (-.20 + k * .055, .155, .19), (0, 0, (0, 0, 0, 7)[k]), 0) for k, m in enumerate(("red", "blue", "clinwhite", "green"))]
    i.box(1.16, .67, .045, "black", (0, .90, -.03), bevel=.006, segs=1); i.box(1.13, .635, .004, "tv", (0, .905, -.0055), bevel=0); i.box(.70, .40, .05, "black", (0, .86, -.075), bevel=.012, segs=1); i.box(.10, .10, .04, "black", (0, .54, -.05), bevel=0); i.box(.50, .014, .22, "black", (0, .492, -.02), bevel=.005, segs=1)
    i.box(.13, .03, .10, "clinwhite", (.70, .50, -.04), bevel=.006, segs=1); [i.rod((.65 + k * .10, .51, -.08), (.645 + k * .11, .64, -.09), .005, "clinwhite", 5, 0) for k in range(2)]; i.blob(.085, .09, .07, "goldleaf", (-.70, .53, .02), p=2.4, nu=10, nv=7); i.blob(.055, .055, .05, "goldleaf", (-.70, .595, .025), nu=9, nv=6); i.box(.02, .06, .02, "goldleaf", (-.665, .62, .02), bevel=0); i.box(.12, .15, .010, "wood_dark", (.52, .56, .09), (-14, -18, 0), .002, 1); i.box(.095, .125, .003, "paper_old", (.52, .562, .097), (-14, -18, 0), 0)
    i.tube([(.10, .60, -.10), (.14, .45, -.22), (.40, .08, -.22), (.72, .03, -.18)], .006, "black", 5)


@module("shrine_home")   # the family's little altar on its shelf, two red lamps, an incense pot, oranges; on the wall (z 0), its shelf at 1.35
def shrine_home(i):
    i.box(.80, .035, .34, "rosewood", (0, 1.35, .17), bevel=.006, segs=1); [i.slab([(0, 0), (.24, 0), (0, -.20)], .03, "rosewood", "x", (s * .32, 1.33, .01)) for s in (-1, 1)]; i.box(.60, .56, .10, "vermil", (0, 1.66, .06), bevel=.006, segs=1); i.box(.50, .44, .012, "goldleaf", (0, 1.65, .112), bevel=.004, segs=1); i.box(.44, .38, .010, "cook_red", (0, 1.65, .118), bevel=0); i.box(.68, .05, .16, "vermil", (0, 1.955, .08), bevel=.01, segs=1); i.box(.60, .03, .13, "goldleaf", (0, 1.918, .075), bevel=0); [i.box(.035, .50, .035, "goldleaf", (s * .275, 1.64, .125), bevel=.004, segs=1) for s in (-1, 1)]
    i.box(.12, .26, .03, "rosewood", (0, 1.60, .14), bevel=.005, segs=1); i.box(.07, .20, .005, "goldleaf", (0, 1.61, .158), bevel=0); i.box(.16, .035, .06, "rosewood", (0, 1.455, .14), bevel=.004, segs=1); i.blob(.16, .07, .06, "goldleaf", (0, 1.76, .135), p=2, nu=10, nv=6)
    for s in (-1, 1): i.lathe([(.035, 0), (.012, .02), (.012, .07), (.034, .088), (.030, .094), (0, .094)], "goldleaf", (s * .30, 1.368, .24), seg=12); i.blob(.058, .085, .058, "candle_e", (s * .30, 1.500, .24), nu=10, nv=7); i.lathe([(.032, 0), (.018, .016), (0, .022)], "goldleaf", (s * .30, 1.532, .24), seg=12)
    i.lathe([(.035, 0), (.055, .02), (.060, .06), (.052, .06), (.045, .05), (0, .05)], "brass", (0, 1.368, .26), seg=14); [i.rod((x, 1.41, .26 + z), (x * 1.8, 1.41 + h, .26 + z), .0022, "vermil", 4, 0) for x, z, h in ((-.012, 0, .10), (.004, .010, .13), (.016, -.006, .07))]; [i.blob(.065, .06, .065, "fruit_o", (.155 + x, 1.40 + y, .25 + z), nu=9, nv=6) for x, y, z in ((-.03, 0, .02), (.035, 0, .02), (0, 0, -.035), (0, .05, 0))]; cup(i, -.12, 1.368, .28, .018, .028, "clinwhite"); cup(i, -.17, 1.368, .28, .018, .028, "clinwhite")


@module("fan_floor")   # an electric fan on its stand
def fan_floor(i):
    i.lathe([(.19, 0), (.19, .025), (.10, .05), (.03, .07), (0, .07)], "clinwhite", seg=18); i.rod((0, .06, 0), (0, .92, 0), .016, "clingrey", 8, 0); i.box(.10, .12, .07, "clinwhite", (0, .62, .02), bevel=.01, segs=1); [i.box(.018, .012, .012, ("clingrey", "red")[k == 0], (-.03 + k * .02, .64, .058), bevel=0) for k in range(4)]; i.blob(.13, .13, .20, "clinwhite", (0, 1.0, -.05), p=2.6, nu=12, nv=8)
    for a in (0, 120, 240): i.blob(.10, .19, .010, "acryl", (math.sin(math.radians(a)) * .095, 1.0 + math.cos(math.radians(a)) * .095, .085), (0, 26, -a), nu=9, nv=6)
    i.cyl(.03, .04, "clingrey", (0, 1.0, .09), (90, 0, 0), 10, .004); [i.arc(q, 0, 360, .0035, "chrome_i", (0, 1.0, z), n=21, seg=4) for q, z in ((.215, .05), (.215, .12), (.15, .145), (.08, .155), (.15, .02))]; [i.tube([(math.cos(a) * .03, 1.0 + math.sin(a) * .03, .158), (math.cos(a) * .15, 1.0 + math.sin(a) * .15, .146), (math.cos(a) * .215, 1.0 + math.sin(a) * .215, .085)], .0018, "chrome_i", 3) for a in np.arange(0, 6.28, .2856)] if not FAR(i) else None


@module("ac_room")   # the indoor half of a split air conditioner; on the wall (z 0), the origin its middle
def ac_room(i): i.box(.82, .28, .19, "clinwhite", (0, 0, .097), bevel=.022, segs=2); i.box(.74, .045, .012, "clingrey", (0, -.108, .180), (24, 0, 0), .003, 1); i.box(.70, .05, .006, "inside", (0, -.125, .160), (30, 0, 0), 0); [i.box(.72, .004, .004, "clingrey", (0, .141, .04 + k * .03), bevel=0) for k in range(4)]; i.box(.05, .012, .003, "led_g", (.30, -.05, .1935), bevel=0); i.box(.09, .025, .002, "clingrey", (-.30, .04, .1935), bevel=0); i.tube([(.40, -.05, .03), (.47, -.06, .03), (.50, -.02, .02), (.50, .35, .02)], .022, "clinwhite", 6)


@module("pictures")   # three frames on a wall (z 0; the middle one's middle is the origin): two landscapes and a calligraphy
def pictures(i):
    for x, y, w, h, bg in ((0, 0, .46, .34, "sky"), (-.44, -.03, .26, .34, "ink"), (.42, .02, .24, .30, "sea")):
        i.box(w + .05, h + .05, .022, "wood_dark", (x, y, .012), (0, 0, (0, -1.5, 3)[int(abs(x) * 2.4 + (x > 0))] if x else 0), .003, 1); i.box(w, h, .003, "paper" if bg == "ink" else "ivory", (x, y, .0245), bevel=0)
        if bg == "sky": i.box(w - .06, h - .06, .002, "porc_w" if False else "mint", (x, y, .0265), bevel=0); [i.slab([(-.16 + k * .10, -.09), (-.05 + k * .10, .04 + .03 * (k % 2)), (.06 + k * .10, -.09)], .001, ("teal", "leaf_dark", "teal_p")[k % 3], "z", (x - .05, y - .03, .028 + k * .0007)) for k in range(3)]
        elif bg == "ink": [i.box(a, b, .001, "black", (x + u, y + v, .0265), (0, 0, r), 0) for a, b, u, v, r in ((.13, .018, 0, .09, 4), (.018, .13, 0, .05, -3), (.10, .014, .0, .02, 2), (.014, .09, -.045, -.05, -24), (.014, .10, .05, -.05, 26), (.12, .016, 0, -.10, 3))]; i.box(.025, .025, .001, "vermil", (x + .08, y - .13, .0265), bevel=0)
        else: i.box(w - .05, (h - .05) * .55, .002, "porc_w" if False else "ivory", (x, y + .06, .0265), bevel=0); i.box(w - .05, (h - .05) * .45, .002, "teal_p", (x, y - .07, .0267), bevel=0); i.cyl(.028, .002, "vermil", (x + .04, y + .05, .028), (90, 0, 0), 12, 0)


@module("calendar")   # a day calendar: one big red number; on the wall (z 0), the origin its middle
def calendar(i): i.box(.24, .34, .022, "paper", (0, 0, .011), bevel=.002, segs=1); i.box(.24, .06, .003, "vermil", (0, .14, .0235), bevel=0); [i.box(a, b, .002, "vermil", (x, y, .0235), bevel=0) for a, b, x, y in ((.060, .016, -.045, .075), (.016, .055, -.023, .045), (.060, .016, -.045, .018), (.016, .055, -.067, -.010), (.060, .016, -.045, -.038), (.060, .016, .045, .075), (.016, .055, .023, .045), (.060, .016, .045, .018), (.016, .055, .067, -.010), (.060, .016, .045, -.038))]; [i.box(.07, .006, .002, "black", (-.055 + (k % 2) * .11, -.08 - (k // 2) * .022, .0235), bevel=0) for k in range(8)]; i.cyl(.006, .02, "zinc", (0, .178, .01), (90, 0, 0), 6, 0)


@module("curtains_home")   # a pair of curtains on a pole, 1.9 m, over a window 1.4 wide; on the wall (z 0), the origin the middle of the sill
def curtains_home(i):
    i.rod((-1.0, 1.50, .07), (1.0, 1.50, .07), .012, "wood_dark", 7, 0); [i.blob(.045, .045, .045, "wood_dark", (s * 1.01, 1.50, .07), nu=8, nv=6) for s in (-1, 1)]; [i.box(.02, .03, .07, "wood_dark", (s * .92, 1.50, .035), bevel=0) for s in (-1, 1)]
    for s, w in ((-1, .52), (1, .36)):
        n = 7 if FAR(i) else 13; X = np.linspace(.96, .96 - w, n) * s; Z = [.07 + (.030 if k % 2 else -.022) for k in range(n)]
        for k in range(n - 1):
            for y0, y1 in ((-.30, .70), (.70, 1.48)): f = lambda y, z: .07 + (z - .07) * (1 + .5 * (1.48 - y) / 1.8); a, b = (X[k], X[k + 1]); cloth(i, ((a, y0, f(y0, Z[k])), (b, y0, f(y0, Z[k + 1])), (b, y1, f(y1, Z[k + 1]))), "tint_cloth"); cloth(i, ((a, y0, f(y0, Z[k])), (b, y1, f(y1, Z[k + 1])), (a, y1, f(y1, Z[k]))), "tint_cloth")


@module("lamp_room")   # a round ceiling lamp, dead; the origin on the ceiling
def lamp_room(i): i.lathe([(.23, 0), (.235, -.03), (.21, -.075), (.12, -.10), (0, -.105)], "lampglass", seg=22); i.lathe([(.245, 0), (.248, -.022), (.236, -.028)], "chrome_i", seg=22)


@module("switch_wall")   # a light switch and, below, a socket with a plug in it; on the wall (z 0), the floor at y 0
def switch_wall(i): i.box(.075, .118, .010, "clinwhite", (0, 1.22, .005), bevel=.003, segs=1); i.box(.030, .060, .006, "ivory", (0, 1.22, .012), (6, 0, 0), .002, 1); i.box(.118, .072, .010, "clinwhite", (0, .28, .005), bevel=.003, segs=1); [i.box(.004, .014, .003, "black", (x, .28, .0105), bevel=0) for x in (-.036, -.024)]; i.box(.035, .035, .03, "black", (.03, .28, .025), bevel=.005, segs=1); i.tube([(.03, .27, .038), (.035, .15, .05), (.06, .012, .06), (.22, .008, .09)], .004, "black", 5)


# ================================================================ bedrooms, storage, what lies about
@module("bed_home")   # a double bed, 1.5 x 2.0, its head at -z: a headboard with a ledge, a quilt thrown back, two pillows
def bed_home(i):
    i.box(1.52, .22, 1.94, "ply_y", (0, .19, .02), bevel=.008, segs=1); i.box(1.40, .08, 1.80, "black", (0, .04, .02), bevel=0); i.box(1.56, .92, .06, "ply_y", (0, .46, -.97), bevel=.008, segs=1); i.box(1.56, .03, .16, "ply_y", (0, .90, -.92), bevel=.005, segs=1); i.blob(1.47, .20, 1.90, "quilt_w", (0, .385, .03), p=9, nu=20, nv=7)
    g = np.random.default_rng(4); n, m = (9, 8) if not FAR(i) else (5, 4); X = np.linspace(-.80, .80, n); Z = np.linspace(-.28, 1.01, m)
    def h(x, z): e = max(abs(x) - .70, 0) / .10; f = max(z - .93, 0) / .08; return .515 + .022 * math.sin(x * 7 + z * 3) + .018 * math.sin(z * 9 - x * 4) + (.05 if z < -.2 else 0) - max(.24 * min(e, 1), .16 * min(f, 1))
    for a in range(n - 1):
        for b in range(m - 1):
            q = [(x, h(x, z), z) for x, z in ((X[a], Z[b]), (X[a], Z[b + 1]), (X[a + 1], Z[b + 1]), (X[a + 1], Z[b]))]; cloth(i, (q[0], q[1], q[2]), "tint_cloth"); cloth(i, (q[0], q[2], q[3]), "tint_cloth")
    i.tube([(X[k], h(X[k], -.28) + .01, -.29 + .015 * math.sin(k * 2)) for k in range(n)], .035, "tint_cloth", 6, flat=.8); [i.blob(.62, .15, .40, "clinwhite", (s * .36, .55, -.68), (14, s * 7, 0), p=3.6, nu=16, nv=7) for s in (-1, 1)]; cup(i, .55, .916, -.92, .034, .085, "blue"); i.box(.12, .02, .18, "vermil", (-.45, .927, -.92), (0, 80, 0), 0)


@module("bed_floor")   # a mattress on the floor, 1.4 x 1.9, a blanket kicked off, a pillow, a torch beside it; its head at -z
def bed_floor(i):
    i.blob(1.38, .20, 1.88, "tint_cloth", (0, .11, 0), p=9, nu=20, nv=7); [i.tube([(sx * .64, .19, -.86), (sx * .66, .195, 0), (sx * .64, .19, .86)], .008, "quilt_w", 5) for sx in (-1, 1)]; i.blob(.60, .14, .38, "quilt_w", (-.22, .27, -.68), (6, 12, 0), p=3.4, nu=14, nv=7); i.blob(.95, .16, .85, "cloth_olive", (.18, .24, .42), (0, 24, 0), p=2.6, rough=.035, seed=3, nu=22, nv=9); i.blob(.50, .10, .60, "cloth_olive", (.62, .10, .70), (0, 10, -24), p=2.6, rough=.03, seed=5, nu=14, nv=7)
    i.cyl(.018, .13, "black", (-.80, .02, -.55), (90, 30, 0), 9, .002); i.cyl(.026, .035, "black", (-.758, .026, -.478), (90, 30, 0), 10, .002); i.box(.13, .025, .19, "teal", (-.84, .015, -.30), (0, 20, 0), 0); i.lathe([(.032, 0), (.032, .15), (.012, .19), (.012, .205)], "bottle", (-.82, 0, -.76), seg=10)


@module("boxes_home")   # moving boxes, 2.1 m of them: taped, one open, a word in marker on each, a suitcase
def boxes_home(i):
    for x, y, z, w, h, d, a, o in ((-.78, 0, 0, .58, .42, .44, 3, 0), (-.74, .42, .02, .50, .36, .40, -7, 0), (-.10, 0, -.02, .62, .46, .46, -4, 1), (.52, 0, .02, .46, .36, .42, 9, 0)):
        T = shift(i, x, y, z, a); i.box(w, h, d, "card", (0, h / 2, 0), bevel=.003, segs=1); i.box(.055, .003, d + .004, "tape_b", (0, h + .001, 0), bevel=0) if not o else None; [i.box(.055, .10, .002, "tape_b", (0, h - .05, s * (d / 2 + .001)), bevel=0) for s in (-1, 1)]; g = np.random.default_rng(int(x * 100 + 200)); [i.box(g.uniform(.03, .07), .008, .002, "marker", (-w * .28 + k * .055, h * .52 + g.uniform(-.018, .018), d / 2 + .0015), (0, 0, g.uniform(-40, 40)), 0) for k in range(5)]
        if o: i.box(w - .03, .004, d - .03, "inside", (0, h + .001, 0), bevel=0); [i.box(w * .48, .004, d, "card", (s * w * .71, h - .06, 0), (0, 0, s * -28), 0) for s in (-1, 1)]; [i.box(w, .004, d * .45, "card", (0, h - .05, s * d * .70), (s * 30, 0, 0), 0) for s in (-1, 1)]; i.blob(.30, .16, .28, "cloth_navy", (-.08, h + .02, .02), p=2.4, rough=.02, nu=12, nv=6); i.box(.18, .14, .04, "red", (.18, h + .02, .04), (0, 20, 8), 0)
        i.T = T
    i.box(.24, .62, .42, "vinyl_b", (.98, .34, 0), (0, 0, 2), .03, 2); [i.box(.245, .012, .40, "black", (.98, y, 0), (0, 0, 2), 0) for y in (.22, .46)]; i.tube([(.98, .64, -.08), (.98, .69, -.07), (.98, .69, .07), (.98, .64, .08)], .010, "black", 5); [i.cyl(.025, .02, "tyre", (.98 + s * .09, .02, .17), (0, 0, 90), 8, 0) for s in (-1, 1)]


@module("water_jugs")   # three big water bottles and a pack of small ones in its film
def water_jugs(i):
    for x, z, a in ((-.42, 0, 0), (-.10, .04, 1), (.14, -.20, 2)): i.lathe([(.12, 0), (.135, .02), (.135, .10), (.128, .12), (.135, .14), (.135, .27), (.128, .29), (.135, .31), (.125, .37), (.035, .42), (.030, .46)], "jug", (x, 0, z), seg=16); i.cyl(.034, .03, "clinwhite", (x, .47, z), seg=10, bevel=.003)
    for r in range(2):
        for c in range(3): i.lathe([(.040, 0), (.043, .02), (.043, .21), (.016, .27), (.014, .29)], "bottle", (.40 + c * .09, 0, -.02 + r * .09), seg=9); i.cyl(.0440, .06, "blue", (.40 + c * .09, .13, -.02 + r * .09), seg=9, bevel=0); i.cyl(.016, .018, "clinwhite", (.40 + c * .09, .295, -.02 + r * .09), seg=7, bevel=0)


@module("clothes_heap")   # clothes dropped on a floor
def clothes_heap(i): [i.blob(a, b, c, m, (x, y, z), (0, r, 0), p=2.3, rough=.03, seed=s, nu=16, nv=7) for a, b, c, m, x, y, z, r, s in ((.55, .12, .40, "tint_cloth", 0, .05, 0, 20, 1), (.38, .10, .30, "cloth_navy", .22, .07, .12, -30, 2), (.34, .09, .26, "clinwhite", -.20, .08, .06, 50, 3), (.22, .06, .30, "cloth_grey", -.05, .11, -.14, 10, 4))]; i.box(.10, .02, .25, "stool_blue", (.46, .012, -.10), (0, 40, 0), .006, 1)


@module("chair_garden")   # a stacking plastic armchair, facing +z
def chair_garden(i):
    P = "tint_plastic"; i.blob(.46, .035, .44, P, (0, .42, .02), p=5, nu=14, nv=5)
    for x in np.linspace(-.17, .17, 5): i.box(.045, .40, .012, P, (float(x), .66, -.225 - .02 * (1 - (x / .2) ** 2)), (-12, 0, 0), .003, 1)
    i.tube([(-.23, .44, -.18), (-.245, .72, -.24), (-.20, .87, -.275), (0, .90, -.29), (.20, .87, -.275), (.245, .72, -.24), (.23, .44, -.18)], .018, P, 6)
    for s in (-1, 1): i.tube([(s * .245, .70, -.23), (s * .275, .655, -.10), (s * .275, .64, .12), (s * .265, .60, .21), (s * .25, .42, .22)], .020, P, 6, flat=.6); [i.tube([(s * .21, .42, z), (s * .25, .22, z * 1.12), (s * .265, 0, z * 1.25)], .020, P, 5) for z in (-.18, .20)]


@module("workbench_home")   # a joiner's bench, 1.4 x .6 x .92: a vice, drawers, a saw, a hammer, tins of screws, a lower shelf with a tool box
def workbench_home(i):
    i.box(1.42, .055, .60, "wood_pale", (0, .885, 0), bevel=.006, segs=1); [i.box(.07, .86, .07, "wood", (sx * .64, .43, sz * .24), bevel=.004, segs=1) for sx in (-1, 1) for sz in (-1, 1)]; [i.box(1.24, .09, .03, "wood", (0, .80, s * .255), bevel=.003, segs=1) for s in (-1, 1)]; i.box(1.24, .025, .48, "ply_y", (0, .20, 0), bevel=0); i.box(.44, .15, .02, "wood_dark", (.36, .77, .275), bevel=.004, segs=1); i.cyl(.014, .03, "iron_i", (.36, .77, .295), (90, 0, 0), 8, .002)
    i.box(.16, .07, .13, "blue_metal", (-.50, .945, .20), bevel=.01, segs=1); i.box(.16, .10, .035, "blue_metal", (-.50, .97, .285), bevel=.006, segs=1); i.box(.16, .10, .035, "blue_metal", (-.50, .97, .345), bevel=.006, segs=1); i.rod((-.50, .94, .20), (-.50, .94, .43), .013, "steel", 8, 0); i.rod((-.58, .94, .425), (-.42, .94, .425), .006, "steel", 6, 0)
    i.slab([(0, 0), (.36, .03), (.36, .05), (0, .12)], .002, "blade", "y", (.0, .914, -.02), (0, 24, 0)); i.box(.13, .022, .11, "wood_dark", (-.06, .922, .04), (0, 24, 0), .006, 1); i.rod((.38, .925, .12), (.60, .925, .20), .012, "wood", 7, 0); i.box(.035, .03, .11, "iron_i", (.375, .930, .118), (0, 20, 0), .004, 1)
    [i.cyl(.038, .09, m, (.50 + k * .085, .958, -.20), seg=12, bevel=0) for k, m in enumerate(("red", "yellow"))]; [i.rod((.30 + k * .03, .915, -.19), (.31 + k * .03, 1.05, -.21 + k * .01), .005, "steel", 5, 0) for k in range(3)]; i.cyl(.045, .09, "green", (.33, .958, -.19), seg=12, bevel=0); i.arc(.055, 0, 360, .010, "tape_silver", (-.20, .925, -.18), (90, 0, 0), 15, 5)
    i.box(.46, .20, .22, "red_metal", (-.28, .315, 0), bevel=.008, segs=1); i.box(.47, .02, .23, "iron_i", (-.28, .42, 0), bevel=0); i.tube([(-.40, .425, 0), (-.40, .47, 0), (-.16, .47, 0), (-.16, .425, 0)], .009, "black", 5); i.box(.40, .24, .30, "card", (.28, .335, 0), (0, 7, 0), .003, 1); [i.box(.9, .02, .05, "wood_pale", (.0, .225 + k * .02, .20), (0, 1.5 * k, 0), 0) for k in range(2)]


@module("whiteboard")   # 2.1 x 1.2 m on the wall (z 0), the origin its middle: frame, tray, markers, papers held by magnets at the edges
def whiteboard(i):
    i.box(2.10, 1.20, .016, "clinwhite", (0, 0, .008), bevel=0); [i.box(a, b, .026, "steel_i", (x, y, .013), bevel=.003, segs=1) for a, b, x, y in ((2.12, .035, 0, .60), (2.12, .035, 0, -.60), (.035, 1.20, 1.045, 0), (.035, 1.20, -1.045, 0))]; i.box(1.2, .012, .07, "steel_i", (0, -.612, .045), bevel=.002, segs=1); [i.cyl(.009, .13, m, (x, -.597, .05), (0, 0, 90), 7, 0) for x, m in ((-.30, "blue"), (-.12, "red"), (.05, "black"))]; i.box(.13, .035, .05, "clingrey", (.32, -.588, .045), bevel=.006, segs=1)
    for x, y, w, h, m, r in ((-.90, .38, .20, .27, "paper", 3), (-.88, .02, .22, .16, "paper_old", -4), (.90, .40, .19, .25, "paper", -3), (.90, .10, .15, .15, "yellow", 4), (.86, -.12, .14, .14, "pink", -5), (-.90, -.30, .16, .22, "paper", 2)): i.box(w, h, .002, m, (x, y, .0175), (0, 0, r), 0); i.cyl(.013, .008, "vermil" if m != "yellow" else "blue", (x, y + h * .42, .021), (90, 0, 0), 9, 0); [i.box(w * .7, .004, .001, "marker", (x, y + h * (.22 - .14 * k), .019), (0, 0, r), 0) for k in range(4)] if not FAR(i) else None


@module("lantern_camp")   # a battery lantern, .24 high; its glass is lit by the room's own light
def lantern_camp(i): i.lathe([(.060, 0), (.065, .01), (.065, .045), (.050, .055)], "olive", seg=16); i.lathe([(.050, .172), (.060, .180), (.056, .205), (.025, .222), (0, .224)], "olive", seg=16); [i.rod((math.cos(a) * .056, .05, math.sin(a) * .056), (math.cos(a) * .054, .178, math.sin(a) * .054), .0032, "iron_i", 4, 0) for a in np.arange(0, 6.2, 1.5708)]; i.arc(.055, 0, 180, .003, "steel", (0, .19, 0), (28, 0, 0), 11, 4); i.box(.022, .016, .006, "red", (0, .028, .066), bevel=0)


@module("door_steel")   # a flat's steel door, 1.0 x 2.1, hung at x 0, opening round it: pressed panels, a knob, a lock, a peephole, a red paper with a wish
def door_steel(i):
    i.box(1.0, 2.1, .045, "tint_metal", (.5, 1.05, 0), bevel=.003, segs=1)
    for s in (-1, 1):
        for y, h in ((1.62, .66), (.98, .46), (.42, .50)): [i.box(a, b, .012, "tint_metal", (.5 + x, y + dy, s * .026), bevel=.004, segs=1) for a, b, x, dy in ((.72, .03, 0, h / 2), (.72, .03, 0, -h / 2), (.03, h, .36, 0), (.03, h, -.36, 0))]; i.box(.56, h - .16, .008, "tint_metal", (.5, y, s * .025), bevel=.004, segs=1)
        i.cyl(.032, .05, "brass", (.92, 1.0, s * .05), (90, 0, 0), 14, .006); i.box(.06, .20, .006, "brass", (.92, 1.04, s * .026), bevel=.002, segs=1); i.cyl(.016, .012, "chrome_i", (.92, 1.18, s * .028), (90, 0, 0), 10, .002)
    i.cyl(.010, .056, "chrome_i", (.5, 1.52, 0), (90, 0, 0), 8, 0); [(i.box(.22, .22, .002, "vermil", (.5, 1.66, s * .0335), (0, 0, 45), 0), [i.box(a, b, .001, "goldleaf", (.5 + x, 1.66 + y, s * .035), bevel=0) for a, b, x, y in ((.115, .011, 0, .052), (.012, .066, 0, .046), (.080, .011, 0, .012), (.074, .010, 0, -.018), (.074, .010, 0, -.062), (.011, .050, -.032, -.040), (.011, .050, .032, -.040))]) for s in (-1, 1)]


@module("door_wood")   # an inner door, .9 x 2.1, hung at x 0: a veneer leaf with a louvre at its foot, a lever
def door_wood(i): i.box(.9, 2.1, .038, "ply_y", (.45, 1.05, 0), bevel=.003, segs=1); [(i.box(.62, .012, .010, "wood_dark", (.45, .16 + k * .035, s * .020), (s * 24, 0, 0), 0)) for k in range(7) for s in (-1, 1)]; [(i.cyl(.024, .008, "steel_i", (.83, 1.0, s * .022), (90, 0, 0), 12, .002), i.rod((.83, 1.0, s * .045), (.72, 1.0, s * .045), .008, "steel_i", 7, 0), i.rod((.83, 1.0, s * .02), (.83, 1.0, s * .048), .008, "steel_i", 7, 0)) for s in (-1, 1)]


@module("washer_home")   # a top-loading washing machine out on the balcony, a box of powder on it, a basket, a brush; its back at z -.3
def washer_home(i):
    i.box(.58, .84, .56, "enamel", (0, .46, 0), bevel=.02, segs=2); i.box(.58, .12, .14, "clingrey", (0, .94, -.21), (-10, 0, 0), .012, 1); i.box(.48, .02, .38, "acryl", (0, .892, .05), bevel=.006, segs=1); [i.cyl(.022, .02, "clinwhite", (-.16 + k * .10, .955, -.135), (80, 0, 0), 10, .003) for k in range(3)]; i.box(.12, .03, .004, "black", (.18, .958, -.140), (-10, 0, 0), 0); [i.box(.06, .05, .06, "black", (sx * .24, .025, sz * .22), bevel=0) for sx in (-1, 1) for sz in (-1, 1)]; i.box(.16, .21, .07, "blue", (.13, 1.005, .06), (0, 18, 0), .003, 1); i.box(.12, .08, .002, "yellow", (.141, 1.03, .096), (0, 18, 0), 0)
    i.lathe([(.15, 0), (.19, .22), (.20, .22), (.20, .24), (.18, .24), (.14, .015), (0, .015)], "stool_red", (.52, 0, .04), seg=16); i.blob(.30, .14, .28, "cloth_grey", (.52, .20, .04), p=2.2, rough=.03, nu=12, nv=6); i.tube([(-.22, .90, -.27), (-.30, 1.10, -.29), (-.30, 1.35, -.29)], .012, "clingrey", 6)


@module("rug_home")   # a rush mat with a cloth edge, 2.3 x 1.5
def rug_home(i): i.box(2.3, .010, 1.5, "tatami", (0, .006, 0), (0, 0, 0), 0); [i.box(2.32, .012, .07, "tint_cloth", (0, .0065, s * .735), bevel=0) for s in (-1, 1)]; [i.box(.008, .0125, 1.36, "wood_pale", (x, .006, 0), bevel=0) for x in (-.77, 0, .77)]; i.blob(.46, .11, .46, "tint_cloth", (-.55, .065, -.20), (0, 14, 0), p=4, nu=14, nv=6); i.blob(.46, .11, .46, "tint_cloth", (.50, .065, .18), (0, -24, 0), p=4, nu=14, nv=6)


# ================================================================ what the player builds in the safehouse (SafehouseUpgrades)
def plank(i, a, b, w=.13, t=.022, m="wood_pale", r=0): a, b = np.array(a, float), np.array(b, float); d = b - a; L = np.linalg.norm(d); c = (a + b) / 2; i.box(L, t, w, m, tuple(c), (r, -math.degrees(math.atan2(d[2], d[0])), math.degrees(math.asin(d[1] / L))), .003, 1)


@module("up_site")   # a taped outline, .9 x .7, planks and a bucket of tools laid ready
def up_site(i): [i.box(a, .003, b, "tape_yellow", (x, .003, z), (0, r, 0), 0) for a, b, x, z, r in ((.92, .045, 0, -.33, .6), (.92, .045, 0, .33, -.5), (.045, .68, -.44, 0, .4), (.045, .68, .44, 0, -.7))]; plank(i, (-.36, .014, .02), (.22, .014, .10)); plank(i, (-.34, .037, .10), (.24, .037, .02), m="wood"); i.lathe([(.075, 0), (.095, .16), (.10, .16), (.088, .155), (.07, .01), (0, .01)], "stool_blue", (.30, 0, -.14), seg=14); i.rod((.29, .02, -.14), (.36, .27, -.16), .010, "wood", 6, 0); i.box(.09, .028, .028, "iron_i", (.365, .28, -.16), (0, 10, 16), .003, 1); i.box(.16, .004, .20, "paper", (-.26, .055, -.18), (0, 24, 0), 0)


@module("up_rain")   # a rain collector: a tarpaulin slung on a frame of planks, a spout, a barrel, bottles under it
def up_rain(i):
    for sx in (-1, 1): plank(i, (sx * .41, 0, -.28), (sx * .41, 1.30, -.28), .06, .035, "wood"); plank(i, (sx * .41, 0, .28), (sx * .41, 1.02, .28), .06, .035, "wood"); i.box(.05, .03, .70, "wood_pale", (sx * .41, 1.155, 0), (25, 0, 0), .003, 1)
    plank(i, (-.44, 1.29, -.28), (.44, 1.29, -.28), .05, .03); plank(i, (-.44, 1.02, .28), (.44, 1.02, .28), .05, .03); n = 5 if FAR(i) else 9; X = np.linspace(-.42, .42, n); Z = np.linspace(-.30, .30, n); h = lambda x, z: 1.17 - z * .46 - .17 * (1 - (x / .42) ** 2) * (1 - (z / .34) ** 2)
    for a in range(n - 1):
        for b in range(n - 1): q = [(x, h(x, z), z) for x, z in ((X[a], Z[b]), (X[a], Z[b + 1]), (X[a + 1], Z[b + 1]), (X[a + 1], Z[b]))]; cloth(i, (q[0], q[1], q[2]), "tarp"); cloth(i, (q[0], q[2], q[3]), "tarp")
    i.lathe([(.23, 0), (.25, .10), (.25, .56), (.235, .62), (.20, .62), (.20, .60), (0, .60)], "jug", (0, 0, 0), seg=18); [i.arc(.252, 0, 360, .008, "jug", (0, y, 0), (90, 0, 0), 19, 5) for y in (.18, .44)]; i.rod((0, .62, .02), (0, .96, .02), .020, "pvc", 8, 0); i.cyl(.016, .05, "brass", (0, .13, .265), (90, 0, 0), 8, .002); [i.lathe([(.040, 0), (.043, .02), (.043, .19), (.016, .25), (.014, .27)], "bottle", (x, 0, .30), seg=9) for x in (.14, .25, -.17)]


@module("up_generator")   # a scooter's engine on a pallet, a butane feed, a belt to an alternator, leads to a board of switches
def up_generator(i):
    [plank(i, (-.40, .10, z), (.40, .10, z), .12, .02, "wood") for z in (-.26, -.09, .08, .25)]; [i.box(.07, .08, .62, "wood", (x, .045, 0), bevel=0) for x in (-.34, 0, .34)]; i.box(.30, .22, .22, "iron_i", (-.14, .24, .02), bevel=.02, segs=2); [i.box(.17, .010, .19, "steel_i", (-.14, .36 + k * .022, .02), bevel=0) for k in range(6)]; i.cyl(.11, .05, "steel_i", (-.14, .24, .155), (90, 0, 0), 18, .006); i.cyl(.07, .04, "iron_i", (-.14, .24, .20), (90, 0, 0), 16, .004)
    i.cyl(.085, .20, "steel_i", (.22, .22, .06), (90, 0, 0), 18, .006); i.cyl(.05, .03, "iron_i", (.22, .22, .20), (90, 0, 0), 14, .003); [i.tube([(-.14, .24 + s * .072, .20), (.22, .22 + s * .052, .20)], .007, "tyre", 5) for s in (-1, 1)]; i.tube([(-.24, .30, -.02), (-.36, .30, -.08), (-.38, .18, -.16), (-.30, .16, -.30)], .022, "ruststain" if False else "rust", 7); i.cyl(.045, .24, "rust", (-.16, .16, -.30), (0, 0, 90), 12, .008)
    [(i.cyl(.034, .18, m, (.16 + k * .08, .21, -.20), seg=12, bevel=0), i.cyl(.016, .02, "iron_i", (.16 + k * .08, .31, -.20), seg=8, bevel=0)) for k, m in enumerate(("red", "red", "yellow"))]; i.tube([(.16, .32, -.20), (.10, .42, -.14), (-.04, .44, -.06), (-.08, .40, 0)], .006, "vermil", 5); i.box(.26, .18, .03, "ply_y", (.24, .52, -.02), bevel=.003, segs=1); i.rod((.24, .30, -.03), (.24, .46, -.03), .014, "wood", 5, 0); [i.box(.04, .06, .015, "clinwhite", (.17 + k * .07, .53, .002), bevel=.003, segs=1) for k in range(3)]; i.tube([(.30, .22, .02), (.40, .30, .0), (.34, .50, .0)], .006, "black", 5); i.tube([(.36, .52, 0), (.46, .30, -.05), (.44, .02, -.20), (.30, .012, -.40)], .008, "tape_yellow", 5)


@module("up_boards")   # boards nailed across a window on the wall behind (z -.4), more against the wall, a hammer
def up_boards(i): [plank(i, (-.84, 1.05 + k * .30 + (.03 if k % 2 else -.03), -.385), (.24, 1.05 + k * .30 - (.03 if k % 2 else -.03), -.385), .15, .024, ("wood_pale", "wood", "ply_y")[k % 3], 90) for k in range(4)]; [i.cyl(.006, .006, "steel_i", (x, 1.05 + k * .30, -.370), (90, 0, 0), 6, 0) for k in range(4) for x in (-.80, .20)]; [plank(i, (-.30 + k * .10, .02, .04 + .03 * k), (.44, .05 + k * .026, .02 + .05 * k), .14, .022, ("wood", "wood_pale")[k % 2]) for k in range(3)]; i.rod((-.30, .02, .24), (-.06, .02, .30), .011, "wood", 6, 0); i.box(.03, .03, .11, "iron_i", (-.315, .02, .236), (0, 14, 0), .003, 1)


@module("up_medical")   # a trestle with a clean sheet: bottles of boiled water, rolled rags, kaoliang, a basin, a red cross on a box, a lamp
def up_medical(i):
    i.box(.90, .025, .60, "ply_y", (0, .50, 0), bevel=.003, segs=1); [i.rod((sx * .38, 0, sz * .26), (sx * .33, .49, sz * .10), .014, "wood", 6, 0) for sx in (-1, 1) for sz in (-1, 1)]; i.box(.93, .006, .56, "clinwhite", (0, .516, .02), bevel=0); i.box(.93, .22, .005, "clinwhite", (0, .41, .302), bevel=0); i.box(.32, .19, .20, "clinwhite", (-.24, .615, -.10), bevel=.012, segs=1); [i.box(a, b, .003, "vermil", (-.24, .615, .0025), bevel=0) for a, b in ((.10, .032), (.032, .10))]; i.tube([(-.30, .71, -.10), (-.30, .74, -.10), (-.18, .74, -.10), (-.18, .71, -.10)], .007, "clingrey", 5)
    [i.lathe([(.036, 0), (.038, .02), (.038, .15), (.014, .20), (.013, .24)], "acryl", (.02 + k * .095, .52, -.16), seg=11) for k in range(2)]; i.lathe([(.034, 0), (.036, .13), (.014, .18), (.014, .23)], "porc_w", (.24, .52, -.16), seg=11); i.cyl(.017, .03, "vermil", (.24, .76, -.16), seg=8, bevel=0); [i.cyl(.034, .12, ("clinwhite", "quilt_w")[k % 2], (.32, .555 + (.06 if k == 2 else 0), -.02 + (k % 2) * .072 + (.036 if k == 2 else 0)), (0, 0, 90), 11, 0) for k in range(3)]; bowl(i, .06, .52, .10, .11, "enamel"); i.box(.16, .006, .10, "steel_i", (-.18, .523, .14), (0, 8, 0), 0); [i.rod((-.22 + k * .03, .530, .10), (-.21 + k * .03, .530, .18), .0035, "chrome_i", 4, 0) for k in range(3)]


@module("door_glass")   # a shop's or a clinic's door, 1.0 x 2.1, hung at x 0: an aluminium frame, frosted glass, bars to push, stickers
def door_glass(i):
    [i.box(a, b, .045, "frame", (x, y, 0), bevel=.003, segs=1) for a, b, x, y in ((.07, 2.1, .035, 1.05), (.07, 2.1, .965, 1.05), (.86, .07, .5, 2.065), (.86, .16, .5, .08), (.86, .05, .5, 1.02))]; i.box(.86, 1.0, .010, "frost", (.5, 1.535, 0), bevel=0); i.box(.86, .84, .010, "frost", (.5, .585, 0), bevel=0)
    for s in (-1, 1): i.rod((.12, 1.02, s * .065), (.88, 1.02, s * .065), .014, "steel_i", 8, 0); [i.rod((x, 1.02, s * .02), (x, 1.02, s * .065), .010, "steel_i", 6, 0) for x in (.16, .84)]; i.box(.22, .30, .002, "clinwhite", (.70, 1.62, s * .0065), bevel=0); [i.box(.17, .008, .001, "teal_p" if k else "vermil", (.70, 1.73 - k * .035, s * .008), bevel=0) for k in range(6)]; i.box(.11, .11, .002, "vermil", (.28, 1.68, s * .0065), bevel=0); [i.box(a, b, .001, "clinwhite", (.28, 1.68, s * .008), bevel=0) for a, b in ((.08, .025), (.025, .08))]
