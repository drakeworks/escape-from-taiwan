"""WP-221: a human body from MakeHuman's base mesh and targets (CC0): everybody is this one mesh, reshaped. Units here: metres, y up, facing +z (glTF's)."""
import os, json, functools, numpy as np
RAW = os.environ.get('MH_RAW', '')      # MakeHuman's own data folder (pack_source.py); else our packed copy
SRC = os.path.dirname(os.path.abspath(__file__)) + '/source/makehuman'


@functools.lru_cache(None)
def _pack(): return dict(np.load(SRC + '/body.npz'))
@functools.lru_cache(None)
def base():
    """(points, texture points, quads, their texture corners, the group each belongs to)"""
    if not RAW: p = _pack(); return p['v'].astype(np.float64), p['vt'], p['q'].astype(int), p['uq'].astype(int), p['names'][p['g']]
    v, vt, quads, uvq, grp, g = [], [], [], [], [], ''
    for l in open(RAW + '/3dobjs/base.obj'):
        w = l.split()
        if not w: continue
        if w[0] == 'v': v.append([float(x) for x in w[1:4]])
        elif w[0] == 'vt': vt.append([float(x) for x in w[1:3]])
        elif w[0] == 'g': g = w[1]
        elif w[0] == 'f':
            q = [x.split('/') for x in w[1:]]; a = [int(x[0]) - 1 for x in q]; b = [int(x[1]) - 1 if len(x) > 1 and x[1] else 0 for x in q]
            quads.append((a + a[:1])[:4] if len(a) == 3 else a[:4]); uvq.append((b + b[:1])[:4] if len(b) == 3 else b[:4]); grp.append(g)
    return np.array(v, np.float64), np.array(vt, np.float32), np.array(quads), np.array(uvq), np.array(grp)


@functools.lru_cache(None)
def _targets(): p = _pack(); o = np.concatenate([[0], np.cumsum(p['tl'])]); return {str(n): (p['ti'][o[i]:o[i + 1]].astype(int), p['td'][o[i]:o[i + 1]].astype(np.float64)) for i, n in enumerate(p['tn'])}
def has(name): return os.path.exists('%s/targets/%s.target' % (RAW, name)) if RAW else name in _targets()
@functools.lru_cache(None)
def target(name):
    if not RAW: return _targets()[name]
    i, d = [], []
    for l in open('%s/targets/%s.target' % (RAW, name), encoding='utf-8', errors='ignore'):
        w = l.split()
        if len(w) == 4 and w[0][0] != '#': i.append(int(w[0])); d.append([float(x) for x in w[1:]])
    return np.array(i, int), np.array(d, np.float64).reshape(-1, 3)


def macro(gender=1.0, age=0.5, muscle=0.5, weight=0.5, height=0.5, prop=0.5, race=(('asian', 1.0),)):
    """The mixture of whole-body targets, as MakeHuman mixes them. gender 0 a woman, 1 a man; age 0.5 is 25 years, 1.0 is 90."""
    G = {'male': gender, 'female': 1 - gender}; A = {'young': 1 - (age - 0.5) * 2, 'old': (age - 0.5) * 2} if age >= 0.5 else {'child': 1 - (age - 0.1875) / 0.3125, 'young': (age - 0.1875) / 0.3125}
    def three(x): return {'min': max(0, 1 - 2 * x), 'average': 1 - abs(2 * x - 1), 'max': max(0, 2 * x - 1)}
    M, W = three(muscle), three(weight); out = {}
    for g, kg in G.items():
        for a, ka in A.items():
            k = kg * ka
            if k < 1e-4: continue
            for r, kr in race: out['macrodetails/%s-%s-%s' % (r, g, a)] = k * kr
            for m, km in M.items():
                for w, kw in W.items():
                    q = k * km * kw
                    if q < 1e-4: continue
                    s = '%s-%s-%smuscle-%sweight' % (g, a, m, w); out['macrodetails/universal-' + s] = q
                    if abs(height - 0.5) > 1e-3: out['macrodetails/height/%s-%sheight' % (s, 'max' if height > 0.5 else 'min')] = q * abs(height - 0.5) * 2
                    if abs(prop - 0.5) > 1e-3: out['macrodetails/proportions/%s-%sproportions' % (s, 'ideal' if prop > 0.5 else 'uncommon')] = q * abs(prop - 0.5) * 2
    return out


def shape(mac, detail={}):
    """The base mesh with a macro mixture and details {'nose/nose-scale-vert-decr': 0.4, 'eyes/*-eye-scale-incr': 0.3} ('*': both sides)."""
    v = base()[0].copy()
    todo = dict(mac)
    for n, k in detail.items():
        for m in ([n.replace('*', s) for s in 'lr'] if '*' in n else [n]): todo[m] = todo.get(m, 0) + k
    for n, k in todo.items():
        if not has(n):
            if n.startswith('macro'): continue
            raise KeyError(n)
        i, d = target(n); v[i] += d * k
    return v * 0.1


@functools.lru_cache(None)
def rig():
    if RAW: s = json.load(open(RAW + '/rigs/default.mhskel')); return s, json.load(open(RAW + '/rigs/default_weights.mhw'))['weights']
    p = _pack(); o = np.concatenate([[0], np.cumsum(p['wl'])]); return dict(joints=json.loads(str(p['joints']))), {str(n): np.stack([p['wi'][o[i]:o[i + 1]].astype(np.float64), p['wv'][o[i]:o[i + 1]].astype(np.float64)], 1) for i, n in enumerate(p['wn'])}


def joints(v):
    s, _ = rig(); return {n: v[i].mean(0) for n, i in s['joints'].items()}
