"""WP-221: what is printed, sewn and pinned on clothes. Places are metres on the standard body: x to their left, y up."""
import math, numpy as np
from paint import *
SANS = '/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc'
if not __import__('os').path.exists(SANS): SANS = __import__('os').path.abspath(__file__ + '/../../../../assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf')      # the same face, from the project (a Mac has no /usr/share/fonts)


def flowers(hexes, size=.018, gap=.032, leaf=None, seed=1, petals=5):
    """Printed blossoms, laid along the cloth."""
    def f(c, col):
        u, v = c.um[:, 0] / gap, c.um[:, 1] / gap; iu, iv = np.floor(u).astype(int), np.floor(v).astype(int); hx = np.array([rgb(h) for h in hexes])
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                a, b = iu + dx, iv + dy; h = (a * 73856093 ^ b * 19349663 ^ seed * 83492791) & 0x7fffffff; r1, r2, r3, r4 = (h % 997) / 997, (h // 997 % 991) / 991, (h // 7919 % 983) / 983, (h // 104729 % 977) / 977; x, y = (u - a - .2 - .6 * r1) * gap, (v - b - .2 - .6 * r2) * gap; s = size * (.55 + .6 * r3) / 2; d = np.hypot(x, y); t = np.arctan2(y, x) + r4 * 6; e = c.mm * .0008
                if leaf: k = 1 - smooth(np.abs(np.hypot(x - s * 1.1 * np.cos(r4 * 6), y - s * 1.1 * np.sin(r4 * 6))), s * .55 - e, s * .55 + e); col = put(c, col, leaf, k * .9)
                R = s * (.72 + .28 * np.cos(petals * t)); k = 1 - smooth(d, R - e, R + e); w = hx[(h // 13 % len(hexes)).astype(int)]; col = col * (1 - k[:, None]) + w * (.88 + .2 * (d / s))[:, None] * k[:, None]; k = 1 - smooth(d, s * .22 - e, s * .22 + e); col = put(c, col, '#e8c65a', k)
        return col
    return f
def checks(a, b, w=.022, k=.55):
    """Woven checks: [a] and [b] over the cloth's own colour."""
    def f(c, col):
        u, v = c.um[:, 0], c.um[:, 1]; e = c.mm * .0006; s = lambda x, p, d: smooth(d / 2 - np.abs((x / p) % 1 - .5) * p, -e, e); col = put(c, col, a, s(u, w * 2, w) * k); col = put(c, col, a, s(v, w * 2, w) * k); col = put(c, col, b, s(u + w, w * 2, w * .16) * .7); return put(c, col, b, s(v + w, w * 2, w * .16) * .7)
    return f
def stripes(h, w=.010, gap=.030, k=.8, across=False):
    def f(c, col): x = c.um[:, 1 if across else 0]; e = c.mm * .0006; return put(c, col, h, smooth(w / 2 - np.abs((x / gap) % 1 - .5) * gap, -e, e) * k)
    return f
def bands(*rows, body=True):
    """Coloured bands round the chest: (y0, y1, colour)."""
    def f(c, col):
        import wardrobe; y = c.P[:, 1]; b = (wardrobe.arm_at(c.person)(c.P) < .05) if body else 1; e = c.mm * .0006
        for a, z, h in rows: col = put(c, col, h, smooth(np.minimum(y - a, z - y), -e, e) * b)
        return col
    return f
def sleeve_bands(*rows):
    """Bands round the arm: (from, to along the arm as arm_at says, colour)."""
    def f(c, col):
        import wardrobe; t = wardrobe.arm_at(c.person)(c.P)
        for a, z, h in rows: col = put(c, col, h, smooth(np.minimum(t - a, z - t), -.003, .003))
        return col
    return f
def buttons(ys, h='#8d938e', x=.004, r=.0056, line=None):
    def f(c, col):
        X, Y = c.P[:, 0] - x, c.P[:, 1]; fr = c.N[:, 2] > 0; e = c.mm * .0006
        if line: col = put(c, col, line, smooth(np.minimum(.0165 - np.abs(X), .0025) , 0, .001) * smooth(np.abs(X), .0150, .0158) * fr * .5)
        for y in ys:
            d = np.hypot(X, Y - y); k = (1 - smooth(d, r - e, r + e)) * fr; col = col * (1 - .35 * (smooth(d, r + .0025, r) * (1 - k) * fr))[:, None]; q = rgb(h) * (.92 + .25 * smooth(d, r * .5, r * .85) - .45 * (np.hypot(np.abs(X) - .0013, Y - y) < .0008))[:, None]; col = col * (1 - k[:, None]) + q * k[:, None]; c.rough = np.where(k > .5, .35, c.rough)
        return col
    return f
def pocket(x, y, w, d, h=None, flap=None, pen=None):
    """A patch pocket, its top at [y]: a line of stitches round it, a shadow under its edge; [flap]: how deep."""
    def f(c, col):
        X, Y = c.P[:, 0] - x, c.P[:, 1]; fr = c.N[:, 2] > 0; k = np.minimum(w / 2 - np.abs(X), np.minimum(y - Y, Y - (y - d) - .10 * w * (1 - 2 * np.abs(X) / w) * 0)); e = c.mm * .0006; ins = smooth(k, -e, e) * fr
        if h: col = put(c, col, h, ins)
        col = col * (1 - .30 * np.exp(-(np.minimum(np.abs(k), .05) / .0011) ** 2) * fr)[:, None]; col = col * (1 - .13 * np.exp(-((k - .004) / .0009) ** 2) * fr)[:, None]; c.height = (c.height if c.height is not None else 0) + ins * .0012
        if flap: q = np.minimum(w / 2 + .002 - np.abs(X), np.minimum(y + .003 - Y, Y - (y - flap) + .25 * np.abs(X) - .06 * w)); col = col * (1 - .30 * np.exp(-(np.minimum(np.abs(q), .05) / .0011) ** 2) * fr)[:, None]; c.height = c.height + smooth(q, -e, e) * fr * .0010
        if pen: p_ = smooth(np.minimum(.0028 - np.abs(X - w * .25), np.minimum(y + .016 - Y, Y - y + .002)), -e, e) * fr; col = put(c, col, pen, p_)
        return col
    return f
def badge(im, x, y, w, h, rough=.35, lift=.001, a=1.0):
    """A picture (RGBA) pinned on: a card, a patch, a print (lift 0)."""
    def f(c, col):
        o = picture(c, im, x - w / 2, x + w / 2, y - h / 2, y + h / 2); k = o[:, 3:4] * a; col = col * (1 - k) + o[:, :3] * k
        if lift: c.height = (c.height if c.height is not None else 0) + k[:, 0] * lift; c.rough = np.where(k[:, 0] > .5, rough, c.rough)
        return col
    return f
def poly(pts, h, front=True, rough=None, k=1.0, soft=0):
    """A flat shape on the chest or the back."""
    from PIL import Image, ImageDraw
    P = np.array(pts, float); lo, hi = P.min(0) - .004, P.max(0) + .004; s = 3000; W, H_ = (np.ceil((hi - lo) * s)).astype(int); im = Image.new('L', (int(W), int(H_)), 0); ImageDraw.Draw(im).polygon([((a - lo[0]) * s, H_ - (b - lo[1]) * s) for a, b in P], fill=255); im = np.asarray(im)
    def f(c, col): o = picture(c, im, lo[0], hi[0], lo[1], hi[1], front)[:, 0] * k; c.rough = np.where(o > .5, rough, c.rough) if rough else c.rough; return put(c, col, h, o)
    return f
def disc(x, y, r, h, front=True): return poly([(x + r * math.sin(a), y + r * math.cos(a)) for a in np.linspace(0, 2 * math.pi, 40, endpoint=False)], h, front)
def text(t, x, y, h, size=.03, font=SANS, front=True, width=None, rough=None):
    im = words(t, font); w = width or size * im.shape[1] / im.shape[0]; hh = w * im.shape[0] / im.shape[1]
    def f(c, col): o = picture(c, im, x - w / 2, x + w / 2, y - hh / 2, y + hh / 2, front)[:, 0]; return put(c, col, h, o)
    return f
def many(*fs):
    def f(c, col):
        for g in fs:
            if g: col = g(c, col)
        return col
    return f


def card(top='#1b62a8', w=300, h=190, name='', photo='#d9a57f', hair='#241d19', base='#f5f5f0', seed=0):
    """A pass: a coloured head, a face, lines of print."""
    from PIL import Image, ImageDraw, ImageFont
    im = Image.new('RGBA', (w, h), base); d = ImageDraw.Draw(im); d.rectangle((0, 0, w, h * .24), fill=top); up = h > w; bx = (w * .08, h * .34, w * .40, h * .88) if not up else (w * .22, h * .30, w * .78, h * .68); d.rectangle(bx, fill='#b9c6d0'); cx, cy, r = (bx[0] + bx[2]) / 2, bx[1] + (bx[3] - bx[1]) * .45, (bx[2] - bx[0]) * .27; d.ellipse((cx - r * 1.1, cy - r * 1.35, cx + r * 1.1, cy + r * .9), fill=hair); d.ellipse((cx - r * .85, cy - r * .85, cx + r * .85, cy + r * 1.1), fill=photo); d.rectangle((cx - r * 1.5, cy + r * 1.3, cx + r * 1.5, bx[3]), fill='#5a6a7a')
    rs = np.random.RandomState(seed); y = h * .36 if not up else h * .73
    if name: f = ImageFont.truetype(SANS, int(h * (.19 if not up else .11))); d.text((w * .46, h * .31) if not up else (w * .5, h * .70), name, font=f, fill='#20242a', anchor=None if not up else 'mt'); y = h * .58 if not up else h * .85
    while y < h * .9: x0 = w * .46 if not up else w * .2; d.rectangle((x0, y, x0 + (w * .46) * rs.uniform(.5, 1), y + h * .035), fill='#6b7078'); y += h * .11
    d.rectangle((0, 0, w - 1, h - 1), outline='#8f949a'); return np.asarray(im)


def spill(c, col, at, h='#4a0f0c', wet=.32, seed=0, strength=1.0):
    """Blood: [(place, radius, how much)] on the standard body; dries dark at the edges, runs down."""
    a = np.zeros(c.n, np.float32); n1, n2 = cloud(c, .05, 60 + seed), cloud(c, .014, 61 + seed); run = cloud(c, .02, 62 + seed, of=c.P * np.array([1, .12, 1], np.float32))
    for (q, r, k) in at: d = c.P - np.array(q, np.float32); d[:, 1] = np.where(d[:, 1] < 0, d[:, 1] * .55, d[:, 1]); a = np.maximum(a, k * smooth(1.05 - np.linalg.norm(d, axis=1) / r + n1 * .50 + n2 * .24 + run * .34, 0, .30))
    a = np.clip(a * strength, 0, 1); deep = smooth(a, .35, 1.0); hh = rgb(h) * (1.25 - .55 * deep[:, None]); c.rough = c.rough * (1 - a) + (wet + .35 * (1 - deep)) * a; k = (a * .93)[:, None]; return col * (1 - k) + (hh * (.80 + .3 * col.mean(1, keepdims=True))) * k
