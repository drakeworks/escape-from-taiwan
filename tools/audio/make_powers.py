#!/usr/bin/env python3
"""WP-218 (D-291): the signature powers' sounds, to assets/Audio/Powers/. Layered (layers.py) from the open-licence recordings and from nothing.
- Slipper: slipper_raise (off the foot, and up), slipper_throw, slipper_wind (it turns over in the air), slap_0..3, slipper_next (it has seen another one: a
  temple's wooden fish asks a question), slipper_catch, slipper_on.
- Stool: uncle_shout_0..2 (Uncle Kao has had enough; the voice tool's own Kao, shouting), stool_grab, stool_wind, stool_swing, stool_whack_0..3, stool_shock, stool_set.
- Tea: tea_shake (ice in a shaker), vortex_open, vortex_pull, vortex_slurp (the last of the cup, through a straw for giants), vortex_burst.
- The five others: shove, lure_scream (Zhen's throat), lure_call (what answers in the cloud), puppet_take (five strings drawn tight), regen_beat, sense_open.
- Beehive: hive_fuse, hive_drop, hive_drums (a temple's drum, gong and cymbals, streets away), hive_roll (hundreds of rockets), hive_whistle_0..3, hive_pop_0..4, hive_fall, hive_splash (off the end of a pier).
Mono 22.05 kHz, Ogg Vorbis. Seeded. Usage (project root): python3 tools/audio/make_powers.py [name...]   (the shouts need the voice models, tools/voice)"""
import os, sys, tempfile
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from layers import SR, ROOT, t_, bp, lp, hp, noise, room, shape, mix, make, sat, drop, rec, speed, decode, stretch
from scipy import signal

unit = lambda x: x / (np.abs(x).max() + 1e-9)
def curve(sec, pts): t = t_(sec); return np.interp(t, [p[0] * sec for p in pts], [p[1] for p in pts])
def modes(fs, ks, gs, sec, r=None): t = t_(sec); return sum(g * np.sin(2 * np.pi * f * t + (r.uniform(0, 6) if r else 0)) * np.exp(-k * t) for f, k, g in zip(fs, ks, gs) if f < SR * .47) * np.minimum(1, t / .0004)
def swept(r, sec, lo, hi, amp, q=.55):
    """Air: noise through a band whose middle moves along [lo..hi curves]; hop by hop."""
    n = int(sec * SR); x = noise(r, sec + .1); out = np.zeros(n + 1024); f = curve(sec, lo); a = curve(sec, amp); w = np.hanning(512)
    for i in range(0, n, 256):
        c = f[min(i, n - 1)]; s = x[i: i + 512 + 256]
        if len(s) < 600: break
        y = bp(s, max(40, c * (1 - q)), min(SR * .47, c * (1 + q) * hi))[256:]; out[i: i + 512] += y[:512] * w * (1 + 0 * c)
    out = out[:n]; e = np.sqrt(np.convolve(out ** 2, np.ones(900) / 900, "same")) + 1e-6; return out / e * a
def tone(f, amp): return np.sin(2 * np.pi * np.cumsum(f) / SR) * amp
def dist(x, k): return sat(x, k)


# ---------------------------------------------------------------- the slipper
def slipper_raise():
    r = np.random.default_rng(1); flop = mix((shape(bp(noise(r, .09), 300, 3200), 46), 0), (drop(210, 120, .10, 38), -4)); return mix((rec("handling/cloth2", length=.35), -9), (flop, -4, .09), (unit(shape(bp(noise(r, .06), 700, 5200), 80)), -13, .125), (swept(r, .34, [(0, 260), (.8, 900), (1, 1100)], 1.0, [(0, 0), (.7, 1), (1, 0)]), -11, .16))
def slipper_throw():
    r = np.random.default_rng(2); x = swept(r, .36, [(0, 340), (.35, 1900), (1, 420)], 1.25, [(0, 0), (.30, 1), (.55, .7), (1, 0)]); return mix((x, 0), (swept(r, .30, [(0, 120), (.4, 340), (1, 130)], 1.0, [(0, 0), (.35, 1), (1, 0)]), -3), (rec("handling/cloth4", length=.25), -12, .0), (hp(x, 3000), -7))
