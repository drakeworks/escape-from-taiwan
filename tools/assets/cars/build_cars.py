"""The game's cars (WP-202): python3 tools/assets/cars/build_cars.py assets/vehicles [types...]. Each type: <type>.gltf + .bin and its
three pictures; then `bash tools/build/import_project.sh`, tools/assets/cars/set_imports.py, and import again. (bpy for the far car.)"""
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from car_lib import *

GLASS = dict(col=(.018, .022, .026), rough=.06, metal=0, h=.38)
TRIM = dict(col=(.02, .02, .022), rough=.55, metal=0)
SEAM = {}
LAMP = (.62, .64, .67)


def zeta(s, z, x):
    """Where, at x, the top's line that crosses the middle at z runs."""
    q = z
    for _ in range(12): q = z - float(s.shift(x, q))
    return q


def pane(s, a, b, inset=.055, n=26):
    """A screen between the top's lines a (its foot) and b (its head), in the top view: (z, x) for x >= 0 and mirrored."""
    R = []
    for t in np.linspace(0, 1, n):
        z = a + (b - a) * t; x = .6
        for _ in range(14):
            q = zeta(s, z, x); y = float(s.ytop(z)); x = max(s.side(np.clip(q, s.z0, s.z1))[1] - s.lean * max(y - float(s.belt(q)), 0) - inset, .1)
        R.append((x, z))
    out = [(zeta(s, z, x), x) for x, z in R]
    top = [(zeta(s, b, x), x) for x in np.linspace(R[-1][0], -R[-1][0], 14)]
    bot = [(zeta(s, a, x), x) for x in np.linspace(-R[0][0], R[0][0], 14)]
    return out + top + [(z, -x) for z, x in out[::-1]] + bot


def screens(p, s):
    for a, b, wip in ((s.cowl, s.header, True), (s.back0, s.back1, False)):
        if not wip and s.rear_face: continue        # a hatch's glass is the rear view's
        P = pane(s, a, b, .035); p.poly(1, P, (.012, .012, .013), rough=.35, h=.42, own=True)
        P = pane(s, a + (b - a) * .05, b - (b - a) * .06, .075); p.poly(1, P, **GLASS)
        if wip:                         # wipers and the cowl's black grille
            for x0, x1 in ((-.62, -.02), (.02, .60)):
                p.line(1, [(zeta(s, a + (b - a) * .02, x0), x0), (zeta(s, a + (b - a) * .13, x1), x1)], width=.022, col=(.02, .02, .02), h=.8)
        else:                           # heating wires
            for t in np.linspace(.2, .85, 8):
                z = a + (b - a) * t; p.line(1, [(zeta(s, z, x), x) for x in np.linspace(-.48, .48, 9)], col=(.10, .07, .05), width=.003, rough=.3, h=None, alpha=.8)


def screens_face(p, s):
    """The upright screens of a van in the front and rear views (and the same in the top view, where its edge rolls over)."""
    f = s.wind; b = s.rear_win
    for q, k in ((f, 2), (b, 3)):
        if q is None: continue
        y0, y1, x0, x1 = q; P = [(-x0, y0), (-x0 * 1.0, y0 + .03), (-x1, y1 - .03), (-x1 + .04, y1), (x1 - .04, y1), (x1, y1 - .03), (x0, y0 + .03), (x0, y0)]
        P2 = [(x * .955, (y - (y0 + y1) / 2) * .9 + (y0 + y1) / 2) for x, y in P]
        p.poly(k, P, (.012, .012, .013), rough=.35, h=.42, own=True); p.poly(k, P2, **GLASS)
        if k == 2:
            for a, c in ((-.55, .05), (.1, .68)): p.line(k, [(a, y0 + .015), (c, y0 + .10)], width=.018, h=.8)


def side_windows(p, s, posts, seats=False, back_black=False):
    """The side glass under the roof's edge, cut by the posts [(z, width)]; the last bay may be painted over."""
    Z = np.linspace(s.win0, s.win1, 160); ye = np.array([s.roof_edge(z)[1] for z in Z]); d = np.gradient(ye, Z)
    def band(off, foot):
        top = ye - off * np.sqrt(1 + d * d); bot = s.belt(Z) + foot; k = top > bot + .02
        return Z[k], top[k], bot[k]
    z, t, b = band(.028, -.002)
    if len(z) < 3: return
    p.poly(0, list(zip(z, t)) + list(zip(z[::-1], b[::-1])), (.014, .014, .015), rough=.4, h=.42, own=True)
    z, t, b = band(.052, .034); cuts = [z[0] - 1] + [c for c, _ in posts] + [z[-1] + 1]; wd = [0] + [w for _, w in posts] + [0]
    for i in range(len(cuts) - 1):
        a, c = cuts[i] + wd[i] / 2, cuts[i + 1] - wd[i + 1] / 2; k = (z >= a) & (z <= c)
        if k.sum() < 3: continue
        P = list(zip(z[k], t[k])) + list(zip(z[k][::-1], b[k][::-1])); p.poly(0, P, **GLASS)
        if seats and c - a > .4:
            m = max(a, z[k][0]) * .55 + min(c, z[k][-1]) * .45; y = float(s.belt(m))
            for q, hh in ((m - .1, .30),):
                p.poly(0, [(q - .11, y + .034), (q - .15, y + hh * .72), (q - .13, y + hh), (q - .02, y + hh), (q + .01, y + hh * .7), (q + .05, y + .034)], (.045, .047, .05), rough=.09, h=None, alpha=.9)
    for c, w in posts:                   # the posts between the panes
        t_, b_ = float(np.interp(c, z, t)), float(np.interp(c, z, b))
        if t_ > b_: p.poly(0, [(c - w / 2 + .008, b_), (c + w / 2 - .008, b_), (c + w / 2 - .008, t_), (c - w / 2 + .008, t_)], (.05, .05, .055), rough=.35, h=.55); p.line(0, [(c, b_), (c, t_)], col=(.01, .01, .01), h=.2)
    p.line(0, list(zip(z, s.belt(z) + .018)), col=(.02, .02, .02) if not s.__dict__.get("bright") else (.5, .51, .53), width=.014, rough=.3, metal=0 if not s.__dict__.get("bright") else .8, h=.75)


def seams(p, s, front, mid, rear, handles=((0, .0),), low=None):
    """The doors' lines and handles in the side view."""
    y0 = s.sill + .10; b = lambda z: float(s.belt(z))
    A = s.R + s.arch + .035
    f = [(front - .02, b(front) + .01), (front + .02, b(front) - .12), (front + .02, .55), (front - .03, y0)]
    p.line(0, f); p.line(0, [(mid, b(mid) + .01), (mid, y0)]); p.line(0, [(front - .03, y0), (mid, y0)])
    if rear is not None:
        a = [(s.zr + A * math.cos(t), s.R + A * math.sin(t)) for t in np.linspace(.35, 1.45, 9)]
        q = [(max(z, rear if y > .62 else -9), y) for z, y in a]
        p.line(0, [(mid, y0), (q[0][0] + .05, y0)] + q + [(rear, b(rear) - .14), (rear - .02, b(rear) + .01)])
    for z in handles:
        y = b(z) - .115; p.poly(0, [(z - .115, y - .026), (z + .115, y - .026), (z + .115, y + .026), (z - .115, y + .026)], (.10, .10, .10), rough=.6, h=.3, alpha=.75)
        p.poly(0, [(z - .105, y - .002), (z + .105, y - .002), (z + .10, y + .024), (z - .10, y + .024)], (.82, .82, .82), paint=1, rough=.28, h=.92)
    p.poly(0, [(s.z0, 0), (s.z1, 0), (s.z1, s.sill + .055), (s.z0, s.sill + .055)], **TRIM, h=.45)
    p.line(0, [(front - .1, s.sill + .16), (s.zr + A + .06, s.sill + .16)], col=(.4, .4, .4), width=.012, paint=1, h=.62, alpha=.5)


