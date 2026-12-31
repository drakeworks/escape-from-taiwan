"""Cars built in code (WP-202): a body lofted from side and plan curves of real proportions, its wheels turned, and
everything flat on it (windows, lamps, grille, seams, plates, trims) painted from the same curves into one picture seen
from the side, the top, the front and the rear. No outside parts. x across, y up, z forward, metres, wheels on y 0.
Used by build_cars.py. Needs numpy, scipy, opencv and cairocffi."""
import json, math, os
import numpy as np, cv2, cairocffi as cairo
from scipy.interpolate import PchipInterpolator

PX = 300.0                       # picture dots a metre
TW, TH = 2048, 1024              # the picture as it is laid out; it is drawn SS times as fine
SS = 2
SIDE = (4, 4)                    # each view's corner in the picture
TOP = (4, 640)
FRONT = (1440, 4)
REAR = (1440, 500)
WHEEL = (1100, 640, 260)         # a wheel's face, 260 dots across
SIGN = (1100, 910, 330, 100)     # a roof sign's face, or words for the flanks
SW = {n: (1366, 640 + 22 * i) for i, n in enumerate(
    ["paint", "black", "rubber", "chrome", "red", "blue", "white", "wood", "dark", "amber", "lining", "steel"])}
SWATCH = {   # colour, paint, rough, metal
    "paint": ((.8, .8, .8), 1, .32, .0), "black": ((.03, .03, .033), 0, .6, 0), "rubber": ((.028, .028, .03), 0, .92, 0),
    "chrome": ((.62, .63, .65), 0, .25, .9), "red": ((.55, .02, .02), 0, .2, 0), "blue": ((.03, .08, .5), 0, .2, 0),
    "white": ((.85, .86, .86), 0, .4, 0), "wood": ((.30, .22, .14), 0, .85, 0), "dark": ((.012, .012, .014), 0, .95, 0),
    "amber": ((.7, .28, .02), 0, .25, 0), "lining": ((.05, .05, .055), 0, .95, 0), "steel": ((.2, .21, .22), 0, .5, .6)}


def pch(pts):
    p = np.array(sorted(pts), float); f = PchipInterpolator(p[:, 0], p[:, 1], extrapolate=False)
    return lambda z: np.nan_to_num(f(np.clip(z, p[0, 0], p[-1, 0])))


class Spec:
    """One car type: see build_cars.py for the numbers."""
    def __init__(self, **k):
        d = dict(L=4.55, W=1.79, sill=.2, R=.32, zf=1.35, zr=-1.3, lean=.42, plan=.28, crown=.035, nose_c=.55, tail_c=.4, nose_n=2.4,
                 tail_n=3.2, rake=.12, tail_rake=.06, end_w=1.28, tail_w=1.2, front_face=False, rear_face=False, arch=.05, face_top=1.74, face_px=PX, face_px_x=PX, k=1.0, step=.13, belts=1.0)
        d.update(k); self.__dict__.update(d)
        self.ytop, self.belt = pch(self.top), pch(self.beltline)
        self.z0, self.z1 = -self.L / 2, self.L / 2

    def w(self, z):
        h = self.W / 2; z = np.asarray(z, float)
        a = np.clip((z - (self.z1 - self.nose_c)) / (self.nose_c * self.end_w), 0, 1)
        b = np.clip(((self.z0 + self.tail_c) - z) / (self.tail_c * self.tail_w), 0, 1)
        return h * (1 - a ** self.nose_n) ** (1 / self.nose_n) * (1 - b ** self.tail_n) ** (1 / self.tail_n)

    def shift(self, x, z):
        """How far the top's line at x lies from the centre's (glass and bonnet are bowed in plan)."""
        return self.plan * (np.abs(x) / .75) ** 2 * np.tanh(np.asarray(z) * 2.5)

    def y_t(self, x, z):
        return self.ytop(z + self.shift(x, z)) - self.crown * (np.abs(x) / .75) ** 2

    def side(self, z):
        """(shoulder x, foot of the glass x)"""
        w = float(self.w(z)); return w - .035, w - .085

    def roof_edge(self, z):
        """Where the side glass's plane meets the top: (x, y)."""
        b = float(self.belt(z)); xg = self.side(z)[1]; y = b + .012
        if float(self.y_t(xg, z)) <= y:
            return xg, max(float(self.y_t(xg, z)), b - .02)
        lo, hi = y, float(self.ytop(0)) + .3
        for _ in range(30):
            m = (lo + hi) / 2; x = max(xg - self.lean * (m - b), .05)
            if float(self.y_t(x, z)) > m: lo = m
            else: hi = m
        return max(xg - self.lean * (lo - b), .05), lo

    def path(self, z):
        """A half section from the sill to the middle of the top: points (x, y), always as many."""
        w = float(self.w(z)); b = float(self.belt(z)); s = self.sill
        low = [(w - .16, s), (w - .05, s + .015), (w - .018, s + .09), (w - .006, s + (b - s) * .33), (w, s + (b - s) * .55),
               (w - .003, s + (b - s) * .8), (w - .012, b - .035)]
        sx, gx = self.side(z); rx, ry = self.roof_edge(z)
        pts = [(sx, b), (gx, b + min(.012, max(ry - b, 0)))]
        n = 40
        pts += [(gx + (rx - gx) * t, pts[1][1] + (ry - pts[1][1]) * t) for t in np.linspace(0, 1, n)[1:]]
        a = len(pts) - 1
        pts += [(x, float(self.y_t(x, z))) for x in np.linspace(rx, 0, n)[1:]]
        P = np.array(pts)
        # Round the roof's edge: a running mean by length.
        seg = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]
        r = min(.075, seg[a] * .6 + .012)
        def at(u): return np.array([np.interp(u, seg, P[:, 0]), np.interp(u, seg, P[:, 1])])
        def rnd(u):
            q = [at(np.clip(u + d, 0, seg[-1])) for d in np.linspace(-r * .7, r * .7, 9)] if u < seg[-1] - r else [at(u)]
            return np.mean(q, axis=0)
        us = list(np.linspace(0, max(seg[a] - r, 0), 4)) + [seg[a] - r * .4, seg[a], seg[a] + r * .4] + list(np.linspace(seg[a] + r, seg[-1], 6))
        up = [at(us[0])] + [rnd(u) for u in us[1:]]
        return np.array(low + [tuple(p) for p in up])

    def ends(self, P, z):
        """The nose and the tail lean: how far points at height y move along z."""
        y = P[:, 1]
        def lean(y, k): return k * np.clip((y - .5) / .3, 0, 2) ** 1.6 + .05 * np.clip((.42 - y) / .22, 0, 1) ** 1.5
        f = np.clip((z - (self.z1 - .5)) / .5, 0, 1) ** 2; b = np.clip(((self.z0 + .45) - z) / .45, 0, 1) ** 2
        return -lean(y, self.rake) * f + lean(y, self.tail_rake) * b


