"""WP-222: heads from scans. ICT's Face Model Light (USC Institute for Creative Technologies, MIT licence; source/ict) is a head measured on real people: a mean and the
ways people differ. A face here is a point among those people: draws round the ones who look as Taiwanese do. [head] sets it on a body of MakeHuman's: what it is as it was scanned
down to the jaw, the body's own neck and shoulders below, with nothing to see between; whatever hangs on the old head (caps, glasses, masks, collars) follows the new one."""
import functools, math, os, numpy as np, cv2
from scipy.spatial import cKDTree
from scipy.sparse import coo_matrix, diags
import human as H, skeleton as K
from person import *
import person as X
SRC = os.path.dirname(os.path.abspath(__file__)) + '/source/ict/head.npz'
SKIN = 11248                                              # points of the face, the skull, the neck and the shoulders; after them what is inside
PART = dict(face=(0, 9230), nape=(9230, 11144), mouth=(11144, 13226), socket=(13226, 14034), gums=(14034, 17006), teeth=(17006, 21496), lash=(25304, 26384))
L68 = [1225, 1888, 1052, 367, 1719, 1722, 2199, 1447, 966, 3661, 4390, 3927, 3924, 2608, 3272, 4088, 3443, 268, 493, 1914, 2044, 1401, 3615, 4240, 4114, 2734, 2509, 978, 4527, 4942, 4857, 1140, 2075, 1147, 4269, 3360, 1507, 1542, 1537, 1528, 1518, 1511, 3742, 3751, 3756, 3721, 3725, 3732, 5708, 5695, 2081, 0, 4275, 6200, 6213, 6346, 6461, 5518, 5957, 5841, 5702, 5711, 5533, 6216, 6207, 6470, 5517, 5966]
BALL = {1: (21451, 22221), -1: (23021, 23791)}            # the whites of the eyes, theirs left and right
SIZE = .955                                               # the scans' size against the bodies'


@functools.lru_cache(None)
def pack():
    d = dict(np.load(SRC)); d['I'] = d['I'].astype(np.float32) * d['Is'][:, None, None]; d['X'] = d['X'].astype(np.float32) * d['Xs'][:, None, None]; d['xn'] = [str(x) for x in d['xn']]
    for k in ('q', 'uq', 'mt', 'hi'): d[k] = d[k].astype(int)
    d['tt'], d['ut'] = {}, {}
    for n, (a, b) in PART.items(): d['tt'][n], d['ut'][n] = tris(d['q'][a:b], d['uq'][a:b])
    t = np.concatenate([d['tt']['face'], d['tt']['nape']]); e = np.unique(np.sort(np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]), 1), axis=0); A = coo_matrix((np.ones(len(e) * 2), (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), (SKIN, SKIN)).tocsr(); d['avg'] = diags(1 / np.maximum(np.asarray(A.sum(1)).ravel(), 1)) @ A; d['skin'] = t
    k = np.sort(np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]), 1); u, c = np.unique(k, axis=0, return_counts=True); b = np.unique(u[c == 1]); d['hem'] = b[d['Z'][b][:, 1] < -.09]                       # the open edge round the shoulders
    dd, ii = cKDTree(d['Z'][:SKIN]).query(d['Z'][SKIN:], k=10); w = 1 / (dd + 1e-4) ** 2; d['near'] = (ii, w / w.sum(1, keepdims=True)); return d
def smoothed(x, n):
    A = pack()['avg']
    for _ in range(n): x = x * .5 + (A @ x) * .5
    return x
def inner(x): i, w = pack()['near']; return np.concatenate([x, (x[i] * w[:, :, None]).sum(1)])          # what is inside goes with the skin next to it


def who(kind, n):
    """The [n]th man ('m') or woman ('w') of the casting sheet: numbers of the ways to differ."""
    d = pack(); a = d['men' if kind == 'm' else 'women']; return a * 1.5 if n == 0 else a * 1.35 + .82 * np.random.RandomState((1000 if kind == 'm' else 2000) + n - 1).randn(100)[:len(a)]
