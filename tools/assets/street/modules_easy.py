"""What the six easy errands and the five small jokes turn on (WP-215, checkpoint 0259). As modules.py: metres, the front to +z, foot at y 0."""
import math
import numpy as np
from modules import module, FAR, M, K, W, bar, frame4, hood, bulbs, body, heap, gas_one
from modules_coast import sheet
from modules_guests import _bowl, _rice, INK, RED, BLUE, PAPER, HAND
M.update({"van_blue": ((.05, .16, .34), .4, .1, (.30, .34, .40)), "tofu_dark": ((.30, .16, .045), .7, 0, None), "tofu_in": ((.72, .62, .42), .8, 0, None), "cabbage": ((.74, .72, .50), .45, 0, None), "oil_black": ((.055, .035, .016), .06, 0, None),
          "jar_brown": ((.085, .042, .022), .28, 0, (.20, .12, .08)), "jar_cloth": ((.60, .52, .38), .95, 0, None), "chilli": ((.60, .06, .02), .4, 0, None), "sash_red": ((.62, .02, .03), .6, 0, None), "tissue_box": ((.34, .52, .60), .6, 0, None),
          "roach": ((.085, .030, .012), .16, 0, (.20, .09, .05)), "roach_wing": ((.17, .070, .025), .12, 0, None), "iron_pot": ((.035, .034, .035), .55, .6, (.16, .12, .10)), "plush_y": ((.78, .50, .06), .95, 0, None), "plush_g": ((.10, .34, .10), .95, 0, None),
          "claw_pink": ((.78, .22, .40), .35, 0, None), "claw_teal": ((.10, .46, .48), .35, 0, None), "claw_lit": ((1.0, .72, .86), .5, 0, None), "claw_off": ((.055, .050, .060), .3, 0, None), "cake_gold": ((.62, .42, .10), .35, .3, None), "cake": ((.72, .50, .22), .7, 0, None),
          "dice_w": ((.86, .85, .80), .3, 0, None), "meg_white": ((.80, .80, .78), .4, 0, None), "meg_red": ((.66, .06, .05), .4, 0, None), "print_grey": ((.40, .37, .32), .9, 0, None), "copy_paper": ((.90, .90, .88), .85, 0, None)})
GOLD = (.86, .62, .20)


# ---- The Red Envelope
def _shufen(p):
    """A young woman on a scooter, laughing at whoever holds the camera; a print of the seventies, its colours gone warm."""
    p.fill((.80, .74, .58)); p.rect(0, 0, 80, 46, (.70, .80, .80)); p.poly([(0, 46), (18, 30), (34, 42), (56, 26), (80, 42), (80, 50), (0, 50)], (.42, .54, .38)); p.rect(0, 50, 80, 60, (.66, .58, .46))
    p.poly([(16, 84), (22, 66), (44, 66), (54, 74), (66, 72), (66, 84)], (.24, .50, .56)); [p.disc(x, 90, 9, (.12, .11, .10)) for x in (20, 63)]; [p.disc(x, 90, 4, (.66, .64, .58)) for x in (20, 63)]; p.line([(56, 72), (52, 52)], (.30, .30, .30), 3); p.line([(47, 52), (56, 51)], (.20, .20, .20), 3)
    p.poly([(28, 68), (30, 42), (45, 42), (47, 68)], (.90, .86, .80)); p.poly([(27, 68), (47, 66), (54, 80), (44, 84)], (.72, .24, .18)); p.line([(43, 46), (53, 53)], (.88, .68, .54), 5)
    p.disc(38, 30, 12.5, (.10, .07, .06)); p.rect(26, 28, 6, 20, (.10, .07, .06), 3); p.disc(39, 32, 9, (.90, .70, .56)); p.rect(30, 21, 18, 6, (.10, .07, .06), 3); [p.disc(x, 31, 1.1, INK) for x in (36, 43)]; p.disc(39.6, 36.4, 2.9, (.70, .16, .14)); p.rect(36.4, 33.6, 6.4, 1.8, (.96, .95, .92))


@module("photo_shufen")   # Shu-fen, in a small standing frame: .115 x .155
def photo_shufen(i):
    i.at(0, 0, 0, -12, 0, 0); i.box(.115, .155, .012, "wood_dark", (0, .078, 0), bevel=.003, segs=1); i.box(.098, .138, .002, "paper", (0, .078, .0066), bevel=0); i.sticker("shufen", .084, .118, 80, _shufen, (0, .078, .0080), (0, 0, 0), .25); i.at(); i.rod((0, .10, -.02), (0, .0, -.075), .003, "wood_dark", 5, 0)


