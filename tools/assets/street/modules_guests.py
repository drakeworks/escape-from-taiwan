"""What the side stories by the sea turn on (WP-215, checkpoint 0258): a-gei for one, two tickets, a table for the hungry, the ferry, there's rice. As modules.py:
metres, the front to +z, foot at y 0."""
import math
import numpy as np
from modules import module, FAR, M, K, W, bar
import modules_lanes
INK = (.12, .12, .14); BLUE = (.10, .16, .46); RED = (.74, .10, .08); PAPER = (.94, .92, .86); HAND = "SignHand"
M.update({"agei_skin": ((.70, .40, .15), .55, 0, None), "agei_sauce": ((.80, .28, .14), .16, 0, None), "fishball": ((.80, .77, .68), .45, 0, None), "oil_red": ((.72, .06, .05), .32, 0, None), "oil_red_d": ((.46, .03, .03), .4, 0, None),
          "felt": ((.115, .095, .080), .97, 0, None), "felt_band": ((.030, .026, .028), .8, 0, None), "case_wine": ((.30, .045, .060), .38, 0, (.46, .16, .17)), "envelope_r": ((.70, .035, .030), .7, 0, None), "gilt_paper": ((.78, .55, .16), .35, .5, None),
          "citrus": ((.86, .42, .05), .5, 0, None), "citrus_leaf": ((.05, .20, .04), .5, 0, None), "lampion": ((.82, .16, .08), .7, 0, None), "lampion_on": ((1.0, .55, .24), .6, 0, None), "squid": ((.82, .74, .60), .6, 0, None),
          "apron_blue": ((.045, .09, .22), .95, 0, None), "steel_pan": ((.46, .47, .48), .24, .9, (.70, .71, .72)), "meal_box": ((.86, .87, .88), .42, 0, None), "cater_blue": ((.03, .16, .38), .4, .1, None), "rice_w": ((.86, .85, .80), .65, 0, None),
          "bin_plastic": ((.72, .74, .70), .32, 0, None), "greens": ((.07, .26, .05), .5, 0, None), "fish_fried": ((.52, .30, .13), .5, 0, None), "soup": ((.62, .40, .16), .12, 0, None), "cloth_wed": ((.66, .02, .03), .38, 0, None)})


def _bowl(i, x, y, z, r=.056, mat="porc_w", what=None, fill=.80, band="blue", seg=22):
    if FAR(i): seg = 10
    h = r * .86; i.lathe([(0, .005), (r * .42, .005), (r * .45, 0), (r * .50, 0), (r * .52, .010), (r * .78, h * .36), (r * .97, h * .92), (r, h), (r * .95, h * .985), (r * .72, h * .42), (0, h * .32)], mat, (x, y, z), seg=seg)
    if band and not FAR(i): i.arc(r * .985, 0, 360, r * .026, band, (x, y + h * .97, z), (90, 0, 0), seg, 4)
    q = r * (.72 + (fill - .42) * .41) * .985      # as wide as the bowl is there
    if what: i.lathe([(q, h * fill), (q * .6, h * (fill + .025)), (0, h * (fill + .035))], what, (x, y, z), seg=seg)
    return h


def _rice(i, x, y, z, r=.056, band="blue", heap=.30):
    h = _bowl(i, x, y, z, r, band=band); g = np.random.default_rng(int(abs(x * 977 + z * 331)) + 3)
    i.blob(r * 1.80, r * (.9 + heap), r * 1.80, "rice_w", (x, y + h * .84, z), p=2.2, rough=.0022, seed=int(g.integers(0, 90)), nu=18 if not FAR(i) else 9, nv=10 if not FAR(i) else 5)
    return h


def _sticks(i, x, y, z, a=0, long=.225, col="wood_dark"):
    c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
    for k in (-1, 1): ox, oz = k * .0045 * -s, k * .0045 * c; i.rod((x + ox - c * long / 2, y, z + oz - s * long / 2), (x + ox * 1.9 + c * long / 2, y + .002, z + oz * 1.9 + s * long / 2), .0026, col, 6, 0)


def _stool(i, x, z, m="red_plastic", a=0, h=.45):
    seg = 18 if not FAR(i) else 8
    i.lathe([(.148, h - .022), (.152, h - .010), (.146, h), (.030, h - .004), (.028, h - .012), (0, h - .012)], m, (x, 0, z), (0, a, 0), seg)
    for q in range(4):
        t = math.radians(a + 45 + q * 90); c, s = math.cos(t), math.sin(t); i.rod((x + c * .112, h - .02, z + s * .112), (x + c * .158, 0, z + s * .158), .015, m, 7, 0)
    if not FAR(i): i.arc(.128, 0, 360, .007, m, (x, h * .42, z), (90, 0, 0), 20, 4)


# At a table for many: a tenth of the triangles, and from two steps off nobody sees it.
def _place(i, x, y, z, r, band, a, what=None, heap=None, sticks="wood_dark"):
    far = FAR(i); n = 6 if far else 12; h = r * .86
    i.lathe([(r * .50, 0), (r * .78, h * .36), (r, h), (r * .72, h * .42), (0, h * .32)] if not far else [(r * .5, 0), (r, h), (0, h * .6)], "porc_w", (x, y, z), seg=n)
    if not far: i.arc(r * .985, 0, 360, r * .026, band, (x, y + h * .97, z), (90, 0, 0), n, 3)
    if heap is not None: i.blob(r * 1.80, r * (.9 + heap), r * 1.80, "rice_w", (x, y + h * .84, z), p=2.2, rough=.0022, seed=int(abs(x * 977 + z * 331)) % 90, nu=10 if not far else 6, nv=5 if not far else 3)
    elif what: i.lathe([(r * .82, h * .72), (0, h * .76)], what, (x, y, z), seg=n)
    if not far:
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a)); X, Z = x - .080 * s, z + .080 * c
        for k in (-1, 1): ox, oz = k * .0045 * -s, k * .0045 * c; i.rod((X + ox - c * .112, y + .004, Z + oz - s * .112), (X + ox * 1.9 + c * .112, y + .006, Z + oz * 1.9 + s * .112), .0026, sticks, 4, 0)


