"""What the side stories turn on (WP-215 to WP-219): the patrol boxes and the guards' room, the General, the small things of the street. As modules.py: metres,
the front to +z, foot at y 0."""
import math
import numpy as np
from modules import module, FAR, M, K, W, bar
import modules_tale
INK = (.12, .12, .14); PENCIL = (.24, .26, .34); RED = (.74, .10, .08); PAPER = (.94, .92, .86)
M.update({"box_grey": ((.46, .49, .50), .45, .5, None), "wire": ((.30, .32, .33), .4, .8, None), "fur": ((.40, .33, .25), .95, 0, None), "fur_white": ((.90, .88, .84), .95, 0, None), "fur_orange": ((.78, .42, .16), .95, 0, None),
          "nose_pink": ((.80, .45, .42), .5, 0, None), "eye_cat": ((.62, .66, .18), .12, 0, None), "eye_cat_o": ((.80, .56, .10), .12, 0, None), "collar_red": ((.62, .06, .06), .5, 0, None), "basket_green": ((.10, .42, .24), .45, 0, None),
          "fish_skin": ((.52, .46, .38), .3, .1, None), "clear_pvc": ((.80, .88, .92), .10, 0, None), "tea_iced": ((.66, .45, .28), .15, 0, None), "belt_warm": ((.86, .72, .60), .9, 0, None), "leather_book": ((.10, .16, .30), .6, 0, None), "cap_navy": ((.07, .09, .16), .8, 0, None)})


def paint(i, n, f):
    """Colours the last n parts by where their points lie: f(point, colour) -> colour."""
    for k in range(-n, 0):
        V, N, C, R, U = i.parts[k]; i.parts[k] = (V, N, [f(v, c) for v, c in zip(V, C)], R, U)


# ---- The guards' rounds (side_lu)
def _card(p):
    p.fill(PAPER); p.text("巡 邏 簽 到", 60, 14, 17, RED); [p.rect(6, 30 + k * 15, 108, 1.2, (.55, .60, .66)) for k in range(9)]; [p.rect(x, 30, 1.2, 120, (.55, .60, .66)) for x in (6, 40, 78, 113)]
    [(p.text(d, 23, 38 + k * 15, 9, INK), p.text(t, 59, 38 + k * 15, 9, INK), p.line([(84, 40 + k * 15), (90, 34 + k * 15), (95, 41 + k * 15), (101, 35 + k * 15), (108, 38 + k * 15)], (.10, .16, .46), 1.6)) for k, (d, t) in enumerate((("1日", "22:00"), ("1日", "02:00"), ("2日", "22:00"), ("2日", "02:00"), ("3日", "22:00"), ("4日", "22:00")))]


@module("patrol_box")   # the box a guard signs on his rounds (behind at z 0, its middle at y 0): the lid open, the card in it, a pen on a chain
def patrol_box(i):
    i.box(.200, .280, .012, "box_grey", (0, 0, .006), bevel=.002, segs=1); [i.box(.010, .280, .062, "box_grey", (s * .095, 0, .037), bevel=.002, segs=1) for s in (-1, 1)]; [i.box(.200, .010, .062, "box_grey", (0, s * .135, .037), bevel=.002, segs=1) for s in (-1, 1)]
    i.box(.200, .280, .010, "box_grey", (-.168, 0, .118), (0, -68, 0), .003, 1); i.sticker("patrol_lid", .120, .070, 90, lambda p: (p.fill((.46, .49, .50)), p.text("巡 邏 箱", 45, 17, 22, RED), p.text("PATROL", 45, 39, 13, RED)), (-.150, .050, .122), (0, -68, 0), .5)
    i.sticker("patrol_card", .150, .200, 120, _card, (.004, -.012, .0135), rough=.9); i.rod((.070, .120, .030), (.070, .105, .030), .004, "steel", 6, 0); i.tube([(.070, .105, .030), (.082, .02, .052), (.078, -.09, .060), (.066, -.16, .062)], .0016, "steel", 4); i.rod((.066, -.16, .062), (.060, -.215, .064), .0045, "black", 7)


