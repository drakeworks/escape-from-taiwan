"""The tower's upper floors (WP-232): what hangs and stands on 33F (Penglai's offices), 35F (the sky lobby), 88F to 101F. Original designs, no real maker's; the tower is
named as elsewhere in the game (D-250)."""
import math
import numpy as np
from modules import module, FAR, M
INK = (.07, .07, .08); W = (.96, .96, .95); GOLD = (.80, .62, .28); TEAL = (.04, .38, .38); NIGHT = (.05, .08, .13); CREAM = (.93, .90, .83)
PICS = {}                                       # the big pictures: a sheet of their own (tower_prints.py), put on by T101Prints
def pic(i, key, w, h, px, draw, c=(0, 0, 0), r=(0, 0, 0), **k): PICS[key] = (w, h, px, draw, c, r, MODULE[-1])
MODULE = [""]
mix = lambda a, b, t: tuple(x + (y - x) * t for x, y in zip(a, b))


def ridge(p, seed, base, high, col, step=6, soft=1.0):
    """A line of hills across the picture, its foot at the picture's own."""
    g = np.random.default_rng(seed); n = int(p.w / step) + 3; x = np.arange(n) * step; y = np.zeros(n); f = g.uniform(.6, 1.4)
    for k in range(1, 7): y += np.sin(x * .0042 * f * k * (1.6 ** k) / k + g.uniform(0, 6.28)) / (k ** (1.05 * soft))
    y = (y - y.min()) / max(np.ptp(y), 1e-6); p.poly([(-4, p.h + 6)] + [(float(a), float(base - high * b)) for a, b in zip(x, y)] + [(p.w + 8, p.h + 6)], col)


def sky(p, top, low, n=40): [p.rect(-2, p.h * k / n - 1, p.w + 4, p.h / n + 2, mix(top, low, k / n)) for k in range(n)]


def the_tower(p, x, foot, h, col, edge=None):
    """The tower's own outline: a waist, eight flaring sections, the crown, the spire."""
    w = h * .085; y = foot; p.poly([(x - w * 1.35, y), (x + w * 1.35, y), (x + w * .78, y - h * .19), (x - w * .78, y - h * .19)], col); y -= h * .19
    for k in range(8): s = h * .076; p.poly([(x - w * .72, y), (x + w * .72, y), (x + w * 1.02, y - s), (x - w * 1.02, y - s)], col); p.line([(x - w * 1.02, y - s), (x + w * 1.02, y - s)], edge or mix(col, W, .25), max(h * .004, .8)); y -= s
    p.rect(x - w * .55, y - h * .05, w * 1.1, h * .05, col); p.rect(x - w * .34, y - h * .085, w * .68, h * .04, col); p.poly([(x - w * .12, y - h * .08), (x + w * .12, y - h * .08), (x, y - h * .20)], col)


def framed(i, key, draw):
    i.box(9.12, 2.32, .05, "champ", (0, 0, .025), bevel=.006, segs=1); i.box(9.0, 2.2, .02, "black", (0, 0, .045), bevel=0); pic(i, key, 8.9, 2.1, 2040, draw, (0, 0, .0565), rough=.55)
    if not FAR(i): [i.rod((x, 1.22, .30), (x, 1.17, .05), .008, "champ", 6, 0) or i.box(.9, .035, .06, "champ", (x, 1.22, .32), bevel=.004, segs=1) for x in (-3.2, 0, 3.2)]


