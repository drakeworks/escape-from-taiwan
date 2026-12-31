"""WP-221: everybody. One function each: a body (sex, age, build, a face of its own), what it wears, how it has fared. Colours and things are those the story gave them (WP-168, WP-215)."""
import functools, math, os, sys, cv2, numpy as np
import human as H, skeleton as K
from person import *
from paint import *
from wardrobe import *
from extras import *
from designs import *
import faces, skins, grow, heads
CHAR = ['nose/nose-scale-horiz', 'nose/nose-scale-vert', 'nose/nose-width1', 'nose/nose-width2', 'nose/nose-width3', 'nose/nose-hump', 'nose/nose-volume', 'nose/nose-base', 'nose/nose-point', 'nose/nose-scale-depth', 'mouth/mouth-scale-horiz', 'mouth/mouth-scale-vert', 'mouth/mouth-lowerlip-volume', 'mouth/mouth-upperlip-volume', 'mouth/mouth-trans', 'mouth/mouth-cupidsbow', 'eyes/*-eye-scale', 'eyes/*-eye-trans', 'eyes/*-eye-corner1', 'eyes/*-eye-corner2', 'eyes/*-eye-bag', 'eyes/*-eye-eyefold', 'cheek/*-cheek-bones', 'cheek/*-cheek-volume', 'cheek/*-cheek-inner', 'chin/chin-width', 'chin/chin-height', 'chin/chin-prominent', 'chin/chin-bones', 'head/head-scale-horiz', 'head/head-scale-vert', 'head/head-scale-depth', 'forehead/forehead-scale-vert', 'forehead/forehead-temple', 'ears/*-ear-scale', 'ears/*-ear-wing', 'ears/*-ear-lobe', 'eyebrows/eyebrows-angle', 'eyebrows/eyebrows-trans', 'neck/neck-scale-horiz']
ENDS = [('-decr', '-incr'), ('-down', '-up'), ('-in', '-out')]
OVAL = ['head/head-oval', 'head/head-round', 'head/head-rectangular', 'head/head-square', 'head/head-triangular', 'head/head-invertedtriangular', 'head/head-diamond']


def face_of(seed, k=.42):
    """A face nobody else has: a little of everything, by its number."""
    r = np.random.RandomState(seed * 131 + 7); o = {}
    for n in CHAR:
        a = float(np.clip(r.randn() * k, -.85, .85))
        for lo, hi in ENDS:
            m = n + (hi if a > 0 else lo)
            if H.has(m.replace('*', 'l')): o[m] = abs(a) * (.6 if 'eye-scale' in n or 'mouth-scale-h' in n else .45 if 'head-scale' in n else .35 if 'eyebrows' in n or 'eye-corner' in n else .6 if 'nose-base' in n or 'nose-point' in n else 1); break
    o[OVAL[r.randint(len(OVAL))]] = .25 + .5 * r.rand(); return o
class Mien(dict): raw = {}
def mien(smile=0, sad=0, stern=0, brows=0, tired=0, wide=0, open_=0):
    """What a face says at rest."""
    raw = dict(smile=smile, sad=sad, stern=stern, brows=brows, tired=tired, wide=wide, open_=open_)
    e = 'expression/units/asian/'; o = {}
    if smile: o.update({e + 'mouth-corner-puller': smile, 'mouth/mouth-angles-up': smile * .5, 'eyes/*-eye-bag-incr': smile * .3})
    if sad: o.update({'mouth/mouth-angles-down': sad, e + 'eyebrows-left-inner-up': sad, e + 'eyebrows-right-inner-up': sad})
    if stern: o.update({e + 'eyebrows-left-down': stern, e + 'eyebrows-right-down': stern, e + 'mouth-compression': stern * .4})
    if brows: o.update({e + 'eyebrows-left-up': brows, e + 'eyebrows-right-up': brows})
    o.update({e + 'eye-left-closure': .10 + tired * .30, e + 'eye-right-closure': .10 + tired * .30})   # nobody stares
    if tired: o['eyes/*-eye-bag-incr'] = tired
    if wide: o.update({e + 'eye-left-opened-up': wide, e + 'eye-right-opened-up': wide})
    if open_: o[e + 'mouth-open'] = open_
    o = Mien(o); o.raw = raw; return o
AGE = [(20, .47), (25, .5), (90, 1.0)]
def ages(years, woman): t = 'f' if woman else 'm'; k = np.interp(years, [22, 34, 52, 60, 74], [0, .45, 1, 1.25, 2]); l = ['y' + t, 'm' + t, 'o' + t]; i = min(int(k), 1); f = k - i; return tuple((a, b) for a, b in ((l[i], 1 - f), (l[i + 1], f)) if b > .01)


def make(name, woman, years, tone, seed, weight=.5, muscle=.5, face={}, look=None, prop=.5, bust=None, k=None):
    k = ((.18 if years < 30 else .26) if woman else .28 if years < 30 else .38) if k is None else k
    if woman: face = dict({'nose/nose-scale-horiz-decr': .35, 'nose/nose-volume-decr': .3, 'eyes/*-eye-scale-incr': .30 if years < 45 else .12, 'eyebrows/eyebrows-angle-up': .0, 'expression/units/asian/eyebrows-left-up': .18, 'expression/units/asian/eyebrows-right-up': .18, 'mouth/mouth-angles-up': .15}, **face)
    mac = H.macro(0 if woman else 1, float(np.interp(years, [a for a, _ in AGE], [b for _, b in AGE])), muscle, weight, .5, prop); d = face_of(seed, k)
    for x in (face, look or {}):
        for n, v in x.items():
            for lo, hi in ENDS:   # what is said outright replaces what chance gave
                for e, o in ((lo, hi), (hi, lo)):
                    if n.endswith(e): d.pop(n[:-len(e)] + o, None)
            d[n] = v
    p = Person(name, 'women' if woman else 'men', mac, {}, seed); p.years, p.tone_, p.woman = years, tone, woman
    e = heads.H[name]; faces.set_on(p, faces.who(*e['scan']), heads.mood_of(name, getattr(look, 'raw', {})), own=e.get('own', .45))
    return p
def flesh(p, brow=None, hair_col='#1d1815', roots=True, feet=False, budget=None, limbs=None, hands=None, eye={}, dens=(1.75, 1.15, .8), brow_col=None, lip=None, lip_a=None, scalp=None, shadow=None, oily=.0, stubble=.0, stub_col=None, blush=.0, extra=None):
    """The bare parts and the eyes, after the clothes: as heads.py and the years have them."""
    e = heads.H[p.name]; n = e.get('n', .5); g = e.get('brow_grey'); col = heads.colour(g, brow_col or hair_col); root = heads.colour(e.get('root_grey'), getattr(p, 'hair_col', hair_col)); a = dict(tone=p.tone_, age=ages(p.years, p.woman), years=p.years, woman=p.woman, root_col=root, seed=p.seed, brow=dict(col=col, **e.get('brow', {})), roots=getattr(p, 'rooted', None), comb=getattr(p, 'combed', None), oily=oily, stubble=stubble, blush=blush, extra=extra)
    if lip: a.update(lip=lip)
    a.update(lip_a=.46 + .3 * (lip_a or 0)); a.update(stub_col=stub_col or ('#2a2422' if p.years < 50 else '#5d5650')); a.update(e.get('skin', {})); s = skins.skin(**a); b = budget or (9600, 1500, 1600); faces.bare(p, s, limbs or s, hands or s, skins.eyes(**dict(eye, **e.get('eye', {}))), budget=(int(np.interp(n, [.4, 1.0], [7600, 10000])), b[1], b[2]), dens=dens, feet=feet); return p
def grey(k, dark='#241d19', light='#d6d3cc'): a, b = rgb(dark), rgb(light); c = a * (1 - k) + b * k; return '#%02x%02x%02x' % tuple(int(x * 255) for x in c)
BTN = [1.40 - .078 * i for i in range(6)]
W_BTN = [1.375 - .070 * i for i in range(6)]
NAME = lambda t, s=0, **k: card(t, seed=s, **k)


# --- the story ----------------------------------------------------------------------------------------------------------
def zhen():
    p = make('zhen', False, 25, '#d9a57f', 1, .42, .56, {'chin/chin-width-decr': .55, 'nose/nose-width1-decr': .3, 'nose/nose-scale-horiz-decr': .2, 'eyes/*-eye-scale-incr': .12, 'head/head-oval': .55, 'cheek/*-cheek-volume-decr': .35, 'cheek/*-cheek-bones-incr': .25, 'chin/chin-prominent-incr': .15}, mien(stern=.08), k=.10)
    P = many(bands((1.262, 1.300, '#1f8a5b'), (1.214, 1.240, '#1b62a8')), sleeve_bands((.52, .60, '#1f8a5b')), lambda c, col: put(c, col, '#1f8a5b', (c.P[:, 1] > 1.49) * (c.isl == collar_isl(c)) * 1.0) if False else collar_paint(c, col, '#1f8a5b'), buttons(BTN, '#cfd3cb'), badge(card('#1b62a8', name='林振', seed=1), .088, 1.355, .056, .034))
    shirt(p, plain('#e4e6e0', more=P, dirt=.22), .62); trousers(p, denim('#333c4b')); shoes(p, 'shoes05', as_is('#5a6066', .8)); h = '#231d1a'
    hair(p, 'short01', h); flesh(p, 'eyebrow012', h); return p
def shorten(p, g, y):
    i = p.pieces.index(g); q = clip(g, g.canon[:, 1] - y); q.budget, q.dens = g.budget, g.dens; p.pieces[i] = q; return q
def collar_set(c):
    """The pieces of a shirt's pattern that are its collar: they lie wholly near the neck."""
    y, x = c.P[:, 1], np.hypot(c.P[:, 0], c.P[:, 2] - c.person.J['Neck'][2] - .02); return [i for i in np.unique(c.isl) if y[c.isl == i].min() > 1.42 and x[c.isl == i].max() < .16]
def collar_paint(c, col, h):
    """The collar of a shirt in another colour: what stands above the shoulders round the neck."""
    J = c.person.J; y = c.P[:, 1]; r = np.hypot(c.P[:, 0], c.P[:, 2] - J['Neck'][2] - .02); k = c.piece.collar if hasattr(c.piece, 'collar') else None
    if k is None:   # the pieces of the pattern that lie wholly near the neck
        k = set(); lo = {}
        for i in np.unique(c.isl): m = c.isl == i; lo[i] = (y[m].min(), r[m].max(), m.sum())
        k = {i for i, (a, b, n) in lo.items() if a > 1.42 and b < .16}
    return put(c, col, h, np.isin(c.isl, list(k)) * 1.0)


def ah_hui():
    p = make('ah_hui', True, 52, '#d0a07a', 11, .68, .45, {'head/head-round': .4}, mien(smile=.18, tired=.15)); f = flowers(['#d9a9b8', '#c06f8a', '#e6d3c0'], .022, .036, '#5d7a52', 4)
    g = tee(p, plain('#8c4a63', more=many(f)), None, off=.0); l = trousers(p, plain('#3f3b45', 'twill', hem=14), True); shoes(p, 'shoes06', plain_shoe('#3a5a7a')); h = grey(.32, '#2c241f')
    sleeves_(p, '#5a7f8c', .98, 1.86, trim='#3f5e69'); ap = '#d9cfae'; mark = many(disc(0, 1.27, .042, '#b5402e'), disc(0, 1.27, .034, ap), text('福', 0, 1.27, '#b5402e', width=.046))
    apron(p, g, [l][0], plain(ap, 'twill', .35, hem=10, more=mark), low=.62); bob(p, h); flesh(p, 'eyebrow004', h, lip='#b1574f', lip_a=.5, blush=.35); return p
def bob(p, h, low=-.075, brow=.066, style='bob02', tight=.95, flip=False):
    return heads.hair_of(p, h)
def sit(p, tight=.95, over_=.014):
    top = skull(p)['top'] - p.J['Head'][1] + over_
    def f(v): v = (v - [0, .06, 0]) * [tight, 1.0, tight] + [0, .06, 0]; y = v[:, 1]; hi = y.max(); k0 = top - .045; v[:, 1] = np.where(y > k0, k0 + (y - k0) * min(1.0, (top - k0) / max(hi - k0, 1e-3)), y); return v
    return f
def plain_shoe(h, dirt=.3): return as_is(h, .85, dirt)
def sleeves_(p, h, a, b, trim=None, off=.006, kind='cotton', more=None):
    """Something drawn over the bare arms from [a] to [b]: sleeve covers, an armband, a bandage."""
    f = arm_at(p); t = p.bt; m = np.abs(p.canon[t].mean(1)[:, 0]) > .22; g = Piece('sleeves', p.v, p.canon, p.W, t, p.vt[p.buv], None, .8, budget=700).take(np.nonzero(m & (p.canon[t].mean(1)[:, 1] > .9))[0]); x = f(g.canon); g = clip(g, np.minimum(x - a, b - x)); loosen(g, off, 5, .5); rim(g, .005); g.dens, g.budget = .8, 700; q = f(p.canon); p.hidden[(q > a + .05) & (q < b - .05) & (np.abs(p.canon[:, 0]) > .22)] = True
    def tr(c, col): d, _ = hemline(c); return put(c, col, trim, 1 - smooth(d, 10, 11)) if trim else col
    g.paint = plain(h, kind, .25, hem=8, more=many(tr, more)); p.pieces.append(g); return g


