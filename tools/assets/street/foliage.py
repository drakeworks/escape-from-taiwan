#!/usr/bin/env python3
"""The leaves of every tree, hedge, creeper and pot (WP-225): assets/street/leaves.png, 2048 x 2048 with alpha, 4 x 4 squares (CELLS), composed leaf by
leaf from photographs, each leaf with its own turn, light and shadow on those under it. Colours are the leaves' own. The top left corner is plain white,
for bark, clay and stone.
The photographs: twigs of ash and aspen from ez-tree (npm @dgreenheck/ez-tree 1.1.0, MIT); potted_plant_01, potted_plant_02 of Poly Haven (CC0).
Usage (project root): python3 -I tools/assets/street/foliage.py <folder of ez-tree's package> <folder with polyhaven/models>"""
import json, math, os, sys
import cv2, numpy as np
N = 512; SS = 2; S = N * SS
CELLS = {n: (k % 4, k // 4) for k, n in enumerate(("camphor", "camphor2", "twig", "banyan", "hedge", "fringe", "creeper", "bougain", "taro", "round", "fern", "areca", "grass", "weed", "blade", "litter"))}


def lin(a): return np.where(a <= .04045, a / 12.92, ((a + .055) / 1.055) ** 2.4)
def srgb(a): a = np.clip(a, 0, 1); return np.where(a <= .0031308, a * 12.92, 1.055 * a ** (1 / 2.4) - .055)


def tidy(im, al):
    """Premultiplied, linear, cut to what is there."""
    ys, xs = np.where(al > .02); y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1; p = 3; al = np.pad(al[y0:y1, x0:x1], p); im = np.pad(im[y0:y1, x0:x1], ((p, p), (p, p), (0, 0))); return np.dstack([im * al[..., None], al]).astype('f4')


def upright(sp, foot):
    """Turned so that the leaf stands on its stalk's end at the bottom middle and points up. foot: where the stalk joins, in dots."""
    al = sp[..., 3]; ys, xs = np.where(al > .3); c = np.array((xs.mean(), ys.mean())); d = c - np.array(foot, float); a = math.degrees(math.atan2(d[0], -d[1])); L = int(np.hypot(*sp.shape[:2])) + 8
    m = cv2.getRotationMatrix2D((float(foot[0]), float(foot[1])), a, 1); m[:, 2] += (L / 2 - foot[0], L - 6 - foot[1]); r = cv2.warpAffine(sp, m, (L, L), flags=cv2.INTER_AREA); al = r[..., 3]; ys, xs = np.where(al > .05); w = max(abs(xs - L / 2).max(), 4); return r[max(ys.min() - 2, 0):, int(max(L / 2 - w - 3, 0)):int(L / 2 + w + 3)]


def leaflets(path, least=300, most=9000, thin=5):
    """The single leaves of a photographed twig: what is left of it when the stalks are worn away, each grown back."""
    i = cv2.imread(path, -1).astype('f4') / 255; al = i[..., 3]; rgb = lin(i[..., 2::-1]); rgb[..., 2] = np.minimum(rgb[..., 2], rgb[..., 1] * .30); rgb[..., 0] = np.maximum(rgb[..., 0], rgb[..., 1] * .38); solid = (al > .5).astype('u1'); k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (thin, thin)); core = cv2.erode(solid, k); n, lab, st, _ = cv2.connectedComponentsWithStats(core); stalk = cv2.subtract(solid, cv2.dilate(core, k)); out = []
    for j in range(1, n):
        if not least < st[j, 4] < most: continue
        m = cv2.dilate((lab == j).astype('u1'), k) * solid; ys, xs = np.where(m); P = np.c_[xs, ys].astype(float); c = P.mean(0); u, s, v = np.linalg.svd(P - c, full_matrices=False)
        if s[0] / s[1] < 1.15 or m.sum() / (math.pi * 4 * s[0] * s[1] / len(P)) < .90: continue        # two that grew together
        ends = [P[np.argmax((P - c) @ v[0])], P[np.argmin((P - c) @ v[0])]]; near = [stalk[int(max(e[1] - 14, 0)):int(e[1] + 14), int(max(e[0] - 14, 0)):int(e[0] + 14)].sum() for e in ends]; f = ends[int(np.argmax(near))]
        a = cv2.GaussianBlur(m.astype('f4'), (0, 0), .7) * np.minimum(al * 1.2, 1); x0, y0 = max(xs.min() - 6, 0), max(ys.min() - 6, 0); x1, y1 = xs.max() + 7, ys.max() + 7; sp = np.dstack([rgb[y0:y1, x0:x1] * a[y0:y1, x0:x1, None], a[y0:y1, x0:x1]]).astype('f4'); out.append(upright(sp, (f[0] - x0, f[1] - y0)))
    return out


def scanned(folder, name, pic, mat, least, flip=False):
    """The leaves of a scanned plant, cut along the outlines its model gives them on the picture."""
    d = os.path.join(folder, name); g = json.load(open(os.path.join(d, name + "_1k.gltf"))); b = open(os.path.join(d, g["buffers"][0]["uri"]), "rb").read(); im = lin(cv2.imread(os.path.join(d, "textures", pic))[..., ::-1].astype('f4') / 255); H, W = im.shape[:2]; m = np.zeros((H, W), 'u1')
    def acc(k):
        a = g["accessors"][k]; v = g["bufferViews"][a["bufferView"]]; t = {5123: 'u2', 5125: 'u4', 5126: 'f4'}[a["componentType"]]; n = {"SCALAR": 1, "VEC2": 2}[a["type"]]; o = v.get("byteOffset", 0) + a.get("byteOffset", 0); st = v.get("byteStride", 0) or np.dtype(t).itemsize * n; raw = np.frombuffer(b, 'u1', st * (a["count"] - 1) + np.dtype(t).itemsize * n, o); return np.lib.stride_tricks.as_strided(raw, (a["count"], np.dtype(t).itemsize * n), (st, 1)).copy().view(t).reshape(-1, n)
    for me in g["meshes"]:
        for p in me["primitives"]:
            if p.get("material") != mat: continue
            uv = acc(p["attributes"]["TEXCOORD_0"]) % 1.0; T = acc(p["indices"]).reshape(-1, 3); Q = np.round(uv[T] * (W, H) * 16).astype('i4')
            for q in Q:
                if np.ptp(q, axis=0).max() < 16 * W * .2: cv2.fillConvexPoly(m, q, 1, cv2.LINE_8, 4)
    m *= (cv2.GaussianBlur(im.sum(2), (0, 0), 1.2) > .05).astype('u1'); m = cv2.morphologyEx(m, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9))); n, lab, st, ce = cv2.connectedComponentsWithStats(m); out = []
    for j in range(1, n):
        x, y, w, h, a = st[j]
        if a < least or a / (w * h) < .45 or not .55 < w / h < 1.6 or x + w > W * (.985 if name[-1] == "2" else .84) or (name[-1] == "2" and x > W * .74 and y > H * .28): continue   # not the stalks' strips
        s = (lab[y:y + h, x:x + w] == j).astype('f4'); s = np.pad(s, 4); s = cv2.GaussianBlur(cv2.erode(s, np.ones((5, 5), 'u1')), (0, 0), .8); c = cv2.copyMakeBorder(im[y:y + h, x:x + w], 4, 4, 4, 4, cv2.BORDER_REPLICATE); out.append((np.dstack([c * s[..., None], s]).astype('f4'), (w, h, a)))
    return out


