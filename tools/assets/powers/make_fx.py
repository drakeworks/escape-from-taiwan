#!/usr/bin/env python3
"""WP-218 (D-291), WP-223 (D-296): the pictures of the powers' effects, in assets/powers/fx: two sheets of 4 x 4, so that a whole fireworks storm is two
draw calls (game/systems/powers/fx/power_particles.gd has the numbers of the cells). Kenney's particle pack (assets/open/effects, CC0) gives the sparks:
  sheet_glow.png  light: what adds itself to the picture (fire, sparks, flashes)
  sheet_puff.png  matter: smoke, drops, froth, scraps of paper, grit: r, g which way it looks, b how much light gets in, alpha (clouds.py)
  words.png       what a slap and a stool say when they land (啪 碰), brushed
  sole.png        the print of Grandpa's slipper: the mark on whom it goes for
  tea.png         milk tea with brown sugar run through it, seen from above, for the vortex (r: sugar, g: froth, b: grain); tiles round and inwards
  python3 tools/assets/powers/make_fx.py [glow puff words sole tea]"""
import math, os, sys
import numpy as np, cv2
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import clouds
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
KIT = os.path.join(ROOT, "assets/open/effects/"); OUT = os.environ.get("FX_OUT", os.path.join(ROOT, "assets/powers/fx")); C = 512
yy, xx = np.mgrid[0:C, 0:C]; X, Y = (xx + .5) / C * 2 - 1, (yy + .5) / C * 2 - 1; R, TH = np.hypot(X, Y), np.arctan2(Y, X); rng = np.random.default_rng(3)


def kit(n, turn=0):
    """A picture of the pack as one channel, 0..1, kept clear of the cell's edge."""
    im = cv2.imread(KIT + n + ".png", cv2.IMREAD_UNCHANGED).astype(np.float32) / 255; a = im[..., :3].mean(-1) * im[..., 3] if im.ndim == 3 and im.shape[2] == 4 else (im.mean(-1) if im.ndim == 3 else im); a = cv2.resize(a, (C - 16, C - 16), interpolation=cv2.INTER_AREA)
    if turn: a = np.rot90(a, turn)
    o = np.zeros((C, C), np.float32); o[8:-8, 8:-8] = a; return o / max(o.max(), 1e-6)
def blur(a, s): return cv2.GaussianBlur(a.astype(np.float32), (0, 0), s)
def noise(cells, seed, wrap=True):
    g = np.random.default_rng(seed).normal(0, 1, (cells, cells)).astype(np.float32); t = np.tile(g, (3, 3)); b = cv2.resize(t, (C * 3, C * 3), interpolation=cv2.INTER_CUBIC); return b[C:2 * C, C:2 * C]
def sheet(cells): return np.vstack([np.hstack([cells[r * 4 + c] for c in range(4)]) for r in range(4)])
def edges(o):      # nothing of one cell in the next, however small it is drawn
    n = o.shape[0]; t = np.abs((np.arange(n) + .5) / n * 2 - 1); m = np.clip((1 - np.maximum(t[None], t[:, None])) / .05, 0, 1); o = o.copy(); o[..., 3] *= m; return o
def matter():
    """The sixteen cells of sheet_puff.png."""
    return [clouds.smoke(k, balls=b, spread=q) for k, b, q in ((1, 13, .52), (2, 11, .50), (3, 16, .56), (4, 9, .44), (5, 18, .58), (6, 12, .48), (7, 15, .60), (8, 10, .54))] + [
        clouds.drop(), clouds.splash(1), clouds.froth(1), clouds.grit(1), clouds.paper(1), clouds.paper(2, burnt=True), clouds.wisp(1), clouds.wisp(4)]
def edge(a): m = np.clip((1 - np.maximum(np.abs(X), np.abs(Y))) / .06, 0, 1); return np.clip(a, 0, 1) * m


def streaks(n, seed, near, far, wide, power=1.0, gap=0.0):
    """[n] needles of light outwards, none like another: from [near] to about [far], [wide] (radians) at the root."""
    g = np.random.default_rng(seed); o = np.zeros((C, C), np.float32)
    for k in range(n):
        a = 2 * math.pi * (k + g.uniform(-.42, .42)) / n
        if g.uniform() < gap: continue
        l = near + (far - near) * g.uniform(.25, 1) ** 1.5; w = wide * g.uniform(.4, 1.3); d = (TH - a + math.pi) % (2 * math.pi) - math.pi; t = np.clip((R - near) / (l - near + 1e-6), 0, 1); o = np.maximum(o, np.exp(-(d * np.maximum(R, .10) / (w * (1 - t) ** .8 * .5 + .004)) ** 2) * np.clip((R - near) / .05, 0, 1) * (1 - t) ** .7 * (R < l) * g.uniform(.5, 1) ** power)
    return o
