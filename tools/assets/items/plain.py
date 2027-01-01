"""Builds an item without Blender (WP-246), for machines that have none: python3 tools/assets/items/plain.py torch [name ...]
Only for items made of turned parts (lathe, cyl), rods and boxes without printed labels; their edges are not rounded (bevel is left out). The same
functions of items.py, the same file as item_lib writes; needs numpy. A later build_items.py makes the same item with rounded edges.
python3 tools/assets/items/plain.py --labels draws the whole sheet of printed labels (assets/items/labels.png) from the same descriptions, each label where
labels_layout.json has it, so no model changes; needs Pillow. Words in the game's own sign font; Hiragino Sans (a Mac's) for the words it lacks."""
import math, os, sys, types
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); ROOT = os.path.abspath(HERE + '/../../..')


class Any:
    """Whatever an item's function asks of Blender while only its labels are wanted."""
    def __getattr__(self, name): return Any() if not name.startswith("__") else object.__getattribute__(self, name)
    def __call__(self, *a, **k): return self
    def __matmul__(self, o): return self
    __rmatmul__ = __mul__ = __getitem__ = __matmul__
    def __iter__(self): return iter(())


for name in ("bpy", "bmesh", "cairocffi", "mathutils"):      # item_lib wants them on being read; nothing here uses them
    try: __import__(name)
    except ImportError: sys.modules[name] = types.ModuleType(name); sys.modules[name].__getattr__ = lambda k: Any() if not k.startswith("__") else None
import item_lib, items


def turn(rx, ry, rz):
    (a, b, c), e = np.radians((rx, ry, rz)), np.eye(3); s, k = np.sin, np.cos
    return np.array([[k(c), -s(c), 0], [s(c), k(c), 0], [0, 0, 1]]) @ np.array([[k(b), 0, s(b)], [0, 1, 0], [-s(b), 0, k(b)]]) @ np.array([[1, 0, 0], [0, k(a), -s(a)], [0, s(a), k(a)]])


class Plain(item_lib.Item):
    def __init__(self): self.parts = []; self.at()

    def at(self, x=0, y=0, z=0, rx=0, ry=0, rz=0): self.R, self.O = turn(rx, ry, rz), np.array((x, y, z), float); return self

    def _tris(self, tris, mat, smooth):
        """tris: [n, 3, 3], wound so that they face outwards."""
        T = np.array(tris, float); T = T @ self.R.T + self.O; g = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); a = np.linalg.norm(g, axis=1); T, g, a = T[a > 1e-13], g[a > 1e-13], a[a > 1e-13]; n = g / a[:, None]
        by = {}; [by.setdefault(tuple(np.round(v, 6)), []).append(i) for i, t in enumerate(T) for v in t]; cs = math.cos(math.radians(smooth)); N = []
        for i, t in enumerate(T):
            for v in t: q = sum(n[j] * a[j] for j in by[tuple(np.round(v, 6))] if n[j] @ n[i] > cs); N.append(q / np.linalg.norm(q))
        col, ro, me, _ = item_lib.M[mat]; k = len(T) * 3; self.parts.append((T.reshape(-1, 3), np.array(N), np.tile(col, (k, 1)), np.tile((ro, me), (k, 1)), np.full((k, 2), .004))); return self

    def lathe(self, prof, mat, c=(0, 0, 0), r=(0, 0, 0), seg=20, bevel=0, smooth=40):
        A = [2 * math.pi * i / seg for i in range(seg + 1)]; ring = lambda q, y: [np.array((q * math.cos(a), y, q * math.sin(a))) for a in A]; tris = []; m = turn(*r)
        P = [ring(q, y) for q, y in prof]; down = prof[-1][1] < prof[0][1]; caps = [] if np.allclose(prof[0], prof[-1]) else [(P[0], prof[0], 1 if down else -1), (P[-1], prof[-1], 1)]      # closed: a ring; from the rim down: a dish, open in front
        for p, q in zip(P, P[1:]):
            for i in range(seg): tris += [(p[i], q[i], q[i + 1]), (p[i], q[i + 1], p[i + 1])]
        for p, (q, y), way in (caps[1:] if down else caps):
            if q > 1e-5: o = np.array((0, y, 0)); tris += [(o, p[i + 1], p[i]) if way > 0 else (o, p[i], p[i + 1]) for i in range(seg)]
        return self._tris([[m @ v + np.array(c) for v in t] for t in tris], mat, smooth)

    def rod(self, a, b, q, mat, seg=12, bevel=0, q2=None):
        a, b = np.array(a, float), np.array(b, float); d = b - a; h = np.linalg.norm(d); d /= h; u = np.cross(d, (0, 1, 0) if abs(d[1]) < .9 else (1, 0, 0)); u /= np.linalg.norm(u); w = np.cross(u, d); q2 = q if q2 is None else q2
        p = lambda o, k, i: o + k * (math.cos(2 * math.pi * i / seg) * u + math.sin(2 * math.pi * i / seg) * w); tris = []
        for i in range(seg): tris += [(p(a, q, i), p(b, q2, i), p(b, q2, i + 1)), (p(a, q, i), p(b, q2, i + 1), p(a, q, i + 1)), (a, p(a, q, i), p(a, q, i + 1)), (b, p(b, q2, i + 1), p(b, q2, i))]
        g = np.cross(tris[0][1] - tris[0][0], tris[0][2] - tris[0][0]); tris = tris if g @ (tris[0][0] - a) > 0 else [(x, z, y) for x, y, z in tris]; return self._tris(tris, mat, 50)

    def box(self, sx, sy, sz, mat, c=(0, 0, 0), r=(0, 0, 0), bevel=0, segs=0):
        m = turn(*r); tris = []
        for ax in range(3):
            for s in (-1, 1):
                u, v = np.eye(3)[(ax + 1) % 3], np.eye(3)[(ax + 2) % 3]; o = np.eye(3)[ax] * s; q = [o - u - v, o + u - v, o + u + v, o - u + v]; q = q if s > 0 else q[::-1]; tris += [(q[0], q[1], q[2]), (q[0], q[2], q[3])]
        return self._tris([[m @ (v * np.array((sx, sy, sz)) / 2) + np.array(c) for v in t] for t in tris], mat, 30)