class Sheet:
    """One square being laid with leaves, those behind first."""
    def __init__(self, seed): self.a = np.zeros((S, S, 4), 'f4'); self.g = np.random.default_rng(seed); self.depth = 0
    def lay(self, sp, x, y, turn, long, narrow=1.0, light=1.0, hue=(1, 1, 1), shade=.45, bend=0.0, across=.0):
        """Leaf sp, its stalk at x, y (0..1), pointing `turn` degrees from up (clockwise), `long` of the square; narrow: seen aslant; bend: how much its tip
        is darker or lighter than its foot; across: one half lighter than the other."""
        h, w = sp.shape[:2]; k = long * S / h; x, y = x * S, y * S; a = math.radians(turn); R = np.array(((math.cos(a), -math.sin(a)), (math.sin(a), math.cos(a)))) @ np.diag((k * narrow, k)); t = np.array((x, y)) - R @ np.array((w / 2, h - 5.0)); r = int(math.hypot(h, w * narrow) * k) + 12; x0, y0 = int(x - r), int(y - r); M = np.c_[R, t - (x0, y0)]
        s = sp
        if bend or across: yy, xx = np.mgrid[0:h, 0:w]; f = 1 + bend * (.5 - yy / h) * 2 + across * np.sign(xx / w - .5) * np.minimum(abs(xx / w - .5) * 8, 1); s = sp.copy(); s[..., :3] *= f[..., None].astype('f4')
        if k < .7: s = cv2.GaussianBlur(s, (0, 0), .45 / k)
        q = cv2.warpAffine(s, M.astype('f4'), (2 * r, 2 * r), flags=cv2.INTER_LINEAR); q[..., :3] *= np.array(hue, 'f4') * light
        if shade: sh = cv2.GaussianBlur(q[..., 3], (0, 0), max(long * S * .035, 1.5)); sh = cv2.warpAffine(sh, np.float32(((1, 0, long * S * .02), (0, 1, long * S * .05))), (2 * r, 2 * r)) * shade
        X0, Y0, X1, Y1 = max(x0, 0), max(y0, 0), min(x0 + 2 * r, S), min(y0 + 2 * r, S)
        if X1 <= X0 or Y1 <= Y0: return
        u = self.a[Y0:Y1, X0:X1]; q = q[Y0 - y0:Y1 - y0, X0 - x0:X1 - x0]
        if shade: u[..., :3] *= (1 - np.clip(sh[Y0 - y0:Y1 - y0, X0 - x0:X1 - x0], 0, .8))[..., None]
        u *= 1 - q[..., 3:]; u += q
    def twig(self, P, wide, col=(.13, .085, .045), to=.35):
        """A stalk through the points P (0..1), wide (of the square) at its foot."""
        P = np.array(P, float) * S; c = np.zeros((S, S), 'f4'); n = len(P) - 1
        for k in range(n): cv2.line(c, tuple(int(v * 16) for v in P[k]), tuple(int(v * 16) for v in P[k + 1]), 1.0, max(int(round(wide * S * (1 - (1 - to) * k / n))), 1), cv2.LINE_AA, 4)
        s = cv2.GaussianBlur(c, (0, 0), 3); s = np.roll(s, 5, 0) * .35; self.a[..., :3] *= (1 - s)[..., None]; e = np.dstack([c * v for v in col] + [c]); self.a *= 1 - c[..., None]; self.a += e
    def done(self, fill=True):
        a = cv2.resize(self.a, (N, N), interpolation=cv2.INTER_AREA); al = a[..., 3]; rgb = a[..., :3] / np.maximum(al, .02)[..., None]
        if fill:   # colour runs on under the holes, so that no dark or pale rim shows from afar
            w = (al > .5).astype('f4'); f = rgb * w[..., None]; lay = np.zeros_like(rgb); got = np.zeros((N, N, 1), 'f4')
            for sg in (1.5, 4, 12, 40, 160): b, bw = cv2.GaussianBlur(f, (0, 0), sg), cv2.GaussianBlur(w, (0, 0), sg)[..., None]; t = np.clip(bw * 8, 0, 1) * (1 - got); lay += t * b / np.maximum(bw, 1e-4); got += t
            rgb = np.where((al > .85)[..., None], rgb, lay / np.maximum(got, 1e-3))
        return np.dstack([rgb, al])