def slipper_wind():
    r = np.random.default_rng(3); sec = 2.6; t = t_(sec); flap = (.5 + .5 * np.sin(2 * np.pi * 8.9 * t)) ** 3; flap2 = (.5 + .5 * np.sin(2 * np.pi * 8.9 * t + 2.3)) ** 5
    x = unit(bp(noise(r, sec), 500, 1700)) * (.15 + flap) + unit(bp(noise(r, sec), 1500, 4200)) * flap2 * .5 + tone(np.full(len(t), 168.) * (1 + .05 * flap), flap * .16); return x * np.minimum(1, t / .05) * np.minimum(1, (sec - t) / .3)
def slap(i):
    r = np.random.default_rng(40 + i); k = [1, 1.09, .93, 1.16][i]; skin = shape(bp(noise(r, .24), 520 * k, 8200), 40 + 6 * i, .0006); rub = modes(np.array([410, 655, 980, 1420]) * k, (34, 46, 62, 90), (1, .8, .5, .35), .16, r); body = sat(drop(250 * k, 92, .20, 21), 2.4)
    x = mix((skin, 0), (unit(rub), -7), (body, -5), (rec("hits/bfh1_hit_%02d" % [3, 5, 8, 11][i], length=.22), -7), (shape(hp(noise(r, .03), 3800), 180), -3, .0015)); return mix((x, 0), (room(r, x, .7, .025, 3800), -12), (shape(bp(noise(r, .10), 900, 3600), 34), -21, .13))
def slipper_next():
    r = np.random.default_rng(6); fish = lambda f, a: (tone(f * (1 + .10 * np.exp(-t_(.22) * 60)), np.exp(-t_(.22) * 30)), a)
    q = t_(.20); ask = tone(np.interp(q, [0, .05, .20], [620, 640, 1180]), np.sin(np.pi * np.clip(q / .20, 0, 1)) ** .7); ask = ask + .30 * tone(np.interp(q, [0, .05, .20], [1240, 1280, 2360]), np.sin(np.pi * q / .20)); return mix((*fish(520., 0),), (*fish(690., -1), .075), (unit(ask) * .7, -7, .10))
def slipper_catch():
    r = np.random.default_rng(7); x = mix((shape(bp(noise(r, .15), 380, 4600), 48, .0008), 0), (sat(drop(190, 95, .13, 30), 2), -3), (rec("hits/bfh1_hit_01", length=.15), -9)); return mix((x, 0), (rec("handling/cloth1", length=.3), -13, .03), (room(r, x, .4, .02, 3000), -16))
def slipper_on():
    r = np.random.default_rng(8); f = lambda k: mix((shape(bp(noise(r, .10), 240, 2600 * k), 44), 0), (drop(150 * k, 80, .10, 34), -2)); return mix((f(1), 0), (f(1.15), -7, .13), (rec("impacts/impact_rash_1", length=.2), -18, .01))


# ---------------------------------------------------------------- the stool
SHOUTS = (("夠了沒有啊！", 1.12), ("林北忍你們很久了！", 1.18), ("吵死了！通通給我滾！", 1.16))
def uncle_shout(i):
    """Kao's own voice, forced: faster, higher, torn a little by the shouting, and the street that gives it back."""
    sys.path.insert(0, os.path.join(ROOT, "tools/voice")); import generate_voice as gv
    global _tts
    try: _tts
    except NameError: _tts = gv.TTS() if hasattr(gv, "TTS") else [c for c in vars(gv).values() if isinstance(c, type) and hasattr(c, "say")][0]()
    text, sp = SHOUTS[i]
    with tempfile.TemporaryDirectory() as d: w = os.path.join(d, "a.wav"); _tts.say(text, "v11_68", sp, w); x = decode(w)
    a = np.where(np.abs(x) > .02 * np.abs(x).max())[0]; x = x[max(0, a[0] - 200): a[-1] + 1200]; x = speed(x, 1.13); r = np.random.default_rng(60 + i); n = len(x); e = np.sqrt(np.convolve(x ** 2, np.ones(600) / 600, "same")); x = x / (e + .10 * e.max())              # pressed flat: all of it at the top of his voice
    x = unit(hp(x, 170)); rough = x * (1 + .35 * np.sin(2 * np.pi * np.cumsum(62 + 9 * lp(noise(r, n / SR + .01)[:n], 6)) / SR)); y = sat(rough, 3.0); y = y + .55 * bp(y, 1700, 4200); y = mix((unit(y), 0), (unit(bp(sat(rough, 9), 900, 5200)), -11)); return mix((y, 0), (room(r, y, 1.3, .075, 2400), -9), (lp(y, 2600), -17, .19), (lp(y, 1700), -23, .37))
