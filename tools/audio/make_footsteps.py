#!/usr/bin/env python3
"""WP-172 (was WP-092 stage 2, D-176): footsteps, eight of each of eight surfaces and a heavier landing, to
assets/Audio/Footsteps/<surface>_<0..7>.ogg and <surface>_land.ogg. A step is a recorded shoe (Kenney, CC0: heel, then toe), dulled for its
surface, over what the ground says: grit, a tap, a ringing plate, a hollow board, earth, water, cloth. Quiet on purpose: they are heard ten
thousand times. As loud as the ones they replace (LEVEL); a landing is a little louder than a step.
Seeded. Mono 22.05 kHz, Ogg Vorbis. Usage (from the project root): python3 tools/audio/make_footsteps.py [surfaces]"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from layers import *

SURFACES = ["concrete", "asphalt", "tile", "metal", "wood", "dirt", "water", "carpet"]
LEVEL = {"concrete": -17.6, "asphalt": -16.1, "tile": -18.2, "metal": -13.7, "wood": -15.4, "dirt": -13.6, "water": -11.8, "carpet": -15.8}
LAND = 1.1    # dB over a step
STEP = [("00", .92), ("01", .9), ("02", .95), ("03", .9), ("06", .88), ("07", .86), ("08", .84), ("09", .95)]


def unit(x):
    return x / (np.abs(x).max() + 1e-9)


# --- asphalt: the one the owner chose the style by (2026-12-26) --------------------------------------------------------
def asphalt(r, i):
    n, k = STEP[i]
    s = lp(speed(rec("handling/footstep" + n, length=.26), k), 2400)
    g = speed(rec("hits/sfx100v2_footstep_0%d" % (1 + i % 2), .08, .17, onset=None, fade=.05), r.uniform(.85, 1.15))
    g = bp(g, 900, 5200); g *= np.minimum(1, np.arange(len(g)) / SR / .02); g /= np.abs(g).max()
    st = bp(speed(rec("hits/sfx100v2_stones_0%d" % (1 + i % 3), length=.12), r.uniform(.7, .95)), 1200, 5000); st /= np.abs(st).max()
    d = sat(drop(130, 72, .12, 34), 1.5)
    return mix((s, 0), (d, -9), (g, r.uniform(-7, -4), .004), (shape(st, 18), r.uniform(-15, -10), r.uniform(.01, .05)))


def asphalt_land(r):
    a, b = asphalt(r, 7), asphalt(r, 5)
    d = sat(drop(150, 55, .28, 16), 2.4)
    slide = bp(speed(rec("hits/sfx100v2_footstep_02", .06, .2, onset=None, fade=.08), .62), 700, 4200); slide /= np.abs(slide).max()
    body = shape(lp(speed(rec("hits/bfh1_hit_07", length=.3), .8), 1500), 13)
    x = mix((a, 0), (b, -2, .028), (d, -3), (body, -1, .004), (slide, -6, .03)); return mix((x, 0), (room(r, x, .25, .01, 1500), -19))


# --- the rest --------------------------------------------------------------------------------------------------------
def shoe(r, i, dull, low=-9, f=130):
    """The recorded step and a little weight; and when its toe comes down (s), to put the toe's own layer there."""
    n, k = STEP[i]; x = lp(speed(rec("handling/footstep" + n, length=.26), k * r.uniform(.98, 1.02)), dull)
    m = int(.03 * SR); e = np.abs(x[m:int(.14 * SR)]); toe = (m + int(np.argmax(e))) / SR if e.max() > .2 * np.abs(x).max() else .075
    return mix((x, 0), (sat(drop(f, f * .55, .12, 34), 1.5), low)), toe


def scrape(r, i, lo, hi, k=1.0):
    g = speed(rec("hits/sfx100v2_footstep_0%d" % (1 + i % 2), .08, .17, onset=None, fade=.05), k * r.uniform(.85, 1.15)); g = bp(g, lo, hi); return unit(g * np.minimum(1, np.arange(len(g)) / SR / .02))


def tap(r, freqs, decays, sec=.09):
    t = t_(sec); return unit(sum(np.sin(2 * np.pi * f * t + r.uniform(0, 6)) * np.exp(-t * k) / (1 + .6 * j) for j, (f, k) in enumerate(zip(freqs, decays))) * np.minimum(1, t / .0008) * np.minimum(1, (sec - t) / (.3 * sec)))


