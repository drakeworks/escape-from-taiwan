"""What was left of plain boxes in the other regions' rooms and yards (WP-204): the radio studio's desk, records and rack, a camp's tent and stove, a
playground, a pump, a straddle carrier, a road tunnel's telephone, barrels, a barricade of school tables. As modules.py: metres, the front to +z, the
foot at y 0, the middle of the footprint at x 0, z 0."""
import math
import numpy as np
from modules import module, FAR, bar, M, K, W
import modules_mall
INK = (.12, .12, .14)
M.update({"foamk": ((.030, .030, .034), .95, 0, None), "barrel": ((.012, .085, .30), .42, 0, None), "straddle": ((.60, .60, .57), .5, .1, None), "hazard": ((.62, .40, .012), .5, 0, None), "tentb": ((.03, .13, .30), .8, 0, None), "tentd": ((.05, .06, .08), .85, 0, None), "ticking": ((.44, .43, .40), .95, 0, None), "skin_god": ((.58, .36, .22), .55, 0, None)})
M.setdefault("gold", ((.55, .33, .055), .30, .55, None))


@module("studio_desk")   # the radio studio's desk: 4.0 x .9 deep x 1.5 (who sits at it at +z): the mixer with its faders and meters, two turntables, a microphone on its arm, loudspeakers, headphones, the script, a lamp that says ON AIR
def studio_desk(i):
    i.box(4.0, .05, .90, "walnut", (0, .775, 0), bevel=.006, segs=1); [i.box(.06, .75, .80, "walnut", (x, .375, 0), bevel=.004, segs=1) for x in (-1.95, -.70, .70, 1.95)]; i.box(3.9, .40, .03, "walnut", (0, .55, -.38), bevel=0); g = np.random.default_rng(3)
    i.slab([(-.32, .80), (.30, .80), (.30, .84), (-.30, .98), (-.32, .98)], 1.70, "gunmetal", "x", (0, 0, 0), bevel=.006, segs=1); A = (13, 0, 0); H = lambda z: .84 + (.30 - z) * .2333
    for c in range(16):
        x = -.78 + c * .078
        if FAR(i) and c % 4: continue
        i.box(.006, .003, .20, "black", (x, H(.16) + .004, .16), A, 0); i.box(.024, .016, .040, ("white", "red", "white", "yellow")[c % 4], (x, H(.08 + .16 * g.random()) + .011, .08 + .16 * g.random()), A, .003, 1); [i.cyl(.011, .018, ("grey", "blue", "red", "grey")[r], (x, H(-.02 - r * .055) + .010, -.02 - r * .055), A, 8, 0) for r in range(4)]; i.box(.016, .006, .012, "ledr" if g.random() < .4 else "ledg", (x, H(.275) + .004, .275), A, 0)
    for s in (-1, 1): i.box(.17, .10, .02, "black", (.58 + s * .10, 1.02, -.27), (-20, 0, 0), .004, 1); i.sticker("vu", .15, .085, 60, lambda p: (p.fill((.95, .90, .72)), p.line([(30 + 26 * math.cos(math.radians(a)), 36 - 26 * math.sin(math.radians(a))) for a in range(30, 151, 10)], INK, 2), p.line([(30, 36), (17, 14)], INK, 2), p.text("VU", 30, 26, 9, INK)), (.58 + s * .10, 1.022, -.2585), (-20, 0, 0), .3)
    for x in (-1.32, 1.32):
        i.box(.46, .10, .38, "gunmetal", (x, .85, .04), bevel=.012, segs=2); i.cyl(.155, .022, "steel_i", (x - .05, .912, .04), seg=30 if not FAR(i) else 12); i.cyl(.150, .008, "black", (x - .05, .927, .04), seg=30 if not FAR(i) else 12, bevel=0); i.round("rec_%d" % (x > 0), .050, 40, (lambda c: lambda p: (p.fill(c), p.disc(20, 20, 3, INK), p.text("DJ", 20, 10, 8, W)))((.78, .20, .14) if x > 0 else (.12, .36, .62)), (x - .05, .9335, .04)); [i.arc(q, 0, 360, .0015, "gunmetal", (x - .05, .932, .04), (90, 0, 0), 24, 3) for q in (.075, .10, .125)] if not FAR(i) else None
        i.cyl(.022, .05, "steel_i", (x + .17, .925, -.09), seg=10); i.tube([(x + .17, .955, -.09), (x + .17, .955, .06), (x + .09, .945, .13)], .006, "steel_i", 6); i.box(.02, .014, .035, "black", (x + .085, .942, .135), (0, 28, 0), 0); i.box(.02, .012, .10, "white", (x + .18, .905, .15), bevel=0)
    # the microphone
    i.cyl(.030, .05, "black", (-.95, .825, -.30), seg=10); i.tube([(-.95, .84, -.30), (-.88, 1.28, -.26), (-.46, 1.40, .10)], .010, "steel_i", 6); i.tube([(-.93, .86, -.28), (-.86, 1.27, -.24)], .005, "black", 4); i.tube([(-.46, 1.40, .10), (-.42, 1.33, .15)], .012, "black", 6); i.lathe([(0, 0), (.030, .005), (.034, .06), (.034, .13), (.026, .155), (0, .16)], "gunmetal", (-.42, 1.20, .17), (0, 0, 0), 14); i.blob(.085, .075, .085, "black", (-.42, 1.19, .17), nu=12, nv=8); i.arc(.060, 0, 360, .004, "steel_i", (-.42, 1.27, .17), (90, 0, 0), 16, 4) if not FAR(i) else None
    for x in (-1.80, 1.80): i.box(.24, .40, .26, "black", (x, 1.0, -.22), (0, -12 * np.sign(x), 0), .008, 1); [i.lathe([(0, .012), (q * .3, .016), (q * .8, -.008), (q, .004), (q * 1.08, 0)], "gunmetal", (x - .028 * np.sign(x), 1.0 + y, -.087), (90, -12 * np.sign(x), 0), 16) for q, y in ((.080, -.07), (.032, .11))]
    i.arc(.085, 0, 180, .008, "black", (.98, .815, .24), (-70, 20, 0), 10, 5); [i.cyl(.040, .03, "black", (.98 + s * .08, .82, .25 - s * .03), (0, 20, 78 * s), 12, .004) for s in (-1, 1)]; [i.box(.21, .002, .297, "paper", (-.12 + .01 * k, 1.0 - .11 + k * .002, .52 - .22), (13, k * 5 - 4, 0), 0) for k in range(2)]; i.box(.21, .003, .297, "paper", (1.62, .803, .20), (0, 12, 0), 0); i.lathe([(0, 0), (.038, 0), (.042, .09), (.036, .09), (.032, .01), (0, .01)], "bag_r", (.86, .80, .32), seg=12)
    i.box(.44, .13, .06, "black", (0, 1.46, -.40), bevel=.006, segs=1); i.sticker("onair", .40, .10, 130, lambda p: (p.fill((.82, .08, .06)), p.text("播音中 ON AIR", 65, 16, 19, W)), (0, 1.46, -.3685), rough=.3); [i.rod((s * .18, 1.40, -.40), (s * .18, .80, -.40), .008, "black", 5, 0) for s in (-1, 1)]


