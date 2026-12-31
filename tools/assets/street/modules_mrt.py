"""The metro station (WP-204): fare gates, ticket machines, hanging signs, the line's map, name boards, screen doors, benches, the pillars' cladding,
the escalator's sides, the ceiling, the train's sides, seats, straps and cab, the tunnel's rails, trays and lamps, the street entrance. As modules.py:
metres, the front to +z, the foot at y 0, the middle at x 0 and z 0 unless a comment says otherwise. The line and its stations are real, Songshou is not;
all advertisements are invented."""
import math
import numpy as np
from modules import module, FAR, bar, M, K, W
LINE = (.80, .10, .12); LINE_D = (.62, .05, .08); INK = (.10, .11, .13); BOARD = (.16, .18, .21); EXIT = (.98, .78, .10); PALE = (.93, .93, .91)
M.update({"line": ((.58, .010, .016), .4, 0, None), "board": ((.022, .027, .036), .45, 0, None), "carwhite": ((.60, .61, .61), .30, .1, None), "carblue": ((.012, .075, .27), .32, .1, None), "seatblue": ((.018, .10, .30), .42, 0, None), "seatprio": ((.012, .028, .10), .42, 0, None),
    "liner_d": ((.24, .24, .235), .7, 0, None), "liner": ((.52, .52, .49), .5, 0, None), "carfloor": ((.10, .11, .12), .7, 0, None), "strap": ((.62, .60, .52), .45, 0, None), "flap": ((.50, .07, .02), .25, 0, None), "ledr": ((.75, .05, .02), .4, 0, None), "ledg": ((.05, .55, .12), .4, 0, None), "slat": ((.56, .57, .56), .45, .2, None),
    "track": ((.16, .15, .14), .5, .5, None), "shine": ((.42, .42, .43), .28, .7, None), "granite_l": ((.30, .295, .285), .55, 0, None), "bump": ((.60, .36, .015), .7, 0, None)})


def exit_box(p, x, y, s, n): p.rect(x, y, s, s, EXIT, s * .10); p.text(str(n), x + s / 2, y + s / 2, s * .74, INK)


def arrow(p, x, y, s, way, col=W):
    """An arrow s dots long about x, y; way in degrees, 0 to the right, 90 up."""
    a = math.radians(way); f = lambda u, v: (x + (u * math.cos(a) - v * math.sin(a)) * s, y - (u * math.sin(a) + v * math.cos(a)) * s)
    p.poly([f(.5, 0), f(.08, .36), f(.08, .13), f(-.5, .13), f(-.5, -.13), f(.08, -.13), f(.08, -.36)], col)


# ---------------------------------------------------------------- the concourse
@module("mrt_gate")   # a fare gate's cabinet, walked past along x: 1.42 x 1.0 x .28; its flaps folded back (no power: the way is free)
def mrt_gate(i):
    i.slab([(-.71, .03), (.71, .03), (.71, .90), (.62, 1.0), (-.62, 1.0), (-.71, .90)], .27, "stainless", "z", (0, 0, 0), bevel=.012, segs=2); i.box(1.36, .06, .24, "black", (0, .03, 0), bevel=0)
    i.box(1.20, .012, .20, "black", (0, 1.003, 0), bevel=.004, segs=1); [i.box(.20, .03, .17, "gunmetal", (s * .44, 1.018, 0), (0, 0, s * -12), .008, 2) for s in (-1, 1)]
    for s in (-1, 1): i.sticker("gate_pad", .15, .15, 72, lambda p: (p.fill((.10, .12, .16)), p.disc(36, 30, 19, (.20, .55, .85)), p.disc(36, 30, 14, (.10, .12, .16)), p.disc(36, 30, 9, (.20, .55, .85)), p.text("感應區", 36, 60, 13, W)), (s * .44 + s * .001, 1.0355, 0), (-90, 90 if s > 0 else -90, 0), .25) if not FAR(i) else None
    for s in (-1, 1):   # the ends: a sign over the way in, dead
        i.box(.010, .19, .19, "black", (s * .709, .62, 0), bevel=.003, segs=1)
        i.sticker("gate_go" if s > 0 else "gate_no", .15, .15, 64, (lambda p: (p.fill((.03, .04, .05)), arrow(p, 32, 32, 44, 90, (.10, .32, .16)))) if s > 0 else (lambda p: (p.fill((.03, .04, .05)), p.line([(16, 16), (48, 48)], (.40, .08, .07), 9), p.line([(48, 16), (16, 48)], (.40, .08, .07), 9))), (s * .7152, .62, 0), (0, s * 90, 0), .2)
        i.box(.006, .10, .20, "line", (s * .711, .40, 0), bevel=0)
    for z in (-1, 1):
        i.box(1.30, .10, .004, "board", (0, .84, z * .1365), bevel=0); i.box(.36, .56, .006, "gunmetal", (0, .44, z * .136), bevel=0); i.slab([(-.14, .20), (.14, .20), (.10, .80), (-.10, .80)], .012, "flap", "z", (0, .02, z * .143), bevel=.004, segs=1)
        [i.cyl(.012, .006, "black", (x, .30, z * .1365), (90, 0, 0), 8, 0) for x in (-.52, -.36, .36, .52)] if not FAR(i) else None


