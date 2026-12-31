#!/usr/bin/env python3
"""WP-218 (D-291): the beehive (蜂炮, Yanshui's 炮城) that Beehive Blast calls up, and one rocket of it. Original, project-owned.
As the people of Yanshui build them: battens nailed into a frame, wire netting over it, a rocket in every mesh, the fuses gathered at the foot and lit
there; red cloth with a ball of it over the top, couplets down the posts, lanterns, the year's wish on a board.
  python3 tools/assets/powers/build_rack.py     -> assets/powers/rack.glb, rocket.glb, paper.png
The rack: 2.9 m wide, 3.25 m high, its rockets fly towards -Z; the slots are ROWS x COLS (beehive_blast.gd has the same numbers)."""
import math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sdf_lib import *

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
OUT = os.environ.get("POWERS_OUT", os.path.join(ROOT, "assets/powers"))
ROWS, COLS, X0, Y0, DX, DY = 12, 22, -1.218, .585, .116, .172         # the slots: 264 rockets
rng = np.random.default_rng(5)
A = 1024                                                              # the picture: lettering, cloth, paper, wood
C = {"wood": (.56, .40, .25), "wood2": (.47, .32, .19), "bamboo": (.72, .60, .36), "red": (.70, .045, .035), "red2": (.52, .025, .022), "gold": (.93, .70, .22), "wire": (.50, .51, .50), "fuse": (.60, .56, .44), "rope": (.66, .54, .36), "black": (.05, .05, .05), "paper": (.88, .80, .66), "glow": (1.0, .62, .25)}
parts = {}


def put(mat, P, N, F, col=(1, 1, 1), U=None, shade=None):
    c = np.repeat(np.asarray(col, float)[None], len(P), 0)
    if shade is not None: c = c * np.asarray(shade)[:, None]
    parts.setdefault(mat, []).append({"P": np.asarray(P, float), "N": np.asarray(N, float), "F": np.asarray(F), "C": np.clip(c, 0, 1) ** 2.2, "U": np.zeros((len(P), 2)) if U is None else np.asarray(U, float)})


def box(c, s, col, R=np.eye(3), mat="rack", jitter=.0, uv=None, both=False):
    """A box, its ends a little darker; [uv] a rectangle of the picture for the face towards -Z ([both]: and +Z)."""
    P, N, F, U, sh = [], [], [], [], []; hs = np.asarray(s, float) / 2; tone = 1 + rng.uniform(-jitter, jitter)
    for ax in range(3):
        for sg in (-1, 1):
            u, v = (ax + 1) % 3, (ax + 2) % 3; q = []
            for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1)): p = np.zeros(3); p[ax] = sg; p[u] = a; p[v] = b; q.append(p)
            if sg < 0: q = q[::-1]
            i = len(P); n = np.zeros(3); n[ax] = sg; P += [p * hs for p in q]; N += [n] * 4; F += [(i, i + 1, i + 2), (i, i + 2, i + 3)]; sh += [tone * (.80 if s[ax] == max(s) else 1)] * 4
            if uv is not None and ax == 2 and sg < 0: x0, y0, x1, y1 = uv; U += [((x0 + (1 - (p[0] + 1) / 2) * (x1 - x0)) / A, (y0 + (1 - (p[1] + 1) / 2) * (y1 - y0)) / A) for p in q]
            elif uv is not None and both and ax == 2: x0, y0, x1, y1 = uv; U += [((x0 + (p[0] + 1) / 2 * (x1 - x0)) / A, (y0 + (1 - (p[1] + 1) / 2) * (y1 - y0)) / A) for p in q]
            else: U += [(.5, .0)] * 4 if uv is not None else [(0, 0)] * 4
    put(mat, np.array(P) @ R.T + c, np.array(N) @ R.T, F, col, U, sh)


def bar(a, b, w, col, mat="rack", jitter=.10, t=None):
    """A batten from a to b, [w] wide (and [t] thick)."""
    a, b = np.array(a, float), np.array(b, float); d = b - a; L = np.linalg.norm(d); y = d / L; x = np.cross(y, V(0, 0, 1)) if abs(y[2]) < .9 else V(1, 0, 0); x /= np.linalg.norm(x); box((a + b) / 2, (w, L, t or w), col, np.c_[x, y, np.cross(x, y)], mat, jitter)