@module("studio_records")   # a wall of records, the wall behind at z 0: 2.4 x 2.2 x .36: sleeves' spines, some turned to show their faces, a shelf of tapes
def studio_records(i):
    i.box(2.4, 2.2, .02, "oak", (0, 1.1, .01), bevel=0); [i.box(.03, 2.2, .35, "oak", (x, 1.1, .175), bevel=0) for x in (-1.185, -.40, .40, 1.185)]; [i.box(2.36, .03, .35, "oak", (0, y, .175), bevel=0) for y in (.06, .45, .84, 1.23, 1.62, 2.185)]; g = np.random.default_rng(13); C = ("black", "white", "red", "blue", "teal", "cream", "orange", "olive", "yellow", "purple", "vanity", "knit_c")
    S = ((("望春", "黃昏的故鄉"), (.86, .56, .30)), (("夜雨", "台北夜曲"), (.12, .20, .36)), (("山歌", "鄒族合唱"), (.24, .40, .24)), (("爵士 101", "Live 1987"), (.72, .16, .14)), (("海風", "港邊之戀"), (.30, .56, .66)), (("戲曲", "歌仔戲精選"), (.62, .10, .20)))
    for r, y in enumerate((.075, .465, .855, 1.245)):
        for c in range(3):
            x0 = -1.16 + c * .785
            if (r * 3 + c) % 4 == 1 and not FAR(i):
                [i.box(.31, .315, .012, C[(r + c + k) % 12], (x0 + .20 + k * .045, y + .158, .30 - k * .03), (-6, 0, 0), 0) for k in range(3)]; (t, u), col = S[(r * 2 + c) % 6]; i.sticker("lp_%d" % ((r * 2 + c) % 6), .30, .30, 96, (lambda t, u, col: lambda p: (p.fill(col), p.disc(48, 52, 26, tuple(min(v * 1.5 + .1, 1) for v in col)), p.text(t, 48, 20, 22, W), p.text(u, 48, 84, 12, W, False)))(t, u, col), (x0 + .20, y + .158, .308), (-6, 0, 0), .5); x = x0 + .50
            else: x = x0 + .02
            while x < x0 + .73:
                t = g.uniform(.005, .012) if not FAR(i) else .05
                if g.random() > .05: i.box(t, .312, .31, C[g.integers(12)], (x + t / 2, y + .157, .18), (0, 0, 0 if g.random() < .93 else 6), 0)
                x += t + .0015
    [i.box(.11, .07, .20, ("black", "grey", "white")[k % 3], (-1.08 + (k % 18) * .125, 1.675 + (k // 18) * .072, .20), (0, g.uniform(-3, 3), 0), 0) for k in range(36 if not FAR(i) else 9)]


@module("studio_rack")   # the transmitter's rack: .6 x 1.8 x .6: panels with meters, valves behind a grille, handles, lamps (the lit ones are the builder's)
def studio_rack(i):
    i.box(.60, 1.8, .58, "gunmetal", (0, .90, 0), bevel=.006, segs=1); y = .12
    for h, kind in ((.30, 0), (.18, 1), (.26, 2), (.14, 1), (.30, 3), (.18, 1), (.22, 2)):
        i.box(.54, h - .01, .015, ("black", "grey_dark", "steel_i", "grey_dark")[kind], (0, y + h / 2, .294), bevel=.002, segs=1); [i.box(.012, h * .5, .03, "steel_i", (s * .25, y + h / 2, .315), bevel=0) for s in (-1, 1)]
        if kind == 0: [i.box(.40, .006, .004, "inside", (0, y + .05 + k * .028, .303), bevel=0) for k in range(8)]
        elif kind == 1: [i.cyl(.018, .02, "black", (-.17 + k * .085, y + h / 2, .31), (90, 0, 0), 12, .002) for k in range(5)]
        elif kind == 2: [(i.box(.12, .10, .006, "black", (x, y + h / 2, .304), bevel=0), i.sticker("vu", .105, .075, 60, None, (x, y + h / 2, .3078), rough=.3)) for x in (-.10, .06)]; i.box(.03, .03, .02, "red", (.18, y + h / 2, .306), bevel=0)
        else: i.box(.44, h - .06, .004, "inside", (0, y + h / 2, .303), bevel=0); [i.lathe([(0, 0), (.022, 0), (.026, .07), (.012, .10), (0, .10)], "lampglass", (-.15 + k * .10, y + .05, .29), seg=9) for k in range(4)]; [i.box(.44, .003, .003, "steel_i", (0, y + .05 + k * .03, .318), bevel=0) for k in range(7)]
        y += h
    [i.tube([(-.2 + k * .1, 1.80, -.2), (-.22 + k * .12, 1.98, -.26), (-.3 + k * .1, 2.05, -.29)], .012, "black", 5) for k in range(3)]


@module("studio_foam")   # a square metre of sound-proof foam on a wall (behind at z 0): ribs up and down in turn
def studio_foam(i):
    i.box(1.0, 1.0, .010, "foamk", (0, 0, .005), bevel=0)
    for a in range(4):
        for b in range(4):
            x, y = -.375 + a * .25, -.375 + b * .25; n = 4 if not FAR(i) else 1
            for k in range(n):
                q = (-.125 + .25 * (k + .5) / n); w = .25 / n
                if (a + b) % 2: i.slab([(-w / 2, 0), (w / 2, 0), (0, .05)], .25, "foamk", "z", (x + q, y, 0), (90, 0, 0), 0)
                else: i.slab([(-w / 2, 0), (w / 2, 0), (0, .05)], .25, "foamk", "z", (x, y + q, 0), (90, 0, 90), 0)


@module("tent_dome")   # a camping tent for two: 2.2 x 1.3 x 1.8, its door at +z half unzipped
def tent_dome(i):
    n, m = (14, 6) if not FAR(i) else (8, 3); P = lambda u, v: (1.10 * math.cos(u) * math.cos(v) ** .75, 1.28 * math.sin(v) ** .9, .90 * math.sin(u) * math.cos(v) ** .75)
    for a in range(n):
        for b in range(m):
            u0, u1, v0, v1 = 2 * math.pi * a / n, 2 * math.pi * (a + 1) / n, math.pi / 2 * b / m, math.pi / 2 * (b + 1) / m; q = [np.array(P(*t)) for t in ((u0, v0), (u1, v0), (u1, v1), (u0, v1))]; mid = (u0 + u1) / 2
            mat = "tentd" if abs(mid - math.pi / 2) < .36 and b < m * .55 else ("tentb" if b < m * .72 else "hazard"); col = tuple(M[mat][0]); N = [w / max(np.linalg.norm(w), 1e-6) for w in (t * np.array((.83, .61, 1.23)) + np.array((0, .02, 0)) for t in q)]; i.parts.append(([q[0], q[1], q[2], q[0], q[2], q[3]], [N[0], N[1], N[2], N[0], N[2], N[3]], [col] * 6, [(.8, 0)] * 6, [(.004, .004)] * 6))
    for t in (.785, 2.356): i.tube([tuple(np.array(P(t, v)) * 1.012) for v in np.linspace(0, math.pi / 2, 7)] + [tuple(np.array(P(t + math.pi, v)) * 1.012) for v in np.linspace(math.pi / 2, 0, 7)[1:]], .008, "grey_dark", 5)
    [i.rod((x, .0, z), (x * 1.25, .02, z * 1.25), .004, "rope", 4, 0) for x, z in ((.8, .7), (-.8, .7), (.8, -.7), (-.8, -.7))]; i.slab([(-.32, 0), (-.05, 0), (-.14, .50)], .02, "tentb", "z", (-.12, .01, 1.0), (-14, -24, 0), .004, 1)


@module("camp_stove")   # a gas ring on a crate with a pot on it, its bottle beside: .9 x .95 x .5
def camp_stove(i): i.box(.50, .42, .42, "ply", (-.12, .21, 0), bevel=.004, segs=1); [i.box(.51, .07, .012, "ply_y", (-.12, .09 + k * .13, .212), bevel=0) for k in range(3)]; i.box(.34, .07, .30, "steel_i", (-.12, .455, 0), bevel=.008, segs=1); i.lathe([(.05, 0), (.075, .02), (.06, .03)], "iron_i", (-.12, .49, 0), seg=14); i.lathe([(0, 0), (.13, 0), (.14, .02), (.14, .17), (.146, .175), (.134, .175), (.130, .02), (0, .015)], "steel_i", (-.12, .52, 0), seg=20); i.lathe([(0, .02), (.13, .02)], "broth", (-.12, .64, 0), seg=16); i.tube([(-.05, .62, .02), (.06, .80, .05)], .006, "wood_pale", 5); i.lathe([(0, 0), (.12, 0), (.13, .03), (.13, .30), (.10, .37), (.03, .39), (.03, .43), (0, .43)], "gasblue", (.32, 0, .02), seg=16); i.tube([(.32, .42, .02), (.22, .50, .04), (.05, .46, .04)], .009, "pvc_orange", 5)


@module("play_slide")   # a playground's slide: 3.4 along z (down towards +z) x 1.9 x .9: a ladder, a platform with rails, a yellow chute
def play_slide(i):
    i.box(.70, .06, .70, "hazard", (0, 1.25, -1.0), bevel=.01, segs=1); [i.rod((sx * .33, 0, z), (sx * .33, 1.92, z), .024, "greenpoly", 8, 0) for sx in (-1, 1) for z in (-1.32, -.68)]; [i.tube([(sx * .33, 1.92, -1.32), (sx * .33, 1.98, -1.0), (sx * .33, 1.92, -.68)], .024, "greenpoly", 7) for sx in (-1, 1)]; [i.rod((sx * .33, 1.6, -1.32), (sx * .33, 1.6, -.68), .015, "greenpoly", 6, 0) for sx in (-1, 1)]; [i.rod((-.33, .26 + k * .25, -1.45 + k * .035), (.33, .26 + k * .25, -1.45 + k * .035), .018, "steel_i", 7, 0) for k in range(4)]; [i.rod((sx * .33, 0, -1.50), (sx * .33, 1.25, -1.33), .020, "greenpoly", 7, 0) for sx in (-1, 1)]
    P = [(-.66, 1.27), (-.30, 1.08), (.70, .42), (1.25, .20), (1.72, .17)]
    for (z0, y0), (z1, y1) in zip(P, P[1:]): L = math.hypot(z1 - z0, y1 - y0); a = math.degrees(math.atan2(y0 - y1, z1 - z0)); c = (0, (y0 + y1) / 2, (z0 + z1) / 2); i.box(.52, .02, L * 1.02, "hazard", c, (a, 0, 0), 0); [i.box(.04, .16, L * 1.02, "hazard", (s * .27, c[1] + .07, c[2]), (a, 0, 0), .008, 1) for s in (-1, 1)]
    [i.rod((s * .2, 0, 1.2), (s * .2, .22, 1.2), .02, "greenpoly", 7, 0) for s in (-1, 1)]


@module("play_machines")   # two of a park's exercise machines: a walker in the air and a waist turner: 3.0 x 1.5 x .8
def play_machines(i):
    for x in (-1.35, -.35): i.rod((x, 0, 0), (x, 1.10, 0), .045, "greenpoly", 10, 0)
    i.rod((-1.35, 1.08, 0), (-.35, 1.08, 0), .035, "hazard", 9, 0); [(i.rod((-.85 + s * .22, 1.06, 0), (-.85 + s * .22, .22, s * .28), .022, "hazard", 7, 0), i.box(.16, .025, .34, "black", (-.85 + s * .22, .21, s * .28), bevel=.008, segs=1)) for s in (-1, 1)]; i.tube([(-1.2, 1.08, 0), (-1.2, 1.36, .12), (-.5, 1.36, .12), (-.5, 1.08, 0)], .020, "greenpoly", 7)
    i.rod((1.0, 0, 0), (1.0, 1.35, 0), .05, "greenpoly", 10, 0); i.cyl(.05, .04, "hazard", (1.0, 1.37, 0), seg=10); [(i.lathe([(0, 0), (.15, 0), (.15, .03), (0, .03)], "black", (1.0 + s * .42, .20, 0), seg=16), i.rod((1.0, .16, 0), (1.0 + s * .42, .18, 0), .025, "greenpoly", 7, 0), i.tube([(1.0, 1.0, 0), (1.0 + s * .22, 1.02, 0), (1.0 + s * .24, 1.02, .12), (1.0 + s * .44, 1.02, .12)], .016, "hazard", 6)) for s in (-1, 1)]; i.sticker("fit", .22, .30, 80, lambda p: (p.fill((.10, .44, .30)), p.text("漫步機", 40, 24, 21, W), p.text("請扶好把手", 40, 60, 12, W, False), p.text("每次 10 分鐘", 40, 82, 11, W, False)), (-.35, .86, .048), rough=.5)


@module("pump_motor")   # a drainage pump and its motor on a plinth: 1.2 x 1.7 x 2.0: the volute, flanged pipes, a wheel valve
def pump_motor(i):
    i.box(1.2, .18, 2.0, "conc", (0, .09, 0), bevel=.01, segs=1); i.rod((0, .62, -.88), (0, .62, -.02), .30, "gasblue", 22, .01); [i.box(.03, .05, .80, "gasblue", (.30 * math.cos(a), .62 + .30 * math.sin(a), -.45), (0, 0, math.degrees(a)), 0) for a in np.arange(0, 6.2, .5236)] if not FAR(i) else None; i.rod((0, .62, -.97), (0, .62, -.88), .26, "gunmetal", 20, 0); i.box(.24, .18, .30, "grey", (.10, .98, -.45), bevel=.01, segs=1); [i.box(.50, .16, .10, "gasblue", (0, .26, z), bevel=0) for z in (-.72, -.18)]
    i.rod((0, .62, -.02), (0, .62, .22), .06, "steel_i", 12, 0); i.cyl(.42, .30, "gasblue", (0, .62, .42), (90, 0, 0), 26, .03); i.rod((0, .62, .57), (0, .62, .95), .20, "gasblue", 18, 0); [i.rod((0, .62, z), (0, .62, z + .05), .28, "iron_i", 18, 0) for z in (.62, .93)]; i.rod((.24, .75, .42), (.24, 1.62, .42), .16, "gasblue", 18, 0); [i.cyl(.24, .05, "iron_i", (.24, y, .42), seg=18, bevel=0) for y in (1.12, 1.60)]; i.rod((.24, 1.35, .42), (-.10, 1.35, .42), .03, "steel_i", 8, 0); i.arc(.17, 0, 360, .016, "red", (-.10, 1.35, .42), (0, 90, 0), 18, 6); [i.rod((-.10, 1.35 + .16 * math.sin(a), .42 + .16 * math.cos(a)), (-.10, 1.35 - .16 * math.sin(a), .42 - .16 * math.cos(a)), .010, "red", 5, 0) for a in (0, 1.05, 2.09)]


@module("sos_post")   # a road tunnel's emergency telephone in its cabinet against a wall (behind at z -.2): .8 x 1.9 x .4
def sos_post(i): i.box(.78, 1.85, .36, "orange", (0, .955, 0), bevel=.012, segs=1); i.box(.82, .06, .40, "grey_dark", (0, .03, 0), bevel=0); i.sticker("sos_top", .74, .36, 200, lambda p: (p.fill((.05, .40, .22)), p.text("SOS", 100, 34, 48, W), p.text("緊急電話", 100, 76, 26, W)), (0, 1.66, .1812), rough=.35); i.box(.30, .56, .012, "grey_dark", (-.17, 1.10, .182), bevel=0); i.box(.055, .22, .05, "black", (-.24, 1.12, .205), bevel=.014, segs=2); [i.box(.03, .022, .008, "steel_i", (-.13 + (k % 3) * .04, 1.20 - (k // 3) * .035, .19), bevel=0) for k in range(12)]; i.box(.30, .56, .012, "red_metal", (.19, 1.10, .182), bevel=.003, segs=1); i.sticker("exting", .26, .10, 96, None, (.19, 1.32, .189), rough=.5); i.box(.02, .10, .02, "steel_i", (.07, 1.06, .20), bevel=0)


@module("water_barrel")   # a blue plastic barrel with its lid and ring: .60 across, .92 high
def water_barrel(i): i.lathe([(0, 0), (.255, 0), (.275, .03), (.285, .12), (.300, .16), (.300, .20), (.287, .24), (.296, .46), (.287, .68), (.300, .72), (.300, .76), (.285, .80), (.272, .87), (.262, .885)], "barrel", seg=26 if not FAR(i) else 12); i.lathe([(.278, .865), (.286, .875), (.286, .905), (.278, .915), (0, .915)], "black", seg=24 if not FAR(i) else 12); i.arc(.284, 0, 360, .008, "steel_i", (0, .885, 0), (90, 0, 0), 24, 5) if not FAR(i) else None; i.cyl(.035, .02, "white", (.14, .925, 0), seg=10)


@module("mattress")   # a mattress on the floor with a rumpled blanket and a pillow: 1.9 along x, .9, .3 high
def mattress(i): i.box(1.9, .17, .88, "ticking", (0, .085, 0), bevel=.04, segs=2); i.blob(.50, .13, .36, "quilt_w", (-.66, .21, .02), (0, 8, 0), 3.0, .01, 3, 14, 8); g = np.random.default_rng(23); [i.blob(g.uniform(.34, .58), g.uniform(.06, .11), g.uniform(.40, .80), "tint_cloth", (.05 + k * .19, .20 + g.uniform(0, .03), g.uniform(-.08, .10)), (g.uniform(-6, 6), g.uniform(-24, 24), g.uniform(-5, 5)), 2.6, .02, 30 + k, 12, 7) for k in range(5)]


@module("gym_barricade")   # school tables on their sides and chairs jammed against a door: 3.4 x 2.7 x .9 (the door at +z)
def gym_barricade(i):
    def table(x, y, z, r, w=1.6, d=.7): i.at(x, y, z, *r); i.box(w, .03, d, "wood_pale", (0, 0, 0), bevel=.004, segs=1); [i.rod((sx * (w / 2 - .06), -.02, sz * (d / 2 - .06)), (sx * (w / 2 - .06), -.70, sz * (d / 2 - .06)), .014, "steel_i", 6, 0) for sx in (-1, 1) for sz in (-1, 1)]; i.at()
    table(-.85, .42, .20, (84, 0, 2)); table(.80, .42, .16, (86, 0, -3)); table(-.70, 1.16, .20, (82, 0, -4)); table(.88, 1.15, .22, (85, 0, 5)); table(.05, 1.88, .16, (80, 0, 8))
    for x, y, z, a, b in ((-.9, 1.62, -.10, 20, 160), (1.0, 1.60, -.12, -30, 200), (.1, .02, -.40, 0, 12), (-1.35, .02, -.38, 0, 340), (-.2, 2.35, -.05, 60, 40)): i.at(x, y, z, a, b, 0); modules_mall.chair(i, 0, 0, 0); i.at()
    i.tube([(-1.6, .9, -.12), (-.6, 1.02, -.20), (.5, .95, -.18), (1.6, 1.05, -.10)], .012, "rope", 5)


@module("treat_table")   # a clinic's treatment table: 1.9 along x, .9 high, .75: steel legs, a black pad, a paper sheet, a tray of instruments
def treat_table(i): i.box(1.86, .06, .70, "steel_i", (0, .78, 0), bevel=.004, segs=1); i.box(1.86, .09, .70, "leather_black", (0, .855, 0), bevel=.03, segs=2); i.box(1.20, .004, .52, "paper", (.22, .902, 0), bevel=0); [i.rod((sx * .84, 0, sz * .28), (sx * .84, .76, sz * .28), .020, "steel_i", 8, 0) for sx in (-1, 1) for sz in (-1, 1)]; i.box(1.60, .02, .50, "steel_i", (0, .28, 0), bevel=0); i.box(.34, .03, .24, "steel_i", (-.20, .305, .02), bevel=.006, segs=1); [i.box(.012, .006, .16, "chrome_i", (-.30 + k * .05, .325, .02), (0, k * 5 - 8, 0), 0) for k in range(5)]; i.box(.36, .22, .26, "white", (.45, .40, 0), bevel=.01, segs=1); i.box(.10, .03, .002, "red", (.45, .42, .132), bevel=0); i.box(.03, .10, .002, "red", (.45, .42, .132), bevel=0); i.blob(.36, .10, .28, "quilt_w", (-.70, .93, 0), p=3, nu=10, nv=6)


@module("camp_kitchen")   # a shelter's kitchen table: 3.0 along x, .8 high, .9: a big pot on its ring, a rice cooker, bowls, ladles, sacks of rice under it
def camp_kitchen(i):
    i.box(3.0, .03, .90, "ply", (0, .765, 0), bevel=.004, segs=1); [i.rod((sx * x, 0, sz * .36), (sx * x, .75, sz * .36), .016, "steel_i", 6, 0) for sx in (-1, 1) for x in (.55, 1.40) for sz in (-1, 1)]; i.lathe([(.12, 0), (.16, .03), (.13, .05)], "iron_i", (-.95, .78, 0), seg=16); i.lathe([(0, 0), (.24, 0), (.25, .02), (.25, .32), (.262, .33), (.24, .33), (.235, .03), (0, .03)], "steel_i", (-.95, .83, 0), seg=24); i.lathe([(0, 0), (.235, 0)], "broth", (-.95, 1.10, 0), seg=18); i.tube([(-.88, 1.02, .05), (-.72, 1.42, .16)], .009, "steel_i", 6); i.lathe([(0, 0), (.18, 0), (.20, .05), (.20, .24), (.17, .31), (0, .33)], "shopwhite", (-.20, .78, -.05), seg=20); i.box(.09, .06, .02, "black", (-.20, .87, .145), bevel=.004, segs=1)
    for a in range(3): [i.lathe([(0, 0), (.04, 0), (.075, .05), (.07, .055), (0, .012)], "melamine", (.35 + a * .20, .78 + k * .022, .10), seg=12) for k in range(6 if not FAR(i) else 1)]
    i.lathe([(0, 0), (.05, 0), (.06, .13), (0, .13)], "steel_i", (1.05, .78, .05), seg=12); [i.rod((1.05 + .014 * k, .82, .05), (1.02 + .03 * k, 1.04, .03 + .02 * k), .004, "wood_pale", 4, 0) for k in range(5)]; i.box(.34, .012, .24, "wood_pale", (1.28, .787, -.18), (0, 10, 0), .004, 1); i.box(.26, .035, .002, "blade", (1.26, .80, -.12), (90, 12, 0), 0); [i.blob(.55, .22, .36, ("cloth_white", "ticking", "cloth_white")[k], (-.9 + k * .8, .12, -.05), (0, k * 9 - 8, 0), 3.2, .012, 50 + k, 12, 7) for k in range(3)]


@module("straddle")   # a straddle carrier of a container yard: 5.0 wide, 9.0 long (z), 9.6 high: four legs on wheels, two long beams, the spreader hanging, the cabin at the top, a ladder
def straddle(i):
    for s in (-1, 1):
        i.box(.60, .70, 9.0, "straddle", (s * 2.2, 1.15, 0), bevel=.03, segs=1); i.box(.55, .75, 9.0, "straddle", (s * 2.2, 8.4, 0), bevel=.03, segs=1); [i.box(.46, 6.9, .60, "straddle", (s * 2.2, 4.8, z), bevel=.02, segs=1) for z in (-3.9, 3.9)]; [(i.cyl(.62, .42, "tyre", (s * 2.2, .62, z), (0, 0, 90), 22, .05), i.cyl(.32, .44, "hazard", (s * 2.2, .62, z), (0, 0, 90), 16, .02)) for z in (-3.6, -1.3, 1.3, 3.6)]; [i.box(.62, .30, .02, "hazard" if k % 2 else "black", (s * 2.2, 1.15, sz * (4.51)), bevel=0) for k in (1,) for sz in (-1, 1)]
        i.sticker("strad_%d" % (s > 0), 2.6, .52, 260, lambda p: (p.fill((.60, .60, .57)), p.text("基隆港 KEELUNG  SC-07", 130, 26, 23, (.12, .20, .36))), (s * 2.505, 1.15, 0), (0, 90 * s, 0), .5)
    [i.box(4.4, .60, .55, "straddle", (0, 8.4, z), bevel=.02, segs=1) for z in (-3.9, 0, 3.9)]; i.box(2.44, .30, 5.6, "hazard", (0, 4.6, 0), bevel=.02, segs=1); [i.box(2.44, .22, .30, "hazard", (0, 4.36, s * 2.9), bevel=0) for s in (-1, 1)]; [i.rod((sx * .9, 4.7, sz * 1.8), (sx * .9, 8.2, sz * 1.8), .022, "black", 5, 0) for sx in (-1, 1) for sz in (-1, 1)]
    i.box(1.5, 1.7, 1.6, "straddle", (1.35, 9.5, 3.1), bevel=.03, segs=1); i.box(1.42, .90, .02, "pane2", (1.35, 9.6, 3.915), bevel=0); [i.box(.02, .90, 1.40, "pane2", (1.35 + s * .755, 9.6, 3.1), bevel=0) for s in (-1, 1)]; i.box(2.6, .9, 2.2, "gunmetal", (-.6, 9.2, -2.2), bevel=.03, segs=1); i.cyl(.10, .8, "steel_dark", (-1.4, 9.9, -2.6), seg=10); [i.rod((2.56, .9 + k * .32, -4.0), (2.56, .9 + k * .32, -3.6), .016, "steel_i", 5, 0) for k in range(24 if not FAR(i) else 0)]; [i.rod((2.56, .7, z), (2.56, 9.2, z), .020, "steel_i", 6, 0) for z in (-4.0, -3.6)]; [i.rod((sx * 2.4, 8.8, -4.4), (sx * 2.4, 9.8, -4.4), .02, "hazard", 5, 0) for sx in (-1, 1)]; i.rod((-2.4, 9.8, -4.4), (2.4, 9.8, -4.4), .02, "hazard", 5, 0); i.lathe([(0, 0), (.09, 0), (.08, .16), (0, .17)], "orange", (1.35, 10.36, 3.1), seg=12)


@module("cargo_tarp")   # a stack of crates under a lashed tarpaulin: 2.3 x 2.2 x 2.4
def cargo_tarp(i):
    i.box(2.30, .14, 2.40, "ply", (0, .07, 0), bevel=0); i.blob(2.34, 2.06, 2.44, "tint_cloth", (0, 1.14, 0), p=9, rough=.018, seed=9, nu=24 if not FAR(i) else 12, nv=14 if not FAR(i) else 8); [i.tube([(-1.19, .16, z), (-1.18, 2.0, z), (-1.05, 2.18, z), (1.05, 2.18, z), (1.18, 2.0, z), (1.19, .16, z)], .012, "rope", 5) for z in (-.7, .7)]; i.tube([(0, .16, -1.24), (0, 2.0, -1.23), (0, 2.19, -1.05), (0, 2.19, 1.05), (0, 2.0, 1.23), (0, .16, 1.24)], .012, "rope", 5)


@module("shrine_lane")   # a lane's Earth God shrine: 1.9 wide x 2.35 x 1.75, open at +z: a granite step, painted walls, a swallow-tailed roof, the god, his candles, flowers, fruit and incense
def shrine_lane(i):
    from modules import tri, GEMS
    i.box(1.70, .42, 1.60, "conc", (0, .21, 0), bevel=.012, segs=1); i.box(1.78, .05, 1.68, "porc_w", (0, .435, 0), bevel=.008, segs=1); y0 = .46; W2, D2 = .93, .84; eave = 1.62; lift = lambda x: .17 * (abs(x) / W2) ** 3.0; slope = lambda t: .42 * t ** 1.4
    for s in (-1, 1): i.box(.09, 1.18, 1.10, "vermil", (s * .64, y0 + .59, -.10), bevel=.004, segs=1); i.box(.10, .34, 1.12, "conc", (s * .64, y0 + .17, -.10), bevel=.004, segs=1); i.box(.13, 1.18, .13, "conc", (s * .64, y0 + .59, .50), bevel=.012, segs=1); i.sticker("shr_c%d" % (s > 0), .10, .92, 40, (lambda t: lambda p: (p.fill((.70, .07, .05)), [p.text(c, 20, 46 + k * 70, 31, (.95, .76, .28), font="SignBrush") for k, c in enumerate(t)]))("福而有德" if s < 0 else "正則為神"), (s * .64, y0 + .60, .5665), rough=.5)
    i.box(1.38, 1.18, .08, "gold", (0, y0 + .59, -.62), bevel=0); i.sticker("shr_back", 1.10, .90, 220, lambda p: (p.fill((.60, .05, .04)), p.disc(110, 92, 66, (.92, .66, .20)), p.disc(110, 92, 56, (.70, .10, .07)), p.disc(110, 92, 40, (.92, .66, .20)), [p.line([(110 + math.cos(a) * 70, 92 + math.sin(a) * 70), (110 + math.cos(a) * 96, 92 + math.sin(a) * 96)], (.92, .66, .20), 5) for a in np.arange(0, 6.2, .3927)]), (0, y0 + .68, -.5785), rough=.5)
    i.box(1.40, .16, .16, "vermil", (0, y0 + 1.12, .50), bevel=.01, segs=1); i.box(.62, .22, .05, "gold", (0, y0 + 1.10, .600), (8, 0, 0), .01, 1); i.sticker("shr_name", .56, .17, 110, lambda p: (p.fill((.07, .20, .34)), p.text("福德宮", 55, 17, 28, (.95, .76, .28), font="SignBrush")), (0, y0 + 1.1035, .6262), (8, 0, 0), .4); i.box(1.40, .05, 1.20, "vermil", (0, eave - .02, -.06), bevel=0)
    # the roof
    X = np.linspace(-W2, W2, 13 if not FAR(i) else 7); T = np.linspace(0, 1, 5 if not FAR(i) else 3); q = lambda x, t, s: (x, eave + slope(t) + lift(x) * (1 - .35 * t), s * D2 * (1 - t))
    for s in (-1, 1):
        for a, b in zip(X, X[1:]):
            for t0, t1 in zip(T, T[1:]): tri(i, [q(a, t0, s), q(b, t0, s), q(b, t1, s)], "tile_o"); tri(i, [q(a, t0, s), q(b, t1, s), q(a, t1, s)], "tile_o"); tri(i, [np.array(q(b, t0, s)) - (0, .03, 0), np.array(q(a, t0, s)) - (0, .03, 0), np.array(q(b, t1, s)) - (0, .03, 0)], "vermil"); tri(i, [np.array(q(b, t1, s)) - (0, .03, 0), np.array(q(a, t0, s)) - (0, .03, 0), np.array(q(a, t1, s)) - (0, .03, 0)], "vermil")
        for x in np.arange(-W2 + .05, W2, .10 if not FAR(i) else .30): i.tube([np.array(q(x, t, s)) + (0, .012, 0) for t in (0, .33, .66, .97)], .024, "tile_o", 5); i.cyl(.028, .014, "tile_g", np.array(q(x, 0, s)) + (0, .010, s * .006), (90, 0, 0), 8, 0)
        i.tube([np.array(q(x, 0, s)) - (0, .02, s * .01) for x in X], .028, "tile_g", 5)
    top = lambda x: eave + slope(1) + .02 + lift(x) * .65 + .12 * (abs(x) / (W2 + .08)) ** 4; R = np.linspace(-W2 - .08, W2 + .08, 15 if not FAR(i) else 7); [i.tube([(x, top(x) + h, 0) for x in R], r, m, 6) for h, r, m in ((0, .035, "tile_g"), (.15, .026, "vermil"))]; [i.slab([(a, eave + slope(1) + lift(a) * .65 - .05), (b, eave + slope(1) + lift(b) * .65 - .05), (b, top(b) + .14), (a, top(a) + .14)], .05, "porc_w", "z", bevel=0) for a, b in zip(R, R[1:])]; [tri(i, [(sx * .70, eave - .02, 0), (sx * .70, eave + slope(1 - abs(u)) + .03, u * D2 * .9), (sx * .70, eave + slope(1 - abs(v)) + .03, v * D2 * .9)], "porc_w") for sx in (-1, 1) for u, v in zip(np.linspace(-1, 1, 9), np.linspace(-1, 1, 9)[1:])]; [i.blob(.075, .085, .03, GEMS[k % 6], (x, top(x) + .07, s * .032), nu=7, nv=4) for s in (-1, 1) for k, x in enumerate(np.arange(-W2 + .1, W2, .145 if not FAR(i) else .4))]
    [i.tube([(sx * (W2 + .06), top(W2 + .06) + .10, 0), (sx * (W2 + .17), top(W2 + .06) + .17 + dy, 0), (sx * (W2 + .27), top(W2 + .06) + .32 + dy * 1.8, 0)], .018, "vermil", 5) for sx in (-1, 1) for dy in (0, .05)]; i.blob(.10, .10, .10, "gold", (0, top(0) + .24, 0), nu=10, nv=7); [i.tube([(s * .30, top(.3) + .17, 0), (s * .24, top(.3) + .27, .02), (s * .15, top(.2) + .22, 0), (s * .09, top(.1) + .27, .02)], .020, GEMS[2], 5) for s in (-1, 1)]
    # the altar: the god in his chair, the table before him
    i.box(1.10, .26, .34, "vermil", (0, y0 + .13, -.40), bevel=.01, segs=1); i.box(1.08, .03, .012, "gold", (0, y0 + .235, -.226), bevel=0); g = y0 + .26; i.blob(.30, .26, .24, "red", (0, g + .11, -.40), p=2.8, nu=14, nv=9); i.blob(.24, .28, .18, "red", (0, g + .26, -.42), nu=12, nv=8); i.blob(.13, .15, .13, "skin_god", (0, g + .43, -.40), nu=12, nv=9); i.blob(.10, .16, .05, "white", (0, g + .33, -.33), nu=8, nv=6); i.box(.16, .05, .12, "black", (0, g + .51, -.41), bevel=.01, segs=1); i.box(.34, .012, .03, "gold", (0, g + .50, -.43), bevel=0); i.blob(.07, .04, .05, "gold", (.10, g + .20, -.27), nu=8, nv=5); i.rod((-.13, g, -.27), (-.13, g + .44, -.28), .008, "walnut", 5, 0); i.box(.36, .44, .04, "gold", (0, g + .22, -.54), bevel=.03, segs=2)
    for s in (-1, 1): i.cyl(.022, .15, "red", (s * .34, g + .10, -.32), seg=8); i.lathe([(0, 0), (.012, .015), (.006, .05), (0, .055)], "lampglass", (s * .34, g + .175, -.32), seg=7); i.lathe([(0, 0), (.035, 0), (.045, .05), (.022, .10), (.032, .13)], "porc_w", (s * .47, g, -.34), seg=10); [i.blob(.05, .05, .05, ("red", "yellow", "pink")[k % 3] if "pink" in M else ("red", "yellow", "orange")[k % 3], (s * .47 + .035 * math.cos(k * 2.1), g + .17 + .02 * (k % 2), -.34 + .035 * math.sin(k * 2.1)), nu=6, nv=4) for k in range(4)]
    i.lathe([(0, 0), (.07, 0), (.10, .04), (.11, .11), (.095, .12), (.085, .10), (0, .10)], "gold", (0, y0, .20), seg=16); [i.rod((-.04 + k * .02, y0 + .09, .20 + .02 * (k % 2)), (-.05 + k * .026, y0 + .27, .20 + .03 * (k % 2)), .0025, "red", 4, 0) for k in range(5)]
    for x, m in ((-.36, "orange"), (.36, "red")): i.lathe([(0, 0), (.05, 0), (.10, .03), (.095, .035), (0, .015)], "porc_w", (x, y0, .12), seg=12); [i.blob(.07, .065, .07, m, (x + .04 * math.cos(k * 2.09), y0 + .055 + (.05 if k == 3 else 0), .12 + .04 * math.sin(k * 2.09) * (k < 3)), nu=8, nv=6) for k in range(4)]


@module("wash_line")   # washing pegged on a line (y 0): 2.2 m of it along x: a shirt, trousers, a towel, a child's shirt
def wash_line(i):
    def shirt(x, m, w=.48, h=.62, a=0): i.slab([(x - w * .22, -.02), (x - w * .5, -.11), (x - w * .64, -.28), (x - w * .47, -.32), (x - w * .36, -.21), (x - w * .37, -h), (x + w * .36, -h - .01), (x + w * .36, -.21), (x + w * .47, -.32), (x + w * .64, -.28), (x + w * .5, -.11), (x + w * .22, -.02), (x, -.06)], .014, m, "z", (0, 0, 0), (a, 0, 0), 0)
    shirt(-.78, "tint_cloth", a=4); i.slab([(-.34, -.01), (.02, -.01), (.05, -.84), (-.09, -.86), (-.15, -.28), (-.21, -.86), (-.35, -.83)], .014, "cloth_navy", "z", (0, 0, 0), (-3, 0, 0), 0); i.slab([(.22, -.01), (.62, -.01), (.63, -.70), (.21, -.68)], .010, "tint_cloth", "z", (0, 0, 0), (5, 0, 0), 0); [i.box(.40, .03, .013, "cloth_white", (.42, y, .0), (5, 0, 0), 0) for y in (-.12, -.60)]; shirt(.90, "cloth_white", .32, .42, -4)
    [i.box(.012, .05, .022, ("yellow", "red", "blue")[k % 3], (x, .0, 0), bevel=0) for k, x in enumerate((-.88, -.68, -.30, -.02, .26, .58, .84, .96))] if not FAR(i) else None


@module("jerrycans")   # three steel fuel cans, one lying: 1.1 x .47 x .5
def jerrycans(i):
    for x, z, a, m, lie in ((-.38, -.04, 8, "red_metal", 0), (-.02, .02, -5, "greenpoly", 0), (.36, .05, 24, "red_metal", 1)):
        i.at(x, 0 if not lie else .085, z, 0 if not lie else 90, a, 0) if not lie else i.at(x, .085, -.12, 90, a, 0); i.box(.34, .42, .165, m, (0, .21, 0), bevel=.022, segs=2); [i.rod((-.12, y0, s * .084), (.12, y1, s * .084), .010, m, 5, 0) for s in (-1, 1) for y0, y1 in ((.07, .34), (.34, .07))]; [i.box(.11, .012, .018, m, (.03, .455, z2), bevel=0) for z2 in (-.045, 0, .045)]; [i.box(.012, .045, .11, m, (x2, .435, 0), bevel=0) for x2 in (-.025, .085)]; i.cyl(.030, .045, "black", (-.12, .435, 0), (0, 0, 18), 10, .003); i.at()
