"""An airport's parts (WP-208, Songshan): airliners, a light plane, a fuel truck, stairs, luggage carts, check-in desks, a control tower's cab, and the
palace of a hotel that is seen over its fence. As modules.py: metres. Aircraft lie along x, the nose at +x, y 0 the ground."""
import math
import numpy as np
from modules import module, FAR, bar, tri, M, K, W
from modules_coast import loft, face, sheet
from modules_port import face2
M.update({"jetwhite": ((.70, .71, .72), .34, 0, None), "jetblue": ((.018, .075, .27), .32, 0, None), "jetgrey": ((.36, .38, .40), .45, .1, None), "jetpink": ((.62, .10, .22), .4, 0, None), "nozzle": ((.16, .15, .145), .45, .8, None), "canopy": ((.035, .055, .070), .06, .1, None), "avgas": ((.03, .14, .42), .4, 0, None), "tankwhite": ((.62, .62, .59), .55, 0, None),
    "palace_r": ((.40, .05, .03), .8, 0, None), "palace_g": ((.62, .36, .07), .5, 0, None), "palace_w": ((.58, .55, .48), .9, 0, None), "deskgrey": ((.42, .43, .43), .5, 0, None), "screen_on": ((.10, .26, .42), .2, 0, None)})


def ring_loft(i, P, mat, n=20, smooth=50, zs=1.0):
    """A closed body along x: P stations (x, y of the middle, radius y, radius z)."""
    import bmesh
    bm = bmesh.new(); R = []
    for x, y, a, b in P: R.append([bm.verts.new((x, y + a * math.sin(t), b * zs * math.cos(t))) for t in np.linspace(0, 2 * math.pi, n, endpoint=False)] if max(a, b) > 1e-3 else [bm.verts.new((x, y, 0))])
    for A, B in zip(R, R[1:]):
        for k in range(n):
            f = list(dict.fromkeys([A[k % len(A)], A[(k + 1) % len(A)], B[(k + 1) % len(B)], B[k % len(B)]]))
            if len(f) > 2: bm.faces.new(f)
    for r in (R[0], R[-1]):
        if len(r) > 1: bm.faces.new(r)
    i._keep(bm, mat, 0, 1, smooth)


def wing(i, root, tip, c0, c1, t0, t1, mat, back=.0):
    """A wing from root to tip (its leading edge's points), chords c0, c1 along -x, thickness t0, t1."""
    import bmesh
    sec = [(0, .0), (-.06, .55), (-.30, 1.0), (-.65, .7), (-1, .06), (-1, -.06), (-.6, -.45), (-.25, -.6), (-.04, -.35)]; root, tip = np.array(root, float), np.array(tip, float); up = np.array((0, 1., 0)) if abs(tip[2] - root[2]) > abs(tip[1] - root[1]) else np.array((0, 0, 1.))
    bm = bmesh.new(); A = [bm.verts.new(tuple(root + (a * c0, 0, 0) + up * b * t0 / 2)) for a, b in sec]; B = [bm.verts.new(tuple(tip + (a * c1, 0, 0) + up * b * t1 / 2)) for a, b in sec]; n = len(sec); [bm.faces.new((A[k], A[(k + 1) % n], B[(k + 1) % n], B[k])) for k in range(n)]; bm.faces.new(A); bm.faces.new(B); i._keep(bm, mat, 0, 1, 35)


