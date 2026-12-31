"""WP-221: puts a person together: a body, what hangs on it (MakeHuman's clothes, hair, shoes and our own cuts), one picture for all of it, and the glTF file.
Everything lives in the skeleton's metres, y up, facing +z, in the pose the bodies are modelled in (skeleton.py's A). [canon] is the same point on the standard body, so
that a pocket or a badge is put in the same place whoever wears it."""
import os, sys, json, math, ctypes, functools, numpy as np, cv2
from scipy.spatial import cKDTree
from scipy import ndimage
import human as H, skeleton as K, mhclo
HERE = os.path.dirname(os.path.abspath(__file__)); F = ctypes.CDLL(HERE + '/fast.so'); fp = np.ctypeslib.ndpointer(np.float32, flags='C'); ip = np.ctypeslib.ndpointer(np.int32, flags='C')
F.raster.argtypes = [ctypes.c_int, fp, ctypes.c_int, ctypes.c_int, ip, fp, ctypes.c_int]; F.ao.argtypes = [ctypes.c_int, fp, ctypes.c_int, fp, fp, ctypes.c_int, ctypes.c_float, ctypes.c_float, fp]
SYS = mhclo.SYS


def rgb(h): h = h.lstrip('#'); return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.float32) / 255
def smooth(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def norm(a): return a / (np.linalg.norm(a, axis=-1, keepdims=True) + 1e-12)


@functools.lru_cache(12)
def image(path, mode='c', size=2048):
    im = cv2.imread(path if os.path.isabs(path) else SYS + '/' + path, cv2.IMREAD_UNCHANGED); assert im is not None, path
    if im.dtype != np.uint8: im = (im / 257).astype(np.uint8)
    if im.ndim == 2: im = np.repeat(im[:, :, None], 3, 2)
    im = im[:, :, [2, 1, 0] + ([3] if im.shape[2] == 4 else [])]
    if im.shape[0] != size: im = cv2.resize(im, (size, size), interpolation=cv2.INTER_AREA if im.shape[0] > size else cv2.INTER_CUBIC)
    return im
def sample(im, uv):
    """[im] (uint8 or float) at texture coordinates (v up), 0..1."""
    h, w = im.shape[:2]; x = (uv[:, 0] * w - .5).astype(np.float32); y = ((1 - uv[:, 1]) * h - .5).astype(np.float32); n = len(x); k = int(math.ceil(n / 4096)) or 1; pad = k * 4096 - n
    X = np.pad(x, (0, pad)).reshape(k, 4096); Y = np.pad(y, (0, pad)).reshape(k, 4096); o = cv2.remap(im, X, Y, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE); o = o.reshape(k * 4096, -1)[:n]
    return o.astype(np.float32) / (255 if im.dtype == np.uint8 else 1)


class Piece:
    """A mesh: v, canon (n x 3), W (n x bones), nrm; tri (m x 3), uv (m x 3 x 2, in its own picture). dens: how fine its picture is against the clothes'."""
    def __init__(s, name, v, canon, W, tri, uv, paint=None, dens=1.0, src=None, budget=None, nrm=None):
        s.name, s.v, s.canon, s.W, s.tri, s.uv, s.paint, s.dens, s.src, s.budget = name, np.asarray(v, float), np.asarray(canon, float), W, np.asarray(tri), np.asarray(uv, float), paint, dens, src or {}, budget
        s.nrm = nrm if nrm is not None else normals(s.v, s.tri); s.occ = 1.0
    def take(s, faces):
        """Only these triangles."""
        t = s.tri[faces]; u, inv = np.unique(t.ravel(), return_inverse=True); s.v, s.canon, s.W, s.nrm = s.v[u], s.canon[u], s.W[u], s.nrm[u]; s.tri, s.uv = inv.reshape(-1, 3), s.uv[faces]; return s
    def copy(s, name=None):
        p = Piece(name or s.name, s.v.copy(), s.canon.copy(), s.W.copy(), s.tri.copy(), s.uv.copy(), s.paint, s.dens, dict(s.src), s.budget, s.nrm.copy()); p.occ = s.occ; return p
    def centre(s): return s.canon[s.tri].mean(1)


def normals(v, tri):
    """Smooth ones, points in one place counted as one."""
    k = np.round(v * 2e4).astype(np.int64); _, inv = np.unique(k, axis=0, return_inverse=True); inv = inv.ravel(); a = np.cross(v[tri[:, 1]] - v[tri[:, 0]], v[tri[:, 2]] - v[tri[:, 0]]); n = np.zeros((inv.max() + 1, 3))
    for c in range(3): np.add.at(n, inv[tri[:, c]], a)
    return norm(n)[inv]


def tris(q, uq):
    """Quads (a doubled corner: a triangle) to triangles, with the corners of the texture."""
    a, b = q[:, [0, 1, 2]], q[:, [0, 2, 3]]; ua, ub = uq[:, [0, 1, 2]], uq[:, [0, 2, 3]]; ok = (b[:, 1] != b[:, 2]) & (b[:, 0] != b[:, 2]); return np.concatenate([a, b[ok]]), np.concatenate([ua, ub[ok]])


def clip(p, f, eps=1e-9):
    """Cuts a piece where [f] (a number at every point) is 0; what is above stays."""
    f = np.asarray(f, float); s = f > eps; k = s[p.tri].sum(1); keep = p.tri[k == 3]; ku = p.uv[k == 3]; nt, nu = [], []; new = {}; V, C, Wt, N = [p.v], [p.canon], [p.W], [p.nrm]; n0 = len(p.v); add = [[], [], [], []]
    def mid(a, b):
        key = (min(a, b), max(a, b))
        if key not in new:
            a, b = key; t = f[a] / (f[a] - f[b]); new[key] = n0 + len(add[0])
            for l, x in zip(add, (p.v, p.canon, p.W, p.nrm)): l.append(x[a] * (1 - t) + x[b] * t)
        return new[key]
    for ti in np.nonzero((k == 1) | (k == 2))[0]:
        t, u = p.tri[ti], p.uv[ti]; poly = []
        for c in range(3):
            a, b = t[c], t[(c + 1) % 3]; ua, ub = u[c], u[(c + 1) % 3]
            if s[a]: poly.append((a, ua))
            if s[a] != s[b]: x = f[a] / (f[a] - f[b]); poly.append((mid(a, b), ua * (1 - x) + ub * x))
        for c in range(1, len(poly) - 1): nt.append([poly[0][0], poly[c][0], poly[c + 1][0]]); nu.append([poly[0][1], poly[c][1], poly[c + 1][1]])
    tri = np.concatenate([keep, np.array(nt, int).reshape(-1, 3)]); uv = np.concatenate([ku, np.array(nu).reshape(-1, 3, 2)])
    v, c, w, n = [np.concatenate([x[0], np.array(l).reshape(-1, x[0].shape[1])]) for x, l in zip((V, C, Wt, N), add)]
    u, inv = np.unique(tri.ravel(), return_inverse=True); q = Piece(p.name, v[u], c[u], w[u], inv.reshape(-1, 3), uv, p.paint, p.dens, p.src, p.budget, norm(n[u])); q.occ = p.occ; q.open_ = getattr(p, 'open_', None); return q


def border(p):
    """The open edges: pairs of points (as numbered after points in one place are made one) and the triangle and corner each belongs to."""
    k = np.round(p.canon * 1e5).astype(np.int64); _, first, inv = np.unique(k, axis=0, return_index=True, return_inverse=True); inv = inv.ravel(); t = inv[p.tri]; e = np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]); fi = np.tile(np.arange(len(t)), 3); co = np.repeat([0, 1, 2], len(t))
    key = np.sort(e, 1); _, ix, cnt = np.unique(key, axis=0, return_inverse=True, return_counts=True); m = (cnt[ix.ravel()] == 1) & (e[:, 0] != e[:, 1]); return fi[m], co[m]


