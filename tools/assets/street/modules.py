"""The parts Taiwanese streets are made of (WP-208): windows, iron window cages, awnings, air conditioners, pipes, meters, tanks,
sheds, shutters, gates, plants, washing, poles and what stands about on the pavement. Made with items/item_lib. Metres.
Front parts: x along the wall, y up, z out of the wall; the origin is the middle of the opening's sill (windows, cages,
awnings) or of the foot. "tint" vertices take each copy's own colour (street.gdshader)."""
import math, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "items"))
import numpy as np
import item_lib
from item_lib import M
MODULES = {}
M.update({"rope": ((.40, .30, .16), .9, 0, None), "tint": ((1, 1, 1), 2.55, 0, None), "tint_metal": ((1, 1, 1), 2.55, .12, None), "tint_dark": ((.42, .42, .42), 2.65, .12, None), "tint_cloth": ((1, 1, 1), 2.95, 0, None), "tint_plastic": ((1, 1, 1), 2.35, 0, None),
    "mirror": ((.55, .60, .64), .06, 1, None), "pane": ((.030, .040, .045), .08, .0, None), "pane2": ((.050, .062, .066), .10, 0, None), "frost": ((.30, .34, .34), .45, 0, None), "inside": ((.012, .012, .013), .9, 0, None), "curtain": ((.42, .38, .30), .95, 0, None), "curtain2": ((.22, .28, .30), .95, 0, None), "blind": ((.46, .45, .41), .7, 0, None),
    "frame": ((.44, .45, .45), .45, .5, None), "frame_dark": ((.055, .045, .038), .5, .4, None), "zinc": ((.33, .34, .345), .5, .6, None), "acwhite": ((.56, .55, .50), .55, 0, None), "acgrille": ((.10, .10, .10), .7, 0, None), "pvc": ((.40, .40, .385), .6, 0, None), "pvc_orange": ((.42, .20, .07), .65, 0, None), "cable": ((.010, .010, .011), .8, 0, None), "conc": ((.27, .265, .25), .93, 0, None), "conc_dark": ((.13, .13, .125), .95, 0, None),
    "greenpoly": ((.035, .24, .13), .35, 0, None), "soil": ((.035, .022, .013), 1, 0, None), "pot": ((.30, .10, .045), .85, 0, None), "pot_dark": ((.035, .032, .032), .7, 0, None), "foam": ((.66, .66, .63), .85, 0, None), "leaf": ((.060, .165, .026), .74, 0, None), "leaf_dark": ((.028, .095, .020), .72, 0, None), "leaf_light": ((.15, .27, .045), .76, 0, None), "bark": ((.10, .075, .055), .95, 0, None), "bloom": ((.62, .05, .16), .7, 0, None), "stripe_y": ((.62, .42, .02), .7, 0, None), "stripe_k": ((.02, .02, .02), .7, 0, None), "stool_red": ((.50, .02, .02), .4, 0, None), "stool_blue": ((.03, .12, .42), .4, 0, None), "tarp": ((.03, .13, .42), .6, 0, None), "bronze": ((.16, .09, .045), .45, .5, None), "gasgrey": ((.22, .23, .22), .6, .3, None), "gasblue": ((.05, .14, .28), .5, .2, None), "tiles_grey": ((.30, .30, .285), .5, 0, None)})
K = (.06, .06, .07); W = (.96, .95, .92); RED = (.78, .10, .08)


def FAR(i): return type(i).__name__ == "Far"   # the drawing for a distance (build_street.py)


def module(name):
    def add(f): MODULES[name] = f; return f
    return add


def bar(i, a, b, t, mat):
    """A square bar from a to b, t thick (12 triangles)."""
    a, b = np.array(a, float), np.array(b, float); d = b - a; L = np.linalg.norm(d); ax = int(np.argmax(np.abs(d)))
    if abs(d[ax]) > .999 * L: s = [t, t, t]; s[ax] = L; i.box(*s, mat, tuple((a + b) / 2), bevel=0)
    else: i.rod(tuple(a), tuple(b), t * .62, mat, 4, 0)


# ================================================================ windows (origin: the middle of the sill, in the wall's face; the reveal is .16 deep)
def sash(i, w, h, z, fr, panes, y=0):
    """Sliding panes side by side in an aluminium frame. panes: what each shows."""
    f = .045
    for a, b in (((-w / 2, y + f / 2, z), (w / 2, y + f / 2, z)), ((-w / 2, y + h - f / 2, z), (w / 2, y + h - f / 2, z))): bar(i, a, b, f, fr)
    for x in (-w / 2 + f / 2, w / 2 - f / 2): bar(i, (x, y, z), (x, y + h, z), f, fr)
    n = len(panes); pw = (w - 2 * f) / n
    for k, p in enumerate(panes):
        x = -w / 2 + f + pw * (k + .5); dz = .018 * (1 if k % 2 else -1); g, back = p; q = .03
        for a, b in (((x - pw / 2, y + f + q / 2, z + dz), (x + pw / 2, y + f + q / 2, z + dz)), ((x - pw / 2, y + h - f - q / 2, z + dz), (x + pw / 2, y + h - f - q / 2, z + dz))): bar(i, a, b, q, fr)
        for sx in (-1, 1): bar(i, (x + sx * (pw / 2 - q / 2), y + f, z + dz), (x + sx * (pw / 2 - q / 2), y + h - f, z + dz), q, fr)
        if g == "open": i.box(pw, h - 2 * f, .01, "inside", (x, y + h / 2, z - .10), bevel=0); continue
        i.box(pw - q, h - 2 * f - q, .006, g, (x, y + h / 2, z + dz), bevel=0)
        if back:   # a curtain close behind the glass, seen as a paler part of the pane
            c, a0, a1 = back; i.box((pw - q) * (a1 - a0), h - 2 * f - q - .02, .004, c, (x - (pw - q) / 2 + (pw - q) * (a0 + a1) / 2, y + h / 2, z + dz + .0045), bevel=0)


def sill(i, w): i.box(w + .16, .05, .10, "conc", (0, -.025, .045), bevel=.006, segs=1)


@module("win_a")
def win_a(i): sash(i, 1.6, 1.3, -.10, "frame", [("pane", ("curtain", 0, .55)), ("pane2", None)]); sill(i, 1.6)


@module("win_b")
def win_b(i): sash(i, 1.6, 1.3, -.10, "frame", [("frost", None), ("pane", ("blind", 0, 1))]); [i.box(.70, .004, .002, "frame_dark", (.38, .12 + k * .075, -.072), bevel=0) for k in range(15)]; sill(i, 1.6)


@module("win_c")
def win_c(i): sash(i, 1.6, 1.3, -.10, "frame_dark", [("pane", ("curtain2", 0, 1)), ("open", None)]); i.box(.30, 1.1, .02, "curtain2", (.62, .65, -.14), (0, 14, 0), .004); sill(i, 1.6)


@module("win_d")   # a pane replaced by a board with an extractor or an air conditioner's hole
def win_d(i): sash(i, 1.6, 1.3, -.10, "frame", [("pane2", ("curtain", .3, 1)), ("frost", None)]); i.box(.70, .42, .012, "wood_pale", (.38, .28, -.075), bevel=0); i.cyl(.13, .03, "acgrille", (.38, .28, -.062), (90, 0, 0), 14); sill(i, 1.6)


@module("win_small")
def win_small(i): sash(i, .7, .6, -.10, "frame", [("frost", None)]); [i.box(.60, .006, .04, "frost", (0, .08 + k * .075, -.085), (35, 0, 0), 0) for k in range(6)]; sill(i, .7)


@module("win_strip")   # a closed-in balcony: 2.6 m of aluminium windows on the parapet
def win_strip(i): sash(i, 2.6, 1.55, -.05, "frame", [("pane", ("curtain", 0, .8)), ("frost", None), ("pane2", None), ("frost", None)]); i.box(2.6, .03, .10, "frame", (0, -.015, -.02), bevel=0); bar(i, (-1.3, 1.08, -.03), (1.3, 1.08, -.03), .035, "frame")


@module("win_strip_b")
def win_strip_b(i): sash(i, 2.6, 1.55, -.05, "frame_dark", [("pane2", None), ("pane", ("blind", 0, 1)), ("open", None), ("pane", ("curtain2", 0, 1))]); i.box(2.6, .03, .10, "frame_dark", (0, -.015, -.02), bevel=0)


@module("door_balcony")   # the sliding door at the back of an open balcony (origin: its foot)
def door_balcony(i): sash(i, 1.7, 2.15, 0, "frame", [("pane", ("curtain", 0, .7)), ("pane2", None)]); i.box(.5, .75, .02, "pane2", (1.25, 1.5, 0), bevel=0); i.box(.42, .62, .55, "acwhite", (-1.25, .55, .30), bevel=.02); i.box(.36, .03, .5, "blind", (-1.25, .87, .30), bevel=0)


# ================================================================ iron window cages (鐵窗); origin as the windows'
def cage_frame(i, w, h, d, m, y0=-.06, pan=True, roof=None, t=.022):
    for y in (y0, y0 + h):
        for a, b in (((-w / 2, y, d), (w / 2, y, d)), ((-w / 2, y, 0), (-w / 2, y, d)), ((w / 2, y, 0), (w / 2, y, d))): bar(i, a, b, t * 1.3, m)
    for x in (-w / 2, w / 2): bar(i, (x, y0, d), (x, y0 + h, d), t * 1.3, m)
    if pan: [bar(i, (-w / 2 + w * (k + .5) / 7, y0, 0), (-w / 2 + w * (k + .5) / 7, y0, d), t * .8, m) for k in range(7)]
    if roof == "tin": rib_roof(i, w + .14, d + .22, y0 + h + .10, m if m == "zinc" else "zinc", .10)
    if roof == "green": rib_roof(i, w + .16, d + .26, y0 + h + .11, "greenpoly", .12)


def rib_roof(i, w, d, y, mat, drop, n=None):
    """A ribbed sheet sloping down away from the wall."""
    n = n or max(int(w / .11), 4); a = math.degrees(math.atan2(drop, d)); i.box(w, .006, math.hypot(d, drop), mat, (0, y - drop / 2, d / 2), (a, 0, 0), 0)
    for k in range(n): i.box(.022, .020, math.hypot(d, drop), mat, (-w / 2 + w * (k + .5) / n, y - drop / 2 + .010, d / 2), (a, 0, 0), 0)


def vbars(i, w, y0, y1, z, n, m, t=.014): [bar(i, (-w / 2 + w * k / n, y0, z), (-w / 2 + w * k / n, y1, z), t, m) for k in range(1, n)]
def sides(i, w, y0, y1, d, n, m, t=.014): [bar(i, (s * w / 2, y0, d * k / n), (s * w / 2, y1, d * k / n), t, m) for k in range(1, n) for s in (-1, 1)]


@module("cage_bars")
def cage_bars(i): w, h, d = 1.76, 1.5, .46; cage_frame(i, w, h, d, "tint_metal", roof="tin"); vbars(i, w, -.06, h - .06, d, 14, "tint_metal"); sides(i, w, -.06, h - .06, d, 4, "tint_metal"); [bar(i, (-w / 2, y, d), (w / 2, y, d), .020, "tint_metal") for y in (.42, .94)]; [bar(i, (s * w / 2, y, 0), (s * w / 2, y, d), .016, "tint_metal") for y in (.42, .94) for s in (-1, 1)]


@module("cage_arch")   # the old kind: arches and a sunburst above, straight bars below
def cage_arch(i):
    w, h, d, m = 1.76, 1.5, .40, "tint_metal"; cage_frame(i, w, h, d, m, roof="green"); vbars(i, w, -.06, .84, d, 12, m); sides(i, w, -.06, 1.44, d, 4, m); bar(i, (-w / 2, .84, d), (w / 2, .84, d), .022, m); bar(i, (-w / 2, .16, d), (w / 2, .16, d), .018, m)
    for c in (-w / 4, w / 4):
        i.arc(w / 4 - .01, 0, 180, .008, m, (c, .84, d), n=11, seg=4); i.arc(w / 8, 0, 180, .007, m, (c, .84, d), n=8, seg=4)
        for a in range(20, 180, 28): bar(i, (c + math.cos(math.radians(a)) * w / 8, .84 + math.sin(math.radians(a)) * w / 8, d), (c + math.cos(math.radians(a)) * (w / 4), .84 + math.sin(math.radians(a)) * (w / 4), d), .012, m)
    bar(i, (0, .84, d), (0, 1.44, d), .016, m); [i.arc(.10, 0, 360, .006, m, (x, 1.32, d), n=9, seg=4) for x in (-w / 2 + .10, 0, w / 2 - .10)]


def diamonds(i, w, y0, y1, z, step, m, t=.010):
    h = y1 - y0; n = int((w + h) / step) + 1
    for k in range(n):
        q = -w / 2 - h + k * step + step / 2
        for s in (1, -1):
            a, b = max(q, -w / 2), min(q + h, w / 2)
            if b - a > .05: ya, yb = y0 + a - q, y0 + b - q; bar(i, (s * a, ya, z), (s * b, yb, z), t, m)


@module("cage_diamond")
def cage_diamond(i): w, h, d, m = 1.76, 1.5, .34, "tint_metal"; cage_frame(i, w, h, d, m, roof="tin"); diamonds(i, w, -.06, 1.44, d, .155, m); sides(i, w, -.06, 1.44, d, 3, m); bar(i, (0, -.06, d), (0, 1.44, d), .022, m)


@module("cage_flat")   # bars flush with the wall, each with a bend at its foot
def cage_flat(i): w, m = 1.66, "tint_metal"; [i.tube([(-w / 2 + w * (k + .5) / 11, 1.30, .03), (-w / 2 + w * (k + .5) / 11, .40, .04), (-w / 2 + w * (k + .5) / 11, .18, .14), (-w / 2 + w * (k + .5) / 11, .02, .10), (-w / 2 + w * (k + .5) / 11, -.02, .03)], .008, m, 4) for k in range(11)]; [bar(i, (-w / 2, y, .03), (w / 2, y, .03), .020, m) for y in (.02, .66, 1.28)]


@module("cage_deep")   # a deep one used as a shelf: plants, boxes, a mop
def cage_deep(i):
    w, h, d, m = 1.84, 1.7, .62, "tint_metal"; cage_frame(i, w, h, d, m, y0=-.20, roof="green"); vbars(i, w, -.20, 1.50, d, 10, m, .016); sides(i, w, -.20, 1.50, d, 4, m, .016); [bar(i, (-w / 2, y, d), (w / 2, y, d), .018, m) for y in (.22, .64, 1.06)]
    i.box(.40, .26, .30, "foam", (.48, -.05, .32), bevel=.01); i.rod((.78, -.18, .20), (.70, 1.30, .10), .010, "blue", 6, 0)


@module("cage_balcony_bars")   # from the parapet to the slab above, 2.6 m
def cage_balcony_bars(i): w, m = 2.6, "tint_metal"; vbars(i, w, 0, 1.75, .02, 20, m); [bar(i, (-w / 2, y, .02), (w / 2, y, .02), .026, m) for y in (.01, .60, 1.18, 1.74)]; [bar(i, (x, 0, .02), (x, 1.75, .02), .030, m) for x in (-w / 2, 0, w / 2)]


@module("cage_balcony_arch")
def cage_balcony_arch(i):
    w, m = 2.6, "tint_metal"; vbars(i, w, 0, 1.10, .04, 16, m); [bar(i, (-w / 2, y, .04), (w / 2, y, .04), .026, m) for y in (.01, 1.10, 1.74)]; [bar(i, (x, 0, .04), (x, 1.75, .04), .030, m) for x in (-w / 2, 0, w / 2)]
    for c in (-w * .375, -w * .125, w * .125, w * .375):
        q = w / 8; i.arc(q - .012, 0, 180, .009, m, (c, 1.10, .04), n=11, seg=4); [bar(i, (c, 1.10, .04), (c + math.cos(math.radians(a)) * q, 1.10 + math.sin(math.radians(a)) * q, .04), .011, m) for a in range(30, 180, 30)]; i.arc(.13, 180, 360, .007, m, (c, 1.72, .04), n=8, seg=4)


@module("cage_balcony_diamond")
def cage_balcony_diamond(i): w, m = 2.6, "tint_metal"; diamonds(i, w, 0, 1.75, .02, .17, m, .010); [bar(i, (-w / 2, y, .02), (w / 2, y, .02), .026, m) for y in (.01, 1.74)]; [bar(i, (x, 0, .02), (x, 1.75, .02), .030, m) for x in (-w / 2, -w / 6, w / 6, w / 2)]


@module("rail_balcony")   # an open balcony's rail on a low parapet
def rail_balcony(i): w, m = 2.6, "tint_metal"; vbars(i, w, 0, .34, .0, 18, m); [bar(i, (-w / 2, y, 0), (w / 2, y, 0), .030, m) for y in (.02, .35)]


# ================================================================ awnings and roofs of tin
@module("awn_green")
def awn_green(i): rib_roof(i, 2.0, .75, .26, "greenpoly", .26); [i.rod((x, 0, .02), (x, .06, .70), .010, "zinc", 5, 0) for x in (-.9, 0, .9)]; bar(i, (-1, .0, .735), (1, .0, .735), .022, "zinc")


@module("awn_canvas")   # a rounded hood of canvas, 2 m
def awn_canvas(i):
    n = 9; P = [(.62 * math.sin(t) ** .9, .62 * math.cos(t)) for t in np.linspace(0, math.pi / 2, 7)]
    for k in range(n):
        x0, x1 = -1 + 2 * k / n, -1 + 2 * (k + 1) / n
        i.slab([(z, y) for z, y in P] + [(z * .985, y * .985) for z, y in P[::-1]], x1 - x0, "tint_cloth" if k % 2 == 0 else "cloth_white", c=((x0 + x1) / 2, 0, 0), bevel=0)
    for k in range(n): x0 = -1 + 2 * (k + .5) / n; i.slab([(x0 - .10, 0), (x0 + .10, 0), (x0 + .10, -.11), (x0, -.16), (x0 - .10, -.11)], .004, "tint_cloth" if k % 2 == 0 else "cloth_white", "z", c=(0, .01, .615), bevel=0)


@module("tin_canopy")   # over a ground floor: 3 m wide, 1.5 deep, on struts from the wall
def tin_canopy(i):
    rib_roof(i, 3.0, 1.5, .42, "tint_metal", .36, 26); bar(i, (-1.5, .03, 1.46), (1.5, .03, 1.46), .05, "zinc"); bar(i, (-1.5, .34, .06), (1.5, .34, .06), .05, "zinc")
    for x in (-1.3, 0, 1.3): i.rod((x, .36, .02), (x, .02, 1.45), .018, "zinc", 5, 0); i.rod((x, -.45, .02), (x, .10, 1.05), .016, "zinc", 5, 0)
    i.box(3.0, .10, .012, "zinc", (0, .0, 1.51), bevel=0)


@module("shed_tin")   # what is built on a roof (頂樓加蓋): 4 x 3 m, 2.5 high, its front at z 0
def shed_tin(i):
    for x in np.arange(-1.93, 2, .14): i.box(.05, 2.3, .025, "tint_metal", (x, 1.15, .0), bevel=0); i.box(.05, 2.3, .025, "tint_metal", (x, 1.15, -3.0), bevel=0)
    for z in np.arange(-2.93, 0, .14): [i.box(.025, 2.3, .05, "tint_metal", (s * 2, 1.15, z), bevel=0) for s in (-1, 1)]
    i.box(4, 2.3, .02, "tint_metal", (0, 1.15, -.02), bevel=0); i.box(4, 2.3, .02, "tint_metal", (0, 1.15, -2.98), bevel=0); [i.box(.02, 2.3, 3, "tint_metal", (s * 1.98, 1.15, -1.5), bevel=0) for s in (-1, 1)]
    i.at(0, 1.05, .03); sash(i, 2.2, .95, 0, "frame", [("pane", None), ("frost", None), ("pane2", None)]); i.at()
    i.at(0, 2.62, -3.25); rib_roof(i, 4.5, 3.7, 0, "tint_metal", .42, 34); i.at(); bar(i, (-2.25, 2.17, .44), (2.25, 2.17, .44), .06, "zinc")


@module("roof_frame")   # a sheet roof on posts over an open terrace: 4 x 2.6
def roof_frame(i):
    [bar(i, (x, 0, z), (x, 2.3, z), .06, "zinc") for x in (-1.95, 0, 1.95) for z in (-2.5, 0)]; i.at(0, 2.62, -2.8); rib_roof(i, 4.4, 3.1, 0, "tint_metal", .30, 32); i.at(); bar(i, (-1.95, .95, 0), (1.95, .95, 0), .035, "zinc"); bar(i, (-1.95, .5, 0), (1.95, .5, 0), .03, "zinc"); bar(i, (-1.95, 2.28, 0), (1.95, 2.28, 0), .05, "zinc")