def stool_grab():
    r = np.random.default_rng(10); k = lambda f, a: unit(modes(np.array([260, 540, 870, 1330]) * f, (30, 42, 60, 85), (1, .7, .5, .3), .16, r)) * a; return mix((unit(shape(bp(noise(r, .22), 900, 4200), 15, .06)), -6), (k(1, 1), -3, .10), (k(1.22, .8), -6, .17), (rec("handling/cloth3", length=.3), -12, .02))
def stool_wind():
    r = np.random.default_rng(11); sec = .62; t = t_(sec); cr = np.zeros(len(t)); at = .02                                   # plastic that is bent as far as it goes
    while at < sec - .05: p = int(at * SR); g = modes((330 + 520 * at / sec, 780 + 900 * at / sec, 1610), (70, 95, 130), (1, .7, .4), .05, r); cr[p: p + len(g)] += g[: len(cr) - p] * (.4 + at / sec); at += r.uniform(.016, .034) * (1.25 - at / sec)
    ris = tone(np.interp(t, [0, sec], [70, 178]), (t / sec) ** 1.4); ris = sat(ris + .4 * tone(np.interp(t, [0, sec], [141, 357]), (t / sec) ** 1.6), 2.2) * (t / sec) ** 1.2; return mix((unit(cr), -5), (ris, -5), (swept(r, sec, [(0, 160), (1, 1500)], 1.1, [(0, .05), (.9, 1), (1, .5)]), -4))
def stool_swing():
    r = np.random.default_rng(12); sec = .86; x = swept(r, sec, [(0, 220), (.18, 1250), (.34, 520), (.72, 420), (.88, 1050), (1, 240)], 1.25, [(0, 0), (.15, 1), (.36, .45), (.68, .42), (.86, .85), (1, 0)], .62); lowt = swept(r, sec, [(0, 70), (.2, 210), (.6, 120), (.86, 200), (1, 70)], 1.0, [(0, 0), (.18, 1), (.5, .6), (.86, .9), (1, 0)], .5); hum = tone(curve(sec, [(0, 90), (.18, 190), (.4, 130), (.86, 175), (1, 90)]), curve(sec, [(0, 0), (.2, 1), (.5, .5), (.86, .8), (1, 0)])); return mix((x, 0), (lowt, -1), (sat(hum, 2.5) * np.abs(curve(sec, [(0, 0), (.2, 1), (.5, .5), (.86, .8), (1, 0)])), -11), (hp(x, 2800), -8))
def stool_whack(i):
    r = np.random.default_rng(20 + i); k = [1, 1.12, .90, 1.05][i]; shell = modes(np.array([212, 388, 641, 905, 1290, 1880, 2650]) * k, (15, 19, 27, 36, 50, 72, 100), (1, .9, .8, .6, .5, .35, .25), .42, r); crack = shape(bp(noise(r, .07), 900, 8800), 95, .0004); body = sat(drop(170 * k, 52, .34, 13), 2.8)
    x = mix((sat(unit(shell), 1.7), 0), (crack, -1), (body, -2), (rec("hits/bfh1_hit_%02d" % [6, 9, 12, 13][i], length=.35), -5), (shape(hp(noise(r, .02), 4200), 260), -4)); return mix((x, 0), (room(r, x, 1.0, .045, 2700), -11), (unit(modes((388 * k, 641 * k), (22, 30), (1, .6), .2, r)), -18, .16))
def stool_shock():
    r = np.random.default_rng(13); boom = sat(drop(104, 31, 1.0, 5.2, 14), 3.4); air = shape(lp(noise(r, .9), 620), 5.5, .012); x = mix((boom, 0), (unit(air), -4), (shape(noise(r, .25), 24, .0006), -9), (speed(rec("impacts/impact_4", length=.8), .62), -4)); parts = [(shape(bp(noise(r, .03), 1400, 7500), 130), r.uniform(-27, -17), .16 + r.exponential(.28)) for _ in range(34)]; return mix((x, 0), (room(r, x, 1.9, .08, 1300), -8), *parts)
