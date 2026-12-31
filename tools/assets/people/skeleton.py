"""WP-221: the people's two skeletons (men, women): the packs' bones and turns, which every clip is made for, with a real body's lengths (MakeHuman's joints).
All matrices are 4 x 4 of the world, glTF's axes: y up, facing +z, +x their left. T: the rest (arms out); A: the pose the bodies are modelled in, arms half down."""
import functools, os, numpy as np, json, struct
import human as H
HERE = os.path.dirname(os.path.abspath(__file__)); SIDE = ('L', 'R'); F5 = ('Index', 'Middle', 'Ring', 'Pinky', 'Thumb')
LIKE = {'men': 1.0, 'women': 0.907}   # the women's pack has legs for two metres: its skeleton and clips made smaller, so that both come out at 1.84 m
STD = {'men': H.macro(1, .5, .55, .45), 'women': H.macro(0, .5, .45, .45)}


def glb(f):
    d = open(f, 'rb').read(); n = struct.unpack('<I', d[12:16])[0]; return json.loads(d[20:20 + n])
def quat(q): X, Y, Z, W = q; return np.array([[1 - 2 * (Y * Y + Z * Z), 2 * (X * Y - Z * W), 2 * (X * Z + Y * W)], [2 * (X * Y + Z * W), 1 - 2 * (X * X + Z * Z), 2 * (Y * Z - X * W)], [2 * (X * Z - Y * W), 2 * (Y * Z + X * W), 1 - 2 * (X * X + Y * Y)]])
def unit(a): return a / (np.linalg.norm(a) + 1e-12)
def M4(R, t): m = np.eye(4); m[:3, :3] = R; m[:3, 3] = t; return m
def turn(a, b):
    """The least turn that takes direction [a] to [b]."""
    a, b = unit(a), unit(b); v = np.cross(a, b); c = a @ b
    if c < -0.9999: raise ValueError('opposite')
    K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); return np.eye(3) + K + K @ K / (1 + c)
def basis(a, b): a = unit(a); b = unit(b - a * (a @ b)); return np.stack([a, b, np.cross(a, b)], 1)


@functools.lru_cache(None)
def pack(kind):
    j = glb('%s/source/%s/clips.glb' % (HERE, kind)); n = j['nodes']; sk = j['skins'][0]['joints']; par = {c: i for i, x in enumerate(n) for c in x.get('children', [])}; W = {}
    def world(i):
        if i in W: return W[i]
        x = n[i]; m = M4(quat(x.get('rotation', [0, 0, 0, 1])) * np.array(x.get('scale', [1, 1, 1])), x.get('translation', [0, 0, 0])); W[i] = (world(par[i]) @ m) if i in par else m; return W[i]
    order = []
    def walk(i):
        if i in sk: order.append(i)
        for c in n[i].get('children', []): walk(c)
    walk([i for i in sk if par.get(i) not in sk][0])
    T = {}
    for i in order: m = world(i).copy(); m[:3, :3] /= np.linalg.norm(m[:3, :3], axis=0); T[n[i]['name'].replace('_', '.') if n[i]['name'][-2:] in ('_L', '_R') else n[i]['name']] = m
    nm = {i: (n[i]['name'].replace('_', '.') if n[i]['name'][-2:] in ('_L', '_R') else n[i]['name']) for i in order}
    return T, {nm[i]: nm.get(par.get(i)) for i in order}, [nm[i] for i in order]


