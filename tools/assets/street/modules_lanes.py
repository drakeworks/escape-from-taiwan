"""What the side stories of the lanes turn on (WP-215, checkpoint 0257): order 2291, class 3-2, one last song. As modules.py: metres, the front to +z,
foot at y 0."""
import math
import numpy as np
from modules import module, FAR, M, K, W, bar
import modules_side
INK = (.12, .12, .14); BLUE = (.10, .16, .46); RED = (.74, .10, .08); PAPER = (.94, .92, .86); CHALK = (.90, .92, .88); HAND = "SignHand"
M.update({"rider_box": ((.02, .30, .33), .85, 0, None), "rider_edge": ((.02, .16, .18), .8, 0, None), "foil": ((.70, .71, .72), .28, .75, None), "reflect": ((.82, .83, .80), .3, .2, None), "kraft": ((.55, .40, .24), .9, 0, None),
          "bag_stripe": ((.86, .84, .80), .35, 0, None), "bag_red": ((.74, .14, .12), .35, 0, None), "congee": ((.90, .87, .78), .25, 0, None), "ginger": ((.86, .72, .34), .5, 0, None), "helmet": ((.80, .78, .72), .18, 0, None),
          "chalkgreen": ((.035, .125, .085), .85, 0, None), "horn_grey": ((.55, .57, .56), .45, .1, None), "jiao": ((.40, .035, .030), .35, 0, None), "jiao_flat": ((.62, .10, .07), .6, 0, None), "jacket": ((.045, .075, .17), .95, 0, None),
          "jacket_w": ((.86, .86, .84), .9, 0, None), "rope_white": ((.82, .80, .72), .9, 0, None), "lace": ((.92, .90, .84), .95, 0, None), "kara": ((.055, .050, .055), .35, 0, None), "kara_wood": ((.24, .115, .06), .45, 0, None),
          "gilt": ((.55, .38, .10), .3, .7, None), "led_r": ((.85, .06, .03), .3, 0, None)})


# ---- Order 2291
@module("rider_box")   # the box on a rider's scooter, open, clean and empty: .44 x .42 x .44, its foot at y 0, its lid thrown back (to -z)
def rider_box(i):
    w, h, t = .44, .42, .022
    for x, z, sx, sz in ((0, w / 2, w, t), (0, -w / 2, w, t), (w / 2, 0, t, w), (-w / 2, 0, t, w)):
        i.box(sx + (t if sx > sz else 0), h, sz, "rider_box", (x, h / 2, z), bevel=.008, segs=2); i.box(sx - .02 if sx > sz else .004, h - .03, sz - .02 if sz > sx else .004, "foil", (x * .945, h / 2 + .006, z * .945), bevel=0)
    i.box(w, .020, w, "rider_edge", (0, .010, 0), bevel=.004, segs=1); i.box(w - .04, .004, w - .04, "foil", (0, .024, 0), bevel=0)
    i.at(0, h, -w / 2, -112); i.box(w + .03, .022, w + .02, "rider_box", (0, .010, w / 2), bevel=.008, segs=2); i.box(w - .03, .004, w - .04, "foil", (0, -.003, w / 2), bevel=0); i.at()
    [i.box(w + .026, .024, .003, "reflect", (0, y, w / 2 + .0125), bevel=0) for y in (.075,)]; [i.box(.003, .024, w + .026, "reflect", (s * (w / 2 + .0125), .075, 0), bevel=0) for s in (-1, 1)]
    def art(p): p.fill((.02, .30, .33)); p.text("快 送 到", 75, 26, 34, W); p.text("KUAI SONG DAO", 75, 56, 12, (.96, .80, .24)); p.poly([(12, 74), (138, 74), (130, 80), (4, 80)], (.96, .80, .24))
    i.sticker("rider_ad", .30, .18, 150, art, (0, .245, w / 2 + .0122), rough=.6); i.sticker("rider_ad", .30, .18, 150, art, (w / 2 + .0122, .245, 0), (0, 90, 0), rough=.6); i.sticker("rider_ad", .30, .18, 150, art, (-w / 2 - .0122, .245, 0), (0, -90, 0), rough=.6)