@module("mrt_ticket")   # a ticket machine set in the wall's line: 1.04 x 1.86 x .60
def mrt_ticket(i):
    i.box(1.04, 1.86, .52, "stainless", (0, .93, -.04), bevel=.012, segs=2); i.box(1.0, .07, .50, "black", (0, .035, -.03), bevel=0); i.box(.98, .24, .06, "line", (0, 1.72, .225), bevel=.006, segs=1)
    i.sticker("tk_head", .92, .19, 460, lambda p: (p.fill(LINE), p.text("單程票・加值", 150, 34, 40, W), p.text("Tickets / Add value", 142, 72, 23, W, False), p.disc(400, 48, 36, W), p.text("票", 400, 48, 46, LINE)), (0, 1.72, .2565), rough=.35)
    i.box(.92, .62, .03, "gunmetal", (0, 1.27, .228), bevel=.004, segs=1); i.box(.40, .46, .012, "black", (-.22, 1.30, .246), bevel=.004, segs=1)
    i.sticker("tk_scr", .36, .27, 150, lambda p: (p.fill((.05, .07, .10)), p.rect(6, 6, 138, 18, (.10, .14, .20)), [p.rect(8 + (k % 3) * 46, 32 + (k // 3) * 26, 41, 20, (.10, .16, .24), 3) for k in range(9)]), (-.22, 1.35, .2535), rough=.12)
    i.sticker("tk_map", .40, .46, 200, lambda p: (p.fill(PALE), p.text("票價圖 Fares", 100, 16, 17, INK), p.line([(18, 200), (60, 160), (100, 150), (150, 150), (182, 118)], LINE, 7), p.line([(30, 50), (80, 96), (100, 150), (110, 210)], (.12, .45, .25), 7), p.line([(20, 110), (100, 104), (180, 66)], (.10, .32, .65), 7), p.line([(150, 210), (140, 150), (130, 60)], (.92, .58, .10), 7), [(p.disc(x, y, 5, W), p.text(t, x + 10, y + 9, 9, INK, False, left=True)) for x, y, t in ((60, 160, "20"), (100, 150, "15"), (150, 150, "10"), (80, 96, "25"), (140, 104, "20"), (110, 200, "30"), (30, 60, "40"))]), (.24, 1.30, .2445), rough=.4)
    # coins, notes, the card's plate, the tray
    i.box(.12, .07, .02, "steel_i", (-.36, .93, .230), bevel=.004, segs=1); i.box(.006, .045, .012, "inside", (-.36, .93, .2405), bevel=0); i.box(.20, .06, .035, "steel_i", (-.10, .93, .235), bevel=.006, segs=1); i.box(.16, .010, .008, "inside", (-.10, .932, .2525), bevel=0); [i.box(.012, .012, .004, m, (.03 + k * .03, .955, .2235), bevel=0) for k, m in enumerate(("ledg", "ledr"))]
    i.sticker("tk_card", .20, .14, 90, lambda p: (p.fill((.10, .14, .20)), p.rect(8, 8, 74, 47, (.16, .45, .75), 5), p.text("票卡加值", 45, 24, 15, W), p.text("Card here", 45, 42, 11, W, False)), (.30, .93, .2235), rough=.3)
    i.box(.56, .15, .03, "gunmetal", (-.10, .72, .222), bevel=.004, segs=1); i.box(.48, .09, .02, "inside", (-.10, .72, .232), bevel=0); i.box(.50, .018, .06, "steel_i", (-.10, .665, .245), bevel=.004, segs=1); i.box(.94, .004, .004, "black", (0, .58, .221), bevel=0); i.cyl(.012, .008, "black", (.40, .52, .222), (90, 0, 0), 10, 0)
    i.sticker("tk_dead", .24, .17, 120, lambda p: (p.fill((.95, .94, .88)), p.text("暫停服務", 60, 28, 25, (.75, .10, .08)), p.text("Out of service", 60, 52, 13, INK, False), p.text("請洽詢問處", 60, 70, 12, INK, False)), (-.20, 1.28, .2555), (0, 0, 3), .9)


def hanging(name, wide, left, right, px=0):
    """A sign hung from the ceiling, read from both sides: wide x .40, its middle at y 0, its rods up to y .75. left, right: what each side shows."""
    @module(name)
    def f(i):
        i.box(wide, .42, .09, "board", (0, 0, 0), bevel=.008, segs=1); i.box(wide + .02, .03, .11, "stainless", (0, .215, 0), bevel=0); [i.rod((s * wide * .38, .22, 0), (s * wide * .38, .78, 0), .011, "steel_i", 6, 0) for s in (-1, 1)]
        for s, d in ((1, left), (-1, right)): i.sticker(name + ("a" if s > 0 else "b"), wide - .04, .38, px or int(wide * 210), d, (0, 0, s * .0455), (0, 0 if s > 0 else 180, 0), .45)
    return f


def way_out(way, ends):
    def d(p):
        p.fill(BOARD); x = p.h * .62 if way != 0 else p.w - p.h * .62; arrow(p, x, p.h / 2, p.h * .62, way); q = p.h * 1.25 if way != 0 else p.h * .30
        p.text("出口", q + p.h * .52, p.h * .38, p.h * .48, EXIT); p.text("Exit", q + p.h * .52, p.h * .77, p.h * .25, EXIT, False); q += p.h * 1.18
        for n, zh, en in ends: exit_box(p, q, p.h * .18, p.h * .64, n); p.text(zh, q + p.h * .82, p.h * .38, p.h * .34, W, left=True); p.text(en, q + p.h * .82, p.h * .72, p.h * .21, W, False, left=True); q += p.h * 3.1
    return d


def to_trains(way):
    def d(p):
        p.fill(BOARD); arrow(p, p.h * .62, p.h / 2, p.h * .62, way); p.rect(p.h * 1.2, p.h * .16, p.h * .68, p.h * .68, LINE, p.h * .08); p.text("R", p.h * 1.54, p.h * .5, p.h * .52, W)
        p.text("月台", p.h * 2.05, p.h * .38, p.h * .44, W, left=True); p.text("Platforms 1, 2", p.h * 2.05, p.h * .76, p.h * .22, W, False, left=True); p.text("往 象山・淡水", p.h * 4.2, p.h * .38, p.h * .36, W, left=True); p.text("To Xiangshan, Tamsui", p.h * 4.2, p.h * .75, p.h * .21, W, False, left=True)
    return d


def services(p):
    p.fill(BOARD); q = p.h * .3
    for zh, en, mark in (("售票・加值", "Tickets", "票"), ("詢問處", "Information", "i"), ("洗手間", "Restrooms", "WC")): p.rect(q, p.h * .18, p.h * .64, p.h * .64, W, p.h * .10); p.text(mark, q + p.h * .32, p.h * .5, p.h * (.34 if mark == "WC" else .46), BOARD); p.text(zh, q + p.h * .8, p.h * .38, p.h * .32, W, left=True); p.text(en, q + p.h * .8, p.h * .73, p.h * .21, W, False, left=True); q += p.h * 2.75


hanging("mrt_hang_exit", 3.4, way_out(180, ((1, "信義路五段", "Xinyi Rd. Sec. 5"), (2, "台北101", "Taipei 101"))), to_trains(90)); hanging("mrt_hang_way", 3.0, to_trains(-90), way_out(90, ((1, "信義路五段", "Xinyi Rd. Sec. 5"),))); hanging("mrt_hang_help", 3.4, services, services)


@module("mrt_next")   # the next train's board, hung from the ceiling: dark but for nothing; 2.2 x .46
def mrt_next(i):
    i.box(2.2, .46, .16, "board", (0, 0, 0), bevel=.012, segs=1); [i.rod((s * .8, .23, 0), (s * .8, .85, 0), .016, "steel_i", 6, 0) for s in (-1, 1)]
    for s in (-1, 1):
        i.box(1.50, .30, .006, "scr", (s * -.28, 0, s * .0805), bevel=0); i.sticker("next_%d" % (s > 0), .50, .34, 120, (lambda n, t: lambda p: (p.fill(LINE), exit_box(p, 5, 22, 32, n), p.text("往" + t, 79, 30, 23, W), p.text({"象山": "Xiangshan", "淡水": "Tamsui"}[t], 79, 56, 13, W, False)))(1 if s > 0 else 2, "象山" if s > 0 else "淡水"), (s * .78, 0, s * .083), (0, 0 if s > 0 else 180, 0), .4)
        i.sticker("next_led", 1.46, .26, 300, lambda p: (p.fill((.02, .02, .025)), [p.disc(6 + a * 8, 7 + b * 8, 1.2, (.09, .035, .02)) for a in range(37) for b in range(6)]), (s * -.28, 0, s * .0842), (0, 0 if s > 0 else 180, 0), .15) if not FAR(i) else None


STOPS = (("淡水", "Tamsui"), ("北投", "Beitou"), ("士林", "Shilin"), ("圓山", "Yuanshan"), ("民權西路", "Minquan W. Rd."), ("雙連", "Shuanglian"), ("中山", "Zhongshan"), ("台北車站", "Taipei Main Sta."), ("中正紀念堂", "C.K.S. Memorial Hall"), ("東門", "Dongmen"), ("大安森林公園", "Daan Park"), ("大安", "Daan"), ("信義安和", "Xinyi Anhe"), ("松壽", "Songshou"), ("台北101", "Taipei 101"), ("象山", "Xiangshan"))


def line_strip(p, here=13, text=.9):
    p.fill(PALE); n = len(STOPS); y = p.h * .60; x = lambda k: p.w * (.035 + .93 * k / (n - 1)); p.rect(x(0), y - p.h * .035, x(n - 1) - x(0), p.h * .07, LINE)
    for k, (zh, en) in enumerate(STOPS): p.disc(x(k), y, p.h * .075, LINE if k != here else INK); p.disc(x(k), y, p.h * .045, W); p.text(zh, x(k), p.h * .36, p.h * (.15 if len(zh) < 4 else .105) * text, LINE_D if k == here else INK); p.text(en, x(k), p.h * .80, p.h * .068 * text, INK, False)


@module("mrt_map")   # the network's map and the station's surroundings behind glass, on a wall: 2.9 x 1.35, its middle at y 0
def mrt_map(i):
    i.box(2.9, 1.35, .05, "stainless", (0, 0, .025), bevel=.008, segs=1); i.box(2.9, .12, .06, "line", (0, .74, .03), bevel=.004, segs=1)
    def net(p):
        p.fill(PALE); p.rect(0, 0, 420, 34, INK); p.text("路網圖  Metro network", 118, 17, 20, W); w = 9; L = lambda pts, c: p.line(pts, c, w)
        L([(66, 60), (92, 96), (150, 130), (176, 176), (176, 228), (214, 256), (300, 256), (356, 256)], LINE); L([(60, 330), (140, 290), (214, 220), (250, 170), (330, 150), (380, 120)], (.12, .52, .30)); L([(40, 250), (110, 226), (176, 200), (270, 200), (380, 196)], (.10, .34, .68)); L([(110, 150), (176, 150), (236, 210), (240, 300), (200, 350)], (.95, .62, .12)); L([(290, 70), (296, 170), (286, 256), (330, 330)], (.55, .36, .18))
        p.c.set_source_rgba(.45, .65, .82, .5); p.c.set_line_width(12); p.c.move_to(20, 200); p.c.curve_to(90, 180, 70, 100, 190, 60); p.c.stroke()
        for x, y, zh, en, big in ((66, 60, "淡水", "Tamsui", 0), (176, 200, "台北車站", "Taipei Main Sta.", 1), (214, 256, "東門", "Dongmen", 0), (256, 256, "大安", "Daan", 1), (286, 256, "信義安和", "Xinyi Anhe", 0), (322, 256, "松壽", "Songshou", 2), (356, 256, "象山", "Xiangshan", 0), (330, 330, "動物園", "Taipei Zoo", 0), (380, 196, "南港", "Nangang", 0), (380, 120, "松山", "Songshan", 0), (290, 70, "松山機場", "Songshan Airport", 0), (60, 330, "新店", "Xindian", 0), (200, 350, "南勢角", "Nanshijiao", 0)):
            p.disc(x, y, 9 if big else 7, INK); p.disc(x, y, 6 if big else 4, W); up = -20 if x != 322 else 24; p.text(zh, x, y + up, 13 if big < 2 else 17, INK if big < 2 else LINE_D); p.text(en, x, y + up + (11 if up < 0 else 14), 8, INK, False)
        p.disc(322, 256, 11, LINE); p.disc(322, 256, 5, EXIT); p.text("您在此 You are here", 322, 294, 11, LINE_D)
    def near(p):
        p.fill((.90, .90, .84)); p.rect(0, 0, 300, 34, INK); p.text("站區周邊圖  Around the station", 118, 17, 18, W); g = np.random.default_rng(8)
        for x in range(10, 290, 46):
            for y in range(44, 340, 42): p.rect(x + g.uniform(0, 4), y + g.uniform(0, 4), 36, 32, ((.83, .82, .75), (.80, .84, .76), (.86, .80, .74))[g.integers(3)], 2)
        p.rect(0, 180, 300, 22, W); p.text("信義路五段 Xinyi Rd. Sec. 5", 150, 191, 13, INK); p.rect(96, 34, 15, 320, W); p.rect(200, 34, 15, 320, W); p.rect(222, 96, 62, 66, (.62, .78, .74), 4); p.text("台北101", 253, 122, 14, INK); p.text("Taipei 101", 253, 140, 9, INK, False); p.rect(18, 222, 60, 58, (.62, .80, .56), 6); p.text("公園 Park", 48, 250, 11, INK)
        exit_box(p, 118, 204, 22, 1); exit_box(p, 178, 156, 22, 2); p.disc(148, 191, 8, LINE); p.text("R", 148, 191, 11, W)
    i.sticker("mrt_net", 1.60, 1.26, 420, net, (-.60, 0, .0515), rough=.2); i.sticker("mrt_near", 1.10, 1.26, 300, near, (.84, 0, .0515), rough=.2)


@module("mrt_name")   # the station's name on the wall over the track: 4.2 x .95, its middle at y 0
def mrt_name(i):
    i.box(4.2, .95, .04, "board", (0, 0, .02), bevel=.006, segs=1); i.box(4.2, .07, .05, "line", (0, -.44, .025), bevel=0)
    i.sticker("mrt_name", 4.12, .80, 780, lambda p: (p.fill(PALE), p.rect(0, 118, 780, 33, LINE), p.rect(300, 16, 50, 50, LINE, 6), p.text("R", 325, 41, 36, W), p.text("松壽", 440, 44, 66, INK), p.text("Songshou", 390, 94, 27, INK, False), arrow(p, 40, 60, 46, 180, INK), p.text("信義安和", 130, 46, 34, INK), p.text("Xinyi Anhe", 130, 80, 18, INK, False), arrow(p, 740, 60, 46, 0, INK), p.text("台北101", 650, 46, 34, INK), p.text("Taipei 101", 650, 80, 18, INK, False)), (0, .03, .0415), rough=.3)


ADS = {"tea": ((.93, .87, .74), lambda p: (p.disc(300, 96, 66, (.86, .62, .34)), p.rect(262, 62, 76, 104, (.62, .36, .16), 12), p.rect(258, 50, 84, 14, W, 5), p.line([(316, 14), (300, 60)], (.80, .16, .14), 8), [p.disc(274 + k % 4 * 17, 150 - k // 4 * 14, 6, (.10, .05, .03)) for k in range(8)], p.text("茶日子", 118, 56, 54, (.36, .18, .08)), p.text("黑糖珍珠鮮奶", 118, 104, 26, (.36, .18, .08)), p.text("第二杯半價", 118, 144, 28, (.80, .16, .14)))),
    "flat": ((.12, .26, .42), lambda p: ([p.rect(236 + k * 44, 40 + (k * 37) % 50, 34, 150, (.74, .78, .80)) for k in range(4)], [p.rect(242 + k * 44 + a * 13, 54 + (k * 37) % 50 + b * 16, 8, 9, (.98, .82, .42)) for k in range(4) for a in range(2) for b in range(6)], p.text("松濤苑", 112, 52, 50, W), p.text("捷運共構・三房起", 112, 98, 22, (.98, .82, .42)), p.text("0800-551-008", 112, 138, 22, W, False))),
    "clinic": ((.90, .95, .95), lambda p: (p.disc(322, 92, 58, (.55, .82, .82)), p.rect(312, 56, 20, 72, W, 4), p.rect(286, 82, 72, 20, W, 4), p.text("流感疫苗", 128, 50, 48, (.08, .36, .42)), p.text("現在就預約", 128, 98, 30, (.08, .36, .42)), p.text("安心診所聯盟", 128, 144, 22, (.40, .44, .46))))}
for _k, (_bg, _d) in ADS.items():
    def _ad(k=_k, bg=_bg, d=_d):
        @module("mrt_ad_" + k)   # an advertisement in its case: 3.0 x 1.45, its middle at y 0
        def f(i): i.box(3.0, 1.45, .11, "stainless", (0, 0, .055), bevel=.012, segs=1); i.box(2.86, 1.31, .006, "black", (0, 0, .110), bevel=0); i.sticker("ad_" + k, 2.80, 1.25, 400, lambda p: (p.fill(bg), d(p)), (0, 0, .1145), rough=.16)
    _ad()


@module("mrt_pillar")   # what dresses a pillar .8 m square: steel guards to 1.2 m, the station's name round it at 2.3 m; the pillar itself is the builder's
def mrt_pillar(i):
    for a in range(4):
        i.at(0, 0, 0, 0, a * 90, 0); i.box(.82, .14, .012, "steel_dark", (0, .07, .406), bevel=0); [i.box(.05, 1.15, .010, "stainless", (s * .385, .60, .405), bevel=0) for s in (-1, 1)]; i.box(.83, .46, .018, "board", (0, 2.32, .407), bevel=0); i.box(.83, .035, .022, "line", (0, 2.075, .407), bevel=0)
        i.sticker("mrt_pil", .80, .40, 150, lambda p: (p.fill(PALE), p.text("松壽", 75, 28, 34, INK), p.text("Songshou", 75, 60, 15, INK, False), p.rect(0, 70, 150, 6, LINE)), (0, 2.33, .4172), rough=.35)
    i.at()


@module("mrt_bench")   # a steel bench of four seats with arms between: 2.4 x .46 (its back .8) x .5
def mrt_bench(i):
    for x in (-.95, 0, .95): i.box(.06, .42, .06, "stainless", (x, .21, 0), bevel=.004, segs=1); i.box(.09, .012, .44, "stainless", (x, .008, 0), bevel=0)
    i.box(2.40, .045, .05, "stainless", (0, .405, 0), bevel=0)
    for k in range(5): i.box(2.36, .022, .078, "ply_y", (0, .446, -.18 + k * .09), bevel=.004, segs=1)
    for x in (-1.17, -.585, 0, .585, 1.17): i.tube([(x, .43, -.20), (x, .62, -.20), (x, .66, -.16), (x, .66, .12), (x, .62, .16), (x, .45, .18)], .013, "steel_i", 6)


@module("mrt_bins")   # three bins in one steel case: 1.35 x 1.0 x .42
def mrt_bins(i):
    i.box(1.35, .98, .42, "stainless", (0, .53, 0), bevel=.014, segs=2); i.box(1.28, .05, .36, "black", (0, .025, 0), bevel=0)
    for k, (zh, en, c, m) in enumerate((("一般垃圾", "Trash", (.30, .32, .34), "grey_dark"), ("瓶罐", "Bottles, cans", (.10, .42, .62), "blue"), ("紙類", "Paper", (.16, .46, .24), "green"))):
        x = -.435 + k * .435; i.box(.405, .90, .006, "steel_i", (x, .53, .212), bevel=0); i.box(.27, .11, .012, m, (x, .84, .215), bevel=.02, segs=1); i.box(.23, .075, .012, "inside", (x, .84, .218), bevel=0) if k != 1 else i.cyl(.055, .012, "inside", (x, .84, .218), (90, 0, 0), 14, 0)
        i.sticker("bin_%d" % k, .27, .20, 96, (lambda zh, en, c: lambda p: (p.fill(c), p.text(zh, 48, 26, 22, W), p.text(en, 48, 52, 12, W, False)))(zh, en, c), (x, .62, .2162), rough=.4); i.cyl(.010, .012, "black", (x + .15, .30, .215), (90, 0, 0), 8, 0)


@module("mrt_hydrant")   # the fire hydrant's door in a wall, an extinguisher's beside it: 1.25 x 1.35, its foot at y 0
def mrt_hydrant(i):
    i.box(1.25, 1.35, .03, "stainless", (0, .675, .015), bevel=.004, segs=1); i.box(.74, 1.25, .012, "red_metal", (-.21, .675, .034), bevel=.004, segs=1); i.box(.36, 1.25, .012, "steel_i", (.39, .675, .034), bevel=.004, segs=1); i.box(.24, .62, .006, "pane", (.39, .72, .041), bevel=0)
    i.sticker("hydrant", .62, .24, 200, lambda p: (p.fill((.72, .08, .06)), p.text("消防栓", 100, 30, 44, W), p.text("Fire hydrant", 100, 64, 17, W, False)), (-.21, 1.02, .0412), rough=.35); i.sticker("exting", .30, .12, 96, lambda p: (p.fill(W), p.text("滅火器", 48, 19, 25, (.75, .08, .06))), (.39, 1.18, .0412), rough=.5)
    [i.box(.03, .13, .025, "steel_i", (x, .62, .05), bevel=.004, segs=1) for x in (.10, .25)]; i.lathe([(0, 0), (.055, 0), (.055, .02), (.02, .03)], "ledr", (-.21, 1.21, .04), (90, 0, 0), 12)
    if not FAR(i): i.cyl(.07, .40, "red_metal", (.39, .58, .030), (0, 0, 0), 12, .01)


@module("mrt_aed")   # the heart machine's cabinet on a wall: .42 x .60 x .20, its foot at y 0 (hung at 1 m)
def mrt_aed(i): i.box(.42, .60, .18, "white", (0, .30, .09), bevel=.02, segs=2); i.box(.32, .34, .006, "pane", (0, .24, .182), bevel=0); i.box(.20, .18, .05, "orange", (0, .20, .165), bevel=.02, segs=1); i.sticker("aed", .36, .13, 130, lambda p: (p.fill((.10, .52, .24)), p.text("AED", 44, 24, 34, W), p.disc(100, 20, 12, W), p.text("♥", 100, 20, 20, (.78, .10, .10))), (0, .51, .1832), rough=.3)


@module("mrt_closed")   # a stand on the floor: this way is shut; .62 x 1.05
def mrt_closed(i):
    for s in (-1, 1): i.slab([(.20, 0), (.22, 0), (.02, 1.04), (0, 1.04)], .60, "yellow", "x", (0, 0, 0), (0, 0 if s > 0 else 180, 0), .004, 1)
    for s in (-1, 1): i.sticker("mrt_closed", .52, .74, 150, lambda p: (p.fill((.96, .94, .86)), p.disc(75, 48, 34, (.78, .10, .08)), p.rect(48, 41, 54, 14, W), p.text("暫停進站", 75, 116, 31, INK), p.text("Station closed", 75, 146, 18, INK, False), p.text("依指揮中心公告", 75, 178, 15, INK, False), p.text("請勿逗留", 75, 200, 18, (.78, .10, .08))), (0, .55, s * .1185), (-10.9, 0 if s > 0 else 180, 0), .6)


@module("mrt_belt")   # two posts and the belt between them: 1.7 wide, 1.0 high
def mrt_belt(i): [i.lathe([(0, 0), (.17, 0), (.16, .025), (.035, .05), (.032, .94), (.045, .95), (.045, 1.0), (0, 1.0)], "steel_i", (s * .80, 0, 0), seg=16) for s in (-1, 1)]; i.box(1.54, .055, .003, "line", (0, .92, 0), bevel=0)


def slats(p):
    """Four white steel slats and the dark between them, seen from below."""
    p.fill((.16, .16, .16)); q = p.w / 4
    for k in range(4): p.rect(q * k + q * .10, -4, q * .80, p.h + 8, (.86, .87, .86)); p.rect(q * k + q * .10, -4, q * .08, p.h + 8, (.70, .71, .70)); p.rect(q * k + q * .82, -4, q * .08, p.h + 8, (.96, .97, .96))


@module("mrt_ceil")   # 3.0 x 3.0 of the hung ceiling, seen from below: its underside at y 0: white steel slats, a light trough down the middle (along x)
def mrt_ceil(i):
    if FAR(i): i.box(3.0, .02, 3.0, "slat", (0, .012, 0), bevel=0); i.box(2.7, .01, .30, "shopwhite", (0, .0, 0), bevel=0); return
    for z in (-1.18, -.54, .54, 1.18): i.sticker("slats", .64, 3.0, 48, slats, (0, .0, z), (90, 90, 0), .45)   # painted: modelled gaps shimmered from afar
    [i.box(3.0, .08, .02, "slat", (0, .040, s * .215), bevel=0) for s in (-1, 1)]; i.box(3.0, .01, .43, "shopwhite", (0, .080, 0), bevel=0); i.box(1.30, .03, .05, "frost", (-.72, .055, 0), bevel=0); i.box(1.30, .03, .05, "frost", (.72, .055, 0), bevel=0)


@module("mrt_ceil_end")   # a slat's worth of ceiling come loose, hanging: 3.0 long
def mrt_ceil_end(i): i.box(3.0, .035, .16, "slat", (0, -.42, 0), (0, 0, 17), 0); i.box(2.2, .035, .16, "slat", (.3, -.16, .25), (0, 0, 6), 0); [i.rod((x, 0, z), (x + .02, y, z), .003, "black", 4, 0) for x, y, z in ((1.40, .0, 0), (-1.2, -.76, .02), (.1, -.40, 0))]; i.tube([(-1.1, .05, .1), (-1.0, -.5, .16), (-.9, -.9, .12)], .008, "black", 5)


@module("mrt_dome")   # the camera under the ceiling and a loudspeaker's plate: the ceiling at y 0
def mrt_dome(i): i.cyl(.085, .03, "white", (0, -.015, 0), seg=16); i.blob(.15, .13, .15, "pane", (0, -.05, 0), nu=12, nv=8); i.cyl(.12, .008, "slat", (.6, -.004, 0), seg=18)


@module("mrt_exit_lamp")   # the lit exit sign under the ceiling: .62 x .24, its middle at y 0, front and back
def mrt_exit_lamp(i):
    i.box(.62, .24, .07, "white", (0, 0, 0), bevel=.01, segs=1); [i.rod((s * .22, .12, 0), (s * .22, .32, 0), .006, "steel_i", 5, 0) for s in (-1, 1)]
    for s in (-1, 1): i.sticker("exitlamp", .58, .20, 170, lambda p: (p.fill((.05, .50, .22)), p.rect(6, 6, 46, 47, W, 4), p.disc(30, 17, 5, (.05, .50, .22)), p.line([(30, 24), (26, 36), (18, 46)], (.05, .50, .22), 6), p.line([(26, 36), (38, 46)], (.05, .50, .22), 6), p.line([(20, 28), (40, 30)], (.05, .50, .22), 5), p.text("安全門", 92, 21, 26, W), p.text("EXIT", 92, 45, 17, W), arrow(p, 146, 30, 30, 0)), (0, 0, s * .0355), (0, 0 if s > 0 else 180, 0), .3)


@module("mrt_booth")   # the information desk's front: 5.0 x 1.12, the counter's board .45 deep behind it (customers at +z), a speaking hole's plate and papers
def mrt_booth(i):
    i.box(5.0, 1.02, .10, "stainless", (0, .51, 0), bevel=.006, segs=1); i.box(5.0, .12, .11, "black", (0, .06, 0), bevel=0); i.box(5.0, .16, .012, "line", (0, .86, .055), bevel=0); i.box(5.04, .04, .52, "granite_l", (0, 1.06, -.10), bevel=.008, segs=1); [i.box(.006, .84, .004, "black", (x, .54, .051), bevel=0) for x in (-1.25, 0, 1.25)]
    i.sticker("booth_i", 1.5, .13, 330, lambda p: (p.fill(LINE), p.text("詢問處  Information", 165, 14, 19, W)), (0, .86, .0625), rough=.4); i.box(.40, .30, .025, "black", (-1.2, 1.28, -.22), (-8, 180, 0), .006, 1); i.box(.10, .16, .08, "black", (-1.2, 1.12, -.20), bevel=0); i.box(.44, .02, .15, "gunmetal", (-1.2, 1.09, -.30), bevel=.004, segs=1); i.cyl(.045, .02, "black", (.2, 1.09, -.16), seg=12); i.tube([(.2, 1.09, -.16), (.2, 1.26, -.13), (.2, 1.36, -.04)], .006, "black", 5); i.blob(.03, .05, .03, "black", (.2, 1.37, -.03), nu=8, nv=6)
    [i.box(.21, .003 + k * .001, .297, "paper", (1.0 + k * .31, 1.084, -.12 + .03 * k), (0, 12 * k - 9, 0), 0) for k in range(3)]; i.sticker("booth_note", .30, .21, 120, lambda p: (p.fill((.96, .94, .86)), p.text("人員巡視中", 60, 30, 20, INK), p.text("Back soon", 60, 56, 15, INK, False)), (1.9, 1.20, -.02), (-8, 0, 0), .9); i.box(.30, .02, .10, "steel_i", (1.9, 1.09, -.06), bevel=0)


@module("mrt_lockers")   # a bank of coin lockers: 2.7 x 1.9 x .58, some doors open
def mrt_lockers(i):
    i.box(2.7, 1.90, .02, "shopgrey", (0, .95, -.28), bevel=0); [i.box(.02, 1.90, .56, "shopgrey", (s * 1.34, .95, 0), bevel=0) for s in (-1, 1)]; i.box(2.7, .10, .54, "black", (0, .05, -.01), bevel=0); i.box(2.7, .18, .58, "line", (0, 1.81, .002), bevel=0); i.sticker("lockers", 1.8, .14, 380, lambda p: (p.fill(LINE), p.text("置物櫃  Coin lockers", 190, 15, 20, W)), (0, 1.81, .2935), rough=.4); g = np.random.default_rng(12); y0 = .11; n = 0
    for row, h in enumerate((.70, .46, .44)):
        for c in range(7):
            x = -1.15 + c * .383; n += 1; op = g.random() < .22 and not (row == 0 and c in (0, 6))
            if op: i.box(.36, h - .02, .02, "inside", (x, y0 + h / 2, .0), bevel=0); i.box(.02, h - .03, .36, "tag_y" if row == 1 else "shopwhite", (x - .175, y0 + h / 2, .45), (0, g.uniform(-24, 10), 0), .003, 1)
            else:
                i.box(.370, h - .012, .02, "shopwhite", (x, y0 + h / 2, .275), bevel=.003, segs=1); i.box(.075, .13, .012, "gunmetal", (x + .12, y0 + h / 2, .289), bevel=.003, segs=1); i.box(.012, .030, .012, "tag_y", (x + .12, y0 + h / 2 - .02, .296), bevel=0)
                if not FAR(i): i.sticker("lk%d" % n, .06, .04, 26, (lambda n: lambda p: (p.fill(W), p.text("%02d" % n, 13, 8, 15, INK)))(n), (x - .12, y0 + h - .06, .2855), rough=.5)
        y0 += h


MAGS = (((.82, .16, .14), "週刊今日", "停課不停學"), ((.12, .36, .58), "財經線", "升息之後"), ((.94, .80, .24), "旅食", "台南三天兩夜"), ((.16, .44, .30), "山岳", "秋天的步道"), ((.92, .58, .66), "她的衣櫃", "秋冬外套"), ((.90, .90, .87), "健康家庭", "流感怎麼防"))


@module("mrt_kiosk")   # the newsstand's front: 5.0 wide, 3.0 high, .6 deep (customers at +z): a counter faced with magazines, sweets on it, two posts, the board above, its shutter half down on one side
def mrt_kiosk(i):
    i.box(5.0, .98, .50, "shopwhite", (0, .49, -.05), bevel=0); i.box(5.04, .04, .66, "granite_l", (0, 1.0, 0), bevel=.006, segs=1); i.box(5.0, .10, .52, "black", (0, .05, -.045), bevel=0); [i.box(.10, 3.0, .10, "stainless", (s * 2.45, 1.5, -.22), bevel=0) for s in (-1, 1)]
    i.box(5.0, .52, .16, "board", (0, 2.76, -.16), bevel=.006, segs=1); i.box(5.0, .05, .17, "line", (0, 2.50, -.16), bevel=0); i.sticker("kiosk", 3.6, .42, 520, lambda p: (p.fill(BOARD), p.text("站前書報", 120, 32, 40, W), p.text("Newsstand", 285, 36, 24, W, False), p.text("報紙・飲料・口罩", 442, 34, 18, EXIT)), (0, 2.76, -.0785), rough=.4)
    i.box(2.2, .62, .02, "zinc", (1.30, 2.18, -.20), bevel=0); [i.box(2.2, .012, .012, "steel_dark", (1.30, 1.90 + k * .085, -.186), bevel=0) for k in range(7)]; i.box(2.2, .06, .05, "steel_i", (1.30, 1.87, -.20), bevel=0); g = np.random.default_rng(21); n = 0
    for row in range(3):
        y = .24 + row * .27; i.box(4.7, .02, .10, "steel_i", (0, y - .135, .255), bevel=0); x = -2.24
        while x < 2.2:
            c, t, u = MAGS[g.integers(6)]
            if g.random() > .22: i.sticker("mag_" + t, .19, .245, 74, (lambda c, t, u: lambda p: (p.fill(c), p.text(t, 37, 14, 17 if len(t) < 4 else 15, W if sum(c) < 2.2 else INK), p.rect(10, 28, 54, 46, tuple(min(v * 1.35 + .1, 1) for v in c)), p.disc(37, 48, 13, tuple(v * .6 for v in c)), p.text(u, 37, 85, 9, W if sum(c) < 2.2 else INK, False)))(c, t, u), (x, y, .270), (-12, 0, g.uniform(-3, 3)), .3)
            x += g.uniform(.205, .235)
    [i.box(.17, .07, .24, m, (-2.2 + k * .20, 1.055, .16), (0, g.uniform(-9, 9), 0), .004, 1) for k, m in enumerate(("red", "yellow", "teal", "green", "pink", "orange", "blue"))]; i.box(.30, .10, .30, "black", (.05, 1.07, -.05), bevel=.008, segs=1); i.box(.26, .20, .02, "black", (.05, 1.24, -.10), (-14, 180, 0), .004, 1); [i.lathe([(0, 0), (.028, 0), (.030, .13), (.012, .17), (.012, .19), (0, .19)], m, (1.2 + k * .075, 1.02, .12 + .05 * (k % 2)), seg=9) for k, m in enumerate(("bottle", "green", "bottle", "tea", "tea", "bottle"))]


@module("mrt_wc")   # the restrooms' two doors in a wall: 2.7 x 2.35, its foot at y 0; shut, a notice on one
def mrt_wc(i):
    for s, zh, en, c in ((-1, "男廁", "Men", (.12, .34, .60)), (1, "女廁", "Women", (.74, .20, .30))):
        x = s * .68; i.box(1.08, 2.25, .05, "stainless", (x, 1.125, .02), bevel=.004, segs=1); i.box(.94, 2.12, .03, "shopgrey", (x, 1.08, .045), bevel=.006, segs=1); i.box(.30, .16, .008, "stainless", (x, .30, .062), bevel=0); i.box(.12, .24, .01, "stainless", (x + .34, 1.06, .062), bevel=0); i.tube([(x + .34, 1.10, .06), (x + .34, 1.10, .11), (x + .24, 1.10, .11)], .010, "steel_i", 6)
        i.sticker("wc%d" % (s > 0), .30, .42, 110, (lambda s, zh, en, c: lambda p: (p.fill(c), p.disc(55, 32, 13, W), p.poly([(55, 48), (32, 100), (78, 100)], W) if s > 0 else p.rect(39, 48, 32, 52, W, 6), p.text(zh, 55, 122, 25, W), p.text(en, 55, 143, 13, W, False)))(s, zh, en, c), (x, 1.62, .0625), rough=.4)
    i.sticker("wc_shut", .34, .24, 120, lambda p: (p.fill((.96, .94, .86)), p.text("停水 暫停使用", 60, 30, 17, (.75, .10, .08)), p.text("No water", 60, 58, 15, INK, False)), (.66, 1.22, .0635), (0, 0, -3), .9); i.box(.17, .17, .10, "board", (0, 2.06, .06), bevel=0)


# ---------------------------------------------------------------- the platform
@module("mrt_psd")   # 3.8 m of the platform's screen doors: the fixed panes from x -1 to 1 (the glass is the builder's), the doorway from 1 to 2.8; the header over both, 2.05 to 2.42; the platform at +z... both sides are finished
def mrt_psd(i):
    for x in (-.98, 0, .98): i.box(.05, 2.05, .07, "stainless", (x, 1.025, 0), bevel=.004, segs=1)
    i.box(2.0, .16, .06, "stainless", (0, .08, 0), bevel=0); i.box(2.0, .05, .06, "stainless", (0, 2.03, 0), bevel=0); i.box(3.8, .37, .16, "stainless", (.9, 2.235, 0), bevel=.012, segs=1); i.box(3.8, .05, .17, "line", (.9, 2.40, 0), bevel=0)
    for s in (-1, 1):   # the leaves slid back behind the panes
        i.box(.05, 1.96, .035, "steel_i", (.92 if s > 0 else 2.88 - 3.8, 1.02, -.055), bevel=0)
    for z, t in ((1, 0), (-1, 180)):
        i.sticker("psd_line", 1.90, .27, 640, line_strip, (0, 2.225, z * .0815), (0, t, 0), .35)
        i.sticker("psd_door", .62, .20, 180, lambda p: (p.fill(BOARD), exit_box(p, 10, 9, 40, 3), p.text("小心月台間隙", 116, 20, 19, W), p.text("Mind the gap", 116, 42, 14, W, False)), (1.9, 2.225, z * .0815), (0, t, 0), .4)
        i.sticker("psd_lean", .26, .26, 80, lambda p: (p.fill(PALE), p.disc(40, 32, 26, (.78, .10, .08)), p.disc(40, 32, 19, W), p.line([(24, 48), (56, 16)], (.78, .10, .08), 6), p.text("請勿倚靠", 40, 70, 15, INK)), (-.5, 1.42, z * .036), (0, t, 0), .4)
        i.box(.50, .012, .012, "flap", (.5, 1.18, z * .036), bevel=0); i.box(.95, .012, .004, "white", (-.5, 1.18, z * .034), bevel=0); i.box(.06, .03, .012, "ledr", (1.18, 2.10, z * .084), bevel=0)


@module("mrt_queue")   # where to stand in line before a door, laid on the floor: 2.4 x 1.6, the door at -z
def mrt_queue(i): i.sticker("queue", 2.4, 1.6, 300, lambda p: (p.fill((.42, .42, .41)), [(p.line([(x, 190), (x, 40)], (.95, .80, .20), 7), p.poly([(x - 16, 44), (x + 16, 44), (x, 14)], (.95, .80, .20))) for x in (40, 84, 216, 260)], p.poly([(150, 190), (134, 160), (143, 160), (143, 60), (157, 60), (157, 160), (166, 160)], (.95, .95, .92)), p.text("先下後上", 150, 34, 22, (.95, .95, .92))), (0, .004, 0), (-90, 0, 0), .55)


def studs(p):
    p.fill((.80, .60, .12)); p.line([(0, 0), (96, 0), (96, 96), (0, 96), (0, 0)], (.52, .39, .10), 3)
    for a in range(5):
        for b in range(5): x, y = 10 + a * 19, 10 + b * 19; p.disc(x + 1.5, y + 2, 7, (.55, .40, .08)); p.disc(x, y, 6.4, (.88, .68, .16)); p.disc(x - 1.5, y - 1.5, 3, (.96, .78, .26))


def ways(p):
    p.fill((.80, .60, .12)); p.line([(0, 0), (96, 0), (96, 96), (0, 96), (0, 0)], (.52, .39, .10), 3)
    for b in range(4): y = 14 + b * 22.6; p.rect(6, y - 4, 86, 11, (.55, .40, .08), 5); p.rect(5, y - 6, 86, 11, (.88, .68, .16), 5); p.rect(8, y - 5, 80, 3, (.96, .78, .26), 1)


@module("mrt_yellow")   # 3.0 m of the warning strip with its studs, .30 wide, laid on the floor along x
def mrt_yellow(i): i.box(3.0, .008, .30, "bump", (0, .004, 0), bevel=0); [i.sticker("studs", .30, .30, 96, studs, (-1.35 + k * .30, .0085, 0), (-90, 0, 0), .6) for k in range(10)]


@module("mrt_yellow_way")   # 3.0 m of the blind's guiding strip: bars along x, .30 wide
def mrt_yellow_way(i): i.box(3.0, .008, .30, "bump", (0, .004, 0), bevel=0); [i.sticker("ways", .30, .30, 96, ways, (-1.35 + k * .30, .0085, 0), (-90, 0, 0), .6) for k in range(10)]


@module("mrt_track")   # 6.0 m of track along x: two rails on blocks in a slab, the third rail under its cover at -z; the bed at y 0
def mrt_track(i):
    for z in (-.735, .735):
        i.slab([(-.072, .055), (.072, .055), (.066, .070), (.012, .082), (.012, .148), (.036, .156), (.036, .190), (-.036, .190), (-.036, .156), (-.012, .148), (-.012, .082), (-.066, .070)], 6.0, "track", "x", (0, 0, z), bevel=0) if not FAR(i) else i.box(6.0, .13, .07, "track", (0, .125, z), bevel=0); i.box(6.0, .003, .050, "shine", (0, .1915, z), bevel=0)
    for k in range(8): x = -2.625 + k * .75; i.box(.24, .10, 2.30, "conc", (x, .05, 0), bevel=0); [i.box(.10, .035, .20, "rust", (x, .075, z), bevel=0) for z in (-.735, .735)] if not FAR(i) else None
    i.box(6.0, .10, .09, "track", (0, .30, -1.42), bevel=0); i.slab([(-.12, .40), (.09, .40), (.09, .43), (-.09, .43), (-.09, .47), (-.12, .47)] if False else [(-.13, .22), (-.105, .22), (-.105, .40), (.10, .40), (.10, .425), (-.13, .425)], 6.0, "yellow", "x", (0, 0, -1.42), bevel=0); [i.lathe([(.05, 0), (.03, .08), (.055, .12), (.03, .16), (.04, .24)], "porc_w", (x, .02, -1.42), seg=9) for x in (-2.2, .8)]; [i.box(.30, .06, .12, "conc_dark", (x, .03, -1.42), bevel=0) for x in (-2.2, .8)]


@module("mrt_tray")   # 6.0 m of the tunnel's cable trays along x on their brackets, the wall behind at z 0: two trays, cables sagging between, the foot (the bracket's) at y 0, .95 high
def mrt_tray(i):
    for x in (-2.0, 0, 2.0):
        i.box(.05, .95, .05, "zinc", (x, .475, .03), bevel=0); [i.box(.045, .04, .42, "zinc", (x, y, .22), bevel=0) for y in (.10, .48, .86)]
    g = np.random.default_rng(4)
    for y in (.13, .51):
        for k in range(5):
            z = .10 + k * .068; q = g.uniform(.018, .032); P = [(-3.0, y + q, z)] + [(x, y + q - (.045 * g.uniform(.4, 1.2) if j % 2 == 0 else 0), z + g.uniform(-.008, .008)) for j, x in enumerate(np.arange(-3.0, 3.01, 1.0)) if 0 < j < 6] + [(3.0, y + q, z)]; i.tube(P, q, ("black", "black", "cable", "grey_dark", "pvc_orange")[k], 6)
    i.box(6.0, .012, .36, "zinc", (0, .885, .20), bevel=0); i.box(6.0, .05, .012, "zinc", (0, .90, .38), bevel=0)


@module("mrt_pipe")   # 6.0 m of the fire main along x with its red couplings, on the wall at z 0: its middle at y 0
def mrt_pipe(i): i.rod((-3.0, 0, .16), (3.0, 0, .16), .055, "red_metal", 10, 0); [i.rod((x - .05, 0, .16), (x + .05, 0, .16), .072, "iron_i", 10, 0) for x in (-1.5, 1.5)]; [(i.box(.04, .05, .16, "zinc", (x, -.07, .08), bevel=0), i.box(.05, .22, .02, "zinc", (x, -.03, .01), bevel=0)) for x in (-2.4, 0, 2.4)]


@module("mrt_bulkhead")   # a tunnel lamp on the wall in its cage: .30 x .20, its middle at y 0
def mrt_bulkhead(i): i.box(.30, .17, .07, "zinc", (0, 0, .035), bevel=.02, segs=2); i.blob(.24, .12, .10, "lampglass", (0, 0, .07), p=3.2, nu=12, nv=8); [i.tube([(x, -.075, .06), (x, -.05, .135), (x, .05, .135), (x, .075, .06)], .005, "iron_i", 4) for x in (-.08, 0, .08)]; i.tube([(-.13, 0, .06), (-.10, 0, .138), (.10, 0, .138), (.13, 0, .06)], .005, "iron_i", 4); i.tube([(0, .085, .03), (0, .5, .03)], .010, "black", 5)


@module("mrt_post")   # the tunnel's plates on the wall: the kilometre, the way to the nearest exit both ways; 1.1 x .42, its middle at y 0
def mrt_post(i): i.sticker("km", .42, .42, 110, lambda p: (p.fill(W), p.rect(0, 0, 110, 110, (.10, .22, .50)), p.rect(6, 6, 98, 98, W), p.text("R", 55, 26, 24, INK), p.text("24", 55, 58, 36, INK), p.text("+300", 55, 90, 22, INK, False)), (-.33, 0, .012), rough=.4); i.box(1.10, .42, .01, "steel_i", (0, 0, .006), bevel=0); i.sticker("exit_ways", .60, .40, 160, lambda p: (p.fill((.05, .50, .22)), p.text("緊急出口", 80, 24, 25, W), arrow(p, 34, 56, 40, 180), p.text("240 m", 84, 56, 18, W), arrow(p, 34, 86, 40, 0, W), p.text("60 m", 84, 86, 18, W)), (.22, 0, .012), rough=.35)


@module("mrt_phone")   # the tunnel's emergency telephone in its box: .34 x .46 x .18, its foot at y 0
def mrt_phone(i): i.box(.34, .46, .16, "yellow", (0, .23, .08), bevel=.012, segs=1); i.sticker("sos", .28, .20, 100, lambda p: (p.fill((.10, .12, .16)), p.text("緊急電話", 50, 24, 21, W), p.text("SOS", 50, 52, 26, (.98, .78, .10))), (0, .34, .1612), rough=.4); i.box(.05, .20, .045, "black", (-.05, .13, .17), (0, 0, 6), .012, 1); i.box(.03, .06, .03, "steel_i", (.13, .20, .165), bevel=0)


def esc_side(i, q):
    P = [(-7.05, -7.0), (-6.0, -7.0), (6.0, 0.0), (7.05, 0.0)]; sk = [(-7.05, -7.0), (-5.9, -7.0), (6.1, 0.0), (7.05, 0.0), (7.05, .30), (5.95, .30), (-6.05, -6.70), (-7.05, -6.70)]
    i.slab(sk, .16, "stainless", "z", (0, 0, -.06 * q), bevel=0); up = .93; H = [(-7.0, -7.0 + .42), (-7.22, -7.0 + .52), (-7.30, -7.0 + .70), (-7.20, -7.0 + .87), (-7.0, -7.0 + up), (-6.0, -7.0 + up + .02), (-5.4, -6.70 + up + .02), (5.4, -.36 + up + .02), (6.0, up + .02), (7.0, up), (7.20, .87), (7.30, .70), (7.22, .52), (7.0, .42)]
    i.tube([(x, y, -.06 * q) for x, y in H], .038, "black", 8, False, .7); i.tube([(x + (.0 if abs(x) < 7 else -.03 * np.sign(x)), y - .055, -.06 * q) for x, y in H[3:11]], .018, "steel_i", 5)
    [i.box(1.05, .02, .16, "stainless", (s * 6.52, (0 if s > 0 else -7.0) + .31, -.06 * q), bevel=0) for s in (-1, 1)]; i.box(.5, .012, .02, "bump", (6.35, .15, .021 * q), bevel=0); i.cyl(.045, .02, "red", (6.75, .18, .025 * q), (90, 0, 0), 12, .003)


@module("mrt_esc_side")   # one side of the escalator (12 m along x, 7 m down to -x): skirt, the glass's rails, the black handrail with its ends; the upper floor at y 0, x 6; the steps' side is +z
def mrt_esc_side(i): esc_side(i, 1)


@module("mrt_esc_side_b")   # the other one: the steps' side is -z
def mrt_esc_side_b(i): esc_side(i, -1)


@module("mrt_esc_comb")   # the plate at an escalator's end: 1.66 wide along z, .95 along x, the comb at -x
def mrt_esc_comb(i): i.box(.95, .012, 1.66, "steel_i", (0, .006, 0), bevel=0); i.box(.12, .016, 1.60, "bump", (-.42, .010, 0), bevel=0); [i.box(.70, .004, .010, "gunmetal", (.06, .013, -.74 + k * .115), bevel=0) for k in range(14)] if not FAR(i) else None


# ---------------------------------------------------------------- the train
MIND = lambda p: (p.fill((.95, .80, .16)), p.disc(30, 26, 20, (.78, .10, .08)), p.text("手", 30, 26, 24, W), p.text("小心", 30, 52, 12, INK))


@module("mrt_car_bay")   # the outside of a car between two doors: 1 m of it (stretched along x): the stripe, the sill's rail, the skirt with its gear; the platform's height at y 0, the car's outer face at z 0
def mrt_car_bay(i): i.box(1.0, .16, .012, "carblue", (0, .62, .006), bevel=0); i.box(1.0, .035, .013, "line", (0, .50, .0065), bevel=0); i.box(1.0, .025, .03, "carwhite", (0, .86, .012), bevel=0); i.box(1.0, .06, .05, "gunmetal", (0, -.02, .02), bevel=0); i.box(1.0, .46, .03, "steel_dark", (0, -.45, -.06), bevel=0); i.box(1.0, .05, .04, "carwhite", (0, 2.43, .012), bevel=0)


@module("mrt_car_door")   # a shut pair of door leaves seen from both sides: 1.70 x 2.25, the platform's height at y 0
def mrt_car_door(i):
    for s in (-1, 1):
        i.box(.845, 2.25, .035, "carwhite", (s * .4245, 1.125, 0), bevel=.004, segs=1); i.box(.56, .92, .045, "black", (s * .42, 1.42, 0), bevel=.02, segs=1); i.box(.50, .86, .052, "pane2", (s * .42, 1.42, 0), bevel=0); i.box(.845, .16, .040, "carblue", (s * .4245, .62, 0), bevel=0)
        i.sticker("doorhand", .17, .17, 60, MIND, (s * .14, 1.05, .0225), rough=.4)
        i.sticker("doorhand", .17, .17, 60, MIND, (s * .14, 1.05, -.0225), (0, 180, 0), .4)
    i.box(.014, 2.25, .045, "rubber", (0, 1.125, 0), bevel=0)


@module("mrt_seats")   # a bench of four along the car's side (the wall behind at z 0): 1.0 m a unit, stretched along x: a shell, its back, the heater's grille below
def mrt_seats(i):
    i.box(1.0, .39, .36, "liner", (0, .195, .20), bevel=0); i.box(.94, .10, .012, "gunmetal", (0, .15, .381), bevel=0)
    for k in range(2): x = -.25 + k * .5; i.box(.485, .055, .45, "seatblue", (x, .425, .245), (3, 0, 0), .024, 2); i.box(.485, .46, .045, "seatblue", (x, .69, .045), (-6, 0, 0), .020, 2); i.box(.34, .012, .30, "seatprio", (x, .4535, .245), (3, 0, 0), .004, 1)


@module("mrt_seat_end")   # the screen at a bench's end, with its pole up to the ceiling 2.4 m up: in the plane of x 0, the wall at z 0
def mrt_seat_end(i): i.slab([(.03, .30), (.50, .30), (.52, .40), (.50, 1.15), (.44, 1.28), (.03, 1.30)], .022, "liner", "x", (0, 0, 0), bevel=.006, segs=1); i.tube([(0, 0, .54), (0, 1.4, .54), (0, 1.75, .46), (0, 2.40, .30)], .016, "steel_i", 7)


@module("mrt_straps")   # 1 m of grab rail with its hanging straps: the rail at y 0, along x
def mrt_straps(i):
    i.rod((-.5, 0, 0), (.5, 0, 0), .016, "steel_i", 8, 0); i.rod((0, 0, 0), (0, .26, 0), .012, "steel_i", 6, 0)
    for k, x in enumerate((-.36, -.12, .12, .36)): t = (.05, -.04, .08, -.02)[k]; i.box(.028, .17, .008, "strap", (x, -.085, t * .3), (t * 90, 0, 0), 0); i.box(.040, .05, .018, "black", (x, -.18, t * .75), (t * 90, 0, 0), .004, 1); i.arc(.052, 0, 360, .008, "strap", (x, -.255, t), (t * 60, 12 * (k - 1.5), 0), 14, 5) if not FAR(i) else i.box(.10, .10, .010, "strap", (x, -.255, t), bevel=0)


@module("mrt_car_top")   # 1 m of a car's inside over the windows (stretched along x): advertising frames, the line's strip, the air slots; the wall at z 0, y 0 at the door's top, the ceiling at .15... leaned
def mrt_car_top(i): i.box(1.0, .20, .02, "liner", (0, .05, .05), (24, 0, 0), 0); i.box(1.0, .012, .10, "gunmetal", (0, .14, .16), bevel=0)


@module("mrt_car_line")   # the line's map over a door inside the car: 1.5 x .15, the wall at z 0, its middle at y 0
def mrt_car_line(i): i.sticker("car_line", 1.5, .17, 620, lambda p: line_strip(p, 13, 1.12), (0, 0, .012), (-24, 0, 0), .4)


@module("mrt_car_ad")   # three advertisements in a row over the windows: 1.6 x .22, its middle at y 0
def mrt_car_ad(i):
    for k, (key, bg, d) in enumerate((("cad0", (.92, .30, .24), lambda p: (p.text("好眠枕", 90, 24, 32, W), p.text("今晚就睡好", 90, 50, 17, W, False))), ("cad1", (.96, .93, .82), lambda p: (p.text("青山補習班", 90, 24, 29, (.12, .30, .20)), p.text("指考衝刺 即日招生", 90, 50, 15, (.12, .30, .20), False))), ("cad2", (.14, .44, .62), lambda p: (p.text("防疫五步驟", 90, 24, 29, W), p.text("洗手・口罩・回報", 90, 50, 16, W, False))))): i.sticker(key, .50, .19, 180, (lambda bg, d: lambda p: (p.fill(bg), d(p)))(bg, d), (-.53 + k * .53, 0, .014), (-24, 0, 0), .5)


@module("mrt_cab_face")   # the train's front, over a flat wall at z 0: 3.0 wide (2.9), the platform's height at y 0: the mask with its screen, lamps, the board with where it goes, the bumper; .32 deep
def mrt_cab_face(i):
    i.slab([(0, -.55), (.20, -.50), (.28, .0), (.30, .55), (.22, 1.0), (.10, 2.05), (0, 2.50)], 2.94, "carwhite", "x", (0, 0, 0), bevel=.02, segs=2); i.slab([(.235, .98), (.258, 1.0), (.135, 2.02), (.112, 2.0)], 2.56, "pane2", "x", (0, 0, 0), bevel=0); i.box(.05, 1.10, .02, "carwhite", (0, 1.50, .215), (-6.7, 0, 0), 0)
    i.box(2.95, .15, .04, "carblue", (0, .70, .275), (-9, 0, 0), .006, 1); i.box(2.95, .035, .04, "line", (0, .58, .295), bevel=0); i.sticker("dest", 1.0, .20, 260, lambda p: (p.fill((.02, .02, .03)), p.text("象山", 80, 26, 36, (.36, .17, .06)), p.text("Xiangshan", 180, 27, 23, (.36, .17, .06), False)), (0, 2.17, .098), (-8, 0, 0), .2)
    for s in (-1, 1):
        i.box(.52, .15, .03, "black", (s * 1.10, .33, .285), bevel=.02, segs=1); [i.lathe([(.058, 0), (.050, .015), (0, .012)], m, (s * (1.0 + k * .17), .33, .298), (90, 0, 0), 14) for k, m in ((0, "lampglass"), (1, "lampglass"))]; i.lathe([(.040, 0), (.034, .012), (0, .010)], "ledr", (s * 1.30, .33, .298), (90, 0, 0), 10)
        i.tube([(s * .55, 1.02, .26), (s * .30, 1.30, .235), (s * .12, 1.62, .20)], .012, "black", 5); i.box(.02, .42, .012, "black", (s * .20, 1.44, .222), (-6, 0, s * 24), 0)
    i.box(2.5, .22, .22, "gunmetal", (0, -.42, .20), bevel=.02, segs=1); i.cyl(.13, .36, "steel_dark", (0, -.42, .40), (90, 0, 0), 14, .01); i.sticker("carno", .34, .13, 90, lambda p: (p.fill(PALE), p.text("117", 45, 17, 28, INK)), (-1.12, .98 - .06, .262), (-24, 0, 0), .4)


@module("mrt_cab_desk")   # the driver's desk: 2.4 x 1.02 x .62 (the driver at +z): slanted panel, dark screens, the master handle, a telephone; his seat before it
def mrt_cab_desk(i):
    i.slab([(-.31, 0), (.12, 0), (.12, .55), (.31, .72), (.31, .78), (-.05, .95), (-.31, 1.02)], 2.4, "grey_dark", "x", (0, 0, 0), bevel=.008, segs=1); A = (-25, 0, 0)
    for x, w in ((-.62, .34), (-.18, .40), (.30, .34)): i.box(w, .02, .24, "black", (x, .895, .10), (25, 0, 0), .004, 1); i.box(w - .05, .004, .19, "scr", (x, .9075, .104), (25, 0, 0), 0)
    g = np.random.default_rng(3); [i.cyl(.014, .02, ("ledr", "ledg", "yellow", "white", "blue")[g.integers(5)], (.60 + a * .055, .875 - b * .022, .06 + b * .055), (25, 0, 0), 8, 0) for a in range(9) for b in range(4)] if not FAR(i) else None
    i.box(.10, .05, .12, "gunmetal", (-1.0, .90, .10), (25, 0, 0), .008, 1); i.tube([(-1.0, .91, .10), (-1.0, 1.05, .06), (-1.0, 1.08, .06)], .014, "steel_i", 6); i.box(.12, .035, .035, "black", (-1.0, 1.09, .06), bevel=.012, segs=2); i.box(.06, .20, .05, "black", (1.10, .97, -.05), (0, 0, 8), .014, 2)
    i.cyl(.17, .02, "gunmetal", (-.15, .01, .80), seg=14); i.cyl(.035, .42, "steel_i", (-.15, .22, .80), seg=10); i.box(.46, .10, .44, "black", (-.15, .48, .80), bevel=.03, segs=2); i.box(.44, .56, .09, "black", (-.15, .84, 1.02), (8, 0, 0), .03, 2)


@module("mrt_bogie")   # a car's bogie on the rails, along x: 2.7 long; the rail's top at y 0
def mrt_bogie(i):
    for x in (-1.0, 1.0): [i.cyl(.42, .11, "track", (x, .42, s * .735), (90, 0, 0), 20, .012) for s in (-1, 1)]; i.rod((x, .42, -.9), (x, .42, .9), .07, "steel_dark", 10, 0); [i.box(.30, .24, .16, "gunmetal", (x, .42, s * 1.02), bevel=.02, segs=1) for s in (-1, 1)]
    for s in (-1, 1): i.slab([(-1.25, .36), (-.85, .32), (-.4, .20), (.4, .20), (.85, .32), (1.25, .36), (1.25, .54), (.8, .56), (.4, .46), (-.4, .46), (-.8, .56), (-1.25, .54)], .12, "steel_dark", "z", (0, 0, s * 1.02), bevel=.01, segs=1); i.cyl(.19, .22, "rubber", (0, .60, s * .95), seg=14)
    i.box(.7, .30, 1.9, "gunmetal", (0, .45, 0), bevel=.02, segs=1); [i.box(.36, .30, .5, "gunmetal", (x, .40, 0), bevel=.03, segs=1) for x in (-.55, .55)]


@module("mrt_under")   # the boxes under a car between its bogies, along x: 6.0 long; the car's floor's underside at y 0
def mrt_under(i): [i.box(w, h, d, m, (x, -h / 2, z), bevel=.012, segs=1) for x, z, w, h, d, m in ((-2.2, -.75, 1.3, .46, 1.0, "steel_dark"), (-.6, -.85, 1.5, .40, .8, "gunmetal"), (1.4, -.8, 1.9, .48, .9, "steel_dark"), (-1.6, .8, 2.1, .44, .9, "gunmetal"), (.5, .8, 1.4, .48, .9, "steel_dark"), (2.2, .82, 1.1, .38, .85, "gunmetal"))]; i.rod((-3, -.12, .1), (3, -.12, .1), .04, "steel_dark", 8, 0); i.rod((-3, -.2, -.15), (3, -.2, -.15), .03, "black", 6, 0)


# ---------------------------------------------------------------- upstairs
@module("mrt_entrance")   # the way down from the pavement, over an opening 4.4 x 9.0 (z -4.5, the bottom's end, to 4.5, where one goes in): granite kerb, steel posts, a sloping roof with its gutter, the name on the front; the glass is the builder's
def mrt_entrance(i):
    for s in (-1, 1):
        i.box(.24, .55, 9.24, "granite_l", (s * 2.30, .275, 0), bevel=.012, segs=1); i.box(.28, .05, 9.3, "stainless", (s * 2.30, .575, 0), bevel=0)
        for k in range(6): z = -4.42 + k * 1.768; i.box(.09, 2.35 + .34 * k / 5, .09, "stainless", (s * 2.30, .60 + (2.35 + .34 * k / 5) / 2, z), bevel=.006, segs=1)
        i.slab([(-4.72, 2.86), (4.95, 3.24), (4.95, 3.40), (-4.72, 3.02)], .12, "stainless", "x", (s * 2.30, 0, 0), bevel=.006, segs=1)
    i.box(4.84, .55, .24, "granite_l", (0, .275, -4.58), bevel=.012, segs=1); i.box(4.88, .05, .28, "stainless", (0, .575, -4.58), bevel=0); [i.box(.07, 2.30, .07, "stainless", (x, 1.72, -4.50), bevel=0) for x in (-1.15, 0, 1.15)]
    i.slab([(-4.95, 3.00), (5.45, 3.41), (5.45, 3.47), (-4.95, 3.06)], 5.3, "slat", "x", (0, 0, 0), bevel=0); [i.box(4.6, .10, .08, "stainless", (0, 2.90 + .40 * k / 5, -4.4 + k * 1.76), bevel=0) for k in range(6)]; [i.box(.012, .035, 10.4, "stainless", (x, 3.262, .25), (-2.26, 0, 0), 0) for x in np.arange(-2.4, 2.5, .6)]
    i.box(5.3, .62, .14, "board", (0, 3.30, 5.45), bevel=.01, segs=1); i.box(5.3, .07, .15, "line", (0, 2.985, 5.45), bevel=0)
    i.sticker("entr", 5.1, .54, 760, lambda p: (p.fill(BOARD), exit_box(p, 12, 10, 60, 1), p.rect(92, 10, 60, 60, LINE, 7), p.text("R", 122, 40, 44, W), p.text("捷運松壽站", 290, 28, 42, W), p.text("MRT Songshou Station", 290, 62, 19, W, False), p.text("信義路五段", 530, 28, 32, W), p.text("Xinyi Rd. Sec. 5", 530, 60, 18, W, False), arrow(p, 700, 40, 44, -90)), (0, 3.31, 5.522), rough=.4)
    i.sticker("entr_b", 4.4, .46, 560, lambda p: (p.fill(BOARD), p.text("捷運松壽站", 200, 22, 34, W), p.text("MRT Songshou Station", 200, 47, 15, W, False), exit_box(p, 420, 8, 42, 1), p.rect(480, 8, 42, 42, LINE, 5), p.text("R", 501, 29, 30, W)), (0, 2.72, -4.63), (0, 180, 0), .4); i.box(4.6, .52, .06, "board", (0, 2.72, -4.59), bevel=0)
    [i.box(1.4, .05, .10, "lampglass", (0, 2.92 + .40 * k / 3, -3.2 + k * 2.2), bevel=0) for k in range(4)]; [i.rod((s * 2.36, 2.95, -4.68), (s * 2.36, .60, -4.68), .035, "stainless", 8, 0) for s in (-1, 1)]


@module("mrt_pylon")   # the sign by the way down: 3.4 m: a steel post, a red plate with the line's letter lit at night, the exit's number
def mrt_pylon(i):
    i.box(.50, 3.4, .10, "stainless", (0, 1.70, 0), bevel=.012, segs=1); i.box(.62, .10, .30, "granite_l", (0, .05, 0), bevel=.01, segs=1)
    for s in (-1, 1): i.sticker("pylon", .46, 1.30, 130, lambda p: (p.fill(LINE), p.disc(65, 60, 46, W), p.text("R", 65, 60, 66, LINE), p.text("捷運", 65, 142, 48, W), p.text("MRT", 65, 184, 27, W), p.text("松壽", 65, 236, 48, W), p.text("Songshou", 65, 276, 20, W, False), exit_box(p, 40, 306, 50, 1)), (0, 2.68, s * .0515), (0, 0 if s > 0 else 180, 0), .35)
    for s in (-1, 1): i.sticker("pylon_hours", .40, .44, 120, lambda p: (p.fill(PALE), p.text("營運時間", 60, 18, 18, INK), p.text("06:00 – 24:00", 60, 42, 16, INK, False), p.line([(8, 60), (112, 60)], LINE, 3), p.text("首班車 06:03", 60, 78, 14, INK, False), p.text("末班車 00:12", 60, 98, 14, INK, False), p.text("暫停營運", 60, 120, 18, (.78, .10, .08))), (0, 1.35, s * .0515), (0, 0 if s > 0 else 180, 0), .4)


# ---------------------------------------------------------------- the staff's side, the gates, the fall
@module("mrt_switchgear")   # a switch cabinet: .8 x 2.0 x .5: meters, lamps, a big handle, the warning
def mrt_switchgear(i):
    i.box(.79, 1.90, .48, "gasgrey", (0, 1.05, 0), bevel=.008, segs=1); i.box(.78, .10, .46, "black", (0, .05, 0), bevel=0); i.box(.72, .90, .012, "gasgrey", (0, .60, .243), bevel=.004, segs=1); i.box(.72, .74, .012, "gasgrey", (0, 1.50, .243), bevel=.004, segs=1); [i.box(.44, .008, .006, "black", (0, .24 + k * .030, .250), bevel=0) for k in range(7)]
    for x in (-.20, .02): i.box(.16, .16, .02, "black", (x, 1.72, .252), bevel=.004, segs=1); i.sticker("meter", .13, .13, 56, lambda p: (p.fill((.93, .92, .86)), p.line([(28 + 20 * math.cos(math.radians(a)), 44 - 20 * math.sin(math.radians(a))) for a in range(20, 161, 10)], INK, 2), p.line([(28, 44), (12, 34)], (.78, .10, .08), 2), p.text("kV", 28, 34, 10, INK, False)), (x, 1.72, .2625), rough=.2)
    [i.lathe([(.020, 0), (.018, .014), (0, .022)], m, (.17 + (k % 3) * .06, 1.76 - (k // 3) * .08, .249), (90, 0, 0), 10) for k, m in enumerate(("ledr", "ledg", "yellow", "white", "red", "green"))]; i.box(.10, .10, .03, "black", (.20, 1.42, .258), bevel=.004, segs=1); i.box(.03, .17, .03, "red", (.20, 1.45, .285), (0, 0, 35), .006, 1); i.box(.03, .12, .02, "steel_i", (.31, .66, .255), bevel=.004, segs=1)
    i.sticker("hv", .22, .22, 80, lambda p: (p.fill((.95, .80, .16)), p.poly([(40, 6), (6, 62), (74, 62)], INK), p.poly([(40, 14), (14, 58), (66, 58)], (.95, .80, .16)), p.poly([(44, 22), (30, 42), (39, 42), (35, 56), (50, 36), (41, 36)], INK), p.text("高壓危險", 40, 71, 14, INK)), (-.14, 1.36, .2505), rough=.4); i.box(.72, .06, .02, "line", (0, 1.95, .244), bevel=0)


@module("mrt_control")   # the flood gates' control box on a wall (behind at z -.15): .5 x .7 x .3, its middle at y 0
def mrt_control(i):
    i.box(.48, .68, .22, "yellow_metal", (0, 0, -.04), bevel=.014, segs=1); i.box(.54, .04, .28, "yellow_metal", (0, .355, -.02), (8, 0, 0), .004, 1); i.box(.38, .14, .012, "black", (0, .20, .072), bevel=.004, segs=1); i.box(.34, .10, .006, "scr", (0, .20, .079), bevel=0)
    for k, (m, t) in enumerate((("green", "升"), ("red", "停"), ("grey_dark", "降"))): x = -.13 + k * .13; i.lathe([(.034, 0), (.034, .012), (.026, .014), (.026, .030), (0, .034)], m, (x, .03, .07), (90, 0, 0), 14); i.sticker("ctl%d" % k, .07, .045, 34, (lambda t: lambda p: (p.fill(W), p.text(t, 17, 11, 16, INK)))(t), (x, -.045, .0708), rough=.5)
    i.sticker("flood", .40, .17, 160, lambda p: (p.fill((.95, .80, .16)), p.text("防水閘門", 80, 22, 31, INK), p.text("Flood gate", 80, 50, 18, INK, False)), (0, -.17, .0708), rough=.4); i.tube([(.12, -.34, -.04), (.12, -.60, -.05), (.10, -.95, -.10)], .016, "black", 6); i.cyl(.02, .02, "steel_i", (.20, -.29, .072), (90, 0, 0), 10, 0)


@module("mrt_winch")   # the hand winch on the wall (behind at z -.15): its plate, the drum with wire on it, two cogs, the square end where the handle goes; .45 x .5, its middle at y 0
def mrt_winch(i):
    i.box(.46, .52, .02, "iron", (0, 0, -.14), bevel=.004, segs=1); [i.slab([(-.13, -.16), (.13, -.12), (.13, .12), (-.13, .16)], .02, "iron_i", "x", (x, 0, 0), bevel=.004, segs=1) for x in (-.16, .10)]; i.cyl(.065, .24, "rust", (-.03, .02, .02), (0, 0, 90), 14, 0); [i.arc(.072, 0, 360, .006, "steel_i", (-.11 + k * .018, .02, .02), (0, 90, 0), 14, 4) for k in range(9)] if not FAR(i) else None
    [i.cyl(q, .03, "iron_i", (x, y, z), (0, 0, 90), 22, .003) for q, x, y, z in ((.125, .14, .02, .02), (.045, .145, -.135, .08))]; i.rod((.10, -.135, .08), (.25, -.135, .08), .012, "steel_i", 4, 0); i.box(.05, .035, .035, "steel_i", (.235, -.135, .08), bevel=0); i.tube([(-.03, .085, .02), (-.03, .30, -.06), (-.03, .9, -.08), (-.03, 1.9, -.09)], .006, "steel_i", 5)
    i.sticker("winch", .20, .08, 90, lambda p: (p.fill((.95, .80, .16)), p.text("手動絞盤", 45, 18, 20, INK)), (-.03, -.215, -.1285), rough=.5)


@module("mrt_floodgate")   # a flood gate's face over its slab, seen from +x... laid in the plane of x 0: 6.5 along z, 4.8 high: ribs, rivets, the striped foot, its number; the slab .3 thick is the builder's
def mrt_floodgate(i):
    for q in (-1, 1):
        for y in (.50, 1.55, 2.60, 3.65, 4.62): i.box(.12, .16, 6.4, "steel_dark", (q * .205, y, 0), bevel=0)
        for z in (-3.1, -1.55, 0, 1.55, 3.1): i.box(.10, 4.75, .12, "steel_dark", (q * .195, 2.38, z), bevel=0)
        [i.box(.012, .34, .40, "yellow" if k % 2 else "black", (q * .272, .50, -3.0 + k * .40), bevel=0) for k in range(16)]
        i.sticker("gate_no_1", 1.9, .72, 260, lambda p: (p.fill((.16, .17, .18)), p.text("防水閘門 W-2", 130, 36, 38, (.86, .84, .76)), p.text("閉鎖時禁止進入", 130, 74, 21, (.95, .78, .16))), (q * .158, 2.08, .78), (0, 90 * q, 0), .7)


@module("mrt_cart")   # the track gang's trolley: 6.0 along x, 2.6 wide, its boards at y .9 (the rails' top at y .19): a frame on four wheels, a railing at one end, a cable drum and tool boxes on it
def mrt_cart(i):
    for z in (-1, 1): i.box(5.9, .20, .12, "yellow_metal", (0, .74, z * 1.18), bevel=.006, segs=1); [i.cyl(.29, .10, "track", (x, .48, z * .735), (90, 0, 0), 18, .008) for x in (-2.2, 2.2)]
    [i.box(.12, .18, 2.3, "yellow_metal", (x, .74, 0), bevel=0) for x in (-2.9, -1.0, 1.0, 2.9)]; [i.rod((x, .48, -.95), (x, .48, .95), .04, "steel_dark", 8, 0) for x in (-2.2, 2.2)]; [i.box(5.96, .035, .245, "ply", (0, .865, -1.16 + k * .258), bevel=0) for k in range(10)]
    [i.rod((2.9, .88, z), (2.9, 1.85, z), .022, "yellow_metal", 7, 0) for z in (-1.15, 0, 1.15)]; [i.rod((2.9, y, -1.15), (2.9, y, 1.15), .022, "yellow_metal", 7, 0) for y in (1.4, 1.85)]
    for z in (-.42, .42): i.cyl(.62, .05, "ply", (1.6, 1.51, z), (90, 0, 0), 24, 0)
    i.cyl(.44, .78, "black", (1.6, 1.51, 0), (90, 0, 0), 20, 0); [i.arc(.45, 0, 360, .018, "black", (1.6, 1.51, -.33 + k * .066), (0, 0, 0), 20, 5) for k in range(11)] if not FAR(i) else None
    i.box(1.0, .42, .50, "red_metal", (-1.5, 1.10, .2), bevel=.012, segs=1); i.box(1.02, .04, .52, "red_metal", (-1.5, 1.33, .2), bevel=.006, segs=1); i.box(.8, .30, .8, "ply", (-.4, 1.04, -.6), bevel=0); [i.rod((-2.7 + k * .05, .92 + k * .02, -.9), (-.9 + k * .05, .92 + k * .02, -.95), .022, "steel_i", 6, 0) for k in range(4)]; i.lathe([(.14, 0), (.14, .02), (.10, .03), (.03, .42), (0, .43)], "orange", (-2.5, .88, .85), seg=14)


@module("mrt_rubble")   # what came down with the roof: 4.4 x 1.3 x 3.2: broken slabs, lumps, bent steel; its foot at y 0
def mrt_rubble(i):
    g = np.random.default_rng(77)
    for k in range(11): q = g.uniform(.35, 1.0); i.blob(q * 1.25, q * .62, q, "conc" if k % 3 else "conc_dark", (g.uniform(-1.7, 1.7), q * .20 + max(0, .55 - abs(k - 5) * .1) * g.random(), g.uniform(-1.2, 1.2)), (g.uniform(-18, 18), g.uniform(0, 180), g.uniform(-18, 18)), 3.4, .10, 5 + k, 9, 6, 25)
    for x, y, z, a, b, w, d in ((-.7, .62, .2, 24, 30, 1.7, 1.2), (.9, .50, -.5, -20, -40, 1.5, 1.1), (.2, .95, .6, 12, 75, 1.2, .9)):
        i.box(w, .22, d, "conc", (x, y, z), (a, b, a * .6), .012, 1); [i.tube([(x + math.cos(math.radians(b)) * w * .45, y + .1, z + t), (x + math.cos(math.radians(b)) * w * .75, y + .22 + g.uniform(0, .2), z + t * 1.2), (x + math.cos(math.radians(b)) * w * .95, y + g.uniform(.0, .45), z + t * 1.6)], .009, "rust", 5) for t in (-.3, 0, .3)]
    [i.blob(q, q * .7, q * .9, "conc", (g.uniform(-2.2, 2.2), q * .28, g.uniform(-1.6, 1.6)), (g.uniform(-20, 20), g.uniform(0, 180), 0), 3.6, .025, 40 + k, 6, 4, 25) for k in range(26) for q in (g.uniform(.10, .26),)] if not FAR(i) else None
