"""WP-221: what we make ourselves: aprons, waistcoats, coats' skirts, caps, glasses, things round the neck, slippers, boots, armour. Grids of points and shells of what is worn."""
import math, numpy as np
import human as H, skeleton as K
from person import *
from paint import *
from wardrobe import *


def bones(p): return K.build(p.kind)['order']
def one(p, bone, n): W = np.zeros((n, len(bones(p))), np.float32); W[:, bones(p).index(bone)] = 1; return W
SKIP = lambda head: ('mouth', 'low-poly', 'socket', 'plug', 'eyeL', 'eyeR', 'teeth', 'gums') + (() if head else ('head', 'nape', 'cap', 'rim', 'bow'))
def surfaces(p, head=True):
    """Everything worn and bare, to lay things on: a BVH, points and weights."""
    from mathutils.bvhtree import BVHTree
    V = [q.v for q in p.pieces if q.name not in SKIP(head)]; T = []; o = 0
    for q in p.pieces:
        if q.name in SKIP(head): continue
        T.append(q.tri + o); o += len(q.v)
    V.append(p.v); T.append(p.bt[(~p.hidden[p.bt].all(1) | (not head)) & (head | (p.canon[p.bt].mean(1)[:, 1] < p.J['Head'][1] - .035))] + o); W = np.concatenate([q.W for q in p.pieces if q.name not in SKIP(head)] + [p.W]); V = np.concatenate(V); T = np.concatenate(T); return BVHTree.FromPolygons(V.tolist(), T.tolist()), V, W
def near_weights(p, pts, V=None, W=None, k=6):
    if V is None: _, V, W = surfaces(p)
    d, i = cKDTree(V).query(pts, k); w = 1 / (d + .004); w /= w.sum(1, keepdims=True); o = (W[i] * w[:, :, None]).sum(1); return (o / o.sum(1, keepdims=True)).astype(np.float32)


def sheet(p, name, P, paint, bone=None, closed=False, dens=.8, flip=False, wrap=False, canon=None):
    """A grid of points P[i][j] as a surface; closed: j runs round. The picture's axes are metres along the grid."""
    P = np.asarray(P, float); n, m = P.shape[:2]; lu = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(np.concatenate([P, P[:, :1]], 1) if closed else P, axis=1), axis=2).mean(0))]); lv = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=2).mean(1))]); T, U = [], []
    for i in range(n - 1):
        for j in range(m if closed else m - 1):
            a, b, c, d = i * m + j, i * m + (j + 1) % m, (i + 1) * m + (j + 1) % m, (i + 1) * m + j; ua, ub, va, vb = lu[j], lu[j + 1], lv[i], lv[i + 1]; q = [(a, (ua, va)), (b, (ub, va)), (c, (ub, vb)), (d, (ua, vb))]
            for t in ((0, 1, 2), (0, 2, 3)): t = t[::-1] if flip else t; T.append([q[x][0] for x in t]); U.append([q[x][1] for x in t])
    v = P.reshape(-1, 3); T, U = np.array(T), np.array(U); ar = np.linalg.norm(np.cross(v[T[:, 1]] - v[T[:, 0]], v[T[:, 2]] - v[T[:, 0]]), axis=1) > 1e-10; T, U = T[ar], U[ar]; W = one(p, bone, len(v)) if isinstance(bone, str) else near_weights(p, v) if bone is None else bone; q = Piece(name, v, v if canon is None else canon, W, T, U, paint, dens); q.made = True; p.pieces.append(q); return q


def tube(p, name, pts, r, paint, m=8, bone=None, closed=True, dens=.8, flat_=1.0, lay=False):
    """A cord along [pts]; [lay]: a ribbon lying flat on what is there, [flat_] as thick as wide."""
    pts = np.asarray(pts, float); n = len(pts); t = norm(np.roll(pts, -1, 0) - np.roll(pts, 1, 0)) if closed else norm(np.gradient(pts, axis=0)); up = np.array([0, 1.0, 0]) if np.abs(t[:, 1]).mean() < .8 else np.array([0, 0, 1.0]); s = norm(np.cross(t, up)); u = np.cross(s, t); r = np.broadcast_to(r, n); a = np.arange(m) * 2 * np.pi / m
    if lay: tr = surfaces(p, False)[0]; u = np.array([tr.find_nearest(list(q))[1] for q in pts]); u = norm(np.roll(u, 1, 0) + 2 * u + np.roll(u, -1, 0)); s = norm(np.cross(t, u)); u = np.cross(s, t) * flat_; fl = 1.0
    else: fl = flat_
    P = np.array([[pts[i] + r[i] * (math.cos(x) * s[i] * fl + math.sin(x) * u[i]) for x in a] for i in range(n)]); P = np.concatenate([P, P[:1]]) if closed else P; W = near_weights(p, np.repeat(np.concatenate([pts, pts[:1]]) if closed else pts, m, 0)) if bone is None else bone; return sheet(p, name, P, paint, W, True, dens, True)