MOODS = dict(smile=(('mouthSmile_L', .9), ('mouthSmile_R', 1.0), ('cheekSquint_L', .35), ('cheekSquint_R', .35)), stern=(('browDown_L', 1.0), ('browDown_R', .9), ('mouthPress_L', .5), ('mouthPress_R', .5)), sad=(('browInnerUp_L', .8), ('browInnerUp_R', .7), ('mouthFrown_L', .7), ('mouthFrown_R', .8)),
             tired=(('eyeBlink_L', .24), ('eyeBlink_R', .27), ('browInnerUp_L', .2), ('browInnerUp_R', .2)), wide=(('eyeWide_L', 1.0), ('eyeWide_R', 1.0), ('browOuterUp_L', .3), ('browOuterUp_R', .3)), brows=(('browOuterUp_L', 1.0), ('browOuterUp_R', .8), ('browInnerUp_L', .5), ('browInnerUp_R', .5)), squint=(('eyeSquint_L', 1.0), ('eyeSquint_R', 1.0)), open_=(('jawOpen', 1.0),))
def gap(g): return max(g[L68[a], 1] - g[L68[b], 1] for a, b in ((61, 67), (62, 66), (63, 65)))
def shape(w, mood={}):
    """The head in centimetres, as scanned: the mean, the person, what the face says."""
    d = pack(); g = d['v'] + np.tensordot(w, d['I'], 1)
    for m, k in mood.items():
        for n, a in MOODS.get(m, ((m, 1.0),)): g = g + d['X'][d['xn'].index(n)] * (a * k)
    if not mood.get('open_') and 'jawOpen' not in mood:                # a mouth at rest is shut
        q = d['X'][d['xn'].index('mouthPress_L')] + d['X'][d['xn'].index('mouthPress_R')]
        for _ in range(12):
            if gap(g) < -.012: break
            g = g + q * .08
    return g


def set_on(p, w, mood={}, own=.45, lean=(0, 0, 0)):
    """The scanned head on the person's body, and the body's own head moved to it. [own]: how much of what the body says of the head (age, weight) shows in the scanned one."""
    d = pack(); J, J0 = p.J['Head'], K.build('men')['J']['Head']; hv, hi, Z = d['hv'], d['hi'], d['Z']; q = p.v[hi] - J; m = hv[:, 1] > -.07; a, b = hv[m], q[m]; ca, cb = a.mean(0), b.mean(0); k = np.sqrt(((b - cb) ** 2).sum() / ((a - ca) ** 2).sum())
    put = lambda x: (x - ca) * k + cb; piv = np.array([0, -.045, .02]); g = shape(w, mood) * .01; g = put((d['s'] * g @ d['R'].T + d['t'] - piv) * SIZE + piv); t0 = put(Z)
    on = p.v - J; back = np.zeros((len(p.v), 3)); back[hi] = put(hv); mt, mw = d['mt'][:SKIN], d['mw'][:SKIN][:, :, None]; Q = (on[mt] * mw).sum(1); r = Q - (back[mt] * mw).sum(1)      # where the body's skin is under every point; how that differs from the standard head's
    r = inner(smoothed(r, 24)); g = g + r * own
    p.face_turn = d['R'].T * float(d['s'] * SIZE * k * .01)                      # (from the scan's centimetres to this body's metres: lips.py)
    h = Z[:SKIN, 1] + .31 * Z[:SKIN, 2]; f = smooth(-h, .060, .118)[:, None]; n = norm((p.nrm[mt] * mw).sum(1)); s = g[:SKIN].copy(); base = Q + n * .0004
    s = s * (1 - f) + base * f; mid = smoothed(s, 6); e = (f * (1 - f) * 4); s = s * (1 - e) + mid * e; g = np.concatenate([s, g[SKIN:]])
    # the lids lie on the eyeballs, not in them
    p.balls = {}
    for sg, (a, b) in BALL.items():
        v = g[a:b]; A = np.concatenate([v * 2, np.ones((len(v), 1))], 1); sol = np.linalg.lstsq(A, (v ** 2).sum(1), rcond=None)[0]; c = sol[:3]; R = math.sqrt(sol[3] + c @ c); p.balls[sg] = (c + J, R)
        x = g[:14062] - c; l = np.linalg.norm(x, axis=1); ax = np.array([.05 * sg, -.01, 1.0]); ax /= np.linalg.norm(ax); al = np.arccos(np.clip((x @ ax) / l, -1, 1)); lim = R + dome(al, R) + .0004; z = l < lim; z &= l > R * .5; g[:14062][z] = c + x[z] / l[z, None] * lim[z, None]
    # the body's own head (nobody sees it) follows, for what is hung on it
    D = g[:SKIN] - Q; kd = cKDTree(Q); dd, ii = kd.query(on, k=6, distance_upper_bound=.05); ok = np.isfinite(dd[:, 0]); ii[~np.isfinite(dd)] = 0; wt = np.where(np.isfinite(dd), 1 / (dd + .0015) ** 2, 0); wt /= np.maximum(wt.sum(1, keepdims=True), 1e-9); mv = (D[ii] * wt[:, :, None]).sum(1); p.v = p.v.copy(); p.v[ok] += mv[ok]; p.nrm = normals(p.v, p.bt)
    p.face = g + J; p.fcanon = Z + J0; p.fW = inner_W(p, mt, d['mw'][:SKIN]); p.fn = f[:, 0]; N = normals(p.face[:SKIN], d['skin']); N = norm(N * (1 - f) + norm((p.nrm[mt] * mw).sum(1)) * f); p.fN = N
    # the body's faces that the new skin covers
    ring = np.zeros(SKIN, bool); ring[d['hem']] = True
    for _ in range(2): ring |= (d['avg'] @ ring.astype(float)) > 0
    dist, j = cKDTree(Z[:SKIN]).query(hv); cov = np.zeros(len(p.v), bool); cov[hi] = (dist < .016) & ~ring[j]; p.covered = cov; return p