def green(g, base=(1, 1, 1), spread=.14):
    """A leaf's own shade of green: younger ones paler and yellower."""
    y = g.normal(0, spread); return (base[0] * (1 + y * 1.3 + g.normal(0, .04)), base[1] * (1 + y * .8), base[2] * (1 - y * .3 + g.normal(0, .05)))


def spray(sheet, leaves, foot, turn, long, n, size, light, base, wide=.007, sway=.25, side=52, droop=0., narrow=(.55, .95), tipmore=True, col=(.10, .10, .035)):
    """A twig from `foot` with n leaves by turns left and right and one at its end."""
    g = sheet.g; a = math.radians(turn); P = [np.array(foot, float)]; bend = g.normal(0, sway)
    for k in range(8): a += bend / 8; a += droop / 8 * math.sin(a + math.pi) * -1; P.append(P[-1] + np.array((math.sin(a), -math.cos(a))) * long / 8)
    P = np.array(P); sheet.twig(P, wide, col); at = lambda t: P[min(int(t * 8), 7)] + (P[min(int(t * 8), 7) + 1] - P[min(int(t * 8), 7)]) * (t * 8 - min(int(t * 8), 7)); way = lambda t: math.degrees(math.atan2(*( (P[min(int(t * 8), 7) + 1] - P[min(int(t * 8), 7)]) * (1, -1))))
    for k in range(n):
        t = .16 + .80 * k / max(n - 1, 1); p = at(t); s = 1 if k % 2 else -1; sp = leaves[g.integers(0, len(leaves))]; L = size * g.uniform(.78, 1.15) * (1 - .25 * t if tipmore else 1); sheet.lay(sp, p[0], p[1], way(t) + s * side * g.uniform(.75, 1.2), L, g.uniform(*narrow), light * g.uniform(.78, 1.18), green(g, base), .40, g.uniform(-.15, .25), s * g.uniform(0, .16))
    p = P[-1]; sheet.lay(leaves[g.integers(0, len(leaves))], p[0], p[1], way(.99) + g.normal(0, 8), size * .9, g.uniform(*narrow), light * 1.1, green(g, base), .4, .15)