UNI = '#a9bfd2'
def kao(name='kao'):
    lu_ = name == 'lu'; p = make(name, False, 64 if not lu_ else 61, '#c99772', 2 if not lu_ else 77, .60 if not lu_ else .30, .48, {'head/head-square': .4} if not lu_ else {'head/head-rectangular': .5}, mien(tired=.25, smile=.10)); h = grey(.72)
    dk = '#93abc0'; ep = lambda c, col: epaulettes(c, col, '#232a38', '#c9a340')
    shirt(p, plain(UNI, more=many(lambda c, col: collar_paint(c, col, '#b8cbdb'), pocket(.088, 1.345, .092, .105, dk, .030, '#23262e'), pocket(-.088, 1.345, .092, .105, dk, .030), buttons(BTN, '#7f97ad'), ep, poly([(-.120, 1.352), (-.058, 1.352), (-.058, 1.368), (-.120, 1.368)], '#232a38', rough=.4), star(.090, 1.374, .015, '#c9a340'), patch('#232a38', '#c9a340'))), .66)
    l = trousers(p, plain('#232a38', 'twill', hem=0, seam=.10)); belt(p, l); shoes(p, 'shoes04'); 
    hair(p, 'short04', h)
    flesh(p, 'eyebrow009', h, stub_col='#b7b2aa')
    if not lu_: peaked(p, '#232a38', '#0d0d10', '#c9a340')
    return p
def lu(): return kao('lu')
def under_cap_at(p, dy=.012): return under_cap(p, dy)
def epaulettes(c, col, h, pip=None, n=2, x0=.085, x1=.165):
    """Boards on the shoulders, with pips."""
    x = np.abs(c.P[:, 0]); z = c.P[:, 2] - (c.person.J['UpperArm.L'][2] + .010); up = smooth(c.N[:, 1], .15, .40); e = c.mm * .0006; up = up * ~np.isin(c.isl, collar_set(c)); k = smooth(np.minimum(np.minimum(x - x0, x1 - x), .024 - np.abs(z)), -e, e) * up; col = put(c, col, h, k); c.height = (c.height if c.height is not None else 0) + k * .001
    if pip:
        for i in range(n): d = np.hypot(x - x1 + .016 + .018 * i, z); q = (1 - smooth(d, .0058, .0066)) * up; col = put(c, col, pip, q); c.rough = np.where(q > .5, .3, c.rough)
    return col
def cuffs(n):
    """A pilot's rank: gold braid round the ends of the sleeves."""
    def f(c, col):
        x = arm_at(c.person)(c.P); L = np.linalg.norm(c.person.J['Wrist.L'] - c.person.J['LowerArm.L']); d = (1.90 - x) * L; e = c.mm * .0006; b = np.zeros(c.n)
        for i in range(n): b = np.maximum(b, smooth(.0045 - np.abs(d - .012 - .0165 * i), -e, e))
        b = b * (x > 1.0); c.height = (c.height if c.height is not None else 0) + b * .0010; c.rough = np.where(b > .5, .42, c.rough); return put(c, col, GOLD, b * (.86 + .14 * np.sin((c.P[:, 1] + c.P[:, 2]) * 5200)))
    return f
def patch(h, pip, t=.42):
    """A round patch on each upper arm."""
    def f(c, col):
        J = c.person.J; s = np.where(c.P[:, 0] > 0, 1, -1); a, b = J['UpperArm.L'], J['LowerArm.L']; q = a + (b - a) * t; m = c.P * np.stack([s, np.ones(c.n), np.ones(c.n)], 1); u = norm(b - a); r = m - q; x = r @ u; y = r[:, 2]; out = (c.N * np.stack([s, np.ones(c.n), np.ones(c.n)], 1)) @ norm(np.array([-u[1], u[0], 0])) * 1.0; d = np.hypot(x, y * 1.15); out = out * (arm_at(c.person)(c.P) > .12); k = (1 - smooth(d, .0285, .0295)) * (out > .35); col = put(c, col, h, k); k = (1 - smooth(np.abs(d - .021), .0012, .0018)) * (out > .35); col = put(c, col, pip, k); return put(c, col, pip, (1 - smooth(d, .009, .010)) * (out > .35))
    return f
def star(x, y, r, h): return poly([(x + (r if i % 2 == 0 else r * .5) * math.sin(i * math.pi / 5), y + (r if i % 2 == 0 else r * .5) * math.cos(i * math.pi / 5)) for i in range(10)], h, rough=.3)
def belt(p, l, h='#1a1b20', buckle='#b9b4a6', y=None):
    """A belt round the trousers' waist."""
    top_ = [q for q in p.pieces if q.name == 'top' and not getattr(q, 'suit', False)]; (tuck(p, top_[0], l) if top_ else None); y1 = l.canon[:, 1].max() + .002 if y is None else y; g = over(p, l, 'belt', lambda c: np.minimum(c[:, 1] - (y1 - .036), y1 - c[:, 1]), None, .005, .004, 1, 300, .8)
    def f(c): c.rough[:] = .42; col = np.tile(rgb(h), (c.n, 1)) * (1 + .06 * cloud(c, .02, 4))[:, None]; col = shade(c, stitch(c, np.abs(c.P[:, 1] - (y1 - .018)) * 1000, 13.5, col, .25)); k = np.maximum(np.abs(c.P[:, 0]) - .024, np.abs(c.P[:, 1] - (y1 - .018)) - .017); q = (k < 0) * (c.P[:, 2] > .1); i = (k < -.006) * q; m = (q > 0) & (i < 1); col[m] = rgb(buckle) * 1.0; c.rough[m] = .28; return col
    g.paint = f; return g


def maya():
    p = make('maya', True, 34, '#a9714c', 12, .46, .52, {'nose/nose-width3-incr': .4, 'mouth/mouth-upperlip-volume-incr': .5}, mien(stern=.05)); scrubs(p, '#3f8f8b', '#357a78', '#2c6d6a', [badge(card('#c2453a', 190, 280, 'MAYA', '#a9714c', seed=12), -.082, 1.225, .044, .064), pocket(.078, 1.315, .078, .085, '#46999a', None, '#e9e7de')]); shoes(p, 'shoes05', as_is('#e8e6e0', .6)); h = '#1c1513'
    h = '#2b211c'; hair(p, 'ponytail01', h); flesh(p, 'eyebrow011', h, lip='#9c4f44'); steth(p); return p
def scrubs(p, top, legs, edge_, more=[], sleeve=None):
    """A hospital's cotton suit: a V at the neck, short sleeves, a pocket."""
    v = lambda c, col: put(c, col, edge_, vneck(c, 0, .010))
    g = tee(p, plain(top, more=many(v, *more), hem=16), sleeve, off=.003); i = p.pieces.index(g); p.pieces[i] = q = clip(g, -vcut(g.canon, p)); q.budget, q.dens = g.budget, g.dens; rim(q, .004, lambda c: (c[:, 1] > 1.36) & (np.abs(c[:, 0]) < .12)); p.hidden[(np.abs(p.canon[:, 0]) < .10) & (p.canon[:, 1] > 1.36) & (p.canon[:, 2] > .02)] = False; l = trousers(p, plain(legs, hem=16), p.woman); return q, l
def vcut(c, p, deep=1.405, top=1.56, w=.070): y = c[:, 1]; k = np.clip((y - deep) / (top - deep), 0, 1); x = w * k ** .85; return np.where((c[:, 2] > .02) & (y > deep), np.maximum(-.02, x - np.abs(c[:, 0])), -.02)
def vneck(c, a, b): P = c.P; y = P[:, 1]; k = np.clip((y - 1.405) / .155, 0, 1); d = np.abs(P[:, 0]) - .070 * k ** .85; return ((d < b) & (P[:, 2] > .05) & (y > 1.392 - (np.abs(P[:, 0]) < .012) * .012)) * 1.0
def steth(p): q = over_shoulders(p, 1.30, 1.53, .072, 0, .005, sharp=.8); tube(p, 'steth', q, .0042, flat('#2b2d33', .35, .4), 7); e = q[0]; a = np.linspace(0, 2 * np.pi, 18, endpoint=False); r = [(0, .010), (.014, .010), (.016, .006), (.016, 0)]; sheet(p, 'bell', [[e + [k * math.sin(x), -.018 + k * math.cos(x), h] for x in a] for k, h in r], metal('#c4c7ca', .25), None, True, .8, True)


def captain_chen():
    p = make('captain_chen', False, 63, '#b87f58', 22, .66, .58, {'head/head-square': .5, 'nose/nose-width3-incr': .5}, mien(tired=.2, stern=.1)); g = tee(p, plain('#c9b78f', dirt=.45, hem=16)); l = trousers(p, plain('#5b5648', 'twill', .5, hem=16), to=1.60); shoes(p, 'shoes04', flat('#dcd8ca', .4)); boots(p, '#e2ded0', 1.50, .4)
    waistcoat(p, g, plain('#39506b', 'twill', .4, hem=12, more=many(pocket(.105, 1.30, .080, .085, '#33485f', .028), pocket(-.105, 1.30, .080, .085, '#33485f', .028), pocket(.115, 1.13, .095, .10, '#33485f', .03), pocket(-.115, 1.13, .095, .10, '#33485f', .03))), .030, .013); h = grey(.62); hair(p, 'short04', h, drop=under_cap_at(p)); flesh(p, 'eyebrow009', h, stubble=.75, stub_col='#8d8983', oily=.4); ballcap(p, '#2c3e55', '#223146', '#e8e2cf'); return p


def dr_lin():
    p = make('dr_lin', True, 44, '#dcb08e', 13, .36, .42, {'head/head-oval': .4}, mien(tired=.2)); w = '#e3e2dc'; inner = '#7f97b5'
    g = shirt(p, plain(w, dirt=.14, more=many(lambda c, col: put(c, col, inner, vneck(c, 0, -.004) * (np.abs(c.P[:, 0]) < .07)), badge(card('#0d7f78', name='林醫師', seed=13), .085, 1.33, .056, .034), pocket(.088, 1.300, .085, .09))), women=True); g = shorten(p, g, 1.065); l = trousers(p, plain('#30333d', 'twill', hem=0), True); shoes(p, 'shoes03')
    zc = p.J['UpperLeg.L'][2] + .02; s = skirt_of(p, 'coat', lambda c: np.minimum(np.minimum(c[:, 1] - .56, 1.09 - c[:, 1]), np.where(c[:, 2] > zc, np.abs(c[:, 0]) - .022 - .04 * np.clip(1.0 - c[:, 1], 0, 1), .05)), plain(w, 'twill', .2, hem=16, more=many(pocket(.135, .93, .14, .15), pocket(-.135, .93, .14, .15))), .0, .86, 900, waves=.014); fall(p, s, g, l); h = grey(.22); bob(p, h, -.060, .062, 'bob01', 1.0); flesh(p, 'eyebrow004', h, lip='#a8665b'); glasses(p, '#2a2320', .0225, .86); return p


def wang():
    p = make('wang', False, 72, '#c69270', 26, .62, .5, {'head/head-round': .3}, mien(smile=.25)); j = '#6e2026'; g = '#d9b04a'; knots = []
    for i in range(6): y = 1.02 + i * .078; knots += [poly([(-.036, y - .0035), (.036, y - .0035), (.036, y + .0035), (-.036, y + .0035)], g), disc(0, y, .0080, g)]
    t = tee(p, plain(j, 'silk', .10, hem=10, more=many(silk_pattern('#7f2a30'), poly([(-.0018, .95), (.0018, .95), (.0018, 1.55), (-.0018, 1.55)], '#4c1418'), *knots, sleeve_bands((1.86, 2.0, g)))), long=True, off=.006); l = suit_legs(p, plain('#3c3a3d', 'twill', hem=0)); shoes(p, 'shoes04'); stand(p, j); q = over_shoulders(p, 1.23, 1.53, .070, 0, .007); tube(p, 'beads', q, .0066, beads('#4a2a1a', .0135), 7); h = grey(.93); hair(p, 'short02', h); flesh(p, 'eyebrow009', h, stubble=.0, blush=.4); beard(p, h); return p
def silk_pattern(h):
    def f(c, col):
        u, v = c.um[:, 0] / .055, c.um[:, 1] / .055; iu = np.floor(u); iv = np.floor(v); x = (u - iu - .5) + 0, (v - iv - .5); d = np.hypot(*x); t = np.arctan2(x[1], x[0]); k = smooth(.36 + .05 * np.cos(4 * t) - np.abs(d - .22) * 3.2, .28, .36) + (d < .07); c.rough -= .10 * np.clip(k, 0, 1); return put(c, col, h, np.clip(k, 0, 1) * .75)
    return f
def neckline(p, g, n=40):
    """The open edge of a top round the neck, as a ring: the front first, then to their left."""
    v, c = g.open_; zc = p.J['Neck'][2]; m = (c[:, 1] > 1.44) & (np.hypot(c[:, 0], c[:, 2] - zc) < .15); v = v[m]; a = np.arctan2(v[:, 0], v[:, 2] - zc) % (2 * np.pi); r = np.hypot(v[:, 0], v[:, 2] - zc); t = 2 * np.pi * np.arange(n) / n; o = np.argsort(a); R = np.interp(t, a[o], r[o], period=2 * np.pi); Y = np.interp(t, a[o], v[o, 1], period=2 * np.pi)
    for _ in range(3): R, Y = [(np.roll(q, 1) + 2 * q + np.roll(q, -1)) / 4 for q in (R, Y)]
    return np.stack([np.sin(t) * R, Y, zc + np.cos(t) * R], 1)
def stand(p, h, tall=.036, kind='silk'):
    """A collar that stands on the neckline of the top."""
    g = [q for q in p.pieces if q.name == 'top'][-1]; a = neckline(p, g); m = np.array([0, 0, p.J['Neck'][2]]); k = neck_base(p, 1.505, 1.575, tall * .8, .009); r = lambda q, o: q + norm((q - m) * [1, 0, 1]) * o; b = a + [0, tall, 0]; ra = np.linalg.norm((a - m)[:, [0, 2]], axis=1); rk = np.linalg.norm((k - m)[:, [0, 2]], axis=1); f = np.maximum(rk, ra * .80) / ra; b[:, [0, 2]] = (a - m)[:, [0, 2]] * f[:, None] + m[[0, 2]]
    sheet(p, 'stand', [r(a, .001) - [0, .010, 0], r(a, .004) + [0, .004, 0], (a + b) / 2 + norm((a - m) * [1, 0, 1]) * .002, b, r(b, -.0045), r(a, -.006)], plain(h, kind, .1, hem=0, seam=0), None, True, .9, True)
