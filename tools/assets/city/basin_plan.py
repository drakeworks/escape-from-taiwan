"""WP-232: Taipei round the tower, as it is seen from its top: where the roads, rivers, hills, parks and big buildings are, out to the mountains that ring the basin.
Metres from the tower, x east, z south; the bigger things at their published places (roads, rivers, parks, airport, hills), what is between them laid out like the
city that can be walked. Writes /tmp/basin/plan.json (blocks, what stays clear, landmarks) and height.f32 / far.f32 (the hills), read by basin_rows.gd and basin_paint.py."""
import json, math, os
import numpy as np
OUT = "/tmp/basin"; os.makedirs(OUT, exist_ok=True)
CORE = 700.0                                   # the city that can be walked: a square to this from the tower
# roads: name, along x or z, where, how wide, from, to, trees down its middle, raised
ROADS = [
    ("Keelung", "z", -520, 40, -850, 1500, 0, 0), ("Shifu", "z", -205, 28, -850, 700, 0, 0), ("Songzhi", "z", 80, 28, -850, 760, 0, 0), ("Songren", "z", 315, 28, -1230, 900, 0, 0),
    ("Guangfu", "z", -905, 32, -2500, 870, 0, 0), ("Dunhua", "z", -1600, 74, -3300, 1500, 1, 0), ("Fuxing", "z", -2120, 34, -3300, 1500, 0, 1), ("Jianguo", "z", -2630, 52, -4700, 1900, 0, 1),
    ("Xinsheng", "z", -3180, 40, -4400, 2300, 0, 0), ("Songjiang", "z", -3680, 32, -4700, 1100, 0, 0), ("Zhongshan", "z", -4640, 46, -4700, 900, 1, 0), ("Chongqing", "z", -5150, 26, -4900, 1300, 0, 0),
    ("Zhonghua", "z", -5560, 52, -2900, 500, 0, 0), ("Songshan", "z", 760, 26, -1850, -850, 0, 0), ("Hulin", "z", 1160, 22, -1750, -250, 0, 0), ("Fude", "z", 1650, 22, -1800, -500, 0, 0),
    ("Chenggong", "z", 2300, 30, -4300, -850, 0, 0), ("Kunyang", "z", 2950, 24, -2200, -850, 0, 0), ("Yanjiu", "z", 3750, 30, -2100, -200, 0, 0), ("Neihu", "z", 1500, 28, -4700, -2500, 0, 0),
    ("Xinyi", "x", 75, 40, -5150, 720, 0, 0), ("Renai", "x", -400, 66, -5150, -700, 1, 0), ("Zhongxiao", "x", -850, 42, -5560, 4700, 0, 0), ("Civic", "x", -1230, 44, -5560, 2300, 0, 1),
    ("Bade", "x", -1600, 28, -3680, 1650, 0, 0), ("Nanjing", "x", -2080, 42, -5560, 900, 0, 0), ("Minsheng", "x", -2520, 36, -5560, 620, 1, 0), ("Minquan", "x", -3020, 36, -5700, 500, 0, 0),
    ("Heping", "x", 870, 38, -5600, 620, 0, 0), ("Xinhai", "x", 1340, 34, -3700, -900, 0, 0), ("Neihu Rd", "x", -3250, 30, 900, 3700, 0, 0), ("Ruiguang", "x", -4050, 24, 700, 3100, 0, 0), ("Minzu", "x", -4420, 30, -5700, -2700, 0, 0),
]
KEELUNG = [(6400, -1500), (5200, -2300), (4300, -2150), (3300, -2500), (2500, -2250), (1900, -2050), (1230, -2120), (790, -2600), (830, -3300), (640, -4000), (180, -4560), (-400, -4780), (-1000, -4880), (-1700, -5080), (-3000, -5080), (-4300, -5000), (-5500, -5650), (-6900, -7700), (-9500, -9300)]
XINDIAN = [(-1700, 5400), (-2900, 4300), (-3300, 3500), (-4300, 2650), (-5300, 1500), (-6300, 900), (-7300, 0), (-6700, -1300), (-6450, -2300), (-6500, -3300), (-6350, -4600), (-6500, -5900), (-8000, -7500), (-10500, -9600), (-13500, -12500)]
def curve(p):
    """The line through these points without corners."""
    out = []
    for i in range(len(p) - 1):
        a, b, c, d = (np.array(p[min(max(j, 0), len(p) - 1)], float) for j in (i - 1, i, i + 1, i + 2))
        for t in np.linspace(0, 1, 8, endpoint=False): out.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)))
    return out + [tuple(map(float, p[-1]))]