@module("tank")   # the stainless water tank every roof has
def tank(i):
    i.lathe([(.60, .95), (.60, 1.0), (.56, 1.02), (.56, 2.20), (.50, 2.30), (.24, 2.42), (.20, 2.42), (.20, 2.48), (0, 2.50)], "zinc", seg=20); [i.lathe([(.56, y - .03), (.585, y), (.56, y + .03)], "zinc", seg=20) for y in (1.25, 1.5, 1.75, 2.0)]
    [bar(i, (sx * .42, 0, sz * .42), (sx * .42, .95, sz * .42), .05, "rust") for sx in (-1, 1) for sz in (-1, 1)]; [bar(i, (-.5, .93, z), (.5, .93, z), .06, "rust") for z in (-.42, .42)]; [bar(i, (x, .93, -.5), (x, .93, .5), .06, "rust") for x in (-.42, .42)]; i.tube([(.5, 1.1, .1), (.72, 1.05, .1), (.74, .1, .1), (.74, .04, .9)], .022, "pvc", 6); i.rod((-.57, .95, .2), (-.57, 2.3, .2), .012, "zinc", 5, 0); i.rod((-.57, .95, -.1), (-.57, 2.3, -.1), .012, "zinc", 5, 0); [bar(i, (-.57, 1.1 + k * .28, -.1), (-.57, 1.1 + k * .28, .2), .014, "zinc") for k in range(5)]


@module("antenna")
def antenna(i): i.rod((0, 0, 0), (0, 2.6, 0), .018, "zinc", 6, 0); bar(i, (-.7, 2.4, 0), (.7, 2.4, 0), .016, "zinc"); [bar(i, (-.62 + k * .18, 2.4, -.30 + .02 * k), (-.62 + k * .18, 2.4, .30 - .02 * k), .010, "zinc") for k in range(8)]; [i.rod((0, 1.7, 0), (x, 0, z), .003, "cable", 3, 0) for x, z in ((.8, .4), (-.8, .4), (0, -.9))]


# ================================================================ on the wall
@module("ac_window")
def ac_window(i): i.box(.62, .42, .55, "acwhite", (0, .21, .22), bevel=.012, segs=1); i.box(.56, .30, .01, "acgrille", (0, .22, .499), bevel=0); [i.box(.56, .010, .016, "acwhite", (0, .09 + k * .040, .503), bevel=0) for k in range(7)]; [i.box(.012, .24, .30, "acgrille", (s * .312, .24, .30), bevel=0) for s in (-1, 1)]; [i.rod((s * .26, -.02, .02), (s * .26, -.02, .50), .010, "rust", 5, 0) for s in (-1, 1)]; [i.rod((s * .26, -.30, .02), (s * .26, -.02, .48), .010, "rust", 5, 0) for s in (-1, 1)]; i.tube([(.2, .02, .46), (.21, -.10, .47), (.19, -.35, .12), (.20, -1.3, .05)], .009, "pvc", 5)


def split_unit(i, x=0, y=0, z=0):
    i.at(x, y, z).box(.80, .56, .29, "acwhite", (0, .28, .20), bevel=.012, segs=1); i.cyl(.225, .012, "acgrille", (-.12, .28, .348), (90, 0, 0), 22, 0); [i.arc(q, 0, 360, .005, "acwhite", (-.12, .28, .358), n=17, seg=4) for q in (.06, .115, .17, .225)]; [bar(i, (-.12 - .22 * math.cos(a), .28 - .22 * math.sin(a), .358), (-.12 + .22 * math.cos(a), .28 + .22 * math.sin(a), .358), .007, "acwhite") for a in np.arange(0, math.pi, math.pi / 4)]
    [i.box(.10, .008, .004, "acgrille", (.30, .12 + k * .03, .346), bevel=0) for k in range(10)]; [i.rod((s * .33, -.02, .0), (s * .33, -.02, .36), .014, "zinc", 5, 0) for s in (-1, 1)]; [i.rod((s * .33, -.28, .01), (s * .33, -.02, .34), .012, "zinc", 5, 0) for s in (-1, 1)]; i.at()


@module("ac_split")
def ac_split(i): split_unit(i); i.tube([(.42, .20, .12), (.56, .22, .06), (.60, .60, .035), (.62, 1.5, .035)], .024, "foam", 6); i.tube([(.42, .14, .12), (.50, .02, .06), (.48, -1.2, .03)], .010, "pvc", 5)


@module("ac_stack")
def ac_stack(i): split_unit(i); split_unit(i, 0, .72, 0); i.tube([(.42, .20, .12), (.56, .22, .06), (.60, .9, .035), (.62, 2.2, .035)], .034, "foam", 6); i.tube([(-.30, -.02, .12), (-.34, -.2, .05), (-.33, -1.6, .03)], .010, "pvc", 5)


@module("pipe")   # a storey (3 m) of drainpipe
def pipe(i): i.rod((0, 0, .075), (0, 3.0, .075), .050, "tint_plastic", 10, 0); i.lathe([(.050, 0), (.058, .01), (.058, .12), (.050, .13)], "tint_plastic", (0, 2.55, .075), seg=10); [i.box(.14, .03, .02, "zinc", (0, y, .02), bevel=0) or i.lathe([(.053, y - .012), (.053, y + .012)], "zinc", (0, 0, .075), seg=10) for y in (.6, 2.0)]


@module("pipe_branch")
def pipe_branch(i): pipe(i); i.tube([(0, 1.6, .075), (.10, 1.75, .075), (.42, 1.88, .075), (.55, 1.90, .02)], .034, "tint_plastic", 8)


@module("pipes_thin")   # water pipes and conduits side by side
def pipes_thin(i): [i.rod((x, 0, .03), (x, 3.0, .03), q, m, 6, 0) for x, q, m in ((-.10, .013, "zinc"), (-.05, .013, "zinc"), (.0, .016, "pvc"), (.06, .010, "cable"), (.09, .008, "cable"))]; [i.box(.26, .025, .012, "zinc", (0, y, .012), bevel=0) for y in (.7, 2.1)]


@module("meters")   # electricity meters: glass domes on a board, their cables
def meters(i):
    i.box(1.10, .66, .03, "grey", (0, 0, .015), bevel=0)
    for k in range(4): x = -.40 + k * .27; i.box(.21, .34, .07, "black", (x, .05, .06), bevel=.01, segs=1); i.lathe([(.085, 0), (.085, .05), (.06, .075), (0, .08)], "clear", (x, .08, .095), (90, 0, 0), 14); i.round("meter", .078, 96, lambda p: (p.disc(48, 48, 47, W), p.rect(20, 26, 56, 18, K), p.text("04172", 48, 35, 14, W), p.text("kWh", 48, 62, 13, K), p.rect(24, 70, 48, 5, RED)), (x, .08, .178), (0, 0, 0), .2); i.box(.16, .10, .05, "acwhite", (x, -.20, .05), bevel=.006, segs=1); i.tube([(x, .22, .05), (x + .02, .40, .04), (x * .6, .62, .03), (x * .4, .95, .03)], .010, "cable", 5)
    i.tube([(-.4, -.26, .05), (-.3, -.42, .05), (.1, -.46, .04), (.4, -.36, .04), (.45, -.9, .03)], .012, "cable", 5)


@module("cable_run")   # 3 m of the black cables that run along every front
def cable_run(i):
    for k, (y, z, q, s) in enumerate(((0, .05, .014, .05), (.05, .06, .010, .09), (-.05, .07, .010, .13), (.02, .10, .007, .18), (-.02, .045, .016, .03))): i.tube([(x, y - s * (1 - (x / 1.5) ** 2) , z) for x in np.linspace(-1.5, 1.5, 7)], q, "cable", 5)
    i.box(.12, .16, .07, "black", (.6, -.10, .06), bevel=.01, segs=1); [i.arc(.10 + .012 * k, 0, 340, .006, "cable", (-.7, -.22, .06 + k * .008), n=14, seg=4) for k in range(3)]; i.box(.03, .16, .05, "zinc", (-1.45, 0, .03), bevel=0); i.box(.03, .16, .05, "zinc", (1.45, 0, .03), bevel=0)


@module("laundry")   # on a pole before the window
def laundry(i):
    i.rod((-1.0, 0, .30), (1.0, 0, .30), .012, "zinc", 6, 0); [bar(i, (x, .02, 0), (x, .02, .34), .016, "zinc") for x in (-.85, .85)]
    def shirt(x, m, w=.46, h=.60): i.slab([(x - w * .22, .0), (x - w * .5, -.10), (x - w * .62, -.26), (x - w * .46, -.30), (x - w * .36, -.20), (x - w * .36, -h), (x + w * .36, -h), (x + w * .36, -.20), (x + w * .46, -.30), (x + w * .62, -.26), (x + w * .5, -.10), (x + w * .22, 0), (x, -.05)], .012, m, "z", c=(0, 0, .30), bevel=0)
    shirt(-.62, "tint_cloth"); shirt(-.10, "cloth_white"); i.slab([(.20, 0), (.52, 0), (.54, -.78), (.40, -.80), (.36, -.24), (.32, -.80), (.18, -.78)], .012, "cloth_navy", "z", c=(0, 0, .30), bevel=0); i.slab([(.60, 0), (.95, 0), (.95, -.62), (.60, -.60)], .008, "tint_cloth", "z", c=(0, 0, .30), bevel=0)


# ================================================================ ground floors
@module("shutter")   # a steel roller shutter, 3 m x 2.7, its box above
def shutter(i):
    for k in range(34): i.slab([(.000, k * .079), (.017, k * .079 + .014), (.020, k * .079 + .040), (.014, k * .079 + .066), (.000, k * .079 + .076)], 3.0, "tint_metal", bevel=0); i.box(3.0, .008, .006, "tint_dark", (0, k * .079 + .078, .001), bevel=0)
    i.box(3.0, .09, .05, "zinc", (0, .045, .02), bevel=0); i.box(.12, .03, .03, "zinc", (0, .11, .05), bevel=0); i.box(.07, .07, .012, "steel", (.0, .75, .024), bevel=0); [i.box(.07, 2.75, .08, "zinc", (s * 1.5, 1.37, .02), bevel=0) for s in (-1, 1)]; i.box(3.14, .34, .30, "tint_metal", (0, 2.86, .10), bevel=.01, segs=1); i.box(3.14, .02, .31, "tint_dark", (0, 2.69, .10), bevel=0)


@module("gate_steel")   # a stainless street door of a walk-up: 1.7 x 2.4, a barred light above
def gate_steel(i):
    for s in (-1, 1): x = s * .42; i.box(.80, 2.10, .045, "steel", (x, 1.07, .02), bevel=.006, segs=1); i.box(.62, .80, .02, "zinc", (x, .60, .045), bevel=.01, segs=1); [bar(i, (x - .30 + k * .10, 1.12, .05), (x - .30 + k * .10, 2.02, .05), .018, "steel") for k in range(7)]; i.box(.66, .92, .006, "inside", (x, 1.57, .036), bevel=0); i.arc(.20, 0, 180, .010, "gold", (x, 1.12, .055), n=10, seg=4); i.box(.50, .10, .008, "gold", (x, .60, .058), bevel=0)
    i.box(.05, .26, .06, "gold", (.05, 1.02, .06), bevel=.008, segs=1); [bar(i, (-.84 + k * .14, 2.16, .02), (-.84 + k * .14, 2.48, .02), .016, "steel") for k in range(13)]; [bar(i, (-.86, y, .02), (.86, y, .02), .05, "steel") for y in (2.13, 2.50)]; [bar(i, (s * .86, 0, .02), (s * .86, 2.5, .02), .06, "steel") for s in (-1, 1)]
    for s in (-1, 1): i.sticker("fu", .26, .26, 128, lambda p: (p.fill((.78, .08, .07)), p.text("福", 64, 64, 92, (.95, .75, .2), font="SignBrush")), (s * .42, 1.62, .064), (0, 0, 180 if s < 0 else 0), .8)


@module("gate_red")   # the older kind: painted iron, red
def gate_red(i): i.box(1.66, 2.10, .04, "tint_metal", (0, 1.05, .015), bevel=0); [i.box(.70, y1 - y0, .02, "tint_metal", (s * .41, (y0 + y1) / 2, .04), bevel=.008, segs=1) for s in (-1, 1) for y0, y1 in ((.15, .85), (.98, 1.98))]; bar(i, (0, 0, .045), (0, 2.1, .045), .03, "tint_metal"); i.box(.12, .16, .05, "gold", (.12, 1.0, .06), bevel=.006, segs=1); [bar(i, (-.84 + k * .12, 2.14, .02), (-.84 + k * .12, 2.46, .02), .016, "tint_metal") for k in range(15)]; [bar(i, (s * .86, 0, .02), (s * .86, 2.5, .02), .06, "tint_metal") for s in (-1, 1)]; bar(i, (-.86, 2.5, .02), (.86, 2.5, .02), .05, "tint_metal"); i.sticker("spring", .16, .60, 80, lambda p: (p.fill((.78, .10, .08)), p.column("平安如意", 40, 52, 58, (.10, .07, .05), 1.12)), (-.70, 1.5, .062), (0, 0, 0), .8); i.sticker("spring2", .16, .60, 80, lambda p: (p.fill((.78, .10, .08)), p.column("萬事亨通", 40, 52, 58, (.10, .07, .05), 1.12)), (.70, 1.5, .062), (0, 0, 0), .8)