def stool_set():
    r = np.random.default_rng(14); k = lambda f: unit(mix((modes(np.array([300, 610, 990, 1500]) * f, (42, 60, 80, 110), (1, .7, .5, .3), .12, r), 0), (shape(lp(noise(r, .05), 1800), 90), -3), (drop(140, 80, .08, 44), -5))); return mix((k(1), 0, 0), (k(1.18), -4, .055), (k(.94), -9, .115), (k(1.3), -15, .16))


# ---------------------------------------------------------------- the tea
def ice(r, f): return modes(np.array([1, 1.63, 2.42, 3.3]) * f, (95, 130, 170, 210), (1, .6, .4, .2), .05, r) + .5 * shape(hp(noise(r, .05), 2600), 230)
def bubble(r, f, sec=.09, up=1.9): t = t_(sec); return tone(f * (1 + (up - 1) * (t / sec) ** 1.6), np.exp(-t * 26) * np.minimum(1, t / .003))
def tea_shake():
    r = np.random.default_rng(15); parts = []; sec = .82
    for b in range(5):                                           # the wrist, five times
        a = .03 + b * .150
        parts += [(ice(r, r.uniform(1500, 2900)), r.uniform(-9, -1), a + max(0, r.normal(.012, .012))) for _ in range(7)]; parts.append((unit(shape(bp(noise(r, .12), 260, 1500), 24, .02)), -9, a)); parts.append((drop(260, 170, .06, 46), -8, a + .01))
    return mix(*parts, (np.zeros(int(sec * SR)), 0))
def vortex_open():
    r = np.random.default_rng(16); sec = 1.05; suck = swept(r, sec, [(0, 2600), (.45, 420), (1, 130)], 1.1, [(0, .1), (.28, 1), (.5, .8), (1, 0)], .6); gl = sat(tone(curve(sec, [(0, 330), (.35, 88), (.6, 150), (1, 46)]), curve(sec, [(0, .1), (.3, 1), (.6, .8), (1, 0)])), 2.4) * curve(sec, [(0, .1), (.3, 1), (.6, .8), (1, 0)]); bub = [(bubble(r, r.uniform(170, 720)), r.uniform(-15, -5), r.uniform(.10, .85)) for _ in range(26)]; x = mix((suck, 0), (gl, -2), *bub); return mix((x, 0), (room(r, x, 1.2, .05, 1700), -13))
def gurgle(r, sec, rate, lo, hi):
    """Liquid that air is dragged through: many small bubbles, a band of noise torn open and shut by them."""
    n = int(sec * SR); g = np.zeros(n); a = 0.0; parts = []
    while a < sec: d = r.exponential(1 / rate); w = int(min(.05, .55 / rate) * SR); i = int(a * SR); g[i: i + w] += np.hanning(w)[: max(0, min(w, n - i))] * r.uniform(.4, 1); parts.append((bubble(r, r.uniform(lo * .35, hi * .4), .06), r.uniform(-16, -5), a)); a += d
    return mix((unit(bp(noise(r, sec), lo, hi)) * np.clip(g, 0, 1.4), 0), *parts)[:n]
def vortex_pull():
    r = np.random.default_rng(17); sec = 3.25; t = t_(sec); lfo = .72 + .28 * np.sin(2 * np.pi * np.cumsum(np.interp(t, [0, sec], [1.1, 3.0])) / SR); deep = unit(lp(noise(r, sec), 170)) * lfo; hole = tone(np.interp(t, [0, .5, sec], [41, 47, 62]) + 1.5 * np.sin(2 * np.pi * .7 * t), lfo) + .6 * tone(np.interp(t, [0, .5, sec], [61.5, 70, 94]), lfo); hole = sat(hole, 2.6) * lfo
    air = swept(r, sec, [(0, 260), (.3, 420), (.8, 700), (1, 980)], 1.0, [(0, .3), (.2, .8), (1, 1)], .5) * lfo; x = mix((deep, -3), (hole, -2), (air, -4), (gurgle(r, sec, 21, 420, 2100), -5), *[(bubble(r, r.uniform(110, 380), .16, 2.3), r.uniform(-13, -5), r.uniform(0, sec - .2)) for _ in range(30)]); x = x * np.interp(t_(len(x) / SR), [0, .12, sec - .15, len(x) / SR], [0, 1, 1, 0]); return mix((x, 0), (room(r, x, 1.4, .06, 1300), -14))