RIVERS = [(curve(KEELUNG), 62.0, 130.0), (curve(XINDIAN), 170.0, 290.0)]                 # line, half its water, half its bed with the grass
# x0, z0, x1, z1
PARKS = {"daan": (-3150, 110, -2670, 700), "memorial": (-4590, -370, -4080, 40), "expo": (-4600, -4390, -3720, -3080), "youth": (-5000, 950, -4640, 1380), "songshan": (-1560, -1200, -1330, -900), "rice": (-720, 900, -540, 1100)}
AIRPORT = (-2560, -4330, 60, -3080)
DOME = (-470, -1040, 118.0)                    # x, z, half its width
CLEAR = {"dome": (-700, -1206, -222, -874), "airport": AIRPORT, "station": (-5130, -1500, -4760, -1255), "hall": (-4600, -376, -4060, 52)}
LANDMARKS = [("station_tower", -4960, -1386, 244), ("twin", -1490, 700, 165), ("twin", -1440, 760, 165), ("office", -2230, -2010, 130), ("office", -1700, -2150, 125), ("office", -3240, -2010, 120), ("office", -4260, -1150, 130), ("office", -1525, -480, 135), ("office", -1700, 10, 128),
             ("office", 2480, -1000, 140), ("office", 2650, -1010, 160), ("office", 3080, -960, 138), ("office", -2700, 140, 120), ("office", -5080, -1720, 150), ("office", -4000, -2160, 115), ("office", -980, -930, 118), ("office", 1240, -3180, 95), ("office", 1720, -3330, 100), ("office", 2060, -3180, 90)]
# hills: x, z, how far it reaches, how high
HILLS = [(1160, 700, 400, 183), (1500, 1050, 470, 240), (1900, 650, 560, 330), (1650, 1600, 760, 370), (2650, 950, 800, 350), (3300, 1500, 1000, 330), (4300, 700, 1100, 300), (2700, 2100, 900, 330), (900, 1650, 620, 170), (200, 1820, 560, 130), (-560, 1740, 520, 110), (-1050, 2060, 480, 120), (-1500, 2500, 520, 130), (-2450, 2650, 420, 128), (-150, 2450, 600, 150),
         (500, 4900, 1300, 330), (2000, 4700, 1500, 450), (3600, 4300, 1700, 520), (5200, 2900, 1700, 430), (-600, 5700, 1200, 300), (-3700, 6000, 1300, 230), (-6200, 5200, 1500, 210), (-8200, 4300, 1300, 170),
         (-3680, -5700, 560, 150), (-2700, -6000, 620, 170), (-1500, -6100, 760, 190), (-300, -5700, 640, 170), (600, -5600, 700, 210), (1800, -5700, 1000, 330), (3200, -5200, 1100, 360), (4600, -4200, 1200, 340), (5900, -3500, 1400, 420), (6400, 200, 1700, 400), (7600, 1700, 2200, 520),
         (-4400, -8800, 1600, 330), (-1900, -9800, 2300, 620), (400, -9000, 2100, 540), (3000, -8700, 2400, 600), (-2600, -13500, 4200, 1080), (300, -13800, 3800, 930), (-6000, -13000, 3400, 760), (6200, -8500, 3400, 620), (9500, -5000, 3600, 600), (10500, 0, 3800, 620), (10500, 5500, 4200, 700), (6500, 7500, 3800, 720), (2500, 8800, 3400, 700), (-1500, 9600, 3000, 540), (-5500, 10000, 3200, 520), (-9500, 8800, 3400, 460), (-13000, 6500, 3600, 420),
         (-13500, -11500, 3000, 616), (-14000, -3500, 3200, 240), (-14500, 1500, 3400, 250), (-13800, -7000, 2500, 230)]


