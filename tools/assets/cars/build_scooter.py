#!/usr/bin/env python3
"""The scooter that stands everywhere (WP-208, after WP-202): a 125 cc commuter, its front to +z, its origin SCOOTER_STAND (0.33 m) over the
ground. Colours lie in a small picture (scooter.png: a palette, the number plate), so that a copy's own colour (COLOR) can be the
paint of its panels alone (UV2.x over 1). Usage (project root): python3 tools/assets/cars/build_scooter.py"""
import math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "items")); ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
import numpy as np, cv2, cairocffi as cairo
import item_lib
from item_lib import M, Pen
P = "paint"; M.update({"paint": ((1, 1, 1), 2.22, 0, None), "plastic": ((.022, .022, .024), .72, 0, None), "plastic2": ((.05, .05, .053), .6, 0, None), "seat": ((.016, .015, .015), .5, 0, None), "tyre2": ((.014, .014, .014), .9, 0, None), "rim": ((.30, .31, .32), .35, .8, None), "lens": ((.62, .66, .68), .08, .1, None), "tail": ((.42, .012, .010), .2, 0, None), "amber": ((.62, .24, .02), .25, 0, None), "exhaust": ((.24, .235, .23), .35, .85, None), "mirrorg": ((.45, .50, .54), .05, .9, None)})


def wheel(i, z):
    q = .235; i.lathe([(q * .66, -.045), (q * .84, -.055), (q * .97, -.036), (q, 0), (q * .97, .036), (q * .84, .055), (q * .66, .045)], "tyre2", (0, q, z), (0, 0, 90), 18, 0, 60); i.lathe([(q * .60, -.036), (q * .70, -.044), (q * .70, .044), (q * .60, .036), (q * .60, -.036)], "rim", (0, q, z), (0, 0, 90), 16)
    for k in range(5): a = k * 72 + 12; i.box(.030, .115, .034, "rim", (0, q + math.sin(math.radians(a)) * .085, z + math.cos(math.radians(a)) * .085), (90 - a, 0, 0), 0)
    i.cyl(.036, .10, "plastic2", (0, q, z), (0, 0, 90), 10, 0); i.cyl(.080, .008, "rim", (.040, q, z), (0, 0, 90), 12, 0)


