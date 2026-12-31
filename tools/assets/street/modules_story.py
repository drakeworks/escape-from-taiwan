"""The things the story turns on, plain boxes until now (WP-204): a switch box, a shutter's buttons, a tool box, a hand pump, a cage of spare parts, a boss's
table, a check-point's desk, a crate; and a workshop's lift, tool chest and compressor, a temple's donors. As modules.py: metres, the front to +z, foot at y 0."""
import math
import numpy as np
from modules import module, FAR, M, K, W
import modules_mall, modules_rooms
INK = (.12, .12, .14); GOLD = (.93, .74, .28)
M.update({"cagewire": ((.33, .34, .35), .55, .6, None), "cashpink": ((.62, .22, .26), .8, 0, None), "cashblue": ((.22, .36, .50), .8, 0, None), "marble_r": ((.24, .035, .03), .25, 0, None), "baize": ((.03, .16, .09), .95, 0, None), "screenlit": ((.40, .56, .72), .3, 0, None)})


@module("breaker_box")   # a fuse box on a wall (behind at z -.06): .4 x .5 x .12, its door half open on rows of switches; its middle at y .25
def breaker_box(i):
    i.box(.40, .50, .09, "grey", (0, .25, -.015), bevel=.004, segs=1); i.box(.34, .44, .004, "grey_dark", (0, .25, .032), bevel=0); [i.box(.30, .012, .006, "zinc", (0, .15 + r * .11, .036), bevel=0) for r in range(3)]; [(i.box(.024, .070, .022, "black", (-.125 + c * .031, .15 + r * .11, .044), bevel=0), i.box(.012, .022, .014, "white" if (r * 9 + c) % 7 else "red", (-.125 + c * .031, .158 + r * .11, .058), bevel=0)) for r in range(3) for c in range(9)]; i.at(-.20, 0, .032, 0, -112, 0); i.box(.40, .50, .012, "grey", (.20, .25, 0), bevel=.003, segs=1); i.at(); i.box(.10, .06, .05, "zinc", (0, .52, -.02), bevel=0); i.rod((0, .54, -.02), (0, .95, -.02), .014, "pvc_grey" if "pvc_grey" in M else "zinc", 7, 0); i.sticker("brk", .16, .05, 60, lambda p: (p.fill((.95, .80, .12)), p.text("配電盤", 30, 9, 13, INK)), (0, .467, .0345), rough=.5)


@module("shutter_box")   # a shutter's buttons in a red box on a post beside the door: .25 x .35 x .12, its middle at y .175
def shutter_box(i): i.box(.25, .35, .10, "red_metal", (0, .175, 0), bevel=.014, segs=2); i.box(.17, .24, .012, "yellow", (0, .160, .052), bevel=.004, segs=1); [(i.cyl(.030, .022, m, (0, .235 - k * .070, .066), (90, 0, 0), 14, .003), i.sticker("shb%d" % k, .03, .026, 24, (lambda t: lambda p: (p.fill((.92, .70, .10)), p.text(t, 12, 10, 15, INK)))(t), (.056, .235 - k * .070, .0586), rough=.5)) for k, (m, t) in enumerate((("green", "上"), ("black", "停"), ("red", "下")))]; i.sticker("shb", .20, .05, 90, lambda p: (p.fill((.75, .10, .08)), p.text("鐵捲門 SHUTTER", 45, 11, 11, W)), (0, .312, .0504), rough=.4); i.rod((0, .35, -.02), (0, 1.35, -.02), .014, "zinc", 7, 0)


@module("toolbox_red")   # a mechanic's cantilever tool box standing open: .6 x .4 x .35
def toolbox_red(i): i.box(.54, .16, .24, "red_metal", (0, .08, 0), bevel=.006, segs=1); [(i.box(.52, .055, .115, "red_metal", (0, .22, s * .125), bevel=.003, segs=1), i.box(.52, .050, .105, "red_metal", (0, .285, s * .170), bevel=.003, segs=1), [i.strip((x, .15, s * .08), (x, .29, s * .14), .018, "steel_i") if FAR(i) else i.box(.004, .16, .018, "steel_i", (x, .22, s * .11), (s * 22, 0, 0), 0) for x in (-.262, .262)]) for s in (-1, 1)]; i.rod((-.20, .37, 0), (.20, .37, 0), .012, "steel_i", 7, 0); [i.box(.012, .24, .02, "steel_i", (x, .26, 0), bevel=0) for x in (-.20, .20)]; g = np.random.default_rng(4); [i.rod((x, .255 + .065 * (k % 2), s * (.125 + .045 * (k % 2)) - .03), (x + g.uniform(-.03, .03), .255 + .065 * (k % 2), s * (.125 + .045 * (k % 2)) + .035), .007, ("steel_i", "yellow", "blue", "black")[k % 4], 5, 0) for s in (-1, 1) for k, x in enumerate(np.linspace(-.22, .22, 9))]; [i.rod((-.18 + k * .09, .17, -.05), (-.16 + k * .09, .175, .07), .011, "steel_i", 6, 0) for k in range(5)]


@module("jerrycan")   # one fuel can with its spout: .34 x .47 x .17
def jerrycan(i): i.box(.34, .42, .165, "greenpoly", (0, .21, 0), bevel=.022, segs=2); [i.rod((-.12, y0, s * .084), (.12, y1, s * .084), .010, "greenpoly", 5, 0) for s in (-1, 1) for y0, y1 in ((.07, .34), (.34, .07))]; [i.box(.11, .012, .018, "greenpoly", (.03, .455, z), bevel=0) for z in (-.045, 0, .045)]; [i.box(.012, .045, .11, "greenpoly", (x, .435, 0), bevel=0) for x in (-.025, .085)]; i.cyl(.030, .045, "black", (-.12, .435, 0), (0, 0, 18), 10, .003); i.box(.17, .08, .004, "white", (.02, .21, .0935), bevel=0); i.sticker("dies", .16, .07, 60, lambda p: (p.fill((.92, .90, .84)), p.text("柴油 DIESEL", 30, 13, 9, (.6, .06, .04))), (.02, .21, .0957), rough=.6)


@module("hand_pump")   # a rotary hand pump on its bracket: .5 x .5 x .3, crank, meter, hose
def hand_pump(i): i.box(.36, .04, .26, "blue", (0, .02, 0), bevel=.004, segs=1); i.cyl(.13, .12, "blue", (0, .26, 0), (90, 0, 0), 22, .012); i.box(.10, .16, .08, "blue", (0, .10, 0), bevel=.01, segs=1); i.cyl(.10, .016, "steel_i", (0, .26, .066), (90, 0, 0), 20, .003); i.rod((0, .26, .07), (0, .26, .12), .012, "steel_i", 7, 0); i.box(.018, .20, .014, "steel_i", (.055, .335, .12), (0, 0, -36), 0); i.rod((.112, .415, .115), (.112, .415, .20), .016, "black", 8, .003); i.tube([(-.12, .28, 0), (-.22, .30, 0), (-.25, .12, .06), (-.18, .03, .14), (.02, .025, .17), (.20, .03, .13)], .018, "black", 7); i.rod((0, .39, 0), (0, .50, 0), .022, "steel_i", 9, 0); i.cyl(.055, .04, "white", (0, .47, .025), (90, 0, 0), 16, .004); i.round("gaug", .046, 48, lambda p: (p.disc(24, 24, 23, W), [p.line([(24 + 16 * math.cos(a), 24 + 16 * math.sin(a)), (24 + 21 * math.cos(a), 24 + 21 * math.sin(a))], INK, 2) for a in np.arange(-3.6, .5, .5)], p.line([(24, 24), (34, 14)], (.8, .1, .08), 2)), (0, .47, .0455), (0, 0, 0), .3); i.sticker("avg", .22, .06, 80, lambda p: (p.fill((.10, .26, .56)), p.text("AVGAS 100LL", 40, 11, 12, W)), (0, .115, .0405), rough=.4)


@module("crate_wood")   # a crate of boards with rope handles: .9 x .6 x .7, stencilled 零件
def crate_wood(i):
    [i.box(.90, .135, .022, "ply" if k % 2 else "ply_y", (0, .075 + k * .150, s * .339), bevel=.003, segs=1) for s in (-1, 1) for k in range(4)]; [i.box(.022, .135, .66, "ply_y" if k % 2 else "ply", (s * .439, .075 + k * .150, 0), bevel=.003, segs=1) for s in (-1, 1) for k in range(4)]; [i.box(.90, .022, .112, "ply" if k % 2 else "ply_y", (0, .589, -.29 + k * .116), bevel=.003, segs=1) for k in range(6)]; [i.box(.055, .60, .020, "ply", (x, .30, s * .358), bevel=.002, segs=1) for x in (-.40, .40) for s in (-1, 1)]; i.box(.86, .56, .64, "inside", (0, .295, 0), bevel=0)
    i.sticker("sparec", .44, .20, 130, lambda p: (p.fill((.66, .52, .33)), p.text("零 件", 65, 19, 26, (.16, .10, .06)), p.text("SPARES  精密五金", 65, 45, 11, (.16, .10, .06))), (0, .31, .3512), rough=.8); [i.tube([(s * .452, .38, -.10), (s * .50, .32, -.05), (s * .50, .32, .05), (s * .452, .38, .10)], .011, "rope", 5) for s in (-1, 1)]