@module("airliner")   # a twin-jet at its stand, 38 m, 32 m across: white over blue, Formosa Air's plum blossom on the fin
def airliner(i):
    J, B = "jetwhite", "jetblue"; y = 3.95; n = 14 if FAR(i) else 24
    ring_loft(i, [(18.3, y - .35, 0, 0), (18.1, y - .33, .42, .42), (17.5, y - .25, .88, .90), (16.6, y - .14, 1.32, 1.34), (15.4, y - .04, 1.72, 1.74), (13.8, y, 1.94, 1.95), (11.5, y, 2.0, 2.0), (-10.0, y, 2.0, 2.0), (-13.5, y + .18, 1.82, 1.82), (-16.5, y + .55, 1.42, 1.42), (-19.0, y + .95, .92, .92), (-20.8, y + 1.22, .42, .42), (-21.4, y + 1.30, .20, .20)], J, n)
    for s in (-1, 1):   # the blue sweep along the belly and up the tail; windows, doors, titles
        X = np.linspace(-15.5, 12.5, 15); f = lambda x, a: (x, y + (0 if x > -10 else (-(x + 10)) * .06) + (2.012 if x > -10 else 2.012 - (-(x + 10)) * .085) * math.sin(math.radians(a)), s * (2.012 if x > -10 else 2.012 - (-(x + 10)) * .085) * math.cos(math.radians(a)))
        for a, b in zip(X, X[1:]):
            up = lambda x: -14 + 40 * max((-x - 6) / 10, 0) ** 1.6; lo = lambda x: -26 + 6 * max((-x - 6) / 10, 0); sheet(i, [f(a, lo(a)), f(b, lo(b)), f(b, up(b)), f(a, up(a))], B, (0, 0, s))
        for x in np.arange(-11.2, 12.8, .92 if not FAR(i) else 1.84):
            if abs(x - .4) > 1.2 or FAR(i): i.box(.27, .40, .03, "canopy", (x, y + .55, s * 1.935), (-s * 16, 0, 0), .06 if not FAR(i) else 0, 2)
        for x, w in ((13.55, .92), (-13.2, .80)): r = 1.985 if x > 0 else 1.86; [i.box(w if h else .04, .04 if h else 1.86, .02, "jetgrey", (x + (0 if h else e * w / 2), y + .30 + (e * .93 if h else 0), s * (r * math.cos(math.asin(min((.30 + (e * .93 if h else 0)) / r, .99))) + .005)), (-s * math.degrees(math.asin(min((.30 + (e * .93 if h else 0)) / r, .99))), 0, 0), 0) for h in (0, 1) for e in (-1, 1)]; i.box(.22, .30, .03, "canopy", (x, y + .72, s * (r * .93)), (-s * 21, 0, 0), 0)
        i.sticker("formosa_air_2", 11.4, 1.06, 760, lambda p: (p.fill((.79, .795, .80)), p.text("福爾摩沙航空", p.w * .285, p.h * .51, 58, (.04, .16, .42), font="SignRound"), p.text("FORMOSA AIR", p.w * .775, p.h * .53, 34, (.04, .16, .42))), (5.0, y + 1.33, s * 1.53), (-41.5, 0 if s > 0 else 180, 0), .35)
        i.sticker("jetreg", 1.7, .34, 130, lambda p: (p.fill((.86, .865, .87)), p.text("B-22318", p.w / 2, p.h / 2, 20, K)), (-15.2, y + .55, s * 1.60), (0, (0 if s > 0 else 180) + s * 6.5, 0), .4)
        # Wing, its fence, flaps' fairings, the engine on its pylon
        wing(i, (4.6, y - 1.05, s * 1.6), (-3.4, y - .15, s * 16.0), 6.6, 1.55, .82, .22, J); wing(i, (-2.5, y - .10, s * 15.7), (-3.9, y + 1.45, s * 16.7), 1.7, .75, .16, .08, B); [i.blob(2.6, .34, .30, J, (-2.0 - k * .75, y - 1.15 + k * .16, s * (4.2 + k * 3.0)), nu=8, nv=6) for k in range(3)]; i.blob(9.0, 1.3, 2.6, J, (1.0, y - 1.62, s * .9), p=2.4, nu=14, nv=8)
        ex, ey, ez = 4.4, y - 2.12, s * 5.7; i.lathe([(.72, -2.15), (.92, -1.9), (1.02, -1.0), (1.02, .2), (.92, 1.15), (.78, 1.35), (.80, 1.22), (.74, .9), (.72, .3)], J, (ex, ey, ez), (0, 0, -90), 20 if not FAR(i) else 12); i.lathe([(.72, .32), (.24, .36), (.10, .62), (0, .74)], "nozzle", (ex, ey, ez), (0, 0, -90), 14)
        if not FAR(i): [i.box(.03, .56, .15, "nozzle", (ex + .38, ey + math.sin(a) * .44, ez + math.cos(a) * .44), (90 - math.degrees(a), 0, 0), 0) for a in np.arange(0, 6.28, .449)]
        i.lathe([(.38, -3.5), (.55, -2.9), (.66, -2.1), (.60, -1.9)], "nozzle", (ex, ey, ez), (0, 0, -90), 14); i.lathe([(.785, 1.30), (.83, 1.36), (.80, 1.40), (.76, 1.36)], "chrome", (ex, ey, ez), (0, 0, -90), 20); i.slab([(3.8, y - 1.22), (5.2, y - 1.42), (3.2, y - .92), (-.2, y - .86), (.6, y - 1.35)], .22, J, "z", (0, 0, ez), bevel=0)
        wing(i, (-17.4, y + 1.15, s * .6), (-20.2, y + 1.65, s * 5.6), 3.2, 1.25, .32, .12, J)
    wing(i, (-13.8, y + 1.8, 0), (-19.4, y + 7.6, 0), 6.4, 2.3, .42, .20, B); wing(i, (-10.2, y + 1.85, 0), (-14.6, y + 2.9, 0), 4.6, 2.6, .20, .30, B)
    for s in (-1, 1): [i.blob(.86, .86, .05, "jetpink", (-18.3 + math.cos(a) * .62, y + 5.2 + math.sin(a) * .62, s * .17), nu=12, nv=4) for a in np.arange(math.pi / 2, 7.8, 1.2566)]; i.blob(.42, .42, .07, "goldleaf", (-18.3, y + 5.2, s * .18), nu=10, nv=4)
    # The cockpit's six panes, in the nose's curve
    S = lambda x, a, s: (x, y + float(np.interp(x, (15.4, 16.6, 17.5, 18.1), (-.04, -.14, -.25, -.33))) + (float(np.interp(x, (15.4, 16.6, 17.5, 18.1), (1.73, 1.33, .89, .42))) + .012) * math.sin(math.radians(a)), s * (float(np.interp(x, (15.4, 16.6, 17.5, 18.1), (1.73, 1.33, .89, .42))) + .012) * math.cos(math.radians(a)))
    for s in (-1, 1): [sheet(i, [S(x0, a0, s), S(x1, a1, s), S(x2, a2, s), S(x3, a3, s)], "canopy", (.6, .8, s * .6)) for (x0, a0), (x1, a1), (x2, a2), (x3, a3) in (((17.25, 87), (16.55, 87), (16.50, 60), (17.12, 54)), ((17.08, 51), (16.46, 57), (16.05, 36), (16.72, 30)), ((16.62, 30), (15.95, 36), (15.42, 32), (15.62, 24)))]
    # The gear: two wheels under the nose, two pairs under the wings; chocks, a cone, a covered intake's ribbon
    for x, z, q, w in ((13.2, 0, .38, .24), (-1.6, -3.0, .55, .34), (-1.6, 3.0, .55, .34)): i.rod((x, y - 1.7, z), (x, q, z), .11, "alu", 9, 0); i.rod((x + .9, y - 1.8, z), (x, 1.2, z), .06, "alu", 7, 0); [(i.cyl(q, w, "tyre", (x, q, z + s * (w * .5 + .14)), (90, 0, 0), 18, .03), i.cyl(q * .5, w + .02, "alu", (x, q, z + s * (w * .5 + .14)), (90, 0, 0), 12, 0)) for s in (-1, 1)]; [i.box(.16, .16, .9, "yellow", (x + e * (q + .08), .08, z), (0, 0, 0), .02, 1) for e in (-1, 1)]
    i.box(1.6, 1.4, .05, J, (13.3, y - 2.15, .52), (12, 0, 0), .02, 1); i.box(1.6, 1.4, .05, J, (13.3, y - 2.15, -.52), (-12, 0, 0), .02, 1); [i.box(1.9, 1.3, .06, J, (-1.6, y - 2.0, s * 3.5), (0, 0, 0), .02, 1) for s in (-1, 1)]; i.rod((2.2, y + 2.0, 0), (2.0, y + 2.35, 0), .05, J, 5, 0); i.rod((-6.0, y - 2.0, 0), (-6.3, y - 2.3, 0), .05, J, 5, 0)