@module("guard_front")   # the guards' room from outside, 3.0 x 2.5: a steel door without a handle on this side, a window with wire in it, a hatch for keys under it
def guard_front(i):
    w, h = 3.0, 2.5; c = "conc"
    for x0, x1, y0, y1 in ((-1.5, -1.38, 0, h), (-.42, -.20, 0, h), (1.10, 1.5, 0, h), (-1.38, -.42, 2.12, h), (-.20, 1.10, 0, .78), (-.20, 1.10, 1.02, 1.12), (-.20, .20, .78, 1.02), (.66, 1.10, .78, 1.02), (-.20, 1.10, 2.02, h)): i.box(x1 - x0, y1 - y0, .16, c, ((x0 + x1) / 2, (y0 + y1) / 2, -.08), bevel=0)
    i.box(.96, 2.10, .05, "box_grey", (-.90, 1.06, -.06), bevel=.004, segs=1); [i.box(t, 2.16, .10, "steel_dark", (-.90 + s * .50, 1.08, -.03), bevel=.004, segs=1) for s, t in ((-1, .05), (1, .05))]; i.box(1.05, .05, .10, "steel_dark", (-.90, 2.14, -.03), bevel=.004, segs=1)
    i.cyl(.026, .012, "steel", (-.52, 1.04, -.030), (90, 0, 0), 14); i.box(.012, .020, .004, "black", (-.52, 1.04, -.0235), bevel=0); i.sticker("guardroom", .34, .13, 150, lambda p: (p.fill((.92, .92, .90)), p.text("警 衛 室", 75, 22, 30, INK), p.text("SECURITY", 75, 46, 13, INK)), (-.90, 1.66, -.034), rough=.5)
    [bar(i, a, b, .045, "steel_dark") for a, b in (((-.20, 1.12, .0), (1.10, 1.12, .0)), ((-.20, 2.02, .0), (1.10, 2.02, .0)), ((-.20, 1.12, 0), (-.20, 2.02, 0)), ((1.10, 1.12, 0), (1.10, 2.02, 0)))]
    if not FAR(i): [i.rod((-.20 + k * .065, 1.12, -.06), (-.20 + k * .065, 2.02, -.06), .0011, "wire", 3, 0) for k in range(1, 20)]; [i.rod((-.20, 1.12 + k * .065, -.06), (1.10, 1.12 + k * .065, -.06), .0011, "wire", 3, 0) for k in range(1, 14)]
    i.box(.50, .28, .03, "steel_dark", (.43, .90, .004), bevel=.003, segs=1); i.box(.40, .20, .012, "box_grey", (.43, .90, .024), bevel=.003, segs=1); i.box(.12, .014, .020, "steel", (.43, .835, .036), bevel=.003, segs=1); i.sticker("keyhatch", .16, .05, 80, lambda p: (p.fill((.46, .49, .50)), p.text("鑰匙交接", 40, 13, 16, INK)), (.43, .950, .0305), rough=.5)