def shock():
    """The front of a blow in the air: a thin edge, torn open in places, light drawn out behind it towards the middle."""
    wob = np.zeros_like(R); g = np.random.default_rng(31)
    for k in (2, 3, 5, 9, 14, 23): wob += np.sin(TH * k + g.uniform(0, 6.3)) * .050 / k ** .8
    open_ = np.clip(.5 + sum(np.sin(TH * k + g.uniform(0, 6.3)) / k ** .35 for k in (2, 3, 5, 8, 13)) * .42, 0, 1) ** 2.2; hair = np.clip(.45 + .55 * sum(np.sin(TH * k + g.uniform(0, 6.3)) for k in (31, 47, 71, 113)) * .45, 0, 1); r = R + wob; back = .84 - r
    return (np.exp(-(back / .014) ** 2) * (.04 + .96 * open_) + np.exp(-np.clip(back, 0, 9) / .10) * (back > 0) * hair * open_ * .80) * (R < .95)
def blow():
    """What flies off a blow that goes to the right: a fan of light from where it landed."""
    x = X + .62; a = np.arctan2(Y, x); r = np.hypot(x, Y); g = np.random.default_rng(17); o = np.exp(-(r / .15) ** 2) + np.exp(-(r / .34) ** 2) * .35
    for k in range(26):
        t = float(g.normal(0, .42)); l = 1.45 * g.uniform(.35, 1) * math.cos(min(abs(t) * 1.1, 1.4)); q = np.clip(r / l, 0, 1); o = np.maximum(o, np.exp(-((a - t) * np.maximum(r, .08) / (.020 * (1 - q) + .004)) ** 2) * (1 - q) ** .8 * (r < l) * (np.abs(a) < 1.6) * g.uniform(.4, 1))
    return o
def specks():
    g = np.random.default_rng(23); o = np.zeros((C, C), np.float32)
    for _ in range(46): a, q = g.uniform(0, 6.283), abs(g.normal(0, .38)); s = .007 + .024 * g.uniform() ** 3; o = np.maximum(o, np.exp(-((X - math.cos(a) * q) ** 2 + (Y - math.sin(a) * q) ** 2) / s ** 2) * g.uniform(.4, 1))
    return o


glow = [
    np.exp(-(R / .33) ** 2) * .75 + np.exp(-(R / .10) ** 2) * .6,                                           # 0 soft light
    np.exp(-(Y / (.035 + .15 * np.clip((X + 1) / 2, 0, 1) ** 2)) ** 2) * np.clip((X + .95) / 1.6, 0, 1) ** 1.6 * np.clip(1 - np.clip((X - .62) / .30, 0, 1) ** 2, 0, 1),        # 1 a streak, its round head on the right
    np.maximum(streaks(15, 7, .0, .95, .085, .8), streaks(26, 8, .0, .55, .06)) + np.exp(-(R / .13) ** 2) + np.exp(-(R / .34) ** 2) * .22,      # 2 a burst's star
    np.exp(-(R / .42) ** 3.2) + np.exp(-(R / .55) ** 2) * .20 * np.clip(1 - R, 0, 1),                                                # 3 its heart
    shock(),                                                                                                 # 4 the front of a blow
    clouds.fire(1, c=C), clouds.fire(2, c=C), clouds.fire(5, c=C),                                                           # 5-7 fire
    np.exp(-(R / .20) ** 4),                                                                                  # 8 an ember
    kit("spark_04"), kit("spark_06"),                                                                          # 9, 10
    blow(),                                                                                                  # 11 what flies off a blow, to the right
    np.exp(-((R - .55 - .06 * noise(6, 4)) / .16) ** 2) * (.6 + .4 * np.clip(noise(12, 5), -1, 1)),             # 12 a ragged ring of dust-light
    np.exp(-(Y / .035) ** 2) * np.exp(-(X / .55) ** 4),                                                       # 13 a plain dash
    streaks(34, 9, .12, .97, .10, 1.2, .15) * .8,                                                             # 14 rays
    specks(),                                                                                                # 15 a handful of sparks
]