@module("plane_light")   # Amy's: a four-seat, high-winged single, white and blue, 8.3 m, 11 m across, its cowling's screws undone
def plane_light(i):
    J, B = "jetwhite", "jetblue"
    ring_loft(i, [(3.02, 1.20, .30, .36), (2.85, 1.20, .44, .47), (2.2, 1.20, .52, .52), (1.62, 1.22, .56, .56), (1.0, 1.36, .70, .60), (.2, 1.42, .74, .61), (-1.0, 1.42, .72, .59), (-1.9, 1.42, .56, .48), (-3.4, 1.46, .36, .30), (-4.9, 1.50, .20, .15), (-5.45, 1.52, .10, .07)], J, 18)
    for s in (-1, 1):   # stripe, windows, doors, struts
        f = lambda x, h: (x, h, s * (float(np.interp(x, (-5.4, -3.4, -1.9, -1.0, .2, 1.0, 1.62, 2.2, 2.85), (.08, .305, .485, .598, .615, .605, .565, .525, .475))) + .006)); X = (2.8, 2.2, 1.6, 1.0, .2, -1.0, -1.9, -3.4, -4.9)
        for a, b in zip(X, X[1:]): h = lambda x: 1.16 + .10 * max(-(x + 1) / 4, 0); sheet(i, [f(a, h(a) - .07), f(b, h(b) - .07), f(b, h(b) + .06), f(a, h(a) + .06)], B, (0, 0, s))
        sheet(i, [(1.22, 1.50, s * .612), (.12, 1.50, s * .632), (.12, 2.0, s * .47), (.72, 2.0, s * .45)], "canopy", (0, .2, s)); sheet(i, [(.02, 1.50, s * .632), (-.92, 1.50, s * .612), (-.92, 1.96, s * .45), (.02, 2.0, s * .47)], "canopy", (0, .2, s)); sheet(i, [(-1.02, 1.55, s * .608), (-1.72, 1.55, s * .52), (-1.50, 1.88, s * .42), (-1.02, 1.93, s * .45)], "canopy", (0, .2, s))
        [i.box(.025, 1.02, .012, "jetgrey", (x, 1.42, s * .628), (-s * 5, 0, 0), 0) for x in (.70, -.44)]; i.box(.16, .03, .03, "zinc", (-.30, 1.38, s * .645), bevel=0); i.rod((.18, .92, s * .52), (.16, 2.08, s * 2.7), .035, J, 7, 0); i.rod((-.30, .86, s * .30), (-.30, .30, s * 1.12), .045, J, 7, 0, .03); i.cyl(.22, .14, "tyre", (-.30, .22, s * 1.20), (90, 0, 0), 16, .02); i.cyl(.10, .15, "alu", (-.30, .22, s * 1.20), (90, 0, 0), 10, 0); i.blob(.74, .26, .22, J, (-.33, .36, s * 1.20), p=2.4, nu=10, nv=6)
        wing(i, (1.05, 2.16, s * .0), (.95, 2.20, s * 3.0), 1.62, 1.62, .22, .20, J); wing(i, (.95, 2.20, s * 3.0), (.72, 2.30, s * 5.45), 1.62, 1.12, .20, .12, J); i.box(.30, .02, 1.9, B, (.42, 2.335, s * 4.4), (1.5 * s, 2 * s, 0), 0); i.box(.02, .035, 4.6, "jetgrey", (-.32, 2.27, s * 2.9), (1.0 * s, 0, 0), 0); wing(i, (-4.42, 1.56, s * .05), (-4.72, 1.58, s * 1.72), 1.05, .72, .10, .06, J); i.blob(.10, .06, .06, ("red" if s < 0 else "green"), (.45, 2.31, s * 5.48), nu=6, nv=4)
        i.sticker("amyreg", 1.5, .34, 150, lambda p: (p.fill((.855, .86, .865)), p.text("B-07216", p.w / 2, p.h / 2, 26, (.05, .16, .42))), (-2.62, 1.50, s * .412), (0, (0 if s > 0 else 180) + s * 6.6, 0), .4)
    sheet(i, [(1.62, 1.70, -.50), (1.62, 1.70, .50), (1.02, 2.12, .44), (1.02, 2.12, -.44)], "canopy", (.7, .8, 0)); i.box(.03, .55, .03, J, (1.32, 1.91, 0), (0, 0, 35), 0); wing(i, (-3.95, 1.62, 0), (-4.98, 2.98, 0), 1.30, .80, .12, .07, J); wing(i, (-2.9, 1.72, 0), (-4.1, 1.86, 0), 1.0, .8, .06, .08, J); i.slab([(-5.15, 2.42), (-4.72, 2.42), (-5.02, 2.96), (-5.72, 2.96)], .10, B, "z", bevel=0)
    # Nose: intakes, spinner, propeller, exhaust, nose wheel; tie-down ropes, a pitot
    i.lathe([(.20, 0), (.19, .10), (.12, .24), (0, .32)], "nozzle", (3.02, 1.20, 0), (0, 0, -90), 14); [i.box(.05, .92, .15, "gunmetal", (3.12, 1.20 + s * .50, 0), (0, s * 16, 0), .02, 1) for s in (-1, 1)]; [i.box(.05, .10, .06, "yellow", (3.12, 1.20 + s * .92, 0), (0, s * 16, 0), 0) for s in (-1, 1)]; [i.box(.05, .20, .24, "inside", (3.02, 1.28, s * .27), bevel=0) for s in (-1, 1)]; i.box(.04, .12, .30, "inside", (3.0, .92, 0), bevel=0); i.rod((2.0, .74, .25), (1.7, .56, .30), .035, "nozzle", 7, 0)
    i.rod((2.25, .80, 0), (2.42, .24, 0), .04, "alu", 8, 0); i.cyl(.18, .12, "tyre", (2.42, .19, 0), (90, 0, 0), 14, .02); i.blob(.62, .22, .20, J, (2.40, .30, 0), p=2.4, nu=10, nv=6); i.rod((.4, 2.08, -3.4), (.55, 2.0, -3.4), .012, "zinc", 5, 0); i.rod((-.6, 2.24, 0), (-1.0, 2.62, 0), .012, "white", 5, 0); [i.cyl(.014, .008, "zinc", (x, 1.20 + .50 * math.sin(a), .53 * math.cos(a)), (90 - math.degrees(a), 0, 0), 6, 0) for x in (2.75, 1.72) for a in (.2, .7, 1.2, 1.9, 2.5, 2.95)] if not FAR(i) else None