def over_shoulders(p, front, back=1.53, x0=.074, x1=None, out=.003, n=26, sharp=1.0, only=None):
    """Points of a cord or a strap: from ([x1], [front]) on the chest up, over the shoulder at [x0] by the neck, down to the middle of the back at [back], and the other side the same: a closed line lying on what is there."""
    tree, V, W = surfaces(p, False); x1 = 0 if x1 is None else x1; top = p.J['UpperArm.L'][1] + .3
    def ray(o, d): h = tree.ray_cast(list(o), list(d)); return np.array(h[0]) + np.array(h[1]) * out if h[0] is not None else None
    ys = ray((x0, top + .1, p.J['Neck'][2] + .01), (0, -1, 0)); crest = ys[1]; L = []
    for k in np.linspace(0, 1, n):   # up the front
        y = front + (crest - .012 - front) * k; x = x1 + (x0 - x1) * min(1, k * 1.25) ** (.8 / sharp); q = ray((max(x, .008), y, .8), (0, 0, -1)); q = L[-1] + [0, y - L[-1][1], 0] if L and (q is None or abs(q[2] - L[-1][2]) > .04) else q; q[0] = x; L.append(q)
    z0, z1 = L[-1][2], None; B = []
    for k in np.linspace(0, 1, n // 2):   # the back, from the middle up
        y = back + (crest - .012 - back) * k; x = x0 * min(1, k * 1.6) ** .6; q = ray((x, y, -.6), (0, 0, 1)); B.append(q if q is not None else B[-1])
    z1 = B[-1][2]; O = [ray((x0, top + .1, z), (0, -1, 0)) for z in np.linspace(z0 - .006, z1 + .006, 7)]; side_ = np.array(L + [q for q in O if q is not None] + B[::-1]); d = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(side_, axis=0), axis=1))]); t = np.linspace(0, d[-1], 30); side_ = np.stack([np.interp(t, d, side_[:, i]) for i in range(3)], 1)
    for _ in range(2): side_[1:-1] = (side_[:-2] + 2 * side_[1:-1] + side_[2:]) / 4
    m = side_[::-1] * [-1, 1, 1]; return np.concatenate([side_, m[1:]] if x1 > .001 else [side_, m[1:-1]])
def neck_base(p, front=1.505, back=1.578, lift=0.0, out=.003, n=40):
    """Where the neck leaves the shoulders, all round."""
    from mathutils.bvhtree import BVHTree
    t = BVHTree.FromPolygons(p.v.tolist(), p.bt.tolist()); zc = p.J['Neck'][2] - .002; o = []
    for i in range(n):
        a = 2 * math.pi * i / n; y = back + (front - back) * (1 + math.cos(a)) / 2 + lift; d = np.array([math.sin(a), 0, math.cos(a)]); r = np.nan
        for dy in (0, .01, .02, .03, .045):
            h = t.ray_cast([0, y + dy, zc], d.tolist())
            if h[0] is not None and h[3] < .095: r = h[3]; break
        o.append(r)
    o = np.array(o); ok = ~np.isnan(o); o[~ok] = np.interp(np.nonzero(~ok)[0], np.nonzero(ok)[0], o[ok], period=n)
    for _ in range(3): o = (np.roll(o, 1) + 2 * o + np.roll(o, -1)) / 4
    a = 2 * np.pi * np.arange(n) / n; o = o + out; return np.stack([np.sin(a) * o, back + (front - back) * (1 + np.cos(a)) / 2 + lift, zc + np.cos(a) * o], 1)
def under(p, g, f, m=.03):
    """Takes from [g] what something else covers: triangles with f(canon) > m at every corner."""
    c = g.canon; k = ((f(c) > m) & ~((c[:, 1] > 1.44) & (np.hypot(c[:, 0], c[:, 2] - p.J['Neck'][2]) < .155)))[g.tri].all(1);   # (not about the neck, where one looks in)
    g.take(~k) if k.any() else None; return g
def subdivide(p):
    e = {}; V, C, W, N = [list(x) for x in (p.v, p.canon, p.W, p.nrm)]
    def mid(a, b):
        k = (min(a, b), max(a, b))
        if k not in e: e[k] = len(V); [l.append((l[a] + l[b]) / 2) for l in (V, C, W, N)]
        return e[k]
    T, U = [], []
    for t, u in zip(p.tri, p.uv):
        a, b, c = t; ab, bc, ca = mid(a, b), mid(b, c), mid(c, a); q, r, s_ = (u[0] + u[1]) / 2, (u[1] + u[2]) / 2, (u[2] + u[0]) / 2; T += [[a, ab, ca], [ab, b, bc], [ca, bc, c], [ab, bc, ca]]; U += [[u[0], q, s_], [q, u[1], r], [s_, r, u[2]], [q, r, s_]]
    p.v, p.canon, p.W, p.nrm, p.tri, p.uv = np.array(V), np.array(C), np.array(W, np.float32), norm(np.array(N)), np.array(T), np.array(U); return p
def beads(h, gap=.0125, rough=.35, gloss=.35):
    def f(c): s = np.abs(np.sin(c.uv[:, 1] / gap * np.pi)); c.rough[:] = rough; c.height = s * .003; return shade(c, np.tile(rgb(h), (c.n, 1)) * (.45 + .65 * s)[:, None])
    return f
def emblem(yc, R, gold):
    """A cap badge: a star in a wreath, struck in brass, dark enamel between."""
    def f(c):
        x, y = c.P[:, 0] / R, (c.P[:, 1] - yc) / (R * 1.12); r = np.hypot(x, y); an = np.arctan2(x, y); k = np.abs((an / (2 * np.pi / 5) + .5) % 1 - .5) * 2 * np.pi / 5; a, b, w = .66, .27, np.pi / 5; e = a * b * np.sin(w) / (b * np.sin(w - k) + a * np.sin(k)) - r; star = smooth(e, -.015, .02); up = np.clip(e / .30, 0, 1) * star + .22 * star * np.exp(-(k * r / .05) ** 2)
        leaf = np.clip(np.sin(np.abs(an) * 13 + (r - .86) * 22) * .5 + .5, 0, 1) * smooth(r, .72, .76) * (1 - smooth(r, .96, 1.0)); rim_ = np.exp(-((r - .985) / .035) ** 2) + .8 * np.exp(-((r - .715) / .02) ** 2); g = np.clip(star + smooth(leaf, .25, .5) + rim_, 0, 1); h = .0011 * up + .0006 * leaf + .0006 * rim_
        c.height = blur(c, h, .25); col = rgb('#141a28')[None] * (1 - g[:, None]) + rgb(gold)[None] * (.62 + .55 * np.clip(up + leaf * .8 + rim_ * .7, 0, 1))[:, None] * g[:, None]; c.rough[:] = .42 - .14 * g; return shade(c, col.astype(np.float32), .4, .4)
    return f
def metal(h, rough=.32): return lambda c: (c.rough.__setitem__(slice(None), rough), shade(c, np.tile(rgb(h), (c.n, 1)) * (.86 + .22 * cloud(c, .01, 3) + .25 * np.clip(c.N[:, 1:2].ravel(), 0, 1))[:, None]))[1]