class Mesh:
    def __init__(self): self.v, self.n, self.uv, self.f, self.skin = [], [], [], [], []

    def add(self, V, F, UV, N=None):
        o = len(self.v); V = np.asarray(V, float); F = np.asarray(F, int)
        if N is None:
            N = np.zeros_like(V); fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
            for k in range(3): np.add.at(N, F[:, k], fn)
            N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-12)
        self.v += V.tolist(); self.n += N.tolist(); self.uv += np.asarray(UV, float).tolist(); self.f += (F + o).tolist()

    def swatch(self, V, F, name, N=None):
        x, y = SW[name]; self.add(V, F, [((x + 20) / TW, (y + 11) / TH)] * len(V), N)

    def box(self, c, s, name, bevel=.0, rot=None):
        """A box; with bevel, its corners are cut (flat faces, own normals)."""
        c, h = np.array(c, float), np.array(s, float) / 2
        for ax in range(3):
            for sg in (-1, 1):
                a, b = (ax + 1) % 3, (ax + 2) % 3; q = []
                for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                    p = np.zeros(3); p[ax] = sg * h[ax]; p[a] = u * (h[a] - bevel); p[b] = v * (h[b] - bevel); q.append(p)
                q = np.array(q); q = q if sg > 0 else q[::-1]
                if rot is not None: q = q @ np.array(rot).T
                self.swatch(q + c, [(0, 1, 2), (0, 2, 3)], name)
        if bevel > 0:
            H = h - bevel
            for ax in range(3):   # the twelve edges
                a, b = (ax + 1) % 3, (ax + 2) % 3
                for sa in (-1, 1):
                    for sb in (-1, 1):
                        q = []
                        for e, side in ((-1, 0), (1, 0), (1, 1), (-1, 1)):
                            p = np.zeros(3); p[ax] = e * H[ax]
                            p[a] = sa * (h[a] if side == 0 else H[a]); p[b] = sb * (H[b] if side == 0 else h[b]); q.append(p)
                        q = np.array(q); n = np.zeros(3); n[a], n[b] = sa, sb
                        if np.dot(np.cross(q[1] - q[0], q[2] - q[0]), n) < 0: q = q[::-1]
                        if rot is not None: q = q @ np.array(rot).T
                        self.swatch(q + c, [(0, 1, 2), (0, 2, 3)], name)

    def tube(self, pts, r, name, seg=6):
        pts = np.array(pts, float); V = []; F = []
        for i, p in enumerate(pts):
            d = pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]; d /= np.linalg.norm(d)
            a = np.cross(d, [0, 1, 0]); a = a if np.linalg.norm(a) > .1 else np.array([1., 0, 0]); a /= np.linalg.norm(a); b = np.cross(a, d)
            V += [p + r * (math.cos(t) * a + math.sin(t) * b) for t in np.linspace(0, 2 * math.pi, seg, endpoint=False)]
        for i in range(len(pts) - 1):
            for k in range(seg):
                a, b, c, d = i * seg + k, i * seg + (k + 1) % seg, (i + 1) * seg + (k + 1) % seg, (i + 1) * seg + k
                F += [(a, b, c), (a, c, d)]
        V, F = np.array(V), np.array(F)
        cen = np.repeat(pts, seg, axis=0); f0 = F[0]
        if np.dot(np.cross(V[f0[1]] - V[f0[0]], V[f0[2]] - V[f0[0]]), V[f0[0]] - cen[f0[0]]) < 0: F = F[:, ::-1]
        self.swatch(V, F, name)

    def blob(self, c, s, name, p=3.0, nu=10, nv=6):
        """A rounded box (a superellipsoid): mirrors."""
        V = []; sp = lambda a, e: math.copysign(abs(a) ** e, a)
        for j in range(nv + 1):
            t = -math.pi / 2 + math.pi * j / nv
            for i in range(nu):
                a = 2 * math.pi * i / nu; e = 2 / p
                V.append((c[0] + s[0] / 2 * sp(math.cos(t), e) * sp(math.cos(a), e), c[1] + s[1] / 2 * sp(math.sin(t), e), c[2] + s[2] / 2 * sp(math.cos(t), e) * sp(math.sin(a), e)))
        F = []
        for j in range(nv):
            for i in range(nu):
                a, b, cc, d = j * nu + i, j * nu + (i + 1) % nu, (j + 1) * nu + (i + 1) % nu, (j + 1) * nu + i
                F += [(a, cc, b), (a, d, cc)]
        self.swatch(V, F, name)

    def wheel(self, at, r, width, side, seg=22, picture=True):
        """A tyre turned round x with a dished rim; side +1: its face looks to +x."""
        prof = [(-.5, .62), (-.5, .9), (-.38, 1.0), (.38, 1.0), (.5, .9), (.5, .7), (.42, .66)]
        V, F = [], []
        for i in range(seg):
            a = 2 * math.pi * i / seg
            V += [(at[0] + side * p * width, at[1] + q * r * math.cos(a), at[2] + q * r * math.sin(a)) for p, q in prof]
        m = len(prof)
        for i in range(seg):
            for k in range(m - 1):
                a, b, c, d = i * m + k, i * m + k + 1, ((i + 1) % seg) * m + k + 1, ((i + 1) % seg) * m + k
                F += [(a, b, c), (a, c, d)] if side > 0 else [(a, c, b), (a, d, c)]
        self.swatch(V, np.array(F)[:, ::-1] if self._inward(V, F, at, r) else F, "rubber")
        V, F, UV = [], [], []
        for q, d in ((0.0, .30), (.2, .34), (.66, .42)):
            for i in range(seg if q else 1):
                a = 2 * math.pi * i / seg
                V.append((at[0] + side * d * width, at[1] + q * r * math.cos(a), at[2] + q * r * math.sin(a)))
                u = WHEEL[0] + WHEEL[2] * (.5 + .48 * q / .66 * math.sin(a)); v = WHEEL[1] + WHEEL[2] * (.5 - .48 * q / .66 * math.cos(a)); UV.append((u / TW, v / TH))
        for i in range(seg):
            j = (i + 1) % seg; F += [(0, 1 + i, 1 + j), (1 + i, 1 + seg + i, 1 + seg + j), (1 + i, 1 + seg + j, 1 + j)]
        Va = np.array(V); f = F[0]
        if np.cross(Va[f[1]] - Va[f[0]], Va[f[2]] - Va[f[0]])[0] * side < 0: F = [t[::-1] for t in F]
        self.add(V, F, UV)

    @staticmethod
    def _inward(V, F, at, r):
        V = np.array(V); f = F[4]; p = V[list(f)]; n = np.cross(p[1] - p[0], p[2] - p[0]); c = p.mean(0) - np.array(at); c[0] = 0
        return np.dot(n, c) < 0

    def bend(self, f):
        """Moves every point of the finished car by f(points -> points) and turns the normals with it."""
        V, N = np.array(self.v), np.array(self.n); e = 1e-3; J = np.stack([(f(V + e * np.eye(3)[k]) - f(V - e * np.eye(3)[k])) / (2 * e) for k in range(3)], 2)
        I = np.linalg.inv(J + 1e-6 * np.eye(3)); Q = np.einsum('nji,nj->ni', I, N); Q /= np.maximum(np.linalg.norm(Q, axis=1, keepdims=True), 1e-9)
        self.v, self.n = f(V).tolist(), Q.tolist()

    def save(self, path, pics):
        """A .gltf with its .bin; the pictures beside it (one material, drawn in the game by vehicle.gdshader)."""
        v, n, uv, f = (np.array(self.v, 'f4'), np.array(self.n, 'f4'), np.array(self.uv, 'f4'), np.array(self.f, 'u4').reshape(-1))
        f = f.reshape(-1, 3)[:, ::1].reshape(-1)
        blobs = [v.tobytes(), n.tobytes(), uv.tobytes(), f.astype('u4').tobytes()]; off = np.r_[0, np.cumsum([len(b) for b in blobs])]
        name = os.path.basename(path)[:-5]
        g = {"asset": {"version": "2.0", "generator": "tools/assets/cars " + __import__("hashlib").md5(b"".join(blobs)).hexdigest()[:12]}, "scene": 0, "scenes": [{"nodes": [0]}],
             "nodes": [{"name": name, "mesh": 0}], "materials": [{"name": "vehicle"}],
             "meshes": [{"name": name, "primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2}, "indices": 3, "material": 0}]}],
             "buffers": [{"uri": name + ".bin", "byteLength": int(off[-1])}],
             "bufferViews": [{"buffer": 0, "byteOffset": int(off[i]), "byteLength": len(blobs[i]), "target": 34962 if i < 3 else 34963} for i in range(4)],
             "accessors": [{"bufferView": 0, "componentType": 5126, "count": len(v), "type": "VEC3", "min": v.min(0).tolist(), "max": v.max(0).tolist()},
                           {"bufferView": 1, "componentType": 5126, "count": len(v), "type": "VEC3"}, {"bufferView": 2, "componentType": 5126, "count": len(v), "type": "VEC2"},
                           {"bufferView": 3, "componentType": 5125, "count": len(f), "type": "SCALAR"}]}
        json.dump(g, open(path, 'w')); open(path[:-5] + '.bin', 'wb').write(b''.join(blobs))


def body(m, s, boot=None):
    """The shell of spec s added to mesh m: loft, wheel arches with their wells, the underside."""
    zs = set(np.round(np.linspace(s.z0, s.z1, int(s.L / s.step) + 1), 4))
    for c in (s.zf, s.zr):
        R = s.R + s.arch
        zs = {z for z in zs if abs(z - c) > R + .03}
        zs |= {round(c + R * math.sin(a), 4) for a in np.linspace(-math.pi / 2, math.pi / 2, 11)} | {round(c - R - .06, 4), round(c + R + .06, 4)}
    for e, d in ((s.z1, -1), (s.z0, 1)): zs |= {round(e + d * q, 4) for q in (.02, .06, .13, .22, .34)}
    zs = sorted(z for z in zs if s.z0 <= z <= s.z1)
    zs = [z for i, z in enumerate(zs) if i == 0 or z - zs[i - 1] > .012]
    rings = []
    for z in zs:
        P = s.path(z); rings.append(np.c_[P[:, 0], P[:, 1], z + s.ends(P, z)])
    K = len(rings[0]); caps = []
    for ring, sg, w, c, n in ((rings[0], -1, s.tail_w, s.tail_c, s.tail_n), (rings[-1], 1, s.end_w, s.nose_c, s.nose_n)):
        for q in (.7, .4, 0.0):
            r = ring.copy(); r[:, 0] *= q; r[:, 2] += sg * .045 * (1 - q * q); caps.append(r)
    R = caps[:3][::-1] + rings + caps[3:]
    V = np.array(R); N = len(R)                       # stations x points x 3
    side_top = 13                                     # points up to here belong to the side
    keep = np.ones((N - 1, K - 1), bool); cent = [(c, s.R) for c in (s.zf, s.zr) if c > s.z0]; Ra = s.R + s.arch
    arch = {}
    for ci, (cz, cy) in enumerate(cent):
        d = np.hypot(V[:, :, 2] - cz, V[:, :, 1] - cy); ins = d < Ra * .999
        ins[:, 9:] = False
        q = ins[:-1, :-1] & ins[1:, :-1] & ins[1:, 1:] & ins[:-1, 1:]
        # A face with a corner outside stays; its inner corners go out to the arch.
        keep &= ~q
        for i, k in zip(*np.where(ins)):
            used = any(0 <= a < N - 1 and 0 <= b < K - 1 and keep[a, b] for a in (i - 1, i) for b in (k - 1, k))
            if used:
                v = V[i, k]; dz, dy = v[2] - cz, v[1] - cy; r = math.hypot(dz, dy); r = max(r, 1e-6)
                if v[1] <= s.sill + .02:            # along the sill: out sideways
                    dz2 = math.sqrt(max(Ra * Ra - dy * dy, 0)) * (1 if dz >= 0 else -1); V[i, k, 2] = cz + dz2
                else:
                    V[i, k, 2], V[i, k, 1] = cz + dz / r * Ra, cy + dy / r * Ra
                arch[(i, k)] = ci
    idx = lambda i, k: i * K + k
    flat = V.reshape(-1, 3); F = []; view = []
    for i in range(N - 1):
        for k in range(K - 1):
            if not keep[i, k]: continue
            q = [idx(i, k), idx(i + 1, k), idx(i + 1, k + 1), idx(i, k + 1)]; p = flat[q]
            n = np.cross(p[2] - p[0], p[3] - p[1]); L = np.linalg.norm(n)
            if L < 1e-7: continue
            n /= L
            t = [(q[0], q[2], q[1]), (q[0], q[3], q[2])]
            if n[0] < -.02 or (abs(n[0]) <= .02 and n[1] < -.1): pass
            F.append((t, i, k))
    tri = np.array([t for ts, _, _ in F for t in ts]); home = np.array([(i, k) for ts, i, k in F for _ in ts])
    e1, e2 = flat[tri[:, 1]] - flat[tri[:, 0]], flat[tri[:, 2]] - flat[tri[:, 0]]; fn = np.cross(e1, e2)
    cen = flat[tri].mean(1) - np.array([0, .7, 0]); cen[:, 2] *= .3
    if np.sum(np.einsum('ij,ij->i', fn, cen)) < 0: tri = tri[:, [0, 2, 1]]; fn = -fn
    good = np.linalg.norm(fn, axis=1) > 1e-8; tri, fn, home = tri[good], fn[good], home[good]
    # Smooth normals over places, not numbers (points that fall together share theirs), the mirror half joined at x 0.
    key = {}; ids = np.array([key.setdefault(tuple(np.round(p, 3)), len(key)) for p in flat]); nn = np.zeros((len(key), 3))
    for c in range(3): np.add.at(nn, ids[tri[:, c]], fn)
    N3 = nn[ids]; N3[np.abs(flat[:, 0]) < 1e-3, 0] = 0
    N3 /= np.maximum(np.linalg.norm(N3, axis=1, keepdims=True), 1e-9)
    u = fn / np.linalg.norm(fn, axis=1, keepdims=True); cz = flat[tri].mean(1)[:, 2]
    vw = np.where((np.abs(u[:, 0]) >= np.abs(u[:, 1]) * .8) & (np.abs(u[:, 0]) >= np.abs(u[:, 2])), 0,
                  np.where(np.abs(u[:, 2]) > np.abs(u[:, 1]) * np.where(cz > 0, .62 if s.front_face else 1.0, .36 if s.rear_face else .62 if s.front_face else 1.0), np.where(cz > 0, 2, 3), 1))   # a hatch's back is the rear view's as far as it goes
    # The side glass belongs to the side's picture right up to the roof's edge; a hatch's glass to the rear's.
    kk = (tri % K).min(1); ym = flat[tri].mean(1)[:, 1]; vw[(kk >= 7) & (kk <= 10) & (((np.abs(u[:, 0]) > .3) & (ym > s.belt(cz) + .02)) | ((kk == 7) & (np.abs(cz) < s.L)))] = 0; vw[(kk == 8) & (cz > s.zf - .75) & (cz < s.win1 + .02) & (np.abs(u[:, 0]) > .12)] = 0
    whole = tri
    lid = np.zeros(len(tri), bool)
    if boot:                                          # the lid's faces, cut clean along its edges
        z_h, xw, y_b = boot; near = (flat[tri][:, :, 2].max(1) < z_h + .5) & (flat[tri][:, :, 1].min(1) > y_b) & (u[:, 1] > .45)
        P_, N_, old, new = list(flat), list(N3), [t for t in tri[~near]], []; wo, wn = list(vw[~near]), []
        todo = [(tuple(t), v) for t, v in zip(tri[near], vw[near])]
        for ax, at, sg in ((0, xw, -1), (2, z_h, -1), (2, s.z0 + .075, 1)):
            stay = []
            for t, v in todo:
                d = [sg * (P_[i][ax] - at) for i in t]
                if max(d) <= 1e-6: old.append(t); wo.append(v); continue
                if min(d) >= -1e-6: stay.append((t, v)); continue
                poly = {1: [], -1: []}
                for q in range(3):
                    i, j = t[q], t[(q + 1) % 3]; di, dj = d[q], d[(q + 1) % 3]
                    if di >= 0: poly[1].append(i)
                    if di <= 0: poly[-1].append(i)
                    if di * dj < 0:
                        f = di / (di - dj); P_.append(P_[i] * (1 - f) + P_[j] * f); N_.append(N_[i] * (1 - f) + N_[j] * f); poly[1].append(len(P_) - 1); poly[-1].append(len(P_) - 1)
                stay += [((poly[1][0], poly[1][q], poly[1][q + 1]), v) for q in range(1, len(poly[1]) - 1)]
                for q in range(1, len(poly[-1]) - 1): old.append((poly[-1][0], poly[-1][q], poly[-1][q + 1])); wo.append(v)
            todo = stay
        tri = np.array(old + [t for t, _ in todo]); vw = np.array(wo + [v for _, v in todo]); lid = np.arange(len(tri)) >= len(old); flat, N3 = np.array(P_), np.array(N_)
    for v_ in range(4):
        T = tri[(vw == v_) & lid]
        if len(T):
            us = np.unique(T); mp = {a: i for i, a in enumerate(us)}; T = np.vectorize(mp.get)(T); P = flat[us]; Q = N3[us]
            a = math.radians(72); h = np.array([0, float(s.ytop(boot[0])) - .01, boot[0]]); C, S_ = math.cos(a), math.sin(a); M = np.array([[1, 0, 0], [0, C, -S_], [0, S_, C]])
            for q in (1, -1):
                P1, Q1 = P * [q, 1, 1], Q * [q, 1, 1]; T1 = T if q > 0 else T[:, [0, 2, 1]]
                m.add((P1 - h) @ M.T + h, T1, uv(s, P1, v_), Q1 @ M.T); m.swatch((P1 - Q1 * .03 - h) @ M.T + h, T1[:, [0, 2, 1]], "lining", -Q1 @ M.T)
        T = tri[(vw == v_) & ~lid]
        if len(T) == 0: continue
        us = np.unique(T); mp = {a: i for i, a in enumerate(us)}; T = np.vectorize(mp.get)(T); P = flat[us]; Q = N3[us]
        m.add(P, T, uv(s, P, v_, 1), Q); m.skin.append((v_, P, Q, T))
        P2, Q2 = P * [-1, 1, 1], Q * [-1, 1, 1]; m.add(P2, T[:, [0, 2, 1]], uv(s, P2, v_, -1), Q2)
        if v_ > 0: m.skin.append((v_, P2, Q2, T))
    # The arches' lips and wells.
    edge = {}
    for t in whole:
        for a, b in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])): edge[(a, b)] = 1
    A = {idx(i, k): c for (i, k), c in arch.items()}
    for c, (z_, y_) in enumerate(cent):
        B = [(a, b) for (a, b) in edge if (b, a) not in edge and abs(math.hypot(flat[a][2] - z_, flat[a][1] - y_) - Ra) < .012 and abs(math.hypot(flat[b][2] - z_, flat[b][1] - y_) - Ra) < .012]
        for sx in (1, -1):
            V2, F2 = [], []
            for a, b in B:
                o = len(V2); p, q = flat[a], flat[b]
                V2 += [p, q, [q[0] - .30, q[1], q[2]], [p[0] - .30, p[1], p[2]]]
                F2 += [(o, o + 2, o + 1), (o, o + 3, o + 2)]
            if not V2: continue
            V2 = np.array(V2) * [sx, 1, 1]; F2 = np.array(F2); F2 = F2 if sx > 0 else F2[:, [0, 2, 1]]
            m.swatch(V2, F2, "lining")
        seg = 14; xw = float(s.w(z_)) - .30
        for sx in (1, -1):
            a = np.linspace(-.35, math.pi + .35, seg); ring = [(sx * xw, y_ + Ra * math.sin(t), z_ + Ra * math.cos(t)) for t in a]
            V2 = np.array([(sx * xw, y_, z_)] + ring); F2 = np.array([(0, i + 1, i + 2) for i in range(seg - 1)])
            nrm = np.cross(V2[F2[0][1]] - V2[0], V2[F2[0][2]] - V2[0]); F2 = F2 if nrm[0] * sx > 0 else F2[:, [0, 2, 1]]
            m.swatch(V2, F2, "dark")
    if boot:                                          # the boot's lining
        z_h, xw, y_b = boot; x, a, b, y0, y1 = xw + .01, s.z0 + .07, z_h + .01, .52, y_b + .06
        for q in ([(-x, y0, a), (-x, y0, b), (x, y0, b), (x, y0, a)], [(-x, y0, b), (-x, y1, b), (x, y1, b), (x, y0, b)], [(x, y0, a), (x, y1, a), (-x, y1, a), (-x, y0, a)],
                  [(-x, y0, a), (-x, y1, a), (-x, y1, b), (-x, y0, b)], [(x, y0, b), (x, y1, b), (x, y1, a), (x, y0, a)]):
            q = np.array(q, float); n = np.cross(q[1] - q[0], q[2] - q[0]); inn = np.array([0, .8, (a + b) / 2]) - q.mean(0)
            m.swatch(q, [(0, 1, 2), (0, 2, 3)] if n @ inn > 0 else [(0, 2, 1), (0, 3, 2)], "lining")
        m.box((.18, .60, (a + b) / 2), (.42, .16, .32), "wood", .01); m.box((-.28, .58, (a + b) / 2 - .05), (.26, .10, .36), "red", .02)
    # The underside.
    Z = np.linspace(s.z0 + .08, s.z1 - .08, 14); w = np.array([float(s.w(z)) - .15 for z in Z])
    V2 = np.array([(q * a, s.sill + .004, z) for z, a in zip(Z, w) for q in (-1, 1)])
    F2 = np.array([t for i in range(13) for t in ((2 * i, 2 * i + 1, 2 * i + 3), (2 * i, 2 * i + 3, 2 * i + 2))]); m.swatch(V2, F2, "dark")
    m.swatch(V2 - [0, .0, 0], F2[:, [0, 2, 1]], "dark")