class Prints:
    """Stands in for an item and only draws what is printed on it."""
    def __init__(self, labels): self.L = labels
    def sticker(self, key, w, h, px, draw, *a, **k): self.L.cell(key, px, max(int(px * h / w), 4), draw); return self
    def round(self, key, q, px, draw, *a, **k): self.L.cell(key, px, px, draw); return self
    def wrap(self, key, q, h, px, draw, c=0, r=0, a0=-62, a1=298, *a, **k): self.L.cell(key, px, max(int(px * h / (math.radians(abs(a1 - a0)) * q)), 4), draw); return self
    def __getattr__(self, name): return Any() if name == "T" else lambda *a, **k: self


class Sheet:
    def __init__(self, layout): self.layout, self.made, self.odd = layout, {}, []
    def cell(self, key, w, h, draw):
        x, y, lw, lh = self.layout.get(key, (0, 0, 0, 0))
        if draw and key not in self.made:
            if (lw, lh) != (w, h): self.odd.append((key, (w, h), (lw, lh)))
            p = Ink(w, h); draw(p); self.made[key] = (x, y, p.done())
        return (x / item_lib.WIDE, y / item_lib.HIGH, (x + lw) / item_lib.WIDE, (y + lh) / item_lib.HIGH)


class Ink:
    """item_lib's Pen, with Pillow: drawn four times larger, then made smaller."""
    K, fonts, missing = 4, {}, set()
    def __init__(self, w, h): from PIL import Image, ImageDraw; self.w, self.h = w, h; self.im = Image.new("RGB", (w * self.K, h * self.K), (255, 255, 255)); self.d = ImageDraw.Draw(self.im)
    def done(self): from PIL import Image; return self.im.resize((self.w, self.h), Image.LANCZOS)
    def _c(self, col): return tuple(int(round(min(max(float(v), 0), 1) * 255)) for v in col)
    def _p(self, pts): return [(float(x) * self.K, float(y) * self.K) for x, y in pts]
    def fill(self, col): self.d.rectangle((0, 0, *self.im.size), fill=self._c(col))
    def rect(self, x, y, w, h, col, r=0): (x0, y0), (x1, y1) = self._p(((x, y), (x + w, y + h))); self.d.rounded_rectangle((min(x0, x1), min(y0, y1), max(x0, x1) - 1, max(y0, y1, min(y0, y1) + 1) - 1), r * self.K, fill=self._c(col)) if abs(x1 - x0) >= 1 and abs(y1 - y0) >= 1 else None
    def poly(self, pts, col): self.d.polygon(self._p(pts), fill=self._c(col))
    def disc(self, x, y, r, col, r2=None): (a, b), (c, e) = self._p(((x - r, y - (r2 or r)), (x + r, y + (r2 or r)))); self.d.ellipse((a, b, c, e), fill=self._c(col))
    def line(self, pts, col, w=2): self.d.line(self._p(pts), fill=self._c(col), width=max(int(w * self.K), 1), joint="curve")
    def text(self, s, x, y, size, col=(.05, .05, .05), bold=True, font="", turn=0, left=False):
        from PIL import Image, ImageDraw
        f, back, half = self._fonts(size, bold); s = s.replace("✕", "×"); lacks = [ch for ch in s if ch != " " and ord(ch) not in self.fonts["has"]]; self.missing.update(lacks)
        han = lambda ch: "\u3400" < ch < "\ufa00"; cjk = back if any(han(ch) for ch in lacks) else f; runs = [(ch, half if ch == "½" else cjk if han(ch) else back if ch in lacks else f) for ch in s]      # its Chinese all of one kind
        at, boxes = 0.0, []
        for ch, q in runs: b = q.getbbox(ch, anchor="ls"); boxes.append((at, b, ch, q)); at += q.getlength(ch)
        ink = [(a + b[0], b[1], a + b[2], b[3]) for a, b, ch, _ in boxes if ch != " "]
        if not ink: return
        x0, y0, x1, y1 = min(b[0] for b in ink), min(b[1] for b in ink), max(b[2] for b in ink), max(b[3] for b in ink)
        flat = turn % 180 == 0; upright = turn % 180 == 90; room = (self.w if flat else self.h) * self.K * .97
        if (flat or upright) and x1 - x0 > room and not left: return self.text(s, x, y, size * max(room / (x1 - x0), .5) * .995, col, bold, font, turn, left)      # no word runs over its label's edge
        if flat and not left: hx, hy = (x1 - x0) / 2 / self.K + 2, (y1 - y0) / 2 / self.K + 2; x = min(max(x, hx), self.w - hx) if 2 * hx < self.w else x; y = min(max(y, hy), self.h - hy) if 2 * hy < self.h else y
        if upright and not left: hy = (x1 - x0) / 2 / self.K + 2; y = min(max(y, hy), self.h - hy) if 2 * hy < self.h else y
        n = int(math.hypot(x1 - x0, y1 - y0)) * 2 + 8; m = Image.new("L", (n, n), 0); d = ImageDraw.Draw(m); ox, oy = n / 2 - (x0 if left else (x0 + x1) / 2), n / 2 - (y0 + y1) / 2
        for a, b, ch, q in boxes: d.text((ox + a, oy), ch, fill=255, font=q, anchor="ls")
        if turn: m = m.rotate(-turn, Image.BICUBIC)
        self.im.paste(Image.new("RGB", (n, n), self._c(col)), (int(round(x * self.K - n / 2)), int(round(y * self.K - n / 2))), m)
    def column(self, s, x, y, size, col=(.05, .05, .05), gap=1.12): [self.text(ch, x, y + i * size * gap, size, col) for i, ch in enumerate(s)]
    bars, lines = item_lib.Pen.bars, item_lib.Pen.lines

    def _fonts(self, size, bold):
        from PIL import ImageFont
        if "has" not in self.fonts: own = ImageFont.truetype(ROOT + "/assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf", 20); from fontTools.ttLib import TTFont; self.fonts["has"] = set(TTFont(own.path).getBestCmap())
        k = (round(size * self.K, 1), bold)
        if k not in self.fonts: self.fonts[k] = (ImageFont.truetype(ROOT + "/assets/Fonts/NotoSansTC/NotoSansTC-Bold-signage.otf", k[0]), ImageFont.truetype("/System/Library/Fonts/Hiragino Sans GB.ttc", k[0], index=2 if bold else 0), ImageFont.truetype("/System/Library/Fonts/STHeiti Medium.ttc", k[0]))
        return self.fonts[k]


