"""What the convenience stores sell (WP-204): snacks, noodles, bread, onigiri, lunch boxes, drinks, household things. Every name and brand is invented.
Each is one small mesh with its own printed wrapping (item_lib's labels), its foot at y 0, its face to +z. Metres."""
import math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(HERE, "..", "items")); sys.path.insert(0, os.path.join(HERE, "..", "street"))
import numpy as np
import modules, modules_coast, modules_port, modules_air, modules_lab, modules_home   # their materials
from item_lib import M
W_, K_ = (.97, .96, .93), (.07, .06, .06)
GOODS = {}      # name: (where it stands, whose it is: 7, f or *, how wide its place on a shelf is, how it is built)


def hx(s): return tuple(int(s[k:k + 2], 16) / 255 for k in (0, 2, 4))
def mix(a, b, t): return tuple(x + (y - x) * t for x, y in zip(a, b))
def fit(p, s, x, y, size, col, most, font="Noto Sans CJK TC", turn=0, bold=True, edge=None):
    """A line of words no wider than most."""
    c = p.c; c.save(); c.select_font_face(font, 0, 1 if bold else 0); c.set_font_size(size); w = c.text_extents(s)[2]; c.restore(); size = size * min(1, most / max(w, 1))
    if edge: [p.text(s, x + a * size * .045, y + b * size * .045, size, edge, bold, font, turn) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1), (.7, .7), (-.7, .7), (.7, -.7), (-.7, -.7))]
    p.text(s, x, y, size, col, bold, font, turn)