def beard(p, h, long=.02, wide=1.0):
    return


def lulu():      # the voice on the radio
    p = make('lulu', True, 26, '#e2b896', 14, .36, .46, {'eyes/*-eye-scale-incr': .3, 'head/head-invertedtriangular': .4}, mien(smile=.15, brows=.1)); y = '#c9b24a'; dk = '#2a2430'
    tee(p, plain(y, more=many(disc(0, 1.30, .056, dk), disc(0, 1.30, .045, y), poly([(-.020, 1.272), (.031, 1.30), (-.020, 1.328)], dk)), hem=16), .50); l = trousers(p, ripped(denim('#2d2c35'), p, [(.155, .60, .085, .022, 0), (-.16, .56, .08, .020, 0), (.15, .70, .07, .015, 0), (-.14, .72, .06, .014, 0)]), 'slim', to=1.55); shoes(p, 'shoes03'); boots(p, '#26242b', 1.38, .32, .007); h = '#2a2430'
    bob(p, h, -.085, .050, 'bob02', .97); streak(p, '#8a3f8f'); flesh(p, 'eyebrow011', h, lip='#b03a4c', lip_a=.8, eye=dict(iris='#4a2a18'), shadow=None); phones(p, '#26262c', '#8a3f8f'); return p
def ripped(paint, p, at):
    """Holes worn through at the knees: skin, white threads across."""
    def f(c):
        col = paint(c); x, y = c.P[:, 0], c.P[:, 1]; n = cloud(c, .02, 51) * .25; fr = c.N[:, 2] > .2
        for (cx, cy, w, h, _) in at: d = np.hypot((x - cx) / (w / 2), (y - cy) / (h / 2)) + n; k = (1 - smooth(d, .92, 1.0)) * fr; t = smooth(np.sin(c.um[:, 1] * 2600 + 3 * cloud(c, .03, 52)), .1, .8) * smooth(d, .1, .8); sk = rgb(p.tone_) * .86; o = sk * (1 - t[:, None] * .75) + np.array([.82, .82, .84]) * t[:, None] * .75; col = col * (1 - k[:, None]) + o * k[:, None]; e = np.exp(-((d - 1.02) / .10) ** 2) * fr; col = col * (1 - .4 * e[:, None]) + .75 * .4 * e[:, None]
        return col
    return f
def streak(p, h):
    return
def phones(p, h, cup):
    """Headphones round the neck."""
    q = neck_base(p, 1.512, 1.585, .012, .036); n = len(q); a = 2 * np.pi * np.arange(n) / n; m = np.abs(np.where(a > np.pi, a - 2 * np.pi, a)) > .62; o = np.argsort(np.where(a < .62, a + 2 * np.pi, a)); o = [i for i in o if m[i]]; tube(p, 'band_', q[o], .0055, flat(h, .4), 8, None, False, .6)
    for e, nx in ((q[o[0]], q[o[1]]), (q[o[-1]], q[o[-2]])):
        d = norm(e - nx); s = np.sign(e[0]); ax = norm(np.array([s * .35, .15, 1.0])); u = norm(np.cross(ax, [0, 1, 0])); w = np.cross(u, ax); C = e + d * .022 + ax * .008; T = np.linspace(0, 2 * np.pi, 22, endpoint=False); rows = [[C + (u * math.cos(t) + w * math.sin(t)) * r + ax * z for t in T] for r, z in ((.0, .016), (.018, .016), (.026, .010), (.028, .0), (.026, -.010), (.018, -.013), (.0, -.013))]; sheet(p, 'cup', rows, lambda c, C=C, ax=ax: (c.rough.__setitem__(slice(None), .4), shade(c, np.where((((c.P - C) @ ax) > .009)[:, None], rgb(cup), rgb(h))))[1], None, True, .8, False)


NAVY = '#26324f'; GOLD = '#d2ae4a'
def pilot(name, woman, years, tone_, seed, weight, face, look, stripes_, hair_, lip=None, extra=None, **k):
    p = make(name, woman, years, tone_, seed, weight, .5, face, look); tie_ = lambda c, col: col; rows = [(1.80 + .065 * i, 1.835 + .065 * i, GOLD) for i in range(stripes_)]
    suit(p, NAVY, '#eceae4', '#15181f', many(sleeve_bands(*rows), wings(.088, 1.375, GOLD), extra)); shoes(p, 'shoes03' if woman else 'shoes04'); hair_(p); flesh(p, **k); peaked(p, NAVY, '#121318', GOLD); return p
def wings(x, y, h): return many(poly([(x - .046, y + .006), (x - .010, y + .009), (x - .010, y - .006), (x - .030, y - .004)], h, rough=.3), poly([(x + .046, y + .006), (x + .010, y + .009), (x + .010, y - .006), (x + .030, y - .004)], h, rough=.3), disc(x, y, .0085, h))
def suit(p, h, shirt_='#eceae4', tie_='#15181f', more=None, legs=None, pattern=None, dirt=.06, kind='wool'):
    """Jacket, shirt and tie are one piece of MakeHuman's; the picture says which is which."""
    def f(c):
        o = sample(image(c.piece.src['col']), c.uv)[:, :3]; L = o.mean(1); ti = tie_mask(c, o); white = smooth(L, .30, .55) * (1 - ti); col = np.tile(rgb(h), (c.n, 1)).astype(np.float32); base = np.clip(L / .155, .35, 1.7); col = weave(c, col, kind)
        if pattern: col = pattern(c, col)
        if more: col = more(c, col)
        col = col * (.55 + .45 * base)[:, None]; w = rgb(shirt_) * (.72 + .28 * np.clip(L / .95, 0, 1.05))[:, None]; col = col * (1 - white[:, None]) + w * white[:, None]; t = rgb(tie_) * (.92 + .16 * cloud(c, .02, 6) + .05 * np.sin((c.um[:, 0] + c.um[:, 1]) * 5000))[:, None]; col = col * (1 - ti[:, None]) + t * ti[:, None]; c.rough = np.where(ti > .5, .5, np.where(white > .5, .8, .88)); return soil(c, shade(c, col), dirt)
    g = suit_top(p, f); l = suit_legs(p, plain(legs or h, kind, dirt, hem=0, seam=.08)); return g, l
TIE = [(196, 166), (244, 170), (241, 222), (213, 282), (151, 369), (136, 378), (145, 330), (157, 268), (181, 222), (179, 196)]
@functools.lru_cache(None)
def tie_pic():
    m = np.zeros((2048, 2048), np.uint8); cv2.fillPoly(m, [np.array([(600 + x, y) for x, y in TIE], np.int32)], 255); return cv2.GaussianBlur(m, (0, 0), 1.2)
def tie_mask(c, o): return sample(tie_pic(), c.uv)[:, 0]
def amy(): return pilot('amy', True, 36, '#d8a985', 15, .42, {'head/head-oval': .4}, mien(stern=.08), 3, lambda p: bob(p, '#241e1c', -.075, .066, 'bob02', .92) if False else bun(p, '#241e1c', True), brow='eyebrow004', hair_col='#241e1c', lip='#ad625a')
def bun(p, h, cap=False, size=.030, low=.045):
    return heads.hair_of(p, h)


def ho():
    r = many(*[poly([(x0, y0), (x0 + .019, y0), (x0 + .019, y0 + .0105), (x0, y0 + .0105)], h, rough=.5) for k, row in enumerate((('#b5402e', '#e8d9a0', '#3a6aa0'), ('#3f8f5f', '#d2ae4a', '#b5402e'))) for i, h in enumerate(row) for x0, y0 in ((.060 + i * .0205, 1.345 + k * .012),)])
    return pilot('ho', False, 55, '#c8966f', 23, .55, {'head/head-square': .4, 'chin/chin-width-incr': .3}, mien(stern=.25), 4, lambda p: hair(p, 'short04', grey(.4), drop=under_cap_at(p)), extra=many(r, cuffs(4)), brow='eyebrow012', hair_col=grey(.3), stubble=.10)


def victor(name='victor', dead_=False):
    p = make('victor' if not dead_ else name, False, 48, '#dcae8b', 25, .44, .5, {'head/head-oval': .5, 'chin/chin-prominent-incr': .3, 'cheek/*-cheek-bones-incr': .3}, mien(smile=.12) if not dead_ else DEADM); suit(p, '#33353f', '#f0efeb', '#6d1f2a', many(poly([(.062, 1.362), (.100, 1.369), (.094, 1.384), (.082, 1.376), (.072, 1.384)], '#f0efeb'), disc(-.074, 1.43, .0065, '#1ba39a')), dirt=.02); shoes(p, 'shoes04', as_is('#1d1614', .6, .02)); h = grey(.25); hair(p, 'short04', h)
    return p if dead_ else flesh(p, 'eyebrow010', h, stubble=.04)


def ko():
    p = make('ko', False, 46, '#c08c67', 42, .52, .72, {'head/head-square': .6, 'chin/chin-width-incr': .4}, mien(stern=.4)); armour(p, '#3a3e46', '#1c1d21', '#0f8a83', '#d2ae4a', helmet=False); h = '#262322'; hair(p, 'short04', h, shape=lambda v: v * [.985, .97, .985]); flesh(p, 'eyebrow012', h, stubble=.55, extra=scar(p)); return p
def scar(p):
    """An old cut through the left brow and down the cheek (on the scan's own picture)."""
    def f(c, col):
        if c.piece.name != 'head': return col
        u, v = c.uv[:, 0], c.uv[:, 1]; d = np.abs((u - .668) + (v - .66) * .16 - .0022 * np.sin(v * 70) - .0009 * np.sin(v * 210)); k = smooth(.0042 - d, -.0016, .0016) * smooth(np.minimum(v - .545, .775 - v), 0, .02); e = np.exp(-(d / .0075) ** 2) * smooth(np.minimum(v - .545, .775 - v), 0, .02); c.height = -blur(c, k * .00022, .25) + blur(c, (e - k).clip(0) * .00010, .3); return put(c, col * (1 - .10 * e)[:, None], '#d3a08a', k * .62)
    return f


def fei():
    p = make('fei', False, 45, '#b98460', 24, .72, .55, {'head/head-square': .4, 'nose/nose-width3-incr': .5}, mien(smile=.2, stern=.1)); c0 = '#23444f'
    shirt(p, plain(c0, 'silk', .15, more=many(flowers(['#d98a3d', '#e6d9b8', '#a83a34'], .040, .055, '#3f6b5a', 9), lambda c, col: collar_paint(c, col, '#1d3a44') if False else col, buttons(BTN, '#e6d9b8'))), .70); trousers(p, plain('#6b6252', 'twill', .3, hem=14)); shoes(p, 'shoes01', as_is('#4a3c30', .7)); h = '#241f1d'; hair(p, 'short01', h, shape=lambda v: v * [1, 1.0, 1]); flesh(p, 'eyebrow012', h, stubble=.45, limbs=tattoo(p, h)); q = over_shoulders(p, 1.33, 1.53, .072, 0, .004); tube(p, 'chain', q, .0030, metal('#e0b64c', .25), 6); return p
def tattoo(p, h):
    """Inked forearms, wrist to elbow: a carp's scales, dark at the root and bare at the edge, between bands of cloud."""
    s = skin(tone=p.tone_, age=ages(p.years, p.woman), brow=None)
    def f(c):
        col = s(c); t = arm_at(p)(c.P); k = smooth(t, .62, .66) * (1 - smooth(t, 1.80, 1.83)) * (np.abs(c.P[:, 0]) > .22); J = p.J; sg = np.where(c.P[:, 0] > 0, 1.0, -1.0); a = J['LowerArm.L']; b = J['Wrist.L']; ax = norm(b - a); e1 = norm(np.array([0, 0, 1.0]) - ax * ax[2]); e2 = np.cross(ax, e1); q = c.P * np.stack([sg, 0 * sg + 1, 0 * sg + 1], 1) - a; ph = np.arctan2(q @ e2, q @ e1)
        nu = 9; v = (t - .6) * 13.0; r = np.floor(v); d = np.full(c.n, 9.0); top = np.zeros(c.n); u0 = ph / (2 * np.pi) * nu          # scales, row over row
        for dr in (0, 1):
            rr = r - dr; x = (u0 + .5 * (rr % 2)) % 1 - .5; y = v - rr; dd = np.hypot(x, y * .62) / .62; m = (dd < 1) & (top < 1); d = np.where(m, dd, d); top = np.maximum(top, m)
        e = c.mm * .10; line = np.exp(-((d - .93) / .07) ** 2); wash = np.clip(1.05 - d * 1.25, 0, 1); ink = np.clip(.92 * line + .62 * wash, 0, 1) * top + .55 * (1 - top)
        n = cloud(c, .05, 81); band = np.exp(-((t - 1.22 - .035 * np.sin(ph * 3)) / .055) ** 2); curl = .5 + .5 * np.sin(ph * 6 + 9 * n); ink = ink * (1 - band) + band * (.25 + .60 * smooth(np.abs(curl - .5), .30, .42)); edge_ = np.exp(-((t - .655) / .012) ** 2) + np.exp(-((t - 1.805) / .012) ** 2); ink = np.clip(np.maximum(ink, edge_), 0, 1)
        red = ((r * 7 + np.floor(u0 + .5 * (r % 2)) * 3) % 5 == 0) * (1 - band) * top; h_ = np.where((red > .5)[:, None], rgb('#7c2f28'), rgb('#1f2b36')); a_ = (ink * k * .80 * (.94 + .06 * grain(c, 9)))[:, None]; return col * (1 - a_) + h_ * (.55 + .6 * col.mean(1, keepdims=True)) * a_
    return f