# --- shells of what is worn -------------------------------------------------------------------------------------------
def over(p, g, name, f, paint, off=.008, turn=.008, smooth_=3, budget=900, dens=.95):
    """A copy of piece [g] where f(canon) > 0, lifted off it."""
    d = f(g.canon)
    if name in ('waistcoat', 'coat', 'sash'):   # a collar stays the shirt's: what lies over the shirt begins at its edge
        c = g.canon; r = np.hypot(c[:, 0], c[:, 2] - p.J['Neck'][2]); I = islands(g); col = np.zeros(len(g.tri), bool)
        for k in np.unique(I): v = np.unique(g.tri[I == k]); col |= (I == k) & (c[v, 1].min() > 1.485) & (r[v].max() < .135) & (len(v) > 20)
        if col.any(): only = np.ones(len(c), bool); only[g.tri[~col]] = False; d = np.where(only, -1.0, np.minimum(d, np.where(c[:, 1] > 1.45, r - .108, .05)))
    q = clip(g, d); q.name, q.paint, q.dens, q.budget, q.src = name, paint, dens, budget, {}; loosen(q, off, smooth_); rim(q, turn); p.pieces.append(q); return q
def waistcoat(p, g, paint, open_=.030, off=.014, neck=1.50, low=1.0, deep=1.36, budget=1300):
    """Sleeveless, open in front: the Temple Watch's, a fisherman's, a road worker's."""
    ax = p.J['UpperArm.L'][0]; o = K.build(p.kind)['order']; on = g.W[:, [i for i, n in enumerate(o) if 'Arm' in n]].sum(1)   # (below the armhole the side is whole, the sleeve left out)
    def f(c):
        x, y, z = np.abs(c[:, 0]), c[:, 1], c[:, 2]; fr = z > .075; v = open_ + np.clip(y - deep, 0, .3) * min(.62, .087 / (1.50 - deep)); arm = ax - .022 - x; k = np.clip((1.40 - y) / .05, 0, 1); arm = np.maximum(arm, arm * (1 - k) + np.minimum(ax + .06 - x, (.30 - on) * .14) * k); a = np.minimum(arm, y - low); top = .10 - np.clip(1.62 - y, 0, 1) * 0 ; return np.minimum(a, np.where(fr, x - v, .05))
    q = over(p, g, 'waistcoat', f, paint, off, .009, 4, budget); k = smooth(q.canon[:, 1], 1.35, 1.43); q.v = q.v - q.nrm * (max(off - .0045, 0) * k)[:, None]; under(p, g, f, .075); return q          # (it lies on the shoulders)
def even(q, n=10):
    """Open edges run even: every point of an edge between its two neighbours, so a corner is round and no tooth stands out."""
    key = np.round(q.canon * 1e5).astype(np.int64); _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True); inv = inv.ravel(); fi, co = border(q); a, b = inv[q.tri[fi, co]], inv[q.tri[fi, (co + 1) % 3]]; m = len(first); v = q.v[first].copy(); cnt = np.bincount(np.concatenate([a, b]), minlength=m); ok = cnt == 2
    for _ in range(n):
        s = np.stack([np.bincount(np.concatenate([a, b]), np.concatenate([v[b, c], v[a, c]]), m) for c in range(3)], 1); v[ok] = v[ok] * .4 + s[ok] / 2 * .6
    d = (v - q.v[first])[inv]; q.v = q.v + d; q.nrm = normals(q.v, q.tri); return q


def skirt_of(p, name, f, paint, off=.0, squeeze=1.0, budget=900, length=None, top=1.15, dens=.85, turn=.008, waves=0.0, n=0, join=None):
    """From the base mesh's long skirt: where f(canon) > 0; [squeeze]: narrower below the waist; [waves]: folds that hang."""
    vt, q, uq, g = H.base()[1:]; m = g == 'helper-skirt'; t, ut = tris(q[m], uq[m]); used, inv = np.unique(t, return_inverse=True); v = p.v[used].copy(); c = p.canon[used].copy(); W = p.W[used].copy(); zc = p.J['UpperLeg.L'][2] + .02
    a = np.arctan2(c[:, 0], c[:, 2] - zc); k = np.clip((1.02 - c[:, 1]) / .5, 0, 1); s = 1 + (squeeze - 1) * np.clip((1.10 - c[:, 1]) / .25, 0, 1) + waves * k * np.sin(a * 13 + np.sin(a * 5) * 1.2); v[:, 0] *= s; v[:, 2] = zc + (v[:, 2] - zc) * s
    r = np.hypot(c[:, 0], c[:, 2] - zc); uv = np.stack([a * .18, c[:, 1]], 1)[inv.reshape(-1, 3)]; w = np.ptp(uv[:, :, 0], axis=1) > .6; uv[w, :, 0] = np.where(uv[w, :, 0] < 0, uv[w, :, 0] + 2 * np.pi * .18, uv[w, :, 0])
    s_ = Piece(name, v, c, W, inv.reshape(-1, 3), uv, paint, dens, budget=budget); e = s_.v[s_.tri]; out = (np.cross(e[:, 1] - e[:, 0], e[:, 2] - e[:, 0]) * (e.mean(1) - [0, 0, zc]) * [1, 0, 1]).sum()
    if out < 0: s_.tri = s_.tri[:, ::-1]; s_.uv = s_.uv[:, ::-1]; s_.nrm = normals(s_.v, s_.tri)
    if join is not None:   # the upper edge at the garment above, all round
        from mathutils.bvhtree import BVHTree
        tr = BVHTree.FromPolygons(join.v.tolist(), join.tri.tolist()); yt = join.v[:, 1].min() + .012; z0 = zc
        for i in range(len(s_.v)):
            x, y, z = s_.v[i]; k = float(smooth(y, yt - .17, yt - .01))
            if k <= 0: continue
            d = np.array([x, 0, z - z0]); r = np.linalg.norm(d); d /= r; h = tr.ray_cast((np.array([0, min(max(y, yt), top + .1), z0]) + d * .6).tolist(), (-d).tolist())
            if h[0] is not None: rr = .6 - h[3] + (.0015 if y < yt + .004 else -.004); s_.v[i, [0, 2]] = [d[0] * (r + (rr - r) * k), z0 + d[2] * (r + (rr - r) * k)]
    subdivide(s_); s_ = clip(s_, f(s_.canon)); loosen(s_, off, n); even(s_, 6); rim(s_, turn); s_.budget, s_.dens = budget, dens; p.pieces.append(s_); return s_