@module("helmet_rider")   # his helmet, hung on the mirror by its strap: hung from y 0, it is .30 below
def helmet_rider(i):
    i.at(0, -.24, 0, 14, 0, 8); i.lathe([(.112, -.045), (.126, -.050), (.131, -.040), (.132, .005), (.124, .050), (.102, .092), (.064, .118), (0, .127)], "helmet", seg=26); i.lathe([(.113, -.046), (.110, .0), (.080, .06), (0, .08)], "black", seg=18); [i.lathe([(.1325, y), (.1345, y + .003), (.1345, y + .013), (.1325, y + .016)], "rider_box", seg=26) for y in (-.012,)]
    [i.box(.047, .085, .004, "glass_dark" if "glass_dark" in M else "black", (.148 * math.sin(a), -.030, .148 * math.cos(a)), (10, math.degrees(a), 0), 0) for a in np.radians((-52, -34, -17, 0, 17, 34, 52))]; [i.cyl(.013, .010, "steel", (s * .134, .012, .030), (0, 0, 90), 12, .001) for s in (-1, 1)]; i.at(); i.tube([(-.115, -.24, .02), (-.085, -.10, .0), (0, .004, 0), (.085, -.10, 0), (.115, -.24, .02)], .0055, "black", 5); i.sticker("h_blood", .075, .032, 75, lambda p: (p.fill(W), p.text("A-JIE", 37, 12, 17, INK), p.text("O+", 37, 25, 9, RED)), (.016, -.182, .1220), (-22, 6, 8), .6)


def _order(p, big="2"):
    p.fill((.93, .95, .95)); p.rect(0, 0, 160, 16, (.02, .34, .37)); p.text("ORDER 2291", 48, 8, 11, W); p.text("快送到", 138, 8, 9, (.98, .82, .28)); p.rect(4, 20, 78, 54, (.80, .86, .82)); [p.line(l, (.97, .97, .95), 4) for l in ([(4, 38), (82, 34)], [(30, 20), (36, 74)], [(60, 20), (58, 74)], [(4, 60), (82, 62)])]
    p.line([(20, 61), (34, 60), (33, 37), (58, 36)], (.10, .42, .78), 2.4); p.disc(33, 48, 4.4, (.02, .34, .37)); p.disc(58, 36, 3.6, RED); p.text("粥 ×1", 121, 29, 13, INK); p.text("不要蔥", 121, 43, 11, RED); p.rect(88, 52, 66, 22, (.98, .82, .28), 4); p.text(big + " 分鐘", 121, 60, 11, INK); p.text(big + " min away", 121, 70, 6.5, INK)


@module("phone_order")   # what the phone in the holder shows (over phone_mount's own screen)
def phone_order(i): i.sticker("order_live", .152, .072, 160, _order, (0, .1629, -.0001), (-25, 0, 0), .15)


@module("phone_sill")   # the same phone, lying on a windowsill, plugged in
def phone_sill(i): i.box(.168, .010, .084, "gunmetal", (0, .005, 0), bevel=.004, segs=2); i.sticker("order_live", .152, .072, 160, _order, (0, .0104, 0), (-90, 0, 0), .15); i.tube([(.084, .005, 0), (.12, .004, .004), (.17, .004, -.03), (.21, .003, .02), (.27, .003, .0)], .0022, "white", 5); i.box(.016, .007, .012, "white", (.090, .005, 0), bevel=.001, segs=1)


NOTES = (("謝謝外送員", "The baby ate."), ("我們四個人", "Enough for six."), ("下次留個名字", "Your name?"), ("謝謝", "Thank you"))


def _bag_note(i, k):
    """A paper bag folded flat, hung on its string, a note clipped to it (behind at z 0, the hook at y 0)."""
    i.tube([(-.05, -.115, .008), (-.03, -.03, .009), (0, 0, .010), (.03, -.03, .009), (.05, -.115, .008)], .0018, "rope_white", 5); i.box(.235, .300, .010, "kraft", (0, -.262, .007), (0, 0, (-2, 3, -4, 2)[k]), .002, 1); i.box(.236, .004, .012, "wood_dark", (0, -.205, .007), (0, 0, (-2, 3, -4, 2)[k]), 0)
    zh, en = NOTES[k]
    def art(p): p.fill((.96, .94, .80) if k % 2 else PAPER); p.text(zh, 70, 34, 21, BLUE if k != 1 else INK, False, HAND); p.text(en, 70, 68, 18, BLUE if k != 1 else INK, False, HAND); p.line([(28, 84), (108, 82 - k)], (.45, .45, .5), 1.5)
    i.sticker("bag_note%d" % k, .150, .110, 140, art, (.012, -.268, .0135), (0, 0, (4, -3, 6, -5)[k]), .95); i.box(.012, .034, .014, "steel", (.012, -.222, .010), (0, 0, 6), .001, 1)


@module("bag_note_0")   # an empty bag, folded, on somebody's gate, with a note: the baby ate
def bag_note_0(i): _bag_note(i, 0)


