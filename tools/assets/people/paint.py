"""WP-221: the painters. Each gets a Ctx (person.py): one line per texel of its piece, and gives the colour; it may set c.rough, c.skin (1: skin), c.height (metres of relief)."""
import functools, glob, math, numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont
import human as H, mhclo
from person import *
import person as X

# --- skin -------------------------------------------------------------------------------------------------------------
SKINS = {'ym': 'skins/young_asian_male/young_lightskinned_male_diffuse3.webp', 'mm': 'skins/middleage_asian_male/middleage_lightskinned_male_diffuse2.webp', 'om': 'skins/old_asian_male/old_lightskinned_male_diffuse2.webp',
         'yf': 'skins/young_asian_female/young_lightskinned_female_diffuse3.webp', 'mf': 'skins/middleage_asian_female/middleage_lightskinned_female_diffuse2.webp', 'of': 'skins/old_asian_female/old_lightskinned_female_diffuse2.webp'}


@functools.lru_cache(None)
def cheek(path): im = image(path); a = im[int(.40 * 2048):int(.44 * 2048), int(.86 * 2048):int(.89 * 2048)]; return a.reshape(-1, 3).mean(0) / 255


@functools.lru_cache(None)
def on_skin(path, size=2048):
    """A thing lying on the face (brows) as a picture in the skin's own layout: colour and cover."""
    f = glob.glob('%s/%s/*.mhclo.gz' % (SYS, path))[0]; c = mhclo.load(os.path.relpath(f, SYS)); _, vt, q, uq, g = H.base(); m = g == 'body'; uvv = np.zeros((19158, 2)); uvv[q[m].ravel()] = vt[uq[m].ravel()]
    p = (uvv[c['i']] * c['w'][:, :, None]).sum(1); t, ut = tris(c['q'], c['uq']); T = np.stack([p[:, 0], 1 - p[:, 1]], 1)[t] * size; tri = np.zeros((size, size), np.int32); b = np.zeros((size, size, 2), np.float32); F.raster(len(T), T.astype(np.float32).reshape(-1).copy(), size, size, tri, b, 0)
    im = image(os.path.relpath(glob.glob('%s/%s/*.webp' % (SYS, path))[0], SYS), size=1024); o = np.zeros((size, size, 4), np.float32); y, x = np.nonzero(tri >= 0); bb = b[y, x]; w = np.stack([1 - bb.sum(1), bb[:, 0], bb[:, 1]], 1); uv = np.einsum('ij,ijk->ik', w, c['vt'][ut][tri[y, x]]); o[y, x] = sample(im, uv); return o


def marks():   # places of the face in the skin's layout (u, v): mouth, eyes, nose, cheeks
    return dict(mouth=(.9105, .4845), nose=(.877, .4845), eye_l=(.8375, .5185), eye_r=(.8375, .4505), cheek_l=(.880, .552), cheek_r=(.880, .417), brow=(.815, .4845), chin=(.944, .4845))