def clear(p, s_, others, gap=.006, top=9.0):
    """Pushes a skirt out of what it hangs over; its neighbours come along, so that it stays one smooth cloth."""
    from mathutils.bvhtree import BVHTree
    key = np.round(s_.canon * 1e5).astype(np.int64); _, inv = np.unique(key, axis=0, return_inverse=True); inv = inv.ravel(); m = inv.max() + 1; t_ = inv[s_.tri]; e = np.unique(np.sort(np.concatenate([t_[:, [0, 1]], t_[:, [1, 2]], t_[:, [2, 0]]]), 1), axis=0); e = e[e[:, 0] != e[:, 1]]; e = np.concatenate([e, e[:, ::-1]]); deg = np.maximum(np.bincount(e[:, 0], minlength=m), 1)[:, None]; one = lambda a: np.stack([np.bincount(inv, a[:, c], m) for c in range(3)], 1) / np.maximum(np.bincount(inv, minlength=m), 1)[:, None]
    for q in others:
        t = BVHTree.FromPolygons(q.v.tolist(), q.tri.tolist())
        for round_ in range(4):
            d_ = np.zeros_like(s_.v); near = []
            for i in range(len(s_.v)):
                if s_.v[i][1] > top: continue
                h = t.find_nearest(s_.v[i].tolist(), .08)
                if h[0] is None: continue
                d = (s_.v[i] - np.array(h[0])) @ np.array(h[1]); gg = (.003 + gap * float(smooth(1.12 - s_.v[i][1], 0, .09))) * (1.0 if round_ < 3 else .6)
                if d < gg: d_[i] = np.array(h[1]) * (gg - d)
            D = one(d_)
            if round_ < 3:
                own = np.linalg.norm(D, axis=1, keepdims=True)
                for _ in range(6): M = np.stack([np.bincount(e[:, 0], D[e[:, 1], c], m) for c in range(3)], 1) / deg; D = .35 * D + .65 * M
            s_.v = s_.v + D[inv]
    s_.nrm = normals(s_.v, s_.tri); return s_


def fall(p, s_, up, legs, low=.87, waist=1.13, sides=72):
    """A long coat falls from the waist to the hip in one line, without a shelf: the part above [up] widens towards the hip, the skirt begins inside its lower edge; the trousers end where nobody sees them."""
    h = lambda y: float(np.interp(y, *_heights(p))); y0, y1 = h(low), h(waist); zc = p.J['UpperLeg.L'][2] + .02; clear(p, s_, [legs], .008, y0 + .012); g = np.linspace(-np.pi, np.pi, sides + 1); keep = np.abs(up.canon[:, 0]) < .19; hem = up.v[keep][:, 1].min()
    def pol(v): d = v - [0, 0, zc]; return np.arctan2(d[:, 0], d[:, 2]), np.hypot(d[:, 0], d[:, 2])
    def at(v, y, w): m = np.abs(v[:, 1] - y) < w; aa, rr = pol(v[m]); k = np.exp(-(((aa[None] - g[:, None] + np.pi) % (2 * np.pi) - np.pi) / .10) ** 2) + 1e-9; return (k * rr[None]).sum(1) / k.sum(1)
    r0, r1 = at(s_.v, y0, .014), at(up.v[keep], y1, .016)
    def line(v): a, r = pol(v); t = np.clip((v[:, 1] - y0) / (y1 - y0), 0, 1); return np.interp(a, g, r0) * (1 - t) + np.interp(a, g, r1) * t + .010 * np.sin(np.pi * t), r
    def to(v, f): v = v.copy(); v[:, 0] *= f; v[:, 2] = zc + (v[:, 2] - zc) * f; return v
    e, r = line(up.v); m = keep & (up.v[:, 1] < y1); up.v = to(up.v, np.where(m, np.maximum(e, r) / np.maximum(r, 1e-4), 1.0)); up.nrm = np.where(m[:, None], normals(up.v, up.tri), up.nrm)
    e, r = line(s_.v); e = e - .007 * smooth(s_.v[:, 1], hem - .035, hem - .004); s_.v = to(s_.v, np.where(s_.v[:, 1] > y0, e / np.maximum(r, 1e-4), 1.0)); s_.nrm = normals(s_.v, s_.tri)
    c = legs.canon; cut = (c[:, 1] > low + .06) & ~((c[:, 2] > zc) & (np.abs(c[:, 0]) < .075)); legs.take(~cut[legs.tri].all(1)); return s_
def _heights(p):
    """Heights of the standard body and of this one's, along the middle: to say of a garment where the hip is."""
    y = np.linspace(.3, 1.45, 60); c, v = p.canon[:, 1], p.v[:, 1]; m = np.abs(p.canon[:, 0]) < .2; return y, np.array([np.median(v[m][np.argsort(np.abs(c[m] - q))[:12]]) for q in y])