def sister_hsu():
    p = make('sister_hsu', True, 60, '#cf9f79', 16, .50, .45, {}, mien(smile=.10, tired=.2)); g = shirt(p, plain('#b8b2a2', more=buttons(W_BTN, '#8f8a7c')), women=True); trousers(p, plain('#4b4a50', 'twill'), True); shoes(p, 'shoes05', as_is('#2f2d30', .8)); watch_vest(p, g); q = over_shoulders(p, 1.27, 1.53, .068, 0, .006); tube(p, 'beads', q, .0058, beads('#5a2f1c', .012), 7); h = grey(.55, '#3a302a'); bob(p, h, -.045, .070, 'bob01', .97); flesh(p, 'eyebrow004', h, brow_col='#6a5a4c', lip='#a8655a', lip_a=.3); return p
WATCH = ('#a8322a', '#d9b04a')
def watch_vest(p, g, low=1.0):
    """The Temple Watch: a red waistcoat with gold edges, the temple's name on its back."""
    h, e = WATCH
    def m(c, col): d, _ = hemline(c); col = put(c, col, e, smooth(d, 5, 5.6) * (1 - smooth(d, 11, 11.6))); return many(text('巡守隊', 0, 1.33, '#f0d98a', front=False, width=.20), text('保福宮', 0, 1.42, '#f0d98a', front=False, width=.115), disc(.098, 1.345, .021, e), disc(.098, 1.345, .0175, h), text('福', .098, 1.345, '#f0d98a', width=.024))(c, col)
    return waistcoat(p, g, plain(h, 'twill', .25, hem=0, more=m), .028, .012, low=low)


def ting():
    p = make('ting', True, 17, '#e0b592', 17, .38, .42, {'eyes/*-eye-scale-incr': .35, 'chin/chin-width-decr': .3, 'cheek/*-cheek-volume-incr': .3}, mien(brows=.15)); w = '#f3ead9'
    cat = many(disc(0, 1.305, .038, w), poly([(-.036, 1.322), (-.028, 1.360), (-.008, 1.338)], w), poly([(.036, 1.322), (.028, 1.360), (.008, 1.338)], w), disc(-.014, 1.310, .0052, '#3a2c26'), disc(.014, 1.310, .0052, '#3a2c26'), poly([(-.004, 1.298), (.004, 1.298), (0, 1.293)], '#c06f6a'), *[poly([(s * .020, 1.297 + k * .006), (s * .046, 1.300 + k * .010), (s * .046, 1.3012 + k * .010), (s * .020, 1.2982 + k * .006)], '#8a7a6c') for s in (1, -1) for k in (0, 1)])
    tee(p, plain('#d99aa5', dirt=.10, more=cat, hem=14), .50); trousers(p, denim('#5a7394'), 'slim'); shoes(p, 'shoes06', as_is('#e6e4df', .8)); h = '#32261f'; hair(p, 'long01', h, trim=lambda c: np.minimum(c[:, 1] + .20 + .004 * np.sin(c[:, 0] * 500), 1), shape=sit(p, .98)); flesh(p, 'eyebrow005', h, lip='#c07a72', lip_a=.35, blush=.2); return p


def watch_woman():
    p = make('watch_woman', True, 38, '#cd9b74', 18, .52, .52, {}, mien(stern=.12)); g = tee(p, plain('#6d7a86', dirt=.25)); trousers(p, plain('#4a4640', 'twill', .35), True); shoes(p, 'shoes06', as_is('#3b3a3d', .8, .4)); watch_vest(p, g); h = '#2c221d'; hair(p, 'ponytail01', h); flesh(p, 'eyebrow001', h, lip='#a8655a', lip_a=.25); return p
def watch_man():
    p = make('watch_man', False, 43, '#bf8a64', 31, .60, .60, {'head/head-square': .3}, mien(stern=.15)); g = tee(p, plain('#5d6a78', dirt=.3)); trousers(p, plain('#4e4a42', 'twill', .4)); shoes(p, 'shoes02'); watch_vest(p, g); h = '#282321'; hair(p, 'short01', h); flesh(p, 'eyebrow012', h, stubble=.5); return p


def neighbour_woman():
    p = make('neighbour_woman', True, 41, '#d6a680', 19, .55, .45, {}, mien(tired=.25)); jacket_(p, '#6f8a66', '#c8c8c0', 'nylon'); trousers(p, plain('#3f4654', 'twill', .25), True); shoes(p, 'shoes06', as_is('#8a4a3c', .8)); h = '#292220'; bob(p, h, -.095, .060, 'bob01', 1.0); flesh(p, 'eyebrow004', h, lip='#a8655a', lip_a=.2); return p
def jacket_(p, h, zip_='#c8c8c0', kind='nylon', more=None, stand_=True, budget=2200):
    """A light jacket zipped up: a long-sleeved top with a zip, cuffs, a collar that stands."""
    def m(c, col): x = c.P[:, 0]; fr = c.N[:, 2] > 0; col = put(c, col, tuple_dark(h, .75), smooth(np.minimum(.0085 - np.abs(x), 1), -.0004, .0004) * fr); t = smooth(np.sin(c.P[:, 1] * 2 * np.pi / .0028), -.2, .4); col = put(c, col, zip_, smooth(np.minimum(.0034 - np.abs(x), 1), -.0004, .0004) * fr * (.55 + .45 * t)); c.height = (c.height if c.height is not None else 0) + np.exp(-(x / .004) ** 2) * fr * .001; d, q = hemline(c); rib = (d < 32) * (.5 + .5 * np.sin((c.P[:, 0] + c.P[:, 2]) * 2 * np.pi / .006)); col = col * (1 - .16 * rib * (d < 32))[:, None]; return more(c, col) if more else col
    g = tee(p, plain(h, kind, .25, hem=33, more=many(folds(), m)), long=True, off=.004, budget=budget)
    if stand_: stand(p, h, .034, kind)
    return g
def tuple_dark(h, k): a = rgb(h) * k; return '#%02x%02x%02x' % tuple(int(x * 255) for x in a)
def folds(k=1.0):
    """Creases where cloth bunches (wardrobe.creases), as relief and a little shade."""
    def f(c, col): h = creases(c.person, c.P, k); c.height = (c.height if c.height is not None else 0) + h; return col * (1 + np.clip(h / (.0048 * k), -1, 1.5) * .05)[:, None]
    return f


def jun():
    p = make('jun', False, 27, '#d8a682', 21, .44, .5, {'eyes/*-eye-scale-incr': .2}, mien(tired=.3)); scrubs(p, '#5b86a6', '#517a99', '#3f6480', [pocket(.082, 1.315, .080, .09, '#6590b0'), badge(card('#1b8a5f', 190, 280, 'JUN', seed=21), -.082, 1.225, .044, .064)]); shoes(p, 'shoes05', as_is('#d9d9d4', .5)); h = '#231d1b'; hair(p, 'short02', h); flesh(p, 'eyebrow010', h, stubble=.18); q = over_shoulders(p, 1.27, 1.53, .070, 0, .004); tube(p, 'lanyard', q, .0028, flat('#1b8a5f', .7), 5); return p
def porter():
    p = make('porter', False, 39, '#cf9b75', 28, .58, .6, {'head/head-round': .3}, mien(tired=.3)); scrubs(p, '#4a8b84', '#427d77', '#36706a', [badge(card('#1b62a8', 190, 280, '陳', seed=28), .082, 1.300, .044, .064)]); shoes(p, 'shoes06', as_is('#e4e3de', .6)); h = '#25201d'; hair(p, 'short04', h); flesh(p, 'eyebrow012', h, stubble=.42); return p
def mr_wu():
    p = make('mr_wu', False, 53, '#d3a07b', 27, .52, .42, {'head/head-oval': .4}, mien(tired=.2)); s_ = '#8b8f97'; shirt(p, plain(s_, more=many(checks('#7c8088', '#a5a9b0', .016, .5), pocket(.088, 1.345, .090, .105, None, None, '#23262e'), buttons(BTN, '#5f636b'))), None); l = trousers(p, plain('#4a463f', 'twill', hem=0)); belt(p, l); shoes(p, 'shoes01', as_is('#2a2320', .8)); h = grey(.3); hair(p, 'short02', h); flesh(p, 'eyebrow010', h, stubble=.15); glasses(p, '#3a3a3f', .0225, .80, 'square'); return p
def clerk():
    p = make('clerk', False, 22, '#dcaa86', 29, .40, .48, {'chin/chin-width-decr': .2}, mien(brows=.05)); P = many(bands((1.290, 1.320, '#c8472f'), (1.262, 1.290, '#d98a2f'), (1.234, 1.262, '#2f8a56')), lambda c, col: collar_paint(c, col, '#c8472f'), buttons(BTN, '#d5d3cb'), badge(card('#c8472f', name='小張', seed=29), .088, 1.365, .054, .033)); shirt(p, plain('#e8e6df', dirt=.10, more=P), .62); trousers(p, plain('#2f2f34', 'twill', .12)); shoes(p, 'shoes05', as_is('#3a3a40', .8)); h = '#241e1c'; hair(p, 'short02', h); flesh(p, 'eyebrow008', h); return p
def neighbour():
    p = make('neighbour', False, 36, '#cc9870', 30, .55, .5, {}, mien(tired=.35)); hoodie(p, '#5a6258'); trousers(p, denim('#4a5568', .35)); shoes(p, 'shoes06', as_is('#6b5a48', .8, .4)); h = '#28221f'; hair(p, 'short01', h); flesh(p, 'eyebrow012', h, stubble=.5); return p
def hoodie(p, h, more=None, kind='wool', zip_=None):
    """A sweatshirt with a hood lying on the back, a pouch in front."""
    def m(c, col): d, q = hemline(c); rib = (d < 45) * (.5 + .5 * np.sin(np.where(arm_at(p)(c.P) > .05, c.P[:, 2] * 1050, c.P[:, 0] * 1050))); col = col * (1 - .15 * rib)[:, None]; return more(c, col) if more else col
    pk = pocket_shape([(-.10, 1.10), (.10, 1.10), (.135, 1.03), (.135, .985), (-.135, .985), (-.135, 1.03)]); g = tee(p, plain(h, kind, .28, hem=46, more=many(folds(1.15), pk, m)), long=True, off=.009); a = neck_base(p, 1.495, 1.560, 0, .013); n = len(a); t = 2 * np.pi * np.arange(n) / n; bk = (1 - np.cos(t)) / 2; m0 = np.array([0, 0, p.J['Neck'][2]]); out = norm((a - m0) * [1, 0, 1]); rows = []
    for (u, r_, y_) in ((0, .000, -.012), (.2, .014, .004), (.45, .020 , .026), (.7, .012, .038), (.9, -.002, .034), (1, -.007, .018)): w = .55 + 1.5 * bk ** 1.4; rows.append(a + out * (r_ * w + .018 * bk ** 2 * (1 if u < .8 else .6))[:, None] + np.stack([0 * t, y_ * (.55 + .5 * bk) - .012 * bk * (1 - u), 0 * t], 1))
    sheet(p, 'hood', rows, plain(h, kind, .2, hem=0, seam=0, more=folds(.8)), None, True, .8)
    for s in (1, -1): x = s * .030; q = [ray_front(p, x + s * .003 * math.sin(k * 7), 1.485 - .13 * k) for k in np.linspace(0, 1, 8)]; tube(p, 'cord', q, .0022, flat('#cfcabd', .8), 5, None, False, .5)
    return g
def pocket_shape(pts):
    """A pouch: the outline sewn on, a little proud."""
    from PIL import Image, ImageDraw
    P = np.array(pts); lo, hi = P.min(0) - .01, P.max(0) + .01; s = 2400; W, H_ = np.ceil((hi - lo) * s).astype(int); im = Image.new('L', (int(W), int(H_)), 0); ImageDraw.Draw(im).polygon([((a - lo[0]) * s, H_ - (b - lo[1]) * s) for a, b in P], fill=255); d = cv2.distanceTransform((np.asarray(im) > 0).astype(np.uint8), cv2.DIST_L2, 5) / s * 1000; d = np.minimum(d * 20, 255).astype(np.uint8)
    def f(c, col): o = picture(c, d, lo[0], hi[0], lo[1], hi[1])[:, 0] * 255 / 20; ins = smooth(o, .1, .8); col = col * (1 - .28 * np.exp(-((o - .4) / .6) ** 2) * (o > 0) - .12 * np.exp(-((o - 5) / .7) ** 2) * (o > 0))[:, None]; c.height = (c.height if c.height is not None else 0) + ins * .0018; return col
    return f
def ray_front(p, x, y, out=.004):
    tree, V, W = p._srf if hasattr(p, '_srf') and p._srf[3] == len(p.pieces) else surfaces(p, False) + (0,) if False else surfaces(p, False)
    h = tree.ray_cast([x, y, .8], [0, 0, -1]); return np.array(h[0]) + np.array(h[1]) * out