def noise(x, z, size, seed):
    """Soft noise, -1..1."""
    r = np.random.default_rng(seed); g = r.uniform(-1, 1, (256, 256)); u = x / size; v = z / size; i = np.floor(u).astype(int); j = np.floor(v).astype(int); f = u - i; h = v - j; f = f * f * (3 - 2 * f); h = h * h * (3 - 2 * h); G = lambda a, b: g[a & 255, b & 255]
    return (G(i, j) * (1 - f) + G(i + 1, j) * f) * (1 - h) + (G(i, j + 1) * (1 - f) + G(i + 1, j + 1) * f) * h


def away(x, z, line):
    """How far each point is from a line of points."""
    d = np.full(np.broadcast(x, z).shape, 1e9)
    for (ax, az), (bx, bz) in zip(line, line[1:]):
        ex, ez = bx - ax, bz - az; t = np.clip(((x - ax) * ex + (z - az) * ez) / (ex * ex + ez * ez), 0, 1); d = np.minimum(d, np.hypot(x - ax - t * ex, z - az - t * ez))
    return d


def height(x, z):
    """The hills (m); 0 in the basin."""
    x = np.asarray(x, float); z = np.asarray(z, float); wx = x + noise(x, z, 520, 3) * 90 + noise(x, z, 210, 4) * 35; wz = z + noise(x, z, 520, 5) * 90 + noise(x, z, 210, 6) * 35; h = np.zeros(np.broadcast(x, z).shape)
    for i, (cx, cz, r, top) in enumerate(HILLS):
        d = np.hypot(wx - cx, wz - cz) / r; a = np.arctan2(wz - cz, wx - cx); k = 5 + i % 4; spur = 1.0 + .16 * np.cos(a * k + i * 1.7) + .08 * np.cos(a * (k * 2 + 1) + i); b = np.clip(1 - d / spur, 0, 1); b = b * b * (3 - 2 * b); h = np.maximum(h, b * top) + np.minimum(h, b * top) * .22
    ridge = (1 - np.abs(noise(x, z, 330, 7))) * .5 + (1 - np.abs(noise(x, z, 150, 8))) * .3 + (1 - np.abs(noise(x, z, 70, 9))) * .2; h = h * (.74 + .42 * ridge)
    for line, water, bed in RIVERS: h *= np.clip((away(x, z, line) - bed) / 260, 0, 1)
    flat = np.maximum(np.abs(x), np.abs(z)) - CORE; h *= np.clip((flat - 40) / 160, 0, 1); ax0, az0, ax1, az1 = AIRPORT; q = np.maximum(np.maximum(ax0 - x, x - ax1), np.maximum(az0 - z, z - az1)); h *= np.clip(q / 260, 0, 1)
    return np.where(h < 3.0, 0.0, h - 3.0)