@module("tw_art_ink")   # the sky lobby's picture on the south wall: hills in the mist, ink on gold leaf, a low sun: 9.1 x 2.3, its middle at y 0, the wall behind at z 0
def tw_art_ink(i):
    def d(p):
        p.fill((.74, .64, .42)); g = np.random.default_rng(3); n = 25
        for a in range(n):
            for b in range(6): k = g.uniform(-.035, .035); p.rect(a * p.w / n, b * p.h / 6, p.w / n - .6, p.h / 6 - .6, (.76 + k, .66 + k, .43 + k * .7))
        p.disc(p.w * .72, p.h * .34, p.h * .17, (.66, .22, .12))
        for k, (y, h, t) in enumerate(((.62, .46, .30), (.74, .44, .46), (.84, .40, .62), (.94, .34, .78), (1.02, .24, .92))): ridge(p, 40 + k, p.h * y, p.h * h, mix((.70, .62, .42), (.09, .12, .13), t))
        for k in range(9): x = p.w * (.04 + .055 * k + .01 * g.random()); y = p.h * (.80 - .05 * g.random()); p.line([(x, y + 26), (x + 2, y - 6)], (.06, .07, .07), 2.4); [p.poly([(x - 13 + q, y - q * 5), (x + 14 - q, y - q * 5 - 2), (x + 2, y - q * 5 - 7)], (.07, .11, .10)) for q in range(4)]
        [p.line([(p.w * (.44 + .02 * k), p.h * (.26 + .03 * (k % 2))), (p.w * (.446 + .02 * k), p.h * (.245 + .03 * (k % 2))), (p.w * (.452 + .02 * k), p.h * (.26 + .03 * (k % 2)))], INK, 1.6) for k in range(5)]
        p.rect(p.w - 40, p.h - 52, 22, 34, (.60, .13, .09), 2); p.column("雲山", p.w - 29, p.h - 42, 13, W)
    framed(i, "tw_ink", d)


@module("tw_art_red")   # the west wall's: terraced fields at evening
def tw_art_red(i):
    def d(p):
        sky(p, (.44, .10, .08), (.88, .52, .22)); g = np.random.default_rng(8); p.disc(p.w * .30, p.h * .42, p.h * .20, (.97, .80, .44))
        for k in range(3): ridge(p, 70 + k, p.h * (.58 + .07 * k), p.h * (.26 - .04 * k), mix((.58, .19, .12), (.28, .07, .07), k / 2))
        for k in range(26):
            y = p.h * (.62 + .40 * (k / 26) ** 1.25); a = 5 + k * .9; x = np.arange(-10, p.w + 20, 14); yy = y + np.sin(x * .010 + k * .35) * a + np.sin(x * .023 + k * .8) * a * .4; c = ((.93, .66, .28), (.74, .30, .14), (.40, .11, .08), (.96, .80, .46))[k % 4]; p.poly([(float(u), float(v)) for u, v in zip(x, yy)] + [(p.w + 20, p.h + 10), (-10, p.h + 10)], c); p.line([(float(u), float(v)) for u, v in zip(x, yy)], (.24, .06, .05), 1.8)
    framed(i, "tw_red", d)


@module("tw_art_jade")   # the north wall's: a grove of bamboo, gold clouds between
def tw_art_jade(i):
    def d(p):
        sky(p, (.10, .24, .20), (.30, .46, .36)); g = np.random.default_rng(21)
        for k in range(46): x = g.uniform(0, p.w); t = k / 46; c = mix((.20, .36, .29), (.05, .14, .10), t); w = 3 + 6 * t; a = g.uniform(-9, 9); p.line([(x, p.h + 4), (x + a, -4)], c, w); [p.line([(x + a * (1 - q) - w * .7, p.h * q), (x + a * (1 - q) + w * .7, p.h * q)], mix(c, (.55, .66, .48), .5), 1.4) for q in np.arange(.08, 1, .17)]
        for k in range(300):
            x, y = g.uniform(0, p.w), g.uniform(-4, p.h * .72); a = g.uniform(.3, 1.2) * (1 if g.random() < .5 else -1); s = g.uniform(12, 24); u, v = math.sin(a) * s, math.cos(a) * s; c = mix((.16, .33, .20), (.52, .64, .34), g.random()); p.poly([(x, y), (x + u * .5 - v * .13, y + v * .5 + u * .13), (x + u, y + v), (x + u * .5 + v * .13, y + v * .5 - u * .13)], c)
        for cx, cy, s in ((.14, .74, 1.0), (.46, .84, 1.4), (.83, .70, 1.1)):
            for k in range(7): p.disc(p.w * cx + (k - 3) * 26 * s, p.h * cy + abs(k - 3) * 5 * s, 24 * s - abs(k - 3) * 3 * s, (.82, .66, .33), (13 - abs(k - 3) * 1.4) * s)
            p.line([(p.w * cx - 90 * s, p.h * cy + 15 * s), (p.w * cx + 90 * s, p.h * cy + 15 * s)], (.93, .80, .50), 2)
    framed(i, "tw_jade", d)