def rim(p, depth=0.008, where=None, back=0.0):
    """Gives the open edges a turn inwards, so that cloth has a thickness: [depth] metres in, [back] back under the cloth."""
    fi, co = border(p)
    if where is not None: ok = where(p.canon[p.tri[fi, co]]); fi, co = fi[ok], co[ok]
    if not len(fi): return p
    a, b = p.tri[fi, co], p.tri[fi, (co + 1) % 3]; ids = np.unique(np.concatenate([a, b])); mp = {x: len(p.v) + i for i, x in enumerate(ids)}; inw = p.v[ids] - p.nrm[ids] * depth
    e0, e1 = p.uv[fi, co], p.uv[fi, (co + 1) % 3]; c = p.uv[fi, (co + 2) % 3]; na = np.array([mp[x] for x in a]); nb = np.array([mp[x] for x in b])
    s = 0.12; i0, i1 = e0 + (c - e0) * s, e1 + (c - e1) * s
    p.tri = np.concatenate([p.tri, np.stack([b, a, na], 1), np.stack([b, na, nb], 1)]); p.uv = np.concatenate([p.uv, np.stack([e1, e0, i0], 1), np.stack([e1, i0, i1], 1)])
    out = p.nrm[ids]; p.v = np.concatenate([p.v, inw]); p.canon = np.concatenate([p.canon, p.canon[ids]]); p.W = np.concatenate([p.W, p.W[ids]]); p.nrm = np.concatenate([p.nrm, out]); return p


def loosen(p, d, n=0, k=0.5, where=None):
    """Moves a piece [d] metres off along its normals (a number or one per point) after [n] rounds of smoothing."""
    key = np.round(p.canon * 1e5).astype(np.int64); _, inv = np.unique(key, axis=0, return_inverse=True); inv = inv.ravel(); m = inv.max() + 1; cnt = np.bincount(inv, minlength=m)[:, None]
    x = np.stack([np.bincount(inv, p.v[:, c], m) for c in range(3)], 1) / cnt; t = inv[p.tri]; e = np.unique(np.sort(np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]), 1), axis=0); e = e[e[:, 0] != e[:, 1]]; e = np.concatenate([e, e[:, ::-1]]); deg = np.bincount(e[:, 0], minlength=m)[:, None]
    w = np.ones((m, 1)) if where is None else (np.bincount(inv, np.asarray(where, float), m) / cnt[:, 0])[:, None]
    be = np.zeros((0, 2), int)
    if n: fi, co = border(p); be = np.stack([inv[p.tri[fi, co]], inv[p.tri[fi, (co + 1) % 3]]], 1); be = np.concatenate([be, be[:, ::-1]]); w[be[:, 0]] = 0   # the edges only along themselves
    bd = np.bincount(be[:, 0], minlength=m)[:, None] if len(be) else None
    for _ in range(n):
        a = np.stack([np.bincount(e[:, 0], x[e[:, 1], c], m) for c in range(3)], 1) / np.maximum(deg, 1); x += (a - x) * k * w
        if bd is not None: a = np.stack([np.bincount(be[:, 0], x[be[:, 1], c], m) for c in range(3)], 1) / np.maximum(bd, 1); x += np.where(bd == 2, (a - x) * .5, 0)
    p.v = x[inv]; p.nrm = normals(p.v, p.tri); p.v = p.v + p.nrm * (np.asarray(d)[..., None] if np.ndim(d) else d); return p


def reduce(p, faces, keep=None, edges=False):
    """Fewer triangles by Blender's collapse; [keep] (0..1 a point): where detail matters. Skin weights, normals and the standard place come from the full mesh."""
    if len(p.tri) <= faces: return p
    import bpy; from mathutils.bvhtree import BVHTree
    key = np.round(p.canon * 1e5).astype(np.int64); _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True); inv = inv.ravel(); v = p.v[first]; t = inv[p.tri]; ok = (t[:, 0] != t[:, 1]) & (t[:, 1] != t[:, 2]) & (t[:, 0] != t[:, 2]); t, uv = t[ok], p.uv[ok]
    me = bpy.data.meshes.new('r'); me.from_pydata(v.tolist(), [], t.tolist()); u = me.uv_layers.new(name='u'); lt = np.zeros(len(me.loops), int); me.loops.foreach_get('vertex_index', lt)
    if (lt.reshape(-1, 3) != t).any(): raise ValueError('order')
    u.data.foreach_set('uv', uv.reshape(-1).astype(np.float32)); o = bpy.data.objects.new('r', me); bpy.context.scene.collection.objects.link(o)
    m = o.modifiers.new('d', 'DECIMATE'); m.ratio = faces / len(t); m.use_collapse_triangulate = True
    fi, co = border(p); bd = np.zeros(len(p.v)); bd[p.tri[fi, co]] = bd[p.tri[fi, (co + 1) % 3]] = 1
    if edges: keep = np.maximum(bd, .35 if keep is None else keep)   # open edges stay where they are: the next piece begins there
    if keep is not None:
        g = o.vertex_groups.new(name='k'); kk = np.asarray(keep)[first]
        for lv in np.linspace(0.05, 1, 20): i = np.nonzero(np.abs(kk - lv) <= .026)[0]; g.add(i.tolist(), float(lv), 'REPLACE') if len(i) else None
        m.vertex_group = 'k'; m.invert_vertex_group = True; m.vertex_group_factor = 1.0
    ev = o.evaluated_get(bpy.context.evaluated_depsgraph_get()); r = ev.to_mesh(); r.calc_loop_triangles(); nv = np.zeros(len(r.vertices) * 3); r.vertices.foreach_get('co', nv); nv = nv.reshape(-1, 3); lt = np.zeros(len(r.loop_triangles) * 3, int); r.loop_triangles.foreach_get('loops', lt); li = np.zeros(len(r.loops), int); r.loops.foreach_get('vertex_index', li)
    uu = np.zeros(len(r.loops) * 2); r.uv_layers[0].data.foreach_get('uv', uu); uu = uu.reshape(-1, 2); nt, nu = li[lt].reshape(-1, 3), uu[lt].reshape(-1, 3, 2); ev.to_mesh_clear(); bpy.data.objects.remove(o); bpy.data.meshes.remove(me)
    tree = BVHTree.FromPolygons(v.tolist(), t.tolist()); V0, C0, W0, N0 = v, p.canon[first], p.W[first], p.nrm[first]; C, W, N = np.zeros((len(nv), 3)), np.zeros((len(nv), p.W.shape[1]), np.float32), np.zeros((len(nv), 3))
    for i, x in enumerate(nv):
        loc, _, fi, _ = tree.find_nearest(x); a, b, c = t[fi]; A, B, D = V0[a], V0[b], V0[c]; e1, e2, d = B - A, D - A, np.array(loc) - A; d00, d01, d11, d20, d21 = e1 @ e1, e1 @ e2, e2 @ e2, d @ e1, d @ e2; q = d00 * d11 - d01 * d01; y = (d11 * d20 - d01 * d21) / q if q else 0; z = (d00 * d21 - d01 * d20) / q if q else 0; w = np.clip([1 - y - z, y, z], 0, 1); w /= w.sum()
        C[i], W[i], N[i] = w @ C0[[a, b, c]], w @ W0[[a, b, c]], w @ N0[[a, b, c]]
    u, iv = np.unique(nt.ravel(), return_inverse=True); r = Piece(p.name, nv[u], C[u], W[u], iv.reshape(-1, 3), nu, p.paint, p.dens, p.src, None, norm(N[u])); r.occ = p.occ; return r


