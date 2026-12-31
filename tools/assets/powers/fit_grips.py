#!/usr/bin/env python3
"""WP-220: how Zhen's hand closes round a handle: python3 tools/assets/powers/fit_grips.py -> the table GRIPS of game/player/fp_arms/hand_poses.gd. The arm of the powers
(assets/powers/arm_r.glb) is laid with its palm on a handle, and every finger bent joint by joint until its flesh touches: round bars from 2 to 15 cm thick, and the upright grip of a
pistol. The thumb is searched for: over the first finger, not through it. Hand space: the wrist at the origin, fingers to -Z, the back of the hand +Y, the thumb on -X."""
import json, math, os, struct, sys
import numpy as np
from scipy.spatial import cKDTree
ROOT = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../../..'); CH = ['Index', 'Middle', 'Ring', 'Little', 'Thumb']
d = open(ROOT + '/assets/powers/arm_r.glb', 'rb').read(); n = struct.unpack('<I', d[12:16])[0]; j = json.loads(d[20:20 + n]); blob = d[28 + n:]
def acc(i): a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; k = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}[a['type']]; t = {5121: np.uint8, 5123: np.uint16, 5126: np.float32}[a['componentType']]; return np.frombuffer(blob, t, a['count'] * k, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, k)
def rq(q): X, Y, Z, W = q; return np.array([[1 - 2 * (Y * Y + Z * Z), 2 * (X * Y - Z * W), 2 * (X * Z + Y * W)], [2 * (X * Y + Z * W), 1 - 2 * (X * X + Z * Z), 2 * (Y * Z - X * W)], [2 * (X * Z - Y * W), 2 * (Y * Z + X * W), 1 - 2 * (X * X + Y * Y)]])
nd = j['nodes']; names = [x['name'] for x in nd]; hand = [m for m in j['meshes'] if m['name'] == 'Hand'][0]['primitives'][0]['attributes']; P, J, W = acc(hand['POSITION']).astype(float), acc(hand['JOINTS_0']).astype(int), acc(hand['WEIGHTS_0']).astype(float)
jn = j['skins'][0]['joints']; IBM = acc(j['skins'][0]['inverseBindMatrices']).reshape(-1, 4, 4).transpose(0, 2, 1).astype(float); par = {c: i for i, x in enumerate(nd) for c in x.get('children', [])}; BN = [names[i] for i in jn]; WB = np.zeros((len(P), len(jn))); np.add.at(WB, (np.arange(len(P))[:, None], J), W)
def rx(a): c, s = math.cos(a), math.sin(a); return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])
def ry(a): c, s = math.cos(a), math.sin(a); return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
def rz(a): c, s = math.cos(a), math.sin(a); return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])
R = math.radians


def bones(f):
    """World matrices of all bones (the hand at rest) with the fingers at [f], as PowerHands sets them."""
    M = {}
    def go(i):
        nm = names[i]
        if nm in M: return M[nm]
        x = nd[i]; m = np.eye(4); m[:3, :3] = rq(x.get('rotation', [0, 0, 0, 1])); m[:3, 3] = x.get('translation', [0, 0, 0])
        if nm[:-1] in CH:
            k, a = f[CH.index(nm[:-1])], int(nm[-1]) - 1; q = m[:3, :3]
            if a == 0: q = q @ ry(R(k[3]))
            q = q @ rx(R(-k[a]))
            if a == 0 and k[4]: q = q @ rz(R(k[4]))
            m[:3, :3] = q
        M[nm] = (go(par[i]) @ m) if par.get(i) in jn else m; return M[nm]
    for i in jn: go(i)
    return M
def flesh(f, sel=None):
    M = bones(f); S = np.stack([M[b] @ IBM[k] for k, b in enumerate(BN)]); i = slice(None) if sel is None else sel; T = np.einsum('ij,jkl->ikl', WB[i], S); return np.einsum('ikl,il->ik', T[:, :3, :3], P[i]) + T[:, :3, 3], M
seg = {b: np.nonzero(WB[:, k] > .55)[0] for k, b in enumerate(BN)}