def skin(tone='#d9a57f', age=(('ym', 1.0),), brow='eyebrow001', brow_col='#231b17', brow_a=1.0, lip=None, lip_a=.5, blush=0.0, stubble=0.0, stub_col='#3a3431', scalp=None, scalp_top=None, oily=.0, extra=None, freckle=0.0, contrast=1.0, tone_k=.85, shadow=None, relief=.0011):
    """[age]: which skins, mixed; [tone]: the colour of the cheeks; [scalp]: the colour of the hair's roots (None: left); [scalp_top](P): 0..1 where the head is bald."""
    def f(c):
        base = sum(sample(image(SKINS[a]), c.uv)[:, :3] * k for a, k in age); mean = sum(cheek(SKINS[a]) * k for a, k in age); L = base.mean(1, keepdims=True)
        t = rgb(tone); r = (t / mean) ** tone_k; col = base * r
        if contrast != 1: m = t[None]; col = m + (col - m) * contrast
        u, v = c.uv[:, 0], c.uv[:, 1]; head = (u > .63) & (v > .14) & (v < .83)
        def spot(p, ru, rv): return np.exp(-((u - p[0]) / ru) ** 2 - ((v - p[1]) / rv) ** 2) * head
        M = marks()
        if lip: # the lips by their redness in the skin's picture, near the mouth
            red = smooth((base[:, 0] - base[:, 1]) - (mean[0] - mean[1]), .015, .075) * smooth(spot(M['mouth'], .022, .040), .30, .55); l = rgb(lip); k = (red * lip_a)[:, None]; col = col * (1 - k) + (l * (.55 + .45 * L / mean.mean())) * k; c.rough -= red * .16
        if blush: k = ((spot(M['cheek_l'], .020, .030) + spot(M['cheek_r'], .020, .030)) * blush + spot(M['nose'], .008, .016) * blush * .5)[:, None]; col = col * (1 - k * .30) + rgb('#c4574b') * k * .30
        if stubble:
            z = np.clip(smooth(spot((.930, .4845), .045, .125), .18, .60) + smooth(spot((.899, .4845), .008, .036), .25, .6), 0, 1) * (1 - smooth(spot(M['mouth'], .011, .036), .45, .7)); g = grain(c, 3); k = (z * stubble * (.45 + .55 * smooth(g, .2, 1.6)))[:, None]; col = col * (1 - k) + rgb(stub_col) * k
        if freckle: n = cloud(c, .012, 5); col *= 1 - (smooth(n, .55, .95) * freckle * .22 * smooth(spot((.875, .4845), .035, .10), .1, .6))[:, None]
        # the hair's roots: darker skin under the hair, its edge broken up
        if scalp is not None:
            s = scalp_mask(c) * (1 - scalp_top(c.P) if scalp_top else 1); k = s[:, None] * .93; sk = np.clip(col.mean(1), .02, 1)[:, None]; col = col * (1 - k) + rgb(scalp) * (.80 + .25 * grain(c, 7)[:, None] * .4) * k; c.rough -= .1 * s
        else: s = None
        if brow:
            o = sample((on_skin('eyebrows/' + brow) * 255).astype(np.uint8), c.uv); a = np.clip(o[:, 3:4] * brow_a * 1.15, 0, 1); col = col * (1 - a) + rgb(brow_col) * (.75 + .6 * o[:, :3].mean(1, keepdims=True)) * a
        c.skin[:] = 1; face = spot((.875, .4845), .06, .10); c.rough[:] = .60 - .10 * spot(M['nose'], .02, .03) - .07 * spot((.80, .4845), .03, .06) - oily * face * .22 + .04 * cloud(c, .02, 9)
        g = L[:, 0]; hi = g - blur(c, g, 2.2); c.height = blur(c, np.clip(hi, -.08, .08), .9) * relief   # wrinkles and pores: little, for on a cheek the sun grazes every step shows
        o = c.occ[:, None]; col = col * (1 - (1 - o) * np.array([.50, .66, .72], np.float32))   # what is hidden from the sky: darker and redder, as skin is
        if extra: col = extra(c, col)
        return col
    return f


def skull_map(p, W=720, H=360):
    """How far the skin is from the middle of the head, by direction."""
    if not hasattr(p, '_skull'):
        ctr = p.J['Head'] + [0, .07, 0]; R = np.zeros((H, W), np.float32); t = p.bt[p.vt[p.buv].mean(1)[:, 0] > .63]; q = p.v - ctr; r = np.linalg.norm(q, axis=1); lon, lat = np.arctan2(q[:, 0], q[:, 2]), np.arcsin(np.clip(q[:, 1] / r, -1, 1)); L = lon[t]; ok = np.ptp(L, axis=1) < 3; T = np.stack([(L + np.pi) / (2 * np.pi) * W, (np.pi / 2 - lat[t]) / np.pi * H], 2)[ok]; tri = np.zeros((H, W), np.int32); b = np.zeros((H, W, 2), np.float32); F.raster(len(T), T.astype(np.float32).reshape(-1).copy(), W, H, tri, b, 3); y, x = np.nonzero(tri >= 0); bb = b[y, x]; w = np.stack([1 - bb.sum(1), bb[:, 0], bb[:, 1]], 1); R[y, x] = (r[t][ok][tri[y, x]] * w).sum(1); p._skull = R
    return p._skull