def words():
    """Two shouts, brushed: a dark edge, a bright fill, torn by the brush. The brush font has neither sign, so each is put together from its two halves."""
    import cairocffi as cairo
    W, H = 512, 512; out = np.zeros((H, W * 2, 4), np.float32)
    #        half, x, y (of its box, from the middle), width, height
    signs = (((("口", -172, 18, 126, 172), ("拍", 46, 0, 248, 306)), "!", (1, .97, .88), (.05, .16, .46)), ((("石", -150, 6, 140, 262), ("並", 52, 0, 236, 292)), "!", (1, .93, .62), (.50, .03, .02)))
    for i, (halves, bang, fill, rim) in enumerate(signs):
        def pic(stroke):
            s = cairo.ImageSurface(cairo.FORMAT_A8, W, H); c = cairo.Context(s); c.translate(W / 2 - 14, H / 2); c.rotate(-.10 if i == 0 else .08); c.scale(.92, .92); c.select_font_face("SignBrush"); c.set_font_size(300)
            for g, x, y, w, h in halves + ((bang, 224, 10, 58, 280),): e = c.text_extents(g); c.save(); c.translate(x, y); c.scale(w / e[2], h / e[3]); c.move_to(-e[0] - e[2] / 2, -e[1] - e[3] / 2); c.text_path(g); c.restore()
            c.set_line_join(cairo.LINE_JOIN_ROUND); c.set_line_width(stroke or 1); (c.stroke if stroke else c.fill)(); s.flush(); return np.frombuffer(s.get_data(), "u1").reshape(H, s.get_stride())[:, :W] / 255.0
        f = np.maximum(pic(0), pic(8)); o = np.maximum(f, pic(44)); g = cv2.resize(rng.normal(0, 1, (90, 22)).astype(np.float32), (W, H), interpolation=cv2.INTER_CUBIC); f = f * np.clip(1.35 - np.clip(g - 1.1, 0, 1) * 1.1, 0, 1); col = np.array(rim) + (np.array(fill) - np.array(rim)) * np.clip(f, 0, 1)[..., None]; out[:, i * W:(i + 1) * W] = np.dstack([col[..., ::-1], np.clip(o, 0, 1)])
    return out


def sole():
    from build_things import SOLE, S
    n = 256; m = np.zeros((n, n), np.uint8); p = np.c_[SOLE[:, 0], SOLE[:, 1]] / .175 * .5 + .5; cv2.fillPoly(m, [(p * n * 16).astype(np.int32)], 255, cv2.LINE_AA, 4); a = m / 255.0; y, x = np.mgrid[0:n, 0:n] / n; z = np.abs(((y * 26 + np.abs((x * 15) % 2 - 1) * .8) % 1) - .5) * 2; inner = cv2.erode(m, np.ones((9, 9), np.uint8)) / 255.0; gap = cv2.GaussianBlur((((y > .50) & (y < .56))).astype(np.float32), (0, 0), 1.2); a = a * (1 - inner * np.clip((z - .55) * 5, 0, 1) * .8) * (1 - gap); return cv2.GaussianBlur(a, (0, 0), .6)


def tea():
    """Round (x, wraps) and inwards (y, wraps): long threads of brown sugar drawn out along the turn, froth, grain."""
    H, W = 512, 1024; g = np.random.default_rng(11)
    def layer(cx, cy, seed): q = np.random.default_rng(seed).normal(0, 1, (cy, cx)).astype(np.float32); return cv2.resize(np.tile(q, (3, 3)), (W * 3, H * 3), interpolation=cv2.INTER_CUBIC)[H:2 * H, W:2 * W]
    warp = layer(6, 5, 1) * 26 + layer(14, 9, 2) * 9; my, mx = np.mgrid[0:H, 0:W].astype(np.float32); base = layer(5, 18, 3) * .9 + layer(10, 34, 4) * .6 + layer(22, 70, 5) * .32; sug = cv2.remap(np.tile(base, (3, 1)), mx, my + H + warp, cv2.INTER_LINEAR); sug = np.clip((sug - .35) * 1.15, 0, 1) ** 1.1
    fr = cv2.remap(np.tile(layer(7, 22, 6) + layer(26, 60, 7) * .5, (3, 1)), mx, my + H + warp * .8, cv2.INTER_LINEAR); fr = np.clip((fr - .85) * 1.3, 0, 1); bub = np.zeros((H, W), np.float32)
    for _ in range(420):
        r = g.uniform(1.5, 6.5); cx, cy = g.uniform(8, W - 8), g.uniform(8, H - 8)
        if fr[int(cy), int(cx)] > .25: cv2.circle(bub, (int(cx * 16), int(cy * 16)), int(r * 16), float(g.uniform(.6, 1)), 1, cv2.LINE_AA, 4)
    return np.dstack([np.clip(.5 + .22 * (layer(60, 60, 8) * .6 + layer(140, 100, 9) * .4), 0, 1), np.clip(fr * .75 + bub * .7, 0, 1), sug]) * 255


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); w8 = lambda n, a: cv2.imwrite(OUT + "/" + n, np.clip(a, 0, 255).astype(np.uint8)); only = sys.argv[1:] or ["glow", "puff", "words", "sole", "tea"]
    if "glow" in only: w8("sheet_glow.png", sheet([edge(a) for a in glow]) * 255)
    if "puff" in only: a = sheet([edges(o) for o in matter()]); w8("sheet_puff.png", a[..., [2, 1, 0, 3]] * 255)
    if "words" in only: w8("words.png", words() * 255)
    if "sole" in only: w8("sole.png", sole() * 255)
    if "tea" in only: w8("tea.png", tea())