@module("tw_board")   # the tower's list of floors: a dark pane on a steel foot: 1.5 x 2.25 x .34, looks to +z
def tw_board(i):
    i.box(1.5, .06, .34, "steel_i", (0, .03, 0), bevel=.006, segs=1); i.box(1.42, 2.12, .05, "black", (0, 1.13, 0), bevel=.006, segs=1); i.box(1.46, .02, .06, "champ", (0, 2.20, 0), bevel=0)
    L = (("101", "101 觀景台", "Skyline 460"), ("91", "戶外觀景台", "Outdoor deck"), ("89", "室內觀景台", "Observatory"), ("88", "風阻尼球", "Tuned mass damper"), ("85-86", "景觀餐廳", "Restaurants"), ("60-84", "高層辦公區", "High zone offices"), ("59-60", "空中大廳", "Sky lobby"), ("37-58", "中層辦公區", "Mid zone offices"), ("36", "會議中心", "Conference centre"), ("35", "空中大廳", "Sky lobby"), ("9-34", "低層辦公區", "Low zone offices"), ("B1-5", "購物中心", "Mall"))
    def d(p):
        p.fill((.045, .05, .06)); p.text("樓層指南", p.w * .30, 40, 42, W); p.text("Directory", p.w * .74, 44, 24, GOLD, False); p.rect(24, 72, p.w - 48, 2, GOLD)
        for k, (f, zh, en) in enumerate(L):
            y = 104 + k * 49
            if f == "35": p.rect(16, y - 23, p.w - 32, 46, (.32, .24, .10), 4)
            p.text(f, 72, y, 27, GOLD); p.text(zh, 136, y, 25, W, left=True); p.text(en, 286, y + 1, 18, (.66, .66, .66), False, left=True)
    pic(i, "tw_board", 1.34, 1.96, 480, d, (0, 1.16, .0262), rough=.25)


VIEWS = {"n": ("北 North", 31, (("松山機場", "Songshan Airport", .30, .2), ("圓山", "Yuanshan", .13, .5), ("陽明山", "Yangmingshan", .44, .9), ("大直", "Dazhi", .56, .5), ("內湖", "Neihu", .80, .4))),
         "e": ("東 East", 44, (("南港", "Nangang", .34, .4), ("象山", "Elephant Mountain", .66, .9), ("四獸山", "Four Beasts", .84, 1.0), ("基隆河", "Keelung River", .10, .1))),
         "s": ("南 South", 57, (("拇指山", "Thumb Mountain", .16, 1.0), ("貓空", "Maokong", .42, .9), ("木柵", "Muzha", .60, .3), ("新店溪", "Xindian River", .84, .2))),
         "w": ("西 West", 63, (("台北車站", "Main Station", .64, .3), ("大安森林公園", "Daan Forest Park", .36, .1), ("觀音山", "Guanyinshan", .86, .9), ("淡水河", "Tamsui River", .16, .5), ("西門町", "Ximending", .50, .3)))}