def _seat(i, x, z, m, a=0, h=.45):
    far = FAR(i); i.lathe([(.148, h - .022), (.150, h), (0, h - .006)] if far else [(.148, h - .022), (.152, h - .010), (.146, h), (.030, h - .004), (0, h - .012)], m, (x, 0, z), (0, a, 0), 7 if far else 12)
    for q in range(4): t_ = math.radians(a + 45 + q * 90); c, s = math.cos(t_), math.sin(t_); i.rod((x + c * .112, h - .02, z + s * .112), (x + c * .158, 0, z + s * .158), .015, m, 3 if far else 5, 0)
    if not far: i.arc(.128, 0, 360, .007, m, (x, h * .42, z), (90, 0, 0), 11, 3)


# ---- A-gei for One
def _agei(i, x, y, z, half=False):
    h = _bowl(i, x, y, z, .078, "porc_w", "agei_sauce", .52, "red")
    if half:   # exactly half: cut across, the noodles showing
        i.blob(.050, .040, .072, "agei_skin", (x - .020, y + .052, z), (0, 0, 0), p=3.0, rough=.0015, seed=3, nu=16, nv=9); g = np.random.default_rng(8)
        [i.tube([(x + .004 + .002 * k % .01, y + .042 + dy, z + dz - .016), (x + .012, y + .045 + dy, z + dz), (x + .005, y + .040 + dy, z + dz + .017)], .0017, "rice_w", 4) for k, (dy, dz) in enumerate(zip(g.uniform(-.004, .018, 13), g.uniform(-.024, .024, 13)))]
    else:
        i.blob(.082, .052, .074, "agei_skin", (x - .006, y + .058, z - .004), (0, 14, 0), p=3.0, rough=.0018, seed=3, nu=20, nv=11); i.blob(.070, .010, .062, "fishball", (x - .006, y + .083, z - .004), (0, 14, 0), p=2.6, nu=16, nv=6)
        i.lathe([(.034, .0), (.026, .008), (0, .010)], "agei_sauce", (x - .004, y + .086, z), (0, 0, 0), 14)
        i.blob(.030, .028, .030, "fishball", (x + .046, y + .050, z + .030), nu=12, nv=8)
    return h


@module("agei_bowl")   # one a-gei: a pouch of fried tofu full of glass noodles, its lid of fish paste, the pink sauce, a fish ball beside it
def agei_bowl(i): _agei(i, 0, 0, 0); _sticks(i, .035, .072, .026, 62)


@module("agei_half")   # the same, eaten to exactly half
def agei_half(i): _agei(i, 0, 0, 0, True); _sticks(i, .035, .071, .026, 62)


@module("tray_agei")   # a tin tray with one bowl on it, a spoon, a glass of tea and a folded napkin: .42 x .30
def tray_agei(i):
    i.box(.42, .006, .30, "steel_pan", (0, .003, 0), bevel=.002, segs=1); [i.box(.42, .018, .005, "steel_pan", (0, .012, s * .149), (s * 16, 0, 0), .002, 1) for s in (-1, 1)]; [i.box(.005, .018, .30, "steel_pan", (s * .209, .012, 0), (0, 0, -s * 16), .002, 1) for s in (-1, 1)]
    _agei(i, -.055, .006, .0); i.lathe([(.026, 0), (.030, .085), (.0285, .085), (.025, .006), (0, .005)], "clear", (.120, .006, -.060), seg=16); i.lathe([(.0278, .064), (0, .065)], "soup", (.120, .006, -.060), seg=14)
    i.box(.090, .006, .090, "paper", (.125, .009, .070), (0, 8, 0), .002, 1); _sticks(i, .130, .017, .072, 84); i.tube([(.028, .010, .110), (.075, .012, .118), (.110, .014, .124)], .0045, "porc_w", 6, flat=.5)


@module("table_three")   # what stands on Mrs. Yeh's table when there is something to cook for three: three bowls of rice, a fish, greens, a soup; laid over .80 x .80
def table_three(i):
    for a in (-90, 30, 150):
        t = math.radians(a); x, z = .285 * math.cos(t), .285 * math.sin(t); _rice(i, x, 0, z); _sticks(i, x + .085 * math.cos(t + 1.55), .004, z + .085 * math.sin(t + 1.55), a)
    i.lathe([(0, .004), (.075, .004), (.13, .016), (.135, .020), (.128, .019), (0, .009)], "porc_w", (-.02, 0, .02), (0, 0, 0), 26); i.blob(.205, .030, .064, "fish_fried", (-.025, .030, .02), (0, 24, 0), p=2.4, rough=.002, seed=5, nu=20, nv=10); i.box(.045, .006, .060, "fish_fried", (.080, .031, -.028), (0, 24, 0), .002, 1); [i.box(.004, .010, .040, "tofu_dark", (-.075 + k * .030, .043, .042 - k * .013), (0, 24, 0), .001, 1) for k in range(3)]
    i.lathe([(0, .004), (.050, .004), (.082, .034), (.085, .036), (.078, .034), (0, .012)], "porc_w", (.13, 0, .17), seg=22); g = np.random.default_rng(2); [i.blob(.050, .014, .022, "greens", (.13 + a, .036 + b, .17 + c), (d, e, 0), nu=8, nv=5) for a, b, c, d, e in zip(g.uniform(-.04, .04, 12), g.uniform(0, .018, 12), g.uniform(-.04, .04, 12), g.uniform(-30, 30, 12), g.uniform(0, 180, 12))]
    _bowl(i, -.17, 0, -.13, .088, "porc_w", "soup", .74); [i.blob(.026, .022, .026, "fishball", (-.17 + .032 * math.cos(q), .062, -.13 + .032 * math.sin(q)), nu=10, nv=7) for q in (0, 2.1, 4.2)]


@module("hat_felt")   # an old man's hat, brushed: .30 across the brim
def hat_felt(i): i.lathe([(.080, .004), (.118, .000), (.148, .006), (.150, .009), (.118, .005), (.086, .010), (.088, .050), (.080, .090), (.052, .106), (.020, .100), (0, .096)], "felt", (0, 0, 0), (0, 0, 0), 30); i.lathe([(.0885, .012), (.0895, .034), (.0880, .036)], "felt_band", seg=30); i.box(.020, .020, .010, "felt_band", (.088, .024, 0), (0, 90, 0), .002, 1)


