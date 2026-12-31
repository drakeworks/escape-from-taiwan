"""WP-222: the skin of a scanned head, painted hair by hair and pore by pore at about seven texels a millimetre: blood and brown under it, pores and the lines between them, lips, brows,
stubble, moles, what the years draw. Painters as in paint.py; [Sheet] is the flat face with its landmarks to draw on (u, v of the scan's own picture, v up)."""
import functools, math, numpy as np, cv2
from scipy.interpolate import splprep, splev
from scipy.spatial import cKDTree
import faces
from person import *
from paint import SKINS, cheek
BLOOD = np.array([.10, .60, .56], np.float32); BROWN = np.array([.40, .60, .85], np.float32)   # what each takes from red, green and blue
L = faces.marks()


def spline(pts, n=60, closed=False, s=0):
    pts = np.asarray(pts, float); k = min(3, len(pts) - 1); t, _ = splprep(pts.T, s=s, k=k, per=closed); return np.stack(splev(np.linspace(0, 1, n), t), 1)
def mirror(a): return np.asarray(a) * [-1, 1] + [1, 0]


@functools.lru_cache(None)
def body_uv(n):
    """The scan's picture -> where the same skin is in MakeHuman's (their photographs of skin)."""
    d = faces.pack(); S = 1024; t, u = d['tt'][n], d['vt'][d['ut'][n]].astype(float); u = u - (0 if n == 'face' else 1) * np.array([1, 0]); T = np.stack([u[..., 0] * S, (1 - u[..., 1]) * S], 2).astype(np.float32); m = d['muv'][t]; ok = np.ptp(m, axis=1).max(1) < .15; T, m = T[ok], m[ok]; tri = np.zeros((S, S), np.int32); b = np.zeros((S, S, 2), np.float32); F.raster(len(T), T.reshape(-1).copy(), S, S, tri, b, 24)
    y, x = np.nonzero(tri >= 0); bb = b[y, x]; w = np.stack([1 - bb.sum(1), bb[:, 0], bb[:, 1]], 1); o = np.zeros((S, S, 2), np.float32); o[y, x] = np.einsum('ij,ijk->ik', w, m[tri[y, x]]); return cv2.GaussianBlur(o, (0, 0), 3) if n == 'face' else o