def inner_W(p, mt, mw):
    W = (p.W[mt] * mw[:, :, None]).sum(1); W = np.concatenate([W, np.zeros((len(pack()['Z']) - SKIN, W.shape[1]), W.dtype)]); o = K.build(p.kind)['order'].index('Head'); W[SKIN:, o] = 1; return (W / W.sum(1, keepdims=True)).astype(np.float32)


# --- the pieces -------------------------------------------------------------------------------------------------------
_U = [0, .0244, .0452, .0646, .0839, .1046, .127, .1508, .1754, .2005, .2261, .2522, .2789, .3067, .3361, .3663, .3963, .4246, .4509, .4758, .5]
_V = [0, .0231, .0479, .0744, .1018, .1298, .1582, .1875, .2182, .2498, .2802, .3091, .3367, .363, .3887, .4145, .4409, .4681, .4964, .5254, .5541, .5821, .6092, .6353, .6599, .6827, .7035, .7236, .7439, .7647, .7864, .809, .8314, .8524, .8714, .8896, .9091, .9307, .954, .9774, 1]
def tile(uv):
    """The scan's picture of the face, evened out: a millimetre of the face as large everywhere, of the neck and the shoulders half that."""
    o = uv.copy(); x = np.linspace(0, 1, 41); o[..., 0] = np.interp(uv[..., 0], x, np.r_[_U, 1 - np.array(_U[-2::-1])]); o[..., 1] = 1 - np.interp(1 - uv[..., 1], x, _V); return o
def rims(v):
    """How much of the mesh must stay, a point: all of it at the lips, the lids and the nostrils (1), which must close and curve; less elsewhere."""
    L = v[L68]
    def line(i, closed=True, n=8): P = L[i]; Q = np.roll(P, -1, 0) if closed else P[1:]; P = P if closed else P[:-1]; return np.concatenate([P + (Q - P) * t for t in np.linspace(0, 1, n)])
    far = lambda *l: cKDTree(np.concatenate(l)).query(v)[0]; k = np.full(len(v), .30); w = far(line(np.arange(27, 36), False), line(np.arange(48, 60)), line(np.arange(36, 42)), line(np.arange(42, 48))); k = np.maximum(k, .30 + .4 * (1 - smooth(w, .006, .016)))
    import grow; k[:SKIN][grow._ears()[1]] = .62
    k[(far(line(np.arange(60, 68))) < .006) | (far(line(np.arange(48, 60))) < .003) | (far(line(np.arange(36, 42)), line(np.arange(42, 48))) < .003) | (far(line(np.arange(31, 36), False)) < .003)] = 1; return k