def apron(p, g, legs, paint, bib=True, low=.60, strap=True, wide=.50, budget=1000):
    """A cook's apron over top [g] and trousers [legs]: one cloth from the chest to the knees, tied behind."""
    zc = p.J['UpperLeg.L'][2] + .02; out = []
    s_ = skirt_of(p, 'apron', lambda c: np.minimum(np.minimum(c[:, 1] - low, 1.115 - c[:, 1]), (c[:, 2] - zc) + .035), paint, .004, .82, budget, waves=.014); clear(p, s_, [g, legs], .013); out.append(s_); zz = lambda c: np.minimum(np.minimum(c[:, 1] - low, 1.10 - c[:, 1]), (c[:, 2] - zc) + .0); under(p, g, zz, .035)          # (the trousers go on beneath: an apron swings, WP-235)
    if bib:
        def b(c): x, y = np.abs(c[:, 0]), c[:, 1]; w = np.interp(y, [1.0, 1.10, 1.18, 1.30, 1.40], [.24, .215, .165, .105, .088]); return np.minimum(np.minimum(w - x, 1.385 - y), np.minimum(y - 1.03, c[:, 2] - .06))
        q = over(p, g, 'bib', b, paint, .012, .005, 6, 420); under(p, g, b, .030); top_ = lambda c: np.minimum(np.minimum(1.10 - np.abs(c[:, 1] - 1.0) * 0 - c[:, 1] + .02, c[:, 1] - 1.0), .12 - np.abs(c[:, 0]) + (c[:, 2] > .08) * .0 - (c[:, 2] < .08) * 1.0); under(p, g, top_, .012); clear(p, s_, [q], .005); out.append(q)
        if strap: t = over_shoulders(p, 1.372, 1.53, .074, .080, .002); tube(p, 'strap', t, .0125, paint, 6, None, False, flat_=.16, dens=.6, lay=True); q = p.pieces[-1]
    k = over(p, g, 'ties', lambda c: np.minimum(.010 - np.abs(c[:, 1] - 1.082), .09 - c[:, 2] + 0 * c[:, 0]), paint, .007, .003, 1, 160); out.append(k); return out


# --- on the head ------------------------------------------------------------------------------------------------------
def skull(p):
    """The head as an oval: centre (z), half width, half depth, brow height, top."""
    J = p.J['Head']; t = p.bt[p.vt[p.buv].mean(1)[:, 0] > .63]; v = p.v[np.unique(t)] if not hasattr(p, 'face') else p.face[:11248]; v = v[v[:, 1] > J[1] - .02] if hasattr(p, 'face') else v; q = np.abs(v[:, 0]) < (.083 if hasattr(p, 'face') else 9); v = v[q]; top = v[:, 1].max(); m = (np.abs(v[:, 1] - (top - .065)) < .012); z0, z1 = v[m][:, 2].min(), v[m][:, 2].max(); return dict(z=(z0 + z1) / 2, rx=np.abs(v[m][:, 0]).max(), rz=(z1 - z0) / 2, top=top, J=J)
def _ring(s, y, ex, n, tilt=0.0, dz=0.0):
    a = np.linspace(0, 2 * np.pi, n, endpoint=False); x, z = np.sin(a), np.cos(a); e = np.broadcast_to(ex, n); return np.stack([x * (s['rx'] + e), y + tilt * z, s['z'] + dz + z * (s['rz'] + e)], 1)
def ballcap(p, main, peak, badge=None, back=False, puff=.008):
    s = skull(p); n = 36; y0 = s['top'] - .070; rows = [_ring(s, y0 + .034, .001, n, .009), _ring(s, y0 + .004, .006 + puff * .5, n, .010), _ring(s, y0 - .001, .009 + puff, n, .010), _ring(s, y0 + .001, .010 + puff, n, .010), _ring(s, y0 + .022, .011 + puff, n, .009)]
    for t in np.linspace(.12, 1, 7): k = math.cos(t * math.pi / 2); r = _ring(s, 0, .011 + puff, n); r[:, 0] *= k; r[:, 2] = s['z'] + (r[:, 2] - s['z']) * k - .004 * t; r[:, 1] = y0 + .022 + (.064 + puff) * math.sin(t * math.pi / 2) + .009 * np.cos(np.linspace(0, 2 * np.pi, n, endpoint=False)) * (1 - t); rows.append(r)
    def f(c):
        col = np.tile(rgb(main), (c.n, 1)).astype(np.float32); a = np.arctan2(c.P[:, 0], c.P[:, 2] - s['z']); d = np.abs((a / (np.pi / 3) + .5) % 1 - .5) * np.pi / 3 * .09 * 1000
        if badge: b = np.hypot(c.P[:, 0], (c.P[:, 1] - (y0 + .044)) * 1.0); col = put(c, col, badge, (1 - smooth(b, .0185, .0195)) * (c.P[:, 2] > s['z'])); col = put(c, col, main, (1 - smooth(np.abs(b - .013), .0009, .0014)) * (c.P[:, 2] > s['z']))
        col = weave(c, col, 'twill'); col = stitch(c, d, 0, col, .22, 1.0); col = stitch(c, d, 4, col, .12, .8); return soil(c, shade(c, col), .25, feet=False)
    cap = sheet(p, 'cap', rows, f, 'Head', True, .9, False); P = []
    for t in (0, .3, .65, 1.0):
        r = []
        for a in np.linspace(-1.08, 1.08, 29): m = max(0.0, math.cos(a * 1.4544)) ** .62; b = np.array([math.sin(a) * (s['rx'] + .010 + puff), y0 + .0035 + .010 * math.cos(a), s['z'] + math.cos(a) * (s['rz'] + .010 + puff)]); q = b + np.array([math.sin(a) * .006 * t, -.014 * t - .010 * t * t, .076 * t]) * m; q[1] -= .020 * (q[0] / .09) ** 2 * t * m; r.append(q)
        P.append(r)
    P = np.array(P); under = P.copy(); under[:, :, 1] -= .0035; pk = lambda c: soil(c, shade(c, stitch(c, edge(c) % 8, 4, weave(c, np.tile(rgb(peak), (c.n, 1)), 'twill'), .10)), .25, feet=False)
    a = sheet(p, 'peak', P, pk, 'Head', dens=.8, flip=False); b = sheet(p, 'peak2', under, pk, 'Head', dens=.4, flip=True); e = np.stack([P[-1], under[-1]]); sheet(p, 'peak3', e, pk, 'Head', dens=.4)
    if back:
        for q in p.pieces[-4:]: q.v = (q.v - [0, 0, s['z']]) * [-1, 1, -1] + [0, 0, s['z']]; q.canon = q.v.copy(); q.nrm = normals(q.v, q.tri)
    return y0