@module("bell_shop")   # a brass bell on a spring over a shop's door: hung from y 0 by its bracket, the wall behind it at z 0
def bell_shop(i):
    i.box(.030, .070, .006, "brass", (0, -.02, .003), bevel=.002, segs=1); i.tube([(0, -.005, .006), (0, .012, .060), (0, .004, .110), (0, -.020, .120)], .0032, "brass", 7)
    [i.arc(.009, 0, 360, .0014, "steel_i", (0, -.026 - .0042 * k, .120), (84, 0, 0), 12, 4) for k in range(6)]; i.lathe([(.040, -.118), (.043, -.114), (.034, -.094), (.026, -.068), (.017, -.056), (0, -.052)], "brass", (0, 0, .120), seg=24); i.blob(.014, .014, .014, "iron_i", (0, -.119, .120), nu=9, nv=6)


# ---- Two Tickets
def _ticket(p):
    p.fill((.90, .86, .74)); p.rect(0, 0, p.w, 17, (.05, .30, .42)); p.text("淡水 ⇄ 八里  渡船票", p.w / 2, 8, 10, W); p.text("TAMSUI – BALI", p.w / 2, 26, 9, INK); p.text("23", p.w * .30, 42, 19, RED); p.text("元", p.w * .50, 44, 11, RED); p.bars(p.w * .60, 34, p.w * .33, 16, 5); p.text("當日有效", p.w * .25, 53, 7, INK, False)


@module("tickets_two")   # two tickets for the ferry, one over the other, held in a hand: each .085 x .040
def tickets_two(i):
    for k, (x, y, a) in enumerate(((-.006, 0, 5), (.008, .0012, -9))): i.box(.085, .0006, .040, "paper", (x, y, 0), (0, a, 0), 0); i.sticker("ferry_ticket", .085, .040, 128, _ticket, (x, y + .00045, 0), (-90, a, 0), .8)


@module("suitcase_red")   # a hard suitcase of the good old kind, standing: .62 x .44 x .20; she sits on it
def suitcase_red(i):
    i.box(.62, .42, .20, "case_wine", (0, .235, 0), bevel=.030, segs=3); i.box(.626, .426, .012, "steel_i", (0, .235, 0), bevel=.026, segs=3)
    i.tube([(-.31, .05, .0), (-.31, .42, .0), (-.28, .445, .0), (.28, .445, .0), (.31, .42, .0), (.31, .05, .0)], .006, "steel_i", 6); i.box(.13, .018, .026, "black", (0, .478, 0), bevel=.007, segs=2); [i.box(.012, .034, .022, "steel_i", (s * .062, .462, 0), bevel=.002, segs=1) for s in (-1, 1)]
    [i.box(.052, .040, .012, "brass", (s * .20, .430, .098), (-18, 0, 0), .003, 1) for s in (-1, 1)]; [i.blob(.052, .052, .052, "case_wine", (sx * .286, .052, sz * .078), nu=10, nv=7) for sx in (-1, 1) for sz in (-1, 1)]; [i.cyl(.018, .016, "black", (sx * .25, .010, sz * .07), (90, 0, 0), 12, .002) for sx in (-1, 1) for sz in (-1, 1)]
    i.sticker("just_married", .16, .10, 42, lambda p: (p.fill((.92, .88, .80)), p.text("囍", 21, 13, 17, RED)), (-.13, .27, .1008), (0, 0, 7), .8)


def _round_table(i, r, cloth, drop=.13):
    seg = 40 if not FAR(i) else 16; i.lathe([(0, .735), (r - .01, .735), (r, .738), (r, .748), (r - .008, .750), (0, .750)], "ply_y", seg=seg); i.lathe([(r + .006, .752 - drop), (r + .008, .745), (r + .001, .7535), (0, .7540)], cloth, seg=seg)
    if not FAR(i): [i.tube([(q * (r + .008) * math.cos(t), .752 - drop * (.1 + .9 * k), q * (r + .008) * math.sin(t)) for k, q in ((0, 1.0), (.5, 1.004), (1, 1.012))], .004, cloth, 4) for t in np.arange(0, 6.28, .30)]
    for k in range(3): t = math.radians(90 + 120 * k); i.rod((.10 * math.cos(t + 2.6), .73, .10 * math.sin(t + 2.6)), (r * .62 * math.cos(t), 0, r * .62 * math.sin(t)), .017, "zinc", 7, 0)
    i.arc(r * .30, 0, 360, .010, "zinc", (0, .36, 0), (90, 0, 0), 20, 5)


@module("table_wedding")   # one round table on a wharf: a red plastic cloth, two double happinesses, eight places, dishes with their steam, juice; 1.5 across, eight stools
def table_wedding(i):
    r = .75; _round_table(i, r, "cloth_wed"); y = .754
    i.sticker("cloth_happy", .52, .52, 62, lambda p: (p.fill((.62, .02, .03)), p.disc(31, 31, 29, (.80, .54, .14)), p.disc(31, 31, 27, (.62, .02, .03)), p.text("囍", 31, 31, 38, (.84, .58, .16))), (0, y + .0012, 0), (-90, 0, 0), .35)
    for k in range(8):
        t = math.radians(22.5 + 45 * k); c, s = math.cos(t), math.sin(t); _place(i, .60 * c, y, .60 * s, .054, "red", 22.5 + 45 * k, "rice_w" if k % 3 else None, sticks="oil_red"); i.lathe([(.022, 0), (.026, .070), (.021, .005), (0, .005)], "clear", (.52 * c + .095 * s, y, .52 * s - .095 * c), seg=10) if not FAR(i) else None; _seat(i, 1.06 * c, 1.06 * s, ("red_plastic", "red_plastic", "blue_plastic" if "blue_plastic" in M else "red_plastic")[k % 3], 22.5 + 45 * k)
    for x, z, q, what in ((-.20, .30, .125, "fish_fried"), (.26, .26, .105, "greens"), (.33, -.14, .110, "citrus"), (-.02, -.36, .120, "agei_sauce"), (-.36, -.06, .105, "tofu_gold")):
        i.lathe([(0, .004), (q * .55, .004), (q, .024), (q * 1.02, .027), (q * .96, .025), (0, .010)], "porc_w", (x, y, z), seg=20 if not FAR(i) else 8); g = np.random.default_rng(int(q * 1e4 + x * 90))
        if what == "fish_fried": i.blob(q * 1.55, .034, .062, what, (x, y + .034, z), (0, 20, 0), p=2.4, rough=.002, seed=4, nu=18, nv=9); i.box(.04, .006, .06, what, (x + q * .74, y + .036, z - q * .27), (0, 20, 0), .002, 1)
        elif FAR(i): i.blob(q * 1.4, .045, q * 1.4, what, (x, y + .028, z), nu=7, nv=3)
        else: [i.blob(.036, .024, .030, what, (x + a, y + .030 + b, z + c), (0, d, 0), rough=.002, seed=j, nu=8, nv=5) for j, (a, b, c, d) in enumerate(zip(g.uniform(-q * .55, q * .55, 9), g.uniform(0, .014, 9), g.uniform(-q * .55, q * .55, 9), g.uniform(0, 180, 9)))]
    [i.lathe([(.034, 0), (.036, .01), (.036, .165), (.016, .215), (.015, .240), (0, .240)], m, (x, y, z), seg=14 if not FAR(i) else 7) for x, z, m in ((.05, .10, "citrus"), (.13, .04, "glass_green"))]