def view_desk(i, key):
    """A desk along the window with the picture of what is seen, the names on it: 3.0 long, .98 high, .46 deep; the reader stands at +z and looks to -z."""
    title, seed, names = VIEWS[key]; [i.slab([(-.20, 0), (.16, 0), (.21, .80), (.23, .80), (-.22, .97), (-.22, .90)], .05, "gunmetal", "x", (x, 0, 0), bevel=.004, segs=1) for x in (-1.25, 0, 1.25)]; i.box(3.0, .035, .50, "steel_i", (0, .905, 0), (20, 0, 0), .006, 1); i.rod((-1.5, .80, .27), (1.5, .80, .27), .021, "champ", 10, .003)
    def d(p):
        sky(p, (.46, .62, .78), (.86, .88, .86)); g = np.random.default_rng(seed); [ridge(p, seed + k, p.h * (.58 + .06 * k), p.h * (.34 - .08 * k) * (1.25 if key in "es" else 1), mix((.60, .69, .74), (.30, .42, .36), k / 2), 5) for k in range(3)]; p.rect(-2, p.h * .72, p.w + 4, p.h * .3, (.62, .60, .56))
        for k in range(420): x, y = g.uniform(0, p.w), p.h * g.uniform(.70, .98); s = 3 + 9 * (y / p.h - .68) * 3; p.rect(x, y - s * g.uniform(.6, 2.0), s, s * 2, ((.72, .70, .66), (.56, .55, .53), (.80, .77, .71), (.55, .33, .27), (.40, .50, .46))[g.integers(5)])
        if key in "ne": p.poly([(0, p.h * .80), (p.w * .5, p.h * .74), (p.w, p.h * .79), (p.w, p.h * .82), (p.w * .5, p.h * .77), (0, p.h * .83)], (.48, .60, .66))
        for zh, en, x, up in names: X = x * p.w; Y = p.h * (.72 - .40 * up); p.line([(X, Y), (X, p.h * .17)], W, 1.4); w = max(len(zh) * 17, len(en) * 8) + 12; p.rect(X - w / 2, p.h * .03, w, p.h * .165 * 1.6, (.06, .10, .14), 3); p.text(zh, X, p.h * .11, 15, W); p.text(en, X, p.h * .225, 11, (.82, .86, .88), False)
        p.rect(0, p.h * .885, p.w, p.h * .12, (.06, .10, .14)); p.text(title, 70, p.h * .942, 14, GOLD); p.text("382 m", p.w - 40, p.h * .942, 13, W)
    pic(i, "tw_view_" + key, 2.86, .42, 1100, d, (0, .9245, .004), (-70, 0, 0))
for q in VIEWS: module("tw_view_" + q)(lambda i, q=q: view_desk(i, q))


@module("tw_lamp")   # the battery lamp over a door that burns when the power is gone: .34 x .26 x .14, the wall behind at z 0, its middle at y 0
def tw_lamp(i):
    i.box(.30, .13, .10, "white", (0, -.04, .05), bevel=.008, segs=1); i.box(.03, .012, .002, "led_g", (.09, -.05, .101), bevel=0); i.sticker("tw_lamp", .14, .035, 60, lambda p: (p.fill(W), p.text("緊急照明", 30, 8, 11, (.7, .1, .08))), (-.05, -.075, .1012))
    for s in (-1, 1): i.rod((s * .08, .02, .05), (s * .10, .06, .06), .012, "white", 8, 0); i.rod((s * .10, .075, .03), (s * .125, .055, .12), .048, "white", 14, .004); i.rod((s * .1255, .0546, .1215), (s * .1262, .054, .124), .040, "bulb_w", 14, 0)


@module("tw_stamp_desk")   # the visitors' stamps: a round desk of 1.1, .95 high: five stamps on their pads, a stack of cards, a sign
def tw_stamp_desk(i):
    i.lathe([(0, 0), (.36, 0), (.34, .03), (.10, .06), (.09, .86), (.30, .90)], "gunmetal", seg=24); i.lathe([(0, .90), (.55, .90), (.56, .93), (.55, .95), (0, .952)], "oak", seg=30)
    for k in range(5):
        a = math.radians(-60 + k * 72); x, z = .34 * math.sin(a), .34 * math.cos(a); i.box(.13, .018, .10, "black", (x, .961, z), (0, math.degrees(a), 0), .003, 1); i.box(.11, .004, .08, ("blue", "red", "teal", "purple", "green")[k], (x, .971, z), (0, math.degrees(a), 0), 0); i.lathe([(0, 0), (.032, 0), (.032, .02), (.014, .035), (.018, .075), (0, .09)], "walnut", (x + .05, .953, z + .10 * math.cos(a)), seg=12)
    [i.box(.11, .002, .16, "paper_white", (.02 + .004 * k, .953 + k * .0022, .03 - .003 * k), (0, 14 + k * 5, 0), 0) for k in range(5)]
    def card(p): p.fill(CREAM); p.disc(p.w * .5, p.h * .45, p.w * .32, (.16, .28, .48)); p.disc(p.w * .5, p.h * .45, p.w * .28, CREAM); the_tower(p, p.w * .5, p.h * .62, p.h * .34, (.16, .28, .48)); p.text("382 m", p.w * .5, p.h * .82, 9, (.16, .28, .48))
    i.sticker("tw_card", .105, .15, 70, card, (.035, .9655, .018), (-90, 34, 0)); i.box(.34, .22, .012, "white", (0, 1.07, -.02), (-8, 0, 0), .003, 1); i.box(.10, .02, .08, "white", (0, .96, -.02), bevel=0)
    i.sticker("tw_stamps", .32, .20, 160, lambda p: (p.fill(W), p.text("紀念章", 80, 32, 38, (.16, .28, .48)), p.text("Free stamps", 80, 68, 18, INK, False)), (0, 1.07, -.0132), (-8, 0, 0))


