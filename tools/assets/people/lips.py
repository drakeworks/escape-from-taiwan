"""WP-234: python3 tools/assets/people/lips.py [--from folder] [who...]: what the mouth can do, onto the finished models of assets/people, without painting anybody anew. The scans (faces.py) come
with measured expressions; SHAPES mixes seven of the mouth and the jaw from them, for each person's own head. They are written into <who>.gltf's extras (lips: the points that move, by their place, and how
far they and their normals go; teeth: the teeth, the gums and the tongue, which the models of the living went without). far.gd makes the mesh Face with these shapes and the mesh Teeth of it.
Run after build_people.py (person.save() leaves the extras out)."""
import base64, json, os, sys, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import faces as F, person as X
OUT = os.path.abspath(HERE + '/../../../assets/people')
LR = lambda n, k: ((n + '_L', k), (n + '_R', k))
SHAPES = dict(open=(('jawOpen', 1.0),), bare=(*LR('mouthUpperUp', .55), *LR('mouthLowerDown', .8)), wide=(*LR('mouthStretch', .6), *LR('mouthSmile', .22)), round=(('mouthFunnel', 1.0),), purse=(('mouthPucker', 1.0),),
              press=(*LR('mouthPress', .8), ('mouthRollLower', .35), ('mouthRollUpper', .35)), tuck=(('mouthRollLower', .85), *LR('mouthUpperUp', .4)))
TOOTH, GUM = np.array([.66, .60, .51]), np.array([.56, .24, .22])
b64 = lambda a: base64.b64encode(np.ascontiguousarray(a).tobytes()).decode()
_seen = []
def _any_font():
    """Labels on clothes are written with the build machine's fonts; nothing is painted here, so any font will do."""
    from PIL import ImageFont as I; real = I.truetype
    def font(*a, **k):
        try: return real(*a, **k)
        except OSError: return I.load_default(k.get('size', a[1] if len(a) > 1 else 10))
    I.truetype = font
_any_font()


def moved(p):
    """How far every point of the scanned head goes in each shape (shapes, points, 3), in the body's metres; nothing below the jaw, where the skin is the body's own."""
    d = F.pack(); D = np.stack([sum(d['X'][d['xn'].index(n)] * k for n, k in m) for m in SHAPES.values()]) @ p.face_turn; keep = np.ones(len(p.face)); keep[:F.SKIN] = 1 - p.fn; return D * keep[None, :, None]


def turned(p, D):
    """How the skin's normals change with it."""
    t = F.pack()['skin']; n0 = X.normals(p.face[:F.SKIN], t); o = np.zeros_like(D)
    for i in range(len(D)): o[i, :F.SKIN] = X.normals(p.face[:F.SKIN] + D[i, :F.SKIN], t) - n0
    return o


_part = F.part
def part(p, n, name, paint, dens, budget=None):
    q = _part(p, n, name, paint, dens, budget)
    if n in ('face', 'nape', 'mouth', 'socket'): _seen.append(F.slim(n, budget or 10 ** 9)[:2] + (n,))
    return q
F.part = part


def teeth(p, D):
    """Points, normals, colours, triangles and shapes of what is behind the lips: every tooth as it was scanned (thinned, the rows grew together), as far back as one sees."""
    d = F.pack(); V, N, C, T, M = [], [], [], [], []; base = 0; front = p.face[F.L68][60:68, 2].mean(); rest = d['Z']
    for n, col, back in (('teeth', TOOTH, .034), ('gums', GUM, .050)):
        t = d['tt'][n]; t = t[p.face[t][:, :, 2].max(1) > front - back]; u, iv = np.unique(t, return_inverse=True); t = iv.reshape(-1, 3); v = p.face[u]; nr = X.norm(X.normals(v, t))
        dark = np.clip(1.0 - (front - v[:, 2] - .008) / .042, .22, 1.0)[:, None]
        V.append(v); N.append(nr); C.append(col * dark); T.append(t + base); M.append(D[:, u]); base += len(v)
    return np.concatenate(V), np.concatenate(N), np.concatenate(C), np.concatenate(T), np.concatenate(M, 1)


