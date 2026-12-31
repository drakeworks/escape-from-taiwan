"""WP-221: what people are made of and put on: heads, hands, hair, tops, trousers, shoes. Every one adds pieces to a Person."""
import os, numpy as np, math
import human as H, skeleton as K, mhclo
from person import *
from paint import *

# --- the body ---------------------------------------------------------------------------------------------------------
def warp_head(uv):
    """The face larger in the picture than the skull and the neck."""
    t = np.linspace(0, 1, 2001); o = uv.copy()
    for k, (m, s, a) in enumerate(((.880, .055, 1.5), (.4845, .085, 1.5))): d = 1 + a * np.exp(-((t - m) / s) ** 2); g = np.concatenate([[0], np.cumsum((d[1:] + d[:-1]) / 2)]) / 2000; o[..., k] = np.interp(uv[..., k], t, g)
    return o


def tone(p, hexc): return rgb(hexc) / .70

def skull(p):
    import extras; return extras.skull(p)
def hair(p, style, col='#1d1815', drop=None, trim=None, budget=None, shape=None, flip=False, lashes=True, gloss=.5):
    """[style]: the picture and the mesh ('bald': only lashes); [drop](canon centres, relative to the head joint) -> faces to leave out; [shape](v relative) -> moved."""
    import heads; return heads.hair_of(p, col)

# --- clothes: the cut -------------------------------------------------------------------------------------------------
def arm_at(p, t=0.0):
    """How far down the arm every point of the standard body's space is: 0 at the shoulder, 1 at the elbow, 2 at the wrist; a function of canon points."""
    J = p.J
    def f(c):
        o = np.zeros(len(c))
        for s, sg in (('L', 1), ('R', -1)):
            a, b, w = J['UpperArm.' + s], J['LowerArm.' + s], J['Wrist.' + s]; m = c[:, 0] * sg > 0; u, v = b - a, w - b; x = (c - a) @ u / (u @ u); y = (c - b) @ v / (v @ v); d1 = np.linalg.norm(c - a - np.clip(x, 0, 1)[:, None] * u, axis=1); d2 = np.linalg.norm(c - b - np.clip(y, 0, 1)[:, None] * v, axis=1); o[m] = np.where(np.minimum(d1, d2) < .088, np.where(d1 < d2, np.minimum(x, 1.05), 1 + y), 0)[m]
        return o
    return f
def leg_at(p):
    J = p.J; hy, ky, fy = J['UpperLeg.L'][1], J['LowerLeg.L'][1], J['Foot.L'][1]; return lambda c: np.interp(c[:, 1], [fy, ky, hy], [2, 1, 0])
def side(p): a = p.J['UpperArm.L'][0]; return lambda c: np.abs(c[:, 0]) > a - .02


def cut_sleeves(p, g, to, drop=0.0):
    """Sleeves that end at [to] along the arm, and the arm under them shown again."""
    f = arm_at(p); i = p.pieces.index(g); far = side(p); d = f(g.canon); d[~far(g.canon)] = -1; q = clip(g, to - d); q.dele = g.dele[~((f(p.canon[g.dele]) > to - .06) & far(p.canon[g.dele]))]; q.budget, q.dens = g.budget, g.dens; p.pieces[i] = q; return q
def sleeveless(p, g, wide=0.0, skin=.032):
    """No sleeves: an armhole round the shoulder, by how much the cloth goes with the arm and not by how near it is (cut_sleeves at the shoulder left the underside of a loose sleeve: teeth that were
    pulled along by the arm, and a hole behind them, KI-088). [wide]: metres further out; [skin]: how far in under the cloth the body goes on."""
    o = K.build(p.kind)['order']; arms = [i for i, n in enumerate(o) if 'Arm' in n]; ax = p.J['UpperArm.L'][0] + wide
    def f(c, on): x, y = np.abs(c[:, 0]), c[:, 1]; k = np.clip((1.42 - y) / .06, 0, 1); a = ax + .004 - x; return a * (1 - k) + np.minimum(ax + .06 - x, (.26 - on) * .14) * k
    i = p.pieces.index(g); q = clip(g, f(g.canon, g.W[:, arms].sum(1))); b = f(p.canon[g.dele], p.W[g.dele][:, arms].sum(1)); from extras import even; q = even(q, 14); q.dele = g.dele[b > skin]; q.budget, q.dens = g.budget, g.dens; p.pieces[i] = q; return q
