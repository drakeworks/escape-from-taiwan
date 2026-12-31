#!/usr/bin/env python3
"""Builds the street's parts (WP-208) and their little sheet of labels into assets/street/.
Usage (project root): python3 tools/assets/street/build_street.py [name ...]"""
import json, os, sys, time
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
import numpy as np, cv2
import kinds
import modules, modules_coast, modules_port, modules_air, modules_lab, modules_search, modules_home, modules_store, modules_mrt, modules_mall, modules_rooms, modules_story, modules_tale, modules_side, modules_lanes, modules_guests, modules_easy, modules_green, modules_shops, modules_tower, item_lib
from item_lib import M


class Kept(item_lib.Item):
    """A part whose pieces know what they are made of: every piece added gets the kind of its colour's name (kinds.py) and the way it is longest."""
    def __init__(self, labels): super().__init__(labels); self.made = {}
    def _keep(self, bm, mat, *a, **k):
        n = len(self.parts)
        if k.get("edge") is None and isinstance(mat, str) and M[mat][3]: k["edge"] = tuple(.72 * c + .28 * w for c, w in zip(M[mat][0], M[mat][3]))   # an edge is rubbed, not outlined
        super()._keep(bm, mat, *a, **k)
        if isinstance(mat, str): self.made.update({j: mat for j in range(n, len(self.parts))})
        return self


class Near(Kept):
    """The part as it is seen from an arm's length: round things take as many sides as that needs, boxes lose their knife edges, pipes bend."""
    def lathe(self, prof, mat, c=(0, 0, 0), r=(0, 0, 0), seg=20, bevel=0, smooth=40): q = max(p[0] for p in prof); h = max(p[1] for p in prof) - min(p[1] for p in prof); return super().lathe(prof, mat, c, r, kinds.sides(q, max(2 * q, h), seg) if seg > 6 else seg, bevel, smooth)
    def rod(self, a, b, q, mat, seg=12, bevel=.0006, q2=None): return super().rod(a, b, q, mat, kinds.sides(max(q, q2 or 0), 0, seg, 28) if seg > 4 else seg, bevel, q2)
    def tube(self, pts, q, mat, seg=8, closed=False, flat=1.0):
        P = [np.array(p, float) for p in pts]
        if q > .006 and not closed and 2 < len(P) < 9:   # a pipe's corners are bends
            R = [P[0]]
            for a, b, c in zip(P, P[1:], P[2:]):
                u, v = a - b, c - b; lu, lv = np.linalg.norm(u), np.linalg.norm(v)
                if lu < 1e-6 or lv < 1e-6 or u @ v / (lu * lv) < -.93: R.append(b); continue
                d = min(.42 * lu, .42 * lv, 5 * q); R += [b + u / lu * d, b * .5 + (b + u / lu * d) * .25 + (b + v / lv * d) * .25, b + v / lv * d]
            P = R + [P[-1]]
        return super().tube(P, q, mat, kinds.sides(q, 0, seg, 20) if seg > 4 else seg, closed, flat)
    def arc(self, q, a0, a1, tube, mat, c=(0, 0, 0), r=(0, 0, 0), n=16, seg=8, flat=1.0): return super().arc(q, a0, a1, tube, mat, c, r, max(n, int(kinds.sides(q, 2 * q, 6) * abs(a1 - a0) / 360) + 1), seg, flat)
    def blob(self, sx, sy, sz, mat, c=(0, 0, 0), r=(0, 0, 0), p=2.0, rough=0, seed=1, nu=18, nv=10, smooth=60): q = max(sx, sz) / 2; k = kinds.sides(q, 2 * q, nu, 28); return super().blob(sx, sy, sz, mat, c, r, p, rough, seed, k, max(nv, int(nv * k / nu * .8)), smooth)
    def wrap(self, key, q, h, px, draw, c=(0, 0, 0), r=(0, 0, 0), a0=-62, a1=298, rough=.5, metal=0, seg=24, q2=None): return super().wrap(key, q, h, px, draw, c, r, a0, a1, rough, metal, max(seg, 36), q2)
    def box(self, sx, sy, sz, mat, c=(0, 0, 0), r=(0, 0, 0), bevel=.0015, segs=2):
        S = sorted((sx, sy, sz))
        if bevel == 0 and self.soft and S[0] >= .024 and S[1] >= .10: bevel, segs = min(max(S[0] * .05, .0018), .006), 1
        return super().box(sx, sy, sz, mat, c, r, bevel, segs)
    soft = True