def bonnet(p, s, wide=.62, tail=None):
    for q in (1, -1):
        z = np.linspace(s.cowl + .02, s.z1 - .16, 14); x = wide + .07 * np.linspace(1, 0, 14) ** 1.5
        p.line(1, [(zeta(s, a, b), b * q) for a, b in zip(z, x)])
        p.line(1, [(zeta(s, a, b * .52), b * .52 * q) for a, b in zip(z[1:], x[1:])], col=(.5, .5, .5), width=.03, paint=1, rough=.32, h=.6, alpha=.35)
    p.line(1, [(zeta(s, s.z1 - .16, x), x) for x in np.linspace(-wide, wide, 12)])
    if tail:
        for q in (1, -1): p.line(1, [(zeta(s, a, tail), tail * q) for a in np.linspace(s.z0 + .05, s.back0 - .04, 8)])
        p.line(1, [(zeta(s, s.back0 - .05, x), x) for x in np.linspace(-tail, tail, 12)])


def plate(p, view, y, word, ink=(.03, .03, .03), base=(.86, .87, .86)):
    w, h = .19, .08; p.poly(view, [(-w, y - h), (w, y - h), (w, y + h), (-w, y + h)], base, rough=.4, h=.75)
    p.line(view, [(-w + .012, y - h + .012), (w - .012, y - h + .012), (w - .012, y + h - .012), (-w + .012, y + h - .012)], col=ink, width=.005, h=None, closed=True)
    p.text(view, (0, y), word, .054, ink, font="Noto Sans CJK TC")


def lamp(p, s, F, S, led=True):
    """A head lamp: its corner of the front view F [(x, y)...] and of the side view S [(z, y)...]."""
    p.both(F, 2, col=(.05, .05, .055), rough=.12, h=.3, own="lamp"); p.poly(0, S, (.05, .05, .055), rough=.12, h=.3)
    P = np.array(F); c = P.mean(0); h = (P[:, 1].max() - P[:, 1].min()) / 2; w = P[:, 0].max() - P[:, 0].min()
    for u in ((-.18, .16) if w > 3.2 * h else (0,)):
        r = h * .62; cx = c[0] + u * w
        for rr, col in ((1.18, (.35, .36, .38)), (1.0, (.10, .10, .11)), (.72, (.75, .78, .82)), (.4, (.95, .96, .98))):
            p.both([(cx + r * rr * math.cos(t), c[1] + r * rr * math.sin(t)) for t in np.linspace(0, 6.28, 20)], 2, col=col, rough=.08, metal=.3, h=None)
    if led:
        q = P[:2]
        for k in (1, -1): p.line(2, [(x * k, y + .014) for x, y in q], col=(.93, .95, .98), width=.014, rough=.1, h=None)
    z = np.array(S); p.poly(0, [(a, b) for a, b in (z - z.mean(0)) * [.35, .5] + z.mean(0) - [.06, 0]], (.75, .33, .05), rough=.15, h=None, alpha=.9)


def tail_lamp(p, R, S, split=True):
    p.both(R, 3, col=(.33, .012, .014), rough=.1, h=.72, own="lamp"); p.poly(0, S, (.33, .012, .014), rough=.1, h=.72)
    P = np.array(R); c = P.mean(0); d = P - c
    p.both([tuple(q) for q in d * .74 + c], 3, col=(.50, .03, .03), rough=.1, h=None)
    if split:
        a, b = P[:, 0].min(), P[:, 0].max(); y0, y1 = P[:, 1].min(), P[:, 1].max(); m = c[0] - (b - a) * .16; h = (y1 - y0) * .2
        p.both([(m - .045, c[1] - h), (m + .045, c[1] - h), (m + .045, c[1] + h), (m - .045, c[1] + h)], 3, col=(.75, .72, .70), rough=.12, h=None)
        m = c[0] + (b - a) * .18; p.both([(m - .05, c[1] - h), (m + .05, c[1] - h), (m + .05, c[1] + h), (m - .05, c[1] + h)], 3, col=(.72, .28, .03), rough=.12, h=None)


def grille(p, y0, y1, w0, w1, bars=5, frame=(.5, .51, .53), low=None, mesh=False):
    P = [(-w0, y0), (w0, y0), (w1, y1), (-w1, y1)]
    p.poly(2, P, (.012, .012, .013), rough=.7, h=.12)
    for t in np.linspace(0, 1, bars + 2)[1:-1]:
        w = (w0 + (w1 - w0) * t) * .97; y = y0 + (y1 - y0) * t; p.line(2, [(-w, y), (w, y)], col=(.10, .10, .11), width=.014, rough=.4, h=.6)
    if mesh:
        for x in np.linspace(-w0, w0, 26)[1:-1]: p.line(2, [(x, y0 + .01), (x * w1 / w0, y1 - .01)], col=(.09, .09, .10), width=.007, rough=.4, h=.5)
    if frame: p.line(2, P, col=frame, width=.018, rough=.25, metal=.85, h=.85, closed=True)
    if low:
        a, b, wa, wb = low; p.poly(2, [(-wa, a), (wa, a), (wb, b), (-wb, b)], (.015, .015, .016), rough=.75, h=.12)
        for y in np.linspace(a, b, 5)[1:-1]: p.line(2, [(-wa, y), (wa, y)], col=(.06, .06, .065), width=.012, h=.45)


def faces(p, s, boot=None, badge=True):
    """Bumper lines, lower lips, soft darks: front and rear."""
    for v in (2, 3):
        p.poly(v, [(-1, 0), (1, 0), (1, s.sill + .055), (-1, s.sill + .055)], **TRIM, h=.45)
    if boot:
        y0, y1, w0, w1 = boot; p.line(3, [(-w1, y1), (-w0, y0 + .04), (-w0 + .04, y0), (w0 - .04, y0), (w0, y0 + .04), (w1, y1)])
    if badge:
        for v, y in ((2, s.badge[0]), (3, s.badge[1])):
            p.poly(v, [(.055 * math.cos(t), y + .036 * math.sin(t)) for t in np.linspace(0, 6.28, 22)], (.62, .63, .65), rough=.2, metal=.9, h=.9)
            p.poly(v, [(.036 * math.cos(t), y + .021 * math.sin(t)) for t in np.linspace(0, 6.28, 22)], (.05, .05, .055), rough=.4, h=.6)
    for v in (2, 3): p.shade(v, [(-1, 0), (1, 0), (1, .36), (-1, .36)], .35, .06)
    p.shade(0, [(s.z0, 0), (s.z1, 0), (s.z1, .34), (s.z0, .34)], .35, .07)
    for c in (s.zf, s.zr):
        p.shade(0, [(c + (s.R + s.arch + .02) * math.cos(t), s.R + (s.R + s.arch + .02) * math.sin(t)) for t in np.linspace(0, 6.28, 30)], .45, .035)


def round_off(p, s):
    """The arches' edges."""
    for c in (s.zf, s.zr): p.line(0, [(c + (s.R + s.arch + .012) * math.cos(t), s.R + (s.R + s.arch + .012) * math.sin(t)) for t in np.linspace(-.3, math.pi + .3, 30)], col=(.45, .45, .45) if not s.__dict__.get("clad") else (.03, .03, .03),
                               paint=0 if s.__dict__.get("clad") else 1, width=.018 if not s.__dict__.get("clad") else .075, h=.75, alpha=.55 if not s.__dict__.get("clad") else 1, rough=.35 if not s.__dict__.get("clad") else .7)


def mirrors(m, s, z, y=None):
    w = float(s.w(z)); y = y or float(s.belt(z)) + .085
    if not s.front_face:                 # the black corner plate it stands on, over the window's foremost tip
        Z = np.linspace(z - .07, min(s.win1 + .05, z + .32), 7); B = [(s.side(a)[0] + .004, float(s.belt(a)) - .012) for a in Z]; T = []
        for a, (x_, y_) in zip(Z, B):
            rx, ry = s.roof_edge(a); gx = s.side(a)[1]; t = max(.125 * (1 - (a - Z[0]) / (Z[-1] - Z[0])) ** .8, .012); yy = min(y_ + t + .012, max(ry, y_ + .012)); k = 0 if ry <= y_ + .02 else min((yy - y_) / max(ry - y_, .02), 1); T.append((gx + (rx - gx) * k + .012, yy))
        for q in (1, -1):
            V = np.array([(q * b[0], b[1], a) for a, b in zip(Z, B)] + [(q * t[0], t[1], a) for a, t in zip(Z, T)]); n = len(Z); F = [f for i in range(n - 1) for f in ((i, n + i, i + 1), (i + 1, n + i, n + i + 1))]; f = F[0]; nn = np.cross(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]]); m.swatch(V, F if nn[0] * q > 0 else [t[::-1] for t in F], "black")
    for q in (1, -1):
        m.blob((q * (w + .085), y, z), (.19, .13, .10), "paint"); m.box((q * (w - .01), y - .055, z + .01), (.12, .035, .06), "black", .008)
        V = np.array([(q * (w + .015), y - .045, z - .052), (q * (w + .155), y - .045, z - .052), (q * (w + .155), y + .045, z - .052), (q * (w + .015), y + .045, z - .052)])
        m.swatch(V, [(0, 2, 1), (0, 3, 2)] if q > 0 else [(0, 1, 2), (0, 2, 3)], "steel", np.array([(0, 0, -1)] * 4))


