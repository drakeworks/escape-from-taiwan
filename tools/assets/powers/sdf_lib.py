"""WP-218: shapes for the powers' things (the slipper, the stool, Zhen's hands), shared by the build_*.py scripts here. No model of its own.
A thing is one field (a signed distance, m): made of tapered capsules, rounded boxes and outlines, melted together with smin(); polygonise() turns
it into triangles and thins them, paint() draws its colour, roughness and normal map texel by texel from functions of the place on it, Glb writes the file."""
import json, math, os, struct
import numpy as np

V = lambda *a: np.array(a, float)


def cone(P, a, b, ra, rb, flat=1.0):
    """Distance to a capsule from a to b, its radius running from ra to rb; [flat] < 1 squashes it up and down."""
    d = b - a; t = np.clip(((P - a) @ d) / (d @ d), 0, 1); q = P - (a + t[..., None] * d)
    if flat != 1.0: q = q * np.array([1, 1 / flat, 1])
    return (np.sqrt((q * q).sum(-1)) - (ra + (rb - ra) * t)) * (min(1, flat) if flat != 1 else 1)


def smin(a, b, k):
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b + (a - b) * h - k * h * (1 - h)


def outline(P2, poly):
    """Distance in the plane to a closed outline (n x 2 points), inside negative."""
    a = poly; b = np.roll(poly, -1, 0); e = b - a; best = np.full(P2.shape[:-1], 1e9); ins = np.zeros(P2.shape[:-1], bool); x, y = P2[..., 0], P2[..., 1]
    for (ax, ay), (ex, ey), (bx, by) in zip(a, e, b):
        qx, qy = x - ax, y - ay; t = np.clip((qx * ex + qy * ey) / (ex * ex + ey * ey + 1e-18), 0, 1); best = np.minimum(best, (qx - ex * t) ** 2 + (qy - ey * t) ** 2)
        c = ((ay > y) != (by > y)); ins ^= c & (x < (bx - ax) * (y - ay) / (by - ay + 1e-18) + ax)
    return np.where(ins, -1, 1) * np.sqrt(best)


def slab(d2, y, half, r):
    """An outline (its plane distance [d2]) given a thickness of 2 x [half] about y 0, its edges rounded by [r]."""
    a, b = d2 + r, np.abs(y) - half + r; return np.minimum(np.maximum(a, b), 0) + np.sqrt(np.maximum(a, 0) ** 2 + np.maximum(b, 0) ** 2) - r


def rbox2(x, y, hx, hy, r):
    a, b = np.abs(x) - hx + r, np.abs(y) - hy + r; return np.minimum(np.maximum(a, b), 0) + np.sqrt(np.maximum(a, 0) ** 2 + np.maximum(b, 0) ** 2) - r


def grad(body, P, e=4e-4):
    g = np.stack([body(P + V(e, 0, 0)) - body(P - V(e, 0, 0)), body(P + V(0, e, 0)) - body(P - V(0, e, 0)), body(P + V(0, 0, e)) - body(P - V(0, 0, e))], -1)
    return g / (np.linalg.norm(g, axis=-1, keepdims=True) + 1e-12)