def concrete(r, i):
    s, toe = shoe(r, i, 3000); c = shape(bp(speed(rec("hits/bfh1_rock_hit_01"), r.uniform(.5, .62)), 700, 4200), 60)
    x = mix((s, 0), (unit(c), r.uniform(-5, -3)), (scrape(r, i, 1300, 5200), r.uniform(-11, -8), .006), (unit(c), -9, toe)); return mix((x, 0), (room(r, x, .22, .01, 2600), -20))


def tile(r, i):
    s, toe = shoe(r, i, 3600, -11, 140); f = r.uniform(1750, 2150); c = unit(shape(bp(speed(rec("hits/bfh1_rock_hit_01"), r.uniform(.72, .85)), 1100, 6000), 80))
    x = mix((s, 0), (c, r.uniform(0, 2)), (tap(r, (f, f * 1.63), (110, 150)), -8), (c, -5, toe), (tap(r, (f * 1.04, f * 1.7), (120, 160)), -13, toe)); return mix((x, 0), (room(r, x, .38, .014, 3600), -16))


def wood(r, i):
    s, toe = shoe(r, i, 2600, -8, 120); f = r.uniform(150, 195)
    b = speed(rec("hits/sfx100v2_footstep_wood_0%d" % (1 + i % 4), length=.2), r.uniform(.9, 1.05)); k = tap(r, (f, f * 2.1, f * 3.3), (24, 34, 50), .2)
    x = [(s, 0), (unit(b), -4), (k, -5), (tap(r, (f * 1.05, f * 2.2), (30, 45), .15), -10, toe)]
    if i == 5:         # one in eight: the board says something
        x.append((lp(eased(speed(rec("handling/creak%d" % (1 + i % 3), length=.3, onset=.2), .7)), 2600), -26, .05))
    x = mix(*x); return mix((x, 0), (room(r, x, .22, .01, 2000), -18))


