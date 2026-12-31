"""WP-222: python3 tools/assets/people/far.py [who...]: the lighter versions of the people for farther away. Reads <who>.gltf and .bin as person.py wrote them and adds three meshes, Far1 to Far3,
each with the surfaces of Body: skin and cloth thinned (meshoptimizer, MIT: seams stay closed), the hair with fewer locks, each wider and with fewer joints. far.gd (the import script) puts
them into the one mesh as its levels of detail. person.save() calls add()."""
import ctypes as C, hashlib, json, os, sys, numpy as np
from meshoptimizer import simplifier as MO_
SIMPLIFY = MO_.lib.meshopt_simplifyWithAttributes; SIMPLIFY.restype = C.c_size_t; SIMPLIFY.argtypes = [C.c_void_p, C.c_void_p, C.c_size_t, C.c_void_p, C.c_size_t, C.c_size_t, C.c_void_p, C.c_size_t, C.c_void_p, C.c_size_t, C.c_void_p, C.c_size_t, C.c_float, C.c_uint, C.c_void_p]; PRUNE = 8
OUT = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../../../assets/people')
BODY = ((.42, .004), (.16, .012), (.075, .02)); HAIR = ((.50, 2, 1.55), (.26, 4, 2.2), (.15, 9, 3.2))      # skin and cloth: share of the triangles, how far off; hair: share of the locks, joints left out, how much wider
TYPES = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}; N_ = dict(SCALAR=1, VEC2=2, VEC3=3, VEC4=4, MAT4=16)


def locks(t, n):
    """The connected parts, a number for every point."""
    r = np.arange(n)
    while True:
        m = r[t].min(1); q = r.copy(); np.minimum.at(q, t.ravel(), np.repeat(m, 3)); q = q[q]
        if (q == r).all(): return r
        r = q


def thin(a, t, share, err):
    """Fewer triangles between the same points."""
    v = np.ascontiguousarray(a['POSITION'].astype(np.float32)); i = np.ascontiguousarray(t.ravel().astype(np.uint32)); d = np.zeros_like(i); at = np.ascontiguousarray(np.concatenate([a['NORMAL'] * 1.0, a['TEXCOORD_0'] * 1.0], 1).astype(np.float32)); want = max(int(len(t) * share), 60) * 3
    w = np.array([.25, .25, .25, .6, .6], np.float32); ask = lambda w, e, how: SIMPLIFY(d.ctypes.data, i.ctypes.data, len(i), v.ctypes.data, len(v), 12, at.ctypes.data, 20, w.ctypes.data, 5, None, want, e, how, None)
    area = lambda q: np.linalg.norm(np.cross(v[q[:, 1]] - v[q[:, 0]], v[q[:, 2]] - v[q[:, 0]]), axis=1).sum(); full = area(t); k, best = ask(w, err, 0), None
    for f in (1, 3, 8):          # as few as wanted, unless something would be missing
        k = ask(w / f, err * f, 0); q = d[:k].reshape(-1, 3).astype(np.int64).copy()
        if best is not None and area(q) < full * .82: break
        best = q
        if k <= want * 1.3: break
    return a, best


def fewer(a, t, share, skip, wide, seed=7):
    """Fewer locks, each wider: rows of two points along every strip; what is no strip is thinned."""
    r = locks(t, len(a['POSITION'])); uv = a['TEXCOORD_0']; P = a['POSITION']; rs = np.random.RandomState(seed); ids, inv, cnt = np.unique(r, return_inverse=True, return_counts=True); order = np.argsort(inv, kind='stable'); start = np.cumsum(np.concatenate([[0], cnt])); out = {k: [] for k in a}; T = []; base = 0; rest = np.zeros(len(t), bool); tri_of = inv[t[:, 0]]; front = {}
    for j in range(len(t)): front.setdefault(tri_of[j], j)
    for c in range(len(ids)):
        m = order[start[c]:start[c + 1]]
        if cnt[c] > 60 or cnt[c] % 2 or cnt[c] < 4: rest |= tri_of == c; continue
        if rs.rand() > share: continue
        o = m[np.lexsort((uv[m, 0], np.round(uv[m, 1], 5)))].reshape(-1, 2)
        if np.abs(uv[o[:, 0], 1] - uv[o[:, 1], 1]).max() > 1e-3: rest |= tri_of == c; continue
        keep = np.unique(np.concatenate([np.arange(0, len(o), skip), [len(o) - 1]])); o = o[keep]; n = len(o); f = t[front[c]]; N0 = np.cross(P[f[1]] - P[f[0]], P[f[2]] - P[f[0]])
        for k in a: x = a[k][o].copy(); out[k].append(x.reshape(-1, x.shape[-1]))
        x = out['POSITION'][-1].reshape(-1, 2, 3); mid = x.mean(1, keepdims=True); out['POSITION'][-1] = (mid + (x - mid) * wide).reshape(-1, 3); q = np.arange(n * 2).reshape(-1, 2); tt = np.concatenate([np.stack([q[:-1, 0], q[1:, 0], q[1:, 1]], 1), np.stack([q[:-1, 0], q[1:, 1], q[:-1, 1]], 1)]); y = out['POSITION'][-1]; g = np.cross(y[tt[0, 1]] - y[tt[0, 0]], y[tt[0, 2]] - y[tt[0, 0]])
        T.append((tt if (g * a['NORMAL'][o].mean((0, 1))).sum() > 0 else tt[:, ::-1]) + base); base += n * 2
    if rest.any():
        _, q = thin(a, t[rest], share, .01); u, iv = np.unique(q, return_inverse=True)
        for k in a: out[k].append(a[k][u])
        T.append(iv.reshape(-1, 3) + base)
    return ({k: np.concatenate(v) for k, v in out.items()}, np.concatenate(T)) if T else (a, t[:2])


