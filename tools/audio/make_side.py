#!/usr/bin/env python3
"""WP-215: the side stories' own sounds, to assets/Audio/Story/. All synthesised.
- cat_sing_0 to _2: what the General has to say, three ways: a long complaint, a question, a grievance of three verses; cat_purr: 4 s, loops;
- cups_ring: four seconds of a table of bowls and cups in an earthquake, the building under it; stomach: a large iced milk tea, two minutes later;
- steps_rest: old knees on a stone stair, three landings, a rest on each; coins_note: two banknotes counted; genset_cough: a generator that coughs and stops;
- shop_bell, gong_small, whistle_two, oars (loops), bail, trolley_squeak (loops), pen_name: the stories by the sea (0258);
- roach_wings (loops), slipper_slap, dice_bowl, pop_crank (loops), pop_bang, glass_break: the easy errands (0259);
- chairs: thirty-one pushed back at once; chalk; steps_many: a class that tries not to be heard, loops; tape_turn: a cassette turned over; knocks: on a wall.
Mono 22.05 kHz, Ogg Vorbis. Seeded. Usage (project root): python3 tools/audio/make_side.py [name...]"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from layers import SR, t_, bp, lp, hp, noise, room, shape, mix, make, sat, drop
from scipy import signal


def curve(sec, pts): t = t_(sec); return np.interp(t, [p[0] * sec for p in pts], [p[1] for p in pts])


def voice(r, sec, f0, mouth, growl=0.0, breath=.05):
    """A cat's: [f0] in Hz along the way, [mouth] 0 (shut, 'm') to 1 (open, 'a') and back to a round 'u'."""
    n = int(sec * SR); f = curve(sec, f0) * (1 + .012 * np.sin(2 * np.pi * 6.1 * t_(sec)) + .006 * lp(noise(r, sec), 18)); ph = np.cumsum(f) / SR; src = np.zeros(n)
    for k in range(1, 18): src += np.sin(2 * np.pi * k * ph + k * .7) / k ** 1.05 * (f * k < SR * .46)
    if growl: src *= 1 + growl * np.sin(2 * np.pi * np.cumsum(27 + 5 * lp(noise(r, sec), 4)) / SR)
    src += breath * noise(r, sec); m = curve(sec, mouth); out = np.zeros(n); hop = 256; w = np.hanning(hop * 2)
    for a in range(0, n - hop * 2, hop):       # the mouth moves: short pieces, each through its own three resonances
        o = m[a]; x = src[a: a + hop * 2 + 600]; y = np.zeros(hop * 2)
        for fc, bw, g in ((520 + 780 * o, 170, 1.0), (1250 + 1150 * o, 230, .75 * (.25 + o)), (3150 + 350 * o, 420, .30 * (.2 + o))):
            q = np.exp(-np.pi * bw / SR); c = 2 * q * np.cos(2 * np.pi * fc / SR); s0 = max(a - 400, 0); z = signal.lfilter([1 - q], [1, -c, q * q], src[s0: a + hop * 2]); y += g * z[a - s0:] * (1 - q)
        out[a: a + hop * 2] += y * w
    return out / np.max(np.abs(out)) * np.minimum(1, t_(sec) / .05) * np.minimum(1, (sec - t_(sec)) / .16)


def cat_sing_0():
    r = np.random.default_rng(1); x = voice(r, 1.75, [(0, 430), (.18, 640), (.45, 690), (.75, 560), (1, 380)], [(0, 0), (.16, .75), (.5, 1), (.8, .45), (1, .1)], .16); return mix((x, 0), (room(r, x, .5, .02), -15))
def cat_sing_1():
    r = np.random.default_rng(2); x = voice(r, .95, [(0, 480), (.4, 560), (.75, 760), (1, 830)], [(0, 0), (.3, .8), (.7, .9), (1, .35)], .05); return mix((x, 0), (room(r, x, .5, .02), -15))
def cat_sing_2():
    r = np.random.default_rng(3); parts = []; at = 0
    for sec, k in ((.8, 1.0), (.7, 1.08), (1.5, .92)): parts.append((voice(r, sec, [(0, 400 * k), (.25, 610 * k), (.6, 650 * k), (1, 390 * k)], [(0, .05), (.2, .9), (.6, 1), (1, .1)], .34), 0, at)); at += sec + .22
    x = mix(*parts); return mix((x, 0), (room(r, x, .5, .02), -15))


