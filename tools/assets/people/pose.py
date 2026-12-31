"""WP-220: python3 tools/assets/people/pose.py <dir> <clips.glb> <clip> <time 0..1> names...: writes <dir>/posed/<name>.gltf: the person in that pose, no skeleton, for a look. SPIN: extra turns 'Bone:x,y,z;...' in degrees, local."""
import sys, json, struct, os, base64, numpy as np
from skeleton import quat, M4
D, clips, clip, tt, who = sys.argv[1], sys.argv[2], sys.argv[3], float(sys.argv[4]), sys.argv[5:]
CT = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}; N = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}
def acc(j, blob, i): a = j['accessors'][i]; v = j['bufferViews'][a['bufferView']]; o = v.get('byteOffset', 0) + a.get('byteOffset', 0); n = N[a['type']]; return np.frombuffer(blob, CT[a['componentType']], a['count'] * n, o).reshape(-1, n)
d = open(clips, 'rb').read(); n = struct.unpack('<I', d[12:16])[0]; cj = json.loads(d[20:20 + n]); cb = d[20 + n + 8:]; an = [a for a in cj['animations'] if a['name'] == clip]
if not an: sys.exit('no clip; there are: ' + ' '.join(a['name'] for a in cj['animations']))
key = {}
for ch in an[0]['channels']:
    s = an[0]['samplers'][ch['sampler']]; t = acc(cj, cb, s['input'])[:, 0]; v = acc(cj, cb, s['output']); x = tt * t[-1]; i = min(max(np.searchsorted(t, x), 1), len(t) - 1) if len(t) > 1 else 0; k = (x - t[i - 1]) / max(1e-6, t[i] - t[i - 1]) if i else 0; a, b = v[i - 1] if i else v[0], v[i]
    if ch['target']['path'] == 'rotation' and a @ b < 0: b = -b
    r = a * (1 - k) + b * k; key[(cj['nodes'][ch['target']['node']]['name'], ch['target']['path'])] = r / np.linalg.norm(r) if ch['target']['path'] == 'rotation' else r
os.makedirs(D + '/posed', exist_ok=True)
for w in who:
    j = json.load(open('%s/%s.gltf' % (D, w))); blob = bytearray(open('%s/%s.bin' % (D, w), 'rb').read()); nd = j['nodes']; sk = j['skins'][0]; jn = sk['joints']; ibm = acc(j, blob, sk['inverseBindMatrices']).reshape(-1, 4, 4).transpose(0, 2, 1); par = {c: i for i, x in enumerate(nd) for c in x.get('children', [])}; W = {}
    def world(i):
        if i not in W: x = nd[i]; nm = x['name']; m = M4(quat(key.get((nm, 'rotation'), x.get('rotation', [0, 0, 0, 1]))), key.get((nm, 'translation'), x.get('translation', [0, 0, 0]))); W[i] = world(par[i]) @ m if par.get(i) in jn else m
        return W[i]
    S = np.stack([world(i) @ ibm[k] for k, i in enumerate(jn)])
    for p in j['meshes'][0]['primitives']:
        A = p['attributes']; P, Nn, J, Wt = [np.array(acc(j, blob, A[k])) for k in ('POSITION', 'NORMAL', 'JOINTS_0', 'WEIGHTS_0')]; M = np.einsum('ij,ijkl->ikl', Wt, S[J]); P2 = np.einsum('ikl,il->ik', M[:, :3, :3], P) + M[:, :3, 3]; N2 = np.einsum('ikl,il->ik', M[:, :3, :3], Nn); N2 /= np.linalg.norm(N2, axis=1, keepdims=True)
        for k, a in (('POSITION', P2), ('NORMAL', N2)): v = j['bufferViews'][j['accessors'][A[k]]['bufferView']]; blob[v['byteOffset']:v['byteOffset'] + v['byteLength']] = a.astype('<f4').tobytes()
        j['accessors'][A['POSITION']].update(min=[float(x) for x in P2.min(0)], max=[float(x) for x in P2.max(0)]); del A['JOINTS_0'], A['WEIGHTS_0']
    m = [i for i, x in enumerate(nd) if 'mesh' in x][0]; j['nodes'] = [dict(name='Body', mesh=0)]; j['scenes'] = [dict(nodes=[0])]; j.pop('skins'); j['images'] = [dict(uri='../' + x['uri']) for x in j['images']]; j['buffers'][0]['uri'] = w + '.bin'; json.dump(j, open('%s/posed/%s.gltf' % (D, w), 'w')); open('%s/posed/%s.bin' % (D, w), 'wb').write(bytes(blob))