def tube(pts, r, col, seg=6, mat="rack", shade=None, cap=True):
    pts = np.array(pts, float); n = len(pts); rs = np.broadcast_to(r, n); P, N, F, sh = [], [], [], []; up = V(0, 1, 0)
    for i in range(n):
        t = pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]; t /= np.linalg.norm(t) + 1e-9; up = V(1, 0, 0) if abs(t @ up) > .95 else up; x = np.cross(up, t); x /= np.linalg.norm(x); y = np.cross(t, x); up = y
        for k in range(seg): a = 2 * math.pi * k / seg; d = x * math.cos(a) + y * math.sin(a); P.append(pts[i] + d * rs[i]); N.append(d); sh.append(1 if shade is None else shade[i])
    for i in range(n - 1):
        for k in range(seg): a, b = i * seg + k, i * seg + (k + 1) % seg; F += [(a, a + seg, b), (b, a + seg, b + seg)]
    if cap: F += [(0, k + 1, k) for k in range(1, seg - 1)] + [((n - 1) * seg, (n - 1) * seg + k, (n - 1) * seg + k + 1) for k in range(1, seg - 1)]
    F = np.array(F)
    if np.sum(np.cross(np.array(P)[F[:, 1]] - np.array(P)[F[:, 0]], np.array(P)[F[:, 2]] - np.array(P)[F[:, 0]]) * np.array(N)[F[:, 0]]) < 0: F = F[:, ::-1]
    put(mat, P, N, F, col, None, sh)


def sheet(f, nu, nv, col, mat="cloth_red", shade=None, both=True):
    """Cloth: the surface f(u, v), 0..1 each; drawn from both sides."""
    uu, vv = np.meshgrid(np.linspace(0, 1, nu), np.linspace(0, 1, nv)); P = np.array([f(a, b) for a, b in zip(uu.ravel(), vv.ravel())]); F = []
    for j in range(nv - 1):
        for i in range(nu - 1): a = j * nu + i; F += [(a, a + nu, a + 1), (a + 1, a + nu, a + nu + 1)]
    F = np.array(F); fn = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]); N = np.zeros_like(P); [np.add.at(N, F[:, k], fn) for k in range(3)]; N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-12; sh = None if shade is None else [shade(a, b) for a, b in zip(uu.ravel(), vv.ravel())]
    put(mat, P, N, F, col, np.c_[uu.ravel(), vv.ravel()], sh)
    if both: put(mat, P - N * .001, -N, F[:, ::-1], col, np.c_[uu.ravel(), vv.ravel()], sh)


def lathe(c, prof, col, seg=16, mat="cloth_red", lobes=0, amp=0, tone=None):
    P, F, sh = [], [], []
    for i, (r, y) in enumerate(prof):
        for k in range(seg): a = 2 * math.pi * k / seg; q = r * (1 + amp * math.cos(lobes * a)); P.append((c[0] + math.cos(a) * q, c[1] + y, c[2] + math.sin(a) * q)); sh.append((1 + amp * 1.6 * math.cos(lobes * a)) * (1 if tone is None else tone[i]))
    for i in range(len(prof) - 1):
        for k in range(seg): a, b = i * seg + k, i * seg + (k + 1) % seg; F += [(a, a + seg, b), (b, a + seg, b + seg)]
    P, F = np.array(P), np.array(F); fn = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]); N = np.zeros_like(P); [np.add.at(N, F[:, k], fn) for k in range(3)]; N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-12
    if ((P - np.array(c) - V(0, np.mean([p[1] for p in prof]), 0)) * N).sum() < 0: N, F = -N, F[:, ::-1]
    put(mat, P, N, F, col, None, sh)