def vortex_slurp():
    r = np.random.default_rng(18); sec = 1.0; t = t_(sec); g = np.zeros(len(t)); a = 0.0
    while a < sec: k = a / sec; w = int(np.interp(k, [0, .5, 1], [.016, .024, .042]) * SR); i = int(a * SR); m = min(w, len(t) - i); g[i: i + m] = np.maximum(g[i: i + m], np.hanning(w)[:m] * r.uniform(.55, 1)); a += np.interp(k, [0, .5, 1], [.017, .027, .062]) * r.uniform(.7, 1.35)
    src = noise(r, sec); y = np.zeros(len(t))
    for f0, f1, bw, gn in ((520, 900, .28, 1), (1250, 1900, .22, .8), (2700, 3300, .18, .55), (4600, 5200, .16, .25)): y += unit(swept(r, sec, [(0, f0), (.6, f1), (1, f0 * .8)], 1.0, [(0, 1), (1, 1)], bw)) * gn
    x = unit(y) * (.10 + g) * np.interp(t, [0, .05, .85, sec], [0, 1, 1, 0]); return mix((x, 0), (sat(tone(np.interp(t, [0, sec], [150, 92]), g), 2) * g, -7), (gurgle(r, sec, 34, 700, 3600), -5), (room(r, x, .9, .04, 2500), -14))
def vortex_burst():
    r = np.random.default_rng(19); pop = mix((sat(drop(420, 60, .5, 10, 34), 2.6), 0), (shape(noise(r, .08), 80, .0004), -4)); boom = sat(drop(92, 30, 1.1, 4.8, 12), 3); w = lambda sec, k, lo, hi, at=.004: unit(shape(bp(noise(r, sec), lo, hi), k, at)); rain = [(mix((bubble(r, r.uniform(500, 1700), .05), 0), (shape(bp(noise(r, .025), 1200, 7000), 150), -5)), r.uniform(-24, -11), .28 + r.exponential(.42)) for _ in range(95)]
    x = mix((pop, 0), (boom, -1), (w(1.1, 4.2, 320, 5200, .012), -3), (w(.5, 9, 1500, 9000), -8), (w(1.6, 2.6, 140, 900, .05), -7)); return mix((x, 0), (room(r, x, 1.7, .07, 1700), -10), *rain, *[(sat(drop(r.uniform(190, 300), 120, .10, 34), 1.6), r.uniform(-21, -13), .55 + .17 * k + r.uniform(0, .1)) for k in range(7)])


# ---------------------------------------------------------------- the beehive
def crackle(r, sec, rate, lo, hi, spread=(-20, -4)):
    parts = []; a = 0
    while a < sec: parts.append((shape(bp(noise(r, .022), lo, hi), r.uniform(170, 420), .0003), r.uniform(*spread), a)); a += r.exponential(1 / rate)
    return mix(*parts)
def hive_fuse():
    r = np.random.default_rng(21); sec = .82; t = t_(sec); h = unit(bp(noise(r, sec), 2600, 9600)) * (.55 + .45 * np.clip(lp(noise(r, sec), 30) * 12, -1, 1)) * np.interp(t, [0, .04, .5, sec], [0, .8, .9, 1.1]); return mix((h, -4), (crackle(r, sec, 95, 1500, 9000), 0), (shape(bp(noise(r, .10), 900, 6000), 38, .004), -3), (unit(lp(noise(r, sec), 420)) * np.interp(t, [0, sec], [.2, 1]), -13))
def hive_drop():
    r = np.random.default_rng(22); x = mix((speed(rec("hits/bfh1_wood_falling_01", length=1.0), .82), 0), (speed(rec("hits/bfh1_wood_hit_02", length=.5), .62), 0), (sat(drop(110, 40, .55, 9), 2.6), -1), (rec("hits/bfh1_wood_hit_03", length=.5), -5, .05), (rec("handling/creak2", length=.5), -13, .12), (shape(bp(noise(r, .5), 3000, 9000), 9, .01) * .6, -19, .02)); return mix((x, 0), (room(r, x, 1.0, .05, 2200), -13))
