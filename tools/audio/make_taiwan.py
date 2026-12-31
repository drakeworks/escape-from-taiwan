#!/usr/bin/env python3
"""WP-172: the sounds of Taiwan's streets, temples, rooms and nights, to assets/Audio/Taiwan/. Synthesised, some with the CC0
recordings in assets/open/sounds in them. The tunes (claw machine, the metro's two) and the phone's warning are our own, on
purpose NOT the real ones: those melodies belong to others, and nobody should take the game for an earthquake alert.
SOUNDS names every file; LOOPS are seamless. Seeded. Mono 22.05 kHz, Ogg Vorbis.
Usage (from the project root): python3 tools/audio/make_taiwan.py [names]"""
import os, sys
import numpy as np
from scipy import signal
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import layers
from layers import ROOT, SR, db, rec, speed, lp, hp, bp, t_, noise, shape, drop, sat, room, mix, finish, make, limit, save, loud
from make_truck import around, slow, ring_add, level, small_speaker

SOUNDS, LOOPS = {}, {}


def one(name, lv, win=.1, n=1, **kw):
    def d(fn):
        for i in range(n):
            SOUNDS[name if n == 1 else "%s_%d" % (name, i)] = (fn, i, lv, win, kw)
        return fn
    return d


def loop(name, lufs):
    def d(fn):
        LOOPS[name] = (fn, lufs)
        return fn
    return d


def unit(x):
    return x / (np.abs(x).max() + 1e-9)


def scatter(n, events):
    """Many small sounds in a buffer of [n] samples, round the end: (sound, at sample, gain)."""
    b = np.zeros(n)
    for x, i, g in events:
        ring_add(b, x[:n] * g, int(i) % n)
    return b


def modes(freqs, decays, gains, sec, r=None):
    """A struck thing: its tones, each dying at its own rate."""
    t = t_(sec)
    return sum(g * np.sin(2 * np.pi * f * t + (r.uniform(0, 6) if r else 0)) * np.exp(-k * t) for f, k, g in zip(freqs, decays, gains) if f < SR * .47) * np.minimum(1, t / .0004)


def round_room(r, x, sec, dark, wet):
    """A room for a loop: its tail runs on into the beginning."""
    n = len(x); ir = np.zeros(n); m = min(n, int(sec * SR))
    ir[:m] = r.standard_normal(m) * np.exp(-6.9 * np.arange(m) / m); ir[:200] = 0
    w = np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(ir), n)
    return unit(x) + db(wet) * unit(around(w, lambda v: lp(hp(v, 150), dark)))


# --- the street ----------------------------------------------------------------------------------------------------
def engine(r, rpm, load, wrap=False):
    """A single cylinder of 125 cc: a puff at every second turn through a small muffler, valves, the belt's whine.
    [rpm] and [load] (0 to 1) are arrays, one value a sample."""
    n = len(rpm); ph = np.cumsum(rpm / 120.0 / SR)
    if wrap:
        ph *= np.round(ph[-1]) / ph[-1]
    at = np.searchsorted(ph, np.arange(0, int(np.ceil(ph[-1] - 1e-6)))) + r.normal(0, 12, int(np.ceil(ph[-1] - 1e-6))).astype(int)
    imp = np.zeros(n); tick = np.zeros(n)
    for a in at:
        i = int(np.clip(a, 0, n - 1)); g = (.45 + .55 * load[i]) * r.uniform(.75, 1.1)
        imp[i] += g; tick[min(n - 1, i + int(.35 * SR * 120 / rpm[i]) % n)] += .3 * r.uniform(.6, 1)
    t = t_(.12)
    puff = modes((92, 185, 310, 540, 900), (34, 40, 55, 80, 120), (1, .8, .6, .35, .2), .12) + lp(noise(r, .12), 1800) * np.exp(-70 * t) * .5
    valve = bp(noise(r, .012), 2200, 7000) * np.exp(-t_(.012) * 500)
    conv = (lambda a, k: np.fft.irfft(np.fft.rfft(a) * np.fft.rfft(k, n), n)) if wrap else (lambda a, k: signal.fftconvolve(a, k)[:n])
    whine = np.sin(2 * np.pi * ph * 21) * .05 * load
    return unit(np.tanh(1.4 * unit(conv(imp, puff)))) + .16 * unit(conv(tick, valve)) + whine


@loop("scooter_idle", -19)
def _(r):
    n = int(6 * SR); rpm = 1650 + 60 * slow(r, n, ((2, .5), (5, .3), (11, .2)))
    return around(engine(r, rpm, np.full(n, .25), True), lambda v: lp(hp(v, 60), 5200))


@one("scooter_pass", -14, n=2)
def _(r, i):
    sec = 5.2; n = int(sec * SR); t = t_(sec); v = [13.5, 17][i]
    x = engine(r, np.linspace(5200, [6300, 7000][i], n), np.full(n, .9)); x = hp(x, 110); x = unit(x) + 1.1 * unit(bp(np.tanh(3 * x), 380, 2600)) + .14 * unit(bp(noise(r, sec), 500, 2500))
    d = np.sqrt((v * (t - 2.4)) ** 2 + 2.6 ** 2)                      # it goes by 2.6 m from the ear
    y = np.interp(np.clip(t - d / 343.0, 0, sec) * SR, np.arange(n), x)
    near = np.clip(2.6 / d, 0, 1)
    return (y * near ** .9 + lp(y, 700) * near ** .5 * .35) * np.minimum(1, t / .5) * np.minimum(1, (sec - t) / .8)