@module("bowser")   # an airfield's fuel truck, 7.6 m, 100LL in blue, its cab at +x
def bowser(i):
    i.box(7.2, .22, .9, "gunmetal", (-.1, .72, 0), bevel=0); i.box(1.7, 1.55, 2.2, "tankwhite", (2.85, 1.62, 0), bevel=.12, segs=2); i.box(1.0, .75, 2.1, "tankwhite", (3.45, 1.05, 0), bevel=.10, segs=2); sheet(i, [(3.72, 1.72, -.95), (3.72, 1.72, .95), (3.48, 2.30, .85), (3.48, 2.30, -.85)], "canopy", (1, .4, 0)); [i.box(.95, .60, .03, "canopy", (2.95, 1.98, s * 1.105), bevel=0) for s in (-1, 1)]; [i.box(.20, .16, .26, "bulb_w", (3.96, 1.02, s * .80), bevel=.02, segs=1) for s in (-1, 1)]; i.box(.12, .30, 2.3, "gunmetal", (3.98, .62, 0), bevel=.02, segs=1); [i.box(.05, .40, .18, "gunmetal", (3.5, 1.9, s * 1.28), bevel=.01, segs=1) for s in (-1, 1)]
    ring_loft(i, [(1.75, 1.85, .82, .98), (1.70, 1.85, .95, 1.12), (-3.45, 1.85, .95, 1.12), (-3.5, 1.85, .82, .98)], "avgas", 18, 40); [ring_loft(i, [(x - .05, 1.85, .97, 1.14), (x + .05, 1.85, .97, 1.14)], "tankwhite", 18, 40) for x in (1.0, -.9, -2.8)]; i.box(4.6, .06, .5, "zinc", (-.9, 2.86, 0), bevel=0); [i.cyl(.28, .14, "zinc", (x, 2.92, 0), seg=12, bevel=.01) for x in (.6, -1.6)]; i.rod((-3.5, 2.9, .5), (-3.6, .8, .5), .02, "zinc", 5, 0); i.rod((-3.5, 2.9, .2), (-3.6, .8, .2), .02, "zinc", 5, 0); [i.box(.03, .03, .3, "zinc", (-3.56, 1.0 + k * .32, .35), bevel=0) for k in range(6)]
    [i.sticker("avgas", 2.4, .62, 240, lambda p: (p.fill((.10, .27, .55)), p.text("航空汽油 100LL", p.w / 2, p.h * .36, 28, W), p.text("AVGAS  嚴禁煙火 NO SMOKING", p.w / 2, p.h * .78, 13, (1, .9, .3))), (-.9, 1.90, s * 1.135), (0, 0 if s > 0 else 180, 0), .4) for s in (-1, 1)]; i.box(1.3, .85, .30, "tankwhite", (-2.6, 1.0, 1.0), bevel=.02, segs=1); i.arc(.26, 0, 1080, .035, "boot", (-2.6, 1.02, 1.17), n=34, seg=5); [i.box(1.1, .36, .25, "gunmetal", (.4, .58, s * .95), bevel=.02, segs=1) for s in (-1, 1)]
    for x in (2.9, -1.7, -2.8): [(i.cyl(.47, .30, "tyre", (x, .47, s * .98), (90, 0, 0), 18, .03), i.cyl(.24, .32, "tankwhite", (x, .47, s * .98), (90, 0, 0), 12, 0)) for s in (-1, 1)]