def cut_legs(p, g, to):
    f = leg_at(p); i = p.pieces.index(g); q = clip(g, to - f(g.canon)); q.dele = g.dele[f(p.canon[g.dele]) < to - .06]; q.budget, q.dens = g.budget, g.dens; p.pieces[i] = q; return q

def tuck(p, g, l, low=1.000):
    """A shirt inside the trousers [l]: its tail gone, blousing a little over the belt."""
    from mathutils.bvhtree import BVHTree
    i = p.pieces.index(g); q = clip(g, g.canon[:, 1] - low); q.budget, q.dens = g.budget, g.dens; y = q.canon[:, 1]; t = BVHTree.FromPolygons(l.v.tolist(), l.tri.tolist()); top = l.canon[:, 1].max()
    for j in np.nonzero((y < top + .030) & (np.abs(q.canon[:, 0]) < .24))[0]:
        h = t.find_nearest(q.v[j].tolist(), .12)
        if h[0] is None: continue
        k = float(smooth(top + .030 - y[j], 0, .034)); want = np.array(h[0]) - np.array(h[1]) * .007; want[1] = q.v[j][1]; q.v[j] = q.v[j] * (1 - k) + want * k
    q.v += q.nrm * (.005 * np.exp(-((y - top - .040) / .018) ** 2))[:, None]; q.nrm = normals(q.v, q.tri); p.pieces[i] = q; return q
def creases(p, P, k=1.0):
    """How cloth falls, in metres of relief at canon points [P]: bunched inside the elbows, at the wrists, over the belt and over the shoes, pulled from the armpits and the crotch; smooth, long folds,
    sharp on their crests. The same for the shape of the piece and for its picture."""
    r = np.random.RandomState(p.seed * 31 + 5); P = np.asarray(P, float); K_ = r.randn(9, 3); K_ = K_ / np.linalg.norm(K_, axis=1, keepdims=True) * 2 * np.pi / r.uniform(.14, .34, 9)[:, None]; f0 = r.rand(9) * 6.28; n = np.sin(P @ K_.T + f0).sum(1) / 3.0; n2 = np.sin(P @ (K_[::-1].T * 1.7) + f0).sum(1) / 3.0; J = p.J
    pr = lambda a: (.5 + .5 * np.sin(a)) ** 2.0 - .375; o = np.zeros(len(P)); x, y, z = P.T; ax = J['UpperArm.L'][0]; t = arm_at(p)(P); arm = (t > .02) & (np.abs(x) > ax - .02)
    for s, sg in (('L', 1), ('R', -1)):
        a, b, w = J['UpperArm.' + s], J['LowerArm.' + s], J['Wrist.' + s]; m = arm & (x * sg > 0)
        if m.any(): u = norm(w - a); e1 = norm(np.array([0, 0, 1.0]) - u * u[2]); e2 = np.cross(u, e1); d = P[m] - a; ph = np.arctan2(d @ e2, d @ e1); T = t[m]; o[m] = pr(2 * np.pi * T * 3.1 + 1.5 * np.sin(ph + .6 * sg) + 1.7 * n[m]) * (.22 + 1.0 * np.exp(-((T - 1.02) / .22) ** 2) * (.65 + .35 * np.cos(ph)) + .75 * np.exp(-((T - 1.80) / .17) ** 2) + .35 * np.exp(-((T - .25) / .2) ** 2)) + .30 * n2[m]
    leg = ~arm & (y < J['UpperLeg.L'][1] + .02); q = leg_at(p)(P)
    if leg.any():
        c = np.where(x > 0, J['UpperLeg.L'][0], J['UpperLeg.R'][0]) * .95; ph = np.arctan2(x - c, z - J['LowerLeg.L'][2]); g = pr(2 * np.pi * q * 3.4 + 1.6 * np.sin(ph + .5) + 1.8 * n) * (.95 * np.exp(-((q - 1.90) / .15) ** 2) + .55 * np.exp(-((q - 1.02) / .17) ** 2) + .12); g += .45 * pr(2.0 * ph + 2.6 * n + q * 2.0) * smooth(q, .15, .6) * (1 - .4 * smooth(q, 1.5, 1.9)); cx, cy = x, y - J['UpperLeg.L'][1] + .10; rr = np.hypot(cx, cy); g += .85 * pr(np.arctan2(np.abs(cx), cy) * 5.5 + 1.6 * n) * np.exp(-(rr / .13) ** 2) * smooth(rr, .015, .05); o[leg] = (g + .30 * n2)[leg]
    tor = ~arm & ~leg
    if tor.any():
        g = .85 * pr(2 * np.pi * y / .070 + 1.5 * np.sin(x * 13) + 1.9 * n) * np.exp(-((y - 1.03) / .070) ** 2) + .30 * pr(2 * np.pi * (np.abs(x) * 5.5 + y * 3.0) + 2.0 * n) * (1 - smooth(y, 1.30, 1.42)); rx, ry = np.abs(x) - (ax - .015), y - (J['UpperArm.L'][1] - .075); rr = np.hypot(rx, ry); g += .75 * pr(np.arctan2(-ry, -rx) * 5.0 + 1.6 * n) * np.exp(-(rr / .12) ** 2) * smooth(rr, .01, .04); o[tor] = (g + .32 * n2)[tor]
    return o * .0048 * k