@module("tw_photo_wall")   # where one has one's picture taken: 3.7 x 2.6 x .9: the tower over a sea of cloud at evening, two feet painted on the mat
def tw_photo_wall(i):
    i.box(3.7, 2.6, .10, "black", (0, 1.30, -.05), bevel=.008, segs=1); i.box(3.7, .02, 1.5, "carpet" if "carpet" in M else "cloth_navy", (0, .01, .76), bevel=.004, segs=1)
    def d(p):
        sky(p, (.12, .16, .34), (.97, .62, .38)); g = np.random.default_rng(5); p.disc(p.w * .76, p.h * .56, 24, (1.0, .86, .58)); ridge(p, 91, p.h * .78, p.h * .24, (.34, .28, .40)); ridge(p, 92, p.h * .86, p.h * .20, (.24, .21, .33)); the_tower(p, p.w * .36, p.h * 1.02, p.h * .92, (.10, .19, .24), (.86, .66, .42))
        for k in range(150): t = k / 150; p.disc(g.uniform(-20, p.w + 20), p.h * (.76 + .28 * t), g.uniform(16, 40), mix((.93, .66, .54), (.99, .90, .84), t), g.uniform(6, 13))
        p.text("台北 101", p.w * .74, p.h * .16, 40, W); p.text("382 m", p.w * .74, p.h * .28, 28, (1.0, .84, .56))
    pic(i, "tw_photo", 3.6, 2.5, 760, d, (0, 1.30, .0015), rough=.6)
    for s in (-1, 1): i.sticker("tw_feet", .13, .30, 40, lambda p: (p.fill((.10, .13, .22)), p.disc(20, 34, 15, GOLD, 28), p.disc(20, 74, 12, GOLD, 15)), (s * .13 + .5, .0215, .80), (-90, s * -8, 0), .8)


@module("tw_damper_model")   # the damper in small under glass: a plinth of .8 x .8, 1.5 high: the ball of plates on its cables, the frame of floors round it
def tw_damper_model(i):
    i.box(.80, .90, .80, "black", (0, .45, 0), bevel=.006, segs=1); i.box(.84, .03, .84, "champ", (0, .915, 0), bevel=.004, segs=1); [i.box(.70, .012, .70, "steel_i", (0, y, 0), bevel=0) for y in (1.46,)]; [i.rod((a * .33, .93, b * .33), (a * .33, 1.46, b * .33), .007, "steel_i", 6, 0) for a in (-1, 1) for b in (-1, 1)]
    for k in range(13 if not FAR(i) else 5): n = 13 if not FAR(i) else 5; y = -1 + 2 * (k + .5) / n; i.cyl(.125 * math.sqrt(max(1 - y * y, .05)), .24 / n * .82, "champ", (0, 1.14 + y * .125, 0), (0, 0, 0), 24 if not FAR(i) else 10, 0)
    [i.rod((a * .03, 1.24, b * .03), (a * .17, 1.455, b * .17), .0035, "steel_i", 4, 0) for a in (-1, 1) for b in (-1, 1)]; [i.rod((math.cos(a) * .10, 1.07, math.sin(a) * .10), (math.cos(a) * .27, .935, math.sin(a) * .27), .008, "red_metal", 6, 0) for a in np.arange(.39, 6.6, 1.0472)]
    for s in (-1, 1): i.box(.78, .56, .004, "clear", (0, 1.21, s * .388), bevel=0); i.box(.004, .56, .78, "clear", (s * .388, 1.21, 0), bevel=0)
    i.sticker("tw_model", .62, .30, 300, lambda p: (p.fill((.045, .05, .06)), p.text("風阻尼球", 150, 36, 38, GOLD), p.text("Tuned mass damper", 150, 74, 21, W, False), p.text("660 t", 80, 116, 26, W), p.text("5.5 m", 220, 116, 26, W)), (0, .60, .4006), rough=.3)