def islands(p):
    """The pieces of the texture: a number for every triangle."""
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components as cc
    k = np.round(np.concatenate([p.uv.reshape(-1, 2) * 1e5, p.canon[p.tri.ravel()] * 0 + 0], 1)[:, :2]).astype(np.int64); _, inv = np.unique(k, axis=0, return_inverse=True); t = inv.reshape(-1, 3); e = np.concatenate([t[:, [0, 1]], t[:, [1, 2]]]); n = inv.max() + 1
    _, l = cc(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (n, n)), directed=False); _, r = np.unique(l[t[:, 0]], return_inverse=True); return r


def pack(rects, W, H):
    """Skyline packing: rects [(w, h)], tallest first -> positions or None."""
    order = sorted(range(len(rects)), key=lambda i: -rects[i][1]); sky = [(0, 0, W)]; out = [None] * len(rects)
    for i in order:
        w, h = rects[i]; best = None
        for a in range(len(sky)):
            x = sky[a][0]
            if x + w > W: continue
            y, b, r = 0, a, w
            while r > 0 and b < len(sky): y = max(y, sky[b][1]); r -= sky[b][2] - (0 if b != a else 0); b += 1
            if y + h > H: continue
            if best is None or (y + h, x) < best[:2]: best = (y + h, x, y)
        if best is None: return None
        _, x, y = best; out[i] = (x, y); new = []
        for (sx, sy, sw) in sky:
            if sx + sw <= x or sx >= x + w: new.append((sx, sy, sw)); continue
            if sx < x: new.append((sx, sy, x - sx))
            if sx + sw > x + w: new.append((x + w, sy, sx + sw - x - w))
        new.append((x, y + h, w)); new.sort(); sky = []
        for s in new:
            if sky and sky[-1][1] == s[1] and sky[-1][0] + sky[-1][2] == s[0]: sky[-1] = (sky[-1][0], s[1], sky[-1][2] + s[2])
            else: sky.append(s)
    return out


class Ctx:   # what a painter gets: one line per texel of its piece
    pass


