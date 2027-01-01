"""The items' workshop (WP-200): solids with worn edges, turned parts, cut-out plates, tubes, soft things and printed labels,
joined into one mesh an item. Colour sits on the vertices (COLOR_0, its square root: the shader squares it), roughness and metal in the second UV, printed matter in
one shared picture of labels (the first UV; its white corner for everything plain). Metres, y up; weapons point to -z from
the hand. Needs bpy, numpy and cairocffi. Used by items.py and build_items.py."""
import hashlib, json, math, os
import numpy as np, bpy, bmesh, cairocffi as cairo
from mathutils import Matrix, Vector

WIDE, HIGH = 4096, 2048
# name: colour (linear), roughness, metal, colour of a worn edge (None: as the rest)
M = {
    "red_plastic": ((.74, .06, .05), .42, 0, None), "paper_white": ((.92, .91, .87), .8, 0, None), "tofu_gold": ((.78, .52, .24), .75, 0, None), "tofu_dark": ((.52, .30, .12), .8, 0, None), "fish_paste": ((.90, .84, .74), .6, 0, None),
    "chili": ((.68, .10, .03), .3, 0, None), "puff_green": ((.05, .48, .20), .32, 0, None), "cabbage": ((.88, .88, .62), .5, 0, None), "sausage": ((.62, .16, .10), .30, 0, None), "cake": ((.86, .66, .32), .8, 0, None), "fried": ((.80, .54, .22), .8, 0, None), "navy_cloth": ((.05, .07, .14), .9, 0, None),
    "steel": ((.42, .43, .44), .34, .95, (.62, .63, .64)), "steel_dark": ((.075, .078, .085), .42, .8, (.30, .31, .32)), "gunmetal": ((.030, .031, .035), .40, .75, (.20, .205, .21)),
    "chrome": ((.66, .67, .69), .12, 1.0, None), "blade": ((.56, .57, .59), .22, .95, (.78, .79, .80)), "iron": ((.12, .115, .11), .62, .7, (.33, .32, .31)), "rust": ((.21, .085, .035), .85, .25, (.12, .11, .10)),
    "brass": ((.55, .36, .10), .28, .9, (.75, .55, .22)), "copper": ((.50, .21, .10), .35, .9, None), "alu": ((.58, .59, .60), .38, .9, (.75, .76, .77)),
    "polymer": ((.022, .023, .025), .62, 0, (.075, .077, .08)), "rubber": ((.016, .016, .017), .9, 0, None), "tape_black": ((.018, .018, .020), .55, 0, None), "tape_silver": ((.36, .37, .38), .42, .35, None), "tape_blue": ((.02, .06, .22), .5, 0, None), "tape_yellow": ((.62, .42, .02), .5, 0, None),
    "wood": ((.30, .165, .070), .62, 0, (.42, .27, .14)), "wood_dark": ((.105, .048, .020), .5, 0, (.22, .12, .06)), "wood_pale": ((.50, .345, .185), .72, 0, (.58, .44, .27)), "bamboo": ((.52, .40, .14), .5, 0, (.60, .50, .24)),
    "red": ((.44, .018, .016), .35, 0, (.62, .20, .16)), "red_metal": ((.46, .02, .015), .32, .2, (.45, .44, .43)), "orange": ((.72, .16, .01), .4, 0, (.80, .32, .12)), "yellow": ((.70, .44, .015), .4, 0, (.80, .62, .22)), "yellow_metal": ((.66, .42, .015), .38, .2, (.45, .44, .42)),
    "green": ((.03, .20, .06), .4, 0, (.12, .34, .15)), "olive": ((.075, .085, .035), .6, 0, (.20, .21, .13)), "blue": ((.015, .07, .34), .4, 0, (.10, .19, .46)), "blue_metal": ((.02, .08, .33), .35, .3, (.42, .43, .45)), "teal": ((.02, .24, .25), .4, 0, None), "purple": ((.16, .04, .30), .4, 0, None), "pink": ((.70, .20, .30), .45, 0, None),
    "white": ((.72, .72, .70), .42, 0, None), "cream": ((.66, .58, .42), .6, 0, None), "grey": ((.24, .245, .25), .6, 0, (.36, .365, .37)), "grey_dark": ((.07, .072, .076), .6, 0, (.16, .16, .165)), "black": ((.014, .014, .015), .5, 0, (.06, .06, .062)),
    "paper": ((.66, .63, .56), .9, 0, None), "paper_old": ((.52, .43, .28), .92, 0, None), "card": ((.34, .235, .13), .9, 0, (.42, .31, .19)), "foil": ((.60, .61, .62), .25, .9, None), "gold": ((.72, .46, .10), .25, .95, None),
    "glass": ((.45, .54, .55), .05, .1, None), "glass_green": ((.015, .10, .035), .06, .1, None), "glass_brown": ((.10, .035, .008), .06, .1, None), "clear": ((.62, .68, .70), .12, 0, None), "water": ((.42, .58, .66), .06, 0, None), "tea": ((.42, .30, .05), .08, 0, None),
    "cloth_white": ((.66, .64, .60), .95, 0, None), "cloth_grey": ((.17, .175, .185), .97, 0, None), "cloth_navy": ((.020, .028, .055), .96, 0, None), "cloth_olive": ((.085, .090, .048), .96, 0, None), "cloth_red": ((.30, .03, .03), .96, 0, None), "leather": ((.055, .026, .013), .5, 0, (.14, .075, .04)), "leather_black": ((.020, .018, .017), .42, 0, (.07, .063, .06)),
    "nitrile": ((.05, .17, .50), .45, 0, None), "tyre": ((.018, .018, .018), .88, 0, None),
    "rice": ((.76, .75, .70), .7, 0, None), "meat": ((.26, .10, .035), .5, 0, None), "leafy": ((.06, .20, .025), .6, 0, None), "egg_white": ((.74, .72, .66), .45, 0, None), "egg_yolk": ((.75, .33, .02), .4, 0, None), "tea_egg": ((.27, .13, .06), .5, 0, None), "nori": ((.012, .022, .010), .7, 0, None), "custard": ((.75, .50, .10), .3, 0, None), "caramel": ((.17, .05, .01), .2, 0, None), "rot": ((.13, .14, .05), .8, 0, None), "broth": ((.36, .12, .03), .15, 0, None), "noodle": ((.72, .52, .20), .5, 0, None),
    "brick": ((.33, .095, .055), .92, 0, (.42, .19, .13)), "ivory": ((.70, .66, .55), .3, 0, None), "jade": ((.04, .28, .10), .3, 0, None),
    "glow_red": ((.80, .05, .03), .3, 0, None), "glow_warm": ((.98, .92, .70), .2, 0, None), "serum": ((.03, .55, .50), .1, 0, None),
}