def panel(i, key, draw):
    """An upright board to read, on two legs: 1.3 x 2.1 x .4, looks to +z."""
    [i.box(.06, 2.10, .05, "gunmetal", (x, 1.05, -.03), bevel=.004, segs=1) for x in (-.60, .60)]; [i.box(.06, .03, .42, "gunmetal", (x, .015, 0), bevel=.004, segs=1) for x in (-.60, .60)]; i.box(1.30, 1.55, .03, "black", (0, 1.30, 0), bevel=.004, segs=1); pic(i, key, 1.26, 1.51, 560, draw, (0, 1.30, .0158), rough=.45)


@module("tw_panel_a")   # how the damper works: the tower in the wind, the ball that lags behind
def tw_panel_a(i):
    def d(p):
        p.fill(NIGHT); p.text("它為什麼會動？", p.w * .5, 46, 44, W); p.text("Why does it move?", p.w * .5, 88, 25, GOLD, False)
        for x, a in ((.22, -9), (.50, 0), (.78, 9)):
            X = p.w * x; [p.poly([(X - 30 + a * (y / 9) ** 1.4 * .7, 520 - y * 38), (X + 30 + a * (y / 9) ** 1.4 * .7, 520 - y * 38), (X + 26 + a * ((y + 1) / 9) ** 1.4 * .7, 485 - y * 38), (X - 26 + a * ((y + 1) / 9) ** 1.4 * .7, 485 - y * 38)], (.26, .42, .44)) for y in range(9)]; T = X + a * .7; p.line([(T, 162), (T - a * 1.3, 214)], W, 2); p.disc(T - a * 1.3, 226, 15, GOLD)
            if a: s = 1 if a > 0 else -1; [p.line([(X - s * 76, y), (X - s * 46, y)], (.55, .72, .86), 3) or p.poly([(X - s * 34, y), (X - s * 48, y - 6), (X - s * 48, y + 6)], (.55, .72, .86)) for y in (190, 240, 290)]
        p.text("風推動大樓，球慢半拍，把力量帶走。", p.w * .5, 572, 25, W); p.text("The wind pushes the tower. The ball comes", p.w * .5, 612, 19, (.75, .78, .82), False); p.text("half a beat late, and takes the push away.", p.w * .5, 636, 19, (.75, .78, .82), False)
    panel(i, "tw_panel_a", d)


@module("tw_panel_b")   # what it is made of
def tw_panel_b(i):
    def d(p):
        p.fill(NIGHT); p.text("660 公噸", p.w * .5, 52, 56, GOLD); p.text("660 tonnes", p.w * .5, 100, 26, W, False); c = p.w * .5
        for k in range(41): y = -1 + 2 * (k + .5) / 41; r = 118 * math.sqrt(max(1 - y * y, 0)); p.rect(c - r, 262 + y * 118 - 2.4, 2 * r, 4.6, mix((.80, .62, .28), (.42, .31, .13), abs(y)))
        [p.line([(c + s * 34, 146), (c + s * 76, 126)], W, 3) for s in (-1, 1)]
        for k, (a, zh, en) in enumerate((("41", "層鋼板", "steel plates"), ("5.5 m", "直徑", "across"), ("92", "條鋼索", "cables"), ("1.5 m", "最大擺幅", "furthest it may swing"))): y = 430 + k * 52; p.rect(40, y - 24, p.w - 80, 1.5, (.30, .34, .40)); p.text(a, 120, y, 33, GOLD); p.text(zh, 210, y, 26, W, left=True); p.text(en, 345, y + 1, 19, (.70, .74, .78), False, left=True)
    panel(i, "tw_panel_b", d)