@module("mailboxes")
def mailboxes(i): [(i.box(.26, .30, .16, ("steel", "green", "steel", "red", "steel", "steel")[k], (-.30 + (k % 3) * .30, .17 + (k // 3) * .36, .09), bevel=.008, segs=1), i.box(.18, .02, .01, "black", (-.30 + (k % 3) * .30, .24 + (k // 3) * .36, .172), bevel=0), i.sticker("mail%d" % k, .10, .06, 60, lambda p, k=k: (p.fill(W), p.text(("1F", "2F", "2F-1", "3F", "4F", "5F")[k], 30, 18, 22)), (-.30 + (k % 3) * .30, .12 + (k // 3) * .36, .1712), (0, 0, 0))) for k in range(6)]; i.box(.10, .5, .04, "acwhite", (.60, .36, .02), bevel=.004, segs=1); [i.cyl(.012, .012, "black", (.60, .20 + j * .08, .044), (90, 0, 0), 8, 0) for j in range(5)]


@module("step")   # the raised, tiled step before a door, 1.8 m
def step(i): i.box(1.8, .15, .55, "conc", (0, .075, .27), bevel=.01, segs=1); i.box(1.76, .012, .50, "tiles_grey", (0, .154, .27), bevel=0)


# ================================================================ about the street
@module("pole")   # a concrete power pole with crossarms, transformer, street cabinet, stripes
def pole(i):
    i.lathe([(.17, 0), (.155, 3), (.115, 9.6), (0, 9.6)], "conc", seg=14); [i.lathe([(.174 - .0005 * k, .45 + k * .2), (.173 - .0005 * k, .65 + k * .2)], "stripe_y" if k % 2 else "stripe_k", seg=14) for k in range(7)]
    for y, L in ((9.2, 1.9), (8.5, 1.9), (7.1, 1.2)):
        bar(i, (-L / 2, y, .16), (L / 2, y, .16), .08, "zinc")
        for x in np.linspace(-L / 2 + .08, L / 2 - .08, 4): i.lathe([(.02, 0), (.045, .03), (.03, .06), (.045, .09), (.03, .12), (.02, .16)], "wood_dark", (x, y + .04, .16), seg=8)
    for s in (-1, 1): i.lathe([(.20, 0), (.23, .03), (.23, .75), (.20, .80), (.10, .83)], "gasgrey", (s * .36, 7.35, -.08), seg=14); i.lathe([(.02, 0), (.05, .04), (.03, .09), (.05, .14), (.02, .20)], "wood_dark", (s * .36, 8.18, -.08), seg=8); i.tube([(s * .36, 8.38, -.08), (s * .5, 8.45, .05), (s * .55, 8.55, .16)], .010, "cable", 4)
    bar(i, (-.6, 7.30, -.08), (.6, 7.30, -.08), .08, "zinc"); i.box(.34, .55, .22, "acwhite", (0, 3.6, .22), bevel=.01, segs=1); i.tube([(.10, 3.9, .16), (.13, 5.5, .14), (.10, 7.0, .13)], .022, "cable", 5); i.tube([(-.08, 3.9, .16), (-.12, 6.5, .13)], .016, "pvc", 5); i.sticker("polenum", .12, .30, 60, lambda p: (p.fill(W), p.column("安和78", 30, 24, 30, K), p.text("0417", 30, 132, 20, K)), (0, 2.1, .162), (0, 0, 0), .6); [bar(i, (-.20, 3.0 + k * .45, 0), (.20, 3.0 + k * .45, 0), .018, "zinc") for k in range(9)]


@module("lamp")   # the lane's lamp: a bracket arm off a wall or a pole, at 5 m (origin: its fixing)
def lamp(i): i.tube([(0, -.3, .02), (0, .1, .10), (0, .32, .5), (0, .38, 1.1)], .028, "zinc", 7); i.slab([(1.0, .36), (1.1, .44), (1.6, .43), (1.72, .38), (1.6, .34)], .22, "acwhite", bevel=.02, segs=1); i.box(.16, .02, .42, "white", (0, .333, 1.36), bevel=0); i.box(.10, .30, .04, "zinc", (0, -.2, .02), bevel=0)


@module("barricade")   # what keeps a doorway free: a red frame, 請勿停車
def barricade(i):
    for z in (-.26, .26): i.tube([(-.45, 0, z), (-.45, .02, z), (-.45, .90, z * .15), (.45, .90, z * .15), (.45, .02, z), (.45, 0, z)], .014, "red", 6)
    [i.sticker("noparking", .74, .40, 360, lambda p: (p.fill((.80, .16, .10)), p.rect(8, 8, 344, 178, W, 6), p.rect(14, 14, 332, 166, (.80, .16, .10), 4), p.text("請勿停車", 180, 72, 76, W, font="SignRound"), p.text("車庫出入口", 180, 146, 40, (.98, .86, .3), font="SignRound")), (0, .60, s * .125), (s * -14, 0 if s > 0 else 180, 0), .5) for s in (1, -1)]; i.box(.76, .42, .01, "red", (0, .60, .115), (-14, 0, 0), 0); i.box(.76, .42, .01, "red", (0, .60, -.115), (14, 0, 0), 0)


@module("cone")
def cone(i): i.box(.36, .03, .36, "orange", (0, .015, 0), bevel=.005, segs=1); i.lathe([(.13, .03), (.035, .70), (0, .70)], "orange", seg=14); i.lathe([(.099, .27), (.076, .43)], "white", seg=14)


@module("gas")   # gas bottles outside a kitchen
def gas(i): [(i.lathe([(.14, 0), (.155, .02), (.155, .62), (.13, .76), (.06, .82), (.05, .86), (0, .86)], m, (x, 0, z), seg=16), i.lathe([(.10, .80), (.10, .96), (.095, .96), (.095, .80)], m, (x, 0, z), seg=14), i.cyl(.02, .06, "brass", (x, .90, z), seg=8, bevel=0)) for x, z, m in ((-.18, 0, "gasgrey"), (.17, .03, "gasblue"))]; i.tube([(-.18, .92, 0), (-.05, 1.05, -.05), (.1, 1.2, -.12), (.1, 1.9, -.14)], .010, "orange", 5)


@module("clutter")   # bucket, broom, stools, basin by a door
def clutter(i):
    i.lathe([(.10, 0), (.14, .26), (.145, .26), (.105, .01)], "stool_blue", (-.35, 0, .05), seg=14); i.rod((-.05, .02, .02), (-.12, 1.25, -.14), .010, "wood_pale", 6, 0); i.box(.26, .10, .06, "bamboo", (-.04, .06, .03), (12, 0, 0), .01)
    for k in range(3): y = k * .06; i.lathe([(.15, .40 + y), (.16, .42 + y), (.16, .44 + y), (0, .44 + y)], "stool_red", (.35, 0, .02), seg=14); [i.rod((.35 + sx * .10, .42 + y, .02 + sz * .10), (.35 + sx * .15, y, .02 + sz * .15), .012, "stool_red", 5, 0) for sx in (-1, 1) for sz in (-1, 1)]


@module("ac_ground")   # a shop's big outdoor unit on the pavement
def ac_ground(i): split_unit(i, 0, .06, -.2); split_unit(i, 0, .66, -.2)


@module("drain")   # a grating in the gutter
def drain(i): i.box(.98, .02, .44, "iron", (0, .004, 0), bevel=0); i.box(.90, .012, .36, "inside", (0, .0095, 0), bevel=0); [i.box(.026, .014, .38, "zinc", (-.42 + k * .06, .013, 0), bevel=0) for k in range(15)]


@module("manhole")
def manhole(i): i.cyl(.34, .014, "iron", (0, .007, 0), seg=28, bevel=.002); [i.arc(q, 0, 360, .006, "steel_dark", (0, .014, 0), (90, 0, 0), 25, 4) for q in (.12, .22, .32)]; [i.box(.05, .006, .05, "steel_dark", (.17 * math.cos(a), .015, .17 * math.sin(a)), (0, a * 57, 0), 0) for a in np.arange(0, 6.2, .62)]; i.lathe([(.44, 0), (.40, .008), (.345, .010)], ((.045, .045, .046), .95, 0, None), seg=28, smooth=60)   # the ring of tar it sits in


@module("cabinet")   # the telecom cabinet on a corner
def cabinet(i): i.box(.80, 1.30, .42, "olive", (0, .71, 0), bevel=.012, segs=1); i.box(.90, .06, .50, "conc", (0, .03, 0), bevel=0); bar(i, (0, .1, .215), (0, 1.32, .215), .012, "black"); [i.box(.24, .01, .01, "black", (s * .2, 1.10 + k * .03, .212), bevel=0) for s in (-1, 1) for k in range(5)]


@module("sign_arm")   # the iron that holds a sign out over the lane, 1 m
def sign_arm(i): [bar(i, (0, y, 0), (0, y, 1.0), .035, "rust") for y in (0, .8)]; i.rod((0, 0, .95), (0, .8, .05), .014, "rust", 5, 0); i.box(.12, 1.0, .02, "rust", (0, .4, .01), bevel=0)


@module("lantern")   # a red lantern
def lantern(i): i.lathe([(.05, -.21), (.10, -.20), (.17, -.12), (.195, 0), (.17, .12), (.10, .20), (.05, .21)], "glow_red", (0, -.45, 0), seg=16, smooth=60); [i.lathe([(.105, -.012), (.105, .012)], "gold", (0, -.45 + s * .205, 0), seg=14) for s in (-1, 1)]; i.rod((0, -.22, 0), (0, 0, 0), .004, "cable", 4, 0); i.lathe([(.012, 0), (.03, -.16), (0, -.16)], "gold", (0, -.66, 0), seg=8)


@module("gable_window")   # in a blank side wall: a small window with its cage and a tin hood
def gable_window(i): i.at(0, 0, .13); sash(i, .9, .9, -.10, "frame", [("frost", None), ("pane2", None)]); i.at(); vbars(i, 1.0, -.04, .94, .20, 9, "tint_metal"); [bar(i, (-.5, y, .20), (.5, y, .20), .02, "tint_metal") for y in (-.04, .45, .94)]; [bar(i, (s * .5, y, 0), (s * .5, y, .20), .02, "tint_metal") for s in (-1, 1) for y in (-.04, .94)]; i.at(0, 1.12, 0); rib_roof(i, 1.2, .42, .0, "zinc", .10); i.at()


@module("bags")   # rubbish put out: the blue bags one has to buy, a crushed box
def bags(i): [i.blob(sx, sy, sz, m, (x, sy * .42, z), (0, a, 0), 2.6, .022, seed, 16, 9, 45) for sx, sy, sz, m, x, z, a, seed in ((.46, .40, .40, "blue", -.25, 0, 10, 1), (.40, .34, .38, "blue", .14, .08, 40, 2), (.36, .30, .34, "pink", -.02, -.28, 0, 3))]; i.box(.42, .30, .32, "card", (.52, .15, -.10), (0, 24, 0), .004, 1); i.box(.30, .012, .40, "card", (.36, .02, .34), (0, -30, 3), 0)


# ================================================================ the market (origin: the middle of the cart's foot; buyers stand at +z)
M.update({"stainless": ((.46, .47, .48), .32, .8, None), "ply": ((.36, .25, .14), .75, 0, None), "fruit_o": ((.72, .24, .02), .5, 0, None), "fruit_y": ((.70, .46, .03), .5, 0, None), "fruit_g": ((.20, .36, .05), .5, 0, None), "fruit_r": ((.52, .03, .04), .45, 0, None), "dragon": ((.62, .04, .20), .5, 0, None), "fried": ((.40, .17, .035), .6, 0, None), "bun": ((.68, .55, .36), .75, 0, None), "bambooware": ((.42, .28, .11), .7, 0, None), "crate_b": ((.03, .13, .36), .5, 0, None), "crate_r": ((.42, .04, .03), .5, 0, None), "plate_m": ((.62, .16, .12), .45, 0, None), "bulb_w": ((.82, .74, .52), .3, 0, None)})


def frame4(i, w, d, y0, y1, mat="stainless", q=.018): [i.rod((sx * w / 2, y0, sz * d / 2), (sx * w / 2, y1, sz * d / 2), q, mat, 6, 0) for sx in (-1, 1) for sz in (-1, 1)]


def hood(i, w, d, y, a="tint_cloth", b="cloth_white", skirt=.22):
    """A stall's canvas roof: striped, its front hem scalloped."""
    n = 11
    for k in range(n):
        x0, x1 = -w / 2 + w * k / n, -w / 2 + w * (k + 1) / n; m = a if k % 2 == 0 else b; i.slab([(-d / 2, y + .22), (d / 2, y), (d / 2, y - .012), (-d / 2, y + .208)], x1 - x0, m, c=((x0 + x1) / 2, 0, 0), bevel=0)
        for z, h in ((d / 2, y), (-d / 2, y + .22)): xm = (x0 + x1) / 2; q = (x1 - x0) / 2; i.slab([(xm - q, 0), (xm + q, 0), (xm + q, -skirt * .7), (xm, -skirt), (xm - q, -skirt * .7)], .006, m, "z", c=(0, h, z), bevel=0)
    [i.rod((x, y + .22, -d / 2), (x, y, d / 2), .012, "zinc", 5, 0) for x in (-w / 2 + .02, 0, w / 2 - .02)]


def bulbs(i, w, y, z, n=4): i.tube([(-w / 2, y + .05, z), (0, y, z), (w / 2, y + .05, z)], .006, "cable", 4); [(i.rod((x, y + .03, z), (x, y - .05, z), .014, "black", 6, 0), i.lathe([(.012, -.05), (.034, -.09), (.030, -.13), (0, -.145)], "bulb_w", (x, y, z), seg=8)) for x in np.linspace(-w / 2 + .25, w / 2 - .25, n)]


def body(i, w=2.2, d=1.2, h=.86, m="stainless"):
    i.box(w, h - .16, d, m, (0, .16 + (h - .16) / 2, 0), bevel=.012, segs=1); i.box(w + .06, .035, d + .08, m, (0, h + .015, 0), bevel=.01, segs=1); [(i.cyl(.11, .04, "tyre", (sx * (w / 2 - .22), .11, sz * (d / 2 - .1)), (0, 0, 90), 12), i.box(.06, .10, .06, "zinc", (sx * (w / 2 - .22), .19, sz * (d / 2 - .1)), bevel=0)) for sx in (-1, 1) for sz in (-1, 1)]; [i.box(w / 3 - .06, h - .32, .008, "zinc", (-w / 2 + w * (k + .5) / 3, .16 + (h - .16) / 2, -d / 2 - .004), bevel=0) for k in range(3)]


def heap(i, x, y, z, w, d, mat, q, n, seed, up=.10): g = np.random.default_rng(seed); [i.blob(q * 2, q * 1.8, q * 2, mat if not isinstance(mat, tuple) or not isinstance(mat[0], str) else mat[k % len(mat)], (x + g.uniform(-w, w) * (1 - .4 * (k / n)), y + q * .8 + up * (k / n), z + g.uniform(-d, d) * (1 - .4 * (k / n))), (g.uniform(0, 90), g.uniform(0, 180), 0), 2.2, nu=8, nv=5) for k in range(n)]


@module("cart_fry")   # fried chicken and sweet-potato balls: glass case, fryer, sauces, bags
def cart_fry(i):
    body(i); frame4(i, 2.16, 1.14, .88, 2.18); hood(i, 2.5, 1.6, 2.16); bulbs(i, 2.1, 2.02, .55)
    [i.rod(a_, b_, .010, "steel", 4, 0) for a_, b_ in (((-1.05, .89, .52), (-1.05, 1.29, .52)), ((.25, .89, .52), (.25, 1.29, .52)), ((-1.05, 1.29, .52), (.25, 1.29, .52)), ((-1.05, 1.29, .06), (.25, 1.29, .06)), ((-1.05, 1.29, .06), (-1.05, 1.29, .52)), ((.25, 1.29, .06), (.25, 1.29, .52)), ((-1.05, .89, .06), (-1.05, 1.29, .06)), ((.25, .89, .06), (.25, 1.29, .06)))]; i.box(1.3, .012, .46, "clear", (-.40, 1.295, .29), bevel=0); i.box(1.24, .02, .42, "zinc", (-.40, .91, .29), bevel=0)
    for k, m in enumerate(("fried", "fruit_y", "fried", "bun")): i.box(.28, .05, .36, "steel", (-.86 + k * .31, .94, .29), bevel=0); heap(i, -.86 + k * .31, .95, .29, .10, .13, m, .034, 16, k + 3, .05)
    i.box(.62, .22, .60, "steel", (.70, .99, .10), bevel=.01, segs=1); i.box(.54, .01, .50, "caramel", (.70, 1.085, .10), bevel=0); i.arc(.16, 0, 180, .008, "zinc", (.70, 1.10, .20), (0, 0, 0), 9, 4); heap(i, .70, 1.07, .20, .10, .10, "fried", .03, 9, 11, .03); [i.lathe([(.032, 0), (.035, .13), (.012, .17), (.010, .20), (0, .20)], m, (-.95 + k * .10, .885, -.35), seg=8) for k, m in enumerate(("fruit_r", "fruit_y", "caramel", "fruit_r"))]; i.blob(.24, .30, .10, "cloth_white", (1.02, 1.55, .5), p=2.4, rough=.02, nu=8, nv=6); gas_one(i, .75, -.75)


def gas_one(i, x, z): i.lathe([(.14, 0), (.155, .02), (.155, .55), (.13, .68), (.06, .74), (.05, .78), (0, .78)], "gasgrey", (x, 0, z), seg=14); i.tube([(x, .80, z), (x + .05, .95, z + .1), (x - .05, .8, z + .3)], .010, "orange", 5)


@module("cart_grill")   # squid and sausages over charcoal, a hood with its fan
def cart_grill(i):
    body(i, m="steel_dark"); frame4(i, 2.16, 1.14, .88, 2.22, "zinc"); hood(i, 2.5, 1.6, 2.20); bulbs(i, 2.1, 2.06, .55, 3); i.box(1.7, .10, .46, "black", (0, .93, .20), bevel=.006, segs=1); [i.box(1.6, .006, .008, "zinc", (0, .985, .02 + k * .045), bevel=0) for k in range(9)]; i.box(1.55, .01, .40, "glow_red", (0, .955, .20), bevel=0)
    for k in range(13): x = -.74 + k * .123; i.rod((x, 1.0, -.06), (x, 1.0, .52), .0035, "wood_pale", 4, 0); [i.blob(.045, .032, .10, ("fried", "meat", "fruit_r")[k % 3], (x, 1.005, .04 + j * .12), p=2.6, nu=8, nv=5) for j in range(3)]
    i.slab([(-.55, 1.62), (.40, 1.62), (.20, 1.92), (-.35, 1.92)], 1.8, "zinc", bevel=.01, segs=1); i.cyl(.15, .5, "zinc", (.55, 2.25, -.1), seg=12); i.lathe([(.045, 0), (.05, .14), (0, .14)], "crate_r", (-.95, .885, -.38), seg=10); i.box(.30, .16, .22, "foam", (.90, .965, -.40), bevel=.01, segs=1); gas_one(i, -.7, -.78)


@module("cart_steam")   # buns and dumplings: towers of bamboo steamers
def cart_steam(i):
    body(i); frame4(i, 2.16, 1.14, .88, 2.18); hood(i, 2.5, 1.6, 2.16); bulbs(i, 2.1, 2.02, .55)
    for x, z, n, q in ((-.70, .12, 6, .27), (-.10, .20, 4, .27), (.46, .08, 5, .24)):
        i.lathe([(q * 1.06, .885), (q * 1.06, .97), (q * .96, .98), (0, .98)], "steel", (x, 0, z), seg=18)
        for k in range(n): y = .98 + k * .105; i.lathe([(q, y), (q * 1.02, y + .012), (q * 1.02, y + .085), (q, y + .10), (0, y + .10)], "bambooware", (x, 0, z), seg=18); i.lathe([(q * 1.03, y + .045), (q * 1.035, y + .055), (q * 1.03, y + .065)], "wood", (x, 0, z), seg=18)
        y = .98 + n * .105; i.lathe([(q * 1.0, y), (q * .9, y + .05), (.04, y + .075), (.03, y + .10), (0, y + .10)], "bambooware", (x, 0, z), seg=18)
    i.lathe([(.23, .885), (.24, .95), (.225, .955), (0, .955)], "bambooware", (.93, 0, .30), seg=16); [i.blob(.115, .085, .115, "bun", (.93 + dx * .10, .985, .30 + dz * .10), p=2.2, nu=9, nv=6) for dx, dz in ((0, 0), (1, .2), (-1, .1), (.2, 1), (.1, -1))]; gas_one(i, 0, -.78)


@module("cart_fruit")   # sloping boxes of fruit under a parasol
def cart_fruit(i):
    i.box(2.2, .56, 1.0, "ply", (0, .28, -.08), bevel=.006, segs=1); i.slab([(-.62, .90), (.62, .56), (.62, .53), (-.62, .53)], 2.3, "ply", bevel=0)
    for r in range(2):
        for k, m in enumerate((("fruit_o", "fruit_g", "dragon", "fruit_y"), ("fruit_y", "fruit_r", "fruit_g", "fruit_o"))[r]):
            x = -.84 + k * .56; z = .30 - r * .56; y = .655 + r * .155; i.box(.52, .09, .50, "crate_b" if (k + r) % 2 else "crate_r", (x, y, z), (15.3, 0, 0), .004, 1); q = (.044, .052, .062, .050)[k]; g = np.random.default_rng(k + r * 7)
            for u in range(4):
                for v in range(4): i.blob(q * 2, q * 1.9, q * (2.4 if m == "dragon" else 2), m, (x - .18 + u * .12 + g.normal(0, .008), y + .075 - (v - 1.5) * .031 + g.normal(0, .006), z - .17 + v * .115), (g.uniform(0, 60), g.uniform(0, 180), 0), 2.1, nu=8, nv=5)
            i.sticker("price%d" % (k + r * 4), .20, .13, 90, lambda p, t=("芒果 50", "芭樂 30", "火龍果 60", "鳳梨 45", "木瓜 40", "蓮霧 70", "釋迦 90", "柳丁 25")[k + r * 4]: (p.fill((.98, .92, .30)), p.text(t.split()[0], 45, 19, 24, RED, font="SignHand"), p.text(t.split()[1], 45, 44, 22, K, font="SignHand")), (x + .1, y + .19, z + .02), (-12, 0, 0), .8, both=True); i.rod((x + .1, y + .02, z + .01), (x + .1, y + .14, z + .015), .004, "bamboo", 4, 0)
    parasol(i, 0, -.42, 2.45, 1.45)


def parasol(i, x, z, y, q, a="tint_cloth", b="cloth_white"):
    i.rod((x, 0, z), (x, y + .05, z), .022, "zinc", 7, 0); n = 8
    for k in range(n):
        for u in range(2): a0, a1 = [2 * math.pi * (k + (u + d) / 2) / n for d in (0, 1)]; P = [(x, y, z), (x + math.cos(a0) * q, y - .42, z + math.sin(a0) * q), (x + math.cos(a1) * q, y - .42, z + math.sin(a1) * q)]; tri(i, P, a if k % 2 else b); D = [(p[0], p[1] - .16, p[2]) for p in P[1:]]; tri(i, [P[1], P[2], D[1]], a if k % 2 else b); tri(i, [P[1], D[1], D[0]], a if k % 2 else b)
        i.rod((x, y - .5, z), (x + math.cos(2 * math.pi * k / n) * q * .62, y - .27, z + math.sin(2 * math.pi * k / n) * q * .62), .006, "zinc", 4, 0)


def tri(i, P, mat):
    P = [np.array(p, float) for p in P]; n = np.cross(P[1] - P[0], P[2] - P[0]); n /= max(np.linalg.norm(n), 1e-9); n = n if n[1] > -.2 else -n; col, ro, me, _ = M[mat]; rm = np.array(i.T.to_3x3()); of = np.array(i.T.translation); i.parts.append(([rm @ p + of for p in P], [rm @ n] * 3, [col] * 3, [(ro, me)] * 3, [(.004, .004)] * 3))


@module("cart_drink")   # hand-shaken tea: urns, a sealing machine, cups
def cart_drink(i):
    body(i); frame4(i, 2.16, 1.14, .88, 2.18); hood(i, 2.5, 1.6, 2.16); bulbs(i, 2.1, 2.02, .55)
    for k in range(4): x = -.90 + k * .33; i.lathe([(.125, .885), (.135, .91), (.135, 1.32), (.12, 1.35), (.03, 1.37), (.03, 1.41), (0, 1.41)], "steel", (x, 0, -.18), seg=16); i.box(.03, .05, .06, "black", (x, .98, -.02), bevel=0); i.sticker("urn%d" % k, .15, .11, 70, lambda p, t=("紅茶", "綠茶", "烏龍", "冬瓜")[k]: (p.fill(W), p.text(t, 35, 26, 26, (.1, .3, .15), font="SignKai")), (x, 1.18, -.0435), (0, 0, 0), .5)
    i.box(.34, .52, .38, "red", (.55, 1.15, -.10), bevel=.02, segs=1); i.box(.20, .12, .02, "black", (.55, 1.28, .10), bevel=0); [[i.lathe([(.036, 0), (.046, .13), (.047, .133)], "clear", (.90 + dx * .10, .885 + n * .028, -.25 + dz * .10), seg=10) for n in range(7)] for dx in (0, 1) for dz in (0, 1, 2)]; [(i.lathe([(.036, 0), (.045, .14), (0, .14)], m, (-.7 + k * .13, .885, .40), seg=10), i.lathe([(.046, .139), (.046, .143), (0, .143)], "cloth_white", (-.7 + k * .13, .885, .40), seg=10), i.rod((-.7 + k * .13, 1.0, .40), (-.69 + k * .13, 1.10, .41), .005, "pink", 5, 0)) for k, m in enumerate(("bun", "tea", "fruit_o", "bun"))]


@module("cart_darts")   # balloons to shoot, prizes on a shelf
def cart_darts(i):
    i.box(2.2, .80, .50, "ply", (0, .40, .45), bevel=.006, segs=1); i.box(2.24, .03, .56, "red", (0, .815, .45), bevel=0); i.box(2.3, 1.9, .04, "tarp", (0, 1.30, -.62), bevel=0); [i.rod((s * 1.14, 0, -.62), (s * 1.14, 2.4, -.62), .02, "zinc", 6, 0) for s in (-1, 1)]; g = np.random.default_rng(2)
    for r in range(5):
        for k in range(9): i.blob(.17, .20, .17, ("fruit_r", "fruit_y", "blue", "pink", "green")[g.integers(0, 5)], (-.96 + k * .24, .78 + r * .29, -.51), p=2.1, nu=9, nv=6)
    hood(i, 2.6, 1.7, 2.40); [i.blob(.20, .24, .16, m, (-.8 + k * .32, .95, .45), p=2.2, rough=.01, seed=k, nu=9, nv=6) for k, m in enumerate(("bun", "pink", "cloth_grey", "fruit_y"))]; i.box(.62, .05, .06, "black", (.62, .87, .42), (0, 14, 0), .008, 1); i.box(.16, .13, .05, "wood_dark", (.36, .84, .48), (0, 14, 0), .008, 1)


@module("cart_clothes")   # rails of shirts, a table of folded ones
def cart_clothes(i):
    i.box(2.0, .04, .80, "ply", (0, .74, .15), bevel=0); [i.rod((sx * .92, 0, .15 + sz * .34), (sx * .92, .74, .15 + sz * .34), .016, "zinc", 5, 0) for sx in (-1, 1) for sz in (-1, 1)]; g = np.random.default_rng(6); cl = ("cloth_navy", "cloth_red", "cloth_white", "cloth_grey", "cloth_olive", "pink", "teal", "cream")
    for k in range(7):
        for n in range(g.integers(3, 6)): i.box(.24, .030, .30, cl[g.integers(0, 8)], (-.84 + k * .28, .778 + n * .032, .20 + g.normal(0, .01)), (0, g.normal(0, 4), 0), .006, 1)
    for z, y in ((-.42, 1.72), (-.42, 2.20)):
        i.at().rod((-1.1, y, z), (1.1, y, z), .014, "zinc", 6, 0)
        for k in range(17): x = -1.02 + k * .1275; h = g.uniform(.42, .56); m = cl[g.integers(0, 8)]; i.at(x, y - .06, z, 0, 74 + g.normal(0, 8), 0).slab([(-.09, 0), (-.23, -.09), (-.28, -.24), (-.20, -.27), (-.17, -.18), (-.17, -h), (.17, -h), (.17, -.18), (.20, -.27), (.28, -.24), (.23, -.09), (.09, 0), (0, -.04)], .022, m, "z", bevel=0); i.arc(.022, -60, 200, .003, "zinc", (0, .035, 0), n=6, seg=4)
    i.at(); [i.rod((s * 1.1, 0, -.42), (s * 1.1, 2.22, -.42), .018, "zinc", 6, 0) for s in (-1, 1)]; hood(i, 2.5, 1.5, 2.45)


@module("table_set")   # a folding table, four red stools, chopsticks, sauce, a bowl left behind
def table_set(i):
    i.box(1.10, .028, .70, "stainless", (0, .735, 0), bevel=.008, segs=1); [i.rod((sx * .46, .72, sz * .28), (-sx * .40, 0, sz * .28), .014, "zinc", 5, 0) for sx in (-1, 1) for sz in (-1, 1)]; i.lathe([(.045, .75), (.045, .87), (.040, .87), (.040, .76), (0, .76)], "steel", (-.10, 0, .18), seg=12); [i.rod((-.10 + .02 * math.cos(k), .77, .18 + .02 * math.sin(k)), (-.10 + .035 * math.cos(k), .99, .18 + .035 * math.sin(k)), .0035, "wood_pale", 4, 0) for k in range(9)]; [i.lathe([(.028, 0), (.03, .10), (.010, .14), (.008, .165), (0, .165)], m, (.06 + k * .08, .75, .22), seg=9) for k, m in enumerate(("caramel", "fruit_r"))]; i.lathe([(.05, .75), (.09, .80), (.095, .815), (.085, .81), (0, .79)], "white", (.26, 0, -.08), seg=16); i.rod((.18, .825, -.16), (.38, .83, .02), .004, "wood_pale", 4, 0)
    for x, z in ((-.38, .62), (.34, .66), (-.30, -.62), (.42, -.58)): i.lathe([(.145, .455), (.150, .465), (.150, .48), (.13, .49), (0, .49)], "stool_red", (x, 0, z), seg=16); [i.rod((x + .10 * math.cos(a), .46, z + .10 * math.sin(a)), (x + .165 * math.cos(a), 0, z + .165 * math.sin(a)), .010, "yellow_metal" if k % 2 else "zinc", 5, 0) for k, a in enumerate(np.arange(.785, 6.2, 1.571))]; i.arc(.142, 0, 360, .006, "zinc", (x, .16, z), (90, 0, 0), 13, 4)


@module("crates")   # plastic baskets and foam boxes stacked behind a stall
def crates(i):
    for k, (x, y, z, m, a) in enumerate(((-.30, 0, 0, "crate_b", 4), (-.29, .30, .01, "crate_r", -3), (-.31, .60, 0, "crate_b", 2), (.32, 0, .02, "crate_r", -6))): i.at(x, y + .15, z, 0, a, 0).box(.54, .28, .38, m, bevel=.008, segs=1); [i.box(.02, .20, .392, "black", (-.21 + j * .07, .01, 0), bevel=0) for j in range(7)]; i.box(.50, .02, .34, "black", (0, .135, 0), bevel=0)
    i.at(.33, .30, .02, 0, 5, 0).box(.56, .30, .40, "foam", (0, .15, 0), bevel=.012, segs=1); i.box(.58, .05, .42, "foam", (0, .31, 0), bevel=.012, segs=1); i.box(.57, .012, .421, "tape_blue", (0, .20, 0), bevel=0); i.at()


@module("counter_kitchen")   # an eating place's front: steel counter, soup pots, bowls in stacks, 2.6 m
def counter_kitchen(i):
    i.box(2.6, .84, .74, "stainless", (0, .42, 0), bevel=.008, segs=1); i.box(2.66, .03, .80, "stainless", (0, .855, 0), bevel=.006, segs=1); [i.box(.80, .55, .006, "zinc", (-.87 + k * .87, .42, .373), bevel=0) for k in range(3)]
    for x, q, h in ((-.92, .24, .38), (-.36, .20, .30)): i.lathe([(q, .87), (q * 1.02, .88), (q * 1.02, .87 + h), (q * 1.06, .88 + h), (q * .96, .88 + h), (q * .96, .87 + h * .85), (0, .87 + h * .85)], "steel", (x, 0, -.08), seg=20); i.lathe([(q * .95, .872 + h * .85), (0, .872 + h * .85)], "broth", (x, 0, -.08), seg=18); i.rod((x + .05, 1.0, -.05), (x + .16, 1.55, .05), .008, "steel", 5, 0)
    for k in range(5): [i.lathe([(.045, 0), (.085, .045), (.088, .052)], "white", (.12 + k * .20, .87 + n * .018, -.20), seg=12) for n in range(9)]
    i.lathe([(.16, .87), (.16, .92), (0, .92)], "wood_pale", (.40, 0, .12), seg=18); i.box(.26, .10, .004, "blade", (.46, .985, .12), (0, 24, 0), 0); [i.lathe([(.034, 0), (.036, .16), (.012, .20), (0, .22)], m, (.82 + j * .09, .87, .14), seg=9) for j, m in enumerate(("caramel", "fruit_r", "fruit_y", "caramel"))]; i.blob(.30, .10, .20, "leafy", (.98, .91, -.02), rough=.02, nu=10, nv=6)


@module("tarp")   # a sheet hung over the street, 6 x 9 m, sagging, tied at its corners and edges
def tarp(i):
    nx, nz = 8, 10; g = np.random.default_rng(3); sag = lambda u, v: -.62 * math.sin(math.pi * v) * (1 - .25 * math.cos(2 * math.pi * u)) - .10 * abs(math.sin(math.pi * u * 4)) + .04 * math.sin(v * 21 + u * 5); P = [[np.array((-3 + 6 * a / nx + .05 * math.sin(b * 1.7), sag(a / nx, b / nz), -4.5 + 9 * b / nz)) for b in range(nz + 1)] for a in range(nx + 1)]
    for a in range(nx):
        for b in range(nz): tri(i, [P[a][b], P[a + 1][b], P[a + 1][b + 1]], "tint_cloth"); tri(i, [P[a][b], P[a + 1][b + 1], P[a][b + 1]], "tint_cloth")
    [i.rod(tuple(P[a][b]), (P[a][b][0] + (a - nx / 2) * .03, P[a][b][1] + .42, P[a][b][2] + (.5 if b else -.5)), .006, "cloth_white", 4, 0) for a in range(0, nx + 1, 2) for b in (0, nz)]


@module("bags_hang")   # plastic bags and gloves on a hook by the till
def bags_hang(i): [i.blob(.16, .30, .05, m, (x, -.17, .05), p=2.4, rough=.012, seed=k, nu=8, nv=6) for k, (x, m) in enumerate(((-.12, "cloth_white"), (.05, "pink"), (.20, "cloth_white")))]; i.rod((-.24, .0, .05), (.30, .0, .05), .008, "zinc", 5, 0)


# ================================================================ temples (廟)
M.update({"tile_o": ((.46, .155, .030), .35, 0, None), "tile_g": ((.030, .19, .095), .3, 0, None), "tile_b": ((.02, .10, .30), .3, 0, None), "vermil": ((.40, .030, .018), .45, 0, None), "stone_g": ((.20, .215, .20), .8, 0, None), "stone_w": ((.42, .41, .385), .8, 0, None), "goldleaf": ((.62, .37, .07), .35, .6, None), "jadeg": ((.05, .34, .22), .35, 0, None), "porc_w": ((.68, .68, .64), .3, 0, None), "porc_y": ((.72, .50, .06), .3, 0, None), "porc_p": ((.52, .10, .22), .3, 0, None)})
GEMS = ("jadeg", "porc_y", "tile_b", "porc_w", "porc_p", "vermil")


def dragon(i, P, q, mat="jadeg", seed=1):
    """A dragon along a line of points: a scaled, tapering body, a crest, claws, a head with horns and whiskers at the last point."""
    P = [np.array(p, float) for p in P]; g = np.random.default_rng(seed); n = len(P)
    for k in range(n - 1): f = math.sin(math.pi * min(.96, (k + 1.2) / n)) ** .6; f2 = math.sin(math.pi * min(.96, (k + 2.2) / n)) ** .6; i.rod(tuple(P[k]), tuple(P[k + 1]), q * max(f, .25), mat, 7, 0, q * max(f2, .25)); d = P[k + 1] - P[k]; i.box(q * .30, q * 1.1, np.linalg.norm(d) * .7, ("vermil", "porc_y")[k % 2], tuple((P[k] + P[k + 1]) / 2 + (0, q * 1.05, 0)), (0, math.degrees(math.atan2(d[0], d[2])), 0), 0)
    h = P[-1]; d = (P[-1] - P[-2]) / np.linalg.norm(P[-1] - P[-2]); y = math.degrees(math.atan2(d[0], d[2])); T = i.T.copy(); i.T = T @ __import__("mathutils").Matrix.Translation(tuple(h)) @ item_lib.rot(0, y, 0); i.blob(q * 1.7, q * 1.5, q * 2.6, mat, (0, q * .2, q * .8), p=2.4, nu=9, nv=6); i.box(q * 1.1, q * .35, q * 1.5, "vermil", (0, -q * .45, q * 1.5), (14, 0, 0), 0); [i.blob(q * .45, q * .45, q * .45, "porc_w", (s * q * .5, q * .8, q * 1.1), nu=6, nv=4) for s in (-1, 1)]; [i.rod((s * q * .35, q * .8, q * .4), (s * q * .9, q * 2.0, -q * .7), q * .14, "goldleaf", 5, 0, q * .04) for s in (-1, 1)]; [i.tube([(s * q * .5, 0, q * 2.0), (s * q * 1.3, q * .5, q * 2.7), (s * q * 1.6, q * 1.5, q * 2.5)], q * .07, "goldleaf", 4) for s in (-1, 1)]; i.T = T


@module("temple_roof")   # 10 m wide, 6 m deep; y 0 the eaves; swallow-tailed ridge, dragons after a pearl, three gods
def temple_roof(i):
    W2, D2 = 5.0, 3.0; lift = lambda x: .62 * (abs(x) / W2) ** 3.2; slope = lambda t: 1.75 * (t ** 1.55); g = np.random.default_rng(3)      # t: 0 the eave .. 1 the ridge
    for s in (-1, 1):
        T = np.linspace(0, 1, 6); X = np.linspace(-W2, W2, 13)
        for a, b in zip(X, X[1:]):
            for t0, t1 in zip(T, T[1:]): q = lambda x, t: (x, slope(t) + lift(x) * (1 - .35 * t), s * D2 * (1 - t)); tri(i, [q(a, t0), q(b, t0), q(b, t1)], "tile_o"); tri(i, [q(a, t0), q(b, t1), q(a, t1)], "tile_o")
        for x in np.arange(-W2 + .1, W2, .49 if FAR(i) else .245): pts = [(x, slope(t) + lift(x) * (1 - .35 * t) + .035, s * D2 * (1 - t)) for t in (0, .25, .5, .75, .97)]; i.tube(pts, .062, "tile_o", 5); i.cyl(.072, .03, "tile_g", (x, lift(x) + .035, s * (D2 + .012)), (90, 0, 0), 9, 0)
        i.tube([(x, lift(x) - .05, s * (D2 - .03)) for x in np.linspace(-W2, W2, 13)], .075, "tile_g", 6); i.tube([(x, lift(x) - .22, s * (D2 - .25)) for x in np.linspace(-W2, W2, 13)], .09, "vermil", 4)
        [i.box(.07, .07, .55, "vermil", (x, lift(x) - .17, s * (D2 - .45)), bevel=0) for x in np.arange(-W2 + .2, W2, .84 if FAR(i) else .42)]
    # Its ceiling: boards under the tiles, facing down (the ribs came through the one sheet that was seen from both sides), on rafters (WP-238)
    def under(P, mat): P = [np.array(p, float) for p in P]; n = np.cross(P[1] - P[0], P[2] - P[0]); n /= max(np.linalg.norm(n), 1e-9); n = -n if n[1] > 0 else n; col, ro, me, _ = M[mat]; rm = np.array(i.T.to_3x3()); of = np.array(i.T.translation); i.parts.append(([rm @ p + of for p in P], [rm @ n] * 3, [col] * 3, [(ro, me)] * 3, [(.004, .004)] * 3)); i.made[len(i.parts) - 1] = mat
    for s in (-1, 1):
        low = lambda x, t, d=.13: (x, slope(t) + lift(x) * (1 - .35 * t) - d, s * D2 * (1 - t)); T = np.linspace(0, 1, 6); X = np.linspace(-W2 + .08, W2 - .08, 9 if FAR(i) else 13)
        for a, b in zip(X, X[1:]):
            for t0, t1 in zip(T, T[1:]): under([low(a, t0), low(b, t0), low(b, t1)], "wood"); under([low(a, t0), low(b, t1), low(a, t1)], "wood")
        for x in () if FAR(i) else np.linspace(-W2 + .5, W2 - .5, 11):
            for t0, t1 in zip(T, T[1:]):
                p, q, r, u = low(x - .035, t0, .20), low(x + .035, t0, .20), low(x + .035, t1, .20), low(x - .035, t1, .20); under([p, q, r], "vermil"); under([p, r, u], "vermil")
                for dx in (-.035, .035): p, q, r, u = low(x + dx, t0, .12), low(x + dx, t0, .20), low(x + dx, t1, .20), low(x + dx, t1, .12); under([p, q, r], "vermil"); under([p, r, u], "vermil")
    # Falling ridges with their curled ends
    for sx in (-1, 1):
        for s in (-1, 1):
            for x in (W2 - .06, W2 * .60): x *= sx; pts = [(x, slope(t) + lift(x) * (1 - .35 * t) + .16, s * D2 * (1 - t)) for t in (1, .75, .5, .28)]; i.tube(pts, .11, "tile_g", 6); e = pts[-1]; i.tube([e, (x, e[1] - .08, e[2] + s * .30), (x, e[1] + .06, e[2] + s * .55), (x, e[1] + .34, e[2] + s * .62)], .075, "tile_g", 5); i.blob(.24, .34, .20, GEMS[int(abs(x) * 7) % 6], (x, e[1] + .30, e[2] - s * .05), nu=8, nv=5); i.blob(.12, .14, .12, "porc_w", (x, e[1] + .53, e[2] - s * .05), nu=7, nv=4)
        # Gable: painted plaster
        z = np.linspace(-1, 1, 9); x = sx * (W2 - .35); [tri(i, [(x, -.1, 0), (x, slope(1 - abs(a)) + .1, a * D2 * .92), (x, slope(1 - abs(b)) + .1, b * D2 * .92)], "porc_w") for a, b in zip(z, z[1:])]; i.round("gable", .42, 160, lambda p: (p.disc(80, 80, 79, (.16, .34, .55)), p.disc(80, 80, 66, (.93, .88, .74)), [p.disc(80 + math.cos(a) * 34, 80 + math.sin(a) * 34, 20, (.76, .16, .14)) for a in np.arange(0, 6.2, 1.257)], p.disc(80, 80, 17, (.94, .74, .2))), (sx * (W2 - .335), .95, 0), (0, 90 * sx, 0), .7)
    # The ridge: a band of cut porcelain between rolls, its ends drawn up and split like a swallow's tail
    top = lambda x: slope(1) + .20 + .95 * (abs(x) / (W2 + .5)) ** 3.4; X = np.linspace(-W2 - .5, W2 + .5, 23)
    for h, q, m in ((.0, .10, "tile_g"), (.52, .075, "vermil")): i.tube([(x, top(x) + h, 0) for x in X], q, m, 7)
    for a, b in zip(X, X[1:]): i.slab([(a, top(a) + .06), (b, top(b) + .06), (b, top(b) + .48), (a, top(a) + .48)], .14, "porc_w", "z", bevel=0)
    for s in (-1, 1):
        for k, x in enumerate(np.arange(-W2 + .2, W2 - .1, .90 if FAR(i) else .30)): y = top(x) + .26; i.blob(.20, .24, .07, GEMS[(k * 5 + (s > 0) * 2) % 6], (x, y, s * .085), nu=7, nv=4); i.blob(.09, .09, .05, "porc_y", (x, y, s * .115), nu=6, nv=4); (i.blob(.12, .10, .05, "jadeg", (x + .15, y - .11, s * .085), nu=6, nv=4), i.blob(.12, .10, .05, "jadeg", (x + .15, y + .11, s * .085), nu=6, nv=4))
    for sx in (-1, 1): [i.tube([(sx * (W2 + .45), top(W2 + .45) + .28, 0), (sx * (W2 + .85), top(W2 + .5) + .42 + dy, 0), (sx * (W2 + 1.2), top(W2 + .5) + .80 + dy * 1.8, 0)], .06, "vermil", 5) for dy in (0, .22)]; dragon(i, [(sx * (3.6 - .42 * k), top(3.6 - .42 * k) + .74 + .17 * math.sin(k * 1.5), .10 * math.sin(k * 1.1)) for k in range(7)], .12, seed=4)
    y = top(0) + .58; i.lathe([(.12, 0), (.20, .05), (.10, .16), (.16, .24), (.16, .30), (0, .30)], "goldleaf", (0, y, 0), seg=12); i.blob(.34, .34, .34, "vermil", (0, y + .46, 0), nu=12, nv=8); [i.tube([(math.cos(a) * .17, y + .46 + math.sin(a) * .17, 0), (math.cos(a) * .32, y + .46 + math.sin(a) * .32, 0), (math.cos(a + .3) * .42, y + .46 + math.sin(a + .3) * .42, 0)], .03, "goldleaf", 4) for a in np.arange(.2, 6.3, .785)]


@module("temple_pillar")   # stone, a dragon wound about it, 3.6 m
def temple_pillar(i): i.lathe([(.34, 0), (.36, .10), (.28, .18), (.34, .30), (.24, .40)], "stone_w", seg=14); i.cyl(.20, 3.0, "stone_g", (0, 1.9, 0), seg=14, bevel=0); i.lathe([(.22, 3.36), (.30, 3.46), (.30, 3.60), (0, 3.60)], "stone_w", seg=14); dragon(i, [(math.cos(k * .82) * .25, .62 + k * .155, math.sin(k * .82) * .25) for k in range(16)], .085, "stone_w", 7); [i.blob(.16, .10, .14, "stone_g", (math.cos(a) * .24, .7 + k * .28, math.sin(a) * .24), rough=.01, seed=k, nu=7, nv=4) for k, a in enumerate(np.arange(0, 9, 1.0))]


@module("temple_doors")   # the middle door of a temple: two leaves, guardians in gold on red, 2.4 x 2.8, stone jambs
def temple_doors(i):
    def leaf(p, s=1):
        """A guardian painted on lacquer: armour of scales, flags at his back, a long beard, a halberd held upright."""
        w, h = p.w, p.h; X = lambda x: w / 2 + s * x; gold, skin, dark = (.84, .64, .24), (.84, .58, .42) if s > 0 else (.70, .36, .28), (.10, .06, .06)
        p.fill((.46, .055, .045)); p.rect(7, 7, w - 14, h - 14, gold, 5); p.rect(11, 11, w - 22, h - 22, (.50, .06, .05), 4); [p.disc(w / 2 + math.sin(k * 2.4) * 74, h * .06 + k * h * .058, 7, (.60, .12, .08)) for k in range(16)]
        for x, t in ((-52, -26), (-34, -10), (34, 10), (52, 26)): p.line([(X(x * .35), h * .34), (X(x * 1.2), h * .13)], gold, 3); p.poly([(X(x * 1.2), h * .12), (X(x * 1.2 + t), h * .15), (X(x * .95), h * .24)], ((.12, .36, .30), (.16, .28, .52))[abs(x) > 40])      # flags
        p.disc(X(0), h * .215, 40, (.90, .74, .34)); p.disc(X(0), h * .215, 36, (.60, .14, .10))
        p.poly([(X(-30), h * .88), (X(-62), h * .60), (X(-66), h * .42), (X(-36), h * .315), (X(36), h * .315), (X(64), h * .43), (X(58), h * .62), (X(30), h * .88)], (.10, .24, .36)); p.poly([(X(-42), h * .84), (X(-46), h * .60), (X(46), h * .60), (X(42), h * .84)], (.66, .16, .12)); p.poly([(X(-22), h * .90), (X(-24), h * .60), (X(24), h * .60), (X(22), h * .90)], (.12, .38, .32))
        for r in range(9):
            for k in range(-4, 5): p.disc(X(k * 8 + (r % 2) * 4), h * (.335 + r * .0235), 5, gold if (r + k) % 3 else (.72, .50, .16)); p.disc(X(k * 8 + (r % 2) * 4), h * (.332 + r * .0235), 2.6, (.94, .80, .44))
        p.rect(X(0) - 40, h * .555, 80, 11, dark); p.disc(X(0), h * .565, 13, gold); p.disc(X(0), h * .565, 7, (.72, .16, .12)); [p.line([(X(k * 9), h * .61), (X(k * 10), h * .86)], gold, 2) for k in range(-4, 5)]
        [p.disc(X(sx * 50), h * .355, 17, gold) or p.disc(X(sx * 50), h * .355, 9, (.14, .40, .34)) for sx in (-1, 1)]; p.poly([(X(-60), h * .40), (X(-74), h * .52), (X(-58), h * .56), (X(-44), h * .46)], (.66, .16, .12)); p.poly([(X(58), h * .40), (X(72), h * .47), (X(64), h * .53), (X(44), h * .47)], (.66, .16, .12)); [p.disc(X(x), y, 9, skin) for x, y in ((-60, h * .555), (64, h * .475))]
        p.disc(X(0), h * .235, 24, skin, 28); p.poly([(X(-22), h * .245), (X(22), h * .245), (X(12), h * .345), (X(0), h * .40), (X(-12), h * .345)], dark); p.poly([(X(-7), h * .262), (X(7), h * .262), (X(0), h * .272)], (.62, .16, .12)); [(p.poly([(X(sx * 4), h * .218), (X(sx * 18), h * .205), (X(sx * 17), h * .214)], dark), p.disc(X(sx * 10), h * .227, 4.2, W, 2.8), p.disc(X(sx * 10), h * .227, 2, dark)) for sx in (-1, 1)]; p.poly([(X(-3), h * .225), (X(3), h * .225), (X(4), h * .246), (X(-4), h * .246)], tuple(v * .8 for v in skin))
        p.poly([(X(-27), h * .198), (X(-30), h * .165), (X(-14), h * .150), (X(0), h * .105), (X(14), h * .150), (X(30), h * .165), (X(27), h * .198)], gold); p.disc(X(0), h * .172, 8, (.74, .16, .12)); [p.disc(X(sx * 18), h * .175, 5, (.14, .42, .36)) for sx in (-1, 1)]; p.disc(X(0), h * .098, 6, (.74, .16, .12)); [p.poly([(X(sx * 14), h * .89), (X(sx * 34), h * .89), (X(sx * 38), h * .935), (X(sx * 12), h * .935)], dark) for sx in (-1, 1)]
        p.line([(X(66), h * .10), (X(66), h * .93)], (.80, .66, .30), 5); p.poly([(X(66), h * .035), (X(74), h * .085), (X(66), h * .115), (X(58), h * .085)], (.80, .82, .84)); p.poly([(X(68), h * .10), (X(84), h * .075), (X(86), h * .135), (X(70), h * .125)], (.78, .80, .82)); p.disc(X(66), h * .128, 6, (.72, .12, .10))
    i.box(1.16, 2.72, .06, "vermil", (-.60, 1.36, 0), bevel=0); i.box(1.16, 2.72, .06, "vermil", (.60, 1.36, 0), bevel=0); i.sticker("god_l", 1.12, 2.66, 220, lambda p: leaf(p, 1), (-.60, 1.36, .032), (0, 0, 0), .5); i.sticker("god_r", 1.12, 2.66, 220, lambda p: leaf(p, -1), (.60, 1.36, .032), (0, 0, 0), .5); [(i.lathe([(.05, 0), (.07, .02), (0, .03)], "goldleaf", (s * .10, 1.25, .035), (90, 0, 0), 10), i.arc(.07, 0, 350, .010, "goldleaf", (s * .10, 1.18, .065), n=10, seg=4)) for s in (-1, 1)]
    [i.box(.22, 2.9, .26, "stone_g", (s * 1.32, 1.45, .02), bevel=.02, segs=1) for s in (-1, 1)]; i.box(2.9, .24, .30, "stone_g", (0, 2.92, .02), bevel=.02, segs=1); i.box(2.5, .20, .30, "stone_w", (0, .08, .06), bevel=.02, segs=1); [i.lathe([(.16, 0), (.20, .05), (.20, .16), (.12, .22), (.24, .42), (.26, .56), (.24, .70), (0, .72)], "stone_w", (s * 1.36, 0, .36), seg=12) for s in (-1, 1)]


@module("temple_wall")   # carved green stone panels between the pillars, 2.4 x 3.0, a round latticed window
def temple_wall(i): i.box(2.4, 3.0, .16, "stone_g", (0, 1.5, 0), bevel=0); i.box(2.2, .62, .05, "stone_w", (0, .46, .09), bevel=.015, segs=1); i.box(2.2, .34, .05, "stone_w", (0, 2.72, .09), bevel=.015, segs=1); [i.blob(.26, .20, .10, "stone_g", (-.84 + k * .28, .46, .12), rough=.012, seed=k, nu=8, nv=5) for k in range(7)]; [i.blob(.20, .15, .08, GEMS[k % 6], (-.88 + k * .25, 2.72, .12), rough=.01, seed=k, nu=7, nv=4) for k in range(8)]; i.arc(.66, 0, 360, .05, "stone_w", (0, 1.62, .10), n=25, seg=6); i.cyl(.62, .02, "inside", (0, 1.62, .078), (90, 0, 0), 24, 0); [i.rod((x, 1.62 - math.sqrt(.36 - x * x), .11), (x, 1.62 + math.sqrt(.36 - x * x), .11), .034, "jadeg", 7, 0) for x in np.arange(-.48, .5, .16)]


@module("temple_beam")   # the painted beam under the eaves, 10 m, with brackets and lantern hooks
def temple_beam(i):
    i.box(10, .34, .26, "vermil", (0, 0, 0), bevel=0); i.box(10, .05, .30, "goldleaf", (0, .19, 0), bevel=0); i.box(10, .05, .30, "goldleaf", (0, -.19, 0), bevel=0); g = np.random.default_rng(5)
    for k, x in enumerate(np.arange(-4.6, 4.8, .62)): i.blob(.44, .24, .10, GEMS[k % 6], (x, 0, .13), rough=.012, seed=k, nu=9, nv=5); i.blob(.16, .13, .06, "goldleaf", (x, 0, .17), nu=7, nv=4)
    for x in np.arange(-4.7, 4.9, .94): [i.box(.16 - .03 * j, .10, .30 + j * .16, ("tile_b", "vermil", "jadeg")[j], (x, .27 + j * .11, .02 + j * .05), bevel=0) for j in range(3)]


@module("censer")   # the bronze incense burner before a temple, on its stand, sticks in the ash
def censer(i): i.lathe([(.42, .55), (.52, .62), (.58, .85), (.56, .98), (.64, 1.02), (.64, 1.08), (.54, 1.08), (.52, .98), (0, .98)], "bronze", seg=22); i.lathe([(.52, 1.0), (0, 1.03)], "stone_w", seg=18); [i.tube([(math.cos(a) * .40, .60, math.sin(a) * .40), (math.cos(a) * .54, .36, math.sin(a) * .54), (math.cos(a) * .46, .14, math.sin(a) * .46), (math.cos(a) * .56, .0, math.sin(a) * .56)], .06, "bronze", 6) for a in (.5, 2.6, 4.7)]; [i.tube([(s * .55, .92, 0), (s * .82, 1.0, 0), (s * .84, 1.32, 0), (s * .70, 1.36, 0)], .045, "goldleaf", 6) for s in (-1, 1)]; g = np.random.default_rng(6); [(i.rod((x, 1.0, z), (x + dx, 1.30, z + dz), .004, "red", 4, 0), i.rod((x + dx, 1.30, z + dz), (x + dx * 1.6, 1.44, z + dz * 1.6), .006, "bark", 4, 0)) for x, z, dx, dz in np.c_[g.uniform(-.3, .3, (22, 2)), g.normal(0, .03, (22, 2))]]; dragon(i, [(-.45, .80, .36), (-.20, .74, .55), (.10, .80, .57), (.36, .76, .42)], .05, "goldleaf", 3)


@module("lion")   # a stone guardian on its plinth
def lion(i): i.box(.66, .62, .86, "stone_g", (0, .31, 0), bevel=.03, segs=1); i.box(.74, .08, .94, "stone_w", (0, .64, 0), bevel=.02, segs=1); i.blob(.44, .56, .56, "stone_w", (0, .98, -.10), (-18, 0, 0), 2.4, .012, 1, 12, 8); i.blob(.46, .44, .44, "stone_w", (0, 1.38, .14), p=2.5, rough=.03, seed=2, nu=14, nv=9); i.blob(.26, .18, .16, "stone_w", (0, 1.30, .36), p=2.6, nu=10, nv=6); [i.blob(.09, .07, .06, "stone_g", (s * .11, 1.45, .35), nu=6, nv=4) for s in (-1, 1)]; [i.blob(.13, .13, .13, "stone_w", (math.cos(a) * .23, 1.42 + math.sin(a) * .22, .02), nu=7, nv=5) for a in np.arange(-.6, 3.9, .5)]; [i.rod((s * .14, .68, .28), (s * .13, 1.12, .14), .075, "stone_w", 8, 0) for s in (-1, 1)]; [i.blob(.18, .12, .22, "stone_w", (s * .14, .73, .32), p=2.6, nu=8, nv=5) for s in (-1, 1)]; i.blob(.20, .20, .20, "stone_g", (.16, .78, .36), nu=9, nv=6); i.tube([(0, .86, -.36), (.04, 1.1, -.46), (.0, 1.3, -.38)], .06, "stone_w", 6)


@module("furnace")   # where paper money is burned: a little pagoda of a chimney
def furnace(i): i.lathe([(.70, 0), (.74, .12), (.56, .20), (.56, 1.5), (.66, 1.56), (.66, 1.64)], "vermil", seg=8, smooth=10); i.lathe([(.95, 1.62), (.62, 1.90), (.40, 2.02), (.40, 2.5), (.44, 2.52), (.44, 2.56)], "tile_o", seg=8, smooth=10); i.lathe([(.70, 2.54), (.42, 2.74), (.16, 2.92), (.10, 3.15), (0, 3.2)], "tile_o", seg=8, smooth=10); i.box(.50, .46, .08, "inside", (0, .95, .53), bevel=0); i.box(.62, .07, .12, "goldleaf", (0, 1.22, .54), bevel=0); i.box(.62, .07, .16, "goldleaf", (0, .68, .55), bevel=0); [i.tube([(math.cos(a) * .92, 1.64, math.sin(a) * .92), (math.cos(a) * 1.05, 1.70, math.sin(a) * 1.05), (math.cos(a) * 1.10, 1.86, math.sin(a) * 1.10)], .035, "jadeg", 4) for a in np.arange(0, 6.2, .785)]; i.blob(.40, .30, .06, "soil", (0, .84, .52), nu=8, nv=4)


# ================================================================ inside the shops
@module("washer")   # a front loader with a dryer on it, 0.75 wide
def washer(i):
    for y, m in ((0, "acwhite"), (.95, "steel")): i.box(.74, .92, .74, m, (0, y + .47, 0), bevel=.012, segs=1); i.lathe([(.24, 0), (.27, .02), (.27, .05), (.22, .06)], "steel", (0, y + .44, .37), (90, 0, 0), 22); i.lathe([(.22, .03), (.12, .055), (0, .06)], "pane", (0, y + .44, .37), (90, 0, 0), 20); i.box(.66, .14, .01, "grey_dark", (0, y + .82, .373), bevel=0); i.box(.16, .06, .006, "glow_red", (.18, y + .82, .380), bevel=0); [i.cyl(.022, .02, "steel", (-.24 + k * .10, y + .82, .385), (90, 0, 0), 8, 0) for k in range(3)]
    i.box(.12, .20, .06, "yellow", (.28, .66, .385), bevel=.004, segs=1); i.box(.05, .008, .004, "black", (.28, .70, .417), bevel=0)


@module("rail_clothes")   # a shop's rail of shirts and a torso in a dress, 1.8 m
def rail_clothes(i):
    g = np.random.default_rng(9); cl = ("cloth_navy", "cloth_red", "cloth_white", "cloth_grey", "cloth_olive", "pink", "teal", "cream"); i.rod((-.9, 1.55, 0), (.9, 1.55, 0), .015, "steel", 6, 0); [(i.rod((s * .88, 0, 0), (s * .88, 1.56, 0), .015, "steel", 6, 0), i.rod((s * .88, .03, -.24), (s * .88, .03, .24), .015, "steel", 6, 0)) for s in (-1, 1)]
    for k in range(19): x = -.80 + k * .072; h = g.uniform(.55, .85); m = cl[g.integers(0, 8)]; i.at(x, 1.49, 0, 0, 82 + g.normal(0, 7), 0).slab([(-.08, 0), (-.22, -.09), (-.26, -.30), (-.19, -.31), (-.17, -.18), (-.17, -h), (.17, -h), (.17, -.18), (.19, -.31), (.26, -.30), (.22, -.09), (.08, 0), (0, -.04)], .020, m, "z", bevel=0)
    i.at(1.35, 0, .1).lathe([(.17, 0), (.17, .02), (.02, .03), (.02, .80)], "steel", seg=14); i.blob(.36, .62, .24, "cloth_red", (0, 1.16, 0), p=2.3, nu=14, nv=10); i.lathe([(.16, .98), (.30, .52), (.31, .50)], "cloth_red", seg=14); i.lathe([(.05, 1.42), (.045, 1.52), (0, 1.53)], "cream", seg=10); i.at()


@module("fan_wall")   # the wall fan every eating place has
def fan_wall(i): i.rod((0, 0, 0), (0, -.02, .16), .022, "white", 7, 0); i.blob(.13, .13, .20, "white", (0, -.02, .20), nu=10, nv=6); [i.arc(.21, 0, 360, .005, "zinc", (0, -.02, z), n=21, seg=4) for z in (.27, .38)]; [i.rod((math.cos(a) * .03, -.02 + math.sin(a) * .03, .39), (math.cos(a) * .21, -.02 + math.sin(a) * .21, .38), .003, "zinc", 3, 0) for a in np.arange(0, 6.2, .262)]; [i.box(.17, .075, .006, "teal", (math.cos(a) * .10, -.02 + math.sin(a) * .10, .32), (14, 0, math.degrees(a)), 0) for a in (0, 2.09, 4.19)]


@module("cot")   # a camp bed with a blanket and a drip by it
def cot(i): i.box(.80, .06, 1.90, "cloth_olive", (0, .40, 0), bevel=.01, segs=1); [i.rod((s * .38, .40, z), (-s * .34, 0, z), .014, "zinc", 5, 0) for s in (-1, 1) for z in (-.8, 0, .8)]; i.blob(.52, .12, .32, "cloth_white", (0, .48, -.74), p=3, rough=.008, nu=12, nv=6); i.blob(.82, .14, 1.15, "cloth_grey", (0, .46, .28), p=5, rough=.012, seed=3, nu=18, nv=6); i.rod((.55, 0, -.6), (.55, 1.8, -.6), .012, "zinc", 6, 0); i.blob(.13, .22, .05, "clear", (.55, 1.62, -.56), p=3, nu=8, nv=6); i.tube([(.55, 1.5, -.56), (.45, .9, -.5), (.2, .55, -.3)], .004, "clear", 4)


@module("altar")   # a red altar table with a small god in his niche, fruit, candles
def altar(i): i.box(2.2, .92, .70, "vermil", (0, .46, 0), bevel=.01, segs=1); i.box(2.3, .06, .78, "vermil", (0, .95, 0), bevel=.01, segs=1); i.box(2.2, .10, .01, "goldleaf", (0, .84, .356), bevel=0); [i.blob(.22, .16, .05, GEMS[k % 6], (-.9 + k * .3, .55, .355), nu=8, nv=4) for k in range(7)]; i.box(.90, 1.10, .44, "wood_dark", (0, 1.53, -.12), bevel=.01, segs=1); i.box(.74, .92, .02, "goldleaf", (0, 1.50, .105), bevel=0); i.box(.62, .80, .02, "inside", (0, 1.46, .118), bevel=0); i.blob(.30, .42, .22, "goldleaf", (0, 1.28, .18), p=2.3, nu=10, nv=8); i.blob(.15, .17, .15, "bun", (0, 1.55, .20), nu=9, nv=7); i.blob(.20, .10, .18, "vermil", (0, 1.65, .19), p=2.5, nu=9, nv=5); [(i.lathe([(.05, .98), (.03, 1.02), (.03, 1.10), (.045, 1.12), (.022, 1.13), (.022, 1.36), (0, 1.37)], "glow_red", (s * .62, 0, .18), seg=10), i.blob(.03, .06, .03, "bulb_w", (s * .62, 1.40, .18), nu=6, nv=4)) for s in (-1, 1)]; [(i.lathe([(.05, .98), (.11, 1.04), (0, 1.04)], "porc_w", (s * .92, 0, .10), seg=12), [i.blob(.08, .08, .08, "fruit_o", (s * .92 + dx * .05, 1.08 + dy * .06, .10 + dz * .05), nu=7, nv=5) for dx, dy, dz in ((-1, 0, 0), (1, 0, .4), (0, 0, -1), (0, 1, 0))]) for s in (-1, 1)]; i.lathe([(.08, .98), (.11, 1.02), (.11, 1.10), (0, 1.10)], "bronze", (0, 0, .28), seg=14); [i.rod((x, 1.08, .28), (x * 1.4, 1.32, .28), .004, "red", 4, 0) for x in (-.04, 0, .04)]


def inside_shop(p, w=400, h=264):
    """What one sees of a dark shop through its glass: shelves, a till, a door at the back with light in it."""
    import random
    g = random.Random(5); p.fill((.020, .024, .026)); p.rect(0, h * .78, w, h * .22, (.045, .045, .042)); p.rect(w * .58, h * .24, 38, h * .54, (.10, .115, .10)); p.rect(w * .58 + 5, h * .26, 28, h * .5, (.16, .18, .15))
    for x0, x1 in ((8, w * .30), (w * .34, w * .54), (w * .74, w - 8)):
        for r in range(5):
            y = h * .22 + r * h * .115; p.rect(x0, y + h * .085, x1 - x0, 2.5, (.10, .10, .095)); x = x0 + 3
            while x < x1 - 9: q = g.randint(5, 11); t = g.uniform(8, h * .078); c = g.choice(((.16, .05, .04), (.05, .10, .06), (.05, .07, .14), (.17, .13, .05), (.13, .13, .12), (.15, .08, .03))); p.rect(x, y + h * .085 - t, q, t, c); x += q + g.randint(1, 3)
    p.rect(w * .30, h * .66, w * .26, h * .22, (.075, .065, .05)); p.rect(w * .36, h * .59, 26, 18, (.05, .05, .055)); p.rect(w * .2, h * .05, w * .5, 4, (.13, .14, .14))


@module("shopfront")   # a closed shop's glass doors, 3 m x 2.7: a sliding pair in the middle, papers stuck to them
def shopfront(i):
    i.sticker("inside_shop", 2.9, 2.0, 400, inside_shop, (0, 1.06, -.035), (0, 0, 0), .10); i.box(2.94, .50, .02, "pane2", (0, 2.40, -.03), bevel=0)
    [bar(i, (-1.5, y, 0), (1.5, y, 0), t, "frame") for y, t in ((.04, .09), (2.10, .07), (2.68, .07))]; [bar(i, (x, 0, dz), (x, 2.12 if abs(x) < 1.4 else 2.7, dz), .055, "frame") for x, dz in ((-1.47, 0), (-.76, .01), (-.70, -.02), (0, -.02), (.05, .01), (.76, .01), (.70, -.02), (1.47, 0))]; [bar(i, (x, 2.1, 0), (x, 2.7, 0), .04, "frame") for x in (-.5, .5)]
    [i.box(.035, .34, .03, "steel", (x, 1.02, .03), bevel=0) for x in (-.09, .13)]
    i.sticker("open_hours", .30, .40, 110, lambda p: (p.fill((.10, .35, .62)), p.rect(5, 5, 100, 136, W), p.text("營業時間", 55, 32, 22, (.10, .35, .62)), p.text("10:00", 55, 70, 26, K), p.text("21:30", 55, 98, 26, K), p.text("週一公休", 55, 126, 16, RED)), (-1.12, 1.45, -.01), (0, 0, 0), .4)
    i.sticker("aircon", .36, .16, 120, lambda p: (p.fill((.12, .45, .70)), p.text("冷氣開放", 60, 28, 26, W)), (-.36, 1.52, -.01), (0, 0, 0), .4); i.sticker("closed_note", .28, .36, 110, lambda p: (p.fill((.93, .90, .80)), p.column("暫停營業", 78, 34, 27, RED, 1.05), p.column("請多保重", 36, 40, 21, K, 1.15)), (.38, 1.46, .02), (0, 0, -3), .9)
    i.sticker("cards", .42, .10, 130, lambda p: (p.fill((.90, .90, .88)), [p.rect(6 + k * 31, 6, 26, 19, c) for k, c in enumerate(((.16, .30, .62), (.75, .20, .12), (.10, .50, .35), (.85, .62, .12)))]), (.38, 1.12, .02), (0, 0, 0), .4)


@module("postbox")   # by the kerb: green for ordinary mail, red for express (own colour)
def postbox(i):
    i.box(.40, .16, .34, "conc_dark", (0, .08, 0), bevel=.01, segs=1); i.box(.52, .86, .44, "tint_plastic", (0, .59, 0), bevel=.02, segs=2); i.slab([(-.27, 0), (-.27, .05), (-.20, .13), (0, .17), (.20, .13), (.27, .05), (.27, 0)], .56, "tint_plastic", c=(0, 1.02, 0), bevel=.008, segs=1); i.box(.40, .035, .02, "black", (0, .90, .222), bevel=0); i.box(.44, .02, .06, "tint_plastic", (0, .94, .235), (18, 0, 0), .003, 1)
    i.sticker("post_times", .22, .16, 96, lambda p: (p.fill(W), p.text("收信時間", 48, 18, 17, K), p.text("09:30  17:00", 48, 44, 14, K), p.text("例假日 11:00", 48, 60, 12, RED)), (0, .74, .2215), (0, 0, 0), .5); i.sticker("post_word", .30, .15, 110, lambda p: (p.fill((.93, .92, .87)), p.text("郵 筒", 55, 28, 40, K, font="SignKai")), (0, .48, .2215), (0, 0, 0), .5); i.box(.03, .05, .01, "steel", (.19, .60, .222), bevel=0)


@module("mirror")   # the convex mirror at a blind corner
def mirror(i): i.cyl(.038, 2.75, "orange", (0, 1.375, 0), seg=12, bevel=0); i.lathe([(.36, 0), (.40, .02), (.40, .06), (.385, .07)], "orange", (0, 2.72, .06), (90, 0, 0), 28); i.lathe([(.385, .055), (.30, .085), (.16, .105), (0, .112)], "mirror", (0, 2.72, .06), (90, 0, 0), 28, smooth=80); i.lathe([(.36, .0), (0, .0)], "orange", (0, 2.72, .06), (90, 0, 0), 28); i.sticker("mirror_no", .10, .26, 50, lambda p: (p.fill(W), p.column("信義區", 25, 26, 26, K)), (0, 1.75, .040), (0, 0, 0), .6)


@module("hydrant")
def hydrant(i): i.lathe([(.15, 0), (.15, .03), (.085, .05), (.085, .52), (.12, .54), (.12, .58), (.10, .62), (.07, .69), (.03, .72), (0, .72)], "red", seg=18); [i.cyl(.045, .10, "red", (s * .11, .42, 0), (0, 0, 90), 12, .003) for s in (-1, 1)]; [i.cyl(.052, .03, "alu", (s * .165, .42, 0), (0, 0, 90), 6, .002) for s in (-1, 1)]; i.cyl(.065, .10, "red", (0, .40, .11), (90, 0, 0), 14, .003); i.cyl(.072, .03, "alu", (0, .40, .165), (90, 0, 0), 6, .002); i.cyl(.022, .05, "alu", (0, .74, 0), seg=5, bevel=0); i.lathe([(.088, .24), (.088, .30)], "white", seg=18)


def cans(p, w=232, h=384):
    import random
    g = random.Random(9); p.fill((.90, .91, .92)); p.rect(0, 0, w, 44, (.14, .36, .66)); p.text("冷 飲 熱 飲", w / 2, 24, 30, W, font="SignRound"); cs = ((.80, .12, .10), (.10, .42, .24), (.95, .70, .15), (.16, .30, .66), (.92, .92, .90), (.50, .26, .12), (.94, .50, .14))
    for r in range(4):
        y = 56 + r * 62; p.rect(8, y, w - 16, 48, (.20, .22, .24))
        for k in range(8): c = g.choice(cs); x = 14 + k * 26; t = 40 if r < 2 else 32; p.rect(x, y + 46 - t, 19, t, c); p.rect(x + 3, y + 58 - t, 13, 8, W); p.rect(x + 5, y + 51, 9, 5, (.85, .25, .15) if g.random() < .3 else (.25, .75, .35))
    p.rect(12, 312, 120, 54, (.10, .10, .11)); p.rect(20, 320, 104, 38, (.03, .03, .03)); p.rect(154, 306, 62, 66, (.72, .73, .74)); p.rect(166, 316, 8, 26, K); p.rect(184, 314, 26, 14, (.05, .2, .08)); p.text("25元", 185, 356, 16, RED)


@module("vending")   # a drinks machine, 1.0 x 1.85
def vending(i): i.box(1.0, 1.80, .72, "white", (0, .97, 0), bevel=.015, segs=1); i.box(.94, .08, .66, "black", (0, .04, 0), bevel=0); i.sticker("cans", .94, 1.56, 232, cans, (0, 1.02, .362), (0, 0, 0), .25); i.box(.98, .03, .05, "acwhite", (0, 1.86, .33), bevel=0)


@module("bicycle")   # an old upright bicycle against a wall
def bicycle(i):
    q = .33
    for x in (-.54, .54): i.arc(q, 0, 360, .018, "black", (x, q, 0), n=25, seg=5); i.arc(q - .025, 0, 360, .008, "alu", (x, q, 0), n=25, seg=4); [i.rod((x, q, 0), (x + math.cos(a) * (q - .03), q + math.sin(a) * (q - .03), 0), .0018, "alu", 3, 0) for a in np.linspace(0, 2 * math.pi, 13)[:-1]]; i.arc(q + .035, 20 if x < 0 else 50, 170 if x < 0 else 175, .012, "tint_metal", (x, q, 0), n=9, seg=4, flat=1)
    for a, b in (((-.54, q, 0), (-.12, .30, 0)), ((-.54, q, 0), (-.22, .80, 0)), ((-.12, .30, 0), (-.24, .88, 0)), ((-.12, .30, 0), (.38, .66, 0)), ((-.20, .70, 0), (.36, .80, 0)), ((.345, .975, 0), (.54, q, 0))): i.rod(a, b, .014, "tint_metal", 7, 0)
    i.tube([(.10, .98, -.28), (.24, 1.00, -.24), (.34, .97, 0), (.24, 1.00, .24), (.10, .98, .28)], .011, "alu", 6); [i.cyl(.017, .10, "black", (.10, .98, s * .26), (0, 90, 70 * 0), 8, 0) for s in (-1, 1)]; i.blob(.26, .07, .18, "black", (-.26, .92, 0), rough=0, nu=12, nv=6); i.rod((-.24, .86, 0), (-.25, .92, 0), .012, "alu", 6, 0)
    for z in (-.13, .13): bar(i, (.44, .72, z), (.76, .72, z), .008, "zinc"); bar(i, (.42, .96, z), (.80, .96, z), .008, "zinc")
    for k in range(6): x = .43 + k * .066; [bar(i, (x, .72, z), (x, .96, z * 1.1), .005, "zinc") for z in (-.13, .13)]
    [bar(i, (.44 + .32 * s, .72 + .24 * t, -.13), (.44 + .32 * s, .72 + .24 * t, .13), .008, "zinc") for s in (0, 1) for t in (0, 1)]; i.box(.32, .004, .26, "zinc", (.60, .72, 0), bevel=0); i.box(.34, .012, .13, "zinc", (-.60, .74, 0), bevel=0); i.cyl(.09, .006, "steel", (-.12, .30, .03), (90, 0, 0), 16, 0); [i.rod((-.12, .30, .05 * s), (-.12 + .1 * s, .30 - .13 * s, .06 * s), .008, "alu", 5, 0) for s in (-1, 1)]; i.rod((-.45, .28, .04), (-.38, .0, .14), .008, "alu", 5, 0)


@module("pole_side")   # the pole of a lane too narrow for crossarms both ways: all its irons reach out over the lane (+z)
def pole_side(i):
    i.lathe([(.16, 0), (.145, 3), (.11, 9.6), (0, 9.6)], "conc", seg=14); [i.lathe([(.164 - .0005 * k, .45 + k * .2), (.163 - .0005 * k, .65 + k * .2)], "stripe_y" if k % 2 else "stripe_k", seg=14) for k in range(7)]
    for y, L in ((9.2, 1.6), (8.5, 1.6), (7.1, 1.0)):
        bar(i, (.13, y, -.10), (.13, y, L), .08, "zinc"); i.rod((.13, y - .62, .10), (.13, y - .03, L * .62), .018, "zinc", 5, 0)
        for z in np.linspace(.28, L - .08, 4 if L > 1.2 else 3): i.lathe([(.02, 0), (.045, .03), (.03, .06), (.045, .09), (.03, .12), (.02, .16)], "wood_dark", (.13, y + .04, z), seg=8)
    i.box(.26, .42, .18, "acwhite", (-.02, 3.4, .22), bevel=.01, segs=1); i.tube([(.05, 3.6, .17), (.09, 5.5, .14), (.10, 7.0, .12)], .020, "cable", 5); i.tube([(-.06, 3.6, .17), (-.08, 6.4, .13)], .016, "pvc", 5); [bar(i, (-.18, 3.0 + k * .45, 0), (.18, 3.0 + k * .45, 0), .018, "zinc") for k in range(9)]
    i.sticker("polenum2", .12, .30, 60, lambda p: (p.fill(W), p.column("信義22", 30, 24, 30, K), p.text("1108", 30, 132, 20, K)), (0, 2.1, .152), (0, 0, 0), .6); i.sticker("pole_ad", .20, .28, 80, lambda p: (p.fill((.95, .88, .30)), p.column("專業搬家", 58, 18, 24, RED), p.column("通馬桶", 24, 22, 24, K)), (.155, 1.55, 0), (0, 90, 0), .9)


@module("shopfront_b")   # an older one: dark frames, curtains drawn, two doors to one side, a red paper on each
def shopfront_b(i):
    f = "frame_dark"; g = np.random.default_rng(3)
    for x0, x1, m in ((-1.46, -.62, "curtain"), (-.62, .22, "curtain"), (.22, .84, "pane"), (.84, 1.46, "pane")):
        i.box(x1 - x0, 2.05, .01, "pane2" if m == "curtain" else "pane", ((x0 + x1) / 2, 1.05, -.02), bevel=0)
        if m == "curtain": [i.box((x1 - x0) / 7 * .96, 1.96, .012 + .012 * (k % 2), "curtain", (x0 + (x1 - x0) * (k + .5) / 7, 1.04, -.006), (0, 0, 0), 0) for k in range(7)]
    i.box(2.94, .54, .03, "frost", (0, 2.40, -.02), bevel=0); [i.box(.006, .54, .036, f, (-1.4 + k * .28, 2.40, -.015), bevel=0) for k in range(11)]
    [bar(i, (-1.5, y, 0), (1.5, y, 0), t, f) for y, t in ((.05, .10), (2.10, .08), (2.68, .07))]; [bar(i, (x, 0, 0), (x, 2.7 if abs(x) > 1.4 else 2.1, 0), .06, f) for x in (-1.47, -.62, .22, .84, 1.47)]; [i.box(.62, .30, .02, f, (x, .28, .012), bevel=0) for x in (.53, 1.15)]
    [i.box(.03, .22, .035, "brass", (x, 1.05, .04), bevel=0) for x in (.77, .91)]; i.sticker("fu_b", .24, .24, 100, lambda p: (p.fill((.78, .08, .07)), p.text("春", 50, 50, 74, (.10, .07, .05), font="SignBrush")), (.53, 1.52, .0), (0, 0, 45), .8); i.sticker("fu_c", .24, .24, 100, lambda p: (p.fill((.78, .08, .07)), p.text("滿", 50, 50, 70, (.10, .07, .05), font="SignBrush")), (1.15, 1.52, .0), (0, 0, 45), .8)
    i.sticker("rest_note", .34, .44, 110, lambda p: (p.fill((.96, .95, .90)), p.text("店休", 55, 34, 40, RED), p.text("家中有事", 55, 76, 19, K), p.text("歸期未定", 55, 100, 19, K), p.text("敬請見諒", 55, 124, 19, K)), (-.98, 1.42, .022), (0, 0, 2), .9); i.box(.05, .10, .03, "zinc", (.84, .92, .04), bevel=0)


@module("produce_stand")   # a greengrocer's: plastic crates of vegetables sloping to the street, prices on card, 2.4 m
def produce_stand(i):
    g = np.random.default_rng(51); i.box(2.4, .50, .46, "crate_b", (0, .25, -.24), bevel=.006, segs=1); i.box(2.4, .24, .48, "crate_r", (0, .12, .24), bevel=.006, segs=1); [i.box(.02, .30, .005, "inside", (-1.1 + k * .20, .26, -.008), bevel=0) for k in range(12)]
    kinds = (("leafy", .20, .13, 7), ("fruit_r", .085, .08, 20), ("leaf_light", .19, .15, 7), ("bun", .10, .08, 16), ("fruit_o", .06, .22, 14), ("leaf_dark", .10, .26, 12), ("white", .09, .26, 9), ("fruit_y", .07, .17, 14))
    for k, (m, a, b, n) in enumerate(kinds):
        r, c = divmod(k, 4); x = -.90 + c * .60; z = .26 - r * .50; y = .30 + r * .26; R = (14, 0, 0); fr = ("crate_b", "crate_r", "greenpoly", "crate_b")[(k + r) % 4]
        for sx in (-1, 1): i.box(.02, .13, .46, fr, (x + sx * .285, y + .02, z), R, .003, 1)
        for sz in (-1, 1): i.box(.57, .13, .02, fr, (x, y + .02 - sz * .055, z + sz * .22), R, .003, 1)
        i.box(.56, .01, .45, "inside", (x, y - .03, z), R, 0)
        for q in range(n): u, v = g.uniform(-.21, .21), g.uniform(-.16, .16); i.blob(a, min(a, b) * .9, b, m if isinstance(m, str) else m, (x + u, y + .05 - v * .24 + g.uniform(0, .04), z + v), (g.uniform(-15, 15), g.uniform(0, 180) if a == b else g.uniform(-25, 25), 0), 2.2, .004, int(g.integers(1, 999)), *((11, 7) if a > .15 else (9, 5) if m == "fruit_r" else (7, 5)))
        i.sticker("veg%d" % k, .17, .11, 70, lambda p, k=k: (p.fill((.97, .84, .20)), p.text(("高麗菜", "番茄", "大白菜", "馬鈴薯", "紅蘿蔔", "空心菜", "白蘿蔔", "香蕉")[k], 35, 15, 17, K), p.text(("35", "40", "30", "25", "20", "25", "30", "45")[k], 35, 33, 19, RED)), (x + .1, y + .20, z - .10), (-8, 0, 0), .7)
    i.box(.30, .22, .24, "acwhite", (1.02, .92, -.36), (0, -18, 0), .01, 1); i.box(.26, .02, .22, "steel", (1.02, 1.06, -.36), (0, -18, 0), 0); i.box(.06, .74, .06, "zinc", (1.02, .50, -.42), bevel=0)


@module("sandbags")   # a wall of sandbags, 1.8 m long, 0.95 high
def sandbags(i):
    g = np.random.default_rng(53); cols = [((.30, .25, .15), .95, 0, None), ((.26, .24, .17), .95, 0, None), ((.34, .29, .19), .95, 0, None)]
    for row in range(5):
        n = 4 if row % 2 == 0 else 3; dp = 2 if row < 3 else 1
        for d in range(dp):
            for k in range(n): i.blob(.50, .215, .34, cols[int(g.integers(0, 3))], ((k - (n - 1) / 2) * .455 + g.uniform(-.02, .02), .10 + row * .185, (d - (dp - 1) / 2) * .32 + g.uniform(-.02, .02)), (g.uniform(-3, 3), g.uniform(-7, 7), g.uniform(-3, 3)), 3.2, .012, int(g.integers(1, 999)), 9, 5)


@module("hive")   # 炮城: a rack of rocket tubes on a cart, 2.2 m wide, to be fired into a crowd at the Lantern Festival
def hive(i):
    [i.lathe([(.25, -.05), (.25, .05), (.06, .05), (.06, -.05)], "tyre", (sx * 1.0, .25, sz * .5), (0, 0, 90), 14) for sx in (-1, 1) for sz in (-1, 1)]; i.box(2.4, .12, 1.3, "wood_dark", (0, .50, 0), bevel=.01, segs=1); [bar(i, (sx * 1.12, .55, sz * .22), (sx * 1.12, 2.55, sz * .22), .06, "wood_pale") for sx in (-1, 1) for sz in (-1, 1)]
    for r in range(9):
        y = .66 + r * .205; i.box(2.24, .014, .48, "wood_pale", (0, y, 0), bevel=0)
        for k in range(12): m = ("red", "red", "yellow")[(k + r) % 3]; i.cyl(.052, .44, m, (-1.0 + k * .182, y + .085, .02), (90, 0, 0), 8, 0); i.cyl(.026, .02, "black", (-1.0 + k * .182, y + .085, .245), (90, 0, 0), 6, 0)
    i.box(2.36, .30, .03, "vermil", (0, 2.70, .22), bevel=0); i.sticker("hive_word", 1.5, .24, 300, lambda p: (p.fill((.70, .06, .04)), p.text("福安宮 炮城 國泰民安", 150, 24, 26, (.95, .78, .25), font="SignSerifTC")), (0, 2.70, .237), (0, 0, 0), .6); i.box(2.30, 2.0, .01, "cloth_white", (0, 1.60, -.25), bevel=0); [i.box(.05, .5, .01, "vermil", (-1.0 + k * .5, 2.35, .24), (0, 0, 6 * (-1) ** k), 0) for k in range(5)]


@module("offering_table")   # a folding table in red cloth set out for the gods: fruit in pyramids, flowers, candles, rice wine, paper money, 2 m
def offering_table(i):
    i.box(2.0, .04, .80, "wood_pale", (0, .78, 0), bevel=.004, segs=1); [i.rod((sx * .9, 0, sz * .32), (sx * .9, .76, sz * .32), .016, "steel", 6, 0) for sx in (-1, 1) for sz in (-1, 1)]; i.box(2.04, .012, .84, "vermil", (0, .806, 0), bevel=0); i.box(2.04, .52, .008, "vermil", (0, .55, .42), bevel=0); [i.box(.008, .40, .84, "vermil", (s * 1.02, .61, 0), bevel=0) for s in (-1, 1)]
    i.sticker("cloth_gods", 1.9, .46, 420, lambda p: (p.fill((.72, .07, .05)), p.rect(4, 4, 412, 92, (.93, .74, .26), 3) if False else None, [p.disc(60 + k * 75, 52, 24, ((.93, .74, .26), (.12, .42, .40), (.93, .74, .26), (.12, .42, .40), (.93, .74, .26))[k]) for k in range(5)], [p.disc(60 + k * 75, 52, 17, (.72, .07, .05)) for k in range(5)], p.text("福 祿 壽 喜 財", 210, 52, 34, (.96, .82, .36), font="SignSerifTC"), [p.rect(10 + k * 20, 94, 12, 6, (.93, .74, .26)) for k in range(20)]), (0, .55, .4255), (0, 0, 0), .7)
    for x, m, q in ((-.70, "fruit_o", .042), (-.38, "fruit_r", .040), (.38, "fruit_y", .042), (.70, "dragon", .050)):
        i.lathe([(.05, .812), (.05, .83), (.13, .855), (.14, .87), (0, .87)], "white", (x, 0, .14), seg=16); [i.blob(q * 2, q * 1.9, q * 2, m, (x + dx * q * 1.05, .885 + q + ly * q * 1.5, .14 + dz * q * 1.05), nu=9, nv=6) for ly, pts in enumerate((((-1, -1), (1, -1), (-1, 1), (1, 1)), ((0, 0),))) for dx, dz in pts]
    for s in (-1, 1):
        i.lathe([(.05, .81), (.07, .86), (.045, .95), (.055, 1.0), (.045, 1.0), (0, .96)], "porc_w", (s * .54, 0, -.14), seg=14); g = np.random.default_rng(5 + s)
        for k in range(9): a, b = g.uniform(-.13, .13), g.uniform(-.10, .10); i.rod((s * .54, .98, -.14), (s * .54 + a, 1.18 + g.uniform(0, .1), -.14 + b), .004, "leaf_dark", 4, 0); i.blob(.07, .05, .07, ("yellow", "white", "pink")[k % 3], (s * .54 + a, 1.20 + g.uniform(0, .1), -.14 + b), nu=7, nv=4)
        i.lathe([(.035, .81), (.035, .83), (.012, .85), (.012, .90), (.028, .92), (0, .92)], "goldleaf", (s * .20, 0, -.14), seg=10); i.cyl(.018, .20, "red", (s * .20, 1.02, -.14), seg=9, bevel=0); i.blob(.018, .04, .018, "yellow", (s * .20, 1.15, -.14), nu=6, nv=5)
    i.lathe([(.06, .81), (.10, .84), (.11, .93), (.09, .93), (0, .90)], "goldleaf", (0, 0, .02), seg=16); [i.rod((dx, .90, .02 + dz), (dx * 1.4, 1.22, .02 + dz), .0035, "vermil", 4, 0) for dx, dz in ((-.02, 0), (0, .01), (.02, 0))]
    for k in range(3): i.box(.20, .035, .14, ("gold", "yellow", "gold")[k], (-.05 + .02 * k, .83 + .036 * k, .28), (0, 8 * k, 0), .002, 1)
    [i.cyl(.028, .22, "bottle_g" if "bottle_g" in M else "leaf_dark", (.06 + k * .08, .92, -.28), seg=10, bevel=0) for k in range(3)]; [i.lathe([(.018, .81), (.024, .845), (.02, .845), (0, .82)], "white", (-.14 + k * .07, 0, .18), seg=10) for k in range(5)]


# ================================================================ schools, clinics, shelters
@module("school_desk")   # a pupil's desk and chair (the pupil looks to -z)
def school_desk(i):
    i.box(.60, .022, .40, "wood_pale", (0, .72, -.10), bevel=.004, segs=1); i.box(.56, .10, .34, "steel_dark", (0, .655, -.10), bevel=0); i.box(.50, .07, .02, "inside", (0, .66, .075), bevel=0)
    for sx in (-1, 1): i.tube([(sx * .26, .70, -.24), (sx * .26, .02, -.26), (sx * .26, .02, .06), (sx * .26, .70, .04)], .011, "greenpoly", 5); i.tube([(sx * .17, .02, .22), (sx * .17, .43, .26), (sx * .17, .43, .56), (sx * .17, .02, .62)], .010, "greenpoly", 5); i.rod((sx * .17, .43, .56), (sx * .17, .82, .64), .010, "greenpoly", 5, 0)
    i.box(.38, .018, .36, "wood_pale", (0, .445, .41), bevel=.004, segs=1); i.box(.38, .16, .016, "wood_pale", (0, .74, .625), (-10, 0, 0), .004, 1); i.box(.17, .012, .23, "white", (-.10, .738, -.10), (0, 8, 0), 0); i.box(.16, .02, .22, "blue", (.12, .742, -.08), (0, -14, 0), .002, 1)


@module("class_door")   # a classroom's door with its little sign out over the corridor, 0.95 x 2.15
def class_door(i): i.box(.95, 2.15, .035, "greenpoly", (0, 1.075, .01), bevel=0); i.box(.62, .70, .01, "pane2", (0, 1.62, .030), bevel=0); [i.box(.03, .70, .015, "greenpoly", (x, 1.62, .034), bevel=0) for x in (0,)]; i.box(.62, .03, .015, "greenpoly", (0, 1.62, .034), bevel=0); i.box(.10, .16, .02, "steel", (.38, 1.02, .034), bevel=0); [i.box(.07, 2.25, .06, "tint", (s * .51, 1.12, .015), bevel=0) for s in (-1, 1)]; i.box(1.09, .07, .06, "tint", (0, 2.22, .015), bevel=0); i.box(.02, .18, .46, "white", (.62, 2.34, .27), bevel=0); [i.sticker("class_sign", .44, .16, 120, lambda p: (p.fill((.94, .93, .88)), p.text("三年二班", 60, 22, 28, (.10, .20, .45))), (.62 + s * .0115, 2.34, .27), (0, 90 * s, 0), .5) for s in (1, -1)]


@module("aid_box")   # relief goods in a white carton, a red cross on it
def aid_box(i): i.box(.80, .62, .62, "white", (0, .31, 0), bevel=.006, segs=1); i.box(.82, .012, .10, "tape" if "tape" in M else "yellow", (0, .625, 0), bevel=0); [i.sticker("aid", .56, .42, 170, lambda p: (p.fill((.94, .94, .92)), p.rect(66, 14, 38, 90, (.80, .06, .06)), p.rect(40, 40, 90, 38, (.80, .06, .06)), p.text("救 災 物 資", 85, 117, 20, K)), (0, .33, s * .3115), (0, 0 if s > 0 else 180, 0), .8) for s in (1, -1)]


@module("seats")   # a row of plastic chairs on a beam, as in every clinic's hall, 2.6 m
def seats(i):
    i.box(2.5, .06, .06, "steel", (0, .36, 0), bevel=0); [(i.box(.05, .36, .05, "steel", (x, .18, 0), bevel=0), i.box(.05, .03, .50, "steel", (x, .015, 0), bevel=0)) for x in (-.95, .95)]
    for k in range(5): x = -1.04 + k * .52; i.slab([(.24, .44), (.20, .40), (-.16, .39), (-.22, .42), (-.31, .82), (-.29, .83), (-.19, .45), (-.14, .42), (.18, .43), (.23, .465)], .46, "stool_blue" if k != 3 else "acwhite", c=(x, 0, 0), bevel=.004, segs=1)


@module("bed_ward")   # a hospital bed, its rails up, a pillow, a crumpled sheet, a drip stand (head to -z)
def bed_ward(i):
    i.box(.86, .05, 1.96, "steel", (0, .46, 0), bevel=0); i.box(.84, .12, 1.92, "cloth_white", (0, .56, 0), bevel=.03, segs=2); i.blob(.62, .13, .36, "white", (0, .67, -.72), nu=14, nv=8, p=3); i.blob(.86, .14, 1.0, "teal", (.03, .63, .38), rough=.03, seed=3, nu=16, nv=8, p=3.2)
    for z, h in ((-1.0, 1.02), (1.0, .82)): i.tube([(-.42, .10, z), (-.42, h, z), (.42, h, z), (.42, .10, z)], .016, "acwhite", 6); i.box(.82, .30, .02, "acwhite", (0, h - .20, z), bevel=.004, segs=1); [i.cyl(.05, .03, "black", (s * .42, .05, z), (0, 0, 90), 10, 0) for s in (-1, 1)]
    for s in (-1, 1): bar(i, (s * .44, .82, -.55), (s * .44, .82, .35), .022, "steel"); [bar(i, (s * .44, .50, z), (s * .44, .82, z), .014, "steel") for z in (-.55, -.10, .35)]
    i.rod((.62, .02, -.85), (.62, 1.85, -.85), .011, "steel", 6, 0); i.tube([(.50, 1.80, -.85), (.52, 1.86, -.85), (.72, 1.86, -.85), (.74, 1.80, -.85)], .007, "steel", 5); i.box(.11, .18, .03, "pane2", (.51, 1.68, -.85), bevel=.01, segs=1); [i.rod((.62, .03, -.85), (.62 + math.cos(a) * .24, .03, -.85 + math.sin(a) * .24), .012, "steel", 5, 0) for a in np.arange(0, 6.2, 1.257)]


@module("hoop")   # a basketball stand on a playground
def hoop(i):
    i.tube([(0, 0, 0), (0, 2.6, 0), (0, 3.05, .30), (0, 3.15, 1.0)], .075, "greenpoly", 9); i.rod((0, 2.2, 0), (0, 2.95, .85), .03, "greenpoly", 6, 0); i.box(1.80, 1.05, .035, "acwhite", (0, 3.42, 1.04), bevel=0); i.sticker("board", 1.76, 1.01, 190, lambda p: (p.fill((.88, .88, .85)), p.rect(4, 4, 182, 101, (.75, .12, .10)), p.rect(9, 9, 172, 91, (.88, .88, .85)), p.rect(64, 42, 62, 46, (.75, .12, .10)), p.rect(69, 47, 52, 36, (.88, .88, .85))), (0, 3.42, 1.06), (0, 0, 0), .5)
    i.arc(.225, 0, 360, .010, "orange", (0, 3.05, 1.34), (90, 0, 0), 21, 5); i.box(.12, .10, .12, "orange", (0, 3.05, 1.09), bevel=0); [i.rod((math.cos(a) * .22, 3.04, 1.34 + math.sin(a) * .22), (math.cos(a + .35 * s) * .13, 2.64, 1.34 + math.sin(a + .35 * s) * .13), .004, "white", 3, 0) for a in np.linspace(0, 6.283, 11)[:-1] for s in (-1, 1)]; i.lathe([(.35, 0), (.33, .16), (0, .16)], "conc", seg=14)


@module("veg_bed")   # a raised bed of greens such as people grow on every spare strip, 1.6 x 4 (long side z)
def veg_bed(i):
    g = np.random.default_rng(61); [i.box(w, .28, d, "wood_dark", (x, .14, z), bevel=0) for w, d, x, z in ((1.6, .05, 0, -1.97), (1.6, .05, 0, 1.97), (.05, 4.0, -.78, 0), (.05, 4.0, .78, 0))]; i.box(1.5, .02, 3.9, "soil", (0, .25, 0), bevel=0)
    for r in range(8):
        z = -1.72 + r * .49
        for k in range(4):
            x = -.54 + k * .36 + g.uniform(-.04, .04); kind = 0 if r < 4 else (1 if r < 6 else 2)
            if kind == 0: i.blob(.17, .14, .17, "leaf_light", (x, .33, z), rough=.01, nu=9, nv=6)
            elif kind == 2 and k % 2 == 0: i.rod((x, .25, z), (x + .02, 1.25, z), .008, "bamboo", 4, 0); [i.blob(.05, .06, .05, "fruit_r", (x + g.uniform(-.1, .1), g.uniform(.45, 1.0), z + g.uniform(-.1, .1)), nu=7, nv=5) for _ in range(4)]


@module("park_bench")
def park_bench(i): [i.box(1.7, .035, .085, "wood_dark", (0, .44, -.16 + k * .105), bevel=.004, segs=1) for k in range(4)]; [i.box(1.7, .085, .03, "wood_dark", (0, .60 + k * .125, -.235 - k * .02), (-10, 0, 0), .004, 1) for k in range(3)]; [(i.tube([(x, 0, .18), (x, .42, .17), (x, .42, -.20), (x, .92, -.30)], .02, "iron", 6), i.rod((x, .42, -.18), (x, 0, -.26), .02, "iron", 6, 0)) for x in (-.68, .68)]


@module("earth_god")   # 土地公: the giant at Honglu Mountain, seated, an ingot in one hand, his staff in the other; 11 m
def earth_god(i):
    R, Gd, Sk, Bd, Hb = ((.40, .035, .025), .45, 0, None), ((.55, .33, .055), .30, .55, None), ((.58, .36, .22), .55, 0, None), ((.80, .79, .75), .8, 0, None), ((.018, .018, .024), .45, 0, None)
    i.lathe([(2.55, 0), (2.70, .25), (2.55, .55), (2.45, .60)], Gd, (0, 0, -.2), seg=28); i.box(5.6, 2.4, 3.0, ((.20, .055, .03), .6, 0, None), (0, 1.6, -1.2), bevel=.12, segs=2); i.box(6.2, 4.6, .5, ((.20, .055, .03), .6, 0, None), (0, 3.2, -2.55), bevel=.15, segs=2); [i.blob(.9, .9, .9, Gd, (s * 3.0, 5.6, -2.5), nu=14, nv=9) for s in (-1, 1)]
    # the robe: seat and knees, the skirts falling to the boots, the round belly
    i.blob(4.9, 2.6, 3.8, R, (0, 2.7, .1), p=2.8, rough=.05, seed=2, nu=28, nv=14); [i.blob(2.2, 2.1, 2.6, R, (s * 1.20, 2.75, 1.45), p=2.4, rough=.04, seed=5 + s, nu=20, nv=12) for s in (-1, 1)]; [i.lathe([(1.12, .55), (1.05, 1.2), (.95, 2.0), (.92, 2.8)], R, (s * 1.20, 0, 1.85), seg=18) for s in (-1, 1)]; [i.blob(1.0, .62, 1.7, Hb, (s * 1.20, .62, 2.55), p=2.6, nu=16, nv=9) for s in (-1, 1)]; [i.lathe([(1.14, .54), (1.17, .70), (1.12, .86)], Gd, (s * 1.20, 0, 1.85), seg=18) for s in (-1, 1)]
    i.blob(4.2, 4.6, 3.3, R, (0, 5.0, -.25), p=2.3, rough=.04, seed=8, nu=28, nv=18); i.blob(2.5, 2.3, 1.2, R, (0, 4.5, 1.05), p=2.1, nu=20, nv=12); i.tube([(math.cos(a) * 2.02, 3.95 + .10 * math.sin(a * 2), -.15 + math.sin(a) * 1.62) for a in np.linspace(0, 2 * math.pi, 25)], .17, Gd, 7); i.box(1.0, .8, .16, ((.05, .30, .22), .25, .2, None), (0, 3.95, 1.62), (0, 0, 0), .08, 2)
    i.box(.95, 1.9, .10, Gd, (0, 2.75, 2.62), (-6, 0, 0), .04, 1); i.round("god_disc", .72, 170, lambda p: (p.disc(85, 85, 84, (.92, .70, .22)), p.disc(85, 85, 74, (.70, .07, .05)), p.text("福", 85, 86, 110, (.95, .76, .28), font="SignBrush")), (0, 5.05, 1.70), (0, 0, 0), .4, .2); [i.round("god_cloud", .40, 90, lambda p: (p.disc(45, 45, 44, (.92, .70, .22)), p.disc(45, 45, 36, (.10, .35, .42)), p.disc(45, 45, 20, (.92, .70, .22))), (s * 1.20, 3.3, 2.84), (-12, 0, 0), .4, .2) for s in (-1, 1)]
    # sleeves and hands: the ingot in his left, the staff in his right
    for s in (-1, 1): i.blob(1.5, 2.6, 1.7, R, (s * 2.05, 5.5, -.05), (0, 0, s * 16), 2.3, .03, 3, 18, 12); i.blob(1.35, 1.35, 2.5, R, (s * 1.95, 4.15, 1.05), (14, s * -22, 0), 2.3, .04, 4, 18, 12); i.lathe([(.62, 0), (.74, .18), (.70, .30)], Gd, (s * 1.60, 4.05, 2.15), (90 - 8, s * -22, 0), 18); i.blob(.66, .52, .78, Sk, (s * 1.50, 4.15, 2.62), p=2.4, nu=14, nv=9); [i.rod((s * 1.50 - .22 + k * .145, 4.18, 2.88), (s * 1.50 - .20 + k * .135, 4.10, 3.12), .085, Sk, 7, .02) for k in range(4)]
    i.blob(1.30, .46, .62, Gd, (1.50, 4.62, 2.72), p=2.6, nu=18, nv=9); [i.blob(.42, .50, .56, Gd, (1.50 + s * .52, 4.82, 2.72), (0, 0, s * -28), nu=12, nv=8) for s in (-1, 1)]; i.blob(.60, .52, .54, Gd, (1.50, 4.92, 2.72), nu=14, nv=9)
    i.tube([(-1.55, .62, 3.0), (-1.52, 3.5, 2.92), (-1.55, 5.6, 2.88), (-1.50, 7.0, 2.84), (-1.75, 7.55, 2.84), (-2.10, 7.42, 2.84), (-2.02, 7.05, 2.84)], .13, ((.17, .075, .03), .55, 0, None), 9); i.blob(.42, .55, .42, ((.17, .075, .03), .55, 0, None), (-1.50, 6.3, 2.86), rough=.05, nu=10, nv=8); i.lathe([(.05, 0), (.17, -.12), (.10, -.32), (.19, -.45), (.14, -.68), (0, -.72)], ((.35, .20, .05), .5, 0, None), (-2.02, 7.0, 2.84), seg=12)
    # the head: kind and round, brows, beard to the belly, the official's hat
    i.blob(2.05, 2.15, 1.95, Sk, (0, 8.15, .22), p=2.2, nu=26, nv=18, smooth=80); [i.blob(.46, .74, .30, Sk, (s * 1.05, 8.05, .12), nu=12, nv=9) for s in (-1, 1)]; [i.blob(.34, .30, .30, Sk, (s * 1.08, 7.74, .16), nu=10, nv=7) for s in (-1, 1)]; [i.blob(.62, .46, .34, ((.62, .30, .20), .6, 0, None), (s * .52, 7.95, 1.02), nu=14, nv=9) for s in (-1, 1)]; i.blob(.40, .42, .42, Sk, (0, 8.12, 1.22), p=2.3, nu=14, nv=9)
    for s in (-1, 1): i.arc(.21, 15, 165, .045, Hb, (s * .44, 8.30, 1.115), n=11, seg=6); i.tube([(s * .18, 8.62, 1.14), (s * .46, 8.74, 1.10), (s * .80, 8.60, .92), (s * .98, 8.18, .80)], .10, Bd, 7, flat=.7); i.tube([(s * .06, 7.76, 1.30), (s * .40, 7.72, 1.18), (s * .72, 7.38, 1.06), (s * .78, 6.95, 1.12)], .12, Bd, 7, flat=.7)
    i.arc(.26, 200, 340, .035, ((.42, .05, .04), .5, 0, None), (0, 7.68, 1.16), n=9, seg=5); i.blob(1.55, 2.5, .72, Bd, (0, 6.55, 1.18), (-7, 0, 0), 2.1, .03, 6, 20, 14); [i.tube([(x, 7.45, 1.28), (x * .92, 6.6, 1.58), (x * .55, 5.55 + abs(x) * .5, 1.62)], .085, Bd, 6) for x in np.linspace(-.60, .60, 7)]
    i.lathe([(1.03, 0), (1.06, .10), (1.05, .72), (.98, .92), (0, 1.0)], Hb, (0, 8.92, .12), (-6, 0, 0), 26, smooth=50); i.blob(1.75, 1.25, 1.1, Hb, (0, 10.0, -.32), p=2.6, nu=20, nv=12); i.lathe([(1.075, .02), (1.09, .16), (1.075, .30)], Gd, (0, 8.92, .12), (-6, 0, 0), 26); i.box(.42, .52, .12, Gd, (0, 9.42, 1.16), (-6, 0, 0), .05, 1); i.blob(.24, .30, .14, ((.05, .30, .22), .2, .2, None), (0, 9.42, 1.24), nu=10, nv=7)
    for s in (-1, 1): i.tube([(s * .9, 9.45, -.4), (s * 1.8, 9.60, -.42), (s * 2.7, 9.50, -.40), (s * 3.1, 9.38, -.38)], .16, Hb, 7, flat=.45); i.blob(.7, .42, .10, Gd, (s * 2.95, 9.42, -.36), nu=12, nv=7)


# ================================================================ works and yards
def _corr(i, w, h, d, mat, n, face, y0=.16):
    """Pressed ribs over a box's side: face z (w wide) or x (d wide)."""
    for k in range(n):
        for s in (-1, 1):
            if face == "z": i.box(w / n * .52, h - .30, .045, mat, (-w / 2 + w * (k + .5) / n, y0 + (h - .30) / 2, s * (d / 2 - .012)), bevel=.008, segs=1)
            elif s < 0: i.box(.045, h - .30, d / n * .52, mat, (-w / 2 + .012, y0 + (h - .30) / 2, -d / 2 + d * (k + .5) / n), bevel=.008, segs=1)


def container(i, L, code):
    """A shipping container, its doors at +x; own colour."""
    h, d = 2.59, 2.44; i.box(L - .06, h - .10, d - .10, "tint_metal", (0, h / 2, 0), bevel=0); _corr(i, L - .30, h, d, "tint_metal", int(L / (1.5 if FAR(i) else .56)), "z")
    if FAR(i): [i.box(L, .14, d, "tint_metal", (0, y, 0), bevel=0) for y in (.08, h - .07)]; i.box(.06, h - .3, d - .1, "tint_metal", (L / 2 - .03, h / 2, 0), bevel=0); i.sticker("line_" + code, 2.2, .52, 260, None, (-L * .5 + 1.9, 1.75, d / 2 + .013), (0, 0, 0), .6); return; _corr(i, L, h, d - .3, "tint_metal", 5, "x")
    for sx in (-1, 1):
        for sz in (-1, 1): i.box(.16, h, .16, "tint_metal", (sx * (L / 2 - .08), h / 2, sz * (d / 2 - .08)), bevel=.01, segs=1); [i.box(.19, .13, .18, "tint_dark", (sx * (L / 2 - .085), y, sz * (d / 2 - .085)), bevel=.01, segs=1) for y in (.065, h - .065)]
    for y in (.08, h - .06):
        for sz in (-1, 1): i.box(L, .14, .10, "tint_metal", (0, y, sz * (d / 2 - .05)), bevel=0)
        i.box(.10, .14, d, "tint_metal", (L / 2 - .05, y, 0), bevel=0)
    for s in (-1, 1): i.box(.05, h - .34, 1.08, "tint_metal", (L / 2 - .02, h / 2, s * .56), bevel=.008, segs=1); [(i.rod((L / 2 + .025, .14, s * z), (L / 2 + .025, h - .14, s * z), .018, "zinc", 6, 0), i.box(.03, .04, .22, "zinc", (L / 2 + .03, 1.05, s * (z - .09)), bevel=0), [i.box(.03, .07, .07, "zinc", (L / 2 + .015, y, s * z), bevel=0) for y in (.4, 1.3, 2.2)]) for z in (.30, .82)]; [i.box(.03, .10, .05, "tint_dark", (L / 2 + .01, y, s * 1.12), bevel=0) for y in (.3, 1.0, 1.7, 2.3)]
    i.sticker("cont_" + code, .62, .34, 150, lambda p: (p.fill((.93, .93, .90)), p.text(code + "U", 40, 20, 24, K), p.text("482 193 7", 75, 48, 22, K), p.text("22G1", 120, 20, 16, K)), (L / 2 + .012, 2.10, -.56), (0, 90, 0), .6)
    for s in (1, -1): i.sticker("line_" + code, 2.2, .52, 260, lambda p: (p.fill((.93, .93, .90)), p.rect(5, 6, 42, 50, (.10, .28, .55)), p.text({"HFL": "海峰航運", "TLM": "東浪海運"}[code], 150, 24, 36, (.10, .22, .45), font="SignRound"), p.text({"HFL": "HAI FENG LINE", "TLM": "TUNG LANG MARINE"}[code], 150, 50, 14, (.10, .22, .45))), (-L * .5 + 1.9, 1.75, s * (d / 2 + .013)), (0, 0 if s > 0 else 180, 0), .6)


@module("container_open")   # a 20-foot one with its doors open at +x: one walks in; ribbed inside too, a plywood floor
def container_open(i):
    L, h, d, m = 6.06, 2.59, 2.44, "tint_metal"; n = 22 if not FAR(i) else 7; T = .035
    for s in (-1, 1):
        i.box(L - .16, h - .22, .012, m, (0, h / 2, s * (d / 2 - .07)), bevel=0)
        for k in range(n): x = -L / 2 + .14 + (L - .28) * (k + .5) / n; w = (L - .28) / n; [i.box(w * .46, h - .26, T, m, (x + e * w * .25, h / 2, s * (d / 2 - .07 + e * T * .5)), bevel=0) for e in (-1, 1)]
        for y in (.08, h - .06): i.box(L, .14, .10, m, (0, y, s * (d / 2 - .05)), bevel=0)
        for x in (-1, 1): i.box(.16, h, .16, m, (x * (L / 2 - .08), h / 2, s * (d / 2 - .08)), bevel=.01, segs=1); [i.box(.19, .13, .18, "tint_dark", (x * (L / 2 - .085), y, s * (d / 2 - .085)), bevel=.01, segs=1) for y in (.065, h - .065)]
        i.sticker("line_TLM", 2.2, .52, 260, None, (-L * .5 + 1.9, 1.75, s * (d / 2 + .013)), (0, 0 if s > 0 else 180, 0), .6)
        i.at(L / 2 + .02, 0, s * (d / 2 - .02), 0, s * -62 + (0 if s > 0 else 0), 0); q = s * -1; i.box(.05, h - .34, 1.12, m, (0, h / 2, q * .56), bevel=.008, segs=1); [(i.rod((.045, .14, q * z), (.045, h - .14, q * z), .018, "zinc", 6, 0), i.box(.03, .04, .22, "zinc", (.05, 1.05, q * (z - .09)), bevel=0), [i.box(.03, .07, .07, "zinc", (.035, y, q * z), bevel=0) for y in (.4, 1.3, 2.2)]) for z in (.30, .82)]; i.box(.02, h - .30, .04, "rubber", (-.03, h / 2, q * 1.10), bevel=0); i.at()
    nr = n; [i.box((L - .2) / nr * .46, .02, d - .22, m, (-L / 2 + .10 + (L - .2) * (k + .5) / nr, h - .05 + (.012 if k % 2 else 0), 0), bevel=0) for k in range(nr)]; i.box(L - .1, .02, d - .12, m, (0, h - .07, 0), bevel=0)
    i.box(.012, h - .22, d - .16, m, (-L / 2 + .07, h / 2, 0), bevel=0); [i.box(T, h - .26, .13, m, (-L / 2 + .07 + (T if k % 2 else -T) * .5, h / 2, -d / 2 + .22 + k * .165), bevel=0) for k in range(13 if not FAR(i) else 4)]
    for z in (-.78, 0, .78): i.box(L - .22, .028, .77, "ply", (0, .135, z), bevel=0)
    i.box(L - .1, .10, d - .2, "tint_dark", (0, .07, 0), bevel=0); i.box(.10, .14, d, m, (L / 2 - .05, h - .06, 0), bevel=0); i.box(.10, .13, d, m, (L / 2 - .05, .07, 0), bevel=0)


@module("container_40")
def container_40(i): container(i, 12.19, "HFL")


@module("container_20")
def container_20(i): container(i, 6.06, "TLM")


@module("pallet")   # a pallet of cartons in film, 1.2 x 1.0, 1.1 high
def pallet(i):
    [i.box(1.2, .022, .095, "wood_pale", (0, .133, -.45 + k * .15), bevel=0) for k in range(7)]; [i.box(.10, .10, 1.0, "wood_pale", (x, .062, 0), bevel=0) for x in (-.55, 0, .55)]; g = np.random.default_rng(71)
    for y in range(3):
        for x in range(3):
            for z in range(2):
                if y == 2 and x == 2 and z == 1: continue
                i.box(.375, .295, .475, "card", (-.39 + x * .39 + g.uniform(-.008, .008), .295 + y * .305, -.245 + z * .49), (0, g.uniform(-1.5, 1.5), 0), .004, 1)
                if z == 1: i.sticker("carton", .20, .14, 90, lambda p: (p.fill((.62, .48, .32)), p.text("易碎品", 45, 18, 24, (.70, .10, .08)), p.text("向上 ↑", 45, 46, 18, (.18, .13, .10))), (-.39 + x * .39, .30 + y * .305, .486), (0, 0, 0), .9)


@module("rack_bay")   # one bay of a warehouse's pallet rack, 2.7 m, 6 m high, 1.1 deep: uprights at its left end, three beams high
def rack_bay(i):
    for z in (-.55, .55): bar(i, (-1.35, 0, z), (-1.35, 6.0, z), .085, "blue"); i.box(.14, .012, .14, "blue", (-1.35, .006, z), bevel=0)
    for k in range(6): bar(i, (-1.35, .3 + k * .95, -.55), (-1.35, 1.2 + k * .95, .55), .03, "blue") if k % 2 == 0 else bar(i, (-1.35, .3 + k * .95, .55), (-1.35, 1.2 + k * .95, -.55), .03, "blue")
    for y in (1.6, 3.2, 4.8): [i.box(2.62, .11, .05, "orange", (0, y, z), bevel=0) for z in (-.55, .55)]; [i.box(.04, .03, 1.05, "zinc", (x, y + .03, 0), bevel=0) for x in (-.8, 0, .8)]


@module("drum")   # an oil drum (own colour)
def drum(i): i.lathe([(.285, 0), (.292, .015), (.285, .03), (.285, .28), (.297, .30), (.285, .32), (.285, .57), (.297, .59), (.285, .61), (.285, .86), (.292, .875), (.285, .89), (.272, .885), (.272, .865), (0, .865)], "tint_metal", seg=20); i.cyl(.032, .02, "zinc", (.17, .875, 0), seg=10, bevel=0); i.cyl(.020, .02, "zinc", (-.18, .875, .04), seg=8, bevel=0); i.wrap("drum_lbl", .2865, .26, 220, lambda p: (p.fill((.92, .90, .82)), p.text("液壓油", 60, 32, 34, K), p.text("HYDRAULIC OIL", 60, 58, 13, K), p.text("200 L", 160, 40, 30, (.70, .10, .08))), (0, .455, 0), (0, 0, 0), -50, 50, .6)


@module("tyres")   # five tyres in a pile
def tyres(i): [i.lathe([(.20, -.10), (.31, -.105), (.335, -.06), (.335, .06), (.31, .105), (.20, .10), (.185, .05), (.185, -.05), (.20, -.10)], "tyre", (dx, .105 + k * .205, dz), (3 * dx * 10, k * 40, 0), 22) for k, (dx, dz) in enumerate(((0, 0), (.02, -.02), (-.02, .01), (.015, .02), (-.01, -.015)))]


@module("forklift")   # facing +x: forks, mast, guard, counterweight
def forklift(i):
    Y = "yellow"; i.box(1.35, .62, .98, Y, (-.12, .56, 0), bevel=.05, segs=2); i.slab([(-.50, .30), (.50, .30), (.50, .98), (.30, 1.12), (-.30, 1.12), (-.50, .98)], .50, Y, c=(-.98, 0, 0), bevel=.05, segs=2); i.box(.62, .10, .56, "black", (-.42, 1.00, 0), bevel=.03, segs=2); i.box(.12, .52, .52, "black", (-.74, 1.26, 0), (0, 0, 8), .04, 2); i.box(.26, .56, .80, Y, (.50, 1.00, 0), (0, 0, 10), .03, 2); i.rod((.42, 1.28, .0), (.18, 1.52, 0), .02, "black", 7, 0); i.arc(.17, 0, 360, .016, "black", (.16, 1.54, 0), (60, 90, 0), 19, 6); [i.rod((.50, 1.25, .18 + k * .07), (.46, 1.45, .18 + k * .07), .009, "black", 5, 0) for k in range(3)]
    for sz in (-1, 1): i.tube([(.62, 1.05, sz * .46), (.36, 2.12, sz * .46), (-.86, 2.12, sz * .46), (-1.02, 1.05, sz * .40)], .032, "black", 6); i.cyl(.32, .22, "tyre", (.52, .32, sz * .48), (90, 0, 0), 20, .02); i.cyl(.17, .235, "zinc", (.52, .32, sz * .48), (90, 0, 0), 12, 0); i.cyl(.25, .18, "tyre", (-.86, .25, sz * .42), (90, 0, 0), 18, .02); i.cyl(.12, .195, "zinc", (-.86, .25, sz * .42), (90, 0, 0), 12, 0); bar(i, (.98, .08, sz * .36), (.98, 2.75, sz * .36), .11, "steel_dark"); bar(i, (1.02, .08, sz * .28), (1.02, 2.60, sz * .28), .07, "steel_dark"); i.box(1.10, .05, .12, "steel_dark", (1.66, .10, sz * .26), bevel=.01, segs=1); i.box(.05, .55, .12, "steel_dark", (1.12, .36, sz * .26), bevel=.01, segs=1)
    [i.box(1.24, .03, .04, "black", (-.25, 2.13, z), bevel=0) for z in np.linspace(-.40, .40, 7)]; [i.box(.05, .08, .80, "steel_dark", (1.08, y, 0), bevel=0) for y in (.22, .55, 1.5, 2.7)]; i.rod((.95, .15, 0), (.95, 2.3, 0), .045, "steel", 9, 0); i.cyl(.06, .10, "orange", (-.70, 2.20, .30), seg=12, bevel=0); i.sticker("fork_no", .40, .20, 90, lambda p: (p.fill((.96, .74, .10)), p.text("限重 2.5T", 45, 22, 20, K)), (-.10, .62, .4925), (0, 0, 0), .5)


@module("engine")   # a diesel engine on its stand
def engine(i): i.box(.95, .08, .70, "black", (0, .10, 0), bevel=0); [bar(i, (sx * .40, .1, sz * .28), (sx * .40, .72, sz * .22), .06, "black") for sx in (-1, 1) for sz in (-1, 1)]; [i.cyl(.05, .04, "tyre", (sx * .42, .05, sz * .32), (90, 0, 0), 10, 0) for sx in (-1, 1) for sz in (-1, 1)]; G = ((.10, .13, .15), .5, .5, None); i.box(.80, .42, .40, G, (0, .95, 0), bevel=.03, segs=2); i.box(.76, .16, .30, G, (0, .70, 0), bevel=.03, segs=1); i.box(.78, .16, .30, G, (0, 1.24, 0), bevel=.02, segs=1); i.box(.70, .07, .24, "alu", (0, 1.35, 0), bevel=.02, segs=2); [i.cyl(.032, .06, "gold", (-.27 + k * .18, 1.41, 0), seg=8, bevel=0) for k in range(4)]; [i.tube([(-.27 + k * .18, 1.22, .15), (-.27 + k * .18, 1.20, .30), (-.20 + k * .15, 1.06, .33)], .032, "rust", 7) for k in range(4)]; i.rod((-.34, 1.05, .33), (.40, 1.05, .33), .045, "rust", 8, 0); i.cyl(.15, .04, "zinc", (.44, .92, 0), (0, 0, 90), 18, .004); i.cyl(.09, .05, "zinc", (.45, 1.18, .10), (0, 0, 90), 14, .004); i.lathe([(.25, -.03), (.25, .03), (0, .03)], "zinc", (-.44, .92, 0), (0, 0, 90), 24); i.cyl(.055, .18, "blue", (.10, .86, .26), seg=12, bevel=.005); i.tube([(.2, 1.3, -.15), (.3, 1.2, -.3), (.1, 1.0, -.32), (-.2, .9, -.25)], .014, "black", 5)


@module("fuel_pump")   # a diesel pump for lorries, 中和油料
def fuel_pump(i): i.box(.92, 1.75, .52, "white", (0, .90, 0), bevel=.02, segs=2); i.box(.96, .06, .56, "black", (0, .03, 0), bevel=0); i.box(.94, .22, .54, "red", (0, 1.70, 0), bevel=.01, segs=1); [(i.sticker("pump_face", .76, .58, 210, lambda p: (p.fill((.10, .11, .12)), p.rect(12, 12, 186, 60, (.05, .10, .06)), p.text("0 0 0 0.0", 105, 42, 40, (.30, .85, .35)), p.rect(12, 82, 90, 34, (.05, .10, .06)), p.text("27.4", 57, 99, 26, (.30, .85, .35)), p.text("公升", 130, 99, 22, W), p.text("柴油 DIESEL", 105, 142, 28, (.95, .78, .15))), (0, 1.26, s * .262), (0, 0 if s > 0 else 180, 0), .4)) for s in (1, -1)]; i.box(.14, .30, .16, "black", (.53, 1.0, 0), bevel=.01, segs=1); i.tube([(.53, 1.05, .06), (.62, .75, .12), (.60, .30, .16), (.52, .16, .10), (.47, .45, .02), (.47, .85, 0)], .022, "black", 7); i.box(.05, .16, .06, "red", (.60, 1.08, .02), (0, 0, 20), .01, 1)


@module("guard_booth")   # a guard's hut of sheet and aluminium windows, 2.4 x 2.4
def guard_booth(i):
    i.box(2.4, .12, 2.4, "conc", (0, .06, 0), bevel=0); [i.box(2.3 if ax else .06, .92, .06 if ax else 2.3, "acwhite", (0 if ax else s * 1.14, .58, s * 1.14 if ax else 0), bevel=0) for ax in (0, 1) for s in (-1, 1) if not (ax == 0 and s == 1)]; i.box(.06, .92, 1.35, "acwhite", (1.14, .58, -.47), bevel=0); i.box(.05, 2.05, .85, "frame", (1.14, 1.14, .68), bevel=0); i.box(.06, 1.0, .62, "pane", (1.145, 1.62, .68), bevel=0)
    for s in (-1, 1): i.at(0, 1.04, s * 1.14, 0); sash(i, 2.2, 1.10, 0, "frame", [("pane", None), ("pane2", None), ("pane", None)]); i.at()
    i.at(-1.14, 1.04, 0, 90) if False else None; i.box(.012, 1.08, 2.18, "pane", (-1.14, 1.58, 0), bevel=0); [bar(i, (-1.14, 1.04, z), (-1.14, 2.14, z), .05, "frame") for z in (-1.1, 0, 1.1)]; [i.box(.09, 2.3, .09, "frame", (sx * 1.14, 1.2, sz * 1.14), bevel=0) for sx in (-1, 1) for sz in (-1, 1)]; i.box(2.9, .14, 2.9, "blue", (0, 2.42, 0), bevel=.02, segs=1); i.sticker("booth", 1.1, .22, 200, lambda p: (p.fill((.93, .92, .88)), p.text("警 衛 室", 100, 20, 28, (.10, .20, .45))), (0, 2.25, 1.19), (0, 0, 0), .5); i.box(1.2, .04, .5, "wood_pale", (0, .95, -.80), bevel=0); i.box(.3, .24, .03, "black", (.2, 1.12, -.85), bevel=0)


@module("boom")   # the barrier's box and its arm, up
def boom(i): i.box(.38, 1.05, .34, "yellow", (0, .53, 0), bevel=.02, segs=1); i.box(.42, .05, .38, "black", (0, 1.08, 0), bevel=0); [i.box(.09, .50, .035, "red" if k % 2 else "white", (0, 1.25 + k * .50, .20), bevel=0) for k in range(7)]; i.cyl(.05, .20, "zinc", (0, .95, .14), (90, 0, 0), 12, 0)


@module("scrap_heap")   # crushed bodies, pipes, sheets, white goods, 4 x 3.4, 2.4 high
def scrap_heap(i):
    g = np.random.default_rng(83); ms = ("rust", "zinc", "tint_metal", "rust", "black", "acwhite", "blue", "red", "rust")
    for k in range(46): t = k / 46; q = 1 - t * .72; a = g.uniform(0, 6.28); r = math.sqrt(g.random()); i.box(g.uniform(.5, 1.6) * (1 - t * .3), g.uniform(.10, .42), g.uniform(.4, 1.1) * (1 - t * .3), ms[int(g.integers(0, 9))], (math.cos(a) * r * 1.55 * q, .15 + t * 1.95, math.sin(a) * r * 1.30 * q), (g.uniform(-24, 24), g.uniform(0, 180), g.uniform(-24, 24)), .012, 1)
    for k in range(12): a = g.uniform(0, 6.28); p = np.array((math.cos(a) * g.uniform(.3, 1.4), g.uniform(.4, 1.8), math.sin(a) * g.uniform(.3, 1.2))); d = g.normal(0, 1, 3); d[1] = abs(d[1]) * .5; d /= np.linalg.norm(d); i.rod(tuple(p), tuple(p + d * g.uniform(.6, 1.5)), g.uniform(.02, .045), "rust", 7, 0)
    [i.lathe([(.20, -.10), (.31, -.105), (.335, 0), (.31, .105), (.20, .10), (.185, 0), (.20, -.10)], "tyre", (x, y, z), (a, 20, 10), 18) for x, y, z, a in ((1.6, .20, 1.1, 10), (-1.5, .9, .7, 60), (.3, 2.1, -.2, 25))]


# ================================================================ what people dropped (the outbreak's litter, route_dressing.gd)
@module("litter_bag")   # a black rubbish bag, tied
def litter_bag(i): i.blob(.56, .46, .50, ((.014, .015, .016), .32, 0, None), (0, .21, 0), rough=.035, seed=4, nu=14, nv=9, p=2.4); i.blob(.12, .16, .10, ((.014, .015, .016), .32, 0, None), (.02, .46, 0), (0, 0, 14), rough=.02, seed=2, nu=8, nv=6)


@module("litter_case")   # a suitcase burst open, clothes out of it
def litter_case(i):
    i.box(.74, .16, .48, "tint_plastic", (0, .08, 0), bevel=.035, segs=2); i.box(.68, .02, .42, "inside", (0, .155, 0), bevel=0); i.box(.74, .13, .48, "tint_plastic", (0, .30, -.37), (68, 0, 0), .035, 2); i.box(.68, .012, .42, "cloth_white", (0, .325, -.305), (68, 0, 0), 0)
    for sx, sy, sz, m, x, y, z, a, s in ((.34, .10, .28, "blue", -.14, .19, .02, 20, 3), (.30, .09, .30, "vermil", .17, .19, .05, -30, 5), (.26, .07, .22, "cloth_white", .02, .22, .12, 60, 7), (.52, .05, .36, "teal", .22, .025, .44, 15, 9), (.38, .04, .30, "yellow", -.32, .02, .48, 70, 11)): i.blob(sx, sy, sz, m, (x, y, z), (0, a, 0), 2.4, .018, s, 11, 6)
    i.rod((-.10, .10, .245), (.10, .10, .245), .010, "black", 6, 0); [i.cyl(.03, .02, "black", (sx * .3, .04, -.20), (0, 0, 90), 8, 0) for sx in (-1, 1)]; i.box(.10, .012, .24, "black", (-.48, .012, .22), (0, 24, 0), .004, 1); i.box(.10, .012, .24, "black", (.52, .012, .12), (0, -50, 0), .004, 1)


@module("litter_box")   # a delivery carton, open and kicked in
def litter_box(i): c = "card"; i.box(.46, .02, .36, c, (0, .01, 0), bevel=0); [i.box(.46, .30, .012, c, (0, .15, s * .175), (s * 5, 0, 0), 0) for s in (-1, 1)]; [i.box(.012, .30, .35, c, (s * .225, .15, 0), (0, 0, s * -7), 0) for s in (-1, 1)]; i.box(.46, .17, .010, c, (0, .325, .255), (64, 0, 0), 0); i.box(.46, .17, .010, c, (0, .27, -.255), (118, 0, 0), 0); i.box(.17, .010, .34, c, (.30, .33, 0), (0, 0, -24), 0); i.sticker("parcel", .18, .12, 80, lambda p: (p.fill((.93, .93, .90)), p.text("宅配", 26, 18, 20, RED), p.text("新北市中和區", 40, 40, 10, K)), (.08, .17, .1905), (5, 0, 0), .8); i.blob(.20, .06, .16, "white", (-.38, .03, .26), rough=.02, seed=3, nu=8, nv=5)


@module("litter_paper")   # notices, a mask, a cup, a receipt
def litter_paper(i):
    for k, (x, z, a, key, w, h, draw) in enumerate(((-.16, .05, 24, "flyer1", .21, .297, lambda p: (p.fill((.95, .94, .88)), p.rect(6, 8, 78, 20, (.78, .10, .08)), p.text("緊急疏散通知", 45, 18, 12, W), [p.rect(8, 36 + j * 9, 74 - (j % 3) * 12, 3, (.35, .35, .35)) for j in range(9)])), (.20, -.10, -40, "flyer2", .21, .297, lambda p: (p.fill((.96, .90, .55)), p.text("尋人", 45, 20, 28, RED), p.rect(22, 40, 46, 48, (.45, .42, .38)), p.text("0912", 45, 106, 14, K))), (.05, .28, 80, "flyer3", .148, .21, lambda p: (p.fill((.93, .93, .92)), [p.rect(8, 10 + j * 10, 70 - (j % 4) * 14, 4, (.4, .4, .42)) for j in range(10)])))): i.sticker(key, w, h, 90, draw, (x, .006 + k * .003, z), (-88, a, 0), .9, both=True)
    i.box(.16, .008, .09, "teal", (-.20, .012, -.26), (0, 30, 3), 0); [i.tube([(-.20 + s * .07, .012, -.26), (-.20 + s * .14, .012, -.22), (-.20 + s * .08, .012, -.19)], .002, "white", 3) for s in (-1, 1)]; i.lathe([(.030, -.06), (.042, .06), (.040, .06), (.028, -.055)], "white", (.30, .042, .20), (90, 40, 0), 12); i.rod((.33, .045, .23), (.42, .05, .32), .004, "red", 5, 0)