def cat_purr():
    r = np.random.default_rng(4); sec = 4.0; t = t_(sec); beat = 25.0; e = np.maximum(0, np.sin(2 * np.pi * beat * t)) ** 3; breath_ = .55 + .45 * np.sin(2 * np.pi * t / 2.0 - 1.2); x = noise(r, sec); y = bp(x, 90, 420) * e + .25 * bp(x, 500, 1400) * e * (np.sin(2 * np.pi * t / 2.0 - 1.2) > 0); y *= breath_
    m = int(.12 * SR); y[:m] = y[:m] * np.linspace(0, 1, m) + y[-m:] * np.linspace(1, 0, m); return y[:-m]


def cups_ring():
    r = np.random.default_rng(5); sec = 4.6; t = t_(sec); env = np.interp(t, [0, .5, 1.6, 3.2, 4.3, 4.6], [0, .8, 1, .7, .12, 0]); out = np.zeros(len(t))
    for c in range(7):       # seven cups, each with its own ring, knocked together as the table goes to and fro
        f = r.uniform(1900, 4600); q = .13 * sum(g * np.sin(2 * np.pi * f * k * t_(.35)) * np.exp(-d * t_(.35)) for k, g, d in ((1, 1, 17), (2.41, .5, 30), (4.3, .25, 60))); a = r.uniform(0, .2)
        while a < sec - .4: i = int(a * SR); out[i: i + len(q)] += q * env[i] * r.uniform(.3, 1); a += r.uniform(.055, .26) / (.4 + env[i])
    low = lp(noise(r, sec), 48, 4); low = low / np.abs(low).max() * env; wood = bp(noise(r, sec), 180, 520) * env * (.4 + .6 * np.maximum(0, np.sin(2 * np.pi * 3.1 * t)) ** 6); wood /= np.abs(wood).max(); return mix((out / np.abs(out).max(), 0), (sat(low, 2) * env, -7), (wood, -13))


def stomach():
    r = np.random.default_rng(6); sec = 2.3; t = t_(sec); out = np.zeros(len(t))
    for a, d, f0, f1 in ((.0, .55, 140, 90), (.42, .7, 95, 210), (.95, .35, 180, 120), (1.25, .8, 110, 70)):
        n = int(d * SR); tt = np.arange(n) / SR; f = np.linspace(f0, f1, n) * (1 + .25 * np.sin(2 * np.pi * 11 * tt)); x = np.sin(2 * np.pi * np.cumsum(f) / SR) * (.55 + .45 * np.sign(np.sin(2 * np.pi * np.linspace(17, 29, n) * tt))) * np.sin(np.pi * tt / d) ** .6; i = int(a * SR); out[i: i + n] += x[: len(out) - i]
    return sat(lp(out, 900), 2.5)


def steps_rest():
    r = np.random.default_rng(7); parts = []; at = 0.0
    for flight in range(3):
        for k in range(6 if flight < 2 else 4): s = shape(bp(noise(r, .22), 160, 1500), 34) * r.uniform(.7, 1); scuff = shape(hp(noise(r, .3), 1800), 16, .05) * .12; parts += [(mix((s, 0), (drop(105, 62, .2, 26), -2), (scuff, 0, .05)), r.uniform(-3, 0), at)]; at += r.uniform(.62, .80)
        parts.append((bp(noise(r, .8), 500, 2300) * np.sin(np.pi * t_(.8) / .8) ** 2 * .10, 0, at + .1)); at += 1.35
    x = mix(*parts); return mix((x, 0), (room(r, x, .9, .03, 1500), -9))


def notes_count(): r = np.random.default_rng(8); return mix(*[(shape(bp(noise(r, .16), 1400, 7000), 26, .012), g, a) for a, g in ((0, 0), (.11, -7), (.62, -1), (.75, -8))])