def armour(p, main, dark, band, sign, helmet_=None, helmet=True, name_=None):
    """Penglai's men, the port's: a uniform, plates in a carrier, pouches, pads, gloves, boots."""
    g = tee(p, plain(main, 'twill', .3, hem=0, more=many(folds(1.1), sleeve_bands((.36, .60, band)), arm_sign(sign))), long=True, off=.005); l = trousers(p, plain(main, 'twill', .4, hem=0, more=many(cargo(dark))), to=1.62); shoes(p, 'shoes02', as_is('#1d1d20', .9, .4)); boots(p, '#1d1d20', 1.46, .55, .009); ax = p.J['UpperArm.L'][0]
    def f(c): x, y = np.abs(c[:, 0]), c[:, 1]; arm = np.interp(y, [1.10, 1.30, 1.40, 1.48], [ax + .02, ax - .012, ax - .055, ax - .070]) - x; nk = np.where(y > 1.42, np.hypot(x / .085, (y - 1.56) / .115) - 1, .05); return np.minimum(np.minimum(arm, y - 1.04), nk)
    pt = lambda more=None: plain(dark, 'nylon', .3, hem=6, seam=.1, more=more); web = lambda c, col: put(c, col, tuple_dark(dark, 1.45), (np.abs(((c.P[:, 1] - 1.05) / .036) % 1 - .5) < .34) * (c.P[:, 1] < 1.27) * (np.abs(c.P[:, 0]) < .15) * .8)
    v = over(p, g, 'plates', f, pt(many(web, poly([(-.068, 1.335), (.068, 1.335), (.068, 1.368), (-.068, 1.368)], band, rough=.5), text(name_, 0, 1.3515, sign, width=.10) if name_ else None, poly([(-.10, 1.30), (.10, 1.30), (.10, 1.352), (-.10, 1.352)], band, front=False), text(name_, 0, 1.326, sign, front=False, width=.16) if name_ else None)), .026, .018, 8, 1500); under(p, g, f, .035)
    for x, w in ((-.098, .062), (-.030, .062), (.038, .062), (.105, .060)): C, N = on_front(p, x, 1.150); lump(p, 'pouch', C, [1, 0, -N[0] / max(N[2], .3)], [0, 1, 0], [N[0], 0, N[2]], w, .105, .026, plain(tuple_dark(dark, 1.2), 'nylon', .3, hem=0, seam=0, more=lambda c, col: stitch(c, np.abs(c.uv[:, 1] - c.uv[:, 1].mean()) * 1000, 14, col, .3, 1.2)), None, 5)
    C, N = on_front(p, .080, 1.40); lump(p, 'radio', C, [1, 0, -.2], [0, 1, 0], N, .040, .072, .024, flat('#141518', .5), None, 5)
    for s in ('L', 'R'):   # knees, elbows
        kn = p.J['LowerLeg.' + s]; pad(p, l, kn, .070, .060, dark, 'knee'); 
    def glove(c): col = weave(c, np.tile(rgb('#202124'), (c.n, 1)).astype(np.float32), 'leather'); c.rough[:] = .62; return shade(c, col)
    p.gloves = glove; return g
def pad(p, l, J, w, h, col, name):
    f = lambda c: 1 - np.sqrt(((c[:, 0] - J[0]) / w) ** 2 + ((c[:, 1] - J[1] - .01) / h) ** 2) - (c[:, 2] < J[2]) * 2; q = over(p, l, name, lambda c: f(c) * .05, plain(tuple_dark(col, 1.1), 'nylon', .5, hem=6, seam=0), .014, .012, 5, 160, .7); k = np.clip(f(q.canon) * 1.6, 0, 1); q.v += q.nrm * (.010 * k)[:, None]; q.nrm = normals(q.v, q.tri); strap_y = [J[1] + .045, J[1] - .035]; return q
def cargo(h):
    """Pockets on the thighs, a seam at the knee."""
    def f(c, col):
        J = c.person.J['UpperLeg.L']; x = np.abs(c.P[:, 0]); y = c.P[:, 1]; z = c.P[:, 2]; out = np.abs(c.N[:, 0]) > .55; k = smooth(np.minimum(np.minimum(y - .60, .78 - y), np.minimum(z - (J[2] - .045), J[2] + .085 - z)), -.0008, .0008) * out * (x > .15); fl = smooth(np.minimum(np.minimum(y - .735, .785 - y), np.minimum(z - (J[2] - .049), J[2] + .089 - z)), -.0008, .0008) * out * (x > .15); c.height = (c.height if c.height is not None else 0) + k * .0022 + fl * .0014; e = np.abs(np.gradient(k)); col = col * (1 - .10 * k)[:, None]; return col * (1 - .25 * ((k > .02) & (k < .98)))[:, None] * (1 - .30 * ((fl > .02) & (fl < .98)))[:, None]
    return f
def arm_sign(h):
    def f(c, col): t = arm_at(c.person)(c.P); J = c.person.J; m = c.P * [1, 1, 1]; z = c.P[:, 2] - J['UpperArm.L'][2] - .008; d = np.hypot((t - .48) * .27, z); out = np.abs(c.N[:, 0]) > .3; return put(c, col, h, (smooth(.0165 - d, -.0006, .0006) * (1 - smooth(.0105 - d, -.0006, .0006)) + (d < .006)) * out * (c.N[:, 1] > -.2))
    return f
def penglai_guard():
    p = make('penglai_guard', False, 33, '#c99772', 41, .5, .7); armour(p, '#4a5058', '#26282d', '#0f8a83', '#eef0ec', name_='PENGLAI'); flesh(p, 'eyebrow012', '#26201c', hands=p.gloves, budget=(2600, 1500, 500), dens=(.9, .9, .5)); collar_up(p, '#33383f'); helmet(p, '#26282d', '#1b6f72'); return p
def collar_up(p, h): stand(p, h, .045, 'wool')
def port_guard():
    p = make('port_guard', False, 29, '#cb9871', 43, .5, .62, {}, mien(stern=.15)); armour(p, '#2f4468', '#1d2433', '#e0762b', '#eef0ec', name_='PORT'); h = '#2d2826'; hair(p, 'short04', h, drop=under_cap_at(p)); flesh(p, 'eyebrow010', h, stubble=.12, hands=p.gloves); ballcap(p, '#2f4468', '#1b2233', '#e8e2cf'); return p
def ko():
    p = make('ko', False, 46, '#c08c67', 42, .52, .72, {'head/head-square': .6, 'chin/chin-width-incr': .4}, mien(stern=.4)); armour(p, '#3a3e46', '#1c1d21', '#0f8a83', '#d2ae4a', name_='PENGLAI'); h = '#262322'; hair(p, 'short04', h); flesh(p, 'eyebrow012', h, stubble=.55, extra=scar(p), hands=p.gloves); return p
def crew_guard():
    p = make('crew_guard', False, 37, '#b07a55', 44, .62, .66, {'head/head-square': .5}, mien(stern=.35)); g = tee(p, plain('#33363c', dirt=.5)); trousers(p, plain('#3f4552', 'twill', .5, more=cargo('#363b46'))); shoes(p, 'shoes02', as_is('#4a3c30', .7, .5)); hi = '#e8e6d8'
    def m(c, col): y = c.P[:, 1]; x = np.abs(c.P[:, 0]); e = c.mm * .0006; k = np.maximum(smooth(.021 - np.abs(y - 1.075), -e, e), smooth(.021 - np.abs(x - .115), -e, e) * (y > 1.075)); c.rough -= .3 * k; col = put(c, col, hi, k * (.85 + .15 * np.sin((c.um[:, 0] + c.um[:, 1]) * 2500))); return put(c, col, '#e9c23a', smooth(.0275 - np.abs(y - 1.075), -e, e) * (1 - k) * .0)
    waistcoat(p, g, plain('#d0662a', 'nylon', .45, hem=8, more=m), .030, .014); h = '#241f1d'; hair(p, 'short01', h); flesh(p, 'eyebrow012', h, stubble=.65, limbs=None); return p


# --- the side stories ---------------------------------------------------------------------------------------------------
def wristband(p, side_=1):
    """Penglai's blue band."""
    f = arm_at(p); t = p.bt; m = (p.canon[t].mean(1)[:, 0] * side_ > .3); g = Piece('wristband', p.v, p.canon, p.W, t, p.vt[p.buv], None, .8).take(np.nonzero(m)[0]); x = f(g.canon); g = clip(g, np.minimum(x - 1.86, 1.97 - x)); loosen(g, .0025, 3, .5); rim(g, .002); w = lambda c, col: put(c, col, '#e9eef6', smooth(.012 - np.abs(f(c.P) - 1.915), -.002, .002)); g.paint = lambda c: (c.rough.__setitem__(slice(None), .45), shade(c, w(c, np.tile(rgb('#1c62c8'), (c.n, 1)).astype(np.float32))))[1]; g.dens, g.budget = .8, 140; p.pieces.append(g)
def perm(p, h, thick=.020, n=520, low=0.0):
    return heads.hair_of(p, h)
def cardigan(p, h, collar='#efece4', btn='#e6e2d6', kind='knit'):
    return shirt(p, plain(h, kind, .10, hem=34, more=many(lambda c, col: collar_paint(c, col, collar), buttons(W_BTN, btn, .004, .0068))), women=True)


def old_w(name, years, tone_, seed, weight, look, top, legs_='#3a3d46', hair_=None, shoe='#3a3336', brow_col=None, neck=None, k=.34, **f):
    p = make(name, True, years, tone_, seed, weight, .42, {}, look, k=k); top(p); l = trousers(p, plain(legs_, 'twill', .12, hem=14), True); shoes(p, 'shoes06' if seed % 2 else 'shoes05', as_is(shoe, .85, .15)); hair_(p); flesh(p, **dict(dict(brow='eyebrow004', hair_col=grey(.6), brow_col=brow_col or grey(.45), lip='#a8655a', lip_a=.28), **f)); return p
def fang(): return old_w('fang', 66, '#d3a27d', 51, .34, mien(tired=.25), lambda p: cardigan(p, '#6d7f8c'), hair_=lambda p: bun(p, grey(.72), size=.034, low=.060), shoe='#2c2a2e')
def mrs_tseng():
    p = old_w('mrs_tseng', 61, '#cf9d77', 56, .50, mien(stern=.3), lambda p: shirt(p, plain('#7f4a5e', 'rayon', .05, more=many(flowers(('#e9d6c0', '#d98a96', '#f2efe6'), .016, .026, '#5a6a4a', 56), buttons(W_BTN, '#e9d6c0'))), women=True), '#2e2d36', lambda p: perm(p, '#5a4a44'), '#5a2a34', brow='eyebrow011', brow_col='#4a3c36', hair_col='#5a4a44', lip_a=.6); glasses(p, '#8a2f3a', .0215, .70, 'square'); return p
def mrs_yeh():
    p = make('mrs_yeh', True, 78, '#c8946e', 58, .58, .42, {}, mien(smile=.3, tired=.3), k=.34); g = quilt(p, '#5b4a63'); l = trousers(p, plain('#33313a', 'twill', .2), True); shoes(p, 'shoes06', as_is('#3f3a44', .8)); apron(p, g, l, plain('#c2b48f', 'twill', .35, hem=10), low=.62); h = grey(.85); bun(p, h, size=.030, low=.055); flesh(p, 'eyebrow004', h, brow_col=grey(.7), blush=.3); return p
def quilt(p, h, sleeve=1.55):
    """A padded jacket, quilted in diamonds."""
    def q(c, col): u, v = c.um[:, 0] / .045, c.um[:, 1] / .045; a, b = np.abs((u + v) % 1 - .5), np.abs((u - v) % 1 - .5); d = np.minimum(.5 - a, .5 - b); c.height = (c.height if c.height is not None else 0) + .0028 * smooth(d, 0, .22); col = col * (1 - .20 * np.exp(-(d / .035) ** 2))[:, None]; return many(flowers(('#8a6f94', '#c9b7cf'), .010, .045, None, 58))(c, col)
    g = tee(p, plain(h, 'silk', .2, hem=20, more=q), sleeve, long=True, off=.011); stand(p, h, .030, 'silk'); return g
def grandma_lin(): return old_w('grandma_lin', 80, '#cc9a74', 64, .68, mien(smile=.5), lambda p: shirt(p, plain('#b4574e', 'rayon', .06, more=many(flowers(('#f1dcb4', '#e8b0a0', '#f6f0e2'), .024, .036, '#4f6a52', 64), buttons(W_BTN, '#f1dcb4'))), women=True), '#3b3742', lambda p: perm(p, grey(.93)), '#7a2f3a')
def mrs_liao():
    p = old_w('mrs_liao', 81, '#d5a681', 67, .38, mien(smile=.2, tired=.2), lambda p: cardigan(p, '#7c5f7a', '#efe6ea', '#e9e4d8'), '#3a3440', lambda p: perm(p, grey(.88)), '#4a3a44', brow_col=grey(.7), hair_col=grey(.85)); q = over_shoulders(p, 1.40, 1.53, .066, 0, .006); tube(p, 'pearls', q, .0042, beads('#e9e4d8', .0086, .2), 6); return p
def kuei():
    p = make('kuei', True, 57, '#cb9670', 69, .66, .48, {'cheek/*-cheek-volume-incr': .5}, mien(smile=.45)); g = tee(p, plain('#c9a13a', dirt=.25, more=flowers(('#e9d9a6', '#b5532e'), .014, .030, None, 69))); l = trousers(p, plain('#3a3a44', 'twill', .3), True); shoes(p, 'shoes06', as_is('#b03a34', .8, .3)); sleeves_(p, '#d9b7a8', 1.0, 1.85, trim='#a8241f', more=flowers(('#b5532e', '#5d7a52', '#a8241f'), .020, .028, None, 70)); mk = many(disc(0, 1.27, .040, '#f0d98a'), text('臭', 0, 1.27, '#a8241f', width=.056)); apron(p, g, l, plain('#a8241f', 'twill', .3, hem=10, more=mk), low=.60); h = '#3a2f2a'; perm(p, h); flesh(p, 'eyebrow001', h, lip='#b0564c', lip_a=.4, blush=.4); return p
def mei_hui():
    p = make('mei_hui', True, 55, '#cf9e78', 35, .56, .45, {}, mien(tired=.2, smile=.1)); b = '#8fb0cc'; shirt(p, plain(b, dirt=.08, more=many(buttons(W_BTN, '#e6ecf2'), pocket(.082, 1.330, .080, .085), badge(card('#b5402e', name='陳美惠', seed=35), -.082, 1.345, .056, .034), patch('#22548c', '#e8e4d8', .30), lambda c, col: collar_paint(c, col, '#7a9dbb'))), .62, women=True); l = trousers(p, plain('#2c3444', 'twill', .1, hem=0), True); belt(p, l); shoes(p, 'shoes04'); wristband(p); h = grey(.5, '#4a403a'); perm(p, h); flesh(p, 'eyebrow004', h, brow_col='#6a5f55', lip='#a8655a', lip_a=.4); return p