def art(zh, en, c1, c2, style="burst", motif=None, small="", ink=W_):
    """A wrapping: ground, pattern, the name in Chinese large, in English small, a picture of what is in it."""
    c1, c2 = hx(c1), hx(c2); motif = [(hx(a), b) for a, b in (motif or [])]
    def draw(p):
        w, h = p.w, p.h; m = min(w, h); p.fill(c1); g = np.random.default_rng(len(zh) * 7 + len(en)); cx, cy = w / 2, h * .66
        if style == "burst": [p.poly([(cx, cy), (cx + math.cos(a) * 2 * m, cy + math.sin(a) * 2 * m), (cx + math.cos(a + .13) * 2 * m, cy + math.sin(a + .13) * 2 * m)], mix(c1, c2, .45)) for a in np.arange(0, 6.28, .26)]
        elif style == "wave": [p.poly([(x, h * (.52 + .10 * k) + math.sin(x / w * 9 + k) * h * .03) for x in np.linspace(-4, w + 4, 24)] + [(w + 4, h + 4), (-4, h + 4)], mix(c1, c2, .3 + .23 * k)) for k in range(4)]
        elif style == "slant": p.poly([(-4, h * .62), (w + 4, h * .36), (w + 4, h + 4), (-4, h + 4)], c2); p.poly([(-4, h * .585), (w + 4, h * .325), (w + 4, h * .355), (-4, h * .615)], W_)
        elif style == "band": p.rect(-4, h * .36, w + 8, h * .30, c2); p.rect(-4, h * .345, w + 8, h * .012, W_); p.rect(-4, h * .665, w + 8, h * .012, W_)
        elif style == "dots": [p.disc(g.uniform(0, w), g.uniform(0, h), g.uniform(.02, .07) * m, mix(c1, c2, .6)) for k in range(34)]
        elif style == "check": [p.rect(x * w / 8, y * w / 8, w / 8 + 1, w / 8 + 1, mix(c1, c2, .5)) for x in range(8) for y in range(int(h / w * 8) + 1) if (x + y) % 2]
        elif style == "plain": p.rect(w * .05, h * .05, w * .9, h * .9, mix(c1, W_, .15), m * .04)
        for (col, kind) in motif:
            if kind == "chip": [(p.disc(cx + g.uniform(-.30, .30) * w, h * .76 + g.uniform(-.10, .10) * h, m * .12, mix(col, K_, .35), m * .085), p.disc(cx + g.uniform(-.30, .30) * w, h * .76 + g.uniform(-.10, .10) * h, m * .115, col, m * .08)) for k in range(7)]
            elif kind == "ball": [(p.disc(cx + a * m, h * .76 + b * m, m * .115, col), p.disc(cx + a * m - m * .035, h * .76 + b * m - m * .035, m * .025, mix(col, W_, .6))) for a, b in ((-.16, .02), (.14, .05), (0, -.09))]
            elif kind == "bowl": p.disc(cx, h * .76, m * .30, W_, m * .15); p.disc(cx, h * .745, m * .26, col, m * .115); [p.line([(cx - m * .2 + k * m * .05, h * .74), (cx - m * .16 + k * m * .05, h * .72), (cx - m * .12 + k * m * .05, h * .75)], (.95, .86, .55), m * .012) for k in range(7)]; p.disc(cx + m * .10, h * .735, m * .07, (.36, .16, .08), m * .035); p.disc(cx - m * .12, h * .73, m * .04, (.30, .55, .18), m * .02)
            elif kind == "leaf": [p.poly([(cx + s * m * .02, h * .86), (cx + s * m * .20, h * .74), (cx + s * m * .30, h * .60), (cx + s * m * .10, h * .66)], col) for s in (-1, 1)]; p.poly([(cx, h * .86), (cx - m * .08, h * .68), (cx, h * .54), (cx + m * .08, h * .68)], mix(col, W_, .2))
            elif kind == "drop": p.disc(cx, h * .76, m * .13, col); p.poly([(cx - m * .115, h * .74), (cx, h * .74 - m * .30), (cx + m * .115, h * .74)], col); p.disc(cx - m * .05, h * .765, m * .03, W_)
            elif kind == "cake": p.rect(cx - m * .22, h * .70, m * .44, m * .20, col, m * .03); p.rect(cx - m * .22, h * .70, m * .44, m * .05, mix(col, W_, .5), m * .02)
            elif kind == "stick": [p.line([(cx - m * .22 + k * m * .09, h * .88), (cx - m * .10 + k * m * .09, h * .64)], col, m * .055) for k in range(4)]
            elif kind == "face": p.disc(cx, h * .76, m * .15, col); [p.disc(cx + s * m * .05, h * .745, m * .016, K_) for s in (-1, 1)]; p.line([(cx - m * .05, h * .79), (cx, h * .805), (cx + m * .05, h * .79)], K_, m * .012)
            elif kind == "bolt": p.poly([(cx + m * .05, h * .52), (cx - m * .13, h * .76), (cx - m * .01, h * .76), (cx - m * .06, h * .94), (cx + m * .15, h * .69), (cx + m * .03, h * .69)], col)
            elif kind == "hill": p.poly([(cx - m * .40, h * .86), (cx - m * .12, h * .60), (cx + m * .04, h * .74), (cx + m * .16, h * .66), (cx + m * .40, h * .86)], col); p.poly([(cx - m * .12, h * .60), (cx - m * .19, h * .67), (cx - m * .05, h * .66)], W_)
        fit(p, zh, cx, h * (.25 if h > w * .9 else .30), m * .30, ink, w * .84, edge=mix(c1, K_, .55) if ink == W_ else None); fit(p, en, cx, h * (.43 if h > w * .9 else .52), m * .10, ink, w * .8, "Montserrat")
        if small: p.rect(w * .06, h * .035, w * .30, h * .065, (.80, .10, .08), h * .015); fit(p, small, w * .21, h * .068, h * .045, W_, w * .27)
        fit(p, "淨重 NET " + str(int(g.integers(4, 40)) * 10) + "g", w * .78, h * .955, m * .05, ink, w * .36, bold=False)
    return draw


def back(c1): return lambda p: (p.fill(hx(c1)), p.rect(p.w * .12, p.h * .14, p.w * .76, p.h * .44, W_), p.lines(p.w * .16, p.h * .18, p.w * .66, 8, p.h * .045, h=max(p.h * .010, 1)), p.rect(p.w * .5, p.h * .68, p.w * .38, p.h * .18, W_), p.bars(p.w * .53, p.h * .70, p.w * .32, p.h * .13, 4))