def cover_map(p):
    """Where the hair lies, seen from the middle of the head: a map of directions (longitude, latitude), 0..1."""
    if not hasattr(p, '_cover'):
        W, H = 720, 360; m = np.zeros((H, W), np.float32); ctr = p.J['Head'] + [0, .07, 0]; skin_r = skull_map(p)
        for h in p.hair:
            if h.style_cover is None: continue
            im = h.style_cover; q = h.v - ctr; r = np.linalg.norm(q, axis=1); lon, lat = np.arctan2(q[:, 0], q[:, 2]), np.arcsin(np.clip(q[:, 1] / r, -1, 1)); t = h.tri; L = lon[t]; ok = np.ptp(L, axis=1) < 3; T = np.stack([(L + np.pi) / (2 * np.pi) * W, (np.pi / 2 - lat[t]) / np.pi * H], 2)[ok]
            tri = np.zeros((H, W), np.int32); b = np.zeros((H, W, 2), np.float32); F.raster(len(T), T.astype(np.float32).reshape(-1).copy(), W, H, tri, b, 0); y, x = np.nonzero(tri >= 0); bb = b[y, x]; w = np.stack([1 - bb.sum(1), bb[:, 0], bb[:, 1]], 1); uv = np.einsum('ij,ijk->ik', w, h.uv[ok][tri[y, x]]); rr = (r[t][ok][tri[y, x]] * w).sum(1); m[y, x] = np.maximum(m[y, x], ((sample(im, uv)[:, 3] > .4) & (rr > skin_r[y, x] + .0005)) * 1.0)   # not where it runs under the skin
            if (~ok).any(): m[:, [0, 1, -1, -2]] = np.maximum(m[:, [0, 1, -1, -2]], m[:, [2, 3, -3, -4]])
        m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8)); n, l, st, _ = cv2.connectedComponentsWithStats((m > .5).astype(np.uint8)); p._cover = np.where(np.isin(l, [i for i in range(1, n) if st[i, 4] > 900]), m, 0).astype(np.float32)
    return p._cover


def scalp_mask(c, spread=.007):
    """1 where hair grows: under the hair that is there, and a soft broken edge [spread] metres past it."""
    m = cover_map(c.person); H, W = m.shape; q = c.V - (c.person.J['Head'] + [0, .07, 0]); r = np.linalg.norm(q, axis=1); k = r * np.pi / H   # metres a cell
    d = cv2.distanceTransform((m < .5).astype(np.uint8), cv2.DIST_L2, 5); lon, lat = np.arctan2(q[:, 0], q[:, 2]), np.arcsin(np.clip(q[:, 1] / r, -1, 1)); dd = _look(d, (lon + np.pi) / (2 * np.pi) * W, (np.pi / 2 - lat) / np.pi * H) * k
    n = cloud(c, .010, 21) * .004 + grain(c, 23) * .0011; J = c.person.J['Head']; h = (c.P[:, 1] - J[1]) / (c.person.canon_top - J[1]); a = np.arctan2(np.abs(c.P[:, 0]), c.P[:, 2] - J[2] + .02)   # 0 in front, pi behind
    line = np.interp(a, [0, .35, .62, .85, 1.15, 1.45, 1.75, 2.1, 2.6, 3.2], [.60, .60, .58, .47, .33, .12, .0, -.2, -.35, -.4]); return smooth(spread - dd - n, -.002, .006) * smooth(h - line + n * 6, -.04, .03) * smooth(np.minimum(np.hypot(c.uv[:, 0] - .845, (c.uv[:, 1] - .625) * .8), np.hypot(c.uv[:, 0] - .845, (c.uv[:, 1] - .343) * .8)), .020, .028)   # a fringe hanging on the brow is not rooted there
def _look(g, x, y): return cv2.remap(g.astype(np.float32), *[np.pad(a.astype(np.float32), (0, -len(a) % 4096)).reshape(-1, 4096) for a in (x, y)], cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE).reshape(-1)[:len(x)]