def main():
    R = 6200.0; ALL = 9200.0
    blocks = []
    # the ground between the roads: cut by every road that reaches there
    cells = [(-ALL, -ALL, ALL, ALL)]
    for name, way, at, wide, a, b, trees, up in sorted(ROADS, key=lambda r: -abs(r[5] - r[4])):
        out = []
        for x0, z0, x1, z1 in cells:
            u0, u1, c0, c1 = (z0, z1, x0, x1) if way == "z" else (x0, x1, z0, z1)
            if at - wide / 2 <= c0 or at + wide / 2 >= c1 or min(u1, b) - max(u0, a) < 60: out.append((x0, z0, x1, z1)); continue
            parts = [(u0, a, False), (max(u0, a), min(u1, b), True), (b, u1, False)]
            for p, q, cut in parts:
                p = max(p, u0); q = min(q, u1)
                if q - p < 1: continue
                for lo, hi in (((c0, at - wide / 2), (at + wide / 2, c1)) if cut else ((c0, c1),)): out.append((lo, p, hi, q) if way == "z" else (p, lo, q, hi))
        cells = out
    rng = np.random.default_rng(11); schools = []; greens = []
    for x0, z0, x1, z1 in cells:
        # lots of ground no road is known in: streets of the usual size
        nx = max(round((x1 - x0) / 330), 1); nz = max(round((z1 - z0) / 260), 1)
        for i in range(nx):
            for j in range(nz):
                a = [x0 + (x1 - x0) * i / nx, z0 + (z1 - z0) * j / nz, x0 + (x1 - x0) * (i + 1) / nx, z0 + (z1 - z0) * (j + 1) / nz]; pad = 6.5
                if i: a[0] += pad
                if j: a[1] += pad
                if i < nx - 1: a[2] -= pad
                if j < nz - 1: a[3] -= pad
                if a[2] - a[0] < 34 or a[3] - a[1] < 34: continue
                if a[0] >= -CORE - 1 and a[2] <= CORE + 1 and a[1] >= -CORE - 1 and a[3] <= CORE + 1: continue
                cx, cz = (a[0] + a[2]) / 2, (a[1] + a[3]) / 2; gx, gz = np.meshgrid(np.linspace(a[0], a[2], 9), np.linspace(a[1], a[3], 9)); h = height(gx, gz)
                if (h > 4).mean() > .92 or math.hypot(cx, cz) > ALL: continue
                near = min(float((away(gx, gz, l) - bed).max()) for l, w, bed in RIVERS)
                if near < 0: continue
                big = min(a[2] - a[0], a[3] - a[1]) > 190; r = rng.random()
                if big and r < .16 and h.max() < 4: sx = rng.uniform(a[0] + 12, a[2] - 172); sz = rng.uniform(a[1] + 12, a[3] - 132); schools.append([sx, sz, sx + 160, sz + 120])
                elif big and r < .38 and h.max() < 4: w = rng.uniform(60, 120); d = rng.uniform(50, 90); sx = rng.uniform(a[0] + 10, a[2] - w - 10); sz = rng.uniform(a[1] + 10, a[3] - d - 10); greens.append([sx, sz, sx + w, sz + d])
                blocks.append([round(v, 1) for v in a])
    def meets(p, q): return p[0] < q[2] and p[2] > q[0] and p[1] < q[3] and p[3] > q[1]
    dry = lambda s: min(float(away(np.array([s[0], s[2], s[0], s[2], (s[0] + s[2]) / 2]), np.array([s[1], s[1], s[3], s[3], (s[1] + s[3]) / 2]), l).min()) - bed for l, w, bed in RIVERS) > 10
    schools = [s for s in schools if dry(s)]; greens = [s for s in greens if dry(s)]; fixed = list(CLEAR.values()) + list(PARKS.values()); schools = [s for s in schools if not any(meets(s, f) for f in fixed)]; greens = [s for s in greens if not any(meets(s, f) for f in fixed)]
    STEP = 96.0; N = 132; org = -N * STEP / 2; g = org + np.arange(N + 1) * STEP; gx, gz = np.meshgrid(g, g); height(gx, gz).astype("<f4").tofile(OUT + "/height.f32")
    FSTEP = 256.0; FN = 128; forg = -FN * FSTEP / 2; f = forg + np.arange(FN + 1) * FSTEP; fx, fz = np.meshgrid(f, f); height(fx, fz).astype("<f4").tofile(OUT + "/far.f32")
    # what a row of houses may not stand on: a raster of hills and rivers, 24 m a square
    s = 24.0; n = int(2 * R / s); q = -R + (np.arange(n) + .5) * s; mx, mz = np.meshgrid(q, q); bad = height(mx, mz) > 5.0
    for l, w, bed in RIVERS: bad |= away(mx, mz, l) < bed + 12
    bad.astype(np.uint8).tofile(OUT + "/bad.u8")
    json.dump({"blocks": blocks, "keep": [list(v) for v in fixed] + schools + greens + [[-CORE - 6, -CORE - 6, CORE + 6, CORE + 6]] + [[l[1] - 34, l[2] - 34, l[1] + 34, l[2] + 34] for l in LANDMARKS], "schools": schools, "greens": greens, "roads": ROADS, "landmarks": LANDMARKS, "dome": DOME, "R": R,
               "bad": [s, n], "height": [STEP, N], "far": [FSTEP, FN]}, open(OUT + "/plan.json", "w")); print(len(blocks), "blocks", len(schools), "schools", len(greens), "greens")


if __name__ == "__main__": main()
