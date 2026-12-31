"""WP-235: python3 tools/assets/people/swing.py [who...]: bones for what hangs, into the finished models of assets/people (after build_people.py and lips.py; a model that has them is left alone).
A skirt, a coat or an apron gets eight bones round the hips (Cloth0 to Cloth7, children of Body), long hair five round the head, a tail one (Hair0..., children of Head). Each hinges where the thing
leaves the body and ends at its hem; what lies between hangs on it more the lower it is. How the hem followed the legs before is kept in the extras (swing), and BodySwing
(game/characters/humanoid/body_swing.gd) lets it follow them so, but late. The lighter versions (Far1 to Far3) use the same points and get the same."""
import hashlib, json, os, sys, numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.abspath(HERE + '/../../../assets/people')
CLOTH = 'a_zhu ah_hui bride bride_rain dr_lin inf_dress inf_patient inf_vendor kuei mother mrs_yeh'.split()
LONG = dict(ting=1.68, inf_dress=1.68, lulu=1.70, neighbour_woman=1.70)       # hair to the shoulders and below: the height from which it hangs
TAIL = dict(maya=(1.735, -.075), pei_shan=(1.735, -.06), watch_woman=(1.735, -.075))       # tied: where (height, depth)
N = 8; KIND = {5126: 'f4', 5123: 'u2', 5121: 'u1', 5125: 'u4'}; WIDE = dict(SCALAR=1, VEC2=2, VEC3=3, VEC4=4, MAT4=16)
smooth = lambda x, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))