@module("airstairs")   # passenger stairs on a chassis, their head at 3.4 m; they climb towards +x
def airstairs(i):
    i.box(6.2, .25, 1.7, "yellow", (0, .72, 0), bevel=.03, segs=1); i.box(1.3, 1.1, 1.8, "yellow", (-2.6, 1.3, 0), bevel=.06, segs=1); i.box(.9, .45, 1.6, "canopy", (-2.7, 1.72, 0), bevel=.02, segs=1); n = 15
    for k in range(n): i.box(.32, .04, 1.4, "alu", (-1.7 + k * .28, 1.0 + k * .165, 0), bevel=0)
    for s in (-1, 1): i.rod((-1.9, .95, s * .74), (2.4, 3.42, s * .74), .07, "jetwhite", 6, 0); i.rod((-1.9, 1.95, s * .78), (2.3, 4.40, s * .78), .035, "stainless", 6, 0); [i.rod((-1.8 + k * .82, 1.0 + k * .483, s * .77), (-1.8 + k * .82, 1.98 + k * .483, s * .77), .025, "stainless", 5, 0) for k in range(6)]; i.box(1.5, 1.0, .03, "jetwhite", (3.05, 3.95, s * .78), bevel=0); i.sticker("stairs_fa", 1.5, .8, 120, lambda p: (p.fill((.86, .865, .87)), p.text("福爾摩沙航空", p.w / 2, p.h / 2, 17, (.04, .16, .42))), (3.05, 3.95, s * .797), (0, 0 if s > 0 else 180, 0), .5)
    i.box(1.6, .08, 1.6, "alu", (3.05, 3.42, 0), bevel=0); [i.rod((x, .8, s * .7), (x + .5, y1, s * .7), .06, "jetwhite", 6, 0) for x, y1 in ((.4, 2.2), (1.9, 3.3)) for s in (-1, 1)]; [(i.cyl(.34, .22, "tyre", (x, .34, s * .82), (90, 0, 0), 16, .02), i.cyl(.17, .24, "zinc", (x, .34, s * .82), (90, 0, 0), 10, 0)) for x in (-2.2, 2.0) for s in (-1, 1)]