def inside(p, j, b, pr, pic, to):
    """The inside of the lips on the picture of the head: it was as good as black, as nobody saw it. Once only (extras: inside)."""
    import cv2; from scipy.spatial import cKDTree
    def get(i, ty, n): a = j['accessors'][i]; return np.frombuffer(b, ty, a['count'] * n, j['bufferViews'][a['bufferView']]['byteOffset']).reshape(-1, n)
    P = get(pr['attributes']['POSITION'], np.float32, 3); U = get(pr['attributes']['TEXCOORD_0'], np.float32, 2); ix = j['accessors'][pr['indices']]; t = get(pr['indices'], np.uint32 if ix['componentType'] == 5125 else np.uint16, 1).reshape(-1, 3)
    I, W = [(I, W) for I, W, n in _seen if n == 'mouth'][0]; V = (p.face[I] * W[:, :, None]).sum(1); k = cKDTree(V).query(P)[0] < 2e-4; t = t[k[t].all(1)]; im = cv2.imread(pic); S = im.shape[0]; front = p.face[F.L68][60:68, 2].mean()
    lay, m = im.astype(np.float32).copy(), np.zeros((S, S), np.float32); near, deep = np.array([56, 62, 122.]), np.array([12, 12, 34.])            # (blue, green, red)
    for f in t:
        q = np.round(U[f] * S - .5).astype(np.int32); d = np.clip((front - P[f, 2].mean() + .002) / .016, 0, 1); c = near * (1 - d) + deep * d; cv2.fillConvexPoly(lay, q, c.tolist()); cv2.fillConvexPoly(m, q, 1.0); cv2.polylines(lay, [q], True, c.tolist(), 2); cv2.polylines(m, [q], True, 1.0, 2)
    # the rim of the lips themselves, dark where they touched: no darker than most of the lip
    lip = p.face[F.L68]; rim = np.concatenate([lip[60:68] + (np.roll(lip[60:68], -1, 0) - lip[60:68]) * x for x in np.linspace(0, 1, 9)[:-1]]); all_ = get(pr['indices'], np.uint32 if ix['componentType'] == 5125 else np.uint16, 1).reshape(-1, 3); I, W = [(I, W) for I, W, n in _seen if n == 'face'][0]; skin = cKDTree((p.face[I] * W[:, :, None]).sum(1)).query(P)[0] < 2e-4; far = cKDTree(rim).query(P)[0]
    z = np.zeros((S, S), np.uint8); lipz = np.zeros((S, S), np.uint8)
    for f in all_[skin[all_].all(1)]:
        q = np.round(U[f] * S - .5).astype(np.int32); a = far[f].mean()
        if a < .0045: cv2.fillConvexPoly(z, q, 1)
        if .0025 < a < .0055: cv2.fillConvexPoly(lipz, q, 1)
    z[m > 0] = 0
    if lipz.any():
        tone = np.median(im[lipz > 0], 0) * .72; k = cv2.GaussianBlur(z.astype(np.float32), (0, 0), 1.5)[:, :, None] * (m == 0)[:, :, None]; im = im * (1 - k) + np.maximum(im, tone) * k
    lay = np.where(m[:, :, None] > 0, cv2.GaussianBlur(lay, (0, 0), 1.2), np.asarray(im, np.float32)); cv2.imwrite(to, np.clip(lay, 0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 93])


