"""What the story's small scenes turn on (WP-213 to WP-216): a cup with tape on it, a bowl with a red thread, a broken stool. As modules.py: metres, the
front to +z, foot at y 0."""
import math
import numpy as np
from modules import module, FAR, M, K, W
import modules_mall, modules_rooms, modules_story
INK = (.12, .12, .14); PENCIL = (.24, .26, .34)
M.update({"tape_white": ((.93, .92, .88), .75, 0, None), "tape_red": ((.74, .05, .05), .45, 0, None), "thread_red": ((.70, .02, .03), .85, 0, None), "crate_blue": ((.05, .20, .52), .55, 0, None),
          "clay_cup": ((.40, .56, .60), .35, 0, None), "glove_grey": ((.62, .62, .58), .95, 0, None), "glove_blue": ((.16, .30, .50), .8, 0, None), "scrape": ((.22, .20, .19), .95, 0, None),
          "curtain_blue": ((.13, .22, .40), .95, 0, None), "lampred": ((.80, .05, .04), .25, 0, None)})


def _stool(i, m, legs=(0, 1, 2, 3), top=True):
    """A red plastic stool as every street in Taiwan has them: .30 square, .455 high."""
    if top: i.lathe([(.145, .430), (.152, .452), (.140, .462), (.030, .459), (.028, .452), (0, .452)], m, seg=18)
    for k, (sx, sz) in enumerate(((-1, -1), (1, -1), (1, 1), (-1, 1))):
        if k in legs: i.box(.044, .445, .022, m, (sx * .125, .222, sz * .125), (sz * -5, 45 if sx * sz > 0 else -45, sx * 5), .003, 1)


@module("cup_tape")   # Zhen's own cup: a glazed mug, a strip of white tape wound round it
def cup_tape(i):
    i.lathe([(0, 0), (.034, 0), (.038, .006), (.039, .088), (.0365, .088), (.034, .010), (0, .008)], "clay_cup", seg=24); i.lathe([(.0395, .034), (.0403, .036), (.0403, .058), (.0395, .060)], "tape_white", seg=24); i.box(.0016, .023, .016, "tape_white", (.036, .047, .019), (0, 62, 4), 0); i.tube([(-.037, .070, 0), (-.058, .068, 0), (-.063, .046, 0), (-.054, .026, 0), (-.037, .024, 0)], .0052, "clay_cup", 7)


@module("bowl_thread")   # a rice bowl with a red thread round its foot
def bowl_thread(i):
    i.lathe([(0, .006), (.026, .006), (.027, 0), (.031, 0), (.032, .014), (.050, .026), (.066, .056), (.0685, .062), (.0655, .061), (.047, .031), (.025, .020), (0, .018)], "porc_w", seg=28); [i.arc(.0325, 0, 360, .0016, "thread_red", (0, .005 + k * .0030, 0), (90, 0, 0), 24, 5) for k in range(3)]; i.tube([(.032, .008, .006), (.044, .004, .012), (.052, .0016, .006), (.060, .0016, .014)], .0014, "thread_red", 5); i.arc(.0675, 0, 360, .0012, "blue", (0, .0585, 0), (90, 0, 0), 26, 4)


@module("place_laid")   # somebody's place at the table: a bowl with rice, chopsticks on their rest, a small dish
def place_laid(i):
    i.lathe([(0, .006), (.026, .006), (.027, 0), (.031, 0), (.032, .014), (.050, .026), (.066, .056), (.0685, .062), (.0655, .061), (.060, .050), (0, .050)], "porc_w", seg=26); i.blob(.112, .030, .112, "white", (0, .050, 0), p=2.2, rough=.0012, seed=4, nu=18, nv=7); [i.rod((.095 + k * .012, .010, -.10), (.099 + k * .008, .010, .115), .0036, "wood", 6, 0) for k in (0, 1)]; i.box(.034, .008, .014, "porc_w", (.100, .004, -.062), bevel=.003, segs=1); i.lathe([(0, 0), (.040, 0), (.050, .012), (.047, .013), (.036, .004), (0, .004)], "porc_w", (-.125, 0, -.05), seg=18); [i.blob(.022, .010, .012, "greens" if "greens" in M else "green", (-.125 + dx, .010, -.05 + dz), nu=7, nv=4) for dx, dz in ((-.012, .004), (.010, -.008), (.006, .014))]