@module("guard_desk")   # his desk seen from behind his back (its front, where he sits, to +z): four dark screens, the lamp, the keys on their board, a flask, thirty years of logbooks
def guard_desk(i):
    i.box(1.50, .035, .62, "wood_pale", (0, .74, 0), bevel=.004, segs=1); [i.box(.035, .72, .58, "grey_dark", (s * .72, .36, 0), bevel=0) for s in (-1, 1)]; i.box(1.42, .40, .02, "grey_dark", (0, .50, -.28), bevel=0)
    [(i.box(.34, .25, .05, "black", (-.52 + (k % 2) * .37, .92 + (k // 2) * .28, -.22), (4, 0, 0), .006, 1), i.box(.30, .21, .004, "inside", (-.52 + (k % 2) * .37, .92 + (k // 2) * .28, -.193), (4, 0, 0), 0)) for k in range(4)]
    i.lathe([(.075, 0), (.075, .012), (.012, .018), (0, .018)], "steel_dark", (.52, .758, -.14), seg=16); i.tube([(.52, .77, -.14), (.52, 1.00, -.17), (.44, 1.12, -.08)], .008, "steel_dark", 6); i.lathe([(.020, .075), (.072, 0), (.066, 0), (.014, .070)], "green", (.42, 1.055, -.05), (14, 0, 16), 16); i.blob(.050, .050, .050, "bulb_w", (.420, 1.072, -.05), nu=10, nv=6)
    i.lathe([(.036, 0), (.038, .15), (.028, .17), (.028, .20), (0, .20)], "stainless", (.24, .758, -.17), seg=14); i.lathe([(.030, 0), (.034, .062), (.031, .062), (.027, .006), (0, .006)], "white", (.22, .758, .02), seg=14)
    [i.box(.030, .235, .17, "leather_book", (.60 + k * .034, .875, .12), (0, 0, 2 * (k % 3) - 2), .003, 1) for k in range(4)]
    i.box(.70, .46, .025, "wood", (.30, 1.62, -.30), bevel=.004, segs=1); [(i.rod((.02 + (k % 8) * .08, 1.78 - (k // 8) * .13, -.285), (.02 + (k % 8) * .08, 1.78 - (k // 8) * .13, -.262), .002, "steel", 4, 0), i.box(.012, .050, .004, "brass", (.02 + (k % 8) * .08, 1.752 - (k // 8) * .13, -.266), (0, 0, 7 * (k % 3) - 7), 0)) for k in range(24) if k not in (3, 9, 10, 21)]


@module("logbook")   # the guards' book, open at its last page: .42 x .30, lying
def logbook(i):
    i.box(.430, .010, .300, "leather_book", (0, .005, 0), bevel=.002, segs=1); [i.box(.205, .012, .285, "paper", (s * .104, .015, 0), (0, 0, s * -2.0), .002, 1) for s in (-1, 1)]
    def page(p, k):
        p.fill(PAPER); [p.rect(6, 14 + j * 11, 108, .9, (.66, .74, .84)) for j in range(13)]; g = np.random.default_rng(3 + k)
        if k: [p.lines(10, 18 + j * 11, 60 + g.uniform(0, 40), 1, 1, (.12, .16, .36), 2.2, int(j)) for j in range(6)]; p.text("交接  無人可交", 60, 92, 12, (.12, .16, .36), False, "SignHand"); p.text("呂", 96, 122, 16, (.12, .16, .36), False, "SignHand")
        else: [(p.text("%d日" % (j + 1), 14, 22 + j * 22, 9, (.12, .16, .36)), p.text("無事", 60, 22 + j * 22, 12, (.12, .16, .36), False, "SignHand")) for j in range(6)]
    [i.sticker("logpage%d" % k, .196, .276, 120, lambda p, k=k: page(p, k), (s * .104, .0225, 0), (-90, 0, s * -2.0), .9) for k, s in ((0, -1), (1, 1))]


@module("envelope_kao")   # an envelope with his name on it, and what was in it half out
def envelope_kao(i):
    i.box(.115, .0025, .220, "paper", (0, .0013, 0), bevel=0); i.sticker("env_kao", .113, .218, 90, lambda p: (p.fill((.90, .84, .70)), p.rect(32, 24, 26, 116, (.95, .93, .88)), p.column("老高 收", 45, 46, 21, INK, 1.25), p.rect(32, 24, 26, 2, RED), p.rect(32, 138, 26, 2, RED), p.rect(32, 24, 2, 116, RED), p.rect(56, 24, 2, 116, RED)), (0, .0028, 0), (-90, 0, 0), .9); i.box(.100, .0012, .060, "paper", (.006, .0020, -.128), (0, 3, 0), 0)


@module("cap_hook")   # a guard's cap on a brass hook (behind at z 0); with the army's paper pinned under it: cap_paper
def cap_hook(i):
    i.rod((0, .09, 0), (0, .09, .06), .005, "brass", 7); i.blob(.012, .012, .012, "brass", (0, .092, .062), nu=8, nv=6); i.at(0, .010, .092, 24, 0, 3); i.lathe([(.098, 0), (.100, .045), (.128, .085), (.120, .100), (.04, .108), (0, .108)], "cap_navy", seg=28); i.lathe([(.1015, .006), (.1025, .026)], "black", seg=28)
    i.slab([(-.092, .050), (-.070, .110), (-.030, .142), (.030, .142), (.070, .110), (.092, .050), (.05, .078), (0, .086), (-.05, .078)], .006, "black", "y", (0, .004, 0), (8, 0, 0), .002, 1); i.box(.030, .034, .006, "gold", (0, .064, .114), (-24, 0, 45), .003, 1); i.at()


@module("cap_paper")
def cap_paper(i):
    cap_hook(i); i.sticker("bridge_order", .15, .20, 110, lambda p: (p.fill((.90, .86, .74)), p.text("陸 軍 電 報 紙", 55, 12, 10, RED), [p.rect(8, 24 + k * 14, 94, 1, (.70, .50, .46)) for k in range(8)], p.text("橋哨 即刻撤回", 55, 47, 13, INK), p.text("首夜 21:40 收", 55, 72, 10, INK), p.lines(12, 104, 80, 3, 11, (.10, .16, .46), 2.2, 4)), (.0, -.155, .003), (0, 0, -2), .95, both=False); i.cyl(.005, .006, "red", (0, -.062, .005), (90, 0, 0), 8, 0)


# ---- The General (side_cat) and Lulu's own
def _tabby(v, c, white=True, z0=0.0, dark=(.115, .09, .065)):
    """Dark bands across the back, a white front and belly."""
    x, y, z = v
    if white and (y < .085 + .02 * math.sin(z * 40) or (z > .17 + z0 and y < .30 and abs(x) < .075)): return (.90, .88, .84)
    s = math.sin((z + .35 * abs(x) + .012 * math.sin(y * 70)) * 78)
    return dark if s > .42 else c


def _tabby_o(v, c): return _tabby(v, c, True, 0, (.55, .25, .07))


def _head(i, x, y, z, k=1.0, shut=False, fur="fur", eye="eye_cat", coat=_tabby, rx=0, ry=0):
    """A broad tom's head, looking to +z."""
    T = i.T.copy(); i.at(x, y, z, rx, ry, 0) if T.is_identity else None; q = k
    i.blob(.165 * q, .135 * q, .135 * q, fur, (0, 0, 0), p=2.15, nu=26, nv=16); i.blob(.120 * q, .072 * q, .070 * q, fur, (0, -.030 * q, .030 * q), nu=20, nv=10); n = 2
    top = y
    paint(i, n, lambda v, c: (.90, .88, .84) if v[1] - top < -.012 * q and abs(v[0] - x) < .046 * q + .3 * max(0, -(v[1] - top)) else ((.115, .09, .065) if fur == "fur" else (.55, .25, .07)) if v[1] - top > .030 * q and math.sin((v[0] - x) * 170 / q) > .55 else c)
    [i.blob(.044 * q, .036 * q, .034 * q, "fur_white", (s * .019 * q, -.026 * q, .064 * q), nu=12, nv=8) for s in (-1, 1)]; i.blob(.016 * q, .011 * q, .010 * q, "nose_pink", (0, -.008 * q, .079 * q), nu=8, nv=5)
    for s in (-1, 1):
        i.lathe([(.030 * q, 0), (.018 * q, .030 * q), (.004 * q, .054 * q), (0, .056 * q)], fur, (s * .048 * q, .050 * q, -.006 * q), (6, 0, s * -20), 10); i.lathe([(.018 * q, .002), (.010 * q, .024 * q), (0, .040 * q)], "nose_pink", (s * .048 * q, .053 * q, .006 * q), (10, 0, s * -20), 7)
        if shut: i.arc(.014 * q, 200, 340, .0016, "black", (s * .031 * q, .014 * q, .066 * q), (-8, s * 18, 0), 8, 4)
        else: i.blob(.026 * q, .022 * q, .014 * q, eye, (s * .031 * q, .012 * q, .060 * q), (-6, s * 18, s * -8), nu=12, nv=8); i.blob(.006 * q, .019 * q, .006 * q, "black", (s * .0325 * q, .012 * q, .0665 * q), (-6, s * 18, 0), nu=6, nv=6)
        if not FAR(i): [i.rod((s * .026 * q, -.026 * q, .074 * q), (s * (.085 + .006 * j) * q, (-.018 - .012 * j) * q, .062 * q), .0006, "white", 3, 0) for j in range(3)]
    i.T = T


def _collar(i, x, y, z, q, r=(90, 0, 0)):
    i.arc(q, 0, 360, .0065, "collar_red", (x, y, z), r, 28, 6); i.cyl(.014, .003, "gold", (x, y - .012, z + q + .006), (80, 0, 0), 14, .0006)


def _paws(i, pts, mat="fur_white"): [i.blob(.046, .030, .062, mat, p, nu=12, nv=7) for p in pts]


@module("cat_sit")   # the General sitting: .42 high and nearly as wide, like a landlord
def cat_sit(i):
    i.blob(.355, .270, .350, "fur", (0, .130, -.020), p=2.2, nu=40, nv=24); i.blob(.235, .300, .220, "fur", (0, .260, .045), (12, 0, 0), nu=34, nv=22); paint(i, 2, lambda v, c: _tabby(v, c, True, -.075)); i.blob(.150, .220, .080, "fur_white", (0, .215, .130), (10, 0, 0), nu=18, nv=12)
    [i.rod((s * .052, .20, .115), (s * .050, .02, .160), .030, "fur_white", 12, 0, .024) for s in (-1, 1)]; _paws(i, [(s * .052, .015, .176) for s in (-1, 1)] + [(s * .092, .018, .098) for s in (-1, 1)])
    i.tube([(.06, .030, -.180), (.17, .026, -.150), (.215, .026, -.02), (.190, .024, .11), (.120, .022, .185)], .024, "fur", 9); paint(i, 1, lambda v, c: (.115, .09, .065) if math.sin((v[2] + v[0]) * 70) > .3 else c)
    _collar(i, 0, .372, .070, .066, (72, 0, 0)); _head(i, 0, .435, .085)


@module("cat_body")   # the General on his way: back, belly and head (his legs and his tail are apart: cat_leg, cat_tail)
def cat_body(i):
    i.blob(.260, .245, .470, "fur", (0, .235, -.02), p=2.25, nu=40, nv=22); paint(i, 1, _tabby); i.blob(.215, .170, .360, "fur_white", (0, .160, -.02), p=2.2, nu=24, nv=12); i.blob(.150, .160, .150, "fur", (0, .290, .190), (-28, 0, 0), nu=20, nv=12); paint(i, 1, _tabby); _collar(i, 0, .315, .215, .066, (58, 0, 0)); _head(i, 0, .350, .275)


@module("cat_leg")   # one leg, hung from its hip at y 0: .18 long
def cat_leg(i): i.rod((0, .02, 0), (0, -.10, .004), .036, "fur", 12, 0, .026); i.rod((0, -.095, .004), (0, -.165, 0), .026, "fur_white", 12, 0, .021); i.blob(.044, .030, .058, "fur_white", (0, -.168, .012), nu=12, nv=7)


@module("cat_tail")   # his tail, held up as a landlord holds it: from its root at 0
def cat_tail(i): i.tube([(0, 0, 0), (0, .03, -.045), (0, .12, -.075), (0, .22, -.066), (.012, .29, -.040)], .023, "fur", 9); paint(i, 1, lambda v, c: (.115, .09, .065) if math.sin(v[1] * 95) > .25 else c)


def _loaf(i, fur, coat, eye, shut=True):
    i.blob(.300, .185, .440, fur, (0, .090, -.03), p=2.5, nu=40, nv=22); paint(i, 1, coat); _paws(i, [(s * .048, .020, .138) for s in (-1, 1)]); i.tube([(-.05, .035, -.235), (-.165, .030, -.170), (-.185, .028, -.02), (-.150, .026, .10)], .022, fur, 9); paint(i, 1, coat); _head(i, 0, .150, .205, shut=shut, fur=fur, eye=eye)


@module("cat_loaf")   # the General asleep: on the transmitter, where it is warm
def cat_loaf(i): _loaf(i, "fur", _tabby, "eye_cat"); i.arc(.066, 200, 340, .0065, "collar_red", (0, .125, .175), (72, 0, 0), 14, 6)


@module("cat_lulu")   # Lulu's own, awake: orange, narrow-eyed, ears back
def cat_lulu(i): i.at(0, 0, 0); _loaf(i, "fur_orange", _tabby_o, "eye_cat_o", False)


@module("cat_eyes")   # what is to be seen of her under the desk
def cat_eyes(i): [i.blob(.024, .018, .008, "cat_glow", (s * .030, .10, 0), (0, 0, s * -10), nu=12, nv=8) for s in (-1, 1)]; [i.blob(.005, .016, .005, "black", (s * .030, .10, .004), nu=6, nv=6) for s in (-1, 1)]


M["cat_glow"] = ((.95, .80, .20), .05, 0, None)


def _basket(i):
    w, d, h, m = .46, .30, .23, "basket_green"
    i.box(w - .06, .010, d - .05, m, (0, .008, 0), bevel=0); [i.box(w * (1 + .0), .018, .012, m, (0, h, s * d / 2), bevel=.004, segs=1) for s in (-1, 1)]; [i.box(.012, .018, d, m, (s * w / 2, h, 0), bevel=.004, segs=1) for s in (-1, 1)]
    [bar(i, (x * .90, .008, s * (d / 2 - .025)), (x, h, s * d / 2), .007, m) for x in np.linspace(-w / 2 + .01, w / 2 - .01, 14) for s in (-1, 1)]; [bar(i, (s * (w / 2 - .03), .008, z * .86), (s * w / 2, h, z), .007, m) for z in np.linspace(-d / 2 + .01, d / 2 - .01, 9) for s in (-1, 1)]
    [bar(i, (-w / 2 * (.90 + .10 * t), h * t, s * (d / 2 - .025 * (1 - t))), (w / 2 * (.90 + .10 * t), h * t, s * (d / 2 - .025 * (1 - t))), .006, m) for t in (.33, .66) for s in (-1, 1)]; [i.box(.09, .040, .005, "white", (0, .195, s * (d / 2 + .004)), bevel=0) for s in (-1, 1)]


@module("basket_shop")   # a FamiWay's shopping basket, its handles down
def basket_shop(i): _basket(i); [i.tube([(-.17, .23, s * .150), (-.14, .243, s * .110), (.14, .243, s * .110), (.17, .23, s * .150)], .007, "black", 6) for s in (-1, 1)]


@module("basket_cat")   # the General in it, over the edge on every side
def basket_cat(i):
    _basket(i); i.at(0, .062, -.01, 0, 90, 0); i.blob(.275, .230, .440, "fur", (0, .115, -.02), p=2.6, nu=40, nv=22); paint(i, 1, lambda v, c: _tabby((v[2], v[1] + .10, v[0]), c, False)); i.at(); _collar(i, .165, .245, .0, .060, (0, 0, -62)); i.at(.215, .285, .02, 0, 62, 0); _head_here(i); i.at()
    i.tube([(-.20, .23, .04), (-.255, .20, .07), (-.265, .10, .10), (-.250, .02, .11)], .022, "fur", 9); paint(i, 1, lambda v, c: (.115, .09, .065) if math.sin(v[1] * 95) > .25 else c); [i.blob(.046, .034, .058, "fur_white", (.205, .238, .02 + s * .055), (0, 90, 0), nu=12, nv=7) for s in (-1, 1)]


def _head_here(i):
    """The head where the frame is (its colours are laid on before it is turned)."""
    T = i.T.copy(); n0 = len(i.parts); i.at(); _head(i, 0, 0, 0); rm = np.array(T.to_3x3()); of = np.array(T.translation)
    for k in range(n0, len(i.parts)): V, N, C, R, U = i.parts[k]; i.parts[k] = ([rm @ np.array(v) + of for v in V], [rm @ np.array(n) for n in N], C, R, U)
    i.T = T


def _fish(i, y, yaw):
    """A small mackerel, fried: its back dark, two cuts across it."""
    i.blob(.036, .020, .104, "fish_skin", (0, y, 0), (0, yaw, 0), p=2.3, nu=16, nv=9); paint(i, 1, lambda v, c: (.16, .12, .08) if v[1] > y + .0045 else c); a = math.radians(yaw)
    i.slab([(.046, -.004), (.074, -.018), (.068, 0), (.074, .018), (.046, .004)], .003, "fish_skin", "x", (0, y, 0), (0, yaw, 90), 0); [i.box(.026, .0012, .003, "white", (k * .022 * math.sin(a), y + .0102, k * .022 * math.cos(a)), (0, yaw + 24, 0), 0) for k in (-1, .3)]


@module("cat_bowl")   # a washed bowl with rice and half a fish
def cat_bowl(i): i.lathe([(0, .004), (.055, .004), (.062, 0), (.085, .040), (.080, .042), (.056, .010), (0, .010)], "porc_w", seg=24); i.blob(.120, .040, .120, "white", (0, .028, 0), p=2.2, rough=.0014, seed=8, nu=20, nv=8); _fish(i, .052, 30)


@module("saucer_fish")   # what he comes up three floors with
def saucer_fish(i): i.lathe([(0, .004), (.045, .004), (.048, 0), (.080, .014), (.076, .016), (.046, .008), (0, .008)], "porc_w", seg=22); _fish(i, .018, 24)


@module("door_note")   # Mrs. Chou's note on her door, and the pen on its string (behind at z 0)
def door_note(i): i.sticker("chou_note", .21, .297, 150, lambda p: (p.fill(PAPER), p.text("周太太 3F", 74, 20, 17, INK, False, "SignHand"), p.lines(16, 42, 112, 7, 13, (.16, .18, .30), 3, 6), p.text("貓餵到星期五", 74, 146, 14, INK, False, "SignHand")), (0, 0, .003), (0, 0, 1.2), .95); i.box(.05, .018, .002, "tape_white", (0, .148, .004), (0, 0, -4), 0); i.tube([(.095, .14, .004), (.135, .06, .010), (.125, -.06, .012), (.118, -.10, .012)], .0012, "white", 4); i.rod((.118, -.10, .012), (.112, -.235, .012), .0045, "blue", 7)


@module("radio_small")   # a small radio with its aerial out: it's for the news
def radio_small(i): i.box(.150, .088, .042, "red", (0, .044, 0), bevel=.006, segs=2); i.cyl(.030, .004, "black", (-.036, .044, .022), (90, 0, 0), 18, 0); [i.cyl(.0034, .003, "steel", (-.036 + .018 * math.cos(a), .044 + .018 * math.sin(a), .0242), (90, 0, 0), 6, 0) for a in np.arange(0, 6.2, 1.05)]; i.box(.058, .018, .003, "cream", (.036, .062, .0215), bevel=0); i.box(.0016, .016, .004, "red", (.046, .062, .0222), bevel=0); i.cyl(.011, .006, "steel", (.036, .030, .023), (90, 0, 0), 14, .001); i.rod((.062, .088, -.012), (.150, .300, -.020), .0018, "steel", 5, 0)


# ---- Small things (Part D)
@module("parcel_hui")   # a parcel nobody came for: brown card, a label, tape
def parcel_hui(i): i.box(.300, .120, .220, "card", (0, .060, 0), bevel=.004, segs=1); i.box(.302, .0015, .045, "tape_clear" if "tape_clear" in M else "cream", (0, .1206, 0), bevel=0); i.sticker("parcel_l", .130, .090, 110, lambda p: (p.fill(W), p.text("惠 姨", 32, 17, 20, INK), p.text("末三碼 772", 76, 17, 12, INK), p.rect(6, 30, 98, 1.4, INK), p.bars(8, 36, 92, 24, 5), p.text("寄件人 阿俊", 40, 69, 9, INK)), (.050, .0012 + .120, .055), (-90, 0, 0), .7)


@module("belt_hui")   # the warm belt round her, over her apron (its middle at y 0)
def belt_hui(i): i.lathe([(.168, -.075), (.174, -.060), (.174, .060), (.168, .075)], "belt_warm", seg=30); i.box(.10, .110, .012, "grey_dark", (.02, 0, .172), bevel=.004, segs=1); [i.lathe([(.1755, y - .003), (.1755, y + .003)], "tint_cloth" if False else "nose_pink", seg=30) for y in (-.045, .045)]


@module("umbrella_su")   # Zhen's: clear plastic, folded, a strip of white tape on the handle with SU on it; standing on its point
def umbrella_su(i):
    i.rod((0, 0, 0), (0, .06, 0), .004, "steel", 7, 0); i.lathe([(.006, .06), (.016, .12), (.030, .42), (.024, .55), (.010, .58), (0, .58)], "clear_pvc", seg=8); [i.rod((.006 * math.cos(a), .06, .006 * math.sin(a)), (.027 * math.cos(a), .50, .027 * math.sin(a)), .0014, "steel", 4, 0) for a in np.arange(0, 6.2, .785)]; i.rod((0, .56, 0), (0, .72, 0), .006, "white", 8, 0)
    i.tube([(0, .70, 0), (0, .80, 0), (.006, .838, 0), (.030, .858, 0), (.054, .846, 0), (.060, .82, 0)], .0095, "white", 9); i.wrap("su_tape", .0108, .034, 60, lambda p: (p.fill((.96, .95, .92)), p.text("SU", 30, 15, 20, INK)), (0, .755, 0))


@module("umbrella_open")   # the same, open over somebody's head: its middle rod from the hand at y 0
def umbrella_open(i): [i.tube([(0, .835, 0), (.18 * math.cos(a), .812, .18 * math.sin(a)), (.34 * math.cos(a), .752, .34 * math.sin(a)), (.50 * math.cos(a), .555, .50 * math.sin(a))], .0022, "steel", 4) for a in np.arange(0, 6.2, .785)]; i.rod((0, -.12, 0), (0, .90, 0), .0050, "steel", 7, 0); i.tube([(0, -.02, 0), (0, -.14, 0), (.02, -.175, 0), (.05, -.165, 0), (.056, -.14, 0)], .0095, "white", 8)


@module("receipt_wu")   # Mr. Wu's receipt: a strip of thermal paper that wants to roll up again
def receipt_wu(i): i.box(.057, .0008, .150, "paper", (0, .0008, 0), bevel=0); i.sticker("receipt", .056, .148, 60, lambda p: (p.fill((.97, .97, .95)), p.text("FamiWay", 30, 10, 11, INK), p.text("115年", 30, 24, 9, INK), p.text("AB-00000291", 30, 36, 8.5, INK), p.bars(6, 44, 48, 12, 9), p.lines(6, 66, 48, 6, 9, (.35, .35, .38), 2, 3), p.text("$25", 44, 130, 12, INK)), (0, .0015, 0), (-90, 0, 0), .7); i.arc(.010, -90, 80, .0006, "paper", (0, .0105, -.075), (0, 90, 0), 8, 4, 40)


@module("milk_tea")   # a large iced milk tea: sealed, a fat straw, drops on it
def milk_tea(i): i.lathe([(0, .002), (.036, .002), (.038, 0), (.0485, .165), (.0495, .168), (0, .168)], "tea_iced", seg=24); i.round("tea_seal", .049, 70, lambda p: (p.fill((.93, .90, .82)), p.text("大杯", 35, 26, 16, RED), p.text("冰奶茶", 35, 46, 15, RED)), (0, .1685, 0)); i.rod((.012, .10, 0), (.026, .235, .006), .0055, "red", 9, 0); g = np.random.default_rng(2); [i.blob(.004, .005, .003, "white", ((.0405 + .0068 * (y / .165)) * math.cos(a), y, (.0405 + .0068 * (y / .165)) * math.sin(a)), nu=5, nv=4) for a, y in zip(g.uniform(0, 6.28, 0 if FAR(i) else 26), g.uniform(.02, .15, 26))]


@module("umbrella_skin")   # its plastic, seen through (drawn with a clear material of the game's own)
def umbrella_skin(i): i.lathe([(.50, .56), (.46, .66), (.34, .76), (.18, .82), (0, .84)], "clear_pvc", seg=24)


@module("chair_wood")   # an old dining chair, its seat at .45, a tied-on cushion
def chair_wood(i):
    [i.rod((sx * .185, 0, sz * .180), (sx * .175, .44, sz * .170), .017, "wood_dark", 8, .001) for sx in (-1, 1) for sz in (-1, 1)]; i.box(.42, .030, .41, "wood_dark", (0, .435, 0), bevel=.008, segs=1); i.blob(.38, .045, .37, "tint_cloth", (0, .468, .005), p=4.5, rough=.002, seed=4, nu=20, nv=7)
    [i.tube([(sx * .185, .44, -.180), (sx * .185, .68, -.200), (sx * .180, .90, -.240)], .015, "wood_dark", 7) for sx in (-1, 1)]; i.box(.38, .070, .020, "wood_dark", (0, .865, -.232), (-9, 0, 0), .006, 1); [i.box(.030, .36, .012, "wood_dark", (x, .66, -.206), (-7, 0, 0), .003, 1) for x in (-.09, 0, .09)]; [i.box(.34, .018, .018, "wood_dark", (0, .20, sz * .178), bevel=.003, segs=1) for sz in (-1, 1)]


@module("lamp_table")   # the lamp over the table, hung from its rose at y 0: .75 of flex, an enamel shade, a bulb
def lamp_table(i): i.lathe([(0, 0), (.045, 0), (.040, -.022), (.012, -.030), (0, -.030)], "white", seg=16); i.rod((0, -.03, 0), (0, -.66, 0), .0035, "cable", 5, 0); i.lathe([(.022, -.640), (.050, -.665), (.170, -.755), (.166, -.757), (.046, -.670), (.018, -.646)], "green", seg=26); i.lathe([(0, -.790), (.022, -.782), (.030, -.758), (.022, -.728), (.013, -.700), (0, -.690)], "bulb_w", seg=12)


@module("radio_home")   # the flat's radio on the television's cabinet: two loudspeakers, a cassette's window, a handle
def radio_home(i):
    i.box(.420, .200, .110, "grey_dark", (0, .100, 0), bevel=.008, segs=2); [i.cyl(.062, .006, "black", (s * .135, .088, .056), (90, 0, 0), 24, .001) for s in (-1, 1)]; [i.arc(.060, 0, 360, .003, "steel", (s * .135, .088, .060), (0, 0, 0), 25, 5) for s in (-1, 1)]; i.box(.110, .070, .005, "inside", (0, .066, .0565), bevel=.002, segs=1); i.box(.330, .026, .004, "cream", (0, .172, .0560), bevel=0); i.box(.0025, .024, .003, "red", (.050, .172, .0585), bevel=0)
    [i.box(.026, .012, .010, "steel", (-.052 + k * .026, .122, .058), bevel=.002, segs=1) for k in range(5)]; i.tube([(-.17, .20, 0), (-.17, .236, 0), (.17, .236, 0), (.17, .20, 0)], .007, "steel", 6); i.rod((.18, .20, -.03), (.25, .52, -.05), .0022, "steel", 5, 0)


def _green_bag(i, old=False):
    """Good Good coconut puffs, lying on its back as it does on every machine that matters. The date is on it."""
    G = (.10, .52, .20) if not old else (.34, .50, .30); i.blob(.126, .036, .170, "bag_green" if not old else "bag_faded", (0, .019, 0), p=3.4, rough=.003, seed=12, nu=24, nv=9); [i.box(.118, .002, .014, "bag_green" if not old else "bag_faded", (0, .017, s * .092), (s * 6, 0, 0), 0) for s in (-1, 1)]
    i.sticker("green_bag%d" % old, .096, .132, 110, lambda p: (p.fill(G), p.disc(55, 48, 40, (.97, .93, .62) if not old else (.82, .82, .68)), p.text("乖寶寶", 55, 40, 25, (.76, .08, .06) if not old else (.62, .34, .30)), p.text("椰子脆果", 55, 64, 14, INK), p.text("GOOD GOOD", 55, 102, 14, W), p.rect(20, 124, 70, 16, W), p.text("12.31 前" if not old else "08.15 前", 55, 132, 11, INK)), (0, .0385, 0), (-90, 0, 0), .35)


@module("bag_good")
def bag_good(i): _green_bag(i)


@module("bag_old")   # the same, past its date, the sun has had it
def bag_old(i): _green_bag(i, True)


M["bag_green"] = ((.05, .40, .13), .35, 0, None); M["bag_faded"] = ((.30, .44, .26), .5, 0, None)


def _line(i, key, words, col, h=.030):
    i.sticker(key, .190, h * len(words), 170, lambda p: (p.fill(PAPER), [p.text(t, 85, h / .190 * 170 * (k + .5), 18, col, False, "SignHand") for k, t in enumerate(words)]), (0, 0, .0042), (0, 0, 1.6), .95)


@module("chou_line_safe")   # what Zhen writes under Mrs. Chou's note (behind at z 0, its middle at y 0)
def chou_line_safe(i): _line(i, "chou_safe", ("Your cat is safe.", "Listen to", "Midnight Taipei."), (.08, .16, .55), .0265)


@module("chou_line_kao")
def chou_line_kao(i): _line(i, "chou_kao", ("Uncle Kao came", "up three floors", "every night."), (.08, .16, .55), .0265)


@module("chou_line_sat")   # one word more, in another hand
def chou_line_sat(i): _line(i, "chou_sat", ("And Saturdays.",), (.14, .13, .14), .030)


@module("umbrella_drum")   # the shop's umbrella stand: a steel drum, a little water in it
def umbrella_drum(i): i.lathe([(.125, 0), (.130, .010), (.130, .420), (.136, .430), (.128, .436), (.120, .425), (.118, .030), (0, .028)], "stainless", seg=26); [i.lathe([(.1315, y), (.1335, y + .006), (.1315, y + .012)], "steel_dark", seg=26) for y in (.10, .33)]; i.cyl(.117, .004, "clear_pvc", (0, .031, 0), seg=22, bevel=0)