def genset_cough():
    r = np.random.default_rng(9); sec = 3.4; t = t_(sec); f = np.interp(t, [0, .9, 1.2, 1.7, 2.2, 3.0, 3.4], [47, 46, 30, 41, 24, 9, 4]); ph = np.cumsum(f) / SR; pulse = np.maximum(0, np.sin(2 * np.pi * ph)) ** 6; miss = np.interp(t, [0, .9, 1.0, 1.25, 1.35, 1.9, 2.0, 2.2, 3.1, 3.4], [1, 1, .1, .1, 1, 1, .2, .8, .5, 0]); x = (bp(noise(r, sec), 60, 700) + .4 * lp(noise(r, sec), 2500)) * pulse * miss; bang = shape(lp(noise(r, .4), 1200), 16); return mix((sat(x, 3) * (miss > 0), 0), (bang, -2, 1.28), (bang * .8, -4, 2.05))



def chairs():
    """Thirty-one chairs pushed back on terrazzo, nearly together."""
    r = np.random.default_rng(10); parts = []
    for k in range(31):
        d = r.uniform(.28, .55); n = int(d * SR); tt = np.arange(n) / SR; f = r.uniform(240, 620) * (1 + .22 * np.sin(2 * np.pi * r.uniform(5, 11) * tt)); st = np.sign(np.sin(2 * np.pi * np.cumsum(f) / SR)) * (.6 + .4 * noise(r, d)[:n]); e = np.sin(np.pi * tt / d) ** .7
        x = (.5 * bp(st, 300, 2600) + .7 * bp(noise(r, d)[:n], 500, 3600)) * e; parts.append((x, r.uniform(-11, -3), max(0, r.normal(.42, .16)))); parts.append((shape(bp(noise(r, .1), 200, 1900), 60), r.uniform(-12, -4), max(0, r.normal(.42, .16)) + d))
    x = mix(*parts); return mix((x, 0), (room(r, x, .7, .025, 2600), -10))


def chalk():
    """A number rubbed out with the ball of the hand, and another written: two strokes, three strokes."""
    r = np.random.default_rng(11); parts = [(bp(noise(r, .22), 700, 3200) * np.sin(np.pi * t_(.22) / .22) * .35, 0, .02 + k * .20) for k in range(4)]; at = 1.5
    for d in (.16, .26, .22, .14, .24): x = bp(noise(r, d), 2200, 7000) * (np.sin(np.pi * t_(d) / d) ** .5) * .5; parts += [(shape(bp(noise(r, .05), 900, 5200), 90), -2, at), (x, -4, at + .01)]; at += d + r.uniform(.07, .16)
    return mix(*parts)


def steps_many():
    """Thirty-one pairs of canvas shoes trying not to be heard: 4 s, loops."""
    r = np.random.default_rng(12); sec = 4.0; out = np.zeros(int((sec + .4) * SR))
    for k in range(31):
        at = r.uniform(0, .52); g = r.uniform(.25, 1)
        while at < sec: x = shape(bp(noise(r, .16), 260, 2200), 38, .012) * g * r.uniform(.5, 1); i = int(at * SR); out[i: i + len(x)] += x; at += .52 + r.normal(0, .02)
    m = int(sec * SR); y = out[:m].copy(); y[:len(out) - m] += out[m:]; return lp(y, 3000)


def tape_turn():
    """A cassette taken out, turned over, put back; the key goes down."""
    r = np.random.default_rng(13); clk = lambda f, d: mix((shape(bp(noise(r, .05), f, f * 3.2), d), 0), (drop(f * .5, f * .3, .05, 70), -6)); return mix((clk(900, 80), 0, 0), (clk(1500, 110), -4, .09), (clk(2300, 140), -9, .55), (clk(1700, 120), -8, .80), (clk(1300, 90), -3, 1.15), (clk(700, 60), 0, 1.75), (hp(noise(r, .9), 2600) * .03 * np.minimum(1, t_(.9) / .2), 0, 1.8))


def knocks():
    """Three knocks on a brick wall, from the other side."""
    r = np.random.default_rng(14); return mix(*[(mix((drop(150, 88, .16, 26), 0), (shape(bp(noise(r, .07), 220, 900), 60), -7)), g, a) for a, g in ((0, -1), (.36, 0), (.74, -.5))])