def uv(s, P, view, sx=1):
    P = np.asarray(P, float); z0 = -2.42
    if view < 2: P = P * s.k
    if view == 0: a, b = SIDE[0] + (P[:, 2] - z0) * PX, SIDE[1] + (2.06 - P[:, 1]) * PX
    elif view == 1: a, b = TOP[0] + (P[:, 2] - z0) * PX * .74, TOP[1] + (1.0 + P[:, 0]) * PX * .62
    elif view == 2: a, b = FRONT[0] + 300 + P[:, 0] * s.face_px_x, FRONT[1] + (s.face_top - P[:, 1]) * s.face_px
    else: a, b = REAR[0] + 300 - P[:, 0] * s.face_px_x, REAR[1] + (s.face_top - P[:, 1]) * s.face_px
    return np.c_[a / TW, b / TH]


class Paint:
    """The picture: colour with the paint's mask in alpha; roughness, metal; height for the relief."""
    def __init__(self, s):
        self.s = s
        self.S = {k: cairo.ImageSurface(cairo.FORMAT_ARGB32, TW * SS, TH * SS) for k in ("col", "msk", "hgt", "gls")}
        self.C = {k: cairo.Context(v) for k, v in self.S.items()}
        for k, c in {"col": (.78, .78, .78), "msk": (1, .32, 0), "hgt": (.5, .5, .5), "gls": (1, 1, 1)}.items():
            self.C[k].scale(SS, SS)
            self.C[k].set_source_rgb(*c); self.C[k].paint()
        for n, (x, y) in SW.items():
            col, p, r, me = SWATCH[n]; self._fill([[(x, y), (x + 40, y), (x + 40, y + 22), (x, y + 22)]], col, p, r, me, None)
        self.own = np.zeros((TH * SS, TW * SS), np.uint8)          # what a view owns and lays over the others where they meet
        self.edge = np.zeros((TH * SS, TW * SS), np.uint8)         # lamps: only where the car still faces that view

    def _fill(self, polys, col, paint=0, rough=.5, metal=0, h=None, alpha=1.0, width=None, closed=True, clip=None):
        glass = tuple(col) == (.018, .022, .026)       # a pane: the game draws what is behind it (vehicle.gdshader)
        for k, c in (("col", col), ("msk", (paint, rough, metal)), ("hgt", None if h is None else (h, h, h)), ("gls", (0, 0, 0) if glass else (1, 1, 1))):
            if c is None: continue
            x = self.C[k]; x.save()
            if clip is not None: x.rectangle(*clip); x.clip()
            x.new_path()
            for P in polys:
                for i, p in enumerate(P): (x.move_to if i == 0 else x.line_to)(*p)
                if closed: x.close_path()
            x.set_source_rgba(*c, alpha if k not in ("hgt", "gls") else 1.0)
            if width: x.set_line_width(width); x.set_line_join(cairo.LINE_JOIN_ROUND); x.set_line_cap(cairo.LINE_CAP_ROUND); x.stroke()
            else: x.fill()
            x.restore()

    RECT = {0: (SIDE[0], SIDE[1], 1432, 620), 1: (TOP[0], TOP[1], 1080, 380), 2: (FRONT[0], FRONT[1], 604, 494), 3: (REAR[0], REAR[1], 604, 520)}

    def px(self, view, pts):
        """Metres to dots: side (z, y), top (z, x), front and rear (x, y)."""
        P = np.asarray(pts, float); o = np.zeros((len(P), 3))
        if view == 0: o[:, 2], o[:, 1] = P[:, 0], P[:, 1]
        elif view == 1: o[:, 2], o[:, 0] = P[:, 0], P[:, 1]
        else: o[:, 0], o[:, 1] = P[:, 0], P[:, 1]
        return uv(self.s, o, view) * [TW, TH]

    def poly(self, view, pts, col, paint=0, rough=.5, metal=0, h=None, alpha=1.0, own=False):
        if own: cv2.fillPoly(self.own, [np.round(self.px(view, pts) * 16 * SS).astype(np.int32)], view + 1, shift=4); cv2.fillPoly(self.edge, [np.round(self.px(view, pts) * 16 * SS).astype(np.int32)], 1 if own == "lamp" else 0, shift=4)
        self._fill([self.px(view, pts)], col, paint, rough, metal, h, alpha, clip=self.RECT[view])

    def line(self, view, pts, col=(.015, .015, .017), width=.008, paint=0, rough=.8, metal=0, h=.12, alpha=.95, closed=False):
        self._fill([self.px(view, pts)], col, paint, rough, metal, h, alpha, width * (PX * self.s.k if view < 2 else self.s.face_px), closed, self.RECT[view])

    def both(self, pts, view, **k):
        """The same on both sides of the car (front, rear and top views)."""
        for q in (1, -1): self.poly(view, [((x * q, y) if view > 1 else (x, y * q)) for x, y in pts], **k)

    def text(self, view, at, word, size, col, font="Noto Sans CJK TC Black", rough=.5, h=None, spacing=0):
        """Words, middle at a place, size in metres high."""
        x, y = self.px(view, [at])[0]
        for k, c in (("col", col), ("msk", (0, rough, 0))):
            c_ = self.C[k]; c_.select_font_face(font, cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c_.set_font_size(size * (PX * self.s.k if view < 2 else self.s.face_px) * (.62 if view == 1 else 1) * 1.38)
            e = c_.text_extents(word); c_.move_to(x - e[2] / 2 - e[0], y - e[3] / 2 - e[1]); c_.set_source_rgb(*c); c_.show_text(word)

    def shade(self, view, pts, a, blur):
        """A soft dark (dirt or shadow that never leaves): a = how dark."""
        self._soft = getattr(self, '_soft', []); self._soft.append((self.px(view, pts), a, blur * (self.s.k if view < 2 else 1), self.RECT[view]))

    def wheel(self, kind="alloy"):
        X, Y, D = WHEEL; c = (X + D / 2, Y + D / 2); R = D * .48
        circ = lambda r, n=60: [(c[0] + r * math.cos(t), c[1] + r * math.sin(t)) for t in np.linspace(0, 2 * math.pi, n, endpoint=False)]
        self._fill([[(X, Y), (X + D, Y), (X + D, Y + D), (X, Y + D)]], (.03, .03, .03), 0, .9)
        if kind == "steel":
            self._fill([circ(R)], (.42, .43, .44), 0, .5, .5, .5); self._fill([circ(R * .78)], (.36, .37, .38), 0, .5, .5, .35)
            for i in range(10):
                t = 2 * math.pi * i / 10; self._fill([[(c[0] + R * .62 * math.cos(t) + R * .09 * math.cos(q), c[1] + R * .62 * math.sin(t) + R * .09 * math.sin(q)) for q in np.linspace(0, 6.28, 14)]], (.01, .01, .01), 0, .9, 0, .1)
            self._fill([circ(R * .3)], (.5, .51, .52), 0, .35, .6, .8)
        else:
            self._fill([circ(R)], (.55, .56, .58), 0, .3, .75, .8); self._fill([circ(R * .9)], (.012, .012, .013), 0, .9, 0, .1)
            self._fill([circ(R * .5)], (.10, .10, .11), 0, .6, .4, .12)           # the brake disc behind
            n = {"alloy": 5, "ten": 10}[kind]
            for i in range(n):
                for off in ((-.16, .16) if n == 5 else (0,)):
                    t = 2 * math.pi * i / n + off * .9; w0, w1 = (.055, .042) if n == 5 else (.06, .05)
                    d = np.array([math.cos(t), math.sin(t)]); e = np.array([-d[1], d[0]]); C = np.array(c)
                    self._fill([[tuple(C + R * (.16 * d + w0 * e)), tuple(C + R * (.93 * d + w1 * e)), tuple(C + R * (.93 * d - w1 * e)), tuple(C + R * (.16 * d - w0 * e))]], (.55, .56, .58), 0, .3, .75, .8)
            self._fill([circ(R * .2)], (.5, .51, .53), 0, .3, .75, .8); self._fill([circ(R * .1)], (.08, .08, .09), 0, .4, .3, .6)
            for i in range(5):
                t = 2 * math.pi * (i + .5) / 5; self._fill([[(c[0] + R * .15 * math.cos(t) + 2.6 * math.cos(q), c[1] + R * .15 * math.sin(t) + 2.6 * math.sin(q)) for q in np.linspace(0, 6.28, 9)]], (.06, .06, .06), 0, .6, 0, .3)

    def _places(self, skin):
        """For every dot of the picture that is on the car: where on the car it is, and which way that looks."""
        pos = np.zeros((TH * SS, TW * SS, 3), np.float32); nor = np.zeros((TH * SS, TW * SS, 3), np.float32); vid = np.full((TH * SS, TW * SS), -1, np.int8); best = np.full((TH * SS, TW * SS), -9, np.float32)
        for v, P, Q, T in skin:
            U = uv(self.s, P, v) * [TW * SS, TH * SS] - .5
            for t in T:
                a, b, c = U[t]; x0, y0 = np.floor(np.min((a, b, c), 0)).astype(int) - 4; x1, y1 = np.ceil(np.max((a, b, c), 0)).astype(int) + 5
                x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, TW * SS), min(y1, TH * SS); d = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
                if abs(d) < 1e-6 or x1 <= x0 or y1 <= y0: continue
                X, Y = np.meshgrid(np.arange(x0, x1), np.arange(y0, y1))
                w1 = ((X - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (Y - a[1])) / d; w2 = ((b[0] - a[0]) * (Y - a[1]) - (X - a[0]) * (b[1] - a[1])) / d; w0 = 1 - w1 - w2
                size = math.sqrt(abs(d)); inside = np.minimum(np.minimum(w0, w1), w2); score = np.minimum(inside, 0) * size
                B = best[y0:y1, x0:x1]; k = (score > -6) & (score > B)
                if not k.any(): continue
                W = np.dstack([w0, w1, w2])[k]; B[k] = score[k]; pos[y0:y1, x0:x1][k] = W @ P[t]; nor[y0:y1, x0:x1][k] = W @ Q[t]; vid[y0:y1, x0:x1][k] = v
        return pos, nor, vid

    def _meet(self, skin, pics):
        """Lays what each view owns over the other views' dots that show the same place."""
        pos, nor, vid = self._places(skin); out = [p.copy() for p in pics]
        for c in range(4):
            if not (self.own == c + 1).any(): continue
            k = (vid >= 0) & (vid != c); P = pos[k].copy(); N = nor[k]
            look = np.abs(N[:, 0]) if c == 0 else N[:, 1] if c == 1 else N[:, 2] if c == 2 else -N[:, 2]
            U = uv(self.s, P, c) * [TW * SS, TH * SS]; xi = np.clip(np.round(U[:, 0] - .5).astype(int), 0, TW * SS - 1); yi = np.clip(np.round(U[:, 1] - .5).astype(int), 0, TH * SS - 1)
            q = (self.own[yi, xi] == c + 1) & (look > np.where(self.edge[yi, xi] > 0, .5, .16)); yy, xx = np.where(k); yy, xx, xi, yi = yy[q], xx[q], xi[q], yi[q]
            for o, p in zip(out, pics): o[yy, xx] = p[yi, xi]
        return out

    def done(self, out, skin=()):
        def arr(k): return np.ndarray((TH * SS, TW * SS, 4), np.uint8, self.S[k].get_data()).copy()
        for v in self.S.values(): v.flush()
        soft = lambda a, q: cv2.GaussianBlur(a.astype(np.float32), (0, 0), q)
        hg = np.dstack([soft(arr("hgt")[:, :, 0], 1.0), arr("gls")[:, :, 0].astype(np.float32)])          # smooth before it is laid over, not after: a slanted line would step
        col, msk, hg = self._meet(skin, [arr("col")[:, :, :3], arr("msk"), hg]); hgt, gls = hg[:, :, 0], hg[:, :, 1]
        for P, a, blur, r in getattr(self, '_soft', []):
            M = np.zeros((TH * SS, TW * SS), np.uint8); cv2.fillPoly(M, [np.round(P * SS).astype(np.int32)], 255); x, y, w, h = (int(v * SS) for v in r)
            M = cv2.GaussianBlur(M, (0, 0), blur * PX * SS).astype(np.float32) / 255 * a; k = np.zeros_like(M); k[y:y + h, x:x + w] = M[y:y + h, x:x + w]
            col = (col * (1 - k[..., None])).astype(np.uint8)
        paint = msk[:, :, 2]                                    # cairo keeps b, g, r, a: red is the paint's mask
        cv2.imwrite(out + '_color.png', np.dstack([col, paint]))
        orm = np.zeros((TH * SS, TW * SS, 3), np.uint8); orm[:, :, 1] = msk[:, :, 1]; orm[:, :, 0] = msk[:, :, 0]; orm[:, :, 2] = gls.astype(np.uint8)     # red: 0 where there is glass
        cv2.imwrite(out + '_orm.png', orm)
        h = soft(hgt, 1.5) / 255
        gx, gy = cv2.Sobel(h, cv2.CV_32F, 1, 0, ksize=3) * 1.25, cv2.Sobel(h, cv2.CV_32F, 0, 1, ksize=3) * 1.25
        n = np.dstack([-gx, gy, np.ones_like(h)]); n /= np.linalg.norm(n, axis=2, keepdims=True)
        cv2.imwrite(out + '_normal.png', np.round((n[:, :, ::-1] * .5 + .5) * 255).astype(np.uint8))