def peaked(p, main, peak, badge, band=None):
    """A policeman's, a pilot's: a stiff band, a wide crown higher in front, a shining peak, the badge."""
    s = skull(p); n = 40; y0 = s['top'] - .072; a = np.linspace(0, 2 * np.pi, n, endpoint=False); fr = np.cos(a); R = lambda y, e, t: _ring(s, y, e, n, t); rows = [R(y0 + .022, .003, .006), R(y0 + .003, .005, .006), R(y0, .0125, .006), R(y0 + .001, .0135, .006), R(y0 + .034, .0142, .008)]; crown = [R(y0 + .031, .0138, .008), R(y0 + .034, .0158, .008), R(y0 + .038, .0185, .009), R(y0 + .050, .026, .014), R(y0 + .062, .031, .017), R(y0 + .070, .028, .018)]
    for t in (.75, .45, .15, .0): r = _ring(s, 0, .028, n); r[:, 0] *= t; r[:, 2] = s['z'] + (r[:, 2] - s['z']) * t; r[:, 1] = y0 + .072 + .018 * fr * t + .003 * (1 - t); r[:, 1] += .004; crown.append(r)
    sheet(p, 'band', rows, plain(band or peak, 'twill', .08, hem=0, seam=0), 'Head', True, .9); sheet(p, 'crown', crown, plain(main, 'twill', .10, hem=0, seam=.05), 'Head', True, .9)
    P = []
    for t in (0, .3, .65, 1.0): P.append([np.array([math.sin(x) * (s['rx'] + .0125), y0 + .004 + .006 * math.cos(x), s['z'] + math.cos(x) * (s['rz'] + .0125)]) + np.array([math.sin(x) * .010 * t * max(0, math.cos(x * 1.22)), -(.036 * t + .006 * t * t) * max(0, math.cos(x * 1.22)) ** 1.25, .047 * t * max(0, math.cos(x * 1.22)) ** .75]) for x in np.linspace(-1.22, 1.22, 27)])
    P = np.array(P); u = P.copy(); u[:, :, 1] -= .003; g = flat(peak, .34, .5); sheet(p, 'peak', P, g, 'Head', dens=.7); sheet(p, 'peak2', u, flat('#101014', .5), 'Head', dens=.3, flip=True); sheet(p, 'peak3', np.stack([P[-1], u[-1]]), g, 'Head', dens=.3)
    # the badge and the cord
    zf = s['z'] + s['rz']; yc = y0 + .044; b = [[[r_ * math.sin(x), yc + r_ * 1.12 * math.cos(x), zf + .0275 + h + .10 * r_ * 1.12 * math.cos(x)] for x in np.linspace(0, 2 * np.pi, 32, endpoint=False)] for r_, h in ((.0, .0040), (.008, .0038), (.0150, .0028), (.0178, .0010), (.0186, -.004))]
    sheet(p, 'badge', b, emblem(yc, .0180, badge), 'Head', True, 5.0, True); q = _ring(s, y0 + .006, .0155, n, .006); f = fr > .25; tube(p, 'cord', q[np.argsort(np.where(a > np.pi, a - 2 * np.pi, a))][(np.sort(np.where(a > np.pi, a - 2 * np.pi, a)) > -1.25) & (np.sort(np.where(a > np.pi, a - 2 * np.pi, a)) < 1.25)], .0028, metal(badge, .35), 6, one(p, 'Head', 6 * int(((np.sort(np.where(a > np.pi, a - 2 * np.pi, a)) > -1.25) & (np.sort(np.where(a > np.pi, a - 2 * np.pi, a)) < 1.25)).sum())), False, .8); return y0
def under_cap(p, dy=.0):
    """For hair(drop=...): what a cap covers."""
    s = skull(p); y = s['top'] - .066 + dy - p.J['Head'][1]; return lambda c: c[:, 1] > y


def glasses(p, h='#1c1c20', r=.0225, sq=.85, kind='round', rough=.3, thick=.0014):
    """Frames before the eyes and bows to the ears."""
    out = []; e = [(lambda q: (q.min(0) + q.max(0)) / 2)(p.v[p.v_eye(sg)]) for sg in (1, -1)] if hasattr(p, 'v_eye') else None; q = [x for x in p.pieces if x.name == 'low-poly'][0] if not hasattr(p, 'face') else None; from mathutils.bvhtree import BVHTree; hd = [x for x in p.pieces if x.name == 'head'][0]; t = BVHTree.FromPolygons(hd.v.tolist(), hd.tri.tolist())
    for sg in (1, -1):
        if q is None: (c, R_) = p.balls[sg]; zf = c[2] + R_ + .0150; c = c + [0, .001, 0]
        else: v = q.v[q.v[:, 0] * sg > 0]; c = (v.min(0) + v.max(0)) / 2; zf = v[:, 2].max() + .0125
        a = np.linspace(0, 2 * np.pi, 28, endpoint=False)
        if kind == 'round': x, y = np.cos(a) * r, np.sin(a) * r * sq
        else: k = 2.6; x, y = np.sign(np.cos(a)) * np.abs(np.cos(a)) ** (2 / k) * r * 1.04, np.sign(np.sin(a)) * np.abs(np.sin(a)) ** (2 / k) * r * sq
        cx = c[0] + sg * .0012; pts = np.stack([cx + x, c[1] - .003 + y, zf - .22 * np.clip(np.abs(cx + x) - .030, 0, 1) ** 1.0 * .55], 1); tube(p, 'rim', pts, thick, flat(h, rough, .3), 6, one(p, 'Head', 6 * 29), dens=.7)
        o = np.array([cx + sg * r * 1.0, c[1] + .003, zf - .22 * max(0, abs(cx + sg * r) - .030) * .55]); ear = np.array([sg * (skull(p)['rx'] + .002), c[1] + .004, p.J['Head'][2] - .022]); b = [o]
        for k in np.linspace(.12, 1, 7): z = o[2] + (ear[2] - o[2]) * k; h_ = t.ray_cast([sg * .2, o[1], z], [-sg, 0, 0]); xx = abs(h_[0][0]) + .0025 if h_[0] is not None else abs(o[0]); xx = (xx if z > p.J['Head'][2] + .024 else abs(b[-1][0]) + .0006) if q is None else xx; b.append([sg * max(xx, abs(o[0]) + .001), o[1] + (.010 if q is None else .004) * k, z])
        b.append([b[-1][0], b[-1][1] - .016, b[-1][2] - .012]); b = np.array(b); tube(p, 'bow', b, .0012, flat(h, rough, .3), 5, one(p, 'Head', 5 * len(b)), False, .5)
        out.append((cx, c[1], zf))
    (x1, y1, z1), (x2, y2, z2) = out; k = np.linspace(-1, 1, 7); w = x1 - r * .98; tube(p, 'bridge', np.stack([k * w, y1 + .004 + .003 * (1 - k ** 2), z1 + .001 + .002 * (1 - k ** 2)], 1), thick, flat(h, rough, .3), 6, one(p, 'Head', 42), False, .5)