class Person:
    def __init__(s, name, kind='men', mac=None, detail={}, seed=1):
        s.name, s.kind, s.seed = name, kind, seed; s.v = K.settle(kind, H.shape(mac or K.STD[kind], detail)); s.canon = K.settle(kind, H.shape(K.STD[kind])); s.W = K.weights(); s.pieces, s.hair, s.hidden = [], [], np.zeros(len(s.v), bool); s.rs = np.random.RandomState(seed); s.J = K.build(kind)['J']
        vt, q, uq, g = H.base()[1:]; m = g == 'body'; s.bt, s.buv = tris(q[m], uq[m]); s.vt = vt.astype(float); s.nrm = normals(s.v, s.bt)

    def body(s, name, where, paint, dens=1.0, budget=None, keep=None):
        """A part of the bare body: the faces with [where](canon centre, uv centre) that nothing hides."""
        c, u = s.canon[s.bt].mean(1), s.vt[s.buv].mean(1); f = where(c, u) & ~s.hidden[s.bt].all(1); p = Piece(name, s.v, s.canon, s.W, s.bt, s.vt[s.buv], paint, dens, budget=budget, nrm=s.nrm).take(f); p.keep, p.edges = keep, True; s.pieces.append(p); return p

    def wear(s, path, part=None, paint=None, dens=1.0, budget=None, hide=True, hair=False, name=None):
        """A thing of MakeHuman's; [part]: which loose piece of it, by a test on the piece's box (y0, y1), or None for all."""
        import glob
        f = [x for x in glob.glob('%s/%s/*.mhclo.gz' % (SYS, path))][0]; c = mhclo.load(os.path.relpath(f, SYS)); v, cn, W = mhclo.fit(c, s.v), mhclo.fit(c, s.canon), mhclo.weights(c, s.W).astype(np.float32); W /= W.sum(1, keepdims=True); t, ut = tris(c['q'], c['uq']); d = os.path.dirname(f)
        src = {k: (sorted(glob.glob('%s/*%s*.webp' % (d, w))) or [None])[0] for k, w in (('col', 'diffuse'), ('nor', 'normal'), ('ao', '_ao'))}
        p = Piece(name or path.split('/')[-1], v, cn, W, t, c['vt'][ut].astype(float), paint, dens, src, budget)
        if part is not None:
            from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components as cc
            e = np.concatenate([t[:, [0, 1]], t[:, [1, 2]]]); _, l = cc(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (len(v), len(v))), directed=False); ok = [i for i in range(l.max() + 1) if (l == i).sum() > 3 and part(cn[l == i][:, 1].min(), cn[l == i][:, 1].max(), (l == i).sum())]; p.take(np.isin(l[t[:, 0]], ok))
        if hide and c['dele']: p.dele = np.array(sorted(c['dele']))
        (s.hair if hair else s.pieces).append(p); return p

    def hide(s, p=None, test=None, near=None):
        """The body under a piece goes: the points the piece's maker names ([p].dele), kept to those with [test](canon)."""
        i = p.dele if p is not None else np.arange(len(s.v)); i = i[i < len(s.v)]
        if test is not None: i = i[test(s.canon[i])]
        s.hidden[i] = True

    def bake(s, size=2048, ground=0.62):
        [print('EMPTY', p.name) for p in s.pieces if not len(p.tri)]; s.pieces = P = [p for p in s.pieces if len(p.tri)]
        for i, p in enumerate(P):
            if p.budget and len(p.tri) > p.budget: q = reduce(p, p.budget, p.keep(p) if getattr(p, 'keep', None) else None, getattr(p, 'edges', False)); q.warp = getattr(p, 'warp', None); q.rough = getattr(p, 'rough', None); q.group = getattr(p, 'group', 'Person'); P[i] = q
        tucked(P); under_collar(s, P); sunk(P); [lined(s, p) for p in P if p.name in ('top', 'jacket')]
        # what we made ourselves faces the open: a sheet that sees less before it than behind it is turned round
        occ = np.concatenate([p.v[p.tri] for p in P]).astype(np.float32)
        for p in P:
            if not getattr(p, 'made', False): continue
            c = p.v[p.tri].mean(1); n = norm(np.cross(p.v[p.tri[:, 1]] - p.v[p.tri[:, 0]], p.v[p.tri[:, 2]] - p.v[p.tri[:, 0]])); a = []
            for sg in (1, -1): o = np.zeros(len(c), np.float32); F.ao(len(occ), occ.reshape(-1).copy(), len(c), c.astype(np.float32).reshape(-1).copy(), (n * sg).astype(np.float32).reshape(-1).copy(), 24, .08, .0008, o); a.append(o)
            ar = np.linalg.norm(np.cross(p.v[p.tri[:, 1]] - p.v[p.tri[:, 0]], p.v[p.tri[:, 2]] - p.v[p.tri[:, 0]]), axis=1); k = (a[0] * ar).sum() / ar.sum() - (a[1] * ar).sum() / ar.sum()
            if k < -.02: print('TURNED', p.name, round(float(k), 2)); p.tri = p.tri[:, ::-1].copy(); p.uv = p.uv[:, ::-1].copy(); p.nrm = normals(p.v, p.tri)
        s.pics = {}
        for g in ('Person', 'Head'):
            P = [p for p in s.pieces if getattr(p, 'group', 'Person') == g]
            if P: s.paint(P, 2048 if g == 'Head' else size, g)
        s.col, s.nor, s.rou, s.ski, s.tri = s.pics['Person'][:5]; s.px = s.pxs['Person']; return sum(len(p.tri) for p in s.pieces), sum(len(p.tri) for p in s.hair)

    def paint(s, P, size, group):
        """One picture for these pieces: laid out, then painted."""
        al = s.pieces
        # every island of every piece at its size
        isl = []
        for p in P:
            wf = getattr(p, 'warp', None); p.wuv = wf(p.uv) if wf else p.uv.copy(); p.isl = islands(p); e1, e2 = p.v[p.tri[:, 1]] - p.v[p.tri[:, 0]], p.v[p.tri[:, 2]] - p.v[p.tri[:, 0]]; A3 = np.linalg.norm(np.cross(e1, e2), axis=1); a, b = p.wuv[:, 1] - p.wuv[:, 0], p.wuv[:, 2] - p.wuv[:, 0]; A2 = np.abs(a[:, 0] * b[:, 1] - a[:, 1] * b[:, 0]); p.k = np.zeros(p.isl.max() + 1)
            for i in range(p.isl.max() + 1): m = p.isl == i; p.k[i] = math.sqrt(A3[m].sum() / max(A2[m].sum(), 1e-12)); u = p.wuv[m].reshape(-1, 2); isl.append((p, i, u.min(0), np.ptp(u, axis=0) * p.k[i] * p.dens))
        PAD = 5; lo, hi, pos = 100.0, 9000.0, None
        for _ in range(22):
            mid = (lo + hi) / 2; r = [(int(math.ceil(x[3][0] * mid)) + 2 * PAD, int(math.ceil(x[3][1] * mid)) + 2 * PAD) for x in isl]; q = pack(r, size, size)
            if q: lo, pos = mid, q
            else: hi = mid
        s.px = lo; off = {}
        for (p, i, u0, _), (x, y) in zip(isl, pos): off[(id(p), i)] = (u0, x + PAD, y + PAD, p.k[i] * p.dens * lo)
        n0 = 0; allT = []
        for p in P:
            o = np.array([[*off[(id(p), i)][0], *off[(id(p), i)][1:]] for i in range(p.isl.max() + 1)])[p.isl]; q = (p.wuv - o[:, None, :2]) * o[:, None, 4:5]; q[:, :, 0] += o[:, None, 2]; q[:, :, 1] = o[:, None, 3] + q[:, :, 1]; p.px = q; p.metric = o[:, 4] / lo   # texels, y up from the island's foot
            q = q.copy(); q[:, :, 1] = size - q[:, :, 1]; p.at = q; p.t0 = n0; n0 += len(p.tri); allT.append(q)
        T = np.concatenate(allT).astype(np.float32); tri = np.zeros((size, size), np.int32); b = np.zeros((size, size, 2), np.float32); F.raster(len(T), T.reshape(-1).copy(), size, size, tri, b, 6)
        col = np.tile(np.array([.35, .3, .28], np.float32), (size, size, 1)); nor = np.zeros((size, size, 3), np.float32); nor[:] = (0, 0, 1); rou = np.full((size, size), .8, np.float32); ski = np.zeros((size, size), np.float32); aoc = np.ones((size, size), np.float32)
        occl = self_occlusion(s, P, tri, b, size, al)
        if group == 'Head' and s.hair: hs, s.hair = s.hair, []; occl = occl * .5 + self_occlusion(s, P, tri, b, size, al) * .5; s.hair = hs      # hair is no lid: half the light comes through it
        for p in P:
            c = Ctx(); m = (tri >= p.t0) & (tri < p.t0 + len(p.tri)); yy, xx = np.nonzero(m); ti = tri[yy, xx] - p.t0; bb = b[yy, xx]; w = np.stack([1 - bb.sum(1), bb[:, 0], bb[:, 1]], 1).astype(np.float32); vi = p.tri[ti]
            c.n = len(ti); c.P = np.einsum('ij,ijk->ik', w, p.canon[vi]).astype(np.float32); c.V = np.einsum('ij,ijk->ik', w, p.v[vi]).astype(np.float32); c.uv = np.einsum('ij,ijk->ik', w, p.uv[ti]).astype(np.float32); c.N = norm(np.einsum('ij,ijk->ik', w, p.nrm[vi])).astype(np.float32); c.isl = p.isl[ti]; c.occ = occl[yy, xx]; c.piece, c.person, c.xx, c.yy, c.size, c.mask = p, s, xx, yy, size, m
            c.um = c.uv * p.k[c.isl][:, None].astype(np.float32); c.rs = np.random.RandomState(s.seed * 77 + len(p.name)); c.mm = 1000.0 / (s.px * p.dens)   # um: metres across the cloth; mm: how many millimetres one texel is
            c.height = None; c.nor = sample(image(p.src['nor']), c.uv)[:, :3] * 2 - 1 if p.src.get('nor') else np.tile(np.array([0, 0, 1], np.float32), (c.n, 1)); c.ao = sample(image(p.src['ao']), c.uv)[:, 0] if p.src.get('ao') else np.ones(c.n, np.float32); c.rough = np.full(c.n, .85, np.float32); c.skin = np.zeros(c.n, np.float32)
            rgbv = p.paint(c); nn = c.nor.copy()
            if c.height is not None: nn = nn + relief(c)
            col[yy, xx] = np.clip(rgbv, 0, 1); nor[yy, xx] = norm(nn); rou[yy, xx] = c.rough; ski[yy, xx] = c.skin; aoc[yy, xx] = c.occ if group == 'Head' else 1
        [print('BIG', x[0].name, x[3].round(2)) for x in isl if max(x[3]) > 1.4]; s.pics[group] = (col, nor, rou, ski, tri, aoc); s.pxs = getattr(s, 'pxs', {}); s.pxs[group] = s.px