def wheels(m, s, w=.205):
    for z in (s.zf, s.zr):
        for q in (1, -1): m.wheel((q * (float(s.w(z)) - w / 2 - .012), s.R, z), s.R, w, q)


def pipe(m, s, x=-.5):
    m.tube([(x, .235, s.z0 + .30), (x, .235, s.z0 + .035)], .026, "steel", 8)


# ---------------------------------------------------------------- the types
SEDAN = dict(L=4.6, W=1.79, R=.32, zf=1.40, zr=-1.28,
    top=[(-2.30, 1.045), (-2.15, 1.065), (-1.85, 1.075), (-1.70, 1.09), (-1.30, 1.275), (-.98, 1.395), (-.6, 1.45), (-.2, 1.47), (.15, 1.46), (.42, 1.41), (.85, 1.215), (1.32, .995), (1.40, .975), (1.8, .93), (2.08, .875), (2.22, .82), (2.3, .765)],
    beltline=[(-2.3, .955), (-1.7, .985), (-.8, .955), (0, .935), (1.0, .905), (1.5, .88), (2.0, .815), (2.3, .72)], nose_c=.46, tail_c=.32,
    cowl=1.33, header=.42, back0=-1.72, back1=-.98, win0=-1.80, win1=1.27, badge=(.80, .93), lean=.42)


def sedan(kind="sedan", boot=False, drive=False):
    s = Spec(**{**SEDAN, **(dict(zf=1.35, zr=-1.35, R=.34) if drive else {})}); p = Paint(s); m = Mesh(); body(m, s, (s.back0 - .06, .60, .93) if boot else None)
    screens(p, s); side_windows(p, s, [(-.02, .085), (-1.02, .05)]); seams(p, s, 1.0, -.02, -.98, (.17, -.80)); bonnet(p, s, .60, .60)
    lamp(p, s, [(.42, .635), (.95, .685), (.95, .80), (.60, .775), (.42, .735)], [(1.86, .80), (2.4, .81), (2.4, .65), (2.10, .675)])
    tail_lamp(p, [(.40, .84), (.95, .78), (.95, .97), (.40, .945)], [(-2.4, .78), (-2.06, .87), (-1.98, .955), (-2.4, .97)])
    grille(p, .62, .725, .40, .44, 4, low=(.27, .40, .50, .56)); faces(p, s, (.62, .99, .42, .56)); round_off(p, s)
    for q in (1, -1): p.poly(2, [(q * .60, .31), (q * .70, .31), (q * .71, .39), (q * .60, .39)], (.02, .02, .02), rough=.6, h=.2); p.poly(3, [(q * .52, .33), (q * .72, .33), (q * .72, .365), (q * .52, .365)], (.4, .02, .02), rough=.15, h=.7)
    p.poly(3, [(-.23, .63), (.23, .63), (.21, .84), (-.21, .84)], (.5, .5, .5), paint=1, h=.3, alpha=.5)
    plate(p, 2, .485, {"sedan": "BKR-2817", "taxi": "TDE-593", "police": "AXK-0110"}[kind], (.6, .03, .03) if kind == "taxi" else (.03, .03, .03)); plate(p, 3, .73, {"sedan": "BKR-2817", "taxi": "TDE-593", "police": "AXK-0110"}[kind], (.6, .03, .03) if kind == "taxi" else (.03, .03, .03))
    p.line(0, [(-1.55, .80), (-1.36, .80), (-1.36, .66), (-1.55, .66)], closed=True)
    p.wheel("steel" if kind == "taxi" else "alloy"); (None if drive else wheels(m, s)); mirrors(m, s, 1.02); pipe(m, s)
    X, Y, W, H = SIGN
    if kind == "taxi":
        p._fill([[(X, Y), (X + W, Y), (X + W, Y + H), (X, Y + H)]], (.88, .86, .78), 0, .35)
        text_px(p, (X + W / 2, Y + H / 2), "TAXI", 74, (.05, .05, .05)); roof_sign(m, s, -.05, (.56, .15, .17))
    if kind == "police":
        p.poly(0, [(-2.4, .60), (2.4, .56), (2.4, .70), (-2.4, .76)], (.02, .09, .42), rough=.35); p.poly(0, [(-2.4, .57), (2.4, .53), (2.4, .55), (-2.4, .59)], (.70, .05, .05), rough=.35)
        round_off(p, s); seams(p, s, 1.0, -.02, -.98, (.17, -.80)); light_bar(m, s, -.05)
        p._fill([[(X, Y), (X + W, Y), (X + W, Y + H), (X, Y + H)]], (.02, .09, .42), 0, .35); text_px(p, (X + W / 2, Y + H / 2), "警察 POLICE", 54, (.92, .92, .92)); flank_words(m, s, -.62, .66, .92)
    return s, p, m


