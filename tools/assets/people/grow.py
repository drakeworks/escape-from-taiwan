"""WP-222: hair that grows. Locks leave the scalp where hair does, lie the way it is combed, fall by their weight and rest on what is under them; each is a narrow card with single hairs
drawn on it (strands(): one picture for everybody: grey, tinted by whoever wears it), in layers from the scalp out, thin at the edges.
What each point of a card carries as its colour: red: how much light reaches it (deep in the hair: little), green: the lock's own shade, blue: how far from the root (0..1: two centimetres)."""
import functools, math, numpy as np, cv2
from scipy.spatial import cKDTree
import faces, skeleton as K
from person import *
COLS, STRIP = 8, .125        # eight columns of locks: 0-3 thick, 4-5 loose, 6-7 a few hairs; the lowest eighth: lashes
DENSE, LOOSE, FEW = (0, 1, 2, 3), (4, 5), (6, 7)
WIDE = 1.0                   # locks this much wider, where there are fewer of them


def strands(size=2048, seed=4):
    """The picture: a column is a lock 10 mm wide seen flat, its root above, its tips below."""
    rs = np.random.RandomState(seed); S = size; cw = S // COLS; H = int(S * (1 - STRIP)); A, G = np.zeros((S, S), np.float32), np.full((S, S), .55, np.float32)
    for c in range(COLS):
        spread, sm, sorts = ((.46, .9, ((24, 13), (34, 7), (40, 4))), (.45, 1.0, ((20, 14), (36, 7), (40, 4))), (.46, 1.4, ((26, 11), (38, 6), (44, 4))), (.44, 1.7, ((18, 15), (34, 8), (40, 4))), (.44, 1.3, ((7, 11), (16, 6), (22, 4))), (.43, 1.9, ((6, 10), (14, 6), (22, 4))), (.42, 1.5, ((0, 9), (6, 6), (9, 4))), (.40, 2.2, ((0, 9), (4, 6), (8, 4))))[c]; a, g = np.zeros((H, cw), np.float32), np.full((H, cw), .5, np.float32); ph = rs.rand(4) * 6.28; clump = [rs.uniform(-.38, .38) for _ in range(6 if c < 4 else 3)]
        for n, thick in sorts:      # bundles, thinner bundles, single hairs: near and far there is something to see
            for i in range(n):
                x0 = np.clip(rs.randn() * .52, -1, 1) * spread if c < 6 else rs.uniform(-1, 1) * spread; tip = (.99 - abs(rs.randn()) * .20 - .22 * (abs(x0) / spread) ** 2) if c < 6 else rs.uniform(.75, .99); t = np.linspace(0, max(tip, .35), 40); k = clump[np.argmin([abs(x0 - q) for q in clump])]; pull = np.clip((t - .25) / .75, 0, 1) ** 1.5 * rs.uniform(.15, .75)
                x = x0 * (1 - pull) + k * pull + sm * .012 * np.sin(t * (5 + 2 * rs.rand()) + ph[i % 4]) + sm * .008 * np.sin(t * 13 * (.8 + .4 * rs.rand()) + rs.rand() * 6.28); P = np.stack([(x + .5) * cw, t * H], 1); v = float(np.clip(rs.randn() * .24 + .55, .08, 1.0)); I = np.round(P * 16).astype(np.int32); la = np.zeros((H, cw), np.uint8); w0 = thick * rs.uniform(.75, 1.2) * S / 2048
                for q in range(39): w = max(1, int(round(w0 * (1 - .85 * (q / 39) ** 2.2)))); cv2.line(la, I[q], I[q + 1], 255, w, cv2.LINE_AA, 4)
                l = la.astype(np.float32) / 255; core = cv2.GaussianBlur(l, (0, 0), max(.8, w0 * .30)); sh = .55 + .45 * np.clip(core / max(core.max(), 1e-3), 0, 1) ** 1.5; g = g * (1 - l) + v * sh * l; a = np.maximum(a, l)
        A[:H, c * cw:(c + 1) * cw] = a; G[:H, c * cw:(c + 1) * cw] = g
    # lashes: six strips (three of the upper lid, three of the lower), roots above
    y0 = H + 4; lw = S // 6; lh = S - y0 - 4
    for k in range(6):
        la = np.zeros((lh, lw), np.uint8); up = k < 3; n = 58 if up else 34
        for i in range(n):
            x = (i + rs.rand()) / n; ln = (.55 + .40 * rs.rand()) * (np.interp(x, [0, .25, .75, 1], [.45, .8, 1, .8])) * (1 if up else .62); lean = (x - .42) * (.10 if up else .07) + rs.randn() * .012; t = np.linspace(0, 1, 12); X = (x + lean * t ** 1.5 + rs.randn() * .01 * t) * lw; Y = t * ln * lh; I = np.round(np.stack([X, Y], 1) * 16).astype(np.int32); cv2.polylines(la, [I[:7]], False, 255, 4 if up else 3, cv2.LINE_AA, 4); cv2.polylines(la, [I[6:10]], False, 245, 3 if up else 2, cv2.LINE_AA, 4); cv2.polylines(la, [I[9:]], False, 200, 1, cv2.LINE_AA, 4)
        A[y0:y0 + lh, k * lw:(k + 1) * lw] = la.astype(np.float32) / 255; G[y0 - 4:, k * lw:(k + 1) * lw] = .30
    cov = A > .15; i = __import__('scipy.ndimage', fromlist=['x']).distance_transform_edt(~cov, return_distances=False, return_indices=True); G = np.where(cov, G, cv2.GaussianBlur(G[i[0], i[1]], (0, 0), 2)); n = cv2.GaussianBlur(G * cov, (0, 0), 1.2); dx = np.clip((np.roll(n, -1, 1) - np.roll(n, 1, 1)) * 5.0, -1.2, 1.2); N = np.dstack([np.ones_like(dx), dx * 0, -dx]); N = N / np.linalg.norm(N, axis=2, keepdims=True)
    return (np.dstack([G, G, G, A]).clip(0, 1) * 255 + .5).astype(np.uint8), ((N * .5 + .5) * 255 + .5).astype(np.uint8)
def write(folder): a, n = strands(); cv2.imwrite(folder + '/strands.png', a); cv2.imwrite(folder + '/strands_n.jpg', n, [cv2.IMWRITE_JPEG_QUALITY, 92])