# --- on the feet ------------------------------------------------------------------------------------------------------
def slippers(p, h='#e9eef2', strap='#2458a6', dens=.6):
    """Bare feet in the island's blue-and-white slippers: call before body(feet=True)."""
    from scipy.spatial import ConvexHull
    for s_ in ('L', 'R'):
        sg = 1 if s_ == 'L' else -1; f = np.unique(p.bt[(p.vt[p.buv].mean(1)[:, 1] < .2) & (p.vt[p.buv].mean(1)[:, 0] < .362)]); f = f[p.v[f][:, 0] * sg > 0]; v = p.v[f]; m = v[:, 1] < .035; q = v[m][:, [0, 2]]; h_ = ConvexHull(q); o = q[h_.vertices]; c = o.mean(0); a = np.linspace(0, 2 * np.pi, 34, endpoint=False); d = np.stack([np.sin(a), np.cos(a)], 1); r = np.array([max((o - c) @ x) for x in d]); w = np.stack([d @ np.array([1, 0]), d @ np.array([0, 1])], 1)
        # the outline of the hull along each direction
        def reach(x): 
            best = 1e9
            for i in range(len(o)):
                p1, p2 = o[i] - c, o[(i + 1) % len(o)] - c; e = p2 - p1; den = x[0] * e[1] - x[1] * e[0]
                if abs(den) < 1e-12: continue
                t = (p1[0] * e[1] - p1[1] * e[0]) / den; u = (p1[0] * x[1] - p1[1] * x[0]) / den
                if t > 0 and -1e-6 <= u <= 1 + 1e-6: best = min(best, t)
            return best
        R = np.array([reach(x) for x in d]) + .008; R = (np.roll(R, 1) + 2 * R + np.roll(R, -1)) / 4; ring = lambda y, k: np.stack([c[0] + d[:, 0] * R * k, np.full(34, y), c[1] + d[:, 1] * R * k], 1); rows = [ring(.0135, .02), ring(.0135, .93), ring(.0115, 1.0), ring(.001, 1.0), ring(0, .97)]
        sole = lambda c: (c.rough.__setitem__(slice(None), .6), soil(c, shade(c, np.where((c.P[:, 1] > .0125)[:, None], rgb(h), rgb(strap)) * (1 + .05 * cloud(c, .02, 3))[:, None]), .35))[1]; sheet(p, 'sole', rows, sole, 'Foot.' + s_, True, dens, True)
        J0, J1 = p.J['Foot.' + s_], p.J['Toe.' + s_]; ax = norm((J1 - J0) * [1, 0, 1]); t = p.bt[np.isin(p.bt, f).all(1)]; u = p.vt[p.buv[np.isin(p.bt, f).all(1)]]; g = Piece('strap', p.v, p.canon, p.W, t, u, None); g.take(np.arange(len(t))); x = (g.v - J0) @ ax; L = (J1 - J0) @ ax; g = clip(g, np.minimum(np.minimum(x - L * .42, L * 1.02 - x), g.v[:, 1] - .016)); loosen(g, .0045, 4, .4); rim(g, .004); g.paint = (lambda c: (c.rough.__setitem__(slice(None), .5), soil(c, shade(c, np.tile(rgb(strap), (c.n, 1)) * (1 + .06 * cloud(c, .02, 3))[:, None]), .25))[1]); g.dens, g.budget = dens, 160; p.pieces.append(g)
        v0 = p.v[f]; low = v0[:, 1] < .012; p.v[f[low], 1] = np.maximum(p.v[f[low], 1], .012)
def boots(p, h, to=1.45, rough=.35, loose=.010, sole=None, ribs=False):
    """Shafts up the shin over [shoes]: the bare leg's own shape, let out."""
    f = leg_at(p); t = p.bt; u = p.vt[p.buv]; c = p.canon[t].mean(1); m = (c[:, 1] < .5) & (c[:, 1] > .05) & (p.vt[p.buv].mean(1)[:, 1] > .1) | ((c[:, 1] < .5) & (c[:, 1] > .08)); g = Piece('boots', p.v, p.canon, p.W, t, u, None).take(np.nonzero(m)[0]); g = clip(g, np.minimum(f(g.canon) - (2 - (to - 1) - .0 if False else to), g.canon[:, 1] - .070)); loosen(g, loose + .010 * np.clip((.30 - g.canon[:, 1]) / .2, 0, 1), 6, .5); rim(g, .006); g.dens, g.budget = .6, 520
    def pt(c): c.rough[:] = rough; return soil(c, shade(c, np.tile(rgb(h), (c.n, 1)) * (1 + .06 * cloud(c, .03, 4))[:, None]), .3)
    g.paint = pt; p.pieces.append(g); return g