class Far(Kept):
    """The same part as it is drawn from some way off: a bar is a strip facing out, pipes have three sides, one leaf stands for three."""
    simple = True
    def strip(self, a, b, w, mat):
        a, b = np.array(a, float), np.array(b, float); d = b - a; L = np.linalg.norm(d)
        if L < .05: return self
        d /= L; n = np.array((0, 0, 1.)) if abs(d[2]) < .7 else np.array((1., 0, 0)); s = np.cross(d, n); s /= max(np.linalg.norm(s), 1e-6); q = [a - s * w / 2, a + s * w / 2, b + s * w / 2, b - s * w / 2]; rm = np.array(self.T.to_3x3()); of = np.array(self.T.translation); col, ro, me, _ = M[mat] if isinstance(mat, str) else mat
        V = [rm @ q[k] + of for k in (0, 1, 2, 0, 2, 3)]; self.parts.append((V, [rm @ n] * 6, [col] * 6, [(ro, me)] * 6, [(.004, .004)] * 6)); return self
    def box(self, sx, sy, sz, mat, c=(0, 0, 0), r=(0, 0, 0), bevel=0, segs=1):
        S = sorted((sx, sy, sz))
        if S[1] < .045: ax = int(np.argmax((sx, sy, sz))); h = np.zeros(3); h[ax] = (sx, sy, sz)[ax] / 2; R = np.array(item_lib.rot(*r).to_3x3()); c = np.array(c); return self.strip(c - R @ h, c + R @ h, S[1], mat)
        return super().box(sx, sy, sz, mat, c, r, 0, 1)
    def rod(self, a, b, q, mat, seg=12, bevel=0, q2=None): return self.strip(a, b, q * 2, mat) if q < .03 else super().rod(a, b, q, mat, 5, 0, q2)
    def tube(self, pts, q, mat, seg=8, closed=False, flat=1.0):
        if q < .008 and mat != "tint_metal": return self
        P = [np.array(p, float) for p in pts]; P = P[::2] + ([P[-1]] if len(P) % 2 == 0 else [])
        if q < .03: [self.strip(a, b, q * 2, mat) for a, b in zip(P, P[1:])]; return self
        return super().tube(P, q, mat, 4, False, flat)
    def lathe(self, prof, mat, c=(0, 0, 0), r=(0, 0, 0), seg=20, bevel=0, smooth=40): return super().lathe(prof, mat, c, r, max(seg // 2, 5), 0, smooth)
    def slab(self, pts, t, mat, axis="x", c=(0, 0, 0), r=(0, 0, 0), bevel=0, segs=1, holes=()): return super().slab(pts, t, mat, axis, c, r, 0, 1)
    def blob(self, sx, sy, sz, mat, c=(0, 0, 0), r=(0, 0, 0), p=2.0, rough=0, seed=1, nu=18, nv=10, smooth=60): return super().blob(sx, sy, sz, mat, c, r, p, rough, seed, max(nu // 2, 5), max(nv // 2, 4), smooth)
    def leaves(self, at, size, mat, seed=1, wide=.45, droop=.3, out=(0, 0, 0)): at = np.atleast_2d(np.asarray(at, float)); k = 3 if len(at) > 8 else 1; f = 1.65 if k > 1 else 1; return super().leaves(at[::k], tuple(v * f for v in size) if isinstance(size, tuple) else size * f, mat, seed, wide, droop, out)
    def cards(self, at, size, mat, seed=1, cell=(0, 0), out=(0, 0, 0), tilt=.55, n0=None): at = np.atleast_2d(np.asarray(at, float)); k = 3 if len(at) > 8 else 1; f = 1.55 if k > 1 else 1; return super().cards(at[::k], tuple(v * f for v in size) if isinstance(size, tuple) else size * f, mat, seed, cell, out, tilt, n0)


def dressed(i, stands, strength=.62):
    """The part's pieces, each vertex with what it is made of, every piece a little paler or darker than the next of its kind, and dark where little light
    gets in: between the goods on a shelf, under a table, where a thing stands on the ground."""
    import trimesh
    g = np.random.default_rng(len(i.parts)); by = {}; [by.setdefault((*np.round(v[0], 4), round(v[1], 3), round(v[2], 3)), n) for n, v in M.items()]; P, L = [], []
    for k, (V, N, C, R, U) in enumerate(i.parts):
        V, N, C, R, U = (np.array(a, 'f4') for a in (V, N, C, R, U)); name = i.made.get(k) or by.get((*np.round(C[0], 4), round(float(R[0][0]), 3), round(float(R[0][1]), 3)), ""); kind = kinds.kind_of(name, float(R[0][0]), float(R[0][1]))
        plain = np.ptp(U[:, 0]) + np.ptp(U[:, 1]) < 1e-6; leaf = k in getattr(i, "green", ())
        axis = int(np.argmax(np.ptp(V, axis=0))) if len(V) else 1
        if plain and "tint" not in name and len(V) < 4000: C = np.clip(C * g.uniform(.93, 1.07), 0, 1)
        P.append((V, N, np.c_[C, np.full(len(C), (kind * 4 + axis) / 255 if not leaf else 1, 'f4')], R, U)); L.append(leaf)
    if not P or name in ("",) and len(P) > 4000: return P
    if all(L): return P
    V, N = np.concatenate([p[0] for p, l in zip(P, L) if not l]), np.concatenate([p[1] for p, l in zip(P, L) if not l]); T = np.arange(len(V)).reshape(-1, 3); size = float(np.ptp(V, axis=0).max()); reach = float(np.clip(size * .30, .10, .9))
    if stands:
        lo, hi = V.min(0) - 2, V.max(0) + 2; f = np.array([(lo[0], -.002, lo[2]), (hi[0], -.002, lo[2]), (hi[0], -.002, hi[2]), (lo[0], -.002, hi[2])], 'f4'); Q = np.concatenate([V, f]); T = np.concatenate([T, [[len(V), len(V) + 1, len(V) + 2], [len(V), len(V) + 2, len(V) + 3]]])
    else: Q = V
    if len(T) > 60000: return P
    key = np.c_[np.round(V, 3), np.round(N, 1)]; _, first, back = np.unique(key, axis=0, return_index=True, return_inverse=True); back = back.reshape(-1); v, n = V[first], N[first]; n = n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-6)
    r = trimesh.ray.ray_pyembree.RayMeshIntersector(trimesh.Trimesh(Q, T, process=False), scale_to_box=False); K = 40; a = (np.arange(K) + .5) / K; z = np.sqrt(1 - a); t = np.arange(K) * 2.399963; D = np.c_[np.cos(t) * np.sqrt(a), np.sin(t) * np.sqrt(a), z]
    s = np.where(np.abs(n[:, :1]) < .7, (1, 0, 0), (0, 1, 0)); x = np.cross(n, s); x /= np.linalg.norm(x, axis=1, keepdims=True); y = np.cross(n, x); hidden = np.zeros(len(v))
    for d in D:
        w = x * d[0] + y * d[1] + n * d[2]; o = v + n * .0015 + w * .001; at, ray, _ = r.intersects_location(o, w, multiple_hits=False)
        if len(ray): far = np.linalg.norm(at - o[ray], axis=1); np.add.at(hidden, ray, np.clip(1 - far / reach, 0, 1) ** .7)
    dark = (1 - strength * np.clip(hidden / K, 0, 1))[back].astype('f4'); e = 0; out_ = []
    for (V, N, C, R, U), l in zip(P, L):
        if l: out_.append((V, N, C, R, U)); continue
        C = C.copy(); C[:, :3] *= dark[e:e + len(V), None]; e += len(V); out_.append((V, N, C, R, U))
    return out_


def keep(i, path):
    """Saves a part. The second UV must stay within 0..1 (the engine packs it): its first half holds the roughness of plain vertices, its
    second half that of those that take the copy's colour."""
    lo = min(float(np.min(np.array(p[0])[:, 1])) for p in i.parts if len(p[0])); i.parts = dressed(i, abs(lo) < .03)
    i.parts = [(V, N, C, np.c_[np.where(R[:, 0] < 1.5, R[:, 0] * .5, .5 + (R[:, 0] - 2) * .5), R[:, 1]], U) for V, N, C, R, U in i.parts]; return i.save(path)


out = os.environ.get("STREET_OUT") or os.path.join(ROOT, "assets", "street"); os.makedirs(out, exist_ok=True); L = item_lib.Labels(2048, 8192); total = 0
BASE = {}
for f in modules.MODULES.values():
    i = item_lib.Item(L); f(i); BASE[f] = sum(len(p[0]) for p in i.parts) // 3
    if f.__module__ == "modules_shops": f(Far(L))      # the dice fall otherwise there: other goods, other labels
LAYOUT = os.path.join(HERE, "labels_layout.json"); L.lay(json.load(open(LAYOUT)) if os.path.exists(LAYOUT) else None)   # labels keep their places, so that a part can be built alone
json.dump({k: [*L.place[k], *L.asked[k]] for k in sorted(L.place)}, open(LAYOUT, "w"), indent=0)
[L.cell(k, w, h, L.how[k]) for k, (w, h) in list(L.asked.items())]      # every label, also when only some parts are built again
for n, f in modules.MODULES.items():
    if sys.argv[1:] and n not in sys.argv[1:]: continue
    for ease, soft in ((1, True), (1.8, True), (3.2, True), (6, False), (30, False)):   # what is large and full of small round things is looked at from further off
        kinds.FROM = .7 * ease; i = Near(L); i.soft = soft; f(i)
        if sum(len(p[0]) for p in i.parts) // 3 <= max(6500, 1.7 * BASE[f]): break
    kinds.FROM = .7; t = keep(i, os.path.join(out, n + ".gltf")); total += t; V = i.arrays()[0]; far = 0
    if t > 150 and not n.endswith("_dot"): j = Far(L); f(j); far = keep(j, os.path.join(out, n + "_far.gltf"))
    print("%-22s %6d triangles, %5d far  %s" % (n, t, far, (V.max(0) - V.min(0)).round(2).tolist()), flush=True)
cv2.imwrite(os.path.join(out, "labels.png"), np.frombuffer(L.s.get_data(), 'u1').reshape(L.high, L.wide, 4)[..., :3]); print("labels: %d of %d rows; %d triangles" % (L.rows, L.high, total))