@module("tw_harness")   # what one wears on the roof: 2.4 x 2.0 x .6: red coats on a rail with their belts, helmets above, a sign
def tw_harness(i):
    [i.box(.05, 2.0, .05, "gunmetal", (x, 1.0, 0), bevel=.004, segs=1) for x in (-1.18, 1.18)]; [i.box(.05, .04, .60, "gunmetal", (x, .02, 0), bevel=.004, segs=1) for x in (-1.18, 1.18)]; i.rod((-1.18, 1.55, 0), (1.18, 1.55, 0), .016, "steel_i", 10, 0); i.box(2.4, .025, .36, "steel_i", (0, 1.74, 0), bevel=.003, segs=1); g = np.random.default_rng(4)
    for k in range(9):
        x = -1.0 + k * .235 + g.uniform(-.02, .02)
        if k == 6: continue
        t = g.uniform(-7, 7); i.slab([(-.23, 1.44), (-.06, 1.52), (.06, 1.52), (.23, 1.44), (.30, .98), (.23, .94), (.21, .74), (-.21, .74), (-.23, .94), (-.30, .98)], .09, "red_metal" if k % 4 else "orange", "x", (x, 0, 0), (0, t, 0), .03, 2); i.box(.10, .05, .45, "black", (x, .98, 0), (0, t, 0), .01, 1); i.box(.105, .035, .46, "tape_yellow", (x, 1.18, 0), (0, t, 0), .008, 1); i.arc(.05, 0, 180, .006, "steel_i", (x, 1.54, 0), (0, 90, 0), 10, 5); i.tube([(x, .97, .24), (x + .02, .72, .28), (x, .60, .22)], .010, "black", 5)
    for k in range(7):
        if k in (2,): continue
        x = -.95 + k * .32; i.lathe([(.125, 0), (.135, .02), (.125, .08), (.09, .135), (0, .155)], ("white", "red", "white", "yellow")[k % 4], (x, 1.755, 0), seg=20); i.slab([(-.05, 0), (.05, 0), (.03, .012), (-.03, .012)], .07, "black", "x", (x, 1.76, .14), bevel=0)
    i.box(.66, .40, .014, "white", (-.72, .46, .10), (-6, 0, 0), .003, 1); i.sticker("tw_suit", .62, .36, 260, lambda p: (p.fill(W), p.text("請扣好安全帶", 130, 40, 36, (.70, .10, .08)), p.text("Clip on before you go out", 130, 88, 18, INK, False), p.text("460 m", 130, 124, 24, INK)), (-.72, .46, .1078), (-6, 0, 0)); [i.box(.03, .5, .03, "gunmetal", (x, .25, .08), bevel=0) for x in (-1.0, -.44)]


@module("tw_bench")   # a long low seat to look out from: 2.6 x .44 x .74, soft, on an oak plinth
def tw_bench(i):
    i.box(2.44, .16, .52, "black", (0, .08, 0), bevel=0); i.box(2.6, .10, .74, "oak", (0, .21, 0), bevel=.012, segs=1); [i.box(.84, .18, .70, "tint_cloth", (x, .35, 0), bevel=.045, segs=3) for x in (-.86, 0, .86)]


def emblem(p, x, y, s, col):
    """Penglai's mark: a mountain out of the sea in a ring."""
    p.disc(x, y, s, col); p.disc(x, y, s * .86, W); p.poly([(x - s * .62, y + s * .26), (x - s * .14, y - s * .52), (x + s * .10, y - s * .12), (x + s * .26, y - s * .30), (x + s * .62, y + s * .26)], col); [p.line([(x - s * (.60 - .09 * k), y + s * (.40 + .15 * k)), (x + s * (.60 - .09 * k), y + s * (.40 + .15 * k))], col, s * .07) for k in range(3)]