def lined(s, g, deep=.0016):
    """Cloth seen from inside about the neck: collars and yokes have a back, not a hole."""
    J = K.build(s.kind)['J']; c = g.centre(); m = (c[:, 1] > J['Neck'][1] - .115) & (np.hypot(c[:, 0], c[:, 2] - J['Neck'][2] - .01) < .155)
    if not m.any(): return
    t, u = g.tri[m][:, ::-1], g.uv[m][:, ::-1]; ids, inv = np.unique(t.ravel(), return_inverse=True); n = len(g.v); g.v, g.canon, g.W, g.nrm = np.concatenate([g.v, g.v[ids] - g.nrm[ids] * deep]), np.concatenate([g.canon, g.canon[ids]]), np.concatenate([g.W, g.W[ids]]), np.concatenate([g.nrm, -g.nrm[ids]]); g.tri, g.uv = np.concatenate([inv.reshape(-1, 3) + n, g.tri]), np.concatenate([u, g.uv])   # the outside last: its colours count


def under_collar(s, P):
    """A neck stays inside its collar: skin that stands out past the cloth it is under goes back in."""
    from mathutils.bvhtree import BVHTree
    if not hasattr(s, 'face'): return
    y = s.J['Head'][1]; cloth = [p for p in P if p.name in ('top', 'jacket', 'collar', 'coat', 'stand', 'hood')]
    if not cloth: return
    o, T, V = 0, [], []
    for p in cloth: c = p.v[p.tri].mean(1); m = c[:, 1] > y - .24; T.append(p.tri[m] + o); V.append(p.v); o += len(p.v)
    t = BVHTree.FromPolygons(np.concatenate(V).tolist(), np.concatenate(T).tolist())
    Q = [p for p in P if p.name in ('head', 'nape', 'limbs')]
    if not Q: return
    v, nr = np.concatenate([p.v for p in Q]), np.concatenate([p.nrm for p in Q]); n0 = np.cumsum([0] + [len(p.v) for p in Q]); tri = np.concatenate([p.tri + n for p, n in zip(Q, n0)]); _, inv = np.unique(np.round(v * 2e4).astype(np.int64), axis=0, return_inverse=True); inv = inv.ravel(); k = inv.max() + 1; one = lambda a: (lambda m: (np.maximum.at(m, inv, a), m)[1][inv])(np.zeros(k))          # (face and nape are one skin where they meet)
    move = np.zeros(len(v)); up = np.hypot(nr[:, 0], nr[:, 2]) < .45          # (not the underside of the chin)
    for j in np.nonzero(~up & (v[:, 1] < y - .055) & (v[:, 1] > y - .24) & (np.abs(v[:, 0]) < .19))[0]:
        h = t.ray_cast((v[j] + nr[j] * .0002).tolist(), (-nr[j]).tolist(), .016)
        if h[0] is not None: move[j] = h[3] + .0035
        else:
            h = t.ray_cast((v[j] - nr[j] * .0002).tolist(), nr[j].tolist(), .0025)
            if h[0] is not None: move[j] = .0030 - h[3]
    if not move.any(): return
    move = one(move); e = np.unique(np.sort(np.concatenate([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]]), 1), axis=0)          # its neighbours come a part of the way
    for _ in range(3): q = move.copy(); np.maximum.at(q, e[:, 0], move[e[:, 1]] * .6); np.maximum.at(q, e[:, 1], move[e[:, 0]] * .6); move = one(np.maximum(move, q))
    nn = np.stack([np.bincount(inv, nr[:, c], k) for c in range(3)], 1)[inv]; h_ = np.hypot(nn[:, 0], nn[:, 2]) / np.maximum(np.linalg.norm(nn, axis=1), 1e-9); nn = norm(nn * [1, 0, 1]); v = v - nn * (move * smooth(h_, .25, .6))[:, None]
    for p, a, b in zip(Q, n0, n0[1:]): p.v = v[a:b]