def pupil(name, woman, tone_, seed, look, hair_, jacket=False, glasses_=None, face={}, brow=None, mon=False, h='#1f1815'):
    p = make(name, woman, 17, tone_, seed, .38 if woman else .36, .42, face, look); no = '%d' % (112000 + seed * 37); pr = many(text(no, .084, 1.352, '#23405e', width=.056), poly([(.054, 1.336), (.096, 1.336), (.096, 1.3395), (.054, 1.3395)], '#1f8a5b'), pocket(.084, 1.328, .080, .088), buttons(W_BTN if woman else BTN, '#d9d8d1'), poly([(-.112, 1.350), (-.056, 1.350), (-.056, 1.368), (-.112, 1.368)], '#b8322c') if mon else None, text('班長', -.084, 1.359, '#f6e9c8', width=.030) if mon else None)
    if jacket: a = lambda c, col: sleeve_bands((.05, 1.9, '#2c5a49'))(c, col); st = lambda c, col: put(c, col, '#e6e4da', smooth(.006 - np.abs(c.P[:, 2] - p.J['UpperArm.L'][2] - .012), -.0006, .0006) * (arm_at(p)(c.P) > .08)); g = jacket_(p, '#2c5a49', '#e6e4da', 'tricot', many(st, text('永和高中', 0, 1.33, '#e6e4da', front=False, width=.19), text('永中', .088, 1.355, '#e6e4da', width=.040)))
    if jacket and woman:   # school sportswear is cut for nobody: wide and straight from the shoulders down
        q = g.canon; import person as PR; PR.loosen(g, .016 * (np.abs(q[:, 0]) < .19) * smooth(q[:, 1], .95, 1.05) * (1 - smooth(q[:, 1], 1.40, 1.47)), 34, .55, (np.abs(q[:, 0]) < .20) * (1 - smooth(q[:, 1], 1.42, 1.48)) * smooth(q[:, 1], 1.06, 1.14))
    if not jacket: shirt(p, plain('#e8e7e0', dirt=.12, more=pr), .60, women=woman)
    legs_ = '#27503f' if jacket else '#232c42'
    trousers(p, plain(legs_, 'twill', .15, hem=14, more=(lambda c, col: put(c, col, '#e6e4da', smooth(.007 - np.abs(c.P[:, 2] - p.J['UpperLeg.L'][2] - .02), -.0006, .0006) * (np.abs(c.N[:, 0]) > .5))) if jacket else None), woman and mon)
    shoes(p, 'shoes05' if seed % 2 else 'shoes06', as_is('#e8e6e0', .75, .3)); hair_(p); flesh(p, brow or ('eyebrow005' if woman else 'eyebrow008'), h, lip='#bd7a70', lip_a=.25, blush=.12)
    if glasses_: glasses(p, *glasses_)
    return p
def pei_shan(): return pupil('pei_shan', True, '#e0b592', 52, mien(stern=.15), lambda p: hair(p, 'braid01', '#2a211d') if False else hair(p, 'ponytail01', '#2a211d'), glasses_=('#2c2c32', .0215, .86), mon=True, h='#2a211d')
def pupil_girl(): return pupil('pupil_girl', True, '#dcae8b', 53, mien(brows=.2), lambda p: bob(p, '#241c19', -.070, .060, 'bob02', .95), jacket=True, h='#241c19')
def pupil_boy(): return pupil('pupil_boy', False, '#d6a57f', 54, mien(brows=.15), lambda p: hair(p, 'short02', '#211b18'), face={'chin/chin-width-decr': .35, 'cheek/*-cheek-volume-incr': .2})
def pupil_boy2(): return pupil('pupil_boy2', False, '#cf9c75', 55, mien(), lambda p: hair(p, 'short01', '#1f1a17'), jacket=True, glasses_=('#38383e', .0215, .82, 'square'), face={'chin/chin-width-decr': .2})


def old_m(name, years, tone_, seed, weight, look, top, legs_, hair_, shoe='#2a2623', k=.42, belt_=True, **f):
    p = make(name, False, years, tone_, seed, weight, .45, {}, look, k=k); top(p); l = suit_legs(p, plain(legs_, 'wool', .12, hem=0)) if legs_ else None; (belt(p, l, '#2a211c') if belt_ and l else None); shoes(p, 'shoes01' if seed % 2 else 'shoes04', as_is(shoe, .8, .2)); hair_(p); flesh(p, **dict(dict(brow='eyebrow009', hair_col=grey(.8), brow_col=grey(.8), stubble=.10, stub_col='#b7b2aa', blush=.2), **f)); return p
def receding(p, k=.018): J = p.J['Head']; t = skull(p)['top'] - J[1]; return lambda c: np.minimum(1, np.maximum(-c[:, 2] + .035 - k, (t - .030) - c[:, 1] + np.abs(c[:, 0]) * .25 - .012))   # the front and the crown gone thin
def bao(): return old_m('bao', 62, '#cb9871', 57, .56, mien(sad=.12, smile=.1), lambda p: shirt(p, plain('#eceae3', dirt=.04, more=many(buttons([1.475] + BTN, '#dcdad2'), pocket(.088, 1.345, .090, .105, None, None, '#8a1f1f')))), '#3a3d47', lambda p: hair(p, 'short04', grey(.62)), hair_col=grey(.6), brow_col=grey(.6))
def mr_yeh():
    def top(p): g = shirt(p, plain('#dfe3e6', dirt=.06, more=buttons(BTN, '#c3c9ce'))); waistcoat(p, g, plain('#7a5a3c', 'knit', .12, hem=10, more=lambda c, col: put(c, col, '#5a4028', (np.abs((c.um[:, 0] / .030) % 1 - .5) < .10) * .5)), .012, .012, deep=1.24, low=1.0)
    return old_m('mr_yeh', 82, '#cf9f7a', 59, .36, mien(smile=.45), top, '#54504a', lambda p: hair(p, 'short04', grey(.92)), belt_=False, hair_col=grey(.9))
def hsieh():
    def top(p):
        kn = []
        for i in range(6): y = 1.03 + i * .078; kn += [poly([(-.032, y - .003), (.032, y - .003), (.032, y + .003), (-.032, y + .003)], '#11181d'), disc(0, y, .0072, '#11181d')]
        tee(p, plain('#2f3a42', 'cotton', .10, hem=10, more=many(folds(.7), poly([(-.0016, .95), (.0016, .95), (.0016, 1.55), (-.0016, 1.55)], '#1b2329'), *kn)), long=True, off=.006); stand(p, '#2f3a42', .034, 'cotton')
    return old_m('hsieh', 74, '#c08c67', 62, .34, mien(stern=.2), top, '#26262b', lambda p: hair(p, 'short04', grey(.85)), belt_=False, hair_col=grey(.8))
def mr_liao():
    p = make('mr_liao', False, 84, '#cfa07b', 66, .34, .40, {}, mien(smile=.25, brows=.1)); suit(p, '#5a5147', '#efece4', '#3b4a63', disc(.004, 1.33, .003, '#d2ae4a'), '#544b42', stripes('#6d6356', .0016, .018, .5)); shoes(p, 'shoes01', as_is('#2b221c', .8, .05)); h = grey(.95); hair(p, 'short04', h, trim=receding(p)); flesh(p, 'eyebrow009', h, brow_col=grey(.85), blush=.2, scalp=None, roots=False); glasses(p, '#7a6a4a', .0225, .84); return p
def chiu():
    p = make('chiu', False, 66, '#b57f59', 68, .46, .55, {}, mien(smile=.15, tired=.1)); g = shirt(p, plain('#8d8f86', dirt=.35, more=many(checks('#777a72', '#a3a59b', .012, .5), buttons(BTN, '#5f6159'))), 1.05); l = trousers(p, plain('#4a4b45', 'twill', .4)); shoes(p, 'shoes02', as_is('#3d3227', .7, .5)); pk = '#5f5e46'; waistcoat(p, g, plain('#6b6a50', 'twill', .4, hem=10, more=many(*[pocket(s * .10, y, .080, d, pk, .024) for s in (1, -1) for y, d in ((1.345, .075), (1.235, .085), (1.115, .095))])), .030, .015); q = over_shoulders(p, 1.36, 1.535, .066, .060, .012); tube(p, 'towel', q, np.concatenate([[.018], np.full(len(q) - 2, .021) + .0016 * np.sin(np.arange(len(q) - 2) * 1.1), [.018]]), plain('#e8e6df', 'wool', .4, hem=0, seam=0, more=stripes('#4f7fb0', .004, .05, .8, True)), 10, None, False, .8, .42, True); h = grey(.35); hair(p, 'short04', h); flesh(p, 'eyebrow012', h, stubble=.35, stub_col='#8d8983', oily=.3); return p
def a_tu():
    p = make('a_tu', False, 52, '#bd875f', 71, .66, .55, {'mouth/mouth-scale-horiz-incr': .5}, mien(smile=.55)); r_ = '#a63a30'; shirt(p, plain(r_, dirt=.3, more=many(checks('#7f2a22', '#e6d3b0', .020, .6), buttons(BTN, '#e6d3b0'))), .70); trousers(p, plain('#46433c', 'twill', .4)); shoes(p, 'shoes02', as_is('#4a4036', .6, .5)); h = grey(.3); hair(p, 'short04', h, drop=under_cap_at(p)); flesh(p, 'eyebrow012', h, stubble=.35, blush=.35, oily=.4); ballcap(p, '#e2dccb', '#c2392e', '#c2392e'); return p
def hung():
    p = make('hung', False, 54, '#cf9c76', 70, .58, .5, {'head/head-round': .3}, mien(smile=.35)); g = shirt(p, plain('#f0eee8', dirt=.04, more=many(buttons(BTN, '#dcdad3'))), 1.10); l = suit_legs(p, plain('#2b2f3a', 'wool', .05, hem=0)); belt(p, l); shoes(p, 'shoes04'); ax = p.J['UpperArm.L'][0]
    def sash(c): x, y = c[:, 0], c[:, 1]; d = np.where(c[:, 2] > .06, (x + .135) * .80 + (y - 1.47) * .60, (x + .135) * .80 + (y - 1.47) * .60 + .0); return np.minimum(np.minimum(.052 - np.abs(d), (ax - .012) - np.abs(x)), y - 1.0)
    im = words('洪榮發 懇請支持', SANS, 120)
    def pt(c, col): x, y = c.P[:, 0], c.P[:, 1]; s = (x + .135) * .60 - (y - 1.47) * .80; t = (x + .135) * .80 + (y - 1.47) * .60; fr = c.N[:, 2] > 0; u = (s + .01) / .46; v = (t + .030) / .060; ok = (u > 0) & (u < 1) & (v > 0) & (v < 1) & fr; o = np.zeros(c.n, np.float32); o[ok] = sample(im, np.stack([u[ok], v[ok]], 1)).reshape(-1); col = put(c, col, '#f6d24a', smooth(np.abs(np.abs(t) - .044) * -1 + .0018, -.0005, .0005)); return put(c, col, '#f6d24a', o)
    over(p, g, 'sash', sash, plain('#d8342a', 'silk', .03, hem=0, seam=0, more=pt), .008, .004, 3, 500); h = grey(.15); hair(p, 'short04', h); flesh(p, 'eyebrow012', h); return p
def guest():
    p = make('guest', False, 41, '#d2a07a', 65, .58, .46, {}, mien(tired=.35)); shirt(p, plain('#b9c6d2', dirt=.2, more=many(stripes('#a3b3c2', .0022, .012, .8), buttons(BTN, '#e9edf0'), pocket(.088, 1.345, .090, .105))), 1.12); l = suit_legs(p, plain('#3a3f4a', 'wool', .2, hem=0)); belt(p, l); shoes(p, 'shoes04', as_is('#26221f', .6, .35)); q = over_shoulders(p, 1.20, 1.53, .066, 0, .005); tube(p, 'lanyard', q, .0036, flat('#1b62a8', .7), 5, flat_=1.0); C, N = on_front(p, 0, 1.155); im = card('#1b62a8', 190, 280, '訪客', seed=65); lump(p, 'pass', C, [1, 0, 0], [0, 1, 0], N, .058, .084, .004, lambda c: (c.rough.__setitem__(slice(None), .3), badge(im, 0, float((c.P[:, 1].min() + c.P[:, 1].max()) / 2), .056, .082, .3, 0)(c, np.tile(rgb('#f4f4f0'), (c.n, 1)).astype(np.float32)))[1], None, 8, 1.3); h = grey(.15); hair(p, 'short01', h); flesh(p, 'eyebrow010', h, stubble=.4); return p
def groom():
    p = make('groom', False, 29, '#cd9a73', 61, .44, .54, {'head/head-oval': .3}, mien(tired=.2)); shirt(p, plain('#dedbd1', dirt=.45, more=many(buttons(BTN, '#cfccc2'))), 1.08); l = suit_legs(p, plain('#2b2e38', 'wool', .35, hem=0)); belt(p, l, '#241d19'); shoes(p, 'shoes01', as_is('#4a3a2c', .7, .45)); necktie(p, '#a3222a'); h = '#28211d'; hair(p, 'short01', h); flesh(p, 'eyebrow012', h, stubble=.45); return p