# --- the scalp --------------------------------------------------------------------------------------------------------
AZ = [0, .30, .55, .75, .95, 1.10, 1.20, 1.40, 1.50, 1.62, 2.02, 2.15, 2.35, 2.6, 3.15]
LINE = [.121, .123, .119, .104, .082, .062, .040, .021, .024, .055, .060, .028, -.006, -.037, -.049]
def polar(c):
    """Round the head: how far from the front (0..pi), how high above the head's joint; canon points."""
    q = np.asarray(c) - K.build('men')['J']['Head']; return np.arctan2(np.abs(q[:, 0]), q[:, 2] - .002), q[:, 1], q
@functools.lru_cache(None)
def _ears():
    d = faces.pack(); t, u = d['tt']['face'], d['vt'][d['ut']['face']].reshape(-1, 2); m = (np.minimum(u[:, 0], 1 - u[:, 0]) < .088) & (u[:, 1] > .43) & (u[:, 1] < .70); e = np.zeros(faces.SKIN, bool); e[t.ravel()[m]] = True; return cKDTree(d['Z'][:faces.SKIN]), e
def ears(q): k, e = _ears(); d, i = k.query(q, 3, workers=2); w = 1 / (d + 1e-4); return (e[i] * w).sum(1) / w.sum(1)
def rooted(line=None, high=0.0, soft=.009, thin=None, seed=1):
    """-> f(P): 0..1, where hair grows. [line]: heights at AZ; [high]: a brow that has gone up; [thin](q): what is bald."""
    ln = np.array(LINE if line is None else line, float); ln = ln + high * np.interp(AZ, [0, .55, .9, 1.1], [1, 1.25, .4, 0]); n = np.random.RandomState(seed).randn(3, 9)
    def f(P):
        a, y, q = polar(P); w = sum(np.sin(q @ (n[:, i] * 260) + i) for i in range(5)) * .0011 + sum(np.sin(q @ (n[:, i] * 900) + i) for i in range(5, 9)) * .0007; k = smooth(y - np.interp(a, AZ, ln) + w, -.004, soft) * (1 - smooth(ears(q), .12, .5)); return k * (1 - thin(q)) if thin else k
    return f


class Scalp:
    """The skin the hair lies on, for quick asking: how far, which way is out."""
    def __init__(s, p):
        t = faces.pack()['skin']; v, c = p.face[:faces.SKIN], p.fcanon[:faces.SKIN]; k = (c[t].mean(1)[:, 1] > p_y(-.17)); t = t[k]; rs = np.random.RandomState(1); a, b, d = v[t[:, 0]], v[t[:, 1]], v[t[:, 2]]; s.ar = np.linalg.norm(np.cross(b - a, d - a), axis=1) / 2; s.t, s.v, s.c, s.n = t, v, c, p.fN; s.J = p.J['Head']; P, N, C = s.sample(60000, rs); s.P, s.N, s.C = P, N, C; s.kd = cKDTree(P)
    def sample(s, n, rs, dens=None):
        w = s.ar if dens is None else s.ar * np.maximum(dens(s.c[s.t].mean(1)), 0); i = rs.choice(len(s.t), n, p=w / w.sum()); u, v = rs.rand(2, n); f = u + v > 1; u[f], v[f] = 1 - u[f], 1 - v[f]; W = np.stack([1 - u - v, u, v], 1); g = lambda a: np.einsum('ij,ijk->ik', W, a[s.t[i]]); return g(s.v), norm(g(s.n)), g(s.c)
    def at(s, q):
        """The skin nearest to places given on the standard head, from its joint."""
        if not hasattr(s, 'kc'): s.kc = cKDTree(s.C)
        i = s.kc.query(q + K.build('men')['J']['Head'])[1]; return s.P[i], s.N[i], s.C[i]
    def near(s, x):
        d, i = s.kd.query(x, 4, workers=2); w = 1 / (d + .0006); w /= w.sum(1, keepdims=True); p = (s.P[i] * w[..., None]).sum(1); n = norm((s.N[i] * w[..., None]).sum(1)); return ((x - p) * n).sum(1), n, i[:, 0]
def p_y(y): return K.build('men')['J']['Head'][1] + y
def tang(v, n): return norm(v - n * (v * n).sum(1, keepdims=True))


def grow(p, S, root, nrm, canon, length, way, lift=.25, layer=None, steps=8, fall=.0, hold=.55, curl=None, wild=.12, rs=None, cling=.0):
    """Locks from [root]: [way](canon, person's points, t 0..1) -> the direction it is combed; [lift]: how far it stands off at the root; [layer]: metres above the skin it comes to rest on; [fall]: weight; [curl]: (radius, turns); -> points (n, steps + 1, 3)"""
    n = len(root); L = np.broadcast_to(length, n); ds = (L / steps)[:, None]; layer = np.broadcast_to(.002 if layer is None else layer, n); w = way(canon, root, 0.0); lift = np.broadcast_to(lift, n)[:, None]; d = norm(tang(w, nrm) * (1 - lift) + nrm * lift); X = [root - nrm * .0012]; x = X[0]; sway = rs.randn(n, 3) * wild
    for k in range(steps):
        t = (k + 1) / steps; h, m, i = S.near(x); w = way(S.C[i], x, t); d = norm(d * hold + tang(w, m) * (1 - hold) + sway * (.35 + t) * .5 + np.array([0, -1.0, 0]) * np.broadcast_to(fall, n)[:, None] * t); x = x + d * ds; h, m, i = S.near(x); lo = layer * min(1, (k + 1.0) / (steps * .35)); under = h < lo; push = np.where(under, lo - h, (lo - h) * cling * (t > .15))[:, None]; x = x + m * push; into = np.minimum((d * m).sum(1, keepdims=True), 0); d = norm(d - m * into * under[:, None]); X.append(x)
    X = np.stack(X, 1)
    if curl is not None:
        r, turns = [np.broadcast_to(np.asarray(a, float), n)[:, None] for a in curl]; T = norm(np.gradient(X, axis=1)); u = norm(np.cross(T, np.array([.31, .87, .38]))); v = np.cross(T, u); t = np.linspace(0, 1, steps + 1)[None]; f = 2 * np.pi * turns * t + rs.rand(n, 1) * 6.28; a = r * np.clip(t * 5, 0, 1); X = X + (u * np.cos(f)[..., None] + v * np.sin(f)[..., None]) * a[..., None]
    return X