LAYERS = ('limbs', 'shoes', 'boots', 'legs', 'gown', 'top', 'jacket', 'waistcoat', 'coat2', 'coat', 'raincoat', 'apron', 'bib', 'plates', 'sash')
def tucked(P, gap=.0035, reach=.028):
    """What is worn under something stays under it: where two garments cross, the inner one goes in. Which is the inner one: whichever lies inside most of the way (a shirt may hang over trousers or be tucked in)."""
    from mathutils.bvhtree import BVHTree
    own = lambda q: np.cumsum([0] + [len(p.tri) for p in q])
    def pushed(low, over, by=True):
        reach = .028 if over.name not in ('coat', 'coat2', 'raincoat') else .050
        t = BVHTree.FromPolygons(over.v.tolist(), over.tri.tolist()); a, b = over.v.min(0) - reach, over.v.max(0) + reach; n = low.nrm if low.nrm is not None else normals(low.v, low.tri); move, ins, out = np.zeros(len(low.v)), 0, 0
        for j in np.nonzero(((low.v > a) & (low.v < b)).all(1))[0]:
            v, d = low.v[j], n[j]; h = t.ray_cast((v - d * .0002).tolist(), d.tolist(), reach)
            if h[0] is not None and h[1].dot(d.tolist()) > .1: ins += 1; move[j] = max(gap - h[3], 0); continue
            h = t.ray_cast((v + d * .0002).tolist(), (-d).tolist(), reach)
            if h[0] is not None and h[1].dot(d.tolist()) > .1: out += 1; move[j] = h[3] + gap
        t2 = BVHTree.FromPolygons(low.v.tolist(), low.tri.tolist()); m2 = np.zeros(len(low.v)); n2 = over.nrm if over.nrm is not None else normals(over.v, over.tri); a, b = low.v.min(0) - reach, low.v.max(0) + reach; far = np.zeros(len(low.v))
        for j in np.nonzero(((over.v > a) & (over.v < b)).all(1))[0]:          # and a corner of the outer one that lies under a face of the inner one
            d = n2[j]; h = t2.ray_cast((over.v[j] + d * .0002).tolist(), d.tolist(), .016)
            if h[0] is not None and h[1].dot(d.tolist()) > .3: f = low.tri[h[2]]; far[f] = np.maximum(far[f], h[3] + gap); out += .34
        return np.maximum(move, far), n, ins, out
    for i in 2 * list(range(len(LAYERS) - 1, 0, -1)):
        for o in [p for p in P if p.name == LAYERS[i]]:
            for q in [p for k in range(i) for p in P if p.name == LAYERS[k]]:
                if q.name == 'limbs' and o.name not in ('legs', 'gown', 'coat', 'coat2', 'raincoat'): continue
                low, over = q, o; move, n, ins, out = pushed(q, o)
                if ins + out < 6 or not out: continue
                if out > ins * 1.2:          # the other way round: it is worn over this
                    low, over = o, q; move, n, ins, out = pushed(o, q)
                    if out > ins * 1.2 or not out: continue
                key = np.round(low.canon * 1e5).astype(np.int64); _, inv = np.unique(key, axis=0, return_inverse=True); inv = inv.ravel(); one = lambda a: (lambda m: (np.maximum.at(m, inv, a), m)[1][inv])(np.zeros(inv.max() + 1)); move = one(move); e = np.unique(np.sort(np.concatenate([low.tri[:, [0, 1]], low.tri[:, [1, 2]], low.tri[:, [2, 0]]]), 1), axis=0)
                for _ in range(2): m = move.copy(); np.maximum.at(m, e[:, 0], move[e[:, 1]] * .6); np.maximum.at(m, e[:, 1], move[e[:, 0]] * .6); move = one(np.maximum(move, m))
                low.v = low.v - n * move[:, None]
                if os.environ.get('TELL'): print('  tucked', low.name, 'under', over.name, 'crossing', out, 'of', ins + out, 'at most %.1f mm' % (move.max() * 1000), flush=True)


def sunk(P):
    """What is under cloth sinks a little, more the farther in from where it comes out, so that an arm drawn back or a knee bent does not come through: the skin under everything
    (what is deep inside goes altogether), a shirt under what is worn over it."""
    SKIN = ('limbs', 'head', 'hands', 'nape'); OVER = ('waistcoat', 'coat', 'coat2', 'plates', 'bib', 'jacket')
    _sink([p for p in P if p.name in SKIN], [p for p in P if p.name not in SKIN and not getattr(p, 'made', False) and len(p.tri) > 60 and np.ptp(p.v[p.tri].reshape(-1, 3), axis=0).max() > .16], .013, .012, .050, True)
    _sink([p for p in P if p.name == 'top'], [p for p in P if p.name in OVER], .012, .010, .035, False)


def _sink(low, cloth, deep, near, far, gone):
    from scipy.spatial import cKDTree
    if not low or not cloth: return
    occ = np.concatenate([p.v[p.tri] for p in cloth]).astype(np.float32); seen, S = [], []
    for p in low:
        i = np.unique(p.tri); v = p.v[i]; n = norm(normals(p.v, p.tri)[i] if p.nrm is None else p.nrm[i]); o = np.zeros(len(i), np.float32); F.ao(len(occ), occ.reshape(-1).copy(), len(i), (v - n * .004).astype(np.float32).reshape(-1).copy(), n.astype(np.float32).reshape(-1).copy(), 64, 50.0, .0005, o); c = o < .10; S.append((p, i, n, c)); seen.append(v[~c])
    seen = np.concatenate(seen); O = cKDTree(seen) if len(seen) else None
    for p, i, n, c in S:
        k = smooth(O.query(p.v[i])[0], near, far) * c if O is not None else c.astype(float); p.v = p.v.copy(); p.v[i] = p.v[i] - n * (k * deep)[:, None]
        if gone: z = np.zeros(len(p.v), bool); z[i[k > .97]] = True; g = ~z[p.tri].all(1); (p.take(g) if g.sum() > 40 else None)


def self_occlusion(s, P, tri, b, size, al=None):
    """How much of the sky each texel sees past the rest of the person (within 12 cm), at a quarter of the size."""
    st = 4; sub, sb = tri[2::st, 2::st], b[2::st, 2::st]; yy, xx = np.nonzero(sub >= 0); ti = sub[yy, xx]; bb = sb[yy, xx]; V = np.concatenate([p.v[p.tri] for p in P]); N = np.concatenate([p.nrm[p.tri] for p in P]); w = np.stack([1 - bb.sum(1), bb[:, 0], bb[:, 1]], 1)
    pt = np.einsum('ij,ijk->ik', w, V[ti]).astype(np.float32); n = norm(np.einsum('ij,ijk->ik', w, N[ti])).astype(np.float32); occ = np.concatenate([p.v[p.tri] for p in al or P] + [h.v[h.tri[sample(h.style_cover, h.uv.mean(1))[:, 3] > .5]] if h.style_cover is not None else h.v[h.tri] for h in s.hair if h.occ > 0]).astype(np.float32); o = np.zeros(len(pt), np.float32); F.ao(len(occ), occ.reshape(-1).copy(), len(pt), pt.reshape(-1).copy(), n.reshape(-1).copy(), 40, .12, .0015, o)
    a = np.zeros(sub.shape, np.float32); k = np.zeros(sub.shape, np.float32); a[yy, xx] = o; k[yy, xx] = 1; ga, gk = cv2.GaussianBlur(a, (0, 0), .8), cv2.GaussianBlur(k, (0, 0), .8); a = np.where(k > 0, ga / np.maximum(gk, 1e-4), 0); i = ndimage.distance_transform_edt(k == 0, return_distances=False, return_indices=True); a = a[i[0], i[1]]; return cv2.resize(a, (size, size), interpolation=cv2.INTER_LINEAR)


def grid(c, x, fill=0.0): g = np.full((c.size, c.size), fill, np.float32); g[c.yy, c.xx] = x; return g
def blur(c, x, mm):
    """[x] softened over [mm] millimetres of the cloth, inside its piece only."""
    s = max(.3, mm / c.mm); g = grid(c, x); m = c.mask.astype(np.float32); return (cv2.GaussianBlur(g, (0, 0), s) / np.maximum(cv2.GaussianBlur(m, (0, 0), s), 1e-3))[c.yy, c.xx]