@one("scooter_start_fail", -17)
def _(r):
    out = []
    for k, (a, l) in enumerate(((0, .85), (1.25, .7), (2.3, 1.25))):
        t = t_(l); f = 10.5 - 2.6 * t / l - .8 * k; ph = 2 * np.pi * np.cumsum(f) / SR
        gear = np.sign(np.sin(ph * 17)) * .3 + np.sin(ph * 34) * .3 + .5 * noise(r, l) * .4
        x = bp(gear, 250, 3800) * (.45 + .55 * np.maximum(0, np.sin(ph))) * np.minimum(1, t / .02) * np.minimum(1, (l - t) / .06)
        out += [(unit(x), 0 - k, a), (unit(rec("hits/sfx100v2_switch_01", length=.1)), -9, a)]
    n = int(.9 * SR); out.append((engine(r, np.linspace(1500, 350, n), np.linspace(.7, 0, n)) * np.linspace(1, 0, n), -1, 3.4))   # it nearly catches
    return mix(*out)


@loop("scooter_alarm", -15)
def _(r):
    seg = int(1.5 * SR); t = np.arange(seg) / SR; parts = []
    for f in (1900 + 700 * np.sign(np.sin(2 * np.pi * 4 * t)), 1500 + 1500 * ((t * 3) % 1), 2300 + 600 * np.sin(2 * np.pi * 9 * t), 3000 - 1500 * ((t * 6) % 1)):
        x = signal.square(2 * np.pi * np.cumsum(f) / SR); x[-int(.06 * SR):] = 0; parts.append(x)
    return round_room(r, around(np.concatenate(parts), lambda v: lp(hp(v, 900), 5200)), .5, 3000, -13)


SHEETS = ["hits/mw_metal_sheet_0%d" % k for k in (1, 2, 4, 5)] + ["hits/mw_metal_hit_01"]


def slats(r, sec, rate, n0=.0, k=.8):
    """The slats of a rolling shutter going over the drum, one after another."""
    ev, a = [], n0
    while a < sec:
        ev.append((shape(lp(speed(rec(SHEETS[r.integers(len(SHEETS))], length=.16), k * r.uniform(.85, 1.2)), 5200), 26), a * SR, r.uniform(.35, 1)))
        a += r.uniform(.75, 1.25) / rate(a / sec)
    m = int((sec + .3) * SR); b = np.zeros(m)
    for x, i, g in ev:
        x = x[: m - int(i)]; b[int(i): int(i) + len(x)] += x * g
    return unit(b)


def motor(r, sec, f=120):
    t = t_(sec); w = 1 + .01 * np.sin(2 * np.pi * 1.7 * t); ph = 2 * np.pi * np.cumsum(f * w) / SR
    return unit(sum(np.sin(ph * k) / k ** .7 for k in (1, 2, 3, 5, 8)) + lp(noise(r, sec), 900) * .8) * np.minimum(1, t / .12) * np.minimum(1, (sec - t) / .15)


def slam(r, k=.6):
    return mix((speed(rec("hits/mw_metal_slam_01"), k), 0), (lp(speed(rec("hits/mw_metal_sheet_03"), k), 3500), -4, .01), (sat(drop(120, 55, .35, 12), 2), -4))


@one("shutter_up", -15)
def _(r, i=0):
    x = mix((slam(r, .9), -10), (slats(r, 3.4, lambda p: 9 + 9 * p), 0, .15), (motor(r, 3.5), -19, .08), (slam(r, 1.1), -8, 3.6)); return mix((x, 0), (room(r, x, .5, .02, 2600), -16))


@one("shutter_down", -15)
def _(r, i=0):
    x = mix((slats(r, 3.4, lambda p: 17 - 7 * p, k=.72), 0, .05), (motor(r, 3.4, 114), -18), (slam(r, .6), 3, 3.5), (slats(r, .4, lambda p: 26), -12, 3.6)); return mix((x, 0), (room(r, x, .6, .02, 2200), -15))


@one("shutter_bang", -13, n=3)
def _(r, i):
    """Something behind it wants out."""
    x = mix(*[p for a, g in (((0, 0),), ((0, 0), (.26, -3)), ((0, -4), (.17, -2), (.42, 0)))[i] for p in ((slam(r, [.62, .7, .56][i] * r.uniform(.95, 1.05)), g, a), (slats(r, .55, lambda p: 30 - 14 * p, k=.9) * np.exp(-5 * t_(.85)), g - 7, a + .02))])
    return mix((x, 0), (room(r, x, .6, .02, 2000), -14))


@loop("tin_rain", -21)
def _(r):
    n = int(10 * SR); b = np.zeros(n); f = np.fft.rfft
    for k in range(14):                                               # fourteen places on the roof, each with its own ring
        hits = np.zeros(n); m = r.integers(130, 420); hits[r.integers(0, n, m)] = r.exponential(1, m)
        base = r.uniform(280, 1500); ir = modes((base, base * 1.7, base * 2.9, base * 4.3), (45, 70, 110, 180), (1, .7, .5, .35), .12, r)
        b += np.fft.irfft(f(hits) * f(ir, n), n)
    hits = np.zeros(n); m = 9000; hits[r.integers(0, n, m)] = r.exponential(1, m) * r.choice([-1, 1], m)
    wash = around(hits, lambda v: bp(v, 900, 7500))
    return (unit(b) + .55 * unit(wash)) * (1 + slow(r, n, ((2, .12), (5, .08))))