def cards(p, S, X, wide, cols, rs, name='hair', roll=.35, bend=.65, tip=.55, shade=None, tall=.07, deep=.35, thick=.016, round_=None, fade=.020, cut=1.0):
    """Locks -> narrow strips facing out. [wide]: metres; [tip]: how much narrower they end; [thick]: how deep the hair is (for the light inside it); [round_]: a middle point: lit as one round thing."""
    n, m = X.shape[:2]; T = norm(np.gradient(X, axis=1)); h, N, i = S.near(X.reshape(-1, 3)); N = N.reshape(n, m, 3); h = h.reshape(n, m); A = norm(np.cross(T, N)); a = (rs.randn(n) * roll)[:, None, None]; B = np.cross(A, T); side = A * np.cos(a) + B * np.sin(a); face = norm(np.cross(side, T)); face *= np.sign((face * N).sum(2, keepdims=True))
    t = np.linspace(0, 1, m)[None, :, None]; w = np.broadcast_to(np.asarray(wide, float) * WIDE, n)[:, None, None] * (1 - t * (1 - tip)) * .5; V = np.stack([X - side * w, X + side * w], 2); out = N if round_ is None else norm(X - round_); nn = norm(face * (1 - bend) + out * bend); nn = np.stack([norm(nn - side * .35), norm(nn + side * .35)], 2)
    ln = np.linalg.norm(np.diff(X, axis=1), axis=2).sum(1); v0 = np.clip(1 - ln / tall, 0, .8); c = np.asarray(cols)[rs.randint(len(cols), size=n)]; fl = rs.rand(n) < .5; u0, u1 = (c + .02) / COLS, (c + .98) / COLS; u0, u1 = np.where(fl, u1, u0), np.where(fl, u0, u1); vv = (v0[:, None] + (cut - v0[:, None]) * np.linspace(0, 1, m)[None]) * (1 - STRIP); U = np.stack([np.stack([np.repeat(u0[:, None], m, 1), 1 - vv], 2), np.stack([np.repeat(u1[:, None], m, 1), 1 - vv], 2)], 2)
    lit = deep + (1 - deep) * smooth(h / thick + .25 * t[..., 0], .0, 1.0); own = np.clip((rs.rand(n) if shade is None else shade), 0, 1)[:, None]; C = np.stack([lit, np.repeat(own, m, 1), np.clip(t[..., 0] * ln[:, None] / fade, 0, 1)], 2); C = np.stack([C, C], 2)
    idx = np.arange(n * m * 2).reshape(n, m, 2); q = np.stack([idx[:, :-1, 0], idx[:, 1:, 0], idx[:, 1:, 1], idx[:, :-1, 1]], -1).reshape(-1, 4); tri = np.concatenate([q[:, [0, 1, 2]], q[:, [0, 2, 3]]]); vs, ns, us, cs = V.reshape(-1, 3), nn.reshape(-1, 3), U.reshape(-1, 2), C.reshape(-1, 3)
    # the strip's front is where its light is
    g = np.cross(vs[tri[:, 1]] - vs[tri[:, 0]], vs[tri[:, 2]] - vs[tri[:, 0]]); f = (g * ns[tri[:, 0]]).sum(1) < 0; tri[f] = tri[f][:, ::-1]; order = np.argsort(np.concatenate([np.repeat(h.mean(1), m - 1)] * 2), kind='stable'); tri = tri[order]          # the deepest first
    return add(p, name, vs, tri, us[tri], ns, cs)
def add(p, name, v, tri, uv, nrm, col, weights='head'):
    o = K.build(p.kind)['order']; W = np.zeros((len(v), len(o)), np.float32); W[:, o.index('Head')] = 1; q = Piece(name, v, v - p.J['Head'] + K.build('men')['J']['Head'], W, tri, uv, nrm=nrm); q.vcol, q.style, q.style_cover, q.occ, q.tint, q.gloss = col.astype(np.float32), 'strands', None, 0, (1, 1, 1), .4; p.hair.append(q); return q
def falls(p, q, a=.02, b=.30):
    """Long hair: what hangs below the jaw goes with the neck and the back."""
    o = K.build(p.kind)['order']; y = q.v[:, 1] - p.J['Head'][1]; k, l = smooth(-y, a, a + .12), smooth(-y, a + .12, b); q.W[:] = 0; q.W[:, o.index('Head')] = 1 - k; q.W[:, o.index('Neck')] = k * (1 - l); q.W[:, o.index('Chest')] = k * l; return q


def lashes(p, k=1.0, lower=True, col=(.05, .045, .04), layers=3):
    """The scan's strips at the lids, the hairs drawn on them; [k]: how long."""
    d = faces.pack(); a0 = 25351; Q, UQ = d['q'][25304:25844], d['uq'][25304:25844]
    for e in range(2):
        for s in range(6 if lower else 3):
            f = slice(e * 270 + s * 45, e * 270 + s * 45 + 45)
    t, u = d['tt']['lash'], d['vt'][d['ut']['lash']].astype(float); from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components as cc; r = t - t.min(); n = r.max() + 1; _, lab = cc(coo_matrix((np.ones(len(r) * 2), (np.r_[r[:, 0], r[:, 1]], np.r_[r[:, 1], r[:, 2]])), (n, n)), directed=False); v = p.face[t.min():t.min() + n].copy(); ids = np.unique(lab); tops = []
    ys = {i: v[lab == i][:, 1].mean() for i in ids}; UV = np.zeros_like(u)
    for sg in (1, -1):
        c, R = p.balls[sg]; mine = [i for i in ids if v[lab == i][:, 0].mean() * sg > 0]; up = sorted(mine, key=lambda i: -ys[i]); tops += up[:layers]
        for j, i in enumerate(up):
            m = lab[r[:, 0]] == i; w = u[m].reshape(-1, 2); w = (w - w.min(0)) / np.ptp(w, axis=0); vi = r[m].ravel(); far = np.linalg.norm(v[vi] - c, axis=1); root = far[w[:, 1] < .1].mean() < far[w[:, 1] > .9].mean(); y = w[:, 1] if root else 1 - w[:, 1]; x = w[:, 0]; out = np.abs(v[vi][:, 0]); x = x if np.corrcoef(x, out)[0, 1] > 0 else 1 - x       # x: from the nose outwards; y: from the root out
            UV[m] = np.stack([(j + .01 + .98 * x) / 6, (1 - y) * (STRIP * .97)], 1).reshape(-1, 3, 2); kk = k * (1 if j < 3 else .75)
            # shorter: towards the roots
            I = np.nonzero(lab == i)[0]; yy = np.zeros(n); yy[vi] = y; xx = np.zeros(n); xx[vi] = x; g = np.round(xx[I], 3); base = {q: v[I[g == q][np.argmin(yy[I[g == q]])]].copy() for q in np.unique(g)}; b = np.array([base[q] for q in g]); v[I] = b + (v[I] - b) * kk
    keep = np.ones(len(r), bool) if lower else np.isin(lab[r[:, 0]], tops); nn = normals(v, r); nn = norm(nn + np.array([0, .2, .6])); q = add(p, 'lash', v, r[keep], UV[keep], nn, np.tile(np.array([[.55, .2, .0]], np.float32), (n, 1))); q.tint = col; return q


