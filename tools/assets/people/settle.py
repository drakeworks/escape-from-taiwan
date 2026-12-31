"""WP-231: every clip on the ground. The pose of each frame is laid on a real body (the lightest version of one of the game's people: its skin, its weights) and its lowest place
found; the whole pose is raised or lowered so that it touches: always for who stands, walks, kneels or lies, and by one amount over the whole clip for who leaves the ground.
Before that a foot that stands is set flat on it (stances.legs): the libraries' feet hung 3 to 8 cm over the ground, the crawl lay 26 cm in it, the falls 16."""
import json, base64, os, struct
import numpy as np
from mathutils import Matrix, Vector
from stances import legs
FLIES = ('Air', 'Run', 'Run_Arms', 'Run_Attack', 'Zombie_Run', 'Rifle_Run', 'Roll', 'Run_Back', 'Run_Left', 'Run_Right', 'Run_Shoot')
STANDS = ('Zombie_Idle', 'Zombie_Scratch', 'Zombie_Bite', 'Zombie_Hit', 'Zombie_Slam', 'Hit_Chest', 'Hit_Head', 'Crouch_Idle', 'Punch_Cross', 'Push', 'Pistol_Reload', 'Sword_Regular_B', 'Idle_Loop', 'TreeChopping', 'Idle', 'Rifle_Idle', 'Rifle_Aim', 'Rifle_Hit', 'Rifle_Reload', 'Rifle_Shot', 'Talk_Old', 'Interact', 'Wave', 'Punch_Left', 'Punch_Right')
C = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]], float)          # Blender's axes to glTF's


class Flesh:
    def __init__(self, gltf):
        d = json.load(open(gltf)); here = os.path.dirname(gltf); bufs = [open(os.path.join(here, b['uri']), 'rb').read() if not b['uri'].startswith('data:') else base64.b64decode(b['uri'].split(',')[1]) for b in d['buffers']]
        def acc(i):
            a = d['accessors'][i]; v = d['bufferViews'][a['bufferView']]; t = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}[a['componentType']]; c = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}[a['type']]; o = v.get('byteOffset', 0) + a.get('byteOffset', 0); w = np.dtype(t).itemsize * c; st = v.get('byteStride', w)
            return np.array([np.frombuffer(bufs[v['buffer']], t, c, o + k * st) for k in range(a['count'])])
        m = next(m for m in d['meshes'] if m['name'] == 'Far1'); P, J, W, Vn = [], [], [], 0
        for p in m['primitives']:
            A = p['attributes']; P.append(acc(A['POSITION'])); J.append(acc(A['JOINTS_0']).astype(int)); w = acc(A['WEIGHTS_0']).astype(float); W.append(w / w.sum(1, keepdims=True))
        self.P = np.c_[np.vstack(P), np.ones(sum(map(len, P)))]; self.J = np.vstack(J); self.W = np.vstack(W); s = d['skins'][0]; self.names = [d['nodes'][j]['name'] for j in s['joints']]; self.inv = acc(s['inverseBindMatrices']).reshape(-1, 4, 4).transpose(0, 2, 1).astype(float)

    def heights(self, W):
        M = []
        for n, inv in zip(self.names, self.inv):
            A = np.array(W[n]); G = np.eye(4); G[:3, :3] = C @ A[:3, :3]; G[:3, 3] = C @ A[:3, 3]; M.append((G @ inv)[1])
        M = np.array(M); return np.einsum('ij,ij->i', self.W, np.einsum('ikc,ic->ik', M[self.J], self.P))


def soles(T, W, f):
    r = T[f]; a = r.translation; h = Matrix(W[f]) @ r.inverted(); return min((h @ (a + Vector((0, y, -a.z)))).z for y in (.06, -.13))
def shift(W, z, keep=('Root', 'PT.L', 'PT.R')):
    for b in W:
        if b not in keep: W[b].translation.z += z


def settle(name, frames, body, flesh, plant=.09):
    n = name.replace('_Loop', '').replace('_B', '').replace('_C', '').replace('Run_D', 'Run').replace('_Old', '') if not name.startswith('Sword') else name; T = body.T
    if n in FLIES: z = -min(min(soles(T, W, 'Foot.L'), soles(T, W, 'Foot.R')) for W in frames) if n != 'Roll' else -min(flesh.heights(W).min() for W in frames);     # (by the sole: the tips of the toes bend as it pushes off)
    if n in FLIES: [shift(W, z) for W in frames]; return z, z
    if n in STANDS or n.startswith('Idle_'):
        lift = -float(np.median([min(soles(T, W, 'Foot.L'), soles(T, W, 'Foot.R')) for W in frames]))
        for W in frames:
            shift(W, lift); F = {}
            for f in ('Foot.L', 'Foot.R'): z = soles(T, W, f); m = W[f].copy(); m.translation.z -= z if z < plant else 0; F[f] = m
            legs(body, W, F, Vector((0, -1, 0))) if name.startswith(('Zombie', 'Hit', 'Push', 'Punch_Cross', 'Tree', 'Crouch_Idle', 'Pistol', 'Sword_R')) else None
    if n in ('Crawl_Attack', 'Crawl_Hit'): z = -flesh.heights(frames[0]).min(); [shift(W, z) for W in frames]; return z, z      # an arm swung low does not raise the body
    z = np.array([-flesh.heights(W).min() for W in frames]); q = np.r_[z[:1].repeat(3), z, z[-1:].repeat(3)] if abs(z[0] - z[-1]) > .004 or len(z) < 8 else np.r_[z[-4:-1], z, z[1:4]]; s = np.convolve(q, np.array([1, 2, 3, 4, 3, 2, 1]) / 16., 'valid')
    for W, a in zip(frames, s): shift(W, float(a))
    return z.min(), z.max()
