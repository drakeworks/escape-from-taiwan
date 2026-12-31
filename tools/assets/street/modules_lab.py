"""What stands in a hospital, a laboratory and an office (WP-208): beds' curtains, drips, monitors, an X-ray table, benches, fume hoods, racks,
bioreactors, desks, sofas. As modules.py: metres; the back at -z, the front to +z, the foot at y 0."""
import math
import numpy as np
from modules import module, FAR, bar, tri, M, K, W
from modules_coast import cloth, sheet
from modules_air import ring_loft
from item_lib import rot
M.update({"clinwhite": ((.62, .63, .62), .45, 0, None), "clingrey": ((.34, .36, .37), .5, 0, None), "mint": ((.38, .58, .52), .9, 0, None), "laminate": ((.50, .47, .41), .45, 0, None), "epoxy": ((.035, .037, .040), .35, 0, None), "teal_p": ((.015, .17, .17), .45, 0, None), "screen_g": ((.03, .20, .09), .2, 0, None), "screen_b": ((.05, .16, .30), .2, 0, None), "vinyl_b": ((.05, .13, .28), .5, 0, None), "vinyl_k": ((.030, .032, .038), .5, 0, None),
    "sst": ((.44, .45, .46), .28, .85, None), "red_p": ((.26, .025, .025), .45, 0, None), "acryl": ((.52, .60, .62), .08, .05, None), "amberglass": ((.16, .06, .01), .08, 0, None), "led_g": ((.05, .75, .20), .3, 0, None), "led_a": ((.85, .45, .05), .3, 0, None)})


def castors(i, P, q=.045): [(i.cyl(q, .03, "tyre", (x, q, z), (90, 0, 0), 10, 0), i.rod((x, q, z), (x, q * 2.4, z), .010, "zinc", 5, 0)) for x, z in P]


def monitor(i, x, y, z, w=.52, ry=0, m="screen_b"):
    T = i.T.copy(); i.T = T @ __import__("mathutils").Matrix.Translation((x, y, z)) @ __import__("item_lib").rot(0, ry, 0); i.box(w, w * .60, .035, "black", (0, .30, 0), bevel=.006, segs=1); i.box(w - .03, w * .60 - .03, .004, m, (0, .30, .019), bevel=0); i.box(.05, .20, .03, "black", (0, .10, -.02), bevel=0); i.box(.24, .015, .17, "black", (0, .008, 0), bevel=.004, segs=1); i.T = T


def chair(i, x, z, ry=0, m="vinyl_k"):
    T = i.T.copy(); i.T = T @ __import__("mathutils").Matrix.Translation((x, 0, z)) @ __import__("item_lib").rot(0, ry, 0); i.blob(.50, .10, .48, m, (0, .47, 0), p=3.4, nu=6 if FAR(i) else 12, nv=4 if FAR(i) else 6); i.blob(.46, .56, .09, m, (0, .84, -.24), (-8, 0, 0), p=3.4, nu=6 if FAR(i) else 12, nv=4 if FAR(i) else 7); i.rod((0, .10, 0), (0, .44, 0), .028, "zinc", 8, 0); i.box(.05, .34, .02, "black", (0, .58, -.23), bevel=0)
    for k in range(5): a = k * 1.2566; i.rod((0, .11, 0), (math.cos(a) * .27, .05, math.sin(a) * .27), .018, "black", 3 if FAR(i) else 5, 0); (None if FAR(i) else i.blob(.05, .055, .05, "tyre", (math.cos(a) * .28, .03, math.sin(a) * .28), nu=6, nv=4))
    [i.tube([(s * .26, .47, -.10), (s * .30, .66, -.08), (s * .30, .68, .16)], .018, "black", 5) for s in (-1, 1)]; i.T = T


# ================================================================ a hospital
@module("curtain_ward")   # a ward's curtain on its rail, 2.4 m along x, half drawn, 2.3 m high
def curtain_ward(i):
    i.rod((-1.25, 2.30, 0), (1.25, 2.30, 0), .016, "zinc", 6, 0); X = np.linspace(-1.2, .55, 15); z = lambda k: .055 * (1 if k % 2 else -1)
    for k in range(14):
        for y0, y1 in ((.32, 1.25), (1.25, 2.27)): s = lambda y: 1 + .35 * (2.27 - y) / 2; cloth(i, ((X[k], y0, z(k) * s(y0)), (X[k + 1], y0, z(k + 1) * s(y0)), (X[k + 1], y1, z(k + 1) * s(y1))), "mint"); cloth(i, ((X[k], y0, z(k) * s(y0)), (X[k + 1], y1, z(k + 1) * s(y1)), (X[k], y1, z(k) * s(y1))), "mint")
    [i.rod((s * 1.2, 2.30, 0), (s * 1.2, 2.75, 0), .010, "zinc", 5, 0) for s in (-1, 1)]


@module("iv_stand")   # a drip on its stand, a pump, the line hanging
def iv_stand(i):
    for k in range(5): a = k * 1.2566; i.rod((0, .10, 0), (math.cos(a) * .28, .07, math.sin(a) * .28), .014, "sst", 5, 0); i.cyl(.035, .025, "tyre", (math.cos(a) * .28, .035, math.sin(a) * .28), (90, 0, 0), 9, 0)
    i.rod((0, .08, 0), (0, 1.95, 0), .014, "sst", 7, 0); i.tube([(-.16, 1.90, 0), (-.13, 1.97, 0), (0, 1.94, 0), (.13, 1.97, 0), (.16, 1.90, 0)], .008, "sst", 5); i.blob(.13, .22, .05, "acryl", (-.15, 1.74, 0), p=2.8, nu=10, nv=7); i.blob(.12, .19, .05, "clear", (.15, 1.76, 0), p=2.8, nu=10, nv=7); i.tube([(-.15, 1.62, 0), (-.14, 1.3, .06), (.06, 1.18, .10), (.20, .80, .18), (.34, .55, .22)], .005, "clear", 4); i.box(.16, .22, .12, "clinwhite", (0, 1.20, .07), bevel=.015, segs=1); i.box(.10, .05, .004, "screen_g", (0, 1.25, .132), bevel=0)


@module("vitals")   # a bedside monitor on the wall, a panel of gas taps and a lamp under it, 1.4 m; the wall at z 0
def vitals(i):
    i.box(1.4, .20, .06, "clinwhite", (0, 1.42, .03), bevel=.01, segs=1); [i.cyl(.035, .05, m, (x, 1.42, .08), (90, 0, 0), 10, .004) for x, m in ((-.5, "led_g"), (-.34, "yellow"), (-.18, "blue"))]; [i.box(.08, .08, .01, "clingrey", (.10 + k * .12, 1.42, .065), bevel=0) for k in range(3)]; i.box(.36, .30, .14, "clinwhite", (.45, 1.80, .15), bevel=.02, segs=1); i.box(.30, .22, .004, "black", (.45, 1.81, .222), bevel=0); i.rod((.45, 1.66, .10), (.45, 1.50, .06), .02, "clingrey", 6, 0)
    for k, m in enumerate(("led_g", "screen_b", "led_a")): i.tube([(.32 + j * .026, 1.87 - k * .065 + (.03 if j % 4 == 2 else 0), .226) for j in range(9)], .003, m, 3)
    i.box(.60, .06, .10, "clinwhite", (-.30, 1.85, .06), bevel=.01, segs=1); i.box(.54, .012, .07, "bulb_w", (-.30, 1.815, .06), bevel=0); i.tube([(.30, 1.70, .20), (.10, 1.3, .28), (-.05, .95, .34)], .006, "clingrey", 4); i.box(.08, .16, .05, "red", (-.62, 1.60, .03), bevel=.008, segs=1)