@module("stores_crew")   # the harbour crew's goods for sale: beer crates, cartons, bottles, a price on cardboard: .9 x .95 x .7
def stores_crew(i):
    for a, (x, y, m) in enumerate(((-.21, 0, "blue"), (.23, 0, "red"), (-.20, .30, "red"))): i.box(.42, .28, .32, m, (x, y + .14, -.12), bevel=.006, segs=1); i.box(.36, .02, .26, "inside", (x, y + .272, -.12), bevel=0); [i.lathe([(0, 0), (.030, 0), (.030, .13), (.012, .17), (.012, .22), (0, .22)], "glass_brown", (x - .13 + c * .087, y + .10, -.20 + r * .16), seg=8 if not FAR(i) else 4) for c in range(4) for r in range(2)]
    [i.box(.27, .07, .18, m, (.24, .30 + .035 + k * .072, -.10), (0, k * 9 - 10, 0), .002, 1) for k, m in enumerate(("bag_r", "white", "bag_r", "vanity"))]; i.box(.40, .26, .30, "card", (-.22, .13, .22), (0, 6, 0), .003, 1); [i.lathe([(0, 0), (.037, 0), (.037, .11), (0, .11)], ("yellow", "teal", "orange")[k % 3], (-.33 + (k % 3) * .09, .26, .17 + (k // 3) * .10), seg=10) for k in range(6)]; i.box(.30, .20, .24, "ply", (.24, .10, .24), (0, -8, 0), .003, 1)
    i.box(.34, .24, .006, "card", (.22, .33, .34), (-12, -6, 0), 0); i.sticker("crewp", .32, .22, 130, lambda p: (p.fill((.70, .55, .37)), p.text("啤酒 3 罐換 1", 65, 20, 17, INK), p.text("香菸 看貨", 65, 44, 17, INK), p.text("不賒帳", 65, 70, 21, (.65, .08, .06))), (.22, .33, .3436), (-12, -6, 0), .85)


@module("table_boss")   # Boss Fei's table: baize, counted money, dice, tea, an ashtray, a pistol magazine: 1.2 x .8 (top .74) x .8
def table_boss(i):
    i.box(1.2, .035, .80, "walnut", (0, .722, 0), bevel=.008, segs=1); i.box(1.08, .004, .68, "baize", (0, .742, 0), bevel=0); [i.box(.055, .70, .055, "walnut", (sx * .54, .35, sz * .34), bevel=.004, segs=1) for sx in (-1, 1) for sz in (-1, 1)]; [i.box(1.05, .07, .02, "walnut", (0, .67, s * .35), bevel=0) for s in (-1, 1)]
    [i.box(.15, .018, .070, ("cashpink", "cashblue", "cashpink")[k % 3], (-.38 + (k % 3) * .17, .753 + (k // 3) * .018, .10 + .012 * ((k * 5) % 3)), (0, (k * 7) % 9 - 4, 0), 0) for k in range(8 if not FAR(i) else 4)]; [i.box(.018, .0195, .072, "paper", (-.38 + (k % 3) * .17, .7535 + (k // 3) * .018, .10 + .012 * ((k * 5) % 3)), (0, (k * 7) % 9 - 4, 0), 0) for k in range(8)] if not FAR(i) else None
    i.lathe([(0, 0), (.06, 0), (.075, .025), (.066, .028), (.05, .010), (0, .010)], "porc_w", (.34, .744, .18), seg=16); [i.rod((.34, .768, .18), (.34 + .075 * math.cos(a), .775, .18 + .075 * math.sin(a)), .004, "white", 5, 0) for a in (.4, 2.2, 4.1)]; i.lathe([(0, 0), (.06, 0), (.085, .05), (.08, .09), (.045, .12), (.02, .135), (0, .14)], "pot", (.24, .744, -.18), seg=16); i.tube([(.31, .80, -.18), (.36, .83, -.18), (.38, .865, -.18)], .010, "pot", 6); i.tube([(.165, .845, -.18), (.12, .82, -.18), (.16, .775, -.18)], .007, "pot", 6); [i.lathe([(0, 0), (.020, 0), (.028, .035), (.024, .036), (.017, .006), (0, .006)], "porc_w", (.02 + k * .09, .744, -.20 + (k % 2) * .06), seg=10) for k in range(3)]
    i.box(.065, .018, .15, "black", (-.10, .753, -.12), (0, 18, 0), .004, 1); i.box(.058, .001, .135, "screenlit", (-.10, .7625, -.12), (0, 18, 0), 0); i.box(.085, .024, .058, "white", (.44, .756, .02), (0, -20, 0), .002, 1); i.box(.085, .008, .058, "red", (.44, .772, .02), (0, -20, 0), 0); i.box(.21, .003, .297, "paper", (-.42, .7455, -.18), (0, 9, 0), 0)


@module("desk_check")   # the port's check-point: a folding table under a cloth, a thermal camera on its stand, a thermometer, stamps, forms, masks: 1.8 x .9 (camera to 1.45) x .8
def desk_check(i):
    i.box(1.8, .035, .80, "grey", (0, .865, 0), bevel=.006, segs=1); [i.rod((sx * .82, 0, sz * .34), (sx * .82, .85, sz * .34), .016, "steel_i", 7, 0) for sx in (-1, 1) for sz in (-1, 1)]; i.box(1.82, .60, .012, "olive", (0, .575, .405), bevel=0); i.sticker("chk", 1.2, .34, 300, lambda p: (p.fill((.16, .21, .12)), p.text("體 溫 檢 查 站", 150, 28, 38, W), p.text("INFECTION CHECK · 基隆港務", 150, 64, 19, (.9, .88, .5))), (0, .60, .4115), rough=.8)
    i.rod((.55, .88, -.10), (.55, 1.24, -.10), .016, "black", 8, 0); i.box(.20, .14, .26, "black", (.55, 1.31, -.06), bevel=.012, segs=1); i.cyl(.045, .05, "gunmetal", (.55, 1.31, .09), (90, 0, 0), 16, .006); i.cyl(.034, .006, "clear", (.55, 1.31, .116), (90, 0, 0), 14, 0); i.box(.34, .24, .03, "black", (.10, 1.06, -.20), (-10, 0, 0), .008, 1); i.sticker("therm", .31, .21, 130, lambda p: (p.fill((.05, .06, .22)), p.disc(66, 34, 17, (.95, .62, .12)), p.disc(66, 32, 9, (.98, .92, .5)), p.rect(40, 54, 52, 34, (.86, .36, .10)), p.text("36.4°C", 104, 10, 13, W)), (.10, 1.0626, -.1835), (-10, 0, 0), .3); i.box(.10, .16, .10, "black", (.10, .95, -.20), bevel=0)
    [i.box(.22, .012 + k * .006, .30, "paper", (-.62 + k * .27, .889, .06), (0, k * 7 - 6, 0), 0) for k in range(2)]; i.sticker("form", .20, .27, 90, lambda p: (p.fill((.93, .92, .88)), p.text("登船健康聲明", 45, 10, 11, INK), [p.rect(6, 24 + k * 11, 78 if k % 3 else 50, 2, (.45, .45, .47)) for k in range(8)]), (-.62, .8965, .06), (-90, -6, 0), .8); i.box(.05, .15, .05, "white", (-.16, .92, .10), (62, 20, 0), .012, 2); i.box(.045, .05, .09, "blue", (-.17, .90, .17), (0, 20, 0), .006, 1); i.box(.20, .10, .11, "white", (-.70, .93, -.24), bevel=.003, segs=1); i.box(.10, .012, .06, "cloth_white" if "cloth_white" in M else "white", (-.70, .984, -.24), (0, 14, 0), 0); [i.cyl(.018, .06, "walnut", (.34 + k * .07, .912, .20), seg=8, bevel=.004) for k in range(2)]; i.box(.09, .012, .06, "red", (.36, .888, .10), bevel=0)


@module("trade_box")   # Sister Hsu's cash box and ledger on the stall: .36 x .30 x .36
def trade_box(i): i.box(.30, .14, .22, "ply", (0, .07, -.05), bevel=.006, segs=1); i.box(.27, .01, .19, "inside", (0, .136, -.05), bevel=0); i.box(.30, .02, .22, "ply_y", (0, .225, -.155), (-72, 0, 0), .004, 1); [i.box(.075, .030, .14, m, (-.09 + k * .088, .135, -.05), (0, k * 4 - 4, 0), 0) for k, m in enumerate(("cashpink", "cashblue", "vanity"))]; i.box(.20, .018, .14, "bag_r", (.02, .009, .13), (0, -8, 0), .002, 1); i.box(.185, .004, .13, "paper", (.02, .020, .13), (0, -8, 0), 0); i.rod((-.10, .030, .16), (.04, .030, .10), .004, "blue", 6, 0); [i.lathe([(0, 0), (.013, 0), (.013, .005), (0, .005)], "brass" if "brass" in M else "gold", (-.14 + (k % 3) * .024, .001 + (k // 3) * .005, .10 + (k % 2) * .02), seg=10) for k in range(7)]


@module("incense_pot")   # a small bronze pot of ash and incense: .32 x .30 across
def incense_pot(i): i.lathe([(0, .03), (.10, .03), (.14, .09), (.145, .15), (.125, .18), (.135, .20), (.15, .205), (.15, .22), (.125, .22), (.12, .195), (0, .19)], "gold", seg=24); [i.tube([(.09 * math.cos(a), .05, .09 * math.sin(a)), (.12 * math.cos(a), .02, .12 * math.sin(a)), (.115 * math.cos(a), 0, .115 * math.sin(a))], .014, "gold", 6) for a in (.5, 2.6, 4.7)]; [i.arc(.032, 0, 360, .009, "gold", (s * .172, .165, 0), (0, 0, 0), 12, 5) for s in (-1, 1)]; g = np.random.default_rng(8); [i.rod((x, .19, z), (x + g.uniform(-.02, .02), .19 + g.uniform(.05, .13), z + g.uniform(-.02, .02)), .0022, "vermil", 4, 0) for x, z in g.uniform(-.08, .08, (12 if not FAR(i) else 4, 2))]


@module("fork_panel")   # a fork lift's levers and key: .3 x .24 x .24
def fork_panel(i): i.slab([(-.11, 0), (.11, 0), (.11, .06), (-.11, .13)], .30, "gunmetal", "x", (0, 0, 0), bevel=.006, segs=1); [(i.rod((x, .09, -.02), (x, .20, .03), .007, "steel_i", 6, 0), i.blob(.030, .034, .030, m, (x, .215, .035), nu=9, nv=6)) for x, m in ((-.10, "black"), (-.045, "black"), (.01, "red"))]; i.cyl(.014, .012, "steel_i", (.085, .098, .03), (17, 0, 0), 10, .002); i.box(.020, .034, .005, "steel_i", (.085, .118, .036), (17, 30, 0), 0); i.box(.012, .045, .014, "vermil", (.085, .085, .06), bevel=0); i.box(.07, .004, .05, "screenlit", (.085, .108, -.035), (17, 0, 0), 0)


@module("cage_parts")   # an aviation workshop's cage of parts, chained: 3.0 x 2.4 x 2.4 (the door at +z): shelves, a propeller, tyres, a cylinder, boxes
def cage_parts(i):
    [i.rod((sx * 1.47, 0, sz * 1.17), (sx * 1.47, 2.38, sz * 1.17), .026, "cagewire", 7, 0) for sx in (-1, 1) for sz in (-1, 1)]; [(i.rod((-1.47, y, sz * 1.17), (1.47, y, sz * 1.17), .020, "cagewire", 6, 0)) for sz in (-1, 1) for y in (.04, 1.2, 2.38)]; [i.rod((sx * 1.47, y, -1.17), (sx * 1.47, y, 1.17), .020, "cagewire", 6, 0) for sx in (-1, 1) for y in (.04, 1.2, 2.38)]; s = .14 if not FAR(i) else .56
    for z in (-1.17, 1.17): [i.strip((x, .04, z), (x, 2.38, z), .007, "cagewire") if FAR(i) else i.box(.005, 2.34, .005, "cagewire", (x, 1.21, z), bevel=0) for x in np.arange(-1.47 + s, 1.47, s)]; [i.strip((-1.47, y, z), (1.47, y, z), .007, "cagewire") if FAR(i) else i.box(2.94, .005, .005, "cagewire", (0, y, z), bevel=0) for y in np.arange(.04 + s, 2.38, s)]
    for x in (-1.47, 1.47): [i.strip((x, .04, z), (x, 2.38, z), .007, "cagewire") if FAR(i) else i.box(.005, 2.34, .005, "cagewire", (x, 1.21, z), bevel=0) for z in np.arange(-1.17 + s, 1.17, s)]; [i.strip((x, y, -1.17), (x, y, 1.17), .007, "cagewire") if FAR(i) else i.box(.005, .005, 2.34, "cagewire", (x, y, 0), bevel=0) for y in np.arange(.04 + s, 2.38, s)]
    [i.rod((x, .04, 1.18), (x, 2.05, 1.18), .022, "cagewire", 6, 0) for x in (-.45, .45)]; i.rod((-.45, 2.05, 1.18), (.45, 2.05, 1.18), .022, "cagewire", 6, 0); i.tube([(.40, 1.10, 1.20), (.46, 1.02, 1.23), (.53, 1.06, 1.21), (.50, 1.16, 1.20)], .010, "steel_i", 6); i.box(.06, .075, .025, "gold", (.46, .97, 1.225), bevel=.005, segs=1); i.sticker("cagep", .60, .26, 170, lambda p: (p.fill((.94, .93, .88)), p.text("航 材", 85, 24, 34, (.12, .22, .42)), p.text("PARTS – SIGN OUT", 85, 56, 13, (.7, .1, .08))), (-.95, 1.72, 1.185), rough=.5); i.box(.62, .28, .008, "white", (-.95, 1.72, 1.178), bevel=0)
    for y in (.45, 1.05, 1.65): i.box(2.7, .025, .50, "zinc", (0, y, -.85), bevel=0)
    [i.box(.045, 1.80, .045, "zinc", (x, .90, z), bevel=0) for x in (-1.34, 0, 1.34) for z in (-1.07, -.63)]; g = np.random.default_rng(17); [i.box(g.uniform(.22, .40), g.uniform(.14, .34), g.uniform(.22, .36), ("card", "card", "blue", "olive", "white", "red_metal")[g.integers(6)], (x + g.uniform(-.04, .04), y + .0125 + .12, -.85), (0, g.uniform(-9, 9), 0), .004, 1) for y in (.45, 1.05, 1.65) for x in np.arange(-1.10, 1.2, .46) if g.random() > .16]
    i.blob(1.95, .035, .19, "gunmetal", (.35, .90, .30), (0, 14, 58), 2.3, nu=16, nv=6); i.lathe([(0, 0), (.10, .02), (.11, .14), (.05, .24), (0, .25)], "chrome_i", (.35, .90, .30), (90, 14, 0), 16); [i.arc(.17, 0, 360, .075, "tyre", (-.95, .08 + k * .15, .35), (90, 0, 0), 18, 8) for k in range(2)]; i.lathe([(.09, 0), (.12, .02)] + [(q, .02 + k * .028) for k in range(9) for q in (.125, .095)] + [(.08, .30), (0, .30)], "steel_i", (.95, 0, .45), seg=18)


@module("car_lift")   # a workshop's two-post lift, 3.4 wide, its arms up at 1.5 under a car standing along x between... the posts at x -1.6 and 1.6, 2.9 high
def car_lift(i):
    for s in (-1, 1):
        i.box(.10, 2.90, .34, "red_metal", (s * 1.66, 1.45, 0), bevel=.01, segs=1); [i.box(.14, 2.90, .035, "red_metal", (s * 1.56, 1.45, z), bevel=.004, segs=1) for z in (-.155, .155)]; i.box(.50, .025, .62, "gunmetal", (s * 1.60, .0125, 0), bevel=0); i.box(.16, .55, .26, "blue", (s * 1.54, 1.42, 0), bevel=.01, segs=1); [(i.box(.90, .09, .11, "blue", (s * 1.14, 1.42, z * .45), (0, s * z * 38, 0), .008, 1), i.cyl(.06, .07, "black", (s * .78, 1.50, z * .72), seg=14, bevel=.008)) for z in (-1, 1)]; i.box(.10, .06, .012, "yellow", (s * 1.66, 2.2, .176), bevel=0)
    i.box(.22, .34, .24, "grey", (-1.84, 1.15, 0), bevel=.012, segs=1); i.cyl(.10, .24, "gunmetal", (-1.84, 1.45, 0), seg=16, bevel=.01); i.box(.10, .09, .02, "black", (-1.84, 1.20, .125), bevel=0); [i.cyl(.014, .014, m, (-1.865 + k * .05, 1.20, .138), (90, 0, 0), 9, .002) for k, m in enumerate(("green", "red"))]; i.box(3.3, .02, .10, "gunmetal", (0, .012, .0), bevel=0); i.sticker("lift", .24, .10, 80, lambda p: (p.fill((.95, .80, .12)), p.text("限重 3.2 噸", 40, 16, 14, INK)), (1.66, 1.95, .1715), rough=.5)


@module("tool_chest")   # a red roller cabinet of drawers, a vice and spanners on it: .7 x 1.15 x .5
def tool_chest(i): i.box(.68, .80, .46, "red_metal", (0, .53, 0), bevel=.012, segs=1); [(i.box(.61, h - .012, .016, "red_metal", (0, y + h / 2, .234), bevel=.003, segs=1), i.box(.56, .014, .022, "alu", (0, y + h - .018, .246), bevel=0)) for y, h in ((.15, .22), (.37, .16), (.53, .12), (.65, .12), (.77, .12))]; [i.cyl(.055, .045, "black", (sx * .27, .055, sz * .17), (0, 0, 90), 12, .006) for sx in (-1, 1) for sz in (-1, 1)]; i.box(.70, .02, .48, "black", (0, .94, 0), bevel=0); i.box(.20, .10, .12, "blue", (-.18, 1.0, 0), bevel=.01, segs=1); i.box(.05, .07, .15, "steel_i", (-.10, 1.08, 0), bevel=.004, segs=1); i.box(.05, .07, .15, "steel_i", (-.24, 1.08, 0), bevel=.004, segs=1); i.rod((-.36, 1.02, 0), (-.05, 1.02, 0), .012, "steel_i", 7, 0); [i.rod((.05 + k * .045, .957, -.12), (.055 + k * .045, .957, .02 + k * .015), .008, "chrome_i", 5, 0) for k in range(6)]; i.blob(.16, .05, .12, "bag_r", (.22, .97, .14), rough=.02, seed=3, nu=8, nv=5)


@module("compressor")   # an air compressor on wheels with its coiled hose: 1.3 x .95 x .5
def compressor(i): i.rod((-.55, .36, 0), (.55, .36, 0), .20, "blue", 22, .05); [i.box(.05, .20, .30, "blue", (x, .12, 0), bevel=0) for x in (-.38, .38)]; [i.cyl(.10, .05, "black", (-.42, .10, s * .20), (90, 0, 0), 14, .01) for s in (-1, 1)]; i.box(.62, .02, .26, "blue", (0, .565, 0), bevel=0); i.box(.26, .22, .22, "gunmetal", (.18, .69, 0), bevel=.02, segs=1); [i.box(.27, .012, .23, "steel_i", (.18, .73 + k * .022, 0), bevel=0) for k in range(5)]; i.rod((-.36, .70, 0), (-.08, .70, 0), .095, "grey", 16, .012); i.box(.62, .30, .03, "black", (0, .72, .135), bevel=.02, segs=1); i.rod((-.62, .52, -.16), (-.62, .86, -.16), .014, "black", 6, 0); i.rod((-.62, .86, -.16), (-.62, .86, .16), .014, "black", 6, 0); i.rod((-.62, .52, .16), (-.62, .86, .16), .014, "black", 6, 0); [i.arc(.15, 0, 360, .011, "pvc_orange", (.62, .40 + k * .018, .06 + k * .014), (12, 80, 0), 18, 5) for k in range(5 if not FAR(i) else 2)]; i.cyl(.035, .02, "white", (.40, .60, .10), (90, 0, 0), 12, .003)


@module("donor_wall")   # a temple's slab of donors' names in gold on red marble, on a wall (behind at z 0): 2.4 x 1.9 x .05, its middle at y .95
def donor_wall(i):
    N = "林陳黃張李王吳劉蔡楊許鄭謝郭洪曾邱廖賴周"; G2 = "文志國明建美淑玉秀金清水天福榮春麗雅俊宏"; g = np.random.default_rng(29)
    names = ["".join((N[g.integers(20)], G2[g.integers(20)], G2[g.integers(20)])) for _ in range(180)]
    i.box(2.4, 1.9, .035, "marble_r", (0, .95, .0175), bevel=.004, segs=1); [i.box(2.44, .05, .05, "gold", (0, y, .025), bevel=.004, segs=1) for y in (.02, 1.88)]; [i.box(.05, 1.9, .05, "gold", (x, .95, .025), bevel=.004, segs=1) for x in (-1.2, 1.2)]
    i.sticker("donors", 2.28, 1.76, 460, lambda p: (p.fill((.30, .035, .03)), p.text("重 修 捐 獻 芳 名", 230, 26, 34, GOLD, font="SignBrush"), p.rect(16, 50, 428, 2, GOLD), [(p.text(names[c * 9 + r], 26 + c * 24, 66 + r * 33, 7.4, GOLD, False), p.text(("壹萬元", "伍仟元", "參仟元", "貳仟元")[(c + r) % 4], 26 + c * 24, 77 + r * 33, 6.2, (.85, .66, .26), False)) for c in range(18) for r in range(9)]), (0, .95, .0356), rough=.35)


@module("note_sheet")   # a sheet of paper written on by hand, a cup's ring on it: .30 x .40 lying (the long side to z)
def note_sheet(i): i.box(.21, .0012, .297, "paper", (.03, .0008, .02), (0, 8, 0), 0); i.box(.21, .002, .297, "paper_old", (0, .0022, 0), bevel=0); i.sticker("notes", .20, .285, 150, lambda p: (p.fill((.90, .87, .78)), p.disc(112, 172, 24, (.80, .72, .58)), p.disc(112, 172, 20, (.90, .87, .78)), [[p.line([(12 + 9 * k, 20 + r * 14 + (k * 7 + r * 3) % 4), (18 + 9 * k, 17 + r * 14 + (k * 5 + r) % 6)], (.14, .18, .34), 1.6) for k in range(13 if r % 4 != 3 else 7)] for r in range(12)], p.line([(14, 196), (70, 192), (96, 198)], (.6, .08, .06), 3)), (0, .0034, 0), (-90, 0, 0), .85)


@module("phone_lost")   # a telephone lying face up, its glass cracked, its screen lit: .08 x .17
def phone_lost(i): i.box(.080, .009, .168, "black", (0, .0045, 0), bevel=.003, segs=2); i.sticker("phonel", .074, .158, 60, lambda p: (p.fill((.10, .16, .28)), p.text("02:47", 30, 34, 20, W), p.text("未接來電 (23)", 30, 60, 8, W), p.rect(6, 74, 48, 16, (.22, .30, .44)), p.text("媽媽", 18, 82, 9, W), [p.line([(44, 96), (44 + dx, 96 + dy)], (.75, .80, .86), 1) for dx, dy in ((14, -30), (16, 12), (-22, 26), (-36, -8), (4, 30), (-14, -34))]), (0, .0095, 0), (-90, 0, 0), .15)


@module("blanket_fold")   # a folded blanket: .7 x .10 x .5
def blanket_fold(i): [i.blob(.70 - k * .02, .034, .50 - k * .015, "tint_cloth", (0, .018 + k * .026, 0), (0, k * 1.5, 0), 6.0, .004, 5 + k, 14, 6) for k in range(4 if not FAR(i) else 1)]


@module("radio_field")   # an emergency radio: .5 x .30 x .35 with its aerial and hand microphone
def radio_field(i): i.box(.46, .24, .28, "olive", (0, .12, -.02), bevel=.014, segs=1); i.box(.42, .20, .012, "gunmetal", (0, .12, .124), bevel=.004, segs=1); i.sticker("rfreq", .16, .055, 80, lambda p: (p.fill((.05, .10, .06)), p.text("145.500", 40, 14, 20, (.35, .92, .40))), (-.09, .175, .1306), rough=.2); [i.cyl(q, .022, "black", (x, y, .140), (90, 0, 0), 14, .003) for x, y, q in ((-.15, .075, .026), (-.07, .075, .026), (.02, .075, .018), (.15, .165, .030))]; [i.box(.09, .005, .004, "inside", (.13, .060 + k * .012, .131), bevel=0) for k in range(6)]; i.tube([(-.17, .24, -.08), (-.09, .30, -.08), (.09, .30, -.08), (.17, .24, -.08)], .009, "black", 6); i.rod((.20, .24, -.12), (.23, .95, -.14), .004, "chrome_i", 5, 0); i.box(.055, .085, .035, "black", (.17, .045, .20), (-70, 20, 0), .008, 1); i.tube([(.20, .06, .13), (.26, .03, .18), (.22, .02, .24), (.17, .04, .22)], .005, "black", 5)


@module("switch_search")   # a searchlight's switch box on two legs: .5 x .7 x .3, a knife lever on its side, cable out below
def switch_search(i): i.box(.46, .46, .24, "olive", (0, .47, 0), bevel=.012, segs=1); i.box(.40, .40, .014, "gunmetal", (0, .47, .122), bevel=.004, segs=1); [i.box(.04, .26, .04, "gunmetal", (x, .13, 0), bevel=0) for x in (-.18, .18)]; i.box(.46, .02, .20, "gunmetal", (0, .01, 0), bevel=0); i.sticker("srch", .30, .10, 130, lambda p: (p.fill((.93, .77, .12)), p.text("探照燈 電源", 65, 15, 19, INK), p.text("SEARCHLIGHT 380V", 65, 33, 9, INK)), (0, .60, .1296), rough=.5); i.cyl(.045, .02, "black", (-.10, .42, .135), (90, 0, 0), 14, .003); i.box(.02, .10, .02, "red_metal", (-.10, .45, .152), (0, 0, 28), 0); [i.cyl(.018, .016, m, (.06 + k * .06, .42, .135), (90, 0, 0), 10, .003) for k, m in enumerate(("green", "red"))]; i.box(.04, .10, .06, "gunmetal", (.25, .48, 0), bevel=0); i.rod((.275, .48, 0), (.275, .68, .05), .012, "steel_i", 7, 0); i.blob(.045, .045, .045, "red_metal", (.275, .69, .052), nu=9, nv=6); i.tube([(-.12, .26, 0), (-.13, .10, .06), (-.10, .02, .14), (.05, .015, .20)], .016, "black", 6)


@module("searchlight")   # a searchlight on its post, 4.75 high: a drum in a fork, its glass towards +z (the glass's own disc is the game's)
def searchlight(i): i.box(1.0, .10, 1.0, "concrete_i" if "concrete_i" in M else "grey", (0, .05, 0), bevel=.02, segs=1); i.lathe([(0, .10), (.22, .10), (.20, .16), (.12, .24), (.105, 3.45), (0, 3.45)], "olive", seg=18); [i.box(.03, .20, .20, "olive", (math.cos(a) * .16, .26, math.sin(a) * .16), (0, -math.degrees(a), 0), 0) for a in np.arange(4) * math.pi / 2]; i.cyl(.20, .08, "gunmetal", (0, 3.49, 0), seg=18, bevel=.01); i.box(1.24, .07, .14, "olive", (0, 3.57, 0), bevel=.01, segs=1); [i.box(.05, .78, .14, "olive", (s * .60, 3.92, 0), bevel=.01, segs=1) for s in (-1, 1)]; [i.cyl(.07, .07, "gunmetal", (s * .605, 4.2, 0), (0, 0, 90), 12, .008) for s in (-1, 1)]; i.lathe([(0, -.34), (.30, -.32), (.46, -.18), (.50, 0), (.50, .26), (.53, .27), (.53, .32), (.47, .32), (.46, .24), (0, .20)], "olive", (0, 4.2, 0), (90, 0, 0), 30); [i.arc(.505, 0, 360, .012, "gunmetal", (0, 4.2, z), (0, 0, 0), 30, 5) for z in (-.10, .06)]; [i.box(.012, .92, .010, "gunmetal", (x, 4.2, .325), bevel=0) for x in (-.24, 0, .24)]; i.box(.12, .16, .10, "gunmetal", (0, 4.2, -.38), bevel=.01, segs=1); i.tube([(0, 4.12, -.40), (.05, 3.7, -.36), (.10, 3.3, -.14), (.12, 2.2, -.10), (.13, .3, -.12), (.24, .11, -.24)], .018, "black", 6)


@module("pump_petrol")   # a filling station's pump on its island, both sides alike: the island 1.4 x .2 x 3.2, the pump .85 x 1.9 x .56 (invented: 寶島加油站)
def pump_petrol(i):
    i.box(1.4, .20, 3.2, "grey", (0, .10, 0), bevel=.03, segs=2); [i.box(1.41, .13, .16, "yellow" if k % 2 else "black", (0, .10, s * (1.53 - k * .16)), bevel=0) for s in (-1, 1) for k in range(4)]; [(i.cyl(.055, .80, "yellow", (0, .60, s * 1.30), seg=14, bevel=.012), i.cyl(.057, .08, "black", (0, .72, s * 1.30), seg=14, bevel=0), i.cyl(.057, .08, "black", (0, .50, s * 1.30), seg=14, bevel=0)) for s in (-1, 1)]
    i.at(0, 0, 0, 0, 90, 0); i.box(.78, 1.12, .46, "white", (0, .76, 0), bevel=.025, segs=2); i.box(.80, .50, .50, "teal", (0, 1.56, 0), bevel=.035, segs=2); i.box(.86, .14, .56, "vermil", (0, 1.87, 0), bevel=.03, segs=2)
    for s in (1, -1):
        i.at(0, 0, 0, 0, 90 * s, 0)   # its faces to the lanes on both sides
        i.sticker("bao", .72, .10, 200, lambda p: (p.fill((.80, .12, .07)), p.text("寶島加油站  BAODAO OIL", 100, 14, 15, W)), (0, 1.87, .2806), rough=.4)
        i.box(.56, .24, .012, "black", (0, 1.60, .250), bevel=.004, segs=1); i.sticker("pdisp", .52, .20, 170, lambda p: (p.fill((.06, .09, .07)), [(p.rect(48, 5 + k * 20, 116, 16, (.16, .22, .17)), p.text(t, 24, 13 + k * 20, 9, W), p.text(v, 128, 13 + k * 20, 14, (.45, .95, .55), font="DejaVu Sans")) for k, (t, v) in enumerate((("金額", "0000"), ("公升", "00.00"), ("單價", "31.2")))]), (0, 1.60, .2566), rough=.2)
        i.sticker("pgrade", .60, .17, 220, lambda p: (p.fill(W), [(p.rect(4 + k * 55, 4, 47, 54, c), p.text(t, 27 + k * 55, 24, 21 if len(t) < 3 else 16, W), p.text("無鉛" if k < 3 else "DIESEL", 27 + k * 55, 47, 9, W)) for k, (t, c) in enumerate((("92", (.10, .30, .62)), ("95", (.12, .48, .22)), ("98", (.72, .10, .10)), ("柴油", (.12, .12, .13))))]), (0, 1.20, .2306), rough=.4)
        for k, m in enumerate(("blue", "green", "red", "black")): x = -.24 + k * .16; i.box(.085, .17, .06, "black", (x, .98, .245), bevel=.008, segs=1); i.box(.052, .13, .055, m, (x, 1.03, .285), (18, 0, 0), .012, 1); i.rod((x, 1.0, .30), (x, .90, .375), .011, "steel_i", 7, 0); (i.tube([(x, 1.09, .28), (x + .02, 1.18, .36), (x + .04, .80, .40), (x + .03, .42, .36), (x + .01, .36, .27), (x, .50, .235)], .013, "black", 6) if k % 2 == 0 or not FAR(i) else None)
        i.sticker("psmoke", .34, .12, 110, lambda p: (p.fill((.94, .92, .86)), p.disc(20, 20, 15, (.78, .1, .08)), p.disc(20, 20, 11, W), p.rect(9, 18, 22, 4, INK), p.text("嚴禁煙火 熄火加油", 72, 14, 9, INK), p.text("STOP ENGINE", 72, 28, 8, (.6, .1, .1))), (0, .42, .2306), rough=.5)
    i.at()


@module("shutter_chain")   # the endless chain that lifts a shutter by hand: 2.2 long, from a wheel in its guard at the top, its middle at y 0
def shutter_chain(i): i.cyl(.11, .06, "gunmetal", (0, 1.45, .02), (0, 0, 90), 18, .008); i.box(.05, .20, .10, "zinc", (0, 1.45, -.05), bevel=0); n = 26 if not FAR(i) else 1; [([i.arc(.017, 0, 360, .0042, "steel_i", (0, -.62 + 2.04 * (k + .5) / n, z), (0, 0 if k % 2 else 90, 0), 8, 4) for k in range(n)] if n > 1 else i.rod((0, -.62, z), (0, 1.42, z), .010, "steel_i", 4, 0)) for z in (-.055, .085)]; [i.arc(.017, 0, 360, .0042, "steel_i", (0, -.62 - .055 * math.sin(a), .015 + .07 * math.cos(a)), (0, 90 * (k % 2), 0), 8, 4) for k, a in enumerate(np.linspace(.3, 2.84, 6))] if n > 1 else None; i.box(.012, .07, .05, "zinc", (-.02, .12, -.08), bevel=0)


@module("supply_box")   # relief dropped by parachute: a green case .9 x .6 x .6 in its harness, the canopy fallen over the back
def supply_box(i): i.box(.86, .50, .56, "olive", (0, .27, 0), bevel=.03, segs=2); i.box(.88, .06, .58, "olive", (0, .50, 0), bevel=.02, segs=1); [i.box(.055, .56, .60, "webbing" if "webbing" in M else "canvas_i" if "canvas_i" in M else "rope", (x, .272, 0), bevel=.004, segs=1) for x in (-.26, .26)]; [i.box(.09, .05, .012, "steel_i", (x, .40, .305), bevel=.004, segs=1) for x in (-.26, .26)]; [i.box(.80, .02, .05, "ply", (0, .012, z), bevel=0) for z in (-.2, .2)]; i.sticker("relief", .40, .20, 150, lambda p: (p.fill((.17, .21, .11)), p.text("救 濟 物 資", 75, 22, 25, W), p.text("RELIEF – 行政院災防中心", 75, 48, 10, (.95, .80, .2))), (0, .27, .2806), rough=.7); g = np.random.default_rng(12); [i.blob(g.uniform(.5, .8), g.uniform(.10, .16), g.uniform(.35, .55), "vermil" if k % 3 == 1 else "white", (g.uniform(-.35, .35), .05 + .02 * k, -.52 - g.uniform(0, .35)), (g.uniform(-10, 10), g.uniform(0, 180), 0), 2.2, .035, k + 3, 12, 6) for k in range(5 if not FAR(i) else 2)]; i.blob(.7, .05, .5, "white", (.1, .545, -.14), (0, 20, 0), 2.6, .02, 9, 14, 5); [i.tube([(x, .53, -.05), (x * 1.5, .56, -.26), (x * 1.2, .18, -.50)], .006, "white", 4) for x in (-.3, -.1, .12, .3)]


@module("stash_box")   # somebody's hidden box: a storage crate of clear plastic taped shut, a blanket and a bag on it: .6 x .45 x .4
def stash_box(i): i.box(.56, .30, .38, "teal", (0, .155, 0), bevel=.02, segs=1); i.box(.60, .035, .42, "blue", (0, .320, 0), bevel=.012, segs=1); [i.box(.09, .06, .022, "white", (x, .29, .205), bevel=.004, segs=1) for x in (-.2, .2)]; i.box(.062, .33, .392, "ply_y", (.02, .175, 0), bevel=0); i.blob(.42, .085, .32, "vermil", (-.05, .375, 0), (0, 12, 0), 4.0, .012, 4, 14, 6); i.blob(.24, .12, .20, "black", (.16, .39, .04), (0, -20, 8), 2.6, .02, 6, 10, 6); i.sticker("stash", .26, .12, 100, lambda p: (p.fill((.92, .90, .84)), p.text("不要動!", 50, 15, 19, (.7, .06, .05)), p.text("阿寶的 – 會回來拿", 50, 35, 10, INK)), (-.10, .16, .1916), (0, 0, -4), .8)


@module("plank_nailed")   # a rough board nailed over something, 1 long x .17 x .035, its middle at 0, nails at both ends
def plank_nailed(i): i.box(1.0, .165, .032, "ply", (0, 0, 0), bevel=.004, segs=1); [i.box(1.001, .004, .0335, "wood_dark_i" if "wood_dark_i" in M else "walnut", (0, y, 0), bevel=0) for y in (-.045, .010, .052)]; [i.cyl(.0065, .008, "steel_i", (sx * (.46 - .05 * (k % 2)), -.05 + .05 * k, .018), (90, 0, 0), 6, 0) for sx in (-1, 1) for k in range(3)]; i.blob(.05, .03, .034, "walnut", (.17, -.02, .0005), nu=8, nv=5)


@module("truck_panel")   # the switches at a rubbish truck's back for its music and its press: .35 x .30 x .08, its middle at y 0
def truck_panel(i): i.box(.35, .30, .06, "gunmetal", (0, 0, 0), bevel=.012, segs=1); i.sticker("tpan", .31, .07, 130, lambda p: (p.fill((.93, .77, .12)), p.text("音樂  給愛麗絲", 65, 15, 14, INK)), (0, .10, .0306), rough=.5); [(i.cyl(.017, .010, "steel_i", (x, -.005, .034), (90, 0, 0), 12, .002), i.rod((x, -.005, .036), (x, .012 if k != 1 else -.022, .062), .005, "steel_i", 6, 0), i.cyl(.008, .008, m, (x, .045, .033), (90, 0, 0), 9, 0)) for k, (x, m) in enumerate(((-.10, "green"), (0, "red"), (.10, "amber_i" if "amber_i" in M else "yellow")))]; i.cyl(.034, .026, "red", (.08, -.09, .044), (90, 0, 0), 16, .006); i.sticker("tstop", .13, .04, 60, lambda p: (p.fill((.75, .1, .08)), p.text("緊急停止", 30, 9, 11, W)), (-.055, -.09, .0306), rough=.5)


@module("map_spread")   # a road map of Taiwan unfolded on a counter, routes and notes in red pencil, a cup on its corner: .42 x .31 lying
def map_spread(i):
    def paint(p):
        p.fill((.62, .76, .82)); isle = [(.60, .05), (.70, .10), (.72, .20), (.64, .40), (.58, .60), (.50, .80), (.44, .93), (.40, .95), (.38, .84), (.30, .70), (.28, .52), (.34, .34), (.44, .18), (.54, .08)]
        p.c.move_to(isle[0][0] * 260, isle[0][1] * 190); [p.c.line_to(x * 260, y * 190) for x, y in isle[1:]]; p.c.close_path(); p.c.set_source_rgb(.86, .89, .72); p.c.fill()
        [p.line([(x * 260, y * 190) for x, y in q], c, w) for q, c, w in (([(.60, .09), (.48, .20), (.38, .36), (.33, .55), (.37, .74), (.42, .88)], (.85, .45, .12), 2.2), ([(.62, .10), (.67, .20), (.60, .42), (.54, .62), (.47, .82)], (.75, .62, .25), 1.6), ([(.36, .44), (.60, .44)], (.75, .62, .25), 1.2))]; [p.line([(k * 65, 0), (k * 65, 190)], (.50, .64, .70), 1) for k in range(1, 4)]; p.line([(0, 95), (260, 95)], (.50, .64, .70), 1)
        [p.text(t, x * 260, y * 190, 9, INK) for t, x, y in (("台北", .51, .13), ("基隆", .74, .08), ("淡水", .43, .08), ("台中", .24, .36), ("台南", .20, .68), ("高雄", .26, .84), ("花蓮", .74, .42))]; p.text("台灣全島公路圖", 46, 14, 11, (.1, .2, .4)); p.line([(150, 24), (166, 14), (186, 12), (200, 30), (188, 38)], (.85, .08, .06), 2.4); p.disc(154, 26, 5, (.85, .08, .06)); p.disc(154, 26, 3, (.86, .89, .72)); p.line([(100, 60), (110, 72)], (.85, .08, .06), 2.4); p.line([(110, 60), (100, 72)], (.85, .08, .06), 2.4)
    i.box(.42, .0015, .31, "paper", (0, .0040, 0), bevel=0); i.box(.21, .0015, .31, "paper", (-.105, .0070, 0), (0, 0, -1.6), 0); i.sticker("mapsp", .415, .305, 260, paint, (0, .0099, 0), (-90, 0, 0), .8); i.rod((.09, .016, .09), (.19, .016, .02), .0045, "vermil", 6, 0); i.lathe([(0, .010), (.034, .010), (.041, .085), (.037, .085), (.031, .016), (0, .016)], "porc_w", (-.16, 0, -.10), seg=18); i.cyl(.034, .002, "walnut", (-.16, .07, -.10), seg=14, bevel=0)


@module("dash_car")   # a dashboard, its driver's side at -x, the face to +z: 1.42 x .42 x .5; vents, a screen, the gear stick, a cup of milk tea
def dash_car(i):
    i.slab([(-.26, .30), (-.25, .345), (.08, .355), (.17, .335), (.215, .285), (.205, .235), (.175, .13), (.10, .02), (-.26, .02)], 1.42, "black", bevel=.022, segs=2); i.box(1.36, .012, .012, "steel_i", (0, .232, .204), bevel=.003, segs=1)
    i.slab([(-.04, .34), (.0, .405), (.09, .432), (.178, .424), (.180, .412), (.09, .418), (.02, .392), (.0, .34)], .37, "black", c=(-.36, 0, 0), bevel=.004, segs=1); [i.slab([(-.04, .33), (.175, .325), (.180, .420), (.09, .428), (.0, .402)], .014, "black", c=(-.36 + s * .178, 0, 0), bevel=.004, segs=1) for s in (-1, 1)]   # a hood over the clocks, open to the driver
    def clock(p):
        p.fill((.02, .02, .025))
        for cx, top, m in ((42, 9, 160), (138, 9, 8)): p.disc(cx, 32, 27, (.16, .17, .19)); p.disc(cx, 32, 25.5, (.03, .03, .035)); [p.line([(cx + 25 * math.cos(a), 32 + 25 * math.sin(a)), (cx + (20 if k % 2 == 0 else 22) * math.cos(a), 32 + (20 if k % 2 == 0 else 22) * math.sin(a))], W, 1.4 if k % 2 == 0 else .8) for k, a in enumerate(np.linspace(2.45, 6.97, top * 2 - 1))]; p.line([(cx, 32), (cx + 19 * math.cos(2.45), 32 + 19 * math.sin(2.45))], (.95, .25, .10), 2); p.disc(cx, 32, 3.5, (.2, .2, .22)); p.text("km/h" if m > 100 else "x1000", cx, 46, 6, (.8, .82, .85))
        [p.disc(90 + dx, 12 + dy, 2.6, c) for dx, dy, c in ((-8, 0, (.9, .15, .1)), (0, 0, (.95, .6, .1)), (8, 0, (.9, .15, .1)), (-8, 9, (.95, .6, .1)), (0, 9, (.2, .7, .3)))]; p.rect(76, 32, 28, 14, (.18, .24, .20)); p.text("P", 90, 39, 11, (.75, .95, .8))
    i.box(.345, .092, .006, "black", (-.36, .376, .118), (-24, 0, 0), 0); i.sticker("clock", .305, .088, 180, clock, (-.36, .3774, .1216), (-24, 0, 0), .15)
    i.box(.30, .165, .022, "black", (0, .388, .150), (-12, 0, 0), .010, 1); i.box(.275, .135, .004, "screen_off" if "screen_off" in M else "inside", (0, .3902, .1625), (-12, 0, 0), 0)
    for x in (-.63, -.075, .075, .63): i.box(.13, .062, .014, "steel_i", (x, .280, .212), (12, 0, 0), .004, 1); i.box(.118, .050, .016, "inside", (x, .280, .213), (12, 0, 0), 0); [i.box(.118, .004, .012, "gunmetal", (x, .262 + k * .012, .2195 - k * .002), (-20, 0, 0), 0) for k in range(4)]
    [(i.cyl(.022, .020, "gunmetal", (x, .190, .205), (76, 0, 0), 16, .004), i.box(.003, .014, .004, "white", (x, .200, .2165), (-14, 0, 0), 0)) for x in (-.085, 0, .085)]; [i.box(.026, .014, .008, "gunmetal", (-.09 + k * .036, .148, .192), (-14, 0, 0), .002, 1) for k in range(6)]; i.box(.010, .010, .006, "red", (0, .218, .2135), bevel=0)
    i.box(.44, .125, .012, "gunmetal", (.42, .155, .1905), (-14, 0, 0), .006, 1); i.box(.10, .018, .012, "black", (.42, .200, .2045), (-14, 0, 0), .003, 1); i.cyl(.015, .012, "steel_i", (-.215, .160, .192), (76, 0, 0), 12, .002); i.box(.014, .030, .004, "steel_i", (-.215, .150, .202), (-14, 0, 30), 0); i.box(.030, .045, .010, "teal", (-.215, .105, .200), (0, 0, 8), .004, 1)
    i.slab([(.10, -.06), (.10, .14), (.24, .10), (.80, .06), (.86, .02), (.86, -.06)], .22, "gunmetal", bevel=.015, segs=1); i.box(.10, .008, .15, "inside", (-.02, .100, .315), (4, 0, 0), 0); i.rod((-.02, .09, .32), (-.02, .22, .335), .009, "steel_i", 8, 0); i.blob(.050, .062, .056, "black", (-.02, .235, .338), p=2.6, nu=12, nv=7)
    i.lathe([(0, 0), (.032, 0), (.043, .145), (.045, .150), (0, .150)], "ply_y", (.055, .06, .46), seg=20); i.cyl(.0452, .003, "paper", (.055, .212, .46), seg=20, bevel=0); i.rod((.060, .15, .455), (.074, .285, .440), .006, "vermil", 8, 0); [i.blob(.012, .012, .012, "black", (.055 + .031 * math.cos(a), .075 + .012 * (k % 3), .46 + .031 * math.sin(a)), nu=6, nv=4) for k, a in enumerate(np.linspace(0, 5.8, 14))] if not FAR(i) else None
    i.box(.205, .075, .115, "teal", (.44, .388, .02), (0, 12, 0), .008, 1); i.blob(.09, .055, .025, "white", (.44, .445, .02), (0, 30, 0), 2.2, .008, 3, 9, 5); i.box(.17, .004, .10, "white", (.02, .3475, -.16), (0, -6, 0), 0); i.sticker("parkno", .19, .055, 130, lambda p: (p.fill((.10, .26, .55)), p.text("臨停 0932-417-208", 65, 18, 12, W)), (-.10, .376, -.10), (-60, 180, 0), .4); i.box(.19, .055, .005, "blue", (-.10, .376, -.0965), (60, 0, 0), 0)


@module("wheel_car")   # a steering wheel, its middle at 0, the face to +z: .38 across
def wheel_car(i): i.arc(.176, 0, 360, .0145, "black", (0, 0, 0), (0, 0, 0), 40 if not FAR(i) else 18, 9 if not FAR(i) else 5); i.blob(.145, .125, .055, "gunmetal", (0, -.005, -.004), p=3.0, nu=18, nv=9); [i.box(.085, .032, .020, "gunmetal", (s * .118, .012, -.004), (0, 0, s * -6), .008, 2) for s in (-1, 1)]; i.box(.040, .090, .018, "gunmetal", (0, -.108, -.004), bevel=.008, segs=2); [i.box(.030, .014, .010, "black", (s * .100, .014, .010), (0, 0, s * -6), .003, 1) for s in (-1, 1)]; i.blob(.050, .030, .008, "steel_i", (0, .008, .022), p=2.4, nu=12, nv=5); i.rod((0, 0, -.16), (0, 0, -.01), .034, "black", 12, .004); [i.tube([(s * .03, .01, -.06), (s * .14, .035, -.055), (s * .185, .045, -.05)], .008, "black", 6) for s in (-1, 1)]


@module("lockbar")   # a shutter's foot: a steel bar 1 long with a rubber lip, its lock in the middle; its foot at y 0
def lockbar(i): i.box(1.0, .085, .050, "zinc", (0, .055, 0), bevel=.006, segs=1); i.box(1.0, .014, .030, "black", (0, .006, 0), bevel=0); i.box(1.0, .012, .058, "zinc", (0, .030, 0), bevel=0)


@module("push_bar")   # the bar one pushes to get out, for a door's inside: .8 wide, .07 off the door, its middle at y 0; 推 PUSH
def push_bar(i): [i.box(.07, .16, .045, "gunmetal", (s * .37, 0, .022), bevel=.006, segs=1) for s in (-1, 1)]; i.box(.70, .055, .035, "steel_i", (0, 0, .062), bevel=.010, segs=2); i.box(.72, .070, .012, "gunmetal", (0, 0, .010), bevel=0); i.sticker("pushb", .22, .045, 90, lambda p: (p.fill((.05, .40, .20)), p.text("推 PUSH", 45, 9, 13, W)), (0, 0, .0801), rough=.4)


@module("crate_battery")   # the lorry battery's red crate on a pallet, a white band with 電瓶: 1.2 x .92 x 1.0
def crate_battery(i):
    [i.box(1.2, .022, .13, "ply", (0, .108, -.43 + k * .172), bevel=.003, segs=1) for k in range(6)]; [i.box(1.2, .078, .09, "ply_y", (0, .055, z), bevel=0) for z in (-.44, 0, .44)]
    i.box(.96, .76, .81, "inside", (0, .52, 0), bevel=0); [i.box(1.0, .148, .022, "red_metal", (0, .200 + k * .160, s * .414), bevel=.004, segs=1) for s in (-1, 1) for k in range(5)]; [i.box(.022, .148, .81, "red_metal", (s * .489, .200 + k * .160, 0), bevel=.004, segs=1) for s in (-1, 1) for k in range(5)]; [i.box(1.0, .024, .160, "red_metal", (0, .918, -.336 + k * .168), bevel=.004, segs=1) for k in range(5)]
    [i.box(.07, .80, .016, "red_metal", (x, .52, s * .433), bevel=.003, segs=1) for x in (-.44, .44) for s in (-1, 1)]; [i.box(.76, .19, .004, "white", (0, .60, s * .427), bevel=0) for s in (-1, 1)]; i.sticker("batt", .74, .175, 220, lambda p: (p.fill((.95, .94, .90)), p.text("電 瓶  24V", 80, 26, 27, (.12, .12, .14)), p.text("BATTERY", 178, 18, 13, (.7, .08, .06)), p.text("小心腐蝕", 178, 37, 12, (.12, .12, .14))), (0, .60, .4296), rough=.6); i.sticker("batt", .74, .175, 220, None, (0, .60, -.4296), (0, 180, 0), .6); [i.tube([(s * .50, .74, -.10), (s * .54, .70, -.05), (s * .54, .70, .05), (s * .50, .74, .10)], .011, "rope", 5) for s in (-1, 1)]


@module("phone_mount")   # a telephone lying on its side in a scooter's holder, on a stem over the handlebar: the screen .15 x .07, its middle at y .16, tilted back 25 degrees
def phone_mount(i): i.rod((0, 0, 0), (0, .10, -.012), .007, "gunmetal", 8, 0); i.blob(.026, .026, .026, "black", (0, .105, -.014), nu=9, nv=6); i.box(.10, .055, .014, "black", (0, .150, -.018), (-25, 0, 0), .004, 1); i.box(.168, .084, .010, "gunmetal", (0, .160, -.006), (-25, 0, 0), .004, 2); i.box(.155, .074, .002, "inside", (0, .1622, -.0012), (-25, 0, 0), 0); [i.box(.012, .095, .022, "black", (s * .050, .160, -.004), (-25, 0, 0), .003, 1) for s in (-1, 1)]


@module("door_fire")   # a shop's back way out: a grey steel fire door in its frame, 1.0 x 2.1 (the frame 1.12 x 2.16), on a wall behind (z 0): wired glass, a closer, a kick plate; its middle at x 0
def door_fire(i): [i.box(.07, 2.16, .11, "grey_dark", (s * .535, 1.08, .055), bevel=.006, segs=1) for s in (-1, 1)]; i.box(1.14, .07, .11, "grey_dark", (0, 2.135, .055), bevel=.006, segs=1); i.box(1.0, 2.09, .045, "tint_door" if "tint_door" in M else "grey", (0, 1.05, .055), bevel=.004, segs=1); i.box(.88, .22, .006, "steel_i", (0, .16, .080), bevel=.002, segs=1); i.box(.20, .62, .012, "grey_dark", (.24, 1.55, .080), bevel=.004, segs=1); i.box(.15, .56, .006, "glass_dark" if "glass_dark" in M else "inside", (.24, 1.55, .086), bevel=0); [i.strip((.17 + k * .05, 1.27, .0895), (.17 + k * .05, 1.83, .0895), .002, "zinc") for k in range(4)] if FAR(i) else [i.box(.0025, .56, .001, "zinc", (.18 + k * .04, 1.55, .0895), bevel=0) for k in range(4)] + [i.box(.15, .0025, .001, "zinc", (.24, 1.32 + k * .092, .0895), bevel=0) for k in range(6)]; i.box(.24, .06, .055, "zinc", (-.30, 2.0, .100), bevel=.008, segs=1); i.rod((-.22, 2.03, .115), (.05, 2.08, .135), .009, "zinc", 6, 0); [i.cyl(.013, .12, "zinc", (-.497, y, .085), seg=8, bevel=0) for y in (.35, 1.05, 1.8)]; i.sticker("fired", .34, .10, 120, lambda p: (p.fill((.94, .92, .86)), p.text("安全門 請保持淨空", 60, 11, 12, (.7, .08, .06)), p.text("KEEP CLEAR", 60, 26, 9, INK)), (-.18, 1.55, .0786), rough=.5)


@module("rod_rack")   # a tackle shop's wall: fishing rods upright in a rack, a board of lures and floats, reels on a shelf: 2.4 x 2.2, the wall behind at z 0
def rod_rack(i):
    i.box(2.4, .10, .16, "ply", (0, .20, .08), bevel=.004, segs=1); i.box(2.4, .05, .10, "ply", (0, 1.30, .05), bevel=.004, segs=1); g = np.random.default_rng(33)
    for k in range(13 if not FAR(i) else 6): x = -1.12 + k * (.105 if not FAR(i) else .23); m = ("black", "teal", "red", "blue", "gunmetal")[k % 5]; h = 1.95 + g.uniform(-.25, .25); i.rod((x, .25, .10), (x + g.uniform(-.01, .01), h, .07), .0085, m, 5, 0, .003); i.rod((x, .25, .10), (x, .58, .095), .014, "ply_y" if k % 3 else "black", 6, 0); (i.cyl(.026, .03, "steel_i", (x, .66, .135), (90, 0, 0), 9, .004) if k % 2 == 0 and not FAR(i) else None)
    i.box(.92, .86, .016, "white", (.70, 1.02 + .55, .010), bevel=.003, segs=1); [i.blob(.052, .020, .010, ("red", "yellow", "teal", "orange", "blue")[int(g.integers(5))], (.33 + c * .105, 1.24 + r * .12, .026), (0, 0, float(g.uniform(-14, 14))), 2.2, nu=7, nv=4) for r in range(6) for c in range(8)] if not FAR(i) else None
    i.box(.92, .03, .26, "ply", (.70, .92, .13), bevel=.003, segs=1); [(i.box(.13, .10, .11, ("blue", "red_metal", "white")[k % 3], (.32 + k * .155, .985, .12), (0, k * 5 - 12, 0), .003, 1)) for k in range(6)]; i.sticker("tackle", .86, .15, 200, lambda p: (p.fill((.10, .30, .55)), p.text("釣具・活餌・冰塊", 100, 18, 21, W)), (.70, 2.09, .012), rough=.5)


@module("chandler_goods")   # a ship chandler's corner: coils of rope, a chain, an anchor, buoys on a rail, fenders: 2.4 x 1.9 x .9, the wall behind at z 0
def chandler_goods(i):
    n = 5 if not FAR(i) else 2; [[i.arc(.25 - (k % 2) * .02, 0, 360, .032 * 5 / n, m, (x, .035 + k * .055 * 5 / n, .42), (90, 0, 0), 18 if not FAR(i) else 9, 6 if not FAR(i) else 4) for k in range(n)] for x, m in ((-.90, "rope"), (-.32, "blue"))]; [i.arc(.17, 0, 360, .026, "orange", (-.60, .33 + k * .045, .40), (84, 20 * k, 0), 16, 5) for k in range(3)]
    i.rod((.62, .14, .30), (.50, 1.02, .08), .026, "gunmetal", 8, 0); i.arc(.27, 195, 345, .030, "gunmetal", (.625, .40, .305), (-14, 0, -7), 14, 6); [i.box(.13, .02, .11, "gunmetal", (.625 + s * .27, .345 - .02, .30), (0, 0, s * 38), .004, 1) for s in (-1, 1)]; i.arc(.055, 0, 360, .012, "steel_i", (.495, 1.07, .07), (0, 0, 0), 12, 5); i.rod((.36, .92, .12), (.66, .96, .08), .018, "gunmetal", 7, 0)
    i.rod((-1.15, 1.80, .10), (1.15, 1.80, .10), .018, "steel_i", 7, 0); [i.box(.03, .05, .12, "steel_i", (x, 1.80, .06), bevel=0) for x in (-1.1, 0, 1.1)]
    for k, (x, m, q, h) in enumerate(((-1.0, "vermil", .13, .26), (-.68, "white", .10, .40), (-.40, "white", .10, .40), (-.08, "vermil", .13, .26), (.24, "yellow", .12, .24), (.52, "blue", .09, .42), (.78, "blue", .09, .42), (1.03, "vermil", .13, .26))): i.rod((x, 1.79, .10), (x, 1.66, .13), .006, "rope", 4, 0); i.blob(q * 2, h, q * 2, m, (x, 1.66 - h / 2, .14), p=2.4, nu=12 if not FAR(i) else 6, nv=8 if not FAR(i) else 4)
    [i.tube([(1.0 + .06 * math.cos(a) * (1 + .1 * k), .02 + k * .03, .45 + .16 * math.sin(a)) for a in np.linspace(0, 6.28, 10)], .013, "gunmetal", 5) for k in range(4 if not FAR(i) else 1)]


@module("massage_chair")   # a foot massage's reclining chair with its stool and basin: .85 x 1.05 x 1.9, the sitter faces +z
def massage_chair(i): i.box(.62, .20, .62, "cloth_wine" if "cloth_wine" in M else "bag_r", (0, .36, -.25), bevel=.05, segs=2); i.box(.62, .74, .18, "cloth_wine" if "cloth_wine" in M else "bag_r", (0, .72, -.62), (-24, 0, 0), .06, 2); i.box(.46, .16, .10, "white", (0, .98, -.66), (-24, 0, 0), .03, 2); [i.box(.13, .30, .74, "walnut", (s * .37, .42, -.28), bevel=.03, segs=1) for s in (-1, 1)]; [i.box(.15, .03, .52, "cloth_wine" if "cloth_wine" in M else "bag_r", (s * .37, .585, -.24), bevel=.012, segs=1) for s in (-1, 1)]; i.box(.60, .24, .10, "walnut", (0, .16, -.02), bevel=.01, segs=1); i.box(.50, .30, .40, "cloth_wine" if "cloth_wine" in M else "bag_r", (0, .16, .38), bevel=.05, segs=2); i.blob(.44, .03, .34, "white", (0, .325, .38), p=4, nu=14, nv=5); i.lathe([(0, .012), (.17, .012), (.215, .17), (.225, .175), (.205, .18), (.165, .03), (0, .03)], "ply", (0, 0, .82), seg=20); i.cyl(.19, .004, "glass_dark" if "glass_dark" in M else "teal", (0, .11, .82), seg=20, bevel=0)


@module("trunk")   # a camphor-wood chest, brass at its corners and lock, a folded quilt and a tin on its lid: 1.14 x .66 (the lid) x .64
def trunk(i):
    i.box(1.10, .50, .60, "redwood" if "redwood" in M else "walnut", (0, .30, 0), bevel=.010, segs=2); i.box(1.14, .085, .64, "redwood" if "redwood" in M else "walnut", (0, .595, 0), bevel=.022, segs=2); i.box(1.06, .06, .56, "walnut", (0, .035, 0), bevel=.004, segs=1); [i.box(1.105, .012, .605, "walnut", (0, y, 0), bevel=0) for y in (.075, .535)]
    [i.box(.075, .11, .012, "brass", (sx * .518, y, .301), bevel=.004, segs=1) for sx in (-1, 1) for y in (.115, .485)]; [i.box(.012, .11, .075, "brass", (sx * .551, y, sz * .268), bevel=.004, segs=1) for sx in (-1, 1) for sz in (-1, 1) for y in (.115, .485)]; i.cyl(.082, .010, "brass", (0, .455, .302), (90, 0, 0), 28, .004); i.box(.045, .10, .018, "brass", (0, .505, .306), bevel=.006, segs=1); i.box(.055, .045, .030, "brass", (0, .425, .318), bevel=.010, segs=2)
    [(i.box(.010, .035, .16, "brass", (s * .553, .36, 0), bevel=.003, segs=1), i.tube([(s * .558, .36, -.055), (s * .585, .32, -.05), (s * .588, .30, 0), (s * .585, .32, .05), (s * .558, .36, .055)], .008, "brass", 6)) for s in (-1, 1)]; [i.box(.30, .34, .006, "walnut", (x, .30, .302), bevel=.004, segs=1) for x in (-.30, .30)]
    [i.blob(.52 - k * .02, .036, .40 - k * .015, "vermil" if k % 2 else "white", (-.22, .655 + k * .028, 0), (0, 4 + k * 2, 0), 6.0, .004, 7 + k, 14, 6) for k in range(3 if not FAR(i) else 1)]; i.lathe([(0, 0), (.075, 0), (.078, .01), (.078, .10), (.074, .11), (0, .112)], "blue", (.33, .638, .06), seg=22)


@module("box_police")   # what a patrol's scooter carried: a white hard case, 警察, its lid ajar, a helmet on it, a baton beside: 1.05 x .62 x .66
def box_police(i): i.box(.74, .36, .52, "white", (-.10, .20, 0), bevel=.030, segs=2); i.box(.755, .085, .535, "white", (-.10, .425, -.02), (-7, 0, 0), .028, 2); [i.box(.09, .06, .022, "black", (-.10 + x, .375, .262), bevel=.005, segs=1) for x in (-.22, .22)]; i.box(.745, .035, .525, "blue", (-.10, .285, 0), bevel=0); i.box(.745, .014, .5255, "red", (-.10, .258, 0), bevel=0); i.sticker("polc", .34, .13, 130, lambda p: (p.fill(W), p.text("警 察", 65, 15, 23, (.08, .20, .52)), p.text("POLICE 信義分局", 65, 38, 11, (.08, .20, .52))), (-.10, .165, .2610), rough=.4); [i.box(.70, .02, .05, "black", (-.10, .010, z), bevel=0) for z in (-.18, .18)]; i.blob(.25, .20, .28, "white", (-.20, .555, -.02), p=2.3, nu=18, nv=11); i.blob(.256, .035, .286, "blue", (-.20, .535, -.02), p=2.3, nu=18, nv=4); i.box(.19, .085, .03, "clear" if "clear" in M else "black", (-.20, .53, .118), (-14, 0, 0), .012, 1); i.rod((.36, .025, -.22), (.42, .025, .30), .018, "black", 10, .006); i.rod((.375, .025, -.09), (.47, .025, -.105), .014, "black", 8, .004); i.box(.16, .19, .07, "black", (.36, .10, -.22), (0, 20, 8), .015, 1); i.rod((.32, .19, -.22), (.30, .33, -.23), .006, "black", 6, 0)


@module("stash_tarp")   # what the gang hid under a striped sheet: crates, a sports bag, a bat: 1.2 x .62 x .92
def stash_tarp(i):
    [i.box(.50, .28, .36, m, (x, .14, z), (0, r, 0), .006, 1) for x, z, m, r in ((-.28, -.18, "blue", 3), (.26, -.16, "red", -4), (.22, .22, "card", 6))]; i.blob(.50, .24, .30, "black", (-.30, .13, .26), (0, 14, 0), 3.0, .012, 3, 14, 8); i.rod((-.48, .22, .30), (-.12, .22, .38), .012, "black", 6, 0)
    i.blob(1.20, .44, .66, "blue", (0, .165, -.13), p=5.0, rough=.012, seed=6, nu=26 if not FAR(i) else 12, nv=9); [(i.blob(.115, .452, .672, "white", (x, .165, -.13), p=5.0, rough=.006, seed=8, nu=14 if not FAR(i) else 8, nv=9 if not FAR(i) else 5), i.blob(.115, .449, .670, "vermil", (x + .118, .165, -.13), p=5.0, rough=.006, seed=9, nu=14 if not FAR(i) else 8, nv=9 if not FAR(i) else 5)) for x in (-.46, -.12, .22)]
    [i.tube([(x, .10, -.47), (x, .38, -.42), (x + .01, .398, -.10), (x, .37, .18), (x, .20, .215)], .007, "rope", 5) for x in (-.30, .40)]; i.rod((-.10, .418, .10), (.50, .425, -.12), .018, "ply", 10, .004, .030); i.rod((-.10, .418, .10), (.02, .42, .055), .019, "black", 10, .002)


@module("lift_call")   # a lift's call plate: steel, .11 x .30, a ring round each of two buttons, up and down (the lit ring is the game's); its middle at y 0, the wall behind at z 0
def lift_call(i): i.box(.110, .300, .010, "steel_i", (0, 0, .005), bevel=.003, segs=1); [i.sticker("lifta%d" % k, .040, .040, 34, (lambda up: lambda p: (p.fill((.16, .17, .18)), [p.line([(17, 10 if up else 24), (9, 22 if up else 12)], W, 3), p.line([(17, 10 if up else 24), (25, 22 if up else 12)], W, 3)]))(k == 0), (0, .062 - k * .100, .0106), rough=.3) for k in range(2)]; [i.arc(.030, 0, 360, .0035, "zinc", (0, .062 - k * .100, .010), (0, 0, 0), 22, 5) for k in range(2)]; [i.cyl(.005, .003, "zinc", (0, s * .135, .010), (90, 0, 0), 8, 0) for s in (-1, 1)]


@module("door_lever")   # a door's lever handle on its plate: .15 x .20, the wall behind at z -.02
def door_lever(i): i.box(.042, .200, .008, "steel_i", (.045, -.02, -.016), bevel=.004, segs=1); i.cyl(.013, .040, "steel_i", (.045, .012, .004), (90, 0, 0), 12, .001); i.box(.130, .018, .014, "steel_i", (-.010, .012, .022), bevel=.006, segs=2); i.cyl(.009, .006, "zinc", (.045, -.070, -.010), (90, 0, 0), 12, .001)


@module("hammer_claw")   # a shipwright's claw hammer, .36 long: the handle along y from 0, the head across at the top, its face to +z
def hammer_claw(i): i.box(.026, .30, .036, "wood", (0, .15, 0), bevel=.008, segs=2); i.box(.028, .10, .038, "wood_dark", (0, .05, 0), bevel=.009, segs=1); i.box(.032, .040, .060, "steel_i", (0, .315, .005), bevel=.005, segs=1); i.cyl(.018, .042, "steel_i", (0, .315, .055), (90, 0, 0), 14, .003); i.cyl(.021, .012, "zinc", (0, .315, .080), (90, 0, 0), 14, .002); [i.tube([(s * .008, .318, -.02), (s * .011, .322, -.055), (s * .015, .306, -.095)], .0075, "steel_i", 5, flat=.8) for s in (-1, 1)]


@module("band_blue")   # Penglai's blue band as it sits on a wrist: a soft ring about the y axis, a white stripe, its clasp
def band_blue(i): i.lathe([(.034, -.017), (.0375, -.017), (.0375, .017), (.034, .017), (.034, -.017)], "blue", seg=18); i.lathe([(.0372, -.0035), (.0381, -.0035), (.0381, .0035), (.0372, .0035)], "white", seg=18); i.box(.016, .030, .006, "white", (0, 0, .038), bevel=.002, segs=1)


def _lain(x, z):      # how high a blanket stands over somebody on their back, head towards +x
    g = lambda a, c, w: math.exp(-((a - c) / w) ** 2)
    torso = .205 * math.exp(-(z / .245) ** 4) * (1 / (1 + math.exp(-(x - .02) / .07))); hips = .17 * math.exp(-(z / .23) ** 4) * g(x, -.02, .20)
    legs = .125 * (g(z, .095, .075) + g(z, -.095, .075)) * (1 / (1 + math.exp((x - .05) / .06))); feet = .13 * (g(z, .11, .055) + g(z, -.11, .055)) * g(x, -.60, .075)
    return .02 + max(torso, hips, legs + feet * .9) + .0055 * math.sin(19 * x + 7 * z + 2 * math.sin(6 * z)) * (1 + 1.2 * g(x, -.25, .3)) + .004 * math.sin(31 * z - 9 * x)


@module("straps_bed")   # two webbing straps with their buckles, done up over that blanket
def straps_bed(i):
    for x, k in ((.34, .05), (-.24, -.07)):
        zs = np.linspace(-.44, .44, 8 if FAR(i) else 26); h = [_lain(x, max(-.405, min(.405, z))) + .012 - max(0, abs(z) - .405) * 5.5 for z in zs]; h = [max(h[max(0, a - 2):a + 3]) for a in range(len(h))]
        for d in ((0,) if FAR(i) else (-.020, -.010, 0, .010, .020)): i.tube([(x + d, y, z) for y, z in zip(h, zs)], .0062 if not FAR(i) else .02, "cloth_olive", 4)
        y = h[int((k + .44) / .88 * (len(h) - 1))]; i.box(.062, .012, .045, "steel", (x, y + .008, k), bevel=.003, segs=1)


@module("blanket_lie")   # a blanket over somebody who lies on their back in a cot, from the chest (+x) to over the feet: 1.42 x .30 x .86, hanging down both sides
def blanket_lie(i):
    import bmesh
    n, m = (14, 12) if FAR(i) else (52, 46); bm = bmesh.new(); top = _lain; g = lambda a, c, w: math.exp(-((a - c) / w) ** 2)
    V = []
    for a in range(n + 1):
        x = -.71 + 1.42 * a / n; row = []
        for b in range(m + 1):
            d = -.66 + 1.32 * b / m; k = abs(d) - .405
            if k <= 0: row.append(bm.verts.new((x + .006 * math.sin(11 * d), top(x, d), d)))
            else: q = math.copysign(1, d); row.append(bm.verts.new((x + .006 * math.sin(11 * d), top(x, q * .405) - k - .012 * math.sin(9 * x + q), q * (.410 + .014 * math.sin(13 * x + 2 * q) * min(1, k / .1)))))
        V.append(row)
    [bm.faces.new((V[a][b], V[a + 1][b], V[a + 1][b + 1], V[a][b + 1])) for a in range(n) for b in range(m)]
    i._keep(bm, "tint_cloth", 0, 1, 60)
    e = [(.70, top(.69, z) + .010, z) for z in np.linspace(-.40, .40, 5 if FAR(i) else 15)]; i.tube(e, .022, "cloth_white", 6)      # the sheet turned down over its edge