def bunch(seed, leaves, size, twigs, base, dark=.42, reach=.47, n=9, side=52, narrow=(.55, .95), squash=1.0):
    """Leaves seen from outside the crown: twigs pointing out from the middle, the deep ones first and dark."""
    s = Sheet(seed); g = s.g; T = []
    for k in range(twigs): r = math.sqrt(g.uniform(0, 1)); a = g.uniform(0, 6.283); T.append((g.uniform(0, 1), r, a))
    T.sort()
    for d, r, a in T: x, y = .5 + math.cos(a) * (r * reach * .72 - .17), .5 + math.sin(a) * (r * reach * .72 - .17) * squash; long = g.uniform(.20, .34) * (1.12 - .35 * r); spray(s, leaves, (x, y), math.degrees(a) + 90 + g.normal(0, 28), long, n, size, dark + (1.08 - dark) * d, base, .006, .3, side, narrow=narrow)
    return s


def main():
    ez, ph = sys.argv[1], os.path.join(sys.argv[2], "polyhaven", "models"); le = os.path.join(ez, "src", "lib", "assets", "leaves"); ash = leaflets(os.path.join(le, "ash_color.png")); asp = leaflets(os.path.join(le, "aspen_color.png"), 1200, 9000, 7)
    rnd = [s for s, i in scanned(ph, "potted_plant_01", "potted_plant_01_leaves_diff_1k.jpg", 1, 9000)]; taro = [s for s, i in scanned(ph, "potted_plant_02", "potted_plant_02_leaves_diff_1k.jpg", 1, 9000)]
    print("leaves cut out: ash", len(ash), "aspen", len(asp), "round", len(rnd), "taro", len(taro)); lum = lambda L: float(np.mean([(s[..., :3].sum(2) / 3)[s[..., 3] > .9].mean() for s in L]))
    if os.environ.get("SHOW"):
        row = [cv2.resize(np.pad(s, ((max(0, s.shape[1] - s.shape[0]), 0), (0, 0), (0, 0))), (150, 150)) for s in (ash[:12] + asp[:12] + rnd[:6] + taro[:6])]; row += [np.zeros((150, 150, 4), 'f4')] * (-len(row) % 12); im = np.concatenate([np.concatenate(row[k:k + 12], 1) for k in range(0, len(row), 12)]); cv2.imwrite(os.environ["SHOW"] + "_cut.jpg", (srgb(im[..., :3] + (1 - im[..., 3:]) * .4)[..., ::-1] * 255).astype('u1'))
    # the aspen's gold turned green (its veins and light stay), and the bougainvillea's pink
    def tone(L, col): m = lum(L); return [np.dstack([(s[..., :3].sum(2) / 3 / m)[..., None] * np.array(col, 'f4'), s[..., 3]]).astype('f4') for s in L]
    heart = tone(asp, (.085, .215, .035)); pink = tone(asp, (.52, .035, .19)); lit = lambda L, v: [np.dstack([s[..., :3] * v / lum(L), s[..., 3]]).astype('f4') for s in L]; ash = lit(ash, .105); rnd = lit(rnd, .115); taro = lit(taro, .12); C = {}
    C["camphor"] = bunch(1, ash, .115, 74, (1.0, 1.0, .85)); C["camphor2"] = bunch(2, ash, .125, 46, (1.05, 1.0, .8), .50, .50)
    s = Sheet(3); [spray(s, ash, (.5 + .02 * k, .97 - .11 * k), (-62, 48, -38, 60, -20, 30, 4)[k], .40 - .02 * k, 11, .13, .72 + .055 * k, (1.05, 1, .8)) for k in range(7)]; C["twig"] = s                                       # a branch from its foot at the bottom
    C["banyan"] = bunch(4, ash, .088, 120, (.80, .92, .85), .34, .48, 9, 46, (.6, .95))
    s = Sheet(5); g = s.g                                                                                                                              # a clipped hedge's face: full to the edges
    for d in np.sort(g.uniform(0, 1, 900)): x, y = g.uniform(-.05, 1.05, 2); [s.lay(ash[g.integers(0, len(ash))], x, y, g.uniform(0, 360), g.uniform(.055, .085), g.uniform(.6, 1), .26 + .85 * d + g.normal(0, .06), green(g, (1.0, 1, .75), .20), .42) for _ in range(3)]
    C["hedge"] = s; C["fringe"] = bunch(6, ash, .085, 26, (1.12, 1.05, .75), .55, .46, 8, 50)
    s = Sheet(7); g = s.g                                                                                                                              # a creeper's strands hanging from the top edge
    for k, x in enumerate(g.permutation(np.linspace(.06, .94, 13))):
        L = g.uniform(.45, .98); P = [(x + .03 * math.sin(t * 5 + k) + .015 * g.normal(), L * t) for t in np.linspace(-.02, 1, 12)]; s.twig(P, .004, (.09, .10, .03)); q = .55 + .5 * k / 12
        for t in np.arange(.0, L, .040): j = min(int(t / L * 11), 10); p = P[j]; o = 1 if g.random() < .5 else -1; s.lay(heart[g.integers(0, len(heart))], p[0], t, 180 + o * g.uniform(8, 62), g.uniform(.07, .125) * (1.05 - .35 * t / L), g.uniform(.65, 1), q * g.uniform(.8, 1.2), green(g, (1, 1, 1), .16), .42, g.uniform(-.1, .2), o * .1)
    for _ in range(130): x = g.uniform(0, 1); y = abs(g.normal(0, .09)); s.lay(heart[g.integers(0, len(heart))], x, y, 180 + g.normal(0, 60), g.uniform(.08, .13), g.uniform(.65, 1), g.uniform(.75, 1.2), green(g, (1, 1, 1), .16), .42)
    C["creeper"] = s
    s = Sheet(8); g = s.g; T = np.sort(g.uniform(0, 1, 62))                                                                                            # bougainvillea: green within, pink at the ends
    for d in T:
        a = g.uniform(0, 6.283); r = math.sqrt(g.uniform(0, 1)) * .36 - .12; x, y = .5 + math.cos(a) * r, .5 + math.sin(a) * r; spray(s, heart, (x, y), math.degrees(a) + 90 + g.normal(0, 25), g.uniform(.14, .24), 6, .062, .45 + .55 * d, (.95, 1, .9))
        if d > .30:
            for _ in range(int(g.integers(3, 9))): u, v = x + math.cos(a) * .15 + g.normal(0, .035), y + math.sin(a) * .15 + g.normal(0, .035); b = g.uniform(0, 360); [s.lay(pink[g.integers(0, len(pink))], u, v, b + 120 * j + g.normal(0, 12), .052 * g.uniform(.8, 1.15), g.uniform(.7, 1), .62 + .6 * d * g.uniform(.7, 1.2), (1 + g.normal(0, .08), 1, 1 + g.normal(0, .15)), .32) for j in range(3)]
    C["bougain"] = s
    s = Sheet(9); s.lay(taro[0], .5, .985, 0, .97, 1, 1.0, (1, 1, 1), 0); C["taro"] = s                                                                   # one big leaf, its stalk at the bottom
    s = Sheet(10); g = s.g                                                                                                                             # round leaves from above: pots, pennywort, geranium
    for d in np.sort(g.uniform(0, 1, 60)): a = g.uniform(0, 6.283); r = math.sqrt(g.uniform(0, 1)) * .40 - .12; s.lay(rnd[g.integers(0, len(rnd))], .5 + math.cos(a) * r, .5 + math.sin(a) * r, math.degrees(a) + 90 + g.normal(0, 22), g.uniform(.15, .23), g.uniform(.65, 1), .40 + .75 * d, green(g, (1, 1, .9), .12), .5, .2)
    C["round"] = s
    slim = [q for q in ash if q.shape[0] > 1.35 * q.shape[1]] or ash; s = Sheet(11); g = s.g                                                              # a sword fern: fronds of narrow leaflets, arching
    for a, d in ((-74, .5), (72, .5), (-52, .62), (55, .66), (-33, .78), (36, .8), (-13, .92), (16, .95), (2, 1.05)):
        P = [np.array((.5 + g.normal(0, .02), .99))]; w = math.radians(a * .55); L = g.uniform(.80, .92) * (1 - abs(a) / 330)
        for k in range(30): w += math.radians(a * .95) / 30; P.append(P[-1] + np.array((math.sin(w), -math.cos(w))) * L / 30)
        s.twig(P[::3], .006, (.13, .12, .04), .4)
        for k in range(4, 31):
            t = k / 30; b = math.degrees(math.atan2(P[k][0] - P[k - 1][0], P[k - 1][1] - P[k][1])); z = .105 * math.sin(math.pi * min(t * .82 + .14, 1)) ** .7
            for o in (-1, 1): s.lay(slim[g.integers(0, len(slim))], P[k][0], P[k][1], b + o * g.uniform(66, 80), z * g.uniform(.9, 1.1), .42, d * g.uniform(.82, 1.15), green(g, (1.08, 1, .7), .08), .30)
    C["fern"] = s
    s = Sheet(12); g = s.g; P = [(.5 + .02 * math.sin(t * 2), .99 - .97 * t) for t in np.linspace(0, 1, 10)]                                              # a feather palm's frond: a comb of long leaflets
    for k in range(46):
        t = .10 + .88 * k / 45; w = .46 * math.sin(math.pi * min(t * .80 + .20, 1)) ** .8 + .05
        for o in (-1, 1): a = math.radians(90 - 48 * t + g.normal(0, 2.5)); y = .99 - .97 * t; x = .5 + .02 * math.sin(t * 2); L = w * g.uniform(.92, 1.04); e = (x + o * L * math.sin(a), y - L * math.cos(a) + L * .22 * (1 - t)); m = (x + o * L * .5 * math.sin(a), y - L * .5 * math.cos(a) - .015); q = .75 + .35 * g.random(); c = np.array((.095, .20, .032)) * q * (1.15 if o < 0 else .92); H = [(x, y + .006), (m[0], m[1] + .010), e, (m[0], m[1] - .010), (x, y - .006)]; z = np.zeros((S, S), 'f4'); cv2.fillPoly(z, [np.round(np.array(H) * S * 16).astype('i4')], 1.0, cv2.LINE_AA, 4); s.a *= 1 - z[..., None]; s.a += np.dstack([z * v for v in c] + [z])
    s.twig(P, .012, (.16, .20, .05), .3); C["areca"] = s
    s = Sheet(13); g = s.g                                                                                                                             # a tuft of grass from its foot
    for d in np.sort(g.uniform(0, 1, 170)):
        x = .5 + np.clip(g.normal(0, .10), -.2, .2); a = np.clip(g.normal(0, .36), -.8, .8) + (x - .5) * 1.2; L = g.uniform(.45, .95) * (1 - .30 * abs(a)); b = g.normal(0, .35) + a * .55; p = [np.array((x, 1.0))]; q = a
        for k in range(9): p.append(p[-1] + np.array((math.sin(q), -math.cos(q))) * L / 9); q += b / 9
        p = np.array(p); w = np.array([.0075 * (1 - (k / 9) ** 2) + .0008 for k in range(10)]); n_ = np.gradient(p, axis=0); n_ = np.c_[-n_[:, 1], n_[:, 0]] / np.linalg.norm(n_, axis=1)[:, None]; H = np.concatenate([p + n_ * w[:, None], (p - n_ * w[:, None])[::-1]]); z = np.zeros((S, S), 'f4'); cv2.fillPoly(z, [np.round(H * S * 16).astype('i4')], 1.0, cv2.LINE_AA, 4); yy = np.linspace(1.25, .45, S)[:, None]; dry = g.random() < .16; c = np.array((.30, .25, .10) if dry else (.095 + .06 * g.random(), .150 + .05 * g.random(), .030)) * (.45 + .75 * d); s.a *= 1 - z[..., None]; s.a += np.dstack([z * yy * v for v in c] + [z])
    C["grass"] = s
    s = Sheet(14); g = s.g                                                                                                                             # what comes up at the foot of a wall: beggar's ticks, spurge, with small flowers
    for d in np.sort(g.uniform(0, 1, 17)):
        x = .5 + g.uniform(-.34, .34); spray(s, ash if g.random() < .6 else heart, (x, 1.0), g.normal(0, 16) + (x - .5) * 50, g.uniform(.35, .82), 13, .13 * g.uniform(.75, 1.1), .5 + .6 * d, (1.12, 1.02, .7), .006, .5, 58, col=(.10, .13, .035))
    for _ in range(9): x, y = g.uniform(.2, .8), g.uniform(.16, .5); [s.lay(tone(asp[:2], (.72, .70, .62))[0], x, y, b + g.normal(0, 8), .030, .8, 1, (1, 1, 1), .2) for b in range(0, 360, 60)]; cv2.circle(s.a, (int(x * S), int(y * S)), 8, (.55, .33, .02, 1.0), -1, cv2.LINE_AA)
    C["weed"] = s
    s = Sheet(15); g = s.g                                                                                                                             # mother-in-law's tongue: stiff upright blades, banded, yellow at the rim
    for d in np.sort(g.uniform(0, 1, 15)):
        x = .5 + g.normal(0, .09); a = (x - .5) * 2.1 + g.normal(0, .08); L = g.uniform(.55, .96); p = np.array([(x + math.sin(a) * L * t + a * .10 * t * t, 1 - math.cos(a) * L * t) for t in np.linspace(0, 1, 14)]); w = np.array([.030 * (.75 + .5 * t) * (1 - t ** 5) + .001 for t in np.linspace(0, 1, 14)]); n_ = np.gradient(p, axis=0); n_ = np.c_[-n_[:, 1], n_[:, 0]] / np.linalg.norm(n_, axis=1)[:, None]
        for f, c in ((1.0, (.34, .33, .06)), (.80, (.045, .105, .035))):
            H = np.concatenate([p + n_ * w[:, None] * f, (p - n_ * w[:, None] * f)[::-1]]); z = np.zeros((S, S), 'f4'); cv2.fillPoly(z, [np.round(H * S * 16).astype('i4')], 1.0, cv2.LINE_AA, 4); yy = np.linspace(0, 1, S)[:, None]; xx = np.linspace(0, 1, S)[None]; band = 1 + .45 * np.sin(yy * 74 + 5 * np.sin(xx * 60) + x * 40) * (f < 1); s.a *= 1 - z[..., None]; s.a += np.dstack([z * band * v * (.5 + .7 * d) for v in c] + [z])
    C["blade"] = s
    s = Sheet(16); g = s.g; dry = tone(asp, (.26, .13, .035)) + tone(ash, (.20, .10, .03)); [s.lay(dry[g.integers(0, len(dry))], *g.uniform(.08, .92, 2), g.uniform(0, 360), g.uniform(.06, .10), g.uniform(.6, 1), g.uniform(.5, 1.2), (1 + g.normal(0, .2), 1 + g.normal(0, .15), 1), .5) for _ in range(95)]; C["litter"] = s      # fallen leaves
    A = np.zeros((4 * N, 4 * N, 4), 'f4')
    for n, (cx, cy) in CELLS.items(): A[cy * N:(cy + 1) * N, cx * N:(cx + 1) * N] = C[n].done()
    A[..., :3] = srgb(A[..., :3]); A[:24, :24] = 1; out = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))), "assets", "street", "leaves.png"); cv2.imwrite(out, (np.clip(A, 0, 1)[..., [2, 1, 0, 3]] * 255 + .5).astype('u1')); print("full of leaves:", {n: round(float((A[cy * N:(cy + 1) * N, cx * N:(cx + 1) * N, 3] > .5).mean()), 2) for n, (cx, cy) in CELLS.items()})
    if os.environ.get("SHOW"): cv2.imwrite(os.environ["SHOW"] + ".jpg", ((A[..., :3] * A[..., 3:] + (1 - A[..., 3:]) * .72)[..., ::-1] * 255).astype('u1'), [1, 90])


if __name__ == "__main__": main()