def add(name, out=OUT, tell=False):
    g = '%s/%s.gltf' % (out, name); j = json.load(open(g)); blob = bytearray(open('%s/%s.bin' % (out, name), 'rb').read()); keep = j.get('extras', {}).get('near')
    if keep: blob = blob[:keep['bytes']]; j['accessors'], j['bufferViews'], j['meshes'] = j['accessors'][:keep['accessors']], j['bufferViews'][:keep['views']], j['meshes'][:1]; j['nodes'] = [n for n in j['nodes'] if not n['name'].startswith('Far')]; [n.__setitem__('children', [c for c in n['children'] if c < len(j['nodes'])]) for n in j['nodes'] if n['name'] == 'Rig']; j['scenes'][0]['nodes'] = [i for i, n in enumerate(j['nodes']) if n['name'] == 'Rig']
    j['extras'] = dict(near=dict(bytes=len(blob), accessors=len(j['accessors']), views=len(j['bufferViews'])))
    def get(i): a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; return np.frombuffer(bytes(blob[v['byteOffset']:v['byteOffset'] + v['byteLength']]), TYPES[a['componentType']]).reshape(a['count'], N_[a['type']]).copy()
    def put(a, ty, comp, target, mm=False):
        while len(blob) % 4: blob.append(0)
        j['bufferViews'].append(dict(buffer=0, byteOffset=len(blob), byteLength=a.nbytes, target=target)); blob.extend(a.tobytes()); d = dict(bufferView=len(j['bufferViews']) - 1, componentType=comp, count=len(a), type=ty)
        if mm: d.update(min=[float(x) for x in a.min(0)], max=[float(x) for x in a.max(0)])
        j['accessors'].append(d); return len(j['accessors']) - 1
    prims = j['meshes'][0]['primitives']; new = []; count = []
    for L in range(3):
        P = []; k_ = 0
        for i, p in enumerate(prims):
            at = {k: p['attributes'][k] for k in p['attributes']}; a = {k: get(v) for k, v in at.items()}; t = get(p['indices']).reshape(-1, 3).astype(np.int64); hair = j['materials'][p['material']]['name'] in ('Strands', 'Hair')
            if hair: a, q = fewer(a, t, *HAIR[L])
            else: a, q = thin(a, t, *BODY[L])
            u, iv = np.unique(q, return_inverse=True); q = iv.reshape(-1, 3); k_ += len(q); big = len(u) > 65535
            P.append(dict(attributes={k: put(np.ascontiguousarray(a[k][u]), j['accessors'][at[k]]['type'], j['accessors'][at[k]]['componentType'], 34962, k == 'POSITION') for k in at}, indices=put(q.ravel().astype('<u4' if big else '<u2'), 'SCALAR', 5125 if big else 5123, 34963), material=p['material']))
        new.append(dict(name='Far%d' % (L + 1), primitives=P)); count.append(k_)
    r = [i for i, n in enumerate(j['nodes']) if n['name'] == 'Rig'][0]; skin = [n for n in j['nodes'] if n.get('mesh') == 0][0]['skin']
    for m in new: j['meshes'].append(m); j['nodes'].append(dict(name=m['name'], mesh=len(j['meshes']) - 1, skin=skin)); j['nodes'][r]['children'].append(len(j['nodes']) - 1)
    j['asset']['generator'] = 'tools/assets/people ' + hashlib.md5(bytes(blob)).hexdigest()[:12]; j['buffers'][0]['byteLength'] = len(blob); json.dump(j, open(g, 'w'), separators=(',', ':')); open('%s/%s.bin' % (out, name), 'wb').write(bytes(blob))
    if tell: print('FAR', name, count, flush=True)
    return count


if __name__ == '__main__':
    import glob
    for n in sys.argv[1:] or sorted(os.path.basename(f)[:-5] for f in glob.glob(OUT + '/*.gltf')): add(n, tell=True)