def rot(rx=0, ry=0, rz=0):
    return (Matrix.Rotation(math.radians(rz), 4, 'Z') @ Matrix.Rotation(math.radians(ry), 4, 'Y') @ Matrix.Rotation(math.radians(rx), 4, 'X'))


class Labels:
    """The shared picture of everything printed: a shelf packer over a cairo surface. Its first square stays white."""
    def __init__(self, wide=WIDE, high=HIGH):
        self.wide, self.high = wide, high; self.s = cairo.ImageSurface(cairo.FORMAT_ARGB32, wide, high); self.c = cairo.Context(self.s); self.c.set_source_rgb(1, 1, 1); self.c.paint()
        self.made = {}; self.asked = {}; self.how = {}; self.place = None

    def lay(self, kept=None):
        """Gives every label asked for in the first round its place, the tallest first. [kept]: {label: [x, y, w, h]} of an earlier sheet: those of the same
        size stay where they were (parts built earlier point there), the new ones go into rows under them."""
        self.place = {}; x, y, row = 40, 4, 32; kept = {k: v for k, v in (kept or {}).items() if self.asked.get(k) == (v[2], v[3])}
        if kept: self.place = {k: (v[0], v[1]) for k, v in kept.items()}; x, y, row = 4, max(v[1] + v[3] for v in kept.values()) + 6, 0
        for key, (w, h) in sorted(((k, v) for k, v in self.asked.items() if k not in kept), key=lambda q: (-q[1][1], q[0])):
            if x + w + 4 > self.wide: x, y, row = 4, y + row + 6, 0
            self.place[key] = (x, y); x += w + 8; row = max(row, h)
        self.rows = y + row; assert self.rows < self.high, "the label sheet is full: %d" % self.rows

    def cell(self, key, w, h, draw):
        """The uv rectangle of a label w x h dots, drawn once by draw(pen) on a white ground."""
        if key in self.made: return self.made[key]
        if self.place is None:
            if draw or key not in self.how: self.asked[key] = (w, h); self.how[key] = draw      # None: the label another part draws
            return (0, 0, .01, .01)
        x, y = self.place[key]; c = self.c; c.save(); c.translate(x, y); c.rectangle(-2, -2, w + 4, h + 4); c.clip(); draw(Pen(c, w, h)); c.restore()
        self.made[key] = (x / self.wide, y / self.high, (x + w) / self.wide, (y + h) / self.high)
        return self.made[key]