BOARD, LEFT, RIGHT, SEAL = (0, 0, 1024, 190), (0, 200, 130, 1010), (140, 200, 270, 1010), (290, 210, 530, 450)
def picture():
    """The lettering: gold on red, brushed by hand; the paper a little faded."""
    import cairocffi as cairo, cv2
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, A, A); c = cairo.Context(s); c.set_source_rgb(.62, .045, .035); c.paint()
    def text(t, x, y, size, font="SignKai", col=C["gold"]): c.select_font_face(font); c.set_font_size(size); e = c.text_extents(t); c.set_source_rgb(*col); c.move_to(x - e[0] - e[2] / 2, y - e[1] - e[3] / 2); c.show_text(t)
    def frame(r, m, w): c.set_source_rgb(*C["gold"]); c.set_line_width(w); c.rectangle(r[0] + m, r[1] + m, r[2] - r[0] - 2 * m, r[3] - r[1] - 2 * m); c.stroke()
    frame(BOARD, 10, 6); frame(BOARD, 20, 2); [text(t, 150 + k * 241, 95, 128, "SignBrush") for k, t in enumerate("合境平安")]
    for r, t in ((LEFT, "炮聲響徹驅瘟疫"), (RIGHT, "火樹銀花保太平")): frame(r, 7, 4); [text(q, (r[0] + r[2]) / 2, r[1] + 68 + k * 112, 86) for k, q in enumerate(t)]
    frame(SEAL, 6, 5); c.save(); c.translate(410, 330); c.set_source_rgb(*C["gold"]); c.arc(0, 0, 104, 0, 7); c.set_line_width(5); c.stroke(); c.restore(); text("福", 410, 330, 150, "SignBrush")
    s.flush(); im = np.frombuffer(s.get_data(), "u1").reshape(A, A, 4)[..., :3].astype(np.float32); n = cv2.resize(rng.normal(0, 1, (64, 64)).astype(np.float32), (A, A), interpolation=cv2.INTER_CUBIC) * .5 + cv2.resize(rng.normal(0, 1, (256, 256)).astype(np.float32), (A, A), interpolation=cv2.INTER_CUBIC) * .35 + rng.normal(0, .25, (A, A)); im *= (1 + .075 * n)[..., None]
    im[:6, :6] = 255; im = np.clip(im, 0, 255).astype(np.uint8); os.makedirs(OUT, exist_ok=True); cv2.imwrite(OUT + "/paper.png", im)