@module("med_cart")   # a medicine trolley with drawers, a bin, boxes on top
def med_cart(i):
    i.box(.80, .80, .50, "clinwhite", (0, .56, 0), bevel=.015, segs=1); i.box(.86, .03, .56, "sst", (0, .975, 0), bevel=.008, segs=1); [(i.box(.74, h - .015, .012, m, (0, y, .255), bevel=.003, segs=1), i.box(.22, .02, .02, "clingrey", (0, y + h * .25, .27), bevel=0)) for y, h, m in ((.88, .13, "red"), (.74, .13, "clinwhite"), (.60, .13, "clinwhite"), (.43, .20, "clinwhite"), (.24, .16, "clinwhite"))]; castors(i, ((-.34, -.20), (.34, -.20), (-.34, .20), (.34, .20)), .05); i.tube([(.42, .80, -.22), (.50, .92, -.22), (.50, .92, .22), (.42, .80, .22)], .012, "sst", 5)
    i.box(.20, .08, .12, "card", (-.24, 1.03, -.08), (0, 12, 0), .003, 1); i.box(.12, .06, .08, "teal", (-.02, 1.02, .08), (0, -20, 0), .003, 1); i.lathe([(.05, 0), (.05, .12), (.03, .14), (0, .15)], "clinwhite", (.20, .99, -.10), seg=10); i.box(.18, .40, .16, "yellow", (-.50, .62, 0), bevel=.01, segs=1); i.box(.19, .03, .17, "red", (-.50, .83, 0), bevel=.006, segs=1); [i.cyl(.014, .07, "clear", (.10 + k * .05, 1.0, .16), (0, 20 * k, 90), 7, 0) for k in range(4)]


@module("wheelchair")   # a folding wheelchair, facing +z
def wheelchair(i):
    for s in (-1, 1): i.arc(.30, 0, 360, .014, "tyre", (s * .29, .31, -.10), (0, 90, 0), 25, 5); i.arc(.27, 0, 360, .008, "sst", (s * .325, .31, -.10), (0, 90, 0), 21, 4); [i.rod((s * .29, .31, -.10), (s * .29, .31 + math.sin(a) * .29, -.10 + math.cos(a) * .29), .003, "sst", 3, 0) for a in np.arange(0, 6.28, .524)] if not FAR(i) else None; i.cyl(.035, .06, "sst", (s * .29, .31, -.10), (0, 0, 90), 9, 0); i.cyl(.07, .025, "tyre", (s * .25, .07, .36), (0, 0, 90), 12, 0); i.tube([(s * .24, .10, .36), (s * .24, .50, .34), (s * .24, .50, -.24), (s * .24, .98, -.30), (s * .24, 1.0, -.42)], .012, "sst", 6); i.tube([(s * .24, .50, .30), (s * .24, .70, .28), (s * .24, .70, -.24)], .011, "sst", 5); i.box(.06, .03, .32, "vinyl_k", (s * .24, .72, .04), bevel=.008, segs=1); i.tube([(s * .22, .42, .36), (s * .20, .14, .50)], .011, "sst", 5); i.box(.15, .015, .13, "clingrey", (s * .12, .13, .55), (14, 0, 0), .004, 1)
    i.box(.46, .035, .42, "vinyl_b", (0, .50, .04), bevel=.008, segs=1); i.box(.46, .42, .025, "vinyl_b", (0, .78, -.27), (-6, 0, 0), .008, 1)


@module("gurney")   # a stretcher on wheels, its sheet pulled off, 2.0 m along z
def gurney(i):
    i.box(.64, .10, 1.90, "vinyl_k", (0, .84, 0), bevel=.03, segs=2); i.box(.62, .10, .55, "vinyl_k", (0, .93, -.68), (20, 0, 0), .03, 2); i.blob(.66, .16, 1.1, "cloth_white", (.05, .90, .35), (0, 6, 3), p=3, rough=.03, seed=4, nu=16, nv=6); cloth(i, ((.36, .92, -.10), (.36, .92, .80), (.52, .25, .66)), "cloth_white"); cloth(i, ((.36, .92, -.10), (.52, .25, .66), (.50, .32, .08)), "cloth_white")
    for s in (-1, 1): i.tube([(s * .33, .76, -.95), (s * .33, .76, .95)], .016, "sst", 6); i.tube([(s * .36, .80, -.45), (s * .37, 1.08, -.40), (s * .37, 1.08, .40), (s * .36, .80, .45)], .012, "sst", 5); i.rod((s * .28, .20, -.72), (s * .28, .76, .40), .014, "sst", 6, 0); i.rod((s * .28, .20, .72), (s * .28, .76, -.40), .014, "sst", 6, 0); i.rod((s * .28, .20, -.80), (s * .28, .20, .80), .018, "sst", 6, 0)
    castors(i, ((-.28, -.80), (.28, -.80), (-.28, .80), (.28, .80)), .08)


@module("xray_table")   # an X-ray table and the tube on its column and arm, 2.3 m along z
def xray_table(i):
    i.box(.55, .55, 1.3, "clinwhite", (0, .30, 0), bevel=.04, segs=2); i.box(.80, .09, 2.3, "clinwhite", (0, .76, 0), bevel=.03, segs=2); i.box(.70, .012, 2.2, "epoxy", (0, .81, 0), bevel=.004, segs=1); i.box(.10, .02, 3.0, "sst", (-1.05, .02, 0), bevel=0); i.box(.30, 2.40, .32, "clinwhite", (-1.05, 1.24, -.2), bevel=.03, segs=2); i.box(.24, .34, .40, "clinwhite", (-.92, 1.82, -.2), bevel=.03, segs=2); i.box(1.0, .12, .14, "clinwhite", (-.45, 1.84, -.2), bevel=.02, segs=1); i.cyl(.14, .52, "clingrey", (0, 1.82, -.2), (0, 0, 90), 16, .01); i.box(.26, .24, .26, "clinwhite", (0, 1.60, -.2), bevel=.02, segs=2); i.box(.17, .04, .17, "epoxy", (0, 1.47, -.2), bevel=0)
    i.tube([(.24, 1.86, -.2), (.42, 2.2, -.3), (.1, 2.55, -.4), (-.9, 2.5, -.3)], .035, "clingrey", 7); i.box(.28, .16, .03, "screen_b", (0, 1.98, -.04), (-20, 0, 0), .006, 1); [i.tube([(s * .14, 1.62, -.06), (s * .20, 1.62, .06), (s * .20, 1.50, .06)], .010, "sst", 5) for s in (-1, 1)]


@module("nurse_counter")   # a nurses' station, 2.5 m: a laminate counter, a screen behind it, files, a telephone
def nurse_counter(i):
    i.box(2.5, 1.02, .08, "laminate", (0, .51, .26), bevel=.006, segs=1); i.box(2.5, .045, .36, "clinwhite", (0, 1.05, .20), bevel=.01, segs=1); i.box(2.5, .04, .66, "clinwhite", (0, .74, -.16), bevel=.006, segs=1); [i.box(.03, .72, .60, "laminate", (x, .36, -.16), bevel=0) for x in (-1.235, 0, 1.235)]; i.box(2.5, .10, .02, "teal_p", (0, .90, .305), bevel=0); monitor(i, -.55, .76, -.12, ry=180); i.box(.42, .02, .14, "black", (-.55, .77, -.36), bevel=0); g = np.random.default_rng(3); [i.box(.035 + .02 * g.random(), .30, .24, ("red", "blue", "green", "cream", "yellow")[k % 5], (.25 + k * .062, .915, -.10), (0, 0, g.uniform(-3, 3)), .003, 1) for k in range(8)]
    i.box(.20, .05, .20, "cream", (.98, .785, -.12), (10, 0, 0), .01, 1); i.tube([(.90, .84, -.20), (.90, .87, -.12), (.90, .84, -.04)], .022, "cream", 6); i.box(.30, .02, .22, "paper", (-.10, 1.08, .20), (0, 14, 0), 0); i.lathe([(.04, 0), (.045, .10)], "red", (.55, 1.075, .20), seg=10); [i.rod((.55, 1.09, .20), (.55 + d, 1.24, .20 + d * .5), .004, m, 4, 0) for d, m in ((-.02, "blue"), (.015, "black"), (.03, "red"))]; i.lathe([(.035, 0), (.035, .12), (.012, .15), (.03, .165), (0, .17)], "clear", (-1.05, 1.075, .20), seg=9)