# --- the cuts ---------------------------------------------------------------------------------------------------------
def crown(p, x=.010, y=.168, z=-.040): return p.face[:faces.SKIN][np.argmin(np.linalg.norm(p.fcanon[:faces.SKIN] - K.build('men')['J']['Head'] - [x, y, z], axis=1))]
def whorl(p, turn=.35, front=0.0, side=0.0, down=0.0, at=(.010, .168, -.040), part=None, back=0.0):
    """The way hair grows: outwards from the crown, turning a little; [front], [side], [down]: how much it is combed so."""
    c = crown(p, *at)
    def f(canon, x, t):
        a, y, q = polar(canon); z = smooth(y, .085, .120)[:, None]; d = x - c; r = np.linalg.norm(d, axis=1, keepdims=True); h = np.sin(canon[:, :1] * 911 + canon[:, 2:] * 677) * 9; near = np.exp(-(r / .016) ** 2); d = d / np.maximum(r, 1e-4) * (1 - near) + np.concatenate([np.cos(h), h * 0, np.sin(h) + .4], 1) * near; up = norm(x - (p.J['Head'] + [0, .07, .01]))
        if part is not None: sg = np.where(q[:, 0] > part, 1.0, -1.0); m = np.stack([sg, -.15 + 0 * a, -back + 0 * a], 1); f_ = (z[:, 0] * smooth(q[:, 2], -.075, -.035))[:, None]; d = norm(d * (1 - f_) + m * f_)
        elif back: m = np.stack([side + 0 * a, .25 + 0 * a, -1.0 + 0 * a], 1); f_ = (z[:, 0] * smooth(q[:, 2], -.075, -.030))[:, None] * back; d = norm(d * (1 - f_) + m * f_)
        s = np.cross(up, d); k = turn * np.exp(-(r / .05) ** 2) + turn * .25; return norm(d + s * k + np.array([side * (part is None and not back), -down, front]) * z + np.stack([0 * a, -.9 + 0 * a, -.45 * (1 - smooth(.095 - y, 0, .03) * smooth(a, .85, 1.05) * (1 - smooth(a, 1.75, 2.05)))], 1) * (1 - z) * smooth(a, .35, .8)[:, None] + np.array([0, -.5, 0]) * (1 - z) * smooth(a, 1.6, 2.2)[:, None])
    return f
def lay(p, S, rs, n, dens, length, way, wide=.0075, cols=DENSE, lift=.25, layer=(.001, .008), name='hair', steps=6, deep=.35, thick=.014, shade=None, roll=.35, tall=.07, tip=.55, bend=.65, **k):
    """[n] locks sown by [dens](canon); [length](canon), [lift], [layer] may each be a number, a pair (from, to) or a function of the canon points."""
    share = (S.ar * np.maximum(dens(S.c[S.t].mean(1)), 0)).sum() / max((S.ar * np.maximum(p.rooted(S.c[S.t].mean(1)), 0)).sum(), 1e-9)
    if share < .004: return None
    P, N, C = S.sample(n, rs, dens); g = lambda x: x(C) if callable(x) else rs.uniform(x[0], x[1], n) if isinstance(x, tuple) else x; X = grow(p, S, P, N, C, g(length), way, g(lift), g(layer), steps=steps, rs=rs, **{a: g(b) if a == 'fall' else b for a, b in k.items()}); q = cards(p, S, X, g(wide), cols, rs, name=name, roll=roll, deep=deep, thick=thick, shade=None if shade is None else shade(C, rs), tall=tall, tip=tip, bend=bend); return q


def crop(p, col='#1a1614', top=.046, side=.013, fringe=.040, sweep=.35, mess=.18, seed=1, high=0.0, n=1.0, thin=None, line=None, lift=.42, flat_=0.0, under=None, part=None, back=0.0, front=.55, gloss=.4, edge=1.0):
    """A man's short cut: longer on top, falling forward over the brow and a little to one side, close at the sides and the nape."""
    rs = np.random.RandomState(seed); S = Scalp(p); p.rooted = d0 = rooted(line, high, thin=thin, seed=seed); d1 = lambda C: d0(C) * (d0(C) > .30); d = d1 if under is None else (lambda C: d1(C) * (1 - smooth(C[:, 1], under - .004, under + .004))); rnd = lambda k, C, a, b: np.random.RandomState(seed + k).uniform(a, b, len(C))
    def zone(C): a, y, q = polar(C); return smooth(y, .080, .118) * np.clip(1 - .35 * smooth(a, 2.2, 3.0), 0, 1), a, y, q
    def long_(C): z, a, y, q = zone(C); f = np.exp(-(a / .75) ** 2) * smooth(y, .10, .13); L = side + (top - side) * z ** 1.2; nape = smooth(-y, -.04, .045); return np.maximum(L * (1 - .55 * nape * (1 - z)) + (fringe - top) * f * z, .005) * rnd(1, C, .80, 1.12)
    way = whorl(p, .35, front if part is None and not back else 0.0, sweep, .10 if part is None and not back else 0.0, part=part, back=back); up = lambda C: .08 + (lift - .08) * zone(C)[0] ** 2 * rnd(2, C, .5, 1.2); rest = lambda a, b: (lambda C: rnd(3, C, a, b) * (.30 + .70 * zone(C)[0]) * (1 - flat_)); Z = lambda C: zone(C)[0]
    q = [lay(p, S, rs, int(1000 * n), lambda C: d(C) * (1 - .8 * Z(C)), long_, way, (.0060, .0085), DENSE, up, rest(.0003, .0020), steps=2, tall=.040, deep=.80, wild=mess * 1.2, fall=.10, thick=.012, roll=.25, tip=.9),        # the sides
         lay(p, S, rs, int(900 * n), lambda C: d(C) * (1 - .8 * Z(C)), long_, way, (.0055, .0085), LOOSE + LOOSE + DENSE[:1], up, rest(.0012, .0050), steps=2, tall=.036, deep=.85, wild=mess * 2.0, fall=.10, thick=.012, roll=.4, tip=.9),
         lay(p, S, rs, int(480 * n), lambda C: d(C) * Z(C) ** .5, long_, way, .0115, DENSE, .06, rest(.0008, .0035), steps=5, deep=.30, wild=mess, fall=.15, thick=.018),                                      # the top, from below
         lay(p, S, rs, int(420 * n), lambda C: d(C) * Z(C), long_, way, .0085, DENSE, up, rest(.004, .012), steps=6, deep=.28, wild=mess * 1.2, fall=.45, thick=.018),
         lay(p, S, rs, int(300 * n), lambda C: d(C) * Z(C), lambda C: long_(C) * 1.08, way, .0075, DENSE + LOOSE, up, rest(.007, .014), steps=7, deep=.45, wild=mess * 1.5, fall=.55, thick=.018),
         lay(p, S, rs, int(170 * n), lambda C: d(C) * (.25 + Z(C)), lambda C: long_(C) * 1.12, way, .0090, FEW, up, rest(.008, .018), steps=7, deep=.7, wild=mess * 2.2, fall=.35, thick=.018),
         lay(p, S, rs, int(300 * n * edge), lambda C: d(C) * (1 - smooth(d(C), .75, 1.0)), lambda C: np.maximum(long_(C) * .5, .006), way, .0080 / WIDE, LOOSE + FEW, .14, (.0003, .0014), steps=2, tall=.022, deep=.6, wild=mess, thick=.010)]   # the edge: fine short hair over the line
    if part is not None:          # rows of roots along the parting, both sides of it
        J1 = K.build('men')['J']['Head']; along = lambda C: d(C) * np.exp(-(((C - J1)[:, 0] - part) / .0045) ** 2) * smooth((C - J1)[:, 2], -.045, -.02) * smooth(C[:, 1] - J1[1], .095, .11)
        q += [lay(p, S, rs, int(190 * n ** .5), along, long_, way, .0075, DENSE, .05, (.0008, .0030), steps=5, deep=.5, wild=mess * .7, fall=.12, thick=.014), lay(p, S, rs, int(120 * n ** .5), along, long_, way, .0065, LOOSE + DENSE, .10, (.003, .008), steps=6, deep=.5, wild=mess, fall=.2, thick=.014)]
    at = K.build('men')['J']['Head'] + [.010, .168, -.040]; near = lambda C: np.exp(-(np.linalg.norm(C - at, axis=1) / .030) ** 2) * d(C); q.append(lay(p, S, rs, 150, near, (.028, .042), way, .0105, DENSE, (.05, .16), (.002, .012), steps=5, deep=.5, wild=mess * 1.5, fall=.1, thick=.016))
    finish(q, col, (2, 3), gloss); return S