# where the game's bones sit in MakeHuman's body
def joints_of(J):
    o = {'Abdomen': J['spine04____head'], 'Torso': (J['spine03____head'] + J['spine02____head']) / 2, 'Chest': J['spine01____head'], 'Neck': J['neck01____head'], 'Head': J['head____head']}
    for s in SIDE:
        o.update({'Shoulder.' + s: J['clavicle.%s____head' % s], 'UpperArm.' + s: J['upperarm01.%s____head' % s], 'LowerArm.' + s: J['lowerarm01.%s____head' % s], 'Wrist.' + s: J['wrist.%s____head' % s],
                  'UpperLeg.' + s: J['upperleg01.%s____head' % s], 'LowerLeg.' + s: J['lowerleg01.%s____head' % s], 'Foot.' + s: J['foot.%s____head' % s], 'Toe.' + s: J['toe2-1.%s____head' % s]})
        for k, f in enumerate(('Thumb', 'Index', 'Middle', 'Ring', 'Pinky')):
            for i in (1, 2, 3): o['%s%d.%s' % (f, i + (0 if f == 'Thumb' else 1), s)] = J['finger%d-%d.%s____head' % (k + 1, i, s)]
            o['%s%d.%s' % (f, 4 if f == 'Thumb' else 5, s)] = J['finger%d-3.%s____tail' % (k + 1, s)]
            if f != 'Thumb': o[f + '1.' + s] = J['metacarpal%d.%s____head' % (k, s)]
    return {k: np.array(v) for k, v in o.items()}


def floor(v): b = H.base(); return v[b[2][b[4] == 'body'].ravel()][:, 1].min()


@functools.lru_cache(None)
def build(kind):
    """-> dict(T, A (bone -> matrix), parent, order, joints (the standard body's, in the skeleton's metres), scale)."""
    P, par, order = pack(kind); P = {b: M4(m[:3, :3], m[:3, 3] * LIKE[kind]) for b, m in P.items()}; v = H.shape(STD[kind]); v[:, 1] -= floor(v); J = joints_of(H.joints(v)); s = P['UpperLeg.L'][1, 3] / J['UpperLeg.L'][1]; J = {k: x * s for k, x in J.items()}
    dz = P['UpperLeg.L'][2, 3] - J['UpperLeg.L'][2]
    for k in J: J[k] = J[k] + [0, 0, dz]
    T = {}; pos = {k: P[k][:3, 3].copy() for k in P}
    for k in ('Abdomen', 'Torso', 'Chest', 'Neck', 'Head'): pos[k] = J[k].copy()
    for t in SIDE:
        for k in ('Shoulder.', 'UpperArm.', 'UpperLeg.'): pos[k + t] = J[k + t].copy()
        def along(a, b): return unit(P[b][:3, 3] - P[a][:3, 3]) * np.linalg.norm(J[b] - J[a])
        for a, b in (('UpperArm.', 'LowerArm.'), ('LowerArm.', 'Wrist.')): pos[b + t] = pos[a + t] + along(a + t, b + t)
        # the hand laid flat in the packs' plane: every joint where a real hand has it, seen from the wrist
        Bp = basis(P['Middle2.' + t][:3, 3] - P['Wrist.' + t][:3, 3], P['Index2.' + t][:3, 3] - P['Pinky2.' + t][:3, 3]); Bj = basis(J['Middle2.' + t] - J['Wrist.' + t], J['Index2.' + t] - J['Pinky2.' + t]); R = Bp @ Bj.T
        for f in F5:
            a = f + '1.' + t; pos[a] = pos['Wrist.' + t] + R @ (J[a] - J['Wrist.' + t])
            for i in range(2, 5):
                b = '%s%d.%s' % (f, i, t)
                if b in P: pos[b] = pos[a] + unit(P[b][:3, 3] - P[a][:3, 3]) * np.linalg.norm(J[b] - J[a]); a = b
        # the legs straight down as the packs', the ankle where an ankle is
        pos['LowerLeg.' + t] = pos['UpperLeg.' + t] + np.array([0, -1, 0]) * np.linalg.norm(J['LowerLeg.' + t] - J['UpperLeg.' + t]) + [0, 0, P['LowerLeg.' + t][2, 3] - P['UpperLeg.' + t][2, 3]]
        pos['Foot.' + t] = np.array([pos['UpperLeg.' + t][0], J['Foot.' + t][1], P['Foot.' + t][2, 3]])
    for k in order: T[k] = M4(P[k][:3, :3], pos[k])
    # the pose of the bodies: each bone turned the way the body's own limb goes
    A = {}
    nxt = {'Abdomen': 'Torso', 'Torso': 'Chest', 'Chest': 'Neck', 'Neck': 'Head'}
    for t in SIDE: nxt.update({'UpperArm.' + t: 'LowerArm.' + t, 'LowerArm.' + t: 'Wrist.' + t, 'UpperLeg.' + t: 'LowerLeg.' + t, 'LowerLeg.' + t: 'Foot.' + t, 'Shoulder.' + t: 'UpperArm.' + t})
    R = {}
    for k in order:
        t = k[-1]
        if k in nxt and k[:-2] in ('UpperArm', 'LowerArm', 'UpperLeg', 'LowerLeg'): R[k] = turn(pos[nxt[k]] - pos[k], J[nxt[k]] - J[k])
        elif k.startswith('Wrist') or k[:-3] in F5:
            f = 'Middle'; i, j = 1, 2
            if k.startswith('Wrist') or k[-3] == '1' and k[:-3] != 'Thumb': d0, d1 = pos['Middle2.' + t] - pos['Wrist.' + t], J['Middle2.' + t] - J['Wrist.' + t]
            else:
                n = '%s%d.%s' % (k[:-3], int(k[-3]) + 1, t); d1 = J[n] - J[k]; d0 = (pos[n] - pos[k]) if n in pos else pos[k] - pos['%s%d.%s' % (k[:-3], int(k[-3]) - 1, t)]
            R[k] = basis(d1, J['Index2.' + t] - J['Pinky2.' + t]) @ basis(d0, pos['Index2.' + t] - pos['Pinky2.' + t]).T
        else: R[k] = np.eye(3)
        A[k] = M4(R[k] @ P[k][:3, :3], J[k] if k in J else pos[k])
    return dict(T=T, A=A, parent=par, order=order, J=J, scale=s, dz=dz, R=R)