def labels():
    import json; from PIL import Image
    sheet = Sheet(json.load(open(HERE + "/labels_layout.json"))); i = Prints(sheet)
    for n, f in items.ITEMS.items():
        try: f(i)
        except Exception as e: print("  %s: %s (after its labels?)" % (n, e))
    im = Image.new("RGB", (item_lib.WIDE, item_lib.HIGH), (255, 255, 255))
    for x, y, p in sheet.made.values(): im.paste(p, (x, y))
    out = os.path.join(os.environ.get("ITEMS_OUT") or ROOT + "/assets/items", "labels.png"); im.save(out, optimize=True)
    print("labels drawn: %d of %d; not drawn: %s; of another size: %s; not in the sign font: %s" % (len(sheet.made), len(sheet.layout), sorted(set(sheet.layout) - set(sheet.made)), sheet.odd, "".join(sorted(Ink.missing))))


if __name__ == "__main__":
    if sys.argv[1:] == ["--labels"]: labels(); sys.exit()
    for n in sys.argv[1:]: i = Plain(); items.ITEMS[n](i); out = os.path.join(os.environ.get("ITEMS_OUT") or ROOT + "/assets/items", n + ".gltf"); t = i.save(out); V = i.arrays()[0]; print(n, t, "triangles", (V.max(0) - V.min(0)).round(3), "from", V.min(0).round(3))