def add(name, src=OUT, out=OUT):
    import bpy, cast; from scipy.spatial import cKDTree
    _seen.clear(); bpy.ops.wm.read_factory_settings(use_empty=True); p = getattr(cast, name)(); D = moved(p); dN = turned(p, D)
    g = '%s/%s.gltf' % (src, name); j = json.load(open(g)); b = open('%s/%s.bin' % (src, name), 'rb').read(); pr = [x for x in j['meshes'][0]['primitives'] if j['materials'][x['material']]['name'] == 'Head'][0]
    a = j['accessors'][pr['attributes']['POSITION']]; v = j['bufferViews'][a['bufferView']]; P = np.unique(np.frombuffer(b, np.float32, a['count'] * 3, v['byteOffset']).reshape(-1, 3), axis=0)
    at = lambda I, W, x: (x[..., I, :] * W[:, :, None]).sum(-2); V = np.concatenate([at(I, W, p.face) for I, W, _ in _seen]); M = np.concatenate([at(I, W, D) for I, W, _ in _seen], 1); Q = np.concatenate([at(I, W, dN) for I, W, _ in _seen], 1)
    dist, i = cKDTree(V).query(P); on = dist < 2e-4; m, q = M[:, i] * on[None, :, None], Q[:, i] * on[None, :, None]
    # the dark wall behind the lips gives way when they part
    w = [x for x in p.pieces if x.name == 'plug']
    if w: k = cKDTree(w[0].v).query(P)[0] < 2e-4; k &= ~on; m[:, k] = 0; q[:, k] = 0; [m[list(SHAPES).index(n)].__setitem__((k, 2), -.058) for n in ('open', 'bare', 'round', 'tuck')]
    lips = cKDTree(p.face[F.L68][48:68]).query(P)[0] < .004; lost = int((lips & ~on).sum())
    go = np.abs(m).max((0, 2)) > 5e-5; P, m, q = P[go], m[:, go], q[:, go]
    # a beard goes with the chin it grows on
    beard = 0; mid = p.face[F.L68][48:68].mean(0); nose = p.face[F.L68[33]][1]
    for x in [x for x in j['meshes'][0]['primitives'] if j['materials'][x['material']]['name'] == 'Strands']:
        a = j['accessors'][x['attributes']['POSITION']]; h = np.unique(np.frombuffer(b, np.float32, a['count'] * 3, j['bufferViews'][a['bufferView']]['byteOffset']).reshape(-1, 3), axis=0); h = h[(h[:, 1] < nose) & (np.abs(h[:, 0] - mid[0]) < .050) & (h[:, 2] > mid[2] - .055)]
        if len(h) < 60: continue
        dd, ii = cKDTree(p.face[:F.SKIN]).query(h, k=4); w_ = 1 / (dd + .001); w_ /= w_.sum(1, keepdims=True); mh = (D[:, ii] * w_[None, :, :, None]).sum(2); s = np.abs(mh).max((0, 2)) > 5e-5; P = np.concatenate([P, h[s]]); m = np.concatenate([m, mh[:, s]], 1); q = np.concatenate([q, np.zeros((len(D), s.sum(), 3))], 1); beard += int(s.sum())
    tv, tn, tc, tt, tm = teeth(p, D); S = 1e-6 * 2
    head = [n['name'] for n in j['nodes']].index('Head')
    j.setdefault('extras', {})['lips'] = dict(shapes=list(SHAPES), step=S, beard=beard, points=len(P), at=b64(P.astype('<f4')), go=b64(np.round(m / S).clip(-32767, 32767).astype('<i2')), turn=b64(np.round(q.clip(-1, 1) * 127).astype('i1')),
        teeth=dict(points=len(tv), at=b64(tv.astype('<f4')), normal=b64(tn.astype('<f4')), color=b64((tc * 255).round().astype('u1')), index=b64(tt.ravel().astype('<u2')), go=b64(np.round(tm / S).clip(-32767, 32767).astype('<i2')), bone=head))
    if not j['extras'].get('inside'): inside(p, j, b, pr, '%s/%s_head_color.jpg' % (src, name), '%s/%s_head_color.jpg' % (out, name)); j['extras']['inside'] = 1
    json.dump(j, open('%s/%s.gltf' % (out, name), 'w'), separators=(',', ':'))
    print('LIPS', name, len(P), 'points move, of a beard', beard, ', teeth', len(tt), 'triangles; jaw %.1f mm, lower teeth %.1f mm; at the lips without a match %d' % (np.abs(m[0]).max() * 1000, np.abs(tm[0]).max() * 1000, lost), flush=True)


if __name__ == '__main__':
    a = sys.argv[1:]; src = a[a.index('--from') + 1] if '--from' in a else OUT; who = [x for i, x in enumerate(a) if not x.startswith('--') and (i == 0 or a[i - 1] != '--from')]
    import cast
    for n in who or cast.PEOPLE: add(n, src)