@functools.lru_cache(None)
def weights():
    """MakeHuman's weights on the game's bones: points x bones (in the order of the skeleton)."""
    order = build('men')['order']; ix = {b: i for i, b in enumerate(order)}; _, w = H.rig(); W = np.zeros((len(H.base()[0]), len(order)), np.float32)
    def to(b):
        t = b[-1] if b[-2:] in ('.L', '.R') else ''; n = b[:-2] if t else b
        if n in ('root', 'spine05'): return {'Hips': 1}
        if n == 'pelvis': return {'Hips': 1}
        if n == 'spine04': return {'Abdomen': 1}
        if n in ('spine03', 'spine02', 'breast'): return {'Torso': 1}
        if n == 'spine01': return {'Chest': 1}
        if n == 'neck01': return {'Neck': 1}
        if n == 'neck02': return {'Neck': .7, 'Head': .3}
        if n == 'neck03': return {'Neck': .3, 'Head': .7}
        if n in ('clavicle', 'shoulder01'): return {'Shoulder.' + t: 1}
        if n.startswith('upperarm'): return {'UpperArm.' + t: 1}
        if n == 'lowerarm01': return {'LowerArm.' + t: 1}
        if n == 'lowerarm02': return {'LowerArm.' + t: 1}
        if n == 'wrist': return {'Wrist.' + t: 1}
        if n.startswith('metacarpal'): return {('Index', 'Middle', 'Ring', 'Pinky')[int(n[-1]) - 1] + '1.' + t: 1}
        if n.startswith('finger'): f, i = int(n[6]), int(n[8]); return {('Thumb%d.' % i if f == 1 else '%s%d.' % (('Index', 'Middle', 'Ring', 'Pinky')[f - 2], i + 1)) + t: 1}
        if n.startswith('upperleg'): return {'UpperLeg.' + t: 1}
        if n.startswith('lowerleg'): return {'LowerLeg.' + t: 1}
        if n.startswith('foot') or n.startswith('toe'): return {'Foot.' + t: 1}
        return {'Head': 1}
    for b, l in w.items():
        for g, k in to(b).items():
            a = np.array(l); W[a[:, 0].astype(int), ix[g]] += a[:, 1] * k
    # helper points hang with the body's nearest: MakeHuman gives them their own weights already
    s = W.sum(1); W[s < 1e-6, ix['Head']] = 1; return W / W.sum(1, keepdims=True)