def polygonise(body, lo, hi, step, tris, density=None, keep=None, angle=70.0, margin=.006):
    """Triangles of [body] in the box lo..hi. [density]: (vertices) -> 0..1, how much of the fineness each place keeps; [keep]: (centres) -> which stay.
    Returns (points, triangles, the picture's coordinates per corner)."""
    from skimage import measure
    import bpy
    ax = [np.arange(l, h, step) for l, h in zip(lo, hi)]; vol = np.empty([len(a) for a in ax], np.float32)
    yy, zz = np.meshgrid(ax[1], ax[2], indexing="ij")
    for i, xv in enumerate(ax[0]): vol[i] = body(np.stack([np.full_like(yy, xv), yy, zz], -1))
    v, f, _, _ = measure.marching_cubes(vol, 0.0, spacing=(step,) * 3); v = v + lo
    if keep is not None: f = f[keep(v[f].mean(1))]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    me = bpy.data.meshes.new("h"); me.from_pydata(v.tolist(), [], f[:, ::-1].tolist()); me.validate(); ob = bpy.data.objects.new("h", me); bpy.context.scene.collection.objects.link(ob); bpy.context.view_layer.objects.active = ob; ob.select_set(True)
    co = np.array([q.co[:] for q in me.vertices]); m = ob.modifiers.new("d", "DECIMATE"); m.ratio = tris / len(me.polygons)
    if density is not None:
        g = ob.vertex_groups.new(name="k"); lv = np.round(np.clip(density(co), 0, 1) * 10) / 10
        for l in np.unique(lv): g.add(np.where(lv == l)[0].tolist(), float(l), "REPLACE")
        m.vertex_group = "k"; m.vertex_group_factor = .55; m.invert_vertex_group = True
    bpy.ops.object.modifier_apply(modifier="d")
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.uv.smart_project(angle_limit=math.radians(angle), island_margin=margin, area_weight=.2); bpy.ops.object.mode_set(mode="OBJECT")
    me = ob.data; me.calc_loop_triangles(); co = np.array([q.co[:] for q in me.vertices]); uvl = np.array([q.uv[:] for q in me.uv_layers[0].data])
    T = np.array([(t.vertices[:], t.loops[:]) for t in me.loop_triangles]); tv, tl = T[:, 0], T[:, 1]
    for _ in range(3): co -= body(co)[:, None] * grad(body, co)               # back onto the surface after the thinning
    for _ in range(12):                                                 # a sliver that turned over: its corners towards their neighbours, and back onto the surface
        fn = np.cross(co[tv[:, 1]] - co[tv[:, 0]], co[tv[:, 2]] - co[tv[:, 0]]); bad = (fn * grad(body, co[tv].mean(1))).sum(1) < .15 * np.linalg.norm(fn, axis=1)
        if not bad.any(): break
        s = np.zeros_like(co); c = np.zeros(len(co))
        for a, b in ((0, 1), (1, 2), (2, 0)): np.add.at(s, tv[:, a], co[tv[:, b]]); np.add.at(s, tv[:, b], co[tv[:, a]]); np.add.at(c, tv[:, a], 1); np.add.at(c, tv[:, b], 1)
        v = np.unique(tv[bad]); v = v[c[v] > 5]; co[v] = co[v] * .4 + (s[v] / c[v][:, None]) * .6; co[v] -= body(co[v])[:, None] * grad(body, co[v])
    print("turned over", int(bad.sum()), "of", len(tv)); return co, tv, uvl[tl]


def noise3(P, cell, seed):
    """Smooth value noise in space, -1..1."""
    q = P / cell; i = np.floor(q).astype(np.int64); f = q - i; f = f * f * (3 - 2 * f); out = 0
    for c in range(8):
        o = np.array([c & 1, c >> 1 & 1, c >> 2 & 1]); h = (i + o) @ np.array([374761393, 668265263, 2147483647 % 1274126177]) + seed * 1013904223
        h = (h ^ (h >> 13)) * 1274126177 & 0xFFFFFFFF; r = ((h ^ (h >> 16)) & 0xFFFF) / 32767.5 - 1; w = np.prod(np.where(o, f, 1 - f), -1); out = out + r * w
    return out


def tangents(P, N, U, F):
    e1, e2 = P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]; d1, d2 = U[F[:, 1]] - U[F[:, 0]], U[F[:, 2]] - U[F[:, 0]]
    r = d1[:, 0] * d2[:, 1] - d2[:, 0] * d1[:, 1]; r = np.where(np.abs(r) < 1e-12, 1e-12, r); t = (e1 * d2[:, 1:2] - e2 * d1[:, 1:2]) / r[:, None]; b = (e2 * d1[:, 0:1] - e1 * d2[:, 0:1]) / r[:, None]
    T = np.zeros_like(P); Bt = np.zeros_like(P)
    for k in range(3): np.add.at(T, F[:, k], t / (np.linalg.norm(t, axis=1, keepdims=True) + 1e-12)); np.add.at(Bt, F[:, k], b / (np.linalg.norm(b, axis=1, keepdims=True) + 1e-12))
    T -= N * (T * N).sum(1, keepdims=True); T /= np.linalg.norm(T, axis=1, keepdims=True) + 1e-12; w = np.where((np.cross(N, T) * Bt).sum(1) < 0, -1.0, 1.0); return np.c_[T, w]