def hang_so(p, g, k=1.0, mesh=.8):
    """Gives a piece its folds: the shape now, the relief when it is painted."""
    h = creases(p, g.canon, k); g.v = g.v + g.nrm * (h * mesh)[:, None]; g.nrm = normals(g.v, g.tri); f = g.paint
    def paint(c):
        col = f(c); h = creases(p, c.P, k); c.height = (c.height if c.height is not None else 0) + h * (1.0 - .35 * mesh); return col * (1 + np.clip(h / (.0048 * max(k, .1)), -1, 1.5) * .045)[:, None]
    g.paint = paint; return g


def _finish(p, g, turn=.007, off=0.0, where=None):
    if off: loosen(g, off)
    fi, co = border(g); i = np.unique(np.concatenate([g.tri[fi, co], g.tri[fi, (co + 1) % 3]])); g.open_ = (g.v[i].copy(), g.canon[i].copy())
    if turn: rim(g, turn, where)
    lo, hi = g.canon[:, 1].min(), g.canon[:, 1].max(); p.hide(g, lambda c: (c[:, 1] > lo + .012) & (c[:, 1] < hi)); return g


def tee(p, paint, sleeve=None, off=0.0, budget=1900, women=False, long=False, skin=.032):
    """A T-shirt. [long]: long sleeves; [sleeve] under .2: none at all."""
    if long: g = p.wear('clothes/male_casualsuit02', lambda a, b, n: b > 1.45, paint, budget=budget, name='top')
    elif women: g = p.wear('clothes/female_casualsuit01', lambda a, b, n: b > 1.45, paint, budget=budget, name='top')
    else: g = p.wear('clothes/male_casualsuit06', lambda a, b, n: b > 1.45, paint, budget=budget, name='top')
    if sleeve is not None: g = sleeveless(p, g, sleeve * .1, skin) if sleeve < .2 else cut_sleeves(p, g, sleeve)
    return _finish(p, g, off=off)
def shirt(p, paint, sleeve=None, off=0.0, budget=2300, women=False):
    """A buttoned shirt with a collar; [sleeve]: where the sleeves end (None: at the wrist)."""
    g = p.wear('clothes/female_elegantsuit01' if women else 'clothes/male_casualsuit03', lambda a, b, n: b > 1.45, paint, budget=budget, name='top')
    if sleeve is not None: g = cut_sleeves(p, g, sleeve)
    return _finish(p, g, off=off)