def hive_drums():
    """咚咚鏘, 咚咚鏘, over the roofs: only the low end arrives, and late."""
    r = np.random.default_rng(23); d = [decode(os.path.join(ROOT, "assets/Audio/Taiwan/temple_drum_%d.ogg" % k)) for k in (0, 1)]; gong = decode(os.path.join(ROOT, "assets/Audio/Taiwan/temple_gong.ogg"))[: int(2.2 * SR)]; gong = gong * np.exp(-2.0 * t_(len(gong) / SR)[: len(gong)])
    cym = lambda: unit(shape(bp(noise(r, .5), 2100, 8800), 8.5, .001) * (1 + .5 * np.sin(2 * np.pi * 34 * t_(.5)))); parts = []; beat = .245; a = 0.0
    for bar in range(5):
        for b, kind in enumerate("DDC-DdDC" if bar % 2 else "DDC-DDC-"):
            at = a + b * beat + r.normal(0, .006)
            if kind in "Dd": parts.append((d[0 if kind == "D" else 1], 0 if kind == "D" else -4, at))
            if kind == "C": parts += [(d[0], -2, at), (cym(), -5, at), (speed(gong, 1.4), -8, at)]
        a += 8 * beat
    x = mix(*parts); x = x[: int(5.6 * SR)] * np.interp(t_(5.6)[: int(5.6 * SR)][: len(x[: int(5.6 * SR)])], [0, 4.4, 5.6], [1, 1, 0]); return mix((lp(x, 1500), 0), (room(r, x, 2.6, .16, 900), -2), (bp(x, 1500, 4200), -13))
def whistle(r, sec, f0, f1, wob=.012):
    t = t_(sec); f = np.interp(t, [0, sec * .25, sec], [f0 * .8, f0, f1]) * (1 + wob * np.sin(2 * np.pi * 31 * t) + .02 * lp(noise(r, sec), 60)); a = np.minimum(1, t / .03) * (1 - t / sec) ** .55; return unit(tone(f, a) + .35 * tone(f * 2.01, a) + .9 * bp(noise(r, sec), max(300, f1 * .7), min(9800, f0 * 1.6)) * a)
def hive_whistle(i): r = np.random.default_rng(70 + i); s, a, b = [(.42, 3400, 2300), (.55, 2700, 3900), (.36, 4100, 2600), (.62, 2300, 1500)][i]; x = whistle(r, s, a, b); return mix((x, 0), (shape(bp(noise(r, .09), 400, 5200), 45, .001), -3), (room(r, x, .8, .06, 4200), -15))
def bang(r, k=1.0): return mix((sat(mix((shape(noise(r, .16), 38 / k, .0003), 0), (drop(170 * k, 48, .26, 15), 0)), 3), 0), (shape(hp(noise(r, .03), 2600), 190), -4))
def hive_pop(i):
    r = np.random.default_rng(80 + i); x = mix((bang(r, [1, 1.25, .85, 1.1, .72][i]), 0), (rec("impacts/gunshot_%d" % [2, 19, 20, 10, 6][i], length=.35), -5)); return mix((x, 0), (room(r, x, 1.1, .07, 2000), -9), (crackle(r, .35, 60, 1800, 9000, (-24, -10)), -5, .05))
def hive_roll():
    """The whole rack: it begins with a tearing sound, is a wall for a second and a half, and thins out into single cracks."""
    r = np.random.default_rng(24); parts = []; a = .02; dens = lambda s: np.interp(s, [0, .15, .4, 1.5, 1.9, 2.6, 3.4], [30, 90, 130, 130, 55, 16, 4]); src = [shape(speed(rec("guns/pistol_22", q, .12, onset=.2), 1.25), 26) for q in (.10, .56, .92, 1.36)] + [bang(r, k) for k in (1.3, 1.6, 1.1)]
    while a < 3.4: parts.append((shape(speed(src[r.integers(len(src))], r.uniform(.85, 1.7)), 20), r.uniform(-15, -2), a)); a += r.exponential(1 / dens(a))
    wh = [(whistle(r, r.uniform(.28, .6), r.uniform(2100, 4400), r.uniform(1500, 3800)), r.uniform(-19, -8), r.uniform(0, 1.6)) for _ in range(46)]; sec = 2.0; t = t_(sec); tear = unit(bp(noise(r, sec), 700, 7200)) * np.interp(t, [0, .06, 1.4, sec], [0, 1, .8, 0]); low = unit(lp(noise(r, sec), 140)) * np.interp(t, [0, .1, 1.4, sec], [0, 1, .9, 0]); x = mix((tear, -8), (low, -3), *parts, *wh); return mix((x, 0), (room(r, x, 1.9, .10, 1900), -9))