# ================================================================ a laboratory
def bottles(i, x0, x1, y, z, n, seed):
    g = np.random.default_rng(seed)
    for k in range(n): x = x0 + (x1 - x0) * (k + .5) / n; q = g.uniform(.028, .045); h = g.uniform(.12, .22); m = ("amberglass", "clear", "clinwhite", "amberglass", "acryl", "blue")[int(g.integers(0, 6))]; i.lathe([(q, 0), (q, h * .72), (q * .4, h * .85), (q * .4, h), (0, h)], m, (x, y, z + g.uniform(-.03, .03)), seg=8); i.cyl(q * .5, .02, ("red", "blue", "black")[k % 3], (x, y + h, z), seg=7, bevel=0)


@module("lab_bench")   # an island bench, 5.0 x 1.4: black tops, cupboards, a shelf of reagents down its middle, instruments on it
def lab_bench(i):
    i.box(4.9, .82, 1.24, "clinwhite", (0, .45, 0), bevel=.01, segs=1); i.box(4.9, .08, 1.10, "epoxy", (0, .04, 0), bevel=0); i.box(5.0, .05, 1.4, "epoxy", (0, .90, 0), bevel=.008, segs=1)
    for s in (-1, 1): [(i.box(.60, .52, .015, "clinwhite", (-2.13 + k * .71, .36, s * .63), bevel=.004, segs=1), i.box(.60, .16, .015, "clinwhite", (-2.13 + k * .71, .74, s * .63), bevel=.004, segs=1), i.box(.16, .018, .02, "sst", (-2.13 + k * .71, .76, s * .645), bevel=0), i.box(.16, .018, .02, "sst", (-2.13 + k * .71, .56, s * .645), bevel=0)) for k in range(7)]
    [i.box(.05, .80, .30, "sst", (x, 1.32, 0), bevel=0) for x in (-2.3, 0, 2.3)]; [i.box(4.6, .025, .32, "acryl" if FAR(i) else "clinwhite", (0, y, 0), bevel=0) for y in (1.36, 1.70)]; bottles(i, -2.2, -.1, 1.372, 0, 7 if FAR(i) else 17, 3); bottles(i, .1, 2.2, 1.372, 0, 6 if FAR(i) else 15, 4); bottles(i, -2.1, 1.2, 1.712, 0, 6 if FAR(i) else 14, 5); i.box(.55, .22, .28, "card", (1.75, 1.825, 0), bevel=.004, segs=1)
    # microscope, centrifuge, balance, vortex, racks of tubes, a sink
    i.box(.22, .04, .28, "clinwhite", (-1.75, .945, .42), bevel=.01, segs=1); i.tube([(-1.75, .96, .31), (-1.75, 1.18, .30), (-1.75, 1.30, .38)], .032, "clinwhite", 7); i.rod((-1.75, 1.34, .33), (-1.75, 1.10, .45), .024, "black", 9, 0); [i.rod((-1.75 + s * .035, 1.32, .36), (-1.75 + s * .035, 1.42, .44), .014, "black", 7, 0) for s in (-1, 1)]; i.box(.15, .015, .13, "black", (-1.75, 1.05, .43), bevel=0)
    i.lathe([(.23, 0), (.24, .06), (.24, .24), (.20, .30), (0, .32)], "clingrey", (.02, .925, .42), seg=18); i.box(.16, .07, .02, "screen_g", (.02, 1.02, .655), (-20, 0, 0), .004, 1); i.box(.24, .08, .30, "clinwhite", (1.0, .965, .44), bevel=.012, segs=1); i.cyl(.07, .012, "sst", (1.0, 1.015, .40), seg=12, bevel=0); [i.box(.20, .20, .005, "clear", (1.0, 1.11, .44 + s * .12), bevel=0) for s in (-1, 1)]
    for x, z in ((-1.95, -.42), (.62, -.40), (1.8, .45)): i.box(.26, .07, .11, "blue", (x, .96, z), bevel=.004, segs=1); [i.cyl(.008, .10, ("red", "clear", "amberglass")[k % 3], (x - .10 + k * .029, 1.00, z), seg=5, bevel=0) for k in range(0 if FAR(i) else 8)]
    i.box(.50, .02, .38, "sst", (2.05, .932, -.38), bevel=0); i.box(.44, .02, .32, "inside", (2.05, .936, -.38), bevel=0); i.tube([(2.05, .93, -.14), (2.05, 1.18, -.14), (2.05, 1.24, -.22), (2.05, 1.20, -.32)], .014, "chrome", 7); monitor(i, .06, .925, -.44, .46, 180); i.box(.30, .02, .22, "paper", (1.35, .935, -.45), (0, 20, 0), 0)


@module("fume_hood")   # a fume cupboard, 1.6 wide, .9 deep, 2.3 high: the sash half up, a flask on a stand inside
def fume_hood(i):
    i.box(1.6, .86, .86, "clinwhite", (0, .43, 0), bevel=.01, segs=1); [(i.box(.74, .70, .015, "clinwhite", (s * .39, .44, .436), bevel=.004, segs=1), i.box(.14, .018, .02, "sst", (s * .18, .70, .45), bevel=0)) for s in (-1, 1)]; i.box(1.62, .05, .90, "epoxy", (0, .885, 0), bevel=.006, segs=1); [i.box(.12, 1.40, .84, "clinwhite", (s * .74, 1.60, 0), bevel=.01, segs=1) for s in (-1, 1)]; i.box(1.36, 1.40, .03, "clinwhite", (0, 1.60, -.40), bevel=0); i.box(1.6, .34, .86, "clinwhite", (0, 2.13, 0), bevel=.01, segs=1); i.box(1.34, .60, .012, "glass_st", (0, 1.68, .37), bevel=0); i.box(1.36, .05, .04, "sst", (0, 1.37, .38), bevel=.006, segs=1); i.box(1.36, .02, .70, "clinwhite", (0, 1.95, 0), bevel=0)
    i.rod((-.25, .91, -.1), (-.25, 1.45, -.1), .010, "sst", 6, 0); i.lathe([(.02, .18), (.02, .11), (.07, .04), (.06, 0), (0, 0)], "acryl", (-.10, 1.10, -.1), seg=12); i.rod((-.25, 1.26, -.1), (-.12, 1.26, -.1), .007, "sst", 5, 0); i.lathe([(.07, 0), (.02, .14), (.02, .18)], "clear", (.30, .91, .05), seg=12); i.box(.20, .10, .20, "clinwhite", (-.10, .96, -.1), bevel=.008, segs=1); i.box(.20, .12, .02, "screen_g", (.74, 1.42, .43), bevel=.004, segs=1); i.cyl(.16, .5, "sst", (.3, 2.52, 0), seg=14, bevel=0)


@module("server_rack")   # a server rack, .8 wide, 1.0 deep, 2.0 high, its front to +z
def server_rack(i):
    i.box(.80, 2.0, 1.0, "black", (0, 1.0, 0), bevel=.008, segs=1); i.box(.70, 1.86, .01, "gunmetal", (0, 1.0, .502), bevel=0); g = np.random.default_rng(5)
    for k in range(11 if FAR(i) else 20):
        h = 1.80 / (11 if FAR(i) else 20); y = .12 + h * (k + .5); i.box(.62, h * .82, .02, ("gunmetal", "epoxy", "clingrey")[int(g.integers(0, 3))], (0, y, .512), bevel=0)
        if not FAR(i): [i.box(.012, .012, .006, ("led_g", "led_g", "led_a")[int(g.integers(0, 3))], (.20 + j * .03, y + .01, .526), bevel=0) for j in range(3)]; i.box(.26, .02, .006, "black", (-.12, y, .524), bevel=0)
    i.box(.03, .5, .04, "sst", (.34, 1.0, .53), bevel=0)


