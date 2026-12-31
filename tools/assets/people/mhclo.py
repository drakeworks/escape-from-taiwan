"""Things made for MakeHuman's base mesh (CC0 .mhclo): every point hangs on three points of the body, so it fits any body."""
import gzip, os, numpy as np, functools
SYS = os.path.dirname(os.path.abspath(__file__)) + '/source/makehuman'
def lines(f): return gzip.open(f, 'rt', encoding='utf-8', errors='ignore')


@functools.lru_cache(None)
def load(path):
    f = SYS + '/' + path; idx, w, off, sc, dele, mode, obj, zd = [], [], [], [None] * 3, set(), '', None, 0
    for l in lines(f):
        t = l.split()
        if not t or t[0][0] == '#': continue
        if t[0] in ('x_scale', 'y_scale', 'z_scale'): sc['xyz'.index(t[0][0])] = (int(t[1]), int(t[2]), float(t[3])); continue
        if t[0] == 'obj_file': obj = t[1]; continue
        if t[0] == 'z_depth': zd = int(t[1]); continue
        if t[0] == 'verts': mode = 'v'; continue
        if t[0] == 'delete_verts': mode = 'd'; continue
        if t[0] == 'weights' : mode = ''; continue
        if t[0][0].isalpha(): continue
        if mode == 'v':
            if len(t) == 1: idx.append([int(t[0])] * 3); w.append([1, 0, 0]); off.append([0, 0, 0])
            else: idx.append([int(x) for x in t[:3]]); w.append([float(x) for x in t[3:6]]); off.append([float(x) for x in t[6:9]] if len(t) > 8 else [0, 0, 0])
        elif mode == 'd':
            i = 0
            while i < len(t):
                if i + 2 < len(t) and t[i + 1] == '-': dele.update(range(int(t[i]), int(t[i + 2]) + 1)); i += 3
                else: dele.add(int(t[i])); i += 1
    vt, q, uq = [], [], []; n = 0
    for l in lines(os.path.join(os.path.dirname(f), obj + '.gz')):
        t = l.split()
        if not t: continue
        if t[0] == 'v': n += 1
        elif t[0] == 'vt': vt.append([float(x) for x in t[1:3]])
        elif t[0] == 'f': p = [x.split('/') for x in t[1:]]; a = [int(x[0]) - 1 for x in p]; b = [int(x[1]) - 1 for x in p]; q.append((a + a[-1:])[:4]); uq.append((b + b[-1:])[:4])
    assert n == len(idx), (n, len(idx), path)
    return dict(i=np.array(idx), w=np.array(w), o=np.array(off), s=sc, dele=dele, vt=np.array(vt, np.float32), q=np.array(q), uq=np.array(uq), z=zd)


def fit(c, v):
    """[v]: the body in metres. Returns the points of [c] on it."""
    k = np.ones(3)
    for a, s in enumerate(c['s']):
        if s: k[a] = abs(v[s[0], a] - v[s[1], a]) / s[2]
    return (v[c['i']] * c['w'][:, :, None]).sum(1) + c['o'] * k


def weights(c, W):
    """[W] (points of the body x bones) carried over."""
    return (W[c['i']] * np.clip(c['w'], 0, None)[:, :, None]).sum(1)