@module("envelope_red")   # a red envelope, .085 x .170, a gold double happiness; it lies on its back
def envelope_red(i): i.box(.085, .003, .170, "envelope_r", (0, .0015, 0), bevel=.0008, segs=1); i.sticker("envelope_happy", .082, .166, 34, lambda p: (p.fill((.66, .03, .03)), p.text("囍", 17, 25, 24, (.86, .60, .18)), p.text("百年好合", 17, 52, 7.5, (.86, .60, .18))), (0, .0032, 0), (-90, 0, 0), .5)


def _wed_photo(p):
    p.fill((.10, .13, .20)); p.rect(0, 58, 100, 20, (.07, .10, .14)); [p.disc(12 + k * 13, 57, 1.3, (.98, .80, .45)) for k in range(7)]; p.disc(38, 32, 8.5, (.86, .66, .50)); p.rect(29, 21, 18, 7, (.12, .09, .08), 3); p.poly([(22, 78), (26, 46), (50, 46), (53, 78)], (.92, .91, .87)); p.poly([(37, 46), (40, 46), (41, 64), (36, 64)], (.66, .10, .12))
    p.disc(62, 34, 8.0, (.90, .72, .57)); p.disc(62, 30, 8.6, (.14, .10, .09), 6); p.poly([(50, 78), (54, 47), (70, 47), (77, 78)], (.96, .94, .90)); p.disc(70, 29, 2.6, (.80, .12, .10)); p.line([(48, 56), (55, 58)], (.86, .66, .50), 3)


@module("photo_wedding")   # Yi-chun and Po-han on the wharf, in a frame, for a wall: .26 x .21
def photo_wedding(i): i.box(.26, .21, .014, "wood_dark", (0, 0, .007), bevel=.004, segs=1); i.box(.232, .182, .002, "paper", (0, 0, .0145), bevel=0); i.sticker("wedding_photo", .200, .156, 100, _wed_photo, (0, 0, .0158), (0, 0, 0), .25)


@module("lamp_wharf")   # her lamp: a storm lantern of tin with a wire handle, .30 high
def lamp_wharf(i):
    i.lathe([(.062, 0), (.070, .006), (.070, .040), (.052, .056), (.030, .062), (0, .062)], "oil_red", seg=22); i.lathe([(.030, .062), (.046, .090), (.046, .130), (.030, .160), (.028, .160), (.043, .128), (.043, .092), (.027, .064)], "clear", seg=20); i.lathe([(.036, .160), (.040, .166), (.032, .200), (.044, .206), (.040, .222), (0, .232)], "oil_red", seg=20)
    [i.tube([(s * .060, .045, 0), (s * .074, .090, 0), (s * .072, .165, 0), (s * .040, .200, 0)], .005, "oil_red", 6) for s in (-1, 1)]; i.arc(.074, 0, 180, .0024, "steel_i", (0, .165, 0), (0, 0, 0), 16, 4); i.cyl(.007, .014, "brass", (0, .070, 0), seg=10)


# ---- A Table for the Hungry
@module("table_feast")   # a table in the street for whoever comes at midnight: a red cloth to the ground, oranges in three heaps, a small gong, twelve places; 3.6 x .9, its length along x
def table_feast(i):
    i.box(3.56, .030, .86, "ply_y", (0, .735, 0), bevel=.004, segs=1); i.box(3.62, .006, .92, "cloth_wed", (0, .753, 0), bevel=.002, segs=1); [i.box(3.62, .60, .006, "cloth_wed", (0, .455, s * .461), (s * 1.6, 0, 0), .002, 1) for s in (-1, 1)]; [i.box(.006, .60, .92, "cloth_wed", (s * 1.811, .455, 0), (0, 0, -s * 1.6), .002, 1) for s in (-1, 1)]
    if not FAR(i): [i.tube([(-1.78 + k * .1187, .74, s * .466), (-1.78 + k * .1187 + .01, .45, s * (.472 + .006 * math.sin(k * 2.1))), (-1.78 + k * .1187, .165, s * (.480 + .010 * math.sin(k * 1.7)))], .009, "cloth_wed", 5) for k in range(31) for s in (-1, 1)]
    i.sticker("feast_front", 2.2, .34, 132, lambda p: (p.fill((.62, .02, .03)), p.text("慶 讚 中 元", 66, 10, 13, (.86, .60, .18))), (0, .50, .4790), (-1.6, 0, 0), .5)
    for x in (-1.10, 0, 1.10):
        i.lathe([(.05, 0), (.055, .004), (.030, .030), (.085, .046), (.115, .062), (.110, .062), (0, .046)], "porc_w", (x, .756, 0), seg=20); [i.blob(.066, .060, .066, "citrus", (x + dx, .756 + dy, dz), (0, k * 40, 0), rough=.0008, seed=k, nu=12, nv=8) for k, (dx, dy, dz) in enumerate(((-.036, .092, -.022), (.036, .092, -.022), (0, .092, .040), (0, .142, .0)))]; i.blob(.030, .005, .016, "citrus_leaf", (x + .012, .930, .004), (12, 30, 20), nu=8, nv=4)
    for k in range(2): x = -.55 + 1.10 * k; i.lathe([(.040, 0), (.044, .004), (.034, .050), (.040, .078), (.036, .078), (0, .060)], "brass", (x, .756, 0), seg=18); i.lathe([(.0345, .070), (0, .072)], "clingrey" if "clingrey" in M else "paper_old", (x, .756, 0), seg=14); [i.rod((x + dx, .82, 0), (x + dx * 1.7, .985, dx * .4), .0016, "oil_red", 4, 0) for dx in (-.010, 0, .010)]
    x = 1.66; [i.rod((x, .756, s * .11), (x, .985, s * .11), .008, "wood_dark", 7) for s in (-1, 1)]; i.rod((x, .985, -.13), (x, .985, .13), .009, "wood_dark", 7); i.lathe([(0, .010), (.060, .010), (.078, .004), (.083, -.012), (.080, -.012), (.074, .001), (0, .006)], "brass", (x + .006, .875, 0), (0, 0, -90), 24); [i.rod((x, .985, s * .05), (x, .950, s * .055), .0018, "oil_red", 4, 0) for s in (-1, 1)]