def good(name, area, brand, wide):
    def add(f): GOODS[name] = (area, brand, wide, f); return f
    return add


def FAR(i): return type(i).__name__ == "Far"
def flat(col, ro=.5): return (tuple(c ** 2.2 for c in hx(col)), ro, 0, None)


# ================================================================ how things are wrapped
def bag(i, key, w, h, d, a, col, px=200):
    """A pillow bag standing: two printed faces bulging, crimped ends."""
    import bmesh
    u0, v0, u1, v1 = i.L.cell(key, px, int(px * h / w), a); n, m = (3, 3) if FAR(i) else (7, 8)
    for s in (1, -1):
        bm = bmesh.new(); lay = bm.loops.layers.uv.new(); X = np.linspace(-1, 1, n); Y = np.linspace(0, 1, m); f = lambda x, y: d / 2 * (max(1 - x ** 4, 0) ** .5) * (math.sin(math.pi * min(max((y - .05) / .90, 0), 1)) ** .42)
        V = [[bm.verts.new((s * x * w / 2 * (1 - .06 * math.sin(math.pi * y)), y * h, s * f(x, y))) for y in Y] for x in X]
        for q in range(n - 1):
            for r in range(m - 1):
                F = bm.faces.new((V[q][r], V[q + 1][r], V[q + 1][r + 1], V[q][r + 1]))
                for l, (a_, b_) in zip(F.loops, ((X[q], Y[r]), (X[q + 1], Y[r]), (X[q + 1], Y[r + 1]), (X[q], Y[r + 1]))): l[lay].uv = (u0 + (u1 - u0) * (a_ + 1) / 2, v1 + (v0 - v1) * b_)
        i._print(bm, .34, .0)