@module("bioreactor")   # a bioreactor, 3.6 across its plinth, 8.6 high: jacketed steel, a manway, a motor on top, pipes, a gallery and ladder at -x
def bioreactor(i):
    S = "sst"; i.box(3.6, .5, 3.6, "conc", (0, .25, 0), bevel=.03, segs=1); [i.rod((math.cos(a) * 1.35, .5, math.sin(a) * 1.35), (math.cos(a) * 1.35, 1.5, math.sin(a) * 1.35), .10, S, 9, 0) for a in np.arange(.785, 6.2, 1.571)]
    i.lathe([(.30, .95), (.9, 1.15), (1.35, 1.45), (1.55, 1.8), (1.6, 2.1), (1.6, 7.0), (1.52, 7.3), (1.25, 7.62), (.75, 7.86), (.30, 7.95), (0, 7.95)], S, seg=30 if not FAR(i) else 16, smooth=50); [i.lathe([(1.63, y - .05), (1.66, y), (1.63, y + .05)], "clingrey", seg=30 if not FAR(i) else 16) for y in (2.3, 4.55, 6.8)]; i.cyl(.30, .16, S, (-1.62, 3.2, 0), (0, 0, 90), 18, .02); [i.cyl(.03, .20, "zinc", (-1.68, 3.2 + math.sin(a) * .25, math.cos(a) * .25), (0, 0, 90), 6, 0) for a in np.arange(0, 6.2, .785)]
    i.cyl(.34, .30, "clingrey", (0, 8.08, 0), seg=16, bevel=.02); i.cyl(.24, .62, "blue", (0, 8.50, 0), seg=16, bevel=.03); [i.tube(P, q, S, 8) for P, q in (([(.8, 7.8, .5), (.8, 8.4, .5), (.8, 8.5, 1.2), (.8, .9, 1.75), (.8, .7, 1.75)], .07), ([(-.6, 7.85, .7), (-.6, 8.25, .7), (-.9, 8.3, 1.4), (-.95, 1.2, 1.62)], .05), ([(0, 1.0, 0), (0, .75, 0), (0, .72, 1.75), (1.4, .72, 1.78)], .08))]; [i.cyl(.10, .05, "red", (x, y, z), (90, 0, 0), 12, .006) for x, y, z in ((.8, 1.6, 1.86), (-.95, 1.7, 1.72), (.5, .72, 1.90))]
    [i.lathe([(.09, 0), (.09, .03), (0, .03)], "clinwhite", (-1.60, y, z), (0, 0, 90), 14) for y, z in ((2.7, .55), (2.7, -.55), (5.2, .3))]; i.sticker("pb7c", 1.6, .62, 190, lambda p: (p.fill((.05, .42, .42)), p.text("PB-7C", p.w * .5, p.h * .36, 34, W), p.text("批次 BATCH 14", p.w * .5, p.h * .78, 15, W)), (-1.635, 4.0, 0), (0, -90, 0), .4)
    i.box(.40, .60, .22, "clinwhite", (-1.72, 1.9, .95), (0, -30, 0), .02, 1); i.box(.26, .16, .01, "screen_g", (-1.83, 2.02, 1.0), (0, -90, 0), 0); [i.rod((-1.95, .5, z), (-1.95, 7.7, z), .022, "yellow", 5, 0) for z in (-1.15, -.75)]; [i.box(.03, .03, .40, "yellow", (-1.95, .8 + k * .33, -.95), bevel=0) for k in range(8 if FAR(i) else 21)]


@module("control_desk")   # a control panel, 1.4 m: a leaning face of screens, lamps and an emergency stop
def control_desk(i): i.box(1.4, .82, .55, "clingrey", (0, .41, 0), bevel=.015, segs=1); i.box(1.4, .30, .60, "clinwhite", (0, .95, .02), (-24, 0, 0), .015, 1); i.box(1.3, .62, .12, "clingrey", (0, 1.42, -.20), bevel=.015, segs=1); i.box(1.2, .40, .08, "clingrey", (0, 1.0, -.22), bevel=0); [i.box(.36, .26, .01, m, (x, 1.45, -.135), bevel=0) for x, m in ((-.42, "screen_g"), (0, "screen_b"), (.42, "screen_g"))]; [i.cyl(.018, .02, ("led_g", "led_a", "red", "led_g")[k % 4], (-.55 + k * .10, 1.075, .20), (66, 0, 0), 8, 0) for k in range(8)]; i.cyl(.05, .05, "yellow", (.52, 1.03, .28), (66, 0, 0), 12, 0); i.cyl(.035, .06, "red", (.52, 1.05, .30), (66, 0, 0), 12, .006); [i.cyl(.03, .03, "black", (-.42 + k * .16, .99, .33), (66, 0, 0), 10, .004) for k in range(5)]


@module("cases_pb")   # Penglai's white cases on a pallet, strapped, 1.2 x 1.0, 1.1 high
def cases_pb(i):
    [i.box(1.2, .022, .095, "wood_pale", (0, .133, -.45 + k * .15), bevel=0) for k in range(7)]; [i.box(.10, .10, 1.0, "wood_pale", (x, .062, 0), bevel=0) for x in (-.55, 0, .55)]
    for y in range(3):
        for x in range(2):
            for z in range(2):
                if y == 2 and x == 1 and z == 1: continue
                i.box(.55, .30, .44, "clinwhite", (-.285 + x * .57, .30 + y * .315, -.235 + z * .47), bevel=.02, segs=1); i.box(.56, .03, .45, "clingrey", (-.285 + x * .57, .38 + y * .315, -.235 + z * .47), bevel=0)
                if z == 1: i.sticker("pbcase", .34, .13, 120, lambda p: (p.fill((.05, .42, .42)), p.text("蓬萊生技 PB-7", p.w / 2, p.h / 2, 16, W)), (-.285 + x * .57, .27 + y * .315, .457), (0, 0, 0), .5)


# ================================================================ offices
@module("desk")   # an office desk, 1.6 x .8: a screen, keyboard, papers, a cup; its chair pushed back at -z
def desk(i):
    i.box(1.6, .035, .8, "laminate", (0, .735, 0), bevel=.006, segs=1); [i.box(.04, .72, .70, "clingrey", (s * .76, .36, 0), bevel=0) for s in (-1, 1)]; i.box(1.48, .40, .02, "clingrey", (0, .50, .30), bevel=0); i.box(.40, .56, .56, "clinwhite", (.50, .32, -.05), bevel=.008, segs=1); [i.box(.36, .15, .01, "clinwhite", (.50, .14 + k * .18, -.338), bevel=.003, segs=1) for k in range(3)]; monitor(i, -.15, .755, .12, .54, 180); i.box(.44, .018, .15, "black", (-.15, .765, -.16), bevel=.003, segs=1); i.box(.06, .025, .10, "black", (.17, .766, -.16), bevel=.008, segs=1); i.box(.22, .02, .30, "paper", (-.56, .765, -.10), (0, 12, 0), 0); i.box(.22, .05, .30, "card", (-.58, .78, .20), (0, -4, 0), 0); i.lathe([(.032, 0), (.040, .09), (.036, .09), (.03, .01)], "red", (.36, .752, .05), seg=10); chair(i, -.1, -.72, 24)


@module("sofa")   # a two-seat sofa of black vinyl, 2.0 m
def sofa(i): V = "vinyl_k"; i.box(1.9, .20, .74, V, (0, .22, 0), bevel=.03, segs=2); [i.blob(.84, .20, .66, V, (s * .43, .40, .04), p=3.6, nu=14, nv=7) for s in (-1, 1)]; [i.blob(.86, .52, .22, V, (s * .43, .66, -.28), (-10, 0, 0), p=3.4, nu=14, nv=8) for s in (-1, 1)]; [i.blob(.20, .50, .82, V, (s * .95, .40, 0), p=3.6, nu=12, nv=8) for s in (-1, 1)]; [i.cyl(.025, .12, "sst", (sx * .84, .06, sz * .30), seg=8, bevel=0) for sx in (-1, 1) for sz in (-1, 1)]