@loop("ac_drip", -26)
def _(r):
    n = int(12 * SR); ev = []
    for f, gap, g, off in ((520, 1.5, 1, .2), (690, 2.0, .7, .9), (410, 3.0, .85, 1.7)):
        for k in range(int(round(12 / gap))):
            j = r.uniform(.96, 1.04); ev.append((modes((f * j, f * 2.3 * j, f * 3.8 * j), (28, 45, 80), (1, .5, .3), .25), (off + k * gap + r.normal(0, .05)) * SR, g * r.uniform(.6, 1)))
            ev.append((bp(noise(r, .02), 1500, 6000) * np.exp(-t_(.02) * 250) * .5, (off + k * gap + .07 + r.uniform(0, .05)) * SR, g * .3))   # the splash of it
    t = np.arange(n) / SR; hum = sum(np.sin(2 * np.pi * 60 * k * t + k) / k for k in (2, 3, 4, 6, 10)) * (1 + .15 * np.sin(2 * np.pi * .5 * t))
    fan = around(r.standard_normal(n), lambda v: lp(hp(v, 100), 700))
    return scatter(n, ev) + .09 * unit(hum) + .11 * unit(fan)


@loop("crosswalk", -22)
def _(r):
    n = int(6 * SR); ev = []
    for k in range(12):
        t = t_(.085); f = 1180 if k % 2 == 0 else 985; ev.append((signal.square(2 * np.pi * f * t, .4) * np.minimum(1, t / .003) * np.minimum(1, (.085 - t) / .012), k * .5 * SR, 1))
    return round_room(r, around(scatter(n, ev), lambda v: lp(hp(v, 600), 3600)), 1.3, 1800, -12)


# --- the temple ----------------------------------------------------------------------------------------------------
def clack(r, f):
    """A crescent of bamboo root on stone."""
    return mix((modes((f, f * 2.41, f * 4.1), (62, 95, 150), (1, .55, .3), .14), 0), (shape(speed(rec("hits/mw_wood_hit_0%d" % r.choice([3, 5, 7]), length=.12), r.uniform(1.2, 1.5)), 30), -2), (bp(noise(r, .006), 1500, 6000), -8))


@one("moon_blocks", -16, n=3)
def _(r, i):
    ev = []
    for f, a, g, gap in ((980, 0, 0, .15), (1120, [.045, .02, .09][i], -2, .17)):     # two of them; each bounces, then rocks to rest
        while gap > .012 and g > -28:
            ev.append((clack(r, f * r.uniform(.97, 1.03)), g, a)); a += gap * r.uniform(.9, 1.1); gap *= [.62, .7, .56][i]; g -= r.uniform(3, 5)
        for _ in range([5, 9, 3][i]):
            ev.append((clack(r, f * 1.08), g - 1, a)); a += r.uniform(.03, .05); g -= 1.6
    x = mix(*ev); return mix((x, 0), (room(r, x, 1.4, .03, 3200), -13))


@loop("wooden_fish", -20)
def _(r):
    n = int(6.4 * SR); ev = []
    for k in range(8):
        t = t_(.3); f = 420 * (1 + .10 * np.exp(-t * 60)) * r.uniform(.995, 1.005); p = 2 * np.pi * np.cumsum(f) / SR
        ev.append((np.sin(p) * np.exp(-t * 26) + .4 * np.sin(p * 2.1) * np.exp(-t * 48) + .25 * np.r_[bp(noise(r, .01), 700, 3000), np.zeros(len(t) - int(.01 * SR))], (.1 + k * .8 + r.normal(0, .012)) * SR, r.uniform(.85, 1)))
    return round_room(r, scatter(n, ev), 1.6, 2600, -13)


@one("temple_gong", -15, .4, end=.6, floor=-48)
def _(r, i=0):
    sec = 7.0; t = t_(sec); x = np.zeros(len(t))
    for k in range(44):
        f = 118 * (1 + k * .63 + .05 * k * r.uniform(.6, 1.4)); up = .004 + .02 * k * r.uniform(.5, 1.2)      # the high ones bloom late
        x += np.sin(2 * np.pi * f * (t + .010 * np.exp(-t * 3)) + r.uniform(0, 6)) * (1 - np.exp(-t / up)) * np.exp(-t * (.45 + .11 * k)) / (1 + .13 * k) * (1 + .3 * np.sin(2 * np.pi * r.uniform(.6, 2.4) * t))
    return mix((unit(x), 0), (shape(lp(noise(r, .08), 900), 50), -10))


@one("temple_drum", -14, n=2)
def _(r, i):
    f = [128, 112][i]; skin = modes((f * 1.59, f * 2.14, f * 2.65, f * 3.5), (9, 11, 15, 24), (1, .8, .6, .4), .7, r)
    x = mix((sat(drop(f, [70, 62][i], .9, 6, 18), 2.2), -5), (unit(skin), -2), (shape(lp(speed(rec("hits/bfh1_hit_02"), .8), 1200), 6), -3), (shape(bp(noise(r, .05), 400, 2600), 70), -4)); return mix((x, 0), (room(r, x, 1.5, .03, 1600), -14))


@one("firecrackers", -12, end=.4, floor=-46)
def _(r, i=0):
    src = [rec("guns/pistol_22", a, .12, onset=.2) for a in (.10, .56, .92, 1.36, 1.7)] + [hp(rec("impacts/gunshot_%d" % k, 0, .2, onset=.2), 160) for k in (2, 19, 20)]
    ev, a = [], 0.0
    while a < 6.6:                                                    # a red string of them, lit at one end
        ev.append((shape(speed(src[r.integers(8)], r.uniform(.9, 1.7)), 22), r.uniform(-13, -2), a))
        a += r.exponential(1 / (9 + 24 * np.sin(np.pi * min(1, a / 5.4)) ** .7 if a < 5.4 else 5))
    for a in (5.9, 6.5, 6.85):
        ev += [(speed(rec("impacts/impact_%d" % r.choice([1, 4, 10]), length=.9), .8), 1, a), (speed(src[5], .7), 0, a)]
    x = mix(*ev); return mix((x, 0), (room(r, x, 1.4, .09, 2200), -12))