def jacket(p, paint, budget=2200, off=0.0): g = p.wear('clothes/male_casualsuit05', lambda a, b, n: 1500 * 2 < n < 1700 * 2 or n < 30, paint, budget=budget, name='jacket'); return _finish(p, g, off=off)
def suit_top(p, paint, budget=3000): g = p.wear('clothes/male_elegantsuit01', lambda a, b, n: b > 1.45, paint, budget=budget, name='top'); return _finish(p, g, 0)
def suit_legs(p, paint, budget=1300): g = p.wear('clothes/male_elegantsuit01', lambda a, b, n: b < 1.3, paint, budget=budget, name='legs'); return hang_so(p, _finish(p, g), .75)
def trousers(p, paint, women=False, to=None, budget=1700, off=0.0, tight=False, folds=.8):
    g = p.wear('clothes/female_sportsuit01' if tight else 'clothes/female_casualsuit01' if women == 'slim' else 'clothes/male_casualsuit04', lambda a, b, n: a < .3 and b < 1.3, paint, budget=budget, name='legs')
    if to is not None: g = cut_legs(p, g, to)
    g = _finish(p, g, off=off, where=lambda c: c[:, 1] < .8); return hang_so(p, g, folds * (.55 if tight or women == 'slim' else 1.0)) if folds else g
def shoes(p, style, paint=None, budget=900, sock=None, bare=False):
    """shoes01/04 leather, 02 trainers for the hills, 03 low heels, 05/06 running shoes. The sock is the loose upper part of each."""
    g = p.wear('clothes/' + style, lambda a, b, n: b < .20 or n > 600, paint or as_is(), .62, budget, name='shoes'); k = p.wear('clothes/' + style, lambda a, b, n: b >= .20 and n < 600, flat(sock, .95), .3, 160, name='socks', hide=False) if sock else None; p.hide(g, (lambda c: c[:, 1] < .085) if bare else None); return g

# --- clothes: the paint -----------------------------------------------------------------------------------------------
def as_is(hue=None, k=1.0, dirt=.25, light=1.0):
    """The thing's own picture, tinted towards [hue]."""
    def f(c):
        col = sample(image(c.piece.src['col'], size=1024), c.uv)[:, :3]; L = col.mean(1, keepdims=True); c.rough[:] = .55
        if hue: col = col * (1 - k) + rgb(hue) * np.clip(L / max(.10, float(np.percentile(L, 70))), .25, 1.35) * k
        return soil(c, shade(c, col * light), dirt)
    return f
def plain(h, kind='cotton', dirt=.18, trim=None, more=None, hem=18, fold=1.0, seam=.14):
    """Cloth of one colour; [trim]: (colour, mm) round the open edges; [more](c, col): what is printed on it."""
    def f(c):
        col = np.tile(rgb(h), (c.n, 1)).astype(np.float32); c.nor[:, :2] *= fold
        if more: col = more(c, col)
        if trim: d, q = hemline(c); col = put(c, col, trim[0], 1 - smooth(d, trim[1] - 1, trim[1] + 1))
        col = weave(c, col, kind)
        if hem: col = hems(c, col, hem)
        if seam: col = seams(c, col, seam)
        return soil(c, shade(c, col), dirt)
    return f
def denim(h='#33425a', dirt=.25, k=.85, more=None):
    """The jeans' own picture (seams, pockets, wear), dyed."""
    def f(c):
        col = sample(image(c.piece.src['col']), c.uv)[:, :3]; L = col.mean(1, keepdims=True); m = np.median(L); dye = rgb(h) * (L / m) ** .9; col = col * (1 - k) + dye * k
        if more: col = more(c, col)
        c.rough[:] = .9; return soil(c, shade(c, col * (1 + .03 * grain(c, 5))[:, None]), dirt)
    return f