@module("bookcase")   # a bookcase, 1.5 x 2.2 x .4: files and books leaning, a cup won once
def bookcase(i):
    C = "wood_dark"; [i.box(.03, 2.2, .40, C, (x, 1.1, 0), bevel=0) for x in (-.735, 0, .735)]; i.box(1.5, 2.2, .02, C, (0, 1.1, -.19), bevel=0); [i.box(1.5, .03, .40, C, (0, y, 0), bevel=0) for y in (.05, .48, .90, 1.32, 1.74, 2.185)]; g = np.random.default_rng(8); ms = ("red", "blue", "cream", "green", "olive", "cloth_grey", "teal", "paper_old", "black", "vermil")
    for r in range(5):
        for s in (-1, 1):
            x = s * .37 - .32
            while x < s * .37 + .26:
                w = g.uniform(.022, .06) * (2.2 if FAR(i) else 1); h = g.uniform(.24, .35)
                if g.random() < .86: i.box(w * .92, h, g.uniform(.18, .27), ms[int(g.integers(0, 10))], (x + w / 2, (.065, .495, .915, 1.335, 1.755)[r] + h / 2, .02), (0, 0, g.uniform(-2, 2) if g.random() > .1 else 9), 0)
                x += w
    i.lathe([(.06, 0), (.02, .03), (.015, .10), (.05, .18), (.055, .26), (0, .24)], "goldleaf", (.55, 1.755, .08), seg=12)


@module("file_cabinets")   # three steel filing cabinets, 1.35 x 1.35 x .62, a drawer hanging open, boxes on top
def file_cabinets(i):
    for c in range(3):
        x = -.45 + c * .45; i.box(.44, 1.34, .60, "clingrey", (x, .67, 0), bevel=.006, segs=1)
        for r in range(4): o = .26 if (c, r) == (1, 2) else 0; i.box(.40, .30, .02, "clinwhite" if (c + r) % 3 else "clingrey", (x, .18 + r * .325, .31 + o), bevel=.004, segs=1); i.box(.12, .02, .025, "sst", (x, .24 + r * .325, .325 + o), bevel=0); i.box(.09, .04, .004, "paper", (x, .12 + r * .325, .322 + o), bevel=0); (i.box(.38, .22, .26, "paper", (x, .15 + r * .325, .18), bevel=0) if o else None)
    i.box(.40, .28, .34, "card", (-.40, 1.48, 0), (0, 6, 0), .004, 1); i.box(.38, .26, .32, "card", (.32, 1.47, .04), (0, -10, 0), .004, 1); i.box(.30, .05, .22, "paper", (.0, 1.365, .1), (0, 20, 0), 0)


@module("meeting")   # a meeting table, 6 x 2, ten chairs about it, one overturned, papers, a flask
def meeting(i):
    i.box(6.0, .05, 1.9, "laminate", (0, .735, 0), bevel=.012, segs=1); [i.box(.10, .70, 1.0, "clingrey", (x, .36, 0), bevel=.01, segs=1) for x in (-2.3, 0, 2.3)]; g = np.random.default_rng(7)
    for k in range(5):
        for s in (-1, 1): chair(i, -2.4 + k * 1.2 + g.uniform(-.08, .08), s * (1.32 + g.uniform(-.05, .18)), (180 if s > 0 else 0) + g.uniform(-24, 24))
    [i.box(.21, .012, .30, "paper", (g.uniform(-2.6, 2.6), .766, g.uniform(-.6, .6)), (0, g.uniform(0, 180), 0), 0) for k in range(14)]; [i.lathe([(.03, 0), (.035, .10), (0, .02)], "clinwhite", (g.uniform(-2.4, 2.4), .762, s * .7), seg=8) for k in range(3) for s in (-1, 1)]; i.lathe([(.07, 0), (.075, .18), (.05, .24), (.05, .27), (0, .28)], "sst", (.4, .762, .1), seg=14); i.cyl(.10, .05, "black", (-.5, .785, 0), seg=12, bevel=.01)


@module("razor_wire")   # 3 m of razor wire in coils along the top of a wall, on brackets
def razor_wire(i):
    i.tube([(-1.5 + 3 * t / 90, .24 + .22 * math.sin(t * .63), .22 * math.cos(t * .63)) for t in range(0, 91, 2 if FAR(i) else 1)], .008, "zinc", 3); [i.rod((x, -.05, 0), (x, .30, 0), .014, "zinc", 5, 0) for x in (-1.45, 0)]; [i.rod((-1.5, y, z), (1.5, y, z), .004, "zinc", 3, 0) for y, z in ((.04, 0), (.46, 0))]; g = np.random.default_rng(2)
    [i.box(.05, .004, .018, "sst", (-1.5 + 3 * t / 90, .24 + .22 * math.sin(t * .63), .22 * math.cos(t * .63)), (g.uniform(0, 180), g.uniform(0, 180), 0), 0) for t in range(0, 91, 2)] if not FAR(i) else None


@module("roof_plant")   # cooling plant on a flat roof, 4 x 2.6 x 3: louvres, two fans, ducts
def roof_plant(i):
    i.box(3.8, 2.0, 2.8, "clingrey", (0, 1.2, 0), bevel=.03, segs=1); [i.box(3.5, .05, .04, "gunmetal", (0, .5 + k * .17, s * 1.41), (35, 0, 0), 0) for k in range(5 if FAR(i) else 9) for s in (-1, 1)]; [(i.lathe([(.80, 0), (.78, .35), (.72, .35), (.72, .02), (0, .02)], "gunmetal", (x, 2.2, 0), seg=20), [i.box(.62, .02, .16, "zinc", (x + math.cos(a) * .34, 2.32, math.sin(a) * .34), (18, -math.degrees(a), 0), 0) for a in np.arange(0, 6.2, 1.047)]) for x in (-.95, .95)]; [i.box(.12, .22, 2.6, "conc", (x, .11, 0), bevel=0) for x in (-1.5, 1.5)]; i.tube([(1.95, 1.0, .6), (2.5, 1.0, .6), (2.5, .4, .6), (2.5, .4, 1.8)], .14, "zinc", 8)


# ================================================================ fittings of big buildings
@module("win_frame")   # an aluminium window of two sliding sashes for an opening 2.0 x 1.6, no glass in it (its middle at y .8; in the wall's middle)
def win_frame(i):
    A = "alu"; [i.box(2.0, .05, .10, A, (0, y, 0), bevel=0) for y in (.025, 1.575)]; [i.box(.05, 1.5, .10, A, (x, .8, 0), bevel=0) for x in (-.975, .975)]
    for x, z in ((-.47, .018), (.47, -.018)): [i.box(.045, 1.5, .03, A, (x + s * .47, .8, z), bevel=0) for s in (-1, 1)]; [i.box(.94, .05, .03, A, (x, y, z), bevel=0) for y in (.075, 1.525)]
    i.box(.02, .10, .02, "black", (.03, .8, .04), bevel=0); i.box(2.10, .04, .20, "conc", (0, -.02, .12), bevel=.006, segs=1)


@module("blind_ward")   # a venetian blind, 1.94 wide, 1.12 long, hanging a little askew
def blind_ward(i):
    i.box(1.96, .05, .05, "alu", (0, 0, 0), bevel=0); n = 9 if FAR(i) else 19; [i.box(1.92, .004, 1.06 / n * 1.06, "clingrey" if k % 7 == 4 else "clinwhite", (0, -.05 - 1.06 * k / n, 0), (56 if k in (6, 13) else 80, 0, 1.2 * k / n), 0) for k in range(n)]; i.box(1.92, .025, .03, "alu", (0, -1.13, 0), (0, 0, 1.2), 0); [i.rod((x, 0, 0), (x, -1.12, 0), .004, "clingrey", 3, 0) for x in (-.6, .6)]


@module("leaf_ward")   # a ward's door leaf, .86 x 2.2, hung at x 0, standing out to +x; the wall behind it at -z
def leaf_ward(i): i.box(.86, 2.2, .045, "laminate", (.43, 1.105, 0), bevel=.004, segs=1); [(i.box(.80, .30, .004, "sst", (.43, .17, s * .025), bevel=0), i.box(.17, .62, .006, "glass_st", (.62, 1.52, s * .023), bevel=0), i.box(.21, .66, .004, "clingrey", (.62, 1.52, s * .0225), bevel=0), i.tube([(.76, 1.12, s * .025), (.76, 1.12, s * .07), (.76, .90, s * .07), (.76, .90, s * .025)], .010, "sst", 5)) for s in (-1, 1)]; [i.cyl(.012, .10, "sst", (0, y, .02), seg=6, bevel=0) for y in (.25, 1.1, 1.95)]