@module("bowl_smallest")   # a very small bowl of rice before a picture, two sticks laid flat beside it
def bowl_smallest(i): _rice(i, 0, 0, 0, .034, "red", .22); [i.rod((.055 + k * .006, .003, -.05), (.057 + k * .006, .003, .06), .0016, "wood_dark", 5, 0) for k in (0, 1)]


@module("soup_door")   # a pot of soup left on a doorstep, a towel round it, a note on its lid
def soup_door(i):
    i.lathe([(.105, 0), (.122, .012), (.126, .135), (.130, .142), (.120, .146), (.05, .168), (0, .170)], "stainless", seg=26); i.lathe([(.016, .166), (.020, .186), (.012, .196), (0, .196)], "black", seg=12); [i.tube([(s * .122, .112, -.03), (s * .152, .116, -.026), (s * .152, .116, .026), (s * .122, .112, .03)], .006, "black", 6) for s in (-1, 1)]
    i.lathe([(.129, .02), (.137, .026), (.136, .074), (.129, .080)], "tint_cloth", seg=22); i.sticker("soupnote", .090, .060, 150, lambda p: (p.fill((.95, .93, .86)), p.text("For our son-in-law.", 75, 32, 13, BLUE), p.text("Too thin.", 75, 56, 13, BLUE), p.text("給女婿", 75, 82, 13, BLUE)), (0, .108, .1285), (0, 0, -3), .9)


# ---- Fix Your Window Screens
@module("van_screens")   # what the window-screen man carries on his van's roof, over .0 = the roof's top: a rack of frames, rolls of mesh, two horns, his board on each side
def van_screens(i):
    [i.box(1.36, .03, .04, "zinc", (0, .05, z), bevel=0) for z in (-1.1, -.2, .7)]; [i.box(.04, .03, 2.3, "zinc", (s * .64, .08, -.2), bevel=0) for s in (-1, 1)]
    for k in range(4): i.box(1.10, .022, 1.76, "alu", (-.04 + .02 * k, .112 + k * .026, -.30 + .03 * k), (0, (k * 7) % 5 - 2, 0), 0); i.box(1.02, .024, 1.68, "gunmetal", (-.04 + .02 * k, .112 + k * .026, -.30 + .03 * k), (0, (k * 7) % 5 - 2, 0), 0)
    [i.cyl(.055, 1.2, "gasgrey", (.40 + k * .115 - .3, .26, -.42), (90, 0, 0), 12, 0) for k in range(3)]
    for s in (-1, 1):   # the horns, before and behind
        i.at(s * .30, .20, .86, 0, 0 if s < 0 else 14, 0); i.lathe([(.035, -.16), (.045, -.05), (.075, .04), (.150, .12), (.156, .128), (.148, .128), (.070, .045), (0, .02)], "zinc", (0, 0, 0), (90, 0, 0), 20); i.box(.03, .16, .03, "gunmetal", (0, -.10, -.04), bevel=0); i.at()
    for s in (-1, 1):
        i.box(.018, .34, 1.70, "yellow", (s * .69, .20, -.2), bevel=.004, segs=1)
        i.sticker("van_board", 1.62, .30, 330, lambda p: (p.fill((.92, .76, .16)), p.text("修理紗窗 紗門 換玻璃", 165, 21, 27, (.68, .07, .05)), p.text("WINDOW SCREENS · SCREEN DOORS · GLASS", 165, 46, 12, (.10, .16, .46))), (s * .700, .20, -.2), (0, s * 90, 0), .5)


@module("screen_new")   # new wire in a window, 1.0 x 1.0 (scaled to it), a neat wooden bar across; its middle at 0, thin along z
def screen_new(i):   # (the wire itself is a see-through quad: SideScreens._wire)
    [i.box(1.0, .035, .02, "wood_pale", (0, s * .482, 0), bevel=.002, segs=1) for s in (-1, 1)]; [i.box(.035, .929, .02, "wood_pale", (s * .482, 0, 0), bevel=.002, segs=1) for s in (-1, 1)]; i.box(.93, .06, .035, "wood_pale", (0, -.05, .018), bevel=.003, segs=1)
    [i.cyl(.006, .004, "steel", (s * .44, -.05, .037), (90, 0, 0), 8, 0) for s in (-1, 1)]