def round_label(i, key, q, h, px, a, y, s, rough=.4, metal=0, q2=None):
    """Printed twice round, a face to the front and one to the back."""
    [i.wrap(key, q, h, px // 2 + 60, a, (0, y, 0), a0=t - 90, a1=t + 90, seg=s + s % 2, rough=rough, metal=metal, q2=q2) for t in (0, 180)]


def carton_box(i, key, w, h, d, a, col, px=190, rough=.55):
    i.box(w, h, d, flat(col, rough), (0, h / 2, 0), bevel=0); i.sticker(key, w * .995, h * .995, px, a, (0, h / 2, d / 2 + .0006), rough=rough, both=False); i.sticker(key, w * .995, h * .995, px, a, (0, h / 2, -d / 2 - .0006), (0, 180, 0), rough=rough)
    if h < d * 1.2: i.sticker(key, w * .99, min(d * .99, h * 3), px, a, (0, h + .0006, 0), (-90, 0, 0), rough=rough)


def bottle(i, key, q, h, a, liquid, cap="clinwhite", px=300, lh=.34, waist=True):
    s = 7 if FAR(i) else 12; i.lathe([(q * .80, 0), (q, .010), (q, h * .22), (q * (.93 if waist else 1), h * .25), (q * (.93 if waist else 1), h * .58), (q, h * .61), (q * .92, h * .70), (q * .42, h * .86), (q * .40, h * .92)], liquid, seg=s, smooth=50); i.cyl(q * .46, h * .075, cap, (0, h * .945, 0), seg=s, bevel=0)
    round_label(i, key, q * (.985 if waist else 1.03), h * lh, px, a, h * .415, s)


def can(i, key, q, h, a, px=300):
    s = 8 if FAR(i) else 14; i.lathe([(q * .80, 0), (q, .008), (q, h - .010), (q * .84, h - .002), (q * .84, h - .005), (0, h - .005)], "alu", seg=s, smooth=50); round_label(i, key, q * 1.03, h - .020, px, a, h / 2 - .001, s, .25, .3)


def carton(i, key, w, h, a, col, px=170):
    b = h * .80; i.box(w, b, w, flat(col, .5), (0, b / 2, 0), bevel=0); [i.sticker(key, w * .995, b * .995, px, a, (math.sin(math.radians(r)) * (w / 2 + .0005), b / 2, math.cos(math.radians(r)) * (w / 2 + .0005)), (0, r, 0), rough=.5) for r in (0, 90, 180, 270)]
    i.slab([(-w / 2, 0), (w / 2, 0), (.002, h * .15), (.002, h * .20), (-.002, h * .20), (-.002, h * .15)], w, flat(col, .5), "x", (0, b, 0), bevel=0); i.cyl(w * .16, .008, "clinwhite", (0, b + h * .075, w * .27), (52, 0, 0), 9, 0)


def cup_noodle(i, key, q, h, a, px=340):
    s = 9 if FAR(i) else 18; i.lathe([(q * .74, 0), (q * .97, h * .95), (q * 1.03, h * .96), (q * 1.03, h)], "clinwhite", seg=s, smooth=50); round_label(i, key, q * .80, h * .84, px, a, h * .50, s, .45, 0, q * .995); i.round(key + "_lid", q * 1.02, 150, a, (0, h + .0006, 0), rough=.35, n=14 if FAR(i) else 18)


def tray(i, w, h, d, m="black"): i.slab([(-d * .40, 0), (d * .40, 0), (d * .5, h), (-d * .5, h)], w * .96, m, "x", (0, 0, 0), bevel=0)


def onigiri(i, key, a, band="teal"):
    P = [(-.044, 0), (.044, 0), (.048, .008), (.008, .078), (-.008, .078), (-.048, .008)]; i.slab(P, .034, "nori", "z", (0, 0, 0), bevel=0 if FAR(i) else .003, segs=1); i.slab([(x * .55 + 0, .026 + y * .60) for x, y in P], .0365, "rice", "z", (0, 0, 0), bevel=0)
    i.sticker(key, .058, .044, 170, a, (0, .026, .0186), rough=.3); i.sticker(key, .058, .044, 170, a, (0, .026, -.0186), (0, 180, 0), rough=.3); i.box(.004, .076, .037, "vermil", (0, .040, 0), bevel=0)


# ================================================================ snacks and noodles
@good("chips_taro", "snacks", "*", .17)
def _(i): bag(i, "chips_taro", .155, .215, .07, art("九份芋片", "JIUFEN TARO CHIPS", "5b3a86", "c9a7e8", "burst", [("b79ad0", "chip")], "人氣"), "5b3a86")
@good("chips_shrimp", "snacks", "*", .17)
def _(i): bag(i, "chips_shrimp", .15, .20, .065, art("海味蝦餅", "HARBOUR SHRIMP CRISPS", "d8452b", "f6b63c", "slant", [("f2a27a", "stick")]), "d8452b")
@good("chips_corn", "snacks", "*", .17)
def _(i): bag(i, "chips_corn", .15, .205, .07, art("金穗玉米棒", "GOLDEN EAR CORN PUFFS", "f0a51c", "ffe07a", "burst", [("fff0b0", "ball")], "新品"), "f0a51c")
@good("seaweed", "snacks", "7", .16)
def _(i): bag(i, "seaweed", .14, .19, .045, art("香脆海苔", "CRISPY SEAWEED", "1f4a2c", "7fb35a", "wave", [("0d2414", "leaf")], "7GO"), "1f4a2c")
@good("sesame_bun", "snacks", "f", .17)
def _(i): bread(i, "sesame_bun", art("芝麻包", "SESAME BUN", "e9d9b8", "c79a5a", "plain", None, "Fami", K_), "bun")
@good("dried_tofu", "snacks", "*", .13)
def _(i): bag(i, "dried_tofu", .115, .165, .035, art("麻辣豆干", "SPICY DRIED TOFU", "7c1510", "e8402a", "burst", [("5a2c14", "cake")], "辣"), "7c1510", 170)
@good("plum_candy", "snacks", "*", .13)
def _(i): bag(i, "plum_candy", .11, .155, .035, art("甘甘梅", "SWEET PLUM DROPS", "b3305e", "f7a8c4", "dots", [("7a1c44", "ball")]), "b3305e", 170)
@good("peanuts", "snacks", "*", .13)
def _(i): bag(i, "peanuts", .115, .17, .045, art("北港花生", "BEIGANG PEANUTS", "2c5a8c", "f0c050", "band", [("c98a4a", "ball")]), "2c5a8c", 170)
@good("cup_noodles", "snacks", "7", .12)
def _(i): cup_noodle(i, "cup_noodles", .052, .115, art("走走杯麵", "GO! CUP NOODLES", "f29a1e", "ffe08a", "slant", [("c96a1a", "bowl")], "7GO"))
@good("cup_curry", "snacks", "*", .12)
def _(i): cup_noodle(i, "cup_curry", .052, .115, art("南洋咖哩杯", "SOUTH SEA CURRY CUP", "8a6a12", "f3d23c", "wave", [("b8860b", "bowl")]))
@good("bowl_beef", "snacks", "7", .17)
def _(i): cup_noodle(i, "bowl_beef", .078, .085, art("林伯牛肉麵", "UNCLE LIN'S BEEF NOODLES", "a8231a", "f07a3a", "burst", [("7a2a10", "bowl")], "7GO"))
@good("bowl_pork", "snacks", "*", .17)
def _(i): cup_noodle(i, "bowl_pork", .078, .085, art("阿嬤肉燥麵", "GRANDMA'S PORK NOODLES", "1f6a48", "f0d060", "band", [("8a4a1c", "bowl")]))
@good("pineapple_cake", "snacks", "*", .20)
def _(i): carton_box(i, "pineapple_cake", .185, .12, .06, art("鳳梨酥", "PINEAPPLE CAKES", "f3c12f", "d9762b", "check", [("e8a02a", "cake")], "伴手禮"), "e0a020", 220)
@good("biscuits", "snacks", "*", .19)
def _(i): carton_box(i, "biscuits", .175, .075, .055, art("奶油酥餅", "BUTTER SHORTBREAD", "20407a", "8fb4e8", "plain", [("e8c070", "chip")]), "20407a", 220)
@good("choco_sticks", "snacks", "*", .10)
def _(i): carton_box(i, "choco_sticks", .085, .15, .025, art("黑熊巧棒", "BLACK BEAR STICKS", "4a2414", "d94a3a", "slant", [("2a120a", "stick")]), "4a2414", 150)
@good("pineapple_bread", "snacks", "*", .17)
def _(i): bread(i, "pineapple_bread", art("波蘿麵包", "PINEAPPLE BUN", "f7e3a8", "e9a13b", "plain", None, "現烤", K_), "ply_y")
@good("red_bean_bread", "snacks", "*", .17)
def _(i): bread(i, "red_bean_bread", art("紅豆麵包", "RED BEAN BUN", "f3d8d0", "a83a2c", "plain", None, "", K_), "fried")


def bread(i, key, a, m):
    i.blob(.15, .065, .11, m, (0, .035, 0), p=2.5, nu=8 if FAR(i) else 14, nv=5 if FAR(i) else 7); i.sticker(key, .085, .055, 170, a, (0, .038, .0575), (-12, 0, 0), rough=.3)


# ================================================================ what is kept cold
@good("onigiri_tuna", "fresh", "*", .105)
def _(i): onigiri(i, "onigiri_tuna", art("鮪魚飯糰", "TUNA MAYO", "1f6fb0", "9fd0f0", "band"))
@good("onigiri_floss", "fresh", "*", .105)
def _(i): onigiri(i, "onigiri_floss", art("肉鬆飯糰", "PORK FLOSS", "d98a1f", "ffe0a0", "band"))
@good("onigiri_salmon", "fresh", "f", .105)
def _(i): onigiri(i, "onigiri_salmon", art("早安鮭魚", "MORNING SALMON", "e06a4a", "ffd0b8", "band", None, "Fami"))
@good("sandwich", "fresh", "*", .13)
def _(i): P = [(-.06, 0), (.06, 0), (-.06, .115)]; [i.slab(P, .012, "cream", "z", (0, 0, z), bevel=0) for z in (-.024, 0, .024)]; [i.slab([(x * .97, y * .97 + .001) for x, y in P], .010, m, "z", (0, 0, z), bevel=0) for z, m in ((-.012, "leafy"), (.012, "egg_yolk"))]; i.sticker("sandwich", .066, .050, 170, art("火腿蛋", "HAM & EGG SANDWICH", "2f8a4a", "f0e060", "slant"), (-.020, .030, .0312), rough=.3); i.box(.124, .003, .062, "clear", (0, .0015, 0), bevel=0)
@good("bento_pork", "fresh", "7", .21)
def _(i): bento(i, "bento_pork", art("排骨便當", "PORK CHOP RICE", "c42a22", "f7c04a", "slant", None, "7GO"), "meat")
@good("bento_chicken", "fresh", "*", .21)
def _(i): bento(i, "bento_chicken", art("雞腿便當", "CHICKEN LEG RICE", "d9731c", "ffe09a", "band"), "fried")
@good("cold_noodles", "fresh", "*", .20)
def _(i): bento(i, "cold_noodles", art("麻醬涼麵", "SESAME COLD NOODLES", "8a6a3c", "f0dca8", "wave"), "noodle")
@good("salad", "fresh", "f", .17)
def _(i): s = 9 if FAR(i) else 16; i.lathe([(.055, 0), (.078, .055), (.080, .058)], "clear", seg=s); i.blob(.145, .045, .145, "leafy", (0, .048, 0), p=2.2, rough=0 if FAR(i) else .010, nu=9, nv=5); [i.blob(.028, .024, .028, m, (x, .068, z), nu=6, nv=4) for x, z, m in ((-.03, .02, "red"), (.03, -.01, "red"), (0, -.035, "egg_yolk"))]; i.sticker("salad", .075, .040, 170, art("田園沙拉", "GARDEN SALAD", "4aa050", "d8f0a0", "plain", None, "Fami"), (0, .030, .0715), (-22, 0, 0), rough=.3)
@good("pudding", "fresh", "f", .09)
def _(i): cup_small(i, "pudding", art("雲朵布丁", "CLOUD PUDDING", "f2cf6a", "fff0c0", "dots", None, "Fami", K_), "custard")
@good("mango_jelly", "fresh", "*", .09)
def _(i): cup_small(i, "mango_jelly", art("芒果果凍", "MANGO JELLY", "f39a1c", "ffd870", "burst"), "orange")
@good("milk_tea_cup", "fresh", "*", .09)
def _(i): s = 9 if FAR(i) else 16; i.lathe([(.030, 0), (.040, .125), (.043, .126), (.043, .133), (.036, .150), (0, .152)], "clear", seg=s, smooth=50); i.lathe([(.029, .004), (.038, .115), (0, .115)], "tea", seg=s); round_label(i, "milk_tea_cup", .0345, .055, 300, art("珍珠奶茶", "PEARL MILK TEA", "f5e6d0", "b07a48", "dots", None, "", K_), .062, s, .35, 0, .0392); [i.blob(.010, .010, .010, "black", (math.cos(a) * .020, .012, math.sin(a) * .020), nu=5, nv=4) for a in np.arange(0, 6.2, 1.05)] if not FAR(i) else None


def bento(i, key, a, m): tray(i, .20, .040, .15); i.box(.186, .006, .136, "rice", (0, .036, 0), bevel=0); i.blob(.10, .030, .075, m, (-.03, .044, .015), p=2.6, nu=8, nv=5); i.box(.198, .010, .148, "clear", (0, .050, 0), bevel=0) if False else None; i.sticker(key, .118, .064, 220, a, (.032, .0605, .030), (-90, 0, 0), rough=.3); i.box(.196, .003, .146, "clear", (0, .0585, 0), bevel=0); [i.box(.05, .012, .045, q, (.06, .046, z), bevel=0) for q, z in (("leafy", -.04), ("egg_yolk", .005))]; i.sticker(key + "_b", .150, .034, 200, a, (0, .022, .0755), (-12, 0, 0), rough=.3)
def cup_small(i, key, a, m): s = 9 if FAR(i) else 16; i.lathe([(.027, 0), (.037, .058), (.040, .060), (.040, .064)], m, seg=s, smooth=50); i.round(key + "_lid", .040, 150, a, (0, .0646, 0), rough=.3, n=14); round_label(i, key, .0320, .034, 300, a, .032, s, .35, 0, .0362)


# ================================================================ drinks
@good("green_tea", "drinks", "7", .085)
def _(i): bottle(i, "green_tea", .033, .215, art("玉葉綠茶", "JADE LEAF GREEN TEA", "1f7a45", "a8dc8c", "wave", [("2c9a55", "leaf")], "7GO"), "tea", "green")
@good("milk_tea", "drinks", "7", .085)
def _(i): bottle(i, "milk_tea", .033, .215, art("福爾摩沙奶茶", "FORMOSA MILK TEA", "9a6238", "f0d8b0", "band", None, "7GO"), "custard" if False else "cream", "wood_dark")
@good("oolong", "drinks", "*", .085)
def _(i): bottle(i, "oolong", .033, .215, art("山嵐烏龍", "MOUNTAIN MIST OOLONG", "20303c", "c8a050", "plain", [("5a7a6a", "hill")], "無糖"), "glass_brown", "black")
@good("spring_water", "drinks", "*", .085)
def _(i): bottle(i, "spring_water", .032, .215, art("山泉水", "SPRING WATER", "3a94d8", "e8f6ff", "wave", [("ffffff", "hill")]), "bottle_c", "blue")
@good("soda", "drinks", "*", .085)
def _(i): bottle(i, "soda", .033, .21, art("冰川汽水", "GLACIER SODA", "1450a0", "7ae0f0", "burst", [("d8f8ff", "drop")]), "bottle_c", "clinwhite")
@good("lychee_tea", "drinks", "f", .085)
def _(i): bottle(i, "lychee_tea", .033, .215, art("荔枝果茶", "LYCHEE FRUIT TEA", "e0608a", "ffd0dc", "dots", [("fff0f0", "ball")], "Fami"), "pink", "clinwhite")
@good("sports_drink", "drinks", "*", .085)
def _(i): bottle(i, "sports_drink", .034, .205, art("衝勁補給水", "DRIVE SPORTS DRINK", "f0f4f8", "2a6ad0", "slant", [("2a6ad0", "drop")], "", K_), "frost", "blue")
@good("coffee_can", "drinks", "7", .072)
def _(i): can(i, "coffee_can", .027, .105, art("夜貓咖啡", "NIGHT OWL COFFEE", "2c1c14", "c89a58", "plain", [("f0b030", "face")], "7GO"))
@good("latte_can", "drinks", "f", .072)
def _(i): can(i, "latte_can", .027, .105, art("家路拿鐵", "WAY LATTE", "8a5a38", "f3e2c8", "wave", None, "Fami"))
@good("sarsaparilla", "drinks", "*", .080)
def _(i): can(i, "sarsaparilla", .033, .120, art("老街沙士", "OLD STREET SARSA", "3c1016", "d83a2c", "band"))
@good("island_beer", "drinks", "*", .080)
def _(i): can(i, "island_beer", .033, .120, art("島嶼啤酒", "ISLAND LAGER", "e8e2c8", "1f6a3c", "band", [("d8a020", "hill")], "", K_))
@good("energy_drink", "drinks", "*", .068)
def _(i): can(i, "energy_drink", .026, .135, art("閃電能量", "FLASH ENERGY", "101418", "c8f020", "slant", [("c8f020", "bolt")]))
@good("soy_milk", "drinks", "*", .085)
def _(i): carton(i, "soy_milk", .070, .195, art("晨磨豆漿", "MORNING SOY MILK", "f3ead0", "6a9a3c", "wave", [("c8a868", "ball")], "", K_), "f3ead0")
@good("fresh_milk", "drinks", "*", .085)
def _(i): carton(i, "fresh_milk", .070, .195, art("牧場鮮乳", "FARM FRESH MILK", "f6f8fa", "2a74c8", "wave", [("2a74c8", "drop")], "", K_), "f6f8fa")
@good("guava_juice", "drinks", "*", .085)
def _(i): carton(i, "guava_juice", .070, .195, art("芭樂汁", "GUAVA JUICE", "4aa648", "f7b0b8", "burst", [("f08a9a", "ball")]), "4aa648")


# ================================================================ the household shelf
@good("tissues", "household", "*", .20)
def _(i): carton_box(i, "tissues", .19, .065, .10, art("柔雲面紙", "SOFT CLOUD TISSUES", "8fc8e8", "f8fcff", "dots"), "8fc8e8", 220)
@good("shampoo", "household", "*", .095)
def _(i): s = 8 if FAR(i) else 14; i.lathe([(.034, 0), (.038, .010), (.038, .145), (.020, .170), (.013, .175)], "teal", seg=s, smooth=50); i.cyl(.012, .025, "clinwhite", (0, .186, 0), seg=8, bevel=0); i.box(.016, .010, .045, "clinwhite", (0, .200, .012), bevel=0); round_label(i, "shampoo", .0392, .10, 300, art("草本洗髮乳", "HERBAL SHAMPOO", "0d6a62", "c8f0d0", "plain", [("5ac07a", "leaf")]), .080, s)
@good("masks", "household", "*", .20)
def _(i): carton_box(i, "masks", .185, .085, .10, art("醫用口罩", "FACE MASKS  50", "e8f4f6", "2a9aa8", "band", None, "", K_), "e8f4f6", 220)
@good("raincoat", "household", "*", .15)
def _(i): bag(i, "raincoat", .135, .18, .025, art("輕便雨衣", "LIGHT RAINCOAT", "f2d21c", "2a62b0", "slant", None, "", K_), "f2d21c")
@good("batteries", "household", "*", .10)
def _(i): i.sticker("batteries", .085, .14, 160, art("持久電池", "LONG-LIFE BATTERIES", "1c1c20", "e8601c", "slant"), (0, .07, 0), rough=.4, both=True); [i.cyl(.0072, .050, "brass", (-.024 + k * .016, .044, .008), seg=8, bevel=0) for k in range(4)]
@good("toothpaste", "household", "*", .18)
def _(i): carton_box(i, "toothpaste", .165, .040, .035, art("薄荷牙膏", "MINT TOOTHPASTE", "f4f8f8", "18a07a", "slant", None, "", K_), "f4f8f8", 240)
@good("washing_powder", "household", "*", .15)
def _(i): carton_box(i, "washing_powder", .14, .20, .055, art("白帆洗衣粉", "WHITE SAIL POWDER", "1c4ea8", "f8d030", "burst", [("f8fcff", "drop")]), "1c4ea8")
@good("heat_packs", "household", "*", .12)
def _(i): bag(i, "heat_packs", .11, .15, .025, art("暖暖包", "HAND WARMERS", "e0461c", "ffd23c", "burst", [("ffe8a0", "face")]), "e0461c", 170)


# ================================================================ something to read
def magazine(i, key, a): i.box(.205, .270, .006, "paper", (0, .135, 0), bevel=0); i.sticker(key, .206, .272, 230, a, (0, .136, .0036), rough=.28)
@good("mag_weekly", "magazines", "*", .22)
def _(i): magazine(i, "mag_weekly", art("島嶼週刊", "ISLAND WEEKLY", "c8201c", "f8e8d8", "slant", [("303840", "hill")], "封城!"))
@good("mag_travel", "magazines", "*", .22)
def _(i): magazine(i, "mag_travel", art("小鎮散步", "SMALL TOWN WALKS", "2a8a9a", "f8d890", "wave", [("e8604a", "ball")]))
@good("mag_comic", "magazines", "*", .22)
def _(i): magazine(i, "mag_comic", art("夜市少年", "NIGHT MARKET BOY 7", "f2b01c", "3a2a8a", "burst", [("f8e0c0", "face")]))