def necktie(p, h, low=1.12):
    """A tie over a shirt: its knot at the collar."""
    ys = np.concatenate([np.linspace(1.485, 1.455, 4), np.linspace(1.445, low + .035, 12), [low]]); w = np.concatenate([[.015, .0165, .0145, .0105], np.linspace(.0115, .036, 12), [.0005]]); d = np.concatenate([[.010, .013, .013, .009], np.full(13, .0065)]); rows = []
    tree, V, W = surfaces(p, False)
    for y, b, o in zip(ys, w, d):
        q = [];  h0 = tree.ray_cast([0.0, y, .8], [0, 0, -1])[0]
        for x in np.linspace(-1, 1, 5): q.append([x * b, y, h0[2] + o + .0035 * (1 - x * x)])
        rows.append(q)
    sheet(p, 'necktie', np.array(rows), plain(h, 'silk', .15, hem=0, seam=0, more=stripes(tuple_dark(h, 1.25), .003, .012, .5)), None, False, .9, True); q = p.pieces[-1]; e = q.nrm[:, 2].mean()
    if e < 0: q.tri = q.tri[:, ::-1]; q.uv = q.uv[:, ::-1]; q.nrm = normals(q.v, q.tri)


def bride(rain=False):
    p = make('bride_rain' if rain else 'bride', True, 27, '#e2b896', 60, .36, .42, {'eyes/*-eye-scale-incr': .4, 'chin/chin-width-decr': .35, 'mouth/mouth-upperlip-volume-incr': .3}, mien(smile=.2 if not rain else .05)); wh = '#f3efe8'; lace = lambda c, col: put(c, col, '#fffdf8', lace_(c) * .9)
    if rain:
        y = '#d9a514'; g = jacket_(p, y, '#c9c9c4', 'nylon', None, True); g2 = [q for q in p.pieces if q.name == 'top'][0]; zc = p.J['UpperLeg.L'][2] + .02; w = skirt_of(p, 'gown', lambda c: np.minimum(c[:, 1] - .20, 1.05 - c[:, 1]), plain('#ece7dc', 'silk', .5, hem=12, more=lace), .0, 1.02, 900, waves=.05); g3 = shorten(p, g2, 1.02); s = skirt_of(p, 'raincoat', lambda c: np.minimum(np.minimum(c[:, 1] - .46, 1.05 - c[:, 1]), np.where(c[:, 2] > zc, np.abs(c[:, 0]) - .004, .05)), plain(y, 'nylon', .3, hem=14, seam=0), .006, 1.0, 900, waves=.012, join=g3); clear(p, s, [w], .008); shoes(p, 'shoes04', flat('#2f4f45', .35)); boots(p, '#2f4f45', 1.35, .35, .012)
    else:
        g = tee(p, plain(wh, 'silk', .03, hem=8, more=many(lace, folds(.6))), .38, off=.0); i = p.pieces.index(g); q = clip(g, np.minimum(g.canon[:, 1] - 1.04, -vcut(g.canon, p, 1.43, 1.56, .080))); q.budget, q.dens = 1900, 1; p.pieces[i] = q; p.hidden[(np.abs(p.canon[:, 0]) < .10) & (p.canon[:, 1] > 1.36) & (p.canon[:, 2] > .02)] = False; s = skirt_of(p, 'gown', lambda c: np.minimum(c[:, 1] - .10, 1.075 - c[:, 1]), plain(wh, 'silk', .12, hem=14, more=lace), .0, 1.03, 1500, waves=.055, join=q); shoes(p, 'shoes03', as_is('#c8322c', .95, .05), bare=True); c_ = over_shoulders(p, 1.42, 1.53, .062, 0, .003); tube(p, 'chain', c_, .0018, metal('#d2ae4a', .25), 5)
        over(p, q, 'sash', lambda c: .018 - np.abs(c[:, 1] - 1.075), plain('#c8322c', 'silk', .02, hem=0, seam=0), .006, .004, 2, 260)
    h = '#2a211d'; bun(p, h, size=.036, low=.075); flesh(p, 'eyebrow011', h, lip='#c23a44', lip_a=.75, blush=.25)
    if not rain: flower_pin(p, '#c8322c')
    return p
def lace_(c):
    u, v = c.um[:, 0] / .030, c.um[:, 1] / .030; x, y = u % 1 - .5, v % 1 - .5; d = np.hypot(x, y); t = np.arctan2(y, x); return np.clip(smooth(.05 - np.abs(d - .28 - .07 * np.cos(6 * t)), 0, .03) + (d < .07) + smooth(.03 - np.abs(np.abs(x) + np.abs(y) - .5), 0, .02), 0, 1) * .55
def flower_pin(p, h):
    s = skull(p); J = p.J['Head']; y_, z_ = J[1] + .078, s['z'] + .010; f_ = p.face[:11248]; m_ = np.hypot(f_[:, 1] - y_, f_[:, 2] - z_) < .010; C = np.array([f_[m_][:, 0].min() - .008, y_, z_]); a = np.linspace(0, 2 * np.pi, 30, endpoint=False); ax = norm(np.array([-1.0, .25, .35])); u = norm(np.cross(ax, [0, 1, 0])); w = np.cross(u, ax)
    for k, (r, z) in enumerate(((.026, .0), (.019, .006), (.011, .011))): R = [(0, z + .002), (r * .5, z + .005), (r, z + .009)]; sheet(p, 'flower', [[C + (u * math.cos(t) + w * math.sin(t)) * q * (1 + .16 * math.cos(5 * t + k)) + ax * zz for t in a] for q, zz in R], lambda c: (c.rough.__setitem__(slice(None), .6), shade(c, np.tile(rgb(h), (c.n, 1)) * (1 + .15 * cloud(c, .006, 3))[:, None]))[1], 'Head', True, .9, True)
def bride_rain(): return bride(True)
def a_zhu():
    p = make('a_zhu', True, 49, '#c58f69', 63, .40, .42, {}, mien(tired=.5, sad=.2)); h_ = '#8a5f3c'; pk = many(folds(.8), *[disc(s * .048, y, .0125, '#3a2417') for s in (1, -1) for y in (1.10, 1.20, 1.30)], poly([(-.002, .95), (.002, .95), (.002, 1.5), (-.002, 1.5)], '#5a3c24')); g = tee(p, plain(h_, 'wool', .08, hem=0, more=pk), long=True, off=.012); g = shorten(p, g, 1.02); l = trousers(p, plain('#3c3f45', 'twill', .3), True); zc = p.J['UpperLeg.L'][2] + .02; s = skirt_of(p, 'coat', lambda c: np.minimum(np.minimum(c[:, 1] - .50, 1.05 - c[:, 1]), np.where(c[:, 2] > zc, np.abs(c[:, 0]) - .003 - .03 * np.clip(.8 - c[:, 1], 0, 1), .05)), plain(h_, 'wool', .12, hem=14, more=many(pocket(.13, .95, .13, .14), pocket(-.13, .95, .13, .14))), .0, .88, 1000, waves=.010); fall(p, s, g, l); stand(p, h_, .050, 'wool'); shoes(p, 'shoes06', as_is('#2b2c30', .8, .4)); h = grey(.22); hair(p, 'ponytail01', h); flesh(p, 'eyebrow004', h, lip='#a06a5c', lip_a=.2); return p
def mother():
    p = make('mother', True, 56, '#dcae8b', 36, .42, .42, {'head/head-oval': .4}, mien(smile=.15, tired=.1)); c0 = '#7b6a58'; g = shirt(p, plain('#efe9df', 'silk', .0, more=buttons(W_BTN, '#e0d8ca')), women=True); g2 = over(p, g, 'coat', lambda c: np.where(c[:, 2] > .06, np.abs(c[:, 0]) - .024 - np.clip(c[:, 1] - 1.25, 0, .3) * .30, .05), plain(c0, 'wool', .0, hem=12, more=folds(.6)), .012, .010, 3, 1500); under(p, g, lambda c: np.where(c[:, 2] > .06, np.abs(c[:, 0]) - .06 - np.clip(c[:, 1] - 1.25, 0, .3) * .30, .05), .03); l = trousers(p, plain('#2b2c33', 'wool', .0, hem=0), True); zc = p.J['UpperLeg.L'][2] + .02; s = skirt_of(p, 'coat2', lambda c: np.minimum(np.minimum(c[:, 1] - .58, 1.08 - c[:, 1]), np.where(c[:, 2] > zc, np.abs(c[:, 0]) - .024, .05)), plain(c0, 'wool', .0, hem=14, more=many(pocket(.135, .94, .13, .02), pocket(-.135, .94, .13, .02))), .0, .86, 900, waves=.010); fall(p, s, g2, l); shoes(p, 'shoes03'); q = over_shoulders(p, 1.43, 1.53, .060, 0, .003); tube(p, 'chain', q, .0016, metal('#d2ae4a', .25), 5); h = grey(.12); bob(p, h, -.070, .068, 'bob01', 1.0); flesh(p, 'eyebrow011', h, lip='#b0675e', lip_a=.5, blush=.15); return p


def ming(p):
    g = tee(p, plain('#dcd8cc', dirt=.25)); trousers(p, plain('#3d4a5c', 'twill', .3, hem=16), to=1.02); watch_vest(p, g); wristband(p)
def a_ming():
    p = make('a_ming', False, 24, '#c8936c', 33, .42, .56, {'mouth/mouth-scale-horiz-incr': .3}, mien(smile=.45)); slippers(p); ming(p); h = '#241f1c'; hair(p, 'short02', h); flesh(p, 'eyebrow010', h, stubble=.12, feet=True, budget=(4300, 1500, 3400)); return p
def hao():
    p = make('hao', False, 28, '#d3a27c', 34, .40, .46, {}, mien(tired=.4, sad=.1)); w = '#d9d8d0'; shirt(p, plain(w, dirt=.4, more=many(buttons(BTN, '#b9b8ae'), pocket(.088, 1.345, .090, .10), badge(card('#22548c', name='阿豪', seed=34), -.088, 1.345, .054, .033), lambda c, col: collar_paint(c, col, '#c4c3ba'))), .66); trousers(p, plain('#33363e', 'twill', .3)); shoes(p, 'shoes04', as_is('#222226', .6, .4)); h = '#231e1b'; hair(p, 'short02', h, drop=under_cap_at(p)); flesh(p, 'eyebrow010', h, stubble=.55); ballcap(p, '#22548c', '#1b426e', '#e8e4d8'); return p


# --- the infected -------------------------------------------------------------------------------------------------------
DEADM = mien(tired=.0, stern=.35, open_=.55)
def corpse(name, woman, years, tone_, seed, weight=.4, muscle=.45, face={}, gape=.6, **k):
    p = make(name, woman, years, tone_, seed, weight, muscle, face, mien(stern=.35, open_=gape), **k); p.gape = gape; return p
def undead(p, at=(), h='#1c1814', budget=(3000, 900, 1000), dens=(1.6, 1.0, .75), feet=False, milk=.78, blood=1.0, sores=1.0, brow=None, stubble=.0, **k):
    e = heads.H[p.name]; x = skins.death(p, at, blood, sores, p.seed); a = dict(tone=p.tone_, age=ages(p.years, p.woman), years=max(p.years, 42), woman=p.woman, root_col=getattr(p, 'hair_col', h), seed=p.seed, brow=dict(col=h, **dict(dict(wild=.8), **e.get('brow', {}))), roots=getattr(p, 'rooted', None), comb=getattr(p, 'combed', None), stubble=stubble, extra=x, dead=True); a.update(e.get('skin', {})); s = skins.skin(**a)
    faces.bare(p, s, s, s, skins.eyes(dead=milk, red=.8, white='#c9bfa6'), budget=(7600, budget[1], budget[2]), dens=(1.75, 1.0, .75), feet=feet, gape=1); return p
def torn(paint, p, holes, at=(), h='#4a0f0c', wound=True):
    """Clothes after it: [holes]: (x, y, how wide, how high) on the chest or the thighs, the flesh under them; [at]: blood."""
    J = p.J
    r = np.random.RandomState(p.seed * 7 + len(at)); at = [(np.array(q) + r.uniform(-1, 1, 3) * [.045, .05, .02], a * r.uniform(.70, 1.05), k) for q, a, k in at]
    def f(c):
        col = paint(c); x, y = c.P[:, 0], c.P[:, 1]; n = cloud(c, .030, 98) * .30 + cloud(c, .010, 99) * .16
        col = spill(c, col, list(at), h, .55, 1)
        for (cx, cy, w, hh) in holes:
            fr = c.N[:, 2] > .1; d = np.hypot((x - cx) / (w / 2), (y - cy) / (hh / 2)) + n; k = (1 - smooth(d, .90, 1.0)) * fr; meat = 1 - smooth(d + cloud(c, .012, 100) * .2, .25, .70); sk = rgb(p.tone_) * .62; o = sk * (1 - meat[:, None]) + (rgb('#5a1712') * (.75 + .5 * cloud(c, .006, 101))[:, None]) * meat[:, None]; col = col * (1 - k[:, None]) + o * k[:, None]; c.rough = np.where(k * meat > .4, .32, c.rough); c.height = (c.height if c.height is not None else 0) - k * .0016 - k * meat * .002 * (1 + .5 * cloud(c, .008, 102)); e = np.exp(-((d - 1.0) / .07) ** 2) * fr; col = col * (1 - .55 * e)[:, None]
        return col
    return f
CH = lambda p, x=0, y=1.38: np.array([x, y, .20])
def hands_(p): return [(p.J['Wrist.' + s], .15, .8) for s in 'LR']


def infected():
    p = corpse('infected', False, 34, '#9a9a86', 5, .42, .48); at = [(CH(p), .17, 1.0), (CH(p, -.05, 1.20), .12, .8), (CH(p, .10, 1.12), .10, .8)]; d = '#b3ad9c'; g = shirt(p, torn(plain(d, dirt=.55, more=many(lambda c, col: collar_paint(c, col, '#989282'), buttons(BTN, '#5d584c'))), p, [(.10, 1.13, .085, .12)], at + hands_(p)), None, budget=1700); suit_legs(p, torn(plain('#3a3942', 'wool', .6, hem=0), p, [(.16, .60, .08, .10)], [(np.array([.16, .58, .18]), .13, .9)]), budget=800); shoes(p, 'shoes04', as_is('#262424', .6, .5), 600); necktie(p, '#2f3f5a', 1.16); h = '#221e19'; hair(p, 'short01', h); return undead(p, [(np.array([0, 1.50, .16]), .09, .9)], h, stubble=.3)