def eased(x):
    n = min(len(x) // 3, int(.05 * SR)); x = x.copy(); x[:n] *= np.linspace(0, 1, n); x[-n:] *= np.linspace(1, 0, n); return x


def metal(r, i):
    s, toe = shoe(r, i, 2600, -10); f = r.uniform(215, 275)
    p = shape(lp(speed(rec(["hits/mw_metal_sheet_01", "hits/mw_metal_sheet_05", "hits/mw_metal_sheet_02", "hits/mw_metal_sheet_04"][i % 4], length=.3), r.uniform(.68, .85)), 2900), 15)
    g = tap(r, (f, f * 2.32, f * 3.9, f * 5.6), (13, 17, 24, 36), .4)
    x = mix((s, 0), (unit(p), -5), (g, -7), (tap(r, (f * 1.03, f * 2.4, f * 4), (17, 24, 34), .3), -13, toe)); return mix((x, 0), (room(r, x, .3, .014, 2200), -17))


def carpet(r, i):
    s, toe = shoe(r, i, 620, -6, 105); c = bp(speed(rec("handling/cloth%d" % (1 + i % 4), .05, .16, onset=None), r.uniform(.9, 1.1)), 250, 2200)
    return mix((s, 0), (unit(shape(lp(noise(r, .1), 480), 42)), -6), (unit(eased(c)), -13, .008), (unit(shape(lp(noise(r, .08), 420), 50)), -12, toe))


def crumbs(r, sec, n, lo, hi):
    x = np.zeros(int(sec * SR)); a = (r.beta(1.3, 3, n) * len(x)).astype(int); x[a] = r.exponential(1, n) * r.choice([-1, 1], n); return unit(bp(x, lo, hi))


def dirt(r, i):
    s, toe = shoe(r, i, 1000, -6, 95); st = unit(bp(speed(rec("hits/sfx100v2_stones_0%d" % (1 + i % 3), length=.16), r.uniform(.45, .6)), 500, 3600))
    return mix((s, 0), (scrape(r, i, 450, 3800, .72), r.uniform(-4, -2), .004), (crumbs(r, .17, 110, 700, 5200), -7, .003), (shape(st, 14), r.uniform(-13, -9), .015), (crumbs(r, .09, 40, 900, 5200), -13, toe))


def drips(r, sec, n):
    out = np.zeros(int(sec * SR))
    for _ in range(n):
        l = r.uniform(.012, .04); t = t_(l); f = r.uniform(500, 1500); b = np.sin(2 * np.pi * (f * t + f * r.uniform(3, 9) * t * t)) * np.exp(-t * r.uniform(60, 120)) * np.minimum(1, t * 900)
        a = int(r.uniform(.03, sec - .05) * SR); out[a:a + len(b)] += b * r.uniform(.2, 1)
    return unit(out)


def water(r, i):
    s, toe = shoe(r, i, 800, -8, 95); w = rec("hits/sfx100v2_footstep_wet_0%d" % (1 + i % 3), length=.36, onset=.12); w = unit(bp(speed(w, r.uniform(.78, .98)), 260, 7000))
    sl = bp(noise(r, .26), 350, 3200) * np.minimum(1, t_(.26) / .008) * np.exp(-t_(.26) * r.uniform(15, 20))
    x = mix((w, 0), (s, -4), (unit(sl), -5), (drips(r, .34, 9), -14, .03), (unit(shape(bp(noise(r, .12), 600, 4000), 34)), -13, toe)); return mix((x, 0), (room(r, x, .25, .012, 3000), -20))


GROUND = {"concrete": concrete, "asphalt": asphalt, "tile": tile, "metal": metal, "wood": wood, "dirt": dirt, "water": water, "carpet": carpet}


def land(name, r):
    """Both feet and the weight that comes down on them, then the ground's own answer."""
    a, b = GROUND[name](r, 7), GROUND[name](r, 5); dull = {"carpet": 700, "dirt": 1100, "water": 1100}.get(name, 1600)
    d = sat(drop(150, 55, .28, 16), 2.4); body = shape(lp(speed(rec("hits/bfh1_hit_07", length=.3), .8), dull), 13); x = [(a, 0), (b, -2, .028), (d, -4), (body, -2, .004)]
    if name == "metal":
        f = 176; x += [(tap(r, (f, f * 2.3, f * 3.7, f * 5.9), (7, 10, 15, 24), .7), -3), (shape(lp(speed(rec("hits/mw_metal_slam_01", length=.5), .8), 3000), 9), -4)]
    if name == "wood":
        x += [(shape(sat(speed(rec("hits/bfh1_wood_hit_02", length=.28), .85), 1.6), 12), -2, .006), (lp(eased(speed(rec("handling/creak2", .45, .3, onset=None), .7)), 2400), -17, .09)]
    if name in ("concrete", "tile"):
        x.append((scrape(r, 1, 900, 4600, .62), -9, .03))
    if name == "dirt":
        x += [(scrape(r, 1, 400, 3400, .5), -2, .02), (crumbs(r, .32, 190, 600, 5000), -5, .02)]
    if name == "water":
        s = .5; x += [(unit(bp(noise(r, s), 300, 4200) * np.minimum(1, t_(s) / .012) * np.exp(-t_(s) * 8)), 0, .004), (drips(r, .55, 22), -9, .08), (unit(bp(speed(rec("hits/sfx100v2_footstep_wet_02", .05, .3, onset=None), .62), 200, 5000)), -2, .01)]
    if name == "carpet":
        x.append((unit(eased(bp(speed(rec("handling/cloth1", .08, .25, onset=None), .85), 200, 2000))), -11, .02))
    x = mix(*x); return mix((x, 0), (room(r, x, .3, .012, {"tile": 3000, "metal": 2400}.get(name, 1600)), -17))


if __name__ == "__main__":
    n = 0
    for k, s in enumerate(SURFACES):
        if sys.argv[1:] and s not in sys.argv[1:]:
            continue
        base = 17260 if s == "asphalt" else 17800 + 20 * k
        for i in range(8):
            make("Footsteps/%s_%d" % (s, i), lambda: GROUND[s](np.random.default_rng(base + i), i), LEVEL[s])
        make("Footsteps/%s_land" % s, lambda: asphalt_land(np.random.default_rng(17270)) if s == "asphalt" else land(s, np.random.default_rng(base + 10)), -15.0 if s == "asphalt" else LEVEL[s] + LAND, most=12)
        n += 9
    print("%d files" % n)