# ---- Why They Avoid the Market
@module("cart_tofu")   # Auntie Kuei's: a deep pan of black oil over a wood fire, a rack of tofu, a jar of pickled cabbage, her board
def cart_tofu(i):
    body(i); frame4(i, 2.16, 1.14, .88, 2.20); hood(i, 2.5, 1.6, 2.18, "canvas_g", "cloth_white"); bulbs(i, 2.1, 2.04, .55, 3)
    i.lathe([(.10, -.05), (.22, -.02), (.300, .05), (.318, .085), (.306, .085), (.20, .0), (0, -.03)], "iron_pot", (-.42, .93, .12), seg=28); i.lathe([(.286, .052), (0, .054)], "oil_black", (-.42, .93, .12), seg=26); i.arc(.31, 200, 340, .009, "steel", (-.42, 1.03, .12), (90, 0, 0), 18, 5)
    g = np.random.default_rng(4); [i.box(.050, .026, .050, "tofu_dark", (-.42 + r * math.cos(a), .992, .12 + r * math.sin(a)), (0, a * 60, 0), .006, 1) for r, a in zip(g.uniform(.03, .23, 13), g.uniform(0, 6.28, 13))]
    [i.box(.50, .008, .34, "steel_pan", (.42, .895 + k * .085, .22), bevel=.002, segs=1) for k in range(2)]; [[i.box(.055, .040, .055, "tofu_in" if (a + b) % 5 else "tofu_dark", (.22 + a * .068, .922 + k * .085, .10 + b * .070), bevel=.005, segs=1) for a in range(7) for b in range(4)] for k in range(2)]
    i.lathe([(.075, 0), (.092, .02), (.094, .175)], "cabbage", (.86, .88, .16), seg=20); i.lathe([(.094, .175), (.080, .205), (.084, .210), (.084, .235), (0, .237)], "red", (.86, .88, .16), seg=20); [i.lathe([(.034, 0), (.038, .10), (.0, .10)], m, (-.90 + k * .11, .88, .38), seg=12) for k, m in enumerate(("chilli", "soup", "chilli"))]
    [i.box(.13, .05, .10, "paper", (.86, .905 + k * .012, -.24), (0, k * 3, 0), .004, 1) for k in range(4)]; i.rod((-.10, .99, .30), (.10, 1.02, .50), .006, "wood_pale", 6, 0); i.rod((-.10, .99, .32), (.12, 1.02, .50), .006, "wood_pale", 6, 0)
    i.box(.52, .30, .34, "iron_pot", (-.42, .36, .56), bevel=.01, segs=1); i.box(.40, .20, .02, "black", (-.42, .36, .735), bevel=0)   # the fire's door, open
    i.box(1.30, .36, .03, "vermil", (0, 1.86, .66), bevel=.004, segs=1); i.sticker("tofu_board", 1.26, .32, 270, lambda p: (p.fill((.66, .07, .05)), p.text("桂姨臭豆腐", 135, 26, 36, (.96, .82, .36)), p.text("AUNTIE KUEI · STINKY TOFU", 135, 56, 12, (.95, .92, .84))), (0, 1.86, .677), (0, 0, 0), .5)


@module("jar_tofu")   # the jar: brown stoneware older than he is, .46 high, a cloth tied over it, a red paper on its shoulder
def jar_tofu(i):
    i.lathe([(.105, 0), (.120, .008), (.185, .16), (.190, .23), (.165, .32), (.120, .375), (.115, .395), (.128, .410), (0, .412)], "jar_brown", seg=34); i.lathe([(.150, .330), (.140, .380), (.134, .418), (.10, .430), (0, .434)], "jar_cloth", seg=26); i.arc(.137, 0, 360, .006, "wood_pale", (0, .386, 0), (90, 0, 0), 24, 5)
    [i.box(.04, .11, .004, "jar_cloth", (math.cos(a) * .158, .305, math.sin(a) * .158), (0, 90 - math.degrees(a), 14), .001, 1) for a in np.arange(.2, 6.2, 1.02)]; i.sticker("jar_l", .080, .080, 90, lambda p: (p.fill((.66, .05, .04)), p.text("滷", 45, 47, 54, INK)), (0, .235, .1905), (-4, 0, 45), .7)