# --- armour -----------------------------------------------------------------------------------------------------------
def lump(p, name, C, U, V, N, w, h, d, paint, bone=None, k=4.0, dens=.6, base=.004, n=24):
    """A soft-cornered block standing on a surface: at [C], as wide as [w] along [U], [h] along [V], [d] high along [N]."""
    U, V, N = norm(np.array(U, float)), norm(np.array(V, float)), norm(np.array(N, float)); a = np.linspace(0, 2 * np.pi, n, endpoint=False); c, s = np.cos(a), np.sin(a); x = np.sign(c) * np.abs(c) ** (2 / k); y = np.sign(s) * np.abs(s) ** (2 / k); rows = []
    for f, z in ((1.0, -base), (1.0, d * .55), (.965, d * .86), (.88, d), (.45, d * 1.03), (0, d * 1.03)): rows.append(np.array(C) + np.outer(x * w / 2 * f, U) + np.outer(y * h / 2 * f, V) + N * z)
    q = sheet(p, name, rows, paint, bone, True, dens); e = q.v[q.tri]; out = (np.cross(e[:, 1] - e[:, 0], e[:, 2] - e[:, 0]) * (e.mean(1) - (np.array(C) - N * .02))).sum()
    if out < 0: q.tri = q.tri[:, ::-1]; q.uv = q.uv[:, ::-1]; q.nrm = normals(q.v, q.tri)
    return q
def on_front(p, x, y, back=False):
    tree, V, W = surfaces(p, False); h = tree.ray_cast([x, y, -.8 if back else .8], [0, 0, 1 if back else -1]); return np.array(h[0]), np.array(h[1])
def on_skin(p, pts, z, out=.0035):
    """Points round the head -> the same, lying on the skin: from the middle of the head outwards."""
    from mathutils.bvhtree import BVHTree
    f, t = p.face[:11248], faces_skin(); tr = BVHTree.FromPolygons(f.tolist(), t.tolist()); o = []
    for q in np.asarray(pts, float): c = np.array([0, q[1], z]); d = q - c; d /= np.linalg.norm(d); h = tr.ray_cast((c + d * .3).tolist(), (-d).tolist()); o.append(c + d * (.3 - h[3] + out) if h[0] is not None else q)
    o = np.array(o); return (np.roll(o, 1, 0) + 2 * o + np.roll(o, -1, 0)) / 4 + norm((o - [0, 0, z]) * [1, 0, 1]) * .0012
def faces_skin(): import faces; return faces.pack()['skin']
def helmet(p, h, visor, trim='#17181b', mask=True):
    s = skull(p); n = 40; y0 = s['top'] - .100; a = np.linspace(0, 2 * np.pi, n, endpoint=False); fr = np.cos(a); lowb = -.050 * smooth(-fr, -.25, .55) - .004; rows = []
    for t in (0, .22, .42, .60, .76, .90, 1.0): r = _ring(s, 0, .026, n); k = math.cos(t * math.pi / 2) ** .85 if t < 1 else 0; r[:, 0] *= k; r[:, 2] = s['z'] - .004 + (r[:, 2] - s['z']) * k; r[:, 1] = y0 + .019 * smooth(fr, .2, .7) * (1 - t) + lowb * (1 - t) + .124 * math.sin(t * math.pi / 2); rows.append(r)
    lip = rows[0].copy(); lip[:, [0, 2]] = (lip[:, [0, 2]] - [0, s['z']]) * .93 + [0, s['z']]; sheet(p, 'helmet', [lip] + rows, lambda c: (c.rough.__setitem__(slice(None), .55), soil(c, shade(c, np.tile(rgb(h), (c.n, 1)) * (1 + .05 * cloud(c, .04, 3) + .03 * grain(c, 4))[:, None]), .3, feet=False))[1], 'Head', True, .7)
    P = [];  y1 = s['top'] - .078
    for y in np.linspace(y1, y1 - .058, 4): P.append([[math.sin(x) * (s['rx'] + .020), y, s['z'] + math.cos(x) * (s['rz'] + .024) - .06 * (y1 - y) / .058 * .1] for x in np.linspace(-1.25, 1.25, 17)])
    P = np.array(P)[::-1]; sheet(p, 'visor', P, lambda c: (c.rough.__setitem__(slice(None), .08), shade(c, np.tile(rgb(visor), (c.n, 1)) * (.55 + .75 * smooth(c.P[:, 1], y1 - .06, y1))[:, None], .3))[1], 'Head', dens=.7); q = np.concatenate([P[0], P[-1][::-1]]); tube(p, 'frame', q, .0050, flat(trim, .6), 6, one(p, 'Head', 6 * (len(q) + 1)), dens=.4)
    if mask:
        import faces; L = faces.L68; z = p.face[L[33]][2] + .006; m = p.face[L[30]][1] * .5 + p.face[L[8]][1] * .5 + .004; lump(p, 'mask', [0, m, z + .002], [1, 0, 0], [0, 1, -.25], [0, .1, 1], .100, .092, .036, flat('#1c1d20', .6), 'Head', 2.6, .7, .045)
        for sg in (1, -1): C = np.array([sg * .042, m - .018, z + .014]); ax = norm(np.array([sg * .75, -.25, .6])); u = norm(np.cross(ax, [0, 1, 0])); w = np.cross(u, ax); T = np.linspace(0, 2 * np.pi, 20, endpoint=False); sheet(p, 'filter', [[C + (u * math.cos(t) + w * math.sin(t)) * r + ax * k for t in T] for r, k in ((.0, .036), (.020, .036), (.025, .031), (.025, .006), (.018, .0))], lambda c, C=C: (c.rough.__setitem__(slice(None), .5), shade(c, np.tile(rgb('#3a3d42'), (c.n, 1)) * (.72 + .38 * (.5 + .5 * np.sin(np.linalg.norm(np.cross(c.P - C, norm(np.array([np.sign(C[0]) * .75, -.25, .6]))), axis=1) * 2 * np.pi / .0042)))[:, None]))[1], 'Head', True, .6)
        tube(p, 'straps', on_skin(p, _ring(dict(s, top=0), m + .02, .008, 30, -.02), s['z']), .0055, flat('#17181b', .8), 5, one(p, 'Head', 5 * 31), dens=.4, flat_=.3)