def finish(q, col, occ=(), gloss=None):
    for k, x in enumerate(q):
        if x is None: continue
        x.occ = 1 if k in occ else 0; x.tint = tuple(rgb(col))
        if gloss is not None: x.gloss = gloss


def drawn_back(p, col='#1c1513', tie=(.0, .098, -.094), tail=.24, seed=1, high=0.0, band='#1d1b22', bun=False, wisps=1.0, n=1.0, line=None, under=None, loose=0.0):
    """Long hair combed back from the face to a band at the back of the head: a tail falling from it, or a knot; a few hairs that got away."""
    rs = np.random.RandomState(seed); S = Scalp(p); p.rooted = d = rooted(np.array(LINE) + [0, 0, 0, .002, .006, .012, .022, .034, .034, .006, .004, .004, .004, 0, 0] if line is None else line, high, seed=seed, soft=.014); d0 = d; d = d0 if under is None else (lambda C: d0(C) * (1 - smooth(C[:, 1], under - .004, under + .004))); p.combed = lambda C: 1.35 - 1.0 * smooth(polar(C)[0], .5, 1.5); J0 = K.build('men')['J']['Head']; T0 = crown(p, *tie); m = S.near(T0[None])[1][0]; T = T0 + m * .010; r = lambda k, C, a, b: np.random.RandomState(seed + k).uniform(a, b, len(C)); far = lambda x: np.linalg.norm(x - T, axis=1)
    def to(canon, x, t):
        v = T - x; l = np.linalg.norm(v, axis=1, keepdims=True); a, y, _ = polar(canon); up = np.array([0, 1.0, 0]) * (.08 * smooth(l, .05, .14) + 1.3 * (smooth(.088 - y, 0, .035) * smooth(a, .8, 1.15) * (1 - smooth(a, 1.75, 2.1)))[:, None]); return norm(v / np.maximum(l, 1e-4) + up)
    L = lambda C, k=1.0: None; q = []
    def comb(cnt, lay_, wide, cols, dens, name='hair', short=1.0, steps=9, deep=.35, wild=.05, thick=.011):
        P, N, C = S.sample(cnt, rs, dens); q.append(cards(p, S, grow(p, S, P, N, C, np.maximum(far(P) * 1.10 * short, .015), to, .10, rs.uniform(*lay_, cnt), steps=steps, rs=rs, wild=wild + loose * .25, hold=.45, cling=.85 * (1 - loose)), wide, cols, rs, name=name, roll=.10, deep=deep, thick=thick, tall=.13, tip=.45, bend=.8, fade=.012)); return q[-1]
    comb(int(330 * n), (.0006, .0025), .0100, DENSE, d, deep=.45, steps=7); comb(int(420 * n), (.0015, .0050), .0075, DENSE, d, deep=.55, steps=8); comb(int(330 * n), (.0030, .0052), .0060, DENSE[2:] + LOOSE, d, deep=.7, wild=.05, steps=8, short=.98); comb(int(260 * n), (.0045, .0066), .0085, FEW, d, deep=.85, wild=.07, steps=8, short=.98)
    edge = lambda C: d(C) * (1 - smooth(d(C), .75, 1.0)) * (polar(C)[0] < 2.6); comb(int(520 * n ** .6), (.0003, .0014), .0058 / WIDE, LOOSE, edge, short=.40, steps=4, deep=.75, wild=.07); comb(int(240 * n ** .6), (.0004, .0020), .0080 / WIDE, FEW, edge, short=.35, steps=4, deep=.75, wild=.12)
    back = norm(m + np.array([0, -.15, 0])); k = int(150 * n)
    if not bun:
        a = rs.rand(k) * 6.28; rr = np.sqrt(rs.rand(k)) * .0085; e1 = norm(np.cross(back, [0, 1.0, 0])); e2 = np.cross(e1, back); R = T + (e1 * np.cos(a)[:, None] + e2 * np.sin(a)[:, None]) * rr[:, None]; X = [R]; dr = norm(back + (e1 * np.cos(a)[:, None] + e2 * np.sin(a)[:, None]) * (rr / .0085 * .42)[:, None] + rs.randn(k, 3) * .06); ln = tail * rs.uniform(.72, 1.05, k); st = 12; x = R; sway = rs.randn(k, 3) * .05
        for i in range(st):
            t = (i + 1) / st; dr = norm(dr * .72 + np.array([0, -1.0, -.03]) * (.18 + .5 * t) + sway); x = x + dr * (ln / st)[:, None]; h, mm, _ = S.near(x); lo = .006 + .012 * rs.rand(k); x = x + mm * np.where(h < lo, lo - h, 0)[:, None]; X.append(x)
        X = np.stack(X, 1); h_ = int(110 * n); tl = cards(p, S, X[:h_], .0135, DENSE, rs, 'tail', roll=.9, deep=.50, thick=.045, tall=tail * 1.02, tip=.55, bend=.45, round_=None); t2 = cards(p, S, X[h_:], .011, LOOSE + FEW, rs, 'tail', roll=1.2, deep=.8, thick=.045, tall=tail * 1.02, tip=.7, bend=.45); [falls(p, z, .02, .26) for z in (tl, t2)]; q += [tl, t2]
    else:
        c = T + back * .016 * bun; k = int(210 * n); ax = back; e1 = norm(np.cross(ax, [0, 1.0, 0])); e2 = np.cross(e1, ax); t = np.linspace(0, 1, 9)[None]; a = rs.rand(k, 1) * 6.28 + t * rs.uniform(2.0, 4.4, (k, 1)); u = rs.uniform(-1, 1, (k, 1)) + .3 * (t - .5); R = .0195 * bun; rad = R * np.sqrt(np.clip(1 - (u * .85) ** 2, .05, 1)) * rs.uniform(.80, 1.03, (k, 1)); X = c + (e1 * np.cos(a)[..., None] + e2 * np.sin(a)[..., None]) * rad[..., None] + ax * (u * R * .80)[..., None]; q.append(cards(p, S, X, .0115, DENSE + LOOSE[:1], rs, 'bun', roll=.15, deep=.6, thick=.02, tall=.085, tip=.8, bend=.9, round_=c)); q[-1].vcol[:, 0] = .85; q[-1].vcol[:, 2] = np.maximum(q[-1].vcol[:, 2], .5)
    if wisps:
        w = lambda C: d(C) * (1 - smooth(d(C), .80, 1.0)) * np.exp(-((polar(C)[0] - .95) / .38) ** 2); P, N, C = S.sample(int(22 * wisps), rs, w); X = grow(p, S, P, N, C, rs.uniform(.030, .085, len(P)), lambda c, x, t: norm(np.stack([np.sign(x[:, 0]) * .25, -np.ones(len(x)), .15 * np.ones(len(x))], 1)), .30, rs.uniform(.003, .010, len(P)), steps=9, rs=rs, wild=.30, fall=.4); q.append(cards(p, S, X, (.0055), FEW, rs, 'wisps', roll=.5, deep=.5, shade=np.zeros(len(P)), thick=.01, tall=.10, tip=.7))
    finish(q, col, (0, 1)); import extras, paint
    for z in q: z.gloss = .6 if z.name == 'wisps' else .42
    e1 = norm(np.cross(back, [0, 1.0, 0])); e2 = np.cross(e1, back); a = np.linspace(0, 2 * np.pi, 16, endpoint=False)
    if band and not bun: extras.tube(p, 'band_', [T + back * .002 + (e1 * math.cos(x) + e2 * math.sin(x)) * .0105 for x in a], .0030, paint.flat(band, .8, .4), 6, extras.one(p, 'Head', 6 * 17), dens=.5)
    return S