class Sheet:
    def __init__(s, c):
        s.c, s.S, p = c, c.size, c.piece; w, a = p.wuv.reshape(-1, 2), p.at.reshape(-1, 2); s.k = [np.polyfit(w[:, i], a[:, i], 1) for i in (0, 1)]; g = np.zeros((s.S, s.S, 3), np.float32); g[c.yy, c.xx] = c.V; m = c.mask; s.m = m; s.N = np.zeros_like(g); s.N[c.yy, c.xx] = c.N; s.V = g
        ox, oy = m & np.roll(m, 1, 1) & np.roll(m, -1, 1), m & np.roll(m, 1, 0) & np.roll(m, -1, 0); s.Jx = np.where(ox[..., None], (np.roll(g, -1, 1) - np.roll(g, 1, 1)) / 2, 0); s.Jy = np.where(oy[..., None], (np.roll(g, -1, 0) - np.roll(g, 1, 0)) / 2, 0); s.E, s.G, s.F_ = [np.maximum((a * b).sum(2), 0 if i == 2 else 1e-12) if i < 2 else (a * b).sum(2) for i, (a, b) in enumerate(((s.Jx, s.Jx), (s.Jy, s.Jy), (s.Jx, s.Jy)))]
        s.area = np.where(ox & oy, np.sqrt(np.maximum(s.E * s.G - s.F_ ** 2, 0)) * 1e6, 0)       # square millimetres a texel
    def px(s, uv): q = faces.tile(np.asarray(uv, float)); return np.stack([np.polyval(s.k[0], q[:, 0]) - .5, np.polyval(s.k[1], q[:, 1]) - .5], 1)
    def at(s, g, q): return g[np.clip(q[:, 1].round().astype(int), 0, s.S - 1), np.clip(q[:, 0].round().astype(int), 0, s.S - 1)]
    def step(s, q, D):
        """How far on the sheet a small move [D] (metres) on the face goes."""
        a, b, E, G, f = [s.at(x, q) for x in (s.Jx, s.Jy, s.E, s.G, s.F_)]; u, v = (a * D).sum(1), (b * D).sum(1); det = np.maximum(E * G - f * f, 1e-20); o = np.stack([(G * u - f * v) / det, (E * v - f * u) / det], 1); n = np.linalg.norm(o, axis=1, keepdims=True); return o * np.minimum(1, 6 / np.maximum(n, 1e-6))
    def way(s, q, a, side):
        """On the face at [q]: the direction [a] from outwards (0) to up (90 degrees)."""
        n = s.at(s.N, q); up = norm(np.array([0, 1.0, 0]) - n * n[:, 1:2]); out = np.cross(up, n) * np.asarray(side).reshape(-1, 1); return out * np.cos(a)[:, None] + up * np.sin(a)[:, None]
    def hairs(s, q, a0, a1, long, val, side, steps=5, lay=None, taper=.35, wob=.0, rs=None):
        """Single hairs from the texels [q]: from direction [a0] to [a1] (radians, as in [way]), [long] metres, drawn into a layer of cover (0..255)."""
        lay = np.zeros((s.S, s.S), np.uint8) if lay is None else lay; n = len(q); P = [q.astype(float)]; a0, a1, long, val, side = [np.broadcast_to(np.asarray(x, float), n).copy() for x in (a0, a1, long, val, side)]
        for k in range(steps): t = k / max(steps - 1, 1); a = a0 + (a1 - a0) * t; P.append(P[-1] + s.step(P[-1], s.way(P[-1], a, side) * (long / steps)[:, None]))
        P = np.stack(P, 1); I = np.round(P * 16).astype(np.int32); cut = max(2, int(steps * .6))
        for i in range(n):
            v = float(val[i]); cv2.polylines(lay, [I[i, cut - 1:]], False, v * taper, 1, cv2.LINE_AA, 4) if taper < 1 else None; cv2.polylines(lay, [I[i, :cut + 1]], False, v, 1, cv2.LINE_AA, 4)
        return lay
    def area_(s, uv, soft=2.0):
        """A closed shape on the face, 0..1."""
        g = np.zeros((s.S, s.S), np.uint8); cv2.fillPoly(g, [np.round(s.px(uv) * 16).astype(np.int32)], 255, cv2.LINE_AA, 4); return cv2.GaussianBlur(g.astype(np.float32) / 255, (0, 0), soft)
    def line(s, uv, lay, a=1.0, ends=(.0, .0), thick=1):
        """A line whose strength swells from its ends."""
        q = s.px(uv); n = len(q); I = np.round(q * 16).astype(np.int32); t = np.linspace(0, 1, n); k = a * np.clip(np.sin(np.pi * np.clip(t * (1 - ends[0] - ends[1]) + ends[0] + 1e-3, 0, 1)), 0, 1) ** .7; t_ = np.zeros((s.S, s.S), np.float32) if lay is None else lay; sm = np.zeros((s.S, s.S), np.uint8)
        for i in range(n - 1): cv2.line(sm, I[i], I[i + 1], float(255 * min(1, (k[i] + k[i + 1]) / 2)), thick, cv2.LINE_AA, 4)
        np.maximum(t_, sm.astype(np.float32) / 255, out=t_); return t_
    def pick(s, dens, rs):
        """Points on the sheet, [dens] (a grid) of them a square millimetre."""
        w = (dens * s.area).ravel(); n = rs.poisson(max(w.sum(), 0)); cs = np.cumsum(w); i = np.searchsorted(cs, rs.rand(n) * cs[-1]); i = np.minimum(i, len(w) - 1); return np.stack([i % s.S + rs.rand(n) - .5, i // s.S + rs.rand(n) - .5], 1)
    def list_(s, g): return g[s.c.yy, s.c.xx]


def voronoi(s, dens, rs):
    """Skin's own pattern: pores about [dens] a square millimetre (a grid) and the lines between them. -> how near a pore (0..1), how near a line (0..1)."""
    q = s.pick(dens, rs); g = np.full((s.S, s.S), 255, np.uint8); I = np.round(q).astype(int); I = I[(I >= 0).all(1) & (I < s.S).all(1)]; g[I[:, 1], I[:, 0]] = 0; d, lab = cv2.distanceTransformWithLabels(g, cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL); e = ((lab != np.roll(lab, 1, 0)) | (lab != np.roll(lab, 1, 1))).astype(np.float32); sz = np.zeros(lab.max() + 1, np.float32); sz[:] = rs.rand(len(sz)); return d, e, sz[lab]


def calm(h, k=.10): c = rgb(h); return c * (1 - k) + c.mean() * k
def tone_of(c, tone, age, k=1.0):
    """The colour a skin has all over: the tone, clouded, with what the photographs know of necks, hands and knees."""
    n = c.piece.name; R = 1
    if n in ('head', 'nape', 'limbs', 'hands'):
        uv = c.uv if n in ('limbs', 'hands') else sample(body_uv('face' if n == 'head' else 'nape'), c.uv - (0 if n == 'head' else np.array([1, 0], np.float32))); b = sum(sample(image(SKINS[a]), uv)[:, :3] * q for a, q in age); m = sum(cheek(SKINS[a]) * q for a, q in age); R = np.clip(b / m, .3, 1.6)
        if n in ('head', 'nape'):
            lo = np.stack([blur(c, R[:, i], 5.0) for i in range(3)], 1); h = c.P[:, 1] - 1.6685 + .31 * (c.P[:, 2] - .115); w = smooth(-h, .070, .125)[:, None]; R = (1 + .55 * np.clip(R - lo, -.10, .10)) * (1 - w) + (.35 + .65 * R) * w
        else: R = .35 + .65 * R
    return calm(tone)[None] * R ** .85


def body_skin(tone, age, relief=.0009, extra=None, ao=(.50, .66, .72)):
    """Arms, hands, legs, necks: under the same light as the face."""
    def f(c):
        col = tone_of(c, tone, age); g = col.mean(1); a, b = cloud(c, .05, 61), cloud(c, .012, 62); col = col * np.exp(-(BLOOD * (.045 * a + .03 * b)[:, None] + BROWN * (.035 * cloud(c, .09, 63))[:, None])); c.skin[:] = 1; c.rough[:] = .52 + .05 * cloud(c, .02, 9); hi = g - blur(c, g, 2.2); c.height = blur(c, np.clip(hi / max(g.mean(), .1), -.10, .10), .9) * relief * .6; o = c.occ[:, None]
        col = col * (1 - (1 - o) * np.array(ao, np.float32)); return extra(c, col) if extra else col
    return f


def lip_of(tone): t = calm(tone); c = t * .52 + rgb('#a04f46') * .48; return '#%02x%02x%02x' % tuple(int(255 * x) for x in np.clip(c, 0, 1))
def skin(tone='#d9a57f', age=(('ym', 1.0),), years=25, woman=False, lip=None, lip_a=.5, blush=.0, stubble=.0, stub_col='#2a2422', brow={}, freckle=.0, moles=3, oily=.0, roots=None, root_col='#1d1815', comb=None, crease=.6, bags=.0, extra=None, seed=1, wrinkle=None, dead=False):
    """[brow]: col, thick, dens, arch, long. [roots](P): 0..1, where the hair grows; [comb](P): which way it lies there (radians from outwards to up)."""
    old = float(np.interp(years, [28, 45, 62, 85], [0, .22, .62, 1.0])) if wrinkle is None else wrinkle; lip = lip or lip_of(tone); rest = body_skin(tone, age, extra=extra if dead else None); own = body_skin(tone, age, ao=(.24, .34, .38))
    def inside(c):   # eye sockets, the mouth
        m = c.piece.name == 'mouth'; c.skin[:] = 0 if m else 1; c.rough[:] = 1 if m else .3; o = c.occ[:, None]; return rgb('#9c5a4c')[None] * (.05 if m else .55) * (.25 + .75 * o)
    def nape(c):
        k0 = roots(c.P) if roots is not None else np.zeros(c.n, np.float32); c.occ = np.maximum(c.occ, .55 * k0).astype(np.float32); col = own(c); c.height = None
        if roots is None or getattr(c.person, 'bald', False): col = col * np.exp(-(BROWN * .05 + BLOOD * .015))[None]
        if roots is not None: k = roots(c.P); col = root_paint(c, col, k, None); c.rough[:] = .52 + .43 * k; c.skin[:] = 1 - k
        if dead and extra: col = extra(c, col)
        return col
    def root_paint(c, col, k, lay):
        n = np.clip(k * (.95 + .05 * grain(c, 7) + .06 * cloud(c, .012, 21)), 0, 1)[:, None]; return col * (1 - n * .97) + rgb(root_col) * (.64 + .10 * grain(c, 8)[:, None]) * n * .97
    def f(c):
        if c.piece.name in ('socket', 'mouth'): return inside(c)
        if c.piece.name == 'nape': return nape(c)
        s = c._sheet = Sheet(c); rs = np.random.RandomState(seed * 7919 + 5); u, v = c.uv[:, 0], c.uv[:, 1]; col = tone_of(c, tone, age); one = lambda: np.zeros((s.S, s.S), np.float32); half = lambda k: np.where(u < .5, u, 1 - u)
        x = np.where(u < .5, u, 1 - u)   # one side; the other is its mirror
        def spot(p, ru, rv): return np.exp(-((x - p[0]) / ru) ** 2 - ((v - p[1]) / rv) ** 2)
        eye_o, eye_i, lid_u, lid_l, wing, corner, tip = L[36], L[39], (L[37] + L[38]) / 2, (L[40] + L[41]) / 2, L[31], L[48], L[30]; ex = (eye_o[0] + eye_i[0]) / 2; ey = (lid_u[1] + lid_l[1]) / 2
        # --- blood and brown ---
        A, B, C3 = cloud(c, .045, 71), cloud(c, .014, 72), cloud(c, .005, 73); face = smooth(-(c.P[:, 1] - 1.6685 + .31 * (c.P[:, 2] - .115)), .125, .07)
        nose = spot((.5, tip[1]), .055, .060) + .8 * spot((wing[0] - .005, wing[1] + .045), .030, .040); cheekm = spot((.285, .565), .085, .085); ear = smooth(.115 - x, 0, .03) * smooth(v, .42, .47) * smooth(.75 - v, 0, .03)
        h = .045 * A + .030 * B + .022 * C3 + (.10 + blush * .55) * cheekm * (1 + .35 * B) + .20 * nose * (1 + .3 * B) + .22 * ear + .12 * spot((.5, L[8][1] + .035), .05, .03) + .14 * spot((ex, ey), .075, .035) - .05 * spot((.5, .86), .2, .08); h = h * face + (1 - face) * (.045 * A + .03 * B)
        m = .035 * A * (1 if years < 50 else 1.6) + .018 * cloud(c, .02, 75) + .05 * smooth(v, .76, .90) + (.10 + .20 * bags) * spot((ex + .012, lid_l[1] - .020), .050, .020) + .07 * spot((ex, lid_u[1] + .030), .050, .022) + .05 * smooth(.30 - v, 0, .06) * (1 - face) + .06 * spot((corner[0] - .005, corner[1]), .03, .035)
        if not woman: b = np.clip(spot((.5, L[8][1] + .03), .16, .075) + spot((.455, .485), .06, .022), 0, 1) * (.35 + stubble); m += .10 * b; h -= .10 * b                                                  # beards show blue-grey through the skin
        if old: spots = smooth(cloud(c, .009, 77) + .35 * cloud(c, .05, 78), 1.05, 1.45) * smooth(old, .35, .9); m += spots * .42 * np.clip(smooth(v, .60, .75) + smooth(.33 - x, 0, .1), 0, 1); h += old * .10 * smooth(cloud(c, .006, 79), .5, 1.3) * cheekm
        if freckle: m += freckle * .55 * smooth(cloud(c, .0042, 80), .72, 1.15) * np.clip(cheekm + nose, 0, 1)
        # --- moles ---
        mo = one(); hm = one(); q = s.pick(np.where(s.m, .001, 0).astype(np.float32) * 0 + s_grid(c, (face > .5) * ((v > .35) & (v < .95) & (x > .13)) * 1.0) * .002, rs); keep = moles if isinstance(moles, int) else 0
        for i in range(min(keep, len(q))):
            r = (.45 + 1.0 * rs.rand() ** 2.5) / max(math.sqrt(s.at(s.area, q[i:i + 1])[0]), .05); cv2.circle(mo, tuple(np.round(q[i] * 16).astype(int)), int(r * 16), .5 + .5 * rs.rand(), -1, cv2.LINE_AA, 4); cv2.circle(hm, tuple(np.round(q[i] * 16).astype(int)), int(r * 13), float(rs.rand() < .4), -1, cv2.LINE_AA, 4)
        for p, r, a in (moles if not isinstance(moles, int) else ()): q1 = s.px([p])[0]; r = r / max(math.sqrt(s.at(s.area, q1[None])[0]), .05); cv2.circle(mo, tuple(np.round(q1 * 16).astype(int)), int(r * 16), a, -1, cv2.LINE_AA, 4); cv2.circle(hm, tuple(np.round(q1 * 16).astype(int)), int(r * 13), 1.0, -1, cv2.LINE_AA, 4)
        m += s.list_(cv2.GaussianBlur(mo, (0, 0), .9)) * 1.25
        col = col * np.exp(-(BLOOD * h[:, None] + BROWN * m[:, None])) * (1 + .016 * (.5 + .5 * face) * grain_mm(s, .30, 3))[:, None]
        H_ = s.list_(cv2.GaussianBlur(hm, (0, 0), 1.6)) * .00025                                                              # metres of relief
        # --- pores, and the lines between them ---
        big = np.clip(1.0 * spot((.5, tip[1] + .02), .06, .07) + .85 * spot((.385, .585), .060, .055) + .45 * spot((.5, .80), .14, .05) + .35 * spot((.5, L[8][1] + .04), .08, .04), 0, 1); d, e, sz = voronoi(s, s_grid(c, 1.05 - .35 * big), rs); d, e, sz = s.list_(d), s.list_(cv2.GaussianBlur(e, (0, 0), .8)), s.list_(sz); mm = np.sqrt(np.maximum(s.list_(s.area), 1e-4)); pore = np.exp(-(d * mm / (.13 + .10 * big + .05 * old)) ** 2) * (.25 + .75 * sz)
        lipm = lips(s); lp = s.list_(lipm); amp = (1 - lp) * face; H_ -= pore * (.000018 + .000050 * big + .00001 * old) * amp + e * (.000010 + .000012 * old) * amp; col *= (1 - pore * (.05 + .13 * big) * amp)[:, None] ** np.array([.7, 1.1, 1.25], np.float32)
        H_ += blur(c, grain_mm(s, 1.4, 5), .5) * .000010 * amp + (cloud(c, .006, 85) * .00006 + cloud(c, .0025, 86) * .00002) * (1 + 1.4 * old) * amp
        # --- what the years draw, and what every face has ---
        W = years_lines(s, rs, old, crease, woman); W1 = [s.list_(x) for x in W]; H_ += W1[0]; shade_ = W1[1]; col = col * np.exp(-(BLOOD * .55 + BROWN * .30) * shade_[:, None])
        # --- lips ---
        r = lp * (1 + .10 * cloud(c, .006, 88)); lc = rgb(lip)[None] * (1 + .10 * B)[:, None]; up = smooth(v, L[66][1] - .003, L[62][1] + .004); lc = lc * (1 - .07 * up)[:, None]; cr = lip_lines(s, rs); cl = s.list_(cr); wet = s.list_(s.area_(np.concatenate([spline(L[[60, 61, 62, 63, 64]], 30), spline(L[[64, 65, 66, 67, 60]], 30)]), 5.0)); lc = lc * (1 - .30 * np.clip(wet, 0, 1) ** 1.5)[:, None] * (1 - .22 * cl)[:, None]; k = (r * lip_a)[:, None]
        col = col * (1 - k) + lc * (.35 + .65 * col.mean(1, keepdims=True) / rgb(tone).mean()) * k; H_ -= cl * lp * .00011; rim_ = s.list_(cv2.GaussianBlur(lipm, (0, 0), 3) * (1 - cv2.GaussianBlur(lipm, (0, 0), 3))) * 4; col *= (1 + .045 * rim_ * (1 - lp))[:, None]
        # --- roughness ---
        c.skin[:] = 1; c.rough[:] = .52 - .13 * np.clip(nose + spot((.5, .80), .10, .05), 0, 1) * (1 + oily) - .10 * oily * face + .05 * cloud(c, .012, 9) - .05 * e + .08 * pore * big + .05 * old; c.rough = c.rough * (1 - lp) + (.36 + .10 * cl) * lp
        # --- the eyes' edges ---
        lid = lids(s); a, b, cu = [s.list_(x) for x in lid]; a = a * (1 - .5 * old) * (1 if woman else .75); col = col * (1 - a[:, None]) + rgb('#3a2019') * col.mean(1, keepdims=True) * 1.2 * a[:, None]; col = col * (1 - b[:, None] * .55) + rgb('#c47a68') * b[:, None] * .55; c.rough -= .30 * b; col = col * (1 - cu[:, None] * .8) + rgb('#b5564c') * cu[:, None] * .8; c.rough -= .3 * cu
        # --- hairs: the head's edge, stubble, brows ---
        ks = bk = 0; sk_ = 0; PG = np.zeros((s.S, s.S, 3), np.float32); PG[c.yy, c.xx] = c.P
        if roots is not None:
            k = roots(c.P); ks = smooth(k, .45, 1.0); col = root_paint(c, col, ks * .95, None); kg = s_grid(c, np.clip(k * 1.6, 0, 1) * (1 - smooth(k, .85, 1.0) * .6)); q = s.pick(kg * .55, rs); a = comb(s.at(PG, q)) if comb else np.full(len(q), -1.2); a = a + rs.randn(len(q)) * .22; sd = np.where(q[:, 0] < s.px([[.5, .5]])[0, 0], -1, 1); g = s.hairs(q, a, a + rs.randn(len(q)) * .25, .0035 + .004 * rs.rand(len(q)), 150 + 90 * rs.rand(len(q)), sd); g = s.list_(g)[:, None] / 255 * .80; col = col * (1 - g) + rgb(root_col) * g
        if stubble > 0:
            z = np.clip(1.15 * spot((.445, .488), .060, .014) + .9 * spot((.5, L[57][1] - .028), .020, .012) + 1.0 * spot((.5, L[8][1] + .025), .105, .050) + .55 * spot((.29, .33), .10, .06) + .30 * spot((.40, .24), .13, .05), 0, 1) * (1 - np.clip(lp * 3, 0, 1)); q = s.pick(s_grid(c, z * z * 1.5 * (.35 + stubble)), rs); n = len(q); a = -1.35 + rs.randn(n) * .30; g = s.hairs(q, a, a + rs.randn(n) * .2, .0004 + (.0002 + .0011 * stubble) * rs.rand(n), (90 + 120 * rs.rand(n)) * min(1, .55 + stubble), np.where(q[:, 0] < s.px([[.5, .5]])[0, 0], -1, 1), steps=3, taper=.8)
            g = s.list_(g); col = col * (1 - .10 * stubble * z)[:, None]; g = g[:, None] / 255 * .85; col = col * (1 - g) + rgb(stub_col) * g; H_ += g[:, 0] * .00004; sk_ = g[:, 0]
        if brow is not None: g, sh = brows(s, rs, woman=woman, **{k: v_ for k, v_ in brow.items() if k != 'col'}); g, sh = s.list_(g)[:, None], s.list_(sh)[:, None]; bc = rgb(brow.get('col', root_col)); col = col * (1 - .42 * sh) + bc * .42 * sh; col = col * (1 - g) + bc * (.92 + .25 * grain(c, 4)[:, None] * .5) * g; H_ += g[:, 0] * .00010; c.rough += .1 * g[:, 0]; bk = np.clip(g[:, 0] + sh[:, 0] * .5, 0, 1)
        # --- the light it does not get ---
        c.occ = np.maximum(c.occ, .55 * ks).astype(np.float32); o = c.occ[:, None]; col = col * (1 - (1 - o) * np.array([.24, .34, .38], np.float32)) * (.30 + .70 * smooth(o, .05, .38)); c.rough = c.rough + (1 - c.rough) * (1 - smooth(c.occ, .08, .40)); slope(s, c, H_ * .68); c.skin[:] = np.clip(1 - ks - .6 * bk - .7 * sk_, 0, 1); c.rough = c.rough * (1 - ks) + .95 * ks; return extra(c, col) if extra else col
    def g(c): return f(c) if c.piece.name in ('head', 'nape', 'socket', 'mouth') else rest(c)
    return g


def fine(s, c):
    """What the thinned mesh has lost of the scan's shape: the scan's own way out, seen from the mesh's -> x, y, z of the relief."""
    d = faces.pack(); p = c.person; t, u = d['tt']['face'], faces.tile(d['vt'][d['ut']['face']].astype(float)); T = np.stack([np.polyval(s.k[i], u[..., i]) for i in (0, 1)], 2).astype(np.float32); tri = np.zeros((s.S, s.S), np.int32); b = np.zeros((s.S, s.S, 2), np.float32); F.raster(len(T), T.reshape(-1).copy(), s.S, s.S, tri, b, 6)
    q, bb = tri[c.yy, c.xx], b[c.yy, c.xx]; ok = q >= 0; w = np.stack([1 - bb.sum(1), bb[:, 0], bb[:, 1]], 1); H_ = np.where(ok[:, None], norm(np.einsum('ij,ijk->ik', w, p.fN[t[np.maximum(q, 0)]])), c.N); N = c.N; X_ = s.list_(s.Jx); Y_ = -s.list_(s.Jy); X_ = norm(X_ - N * (N * X_).sum(1, keepdims=True)); B = np.cross(N, X_); B = B * np.sign((B * Y_).sum(1, keepdims=True) + 1e-12)
    good = (np.abs((X_ ** 2).sum(1) - 1) < .01); o = np.stack([(H_ * X_).sum(1), (H_ * B).sum(1), (H_ * N).sum(1)], 1); o[~good | (o[:, 2] < .2)] = (0, 0, 1); return o.astype(np.float32)
def s_grid(c, x): g = np.zeros((c.size, c.size), np.float32); g[c.yy, c.xx] = x; return g
def grain_mm(s, mm, seed):
    """Noise whose grains are [mm] millimetres, about -1..1."""
    g = np.random.RandomState(seed).randn(s.S, s.S).astype(np.float32); g = cv2.GaussianBlur(g, (0, 0), max(.4, mm * 3.4)); return s.list_(g / g.std())
def slope(s, c, H_):
    """Relief in metres -> how the skin turns away, on the sheet's own (uneven) scale."""
    g = np.zeros((s.S, s.S), np.float32); g[c.yy, c.xx] = H_; m = s.m; ox, oy = m & np.roll(m, 1, 1) & np.roll(m, -1, 1), m & np.roll(m, 1, 0) & np.roll(m, -1, 0); dx = np.where(ox, (np.roll(g, -1, 1) - np.roll(g, 1, 1)) / 2, 0) / np.sqrt(s.E); dy = np.where(oy, (np.roll(g, -1, 0) - np.roll(g, 1, 0)) / 2, 0) / np.sqrt(s.G)
    o = fine(s, c); c.height = None; c.nor = norm(np.stack([o[:, 0] - np.clip(s.list_(dx), -1.2, 1.2) * o[:, 2], o[:, 1] + np.clip(s.list_(dy), -1.2, 1.2) * o[:, 2], np.maximum(o[:, 2], .25)], 1)).astype(np.float32)


def lips(s):
    o = spline(np.concatenate([L[48:60], L[48:49]]), 160, True); g = s.area_(o, 2.2); w = np.zeros_like(g); w[s.c.yy, s.c.xx] = cloud(s.c, .0035, 87) * .10; return np.clip(smooth(g + w * (g > .02) * (g < .98), .22, .72), 0, 1)
def lip_lines(s, rs):
    """The upright creases of the lips."""
    g = np.zeros((s.S, s.S), np.float32)
    for a, b, n in ((spline(L[[48, 49, 50, 51, 52, 53, 54]], 80), spline(L[[60, 61, 62, 63, 64]], 80), 46), (spline(L[[54, 55, 56, 57, 58, 59, 48]], 80)[::-1], spline(L[[64, 65, 66, 67, 60]], 80)[::-1], 40)):
        for t in np.sort(rs.rand(n) * .86 + .07): i = int(t * 79); k = rs.rand(2) * .35; w = rs.randn() * .0035; p0, p1 = a[i] * (1 - k[0]) + b[i] * k[0], b[i] * (1 - k[1] * .4) + a[i] * k[1] * .4; mid = (p0 + p1) / 2 + [w, 0]; s.line(spline([p0, mid, p1], 8), g, .35 + .65 * rs.rand(), thick=1)
    return cv2.GaussianBlur(g, (0, 0), .7) * 1.25
def lids(s):
    """The lash line, the wet edge of the lower lid, the pink corner."""
    a, b, c = [np.zeros((s.S, s.S), np.float32) for _ in range(3)]
    for f in (lambda x: x, mirror): s.line(f(spline(L[[36, 37, 38, 39]], 40)), a, .80, (.25, .12), 2); s.line(f(spline(L[[36, 41, 40, 39]], 40)), a, .30, (.2, .1), 1); s.line(f(spline(L[[36, 41, 40, 39]], 40) + [0, .0016]), b, 1, (.3, .3), 3); q = s.px(f(np.array([L[39] + [.002, .0005]])))[0]; cv2.circle(c, tuple(np.round(q * 16).astype(int)), int(9 * 16), 1.0, -1, cv2.LINE_AA, 4)
    return cv2.GaussianBlur(a, (0, 0), 1.0), cv2.GaussianBlur(b, (0, 0), 1.0), cv2.GaussianBlur(c, (0, 0), 2.5)


def brows(s, rs, thick=1.0, dens=1.0, arch=.0, long=1.0, tilt=.0, woman=False, a=1.0, wild=.0):
    """Two eyebrows, a hair at a time -> cover of the hairs, and the shadow under them."""
    lay = np.zeros((s.S, s.S), np.uint8); sh = np.zeros((s.S, s.S), np.float32); mid = s.px([[.5, .5]])[0, 0]
    for side, idx in ((-1, [21, 20, 19, 18, 17]), (1, [22, 23, 24, 25, 26])):
        P = L[idx].copy(); t = np.linspace(0, 1, 5); P[:, 1] += np.array([-.004, .001, .006, .004, -.004]) * arch + (t - .4) * tilt * .02 - .006; P[:, 0] = P[0, 0] + (P[:, 0] - P[0, 0]) * (.94 + .12 * long) - side * .006; C = spline(P, 200); d = np.gradient(C, axis=0); nrm = np.stack([-d[:, 1], d[:, 0]], 1); nrm /= np.linalg.norm(nrm, axis=1, keepdims=True); nrm *= np.sign(nrm[:, 1:2])
        n = int(430 * dens * (.85 if woman else 1.1)); x = rs.beta(1.35, 1.30, n); i = (x * 199).astype(int); wide = np.interp(x, [0, .10, .35, .70, 1], [.0085, .0115, .0120, .0080, .0025]) * thick * (.80 if woman else 1.0); o = np.clip(rs.randn(n) * .50, -1.25, 1.25); q = s.px(C[i] + nrm[i] * (wide * o)[:, None])
        up = np.interp(x, [0, .15, .45, .8, 1], [1.30, .80, .36, .02, -.22]) - o * np.interp(x, [0, .3, 1], [.05, .38, .25]); al = up + rs.randn(n) * (.16 + .25 * wild); ln = (.0042 + .0042 * np.interp(x, [0, .4, 1], [.7, 1, .75]) * rs.rand(n)) * (1 + .5 * wild); s.hairs(q, al, al - np.interp(x, [0, 1], [.35, .20]) + rs.randn(n) * .15, ln, (120 + 135 * rs.rand(n)) * a * np.interp(x, [0, .12, .8, 1], [.45, 1, 1, .7]), side, lay=lay, steps=6)
        W = np.interp(np.linspace(0, 1, 200), [0, .10, .35, .70, 1], [.006, .0115, .0125, .0085, .002]) * thick * .72 * (.80 if woman else 1.0); sh = np.maximum(sh, s.area_(np.concatenate([(C + nrm * W[:, None])[14:], (C - nrm * W[:, None])[:13:-1]]), 9.0))
    return cv2.GaussianBlur(lay.astype(np.float32) / 255, (0, 0), .45) * 1.15 * a, sh * min(1, dens) * a


def years_lines(s, rs, old, crease, woman):
    """Folds and wrinkles -> relief in metres, and how deep (0..1) for the colour."""
    H1, S1 = np.zeros((s.S, s.S), np.float32), np.zeros((s.S, s.S), np.float32)
    def groove(C, deep, mm, dark=1.0, ends=(.0, .0), both=True, jag=.0012):
        nonlocal H1, S1
        if deep <= 0: return
        g = np.zeros((s.S, s.S), np.float32)
        for f in ((lambda x: x, mirror) if both else (lambda x: x,)): c = spline(C, 48); w = np.cumsum(rs.randn(48)) * .16; w = (w - np.linspace(w[0], w[-1], 48)) * jag; c = f(c) + np.stack([w * .6, w], 1); s.line(c, g, 1.0, ends, 2)
        r = mm * 6.8; a, b = cv2.GaussianBlur(g, (0, 0), r * .5), cv2.GaussianBlur(g, (0, 0), r * 1.5); a /= max(a.max(), 1e-6); b /= max(b.max(), 1e-6); H1 += (-a + .55 * b) * deep; S1 = np.maximum(S1, (a * dark).astype(np.float32))
    eo, ei, wing, cor = L[36], L[39], L[31], L[48]; k = old; mu = lambda: .75 + .5 * rs.rand()
    lid = spline(L[[36, 37, 38, 39]], 5); groove(lid + np.array([[-.012, .006], [0, .017], [0, .020], [0, .017], [.004, .008]]) * (1.0 + .2 * k), .00045 * crease, .45, .55 * crease)      # the fold of the upper lid
    if k > .5: groove(lid + np.array([[-.020, .010], [-.004, .028], [0, .033], [0, .029], [.004, .018]]), .0004 * k, .6, .4 * k)
    low = spline(L[[36, 41, 40, 39]], 5); groove(low + np.array([[.0, -.012], [0, -.018], [0, -.020], [0, -.019], [.0, -.010]]), .00022 + .0004 * k, .7, .22 + .3 * k); 
    if k > .1: groove(low + np.array([[-.012, -.022], [-.002, -.034], [0, -.039], [0, -.036], [-.002, -.022]]), .00055 * k, 1.0, .40 * k); groove(low + np.array([[-.006, -.006], [0, -.010], [0, -.011], [0, -.010], [.0, -.004]]), .0003 * k, .35, .3 * k)
    nl = np.array([wing + [-.018, .036], wing + [-.036, .006], cor + [-.040, .048], cor + [-.046, .010], cor + [-.040, -.020]]); groove(nl, .00012 + .0021 * k, 2.6, .04 + .26 * k, (.12, .30)); groove(nl[:4], .00030 * k, .7, .15 * k, (.25, .30))                       # from the nose to the mouth
    if k > .1:
        for a, l in ((.75, .055), (.38, .075), (.02, .080), (-.34, .075), (-.68, .060)): l *= .6 + .7 * k * mu(); p = eo + np.array([-.016, -.002]) + np.array([-math.cos(a), math.sin(a)]) * .006; q = p + np.array([-math.cos(a), math.sin(a)]) * l; m = (p + q) / 2 + [0, -.004 - .006 * abs(a)]; groove([p, m, q], .00055 * k * mu(), .45, .42 * k, (.25, .0))
        bv = L[19][1]
        for i, dv in enumerate((.050, .078, .106, .134)):
            a0, a1 = .27 + .05 * rs.rand(), .73 - .05 * rs.rand(); X = np.linspace(a0, a1, 7); Y = bv + dv + .010 * np.cos((X - .5) * 9) + rs.randn(7) * .0022; groove(np.stack([X, Y], 1), .00120 * k * mu(), 1.7, .15 * k, both=False, jag=.0030); groove(np.stack([X, Y], 1), .00025 * k * mu(), .5, .14 * k, (.1, .1), both=False, jag=.0030)
        groove([[.478, L[27][1] + .030], [.476, L[27][1] + .058], [.482, L[27][1] + .085]], .0011 * k * mu(), 1.5, .18 * k); groove([[.462, L[27][1] + .040], [.466, L[27][1] + .066]], .0005 * k, 1.0, .12 * k); groove([[.47, L[27][1] + .006], [.5, L[27][1] + .001], [.53, L[27][1] + .006]], .0005 * k, .6, .3 * k, both=False)
        groove([cor + [-.010, -.010], cor + [-.018, -.036], cor + [-.012, -.066]], .0014 * k, 2.0, .24 * k, (.15, .1)); groove([cor + [-.074, .045], cor + [-.088, .005], cor + [-.080, -.045]], .0008 * k * mu(), 2.2, .14 * k, (.1, .1))
        groove([[.42, L[57][1] - .030], [.5, L[57][1] - .022], [.58, L[57][1] - .030]], .0006 * k, 1.2, .25 * k, both=False)
    if k > .4:
        for t in np.sort(rs.uniform(.10, .90, 7 if not woman else 10)): p = spline(L[[48, 49, 50, 51, 52, 53, 54]], 50)[int(t * 49)]; e = p + [(p[0] - .5) * .18 + rs.randn() * .002, .016 + .012 * rs.rand()]; groove([p + [0, -.003], e], .00030 * k * mu(), .45, .20 * k * mu(), (.35, 0), both=False)
        for i in range(5): y = .47 + i * .034 + rs.randn() * .004; x = .245 + .012 * i + rs.randn() * .01; groove([[x, y + .055], [x - .014, y + .02], [x - .006, y - .020]], .00036 * k * mu(), .7, .13 * k)
    for y, a in ((.150, .6), (.110, 1.0), (.072, .8)) if k > .1 else (): groove([[.30, y + .020], [.42, y], [.5, y - .003], [.58, y], [.70, y + .020]], .0011 * k * a, 2.2, .16 * k * a, (.1, .1), both=False, jag=.004)
    return H1, np.clip(S1, 0, 1)


# --- eyes -------------------------------------------------------------------------------------------------------------
def eyes(iris='#2a180e', rim_='#120a07', size=1.0, white='#d9d2c9', red=.0, dead=.0):
    """An eye close to: the pupil, the iris's fibres in their two rings, the dark edge, the white with its veins; darker under the upper lid."""
    def f(c):
        C, R, ax, sg, th = c.piece.ball; q = c.V - C; d = norm(q); r = np.arccos(np.clip(d @ ax, -1, 1)) * R * 1000; e1 = norm(np.cross([0, 1, 0], ax)); e2 = np.cross(ax, e1); an = np.arctan2(d @ e2, d @ e1); ri = 5.95 * size; k = r / ri; rs = np.random.RandomState(c.person.seed * 13 + 3)
        def rays(n, sharp, seed): z = np.random.RandomState(seed).randn(n); z = np.r_[z, z[:1]]; t = (an / (2 * np.pi) % 1) * n; i = t.astype(int) % n; w = t - np.floor(t); w = w * w * (3 - 2 * w); return z[i] * (1 - w) + z[i + 1] * w
        fib = .55 * rays(150, 1, 1 + c.person.seed) + .45 * rays(70, 1, 2 + c.person.seed) + .3 * np.sin(k * 38 + 2.5 * rays(24, 1, 5)); col_i = rgb(iris)[None] * (.62 + .30 * smooth(k, .34, .48) + .95 * np.exp(-((k - .52) / .10) ** 2) * (.7 + .3 * rays(40, 1, 7))[:].clip(.2, 1.5) + .55 * np.exp(-((k - .74) / .16) ** 2) + .22 * fib * smooth(k, .36, .5))[:, None]; col_i = np.clip(col_i, .004, 1)
        warm = np.exp(-((k - .5) / .13) ** 2)[:, None]; col_i = col_i * (1 + warm * np.array([.10, .04, -.06])); lb = smooth(k, .80, .985)[:, None]; col_i = col_i * (1 - lb * .86) + rgb(rim_) * lb * .86
        pu = smooth(k, .335, .375)[:, None]; col_i = col_i * pu + .006
        w = np.tile(rgb(white), (c.n, 1)); far = smooth(r, 7.0, 13.5)[:, None]; w = w * (1 - far * np.array([.03, .16 + .2 * red, .20 + .22 * red])); n1 = cloud(c, .0042, 91); n2 = cloud(c, .0022, 92); vein = np.clip(1 - np.abs(n1) * 7.5, 0, 1) ** 1.5 * .6 + np.clip(1 - np.abs(n2) * 6, 0, 1) ** 1.5 * .35; w = w * (1 - (vein[:, None] * smooth(r, 7.0, 11.5)[:, None] * (.34 + .55 * red)) * np.array([.12, .75, .72])); w = w * (1 - .10 * smooth(r, ri / 1 + .2, ri + 2.2)[:, None] * 0 - .16 * (1 - smooth(r, ri, ri + 1.1))[:, None])
        e = smooth(r, ri * .955, ri * 1.075)[:, None]; col = col_i * (1 - e) + w * e
        if dead: mk = np.array([.50, .53, .50], np.float32) * (1 + .10 * cloud(c, .004, 97)[:, None]) * (1 - .34 * np.exp(-((k - .90) / .10) ** 2))[:, None] * (1 - .30 * (1 - pu)) * (1 - e) + np.array([.60, .55, .42], np.float32) * (1 - (vein[:, None] * np.array([.35, 1.0, 1.0], np.float32)) * .75) * e; col = col * (1 - dead) + mk * dead
        # the lids' shadow: measured from the lids themselves
        P = c.person.face[faces.L68]; i = [36, 37, 38, 39, 41, 40] if sg < 0 else [45, 44, 43, 42, 46, 47]; Q = (P[i] - C); fl = lambda a: np.stack([a @ e1, a @ e2], 1) * 1000; up, lo = spline(fl(Q[[0, 1, 2, 3]]), 40), spline(fl(Q[[0, 4, 5, 3]]), 40); xy = fl(d * R); du = cKDTree(up).query(xy)[0]; dl = cKDTree(lo).query(xy)[0]
        sh = 1 - .62 * np.exp(-du / 1.7) - .26 * np.exp(-dl / .9); sh = np.clip(sh, .12, 1); o = .35 + .65 * smooth(c.occ, .02, .55); col = col * (sh * o)[:, None] ** np.array([.86, 1.0, 1.04], np.float32); c.rough[:] = .045 + .05 * smooth(r, 7, 10); c.skin[:] = 0; return col
    return f


# --- the infected -----------------------------------------------------------------------------------------------------
def death(p, at=(), blood=1.0, sores=1.0, seed=1):
    """Skin without a pulse: blood sunk to where it settled, veins standing out, eyes and cheeks fallen in, lips dried back from the teeth, sores that do not close; round the mouth and on the
    hands what it has been at: dried brown, only the last of it wet. -> what [skin] calls at the end, for the face and for the rest."""
    from designs import spill
    J = p.J; mouth = p.fcanon[[faces.L68[62], faces.L68[66]]].mean(0); hands = [(J['Wrist.' + s] + (J['Middle2.' + s] - J['Wrist.' + s]) * 1.2, .13, .85) for s in 'LR']
    def ex(c, col):
        face = c.piece.name == 'head'; u, v = c.uv[:, 0], c.uv[:, 1]; x = np.where(u < .5, u, 1 - u); sp = (lambda q, ru, rv: np.exp(-((x - q[0]) / ru) ** 2 - ((v - q[1]) / rv) ** 2)) if face else (lambda q, ru, rv: np.zeros(c.n, np.float32)); G = col.mean(1, keepdims=True); col = col * .55 + G * calm(p.tone_, .0) / rgb(p.tone_).mean() * .45; lp = s = None
        h = np.zeros(c.n, np.float32); n = cloud(c, .16, 91); livor = smooth(n + cloud(c, .05, 92) * .5, .25, 1.15); col = col * np.exp(-livor[:, None] * np.array([.42, .72, .46], np.float32))
        w = c.P + np.stack([cloud(c, .05, 96 + i) for i in range(3)], 1) * .010; w1, w2, w3 = cloud(c, .050, 93, of=w), cloud(c, .032, 94, of=w), cloud(c, .018, 95, of=w); ve = np.maximum(np.maximum(smooth(.050 - np.abs(w1), 0, .045), smooth(.040 - np.abs(w2), 0, .036) * .75), smooth(.032 - np.abs(w3), 0, .03) * .5) * smooth(cloud(c, .11, 98), -.6, .4); k = (.42 + .30 * (face * 1.0)) * sores
        col = col * np.exp(-(ve * k)[:, None] * np.array([.95, .70, .45], np.float32)); h += ve * .00022
        if face:
            eo, ei = L[36], L[39]; ex_, ey = (eo[0] + ei[0]) / 2, (L[37][1] + L[41][1]) / 2; sunk_ = np.clip(1.15 * sp((ex_, ey - .012), .060, .040) + .5 * sp((ex_, ey - .050), .050, .025), 0, 1); col = col * np.exp(-sunk_[:, None] * np.array([.75, 1.15, .95], np.float32)); col = col * np.exp(-.55 * (sp((ex_, ey), .040, .014))[:, None] * np.array([.3, 1.0, 1.0], np.float32)); col = col * np.exp(-(.55 * sp((.27, .47), .055, .075) + .35 * sp((.20, .74), .05, .07))[:, None] * np.array([.55, .60, .50], np.float32))
            sh = c._sheet; lp = sh.list_(lips(sh)); dry = smooth(cloud(c, .0045, 87) + .5 * cloud(c, .0015, 88), .1, .8); col = col * np.exp(-lp[:, None] * np.array([.62, .75, .62], np.float32) * (.7 + .8 * dry)[:, None]); h -= lp * dry * .00018; c.rough = c.rough * (1 - lp) + .62 * lp
            nose = sp((.5, L[33][1]), .035, .018); col = col * np.exp(-nose[:, None] * np.array([.5, .8, .7], np.float32))
        sore = smooth(cloud(c, .020, 96) + .25 * cloud(c, .005, 99), .80, 1.15) * smooth(cloud(c, .20, 97), -.05, .7) * sores; ring = np.clip(smooth(cloud(c, .020, 96) + .25 * cloud(c, .005, 99), .45, .85) * smooth(cloud(c, .20, 97), -.05, .7) - sore, 0, 1) * sores; col = col * np.exp(-ring[:, None] * np.array([.25, .75, .65], np.float32)); wet = smooth(sore, .55, 1.0); a = (sore * .88)[:, None]; col = col * (1 - a) + rgb('#3c1410') * (.75 + .5 * cloud(c, .005, 101) ** 2)[:, None] * a; h -= sore * .0005; h += ring * .00012
        c.rough = np.clip(c.rough + .06, 0, 1) * (1 - .45 * wet); g = np.zeros(c.n, np.float32) if c.height is None else c.height; c.height = blur(c, g + h, .4)
        if blood:
            b = [(mouth + [0, -.010, 0], .026 * blood + .010, .95), (mouth + [.004 * (p.seed % 5 - 2), -.040, -.01], .028 * blood + .008, .80), (mouth + [.006 * (p.seed % 3 - 1), -.085, -.03], .030 * blood, .55)] + hands + list(at); rough0 = c.rough.copy(); before = col; col = spill(c, col, b, '#3d100c', .50, 3); a = np.clip(np.abs(col - before).sum(1) * 2.2, 0, 1); crack = smooth(np.abs(cloud(c, .006, 103)), .10, .02); col = col * (1 - .35 * a * crack)[:, None]; c.height = c.height + blur(c, a * (.00012 - .00016 * crack), .3); fresh = a * smooth(cloud(c, .018, 104), .35, .9) * .8; c.rough = np.where(a > .05, rough0 * (1 - a) + (.66 - .36 * fresh) * a, rough0); col = col * (1 + .25 * fresh)[:, None]
        c.skin[:] = c.skin * .6; return np.clip(col, .004, 1)
    return ex
def tooth(c):
    """Teeth nobody brushes: yellow, brown at the gums and between them, blood in the gaps."""
    y = c.P[:, 1]; n = cloud(c, .006, 111); o = c.occ; col = rgb('#c3ae7c')[None] * (.80 + .16 * n)[:, None]; dirt = np.clip(smooth(.55 - o, 0, .4) + smooth(n, .3, 1.2) * .5, 0, 1)[:, None]; col = col * (1 - dirt * .75) + rgb('#3a2214') * dirt * .75; bl = smooth(cloud(c, .012, 112), .1, .8)[:, None] * .75; col = col * (1 - bl) + rgb('#3f0d0a') * bl; c.rough[:] = 1 - .62 * smooth(o, .10, .5); return col * (.30 + .70 * o)[:, None]
def gum(c): n = cloud(c, .008, 113); c.rough[:] = 1 - .6 * smooth(c.occ, .15, .6); return rgb('#6b2a26')[None] * (.75 + .25 * n)[:, None] * (.25 + .75 * c.occ)[:, None]
def maw(c): n = cloud(c, .010, 114); c.rough[:] = 1 - .5 * smooth(c.occ, .15, .6); return rgb('#471411')[None] * (.7 + .3 * n)[:, None] * (.10 + .90 * c.occ)[:, None]