def settle(kind, v, J0=None):
    """A body of its own build brought to the shared joints: every bone's stretch laid on the standard one's (its thickness kept)."""
    b = build(kind); v = v.copy(); v[:, 1] -= floor(v); Jm = joints_of(H.joints(v)); s = b['J']['UpperLeg.L'][1] / Jm['UpperLeg.L'][1]; v *= s; Jm = {k: x * s for k, x in Jm.items()}; J = b['J']; W = weights(); out = np.zeros_like(v)
    chain = {'Hips': ('UpperLeg.L', 'Abdomen'), 'Abdomen': ('Abdomen', 'Torso'), 'Torso': ('Torso', 'Chest'), 'Chest': ('Chest', 'Neck'), 'Neck': ('Neck', 'Head'), 'Head': ('Head', None)}
    for t in SIDE:
        chain.update({'Shoulder.' + t: ('Shoulder.' + t, 'UpperArm.' + t), 'UpperArm.' + t: ('UpperArm.' + t, 'LowerArm.' + t), 'LowerArm.' + t: ('LowerArm.' + t, 'Wrist.' + t), 'Wrist.' + t: ('Wrist.' + t, 'Middle2.' + t), 'UpperLeg.' + t: ('UpperLeg.' + t, 'LowerLeg.' + t), 'LowerLeg.' + t: ('LowerLeg.' + t, 'Foot.' + t), 'Foot.' + t: ('Foot.' + t, 'Toe.' + t)})
        for f in F5:
            for i in range(1, 5):
                k = '%s%d.%s' % (f, i, t)
                if k in b['T']: chain[k] = (k, '%s%d.%s' % (f, i + 1, t))
    for i, k in enumerate(b['order']):
        w = W[:, i]
        if not w.any(): continue
        a, c = chain.get(k, (None, None))
        if a is None: out += w[:, None] * (v + [0, 0, b['dz']]); continue
        p, q = Jm[a].copy(), J[a].copy()
        if k == 'Hips': p[0] = q[0] = 0
        if c is None: X = (v - p) + q
        else:
            e, g = Jm[c].copy(), J[c].copy()
            if k == 'Hips': e[0] = g[0] = 0
            d0, d1 = e - p, g - q; l0, l1 = np.linalg.norm(d0), np.linalg.norm(d1); u = d0 / l0; R = turn(d0, d1); r = v - p; x = r @ u; r = r + np.outer(x * (np.clip(l1 / l0, .7, 1.4) - 1), u); X = r @ R.T + q
        out += w[:, None] * X
    return out


if __name__ == '__main__':
    for k in ('men', 'women'):
        b = build(k); print(k, 'scale', round(b['scale'], 4)); P = {n: M4(m[:3, :3], m[:3, 3] * LIKE[k]) for n, m in pack(k)[0].items()}
        for n in ('Body', 'Hips', 'Abdomen', 'Torso', 'Chest', 'Neck', 'Head', 'Shoulder.L', 'UpperArm.L', 'LowerArm.L', 'Wrist.L', 'Index1.L', 'Index2.L', 'Index4.L', 'Thumb1.L', 'Thumb3.L', 'UpperLeg.L', 'LowerLeg.L', 'Foot.L'): print(n, P[n][:3, 3].round(3), b['T'][n][:3, 3].round(3), b['A'][n][:3, 3].round(3))
        v = settle(k, H.shape(STD[k])); body = H.base()[2][H.base()[4] == 'body']; print('height', v[body.ravel()][:, 1].max().round(3), v[body.ravel()][:, 1].min().round(3))