def fit(sdf, C, h, start, only=None):
    """[sdf](points relative to the handle's middle, in the handle's own axes): how far outside. Bends each finger until it touches."""
    A = np.stack([h, np.array([0, 1.0, 0]), np.cross(h, [0, 1.0, 0])], 1); D = lambda Q: sdf((Q - C) @ A); f = [list(x) for x in start]
    for i, c in enumerate(CH[:4]):
        if only is not None and i in only: continue
        for a, top in ((0, 96), (1, 108), (2, 72)):
            best = f[i][a]
            for deg in np.arange(f[i][a], top + .1, 2.0):
                f[i][a] = float(deg); hit = False
                for b in range(a, 3):
                    v, _ = flesh(f, seg[c + str(b + 1)])
                    if D(v).min() < -.0008: hit = True; break
                if hit: break
                best = float(deg)
            f[i][a] = best
    # the thumb: over the first finger's middle bone, its flesh outside the handle and the fingers
    _, M = flesh(f, seg['Index1']); fing = np.concatenate([seg[c + str(b)] for c in CH[:3] for b in (1, 2, 3)]); fv, M = flesh(f, fing); tree = cKDTree(fv); mid = (M['Index2'][:3, 3] + M['Index3'][:3, 3]) / 2; pal = np.nonzero(WB[:, BN.index('Hand')] > .8)[0]; tv = np.concatenate([seg['Thumb2'], seg['Thumb3']]); tv = tv[::3]; r = np.random.RandomState(4); best = (1e9, None)
    ax = lambda q: (q - C) - np.outer((q - C) @ h, h)
    front = np.array([0, -1.0, 0]); front -= h * (front @ h); front /= np.linalg.norm(front); at = (mid - C) @ h + .012   # round to the far side of the handle, beside or over the first finger
    def cost(t):
        g = f[:4] + [list(t)]; v, M = flesh(g, tv); o = D(v); dd, _ = tree.query(v); tip = M['Thumb3'][:3, 3] + M['Thumb3'][:3, :3] @ np.array([0, 0, -.015]); q = tip - C; al = q @ h; q = q - h * al; rad = q / np.linalg.norm(q); return abs(D(tip[None])[0] - .0085) + .020 * (1 - rad @ front) + .25 * abs(al - at) + np.clip(.0005 - o, 0, 1).sum() * 1.2 + np.clip(.0030 - dd, 0, 1).sum() * 1.6 + abs(t[4]) * .00010 + abs(t[3]) * .00005 + max(0, -t[1]) * .0004 + max(0, -t[2]) * .0004
    lo, hi = np.array([-25, 0, 0, -45, -50]), np.array([75, 70, 75, 40, 50]); x = np.array([26, 30, 26, -6, 0.0]); best = (cost(x), x)
    for s in (1.0, .5, .25, .12, .06):
        for _ in range(260): y = np.clip(best[1] + r.randn(5) * (hi - lo) * .22 * s, lo, hi); c = cost(y); best = (c, y) if c < best[0] else best
    f[4] = [float(x) for x in best[1]]; v, _ = flesh(f); o = D(v); return f, best[0], float(o.min())


def palm_y(sdf_r, z0, x0, h):
    """How low the palm hangs over the handle's back: the handle is pressed 2 mm into it."""
    pal = np.nonzero(WB[:, BN.index('Hand')] > .75)[0]; Q = P[pal]; s = np.cross(h, [0, 1.0, 0]); q = (Q - [x0, 0, z0]); m = (np.abs(q @ s) < sdf_r * .8) & (np.abs(q @ h) < .040) & (Q[:, 1] < 0); return np.percentile(Q[m][:, 1], 6)


out = {}
for r in (.010, .0135, .017, .020, .023, .0265, .031, .036, .045, .058, .075):
    b = R(20); h = np.array([-math.cos(b), 0, -math.sin(b)]); z0 = -.082 + .25 * (.02 - r); y = palm_y(r, z0, .004, h); C = np.array([.004, y - r + .0022, z0]); sdf = lambda q, r=r: np.hypot(q[:, 1], q[:, 2]) - r
    f, c, o = fit(sdf, C, h, [[8, 8, 8, -4, 0], [8, 8, 8, -1, 0], [8, 8, 8, 3, 0], [8, 8, 8, 8, 0], [20, 20, 20, 0, 0]]); out['%.4f' % r] = (C, h, f); print('bar %.1f mm' % (r * 1000), 'middle', C.round(4), 'flex', [[round(v) for v in k] for k in f], 'thumb', round(c, 4), 'deepest %.1f mm' % (o * 1000))
def box(q, a=.0150, b=.0245, k=.008): d_ = np.abs(q[:, 1:3]) - [a - k, b - k]; return np.hypot(*np.maximum(d_, 0).T) + np.minimum(d_.max(1), 0) - k
b = R(12); h = np.array([-math.cos(b), 0, -math.sin(b)]); y = palm_y(.02, -.066, .006, h); C = np.array([.008, y - .0150 + .002, -.070])
for nm, only, first in (('grip', None, [8, 8, 8, -4, 0]), ('trigger', [0], [16, 26, 14, 7, 0])):
    f, c, o = fit(box, C, h, [first, [8, 8, 8, -1, 0], [8, 8, 8, 3, 0], [8, 8, 8, 7, 0], [20, 20, 20, 0, 0]], only); out[nm] = (C, h, f); print(nm, C.round(4), [[round(v) for v in k] for k in f], round(c, 4), 'deepest %.1f mm' % (o * 1000))
if '--show' in sys.argv:
    F_ = [m for m in j['meshes'] if m['name'] == 'Hand'][0]['primitives'][0]['indices']; a_ = j['accessors'][F_]; tri = acc(F_).reshape(-1, 3); np.savez('/tmp/grips.npz', tri=tri, **{'v_' + str(k): flesh(f)[0] for k, (C, h, f) in out.items()}, **{'c_' + str(k): np.concatenate([C, h]) for k, (C, h, f) in out.items()})
s = 'const GRIPS := {\n'
for k, (C, h, f) in out.items(): s += '\t%s: {"at": Vector3(%.4f, %.4f, %.4f), "axis": Vector3(%.4f, %.4f, %.4f), "fingers": [%s]},\n' % (('&"%s"' % k) if k[0] != '0' else k, *C, *h, ', '.join('[%s]' % ', '.join('%g' % round(v, 1) for v in x) for x in f))
s += '}\n'; p = ROOT + '/game/player/fp_arms/hand_poses.gd'; t = open(p).read()
if 'const GRIPS := {' in t: a = t.index('const GRIPS := {'); e = t.index('\n}\n', a) + 3; open(p, 'w').write(t[:a] + s + t[e:]); print('written')
else: print(s)