@module("stool_broken")   # Uncle Kao's stool in two pieces, set together so that it almost looks whole
def stool_broken(i):
    i.at(-.012, 0, 0, 0, 0, 3); _stool(i, "stool_red", (0, 3), False); i.lathe([(.145, .430), (.152, .452), (.140, .462), (0, .459)], "stool_red", seg=18); i.at(.058, 0, .02, 0, 14, -9); _stool(i, "stool_red", (1, 2), False); i.at()
    [i.box(.006, .010, .055, "black", (.030 + .012 * (k % 2), .4635, -.115 + k * .056), (0, 26 * (1 if k % 2 else -1), 0), 0) for k in range(5)]; [i.box(.05, .012, .03, "stool_red", (x, .006, z), (0, a, 0), 0) for x, z, a in ((.24, .10, 20), (.20, -.16, 70), (-.25, .18, 130))]


@module("stool_taped")   # the same, mended by Ah-Hui with a great deal of red tape
def stool_taped(i):
    _stool(i, "stool_red"); [i.box(.31, .012, .046, "tape_red", (.0, .459, -.09 + k * .062), (0, a, 0), 0) for k, a in enumerate((8, -14, 11, -6))]; [i.lathe([(.034, 0), (.036, .004), (.036, .050), (.034, .054)], "tape_red", (sx * .120, y, sz * .120), (sz * -5, 0, sx * 5), 10) for sx, sz, y in ((1, 1, .12), (1, 1, .27), (1, -1, .20), (-1, 1, .30))]; i.box(.10, .003, .040, "tape_red", (.17, .432, .02), (0, 0, -70), 0)


@module("stool_whole")   # a red plastic stool like any other
def stool_whole(i): _stool(i, "stool_red")


@module("crate_seat")   # a beer crate upside down, to sit on: .42 x .30 x .34
def crate_seat(i):
    i.box(.42, .022, .34, "crate_blue", (0, .289, 0), bevel=.006, segs=1); [i.box(.42, .048, .012, "crate_blue", (0, y, s * .164), bevel=.003, segs=1) for s in (-1, 1) for y in (.024, .110, .196, .262)]; [i.box(.012, .048, .34, "crate_blue", (s * .204, y, 0), bevel=.003, segs=1) for s in (-1, 1) for y in (.024, .110, .196, .262)]; [i.box(.030, .29, .030, "crate_blue", (sx * .194, .145, sz * .154), bevel=.004, segs=1) for sx in (-1, 1) for sz in (-1, 1)]; i.sticker("crseat", .24, .06, 70, lambda p: (p.fill((.05, .20, .52)), p.text("金 山 啤 酒", 35, 9, 11, W)), (0, .112, .1706), rough=.5)


@module("scrape_wall")   # somebody's shoulder along a wall, and something harder (behind at z 0): 1.1 x .5
def scrape_wall(i):
    g = np.random.default_rng(12); [i.box(g.uniform(.16, .62), g.uniform(.006, .022), .003, "scrape", (g.uniform(-.24, .24), .25 + g.normal(0, .070), .002 + k * .0003), (0, 0, g.uniform(-9, 5)), 0) for k in range(15)]; [i.box(g.uniform(.02, .07), g.uniform(.02, .05), .0035, "plaster_i" if "plaster_i" in M else "white", (g.uniform(-.4, .4), .25 + g.normal(0, .08), .003), (0, 0, g.uniform(0, 90)), 0) for k in range(7)]; i.box(.20, .050, .0032, "stool_red", (.16, .19, .0035), (0, 0, -7), 0)


@module("photo_bea")   # Bea, nine: a photograph propped against the wall, a strip of paper with a sum on it
def photo_bea(i):
    def face(p):
        p.fill((.52, .74, .86)); p.rect(0, 62, 76, 40, (.60, .72, .40)); p.disc(38, 42, 17, (.10, .07, .06)); p.disc(38, 45, 13, (.72, .52, .38)); p.rect(25, 28, 26, 8, (.10, .07, .06)); p.rect(20, 40, 5, 24, (.10, .07, .06)); p.rect(51, 40, 5, 24, (.10, .07, .06)); p.disc(33, 45, 2, INK); p.disc(43, 45, 2, INK); p.rect(34, 51, 9, 3, (.96, .95, .92)); p.rect(22, 60, 32, 42, (.95, .80, .22)); p.disc(20, 62, 4, (.86, .10, .16)); p.disc(56, 62, 4, (.86, .10, .16))
    i.at(0, 0, 0, -14, 0, 0); i.box(.100, .130, .0025, "white", (0, .066, 0), bevel=0); i.sticker("bea", .086, .112, 76, face, (0, .067, .0016), rough=.3); i.at()
    i.box(.155, .0010, .050, "paper", (.055, .0008, .075), (0, -9, 0), 0); i.sticker("beasum", .150, .046, 150, lambda p: (p.fill((.95, .93, .87)), p.text("40 people. The boat holds 12.", 75, 14, 10, PENCIL), p.text("How many trips?   Bea", 75, 33, 11, PENCIL)), (.055, .0016, .075), (-90, -9, 0), .9)