def hive_fall(): r = np.random.default_rng(25); x = mix((rec("hits/bfh1_wood_breaking_02", length=1.2), 0), (speed(rec("hits/bfh1_wood_falling_02", length=1.2), .8), -2, .05), (sat(drop(90, 36, .6, 8), 2.4), -2, .03), (shape(lp(noise(r, .8), 900), 6, .03), -9)); return mix((x, 0), (room(r, x, 1.1, .05, 1900), -13))

def hive_splash():
    """All that wood goes in: the slap, the hole closing over it, the water that comes back down, and what bubbles up."""
    r = np.random.default_rng(26); hit = mix((sat(drop(120, 38, .5, 8), 2.6), 0), (shape(bp(noise(r, .35), 260, 5200), 12, .002), 0), (speed(rec("hits/bfh1_wood_hit_02", length=.4), .7), -8))
    up = swept(r, 1.5, [(0, 700), (.3, 1500), (1, 420)], 1.3, [(0, .3), (.12, 1), (.45, .5), (1, 0)]); gulp = tone(curve(.42, [(0, 72), (1, 190)]), curve(.42, [(0, 0), (.3, 1), (1, 0)])); rain = [(shape(bp(noise(r, .03), 1200, 7000), 120), r.uniform(-26, -14), .35 + r.exponential(.45)) for _ in range(90)]
    return mix((hit, 0), (up, -4, .02), (gulp, -7, .16), *rain, *[(bubble(r, r.uniform(160, 520), r.uniform(.06, .12)), r.uniform(-22, -11), .45 + r.exponential(.5)) for _ in range(34)])


# ---------------------------------------------------------------- the five others
def shove():
    r = np.random.default_rng(90); x = mix((sat(drop(150, 38, .7, 7, 16), 3), 0), (swept(r, .55, [(0, 1500), (.25, 700), (1, 160)], 1.2, [(0, 1), (.2, .9), (1, 0)]), -3), (shape(noise(r, .12), 45, .001), -7), (speed(rec("impacts/impact_10", length=.6), .75), -6)); return mix((x, 0), (room(r, x, 1.1, .05, 1800), -11), (rec("handling/cloth4", length=.25), -14))
def lure_scream():
    r = np.random.default_rng(91); a = decode(os.path.join(ROOT, "assets/Audio/Infected/scream_1.ogg"))[: int(1.5 * SR)]; b = speed(decode(os.path.join(ROOT, "assets/Audio/Infected/scream_3.ogg"))[: int(1.5 * SR)], .72); x = mix((unit(a), -2), (unit(b), -4), (sat(unit(speed(a, .5))[: int(1.5 * SR)], 3), -10)); x = x * np.interp(t_(len(x) / SR), [0, .05, 1.0, len(x) / SR], [0, 1, .9, 0]); return mix((x, 0), (room(r, x, 1.8, .09, 2300), -8))
def lure_call():
    r = np.random.default_rng(92); sec = 1.7; t = t_(sec); f = curve(sec, [(0, 210), (.3, 330), (.7, 250), (1, 170)]) * (1 + .03 * np.sin(2 * np.pi * 5.2 * t)); a = curve(sec, [(0, 0), (.2, 1), (.7, .8), (1, 0)]); v = sum(tone(f * k, a) / k ** 1.2 for k in range(1, 9)); g = 1 + .5 * np.sin(2 * np.pi * np.cumsum(29 + 6 * lp(noise(r, sec), 3)) / SR); x = mix((unit(bp(v * g, 180, 1500)), 0), (unit(bp(noise(r, sec), 500, 1900)) * a, -13), (unit(lp(noise(r, sec), 200)) * a, -9)); return mix((x, 0), (room(r, x, 2.2, .11, 1500), -4))
