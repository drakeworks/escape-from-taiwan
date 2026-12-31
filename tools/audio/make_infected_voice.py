#!/usr/bin/env python3
"""WP-172 (was WP-092 stage 3, D-177): the infected's voices, from recordings (assets/open/sounds/infected, CC0: artisticdude, ianzazz,
Darsycho; named in SOURCES_USED.md), no longer one synthetic throat: groan 8, scream 5, snarl 6, hurt 6, death 5, to assets/Audio/Infected/. Each is
someone: old, young, big, small, wet, dry. speed() makes the body bigger or smaller, stretch() the breath longer, bubbles() fills the
throat, bend() is the voice rising or giving out. The variants still play them at their own pitch (InfectedVoice).
Seeded. Mono 22.05 kHz, Ogg Vorbis. Usage (from the project root): python3 tools/audio/make_infected_voice.py [kinds]"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from layers import *


def bubbles(r, sec, n, lo, hi):
    """Wet: small cavities opening in a throat, each a tone that rises as it closes."""
    out = np.zeros(int(sec * SR))
    for _ in range(n):
        l = r.uniform(.018, .05); t = t_(l); f = r.uniform(lo, hi)
        b = np.sin(2 * np.pi * (f * t + f * r.uniform(2, 7) * t * t)) * np.exp(-t * r.uniform(50, 110)) * np.minimum(1, t * 700) * r.uniform(.3, 1)
        a = int(r.uniform(.05, sec - .08) * SR); out[a:a + len(b)] += b[:len(out) - a]
    return out


def follow(x, sec=.03):
    n = int(sec * SR); e = np.sqrt(np.convolve(x * x, np.ones(n) / n, "same")); return e / (e.max() + 1e-9)


def sway(x, r, depth=.04, rate=2.2):
    """The pitch wanders, as a throat with no one minding it does."""
    n = len(x); w = lp(r.standard_normal(n + SR), rate)[SR:]; w = w / (np.abs(w).max() + 1e-9) * depth
    pos = np.cumsum(1 + w); return np.interp(pos[pos < n - 1], np.arange(n), x)


def swell(x, a, b):
    t = np.arange(len(x)) / len(x); return x * np.minimum(1, t / a) ** .8 * np.minimum(1, (1 - t) / b) ** 1.2


def fit(x, n):
    return x[:n] if len(x) >= n else np.pad(x, (0, n - len(x)))


def unit(x):
    return x / (np.abs(x).max() + 1e-9)


# --- the three the owner chose the style by (2026-12-26) -------------------------------------------------------------
def groan_big_wet(r):
    a = lp(rec("infected/moans", 3.66, 2.35, onset=None), 3300, 4)
    a = sway(speed(a, .84), r, .05); n = len(a)
    low = fit(stretch(speed(rec("infected/zombie_18", onset=None), .62), 1.5), n)
    e = follow(a); b = lp(bubbles(r, n / SR, 42, 130, 420), 1400) * e; b /= np.abs(b).max()
    br = bp(r.standard_normal(n), 250, 1600) * e; br /= np.abs(br).max()
    return swell(mix((sat(mix((a, 0), (low, -6)), 1.4), 0), (b, -9), (br, -19)), .12, .3)


def groan_young_dry(r):
    a = stretch(rec("infected/zombie_8", .05, .75, onset=None), 1.75)
    a = sway(speed(a, 1.12), r, .07, 3); n = len(a)
    ras = fit(stretch(speed(rec("infected/zombie_10", onset=None), 1.15), 1.9), n)
    two = speed(rec("infected/zombie_23", onset=None), 1.18); a = mix((a, 0), (swell(stretch(two, 1.25), .2, .4), -4, len(a) / SR - .22)); n = len(a); ras = fit(ras, n); e = follow(a)
    br = bp(r.standard_normal(n), 1200, 5200) * e * (.7 + .3 * np.sin(2 * np.pi * 27 * np.arange(n) / SR)); br /= np.abs(br).max()
    x = mix((a, 0), (ras, -7, .12), (br, -15)); return swell(sat(hp(x, 150), 1.3), .08, .4)


def groan_hollow(r):
    a = speed(rec("infected/zombie_16", .03, 1.38, onset=None), .86); a = sway(stretch(a, 1.25), r, .05, 1.5); n = len(a)
    air = fit(rec("infected/zombienoise1", 0, 2.0, onset=None), n)
    e = follow(a, .06); br = bp(r.standard_normal(n), 500, 2400) * (.25 + e); br /= np.abs(br).max()
    x = mix((a, 0), (air, -6), (br, -13)); return swell(hp(x, 90), .15, .35)


# --- anyone else ---------------------------------------------------------------------------------------------------
def bend(x, *pts):
    """The rate along the way: (place 0 to 1, times the pitch), ..."""
    n = len(x); k = np.interp(np.arange(n) / n, [p for p, _ in pts], [v for _, v in pts]); pos = np.cumsum(k)
    return np.interp(pos[pos < n - 1], np.arange(n), x)


def take(name, body=1.0, breath=1.0, start=.02, length=None):
    """One recording, its body [body] times as small, its breath [breath] times as long."""
    x = rec("infected/" + name, start, length, onset=None)
    if name == "moans":
        x = lp(x, 3300, 4)
    x = speed(x, body); return unit(stretch(x, breath) if abs(breath - 1) > .02 else x)


def eased(x, a, b=.09):
    """No part of a voice starts or stops like a switch."""
    x = x.copy(); n, m = max(2, int(a * SR)), int(b * SR); x[:n] *= np.linspace(0, 1, n); x[-m:] *= np.linspace(1, 0, m) ** 1.5; return x


def voice(r, parts, wander=.05, rate=2.2, curve=None, growl=None, wet=None, air=None, push=1.3, low=90, high=None, inout=(.08, .35)):
    """[parts]: (sound, dB, delay s). [curve]: bend's points. [growl]: (Hz, depth), the throat's folds beating. [wet]: (bubbles a second, Hz from, to, dB).
    [air]: (Hz from, to, dB) breath that follows the voice. [push]: how hard. [inout]: how much of it is coming in and going out."""
    x = sway(mix(*[(eased(q[0], .09 if len(q) > 2 and q[2] > .1 else .004), *q[1:]) for q in parts]), r, wander, rate)
    if curve:
        x = bend(x, *curve)
    n = len(x); t = np.arange(n) / SR; e = follow(x)
    if growl:
        f = growl[0] * (1 + .18 * unit(lp(r.standard_normal(n), 5))); x = x * (1 - growl[1] * (.5 + .5 * np.sin(2 * np.pi * np.cumsum(f) / SR)) ** 1.5)
    out = [(sat(hp(x, low), push), 0)]
    if wet:
        out.append((unit(lp(fit(bubbles(r, n / SR, max(3, int(wet[0] * n / SR)), wet[1], wet[2]), n), 1600) * (.15 + e)), wet[3]))
    if air:
        out.append((unit(bp(r.standard_normal(n), air[0], air[1]) * (.08 + e)), air[2]))
    y = mix(*out); y = lp(y, high) if high else y
    return swell(y, *inout)


GROANS = [groan_big_wet, groan_young_dry, groan_hollow,
    # an old man, dry, giving up half way
    lambda r: voice(r, [(take("moans", .94, 1.0, 11.4, 2.5), 0), (take("zombienoise1", .9), -9, .2)], .06, 1.6, ((0, 1.04), (.55, .97), (1, .82)), (19, .35), None, (500, 2600, -14), 1.2, 100, 3800, (.12, .4)),
    # a heavy one, low in the chest, almost a snore
    lambda r: voice(r, [(take("zombie_17", .68), 0), (take("zombie_21", .6), -4, .25)], .04, 1.5, None, (14, .4), (9, 110, 300, -13), None, 1.6, 60, 2800, (.1, .3)),
    # a woman, thin, two calls in one breath
    lambda r: voice(r, [(take("zombie_12", 1.22, 1.6), 0), (take("zombie_10", 1.3, 1.5), -3, .95)], .06, 2.8, ((0, .95), (.3, 1.06), (.6, .94), (1, .9)), None, None, (1400, 5200, -15), 1.2, 170, None, (.08, .35)),
    # drowned: mostly water
    lambda r: voice(r, [(take("zombie_20", .86, 1.45), 0), (take("zombie_15", .8, 1.2), -6, .5)], .05, 2, ((0, 1), (1, .86)), (23, .3), (34, 160, 620, -3), None, 1.3, 80, 2600, (.1, .35)),
    # a boy; it does not last
    lambda r: voice(r, [(take("moans", 1.34, 2.1, 9.3, .88), 0), (take("zombie_4", 1.35, 1.9), -7, .45)], .08, 3.2, ((0, .9), (.4, 1.08), (1, .92)), None, None, (1500, 5500, -16), 1.2, 180, None, (.1, .4))]

SCREAMS = [
    # the big one: a roar that climbs
    lambda r: voice(r, [(take("moans", 1.12, 1.55, 14.8, .86), 0), (take("zombie_9", .95, 1.5), -3, .04), (take("zombie_19", .9, 1.4), -7, .05)], .04, 4, ((0, .78), (.3, 1.18), (.7, 1.12), (1, .82)), (38, .4), None, (1000, 7000, -6), 3.5, 130, None, (.05, .3)),
    # a woman's, high and torn
    lambda r: voice(r, [(take("zombie_11", 1.5, 3.4), 0), (take("zombie_8", 1.75, 2.6), -3, .06)], .05, 5, ((0, .75), (.25, 1.15), (.65, 1.2), (1, .9)), (52, .35), None, (1800, 9000, -4), 4, 260, None, (.05, .3)),
    # young: it breaks in the middle
    lambda r: voice(r, [(take("zombie_13", 1.42, 2.4), 0), (take("zombie_10", 1.85, 2.2), -2, .55)], .07, 5, ((0, .85), (.4, 1.22), (.45, .92), (.6, 1.25), (1, .95)), (44, .3), None, (1500, 9000, -5), 3.5, 240, None, (.04, .3)),
    # old, no voice left, only the rasp of one
    lambda r: voice(r, [(take("zombie_9", 1.2, 1.7), 0), (take("fastzombie1", .8, 3.2), -4, .1)], .05, 4, ((0, .85), (.35, 1.1), (1, .8)), (31, .55), None, (1100, 8000, -1), 3, 220, None, (.06, .35)),
    # wet, choking on it
    lambda r: voice(r, [(take("zombie_12", 1.12, 1.9), 0), (take("moans", 1.3, 1.9, 14.8, .86), -3, .05)], .06, 4, ((0, .8), (.35, 1.2), (1, .84)), (27, .5), (26, 260, 900, -6), (900, 7000, -7), 3.5, 150, None, (.05, .3))]

SNARLS = [
    lambda r: voice(r, [(take("zombie_1", .92, 1, .1, .7), 0), (take("fastzombie1", .9, 1.5), -7, .05)], .04, 4, ((0, .9), (.35, 1.15), (1, .85)), (33, .6), None, (900, 6500, -6), 3.5, 90, None, (.05, .3)),
    lambda r: voice(r, [(take("zombie_14", 1.18, 1), 0), (take("zombienoise3", 1.1), -8)], .05, 5, ((0, .85), (.5, 1.2), (1, .95)), (41, .5), None, (1200, 7500, -5), 3, 160, None, (.04, .25)),
    lambda r: voice(r, [(take("zombie_15", .74, 1, .04, .6), 0), (take("zombie_22", .7), -3)], .04, 3, ((0, 1.1), (1, .85)), (22, .6), (14, 120, 380, -9), None, 3, 60, 3600, (.05, .3)),
    lambda r: voice(r, [(take("zombie_24", 1.5, 1.9), 0), (take("zombie_11", 1.35), -5, .02)], .05, 6, ((0, .85), (.3, 1.25), (1, .9)), (58, .45), None, (1800, 9000, -5), 3.5, 240, None, (.03, .25)),
    lambda r: voice(r, [(take("zombie_19", 1.02, 1, .05, .62), 0), (take("zombienoise1", 1.2, 1, .6, .6), -6)], .05, 4, ((0, .95), (.4, 1.1), (1, .8)), (27, .65), None, (900, 7000, -2), 2.6, 130, None, (.05, .3)),
    lambda r: voice(r, [(take("zombie_22", .95), 0), (take("zombie_2", .9), -4, .03)], .05, 4, ((0, .85), (.4, 1.1), (1, .8)), (30, .5), (24, 220, 800, -4), None, 2.8, 90, 4200, (.04, .3))]

HURTS = [
    lambda r: voice(r, [(take("zombie_7", .82, 1, .03, .45), 0), (take("zombie_24", .8), -8)], .03, 4, ((0, 1.25), (.35, 1), (1, .78)), None, None, (400, 2600, -14), 2.2, 80, 3600, (.015, .5)),
    lambda r: voice(r, [(take("zombie_10", 1.35, 1, .04, .5), 0)], .04, 5, ((0, 1.35), (.3, 1.05), (1, .85)), (45, .25), None, (1500, 6500, -13), 2.4, 220, None, (.015, .5)),
    lambda r: voice(r, [(take("zombie_13", 1.0, 1.35, .05, .4), 0), (take("zombienoise3", 1, 1, .02, .4), -9)], .04, 5, ((0, 1.25), (.4, 1), (1, .8)), (34, .4), None, (900, 5000, -7), 2.6, 150, None, (.015, .45)),
    lambda r: voice(r, [(take("zombie_5", 1.12, 1, .03, .42), 0), (take("zombie_3", 1.1, 1, .03, .4), -5, .02)], .04, 4, ((0, 1.3), (.4, 1.02), (1, .8)), None, (22, 220, 700, -8), None, 2, 100, 4500, (.015, .5)),
    lambda r: voice(r, [(take("zombie_6", .7, 1, .04, .32), 0), (take("zombie_1", .7, 1, .3, .3), -4)], .03, 3, ((0, 1.2), (.4, .95), (1, .74)), (20, .4), None, (300, 2000, -14), 2.6, 60, 3000, (.015, .5)),
    lambda r: voice(r, [(take("zombie_8", 1.6, 1, .12, .55), 0), (take("fastzombie1", 1.3), -8)], .05, 6, ((0, 1.2), (.25, 1.1), (1, .8)), (60, .3), None, (2000, 8000, -12), 2.6, 260, None, (.015, .5))]

DEATHS = [
    # a big man lets go of a long breath
    lambda r: voice(r, [(take("zombie_17", .72, 1.0), 0), (take("moans", .8, 1, 11.6, 1.6), -5, .5)], .04, 2, ((0, 1.2), (.4, .95), (1, .55)), (15, .5), (10, 100, 320, -10), (250, 1500, -14), 1.8, 60, 3000, (.02, .55)),
    # a woman; a cry, then only air
    lambda r: voice(r, [(take("zombie_12", 1.28, 1.5), 0), (take("zombienoise1", 1.05, 1, .3, 1.5), -4, .75)], .05, 3, ((0, 1.3), (.3, 1.02), (1, .7)), None, None, (1000, 4800, -9), 1.9, 170, None, (.015, .55)),
    # drowning in it
    lambda r: voice(r, [(take("zombie_21", .9, 1.3), 0), (take("zombie_15", .78, 1.2), -4, .7)], .05, 2.5, ((0, 1.15), (.45, .92), (1, .6)), (25, .4), (40, 130, 560, -2), None, 1.7, 70, 2800, (.02, .5)),
    # old and dry: a creak that slows until it stops
    lambda r: voice(r, [(take("zombie_16", .95, 1.3), 0), (take("zombienoise1", .85), -8, .2)], .04, 1.5, ((0, 1.25), (.5, .85), (1, .42)), (17, .55), None, (500, 2800, -11), 1.6, 100, 3800, (.02, .5)),
    # young: short, surprised, twice
    lambda r: voice(r, [(take("moans", 1.42, 1.2, 14.8, .86), 0), (take("zombie_4", 1.25, 1.2), -5, .72)], .06, 4, ((0, 1.25), (.35, 1.0), (.5, 1.1), (1, .66)), None, (12, 220, 700, -11), (1200, 5000, -13), 1.9, 170, None, (.015, .5))]

KINDS = {"groan": (GROANS, 17240, -7.9), "scream": (SCREAMS, 17700, -7.0), "snarl": (SNARLS, 17720, -7.2), "hurt": (HURTS, 17740, -8.6), "death": (DEATHS, 17760, -7.6)}

if __name__ == "__main__":
    n = 0
    for kind, (who, seed, level) in KINDS.items():
        if sys.argv[1:] and kind not in sys.argv[1:]:
            continue
        for i, fn in enumerate(who):
            make("Infected/%s_%d" % (kind, i), lambda: fn(np.random.default_rng(seed + i)), level, .4 if kind != "hurt" else .2, most=14)
            n += 1
    print("%d files" % n)