def rack():
    W, H, D = 1.33, 2.92, .24
    for sx in (-1, 1):
        for z in (-D, D): bar((sx * W, 0, z), (sx * W, H + .05, z), .075, C["wood"])
        bar((sx * W, .10, -D - .30), (sx * W, .10, D + .34), .07, C["wood2"]); bar((sx * W, .12, D + .30), (sx * W, .66, D), .05, C["wood2"]); bar((sx * W, .12, -D - .26), (sx * W, .52, -D), .05, C["wood2"])      # its feet and stays
        for y in (.46, 1.5, H): bar((sx * W, y, -D), (sx * W, y, D), .05, C["wood2"])
    for y in (.46, H): [bar((-W - .06, y, z), (W + .06, y, z), .062, C["wood"]) for z in (-D, D)]
    for r in range(ROWS + 1):                                                    # a batten under each row, front and back
        y = Y0 - DY / 2 + r * DY; bar((-W, y, -D + .02), (W, y, -D + .02), .030, C["wood2"], t=.022); bar((-W, y, D - .06), (W, y, D - .06), .026, C["wood2"], t=.020)
    bar((-W, .52, D - .01), (W, H - .05, D - .01), .045, C["wood2"], t=.02); bar((W, .52, D + .015), (-W, H - .05, D + .015), .045, C["wood2"], t=.02)
    for k in range(COLS + 1): x = X0 + (k - .5) * DX; tube([(x, .50, -D - .004), (x, H - .02, -D - .004)], .0022, C["wire"], 4, cap=False)            # the netting
    for r in range(ROWS * 2 + 1): y = Y0 - DY / 2 + r * DY / 2; tube([(-W, y, -D - .007), (W, y, -D - .007)], .0022, C["wire"], 4, cap=False)
    for sx in (-1, 1):                                                           # nails, and rope where the battens cross
        for y in (.46, 1.5, H): tube([(sx * W + .045 * math.cos(a), y + .035 * math.sin(a * .5), -D + .045 * math.sin(a)) for a in np.linspace(0, 6 * math.pi, 40)], .007, C["rope"], 5)
    # the fuses: a cord across each row, all of them down to one tail on the ground in front
    for r in range(ROWS): y = Y0 + r * DY + .044; tube([(X0 - .06 + k * (DX * (COLS - 1) + .12) / 30, y + .006 * math.sin(k * 1.9 + r), -D - .018) for k in range(31)], .0048, C["fuse"], 5)
    for sx in (-1, 1): tube([(sx * 1.262, y, -D - .020 - .006 * math.sin(y * 23)) for y in np.linspace(.50, Y0 + (ROWS - 1) * DY + .05, 24)], .0060, C["fuse"], 5)
    tube([(-1.262 + 2.524 * t, .50 - .10 * math.sin(math.pi * t), -D - .030) for t in np.linspace(0, 1, 21)], .0080, C["fuse"], 6)
    tube([(0, .40, -D - .030), (0, .20, -D - .040), (.02, .06, -D - .09), (.05, .012, -D - .20), (-.02, .012, -D - .34), (.06, .012, -D - .48)], .0095, C["fuse"], 6)
    # the wish, the couplets
    [(box((0, H + .235, z), (2.05, .34, .035), (1, 1, 1), mat="paper", uv=BOARD, both=True), bar((-1.10, H + .42, z), (1.10, H + .42, z), .035, C["gold"]), bar((-1.10, H + .05, z), (1.10, H + .05, z), .03, C["gold"]), [bar((s * .8, H, z * .92), (s * .8, H + .40, z * .92), .04, C["wood2"]) for s in (-1, 1)]) for z in (-D - .02, D + .02)]
    [box((s * W, 1.33, z), (.205, 1.28, .012), (1, 1, 1), mat="paper", uv=u, both=True) for s, z, u in ((-1, -D - .048, LEFT), (1, -D - .048, RIGHT), (1, D + .048, LEFT), (-1, D + .048, RIGHT))]      # a couplet's first line hangs on the right of who reads it, from either side
    # red cloth: two swags along the top from a ball of it, their tails down the sides
    def swag(x0, x1, y, drop, z, deep, f=1):
        def g(u, v):
            a = math.pi * u; hang = drop * math.sin(a) ** .85; fold = math.sin(v * 15 + 1.2 * math.sin(a)) * .017 * (.35 + math.sin(a)); return (x0 + (x1 - x0) * u, y - hang * (.35 + .65 * v) - deep * v * (.25 + .75 * math.sin(a)), z - f * .035 * math.sin(a) * (1 - v * .4) + fold)
        sheet(g, 21, 11, C["red"], shade=lambda u, v: .78 + .22 * math.sin(v * 15 + 1.2 * math.sin(math.pi * u) + .8))
    for f in (1, -1):                                                            # f -1: the same on its back
        z0 = -D * f; swag(-W - .05, 0, H + .03, .13, z0 - .07 * f, .17, f); swag(0, W + .05, H + .03, .13, z0 - .07 * f, .17, f)
        for sx in (-1, 1):
            def tail(u, v, sx=sx): w = .10 + .09 * v; return (sx * (W + .07) + (u - .5) * w * 1.5, H + .06 - .95 * v - .06 * u, z0 + f * (-.075 + math.sin(u * 13 + v * 2) * .020 * (.4 + v) - .02 * v))
            sheet(tail, 11, 9, C["red"], shade=lambda u, v: .76 + .24 * math.sin(u * 13 + v * 2 + .8)); lathe((sx * (W + .06), H + .02, z0 - .08 * f), [(0, .075), (.045, .062), (.072, .02), (.070, -.03), (.04, -.066), (0, -.075)], C["red"], 20, lobes=10, amp=.10)
        lathe((0, H - .035, z0 - .125 * f), [(0, .175), (.06, .166), (.115, .128), (.150, .070), (.162, 0), (.150, -.070), (.115, -.128), (.06, -.166), (0, -.175)], C["red"], 48, lobes=16, amp=.075, tone=[.8, .9, 1, 1.05, 1.05, 1, .92, .82, .7])
        for x, l in ((-.07, .52), (.0, .60), (.07, .50)):
            def ribbon(u, v, x=x, l=l): return (x + (u - .5) * .075 + x * .9 * v + .012 * math.sin(v * 8 + x * 40), H - .18 - l * v, z0 + f * (-.13 + .016 * math.sin(v * 10 + x * 30)))
            sheet(ribbon, 4, 11, C["red"] if x else C["gold"], shade=lambda u, v: .86 + .14 * math.sin(v * 10))
    # lanterns at the ends, a talisman on the back
    for sx in (-1, 1):
        x = sx * (W + .30); bar((sx * (W - .10), H - .02, -D + .02), (x + sx * .06, H + .02, -D + .02), .035, C["wood2"]); tube([(x, H, -D + .02), (x, H - .16, -D + .02)], .005, C["rope"], 5)
        y = H - .36; lathe((x, y, -D + .02), [(.055, .190), (.062, .176), (.115, .150), (.158, .090), (.172, 0), (.158, -.090), (.115, -.150), (.062, -.176), (.055, -.190)], C["glow"], 36, mat="lantern", lobes=12, amp=.035, tone=[.9, .7, .85, 1, 1.05, 1, .85, .7, .9]); [lathe((x, y + s * .195, -D + .02), [(.0, .016), (.060, .014), (.063, 0), (.060, -.014), (0, -.016)], C["gold"], 16) for s in (-1, 1)]
        for k in range(9): a = 2 * math.pi * k / 9; tube([(x + math.cos(a) * .012, y - .21, -D + .02 + math.sin(a) * .012), (x + math.cos(a) * .024, y - .40, -D + .02 + math.sin(a) * .024)], .0045, C["gold"], 4)