class Model:
    def __init__(s, who):
        s.who = who; s.path = f'{OUT}/{who}.gltf'; s.d = json.load(open(s.path, encoding='utf8')); s.bin = f"{OUT}/{s.d['buffers'][0]['uri']}"; s.b = bytearray(open(s.bin, 'rb').read())
        s.skin = s.d['skins'][0]; s.names = [s.d['nodes'][j]['name'] for j in s.skin['joints']]; s.inv = s.get(s.skin['inverseBindMatrices']).reshape(-1, 4, 4).transpose(0, 2, 1).astype(float); s.rest = np.linalg.inv(s.inv)
    def get(s, i):
        a = s.d['accessors'][i]; v = s.d['bufferViews'][a['bufferView']]; n = WIDE[a['type']]; assert 'byteStride' not in v
        return np.frombuffer(bytes(s.b), KIND[a['componentType']], a['count'] * n, v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(-1, n).copy()
    def put(s, i, x):
        a = s.d['accessors'][i]; v = s.d['bufferViews'][a['bufferView']]; o = v.get('byteOffset', 0) + a.get('byteOffset', 0); r = np.ascontiguousarray(x.astype(KIND[a['componentType']])).tobytes(); s.b[o:o + len(r)] = r
    def parts(s, what):
        """(points, pictures' places, joints' accessor, weights' accessor, triangles) of every version's surface with that material."""
        for m in s.d['meshes']:
            for p in m['primitives']:
                if s.d['materials'][p['material']]['name'] == what: a = p['attributes']; yield s.get(a['POSITION']).astype(float), s.get(a['TEXCOORD_0']), a['JOINTS_0'], a['WEIGHTS_0'], s.get(p['indices']).ravel().astype(int)
    def dense(s, ji, wi): j, w = s.get(ji).astype(int), s.get(wi).astype(float); W = np.zeros((len(j), 80)); np.add.at(W, (np.arange(len(j))[:, None], j), w); return W
    def store(s, ji, wi, W, rows):
        """The four strongest of each point."""
        o = np.argsort(-W[rows], 1)[:, :4]; w = np.take_along_axis(W[rows], o, 1); w /= w.sum(1, keepdims=True); j, k = s.get(ji), s.get(wi); j[rows], k[rows] = np.where(w > 0, o, 0), w; s.put(ji, j); s.put(wi, k)
    def bone(s, name, parent, top, end):
        """A bone at [top] whose -Y looks to [end]. Its number."""
        y = (top - end) / np.linalg.norm(top - end); x = np.cross(y, [0, 0, 1.0]); x /= np.linalg.norm(x); G = np.eye(4); G[:3, 0], G[:3, 1], G[:3, 2], G[:3, 3] = x, y, np.cross(x, y), top
        L = s.inv[s.names.index(parent)] @ G; R = L[:3, :3] / np.linalg.norm(L[:3, :3], axis=0); t = np.trace(R)
        q = np.array([R[2, 1] - R[1, 2], R[0, 2] - R[2, 0], R[1, 0] - R[0, 1], 1 + t]); assert t > -.9; q /= np.linalg.norm(q)
        s.d['nodes'].append(dict(name=name, translation=L[:3, 3].tolist(), rotation=q.tolist())); n = len(s.d['nodes']) - 1; s.d['nodes'][s.skin['joints'][s.names.index(parent)]].setdefault('children', []).append(n)
        s.skin['joints'].append(n); s.names.append(name); s.inv = np.concatenate([s.inv, np.linalg.inv(G)[None]]); s.rest = np.concatenate([s.rest, G[None]]); return len(s.names) - 1
    def save(s, swing):
        while len(s.b) % 4: s.b.append(0)
        r = s.inv.transpose(0, 2, 1).astype('<f4').tobytes(); s.d['bufferViews'].append(dict(buffer=0, byteOffset=len(s.b), byteLength=len(r))); s.b += r
        s.d['accessors'].append(dict(bufferView=len(s.d['bufferViews']) - 1, componentType=5126, count=len(s.names), type='MAT4')); s.skin['inverseBindMatrices'] = len(s.d['accessors']) - 1
        s.d['asset']['generator'] = 'tools/assets/people ' + hashlib.md5(bytes(s.b)).hexdigest()[:12]; s.d['buffers'][0]['byteLength'] = len(s.b); s.d.setdefault('extras', {})['swing'] = swing; open(s.bin, 'wb').write(s.b); json.dump(s.d, open(s.path, 'w', encoding='utf8'), ensure_ascii=False, separators=(',', ':'))


def sheet(P, I):
    """Which points belong to what hangs from the hips: the pieces that begin at the waist, end between the knees and the hips and go round the body."""
    _, u = np.unique(np.round(P * 2e3).astype(int), axis=0, return_inverse=True); u = u.ravel(); t = u[I].reshape(-1, 3); n = u.max() + 1
    c = connected_components(coo_matrix((np.ones(len(t) * 2), (np.r_[t[:, 0], t[:, 1]], np.r_[t[:, 1], t[:, 2]])), (n, n)))[1][u]; on = np.zeros(len(P), bool)
    for k in np.unique(c): q = P[c == k]; on |= (c == k) & bool(len(q) > 60 and 1.0 < q[:, 1].max() < 1.2 and .10 < q[:, 1].min() < .72 and np.ptp(q[:, 0]) > .3)
    return on


def tuck(m, by=.02):
    """A gown beneath a coat: [by] further in, down to the coat's hem, so that it does not come through when both swing."""
    for M in m.d['meshes']:
        for p in M['primitives']:
            if m.d['materials'][p['material']]['name'] != 'Person': continue
            i = p['attributes']['POSITION']; P = m.get(i).astype(float); I = m.get(p['indices']).ravel().astype(int); on = sheet(P, I)
            if not on.any(): continue
            _, u = np.unique(np.round(P * 2e3).astype(int), axis=0, return_inverse=True); u = u.ravel(); t = u[I].reshape(-1, 3); n = u.max() + 1
            c = connected_components(coo_matrix((np.ones(len(t) * 2), (np.r_[t[:, 0], t[:, 1]], np.r_[t[:, 1], t[:, 2]])), (n, n)))[1][u]; low = sorted((P[on & (c == k), 1].min(), k) for k in np.unique(c[on])); assert len(low) == 2, low
            q = on & (c == low[0][1]); hem = low[1][0]; f = by * smooth(P[q, 1], hem - .12, hem - .03) * smooth(1.04 - P[q, 1], 0, .15); v = P[q] - [0, 0, .02]; v[:, 1] = 0; P[q] -= v / np.linalg.norm(v, axis=1, keepdims=True) * f[:, None]; m.put(i, P)


def hang(m, name, parent, parts, on, axis, top, hem, sectors, wide, reach):
    """Bones [name]0... at the angles [sectors] round [axis] (x, z), hinged at the height [top]; the points [on] of the first version say where the thing is."""
    P, uv, ji, wi, _ = parts[0]; W0 = m.dense(ji, wi); ang = lambda p: np.arctan2(p[:, 0] - axis[0], p[:, 2] - axis[1]); turn = lambda a, b: (a - b + np.pi) % (2 * np.pi) - np.pi; a = ang(P); rows = []; first = len(m.names); out = []
    for k, c in enumerate(sectors):
        d = np.abs(turn(a, c)); near = on & (d < wide)
        low = near & (P[:, 1] < np.quantile(P[near, 1], .02) + .05) if near.sum() > 8 else near
        if low.sum() < 3: low = on & (d < wide * 2) & (P[:, 1] < hem + .08)
        if low.sum() < 3: low = on & (P[:, 1] < hem + .08); 
        up = on & (np.abs(P[:, 1] - top) < .03); up = up & (d < wide) if (up & (d < wide)).sum() > 2 else up
        q = lambda s_: np.array([axis[0] + np.sin(c) * np.hypot(P[s_, 0] - axis[0], P[s_, 2] - axis[1]).mean(), 0, axis[1] + np.cos(c) * np.hypot(P[s_, 0] - axis[0], P[s_, 2] - axis[1]).mean()])
        e, t = q(low), q(up); e[1], t[1] = P[low, 1].mean(), top; follow = W0[low].mean(0); follow /= follow.sum(); n = m.bone(f'{name}{k}', parent, t, e)
        out.append(dict(bone=f'{name}{k}', out=[float(np.sin(c)), 0.0, float(np.cos(c))], end=[round(float(x), 5) for x in e], follow={m.names[j]: round(float(follow[j]), 4) for j in np.nonzero(follow > .01)[0]}))
    tree = cKDTree(np.c_[P, uv]); full = np.zeros((len(P), 80)); g = np.array(sectors); s_ = np.where(on, smooth(top - P[:, 1], 0, max(top - hem, .05) * reach), 0)          # (from there down it is all the bone's)
    o = np.argsort(np.abs(turn(a[:, None], g[None])), 1)[:, :2]; d2 = np.abs(turn(np.take_along_axis(np.tile(g, (len(P), 1)), o, 1), a[:, None])); s2 = d2[:, ::-1] / np.maximum(d2.sum(1, keepdims=True), 1e-6); gap = np.abs(turn(g[o[:, 0]], g[o[:, 1]])); s2[d2.max(1) > gap + 1e-6] = [1, 0]          # beyond the last bone: that one alone
    for k in (0, 1): full[np.arange(len(P)), first + o[:, k]] += s_ * s2[:, k]
    for Q, vv, jj, ww, _ in parts:
        dist, i = tree.query(np.c_[Q, vv]); hit = (dist < .012) & (full[i].sum(1) > .004); k = full[i].sum(1); W = m.dense(jj, ww); strong = np.sort(W, 1)[:, -2:-1]; W = np.where(W >= strong, W, 0); W /= W.sum(1, keepdims=True); m.store(jj, ww, W * (1 - k)[:, None] + full[i], hit)
        out[0].setdefault('points', []).append(int(hit.sum()))
    return out


def under(m, part, on, axis, sectors, apart):
    """Points of what lies beneath (trousers, a back), [apart] from each other: these push from inside. Each: where it is, the limbs it goes with, the bones it can reach."""
    P, _, ji, wi, _ = part; W = m.dense(ji, wi); r = np.hypot(P[:, 0] - axis[0], P[:, 2] - axis[1]); a = np.arctan2(P[:, 0] - axis[0], P[:, 2] - axis[1]); i = np.nonzero(on)[0]; i = i[np.argsort(-r[i])]; keep = []
    for k in i:          # the outermost first; one that lies well inside of another at the same angle and height never touches
        if all(np.linalg.norm(P[k] - P[q]) > apart and not (abs(P[k, 1] - P[q, 1]) < apart * .7 and abs((a[k] - a[q] + np.pi) % (2 * np.pi) - np.pi) < .35 and r[k] < r[q] - .03) for q in keep): keep.append(k)
    out = []; g = np.array(sectors); step = 2 * np.pi / N
    for k in keep:
        j = np.argsort(-W[k])[:2]; w = W[k][j] / W[k][j].sum(); d = np.abs((g - a[k] + np.pi) % (2 * np.pi) - np.pi); far = 2.7 if P[k, 1] < .62 else 2.1 if P[k, 1] < .92 else 1.6; near = [int(x) for x in np.argsort(d)[:5 if far > 2.5 else 4 if far > 2 else 3] if d[x] < step * far]          # (the lower on a leg, the further round it goes)
        if near: out.append(dict(at=[round(float(x), 4) for x in P[k]], limbs={m.names[x]: round(float(y), 3) for x, y in zip(j, w) if y > .02}, bones=near))
    return out


def build(who):
    m = Model(who)
    if 'swing' in m.d.get('extras', {}): print(who, 'has it already'); return
    sw = {}
    if who == 'bride_rain': tuck(m)
    if who in CLOTH:
        parts = list(m.parts('Person')); P = parts[0][0]; on = sheet(P, parts[0][4]); assert on.any(), who; zc = m.rest[m.names.index('UpperLeg.L')][2, 3] + .02; a = np.arctan2(P[on, 0], P[on, 2] - zc); back = (np.abs(a) > 2.6).sum() > 10
        sec = np.arange(N) * 2 * np.pi / N - np.pi + np.pi / N if back else np.linspace(a.min() + .15, a.max() - .15, 5)          # (an apron has no back)
        sw['cloth'] = hang(m, 'Cloth', 'Body', parts, on, (0, zc), .985, P[on, 1].min(), sec, .42, .42); sw['under'] = {'cloth': under(m, parts[0], ~on & (P[:, 1] > P[on, 1].min() - .06) & (P[:, 1] < .97), (0, zc), sec, .07)}
    if who in LONG:
        parts = [p for p in m.parts('Strands') if len(p[0]) > 900]; P = parts[0][0]; H = m.rest[m.names.index('Head')][:3, 3]; top = LONG[who]; ax = (0, .07); a = np.abs(np.arctan2(P[:, 0], P[:, 2] - ax[1])); sec = np.pi + np.array([-1.9, -1.0, 0, 1.0, 1.9]); sec = (sec + np.pi) % (2 * np.pi) - np.pi
        sw['hair'] = hang(m, 'Hair', 'Head', parts, (P[:, 1] < top) & (a > .75), ax, top, P[:, 1].min(), sec, .5, .8); B = next(m.parts('Person')); sw.setdefault('under', {})['hair'] = under(m, B, (B[0][:, 1] > P[:, 1].min() - .05) & (B[0][:, 1] < 1.60) & (np.abs(B[0][:, 0]) < .19), ax, sec, .055)
    if who in TAIL:
        parts = [p for p in m.parts('Strands') if len(p[0]) > 900]; y, z = TAIL[who]; n = len(m.names); P, uv, ji, wi, _ = parts[0]; pull = lambda p: smooth(y - p[:, 1], 0, .14) ** .7 * smooth(-p[:, 2], -z - .045, -z - .012); on = pull(P) > .02; low = on & (P[:, 1] < P[on, 1].min() + .04)
        f = m.dense(ji, wi)[low].mean(0); e = P[low].mean(0); m.bone('Hair0', 'Head', np.array([0, y, z]), e); sw['tail'] = [dict(bone='Hair0', out=[0.0, 0.0, -1.0], end=[round(float(x), 5) for x in e], follow={'Head': 1.0}, points=[])]
        for Q, _, jj, ww, _ in parts: k = pull(Q); W = m.dense(jj, ww) * (1 - k)[:, None]; W[:, n] = k; h = k > .004; m.store(jj, ww, W, h); sw['tail'][0]['points'].append(int(h.sum()))
    m.save(sw); print(who, {k: (len(v), v[0]['points']) for k, v in sw.items() if k != 'under'}, {k: len(v) for k, v in sw.get('under', {}).items()}, len(m.names), 'bones')


if __name__ == '__main__':
    for w in sys.argv[1:] or sorted(set(CLOTH) | set(LONG) | set(TAIL)): build(w)