@module("bowl_empty")   # a rice bowl, washed, a red line round it
def bowl_empty(i): _bowl(i, 0, 0, 0, .058, band="red")


@module("bowl_rice")   # the same, full and heaped
def bowl_rice(i): _rice(i, 0, 0, 0, .058, "red")


@module("chops_lie")   # a pair of chopsticks, laid flat beside a bowl (along x)
def chops_lie(i): _sticks(i, 0, .004, 0, 0, col="oil_red")


@module("chops_up")   # and stood up in the rice, as nobody ever should: its foot at the bowl's
def chops_up(i): [i.rod((s * .006, .045, s * .004), (s * .011, .262, s * .012), .0027, "oil_red", 6, 0) for s in (-1, 1)]


def _lampion(i, on):
    i.rod((0, 0, 0), (0, 1.32, 0), .013, "bamboo" if "bamboo" in M else "wood", 7); i.rod((0, 1.30, 0), (.17, 1.36, 0), .008, "bamboo" if "bamboo" in M else "wood", 6); i.rod((.16, 1.355, 0), (.16, 1.300, 0), .002, "black", 4, 0); i.box(.22, .03, .22, "stone" if "stone" in M else "clingrey", (0, .015, 0), bevel=.005, segs=1)
    m = "lampion_on" if on else "lampion"; i.lathe([(.034, 1.040), (.075, 1.062), (.108, 1.120), (.116, 1.165), (.108, 1.212), (.075, 1.268), (.034, 1.292)], m, (.16, 0, 0), seg=24 if not FAR(i) else 10); [i.lathe([(.036, y), (.036, y + .014), (0, y + .014)], "black", (.16, 0, 0), seg=14) for y in (1.030, 1.286)]
    if not FAR(i): [i.arc(math.sqrt(max(.1165 ** 2 - (y - 1.166) ** 2 * .82, .0012)) + .0008, 0, 360, .0011, "lampion" if on else "oil_red_d", (.16, y, 0), (90, 0, 0), 22, 3) for y in np.linspace(1.066, 1.266, 9)]
    i.rod((.16, 1.030, 0), (.16, .950, 0), .004, "oil_red", 5, 0)


@module("lampion_off")   # a paper lantern on a bamboo in a stone foot, 1.4 high, one of the row that goes down the lane
def lampion_off(i): _lampion(i, False)


@module("lampion_lit")   # the same with its light in it
def lampion_lit(i): _lampion(i, True)