@module("badge_nail")   # a hospital badge on its cord, hung on a nail (behind at z 0): the card's middle at y .10
def badge_nail(i, flat=False):
    i.rod((0, .42, 0), (0, .425, .030), .0028, "steel_i", 6, 0); i.tube([(0, .428, .024), (-.028, .36, .010), (-.024, .23, .006), (0, .165, .008)], .0026, "blue", 5); i.tube([(0, .428, .024), (.030, .35, .010), (.022, .22, .006), (0, .165, .008)], .0026, "blue", 5); i.box(.014, .022, .005, "steel_i", (0, .158, .008), bevel=0); i.box(.058, .092, .003, "white", (0, .100, .008), (0, 0, 3), .001, 1)
    i.sticker("badgej", .054, .088, 66, lambda p: (p.fill((.96, .97, .97)), p.rect(0, 0, 66, 18, (.05, .42, .46)), p.text("信義綜合醫院", 33, 9, 8, W), p.rect(18, 24, 30, 36, (.72, .82, .88)), p.disc(33, 38, 8, (.80, .62, .48)), p.rect(23, 47, 20, 13, (.95, .95, .97)), p.rect(25, 27, 16, 7, (.10, .08, .07)), p.text("放射科", 33, 70, 9, INK), p.text("JUN", 33, 84, 12, INK)), (0, .100, .0098), (0, 0, 3), .35)


@module("badge_table")   # the same badge, laid down at his place
def badge_table(i):
    i.box(.058, .003, .092, "white", (0, .0018, 0), (0, 8, 0), 0); i.sticker("badgej2", .054, .088, 66, lambda p: (p.fill((.96, .97, .97)), p.rect(0, 0, 66, 18, (.05, .42, .46)), p.text("信義綜合醫院", 33, 9, 8, W), p.rect(18, 24, 30, 36, (.72, .82, .88)), p.disc(33, 38, 8, (.80, .62, .48)), p.rect(23, 47, 20, 13, (.95, .95, .97)), p.rect(25, 27, 16, 7, (.10, .08, .07)), p.text("放射科", 33, 70, 9, INK), p.text("JUN", 33, 84, 12, INK)), (0, .0036, 0), (-90, 8, 0), .35); i.tube([(.004 + .070 * (1 - math.cos(a)) * (1 + .22 * math.sin(3 * a)), .0032, -.046 - .055 * math.sin(a) * (1 + .15 * math.cos(2 * a))) for a in np.linspace(0, 6.28, 26 if not FAR(i) else 9)], .0026, "blue", 5)


@module("curtain_kitchen")   # a cloth curtain drawn across a doorway, 1.2 wide, from 1.98 down to .22
def curtain_kitchen(i):
    i.rod((-.62, 1.99, 0), (.62, 1.99, 0), .010, "wood", 7, 0); X = np.linspace(-.59, .59, 21 if not FAR(i) else 9); z = lambda k, y: (.020 + .016 * (1.99 - y) / 1.8) * (1 if k % 2 else -1)
    for k in range(len(X) - 1):
        for y0, y1 in ((.22, 1.1), (1.1, 1.985)): modules_lab_cloth(i, ((X[k], y0, z(k, y0)), (X[k + 1], y0, z(k + 1, y0)), (X[k + 1], y1, z(k + 1, y1))), "curtain_blue"); modules_lab_cloth(i, ((X[k], y0, z(k, y0)), (X[k + 1], y1, z(k + 1, y1)), (X[k], y1, z(k, y1))), "curtain_blue")


def modules_lab_cloth(i, tri, m):
    import modules_lab
    modules_lab.cloth(i, tri, m)