# --- indoors -------------------------------------------------------------------------------------------------------
def tile(r):
    f = r.uniform(2100, 3100); return modes((f, f * 1.53, f * 2.2, 640), (260, 330, 420, 140), (1, .7, .5, .35), .04, r)


def tiles(r):
    n = int(9 * SR); ev = []; rock = [rec("hits/bfh1_rock_hit_01"), rec("hits/sfx100v2_stones_02", length=.03)]
    for _ in range(760):                                              # both hands stirring, a turn and a half a second
        i = r.integers(0, n)
        if r.random() < .28 + .72 * max(0, np.sin(2 * np.pi * i / n * 13 + 1.2 * np.sin(2 * np.pi * i / n * 2))):
            ev.append((tile(r) if r.random() < .75 else speed(rock[r.integers(2)], r.uniform(.9, 1.3)) * .7, i, r.exponential(.5) + .1))
    slide = around(r.standard_normal(n), lambda v: bp(v, 900, 4200)) * (1 + slow(r, n, ((13, .5), (5, .2))))
    return unit(scatter(n, ev)) + .035 * slide


@loop("mahjong", -20)
def _(r):
    return round_room(r, tiles(r), .35, 3600, -17)


@loop("mahjong_wall", -27)
def _(r):
    return round_room(r, around(tiles(r), lambda v: lp(hp(v, 170), 900, 2) + .05 * bp(v, 1200, 2600)), .6, 700, -10)


@one("rice_cooker", -19)
def _(r, i=0):
    """The lever springs up: it is done."""
    spring = speed(rec("hits/mw_metal_spring_02", length=.3), .9)
    return mix((modes((410, 1130, 2350), (55, 70, 95), (1, .8, .5), .2), 0), (rec("hits/sfx100v2_switch_01"), 0), (shape(spring, 14), -12, .01), (modes((760, 1900), (30, 45), (1, .5), .25), -9, .055), (rec("hits/sfx100v2_switch_02"), -8, .06))