def curls(p, col='#d8d5cf', thick=.021, seed=1, high=0.0, n=1.0, thin=None, size=.0052, long=.046, line=None, turns=(1.0, 1.7)):
    """A set perm, as every auntie has it: curl beside curl over the whole head, off the neck and the ears, the light in the outer ones."""
    rs = np.random.RandomState(seed); S = Scalp(p); ln = np.array(LINE) + [0, 0, 0, 0, 0, 0, .012, .034, .040, .010, .004, .006, .018, .020, .014]; p.rooted = d = rooted(ln if line is None else line, high, thin=thin, seed=seed); q = []; ctr = p.J['Head'] + [0, .075, -.012]
    low = lambda C: 1 - .55 * smooth(-polar(C)[1], -.09, .02)
    way = whorl(p, .8, .15, .1, .05)
    def set_(cnt, lay_, wide, cols, rad, steps, deep, lg=1.0, wild=.35, roll=.5):
        P, N, C = S.sample(cnt, rs, lambda C: d(C)); k = low(C); X = grow(p, S, P, N, C, long * lg * rs.uniform(.75, 1.15, cnt) * (.5 + .5 * k), way, rs.uniform(.45, .85, cnt), rs.uniform(*lay_, cnt) * thick * k, steps=steps, rs=rs, wild=wild, hold=.6, curl=(size * rad * rs.uniform(.7, 1.25, cnt), rs.uniform(*turns, cnt) * rs.choice([-1, 1], cnt))); q.append(cards(p, S, X, wide, cols, rs, 'curls', roll=roll, deep=deep, thick=thick * 1.15, tall=.075, tip=.75, bend=.75))
    set_(int(260 * n), (.02, .35), .0100, DENSE, .8, 7, .45); set_(int(400 * n), (.30, .75), .0062, DENSE, .95, 11, .45); set_(int(480 * n), (.60, 1.0), .0048, DENSE[2:] + LOOSE, .95, 12, .60); set_(int(130 * n), (.75, 1.2), .0065, FEW, 1.3, 10, .8, 1.15, .6, .9); finish(q, col, (0, 1)); return S