@functools.lru_cache(None)
def slim(n, faces):
    """A part of the scan with [faces] triangles, thinned on the mean face, the same for everybody: which three points and how much of each make every new point; triangles, texture."""
    from mathutils.bvhtree import BVHTree
    d = pack(); t, u = d['tt'][n], d['vt'][d['ut'][n]].astype(float); v = ((d['v'] + np.tensordot(d['men'] + d['women'], d['I'], 1) * .7) * .01).astype(float); ok = v[t].mean(1)[:, 2] > (.070 if n in ('teeth', 'gums') else -9); t, u = t[ok], u[ok]          # (the back teeth are never seen)
    q = Piece(n, v, v, np.zeros((len(v), 1), np.float32), t, u, nrm=np.zeros_like(v)).take(np.ones(len(t), bool)); keep = rims(v)[np.unique(t)] if n in ('face', 'mouth') else None; r = reduce(q, faces, keep, True) if len(t) > faces else q
    tr = BVHTree.FromPolygons(v.tolist(), t.tolist()); I, W = np.zeros((len(r.v), 3), int), np.zeros((len(r.v), 3))
    for i, x in enumerate(r.v):
        loc, _, f, _ = tr.find_nearest(x.tolist()); a, b, c = v[t[f]]; e1, e2, k = b - a, c - a, np.array(loc) - a; d00, d01, d11, d20, d21 = e1 @ e1, e1 @ e2, e2 @ e2, k @ e1, k @ e2; z = d00 * d11 - d01 * d01 + 1e-20; y, w = (d11 * d20 - d01 * d21) / z, (d00 * d21 - d01 * d20) / z; g = np.clip([1 - y - w, y, w], 0, 1); I[i], W[i] = t[f], g / g.sum()
    return I, W, r.tri, r.uv
def part(p, n, name, paint, dens, budget=None):
    I, W, t, u = slim(n, budget or 10 ** 9); at = lambda a: (a[I] * W[:, :, None]).sum(1); d = pack()
    if n in ('face', 'nape'):
        N = np.zeros((len(p.face), 3)); N[:SKIN] = p.fN; nr = norm(at(N)); near = I[np.arange(len(I)), W.argmax(1)]; hid = np.zeros(len(p.face), bool); hid[:len(d['mt'])] = p.hidden[d['mt']].all(1); ts = d['skin']
        for _ in range(4): open_ = ~hid[ts].all(1); hid[ts[open_].ravel()] = False          # (what is left out begins well below the edge of the cloth)
        gone = hid[near][t].all(1)
    else: nr = norm(at(normals(p.face, d['tt'][n]))); gone = np.zeros(len(t), bool)
    q = Piece(name, at(p.face), at(p.fcanon), at(p.fW).astype(np.float32), t.copy(), u.copy(), paint, dens, nrm=nr).take(~gone); q.group = 'Head'; q.from_ = n; p.pieces.append(q); return q
def dome(al, R):
    """How far the clear front of an eye stands out from the ball, [al] from its middle."""
    rc = .0079; ri = .0060; h0 = math.sqrt(R * R - ri * ri); z0 = h0 - math.sqrt(rc * rc - ri * ri); s, c = np.sin(al), np.cos(al); disc = np.maximum(rc * rc - (z0 * s) ** 2, 0); r = z0 * c + np.sqrt(disc); k = 1 - smooth(al, math.asin(ri / R) * .86, math.asin(ri / R) * 1.10); return np.maximum(r - R, 0) * k
def eyeball(p, sg, paint, look=(0, 0), dens=1.0):
    c, R = p.balls[sg]; ax = norm(np.array([.045 * sg + look[0], -.015 + look[1], 1.0])); e1 = norm(np.cross([0, 1, 0], ax)); e2 = np.cross(ax, e1); th = np.radians(np.array([0, 8, 16, 22, 26, 28.5, 31, 35, 44, 58, 74])); m = 24; V, U, N = [], [], []
    for a in th:
        for j in range(m):
            f = 2 * math.pi * j / m; q = ax * math.cos(a) + (e1 * math.cos(f) + e2 * math.sin(f)) * math.sin(a); V.append(q * (R + float(dome(np.array([a]), R)[0]))); r = a / th[-1] / 2; U.append((.5 + r * math.cos(f), .5 + r * math.sin(f)))
    V = np.array(V); T, UT = [], []
    for i in range(len(th) - 1):
        for j in range(m):
            a, b, c2, d2 = i * m + j, i * m + (j + 1) % m, (i + 1) * m + (j + 1) % m, (i + 1) * m + j
            for t in ((a, d2, c2), (a, c2, b)): T.append(t); UT.append([U[x] for x in t])
    T, UT = np.array(T), np.array(UT); ar = np.linalg.norm(np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]), axis=1) > 1e-12; T, UT = T[ar], UT[ar]; v = V + c; n = normals(V, T)
    if (n * norm(V)).sum(1).mean() < 0: T, UT, n = T[:, ::-1], UT[:, ::-1], -n
    W = np.zeros((len(v), p.fW.shape[1]), np.float32); W[:, K.build(p.kind)['order'].index('Head')] = 1; q = Piece('eye%s' % ('L' if sg > 0 else 'R'), v, v - p.J['Head'] + K.build('men')['J']['Head'], W, T, UT, paint, dens, nrm=n); q.ball = (c, R, ax, sg, th[-1]); q.group = 'Head'; p.pieces.append(q); return q


