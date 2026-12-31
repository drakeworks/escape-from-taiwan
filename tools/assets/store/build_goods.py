#!/usr/bin/env python3
"""Builds everything the stores sell (goods.py) into one file, assets/store/goods.gltf: a mesh each, and "<name>_far", the same in a few
faces; the wrappings on one sheet, goods.png. Usage (project root): python3 tools/assets/store/build_goods.py"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
import goods
import numpy as np, cv2, item_lib
from item_lib import M
M["bottle_c"] = ((.50, .62, .68), .10, 0, None)


class Far(item_lib.Item):
    """Seen from across the shop."""
    def box(self, sx, sy, sz, mat, c=(0, 0, 0), r=(0, 0, 0), bevel=0, segs=1): return self if sorted((sx, sy, sz))[1] < .02 else super().box(sx, sy, sz, mat, c, r, 0, 1)
    def cyl(self, q, h, mat, c=(0, 0, 0), r=(0, 0, 0), seg=20, bevel=0, q2=None): return super().cyl(q, h, mat, c, r, min(seg, 6), 0, q2)


out = os.path.join(ROOT, "assets", "store"); os.makedirs(out, exist_ok=True); L = item_lib.Labels(2048, 2048)
_cell = L.cell; L.cell = lambda k, w, h, d: _cell(k, int(w * 1.15), int(h * 1.15), d)   # the sheet has room: sharper print
for a, b, w, f in goods.GOODS.values(): f(item_lib.Item(L))
L.lay(); blob = b""; views, acc, meshes, nodes = [], [], [], []; total = 0
def put(a, target):
    global blob
    views.append({"buffer": 0, "byteOffset": len(blob), "byteLength": a.nbytes, "target": target}); blob += a.tobytes(); blob += b"\0" * (-len(blob) % 4); return len(views) - 1
for n, (area, brand, wide, f) in goods.GOODS.items():
    for far in (0, 1):
        i = Far(L) if far else item_lib.Item(L); f(i); i.parts = [(V, N, C, [((r * .5 if r < 1.5 else .5 + (r - 2) * .5), m) for r, m in R], U) for V, N, C, R, U in i.parts]; V, N, C, R, U = i.arrays(); key = {}; idx = []; keep = []
        for k in range(len(V)):
            t = (*np.round(V[k], 5), *np.round(N[k], 2), *np.round(C[k], 3), *np.round(R[k], 2), *np.round(U[k], 5)); j = key.setdefault(t, len(key)); idx.append(j)
            if j == len(keep): keep.append(k)
        V, N, C, R, U = (a[keep] for a in (V, N, C, R, U)); C = np.c_[np.sqrt(C), np.ones(len(C), 'f4')].astype('f4'); T = np.array(idx, 'u4').reshape(-1, 3); g = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); bad = np.einsum('ij,ij->i', g, N[T].sum(1)) < 0; T[bad] = T[bad][:, [0, 2, 1]]
        at = {}
        for name, a, ty in (("POSITION", V, "VEC3"), ("NORMAL", N, "VEC3"), ("TEXCOORD_0", U, "VEC2"), ("TEXCOORD_1", R, "VEC2"), ("COLOR_0", C, "VEC4")): acc.append(dict({"bufferView": put(a.astype('f4'), 34962), "componentType": 5126, "count": len(a), "type": ty}, **({"min": V.min(0).tolist(), "max": V.max(0).tolist()} if name == "POSITION" else {}))); at[name] = len(acc) - 1
        acc.append({"bufferView": put(T.reshape(-1).astype('u4'), 34963), "componentType": 5125, "count": T.size, "type": "SCALAR"}); id_ = n + ("_far" if far else ""); meshes.append({"name": id_, "primitives": [{"attributes": at, "indices": len(acc) - 1, "material": 0}]}); nodes.append({"name": id_, "mesh": len(meshes) - 1}); total += len(T)
        if not far: size = (V.max(0) - V.min(0)).round(3).tolist(); near = len(T)
    print("%-18s %5d triangles, %4d far  %s" % (n, near, len(T), size))
json.dump({"asset": {"version": "2.0", "generator": "tools/assets/store"}, "scene": 0, "scenes": [{"nodes": list(range(len(nodes)))}], "nodes": nodes, "materials": [{"name": "goods"}], "meshes": meshes, "buffers": [{"uri": "goods.bin", "byteLength": len(blob)}], "bufferViews": views, "accessors": acc}, open(os.path.join(out, "goods.gltf"), "w")); open(os.path.join(out, "goods.bin"), "wb").write(blob)
json.dump({n: {"area": a, "brand": b, "wide": w} for n, (a, b, w, f) in goods.GOODS.items()}, open(os.path.join(out, "goods.json"), "w"), indent=1)
cv2.imwrite(os.path.join(out, "goods.png"), np.frombuffer(L.s.get_data(), 'u1').reshape(L.high, L.wide, 4)[..., :3]); print("%d goods, %d triangles, labels %d of %d rows" % (len(goods.GOODS), total, L.rows, L.high))