@module("bag_carts")   # a tug and two luggage carts, cases still on them, 9 m
def bag_carts(i):
    g = np.random.default_rng(6); i.box(2.2, .55, 1.3, "yellow", (3.5, .60, 0), bevel=.08, segs=2); i.box(.8, .5, 1.2, "yellow", (4.1, 1.0, 0), bevel=.06, segs=2); i.box(.5, .12, .9, "black", (3.1, .98, 0), bevel=.03, segs=1); i.box(.12, .5, .9, "black", (2.75, 1.25, 0), bevel=.03, segs=1); i.arc(.17, 0, 360, .016, "black", (3.62, 1.36, 0), (60, 90, 0), 15, 5); [i.cyl(.28, .2, "tyre", (x, .28, s * .66), (90, 0, 0), 14, .02) for x in (2.8, 4.2) for s in (-1, 1)]
    for c in (0, 1):
        x = 1.0 - c * 3.3; i.box(2.6, .08, 1.5, "zinc", (x, .52, 0), bevel=0); i.rod((x + 1.3, .45, 0), (x + 1.85, .45, 0), .03, "black", 5, 0); [i.cyl(.20, .12, "tyre", (x + d, .20, s * .62), (90, 0, 0), 12, .01) for d in (-.9, .9) for s in (-1, 1)]; [i.rod((x + d, .55, s * .72), (x + d, 1.9, s * .72), .025, "zinc", 5, 0) for d in (-1.26, 1.26) for s in (-1, 1)]; i.box(2.7, .04, 1.6, "tarp", (x, 1.92, 0), bevel=0)
        for k in range(9 - c * 4): w = g.uniform(.45, .78); i.box(w, g.uniform(.34, .52), .30, ("boot", "teal", "vermil", "jetblue", "olive", "cloth_grey")[int(g.integers(0, 6))], (x - .85 + (k % 3) * .85 + g.uniform(-.05, .05), .76 + (k // 6) * .46, -.40 + (k // 3 % 2) * .62), (0, g.uniform(-14, 14), g.uniform(-3, 3)), .05, 2)


@module("checkin")   # one check-in desk, 2.6 m: counter, screen, scale and belt beside it, a notice; the passenger stands at +z
def checkin(i):
    i.box(1.5, 1.05, .62, "deskgrey", (-.52, .53, 0), bevel=.012, segs=1); i.box(1.6, .045, .76, "wood_pale", (-.52, 1.075, .03), bevel=.008, segs=1); i.box(1.5, .18, .02, "jetblue", (-.52, .86, .322), bevel=0); i.box(.95, .30, 1.5, "stainless", (.78, .16, -.30), bevel=.01, segs=1); i.box(.80, .02, 1.5, "boot", (.78, .315, -.30), bevel=0); i.box(.06, .55, .40, "deskgrey", (.28, 1.20, -.05), bevel=.01, segs=1); i.box(.24, .12, .03, "screen_on", (.78, .42, .47), (-30, 0, 0), 0)
    i.box(.46, .32, .04, "black", (-.75, 1.33, -.05), (-8, 180, 0), .008, 1); i.box(.42, .28, .004, "screen_on", (-.75, 1.33, -.075), (-8, 180, 0), 0); i.rod((-.75, 1.10, -.05), (-.75, 1.20, -.05), .02, "black", 6, 0); i.box(.42, .02, .15, "black", (-.72, 1.11, -.24), bevel=0); i.box(.22, .14, .20, "deskgrey", (-.15, 1.17, -.05), bevel=.01, segs=1); i.sticker("weigh", .40, .28, 100, lambda p: (p.fill((.95, .94, .88)), p.text("託運行李 20kg", 50, 22, 13, K), p.text("MAX 20 kg", 50, 48, 13, (.7, .1, .08))), (-.95, .60, .315), (0, 0, 0), .7)


@module("fids")   # the departures board, 12 x 2.4: amber on black, everything cancelled
def fids(i):
    i.box(12.0, 2.4, .22, "black", (0, 0, 0), bevel=.02, segs=1)
    def draw(p):
        p.fill((.02, .02, .025)); p.rect(0, 0, p.w, 17, (.05, .16, .34)); p.text("出發 DEPARTURES", 78, 9, 12, W); p.text("備註 REMARKS", p.w - 70, 9, 10, W)
        for k, (t, f, d, e) in enumerate((("08:10", "FA 8751", "金門", "KINMEN"), ("08:45", "FA 8931", "台東", "TAITUNG"), ("09:20", "FA 8812", "澎湖", "PENGHU"), ("10:05", "FA 220", "東京", "TOKYO"), ("11:30", "FA 260", "首爾", "SEOUL"), ("13:15", "FA 807", "上海", "SHANGHAI"))): y = 26 + k * 13.2; c = (1, .62, .12); p.text(t, 26, y, 10, c); p.text(f, 82, y, 10, c); p.text(d, 146, y, 10, c); p.text(e, 208, y, 9, c); p.text("取消 CANCELLED", p.w - 70, y, 10, (1, .20, .12))
    i.sticker("fids", 11.7, 2.16, 520, draw, (0, 0, .115), (0, 0, 0), .3)


@module("trolleys")   # luggage trolleys pushed together, one loose
def trolleys(i):
    for x, z, a in [(k * .30, 0, 0) for k in range(5)] + [(2.2, .5, 35)]: i.at(x, 0, z, 0, a, 0); i.box(.80, .03, .50, "stainless", (.05, .22, 0), bevel=0); i.tube([(-.40, .22, -.26), (-.48, .98, -.24), (-.48, .98, .24), (-.40, .22, .26)], .016, "stainless", 5); i.rod((-.49, 1.0, -.22), (-.49, 1.0, .22), .024, "red", 6, 0); i.box(.02, .26, .42, "jetblue", (-.44, .72, 0), (0, 0, 6), 0); [i.cyl(.06, .03, "tyre", (dx, .06, dz), (90, 0, 0), 9, 0) for dx, dz in ((.40, 0), (-.34, -.22), (-.34, .22))]
    i.at()


@module("tower_cab")   # a control tower's cab, 10 m across, on its shaft's head at y 0: leaning glass, a gallery, aerials, a radar
def tower_cab(i):
    n = 8; P = lambda r, y, k: (math.cos((k + .5) * math.pi / 4) * r, y, math.sin((k + .5) * math.pi / 4) * r); i.lathe([(3.2, -1.6), (5.6, 0), (5.9, .1), (5.9, .5), (0, .5)], "washstone", seg=8, smooth=10); i.lathe([(4.5, .5), (4.5, 1.5), (0, 1.5)], "jetwhite", seg=8, smooth=10); i.lathe([(5.5, 4.3), (5.9, 4.45), (5.9, 4.9), (4.4, 5.2), (0, 5.3)], "washstone", seg=8, smooth=10); i.lathe([(4.2, 1.5), (4.2, 1.52), (0, 1.52)], "inside", seg=8)
    for k in range(n): a, b = np.array(P(4.45, 1.5, k)), np.array(P(4.45, 1.5, k + 1)); c, d = np.array(P(5.25, 4.35, k + 1)), np.array(P(5.25, 4.35, k)); sheet(i, [tuple(a), tuple(b), tuple(c), tuple(d)], "canopy", tuple((a + b) * (1, 0, 1))); bar(i, tuple(a), tuple(d), .14, "jetwhite"); m, q = (a + b) / 2, (c + d) / 2; bar(i, tuple(m), tuple(q), .08, "jetwhite"); e, f = np.array(P(5.75, .5, k)), np.array(P(5.75, .5, k + 1)); [i.rod(tuple(e + (0, h, 0)), tuple(f + (0, h, 0)), .03, "zinc", 5, 0) for h in (.55, 1.05)]; i.rod(tuple(e), tuple(e + (0, 1.05, 0)), .035, "zinc", 5, 0); i.box(1.2, .5, .7, "deskgrey", tuple((a + b) / 2 * (.80, 1, .80) + (0, .1, 0)), (0, -math.degrees((k + 1) * math.pi / 4) + 90, 0), 0)
    i.rod((0, 5.2, 0), (0, 11.0, 0), .10, "white", 8, 0, .05); [i.rod((x, 5.1, z), (x, 5.1 + h, z), .03, "white", 5, 0) for x, z, h in ((2.4, 1.2, 3.4), (-2.2, 1.8, 2.6), (1.0, -2.8, 3.0), (-1.8, -2.2, 4.0))]; i.box(.16, .34, 3.6, "red", (0, 8.4, 0), (0, 35, 0), .04, 1); i.blob(1.6, 1.5, 1.6, "white", (-2.8, 5.7, -.3), nu=14, nv=8); i.blob(.30, .36, .30, "glow_red", (0, 11.1, 0), nu=8, nv=6)


@module("fuel_tank")   # a horizontal tank on saddles, 24 m by 3.6, a ladder, a walk along its top
def fuel_tank(i):
    ring_loft(i, [(-12.5, 2.2, .1, .1), (-12.35, 2.2, 1.0, 1.0), (-12.0, 2.2, 1.6, 1.6), (-11.5, 2.2, 1.8, 1.8), (11.5, 2.2, 1.8, 1.8), (12.0, 2.2, 1.6, 1.6), (12.35, 2.2, 1.0, 1.0), (12.5, 2.2, .1, .1)], "tankwhite", 24, 50); [ring_loft(i, [(x - .06, 2.2, 1.825, 1.825), (x + .06, 2.2, 1.825, 1.825)], "deskgrey", 24, 40) for x in (-9, -4.5, 0, 4.5, 9)]; [i.box(.7, 1.1, 2.9, "conc", (x, .55, 0), bevel=.03, segs=1) for x in (-9, 9)]
    i.box(18, .06, .7, "zinc", (0, 4.06, 0), bevel=0); [(i.rod((-9, 4.95, s * .36), (9, 4.95, s * .36), .02, "yellow", 5, 0), [i.rod((x, 4.06, s * .36), (x, 4.95, s * .36), .02, "yellow", 5, 0) for x in np.linspace(-9, 9, 9)]) for s in (-1, 1)]; [i.rod((-9.2, 0, z), (-9.2, 4.9, z * 1.0), .025, "zinc", 5, 0) for z in (2.0, 2.4)]; [i.box(.03, .03, .4, "zinc", (-9.2, .4 + k * .36, 2.2), bevel=0) for k in range(12)]; [i.cyl(.35, .30, "zinc", (x, 4.12, 0), seg=14, bevel=.02) for x in (-6, 2)]; i.tube([(11.0, .5, .6), (12.9, .5, .6), (12.9, .5, 2.6)], .09, "avgas", 8); i.cyl(.20, .06, "red", (12.9, .9, 1.4), seg=12, bevel=.01); i.rod((12.9, .5, 1.4), (12.9, .9, 1.4), .03, "zinc", 6, 0)
    [i.sticker("avgas_tank", 6.0, 1.3, 300, lambda p: (p.fill((.10, .27, .55)), p.text("航空汽油 AVGAS 100LL", p.w / 2, p.h * .42, 27, W), p.text("嚴禁煙火  FLAMMABLE", p.w / 2, p.h * .80, 14, (1, .9, .3))), (0, 2.2, s * 1.835), (0, 0 if s > 0 else 180, 0), .5) for s in (-1, 1)]


@module("windsock")   # a windsock on its mast, 6.5 m, hanging half full
def windsock(i):
    import bmesh
    i.rod((0, 0, 0), (0, 6.3, 0), .06, "white", 8, 0, .04); i.arc(.36, 0, 360, .02, "white", (.38, 6.2, 0), (0, 90, 0), 13, 4); R = []
    for k in range(6): t = k / 5; R.append([(.38 + 2.1 * t, 6.2 - .9 * t ** 1.5 + (.36 - .16 * t) * math.sin(a), (.36 - .16 * t) * math.cos(a)) for a in np.linspace(0, 2 * math.pi, 12, endpoint=False)])
    for k, (A, B) in enumerate(zip(R, R[1:])):
        b2 = bmesh.new(); a_ = [b2.verts.new(v) for v in A]; b_ = [b2.verts.new(v) for v in B]; [b2.faces.new((a_[j], a_[(j + 1) % 12], b_[(j + 1) % 12], b_[j])) for j in range(12)]; face2(i, b2, "float_o" if k % 2 == 0 else "white")


@module("palace_hotel")   # the red-pillared palace of a hotel on its hill, 84 m long, 58 high, as it is seen from kilometres off
def palace_hotel(i):
    R, G_, Wh = "palace_r", "palace_g", "palace_w"; i.box(92, 8, 40, Wh, (0, 4, 0), bevel=0); i.box(84, 34, 26, Wh, (0, 25, 0), bevel=0)
    for f in range(9): [i.box(82, 1.5, .3, "canopy", (0, 10.6 + f * 3.5, s * 13.1), bevel=0) for s in (-1, 1)]; i.box(86, .7, 28.6, R, (0, 12.6 + f * 3.5, 0), bevel=0)
    for x in np.linspace(-42, 42, 13): [i.cyl(.85, 33, R, (x, 25.2, s * 14.4), seg=8, bevel=0) for s in (-1, 1)]
    def roof(w, d, y, h, eave):
        for s in (-1, 1): sheet(i, [(-w / 2 - eave, y, s * (d / 2 + eave)), (w / 2 + eave, y, s * (d / 2 + eave)), (w / 2 - d * .30, y + h, 0), (-w / 2 + d * .30, y + h, 0)], G_, (0, 1, s)); sheet(i, [(s * (w / 2 + eave), y, -d / 2 - eave), (s * (w / 2 + eave), y, d / 2 + eave), (s * (w / 2 - d * .30), y + h, .1), (s * (w / 2 - d * .30), y + h, -.1)], G_, (s, 1, 0))
        i.box(w - d * .6 + 2, 1.2, 1.0, G_, (0, y + h + .3, 0), bevel=0); [i.blob(2.2, 3.2, 1.4, G_, (s * (w / 2 - d * .30 + .6), y + h + 1.4, 0), nu=8, nv=6) for s in (-1, 1)]; i.box(w + eave * 1.6, .9, d + eave * 1.6, R, (0, y - .3, 0), bevel=0)
    roof(84, 26, 42, 4.0, 5.0); i.box(70, 5, 20, R, (0, 46.6, 0), bevel=0); roof(66, 20, 48.6, 9.6, 4.6); i.box(20, 9, 8, R, (0, 6, 21), bevel=0); roof(20, 8, 11, 3.0, 2.0)