def inf_dress():
    p = corpse('inf_dress', True, 31, '#a09d8b', 51, .36, .42); g_ = '#7d8f86'; at = [(CH(p, .03), .17, 1.0), (np.array([0, .92, .2]), .16, .7)]; pat = flowers(('#c9cfc2', '#a9b8ac'), .014, .032, None, 51); pn = lambda **k: torn(plain(g_, 'cotton', .45, more=pat, **k), p, [(-.06, 1.16, .07, .09)], at); g = tee(p, pn(hem=10), .16, budget=1300); q = shorten(p, g, 1.04); s = skirt_of(p, 'gown', lambda c: np.minimum(c[:, 1] - .50 - .02 * np.sin(c[:, 0] * 60), 1.06 - c[:, 1]), torn(plain(g_, 'cotton', .5, hem=10, more=pat), p, [(.12, .72, .10, .12)], at), .0, .94, 800, waves=.028, join=q); shoes(p, 'shoes03', as_is('#3a2c2a', .7, .4), 700, bare=True); h = '#25201d'; hair(p, 'long01', h, trim=lambda c: c[:, 1] + .24 + .02 * np.sin(c[:, 0] * 160)); return undead(p, [(np.array([.15, .42, .1]), .14, .9), (p.J['LowerArm.R'], .09, .9)], h, budget=(3000, 900, 2200))
def inf_vendor():
    p = corpse('inf_vendor', True, 56, '#949079', 52, .70, .45); at = [(CH(p), .15, .9), (np.array([.05, .95, .25]), .20, .8)]; g = tee(p, torn(plain('#a08457', dirt=.6), p, [], at), .62, budget=1500); l = trousers(p, plain('#46424a', 'twill', .6), True, budget=1000); shoes(p, 'shoes06', as_is('#3c4a56', .8, .5), 600); ap = torn(plain('#8f3a30', 'twill', .55, hem=10), p, [], at); apron(p, g, l, ap, low=.60, budget=800); h = grey(.45, '#3a322c'); hair(p, 'short02', h, trim=lambda c: np.minimum(under_f(p)(c), 1)); undead(p, [], h); ballcap(p, '#8a3a30', '#75302a', '#c9bda0'); return p
def under_f(p, dy=.012): s = skull(p); y = s['top'] - .066 + dy - p.J['Head'][1]; return lambda c: y - c[:, 1]
def inf_runner():
    p = corpse('inf_runner', False, 24, '#a5a18e', 53, .22, .50, gape=.8); at = [(CH(p, .04), .15, 1.0)]; num = many(poly([(-.075, 1.21), (.075, 1.21), (.075, 1.32), (-.075, 1.32)], '#e6e2d6', rough=.6), text('2291', 0, 1.265, '#22242a', width=.115)); g = tee(p, torn(plain('#b9482a', 'nylon', .4, hem=10, more=num), p, [(-.09, 1.12, .07, .08)], at), .10, budget=1300); trousers(p, plain('#23262e', 'nylon', .4, hem=10, more=lambda c, col: put(c, col, '#b9482a', smooth(.012 - np.abs(c.P[:, 2] - p.J['UpperLeg.L'][2] - .02), -.0006, .0006) * (np.abs(c.N[:, 0]) > .4))), to=.60, budget=700); shoes(p, 'shoes05', as_is('#d2602f', .8, .4), 700, '#cfccc2'); h = '#231e1b'; hair(p, 'short02', h); return undead(p, [(np.array([-.15, .48, .12]), .12, 1.0), (p.J['LowerArm.L'], .10, 1.0), (np.array([.13, .75, .1]), .12, .8)], h, budget=(3000, 900, 2600))
def inf_brute():
    p = corpse('inf_brute', False, 41, '#a6aa92', 54, .82, .95, {'head/head-square': .6, 'chin/chin-width-incr': .6, 'neck/neck-scale-horiz-incr': .8}, .9); q = p.canon; f = arm_at(p)(q); k = np.exp(-((np.abs(q[:, 0]) - .20) / .10) ** 2) * smooth(q[:, 1], 1.28, 1.42) * smooth(1.66 - q[:, 1], 0, .1); ar = smooth(np.abs(q[:, 0]), .16, .27) * smooth(f, .0, .25) * (np.exp(-((f - .55) / .5) ** 2) + .7 * np.exp(-((f - 1.35) / .3) ** 2)); p.v = p.v + p.nrm * (.030 * k + .017 * ar)[:, None]; p.nrm = normals(p.v, p.bt); at = [(CH(p, .03, 1.34), .20, 1.0), (CH(p, -.09, 1.12), .12, .8)]; g = tee(p, torn(plain('#3e4148', dirt=.7), p, [(-.10, 1.12, .10, .13)], at), .10, budget=1500); trousers(p, plain('#4b4a44', 'twill', .8), budget=1000); shoes(p, 'shoes02', as_is('#5a4632', .7, .6), 600); hi = '#c2c4a4'
    def m(c, col): y = c.P[:, 1]; x = np.abs(c.P[:, 0]); e = c.mm * .0006; return put(c, col, hi, np.maximum(smooth(.022 - np.abs(y - 1.08), -e, e), smooth(.022 - np.abs(x - .12), -e, e) * (y > 1.08)))
    waistcoat(p, g, torn(plain('#b85a24', 'nylon', .65, hem=8, more=m), p, [], at), .035, .016, budget=900); x = np.abs(p.canon[:, 0]); p.hidden[(x > .085) & (x < p.J['UpperArm.L'][0] - .030) & (p.canon[:, 1] > 1.36) & (p.canon[:, 1] < 1.56)] = True; undead(p, [], '#231f1b', budget=(3000, 900, 2600), brow='eyebrow009'); hardhat(p, '#c79a2c'); return p
def hardhat(p, h):
    s = skull(p); n = 36; y0 = s['top'] - .082; a = np.linspace(0, 2 * np.pi, n, endpoint=False); fr = np.cos(a); rows = []; hb = [np.array(_ring_(dict(s, top=0), e, n)) * [1, 0, 1] + [0, y0 + y, 0] for y, e in ((-.004, .003), (.012, .005), (.028, .004))]; sheet(p, 'band', hb, flat('#2a2a2c', .8), 'Head', True, .4, True); pt = lambda c: (c.rough.__setitem__(slice(None), .38), soil(c, shade(c, np.tile(rgb(h), (c.n, 1)) * (1 + .07 * cloud(c, .04, 3))[:, None]), .6, feet=False))[1]
    for t in (0, .2, .4, .6, .8, .93, 1.0): r = _ring_(s, .020, n); k = math.cos(t * math.pi / 2) ** .8 if t < 1 else 0; ridge = .006 * np.exp(-(r[:, 0] / .016) ** 2) * (t > .1); r[:, 0] *= k; r[:, 2] = s['z'] + (r[:, 2] - s['z']) * k; r[:, 1] = y0 + .101 * math.sin(t * math.pi / 2) + ridge; rows.append(r)
    b = rows[0].copy(); o = norm((b - [0, y0, s['z']]) * [1, 0, 1]); br = b + o * (.012 + .034 * smooth(fr, .3, .9))[:, None] - np.stack([0 * a, .003 + .010 * smooth(fr, .3, .9), 0 * a], 1); sheet(p, 'hat', [b * 1.0 - [0, .004, 0], br - [0, .003, 0], br, *rows], pt, 'Head', True, .8, False)
def _ring_(s, e, n): import extras; return extras._ring(s, 0, e, n)
def inf_patient():
    p = corpse('inf_patient', False, 47, '#b4b6a5', 55, .24, .34, gape=.5); g_ = '#a9c4c2'; at = [(CH(p, .02, 1.42), .12, .8), (np.array([-.05, .80, .2]), .14, .6)]
    def dots(c, col): u, v = c.um[:, 0] / .040, c.um[:, 1] / .040; r = np.floor(v); d = np.hypot((u + .5 * (r % 2)) % 1 - .5, v % 1 - .5) * .040; return put(c, col, '#5f8f96', smooth(.0045 - d, -.0004, .0004))
    slippers(p, '#e9eef2', '#d5d8d2'); g = tee(p, torn(plain(g_, dirt=.3, hem=10, more=dots), p, [], at), .60, off=.006, budget=1300); q = shorten(p, g, 1.03); skirt_of(p, 'gown', lambda c: np.minimum(c[:, 1] - .56, 1.05 - c[:, 1]), torn(plain(g_, dirt=.35, hem=10, more=dots), p, [], at), .0, .90, 800, waves=.018, join=q); wristband(p); return undead(p, [(p.J['LowerArm.L'] + [.03, -.03, .04], .05, .7)], '#6a655e', feet=True, budget=(4300, 900, 3200), sores=1.2)
def inf_crawler():
    p = corpse('inf_crawler', False, 26, '#8f907e', 56, .38, .5, gape=.75); at = [(CH(p), .18, 1.0), (np.array([-.14, .45, .1]), .20, 1.0), (np.array([.16, .50, .15]), .17, .9)]; hoodie(p, '#3f5a4c'); g = [q for q in p.pieces if q.name == 'top'][0]; g.paint = torn(g.paint, p, [(.08, 1.18, .10, .10)], at + hands_(p)); g.budget = 1500; l = trousers(p, torn(denim('#3a4252', .6), p, [(.15, .55, .09, .15), (-.15, .62, .10, .12)], at), budget=1100); i = p.pieces.index(l); r = lambda c: np.where(c[:, 0] < 0, c[:, 1] - .34 - .02 * np.sin(c[:, 2] * 70) - .015 * np.sin(c[:, 0] * 130), 1.0); q = clip(l, r(l.canon)); q.budget, q.dens = 1100, 1; p.pieces[i] = q; sh = shoes(p, 'shoes06', as_is('#4a4038', .8, .6), 700); sh.take(sh.centre()[:, 0] > 0); p.hidden[(p.canon[:, 0] < 0) & (p.canon[:, 1] < .40)] = True; stump(p); h = '#241f1b'; hair(p, 'short02', h); return undead(p, [], h)
def stump(p):
    """What is left of the right shin: torn flesh, the two bones."""
    k, f = p.J['LowerLeg.R'], p.J['Foot.R']; ax = norm(f - k); u = norm(np.cross(ax, [0, 0, 1])); w = np.cross(ax, u); L = np.linalg.norm(f - k); r = np.random.RandomState(2); t = np.linspace(0, 2 * np.pi, 18, endpoint=False); at = lambda d, R, j=0: [k + ax * (d + j * r.uniform(-1, 1)) + (u * math.cos(a) + w * math.sin(a)) * R * (1 + j * 8 * r.uniform(-.5, .5)) for a in t]
    rows = [at(L * .26, .052), at(L * .34, .050, .006), at(L * .40, .044, .012), at(L * .42, .026, .006), at(L * .40, .0)]; sheet(p, 'stump', rows, lambda c: (c.rough.__setitem__(slice(None), .3), rgb('#5a1712') * (.8 + .5 * cloud(c, .010, 5) + .25 * grain(c, 3) * .3)[:, None])[1], 'LowerLeg.R', True, .8, False); bn = lambda c: (c.rough.__setitem__(slice(None), .5), rgb('#cdbf98') * (.75 + .25 * cloud(c, .02, 6))[:, None])[1]
    for o, e, R in ((u * .010 + w * .006, .56, .0125), (-u * .016 - w * .008, .50, .0075)): a = k + ax * L * .36 + o; b = k + ax * L * e + o; tube(p, 'bone', [a + (b - a) * x for x in np.linspace(0, 1, 5)], [R, R * .92, R * .95, R * .8, R * .25], bn, 9, one(p, 'LowerLeg.R', 45), False, .7)
def inf_ming():
    p = corpse('inf_ming', False, 24, '#aaa28e', 33, .42, .56, {'mouth/mouth-scale-horiz-incr': .3}, .35); slippers(p); ming(p); h = '#241f1c'; hair(p, 'short02', h); return undead(p, [], h, feet=True, budget=(3600, 1000, 3000), blood=.4, sores=.6, milk=.6)
def inf_victor():
    p = victor('inf_victor', True); h = grey(.25); p.tone_ = '#b3ad9b'; return undead(p, [], h, brow='eyebrow010', blood=.3, sores=.5, milk=.65, budget=(3600, 1000, 1000))
def inf_student():
    p = corpse('inf_student', False, 19, '#9b9a89', 57, .34, .42); at = [(CH(p, .02), .18, 1.0), (np.array([-.14, 1.30, .02]), .14, 1.0)]; hoodie(p, '#8b8d92', text('NTU', 0, 1.33, '#3a4a6a', width=.15)); g = [q for q in p.pieces if q.name == 'top'][0]; g.paint = torn(g.paint, p, [(-.07, 1.15, .09, .10)], at + hands_(p)); g.budget = 1500; trousers(p, torn(denim('#39404f', .5), p, [(.15, .70, .08, .10)], [(np.array([.14, .72, .18]), .14, .8)]), budget=1000); shoes(p, 'shoes05', as_is('#7a2f2a', .7, .5), 700); h = '#1f1b19'; hair(p, 'short02', h); return undead(p, [], h)

PEOPLE = 'zhen ah_hui kao lu maya captain_chen dr_lin lulu amy jun ho fei victor wang sister_hsu mr_wu ting porter clerk neighbour neighbour_woman watch_man watch_woman a_ming hao mei_hui mother fang pei_shan pupil_girl pupil_boy pupil_boy2 mrs_tseng bao mrs_yeh mr_yeh bride bride_rain groom hsieh a_zhu grandma_lin guest mr_liao mrs_liao chiu kuei hung a_tu penglai_guard port_guard crew_guard ko'.split()
INFECTED = 'infected inf_dress inf_vendor inf_runner inf_brute inf_patient inf_crawler inf_ming inf_victor inf_student'.split()