def paint(P, N, Tn, U, F, colour, height, out, S=1024):
    """The skin's picture and its normal map, texel by texel."""
    import cv2
    pos = np.zeros((S, S, 3)); nor = np.zeros((S, S, 3)); tan = np.zeros((S, S, 4)); hit = np.zeros((S, S), bool); px = U * S - .5
    for f in F:
        a, b, c = px[f]; x0, y0 = np.floor(np.minimum(np.minimum(a, b), c)).astype(int) - 1; x1, y1 = np.ceil(np.maximum(np.maximum(a, b), c)).astype(int) + 1
        x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, S - 1), min(y1, S - 1); X, Y = np.meshgrid(np.arange(x0, x1 + 1), np.arange(y0, y1 + 1)); den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if abs(den) < 1e-9: continue
        l0 = ((b[1] - c[1]) * (X - c[0]) + (c[0] - b[0]) * (Y - c[1])) / den; l1 = ((c[1] - a[1]) * (X - c[0]) + (a[0] - c[0]) * (Y - c[1])) / den; l2 = 1 - l0 - l1; m = (l0 > -.02) & (l1 > -.02) & (l2 > -.02)
        if not m.any(): continue
        w = np.stack([l0[m], l1[m], l2[m]], 1); yy, xx = Y[m], X[m]; pos[yy, xx] = w @ P[f]; nor[yy, xx] = w @ N[f]; tan[yy, xx, :3] = w @ Tn[f][:, :3]; tan[yy, xx, 3] = Tn[f][0, 3]; hit[yy, xx] = True
    p = pos[hit]; n = nor[hit]; n /= np.linalg.norm(n, axis=1, keepdims=True); t = tan[hit]; tt = t[:, :3] - n * (t[:, :3] * n).sum(1, keepdims=True); tt /= np.linalg.norm(tt, axis=1, keepdims=True); bt = np.cross(n, tt) * t[:, 3:4]
    col, rough, _ = colour(p, n); e = 1.6e-4; dt = (height(p + tt * e, n) - height(p - tt * e, n)) / (2 * e); db = (height(p + bt * e, n) - height(p - bt * e, n)) / (2 * e); k = 1.0
    nm = np.stack([-dt * k, -db * k, np.ones(len(p))], 1); nm /= np.linalg.norm(nm, axis=1, keepdims=True)
    A = np.zeros((S, S, 4), np.uint8); A[hit] = np.c_[col[:, ::-1] * 255, rough * 255].astype(np.uint8); M = np.full((S, S, 3), (255, 128, 128), np.uint8); M[hit] = ((nm[:, ::-1] * np.array([1, 1, 1]) * .5 + .5) * 255).astype(np.uint8)
    from scipy.ndimage import distance_transform_edt                    # between the islands: the nearest painted texel, so that no filter finds a hole
    ix = distance_transform_edt(~hit, return_distances=False, return_indices=True); A = A[ix[0], ix[1]]; M = M[ix[0], ix[1]]
    os.makedirs(os.path.dirname(out), exist_ok=True); cv2.imwrite(out + ".png", A[..., :3]); cv2.imwrite(out + "_r.png", A[..., 3]); cv2.imwrite(out + "_n.png", M)


class Glb:
    def __init__(s): s.bin = bytearray(); s.views = []; s.acc = []
    def add(s, a, kind, target=None, mm=False):
        a = np.ascontiguousarray(a); ct = {"float32": 5126, "uint16": 5123, "uint8": 5121, "uint32": 5125}[a.dtype.name]
        while len(s.bin) % 4: s.bin.append(0)
        v = {"buffer": 0, "byteOffset": len(s.bin), "byteLength": a.nbytes}; v.update({"target": target} if target else {}); s.bin += a.tobytes(); s.views.append(v); c = {"bufferView": len(s.views) - 1, "componentType": ct, "count": len(a), "type": kind}
        if mm: c["min"], c["max"] = a.min(0).tolist(), a.max(0).tolist()
        s.acc.append(c); return len(s.acc) - 1


    def save(s, path, js):
        js = js | {"accessors": s.acc, "bufferViews": s.views, "buffers": [{"byteLength": len(s.bin)}]}; j = json.dumps(js, separators=(",", ":")).encode(); j += b" " * (-len(j) % 4); b = bytes(s.bin) + b"\0" * (-len(s.bin) % 4)
        os.makedirs(os.path.dirname(path), exist_ok=True); open(path, "wb").write(struct.pack("<4sII", b"glTF", 2, 28 + len(j) + len(b)) + struct.pack("<I4s", len(j), b"JSON") + j + struct.pack("<I4s", len(b), b"BIN\0") + b)