@module("bag_note_1")   # we are four
def bag_note_1(i): _bag_note(i, 1)


@module("bag_note_2")   # tell us your name
def bag_note_2(i): _bag_note(i, 2)


@module("bag_note_3")   # the other eleven say thank you
def bag_note_3(i): _bag_note(i, 3)


@module("bag_meal")   # a full one: a striped plastic bag, a bowl in it, tied (the hook at y 0, behind at z 0)
def bag_meal(i):
    [i.tube([(s * .070, -.150, .075), (s * .055, -.070, .050), (s * .016, -.010, .016), (0, 0, .012)], .006, "bag_red", 5) for s in (-1, 1)]; i.blob(.190, .165, .150, "bag_stripe", (0, -.225, .078), p=2.9, rough=.004, seed=4, nu=24, nv=12)
    if not FAR(i): [i.tube([(x, -.150 - .012 * abs(x) * 20, .078 + .060), (x * 1.06, -.225, .078 + .0765), (x, -.295, .078 + .056)], .0036, "bag_red", 4) for x in (-.066, -.040, -.014, .014, .040, .066)]
    i.sticker("bag_smile", .09, .07, 60, lambda p: (p.fill((.86, .84, .80)), p.text("趁熱吃", 30, 23, 17, RED, True, HAND)), (0, -.225, .1575), rough=.5)


@module("bowl_congee")   # a bowl of congee, no scallions: ginger, a spoon in it
def bowl_congee(i):
    i.lathe([(0, .006), (.032, .006), (.034, 0), (.038, 0), (.040, .014), (.062, .030), (.082, .066), (.085, .073), (.081, .072), (.060, .036), (0, .030)], "porc_w", seg=30); i.lathe([(.0765, .060), (.040, .0625), (0, .063)], "congee", seg=24); g = np.random.default_rng(3); [i.box(.018, .0022, .0026, "ginger", (x, .0645, z), (0, a, 0), 0) for x, z, a in zip(g.uniform(-.022, .022, 11), g.uniform(-.022, .022, 11), g.uniform(0, 180, 11))]
    i.arc(.0835, 0, 360, .0022, "blue", (0, .0725, 0), (90, 0, 0), 30, 5); i.tube([(.030, .058, .020), (.066, .080, .046), (.112, .106, .078)], .0052, "porc_w", 7, flat=.6)