def hang(p, col='#1d1815', to=-.075, fringe=None, part=.012, seed=1, high=0.0, n=1.0, wild=.05, wave=0.0, line=None, under=None, streak=None, gloss=.3, turn_in=.4, layers=0.0, volume=1.0, lank=0.0):
    """Hair worn down: from the parting (canon x) over the sides and the back, cut at [to] (metres from the head's joint); [fringe]: a fringe down to that height; [layers]: how unevenly it is cut."""
    rs = np.random.RandomState(seed); S = Scalp(p); L0 = np.array(LINE) + [0, 0, 0, .002, .006, .012, .020, .030, .030, .004, .004, .004, .004, 0, 0]; p.rooted = d0 = rooted(L0 if line is None else line, high, seed=seed, soft=.012); d = d0 if under is None else (lambda C: d0(C) * (1 - smooth(C[:, 1], under - .004, under + .004))); J0 = K.build('men')['J']['Head']; J = p.J['Head']; a0, b0 = np.array([part, .124, .080]), np.array([.006, .172, -.045]); p.combed = lambda C: -.9 + .4 * smooth(polar(C)[0], .4, 1.2)
    def way(C, fr, side=None):
        q = C - J0; t = np.clip(((q - a0) @ (b0 - a0)) / ((b0 - a0) @ (b0 - a0)), 0, 1)[:, None]; e = q - (a0 + (b0 - a0) * t); e[:, 0] += np.where(np.abs(e[:, 0]) < .004, np.sign(q[:, 0] - part + 1e-6) * .004, 0); e[:, 0] = e[:, 0] if side is None else side * np.maximum(side * e[:, 0], .006); e[:, 2] = np.where(q[:, 2] > .02, np.minimum(e[:, 2], -.15 * np.abs(e[:, 0])), e[:, 2]); e = norm(e * [1.3, .6, .8]); e = norm(e + np.array([0, -.35, -.10])); return np.where(fr[:, None], norm(np.stack([q[:, 0] * 3 + .12, 0 * q[:, 0] - .25, 0 * q[:, 0] + 1.0], 1)), e)
    front = lambda C: smooth(.72 - polar(C)[0], 0, .10) * smooth(polar(C)[1], .100, .112) * smooth((C - J0)[:, 2], .030, .045)
    def row(k, n_, tight):
        """Roots in rows: along the parting, both sides (k = 0), and along the hairline from the parting to the temples (k = 1)."""
        if k == 0: z = np.linspace(-.026, .100 if fringe is None else .040, n_ // 2) ; q = np.stack([np.full(len(z), part), np.interp(z, [-.06, -.02, .03, .06, .08, .10], [.170, .180, .178, .165, .148, .122]), z], 1); q = np.concatenate([q + [.0016, 0, 0], q - [.0016, 0, 0]])
        elif k == 2: a = rs.uniform(-np.pi, np.pi, n_); u = rs.uniform(.005, .018, n_); q = b0 + np.stack([np.sin(a) * u, 0 * a + .012, np.cos(a) * u], 1)
        elif k == 3: a = np.linspace(-.84, .84, n_); u = rs.uniform(0, .030, n_); y = np.interp(np.abs(a), AZ, LINE if line is None else line) + .003 + high; q = np.stack([np.sin(a) * (.078 - u * .3), y + u * .75, np.cos(a) * (.098 - u * .95)], 1)
        else: a = np.linspace(-1.15, 1.15, n_); a = a if fringe is None else a[np.abs(a) > .64]; y = np.interp(np.abs(a), AZ, LINE if line is None else line) + .0035 + high; q = np.stack([np.sin(a) * .075, y, np.cos(a) * .095], 1)
        q = q + rs.randn(len(q), 3) * tight; P, N, C = S.at(q); ok = d(C) > .2; sd = np.where(np.arange(len(q)) < len(q) // 2, 1.0, -1.0) if k == 0 else np.where((C - J0)[:, 0] > part, 1.0, -1.0); return P[ok], N[ok], C[ok], sd[ok]
    def make(cnt, lay_, wide, cols, deep, w=wild, roll=.12, st=15, dens=d, name='hair', bend=.75, tip=.75, rows=None):
        P, N, C, side = (*S.sample(cnt, rs, dens), None) if rows is None else row(rows, cnt, .0012); cnt = len(P)
        if cnt < 4: return None
        fr = np.zeros(cnt, bool) if fringe is None or rows == 0 else np.ones(cnt, bool) if rows == 3 else rs.rand(cnt) * .8 + .1 < front(C); rest = rs.uniform(*lay_, cnt) * volume; far = np.linalg.norm(P - J - [0, to, 0], axis=1); L = np.where(fr, .115, far * 1.35 + .05); sh = np.minimum(.165, L * .75); m0 = 10; x = P + N * .0003; X = [x]; q0 = np.array([.35, .6, .9, 1.0, 1.1, 1.15, 1.2, 1.2, 1.25, 1.25]) / 10; side = np.where((C - J0)[:, 0] > part, 1.0, -1.0) if side is None else side; dr = norm(tang(way(C, fr, side), N) + N * .10); sway = rs.randn(cnt, 3) * w
        for k in range(st):
            ds = (sh * q0[k] if k < m0 else (L - sh) / (st - m0))[:, None]; h, m, i = S.near(x); y = x[:, 1] - J[1]; g = np.where(fr, smooth(x[:, 2] - J[2], .088, .10) * .8, smooth(-y, -.055, .015))[:, None]; u = .55 - .38 * g * (~fr)[:, None]; dr = norm(dr * u + (tang(way(S.C[i], fr, side), m) * (1 - g) + np.array([0, -1.0, 0]) * g) * (1 - u) + sway * .4); x = x + dr * ds; h, m, i = S.near(x); y = x[:, 1] - J[1]; lo = rest * min(1, (k + 2) / 4) + np.where(y < -.03, .006 + .006 * smooth(-y, .05, .12), 0); up_ = h < lo; near = smooth(y, -.03, .03); mv = np.where(up_, lo - h, (lo - h) * .55 * near * (~fr)); x = x + m * np.clip(mv, -.02, .03)[:, None]
            want = np.interp(y, [.0, .03, .055, .078, .096, .112], [.071, .070, .066, .056, .034, .0]) + .004 * rs.rand(cnt); inn = (~fr) & (x[:, 2] - J[2] > .015) & (side * x[:, 0] < want); x = x.copy(); x[:, 0] += np.where(inn, side * (want - side * x[:, 0]) * .8, 0); zc = .052 + .05 * smooth(y, .05, .10); x[:, 2] -= np.where(~fr, np.maximum(x[:, 2] - J[2] - zc, 0) * .7 * (y < .10), 0)          # it stays out of the face
            h, m, i = S.near(x); x = x + m * np.where(inn, np.clip(lo - h, -.012, .02), 0)[:, None]; X.append(x)
        X = np.stack(X, 1); hh = np.stack([S.near(X[:, k])[0] for k in range(1, 11)], 1); yy = X[:, 1:11, 1] - J[1]; ok = (np.where(yy > -.03, hh, 0) < np.where(yy > .02, .020, .036) + .5 * rest[:, None]).all(1)
        if ok.sum() < 4: return None
        X, P, C, N, fr, L = X[ok], P[ok], C[ok], N[ok], fr[ok], L[ok]; cnt = len(X)          # (one that stands off is left out)
        Y = X[:, :, 1] - J[1]; cut = np.where(fr, 0 if fringe is None else fringe, to) + rs.randn(cnt) * .0022 + np.where(fr, .010 * np.clip(np.abs(P[:, 0]) / .05, 0, 1) ** 2 * -1, layers * rs.rand(cnt)); below = Y < cut[:, None]; below[:, 0] = False; j = np.where(below.any(1), below.argmax(1), st); y0, y1 = Y[np.arange(cnt), j - 1], Y[np.arange(cnt), j]; e = np.where(below.any(1), j - 1 + np.clip((y0 - cut) / np.maximum(y0 - y1, 1e-6), 0, 1), st); T = e[:, None] * np.linspace(0, 1, st + 1)[None]; i0 = np.minimum(T.astype(int), st - 1); f = (T - i0)[..., None]; r_ = np.arange(cnt)[:, None]; X = X[r_, i0] * (1 - f) + X[r_, i0 + 1] * f
        if turn_in and to > -.16: h, m, _ = S.near(X[:, -1]); k_ = np.linspace(0, 1, st + 1)[None, :, None] ** 5 * turn_in * .012; X = X - m[:, None] * k_ * (~fr)[:, None, None]
        if wave: t = np.linspace(0, 1, st + 1)[None]; s_ = norm(np.cross(np.gradient(X, axis=1), [0, 0, 1.0])); X = X + s_ * (np.sin(t * 15 + rs.rand(cnt, 1) * 1.6 + P[:, :1] * 60) * wave * smooth(t, .2, .7))[..., None]
        ln = np.linalg.norm(np.diff(X, axis=1), axis=2).sum(1); q = cards(p, S, X, wide, cols, rs, name, roll=roll, deep=deep, thick=.016, tall=max(.12, float(np.percentile(ln, 85))), tip=tip, bend=bend, fade=.007, cut=.84 if not layers else 1.0); q.root = C; q.st = st; q.gloss = gloss; return falls(p, q, .06, .24) if to < -.10 else q
    q = [make(int(240 * n), (.0008, .0035), .0125, DENSE, .45), make(int(320 * n), (.003, .0075), .0105, DENSE, .55), make(int(330 * n), (.0065, .0110), .0085, DENSE[2:] + LOOSE, .72, wild * 1.3), make(int(110 * n), (.009, .014), .0090, FEW, .88, wild * 2.0),
         make(int(150 * n), (.0004, .0014), .0065, LOOSE + FEW, .8, wild, dens=lambda C: d(C) * (1 - smooth(d(C), .75, 1.0))),
         make(int(150 * n ** .5), (.0008, .0022), .0075, DENSE, .55, wild * .5, rows=0), make(int(120 * n ** .5), (.0020, .0045), .0070, DENSE, .55, wild * .5, rows=0), make(int(110 * n ** .5), (.0040, .0070), .0065, DENSE[2:] + LOOSE, .6, wild, rows=0),
         make(int(90 * n ** .5), (.0006, .0020), .0070, DENSE, .55, wild * .5, rows=1), make(int(80 * n ** .5), (.0010, .0035), .0060, LOOSE + FEW, .7, wild, rows=1), make(int(60 * n ** .5), (.0008, .0040), .0080, DENSE, .55, wild * .5, rows=2)]
    if fringe is not None: q += [make(int(120 * n ** .5), (.0008, .0030), .0075, DENSE, .55, wild * .4, rows=3), make(int(110 * n ** .5), (.0025, .0060), .0065, DENSE[2:] + LOOSE, .65, wild * .8, rows=3)]
    q = [x for x in q if x is not None]
    finish(q, col, (0, 1), gloss)
    if streak:      # some locks dyed
        c, x0, x1 = streak
        for g in list(q[1:4]):
            m = (g.root[:, 0] > x0) & (g.root[:, 0] < x1) & (polar(g.root)[0] < 1.5); nv = (g.st + 1) * 2; keep = m[g.tri[:, 0] // nv]
            if keep.any(): h = g.copy(); h.vcol, h.style, h.style_cover, h.occ, h.gloss, h.tint = g.vcol, 'strands', None, 0, gloss, tuple(rgb(c)); h.tri, h.uv = g.tri[keep], g.uv[keep]; p.hair.append(h); g.tri, g.uv = g.tri[~keep], g.uv[~keep]
    return S


def beard(p, col='#dedad2', long=.030, seed=1, n=1.0, chin=1.0, lip=1.0, cheeks=.35):
    """A beard and a moustache: hair by the lock from the jaw, the chin and the upper lip."""
    rs = np.random.RandomState(seed + 9); S = Scalp(p); Z = faces.pack()['Z'][faces.L68]; J0 = K.build('men')['J']['Head']; mo, ch = Z[[48, 54]].mean(0), Z[8]
    def q_(C): return C - J0
    lo = lambda C: np.clip(chin * np.exp(-(q_(C)[:, 0] / .026) ** 2 - ((q_(C)[:, 1] - ch[1] - .004) / .017) ** 2) * 1.3 + cheeks * np.exp(-((np.abs(q_(C)[:, 0]) - .050) / .022) ** 2 - ((q_(C)[:, 1] + .052) / .026) ** 2), 0, 1) * (q_(C)[:, 2] > .0) * (q_(C)[:, 1] < mo[1] - .013)
    up = lambda C: lip * np.exp(-((np.abs(q_(C)[:, 0]) - .012) / .013) ** 2 - ((q_(C)[:, 1] - Z[51][1] - .0065) / .0045) ** 2) * (q_(C)[:, 2] > .08) * 1.2
    dn = lambda C, x, t: norm(np.stack([x[:, 0] * 2.0 * (1 - 2.2 * t), 0 * x[:, 0] - 1.0, 0 * x[:, 0] + .10], 1)); out = lambda C, x, t: norm(np.stack([np.sign(x[:, 0]) * (1.0 - .5 * t), 0 * x[:, 0] - .75 - .6 * t, 0 * x[:, 0] + .1], 1)); q = []
    for cnt, d_, w, L, wd, lay_, lift, cols in ((int(420 * n), lo, dn, (.6, 1.0), .0065, (.0010, .004), .35, DENSE), (int(260 * n), lo, dn, (.7, 1.15), .0060, (.003, .008), .45, LOOSE + FEW), (int(150 * n), up, out, (.35, .55), .0050, (.0008, .0026), .25, DENSE[2:] + LOOSE)):
        P, N, C = S.sample(cnt, rs, d_); near = .45 + .55 * np.exp(-(P[:, 0] / .028) ** 2) if d_ is lo else 1.0; X = grow(p, S, P, N, C, long * rs.uniform(*L, cnt) * near, w, lift, rs.uniform(*lay_, cnt), steps=5, rs=rs, wild=.22, fall=.5); q.append(cards(p, S, X, wd, cols, rs, 'beard', roll=.4, deep=.6, thick=.010, tall=max(.03, long * 1.3), tip=.6))
    finish(q, col); return S