def quat(R):
    w = math.sqrt(max(0, 1 + R[0, 0] + R[1, 1] + R[2, 2])) / 2
    if w > 1e-4: return [(R[2, 1] - R[1, 2]) / (4 * w), (R[0, 2] - R[2, 0]) / (4 * w), (R[1, 0] - R[0, 1]) / (4 * w), w]
    raise ValueError("turned right round")




def weld(co, tv, tuv):
    """polygonise()'s corners as (points, coordinates, triangles) with a point for each place and coordinate."""
    keys = {}; P, U, F = [], [], []
    for t, uvs in zip(tv, tuv):
        f = []
        for v, uv in zip(t, uvs):
            k = (int(v), round(float(uv[0]), 5), round(float(uv[1]), 5))
            if k not in keys: keys[k] = len(P); P.append(co[v]); U.append((uv[0], 1 - uv[1]))
            f.append(keys[k])
        F.append(f)
    return np.array(P), np.array(U), np.array(F)


def skin_of(body, lo, hi, step, tris, **kw):
    """The whole of it: (P, N, T, U, F) of a field."""
    P, U, F = weld(*polygonise(body, lo, hi, step, tris, **kw)); N = grad(body, P)
    if (np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]) * N[F[:, 0]]).sum() < 0: F = F[:, ::-1]
    return P, N, tangents(P, N, U, F), U, F


def write_plain(path, parts):
    """An unskinned model: name -> surfaces {P, N, F, U, T, C, material}."""
    g = Glb(); mats = []; names = {}; meshes = []; nodes = []
    for pn, surfaces in parts.items():
        prims = []
        for s in surfaces:
            at = {"POSITION": g.add(s["P"].astype(np.float32), "VEC3", 34962, True), "NORMAL": g.add(s["N"].astype(np.float32), "VEC3", 34962)}
            if s.get("T") is not None: at["TANGENT"] = g.add(s["T"].astype(np.float32), "VEC4", 34962)
            if s.get("U") is not None: at["TEXCOORD_0"] = g.add(s["U"].astype(np.float32), "VEC2", 34962)
            if s.get("C") is not None: at["COLOR_0"] = g.add(np.c_[s["C"], np.ones(len(s["P"]))].astype(np.float32), "VEC4", 34962)
            if s["material"] not in names: names[s["material"]] = len(mats); mats.append({"name": s["material"], "pbrMetallicRoughness": {"baseColorFactor": [1, 1, 1, 1], "metallicFactor": 0, "roughnessFactor": .7}})
            prims.append({"attributes": at, "indices": g.add(s["F"].ravel().astype(np.uint32 if len(s["P"]) > 65535 else np.uint16), "SCALAR", 34963), "material": names[s["material"]]})
        meshes.append({"name": pn, "primitives": prims}); nodes.append({"name": pn, "mesh": len(meshes) - 1})
    n = os.path.splitext(os.path.basename(path))[0]; nodes.append({"name": n, "children": list(range(len(nodes)))})
    g.save(path, {"asset": {"version": "2.0", "generator": "tools/assets/powers"}, "scene": 0, "scenes": [{"nodes": [len(nodes) - 1]}], "nodes": nodes, "meshes": meshes, "materials": mats})


def unwrap(P, F, angle=60.0, margin=.004):
    """The picture's coordinates for a mesh made by hand: (points, coordinates, triangles, which point of [P] each came from)."""
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True); me = bpy.data.meshes.new("h"); me.from_pydata(P.tolist(), [], F.tolist()); ob = bpy.data.objects.new("h", me); bpy.context.scene.collection.objects.link(ob); bpy.context.view_layer.objects.active = ob; ob.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=math.radians(angle), island_margin=margin, area_weight=.2); bpy.ops.object.mode_set(mode="OBJECT")
    uvl = np.array([q.uv[:] for q in ob.data.uv_layers[0].data]).reshape(-1, 3, 2); tv = np.array([q.vertices[:] for q in ob.data.polygons]); keys = {}; src, U, G = [], [], []
    for t, uvs in zip(tv, uvl):
        f = []
        for v, uv in zip(t, uvs):
            k = (int(v), round(float(uv[0]), 5), round(float(uv[1]), 5))
            if k not in keys: keys[k] = len(src); src.append(int(v)); U.append((uv[0], 1 - uv[1]))
            f.append(keys[k])
        G.append(f)
    return P[src], np.array(U), np.array(G), np.array(src)