@module("tofu_open")   # the box he carries open: six pieces, cabbage, a stick
def tofu_open(i): i.slab([(-.075, 0), (.075, 0), (.092, .050), (-.092, .050)], .125, "paper", "z", bevel=0); g = np.random.default_rng(2); [i.box(.040, .032, .040, "tofu_dark", (-.050 + .046 * (k % 3), .058, -.026 + .046 * (k // 3)), (g.uniform(-8, 8), g.uniform(0, 40), 0), .005, 1) for k in range(6)]; i.blob(.060, .026, .080, "cabbage", (.062, .060, .0), rough=.004, seed=5, nu=14, nv=8); i.rod((-.03, .07, .02), (.02, .15, .09), .002, "wood_pale", 5, 0)


# ---- Vote for Number Three
def _hung(p):
    p.fill((.86, .92, .95)); p.rect(0, 0, 200, 42, (.05, .40, .34)); p.text("拜託! 拜託!", 100, 22, 30, (1, .95, .45)); p.disc(150, 92, 40, (.80, .08, .06)); p.text("3", 150, 94, 70, W)
    p.poly([(14, 238), (22, 150), (96, 150), (108, 238)], (.93, .93, .91)); p.poly([(56, 150), (64, 150), (66, 200), (55, 200)], (.74, .10, .08)); p.disc(60, 112, 31, (.87, .67, .52)); p.disc(60, 94, 30, (.09, .08, .08), 14); p.rect(36, 100, 48, 12, (.87, .67, .52)); [p.disc(x, 112, 2.6, INK) for x in (49, 71)]; [p.line([(x - 6, 104), (x + 6, 103)], INK, 3) for x in (49, 71)]; p.rect(47, 124, 26, 7, W, 3); p.line([(47, 124), (73, 124)], (.55, .20, .16), 2)
    p.poly([(94, 196), (112, 150), (128, 150), (124, 206)], (.93, .93, .91)); p.disc(119, 140, 17, (.87, .67, .52)); [p.line([(108 + k * 6, 128), (108 + k * 6, 142)], (.66, .46, .34), 1.6) for k in range(4)]
    p.poly([(14, 176), (30, 150), (104, 226), (92, 238)], (.70, .06, .05)); p.rect(0, 238, 200, 42, (.80, .08, .06)); p.text("里長候選人 洪金水", 100, 250, 19, W); p.text("HUNG CHIN-SHUI · FOR THE LANE", 100, 270, 10.5, (1, .93, .60))


@module("poster_three")   # number three, making a fist: .50 x .70, on a wall
def poster_three(i): i.box(.50, .70, .003, "paper", (0, 0, .0015), bevel=0); i.sticker("hung3", .50, .70, 200, _hung, (0, 0, .0036), (0, 0, 0), .45)


@module("sash_three")   # his sash: from the left shoulder to the right hip, "3" on the chest; round a body .34 wide, its middle at y 0 (z forward)
def sash_three(i):
    n = 40; P = []
    for k in range(n + 1):
        t = math.tau * k / n; x = .185 * math.sin(t); z = .128 * math.cos(t); P.append((x, .235 * math.sin(t) + .02, z))
    A = [(np.array(q) + np.array((.030, -.034, 0)), np.array(q) - np.array((.030, -.034, 0))) for q in P]
    for (a0, b0), (a1, b1) in zip(A, A[1:]): m = (a0 + a1) / 2; o = (m[0] * 1.6, 0, m[2] * 2.2); sheet(i, [tuple(a0), tuple(a1), tuple(b1), tuple(b0)], "sash_red", o)
    i.sticker("sash_l", .30, .070, 190, lambda p: (p.fill((.70, .05, .05)), p.text("3 號 洪金水", 95, 22, 27, (1, .90, .42))), (0, .02, .1335), (0, 0, 51.5), .6)


@module("megaphone")   # a loudhailer, held: its grip at 0, its mouth to -z
def megaphone(i): i.lathe([(.030, .09), (.034, .02), (.050, -.06), (.108, -.17), (.116, -.176), (.106, -.170), (.046, -.05), (0, -.02)], "meg_white", (0, .085, 0), (90, 0, 0), 24); i.arc(.114, 0, 360, .0055, "meg_red", (0, .085, -.174), (0, 0, 0), 26, 6); i.box(.030, .115, .040, "meg_red", (0, .0, .015), (10, 0, 0), .006, 1); i.box(.012, .035, .010, "black", (0, .035, -.012), bevel=.002, segs=1); i.cyl(.034, .03, "meg_red", (0, .085, .098), (90, 0, 0), 18, .003)


@module("ballot_box")   # the election: a tissue box with a slit, a pencil on a string, a pile of slips, an egg box to put them in
def ballot_box(i):
    i.box(.235, .105, .120, "tissue_box", (0, .0525, 0), bevel=.003, segs=1); i.box(.12, .001, .010, "black", (0, .1055, 0), bevel=0); i.sticker("ballot_l", .20, .078, 160, lambda p: (p.fill((.95, .94, .90)), p.text("投票箱", 80, 20, 24, INK), p.text("ELECTION · LANE A", 80, 46, 14, RED)), (0, .052, .0608), (0, 0, 0), .8)
    i.tube([(.117, .10, .02), (.16, .05, .06), (.20, .004, .05), (.25, .004, .09)], .0012, "wood_pale", 4); i.rod((.25, .005, .09), (.33, .005, .05), .0038, "vermil", 6, 0); [i.box(.075, .0012, .052, "copy_paper", (-.19 + .004 * k, .001 + k * .0013, .03 - .003 * k), (0, k * 9 - 14, 0), 0) for k in range(8)]


@module("lamp_box")   # the box at a street lamp's foot, its door open: a fuse board, two wires hanging out; its back at z 0
def lamp_box(i): i.box(.24, .38, .02, "gasgrey", (0, .25, .010), bevel=.002, segs=1); [i.box(.012, .38, .11, "gasgrey", (s * .114, .25, .055), bevel=.002, segs=1) for s in (-1, 1)]; [i.box(.24, .012, .11, "gasgrey", (0, .25 + s * .184, .055), bevel=.002, segs=1) for s in (-1, 1)]; i.box(.22, .36, .008, "gasgrey", (-.22, .25, .145), (0, -58, 0), .002, 1); i.box(.15, .17, .03, "cream", (0, .29, .035), bevel=.004, segs=1); [i.box(.018, .050, .022, "black", (-.05 + k * .034, .30, .055), bevel=.002, segs=1) for k in range(4)]; i.tube([(-.04, .20, .05), (-.03, .13, .09), (.02, .10, .13), (.01, .05, .16)], .004, "vermil", 5); i.tube([(.04, .20, .05), (.05, .15, .10), (.03, .08, .12), (.06, .04, .15)], .004, "blue", 5)


# ---- It Flies
@module("roach")   # an American cockroach, .046 long, its head to -z, its feet at y 0
def roach(i):
    i.blob(.022, .010, .038, "roach", (0, .0085, .002), p=2.4, nu=16, nv=8); i.blob(.017, .008, .012, "roach_wing", (0, .0105, -.016), p=2.6, nu=12, nv=6); i.blob(.010, .007, .008, "roach", (0, .0075, -.0235), nu=10, nv=6); [i.tube([(s * .003, .0085, -.026), (s * .010, .014, -.042), (s * .022, .012, -.060)], .00042, "roach", 4) for s in (-1, 1)]
    [i.tube([(s * .008, .006, z), (s * .020, .011, z + dz), (s * .029, .0004, z + dz * 2.1)], .00085, "roach", 4) for s in (-1, 1) for z, dz in ((-.012, -.006), (-.002, .003), (.008, .010))]; [i.rod((s * .004, .008, .020), (s * .008, .009, .029), .0007, "roach", 4, 0) for s in (-1, 1)]


@module("roach_wing")   # one wing of it, from its root at 0 out along +x
def roach_wing(i): i.blob(.036, .0009, .017, "roach_wing", (.018, 0, .004), (0, -10, 0), p=2.2, nu=14, nv=4)


@module("print_slipper")   # on a kitchen wall: the print of a slipper, and what was under it
def print_slipper(i):   # in bars, as its sole is ribbed; the wall is seen between them
    i.at(0, 0, 0, 0, 0, 14)
    for k in range(17):
        y = .118 - k * .0148; u = k / 16; w = .050 * math.sin(math.pi * min(1, (u + .055) * 1.55)) ** .55 if u < .42 else (.0385 - .006 * math.sin((u - .42) / .58 * math.pi) if u < .84 else .0385 * math.sqrt(max(.05, 1 - ((u - .84) / .19) ** 2)))
        i.box(w * 2, .0095, .0012, "print_grey", (.004 * math.sin(k * 2.2), y, .0008), bevel=0)
    i.blob(.034, .026, .0024, "roach", (.006, .050, .0012), (0, 0, 20), p=1.8, rough=.004, seed=5, nu=12, nv=5); i.blob(.012, .009, .002, "roach_wing", (.020, .034, .0014), (0, 0, 50), nu=8, nv=4); [i.rod((.006, .050, .002), (.006 + .032 * math.cos(q), .050 + .030 * math.sin(q), .002), .0009, "roach", 4, 0) for q in (.4, 1.9, 2.8, 4.1, 5.3)]
    i.at()


# ---- Dice for Sausages
@module("dice_bowl")   # a china bowl to roll in on its tray of red cloth, on a small folding table (its top at 0, its feet at -.70)
def dice_bowl(i): i.box(.44, .022, .44, "ply", (0, -.011, 0), bevel=.004, segs=1); [i.rod((s * .19, -.022, z), (s * .19, -.70, -z), .010, "gunmetal", 6, 0) for s in (-1, 1) for z in (-.18, .18)]; [i.rod((-.19, y, z), (.19, y, z), .007, "gunmetal", 5, 0) for y, z in ((-.62, .14), (-.62, -.14), (-.36, 0))]; i.box(.36, .018, .36, "wood_dark", (0, .009, 0), bevel=.004, segs=1); i.box(.32, .003, .32, "sash_red", (0, .0195, 0), bevel=0); _bowl(i, 0, .021, 0, .105, "porc_w", None, .5, "blue", 30)


@module("die")   # one die, .017: ones are red, as they are here
def die(i):
    i.box(.017, .017, .017, "dice_w", (0, 0, 0), bevel=.0022, segs=2); q = .0043; pips = {1: [(0, 0)], 6: [(-q, -q), (-q, 0), (-q, q), (q, -q), (q, 0), (q, q)], 2: [(-q, -q), (q, q)], 5: [(-q, -q), (-q, q), (q, -q), (q, q), (0, 0)], 3: [(-q, -q), (0, 0), (q, q)], 4: [(-q, -q), (-q, q), (q, -q), (q, q)]}
    for n, r, f in ((1, (0, 0, 0), lambda a, b: (a, .0086, b)), (6, (0, 0, 0), lambda a, b: (a, -.0086, b)), (2, (90, 0, 0), lambda a, b: (a, b, .0086)), (5, (90, 0, 0), lambda a, b: (a, b, -.0086)), (3, (0, 0, 90), lambda a, b: (.0086, a, b)), (4, (0, 0, 90), lambda a, b: (-.0086, a, b))): [i.cyl(.0024 if n == 1 else .0016, .0006, "vermil" if n in (1, 4) else "black", f(a, b), r, 8, 0) for a, b in pips[n]]


@module("sausage_board")   # over his grill: roll for it
def sausage_board(i): i.box(.95, .42, .02, "ply", (0, 0, 0), bevel=.003, segs=1); i.sticker("sausage_l", .92, .39, 260, lambda p: (p.fill((.96, .92, .80)), p.text("阿土香腸 十八啦!", 130, 34, 34, RED), p.text("ONE SAUSAGE, ONE TIN. OR ROLL FOR IT.", 130, 70, 13, INK), p.text("你贏 二支 · 我贏 一罐", 130, 94, 16, BLUE)), (0, 0, .0112), (0, 0, 0), .7)


# ---- The small jokes
@module("cakes_box")   # a flat gilt box of pineapple cakes, open, four gone; a card on its lid
def cakes_box(i):
    i.box(.30, .040, .20, "cake_gold", (0, .020, 0), bevel=.003, segs=1); i.box(.285, .002, .185, "paper", (0, .0405, 0), bevel=0); [i.box(.045, .024, .045, "cake" if k % 4 else "paper", (-.112 + (k % 5) * .056, .053, -.060 + (k // 5) * .060), (0, (k * 37) % 9 - 4, 0), .004, 1) for k in range(15) if k not in (3, 4, 9, 14)]
    i.at(0, .040, -.100, 72, 0, 0); i.box(.30, .010, .20, "cake_gold", (0, .0, -.10), bevel=.003, segs=1); i.sticker("cakecard", .19, .11, 150, lambda p: (p.fill((.97, .95, .90)), p.text("Thank you for", 75, 24, 17, BLUE), p.text("the night shift!", 75, 45, 17, BLUE), p.text("大夜班辛苦了", 75, 68, 13, BLUE)), (0, .0058, -.10), (-90, 0, 0), .8); i.at()


@module("pop_cart")   # the popped-rice man's: a two-wheeled cart, a gas ring under where the pot hangs (at .0, .92, .10), sacks, a wire basket as long as a man's leg to catch it
def pop_cart(i):
    i.box(1.30, .05, .74, "ply", (0, .55, -.10), bevel=.004, segs=1); [i.rod((s * .60, .55, z), (s * .60, 0, z), .022, "gunmetal", 6, 0) for s in (-1, 1) for z in (-.42, .22)]; [i.lathe([(.27, -.02), (.30, -.02), (.30, .02), (.27, .02), (.27, -.02)], "tyre", (s * .70, .30, -.10), (0, 0, 90), 26) for s in (-1, 1)]; [i.rod((s * .70, .30, -.10), (s * .70, .30 + .27 * math.cos(a), -.10 + .27 * math.sin(a)), .006, "zinc", 4, 0) for s in (-1, 1) for a in np.arange(0, 6.2, 1.047)]
    [i.rod((s * .34, .57, .10), (s * .34, .92, .10), .018, "gunmetal", 6, 0) for s in (-1, 1)]; i.cyl(.10, .04, "iron_pot", (0, .60, .10), seg=18); i.arc(.075, 0, 360, .012, "steel", (0, .635, .10), (90, 0, 0), 18, 5); gas_one(i, -.44, -.62)
    i.lathe([(.18, .02), (.21, .16), (.15, .36), (.12, .40), (0, .40)], "jar_cloth", (.42, .575, -.26), seg=16); i.lathe([(.12, .385), (0, .41)], "rice_w", (.42, .575, -.26), seg=14); [i.cyl(.055, .11, "alu", (.12 + k * .13, .63, -.34), seg=12, bevel=.003) for k in range(2)]
    if not FAR(i): [i.arc(.24 + .02 * math.sin(k), 0, 360, .0032, "zinc", (.78 + k * .15, .84 - k * .06, .10), (0, 90, 0), 18, 4) for k in range(7)]; [i.rod((.78, .84 + .24 * math.cos(a), .10 + .24 * math.sin(a)), (1.68, .48 + .22 * math.cos(a), .10 + .22 * math.sin(a)), .0026, "zinc", 4, 0) for a in np.arange(0, 6.2, .449)]
    i.box(.92, .34, .02, "vermil", (0, .36, .285), bevel=.003, segs=1); i.sticker("pop_l", .88, .30, 220, lambda p: (p.fill((.70, .08, .05)), p.text("爆米香", 110, 30, 40, (1, .88, .40)), p.text("COVER YOUR EARS!", 110, 62, 14, W)), (0, .36, .2965), (0, 0, 0), .6)


@module("pop_pot")   # its pot: a long iron shell on an axle (x), a gauge at one end, the crank at the other; its middle at 0
def pop_pot(i): i.lathe([(0, -.27), (.05, -.27), (.09, -.23), (.125, -.10), (.130, .05), (.105, .17), (.075, .22), (.085, .235), (.085, .265), (0, .265)], "iron_pot", (0, 0, 0), (0, 0, -90), 26); i.rod((-.27, 0, 0), (-.46, 0, 0), .014, "steel", 7, 0); i.rod((-.45, 0, 0), (-.45, -.14, 0), .012, "steel", 6, 0); i.rod((-.45, -.14, 0), (-.56, -.14, 0), .016, "wood_dark", 8, 0); i.cyl(.045, .03, "steel", (-.30, .055, 0), (0, 0, 90), 16, .003); i.cyl(.038, .002, "paper", (-.317, .055, 0), (0, 0, 90), 14, 0); i.rod((.18, .10, 0), (.33, .15, 0), .010, "steel", 6, 0)


def _claw_body(i, lit, col):
    i.box(.82, .78, .78, col, (0, .39, 0), bevel=.02, segs=2); i.box(.82, .26, .78, col, (0, 1.83, 0), bevel=.02, segs=2); [i.box(.035, .94, .035, "steel", (sx * .392, 1.24, sz * .372), bevel=.003, segs=1) for sx in (-1, 1) for sz in (-1, 1)]; i.box(.77, .02, .73, "claw_lit" if lit else "claw_off", (0, 1.695, 0), bevel=0); i.box(.76, .93, .008, "claw_pink" if lit else "claw_off", (0, 1.24, -.37), bevel=0)
    i.box(.62, .07, .20, "gunmetal", (0, .80, .44), (14, 0, 0), .008, 1); i.lathe([(.022, 0), (.020, .02), (.008, .03), (.008, .09), (.020, .10), (.022, .12), (0, .135)], "vermil", (-.17, .835, .45), seg=14); i.cyl(.026, .02, "claw_lit" if lit else "claw_off", (.12, .845, .455), (14, 0, 0), 14, .003)
    i.box(.24, .20, .02, "black", (.20, .34, .392), bevel=.004, segs=1); i.box(.07, .10, .02, "steel", (-.24, .52, .394), bevel=.003, segs=1); i.box(.010, .030, .004, "black", (-.24, .535, .405), bevel=0); i.box(.18, .30, .20, "steel", (.24, .92, .22), bevel=.002, segs=1)   # the hole's fence
    i.sticker("claw_top" if lit else "claw_top_off", .74, .20, 220, (lambda p: (p.fill((.96, .80, .20)), p.text("夾娃娃 保證取物 200", 110, 20, 23, RED), p.text("GUARANTEED AT 200!", 110, 44, 16, BLUE))) if lit else (lambda p: (p.fill((.16, .15, .17)), p.text("夾娃娃", 110, 30, 34, (.40, .36, .40)))), (0, 1.83, .3925), (0, 0, 0), .5)


@module("claw_machine")   # the one that is still on: .82 x .78 x 1.96, its glass and what is in it apart
def claw_machine(i): _claw_body(i, True, "claw_pink")


@module("claw_machine_off")   # one of the dark ones
def claw_machine_off(i): _claw_body(i, False, "claw_teal"); heap(i, -.06, .80, -.04, .26, .24, "gasgrey", .055, 22, 9, .10)


@module("claw_glass")   # its panes: three sides
def claw_glass(i): i.box(.75, .92, .006, "clear", (0, 1.24, .372), bevel=0); [i.box(.006, .92, .71, "clear", (s * .392, 1.24, 0), bevel=0) for s in (-1, 1)]


@module("claw_hand")   # the claw, open, on its cable from y 0 up; three fingers
def claw_hand(i): i.cyl(.030, .055, "steel", (0, .0, 0), seg=16, bevel=.004); [i.tube([(.020 * math.cos(a), -.02, .020 * math.sin(a)), (.072 * math.cos(a), -.045, .072 * math.sin(a)), (.080 * math.cos(a), -.095, .080 * math.sin(a)), (.040 * math.cos(a), -.135, .040 * math.sin(a))], .0055, "steel", 6) for a in np.arange(0, 6.2, 2.0944)]


@module("plush_pine")   # a plush pineapple, .13 high, with a face
def plush_pine(i): i.blob(.092, .105, .088, "plush_y", (0, .052, 0), p=2.3, rough=.002, seed=2, nu=16, nv=10); [i.blob(.020, .060, .008, "plush_g", (math.cos(a) * .014, .118, math.sin(a) * .014), (math.sin(a) * 34, math.degrees(a), math.cos(a) * -34), p=2.0, nu=7, nv=5) for a in np.arange(0, 6.2, 1.05)]; [i.blob(.009, .012, .006, "black", (s * .018, .062, .0425), nu=8, nv=5) for s in (-1, 1)]; i.arc(.010, 200, 340, .0015, "black", (0, .052, .0445), (0, 0, 0), 8, 4)


@module("ladder")   # a folding ladder, open: .55 wide, 2.6 high, its steps to +z
def ladder(i):
    for s in (-1, 1): i.rod((s * .27, 0, .62), (s * .20, 2.60, .02), .020, "alu", 6, 0); i.rod((s * .27, 0, -.62), (s * .20, 2.60, -.02), .018, "alu", 6, 0); i.tube([(s * .245, 1.15, .355), (s * .245, 1.12, 0), (s * .245, 1.15, -.355)], .006, "steel", 5)
    [i.box(.50 - k * .012, .022, .085, "alu", (0, .30 + k * .29, .55 - k * .067), bevel=.003, segs=1) for k in range(8)]; i.box(.46, .03, .16, "yellow", (0, 2.61, 0), bevel=.004, segs=1); [i.rod((-.25 + k * .004, .45 + k * .6, -.515 + k * .138), (.25 - k * .004, .45 + k * .6, -.515 + k * .138), .010, "alu", 5, 0) for k in range(3)]


@module("signal_ped")   # a crossing's lights for people: two square lamps one over the other, hoods, on a pole behind them; its middle at 0, the front to +z
def signal_ped(i):
    i.box(.36, .74, .17, "gunmetal", (0, 0, 0), bevel=.012, segs=1); [i.box(.31, .31, .006, "black", (0, s * .175, .087), bevel=0) for s in (-1, 1)]
    for s in (-1, 1): i.box(.34, .010, .15, "gunmetal", (0, s * .175 + .170, .150), (8, 0, 0), .002, 1); [i.box(.010, .30, .13, "gunmetal", (q * .168, s * .175 + .02, .140), bevel=.002, segs=1) for q in (-1, 1)]
    i.box(.06, .10, .12, "gunmetal", (0, .20, -.13), bevel=.004, segs=1); i.box(.06, .10, .12, "gunmetal", (0, -.20, -.13), bevel=.004, segs=1)