# ---- The Ferry
def _sheet_list(p, k, new=0):
    g = np.random.default_rng(60 + k); p.fill((.93, .92, .86)); p.text("基隆港 乘客名單", 45, 7, 8, INK); p.text("PASSENGERS  %d / 4" % (k + 1), 45, 15, 6, INK, False)
    for r in range(53 // 2):
        y = 22 + r * 3.9; n = k * 53 + r * 2 + 1; p.rect(6, y, 5, 1.4, (.30, .30, .32)); p.rect(15, y, g.uniform(16, 27), 1.5, (.16, .16, .18)); p.rect(48, y, 5, 1.4, (.30, .30, .32)); p.rect(57, y, g.uniform(16, 27), 1.5, (.16, .16, .18))


@module("list_ferry")   # four typed sheets behind a pane on the wall, two hundred and twelve lines: 1.70 x .72, its middle at the origin
def list_ferry(i):
    i.box(1.70, .72, .016, "wood_dark", (0, 0, .008), bevel=.003, segs=1); i.box(1.64, .66, .004, "card", (0, 0, .0175), bevel=0)
    [i.sticker("ferry_list_%d" % k, .360, .510, 90, lambda p, k=k: _sheet_list(p, k), (-.60 + .40 * k, 0, .0205), (0, 0, (0, .6, -.4, .3)[k]), .7) for k in range(4)]; [i.cyl(.006, .006, "red", (-.60 + .40 * k, .245, .0225), (90, 0, 0), 10, .002) for k in range(4)]


@module("list_line")   # line 188, struck out and written again by hand: over the last sheet, .30 x .040
def list_line(i): i.sticker("ferry_188", .300, .040, 210, lambda p: (p.fill((.93, .92, .86)), p.text("188", 16, 9, 9, INK), p.text("張阿珠", 52, 9, 11, (.40, .40, .42)), p.line([(30, 9), (76, 9)], (.08, .10, .30), 2), p.text("郭秀鳳", 118, 9, 15, (.06, .08, .32), True, HAND), p.line([(94, 17), (142, 16)], (.06, .08, .32), 1)), (0, 0, 0), (0, 0, 0), .7)


@module("orange_one")   # one orange with its leaf
def orange_one(i): i.blob(.070, .063, .070, "citrus", (0, .031, 0), rough=.0008, seed=2, nu=20, nv=12); i.cyl(.0025, .008, "wood_dark", (0, .064, 0), seg=6); i.blob(.034, .004, .017, "citrus_leaf", (.018, .066, .003), (0, 20, -14), nu=10, nv=4)


@module("key_tag")   # a small key on a wire with a wooden tag, 56: .10 long, lying
def key_tag(i):
    i.lathe([(.007, -.0012), (.011, -.0012), (.011, .0012), (.007, .0012), (.007, -.0012)], "brass", (-.030, .002, 0), seg=16); i.box(.030, .0024, .005, "brass", (-.006, .002, 0), bevel=.0006, segs=1); [i.box(.0035, .0024, .005, "brass", (.001 + k * .005, .002, .0045), bevel=.0004, segs=1) for k in range(2)]; i.arc(.010, 0, 360, .0009, "steel_i", (-.043, .003, 0), (90, 0, 0), 16, 4)
    i.box(.046, .005, .026, "wood", (-.073, .0025, .002), (0, 8, 0), .0015, 1); i.sticker("tag_56", .038, .020, 34, lambda p: (p.fill((.60, .44, .27)), p.text("56", 17, 9, 16, RED)), (-.073, .0053, .002), (-90, 8, 0), .8)


@module("stall_clean")   # stall 56 as she left it: a counter of steel, a deep pan, scrubbed, its lid beside it, the ladle on its hook, an apron folded on the board; 1.9 x .95 x .75
def stall_clean(i):
    i.box(1.90, .04, .75, "steel_pan", (0, .91, 0), bevel=.004, segs=1); i.box(1.84, .80, .68, "steel_pan", (0, .49, 0), bevel=.006, segs=1); [i.box(.56, .60, .006, "steel_i", (-.61 + k * .61, .46, .343), bevel=.004, segs=1) for k in range(3)]; [i.box(.12, .012, .016, "black", (-.61 + k * .61, .72, .352), bevel=.003, segs=1) for k in range(3)]; [i.cyl(.03, .09, "black", (sx * .86, .045, sz * .28), seg=10) for sx in (-1, 1) for sz in (-1, 1)]
    i.lathe([(0, 0), (.115, .002), (.215, .060), (.275, .150), (.290, .172), (.284, .175), (.262, .150), (.200, .070), (.105, .014), (0, .012)], "steel_pan", (-.42, .955, .02), seg=36); i.arc(.150, 0, 360, .014, "iron_i", (-.42, .950, .02), (90, 0, 0), 24, 6); i.arc(.288, 0, 360, .006, "steel_i", (-.42, 1.129, .02), (90, 0, 0), 36, 6); [i.arc(.050, 0, 180, .006, "steel_i", (-.42 + s * .288, 1.122, .02), (90, 0, s * -90), 12, 5) for s in (-1, 1)]
    i.lathe([(.225, 0), (.228, .006), (.120, .036), (.020, .046), (0, .046)], "steel_pan", (.18, .932, -.12), seg=30); i.blob(.040, .030, .040, "black", (.18, .990, -.12), nu=12, nv=8)
    i.box(.40, .026, .26, "wood", (.62, .944, .06), bevel=.006, segs=1); i.box(.27, .030, .19, "apron_blue", (.62, .972, .06), bevel=.012, segs=2); i.box(.268, .012, .186, "apron_blue", (.621, .992, .062), bevel=.006, segs=2); i.tube([(.50, .985, .15), (.47, .960, .19), (.52, .958, .22)], .005, "apron_blue", 5); i.sticker("apron_56", .10, .06, 42, lambda p: (p.fill((.05, .10, .25)), p.text("56", 21, 13, 21, (.92, .88, .76))), (.62, .9985, .07), (-90, 0, 0), .9)
    [i.rod((sx * .92, .93, -.34), (sx * .92, 1.95, -.34), .012, "steel_i", 7) for sx in (-1, 1)]; i.rod((-.92, 1.62, -.34), (.92, 1.62, -.34), .009, "steel_i", 7); i.tube([(-.62, 1.62, -.335), (-.62, 1.32, -.325), (-.62, 1.26, -.300)], .006, "steel_i", 6); i.lathe([(.055, .0), (.050, -.026), (0, -.034)], "steel_i", (-.62, 1.26, -.26), (70, 0, 0), 18); i.tube([(-.36, 1.62, -.335), (-.36, 1.34, -.325)], .006, "steel_i", 6); i.arc(.075, 0, 360, .004, "steel_i", (-.36, 1.265, -.320), (0, 0, 0), 22, 5); [i.rod((-.36 - .07, 1.265 + d, -.320), (-.36 + .07, 1.265 + d, -.320), .0018, "steel_i", 4, 0) for d in (-.04, -.02, 0, .02, .04)]


def _licence(p):
    p.fill((.92, .90, .82)); p.rect(3, 3, 134, 94, (.80, .74, .58)); p.rect(5, 5, 130, 90, (.94, .92, .85)); p.text("基隆市政府  攤販營業許可證", 70, 14, 9.5, RED); p.text("攤號  56", 47, 32, 13, INK); p.text("郭 秀 鳳", 47, 49, 14, INK, True, HAND); p.text("炸花枝  FRIED SQUID", 47, 65, 8, INK, False); p.text("KUO HSIU-FENG", 47, 77, 7.5, INK, False); p.rect(92, 24, 36, 46, (.55, .66, .74)); p.disc(110, 42, 9, (.86, .67, .52)); p.disc(110, 36.5, 9.8, (.13, .10, .09), 6.5); p.poly([(95, 70), (99, 56), (121, 56), (125, 70)], (.72, .26, .24)); p.disc(121, 82, 9, (.86, .40, .34)); p.text("府印", 121, 82, 8, (.94, .92, .85))


@module("licence_56")   # her licence in a plastic sleeve, for a wall: .28 x .20
def licence_56(i): i.box(.30, .22, .004, "glass", (0, 0, .002), bevel=0); i.sticker("licence_56", .28, .20, 140, _licence, (0, 0, .0045), (0, 0, 0), .3)


def _boat_month(p):
    p.fill((.95, .94, .90)); p.rect(0, 0, 72, 17, RED); p.text("8 月", 36, 9, 12, W); [p.text("日一二三四五六"[k], 7 + k * 9.6, 23, 6, RED if k in (0, 6) else INK) for k in range(7)]
    for d in range(31):
        r, c = divmod(d + 6, 7); x, y = 7 + c * 9.6, 33 + r * 10.5
        if y > 95: continue
        p.text(str(d + 1), x, y, 6.5, RED if c in (0, 6) else INK, False)
        if d < 21: p.line([(x - 3, y + 3), (x + 3, y - 3)], (.3, .34, .6), .8)
    x, y = 7 + 6 * 9.6, 33 + 3 * 10.5; p.disc(x, y, 5.6, (.95, .94, .90)); p.poly([(x - 5, y + 1), (x + 5, y + 1), (x + 3, y + 4), (x - 3.4, y + 4)], (.10, .22, .60)); p.line([(x, y + 1), (x, y - 5), (x + 3, y - 1), (x, y - 1)], (.10, .22, .60), .9)


@module("calendar_boat")   # a calendar; on one Saturday somebody has drawn a little boat: .24 x .34
def calendar_boat(i): i.box(.24, .34, .008, "paper", (0, 0, .004), bevel=0); i.sticker("calendar_boat", .236, .336, 71, _boat_month, (0, 0, .0085), (0, 0, 0), .8); i.cyl(.004, .010, "steel_i", (0, .160, .012), (90, 0, 0), 8)


@module("squid_tray")   # fried squid in a paper tray, two sticks in it
def squid_tray(i):
    i.box(.150, .004, .095, "paper", (0, .002, 0), bevel=0); [i.box(.150, .034, .003, "paper", (0, .019, s * .049), (s * 14, 0, 0), 0) for s in (-1, 1)]; [i.box(.003, .034, .095, "paper", (s * .077, .019, 0), (0, 0, -s * 14), 0) for s in (-1, 1)]; g = np.random.default_rng(7)
    [(i.arc(.017, 0, 360, .0062, "tofu_gold", (x, .018 + .014 * (k % 3), z), (90 + a, b, 0), 12, 6)) for k, (x, z, a, b) in enumerate(zip(g.uniform(-.050, .050, 13), g.uniform(-.026, .026, 13), g.uniform(-35, 35, 13), g.uniform(0, 180, 13)))]; [i.rod((.02 + s * .01, .03, 0), (.05 + s * .012, .135, .02), .0014, "wood", 4, 0) for s in (-1, 1)]


# ---- There's Rice
@module("shoes_rows")   # thirteen pairs of shoes in a hall, in three rows, toes to the door: 1.30 x .95, no two alike
def shoes_rows(i):
    g = np.random.default_rng(13); cols = ("black", "wood_dark", "cloth_grey", "white", "red", "blue", "cloth_navy", "olive", "grey_dark", "cream", "orange", "black", "teal" if "teal" in M else "blue")
    for k in range(13):
        r, c = divmod(k, 5); x, z = -.52 + c * .26 + (.13 if r == 2 else 0), -.33 + r * .33; a = float(g.uniform(-9, 9)); q = .82 if k in (3, 8) else 1.0; m = cols[k]
        for s in (-1, 1):
            i.at(x + s * .050 * q, 0, z + float(g.uniform(-.012, .012)), 0, a + s * 3, 0); i.blob(.086 * q, .026, .258 * q, "rubber" if m != "white" else "white", (0, .013, -.002), p=3.0, nu=12, nv=4) if not FAR(i) else i.blob(.086 * q, .070 * q, .258 * q, m, (0, .035 * q, 0), p=2.7, nu=7, nv=3)
            if FAR(i): continue
            i.blob(.082 * q, .066 * q, .150 * q, m, (0, .038 * q, .050 * q), p=2.7, nu=10, nv=6)
            if k % 4 != 2: i.blob(.084 * q, .078 * q, .115 * q, m, (0, .044 * q, -.072 * q), p=3.2, nu=10, nv=6); i.blob(.056 * q, .030 * q, .075 * q, "inside" if "inside" in M else "black", (0, .078 * q, -.072 * q), p=2.8, nu=9, nv=4)
            else: i.arc(.038 * q, 0, 180, .011, m, (0, .030, .040 * q), (0, 0, 0), 9, 5)
    i.at()


@module("umbrella_stand")   # a stand full of other people's umbrellas: .34 across, 1.0 high; nine of them
def umbrella_stand(i):
    i.lathe([(.150, 0), (.156, .010), (.165, .46), (.170, .475), (.160, .475), (.150, .020), (0, .018)], "steel_i", seg=26); g = np.random.default_rng(9); [i.arc(.166, 0, 360, .004, "steel_i", (0, y, 0), (90, 0, 0), 26, 4) for y in (.12, .36)] if not FAR(i) else None
    for k, m in enumerate(("black", "blue", "black", "red", "olive", "cloth_navy", "grey_dark", "yellow", "black")):
        t = k * .698; q = .095 if k else 0; x, z = q * math.cos(t), q * math.sin(t); dx, dz = .075 * math.cos(t) * bool(k), .075 * math.sin(t) * bool(k); h = .80 + float(g.uniform(0, .10))
        i.tube([(x, .03, z), (x + dx * .3, .32, z + dz * .3), (x + dx * .72, h - .12, z + dz * .72)], .024, m, 9); i.rod((x + dx * .72, h - .13, z + dz * .72), (x + dx, h, z + dz), .006, "steel_i", 6, 0); i.tube([(x + dx, h - .01, z + dz), (x + dx * 1.06, h + .07, z + dz * 1.06), (x + dx * 1.06 + .030, h + .098, z + dz * 1.06), (x + dx * 1.06 + .056, h + .075, z + dz * 1.06)], .009, "wood_dark" if k % 2 else "black", 7)


@module("table_lin")   # Grandma Lin's round table: eleven bowls shoulder to shoulder, thin soup, one dish, pickles; 1.7 across, eleven stools of four kinds
def table_lin(i):
    r = .85; _round_table(i, r, "melamine", drop=.05); y = .754
    for k in range(11):
        t = 2 * math.pi * k / 11 + .14; c, s = math.cos(t), math.sin(t); _place(i, .68 * c, y, .68 * s, .055, "blue", math.degrees(t), None, -.18 if k % 4 != 1 else None); _seat(i, 1.15 * c, 1.15 * s, ("red_plastic", "blue", "wood", "cream")[(k * 5) % 4], math.degrees(t), (.45, .45, .43, .46)[(k * 5) % 4])
    _bowl(i, .02, y, .04, .165, "porc_w", "soup", .72, seg=30); g = np.random.default_rng(5); [i.blob(.034, .008, .018, "greens", (.02 + a, y + .104, .04 + b), (0, d, 0), nu=8, nv=4) for a, b, d in ([] if FAR(i) else zip(g.uniform(-.10, .10, 7), g.uniform(-.10, .10, 7), g.uniform(0, 180, 7)))]; i.tube([(.10, y + .10, .06), (.22, y + .20, .12), (.27, y + .23, .14)], .008, "steel_i", 6)
    for x, z, m in ((-.30, .22, "greens"), (.30, -.22, "tofu_dark"), (-.26, -.26, "oil_red")): i.lathe([(0, .004), (.050, .004), (.078, .026), (.081, .028), (.074, .026), (0, .010)], "porc_w", (x, y, z), seg=18 if not FAR(i) else 7); [i.blob(.026, .016, .020, m, (x + a, y + .024, z + b), (0, d, 0), nu=8, nv=4) for a, b, d in ([(0, 0, 0)] if FAR(i) else zip(g.uniform(-.035, .035, 5), g.uniform(-.035, .035, 5), g.uniform(0, 180, 5)))]


@module("rice_bin")   # a rice bin with its lid on: .36 x .42 x .36; one can sit on it
def rice_bin(i): i.box(.36, .37, .36, "bin_plastic", (0, .185, 0), bevel=.018, segs=2); i.box(.38, .05, .38, "blue", (0, .392, 0), bevel=.014, segs=2); i.sticker("rice_bin", .20, .20, 60, lambda p: (p.fill((.72, .74, .70)), p.text("米", 30, 30, 44, RED)), (0, .19, .1806), (0, 0, 0), .5)


@module("rice_bin_open")   # the same, open, one cup left at the bottom of it, the lid against its side
def rice_bin_open(i):
    [i.box(.36 if s else .012, .37, .012 if s else .36, "bin_plastic", ((0 if s else q * .174), .185, (q * .174 if s else 0)), bevel=.004, segs=1) for s in (0, 1) for q in (-1, 1)]; i.box(.35, .012, .35, "bin_plastic", (0, .008, 0), bevel=0); i.blob(.20, .030, .17, "rice_w", (.03, .016, -.02), p=2.3, rough=.003, seed=4, nu=18, nv=7)
    i.lathe([(.034, 0), (.038, .070), (.036, .070), (.032, .004), (0, .004)], "steel_i", (-.06, .018, .05), (0, 0, 62), 16); i.box(.38, .05, .38, "blue", (.30, .185, .0), (0, 0, 78), .014, 2); i.sticker("rice_bin", .20, .20, 60, None, (0, .19, .1806), (0, 0, 0), .5)


@module("wok_rice")   # a wok on a gas ring, congee stretched thin, a wooden spoon in it
def wok_rice(i): i.lathe([(.060, 0), (.075, .010), (.205, .110), (.212, .114), (.200, .114), (.070, .020), (0, .012)], "iron_i", seg=28); i.lathe([(.185, .096), (0, .100)], "rice_w", seg=26); [i.arc(.040, 0, 180, .007, "iron_i", (s * .205, .110, 0), (0, 90, 0), 10, 5) for s in (-1, 1)]; i.tube([(.02, .085, .02), (.14, .16, .08), (.27, .24, .15)], .009, "wood", 7); i.blob(.075, .012, .050, "wood", (.01, .092, .015), (0, -30, 12), nu=12, nv=5)


@module("box_meals")   # a case of airline meals, .52 x .24 x .36, steel corners, a card in its window: 7 chicken
def box_meals(i): i.box(.52, .24, .36, "meal_box", (0, .12, 0), bevel=.010, segs=2); [i.box(.024, .246, .024, "steel_i", (sx * .250, .12, sz * .170), bevel=.005, segs=1) for sx in (-1, 1) for sz in (-1, 1)]; i.box(.14, .020, .014, "black", (0, .205, .185), bevel=.004, segs=1); i.sticker("meal_card", .20, .10, 68, lambda p: (p.fill((.93, .92, .86)), p.text("雞肉飯", 34, 11, 15, INK), p.text("CHICKEN  ×7", 34, 25, 8, INK, False)), (0, .115, .1808), (0, 0, 0), .7)


@module("box_meals_veg")   # and the one with the vegetarian ones
def box_meals_veg(i): i.box(.52, .24, .36, "meal_box", (0, .12, 0), bevel=.010, segs=2); [i.box(.024, .246, .024, "steel_i", (sx * .250, .12, sz * .170), bevel=.005, segs=1) for sx in (-1, 1) for sz in (-1, 1)]; i.box(.14, .020, .014, "black", (0, .205, .185), bevel=.004, segs=1); i.sticker("meal_card_veg", .20, .10, 68, lambda p: (p.fill((.80, .90, .74)), p.text("素食", 34, 11, 15, (.05, .30, .08)), p.text("VEGETARIAN  ×9", 34, 25, 8, INK, False)), (0, .115, .1808), (0, 0, 0), .7)


@module("trolley_field")   # a flat trolley with a push bar, for boxes: 1.15 x .62, its deck at .24, the bar at -x
def trolley_field(i):
    i.box(1.15, .030, .62, "cater_blue", (0, .225, 0), bevel=.006, segs=1); i.box(1.17, .036, .64, "black", (0, .214, 0), bevel=.010, segs=1); [(i.cyl(.080, .036, "rubber", (sx * .46, .080, sz * .25), (90, 0, 0), 18, .006), i.cyl(.040, .042, "steel_i", (sx * .46, .080, sz * .25), (90, 0, 0), 14, .003), i.box(.050, .120, .060, "steel_i", (sx * .46, .150, sz * .25), bevel=.004, segs=1)) for sx in (-1, 1) for sz in (-1, 1)]
    i.tube([(-.56, .235, -.27), (-.60, .80, -.27), (-.61, .93, -.24), (-.61, .95, -.18), (-.61, .95, .18), (-.61, .93, .24), (-.60, .80, .27), (-.56, .235, .27)], .015, "steel_i", 8); i.tube([(-.58, .58, -.27), (-.58, .58, .27)], .011, "steel_i", 7)