class Pen:
    def __init__(self, c, w, h): self.c, self.w, self.h = c, w, h
    def fill(self, col): self.c.set_source_rgb(*col); self.c.rectangle(-4, -4, self.w + 8, self.h + 8); self.c.fill()
    def rect(self, x, y, w, h, col, r=0):
        c = self.c; c.set_source_rgb(*col); c.new_path()
        if r:
            for (a, b, t) in ((x + w - r, y + r, -90), (x + w - r, y + h - r, 0), (x + r, y + h - r, 90), (x + r, y + r, 180)): c.arc(a, b, r, math.radians(t), math.radians(t + 90))
            c.close_path()
        else: c.rectangle(x, y, w, h)
        c.fill()
    def poly(self, pts, col): c = self.c; c.set_source_rgb(*col); c.new_path(); [c.line_to(*p) for p in pts]; c.close_path(); c.fill()
    def disc(self, x, y, r, col, r2=None): c = self.c; c.set_source_rgb(*col); c.new_path(); c.save(); c.translate(x, y); c.scale(1, (r2 or r) / r); c.arc(0, 0, r, 0, 7); c.restore(); c.fill()
    def line(self, pts, col, w=2): c = self.c; c.set_source_rgb(*col); c.set_line_width(w); c.set_line_join(cairo.LINE_JOIN_ROUND); c.new_path(); [c.line_to(*p) for p in pts]; c.stroke()
    def text(self, s, x, y, size, col=(.05, .05, .05), bold=True, font="Noto Sans CJK TC", turn=0, left=False):
        """Words with their middle (or, left, their left edge) at x, y."""
        c = self.c; c.save(); c.select_font_face(font, cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD if bold else cairo.FONT_WEIGHT_NORMAL); c.set_font_size(size)
        e = c.text_extents(s); c.translate(x, y); c.rotate(math.radians(turn)); c.move_to(-e[0] if left else -e[2] / 2 - e[0], -e[3] / 2 - e[1]); c.set_source_rgb(*col); c.show_text(s); c.new_path(); c.restore()
    def column(self, s, x, y, size, col=(.05, .05, .05), gap=1.12):
        for i, ch in enumerate(s): self.text(ch, x, y + i * size * gap, size, col)
    def bars(self, x, y, w, h, seed=1):
        r = np.random.default_rng(seed); q = 0
        while q < w: b = 1 + r.integers(0, 3); self.rect(x + q, y, b, h, (.05, .05, .05)); q += b + 1 + r.integers(0, 3)
    def lines(self, x, y, w, n, step, col=(.35, .35, .35), h=2, seed=1):
        r = np.random.default_rng(seed); [self.rect(x, y + i * step, w * (r.uniform(.55, 1)), h, col) for i in range(n)]