def shop_bell():
    """A brass bell on a spring over a shop's door: three quick strokes and what is left of them."""
    r = np.random.default_rng(15); f = 1870; ring = lambda g, d: sum(a * np.sin(2 * np.pi * f * k * t_(1.5) + p) * np.exp(-q * t_(1.5)) for k, a, q, p in ((1, 1, 3.6, 0), (1.006, .5, 3.9, 1), (2.02, .55, 6.5, .4), (2.74, .5, 8, 0), (3.76, .32, 12, 2), (5.4, .2, 20, 1))) * g
    return mix(*[(np.concatenate([ring(1, 0), np.zeros(1)]) + 0, g, a) for a, g in ((0, 0), (.115, -3), (.21, -5), (.36, -10), (.55, -15))], (shape(hp(noise(r, .04), 3000), 120), -14, 0))


def gong_small():
    """A small gong on a table, struck once."""
    r = np.random.default_rng(16); t = t_(4.5); x = sum(a * np.sin(2 * np.pi * f * (1 + .010 * np.exp(-3 * t)) * t + p) * np.exp(-q * t) for f, a, q, p in ((392, 1, .85, 0), (397.4, .7, .9, 1), (611, .55, 1.3, .3), (903, .5, 1.9, 2), (1278, .34, 2.7, .7), (1741, .25, 3.9, 0), (2530, .16, 6, 1)))
    x *= 1 - .45 * np.exp(-t / .02); return mix((x, 0), (shape(bp(noise(r, .09), 500, 3800), 45), -10), (room(r, x, 1.4, .04, 2200), -16))


WHISTLE = ((659.3, .05, .55), (784.0, .66, .26))      # E, G: make_music.py radio_song, an octave up


def whistle_two():
    """The first two notes of the song Lulu plays, whistled; the second is cut short."""
    r = np.random.default_rng(17); out = np.zeros(int(1.5 * SR))
    for f, a, d in WHISTLE:
        n = int(d * SR); tt = np.arange(n) / SR; ff = f * (1 - .035 * np.exp(-tt * 22) + .006 * np.sin(2 * np.pi * 5.6 * tt) * np.minimum(1, tt / .2)); x = np.sin(2 * np.pi * np.cumsum(ff) / SR) + .05 * np.sin(4 * np.pi * np.cumsum(ff) / SR); b = bp(noise(r, d + .01)[:n], f * .8, f * 1.3) * .22; i = int(a * SR)
        out[i: i + n] += (x + b) * np.minimum(1, tt / .05) * np.minimum(1, (d - tt) / .04)
    return mix((out, 0), (room(r, out, .8, .03, 3000), -14))


def oars():
    """Two strokes of a pair of oars, badly together: creak, dip, pull, drip. 5.2 s, loops."""
    r = np.random.default_rng(18); parts = []
    for k in range(2):
        at = .15 + k * 2.6
        for s in (0, .13 + .05 * k):
            creak = bp(np.sign(np.sin(2 * np.pi * np.cumsum(np.interp(t_(.5), [0, .5], [58, 92])) / SR)) * noise(r, .5), 300, 1500) * np.sin(np.pi * t_(.5) / .5); dip = shape(bp(noise(r, .5), 260, 1700), 12, .02); pull = lp(noise(r, 1.1), 620) * np.sin(np.pi * t_(1.1) / 1.1) ** 1.4; pull /= np.abs(pull).max()
            parts += [(creak, -13 - 3 * k, at + s), (dip, -5 - 2 * (s > 0), at + .42 + s), (pull, -6, at + .5 + s)]
        parts += [(shape(np.sin(2 * np.pi * np.interp(t_(.09), [0, .09], [900 + 300 * j, 1700 + 300 * j]) * t_(.09)), 38, .004), -19 - j, at + 1.75 + j * .17 + r.uniform(0, .05)) for j in range(4)]
    x = mix(*parts); y = np.zeros(int(5.2 * SR)); m = min(len(x), len(y)); y[:m] = x[:m]; y[:max(0, len(x) - m)] += x[m:][:len(y)]; w = lp(noise(r, 5.2), 320); w /= np.abs(w).max(); k = int(.3 * SR); y = y + w * .10; y[:k] = y[:k] * np.linspace(0, 1, k) + y[-k:] * np.linspace(1, 0, k); return y[:-k]