@loop("claw_machine", -17)
def _(r):
    q = 60 / 148 / 2; n = int(64 * q * SR); m = lambda k: 440 * 2 ** ((k - 69) / 12); ev = []
    lead = [72, 0, 76, 79, 0, 77, 76, 0, 74, 0, 77, 81, 0, 79, 77, 0, 76, 79, 84, 0, 83, 79, 0, 76, 74, 74, 0, 71, 74, 0, 67, 0,
            72, 0, 76, 79, 0, 77, 76, 0, 81, 0, 79, 77, 0, 76, 74, 0, 79, 76, 0, 77, 74, 0, 71, 74, 72, 0, 67, 0, 72, 72, 84, 0]
    bass = [48, 50, 45, 43, 48, 53, 43, 48]
    for k, p in enumerate(lead):
        if p: t = t_(q * .9); ev.append((signal.square(2 * np.pi * m(p) * t, .25) * np.exp(-t * 7) * .5, k * q * SR, 1))
        b = bass[k // 8] + (0, 12, 7, 12)[k % 4]; t = t_(q * .8); ev.append((signal.sawtooth(2 * np.pi * m(b) * t, .5) * .5, k * q * SR, 1))
        t = t_(.05); ev.append((hp(noise(r, .05), 3000 if k % 4 != 2 else 900) * np.exp(-t * (90 if k % 4 != 2 else 45)) * .2, k * q * SR, 1 if k % 2 == 0 else .4))
    return round_room(r, around(scatter(n, ev), lambda v: lp(hp(v, 250), 5500)), .5, 2500, -15)


def soft_bell(f, sec=1.6):
    t = t_(sec); return (np.sin(2 * np.pi * f * t) + .3 * np.sin(2 * np.pi * 2 * f * t) * np.exp(-3 * t) + .15 * np.sin(2 * np.pi * 4.02 * f * t) * np.exp(-9 * t)) * np.exp(-2.6 * t) * np.minimum(1, t / .006) * np.minimum(1, (sec - t) / .2)


@one("mrt_door", -16)
def _(r, i=0):
    ev = []
    for k in range(5):
        for a, f in ((0, 1046.5), (.13, 830.6)): t = t_(.12); ev.append(((np.sin(2 * np.pi * f * t) + .3 * np.sin(6 * np.pi * f * t)) * np.minimum(1, t / .004) * np.minimum(1, (.12 - t) / .02), 0, a + k * .42))
    slide = bp(noise(r, .8), 250, 2400) * np.sin(np.pi * t_(.8) / .8) ** .7
    x = mix((small_speaker(mix(*ev)), 0), (unit(slide), -13, 1.9), (lp(speed(rec("hits/mw_metal_close_01", length=.5), .7), 1600), -7, 2.6)); return mix((x, 0), (room(r, x, 1.1, .04, 2400), -14))


@one("mrt_arrival", -18, .4, end=.3)
def _(r, i=0):
    x = small_speaker(mix(*[(soft_bell(f), g, a) for f, a, g in ((587.3, 0, 0), (740, .26, 0), (659.3, .52, 0), (987.8, .78, 1), (880, 1.3, 0), (440, 1.3, -6))])); return mix((x, 0), (room(r, x, 1.8, .05, 2200), -10))


@one("phone_warning", -14)
def _(r, i=0):
    ev = []
    for k in range(3):
        for j, f in enumerate((640, 960, 1440, 2160)): t = t_(.1); ev.append((signal.square(2 * np.pi * f * t, .3) * np.minimum(1, t / .002) * np.minimum(1, (.1 - t) / .01), 0, k * 1.15 + j * .11))
        t = t_(.62); ev.append((lp(np.sign(np.sin(2 * np.pi * 172 * t)) * (1 + .3 * noise(r, .62)), 1100) * np.minimum(1, t / .03) * np.minimum(1, (.62 - t) / .05), -6, k * 1.15 + .02))   # it walks across the table
    return lp(hp(mix(*ev), 240), 6000)


# --- the night -----------------------------------------------------------------------------------------------------
def cicada(r, n, f, rate, wrap=True):
    t = np.arange(n) / SR; sec = n / SR; q = lambda v: np.round(v * sec) / sec
    car = around(r.standard_normal(n), lambda v: bp(v, f * .93, min(f * 1.07, SR * .47), 2))
    am = np.maximum(0, np.sin(2 * np.pi * q(rate) * t)) ** 2 * (.55 + .45 * np.sin(2 * np.pi * q(rate / 9) * t))
    return unit(car) * am


@loop("cicadas", -21)
def _(r):
    n = int(12 * SR); x = np.zeros(n)
    for k in range(7):
        swell = 1 + slow(r, n, ((r.integers(1, 4), .5), (r.integers(4, 8), .3))); x += cicada(r, n, r.uniform(3700, 6200), r.uniform(85, 170)) * np.clip(swell, 0, 2) * r.uniform(.3, 1)
    return around(x, lambda v: hp(v, 1500))


@one("cicadas_stop", -17, .4, end=.05)
def _(r, i=0):
    """Something walked under the tree."""
    n = int(4.6 * SR); t = np.arange(n) / SR; x = np.zeros(n)
    for k in range(7):
        stop = 2.2 + .09 * k + r.uniform(0, .08) if k < 6 else 3.3
        x += cicada(r, n, r.uniform(3700, 6200), r.uniform(85, 170)) * r.uniform(.4, 1) * (.5 if k == 6 else 1) * np.clip((stop - t) / .05, 0, 1)
    t2 = np.clip(t - 3.9, 0, 9); x += cicada(r, n, 4300, 60) * (t > 3.9) * np.exp(-t2 * 9) * .25      # one starts, and thinks better of it
    return x * np.minimum(1, t / .3)


@one("gecko", -18, n=3)
def _(r, i):
    ev, a = [], 0.0; m = [7, 5, 9][i]
    for k in range(m):
        t = t_(.045); f = [2450, 2800, 2200][i] * r.uniform(.96, 1.04) * (1 + .25 * np.exp(-t * 90))
        x = np.sin(2 * np.pi * np.cumsum(f) / SR) * (np.maximum(0, np.sin(2 * np.pi * 95 * t)) ** .6) * np.exp(-t * 45) + .25 * bp(noise(r, .045), 1500, 6000) * np.exp(-t * 130)
        ev.append((x, -5 * abs(k / (m - 1) - .45), a)); a += [.17, .2, .145][i] * r.uniform(.93, 1.08) * (1 + .02 * k)
    x = mix(*ev); return mix((x, 0), (room(r, x, .35, .012, 4000), -15))


@loop("frogs", -23)
def _(r):
    n = int(14 * SR); ev = []
    def call(f, rate, pulses, sharp):
        t = t_(pulses / rate); p = np.maximum(0, np.sin(2 * np.pi * rate * t)) ** sharp
        return (np.sin(2 * np.pi * f * t) + .6 * np.sin(2 * np.pi * 2 * f * t + 1) + .3 * np.sin(2 * np.pi * 3 * f * t)) * p * np.sin(np.pi * t * rate / pulses) ** .5
    for f, rate, pulses, sharp, gap, g in ((1250, 42, 16, 2, .78, .8), (1420, 47, 18, 2, .87, .55), (620, 24, 9, 1.5, 1.75, 1), (2500, 60, 5, 1, 1.4, .3), (380, 30, 12, 1.2, 3.5, .8)):
        c = call(f, rate, pulses, sharp); m = int(round(14 / gap)); off = r.uniform(0, 14)
        for k in range(m):
            if (k // 6) % 3 != 2 or r.random() < .2: ev.append((c, (off + k * 14 / m + r.normal(0, .02)) * SR, g * r.uniform(.7, 1)))
    water = around(r.standard_normal(n), lambda v: bp(v, 500, 3000)) * .012
    return round_room(r, scatter(n, ev) + water, .9, 1800, -14)


# --- the second list ------------------------------------------------------------------------------------------------
def siren(r, spans, total, top=452.0):
    """A motor siren: two rows of holes, spinning up and running down. [spans]: (on at, off at) in seconds."""
    n = int(total * SR); f = np.zeros(n); v = 0.0
    want = np.zeros(n)
    for a, b in spans: want[int(a * SR):int(b * SR)] = 1
    ku, kd = 1 / (1.1 * SR), 1 / (2.3 * SR)
    for _ in range(2):                                    # twice, so that a loop starts as it ends
        for i in range(n):
            v += (want[i] - v) * (ku if want[i] else kd); f[i] = v
    ph = np.cumsum(f * top) / SR; ph *= max(1, round(ph[-1] * 6)) / 6 / ph[-1] if ph[-1] else 1
    x = np.zeros(n)
    for ratio, g in ((1, 1), (5 / 6, .8)):
        for k in range(1, 9): x += g * np.sin(2 * np.pi * ph * ratio * k + k * .7) / k ** .9 * (f * top * ratio * k < SR * .45)
    return x * f ** 1.6, f


def far_field(r, x, dark, wet, sec=3.0):
    """Out over the roofs: slow echoes off far fronts."""
    n = len(x); ir = np.zeros(n); ir[0] = 1
    for k in range(9): ir[int((.21 + .27 * k + r.uniform(0, .16)) * SR)] += wet * .78 ** k * r.choice([-1, 1])
    m = int(sec * SR); ir[:m] += r.standard_normal(m) * np.exp(-np.arange(m) / SR * 2.0) * .012 * wet
    return around(np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(ir), n), lambda v: lp(hp(v, 170), dark))


# The drill's own pattern (Wan An): a long tone of 15 s, two short ones of 5 s, 5 s between; three rounds of this loop are the 115 s.
@loop("air_raid", -15)
def _(r):
    x, _ = siren(r, ((0, 15), (20, 25), (30, 35)), 40); return far_field(r, np.tanh(1.3 * unit(x)), 3600, .35)


@loop("air_raid_far", -25)
def _(r):
    x, _ = siren(r, ((0, 15), (20, 25), (30, 35)), 40); y, _ = siren(r, ((.8, 15.8), (20.8, 25.8), (30.8, 35.8)), 40, 438.0)   # two of them, never quite together
    return far_field(r, unit(x) + .6 * unit(y), 1000, .9) * (1 + slow(r, 40 * SR, ((7, .2), (17, .12))))


@one("air_raid_clear", -15, end=1.5)
def _(r, i=0):
    n = 34 * SR; t = np.arange(n) / SR; f = (1 - np.exp(-t / 1.1)) * np.where(t < 26, 1, np.exp(-(t - 26) / 2.6)); ph = np.cumsum(f * 452) / SR   # one long tone, shortened from the real 90 s
    x = sum(g * np.sin(2 * np.pi * ph * q * k + k * .7) / k ** .9 for q, g in ((1, 1), (5 / 6, .8)) for k in range(1, 9)) * f ** 1.6
    return far_field(r, np.tanh(1.3 * unit(x)), 3600, .35)


@one("door_buzzer", -15)
def _(r, i=0):
    """Someone downstairs leans on the bell; the lock buzzes and lets go."""
    def bz(sec, f): t = t_(sec); return bp(signal.square(2 * np.pi * f * t, .3) + .3 * signal.sawtooth(2 * np.pi * f * 2 * t), 350, 3600) * np.minimum(1, t / .004) * np.minimum(1, (sec - t) / .01)
    lock = lp(bz(.9, 120), 1500) * (1 + .25 * np.sin(2 * np.pi * 27 * t_(.9)))
    x = mix((bz(.7, 240), 0), (bz(.35, 240), -1, .95), (lock, -3, 2.2), (speed(rec("hits/mw_metal_hit_04"), .7), 0, 3.08), (lp(speed(rec("hits/mw_metal_slam_01"), .8), 1800), -7, 3.12))
    return mix((x, 0), (room(r, x, 1.0, .025, 2600), -13))


def bolt(r, k=1.0):
    return mix((speed(rec("hits/mw_metal_hit_0%d" % r.integers(1, 5)), .62 * k), 0), (speed(rec("handling/metallatch"), .7 * k), -4, .03), (modes((190 * k, 510 * k, 1240 * k), (18, 30, 60), (1, .6, .3), .3), -5))


@one("steel_door_lock", -16)
def _(r, i=0):
    """The key turns three times and three bolts go home."""
    x = mix((rec("hits/mw_keys_03"), -9), *[p for k in range(3) for p in ((bolt(r, 1 + .04 * k), -1.5 * (2 - k), .55 + .47 * k),)], (rec("hits/mw_keys_01"), -14, 1.9)); return mix((x, 0), (room(r, x, 1.2, .02, 2600), -12))


@one("steel_door_slam", -13, n=2)
def _(r, i):
    k = [.58, .5][i]
    x = mix((speed(rec("hits/mw_metal_slam_01"), k), 0), (hp(speed(rec("hits/mw_metal_hit_04"), .6), 300), 1), (hp(speed(rec("hits/mw_metal_slam_01"), .95), 260), 0, .004), (sat(drop(105, 52, .5, 8), 2.2), -7), (modes(np.array((96, 171, 262, 417, 655)) * [1, .9][i], (6, 8, 11, 16, 28), (1, .9, .7, .5, .3), .9, r), -4), (bolt(r), -8, .05)); return mix((x, 0), (room(r, x, 1.7, .03, 2200), -11))


def machine(r, n, hums, lo, hi, air):
    t = np.arange(n) / SR; sec = n / SR
    h = sum(g * np.sin(2 * np.pi * np.round(f * sec) / sec * t + r.uniform(0, 6)) for f, g in hums)
    return unit(h) + air * unit(around(r.standard_normal(n), lambda v: lp(hp(v, lo), hi)))


@loop("window_ac", -24)
def _(r):
    """Thirty years in the wall: compressor, fan, and a panel that buzzes when it feels like it."""
    n = int(12 * SR); x = machine(r, n, ((60, .5), (120, 1), (180, .5), (240, .6), (360, .35), (480, .25), (58, .5), (118.6, .5)), 180, 3200, .85)
    panel = around(np.maximum(0, x - .35) ** 2, lambda v: bp(v, 900, 3600)); on = np.clip(slow(r, n, ((2, .8), (3, .6), (7, .3))), 0, 1)
    return x + .9 * unit(panel) * on


@loop("ceiling_fan", -26)
def _(r):
    n = int(12 * SR); t = np.arange(n) / SR; rate = 27 / 12
    wh = around(r.standard_normal(n), lambda v: bp(v, 160, 1100)) * (.4 + .6 * np.maximum(0, np.sin(2 * np.pi * rate * 3 * t)) ** 1.5)
    ev = []
    for k in range(27):                                   # once a turn it catches, and the rod complains
        ev.append((modes((640, 1510, 2700), (70, 100, 150), (1, .6, .3), .12), (.05 + k / rate) * SR, r.uniform(.5, 1)))
        tt = t_(.2); ev.append((np.sin(2 * np.pi * np.cumsum(430 + 60 * np.sin(np.pi * tt / .2) + 12 * r.standard_normal()) / SR + 2 * np.sin(2 * np.pi * 86 * tt)) * np.sin(np.pi * tt / .2) ** 2 * .5, (.25 + k / rate) * SR, r.uniform(.1, 1) ** 2))
    return .5 * unit(wh) + .55 * unit(scatter(n, ev)) + .06 * machine(r, n, ((120, 1), (240, .4)), 100, 500, .2)


def sizzle(r, n, rate, lo=1800, hi=9000):
    b = np.zeros(n); m = int(rate * n / SR); b[r.integers(0, n, m)] = r.exponential(1, m) ** 1.6 * r.choice([-1, 1], m)
    return unit(around(b, lambda v: bp(v, lo, hi)))


@loop("wok", -18)
def _(r):
    """The jet under the wok, oil, and the iron spatula scraping round and knocking twice."""
    n = int(8 * SR); jet = around(r.standard_normal(n), lambda v: lp(hp(v, 70), 520) + .22 * bp(v, 900, 3000)) * (1 + slow(r, n, ((11, .1), (29, .08)))); ev = []
    for k in range(8):
        a = k + r.uniform(-.04, .04); sc = bp(noise(r, .34), 1600, 6000) * np.sin(np.pi * t_(.34) / .34) ** 1.2 + .4 * modes((2300, 3480), (6, 8), (1, .7), .34, r) * np.sin(np.pi * t_(.34) / .34)
        ev.append((unit(sc) * .4, (a + .12) * SR, r.uniform(.6, 1)))
        for d in ((.55, .68) if k % 2 else (.6,)): ev.append((unit(modes(np.array((780, 1730, 2920, 4400)) * r.uniform(.97, 1.03), (16, 22, 34, 50), (1, .9, .7, .4), .4, r)) , (a + d) * SR, r.uniform(.5, 1)))
    return .34 * unit(jet) + 1.0 * unit(scatter(n, ev)) + .22 * sizzle(r, n, 2600) * (1 + slow(r, n, ((8, .4),)))


@loop("frying", -22)
def _(r):
    n = int(10 * SR); return sizzle(r, n, 3200) * .7 + .35 * sizzle(r, n, 90, 500, 5000) + .10 * unit(around(r.standard_normal(n), lambda v: lp(hp(v, 80), 400)))


@one("three_wheeler_pass", -14)
def _(r, i=0):
    """An old motor tricycle with a load of scrap: a slow lumping single and everything on the bed jumping."""
    sec = 7.0; n = int(sec * SR); t = t_(sec); x = hp(engine(r, np.full(n, 2300.) + 120 * np.sin(2 * np.pi * .4 * t), np.full(n, 1.)), 60)
    x = unit(x) + .9 * unit(bp(np.tanh(4 * x), 260, 1900)); b = np.zeros(n)
    for a in np.cumsum(r.exponential(1 / 13, 90)):
        if a < sec - .4: y = shape(speed(rec(SHEETS[r.integers(5)], length=.18), r.uniform(.6, 1.2)), 18); b[int(a * SR):int(a * SR) + len(y)] += y[:n - int(a * SR)] * r.exponential(.5)
    x += .8 * unit(b); d = np.sqrt((5.5 * (t - 3.4)) ** 2 + 2.8 ** 2); y = np.interp(np.clip(t - d / 343, 0, sec) * SR, np.arange(n), x); near = 2.8 / d
    return (y * near ** .9 + .35 * lp(y, 800) * near ** .5) * np.minimum(1, t / .7) * np.minimum(1, (sec - t) / .9)


@loop("typhoon", -20)
def _(r):
    """Wind through window bars: the gust, the notes the bars sing, and the frame knocking."""
    n = int(20 * SR); gust = np.clip(.5 + slow(r, n, ((2, .22), (3, .2), (7, .14), (13, .08))), .06, 1.2); w = r.standard_normal(n)
    x = around(w, lambda v: lp(hp(v, 50), 420)) * gust * 1.2; x = unit(x)
    for base, g in ((330, .9), (505, .75), (790, .5)):   # each bar's note climbs with the wind
        ph = 2 * np.pi * np.cumsum(base * (.72 + .5 * gust)) / SR; ph *= np.round(ph[-1] / (2 * np.pi)) * 2 * np.pi / ph[-1]; lo = around(r.standard_normal(n), lambda v: lp(v, 28)); lq = around(r.standard_normal(n), lambda v: lp(v, 28))
        x += g * unit(lo * np.cos(ph) + lq * np.sin(ph)) * gust ** 2
    ev = []; a = 0.
    while a < 19.6:
        k = gust[int(a * SR)]; ev.append((shape(lp(speed(rec(SHEETS[r.integers(5)], length=.2), .55), 2600), 20), a * SR, .5 * k ** 3 * r.exponential(1))); a += r.exponential(.16 / max(.15, k ** 2))
    return x + .5 * scatter(n, ev) + .3 * unit(around(r.standard_normal(n), lambda v: bp(v, 1200, 6000))) * gust ** 2


@loop("radio_shop", -22)
def _(r):
    """An old-style slow song of our own (D minor pentatonic, sax over plucked chords) on a small AM radio left on."""
    q = 60 / 66; bars = 8; n = int(bars * 4 * q * SR); buf = np.zeros(n); hz = lambda m: 440 * 2 ** ((m - 69) / 12)
    for b, ch in enumerate(((50, 57, 62, 65), (55, 62, 65, 70), (48, 55, 64, 67), (53, 57, 60, 65), (46, 53, 62, 65), (55, 62, 65, 70), (57, 61, 64, 67), (50, 57, 62, 65))):
        for k, j in enumerate((0, 2, 3, 1, 0, 3, 2, 3)):
            t = t_(1.1); f = hz(ch[j]); ring_add(buf, sum(np.sin(2 * np.pi * f * h * t) / h ** 1.4 * np.exp(-t * (2.4 + h)) for h in range(1, 7)) * np.minimum(1, t / .003) * (.34 if k else .5), int((b * 4 + k * .5) * q * SR))
    tune = ((69, 1.5), (72, .5), (74, 2), (77, 1), (74, .5), (72, .5), (69, 2), (67, 1.5), (69, .5), (72, 1), (67, 1), (65, 3), (0, 1),
            (70, 1.5), (72, .5), (74, 1), (77, 1), (79, 1), (77, .5), (74, .5), (72, 2), (73, 1.5), (76, .5), (73, 1), (69, 1), (74, 3), (0, 1))
    b = 0.; last = 69
    for m, d in tune:
        if m:
            sec = d * q * .97 + .05; t = t_(sec); f = hz(m) * 2 ** ((last - m) * np.exp(-t * 26) * .5 / 12) * (1 + .011 * np.sin(2 * np.pi * 5.3 * t) * np.clip((t - .25) * 3, 0, 1)); ph = 2 * np.pi * np.cumsum(f) / SR
            v = bp(signal.sawtooth(ph) + .08 * noise(r, sec), 280, 3200) * np.minimum(1, t / .05) * np.minimum(1, (sec - t) / .09); ring_add(buf, unit(v) * .8, int(b * q * SR)); last = m
        b += d
    x = around(unit(buf), lambda v: lp(hp(v, 330, 3), 2900, 3)); fade = 1 + slow(r, n, ((3, .16), (7, .1)))
    crack = np.zeros(n); m = 150; crack[r.integers(0, n, m)] = r.exponential(.5, m) * r.choice([-1, 1], m)
    return round_room(r, np.tanh(2 * unit(x) * fade) + .05 * unit(around(r.standard_normal(n), lambda v: bp(v, 400, 3600))) + .25 * unit(around(crack, lambda v: bp(v, 500, 3500))), .5, 2400, -14)


@one("tea_shaker", -16)
def _(r, i=0):
    """Ice in a steel shaker, hard, then put down."""
    ev, a = [], 0.
    for k in range(13):
        for _ in range(7):
            f = r.uniform(1900, 3300); ev.append((modes((f, f * 1.62, f * 2.3), (90, 120, 170), (1, .6, .4), .1, r), r.uniform(-12, -3), max(0, a + r.normal(0, .016))))
        ev.append((lp(noise(r, .06), 1400) * np.sin(np.pi * t_(.06) / .06), -13, max(0, a - .02))); a += .155 + (.02 if k % 2 else 0)
    ev.append((modes((620, 1480, 2650), (12, 18, 26), (1, .7, .5), .5), -2, a + .25)); x = mix(*ev); return mix((x, 0), (room(r, x, .5, .02, 3600), -16))


@one("cup_sealer", -17)
def _(r, i=0):
    t = t_(1.5); f = np.where(t < .6, 1, np.where(t < .95, .72, 1.08)); ph = 2 * np.pi * np.cumsum(150 * f) / SR
    m = bp(signal.sawtooth(ph) + .5 * signal.square(ph * 3.02) + .25 * noise(r, 1.5), 200, 3200) * np.minimum(1, t / .04) * np.minimum(1, (1.5 - t) / .08)
    x = mix((unit(m), -4), (speed(rec("hits/sfx100v2_switch_01"), .8), -2, .0), (speed(rec("hits/mw_metal_hit_04"), .75), -2, .6), (shape(hp(noise(r, .4), 1800), 9), -13, .66), (speed(rec("hits/mw_metal_hit_02"), .9), -8, .95), (rec("handling/bookclose"), -5, 1.5))
    return mix((x, 0), (room(r, x, .4, .015, 3000), -16))


if __name__ == "__main__":
    only = sys.argv[1:]
    for k, (name, (fn, i, lv, win, kw)) in enumerate(SOUNDS.items()):
        if not only or name in only:
            r = np.random.default_rng(17400 + k)
            make("Taiwan/" + name, (lambda: fn(r)) if fn.__code__.co_argcount == 1 else (lambda: fn(r, i)), lv, win, **kw)
    for k, (name, (fn, lufs)) in enumerate(LOOPS.items()):
        if not only or name in only:
            layers._now[0] = "Taiwan/" + name
            save(os.path.join(ROOT, "assets/Audio/Taiwan", name + ".ogg"), level(fn(np.random.default_rng(17500 + k)), lufs))
            layers._now[0] = None
    print("%d sounds, %d loops" % (len(SOUNDS), len(LOOPS)))