def rocket():
    """沖天炮: a paper tube in bright paper, a nose of clay, its fuse at the back, a long splint of bamboo. It flies towards -Z; the tube's middle at 0."""
    def ring(z, r, n=7): return [(r * math.cos(2 * math.pi * k / n), r * math.sin(2 * math.pi * k / n), z) for k in range(n)]
    prof = [(-.150, .002, 0, "black"), (-.108, .0265, 1, "black"), (-.107, .0300, 1, "t"), (-.052, .0300, 1, "t"), (-.051, .0304, 1, "gold"), (-.030, .0304, 1, "gold"), (-.029, .0300, 1, "t"), (.090, .0300, 1, "t"), (.092, .002, 1, "black")]; P, N, F, U, col = [], [], [], [], []
    for i, (z, r, _k, c) in enumerate(prof):
        for p in ring(z, r): P.append(p); n = V(p[0], p[1], -.012 if i < 2 else 0); N.append(n / (np.linalg.norm(n) + 1e-9)); col.append((1, 1, 1) if c == "t" else C[c])
    for i in range(len(prof) - 1):
        for k in range(7): a, b = i * 7 + k, i * 7 + (k + 1) % 7; F += [(a, b, a + 7), (b, b + 7, a + 7)]
    P, N, F, col = np.array(P), np.array(N), np.array(F), np.array(col)
    if (np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]) * N[F[:, 0]]).sum() < 0: F = F[:, ::-1]
    parts.setdefault("rocket", []).append({"P": P, "N": N, "F": F, "C": np.clip(col, 0, 1) ** 2.2, "U": np.c_[(np.array([c[0] == 1 and c[1] == 1 for c in col])).astype(float), np.zeros(len(P))]})      # x 1: takes the paper's colour
    tube([(.0, .0335, -.085), (.0, .0335, .400)], .0044, C["bamboo"], 3, mat="rocket"); tube([(.006, .0, .090), (.010, .012, .112), (.004, .034, .126)], .0036, C["fuse"], 3, mat="rocket", cap=False)


def joined():
    out = []
    for m, l in parts.items():
        o = 0; F = []
        for s in l: F.append(s["F"] + o); o += len(s["P"])
        out.append({k: np.concatenate([s[k] for s in l]) for k in ("P", "N", "C", "U")} | {"F": np.concatenate(F), "material": m})
    return out


if __name__ == "__main__":
    picture(); rack(); r = joined(); print("rack", sum(len(s["F"]) for s in r), "triangles", {s["material"]: len(s["F"]) for s in r}); write_plain(OUT + "/rack.glb", {"rack": r})
    parts.clear(); rocket(); r = joined(); print("rocket", sum(len(s["F"]) for s in r), "triangles"); write_plain(OUT + "/rocket.glb", {"rocket": r})