@module("lab_counter")   # a wall bench, 3.0 x .8: black top, cupboards, a shelf of bottles above, an oven and flasks on it; the back at z -.4
def lab_counter(i):
    i.box(3.0, .82, .70, "clinwhite", (0, .45, -.03), bevel=.008, segs=1); i.box(3.0, .05, .80, "epoxy", (0, .90, 0), bevel=.008, segs=1); [(i.box(.68, .54, .015, "clinwhite", (-1.12 + k * .747, .36, .325), bevel=.004, segs=1), i.box(.68, .15, .015, "clinwhite", (-1.12 + k * .747, .74, .325), bevel=.004, segs=1), i.box(.16, .018, .02, "sst", (-1.12 + k * .747, .76, .34), bevel=0), i.box(.16, .018, .02, "sst", (-1.12 + k * .747, .57, .34), bevel=0)) for k in range(4)]
    i.box(2.9, .03, .26, "clinwhite", (0, 1.50, -.26), bevel=0); [i.box(.03, .20, .22, "sst", (x, 1.40, -.28), bevel=0) for x in (-1.3, 0, 1.3)]; bottles(i, -1.35, 1.35, 1.515, -.26, 8 if FAR(i) else 20, 11)
    i.box(.56, .44, .46, "clinwhite", (-1.05, 1.15, -.08), bevel=.02, segs=1); i.box(.46, .30, .01, "gunmetal", (-1.05, 1.18, .155), bevel=0); i.box(.12, .04, .01, "screen_g", (-.90, .97, .155), bevel=0); i.box(.50, .36, .02, "clingrey", (.95, 1.11, -.02), (-16, 0, 0), .006, 1); i.box(.46, .32, .004, "screen_b", (.95, 1.113, -.008), (-16, 0, 0), 0); i.box(.42, .02, .14, "black", (.95, .935, .22), bevel=0)
    for x, q in ((-.45, .07), (-.22, .055), (.10, .06)): i.lathe([(q, 0), (q * .3, q * 1.9), (q * .3, q * 2.6)], ("clear", "acryl", "amberglass")[int(q * 100) % 3], (x, .925, .08), seg=10)
    i.box(.28, .07, .12, "blue", (.42, .96, .15), bevel=.004, segs=1); [i.cyl(.008, .10, ("red", "clear")[k % 2], (.32 + k * .029, 1.0, .15), seg=5, bevel=0) for k in range(0 if FAR(i) else 8)]


@module("troffer")   # a ceiling light of two tubes, 1.2 x .6, dead; its top at y 0
def troffer(i): i.box(1.2, .03, .6, "clinwhite", (0, -.012, 0), bevel=0); [i.cyl(.014, 1.1, "clear", (0, -.045, z), (0, 0, 90), 6, 0) for z in (-.14, .14)]; [i.box(.012, .035, .56, "alu", (-.5 + k * .143, -.045, 0), bevel=0) for k in range(3 if FAR(i) else 8)]


@module("body_bag")   # a body bag, 1.9 m along z, zipped and tagged
def body_bag(i):
    import mathutils; T = i.T.copy(); i.T = T @ rot(0, 90, 0); ring_loft(i, [(-.95, .05, .03, .12), (-.90, .09, .08, .21), (-.72, .135, .125, .25), (-.52, .12, .105, .24), (-.35, .14, .13, .29), (.0, .125, .115, .28), (.35, .105, .095, .24), (.66, .10, .09, .21), (.80, .115, .11, .19), (.92, .09, .08, .16), (.95, .06, .03, .09)], "vinyl_k", 10 if FAR(i) else 16, 65); i.T = T
    i.tube([(.02, .215, .90), (.01, .262, .72), (.02, .226, .52), (.0, .272, .35), (.02, .242, 0), (.01, .202, -.35), (.02, .192, -.66), (.01, .226, -.80)], .006, "zinc", 4); i.box(.08, .003, .13, "yellow", (.10, .245, .05), (0, 14, -14), 0); [i.tube([(s * .27, .10, z - .10), (s * .32, .12, z), (s * .27, .10, z + .10)], .009, "black", 5) for s in (-1, 1) for z in (-.5, .45)]