def relief(c):
    """The slopes of [c].height (metres) as an addition to the normals."""
    g = grid(c, c.height); m = c.mask; k = 1000.0 / c.mm; dx = (np.roll(g, -1, 1) - np.roll(g, 1, 1)) * .5 * k; dy = (np.roll(g, -1, 0) - np.roll(g, 1, 0)) * .5 * k; ok = m & np.roll(m, 1, 0) & np.roll(m, -1, 0) & np.roll(m, 1, 1) & np.roll(m, -1, 1); dx, dy = np.where(ok, dx, 0), np.where(ok, dy, 0); return np.stack([-dx[c.yy, c.xx], dy[c.yy, c.xx], np.zeros(c.n)], 1).astype(np.float32)
def edge(c):
    """Millimetres to the edge of the island (a seam or a hem)."""
    if not hasattr(c, '_edge'): m = np.zeros((c.size, c.size), np.uint8); m[c.yy, c.xx] = 1; c._edge = np.maximum(0, cv2.distanceTransform(m, cv2.DIST_L2, 5)[c.yy, c.xx] - 6) * c.mm
    return c._edge
def hemline(c):
    """Millimetres to the nearest open edge of the piece (a hem, a cuff, the neck), and which open edge that is (its place on the standard body)."""
    if not hasattr(c, '_hem'):
        p = c.piece; fi, co = border(p)
        if not len(fi): c._hem = (np.full(c.n, 999., np.float32), np.zeros((c.n, 3), np.float32)); return c._hem
        a, b = p.canon[p.tri[fi, co]], p.canon[p.tri[fi, (co + 1) % 3]]; k = np.linspace(0, 1, 12)[:, None, None]; pts = (a[None] * (1 - k) + b[None] * k).reshape(-1, 3); d, i = cKDTree(pts).query(c.P, distance_upper_bound=.08, workers=2); far = ~np.isfinite(d); i[far] = 0; q = pts[i].astype(np.float32); q[far] = 0; c._hem = (np.where(far, 999, d * 1000).astype(np.float32), q)
    return c._hem


@functools.lru_cache(None)
def _noise(seed, n=512):
    r = np.random.RandomState(seed); f = np.fft.fft2(r.randn(n, n)); y, x = np.meshgrid(np.fft.fftfreq(n), np.fft.fftfreq(n), indexing='ij'); q = np.hypot(x, y); q[0, 0] = 1; a = np.real(np.fft.ifft2(f / q ** 1.2 * (q > 2 / n))); a = (a - a.mean()) / a.std(); return a.astype(np.float32)
@functools.lru_cache(None)
def _grain(seed, n=512): a = np.random.RandomState(seed).randn(n, n).astype(np.float32); return a
def cloud(c, size, seed=0, of=None):
    """Soft noise, about -1..1, its largest shapes [size] metres; laid through the body's space from three sides."""
    P = c.P if of is None else of; g = _noise(seed + c.person.seed); n = g.shape[0]; w = np.abs(c.N) ** 3; w /= w.sum(1, keepdims=True); o = np.zeros(c.n, np.float32); k = n / (size * 4)
    for ax, (a, b) in enumerate(((2, 1), (0, 2), (0, 1))): o += w[:, ax] * cv2.remap(g, (P[:, a] * k + 97 * ax).astype(np.float32).reshape(-1, 1) % n, (P[:, b] * k + 31 * ax).astype(np.float32).reshape(-1, 1) % n, cv2.INTER_LINEAR, borderMode=cv2.BORDER_WRAP).ravel() if c.n < 32000 else w[:, ax] * _wrap(g, P[:, a] * k + 97 * ax, P[:, b] * k + 31 * ax)
    return o * .5
def _wrap(g, x, y):
    n = g.shape[0]; x = x % n; y = y % n; x0 = x.astype(np.int32); y0 = y.astype(np.int32); fx, fy = (x - x0), (y - y0); x0 %= n; y0 %= n; x1, y1 = (x0 + 1) % n, (y0 + 1) % n; return ((g[y0, x0] * (1 - fx) + g[y0, x1] * fx) * (1 - fy) + (g[y1, x0] * (1 - fx) + g[y1, x1] * fx) * fy).astype(np.float32)
def grain(c, seed=0): g = _grain(seed); return g[c.yy % 512, c.xx % 512]