@module("tw_penglai_wall")   # what one sees first on 33F: a white wall by itself, 5.2 x 2.7 x .30: the mark, the name, what they say of themselves; looks to +z
def tw_penglai_wall(i):
    i.box(5.2, 2.70, .26, "shopwhite", (0, 1.35, 0), bevel=.006, segs=1); i.box(5.2, .09, .28, "teal", (0, .045, 0), bevel=0); i.box(.10, 2.70, .285, "teal", (-2.55, 1.35, 0), bevel=0); [i.box(.004, 2.6, .002, "shopgrey", (x, 1.38, .131), bevel=0) for x in (-1.28, 0, 1.28)]
    def d(p):
        p.fill((.93, .93, .92)); emblem(p, 92, p.h * .42, 62, TEAL); p.text("蓬萊生技", 338, p.h * .30, 74, TEAL); p.text("PENGLAI BIOMEDICAL", 340, p.h * .60, 31, (.22, .25, .27)); p.text("療癒台灣，一次一個生命", 700, p.h * .30, 30, (.30, .33, .35)) if False else None; p.text("Healing Taiwan, one life at a time.", 340, p.h * .84, 23, (.36, .39, .41), False)
    pic(i, "tw_penglai", 3.7, 1.15, 640, d, (.15, 1.62, .1312), rough=.45)


@module("tw_cold_door")   # the cold room's door, standing open: a frame of 1.5 x 2.4 in an insulated wall at z 0, the thick leaf swung back to +z on its left; a red lamp over it
def tw_cold_door(i):
    [i.box(.14, 2.40, .22, "stainless", (x, 1.20, 0), bevel=.006, segs=1) for x in (-.74, .74)]; i.box(1.62, .14, .22, "stainless", (0, 2.40, 0), bevel=.006, segs=1); i.box(1.34, .012, .24, "steel_i", (0, .006, 0), bevel=0); i.at(-.70, 0, .12, 0, -104, 0); i.box(1.34, 2.26, .10, "clinwhite" if "clinwhite" in M else "white", (.67, 1.16, .05), bevel=.02, segs=2); i.box(1.28, .30, .008, "stainless", (.67, .22, .104), bevel=0)
    i.box(1.28, .30, .008, "stainless", (.67, .22, -.004), bevel=0); i.box(.06, .26, .05, "steel_i", (1.24, 1.10, .125), bevel=.008, segs=1); i.rod((1.24, 1.20, .16), (1.05, 1.20, .16), .014, "steel_i", 8, 0); i.box(.34, .40, .012, "pane", (.67, 1.62, .102), bevel=.004, segs=1)
    i.sticker("tw_cold", .60, .22, 240, lambda p: (p.fill(TEAL), p.text("冷藏室", 70, 44, 40, W), p.text("Cold room", 178, 32, 20, W, False), p.text("2 - 8 °C", 178, 60, 21, W)), (.67, 1.30, .1045)); i.at(); i.box(.13, .07, .06, "black", (0, 2.52, .08), bevel=.004, segs=1); i.lathe([(0, 0), (.045, 0), (.042, .05), (.02, .07), (0, .072)], "glow_red", (0, 2.555, .08), seg=14)


@module("tw_cold_rack")   # steel shelves of the cold room: 1.6 x 2.0 x .50: white cases of PB-7, trays of vials, gaps where some were taken
def tw_cold_rack(i):
    [i.rod((x, 0, z), (x, 2.0, z), .014, "steel_i", 8, 0) for x in (-.78, .78) for z in (-.23, .23)]; g = np.random.default_rng(33)
    for y in (.18, .66, 1.14, 1.62):
        [i.box(1.58, .008, .012, "steel_i", (0, y, z), bevel=0) for z in ((-.23, -.12, 0, .12, .23) if not FAR(i) else (-.23, .23))]; x = -.72
        while x < .60:
            if g.random() < .24: x += .30; continue
            if g.random() < .6: w = .30; i.box(w, .22, .36, "white", (x + w / 2, y + .115, 0), (0, g.uniform(-3, 3), 0), .006, 1); i.sticker("tw_pb7", .22, .10, 110, lambda p: (p.fill(TEAL), p.text("PB-7", 38, 25, 26, W), p.text("2-8 °C", 86, 25, 13, W)), (x + w / 2, y + .12, .186))
            else:
                w = .32; i.box(w, .05, .30, "steel_i", (x + w / 2, y + .03, 0), bevel=.003, segs=1)
                if not FAR(i): [i.lathe([(0, 0), (.011, 0), (.011, .034), (.006, .040), (.007, .048), (0, .049)], "clear" if (a + b) % 5 else "amberglass", (x + .035 + a * .042, y + .056, -.11 + b * .055), seg=7) for a in range(7) for b in range(5) if g.random() < .8]
            x += w + .03
