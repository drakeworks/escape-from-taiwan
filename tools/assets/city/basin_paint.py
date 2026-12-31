"""WP-232: the ground of the basin round the tower as one picture (assets/street/city/basin_ground.webp, 3 m to a point, alpha 0 where there is water), from
basin_plan.py's plan and basin_rows.gd's houses (/tmp/basin). Drawn at twice the size. Original."""
import json, math, os, sys
import cv2, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from basin_plan import *
X0, Z0, SIDE, PX = -6944.0, -6744.0, 12288.0, 8192; S = PX / SIDE
P = json.load(open("/tmp/basin/plan.json")); rng = np.random.default_rng(5)
I = np.zeros((PX, PX, 3), np.uint8); W = np.full((PX, PX), 255, np.uint8)
pt = lambda x, z: (int(round((x - X0) * S * 16)), int(round((z - Z0) * S * 16)))
C = lambda r, g, b: (int(b * 255), int(g * 255), int(r * 255))
def rect(img, x0, z0, x1, z1, c): cv2.rectangle(img, tuple(v // 16 for v in pt(x0, z0)), tuple(v // 16 - 1 for v in pt(x1, z1)), c, -1)
def line(img, pts, wide, c): cv2.polylines(img, [np.array([pt(*p) for p in pts], np.int32)], False, c, max(int(round(wide * S)), 1), cv2.LINE_AA, 4)
def blob(img, x, z, r, c): cv2.circle(img, pt(x, z), max(int(r * S * 16), 8), c, -1, cv2.LINE_AA, 4)
def soft(size, seed, lo, hi):
    g = np.random.default_rng(seed).random((max(int(SIDE / size), 2),) * 2).astype(np.float32); return lo + (hi - lo) * cv2.resize(g, (PX, PX), interpolation=cv2.INTER_CUBIC)
GREENS = [C(.20, .29, .13), C(.16, .25, .11), C(.24, .33, .15), C(.18, .27, .14)]
def trees(x0, z0, x1, z1, n, r=(3.0, 6.5)):
    for _ in range(int(n)): x, z, q = rng.uniform(x0, x1), rng.uniform(z0, z1), rng.uniform(*r); blob(I, x + 1.6, z + 1.6, q, C(.12, .16, .08)); blob(I, x, z, q, GREENS[rng.integers(4)])
def park(x0, z0, x1, z1, pond=False):
    rect(I, x0, z0, x1, z1, C(.33, .38, .20)); w, d = x1 - x0, z1 - z0
    for _ in range(max(int(w * d / 14000), 1)): line(I, [(x0 + rng.uniform(0, w), z0), (x0 + rng.uniform(.2, .8) * w, z0 + rng.uniform(.3, .7) * d), (x0 + rng.uniform(0, w), z1)], 4, C(.60, .56, .48))
    trees(x0 + 4, z0 + 4, x1 - 4, z1 - 4, w * d / 95, (3.5, 7.5))
    if pond:
        cx, cz = x0 + w * .55, z0 + d * .7; cv2.ellipse(I, (pt(cx, cz), (int(w * .30 * S * 16), int(d * .16 * S * 16)), 20), C(.24, .31, .26), -1, cv2.LINE_AA) if False else cv2.ellipse(I, tuple(v // 16 for v in pt(cx, cz)), (int(w * .17 * S), int(d * .10 * S)), 20, 0, 360, C(.24, .31, .26), -1, cv2.LINE_AA); cv2.ellipse(W, tuple(v // 16 for v in pt(cx, cz)), (int(w * .165 * S), int(d * .097 * S)), 20, 0, 360, 0, -1, cv2.LINE_AA)
I[:] = C(.34, .335, .32)
for b in P["blocks"]: rect(I, *b, C(.50, .47, .43)); rect(I, b[0] + 3, b[1] + 3, b[2] - 3, b[3] - 3, C(.33, .325, .31))
for b in P["blocks"]:                                                # yards, trees and parked cars in the lanes
    n = (b[2] - b[0]) * (b[3] - b[1]) / 900
    trees(b[0] + 5, b[1] + 5, b[2] - 5, b[3] - 5, n * .55, (1.8, 4.0))
    for _ in range(int(n * .7)): x, z = rng.uniform(b[0] + 5, b[2] - 8), rng.uniform(b[1] + 5, b[3] - 5); rect(I, x, z, x + 4.4, z + 1.9, [C(.78, .78, .77), C(.55, .56, .57), C(.12, .12, .13), C(.75, .60, .14), C(.5, .1, .08)][rng.integers(5)])
ROOFS = [C(.50, .49, .47), C(.43, .42, .41), C(.55, .53, .50), C(.40, .19, .14), C(.22, .34, .28), C(.31, .39, .49), C(.35, .34, .33)]
for b in P["blocks"]:                                                # roofs only, where there are no houses
    if math.hypot((b[0] + b[2]) / 2, (b[1] + b[3]) / 2) <= P["R"] or b[2] < X0 or b[0] > X0 + SIDE or b[3] < Z0 or b[1] > Z0 + SIDE: continue
    z = b[1] + 4
    while z + 13 < b[3]:
        x = b[0] + 4
        while x + 12 < b[2]: w = rng.uniform(12, 30); rect(I, x, z, min(x + w, b[2] - 4), z + 13, ROOFS[min(int(rng.exponential(1.6)), 6)]); rect(I, x, z + 13, min(x + w, b[2] - 4), z + 16, C(.15, .15, .15)); x += w + (6 if rng.random() < .2 else .6)
        z += 19 if rng.random() < .5 else 15
# the rivers
for l, water, bed in RIVERS: line(I, l, bed * 2 + 34, C(.55, .54, .51)); line(I, l, bed * 2 + 18, C(.36, .42, .22))
for l, water, bed in RIVERS:
    pts = np.array(l, float)
    for a, b in zip(pts, pts[1:]):
        d = b - a; ln = np.hypot(*d); d /= ln; q = np.array([-d[1], d[0]])
        for t in np.arange(20, ln, 34):
            for s in (-1, 1):
                c = a + d * t + q * s * rng.uniform(water + 12, bed - 6)
                if rng.random() < .55: trees(c[0] - 9, c[1] - 9, c[0] + 9, c[1] + 9, 3)
                elif rng.random() < .10: blob(I, c[0], c[1], 24, C(.50, .40, .27)); blob(I, c[0] + d[0] * 9, c[1] + d[1] * 9, 21, C(.34, .44, .21))
    off = [tuple(p) for p in l]; line(I, off, water * 2 + 10, C(.45, .42, .34)); line(I, off, water * 2, C(.25, .30, .26)); line(W, off, water * 2 - 2, 0)
# parks, schools, the airport, the squares
for q in P["greens"]: park(*q)
for k, q in PARKS.items():
    if k != "memorial": park(*q, pond=k in ("daan", "expo"))
for x0, z0, x1, z1 in P["schools"]:
    rect(I, x0, z0, x1, z1, C(.47, .45, .41)); cx, cz = x0 + 58, z0 + 60
    for r, c in ((36, C(.52, .24, .17)), (26, C(.30, .42, .20))): line(I, [(cx - 14, cz), (cx + 14, cz)], r * 2, c)
    for a in np.arange(27, 36, 2.4): cv2.ellipse(I, tuple(v // 16 for v in pt(cx, cz)), (int((a + 14) * S), int(a * S)), 0, 0, 360, C(.66, .50, .44), 1, cv2.LINE_AA)
    for a, b, w, d in ((112, 6, 42, 15), (112, 50, 42, 15), (112, 98, 42, 15), (140, 6, 14, 107)): rect(I, x0 + a + 3, z0 + b + 3, x0 + a + w + 5, z0 + b + d + 5, C(.18, .18, .18)); rect(I, x0 + a, z0 + b, x0 + a + w, z0 + b + d, C(.62, .61, .58))
    for k in range(3): rect(I, x0 + 112 + k * 9, z0 + 72, x0 + 112 + k * 9 + 7.5, z0 + 86, C(.24, .42, .36))
    trees(x0, z0, x1, z0 + 5, 14); trees(x0, z1 - 5, x1, z1, 14); trees(x0, z0, x0 + 5, z1, 10)
ax0, az0, ax1, az1 = AIRPORT; rect(I, ax0, az0, ax1, az1, C(.38, .42, .25)); rw = -4003
for z, w, c in ((rw, 60, C(.27, .27, .28)), (rw + 190, 26, C(.40, .40, .39))): rect(I, ax0 + 60, z - w / 2, ax1 - 50, z + w / 2, c)
rect(I, -2450, rw + 330, -420, az1 - 40, C(.56, .55, .52)); [line(I, [(x, rw), (x, rw + 340)], 24, C(.40, .40, .39)) for x in (-2380, -1900, -1400, -900, -500)]
for x in np.arange(ax0 + 260, ax1 - 220, 60): rect(I, x, rw - .8, x + 32, rw + .8, C(.85, .85, .83))
for s in (0, 1):
    e = ax0 + 80 if not s else ax1 - 110
    for k in range(10): rect(I, e, rw - 26 + k * 5.4, e + 40, rw - 23 + k * 5.4, C(.85, .85, .83))
for k in range(11):                                                  # aeroplanes on the apron
    x, z = -1650 + k * 95, rw + 420 + 18 * (k % 2); line(I, [(x, z - 20), (x, z + 18)], 4.6, C(.90, .90, .90)); line(I, [(x - 18, z + 5), (x, z - 5), (x + 18, z + 5)], 4.2, C(.80, .81, .82)); line(I, [(x - 6, z + 18), (x + 6, z + 18)], 3, C(.75, .20, .16) if k % 3 == 0 else C(.20, .32, .50))
x0, z0, x1, z1 = CLEAR["dome"]; rect(I, x0, z0, x1, z1, C(.50, .48, .45)); [rect(I, u, z0, u + 1.6, z1, C(.42, .41, .39)) for u in np.arange(x0 + 12, x1, 24)]; [rect(I, x0, u, x1, u + 1.6, C(.42, .41, .39)) for u in np.arange(z0 + 12, z1, 24)]; trees(x0 + 20, z1 - 60, x1 - 20, z1 - 18, 130); trees(x0, z0, x1, z0 + 16, 60); trees(x0, z1 - 14, x1, z1, 60); trees(x0, z0, x0 + 14, z1, 40)
x0, z0, x1, z1 = CLEAR["hall"]; rect(I, x0, z0, x1, z1, C(.66, .64, .59)); park(x0 + 150, z0, x1, z0 + 100); park(x0 + 150, z1 - 100, x1, z1); park(-4380, -262, -4240, -200); park(-4380, -140, -4240, -78); rect(I, x0, -188, -4200, -152, C(.78, .76, .71))
x0, z0, x1, z1 = CLEAR["station"]; rect(I, x0, z0, x1, z1, C(.62, .58, .53)); rect(I, -5070, -1350, -4930, -1270, C(.45, .26, .17))
# the roads: pavement, trees, asphalt, lines
for lift in (0, 1):
    for name, way, at, wide, a, b, tree, up in ROADS:
        L = (lambda o, u0, u1: [(at + o, u0), (at + o, u1)]) if way == "z" else (lambda o, u0, u1: [(u0, at + o), (u1, at + o)])
        if not lift:
            line(I, L(0, a, b), wide + 9, C(.56, .48, .42)); line(I, L(0, a, b), wide, C(.31, .31, .315))
            for o in np.arange(-wide / 2 + 3.4, wide / 2 - 3, 3.4): line(I, L(o, a, b), .7, C(.40, .40, .40))
            line(I, L(0, a, b), .7, C(.44, .38, .22))
            rows = [-(wide / 2 + 2.5), wide / 2 + 2.5] + ([-7, 0, 7] if tree else []) + ([-wide / 2 + 9, wide / 2 - 9] if wide > 60 else [])
            if tree: line(I, L(0, a, b), 20, C(.32, .37, .19))
            for o in rows:
                for u in np.arange(a, b, 9.5):
                    if rng.random() < .8: x, z = L(o, u + rng.uniform(-1.5, 1.5), 0)[0]; q = rng.uniform(3.4, 5.6); blob(I, x + 1.8, z + 1.8, q, C(.14, .17, .10)); blob(I, x, z, q, GREENS[rng.integers(4)])
            for u in np.arange(a + 4, b - 8, 11):               # cars left where they stopped
                if rng.random() < .55:
                    o = rng.uniform(-wide / 2 + 3, wide / 2 - 3); x, z = L(o, u, 0)[0]; c = [C(.80, .80, .79), C(.55, .56, .57), C(.12, .12, .13), C(.82, .64, .14), C(.55, .10, .08), C(.20, .28, .42)][rng.integers(6)]; dx, dz = (2.0, 4.8) if way == "z" else (4.8, 2.0); rect(I, x, z, x + dx, z + dz, c)
        elif up:
            line(I, [(x + 7, z + 7) for x, z in L(0, a, b)], 23, C(.16, .16, .16)); line(I, L(0, a, b), 22, C(.60, .59, .56)); line(I, L(0, a, b), 19, C(.36, .36, .365)); line(I, L(0, a, b), 1.2, C(.62, .61, .58))
for (l, water, bed), side in ((RIVERS[0], 1), (RIVERS[0], -1), (RIVERS[1], 1)):         # the expressways on their piers along the banks
    p = np.array(l, float); n = []
    for i in range(len(p)): d = p[min(i + 1, len(p) - 1)] - p[max(i - 1, 0)]; d /= np.hypot(*d); n.append(p[i] + np.array([-d[1], d[0]]) * side * (bed + 12))
    line(I, [(q[0] + 7, q[1] + 7) for q in n], 20, C(.17, .17, .17)); line(I, [tuple(q) for q in n], 19, C(.60, .59, .56)); line(I, [tuple(q) for q in n], 16, C(.37, .37, .375))
for name, way, at, wide, a, b, tree, up in ROADS:                    # and the bridges, over the water
    if way == "z" and a < -4300: line(I, [(at, -5400), (at, -4300)], 24, C(.58, .57, .54)); line(I, [(at, -5400), (at, -4300)], 19, C(.34, .34, .345)); line(W, [(at, -5400), (at, -4300)], 24, 255)
for x, z0, z1 in ((760, -2900, -1800), (2300, -2700, -1700), (1500, -2500, -1700)): line(I, [(x, z0), (x, z1)], 24, C(.58, .57, .54)); line(I, [(x, z0), (x, z1)], 19, C(.34, .34, .345)); line(W, [(x, z0), (x, z1)], 24, 255)
for z in (-3000, -2050, -1150, 75, 1400): line(I, [(-7200, z), (-5500, z)], 24, C(.58, .57, .54)); line(I, [(-7200, z), (-5500, z)], 19, C(.34, .34, .345)); line(W, [(-7200, z), (-5500, z)], 24, 255)
# the houses' own shade on the ground
R = np.fromfile("/tmp/basin/rects.f32", "<f4").reshape(-1, 5); M = np.zeros((PX, PX), np.float32)
for x, z, w, d, h in R.tolist(): a = tuple(v // 16 for v in pt(x, z)); b = tuple(v // 16 for v in pt(x + w, z + d)); cv2.rectangle(M, a, b, float(min(.35 + h / 45, .95)), -1)
A = 1 - .62 * cv2.GaussianBlur(M, (0, 0), 5.0 * S); F = I.astype(np.float32) * A[..., None]
F *= (soft(700, 1, .90, 1.10) * soft(160, 2, .92, 1.08) * soft(14, 3, .93, 1.07))[..., None]
F = cv2.resize(np.clip(F, 0, 255), (4096, 4096), interpolation=cv2.INTER_AREA); w = cv2.resize(W, (4096, 4096), interpolation=cv2.INTER_AREA); out = np.dstack([F.astype(np.uint8), w])
cv2.imwrite("/tmp/basin/ground_view.jpg", cv2.resize(out[..., :3], (1600, 1600), interpolation=cv2.INTER_AREA)); from PIL import Image; Image.fromarray(cv2.cvtColor(out, cv2.COLOR_BGRA2RGBA)).save(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../assets/street/city/basin_ground.webp"), quality=84, method=6, exact=True); print("ok")