def bail():
    """A tin scooped along a boat's boards and emptied over the side."""
    r = np.random.default_rng(19); a = bp(noise(r, .5), 700, 3800) * np.sin(np.pi * t_(.5) / .5) ** 2; b = bp(noise(r, .9), 300, 2600) * shape(np.ones(int(.9 * SR)), 5, .03)[:int(.9 * SR)]; return mix((a / np.abs(a).max(), -6, 0), (drop(520, 480, .15, 40), -17, .12), (b / np.abs(b).max(), 0, .75), *[(shape(np.sin(2 * np.pi * np.interp(t_(.1), [0, .1], [700, 1500]) * t_(.1)), 34, .004), -13, 1.0 + .12 * k) for k in range(4)])


def trolley_squeak():
    """A trolley's four wheels over old concrete, one of them unhappy: 3.2 s, loops."""
    r = np.random.default_rng(20); sec = 3.2; t = t_(sec + .3); roll = bp(noise(r, sec + .3), 70, 700) * (.7 + .3 * np.sin(2 * np.pi * 2.5 * t)); roll /= np.abs(roll).max(); e = np.maximum(0, np.sin(2 * np.pi * 1.25 * t)) ** 5; f = 1320 + 240 * np.sin(2 * np.pi * 1.25 * t + 1.0); q = (np.sin(2 * np.pi * np.cumsum(f) / SR) + .5 * np.sin(4 * np.pi * np.cumsum(f) / SR + 1)) * e
    x = mix((roll, 0), (q, -8), *[(shape(bp(noise(r, .1), 160, 1200), 50), -7, a) for a in (.4, 1.2, 2.0, 2.8)])[:int((sec + .3) * SR)]; k = int(.3 * SR); y = x.copy(); y[:k] = y[:k] * np.linspace(0, 1, k) + y[-k:] * np.linspace(1, 0, k); return y[:-k]


def pen_name():
    """The cap comes off a pen; three characters, slowly, on paper pinned to a wall."""
    r = np.random.default_rng(21); parts = [(shape(bp(noise(r, .05), 1800, 7000), 120), -3, 0), (drop(900, 700, .04, 110), -9, .005)]; at = .9
    for c in range(3):
        for k in range(5 + c): d = r.uniform(.07, .19); parts.append((bp(noise(r, d), 2400, 8000) * np.sin(np.pi * t_(d) / d) ** .7 * .5, r.uniform(-9, -5), at)); at += d + r.uniform(.05, .12)
        at += .45
    return mix(*parts)


def roach_wings():
    """A large cockroach on the wing, close by: a dry flutter that changes its mind. 2.4 s, loops."""
    r = np.random.default_rng(31); sec = 2.7; t = t_(sec); f = 27 + 7 * lp(noise(r, sec), 3) + 5 * np.sin(2 * np.pi * .83 * t); g = (np.maximum(0, np.sin(2 * np.pi * np.cumsum(f) / SR)) ** 3) * (.65 + .35 * np.sin(2 * np.pi * 1.7 * t + 1)); x = mix((bp(noise(r, sec), 900, 6200) * g, 0), (bp(noise(r, sec), 140, 520) * g, -5))[:int(sec * SR)]
    k = int(.3 * SR); y = x.copy(); y[:k] = y[:k] * np.linspace(0, 1, k) + y[-k:] * np.linspace(1, 0, k); return y[:-k]


def slipper_slap():
    """A plastic slipper flat on a tiled wall, and something small that comes down after it."""
    r = np.random.default_rng(32); a = shape(bp(noise(r, .22), 420, 7600), 44, .0008); b = drop(230, 120, .12, 40); x = mix((a, 0), (b, -5), (shape(bp(noise(r, .05), 1500, 9000), 130), -4, .003)); return mix((x, 0), (room(r, x, .55, .02, 4200), -13), (shape(hp(noise(r, .03), 2500), 170), -24, .62))


def _china(r, f, q, sec=.5): t = t_(sec); return sum(a * np.sin(2 * np.pi * f * k * t + p) * np.exp(-q * m * t) for k, a, m, p in ((1, 1, 1, 0), (2.31, .7, 1.4, 1), (3.94, .5, 2.0, .4), (5.7, .3, 2.9, 2)))


def dice_bowl():
    """Four dice in a china bowl: thrown, round and round, and down."""
    r = np.random.default_rng(33); parts = []
    for d in range(4):
        at = r.uniform(0, .05); gap = r.uniform(.045, .07)
        while at < 1.55:
            parts.append((_china(r, r.uniform(2300, 3300), r.uniform(26, 44), .22) * r.uniform(.5, 1), -3 - 13 * at / 1.55 + r.uniform(-3, 2), at)); parts.append((shape(hp(noise(r, .012), 3000), 330), -13, at)); at += gap * r.uniform(.6, 1.5); gap *= 1.055
    return mix(*parts, (_china(r, 1480, 7, 1.2), -13, .02))


