#!/usr/bin/env python3
"""WP-212: single sounds of the story's scenes, to assets/Audio/Story/. All of it synthesised but the truck's door, which is rubberduck's CC0 metal
hits (assets/open/sounds) in a steel box.
- phone_ring: four seconds of a handset's plain marimba-like ring, two short phrases, with its buzz against a pocket under it;
- line_cut: the line gone: a click, a breath of carrier, and the network's three falling tones;
- ship_horn, lamp_clack, shutter_up, coffee, cabin: what is heard in the endings (EndFilm): a ship leaving, a strip light's starter, the
  shop's shutter, its coffee machine, and six seconds of a light aircraft from within;
- busy_tone, mop, cup_down: the last shift (WP-258): an engaged line out of a handset, a wet mop to and fro over tiles for three seconds, a paper bowl set down;
- truck_bang: a fist on the inside of a catering truck's door, in a hurry; truck_door: the door run up on its rollers.
Mono 22.05 kHz, Ogg Vorbis. Seeded. Usage (project root): python3 tools/audio/make_story.py [names]
"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_weapons import ROOT, SR, t_, bp, lp, hp, mix, at, noise, ring, write
from make_boat import take


def bar(f, sec=.5):
    """One wooden bar of the ring."""
    t = t_(sec); return (np.sin(2 * np.pi * f * t) * np.exp(-9 * t) + .35 * np.sin(2 * np.pi * f * 3.93 * t) * np.exp(-26 * t) + .12 * np.sin(2 * np.pi * f * 9.2 * t) * np.exp(-60 * t)) * np.minimum(1, t / .002)


def buzz(r, sec):
    t = t_(sec); x = np.sign(np.sin(2 * np.pi * 156 * t)) * .5 + noise(r, sec) * .25; return bp(x, 120, 900) * (np.minimum(1, t / .03) * np.minimum(1, (sec - t) / .05))


def ring_(r):
    N = 4.1; tune = [(0, 659.3), (.14, 880.0), (.28, 987.8), (.42, 880.0), (.70, 659.3), (.84, 880.0), (.98, 1174.7)]; out = []
    for phrase in (0.0, 2.05):
        out += [(at(bar(f), phrase + s, N), .75) for s, f in tune]; out += [(at(buzz(r, .62), phrase + b, N), .16) for b in (0.0, .80)]
    return hp(mix(*out), 220)


def cut(r):
    N = 2.9; out = [(at(noise(r, .012), 0, N), .7), (at(bp(noise(r, .45), 300, 2600) * np.exp(-5 * t_(.45)), .02, N), .10)]
    for i, f in enumerate((950.0, 1400.0, 1800.0)): t = t_(.33); out.append((at(np.sin(2 * np.pi * f * .72 * t) * np.minimum(1, np.minimum(t, .33 - t) / .008), .75 + .34 * i, N), .32))
    return lp(hp(mix(*out), 260), 3200)


def bang(r):
    out = []
    for i, s in enumerate((0, .21, .40, .62, 1.12, 1.30, 1.49)):
        x = mix((take("mw_metal_hit_0%d" % (1 + i % 3), k=.62 + .03 * (i % 4)), 1.0), (ring(r, 118 + 5 * (i % 3), [1.0, 1.72, 2.61, 3.4], .6, 9), .6)); out.append((at(lp(x, 1300) / np.abs(x).max(), s, 2.3), .7 + .3 * r.random()))
    return mix(*out)


def door(r):
    N = 1.9; t = t_(1.15); rattle = bp(noise(r, 1.15), 500, 4200) * (.35 + .65 * (np.sin(2 * np.pi * (14 + 9 * t) * t) > .2)) * np.sin(np.pi * np.minimum(1, t / 1.15)) ** .6
    return mix((at(take("mw_metal_hit_02", k=.9), 0, N), .5), (at(rattle, .10, N), .5), (at(lp(take("mw_metal_hit_01", k=.55), 1500), 1.22, N), 1.0))


def horn(r):
    N = 5.4; t = t_(4.6); env = np.minimum(1, t / .35) * np.minimum(1, (4.6 - t) / 1.1)
    x = sum(a * np.sin(2 * np.pi * f * t + .6 * np.sin(2 * np.pi * .7 * t)) for f, a in ((73.4, 1.0), (92.5, .8), (110.0, .7), (146.8, .5), (220.2, .28), (293.6, .16))); x = np.tanh(1.6 * x) * env
    return mix((at(lp(x, 900), 0, N), 1.0), (at(lp(x, 420), .55, N), .35), (at(lp(x, 260), 1.15 - .4, N), .18))


def clack(r):
    N = .9; return mix((at(ring(r, 640, [1.0, 2.3, 3.9], .10, 60), 0, N), .8), (at(hp(noise(r, .02), 1500), 0, N), .5), (at(ring(r, 520, [1.0, 2.2, 3.6], .10, 60), .17, N), .5), (at(bp(np.sin(2 * np.pi * 120 * t_(.55)) + .4 * noise(r, .55), 90, 1500) * np.exp(-6 * t_(.55)), .22, N), .10))


def shutter(r):
    N = 4.4; t = t_(3.5); f = 9 + 5 * np.sin(np.pi * t / 3.5); rattle = bp(noise(r, 3.5), 350, 5200) * (.25 + .75 * np.maximum(0, np.sin(2 * np.pi * np.cumsum(f) / SR)) ** 6) * np.minimum(1, t / .15) * np.minimum(1, (3.5 - t) / .2)
    return mix((at(take("mw_metal_hit_03", k=.8), 0, N), .35), (at(rattle, .12, N), .8), (at(lp(take("mw_metal_hit_01", k=.6), 1900), 3.62, N), .9))


def coffee(r):
    N = 5.2; t = t_(4.4); grind = bp(noise(r, 1.5) + .6 * np.sign(np.sin(2 * np.pi * 96 * t_(1.5))), 160, 3400) * np.minimum(1, t_(1.5) / .08) * np.minimum(1, (1.5 - t_(1.5)) / .12)
    pour = bp(noise(r, 2.7), 700, 5200) * (.6 + .4 * np.sin(2 * np.pi * 7.3 * t_(2.7) + np.sin(2 * np.pi * 1.7 * t_(2.7)))) * np.minimum(1, t_(2.7) / .3) * np.minimum(1, (2.7 - t_(2.7)) / .7)
    return mix((at(grind, 0, N), .42), (at(pour, 1.75, N), .20), (at(np.sin(2 * np.pi * 1320 * t_(.13)) * np.exp(-9 * t_(.13)), 4.6, N), .22))


def cabin(r):
    N = 6.0; t = t_(N); k = np.zeros_like(t)
    for h, a in ((1, 1.0), (2, .75), (3, .55), (4, .35), (6, .22), (8, .12)): k += a * np.sin(2 * np.pi * 39.0 * h * t + h)      # whole turns in six seconds: it loops
    w = lp(noise(r, N + .5), 700); n = int(.5 * SR); body = w[:len(t)].copy(); body[:n] = body[:n] * np.linspace(0, 1, n) + w[len(t):len(t) + n] * np.linspace(1, 0, n)
    return np.tanh(1.2 * k) * .8 + body * .5


def busy(r):
    """Half a second on, half a second off (480 and 620 Hz), as thin as an earpiece held away from the ear; the handset taken off first."""
    N = 4.6; t = t_(.5); e = np.minimum(1, np.minimum(t, .5 - t) / .006); tone = np.tanh(1.5 * (np.sin(2 * np.pi * 480 * t) + np.sin(2 * np.pi * 620 * t))) * e
    lift = mix((bp(noise(r, .05), 900, 5000) * np.exp(-70 * t_(.05)), 1.0), (at(ring(r, 410, [1.0, 2.4, 4.1], .06, 70), .0, .08), .5)); x = mix(*[(at(tone, .55 + k, N), .5) for k in range(4)], (at(bp(noise(r, 3.9), 400, 3000), .35, N), .012))
    return mix((bp(x, 420, 3300), 1.0), (at(lift, .05, N), .5))


def mopping(r):
    """Six strokes of wet cords over tiles, and the drops between them."""
    N = 3.2; out = []
    for k in range(6):
        d = .42 + .05 * r.random(); t = t_(d); s = np.sin(np.pi * t / d) ** 1.3; rub = bp(noise(r, d), 260 + 60 * (k % 2), 2100) * s; wet = hp(noise(r, d), 2600) * s * (.5 + .5 * (bp(noise(r, d), 20, 60) > .0))
        out += [(at(rub, .06 + k * .505, N), .8 + .15 * r.random()), (at(wet, .06 + k * .505, N), .20)]
        for _ in range(3): q = t_(.035); f = r.uniform(900, 2300); out.append((at(np.sin(2 * np.pi * f * q * (1 + 6 * q)) * np.exp(-90 * q), min(N - .05, .1 + k * .505 + r.uniform(0, .45)), N), .05))
    return lp(mix(*out), 6500)


def cup(r):
    """A paper bowl of dry noodles on a shelf's sheet steel."""
    N = .28; return mix((lp(ring(r, 205, [1.0, 1.9, 3.1], .16, 42), 1600), .8), (bp(noise(r, .07), 700, 4200) * np.exp(-55 * t_(.07)), .55), (at(bp(noise(r, .09), 1800, 6500) * np.exp(-40 * t_(.09)), .035, N), .18), (np.zeros(int(N * SR)), 1))


SOUNDS = {"phone_ring": ring_, "line_cut": cut, "truck_bang": bang, "truck_door": door, "ship_horn": horn, "lamp_clack": clack, "shutter_up": shutter, "coffee": coffee, "cabin": cabin, "busy_tone": busy, "mop": mopping, "cup_down": cup}

if __name__ == "__main__":
    for i, (name, fn) in enumerate(SOUNDS.items()):
        if sys.argv[1:] and name not in sys.argv[1:]: continue
        out = os.path.join(ROOT, "assets/Audio/Story", name + ".ogg"); os.makedirs(os.path.dirname(out), exist_ok=True); x = fn(np.random.default_rng(21200 + i)); e = int(.02 * SR); x[-e:] *= 1.0 if name == "cabin" else np.linspace(1, 0, e); write(out, x)
    print("%d sounds" % (len(sys.argv[1:]) or len(SOUNDS)))