def puppet_take():
    r = np.random.default_rng(93); s = lambda f, k: unit(modes(np.array([1, 2.01, 3.02, 4.05, 5.1]) * f, (3.2 * k, 5 * k, 8 * k, 12 * k, 18 * k), (1, .7, .5, .35, .2), 1.3, r)); parts = [(s(f, 1), -4 - i, .05 * i) for i, f in enumerate((311, 370, 466, 587, 622))]; cr = shape(bp(noise(r, .2), 1500, 6000), 22, .02); x = mix(*parts, (cr, -14), (sat(drop(110, 70, .5, 7), 2), -9, .1)); return mix((x, 0), (room(r, x, 1.7, .07, 2600), -9))
def regen_beat():
    r = np.random.default_rng(94); parts = []
    for b in range(5): parts += [(sat(drop(82, 42, .22, 17), 1.9), -b, .10 + b * .62), (sat(drop(70, 38, .20, 19), 1.7), -4 - b, .10 + b * .62 + .19)]
    wet = [(bubble(r, r.uniform(240, 700), .07), r.uniform(-24, -14), r.uniform(.2, 2.6)) for _ in range(18)]; return mix(*parts, *wet, (swept(r, 2.8, [(0, 300), (.5, 620), (1, 260)], 1.0, [(0, 0), (.4, .5), (1, 0)]), -19))
def sense_open():
    r = np.random.default_rng(95); sec = 1.9; t = t_(sec); a = curve(sec, [(0, 0), (.06, 1), (.35, .5), (1, 0)]); x = tone(np.full(len(t), 97.), a) + .6 * tone(np.full(len(t), 98.4), a) + .4 * tone(np.full(len(t), 146.), a); hum = sum(tone(np.full(len(t), 233. * k * (1 + .002 * k)), a) / k for k in (1, 2, 3)) * (1 + .6 * np.sin(2 * np.pi * 21 * t)); return mix((sat(x, 2) * a, 0), (unit(hum), -12), (swept(r, .5, [(0, 2600), (1, 240)], 1.1, [(0, .2), (.5, 1), (1, 0)]), -9), (unit(shape(bp(noise(r, sec), 2400, 5200), 1.6, .3)) * (.5 + .5 * np.sin(2 * np.pi * 47 * t)), -24))


ALL = {"shove": (shove, -12), "lure_scream": (lure_scream, -13), "lure_call": (lure_call, -16), "puppet_take": (puppet_take, -17), "regen_beat": (regen_beat, -21), "sense_open": (sense_open, -20), "slipper_raise": (slipper_raise, -21), "slipper_throw": (slipper_throw, -17), "slipper_wind": (slipper_wind, -23), "slipper_next": (slipper_next, -20), "slipper_catch": (slipper_catch, -17), "slipper_on": (slipper_on, -20),
       "stool_grab": (stool_grab, -20), "stool_wind": (stool_wind, -17), "stool_swing": (stool_swing, -14), "stool_shock": (stool_shock, -10), "stool_set": (stool_set, -18), "tea_shake": (tea_shake, -18), "vortex_open": (vortex_open, -14), "vortex_pull": (vortex_pull, -14), "vortex_slurp": (vortex_slurp, -14), "vortex_burst": (vortex_burst, -9),
       "hive_fuse": (hive_fuse, -19), "hive_drop": (hive_drop, -12), "hive_drums": (hive_drums, -19), "hive_roll": (hive_roll, -9), "hive_fall": (hive_fall, -14), "hive_splash": (hive_splash, -13)}
for fn, n, lv in ((slap, 4, -11), (uncle_shout, 3, -12), (stool_whack, 4, -10), (hive_whistle, 4, -18), (hive_pop, 5, -10)):
    for k in range(n): ALL["%s_%d" % (fn.__name__, k)] = ((lambda fn=fn, k=k: fn(k)), lv)
if __name__ == "__main__":
    for n, (fn, level) in ALL.items():
        if sys.argv[1:] and n not in sys.argv[1:] and n.rsplit("_", 1)[0] not in sys.argv[1:]: continue
        make("Powers/" + n, fn, level); print(n, flush=True)