def pop_crank():
    """An iron pot turned on its axle over a gas flame: creak, scrape, the rice running round inside. 4 s, loops."""
    r = np.random.default_rng(34); sec = 4.3; t = t_(sec); w = .5 + .5 * np.sin(2 * np.pi * .75 * t); rice = bp(noise(r, sec), 2200, 8200) * (.25 + .75 * w ** 2); fire = lp(noise(r, sec), 420); fire /= np.abs(fire).max(); cr = np.maximum(0, np.sin(2 * np.pi * .75 * t + .8)) ** 9 * np.sin(2 * np.pi * np.cumsum(410 + 130 * np.sin(2 * np.pi * .75 * t)) / SR); x = mix((rice, -8), (fire, -3), (cr, -10), *[(drop(330, 250, .05, 70), -15, a) for a in np.arange(.3, 4.0, 1.3333)])[:int(sec * SR)]
    k = int(.3 * SR); y = x.copy(); y[:k] = y[:k] * np.linspace(0, 1, k) + y[-k:] * np.linspace(1, 0, k); return y[:-k]


def pop_bang():
    """The pot is opened: one bang, louder than any gun, the street after it, and rice raining into a wire basket."""
    r = np.random.default_rng(35); a = sat(mix((shape(noise(r, .5), 17, .0005), 0), (drop(95, 34, .7, 7), 2), (shape(lp(noise(r, 1.2), 300), 5.5), -1)), 3.2); x = mix((a, 0), (shape(bp(noise(r, 1.6), 200, 3000), 3.4, .02), -13, .03)); rain = bp(noise(r, 1.5), 2600, 9000) * np.repeat(r.random(int(1.5 * SR) // 60 + 1) ** 7, 60)[:int(1.5 * SR)] * np.exp(-1.9 * t_(1.5))
    return mix((x, 0), (room(r, x, 2.6, .09, 1500), -9), (room(r, x, 1.2, .31, 900), -14, .3), (rain / np.abs(rain).max(), -19, .16))


def glass_break():
    """A pane as large as a man's chest, struck once: the crack, the sheet, the pieces on a tiled floor."""
    r = np.random.default_rng(36); parts = [(shape(hp(noise(r, .25), 1700), 24, .0006), 0, 0), (drop(180, 90, .12, 34), -8, 0)]
    for k in range(46): at = .05 + r.exponential(.24); parts.append((_china(r, r.uniform(2600, 7200), r.uniform(18, 60), .3), -9 - 9 * min(at, 1.4) + r.uniform(-6, 2), min(at, 1.7)))
    x = mix(*parts); return mix((x, 0), (room(r, x, .8, .03, 3800), -15))


ALL = {"roach_wings": (roach_wings, -23), "slipper_slap": (slipper_slap, -15), "dice_bowl": (dice_bowl, -20), "pop_crank": (pop_crank, -24), "pop_bang": (pop_bang, -9), "glass_break": (glass_break, -15), "shop_bell": (shop_bell, -22), "gong_small": (gong_small, -17), "whistle_two": (whistle_two, -22), "oars": (oars, -24), "bail": (bail, -21), "trolley_squeak": (trolley_squeak, -22), "pen_name": (pen_name, -26), "chairs": (chairs, -19), "chalk": (chalk, -24), "steps_many": (steps_many, -27), "tape_turn": (tape_turn, -21), "knocks": (knocks, -18), "cat_sing_0": (cat_sing_0, -17), "cat_sing_1": (cat_sing_1, -18), "cat_sing_2": (cat_sing_2, -17), "cat_purr": (cat_purr, -27), "cups_ring": (cups_ring, -20), "stomach": (stomach, -21), "steps_rest": (steps_rest, -21), "notes_count": (notes_count, -25), "genset_cough": (genset_cough, -16)}
for n, (fn, level) in ALL.items():
    if sys.argv[1:] and n not in sys.argv[1:]: continue
    make("Story/" + n, fn, level); print(n)