class Item:
    def __init__(self, labels): self.L = labels; self.parts = []; self.T = Matrix.Identity(4)

    # ---- placing
    def at(self, x=0, y=0, z=0, rx=0, ry=0, rz=0):
        """The frame the next parts are placed in."""
        self.T = Matrix.Translation((x, y, z)) @ rot(rx, ry, rz); return self

    def _keep(self, bm, mat, bevel=0, segs=2, smooth=40, edge=None, uv=None, sharp=30):
        me = bpy.data.meshes.new("p"); col, ro, me_, worn = M[mat] if isinstance(mat, str) else mat
        if edge is not None: worn = edge
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(me); bm.free(); o = bpy.data.objects.new("p", me); bpy.context.collection.objects.link(o)
        for i in range(2): me.materials.append(None)
        if bevel > 0:
            m = o.modifiers.new("b", "BEVEL"); m.width = bevel; m.segments = segs; m.limit_method = 'ANGLE'; m.angle_limit = math.radians(sharp); m.material = 1; m.use_clamp_overlap = True
        e = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); e.calc_loop_triangles()
        P = np.array([v.co[:] for v in e.vertices]).reshape(-1, 3); lay = e.uv_layers.active.data if e.uv_layers.active else None
        tri = [(t.vertices[:], t.material_index, t.loops[:], np.array(t.normal), t.area) for t in e.loop_triangles if t.area > 1e-12]
        # Normals: smooth between faces that meet flatter than `smooth`.
        by = {}
        for i, t in enumerate(tri):
            for v in t[0]: by.setdefault(v, []).append(i)
        cs = math.cos(math.radians(smooth)); V, N, C, R, U = [], [], [], [], []
        R4 = self.T; rm = np.array(R4.to_3x3()); of = np.array(R4.translation)
        for i, (vs, mi, ls, n, a) in enumerate(tri):
            for v, l in zip(vs, ls):
                q = sum((tri[j][3] * tri[j][4] for j in by[v] if tri[j][3] @ n > cs), np.zeros(3)); q = q / max(np.linalg.norm(q), 1e-12)
                V.append(rm @ P[v] + of); N.append(rm @ q); C.append(worn if (mi == 1 and worn) else col); R.append((ro if not (mi == 1 and worn) else max(ro - .06, .1), me_)); U.append(lay[l].uv[:] if lay and uv else (.004, .004))
        self.parts.append((V, N, C, R, U)); o.to_mesh_clear() if False else None; bpy.data.objects.remove(o); bpy.data.meshes.remove(me); return self

    # ---- solids
    def box(self, sx, sy, sz, mat, c=(0, 0, 0), r=(0, 0, 0), bevel=.0015, segs=2):
        bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1); bmesh.ops.transform(bm, matrix=Matrix.Translation(c) @ rot(*r) @ Matrix.Diagonal((sx, sy, sz, 1)), verts=bm.verts)
        return self._keep(bm, mat, min(bevel, min(sx, sy, sz) * .45), segs)

    def lathe(self, prof, mat, c=(0, 0, 0), r=(0, 0, 0), seg=20, bevel=0, smooth=40):
        """Turned round y: prof [(radius, y)...] from the bottom up."""
        bm = bmesh.new(); rings = []
        for q, y in prof:
            rings.append([bm.verts.new((0, y, 0))] if q < 1e-5 else [bm.verts.new((q * math.cos(2 * math.pi * i / seg), y, q * math.sin(2 * math.pi * i / seg))) for i in range(seg)])
        for a, b in zip(rings, rings[1:]):
            for i in range(seg):
                f = [a[i % len(a)], a[(i + 1) % len(a)], b[(i + 1) % len(b)], b[i % len(b)]]; f = list(dict.fromkeys(f))
                if len(f) > 2: bm.faces.new(f)
        for ring in (() if np.allclose(prof[0], prof[-1]) else (rings[0], rings[-1])):      # a profile that closes is a ring
            if len(ring) > 1: bm.faces.new(ring)
        if np.allclose(prof[0], prof[-1]) and len(rings[0]) > 1: bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
        bmesh.ops.transform(bm, matrix=Matrix.Translation(c) @ rot(*r), verts=bm.verts); return self._keep(bm, mat, bevel, 2, smooth)

    def cyl(self, q, h, mat, c=(0, 0, 0), r=(0, 0, 0), seg=20, bevel=.001, q2=None):
        """A cylinder along y, its middle at c."""
        return self.lathe([(q, -h / 2), (q if q2 is None else q2, h / 2)], mat, c, r, seg, bevel)

    def rod(self, a, b, q, mat, seg=12, bevel=.0006, q2=None):
        a, b = Vector(a), Vector(b); d = b - a; bm = bmesh.new(); q2 = q if q2 is None else q2
        A = [bm.verts.new((q * math.cos(2 * math.pi * i / seg), 0, q * math.sin(2 * math.pi * i / seg))) for i in range(seg)]; B = [bm.verts.new((q2 * math.cos(2 * math.pi * i / seg), d.length, q2 * math.sin(2 * math.pi * i / seg))) for i in range(seg)]
        for i in range(seg): bm.faces.new((A[i], A[(i + 1) % seg], B[(i + 1) % seg], B[i]))
        bm.faces.new(A); bm.faces.new(B); bmesh.ops.transform(bm, matrix=Matrix.Translation(a) @ Vector((0, 1, 0)).rotation_difference(d).to_matrix().to_4x4(), verts=bm.verts); return self._keep(bm, mat, bevel, 1)

    def slab(self, pts, t, mat, axis="x", c=(0, 0, 0), r=(0, 0, 0), bevel=.0015, segs=2, holes=()):
        """A plate cut to the outline pts and t thick. axis x: pts are (z, y), as a gun or a blade seen from its side; z: (x, y); y: (x, z)."""
        bm = bmesh.new(); f = lambda a, b, d: {"x": (d, b, a), "z": (a, b, d), "y": (a, d, b)}[axis]
        def ring(P, d): return [bm.verts.new(f(a, b, d)) for a, b in P]
        A, B = ring(pts, -t / 2), ring(pts, t / 2)
        for R_, S_ in ((A, B),):
            n = len(R_); [bm.faces.new((R_[i], R_[(i + 1) % n], S_[(i + 1) % n], S_[i])) for i in range(n)]
        bm.faces.new(A); bm.faces.new(B); bmesh.ops.triangulate(bm, faces=[g for g in bm.faces if len(g.verts) > 4], ngon_method='EAR_CLIP')
        bmesh.ops.transform(bm, matrix=Matrix.Translation(c) @ rot(*r), verts=bm.verts); return self._keep(bm, mat, bevel, segs, 40, sharp=35)

    def tube(self, pts, q, mat, seg=8, closed=False, flat=1.0):
        """A round (flat < 1: flattened) tube along a line of points."""
        P = [Vector(p) for p in pts]; bm = bmesh.new(); rings = []; n = len(P); up = Vector((0, 1, 0)); last = None
        for i, p in enumerate(P):
            d = (P[(i + 1) % n] - P[i - 1]) if closed else (P[min(i + 1, n - 1)] - P[max(i - 1, 0)]); d.normalize()
            a = last - d * last.dot(d) if last else (d.cross(up) if abs(d.dot(up)) < .95 else d.cross(Vector((1, 0, 0)))); a.normalize(); last = a; b = a.cross(d)
            rings.append([bm.verts.new(p + a * q * math.cos(2 * math.pi * k / seg) + b * q * flat * math.sin(2 * math.pi * k / seg)) for k in range(seg)])
        for i in range(n if closed else n - 1):
            A, B = rings[i], rings[(i + 1) % n]; [bm.faces.new((A[k], A[(k + 1) % seg], B[(k + 1) % seg], B[k])) for k in range(seg)]
        if not closed: bm.faces.new(rings[0]); bm.faces.new(rings[-1])
        return self._keep(bm, mat, 0, 1, 50)

    def arc(self, q, a0, a1, tube, mat, c=(0, 0, 0), r=(0, 0, 0), n=16, seg=8, flat=1.0):
        """A bent bar: part of a circle of radius q in x, y."""
        T = Matrix.Translation(c) @ rot(*r); return self.tube([T @ Vector((q * math.cos(math.radians(t)), q * math.sin(math.radians(t)), 0)) for t in np.linspace(a0, a1, n)], tube, mat, seg, flat=flat)

    def blob(self, sx, sy, sz, mat, c=(0, 0, 0), r=(0, 0, 0), p=2.0, rough=0, seed=1, nu=18, nv=10, smooth=60):
        """An egg (p 2) towards a pillow or a rounded box (p 4 and more); rough: crumpled by so many metres."""
        rg = np.random.default_rng(seed); ph = rg.uniform(0, 6.28, (4, 3)); fr = rg.uniform(1.5, 4.5, (4, 3)); bm = bmesh.new(); e = 2 / p; sp = lambda a: math.copysign(abs(a) ** e, a); rows = []
        def bump(v): return rough * sum(math.sin(v[0] * f[0] / sx * 2 + h[0]) * math.sin(v[1] * f[1] / sy * 2 + h[1]) * math.sin(v[2] * f[2] / sz * 2 + h[2]) for f, h in zip(fr, ph)) if rough else 0
        for j in range(nv + 1):
            t = -math.pi / 2 + math.pi * j / nv; row = []
            for i in range(nu if 0 < j < nv else 1):
                a = 2 * math.pi * i / nu; v = Vector((sx / 2 * sp(math.cos(t)) * sp(math.cos(a)) if 0 < j < nv else 0, sy / 2 * sp(math.sin(t)), sz / 2 * sp(math.cos(t)) * sp(math.sin(a)) if 0 < j < nv else 0)); v += v.normalized() * bump(v); row.append(bm.verts.new(v))
            rows.append(row)
        for A, B in zip(rows, rows[1:]):
            for i in range(nu):
                f = list(dict.fromkeys([A[i % len(A)], A[(i + 1) % len(A)], B[(i + 1) % len(B)], B[i % len(B)]]))
                if len(f) > 2: bm.faces.new(f)
        bmesh.ops.transform(bm, matrix=Matrix.Translation(c) @ rot(*r), verts=bm.verts); return self._keep(bm, mat, 0, 1, smooth)

    # ---- printed matter
    def sticker(self, key, w, h, px, draw, c=(0, 0, 0), r=(0, 0, 0), rough=.5, metal=0, both=False):
        """A flat label w x h metres in x, y, looking to +z; px: its width in dots."""
        u0, v0, u1, v1 = self.L.cell(key, px, max(int(px * h / w), 4), draw)
        for side in ((1, -1) if both else (1,)):
            bm = bmesh.new(); vs = [bm.verts.new(p) for p in ((-w / 2, -h / 2, 0), (w / 2, -h / 2, 0), (w / 2, h / 2, 0), (-w / 2, h / 2, 0))]; f = bm.faces.new(vs); lay = bm.loops.layers.uv.new()
            for l, q in zip(f.loops, ((u0, v1), (u1, v1), (u1, v0), (u0, v0))): l[lay].uv = q
            bmesh.ops.transform(bm, matrix=Matrix.Translation(c) @ rot(*r) @ (Matrix.Identity(4) if side > 0 else rot(0, 180, 0) @ Matrix.Translation((0, 0, .0004))), verts=bm.verts); self._print(bm, rough, metal)
        return self

    def round(self, key, q, px, draw, c=(0, 0, 0), r=(-90, 0, 0), rough=.4, metal=0, n=28):
        """A round label of radius q, looking up unless turned."""
        u0, v0, u1, v1 = self.L.cell(key, px, px, draw); P = [(q * math.cos(2 * math.pi * k / n), q * math.sin(2 * math.pi * k / n)) for k in range(n)]
        for k in range(1, n - 1, 2):
            bm = bmesh.new(); lay = bm.loops.layers.uv.new(); Q = [P[0], P[k], P[k + 1], P[(k + 2) % n]]; f = bm.faces.new([bm.verts.new((a, b, 0)) for a, b in Q])
            for l, (a, b) in zip(f.loops, Q): l[lay].uv = (u0 + (u1 - u0) * (.5 + a / q / 2), v0 + (v1 - v0) * (.5 - b / q / 2))
            bmesh.ops.transform(bm, matrix=Matrix.Translation(c) @ rot(*r), verts=bm.verts); self._print(bm, rough, metal)
        return self

    def wrap(self, key, q, h, px, draw, c=(0, 0, 0), r=(0, 0, 0), a0=-62, a1=298, rough=.5, metal=0, seg=24, q2=None):
        """A label round a cylinder of radius q along y, from angle a0 to a1; px: its width in dots."""
        arc = math.radians(abs(a1 - a0)) * q; u0, v0, u1, v1 = self.L.cell(key, px, max(int(px * h / arc), 4), draw); bm = bmesh.new(); lay = bm.loops.layers.uv.new(); n = max(int(seg * abs(a1 - a0) / 360), 2); q2 = q if q2 is None else q2
        P = [(math.radians(a0 + (a1 - a0) * i / n), i / n) for i in range(n + 1)]; lo = [bm.verts.new((q * math.sin(a), -h / 2, q * math.cos(a))) for a, _ in P]; hi = [bm.verts.new((q2 * math.sin(a), h / 2, q2 * math.cos(a))) for a, _ in P]
        for i in range(n):
            f = bm.faces.new((lo[i], lo[i + 1], hi[i + 1], hi[i])); s0, s1 = u0 + (u1 - u0) * P[i][1], u0 + (u1 - u0) * P[i + 1][1]
            for l, uv in zip(f.loops, ((s0, v1), (s1, v1), (s1, v0), (s0, v0))): l[lay].uv = uv
        bmesh.ops.transform(bm, matrix=Matrix.Translation(c) @ rot(*r), verts=bm.verts); return self._print(bm, rough, metal)

    def _print(self, bm, rough, metal):
        """Keeps the faces as they were made (no turning), with their uvs."""
        lay = bm.loops.layers.uv.active; bm.normal_update(); rm = np.array(self.T.to_3x3()); of = np.array(self.T.translation); V, N, C, R, U = [], [], [], [], []
        for f in bm.faces:
            for a, b, c in ((0, 1, 2), (0, 2, 3)):
                for k in (a, b, c):
                    l = f.loops[k]; n = l.vert.normal if len(bm.faces) > 1 else f.normal; V.append(rm @ np.array(l.vert.co[:]) + of); N.append(rm @ np.array(n[:])); C.append((1, 1, 1)); R.append((rough, metal)); U.append(l[lay].uv[:])
        bm.free(); self.parts.append((V, N, C, R, U)); return self

    def leaves(self, at, size, mat, seed=1, wide=.45, droop=.3, out=(0, 0, 0)):
        """A leaf at each point of at: two triangles bent along the middle, turned at random, lying away from `out`'s middle; lit
        from above, as foliage is. size: metres long (or a pair, from and to)."""
        g = np.random.default_rng(seed); s0, s1 = size if isinstance(size, tuple) else (size * .7, size * 1.2); col, ro, me_, _ = M[mat] if isinstance(mat, str) else mat; rm = np.array(self.T.to_3x3()); of = np.array(self.T.translation); mid = np.array(out, float)
        V, N, C, R, U = [], [], [], [], []
        for p in np.atleast_2d(np.asarray(at, float)):
            d = p - mid; d = d / max(np.linalg.norm(d), 1e-6) + g.normal(0, .55, 3); d[1] -= droop; d /= np.linalg.norm(d); s = np.cross(d, (0, 1, 0)) + g.normal(0, .25, 3); s /= max(np.linalg.norm(s), 1e-6); L = g.uniform(s0, s1); W = L * wide / 2; up = np.cross(s, d); up *= np.sign(up[1]) or 1
            a, b, c, e = p, p + d * L * .5 + s * W - up * W * .35, p + d * L + np.array((0, -droop * L * .3, 0)), p + d * L * .5 - s * W - up * W * .35; n = up * .6 + np.array((0, .7, 0)) + d * .3; n /= np.linalg.norm(n); k = np.clip(np.array(col) * g.uniform(.65, 1.35) * (1 + g.normal(0, .08, 3)), 0, 1)
            for q in (a, b, c, a, c, e): V.append(rm @ q + of); N.append(rm @ n); C.append(tuple(k)); R.append((ro, me_)); U.append((.004, .004))
        self.parts.append((V, N, C, R, U)); return self

    def cards(self, at, size, mat, seed=1, cell=(0, 0), out=(0, 0, 0), tilt=.55, n0=None):
        """Sprays of leaves: at each point a square of size metres (or a pair, from and to) with one quarter of leaves.png on it, facing away from
        `out` more or less, all lit as the round crown they make."""
        g = np.random.default_rng(seed); s0, s1 = size if isinstance(size, tuple) else (size * .8, size * 1.2); col, ro, me_, _ = M[mat] if isinstance(mat, str) else mat; rm = np.array(self.T.to_3x3()); of = np.array(self.T.translation); mid = np.array(out, float); V, N, C, R, U = [], [], [], [], []
        for p in np.atleast_2d(np.asarray(at, float)):
            d = p - mid if n0 is None else np.array(n0, float); d = d / max(np.linalg.norm(d), 1e-6); n = d * .85 + np.array((0, .35, 0)); n /= np.linalg.norm(n); f = d + g.normal(0, tilt, 3); f /= np.linalg.norm(f); a = np.cross(f, (0, 1, 0)) + g.normal(0, .3, 3); a -= f * (a @ f); a /= max(np.linalg.norm(a), 1e-6); b = np.cross(f, a); r = g.uniform(0, 6.28); a, b = a * np.cos(r) + b * np.sin(r), b * np.cos(r) - a * np.sin(r); h = g.uniform(s0, s1) / 2
            k = np.clip(np.array(col) * g.uniform(.75, 1.25) * (1 + g.normal(0, .06, 3)), 0, 1); q = [(p - a * h - b * h, (0, 0)), (p + a * h - b * h, (1, 0)), (p + a * h + b * h, (1, 1)), (p - a * h + b * h, (0, 1))]
            for j in (0, 1, 2, 0, 2, 3): V.append(rm @ q[j][0] + of); N.append(rm @ n); C.append(tuple(k)); R.append((ro, me_)); U.append(((cell[0] + .02 + .96 * q[j][1][0]) / 2, (cell[1] + .02 + .96 * q[j][1][1]) / 2))
        self.parts.append((V, N, C, R, U)); return self

    # ---- out
    def arrays(self):
        return tuple(np.concatenate([np.asarray(p[i], 'f4').reshape(len(p[i]), -1) for p in self.parts]) for i in range(5))

    def save(self, path):
        V, N, C, R, U = self.arrays(); key = {}; idx = []; keep = []
        for i in range(len(V)):
            k = (*np.round(V[i], 5), *np.round(N[i], 2), *np.round(C[i], 3), *np.round(R[i], 2), *np.round(U[i], 5)); j = key.setdefault(k, len(key)); idx.append(j)
            if j == len(keep): keep.append(i)
        V, N, C, R, U = (a[keep] for a in (V, N, C, R, U)); C = np.c_[np.sqrt(C[:, :3]), C[:, 3:] if C.shape[1] > 3 else np.ones(len(C), 'f4')].astype('f4'); idx = np.array(idx, 'u4'); name = os.path.basename(path)[:-5]
        # The faces' order must agree with their normals.
        T = idx.reshape(-1, 3); g = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]]); bad = np.einsum('ij,ij->i', g, N[T].sum(1)) < 0; T[bad] = T[bad][:, [0, 2, 1]]; idx = T.reshape(-1)
        blobs = [a.astype('f4').tobytes() for a in (V, N, U, R, C)] + [idx.astype('u4').tobytes()]; off = np.r_[0, np.cumsum([len(b) for b in blobs])]; ty = ["VEC3", "VEC3", "VEC2", "VEC2", "VEC4", "SCALAR"]
        g = {"asset": {"version": "2.0", "generator": "tools/assets/items " + hashlib.md5(b"".join(blobs)).hexdigest()[:12]}, "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"name": name, "mesh": 0}], "materials": [{"name": "item"}],
             "meshes": [{"name": name, "primitives": [{"attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2, "TEXCOORD_1": 3, "COLOR_0": 4}, "indices": 5, "material": 0}]}],
             "buffers": [{"uri": name + ".bin", "byteLength": int(off[-1])}], "bufferViews": [{"buffer": 0, "byteOffset": int(off[i]), "byteLength": len(blobs[i]), "target": 34962 if i < 5 else 34963} for i in range(6)],
             "accessors": [dict({"bufferView": i, "componentType": 5126 if i < 5 else 5125, "count": len(V) if i < 5 else len(idx), "type": ty[i]}, **({"min": V.min(0).tolist(), "max": V.max(0).tolist()} if i == 0 else {})) for i in range(6)]}
        json.dump(g, open(path, 'w')); open(path[:-5] + '.bin', 'wb').write(b''.join(blobs)); return len(T)