@module("noticeboard")   # a cork board, 1.8 x 1.1, papers pinned over each other
def noticeboard(i):
    i.box(1.8, 1.1, .02, "wood_pale", (0, 0, .01), bevel=0); i.box(1.72, 1.02, .008, "card", (0, 0, .020), bevel=0); g = np.random.default_rng(12); [i.box(w, h, .002, ("paper", "paper", "cream", "yellow", "pink", "paper_old")[int(g.integers(0, 6))], (x + g.uniform(-.04, .04), y + g.uniform(-.05, .05), .027 + .0022 * k), (0, 0, g.uniform(-5, 5)), 0) for k, (x, y, w, h) in enumerate((-.65 + .26 * (n % 6), .26 - .48 * (n // 6), g.uniform(.18, .24), g.uniform(.24, .34)) for n in range(12))]


@module("dispenser")   # a hand-gel stand by a door
def dispenser(i): i.cyl(.15, .02, "clingrey", (0, .01, 0), seg=14, bevel=.004); i.rod((0, .02, 0), (0, 1.25, 0), .018, "sst", 8, 0); i.box(.15, .28, .12, "clinwhite", (0, 1.18, .05), bevel=.02, segs=1); i.box(.09, .10, .01, "teal", (0, 1.22, .112), bevel=0); i.box(.24, .30, .01, "paper", (0, 1.50, .0), bevel=0)


@module("oxygen_tank")   # a hospital's liquid oxygen: an upright tank 2.2 across and 6.4 high, its finned vaporiser beside it at +x
def oxygen_tank(i):
    T = "clinwhite"; i.box(4.6, .18, 3.0, "conc", (.7, .09, 0), bevel=.02, segs=1); [i.rod((math.cos(a) * .85, .15, math.sin(a) * .85), (math.cos(a) * .85, .95, math.sin(a) * .85), .08, "clingrey", 8, 0) for a in np.arange(.5, 6.2, 2.094)]
    i.lathe([(0, .75), (.7, .85), (1.0, 1.1), (1.1, 1.45), (1.1, 5.7), (1.0, 6.05), (.7, 6.3), (0, 6.42)], T, seg=24 if not FAR(i) else 14, smooth=50); i.sticker("oxygen", 1.1, 1.7, 150, lambda p: (p.fill((.78, .80, .80)), p.rect(0, 0, p.w, p.h * .22, (.05, .35, .60)), p.text("液態氧", p.w / 2, p.h * .45, 42, (.05, .25, .5)), p.text("LIQUID OXYGEN", p.w / 2, p.h * .66, 15, (.05, .25, .5)), p.text("嚴禁煙火", p.w / 2, p.h * .84, 27, (.75, .08, .06))), (0, 3.6, 1.125), (0, 0, 0), .4)
    [i.tube(P, .035, "sst", 6) for P in ([(.4, .9, .6), (.4, .5, .9), (1.6, .5, .9), (1.6, .8, .4)], [(-.4, .9, .6), (-.4, .4, 1.2), (2.6, .4, 1.2), (2.6, .4, 1.5)])]; i.box(.5, .7, .22, "clingrey", (-.9, 1.5, .95), (0, -38, 0), .01, 1); i.lathe([(.09, 0), (.09, .03), (0, .03)], T, (.2, 1.5, 1.12), (90, 0, 0), 12)
    for k in range(5):
        for z in (-.5, 0, .5): x = 1.5 + k * .32; i.rod((x, .35, z), (x, 3.2, z), .025, "sst", 5, 0); (i.box(.20, 2.6, .006, "sst", (x, 1.8, z), bevel=0), i.box(.006, 2.6, .20, "sst", (x, 1.8, z), bevel=0))


@module("serum_rig")   # a small synthesiser on a bench, .5 x .2 x .42, and its rack of vials at +x (serum_bench.gd)
def serum_rig(i):
    i.box(.50, .19, .42, "clinwhite", (0, .10, 0), bevel=.025, segs=2); i.box(.42, .025, .36, "teal_p", (0, .205, 0), bevel=.010, segs=1); i.cyl(.10, .035, "acryl", (-.08, .230, .02), seg=18, bevel=.008); [i.cyl(.012, .05, ("red", "blue", "yellow", "green")[k], (-.08 + math.cos(k * 1.571) * .06, .245, .02 + math.sin(k * 1.571) * .06), seg=7, bevel=0) for k in range(4)]; i.box(.16, .07, .006, "screen_g", (.12, .13, .213), bevel=0); [i.cyl(.010, .012, m, (-.18 + k * .04, .13, .213), (90, 0, 0), 8, 0) for k, m in enumerate(("led_g", "led_a", "red"))]
    i.box(.17, .012, .27, "sst", (.39, .006, 0), bevel=.003, segs=1); [i.rod((.39 + sx * .075, .01, sz * .12), (.39 + sx * .075, .085, sz * .12), .005, "sst", 5, 0) for sx in (-1, 1) for sz in (-1, 1)]; i.box(.17, .006, .27, "sst", (.39, .085, 0), bevel=0); [(i.cyl(.014, .12, "led_g" if k % 2 else "acryl", (.36 + (k % 2) * .06, .075, -.09 + (k // 2) * .09), seg=9, bevel=0), i.cyl(.016, .014, "black", (.36 + (k % 2) * .06, .140, -.09 + (k // 2) * .09), seg=9, bevel=0)) for k in range(6)]
    i.tube([(.24, .12, -.05), (.30, .20, -.03), (.36, .16, -.05)], .005, "acryl", 5)


@module("laptop")   # an open laptop, .4 x .3 closed, its screen lit, to +z
def laptop(i): i.box(.40, .018, .28, "gunmetal", (0, .009, .02), bevel=.004, segs=1); i.box(.34, .003, .12, "black", (0, .019, -.01), bevel=0); i.box(.10, .002, .06, "clingrey", (0, .0185, .115), bevel=0); T = i.T.copy(); import mathutils; i.T = T @ mathutils.Matrix.Translation((0, .015, -.12)) @ rot(-16, 0, 0); i.box(.40, .26, .010, "gunmetal", (0, .13, 0), bevel=.003, segs=1); i.box(.375, .225, .002, "screen_b", (0, .135, .006), bevel=0); i.box(.07, .07, .002, "paper", (0, .135, .0075), bevel=0); i.box(.026, .026, .002, "black", (0, .135, .0095), (0, 0, 45), 0); i.T = T


def _binder(i, name, cover, big, zh, en, size=44):
    i.box(.32, .006, .42, cover, (0, .003, 0), bevel=0)
    i.box(.27, .044, .39, "paper", (.012, .028, 0), (0, 1.5, 0), .002, 1)
    i.box(.012, .05, .42, cover, (-.154, .028, 0), bevel=0)
    i.box(.32, .005, .42, cover, (0, .054, 0), (0, 0, 1.4), 0)
    i.sticker(name, .20, .22, 200, lambda p: (p.fill((.93, .92, .88)), p.text(big, p.w / 2, p.h * .28, size, (.6, .05, .04)), p.text(zh, p.w / 2, p.h * .60, 32, (.05, .2, .25)), p.text(en, p.w / 2, p.h * .84, 16, (.05, .2, .25))), (.02, .0595, 0), (-90, 0, 0), .2)
    for z in (-.12, .12):
        i.arc(.022, 0, 180, .003, "sst", (-.12, .045, z), (0, 0, 0), 9, 4)


@module("binder")   # a thick binder lying shut, its cover sheet up, .32 x .06 x .42
def binder(i):
    _binder(i, "binder", "teal_p", "PB-7", "試驗時程", "TRIAL SCHEDULE")


@module("binder_shop")   # a convenience shop's shift log
def binder_shop(i):
    _binder(i, "binder_shop", "red_p", "交接簿", "早 中 晚 班", "SHIFT LOG", 40)


@module("binder_mrt")   # the station's log
def binder_mrt(i):
    _binder(i, "binder_mrt", "vinyl_b", "站務日誌", "臺北捷運", "STATION LOG", 36)


@module("binder_pay")   # what was paid, and to whom
def binder_pay(i):
    _binder(i, "binder_pay", "vinyl_k", "付款紀錄", "機密", "PAYMENTS", 36)


@module("report")   # a stapled report with a red stamp, .3 x .03 x .22 (the long side to x)
def report(i): i.box(.297, .010, .21, "paper_old", (0, .005, 0), bevel=0); i.box(.29, .004, .205, "paper", (.004, .012, .003), bevel=0); i.sticker("report", .27, .19, 300, lambda p: (p.fill((.90, .88, .82)), p.text("萬華長照中心 通報單", p.w * .5, p.h * .16, 17, (.1, .1, .12)), [p.rect(p.w * .08, p.h * (.30 + .085 * k), p.w * (.84 if k % 3 else .6), p.h * .022, (.35, .35, .36)) for k in range(7)], p.text("不予歸檔", p.w * .66, p.h * .62, 27, (.75, .06, .05))), (.004, .0155, .003), (-90, 0, 0), .3)


@module("genset")   # a diesel generator, 2.4 x 1.6 x 1.2: a louvred hood, its tank on top, the exhaust at +x
def genset(i):
    i.box(2.4, .16, 1.2, "gunmetal", (0, .08, 0), bevel=.01, segs=1); i.box(2.3, 1.05, 1.05, "olive", (0, .70, 0), bevel=.03, segs=2); [i.box(.62, .028, .03, "gunmetal", (-.72 + c * .74, .48 + k * .075, s * .53), (30 * s, 0, 0), 0) for c in range(2) for k in range(4 if FAR(i) else 8) for s in (-1, 1)]; i.box(.50, .52, .02, "clingrey", (.80, .80, .53), bevel=.006, segs=1); [i.cyl(.055, .02, "clinwhite", (.68 + k * .13, .95, .545), (90, 0, 0), 12, .003) for k in range(3)]; [i.cyl(.02, .02, m, (.66 + k * .09, .80, .545), (90, 0, 0), 8, 0) for k, m in enumerate(("led_g", "led_a", "red", "yellow"))]; i.box(.18, .10, .012, "vermil", (.80, .64, .545), bevel=0)
    i.box(1.6, .36, .86, "yellow", (-.20, 1.42, 0), bevel=.05, segs=2); i.cyl(.06, .06, "black", (-.75, 1.63, 0), seg=12, bevel=.008); i.sticker("diesel", .6, .22, 150, lambda p: (p.fill((.85, .68, .08)), p.text("柴油 DIESEL", p.w / 2, p.h / 2, 21, (.1, .1, .1))), (-.20, 1.42, .4315), (0, 0, 0), .4)
    i.tube([(.95, 1.2, .30), (.95, 1.75, .30), (.95, 1.95, .30), (1.02, 2.05, .30)], .07, "gunmetal", 10); i.cyl(.11, .42, "zinc", (.95, 1.55, .30), seg=14, bevel=.02); i.tube([(-1.15, .5, .3), (-1.4, .3, .5), (-1.45, .02, .9)], .035, "black", 6)


@module("terminal_kvm")   # a server room's console on its stand, 1.1 wide: the screen on at y 1.1, a keyboard shelf; the front to +z
def terminal_kvm(i): i.box(.50, .04, .50, "gunmetal", (0, .02, 0), bevel=.008, segs=1); i.box(.16, .92, .12, "gunmetal", (0, .48, -.05), bevel=.01, segs=1); i.box(.92, .035, .42, "clingrey", (0, .80, .06), bevel=.008, segs=1); i.box(.46, .02, .16, "black", (-.05, .828, .14), bevel=.003, segs=1); i.box(.06, .025, .10, "black", (.30, .83, .14), bevel=.006, segs=1); i.box(.98, .56, .07, "black", (0, 1.15, -.06), bevel=.012, segs=1); i.box(.92, .50, .004, "screen_g", (0, 1.15, -.023), bevel=0); [i.box(w, .018, .003, "led_g", (-.40 + w / 2, 1.34 - k * .045, -.020), bevel=0) for k, w in enumerate((.42, .60, .30, .52, .24, .66, .12))]; i.box(.16, .10, .003, "paper", (.36, .98, -.018), (0, 0, 5), 0)


@module("desk_boss")   # an executive's desk, 2.0 x .9, dark wood and leather: a lamp, a plate, a photograph; his chair at -z
def desk_boss(i):
    D = "wood_dark"; i.box(2.0, .05, .9, D, (0, .735, 0), bevel=.012, segs=2); [i.box(.50, .70, .78, D, (s * .68, .36, 0), bevel=.01, segs=1) for s in (-1, 1)]; i.box(.86, .52, .03, D, (0, .45, .30), bevel=0); [i.box(.42, .19, .015, "wood", (s * .68, .15 + k * .215, -.395), bevel=.005, segs=1) for s in (-1, 1) for k in range(3)]; i.box(.62, .004, .42, "vinyl_k", (0, .762, -.08), bevel=0)
    i.lathe([(.09, 0), (.09, .02), (.015, .03), (.012, .30)], "brass" if "brass" in M else "goldleaf", (-.78, .76, .12), seg=14); i.lathe([(.05, .42), (.15, .28), (.145, .28), (.045, .41)], "green", (-.78, .76, .12), seg=16); i.sticker("bossplate", .30, .075, 260, lambda p: (p.fill((.10, .07, .04)), p.text("執行長 蔡維德", p.w / 2, p.h / 2, 14, (.9, .75, .35))), (.55, .80, .335), (-14, 0, 0), .1); i.box(.32, .08, .05, D, (.55, .797, .31), bevel=0); i.box(.17, .22, .015, "sst", (.80, .87, -.05), (-14, 160, 0), .003, 1); i.box(.24, .03, .32, "paper", (.52, .775, -.12), (0, 8, 0), 0); chair(i, .1, -.80, -14)


@module("barrier_arm")   # a gate's barrier: its yellow box, the arm of 3.6 m up, red and white; the arm goes to +z when it falls
def barrier_arm(i): i.box(.34, 1.05, .34, "yellow", (0, .53, 0), bevel=.02, segs=1); i.box(.22, .10, .01, "black", (0, .85, .175), bevel=0); [i.box(.05, .60, .09, "red" if k % 2 else "clinwhite", (0, 1.05 + .60 * k * .985 + .3, .05 + .60 * k * .17), (9.8, 0, 0), 0) for k in range(6)]; i.cyl(.07, .12, "black", (0, 1.0, .0), (0, 0, 90), 12, .01); i.lathe([(.05, 0), (.05, .08), (0, .11)], "vermil", (0, 1.05, -.12), seg=10)


@module("gate_slide")   # a sliding gate of steel bars, 5 m along x, 2.2 high, on its rail
def gate_slide(i): [i.box(5.0, .07, .06, "gunmetal", (0, y, 0), bevel=0) for y in (.16, 1.15, 2.16)]; [i.box(.07, 2.1, .06, "gunmetal", (x, 1.15, 0), bevel=0) for x in (-2.46, 0, 2.46)]; [i.box(.028, 2.0, .028, "gunmetal", (-2.3 + k * .1533, 1.15, 0), bevel=0) for k in range(0, 31, 2 if FAR(i) else 1)]; [i.cyl(.08, .04, "zinc", (x, .08, 0), (90, 0, 0), 12, 0) for x in (-2.0, 2.0)]; i.box(1.0, .30, .012, "teal_p", (1.2, 1.55, .04), bevel=0)


@module("cctv")   # a camera on its arm; the wall behind it at z 0, looking down to +z
def cctv(i): i.box(.10, .14, .03, "clinwhite", (0, 0, .015), bevel=.006, segs=1); i.tube([(0, 0, .02), (0, .02, .16), (0, -.02, .24)], .014, "clinwhite", 6); i.box(.10, .09, .26, "clinwhite", (0, -.05, .32), (18, 0, 0), .015, 1); i.box(.12, .015, .30, "clinwhite", (0, .005, .33), (18, 0, 0), .004, 1); i.cyl(.032, .03, "black", (0, -.092, .455), (108, 0, 0), 12, .004); i.box(.012, .012, .004, "led_a", (.032, -.06, .447), (18, 0, 0), 0)


@module("shutter_roll")   # a loading bay's roller door rolled up, for an opening 4.0 x 3.2: its box above, rails at the sides, bumpers; the wall's face at z 0
def shutter_roll(i): i.box(4.4, .55, .42, "clingrey", (0, 3.47, .22), bevel=.02, segs=1); i.box(3.9, .22, .05, "zinc", (0, 3.08, .10), bevel=0); [i.box(3.9, .012, .02, "gunmetal", (0, 3.0 + k * .055, .13), bevel=0) for k in range(4)]; [i.box(.14, 3.2, .12, "zinc", (s * 2.02, 1.6, .06), bevel=0) for s in (-1, 1)]; [i.box(.24, .55, .16, "tyre", (s * 2.02, .55, .16), bevel=.02, segs=1) for s in (-1, 1)]; i.box(.16, .26, .08, "yellow", (2.32, 1.35, .04), bevel=.01, segs=1); [i.cyl(.022, .02, m, (2.32, 1.42 - k * .07, .085), (90, 0, 0), 8, 0) for k, m in enumerate(("green", "black", "red"))]


@module("lamp_flood")   # a floodlight mast, 8 m, two heads tilted down to +z
def lamp_flood(i): i.lathe([(.16, 0), (.16, .04), (.10, .06), (.06, 7.9), (0, 7.9)], "zinc", seg=10); i.box(.30, .10, .30, "conc", (0, .05, 0), bevel=.01, segs=1); i.box(1.3, .07, .07, "zinc", (0, 7.9, 0), bevel=0); [(i.box(.46, .34, .12, "gunmetal", (s * .42, 7.98, .10), (-38, 0, 0), .015, 1), i.box(.40, .28, .008, "bulb_w", (s * .42, 7.93, .155), (-38, 0, 0), 0)) for s in (-1, 1)]; i.box(.20, .34, .12, "clingrey", (0, 1.2, .14), bevel=.01, segs=1)


# ================================================================ names in standing letters (StreetKit.letters: the engine's own cannot cut a character such as 醫 into triangles)
def letters(i, words):
    """The words one unit high (an em), one deep, their middle at the origin, their face to +z."""
    import os, bmesh, bpy
    p = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "assets", "Fonts", "NotoSansTC", "NotoSansTC-Bold-signage.otf")
    c = bpy.data.curves.new("t", "FONT"); c.font = bpy.data.fonts.load(os.path.abspath(p), check_existing=True); c.body = words; c.size = 1; c.extrude = .5; c.resolution_u = 1 if FAR(i) else 3; o = bpy.data.objects.new("t", c); bpy.context.collection.objects.link(o)
    me = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get())); P = np.array([v.co[:] for v in me.vertices]); mid = (P.max(0) + P.min(0)) / 2
    for v in me.vertices: v.co = [(v.co[0] - mid[0]) * 2.848, (v.co[1] - mid[1]) * 2.848 - .06, v.co[2] - mid[2]]   # Blender's letters are smaller than an em
    bm = bmesh.new(); bm.from_mesh(me); bpy.data.objects.remove(o); bpy.data.meshes.remove(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5); i._keep(bm, "tint_plastic", 0, 1, 25)


for k, w in (("lt_xinyi_zh", "信義綜合醫院"), ("lt_xinyi_en", "XINYI GENERAL HOSPITAL"), ("lt_penglai_zh", "蓬萊生技"), ("lt_penglai_en", "PENGLAI BIOTECH")): module(k)(lambda i, w=w: letters(i, w))