# ---- Class 3-2
@module("bowls_down")   # thirty-one bowls standing upside down on a table: 1.40 x .62
def bowls_down(i):
    for k in range(31):
        x, z = -.63 + (k % 8) * .18 + (.0 if k < 24 else .09), -.24 + (k // 8) * .16
        i.lathe([(0, .060), (.024, .060), (.0255, .066), (.030, .066), (.031, .052), (.050, .040), (.066, .008), (.0685, 0), (.064, 0)] if not FAR(i) else [(0, .064), (.030, .064), (.050, .040), (.0685, 0)], "porc_w", (x, 0, z), seg=12); FAR(i) or i.arc(.0665, 0, 360, .0024, "blue", (x, .006, z), (90, 0, 0), 12, 4)


@module("pillow_nap")   # what one sleeps on at school from half past twelve to one: .30 x .08 x .20
def pillow_nap(i): i.blob(.300, .085, .200, "tint_cloth", (0, .040, 0), p=3.2, rough=.004, seed=6, nu=20, nv=8)


@module("board_exam")   # the classroom's blackboard, 3.60 x 1.20 (behind at z 0, its foot at y 0): days to the exam; the number itself is another part
def board_exam(i):
    i.box(3.60, 1.20, .025, "wood_pale", (0, .60, .012), bevel=.006, segs=1)
    def art(p):
        q = p.w / 1024; g = np.random.default_rng(5); T = lambda t, x, y, z, c=CHALK, b=True: p.text(t, x * q, y * q, z * q, c, b, HAND)
        p.fill((.055, .165, .115)); [p.disc(x * q, y * q, z * q, (.085, .20, .145), z * q * .35) for x, y, z in zip(g.uniform(40, 1000, 16), g.uniform(30, 300, 16), g.uniform(40, 150, 16))]
        p.disc(800 * q, 206 * q, 92 * q, (.13, .245, .19), 62 * q); T("離 學 測", 560, 96, 66); T("Days to the exam", 560, 166, 36, CHALK, False); T("天", 930, 214, 60)
        T("三年二班", 120, 46, 40, (.95, .86, .52)); [T(t, 160, 116 + k * 44, 30, CHALK, False) for k, t in enumerate(("1. 安靜", "2. 點名要舉手", "3. 等有人來", "Wait. Be quiet."))]; T("值日生", 960, 34, 26); T("19", 960, 72, 30)
    i.sticker("board_exam", 3.44, 1.04, 620, art, (0, .61, .0256), rough=.92); i.box(3.44, .022, .070, "wood_pale", (0, .070, .055), bevel=.004, segs=1); [i.box(.075, .010, .011, c, (x, .087, .060), (0, a, 0), .002, 1) for x, a, c in ((.3, 10, "white"), (.42, -24, "white"), (1.1, 4, "tape_red"))]; i.box(.14, .045, .055, "wood_dark", (.75, .104, .055), (0, 8, 0), .004, 1)


@module("horn_school")   # a school's horn loudspeaker on its bracket (behind at z 0, its middle at y 0)
def horn_school(i):
    i.box(.09, .16, .012, "steel_dark", (0, 0, .006), bevel=.002, segs=1); i.rod((0, 0, .01), (0, 0, .14), .012, "steel_dark", 8); i.at(0, 0, .16, 8); i.lathe([(.215, .20), (.205, .205), (.120, .115), (.070, .045), (.050, -.01), (.058, -.02), (.058, -.10), (.045, -.115), (0, -.115)], "horn_grey", (0, 0, .02), (90, 0, 0), 26); i.lathe([(.060, .14), (.058, .15), (0, .165)], "horn_grey", (0, 0, .02), (90, 0, 0), 18); i.at(); i.tube([(0, -.02, .06), (.03, -.10, .04), (.02, -.26, .008), (.02, -.60, .006)], .005, "black", 5)


@module("tape_rack")   # the broadcast room's rack by the door: an amplifier, a tape deck that runs, the bell's clock and its battery: .56 x 1.30 x .42
def tape_rack(i):
    i.box(.56, 1.30, .40, "gunmetal", (0, .65, -.01), bevel=.006, segs=1); f = .192
    i.box(.50, .24, .012, "steel_i", (0, 1.13, f), bevel=.002, segs=1); [i.cyl(.019, .018, "black", (-.19 + k * .075, 1.09, f + .012), (90, 0, 0), 14, .002) for k in range(6)]; [i.box(.10, .055, .004, "black", (x, 1.19, f + .007), bevel=0) for x in (-.13, .0)]; [i.sticker("vu", .090, .046, 60, None, (x, 1.19, f + .0096), rough=.3) for x in (-.13, .0)]; i.box(.014, .014, .010, "led_r", (.19, 1.19, f + .008), bevel=0)
    i.box(.50, .30, .012, "black", (0, .82, f), bevel=.002, segs=1); i.box(.24, .150, .010, "grey_dark", (-.08, .85, f + .008), bevel=.004, segs=1); i.box(.20, .110, .004, "glass_dark" if "glass_dark" in M else "inside", (-.08, .85, f + .0145), bevel=0); i.box(.105, .066, .004, "cream", (-.08, .85, f + .0170), bevel=.002, segs=1); [i.cyl(.0105, .004, "white", (-.08 + s * .024, .848, f + .0195), (90, 0, 0), 10, 0) for s in (-1, 1)]; i.sticker("tape_lbl", .090, .020, 200, lambda p: (p.fill(PAPER), p.text("三年二班 A", 45, 10, 12, BLUE, False, HAND)), (-.08, .871, f + .0193), rough=.8)
    [i.box(.034, .020, .012, "steel_i", (-.18 + k * .040, .735, f + .010), bevel=.002, segs=1) for k in range(6)]; i.sticker("deck_cnt", .090, .036, 120, lambda p: (p.fill((.02, .02, .02)), p.text("0 1 9", 60, 24, 28, (.95, .35, .12))), (.17, .87, f + .0075), rough=.3); i.box(.012, .012, .008, "led_r", (.17, .81, f + .010), bevel=0)
    i.box(.50, .20, .012, "cream", (0, .545, f), bevel=.002, segs=1); i.round("bell_clock", .070, 90, lambda p: (p.fill(W), [p.line([(63 + 50 * math.sin(a), 63 - 50 * math.cos(a)), (63 + 58 * math.sin(a), 63 - 58 * math.cos(a))], INK, 4) for a in np.arange(0, 6.28, .5236)], p.line([(63, 63), (47, 34)], INK, 5), p.line([(63, 63), (74, 20)], INK, 3)), (-.13, .545, f + .0075), (0, 0, 0)); i.sticker("bell_lbl", .16, .09, 90, lambda p: (p.fill((.86, .83, .70)), p.text("校 鐘", 45, 15, 18, INK), p.text("07:30", 45, 36, 15, RED)), (.10, .555, f + .0075), rough=.7)
    i.box(.40, .24, .26, "grey_dark", (0, .19, .02), bevel=.006, segs=1); [i.cyl(.014, .03, c, (s * .12, .325, .06), (0, 0, 0), 10, .002) for s, c in ((-1, "led_r"), (1, "black"))]; [i.tube([(s * .12, .34, .06), (s * .15, .39, .12), (s * .20, .44, .17), (s * .20, .50, .188)], .006, c, 5) for s, c in ((-1, "tape_red"), (1, "black"))]


@module("tape_case")   # a cassette's case, lying by the deck, its card up
def tape_case(i): i.box(.110, .016, .070, "clear_pvc", (0, .008, 0), bevel=.002, segs=1); i.sticker("tape_card", .104, .064, 260, lambda p: (p.fill(PAPER), p.text("A 面  每天早上", 135, 38, 27, BLUE, False, HAND), p.text("Side A: every morning", 130, 68, 17, BLUE, False, HAND), p.line([(16, 86), (254, 84)], (.6, .6, .65), 1.5), p.text("B 面  有人來的時候", 135, 110, 27, BLUE, False, HAND), p.text("Side B: when somebody comes", 130, 140, 15.5, BLUE, False, HAND)), (0, .0165, 0), (-90, 0, 0), .5)


@module("moon_block")   # one of the two: a crescent of red wood, round above and flat below: .15 long, lying on its flat side
def moon_block(i):
    nu, nv = (26, 9) if not FAR(i) else (10, 4); f = lambda u: max(math.sin(u), 0) ** .55
    def P(u, v): w, h = .026 * f(u) + .0012, .036 * f(u) + .0015; c = np.array([.068 * math.cos(u), 0, -.046 * math.sin(u)]); n = np.array([math.cos(u), 0, -.68 * math.sin(u)]); n /= np.linalg.norm(n); return c + n * w * math.cos(v) + np.array([0, h * math.sin(v), 0])
    def Q(u, v): d = 1e-3; a, b = P(min(u + d, math.pi), v) - P(max(u - d, 0), v), P(u, v + d) - P(u, v - d); q = np.cross(b, a); q = q / max(np.linalg.norm(q), 1e-12); return q if q @ np.array([math.cos(u) * math.cos(v), math.sin(v) + .01, -math.sin(u) * math.cos(v)]) > 0 else -q
    V, N, C, R, U = [], [], [], [], []; col, ro, me, _ = M["jiao"]; flat, fr = M["jiao_flat"][:2]; T = i.T; rm = np.array(T.to_3x3()); of = np.array(T.translation)
    def face(ps, ns, c, r):
        if np.cross(ps[1] - ps[0], ps[2] - ps[0]) @ sum(ns) < 0: ps, ns = ps[::-1], ns[::-1]
        for p, n in zip(ps, ns): V.append(rm @ p + of); N.append(rm @ n); C.append(c); R.append((r, me)); U.append((.004, .004))
    us = [math.pi * (.0003 + .9994 * k / nu) for k in range(nu + 1)]; vs = [math.pi * k / nv for k in range(nv + 1)]; dn = np.array([0, -1., 0])
    for a, b in zip(us, us[1:]):
        for c, d in zip(vs, vs[1:]): [face([P(*q) for q in t], [Q(*q) for q in t], col, ro) for t in (((a, c), (b, c), (b, d)), ((a, c), (b, d), (a, d)))]
        [face([P(*q) for q in t], [dn] * 3, flat, fr) for t in (((a, 0), (b, 0), (b, math.pi)), ((a, 0), (b, math.pi), (a, math.pi)))]
    i.parts.append((V, N, C, R, U))


def _jackets(i, n):
    """n school jackets on a line 4 m long, hung from y 0."""
    i.rod((-2, 0, 0), (2, 0, 0), .0035, "white", 4, 0); g = np.random.default_rng(n)
    for k in range(n):
        x = -1.72 + k * 3.44 / 7; a = g.uniform(-5, 5); i.at(x, -.02, 0, 0, g.uniform(-8, 8), a)
        i.slab([(-.10, 0), (-.20, -.05), (-.245, -.42), (-.175, -.43), (-.155, -.16), (-.165, -.62), (.165, -.62), (.155, -.16), (.175, -.43), (.245, -.42), (.20, -.05), (.10, 0), (0, -.045)], .045, "jacket", "z", (0, 0, 0), (0, 0, 0), .012, 2); i.box(.006, .55, .048, "jacket_w", (0, -.335, 0), bevel=0)
        [i.box(.020, .34, .050, "jacket_w", (s * .207, -.235, 0), (0, 0, s * 6.5), 0) for s in (-1, 1)]; i.box(.32, .035, .047, "jacket_w", (0, -.600, 0), bevel=0); i.sticker("jk_%d" % k if n == 8 else "jk_%d" % (k + 8), .07, .03, 90, lambda p, k=k: (p.fill((.05, .08, .18)), p.text("3-2", 26, 19, 20, (.95, .86, .52)), p.text(str(k + 1 if n == 8 else k + 9), 66, 19, 21, W)), (.075, -.17, .0236), rough=.9); i.at()


@module("jackets_8")   # eight school jackets on a line, each with its number
def jackets_8(i): _jackets(i, 8)


@module("jackets_7")   # seven
def jackets_7(i): _jackets(i, 7)


@module("rope_bit")   # a metre of skipping rope, along z from 0, a little slack in it (drawn as long as it has to be)
def rope_bit(i): i.tube([(0, -.18 * math.sin(math.pi * k / 8), k / 8) for k in range(9)], .008, "rope_white", 6)


# ---- One last song
@module("karaoke")   # Uncle Bao's machine: 1.04 x 1.18 x .52: two loudspeakers in walnut, an amplifier with too many knobs, a little screen, two microphones
def karaoke(i):
    i.box(1.04, 1.08, .50, "kara_wood", (0, .59, 0), bevel=.010, segs=2); i.box(.98, 1.02, .010, "kara", (0, .59, .252), bevel=.004, segs=1); f = .258; [i.cyl(.030, .036, "black", (x, .026, z), (0, 0, 90), 10) for x in (-.44, .44) for z in (-.18, .18)]
    for s in (-1, 1):
        [(i.lathe([(q, 0), (q * .97, .012), (q * .80, .004), (q * .62, -.012), (q * .30, -.03), (q * .26, -.012), (0, -.004)], "black", (s * .27, y, f), (90, 0, 0), 28), i.arc(q, 0, 360, .006, "gilt", (s * .27, y, f + .008), (0, 0, 0), 32, 6)) for q, y in ((.165, .30), (.072, .575))]
    i.box(.96, .17, .016, "steel_i", (0, .78, f), bevel=.003, segs=1); [i.cyl(.0165, .022, "gilt", (-.41 + k * .066, .755, f + .018), (90, 0, 0), 16, .002) for k in range(8)]; [i.cyl(.030, .030, "gilt", (x, .775, f + .020), (90, 0, 0), 22, .003) for x in (.19, .30)]; [i.box(.012, .050, .006, "led_g" if k < 6 else "led_a" if k < 8 else "led_r", (-.40 + k * .024, .825, f + .010), bevel=0) for k in range(10)]
    i.sticker("kara_echo", .22, .028, 150, lambda p: (p.fill((.44, .45, .46)), p.text("迴音 ECHO", 50, 10, 13, RED), p.text("音量", 125, 10, 13, INK)), (.265, .826, f + .0085), rough=.4); i.sticker("kara_name", .34, .060, 160, lambda p: (p.fill((.05, .05, .055)), p.text("金嗓 GOLDEN THROAT", 80, 14, 14, (.90, .68, .22))), (0, .915, f + .006), rough=.4)
    i.box(.54, .34, .30, "kara", (0, 1.30, -.02), bevel=.012, segs=2); i.box(.46, .27, .006, "inside", (0, 1.30, .132), bevel=0); [i.rod((s * .33, 1.13, .10), (s * .33, 1.235, .13), .013, "black", 10) for s in (-1, 1)]; [i.blob(.052, .052, .052, "steel_i", (s * .33, 1.262, .138), nu=14, nv=9) for s in (-1, 1)]; [i.tube([(s * .33, 1.13, .10), (s * .40, 1.10, .22), (s * .46, .90, .285), (s * .40, .72, .275)], .0055, "black", 5) for s in (-1, 1)]


def _lace(i, w, d, drop):
    """A crocheted cloth over something w x d: zigzag to its edge."""
    n = 9; i.box(w + .012, .004, d + .012, "lace", (0, .003, 0), bevel=0)
    for a, b, fx in ((w, d, 0), (d, w, 1)):
        for s in (-1, 1):
            for k in range(n):
                x = -a / 2 + (k + .5) * a / n; q = a / n / 2; P = [(-q, 0), (q, 0), (q, -drop * .72), (0, -drop), (-q, -drop * .72)]
                r = (0, 0 if fx == 0 else 90, 0); c = (x, .003, s * (b / 2 + .008)) if fx == 0 else (s * (b / 2 + .008), .003, x)
                i.slab(P, .003, "lace", "z", c, r, 0, 1, holes=()); [i.cyl(.0095, .0045, "kara", ((c[0] + dx * (1 - fx)), -drop * yy, c[2] + dx * fx), (90, 0, 0) if fx == 0 else (90, 90, 0), 6, 0) for dx, yy in ((-q * .5, .35), (q * .5, .35), (0, .62))] if not FAR(i) else 0


@module("lace_kara")   # the lace cloth over the machine's screen and its shoulders (its top at y 0: at 1.475 over the machine)
def lace_kara(i): _lace(i, .60, .36, .30); i.at(0, -.340, 0); _lace(i, 1.05, .51, .26); i.at()


@module("lace_fold")   # the same, folded, on a chair
def lace_fold(i): [i.box(.30 - k * .01, .010, .22, "lace", (0, .006 + k * .011, 0), (0, k * 2, 0), .003, 1) for k in range(4)]


@module("kara_score")   # what its screen says when somebody has got through a whole song: 100 (in place of the screen, its middle at y 0)
def kara_score(i): i.sticker("kara_100", .45, .26, 170, lambda p: (p.fill((.10, .02, .16)), [p.line([(85 + 100 * math.cos(a) * .4, 49 + 70 * math.sin(a) * .4), (85 + 100 * math.cos(a), 49 + 70 * math.sin(a))], (.95, .72, .15), 2) for a in np.arange(0, 6.28, .35)], p.text("100", 85, 48, 50, (1, .93, .35)), p.text("POINTS  滿分", 85, 84, 13, W)), (0, 0, .002), rough=.2)


@module("kara_screen")   # the words of a song going by on it
def kara_screen(i): i.sticker("kara_song", .45, .26, 170, lambda p: (p.fill((.05, .14, .30)), p.disc(146, 20, 11, (.85, .85, .72)), p.poly([(0, 100), (0, 70), (44, 54), (90, 72), (130, 58), (172, 76), (172, 100)], (.03, .08, .16)), p.text("雨滴在窗", 85, 38, 23, (1, .93, .35)), p.text("Rain on the window", 85, 62, 12.5, W)), (0, 0, .002), rough=.2)


@module("letters_wall")   # thirty-one letters of complaint in frames, on a wall (behind at z 0, its middle at y 0): 2.5 x 1.5
def letters_wall(i):
    for k in range(31):
        r, c = divmod(k, 8); x, y = -1.08 + c * .31 + (.155 if r == 3 else 0), .54 - r * .36; t = ((k * 37) % 5 - 2) * .5
        i.box(.235, .300, .018, ("wood_dark", "gilt", "wood_pale", "black")[(k * 7) % 4], (x, y, .010), (0, 0, t), .003, 1); i.sticker("complaint%d" % (k % 5), .195, .260, 90, lambda p, k=k: (p.fill((.95, .93, .87)), p.text(("抗議書", "太吵了", "又來了", "請安靜", "第%d次" % (k + 1))[k % 5], 45, 15, 15, RED if k % 5 in (0, 3) else INK, True, HAND), p.lines(9, 27, 72, 9, 8, (.14, .16, .34), 1.6, 11 + k % 5), p.text("曾太太", 66, 110, 11, INK, False, HAND)), (x, y, .0202), (0, 0, t), .6)


@module("speaker_wall")   # a loudspeaker to be set on a wall, facing into a yard: .46 x .72 x .38
def speaker_wall(i): i.box(.46, .72, .38, "kara", (0, .36, 0), bevel=.012, segs=2); f = .192; [(i.lathe([(q, 0), (q * .97, .012), (q * .78, .002), (q * .30, -.03), (0, -.006)], "black", (0, y, f), (90, 0, 0), 26), i.arc(q, 0, 360, .006, "steel_i", (0, y, f + .008), (0, 0, 0), 28, 6)) for q, y in ((.170, .26), (.080, .57))]; i.tube([(-.10, .72, 0), (-.08, .765, 0), (.08, .765, 0), (.10, .72, 0)], .010, "black", 6)


@module("mic_hand")   # a microphone in a hand: along y, its head up
def mic_hand(i): i.lathe([(0, 0), (.011, 0), (.013, .02), (.018, .150), (.020, .155), (0, .158)], "black", seg=14); i.blob(.050, .052, .050, "steel_i", (0, .178, 0), nu=16, nv=10); i.lathe([(.0245, .168), (.0265, .172), (.0265, .178), (.0245, .182)], "gilt", seg=16); i.tube([(0, 0, 0), (.004, -.06, .01), (.02, -.20, .03), (.05, -.42, .02)], .0035, "black", 5)


@module("cable_drum")   # a drum of cable, a length of it paid out
def cable_drum(i): [i.cyl(.17, .014, "yellow" if "yellow" in M else "tape_red", (0, .17, s * .075), (90, 0, 0), 24, .002) for s in (-1, 1)]; i.cyl(.115, .14, "black", (0, .17, 0), (90, 0, 0), 20); [i.arc(.118, 0, 360, .006, "black", (0, .17, -.058 + k * .0165), (0, 0, 0), 20, 5) for k in range(8)]; i.tube([(-.17, .01, -.10), (-.17, .32, -.10), (-.17, .36, 0), (-.17, .32, .10), (-.17, .01, .10)], .009, "steel_i", 6); i.tube([(.10, .08, .02), (.22, .012, .06), (.40, .008, -.02), (.58, .008, .05), (.72, .008, .0)], .006, "black", 5)


@module("genset_petrol")   # a small petrol generator in its frame, on a pallet: .78 x .82 x .58, the tank on top, the panel to +z
def genset_petrol(i):
    [i.box(.92, .018, .10, "wood", (0, .125, z), bevel=.003, segs=1) for z in (-.28, -.14, 0, .14, .28)]; [i.box(.08, .10, .66, "wood", (x, .06, 0), bevel=.003, segs=1) for x in (-.40, 0, .40)]
    for z in (-.25, .25): i.tube([(-.36, .16, z), (-.36, .70, z), (-.32, .75, z), (.32, .75, z), (.36, .70, z), (.36, .16, z), (.32, .15, z), (-.32, .15, z), (-.36, .20, z)], .014, "black", 8)
    for x, y in ((-.36, .45), (.36, .45), (-.30, .15), (.30, .15), (-.32, .75), (.32, .75)): i.tube([(x, y, -.25), (x, y, .25)], .012, "black", 8)
    i.blob(.60, .17, .44, "vermil", (0, .72, 0), p=5.0, nu=22, nv=10); i.cyl(.036, .030, "black", (-.12, .815, .04), seg=16, bevel=.005); i.box(.10, .012, .05, "glass_dark" if "glass_dark" in M else "black", (.12, .806, .06), bevel=.003, segs=1)
    i.blob(.26, .26, .30, "steel_i", (-.17, .40, -.01), p=3.5, nu=14, nv=9); [i.box(.27 - .012 * abs(k - 3), .008, .31, "gunmetal", (-.17, .32 + .028 * k, -.01), bevel=0) for k in range(7)]; i.cyl(.105, .05, "black", (-.17, .40, .165), (90, 0, 0), 22, .008); i.cyl(.020, .03, "vermil", (-.10, .47, .20), (90, 0, 0), 10, .004); i.tube([(-.10, .47, .215), (-.045, .47, .215), (-.155, .47, .215)], .007, "black", 6)
    i.cyl(.125, .30, "gunmetal", (.16, .38, -.03), (0, 0, 90), 22, .010); [i.cyl(.128, .010, "black", (.06 + .05 * k, .38, -.03), (0, 0, 90), 22, .002) for k in range(5)]; i.box(.18, .14, .30, "zinc", (-.17, .60, -.02), bevel=.02, segs=2); i.box(.20, .12, .12, "black", (-.30, .40, -.16), bevel=.02, segs=2)
    i.box(.34, .20, .035, "clingrey", (.16, .57, .235), bevel=.005, segs=1); i.cyl(.034, .012, "clinwhite", (.06, .60, .257), (90, 0, 0), 16, .002); [i.cyl(.026, .016, "black", (.15 + k * .085, .60, .256), (90, 0, 0), 14, .003) for k in range(2)]; i.box(.030, .020, .012, "red", (.05, .53, .257), bevel=.002, segs=1); [i.cyl(.009, .012, m, (.13 + k * .04, .52, .256), (90, 0, 0), 8, 0) for k, m in enumerate(("led_g", "led_r"))]
    i.sticker("petrol", .20, .07, 300, lambda p: (p.fill((.92, .88, .80)), p.text("汽油 GASOLINE", p.w / 2, p.h / 2, 24, (.62, .06, .04))), (.02, .72, .2215), (0, 0, 0), .4)
    i.box(.14, .10, .10, "gunmetal", (.27, .27, -.19), bevel=.012, segs=2); i.tube([(.34, .27, -.19), (.42, .27, -.19), (.44, .25, -.19)], .016, "gunmetal", 8)