def scooter(i):
    fz, rz = .585, -.60; wheel(i, fz); i.one = len(i.parts); wheel(i, rz)
    # Fork and front mudguard
    for s in (-1, 1): i.rod((s * .072, .235, fz), (s * .070, .56, fz - .11), .018, "plastic2", 8, 0)
    n = 9; A = np.linspace(-20, 150, n); i.slab([(fz + math.cos(math.radians(a)) * .275, .235 + math.sin(math.radians(a)) * .275) for a in A] + [(fz + math.cos(math.radians(a)) * .255, .235 + math.sin(math.radians(a)) * .255) for a in A[::-1]], .145, P, bevel=.010, segs=1)
    # Apron: the shield before the legs, its dark inside, headlight and lamps
    i.slab([(.52, .47), (.55, .60), (.50, .78), (.41, .95), (.33, .97), (.31, .90), (.33, .60), (.28, .34), (.33, .30), (.43, .36)], .400, P, bevel=.075, segs=2); i.slab([(.325, .32), (.345, .60), (.325, .90), (.275, .88), (.285, .60), (.245, .34)], .330, "plastic", bevel=.030, segs=2)
    i.blob(.19, .11, .10, "lens", (0, .70, .505), (-22, 0, 0), 2.6, nu=12, nv=6); i.box(.24, .03, .02, "plastic", (0, .775, .500), (-25, 0, 0), .006, 1); [i.blob(.09, .045, .06, "amber", (s * .145, .80, .455), (-20, s * 28, 0), 2.4, nu=8, nv=5) for s in (-1, 1)]; i.box(.12, .012, .02, "rim", (0, .58, .548), (0, 0, 0), .003, 1)
    # Handlebar, its cover, clocks, grips, levers, mirrors
    i.slab([(.44, .98), (.45, 1.02), (.36, 1.075), (.24, 1.05), (.25, .99), (.33, .95)], .330, P, bevel=.035, segs=2); i.box(.17, .012, .085, "seat", (0, 1.062, .285), (24, 0, 0), .004, 1); i.box(.14, .004, .06, "lens", (0, 1.070, .283), (24, 0, 0), 0); i.rod((0, .60, .37), (0, 1.0, .33), .035, "plastic", 8, 0)
    for s in (-1, 1):
        i.rod((s * .15, 1.015, .32), (s * .345, 1.010, .265), .012, "rim", 7, 0); i.rod((s * .225, 1.014, .298), (s * .350, 1.010, .264), .0185, "plastic", 9, .002); i.rod((s * .20, 1.020, .345), (s * .335, 1.005, .325), .007, "rim", 6, 0)
        i.tube([(s * .175, 1.03, .315), (s * .20, 1.12, .325), (s * .245, 1.19, .315)], .0065, "plastic", 5); i.blob(.125, .080, .030, "plastic", (s * .265, 1.225, .312), (0, s * -10, 0), 3, nu=10, nv=5); i.blob(.110, .066, .006, "mirrorg", (s * .265, 1.225, .296), (0, s * -10, 0), 3, nu=10, nv=4)
    # Floor and the panels under it
    i.slab([(.30, .30), (.30, .345), (-.10, .345), (-.12, .30)], .300, "plastic", bevel=.012, segs=1); [i.box(.24, .008, .018, "plastic2", (0, .349, -.05 + k * .055), bevel=0) for k in range(6)]; i.slab([(.31, .24), (.33, .33), (-.16, .33), (-.18, .22)], .270, P, bevel=.030, segs=2)
    # Body, seat, tail
    i.slab([(-.10, .33), (-.055, .50), (-.10, .695), (-.42, .735), (-.86, .800), (-.955, .770), (-.93, .690), (-.72, .560), (-.46, .470), (-.24, .34)], .330, P, bevel=.075, segs=2); i.slab([(-.12, .36), (-.075, .52), (-.115, .66), (-.155, .66), (-.16, .36)], .240, "plastic", bevel=.012, segs=1)
    i.slab([(-.065, .690), (-.050, .745), (-.13, .785), (-.42, .770), (-.52, .815), (-.80, .850), (-.845, .820), (-.80, .780), (-.42, .715)], .290, "seat", bevel=.042, segs=2)
    [i.slab([(-.36, .560), (-.88, .700), (-.89, .672), (-.38, .525)], .004, "plastic", c=(s * .1655, 0, 0), bevel=0) for s in (-1, 1)]
    i.tube([(.125, .790, -.66), (.135, .860, -.84), (.10, .880, -.955), (-.10, .880, -.955), (-.135, .860, -.84), (-.125, .790, -.66)], .011, "rim", 6); i.blob(.22, .070, .060, "tail", (0, .735, -.945), (12, 0, 0), 3, nu=10, nv=5); [i.blob(.065, .045, .06, "amber", (s * .135, .705, -.925), p=2.4, nu=8, nv=5) for s in (-1, 1)]
    i.slab([(-.80, .60), (-.93, .66), (-1.00, .40), (-.985, .385), (-.90, .50), (-.78, .54)], .150, "plastic", bevel=.008, segs=1); i.sticker("plate", .260, .140, 180, lambda p: (p.fill((.95, .95, .93)), p.rect(4, 4, 172, 88, (.1, .1, .1), 5), p.rect(7, 7, 166, 82, (.95, .95, .93), 4), p.text("MEF·0417", 90, 48, 38, (.05, .05, .05), font="DejaVu Sans")), (0, .475, -.988), (14, 180, 0), .5)
    # Engine, belt case, exhaust, shocks, stand
    i.slab([(-.20, .20), (-.18, .36), (-.42, .42), (-.70, .31), (-.72, .17), (-.60, .145)], .080, "plastic2", c=(-.105, 0, 0), bevel=.022, segs=2); i.box(.16, .16, .24, "plastic2", (.0, .30, -.32), bevel=.02, segs=1); i.cyl(.055, .02, "rim", (-.148, .235, -.62), (0, 0, 90), 10, 0); i.cyl(.045, .02, "rim", (-.148, .285, -.30), (0, 0, 90), 10, 0)
    i.tube([(.08, .26, -.26), (.13, .18, -.36), (.145, .20, -.48)], .017, "exhaust", 8); i.lathe([(.022, 0), (.045, .03), (.052, .10), (.052, .36), (.042, .40), (.020, .41)], "exhaust", (.150, .205, -.47), (-104, 0, 0), 14); i.box(.012, .062, .23, "plastic", (.204, .255, -.68), (-14, 0, 0), .006, 1)
    [i.rod((s * .11, .30, -.68), (s * .115, .56, -.62), .016, "plastic2", 7, 0) for s in (-1, 1)]; [i.lathe([(.026, -.006), (.030, 0), (.026, .006)], "tail", (s * .1125, .37 + k * .026, -.664 + k * .006), (13, 0, 0), 9) for s in (-1, 1) for k in range(5)]; i.tube([(-.10, .24, -.16), (-.15, .06, -.10), (-.16, .008, -.09)], .011, "rim", 6); i.box(.05, .008, .04, "rim", (-.165, .004, -.09), bevel=0)