@module("bin_cup")   # the kitchen's bin, and in it, on top, a cup with tape on it
def bin_cup(i):
    i.lathe([(0, .01), (.105, .01), (.128, .30), (.134, .30), (.134, .312), (.122, .312), (.100, .02), (0, .02)], "green", seg=22); i.blob(.225, .10, .225, "white", (0, .235, 0), p=2.3, rough=.004, seed=9, nu=16, nv=7); T = i.T; i.at(.018, .268, .012, 0, 30, 62); cup_tape(i); i.T = T


@module("crackers")   # an open tin of crackers on a plate of nothing else
def crackers(i):
    i.box(.20, .085, .20, "yellow_metal", (0, .0425, 0), bevel=.010, segs=2); i.box(.184, .004, .184, "inside", (0, .084, 0), bevel=0); [i.box(.050, .006, .050, "bread" if "bread" in M else "ply_y", (-.055 + (k % 3) * .055, .087 + .004 * (k % 2), -.050 + (k // 3) * .054), (4 * (k % 2), k * 11, 0), .001, 1) for k in range(8)]; i.sticker("crk", .17, .06, 90, lambda p: (p.fill((.94, .74, .14)), p.text("蘇 打 餅 乾", 45, 10, 12, (.55, .08, .05)), p.text("SODA CRACKERS", 45, 24, 7, INK)), (0, .044, .1006), rough=.4); i.box(.205, .010, .205, "yellow_metal", (.215, .006, .05), (0, 24, 0), .004, 1)


@module("seat_things")   # on a garbage truck's seat: work gloves folded, a card
def seat_things(i):
    [i.blob(.105, .030, .20, "glove_grey", (x, .016 + k * .012, z), (0, a, 0), p=2.6, rough=.002, seed=k, nu=14, nv=6) for k, (x, z, a) in enumerate(((-.05, 0, 8), (-.035, .01, -6)))]; [i.blob(.075, .022, .085, "glove_blue", (x, .030 + k * .010, z), (0, a, 0), p=2.6, seed=5 + k, nu=12, nv=5) for k, (x, z, a) in enumerate(((-.050, .055, 8), (-.030, .058, -6)))]
    i.box(.150, .0016, .105, "paper", (.11, .0014, .01), (0, -10, 0), 0); i.sticker("rounds", .146, .101, 146, lambda p: (p.fill((.95, .93, .86)), p.rect(0, 0, 146, 20, (.95, .76, .10)), p.text("清運時間 一二四五六", 73, 10, 13, INK), p.text("A 巷 等 6 號 4 樓的阿伯", 73, 42, 13, PENCIL), p.text("他走得慢", 73, 66, 15, PENCIL), p.rect(8, 84, 130, 1.5, (.6, .6, .62))), (.11, .0026, .01), (-90, -10, 0), .9)


@module("list_squared")   # a sheet of squared paper in a doctor's small hand: .20 x .28, lying
def list_squared(i): i.box(.200, .0012, .280, "paper", (0, .0008, 0), bevel=0); i.sticker("dlist", .198, .278, 150, lambda p: (p.fill((.95, .95, .91)), [p.rect(k * 10, 0, 1, 212, (.78, .86, .93)) for k in range(1, 15)], [p.rect(0, k * 10, 150, 1, (.78, .86, .93)) for k in range(1, 21)], p.text("PB-7S", 34, 16, 15, INK), [(p.text("%d" % (k + 1), 14, 36 + k * 13, 10, INK), p.rect(26, 36 + k * 13, 60 + (k * 29) % 34, 2, PENCIL), p.rect(128, 31 + k * 13, 9, 9, (.95, .95, .91)), p.rect(127, 30 + k * 13, 11, 1.5, INK), p.rect(127, 40 + k * 13, 11, 1.5, INK)) for k in range(11)], p.rect(14, 184, 118, 2, PENCIL), p.rect(14, 195, 96, 2, PENCIL)), (0, .0016, 0), (-90, 0, 0), .9)


@module("lamp_call")   # a small red lamp on a box, on a wireless desk: the emergency band
def lamp_call(i): i.box(.085, .040, .060, "gunmetal", (0, .020, 0), bevel=.005, segs=1); i.cyl(.013, .010, "steel_i", (0, .045, 0), seg=14, bevel=.002); i.blob(.022, .026, .022, "lampred", (0, .058, 0), nu=12, nv=8); i.sticker("emb", .070, .018, 70, lambda p: (p.fill((.16, .16, .18)), p.text("緊急頻道", 35, 9, 11, W)), (0, .020, .0304), rough=.5)