def save(s, out, scale=1.0, tex=2048, ntex=1024, htex=2048):
    """Writes <out>/<name>.gltf, .bin and the pictures; the hair as a second surface with the picture of its style (hair/<style>.png), tinted."""
    for p in s.pieces + s.hair:
        if not np.isfinite(p.v).all() or not np.isfinite(p.nrm).all() or not np.isfinite(p.W).all(): print('Error: NaN in', p.name, (~np.isfinite(p.v)).any(1).sum(), (~np.isfinite(p.nrm)).any(1).sum(), (~np.isfinite(p.W)).any(1).sum())
    b = K.build(s.kind); order = b['order']; os.makedirs(out, exist_ok=True); n = s.name; blob = bytearray(); views, acc = [], []
    def put(a, ty, comp, target=None, mm=False):
        while len(blob) % 4: blob.append(0)
        views.append(dict(buffer=0, byteOffset=len(blob), byteLength=a.nbytes, **({'target': target} if target else {}))); blob.extend(a.tobytes()); d = dict(bufferView=len(views) - 1, componentType=comp, count=len(a), type=ty)
        if mm: d.update(min=[float(x) for x in a.min(0)], max=[float(x) for x in a.max(0)])
        acc.append(d); return len(acc) - 1
    def surface(ps, uvs, vcol=False):
        V = np.concatenate([p.v[p.tri].reshape(-1, 3) for p in ps]); N = np.concatenate([p.nrm[p.tri].reshape(-1, 3) for p in ps]); W = np.concatenate([p.W[p.tri].reshape(-1, len(order)) for p in ps]); U = np.concatenate([u.reshape(-1, 2) for u in uvs]); C = np.concatenate([p.vcol[p.tri].reshape(-1, 3) for p in ps]) if vcol else None; key = np.concatenate([np.round(V * 1e5), np.round(U * 1e5), np.round(N * 100)], 1).astype(np.int64); _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True); inv = inv.ravel()
        # in the order they come, for the graphics card's sake
        rank = np.argsort(np.argsort(first)); first = np.sort(first); inv = rank[inv]; W = W[first]; j = np.argsort(-W, 1)[:, :4]; w = np.take_along_axis(W, j, 1); w[w < .01] = 0; w /= w.sum(1, keepdims=True); j[w == 0] = 0
        t = inv.reshape(-1, 3); t = t[(t[:, 0] != t[:, 1]) & (t[:, 1] != t[:, 2]) & (t[:, 0] != t[:, 2])]
        return dict(attributes=dict(POSITION=put(V[first].astype('<f4'), 'VEC3', 5126, 34962, True), NORMAL=put(norm(N[first]).astype('<f4'), 'VEC3', 5126, 34962), TEXCOORD_0=put(U[first].astype('<f4'), 'VEC2', 5126, 34962), JOINTS_0=put(j.astype(np.uint8), 'VEC4', 5121, 34962), WEIGHTS_0=put(w.astype('<f4'), 'VEC4', 5126, 34962), **({'COLOR_0': put(np.concatenate([C[first].clip(0, 1), np.ones((len(first), 1))], 1).astype('<f4'), 'VEC4', 5126, 34962)} if vcol else {})), indices=put(t.ravel().astype('<u4' if len(first) > 65535 else '<u2'), 'SCALAR', 5125 if len(first) > 65535 else 5123, 34963))
    prims, images, mats = [], [], []
    for g, tag in (('Person', ''), ('Head', '_head')):
        ps = [p for p in s.pieces if getattr(p, 'group', 'Person') == g]
        if ps: i = len(images); images += ['%s%s_%s.jpg' % (n, tag, x) for x in ('color', 'normal', 'rough')]; size = s.pics[g][0].shape[0]; prims.append(dict(surface(ps, [p.at / size for p in ps]), material=len(mats))); mats.append(dict(name=g, pbrMetallicRoughness=dict(baseColorTexture=dict(index=i), metallicRoughnessTexture=dict(index=i + 2), metallicFactor=0.0, roughnessFactor=1.0), normalTexture=dict(index=i + 1)))
    styles = {}
    for p in s.hair: styles.setdefault((p.style, tuple(p.tint)), []).append(p)
    for (st, tint), ps in styles.items():
        uv = [np.stack([p.uv[:, :, 0], 1 - p.uv[:, :, 1]], 2) for p in ps]; own = st == 'strands'; prims.append(dict(surface(ps, uv, own), material=len(mats))); i = len(images); images += ['hair/%s.png' % st, 'hair/%s_n.jpg' % st]
        mats.append(dict(name='Strands' if own else 'Hair', normalTexture=dict(index=i + 1), alphaMode='MASK', alphaCutoff=.4, doubleSided=True, pbrMetallicRoughness=dict(baseColorTexture=dict(index=i), baseColorFactor=[float(x) ** 2.2 for x in tint] + [1.0], metallicFactor=0.0, roughnessFactor=float(getattr(ps[0], 'gloss', .55)))))
    ibm = np.stack([np.linalg.inv(b['A'][k]).T for k in order]).astype('<f4').reshape(-1, 16); ib = put(ibm, 'MAT4', 5126); nodes = []; ix = {k: i for i, k in enumerate(order)}
    for k in order:
        par = b['parent'][k]; m = np.linalg.inv(b['T'][par]) @ b['T'][k] if par else b['T'][k]; q = to_quat(m[:3, :3]); nodes.append(dict(name=k, translation=[float(x) for x in m[:3, 3]], rotation=[float(x) for x in q], **({'children': [ix[c] for c in order if b['parent'][c] == k]} if any(b['parent'][c] == k for c in order) else {})))
    nodes += [dict(name='Body', mesh=0, skin=0), dict(name='Rig', children=[ix[order[0]], len(nodes)])]
    j = dict(asset=dict(version='2.0', generator='tools/assets/people ' + __import__('hashlib').md5(bytes(blob)).hexdigest()[:12]), scene=0, scenes=[dict(nodes=[len(nodes) - 1])], nodes=nodes, meshes=[dict(name='Body', primitives=prims)], skins=[dict(joints=list(range(len(order))), inverseBindMatrices=ib)], materials=mats, textures=[dict(source=i, sampler=0) for i in range(len(images))], images=[dict(uri=u) for u in images], samplers=[dict(magFilter=9729, minFilter=9987)], accessors=acc, bufferViews=views, buffers=[dict(uri=n + '.bin', byteLength=len(blob))])
    json.dump(j, open('%s/%s.gltf' % (out, n), 'w'), separators=(',', ':')); open('%s/%s.bin' % (out, n), 'wb').write(bytes(blob))
    def pic(a, size, q, name): a = (np.clip(a, 0, 1) * 255 + .5).astype(np.uint8); a = cv2.resize(a, (size, size), interpolation=cv2.INTER_AREA) if a.shape[0] != size else a; cv2.imwrite('%s/%s' % (out, name), a[:, :, ::-1], [cv2.IMWRITE_JPEG_QUALITY, q])
    import far; far.add(n, out)          # the lighter versions for farther away
    for g, i in zip([g for g in ('Person', 'Head') if g in s.pics], (0, 3)):
        c, no, ro, sk = s.pics[g][:4]; hd = g == 'Head'; pic(c, htex if hd else tex, 91, images[i]); pic(no * .5 + .5, htex if hd else ntex, 92, images[i + 1]); pic(np.stack([sk, ro, s.pics[g][5]], 2), htex // 2 if hd else ntex, 88, images[i + 2])
    return prims


def to_quat(R):
    w = math.sqrt(max(0, 1 + R[0, 0] + R[1, 1] + R[2, 2])) / 2; x = math.sqrt(max(0, 1 + R[0, 0] - R[1, 1] - R[2, 2])) / 2; y = math.sqrt(max(0, 1 - R[0, 0] + R[1, 1] - R[2, 2])) / 2; z = math.sqrt(max(0, 1 - R[0, 0] - R[1, 1] + R[2, 2])) / 2
    if w > 1e-4: x, y, z = math.copysign(x, R[2, 1] - R[1, 2]), math.copysign(y, R[0, 2] - R[2, 0]), math.copysign(z, R[1, 0] - R[0, 1])
    else:   # half a turn
        k = max(range(3), key=lambda i: R[i, i]); v = [x, y, z]
        for i in range(3):
            if i != k: v[i] = math.copysign(v[i], R[i, k] + R[k, i])
        x, y, z = v
    q = np.array([x, y, z, w]); return q / np.linalg.norm(q)


def zhen_mask(s, out):
    """For zhen_body.gdshader: where his shirt (red), his forearms (green) and his hands (blue) are, each times how lit the cloth or the skin is there."""
    import wardrobe; size = s.col.shape[0]; m = np.zeros((size, size, 3), np.float32); L = s.col.mean(2); f = wardrobe.arm_at(s)
    for p in s.pieces:
        if p.name not in ('top', 'limbs', 'hands'): continue
        k = (s.tri >= p.t0) & (s.tri < p.t0 + len(p.tri)); med = np.percentile(L[k], 75); v = np.clip(L / med * .95, .42, 1.1)
        if p.name == 'limbs': t = f(p.centre()); arm = np.zeros(s.tri.max() + 2, bool); arm[p.t0:p.t0 + len(p.tri)] = (t > .3) & (np.abs(p.centre()[:, 0]) > .22); k &= arm[np.maximum(s.tri, 0)]
        c = {'top': 0, 'limbs': 1, 'hands': 2}[p.name]; m[:, :, c][k] = v[k]
    cv2.imwrite('%s/%s_mask.png' % (out, s.name), cv2.resize((np.clip(m, 0, 1) * 255).astype(np.uint8), (1024, 1024), interpolation=cv2.INTER_AREA)[:, :, ::-1])