def main(far=False):
    L = item_lib.Labels(256, 128); scooter(item_lib.Item(L)); L.lay(); i = (far_kit() if far else item_lib.Item)(L); scooter(i); out = os.path.join(ROOT, "assets", "vehicles")
    # The palette: a dot of 6 x 6 for each colour, along the foot of the picture
    img = np.frombuffer(L.s.get_data(), 'u1').reshape(L.high, L.wide, 4)[..., :3].copy(); pal = {}; parts = []
    enc = lambda c: tuple(int(round(255 * (12.92 * v if v <= .0031308 else 1.055 * v ** (1 / 2.4) - .055))) for v in c)
    for V, N, C, R, U in i.parts:
        C2, U2 = [], []
        for c, r, u in zip(C, R, U):
            if u[0] > .02 or u[1] > .04: C2.append((1, 1, 1)); U2.append(u); continue      # a printed face
            k = pal.setdefault(tuple(np.round(c, 4)), len(pal)); C2.append((1, 1, 1)); U2.append(((k * 8 + 4) / L.wide, (L.high - 4) / L.high))
        parts.append((V, [np.array(n) for n in N], C2, R, U2))
    if far:   # from 34 m on: what is smaller than a hand is not there (0249)
        ext = lambda V: sorted(np.ptp(np.array(V), axis=0)); parts = [p for p in parts if ext(p[0])[1] > .055 and ext(p[0])[2] > .16]
    for c, k in pal.items(): img[L.high - 8:, k * 8:k * 8 + 8] = enc(c)[::-1]
    i.parts = [([v - np.array((0, .33, 0)) for v in V], N, C, R, U) for V, N, C, R, U in parts]; t = i.save(os.path.join(out, "scooter_far.gltf" if far else "scooter.gltf")); far or cv2.imwrite(os.path.join(out, "scooter.png"), img); print("scooter: %d triangles, %d colours" % (t, len(pal)))



def driven():
    """The one Zhen rides (WP-204): its body without wheels (scooter_body, as the other), and a wheel by itself (scooter_wheel, its hub at 0)."""
    L = item_lib.Labels(256, 128); scooter(item_lib.Item(L)); L.lay(); i = item_lib.Item(L); scooter(i); out = os.path.join(ROOT, "assets", "vehicles"); pal = {}; parts = []
    for V, N, C, R, U in i.parts:   # the same dots of the same picture, in the same order
        U2 = [u if u[0] > .02 or u[1] > .04 else ((pal.setdefault(tuple(np.round(c, 4)), len(pal)) * 8 + 4) / L.wide, (L.high - 4) / L.high) for c, u in zip(C, U)]
        parts.append((V, [np.array(n) for n in N], [(1, 1, 1)] * len(C), R, U2))
    n = i.one; move = lambda ps, d: [([v - np.array(d) for v in V], N, C, R, U) for V, N, C, R, U in ps]
    i.parts = move(parts[2 * n:], (0, .33, 0)); a = i.save(os.path.join(out, "scooter_body.gltf")); i.parts = move(parts[:n], (0, .235, .585)); b = i.save(os.path.join(out, "scooter_wheel.gltf")); print("scooter_body %d, scooter_wheel %d triangles" % (a, b))


def far_kit():
    """The street's way to draw a part from some way off (build_street.Far), without building the street."""
    import re; src = open(os.path.join(HERE, "..", "street", "build_street.py")).read(); d = {"item_lib": item_lib, "np": np, "M": M}; exec(src[src.index("class Far"):src.index("def keep")], d); return d["Far"]


main(); main(True); driven()