def skins(): import skins as s; return s
def marks():
    """The face's landmarks on the scan's own picture (u, v up): the 68 everybody uses."""
    d = pack(); a = {}; [a.__setitem__(int(i), u) for i, u in zip(d['tt']['face'].ravel(), d['vt'][d['ut']['face']].reshape(-1, 2))]; return np.array([a[i] for i in L68])


def plug(p, mouth=True):
    """A dark wall behind the lips and in the nose: nobody sees daylight through a head."""
    import extras; from paint import flat
    f = p.face[:9409]; f = f[(f[:, 2] - p.J['Head'][2] > .02)]; m = p.face[[L68[62], L68[66]]].mean(0); no = p.face[L68[33]]; x0 = abs(p.face[L68[54]][0] - p.face[L68[48]][0]) / 2 + .006; kd = cKDTree(f[:, :2]); P = []
    for y in np.linspace(m[1] - .012 if mouth else no[1] - .006, no[1] + .016, 7):
        row = []
        for x in np.linspace(-1, 1, 9): q = np.array([m[0] + x * x0, y]); i = kd.query_ball_point(q, .0065) or [kd.query(q)[1]]; row.append([q[0], y, f[i][:, 2].min() - .0035])
        P.append(row)
    P = np.array(P); Z = P[:, :, 2]; P[:, :, 2] = np.minimum(Z, cv2.blur(Z, (3, 3))); extras.sheet(p, 'plug', P, flat('#120605', 1.0, .2), 'Head', dens=.25); e = p.pieces[-1]; e.made = False; e.group = 'Head'
    if e.nrm[:, 2].mean() < 0: e.tri, e.uv, e.nrm = e.tri[:, ::-1].copy(), e.uv[:, ::-1].copy(), -e.nrm


def bare(p, face, limbs, hands, eyes, budget=(9600, 1500, 1600), dens=(1.75, 1.15, .8), feet=False, gape=0, detail=1.0):
    """The bare parts of a person with a scanned head: call after the clothes."""
    p.canon_top = p.canon[p.bt[(p.vt[p.buv].mean(1)[:, 0] > .63)]][:, :, 1].max(); J = p.J; Z = pack()['Z']; cov = p.covered[p.bt].all(1)
    fb = budget[0]; a = part(p, 'face', 'head', face, 1.0, int(fb * .86)); a.warp = tile; part(p, 'nape', 'nape', face, .30, int(fb * .14)); part(p, 'socket', 'socket', face, .22, 500); part(p, 'mouth', 'mouth', face if not gape else skins().maw, .10, 620 if not gape else 1300)
    if gape: part(p, 'teeth', 'teeth', skins().tooth, .20, 1800); part(p, 'gums', 'gums', skins().gum, .10, 900)
    plug(p, not gape)
    for sg in (1, -1): eyeball(p, sg, eyes, dens=1.25)
    p.body('hands', lambda c, u: (u[:, 1] < .2) & (u[:, 0] > .362) & (u[:, 0] < .765) & (np.abs(c[:, 0]) > .2) & (c[:, 1] > .6), hands, dens[1], budget[1])
    foot = (lambda c, u: (u[:, 0] < .362) | (u[:, 1] > .2) | (c[:, 1] < .6)) if feet else (lambda c, u: (u[:, 1] > .13) | ((c[:, 1] > .13) & (c[:, 1] < .6))); p.body('limbs', lambda c, u: foot(c, u) & ~((u[:, 0] < .158) & (u[:, 1] > .5) & (u[:, 1] < .66)) & ~cov & ~((u[:, 1] < .14) & (u[:, 0] > .755)) & (c[:, 1] < J['Neck'][1] + .03), limbs, dens[2], budget[2])
    p.pieces = [q for q in p.pieces if len(q.tri)]