# --- eyes, mouth ------------------------------------------------------------------------------------------------------
def eyes(iris='#4a2c18', dead=0.0, red=0.0, size=1.0):
    """Brown eyes: the picture's middle is the pupil. Drawn here: the white with its veins, the ring, the fibres of the iris."""
    def f(c):
        p = c.piece; col = np.zeros((c.n, 3), np.float32); J = c.person.J['Head']
        for sg in (1, -1):   # round the axis of each ball
            m = c.V[:, 0] * sg > 0; q = c.V[m]; vv = p.v[p.v[:, 0] * sg > 0]; ctr = (vv.min(0) + vv.max(0)) / 2; R = (np.ptp(vv[:, 0]) + np.ptp(vv[:, 1])) / 4; ax = np.array([0.03 * sg, -.02, 1.0]); d = norm(q - ctr); ax = ax / np.linalg.norm(ax); cs = d @ ax; r = np.arccos(np.clip(cs, -1, 1)) * R * 1000; e1 = np.cross([0, 1, 0], ax); an = np.arctan2(d[:, 1], d @ e1)   # mm from the pupil's middle; the angle
            ri = 6.1 * size * R / .0125; n = np.sin(an * 23 + 2 * np.sin(an * 7)) * .5 + np.sin(an * 61 + 1.7) * .3; w = np.array([.66, .635, .60], np.float32) * (1 - .10 * smooth(r, 7, 13))[:, None]; vein = smooth(np.sin(an * 9 + 1.5 * np.sin(r * .9)) , .93, 1.0) * smooth(r, 7.5, 12); w = w - (vein * (.10 + .5 * red))[:, None] * np.array([.1, .7, .7]); w = w * (1 - np.array([.02, .22, .25]) * red)
            i = rgb(iris) * (.85 + .28 * n * smooth(r, 1.8, 4) + .75 * smooth(r, ri * .30, ri * .62) * (1 - smooth(r, ri * .62, ri * .98)))[:, None]; i = i * (1 - .72 * smooth(r, ri * .80, ri * .99))[:, None]; k = smooth(r, ri * .96, ri * 1.05)[:, None]; o = i * (1 - k) + w * k; o = o * smooth(r, ri * .30, ri * .37)[:, None] + .012
            if dead: milk = np.array([.62, .64, .58], np.float32) * (1 - .22 * (1 - k)) * (1 - .35 * vein[:, None]); o = o * (1 - dead) + milk * dead
            col[m] = o
        c.rough[:] = .12; return col * (.50 + .50 * smooth(c.occ, .02, .50))[:, None]
    return f
def flat(h, rough=.6, k=.6): 
    def f(c): c.rough[:] = rough; return np.tile(rgb(h), (c.n, 1)) * (1 - (1 - c.occ[:, None]) * k)
    return f

# --- cloth ------------------------------------------------------------------------------------------------------------
def shade(c, col, k=.62, ao=.55): return col * ((1 - (1 - c.occ) * k) * (1 - (1 - np.clip(c.ao * 1.08, .52, 1)) * ao))[:, None]
def weave(c, col, kind='cotton', worn=.35, seed=0):
    """The cloth itself: threads, a little unevenness, lighter where it rubs."""
    u, v = c.um[:, 0] * 1000, c.um[:, 1] * 1000; n = cloud(c, .16, 31 + seed) * .5 + cloud(c, .03, 32 + seed) * .35; g = grain(c, 5 + seed)
    if kind == 'cotton': col = col * (1 + .030 * n + .022 * g)[:, None]; c.rough[:] = .88 + .02 * g
    elif kind == 'knit': s = np.sin(u * 2.2) * np.sin(v * 2.6 + np.sin(u * 2.2)); col = col * (1 + .07 * s + .035 * n + .02 * g)[:, None]; c.height = (c.height if c.height is not None else 0) + s * .00018; c.rough[:] = .95
    elif kind == 'denim': s = np.sin((u + v) * 2.4); col = col * (1 + .05 * s + .06 * n + .05 * g)[:, None]; c.rough[:] = .90
    elif kind == 'twill': s = np.sin((u + v) * 3.4); col = col * (1 + .025 * s + .03 * n + .022 * g)[:, None]; c.rough[:] = .84
    elif kind == 'wool': col = col * (1 + .04 * n + .06 * g)[:, None]; c.rough[:] = .96
    elif kind == 'silk': col = col * (1 + .035 * n + .008 * g)[:, None]; c.rough[:] = .56 + .06 * n
    elif kind == 'rayon': s = np.sin((u - v) * 3.6); col = col * (1 + .015 * s + .03 * n + .015 * g)[:, None]; c.rough[:] = .74 + .04 * n
    elif kind == 'tricot': s = np.cos(u * 2.6) * (.7 + .3 * np.sin(v * 5.2)); col = col * (1 + .035 * s + .03 * n + .015 * g)[:, None]; c.height = (c.height if c.height is not None else 0) + s * .00009; c.rough[:] = .80 + .03 * n
    elif kind == 'nylon': col = col * (1 + .03 * n + .01 * g)[:, None]; s = np.maximum(np.cos(u * 1.05), np.cos(v * 1.05)) > .97; col = col * (1 - .018 * s)[:, None]; c.rough[:] = .72 + .05 * n
    elif kind == 'leather': col = col * (1 + .08 * n + .03 * g)[:, None]; c.rough[:] = .48 + .10 * n
    return col