def text_px(p, at, word, size, col):
    for k, c in (("col", col), ("msk", (0, .45, 0))):
        c_ = p.C[k]; c_.select_font_face("Noto Sans CJK TC Black", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c_.set_font_size(size)
        e = c_.text_extents(word); c_.move_to(at[0] - e[2] / 2 - e[0], at[1] - e[3] / 2 - e[1]); c_.set_source_rgb(*c); c_.show_text(word)


def sign_uv(flip=False):
    X, Y, W, H = SIGN; q = [(X + 2, Y + H - 2), (X + W - 2, Y + H - 2), (X + W - 2, Y + 2), (X + 2, Y + 2)]
    return [(a / TW, b / TH) for a, b in q]


def roof_sign(m, s, z, size):
    y = float(s.ytop(z)) + size[1] / 2 + .012; w, h, d = size
    m.box((0, y, z), (w, h, d), "amber", .02)
    for q in (1, -1):
        V = np.array([(-w / 2 * .93, -h / 2 * .85, 0), (w / 2 * .93, -h / 2 * .85, 0), (w / 2 * .93, h / 2 * .85, 0), (-w / 2 * .93, h / 2 * .85, 0)]) * [q, 1, 1] + [0, y, z + q * (d / 2 + .002)]
        m.add(V, [(0, 1, 2), (0, 2, 3)], sign_uv(), np.array([(0, 0, q)] * 4))
    m.box((0, y - h / 2 - .008, z), (w * .7, .02, d * .8), "black")


def flank_words(m, s, z, y, wide, h=None):
    """The sign's words on both flanks, 3 mm off the paint, read the right way on each."""
    h = h or wide * SIGN[3] / SIGN[2]; n = 8
    for q in (1, -1):
        V, UVs, F = [], [], []
        (a, b), (c, d), (e, f), (g, i) = sign_uv()
        for k in range(n + 1):
            t = k / n; zz = z + (t - .5) * wide * (-q)
            for j, yy in enumerate((y - h / 2, y + h / 2)):
                P = s.path(zz)[:8]; x = float(np.interp(yy, P[1:, 1], P[1:, 0])) + .004
                V.append((q * x, yy, zz)); UVs.append((a + (c - a) * t, b if j == 0 else f))
        for k in range(n):
            o = k * 2; F += [(o, o + 2, o + 3), (o, o + 3, o + 1)]
        m.add(V, F, UVs, np.array([(q, 0, 0)] * len(V)))


def light_bar(m, s, z, w=1.12):
    y = float(s.ytop(z)) + .075; m.box((0, y - .035, z), (w * .8, .03, .20), "black")
    for q, c in ((1, "red"), (-1, "blue")): m.box((q * w * .3, y + .02, z), (w * .4, .09, .22), c, .025)
    m.box((0, y + .02, z), (w * .2, .075, .20), "white", .02)


def hatch():
    s = Spec(L=4.02, W=1.72, R=.305, zf=1.21, zr=-1.30, lean=.40, tail_c=.34, tail_rake=.10, tail_n=3.4, nose_c=.44, rear_face=True,
        top=[(-2.01, 1.02), (-1.93, 1.10), (-1.80, 1.26), (-1.62, 1.415), (-1.40, 1.475), (-.8, 1.515), (-.2, 1.525), (.2, 1.49), (.5, 1.40), (.9, 1.18), (1.24, .985), (1.32, .97), (1.62, .925), (1.83, .865), (1.95, .81), (2.01, .755)],
        beltline=[(-2.01, .96), (-1.4, .99), (-.6, .955), (.2, .925), (1.0, .885), (1.4, .865), (1.8, .79), (2.01, .70)],
        cowl=1.25, header=.44, back0=-1.93, back1=-1.60, win0=-1.75, win1=1.16, badge=(.705, .90)); p = Paint(s); m = Mesh(); body(m, s)
    screens(p, s); s.wind = None; s.rear_win = (1.04, 1.40, .56, .46); screens_face(p, s)
    side_windows(p, s, [(-.10, .085), (-1.10, .06)]); seams(p, s, .88, -.10, -1.02, (.10, -.85)); bonnet(p, s, .58)
    lamp(p, s, [(.40, .60), (.92, .66), (.92, .80), (.58, .745), (.40, .69)], [(1.50, .80), (2.1, .80), (2.1, .61), (1.80, .64)])
    tail_lamp(p, [(.50, .75), (.95, .75), (.95, .935), (.58, .925)], [(-2.1, .75), (-1.70, .79), (-1.76, .925), (-2.1, .935)])      # below the shoulder: what looks upwards belongs to no view that has it
    grille(p, .60, .675, .38, .42, 3, low=(.26, .43, .48, .60), mesh=True); faces(p, s, (.56, 1.02, .50, .60)); round_off(p, s)
    plate(p, 2, .50, "AMC-7305"); plate(p, 3, .70, "AMC-7305"); p.line(3, [(-.4, 1.05), (.02, 1.10)], width=.018, h=.8)
    p.wheel("ten"); wheels(m, s, .195); mirrors(m, s, .92); pipe(m, s, -.45); return s, p, m


def suv():
    s = Spec(L=4.6, W=1.85, R=.355, zf=1.38, zr=-1.30, sill=.25, lean=.36, tail_rake=.08, tail_c=.36, tail_n=3.4, clad=True, arch=.055, rake=.09,
        top=[(-2.30, 1.10), (-2.22, 1.20), (-2.08, 1.42), (-1.95, 1.55), (-1.75, 1.605), (-1.0, 1.655), (-.3, 1.665), (.2, 1.635), (.52, 1.53), (.95, 1.29), (1.30, 1.105), (1.40, 1.085), (1.8, 1.05), (2.08, 1.0), (2.22, .95), (2.3, .89)],
        beltline=[(-2.3, 1.05), (-1.5, 1.075), (-.6, 1.045), (.3, 1.02), (1.1, 1.0), (1.6, .985), (2.0, .93), (2.3, .84)], nose_c=.44, rear_face=True,
        cowl=1.31, header=.46, back0=-2.22, back1=-1.90, win0=-2.02, win1=1.22, badge=(.80, 1.00)); p = Paint(s); m = Mesh(); body(m, s)
    screens(p, s); s.wind = None; s.rear_win = (1.13, 1.52, .62, .54); screens_face(p, s)
    side_windows(p, s, [(-.10, .085), (-1.16, .07)]); round_off(p, s); seams(p, s, .95, -.10, -1.05, (.12, -.88)); bonnet(p, s, .64)
    lamp(p, s, [(.46, .74), (.98, .76), (.98, .88), (.62, .87), (.46, .84)], [(1.86, .88), (2.4, .89), (2.4, .74), (2.10, .76)])
    tail_lamp(p, [(.46, .84), (.98, .82), (.98, 1.015), (.62, 1.015)], [(-2.4, .82), (-1.96, .88), (-2.0, 1.01), (-2.4, 1.02)])
    grille(p, .64, .845, .42, .47, 5, low=(.33, .47, .52, .60)); faces(p, s, (.62, 1.10, .54, .66)); plate(p, 2, .56, "BQE-6620"); plate(p, 3, .80, "BQE-6620")
    p.poly(3, [(-1, 0), (1, 0), (1, .44), (-1, .44)], **TRIM, h=.45); p.poly(2, [(-1, 0), (1, 0), (1, .32), (-1, .32)], **TRIM, h=.45); p.line(3, [(-.42, 1.15), (.05, 1.20)], width=.018, h=.8); p.poly(0, [(-2.4, 0), (-1.95, 0), (-1.95, .44), (-2.4, .44)], **TRIM, h=.45); p.poly(0, [(2.4, 0), (2.0, 0), (2.0, .32), (2.4, .32)], **TRIM, h=.45)
    for q in (1, -1): p.poly(3, [(q * .56, .47), (q * .78, .47), (q * .78, .505), (q * .56, .505)], (.4, .02, .02), rough=.15, h=.7)
    p.wheel("alloy"); wheels(m, s, .225); mirrors(m, s, 1.0); pipe(m, s)
    for q in (1, -1):
        P = [(q * (s.roof_edge(z)[0] - .03), float(s.y_t(s.roof_edge(z)[0] - .03, z)) + h, z) for z, h in ((-1.62, -.01), (-1.5, .045), (-.6, .055), (.1, .045), (.24, -.01))]; m.tube(P, .016, "black", 6)
    return s, p, m


VAN = dict(L=4.7, W=1.70, R=.325, zf=1.42, zr=-1.32, sill=.24, lean=.10, plan=.10, crown=.03, tail_c=.16, tail_n=4, tail_rake=.03, nose_c=.42, rake=.0, front_face=True, face_top=1.97, face_px=252,
    top=[(-2.35, 1.90), (-2.25, 1.955), (-1.9, 1.98), (-.5, 1.985), (.8, 1.965), (1.15, 1.92), (1.35, 1.83), (1.62, 1.56), (1.94, 1.20), (2.02, 1.12), (2.16, 1.02), (2.30, .93), (2.35, .86)],
    beltline=[(-2.35, 1.16), (0, 1.15), (1.2, 1.12), (1.7, 1.05), (2.05, .96), (2.35, .82)], cowl=1.98, header=1.36, back0=-2.34, back1=-2.2, win0=-2.20, win1=1.86, badge=(.80, .98))


def van(kind="van"):
    s = Spec(**VAN); p = Paint(s); m = Mesh(); body(m, s); amb = kind == "ambulance"
    a, b = s.cowl, s.header; 
    P = [(-.72, 1.14), (-.60, 1.84), (.60, 1.84), (.72, 1.14)]; p.poly(2, P, (.012, .012, .013), rough=.35, h=.42, own=True); p.poly(2, [(-.67, 1.18), (-.565, 1.80), (.565, 1.80), (.67, 1.18)], **GLASS)
    s.wind = None; s.rear_win = (1.22, 1.78, .66, .62); screens_face(p, s)
    if amb: s.win0 = 1.0
    side_windows(p, s, [] if amb else [(1.02, .11), (-.38, .10), (-1.30, .09)]); round_off(p, s)
    seams(p, s, 1.82, .98, None, (1.14, -.24)); y = s.sill + .10; p.line(0, [(.86, 1.88), (.86, y), (-.34, y), (-.34, 1.88)]); p.line(0, [(-.34, .98), (-2.12, .98)], width=.014)
    for v_ in (2,): p.line(v_, [(-.70, 1.10), (-.62, .98), (.62, .98), (.70, 1.10)])
    lamp(p, s, [(.42, .70), (.84, .72), (.84, .92), (.60, .90), (.46, .82)], [(2.02, .92), (2.4, .92), (2.4, .70), (2.16, .72)])
    tail_lamp(p, [(.70, .72), (.90, .72), (.90, 1.14), (.72, 1.14)], [(-2.4, .72), (-2.27, .72), (-2.27, 1.14), (-2.4, 1.14)], False)
    grille(p, .72, .84, .38, .42, 3, low=(.31, .44, .50, .56)); faces(p, s, (.52, 1.90, .64, .60)); p.line(3, [(-.66, 1.84), (.66, 1.84)]); p.line(3, [(-.3, 1.24), (.14, 1.30)], width=.018, h=.8)
    word = "119-EMS" if amb else "RCP-1168"; plate(p, 2, .56, word); plate(p, 3, .80, word)
    p.poly(3, [(-1, 0), (1, 0), (1, .47), (-1, .47)], **TRIM, h=.55); p.wheel("steel"); wheels(m, s, .195); mirrors(m, s, 1.72, 1.20); pipe(m, s, -.5)
    X, Y, W, H = SIGN
    if amb:
        for y0, y1, c in ((.92, 1.06, (.72, .03, .03)), (.86, .89, (.72, .03, .03))): p.poly(0, [(-2.4, y0), (1.66, y0), (1.60, y1), (-2.4, y1)], c, rough=.35); p.poly(3, [(-1, y0), (-.66, y0), (-.66, y1), (-1, y1)], c, rough=.35)
        round_off(p, s)
        p._fill([[(X, Y), (X + W, Y), (X + W, Y + H), (X, Y + H)]], (.97, .97, .96), 0, .35); text_px(p, (X + W / 2, Y + H / 2), "救護車 119", 60, (.72, .03, .03)); flank_words(m, s, -1.05, 1.45, 1.35); light_bar(m, s, .95, 1.2)
    return s, p, m


def truck(kind="truck"):
    """The small blue flatbed of every Taiwanese street: a cab over its front wheels, a dropside bed."""
    s = Spec(L=1.72, W=1.60, R=.28, zf=.28, zr=-9, sill=.30, lean=.10, plan=.07, crown=.02, tail_c=.05, tail_n=6, tail_rake=0, nose_c=.34, nose_n=2.6, rake=0, front_face=True, arch=.05, face_top=1.82, face_px=270,
        top=[(-.86, 1.74), (-.80, 1.775), (-.3, 1.80), (.1, 1.785), (.28, 1.70), (.48, 1.44), (.64, 1.18), (.70, 1.10), (.80, 1.02), (.86, .93)], beltline=[(-.86, 1.08), (0, 1.07), (.5, 1.02), (.70, .95), (.86, .86)],
        cowl=.67, header=.27, back0=-.86, back1=-.82, win0=-.60, win1=.66, badge=(.80, 9)); p = Paint(s); m = Mesh(); body(m, s)
    p.poly(2, [(-.68, 1.10), (-.60, 1.70), (.60, 1.70), (.68, 1.10)], (.012, .012, .013), rough=.35, h=.42, own=True); p.poly(2, [(-.635, 1.14), (-.565, 1.665), (.565, 1.665), (.635, 1.14)], **GLASS)
    for a, c in ((-.5, .02), (.06, .6)): p.line(2, [(a, 1.12), (c, 1.20)], width=.018, h=.8)
    p.poly(3, [(-.55, 1.22), (.55, 1.22), (.52, 1.60), (-.52, 1.60)], **GLASS)
    side_windows(p, s, []); round_off(p, s); y0 = .72
    p.line(0, [(.56, 1.0), (.58, .80), (.46, .66), (.62, .5)]); p.line(0, [(-.58, 1.72), (-.60, .42), (-.12, .42)]); p.line(0, [(-.12, .42), (-.04, .60)])
    y = .95; p.poly(0, [(-.52, y - .02), (-.32, y - .02), (-.32, y + .025), (-.52, y + .025)], (.03, .03, .03), rough=.6, h=.8)
    lamp(p, s, [(.50, .66), (.80, .67), (.80, .84), (.52, .84)], [(.70, .84), (1, .84), (1, .67), (.76, .67)], False)
    p.poly(2, [(-.44, .70), (.44, .70), (.44, .80), (-.44, .80)], (.02, .02, .022), rough=.6, h=.2); s.badge = (.90, 9); faces(p, s); p.poly(2, [(-1, .28), (1, .28), (1, .60), (-1, .60)], (.10, .10, .105), rough=.7, h=.7)
    p.poly(2, [(-.4, .34), (.4, .34), (.4, .42), (-.4, .42)], (.01, .01, .01), rough=.8, h=.2); plate(p, 2, .51, "3728-YN", (.85, .87, .85), (.02, .22, .10)); p.wheel("steel")
    off = 1.42                                                     # the cab's middle on the whole truck
    m.v = [[a, b, c + off] for a, b, c in m.v]
    if kind == "delivery":                                         # the one that is driven: a box behind the cab, its wheels apart
        z0, z1, y0, y1 = -2.52, off - .93, .66, 2.42; L = z1 - z0; c = (z0 + z1) / 2; yc = (y0 + y1) / 2
        for q in (1, -1): m.box((q * .34, .54, c + .3), (.08, .16, L + .6), "steel")
        cargo(m, z0, z1, y0, y1, 1.78, "white", kind, False)
        for q in (1, -1):
            m.blob((q * .93, 1.27, off + .60), (.13, .24, .06), "black", 4); m.tube([(q * .74, 1.10, off + .56), (q * .90, 1.16, off + .60)], .012, "black")
        m.box((.52, .46, -.1), (.30, .24, .6), "steel", .03); return s, p, m
    # Frame, bed, sides (each with ribs), headboard, lamps, guards, wheels.
    z0, z1 = -2.22, off - .93; L = z1 - z0; c = (z0 + z1) / 2
    for q in (1, -1): m.box((q * .34, .50, c + .3), (.07, .13, L + .6), "steel")
    m.box((0, .63, c), (1.54, .10, L), "black"); m.box((0, .695, c), (1.50, .035, L - .04), "wood")
    for i in range(7): m.box((0, .7145, z0 + .2 + i * (L - .4) / 6), (1.48, .004, .012), "dark")
    for q in (1, -1):
        m.box((q * .775, .835, c), (.035, .29, L), "paint", .008)
        for i in range(6): m.box((q * .797, .83, z0 + .12 + i * (L - .24) / 5), (.018, .27, .05), "paint", .006)
        m.box((q * .797, .965, c), (.02, .03, L), "paint", .006)
        for i in range(3): m.box((q * .80, .72, z0 + .35 + i * (L - .7) / 2), (.022, .10, .035), "steel")
        m.box((q * .60, .53, z0 + .02), (.26, .10, .05), "red", .01); m.box((q * .60 - q * .09, .53, z0 - .004), (.07, .08, .012), "amber"); m.box((q * .66, .34, z0 + .62), (.20, .22, .012), "black")
        m.wheel((q * (.80 - .10), s.R, off + .28), s.R, .17, q); m.wheel((q * (.76 - .10), s.R, -1.12), s.R, .20, q)
        m.blob((q * .90, 1.27, off + .60), (.13, .24, .06), "black", 4); m.tube([(q * .74, 1.10, off + .56), (q * .88, 1.16, off + .60)], .012, "black")
        m.tube([(q * .70, .85, z1 + .01), (q * .70, 1.52, z1 + .01)], .02, "paint")
    m.box((0, .835, z0 + .015), (1.55, .29, .035), "paint", .008); m.box((0, .84, z1), (1.55, .30, .035), "paint", .008)
    m.tube([(-.70, 1.52, z1 + .01), (.70, 1.52, z1 + .01)], .02, "paint"); m.tube([(-.70, 1.2, z1 + .01), (.70, 1.2, z1 + .01)], .014, "paint")
    m.box((0, .47, -.35), (.5, .30, .6), "black", .03); m.box((.52, .46, .02), (.30, .24, .5), "steel", .03); m.box((0, .44, z0 + .02), (.40, .15, .012), "white")
    return s, p, m


def bus():
    """A city bus: big panes in a dark band, a route board, a stripe along its flanks."""
    s = Spec(L=11.5, W=2.46, R=.48, zf=3.05, zr=-2.75, sill=.36, lean=.03, plan=.04, crown=.05, nose_c=.42, nose_n=3, end_w=1.35, tail_c=.25, tail_n=4, tail_w=1.3, tail_rake=.0, rake=.0, front_face=True,
        k=.405, step=.42, arch=.07, face_top=3.12, face_px=152, face_px_x=222,
        top=[(-5.75, 2.92), (-5.6, 3.03), (-5.0, 3.06), (0, 3.07), (5.0, 3.05), (5.3, 3.0), (5.48, 2.86), (5.58, 2.55), (5.68, 1.7), (5.73, 1.25), (5.75, 1.15)],
        beltline=[(-5.75, 1.18), (5.2, 1.18), (5.6, 1.12), (5.75, 1.05)], cowl=5.7, header=5.4, back0=-5.7, back1=-5.6, win0=-5.45, win1=5.55, badge=(9, 9)); p = Paint(s); m = Mesh(); body(m, s)
    p.poly(2, [(-1.10, 1.10), (-1.08, 2.55), (1.08, 2.55), (1.10, 1.10)], (.012, .012, .013), rough=.3, h=.42, own=True); p.poly(2, [(-1.04, 1.16), (-1.02, 2.50), (1.02, 2.50), (1.04, 1.16)], **GLASS)
    p.poly(2, [(-1.02, 2.58), (-.98, 2.90), (.98, 2.90), (1.02, 2.58)], (.010, .010, .012), rough=.2, h=.4, own=True); p.text(2, (0, 2.74), "藍 5  永和 — 市府", .17, (.95, .45, .05), font="Noto Sans CJK TC")
    for a, c in ((-.7, .05), (.12, .8)): p.line(2, [(a, 1.17), (c, 1.45)], width=.03, h=.8)
    p.poly(3, [(-.95, 1.75), (-.93, 2.62), (.93, 2.62), (.95, 1.75)], (.012, .012, .013), rough=.3, h=.42, own=True); p.poly(3, [(-.89, 1.81), (-.87, 2.56), (.87, 2.56), (.89, 1.81)], **GLASS)
    side_windows(p, s, [(4.45, .10), (3.35, .08), (2.0, .08), (.65, .08), (-.7, .08), (-2.05, .08), (-3.4, .08), (-4.6, .10)])
    G = (.03, .22, .30)
    p.poly(0, [(-6, .62), (6, .62), (6, .78), (-6, .92)], G, rough=.35); p.poly(0, [(-6, .54), (6, .54), (6, .58), (-6, .58)], (.75, .40, .03), rough=.35)
    for v in (2, 3): p.poly(v, [(-2, .62), (2, .62), (2, .84 if v == 2 else .9), (-2, .84 if v == 2 else .9)], G, rough=.35)
    for z in (4.55, 3.55, .55, -.55): p.line(0, [(z, .42), (z, 2.75)], width=.02)
    for z in (4.05, 0): p.line(0, [(z, .42), (z, 2.75)], width=.03); p.poly(0, [(z - .42, .62), (z - .05, .62), (z - .05, 2.55), (z - .42, 2.55)], **GLASS); p.poly(0, [(z + .05, .62), (z + .42, .62), (z + .42, 2.55), (z + .05, 2.55)], **GLASS)
    for z in np.linspace(-5.2, -3.6, 9): p.line(0, [(z, .60), (z, .98)], width=.03, h=.2)
    lamp(p, s, [(.72, .66), (1.16, .66), (1.16, .92), (.74, .90)], [(5.45, .92), (6, .92), (6, .66), (5.55, .66)], False); tail_lamp(p, [(.98, .80), (1.16, .80), (1.16, 1.45), (.98, 1.45)], [(-6, .8), (-5.66, .8), (-5.66, 1.45), (-6, 1.45)], False)
    for y in np.linspace(.95, 1.5, 8): p.line(3, [(-.8, y), (.8, y)], width=.03, h=.2)
    faces(p, s, None, False); plate(p, 2, .50, "367-U5", (.03, .03, .03)); plate(p, 3, .72, "367-U5", (.03, .03, .03)); round_off(p, s); p.wheel("steel")
    for q in (1, -1):
        m.wheel((q * (1.23 - .15), s.R, s.zf), s.R, .28, q); m.wheel((q * (1.23 - .24), s.R, s.zr), s.R, .46, q)
        m.blob((q * 1.34, 2.15, 5.78), (.20, .42, .12), "black", 4); m.tube([(q * 1.10, 2.62, 5.52), (q * 1.30, 2.55, 5.80), (q * 1.34, 2.35, 5.80)], .018, "black")
    m.box((0, 3.16, -3.2), (1.5, .20, 2.4), "white", .06); m.box((0, 3.13, 1.2), (1.3, .16, 1.6), "white", .06)
    return s, p, m


def rubbish(s, p, m, off, W, drive=False):
    """The yellow rubbish truck: a ribbed body and the hopper it loads at the back."""
    z0, z1, h0, h1 = -2.1, off - 1.05, .92, 3.05; L = z1 - z0; c = (z0 + z1) / 2
    for q in (1, -1): m.box((q * .42, .78, (z0 + off) / 2 - .4), (.10, .24, off - z0 + .4), "steel")
    m.box((0, (h0 + h1) / 2, c), (2.30, h1 - h0, L), "paint", .06)
    for q in (1, -1):
        for i in range(6): m.box((q * 1.165, (h0 + h1) / 2, z0 + .15 + i * (L - .3) / 5), (.05, h1 - h0 - .1, .09), "paint", .012)
        for y in (h0 + .08, h1 - .08): m.box((q * 1.165, y, c), (.06, .10, L), "paint", .012)
        P = [(-2.1, 3.12), (-2.75, 3.0), (-3.55, 1.75), (-3.62, 1.2), (-3.35, .72), (-2.1, .72)]; x = q * 1.14       # the hopper's cheeks
        V = np.array([(x, y, z) for z, y in P]); F = [(0, i, i + 1) for i in range(1, 5)]; n = np.cross(V[1] - V[0], V[2] - V[0])[0]
        m.swatch(V, F if n * q > 0 else [t[::-1] for t in F], "paint"); V2 = V - [q * .05, 0, 0]; m.swatch(V2, [t[::-1] for t in F] if n * q > 0 else F, "dark")
        m.tube([(q * 1.2, 1.0, -2.2), (q * 1.2, 2.9, -2.45)], .04, "steel"); m.tube([(q * 1.0, 1.15, -3.72), (q * 1.0, 1.75, -3.66)], .018, "chrome")
        m.box((q * .98, .62, -3.52), (.28, .14, .06), "red", .012); m.box((q * .70, .62, -3.52), (.16, .14, .06), "amber", .012)
    for a, b, k in (((-2.1, 3.12), (-2.75, 3.0), "paint"), ((-2.75, 3.0), (-3.38, 2.02), "paint"), ((-3.62, 1.2), (-3.35, .72), "paint"), ((-3.35, .72), (-2.1, .72), "steel"), ((-2.5, 1.3), (-3.60, 1.22), "steel"), ((-2.45, 2.2), (-2.5, 1.3), "dark")):
        V = np.array([(-1.14, a[1], a[0]), (1.14, a[1], a[0]), (1.14, b[1], b[0]), (-1.14, b[1], b[0])]); m.swatch(V, [(0, 1, 2), (0, 2, 3)], k); m.swatch(V.copy(), [(0, 2, 1), (0, 3, 2)], k if k != "paint" else "dark")
    m.box((0, 2.02, -3.40), (2.28, .10, .08), "paint", .02); m.box((0, 1.22, -3.62), (2.28, .10, .06), "steel", .01); m.box((0, .52, -3.62), (2.0, .05, .34), "steel")
    for q in (1, -1): m.blob((q * .8, 3.16, -2.3), (.16, .16, .16), "amber", 2)
    for q in (1, -1):
        if not drive: m.wheel((q * (W / 2 - .17), s.R, off + .18), s.R, .25, q); m.wheel((q * (W / 2 - .25), s.R, -1.35), s.R, .46, q)
        m.box((q * (W / 2 - .25), .93, -1.35), (.5, .02, 1.05), "black"); m.blob((q * 1.32, 1.95, off + .98), (.16, .42, .10), "black", 4); m.tube([(q * 1.04, 2.30, off + .80), (q * 1.30, 2.18, off + 1.0), (q * 1.32, 2.0, off + 1.0)], .016, "black")
    m.box((0, .62, .6), (1.7, .40, .7), "steel", .04); return s, p, m


def wheel_alone():
    """One wheel round x at the middle, its face to +x (the driven cars' own turn)."""
    s = Spec(**SEDAN); m = Mesh(); m.wheel((0, 0, 0), .34, .22, 1); m.wheel((0, 0, 0), .335, .2, -1); return s, Paint(s), m


def cargo(m, z0, z1, h0, h1, W, skin, kind="", guard=True):
    """A lorry's box: panels between upright ribs, rails and corner posts of aluminium with cast corners, two doors on five hinges a side with their four locking bars, handles and
    keepers, tape that shines in the headlamps, side lamps, mud flaps, a guard rail along the flanks and a bumper."""
    L = z1 - z0; c = (z0 + z1) / 2; yc = (h0 + h1) / 2; H = h1 - h0; w = W / 2; m.box((0, yc, c), (W - .02, H - .02, L - .02), skin)
    n = max(int(round(L / .62)), 4)
    for q in (1, -1):
        for y, t in ((h0 + .05, .11), (h1 - .05, .10)): m.box((q * (w - .005), y, c), (.045, t, L), "chrome", .010)
        for z in (z0 + .035, z1 - .035): m.box((q * (w - .005), yc, z), (.050, H, .075), "chrome", .010)
        for z in (z0 + .035, z1 - .035):
            for y in (h0 + .04, h1 - .04): m.box((q * (w - .004), y, z), (.062, .12, .11), "steel", .014)
        for i in range(1, n): m.box((q * (w - .004), yc, z0 + L * i / n), (.020, H - .20, .055), skin, .006)
        for i in range(int(L / .34)):       # red and white tape along the foot
            z = z0 + .17 + i * .34
            if z > z1 - .15: break
            m.box((q * (w + .0185), h0 + .05, z), (.002, .050, .165), "red" if i % 2 else "white")
        for i in range(max(int(L / 1.5), 2)): z = z0 + .3 + i * (L - .6) / max(int(L / 1.5) - 1, 1); m.box((q * (w + .012), h0 - .045, z), (.03, .035, .08), "amber", .006); m.box((q * (w - .03), h0 - .035, z), (.08, .06, .11), "black")
        for y in ((.52, .70) if guard else ()): m.box((q * (w - .10), y, c + L * .10), (.03, .075, L * .42), "steel", .006)
        for z in ((c - L * .09, c + L * .10, c + L * .29) if guard else ()): m.box((q * (w - .11), .74, z), (.04, .52, .05), "steel")
        m.box((q * (w - .30), .34 if guard else .30, z0 + (.72 if guard else .40)), (.50, .40, .012), "rubber")
        x0 = q * w / 2                       # the doors
        m.box((x0, yc, z0 - .014), (w - .075, H - .17, .032), skin, .008)
        for y in np.linspace(h0 + .22, h1 - .22, 5): m.box((q * (w - .050), y, z0 - .036), (.13, .055, .018), "chrome", .004); m.tube([(q * (w - .020), y - .035, z0 - .040), (q * (w - .020), y + .035, z0 - .040)], .011, "steel", 8)
        for k, x in enumerate((q * .13, q * .43)):
            m.tube([(x, h0 + .02, z0 - .060), (x, h1 - .02, z0 - .060)], .0145, "steel", 8)
            for y in (h0 + .10, h0 + .55, yc + .10, h1 - .45, h1 - .10): m.box((x, y, z0 - .050), (.075, .045, .034), "steel", .006)
            for y in (h0 + .015, h1 - .015): m.box((x, y, z0 - .058), (.05, .05, .05), "steel", .008)
            hy = h0 + .42 + .10 * k; m.tube([(x, hy, z0 - .062), (x + q * .05, hy, z0 - .085), (x + q * .27, hy - .01, z0 - .085)], .010, "chrome", 6); m.box((x + q * .26, hy - .01, z0 - .055), (.05, .06, .05), "steel", .006)
        m.box((x0, h0 - .02, z0 - .02), (.9, .10, .05), "steel", .008)
        for i in range(int((w - .10) / .22)): m.box((q * (.14 + i * .22), h1 - .045, z0 - .034), (.21, .045, .004), "red" if i % 2 else "white"); m.box((q * (.14 + i * .22), h0 - .02, z0 - .047), (.21, .05, .004), "red" if i % 2 else "white")
        for x, k in ((w - .16, "red"), (w - .34, "amber"), (w - .50, "white")): m.box((q * x, h0 - .18, z0 - .015), (.15, .13, .05), k, .015)
        m.box((q * (w - .33), h0 - .18, z0 + .005), (.56, .19, .03), "black", .01)
    m.box((0, yc, z0 - .012), (.030, H - .17, .036), "rubber"); m.box((0, h1 - .035, z0 - .005), (W, .07, .05), "chrome", .010); m.box((0, .52 if guard else .36, z0 + .02), (W - .10, .12, .07), "steel", .012)
    for i in range(6): m.box(((i - 2.5) * .36, .52 if guard else .36, z0 - .017), (.18, .10, .004), "yellow" if "yellow" in SW else "amber")
    m.box((0, h1 - .012, c), (W - .06, .02, L - .06), skin)


def lorry(kind="lorry"):
    """A 7-tonne lorry with a box body; as "semi", a tractor before a ribbed container."""
    semi = kind == "semi"; W = 2.30; skin = "paint" if kind == "lorry_army" else "white"
    s = Spec(L=1.95, W=W, R=.44, zf=.18, zr=-9, sill=.46, lean=.05, plan=.05, crown=.03, nose_c=.34, nose_n=2.8, end_w=1.35, tail_c=.08, tail_n=6, tail_rake=0, rake=0, front_face=True, face_top=2.75, face_px=178, face_px_x=235, arch=.07,
        top=[(-.975, 2.48), (-.9, 2.55), (-.4, 2.60), (.3, 2.58), (.62, 2.48), (.76, 2.25), (.86, 1.6), (.90, 1.40), (.95, 1.30), (.975, 1.2)], beltline=[(-.975, 1.42), (.5, 1.40), (.8, 1.36), (.975, 1.12)],
        cowl=.9, header=.7, back0=-.97, back1=-.9, win0=-.55, win1=.80, badge=(1.17, 9), k=.85); p = Paint(s); m = Mesh(); body(m, s)
    p.poly(2, [(-1.02, 1.42), (-.96, 2.34), (.96, 2.34), (1.02, 1.42)], (.012, .012, .013), rough=.35, h=.42, own=True); p.poly(2, [(-.96, 1.48), (-.91, 2.28), (.91, 2.28), (.96, 1.48)], **GLASS)
    for a, c in ((-.7, .0), (.1, .8)): p.line(2, [(a, 1.45), (c, 1.62)], width=.024, h=.8)
    side_windows(p, s, []); round_off(p, s); p.line(0, [(-.60, 2.45), (-.62, .75)]); p.line(0, [(.74, 1.38), (.70, .96), (.58, .80)]); p.line(0, [(-.62, .75), (-.44, .75)])
    p.poly(0, [(-.52, 1.24), (-.28, 1.24), (-.28, 1.30), (-.52, 1.30)], (.03, .03, .03), rough=.6, h=.8)
    p.poly(2, [(-.72, .98), (.72, .98), (.72, 1.22), (-.72, 1.22)], (.02, .02, .022), rough=.6, h=.2)
    for y in (1.04, 1.10, 1.16): p.line(2, [(-.7, y), (.7, y)], col=(.12, .12, .125), width=.02, h=.7)
    p.poly(2, [(-2, .40), (2, .40), (2, .86), (-2, .86)], (.42, .43, .44), rough=.6, h=.7); lamp(p, s, [(.72, .62), (1.06, .62), (1.06, .80), (.72, .80)], [(.7, .80), (1.2, .80), (1.2, .62), (.8, .62)], False); faces(p, s, None, True)
    plate(p, 2, .56, "KEA-6602", (.85, .87, .85), (.02, .22, .10)); p.wheel("steel"); X, Y, W_, H = SIGN
    p._fill([[(X, Y), (X + W_, Y), (X + W_, Y + H), (X, Y + H)]], (.85, .86, .86), 0, .4); text_px(p, (X + W_ / 2, Y + H * .5), "寶島貨運" if not semi else "TPLU", 62, (.04, .20, .12) if not semi else (.80, .80, .78))
    off = 3.25 if not kind.startswith("garbage") else 2.72; m.v = [[a, b, c + off] for a, b, c in m.v]
    if kind.startswith("garbage"):
        return rubbish(s, p, m, off, W, kind == "garbage_drive")      # (the one that is driven: its wheels apart)
    z0, z1 = (-4.25, off - 1.05) if not semi else (-11.1, off - 1.35); L = z1 - z0; c = (z0 + z1) / 2; h0, h1 = (.98, 3.35) if not semi else (1.15, 3.75)
    for q in (1, -1): m.box((q * .42, .78, (z0 + off) / 2), (.10, .24, off - z0 - .2), "steel")
    if not semi:
        cargo(m, z0, z1, h0, h1, 2.34, skin, kind)
        for q in (1, -1):
            if kind != "lorry": continue
            V = np.array([(q * 1.186, 1.75, -.9 + q * 1.5 * 1), (q * 1.186, 1.75, -.9 - q * 1.5), (q * 1.186, 2.67, -.9 - q * 1.5), (q * 1.186, 2.67, -.9 + q * 1.5)]); m.add(V, [(0, 1, 2), (0, 2, 3)], sign_uv(), np.array([(q, 0, 0)] * 4))
    else:
        n = 72
        for i in range(n):                                # the container's ribs
            z = z0 + L * (i + .5) / n
            for q in (1, -1): m.box((q * (1.205 if i % 2 else 1.18), (h0 + h1) / 2, z), (.03, h1 - h0 - .22, L / n * (.92 if i % 2 else 1.0)), "paint")
        m.box((0, (h0 + h1) / 2, c), (2.33, h1 - h0 - .04, L - .06), "paint")
        for q in (1, -1):
            for y in (h0 + .07, h1 - .07): m.box((q * 1.18, y, c), (.09, .14, L), "paint")
            for z in (z0 + .06, z1 - .06): m.box((q * 1.18, (h0 + h1) / 2, z), (.10, h1 - h0, .12), "paint")
        for x in (-.9, -.35, .35, .9): m.tube([(x, h0 + .1, z0 - .03), (x, h1 - .1, z0 - .03)], .02, "steel")
        m.box((0, 1.02, c), (.9, .20, L - .4), "steel")
    axles = [-2.35] if not semi else [1.45, -8.0, -9.3]
    for q in (1, -1):
        m.wheel((q * (W / 2 - .17), s.R, off + .18), s.R, .25, q)
        for z in axles: m.wheel((q * (W / 2 - .25), s.R, z), s.R, .46, q); m.box((q * (W / 2 - .25), .96, z), (.5, .02, 1.05), "black") if not semi else None
        (m.box((q * .98, .55, z0 - .005), (.30, .12, .05), "red", .01), m.box((q * .68, .55, z0 - .005), (.16, .12, .05), "amber", .01)) if semi else None; m.blob((q * 1.32, 1.95, off + .98), (.16, .42, .10), "black", 4)
        m.tube([(q * 1.04, 2.30, off + .80), (q * 1.30, 2.18, off + 1.0), (q * 1.32, 2.0, off + 1.0)], .016, "black")
    (m.box((0, .55, z0 + .05), (2.1, .10, .08), "steel") if semi else None); m.box((.85, .72, .55 if not semi else 2.35), (.45, .42, .8 if not semi else .55), "steel", .04)
    return s, p, m


def crash(make, z0=.95, deep=.56, side=.35, seed=1):
    """A car that ran into something: its nose pushed in more on one side, the bonnet buckled, a corner sunk on a flat tyre."""
    s, p, m = make(); r = np.random.default_rng(seed); a = r.uniform(0, 6.28, 6)
    def f(V):
        x, y, z = V.T; t = np.clip((z - z0) / (s.z1 - z0), 0, 1.1); q = 1 + side * np.clip(x / .8, -1, 1)
        wave = np.sin(x * 7 + a[0]) * np.sin(z * 9 + a[1]) + .6 * np.sin(x * 13 + y * 11 + a[2]) + .5 * np.sin(z * 17 + y * 6 + a[3])
        up = np.clip((y - .62) / .3, 0, 1); d = np.clip(1.25 - y * .45, .4, 1)
        sag = -.035 * np.clip((z + 1.2) / 2.4, 0, 1) * np.clip(.5 + x / 1.6, 0, 1)
        return np.c_[x * (1 + .05 * t) + .03 * t * wave, y + up * t * (1.1 - t) * .55 * q + .02 * t * wave * (y > .3) + sag * (y > .35), z - deep * t ** 1.4 * q * d + .035 * t * wave]
    m.bend(f); return s, p, m


TYPES = {"sedan": sedan, "taxi": lambda: sedan("taxi"), "police": lambda: sedan("police"), "hatchback": hatch, "suv": suv, "van": van,
         "ambulance": lambda: van("ambulance"), "truck": truck, "bus": bus, "lorry": lorry, "semi": lambda: lorry("semi"),
         "garbage": lambda: lorry("garbage"), "garbage_drive": lambda: lorry("garbage_drive"), "delivery": lambda: truck("delivery"), "sedan_drive": lambda: sedan(drive=True),
         "wheel_alloy": wheel_alone, "wheel_steel": wheel_alone, "lorry_plain": lambda: lorry("lorry_plain"), "lorry_army": lambda: lorry("lorry_army"),
         "sedan_boot": lambda: sedan(boot=True), "sedan_crash": lambda: crash(sedan), "van_crash": lambda: crash(van, 1.3, .34, -.4, 3)}
SAME = {"garbage": "lorry", "garbage_drive": "lorry", "delivery": "truck", "wheel_alloy": "sedan", "wheel_steel": "truck", "lorry_plain": "lorry", "lorry_army": "lorry", "sedan_boot": "sedan", "sedan_crash": "sedan", "van_crash": "van"}     # share another type's pictures

def far(m):
    """The sedan in a few hundred triangles, for cars beyond 90 m (its colour comes with each copy)."""
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True); me = bpy.data.meshes.new("far"); key = {}; V = np.array(m.v).round(4)
    ids = [key.setdefault(tuple(p), len(key)) for p in V]; me.from_pydata(list(key), [], [tuple(ids[i] for i in t) for t in m.f if len({ids[i] for i in t}) == 3]); lay = me.uv_layers.new()
    faces = [t for t in m.f if len({ids[i] for i in t}) == 3]
    for pl, t in zip(me.polygons, faces):
        for li, i in zip(pl.loop_indices, t): lay.data[li].uv = m.uv[i]
    o = bpy.data.objects.new("far", me); bpy.context.collection.objects.link(o); d = o.modifiers.new("d", "DECIMATE"); d.ratio = 520 / len(faces); d.use_collapse_triangulate = True
    e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); L = e.uv_layers.active.data; out = Mesh(); e.calc_loop_triangles()
    P = np.array([v.co[:] for v in e.vertices]); nn = np.array([v.normal[:] for v in e.vertices]); v, n, uv_, f = [], [], [], []
    for t in e.loop_triangles:
        f.append((len(v), len(v) + 1, len(v) + 2)); fn = np.array(t.normal)
        for vi, li in zip(t.vertices, t.loops): v.append(P[vi]); q = nn[vi] * .6 + fn * .4; n.append(q / np.linalg.norm(q)); uv_.append(L[li].uv[:])
    out.add(v, f, uv_, np.array(n)); return out


if __name__ == "__main__":
    out = sys.argv[1]; os.makedirs(out, exist_ok=True)
    for n in sys.argv[2:] or TYPES:
        s, p, m = TYPES[n](); m.save(os.path.join(out, n + ".gltf"), None); (None if n in SAME else p.done(os.path.join(out, n), m.skin))
        v = np.array(m.v); print(n, len(m.f), "triangles", (v.max(0) - v.min(0)).round(2))
        if n == "sedan":
            q = far(m); q.save(os.path.join(out, "sedan_far.gltf"), None); print("sedan_far", len(q.f), "triangles")