def soil(c, col, k=.3, h='#6b5c48', feet=True):
    """Two weeks of the street: dust low down, stains where they fall."""
    y = c.P[:, 1]; n = cloud(c, .25, 41); m = cloud(c, .05, 42); a = np.clip(smooth(.55 - y + n * .18, .05, .55) * (.6 if feet else 0) + smooth(n + m * .6, .7, 1.5) * .55, 0, 1) * k; return col * (1 - a[:, None]) + rgb(h) * (.7 + .3 * col.mean(1, keepdims=True)) * a[:, None]
def stitch(c, d, at, col, dark=.10, width=.8, dash=3.2):
    """A row of stitches [at] mm from what [d] measures from, on a slight groove."""
    k = np.exp(-((d - at) / max(width, c.mm * .8)) ** 2); return col * (1 - dark * k)[:, None]
def hems(c, col, w=18, dark=.16, second=True):
    d, q = hemline(c); col = stitch(c, d, w, col, dark, 1.0); col = col * (1 - .10 * np.exp(-(d / 3.0) ** 2))[:, None]
    if second: col = stitch(c, d, w + 4.5, col, dark * .8, .9)
    h = np.where(d < w, .0006 * smooth(d, 0, 2), 0) - .0006 * np.exp(-((d - w) / 1.6) ** 2); c.height = (c.height if c.height is not None else 0) + h; return col
def seams(c, col, k=.14):
    d = edge(c); col = col * (1 - k * np.exp(-(d / 1.6) ** 2))[:, None]; c.height = (c.height if c.height is not None else 0) - .0007 * np.exp(-(d / 1.8) ** 2); return stitch(c, d, 5.0, col, k * .5, .8)
def put(c, col, hexc, a): a = np.clip(a, 0, 1)[:, None]; return col * (1 - a) + (rgb(hexc) if isinstance(hexc, str) else hexc) * a


@functools.lru_cache(64)
def words(text, font, px=160, pad=.12):
    f = ImageFont.truetype(font, px); b = f.getbbox(text); w, h = b[2] - b[0], b[3] - b[1]; p = int(px * pad); im = Image.new('L', (w + 2 * p, h + 2 * p), 0); ImageDraw.Draw(im).text((p - b[0], p - b[1]), text, font=f, fill=255); return np.asarray(im)
def picture(c, im, x0, x1, y0, y1, front=True, flipx=False):
    """[im] (cover, or colour with cover) laid on the front or the back."""
    x, y = c.P[:, 0], c.P[:, 1]; u = (x - x0) / (x1 - x0); u = u if front else 1 - u; v = (y - y0) / (y1 - y0); ok = (u > 0) & (u < 1) & (v > 0) & (v < 1) & ((c.N[:, 2] > 0) if front else (c.N[:, 2] < 0)); o = np.zeros((c.n, 1 if im.ndim == 2 else im.shape[2]), np.float32)
    if ok.any():
        s = max(1.0, im.shape[1] / ((x1 - x0) * 1000 / c.mm)); im2 = cv2.resize(im, (max(2, int(im.shape[1] / s)), max(2, int(im.shape[0] / s))), interpolation=cv2.INTER_AREA) if s > 1.3 else im; o[ok] = sample(im2, np.stack([u[ok], v[ok]], 1)).reshape(ok.sum(), -1)
    return o
