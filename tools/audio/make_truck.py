#!/usr/bin/env python3
"""WP-172: the garbage truck's tunes and the convenience store's door (project-owned renderings, all synthesised), to
assets/Audio/Ambience/:
- maidens_prayer: the theme of Tekla Badarzewska's "A Maiden's Prayer" (1856, public domain) as the trucks play it, a
  seamless loop; fur_elise stays as make_fur_elise.py makes it (Beethoven, public domain);
- maidens_prayer_worn, fur_elise_worn: a truck left running for weeks: the pitch sags, the horn rattles and cuts out;
- far_truck_maiden, far_truck_elise: the same tunes from some streets away, off the walls;
- store_chime: the door of a convenience store, a melody of our own (NOT FamilyMart's, which is Yasushi Inada's of 1978
  and protected); store_chime_dingdong: the plain two-tone bell; store_chime_dying: the first on a failing battery.
Seeded. Mono 22.05 kHz. Usage (from the project root): python3 tools/audio/make_truck.py"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from layers import ROOT, SR, t_, noise, lp, hp, bp, loud, limit, save, finish, mix
import make_fur_elise as elise

NAMES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
T, D = 1 / 3, 2 / 3
RHYTHM = [T] * 6 + [1.5, 0.5, D, T, T, T, T, 1, 1]
# The theme in C (sounded in E flat, the piece's key): four phrases of two bars.
P1 = "C3 G4 C5 E5 G5 C6 E6 D6 D6 C6 C6 B5 A5 A5 -"
P2 = "G3 B3 D4 G4 B4 D5 B5 A5 A5 G5 G5 F5 E5 E5 -"
P4 = "G3 B3 D4 G4 B4 D5 C3 E4 G4 C5 E5 G5 G2 F4 G4 E5 D5 C5"
THEME = list(zip((P1 + " " + P2 + " " + P1 + " " + P4).split(), RHYTHM * 3 + [T] * 15 + [D, T, 2]))
# Under the held notes: (beat, chord).
CHORDS = [(b + p, c) for p, x, y in ((0, "C4 E4 G4", "F3 A3 C4"), (8, "G3 D4 F4", "C4 E4 G4"), (16, "C4 E4 G4", "F3 A3 C4")) for b, c in ((2, x), (3, x), (4, y), (5, y), (6, y), (7, y))] + [(30, "C3 G3 E4")]
BPM, REST = 80.0, 3.0


def hz(n):
    return 440.0 * 2 ** ((NAMES[n[0]] + 12 * (int(n[1]) + 1) + 3 - 69) / 12)


def tone(f, sec):
    """The chip's bell: hollow, quick, dying away."""
    t = t_(sec)
    x = sum(g * np.sin(2 * np.pi * k * f * t) for k, g in ((1, 1), (2, .18), (3, .45), (5, .22)) if k * f < SR * .45)
    return x * np.minimum(1, t / .005) * np.exp(-t * 2.6) * np.minimum(1, (sec - t) / .04)


def ring_add(buf, x, i):
    """Adds round the end: the last note rings into the first, so the loop has no seam."""
    np.add.at(buf, (i + np.arange(len(x))) % len(buf), x)


def maiden():
    beat = 60.0 / BPM
    buf = np.zeros(int((sum(d for _, d in THEME) + REST) * beat * SR))
    b = 0.0
    for n, d in THEME:
        if n != "-":
            ring_add(buf, tone(hz(n), d * beat + .5) * (.5 if int(n[1]) > 3 else .36), int(b * beat * SR))
        b += d
    for b, c in CHORDS:
        for n in c.split():
            ring_add(buf, tone(hz(n), .7 * beat) * .13, int(b * beat * SR))
    return buf


def fur_elise():
    s = elise.S16
    n = 2 + 6 * len(elise.BARS) + elise.REST_AFTER
    buf = np.zeros(int(n * s * SR))
    for k, bar in enumerate([elise.PICKUP] + elise.BARS):
        at = 0 if k == 0 else 2 + 6 * (k - 1)
        for st, note, l in bar:
            ring_add(buf, tone(elise.freq(note), l * s + .45) * (.36 if int(note[-1]) <= 3 else .5), int((at + st) * s * SR))
    return buf


def around(x, fn, pad=1.0):
    """A filter over a loop: what runs in from the end is what runs out at the front."""
    n = int(pad * SR)
    return fn(np.concatenate([x[-n:], x]))[n:]


def horn(x, push=1.6):
    x = x / np.abs(x).max()
    y = around(x, lambda v: lp(hp(v, 380), 4200))
    return around(np.tanh(push * y / np.abs(y).max()), lambda v: lp(v, 5200))


def slow(r, n, waves):
    """A slow wander that comes back to where it began."""
    p = np.arange(n) / n
    return sum(g * np.sin(2 * np.pi * (k * p + r.random())) for k, g in waves)


def worn(r, x):
    n = len(x)
    p = np.arange(n) / n
    rate = 1 + slow(r, n, ((9, .006), (23, .004), (61, .002)))
    for c, w, g in ((.30, .035, .10), (.74, .05, .17)):          # the battery gives, and catches itself
        rate -= g * np.exp(-((p - c) / w) ** 2)
    pos = np.cumsum(rate); pos = (pos - pos[0]) * n / pos[-1]
    y = np.interp(pos % n, np.arange(n + 1), np.append(x, x[0]))
    y = horn(y, 4.5)
    rattle = around(y * np.abs(y), lambda v: bp(v, 1500, 3800))   # a loose cone
    y = y + .5 * rattle / np.abs(rattle).max()
    gate = np.ones(n)
    for _ in range(int(n / SR / 2.2)):                           # a bad contact
        a, l = int(r.uniform(.02, .97) * n), int(r.uniform(.02, .11) * SR)
        gate[a:a + l] = r.uniform(0, .25)
    y *= around(gate, lambda v: np.convolve(v, np.ones(60) / 60, "same"))
    y += r.standard_normal(n) * .006
    return y


def far(r, x):
    n = len(x)
    y = horn(x)
    ir = np.zeros(n)
    ir[0] = .5
    for k in range(7):                                           # off the fronts of the houses
        ir[int((.09 + .13 * k + r.uniform(0, .07)) * SR)] += .8 * .72 ** k * (1 if r.random() < .5 else -1)
    m = int(1.6 * SR); ir[:m] += r.standard_normal(m) * np.exp(-np.arange(m) / SR * 3.2) * .02
    y = np.fft.irfft(np.fft.rfft(y) * np.fft.rfft(ir), n)         # round the loop
    y = around(y, lambda v: lp(hp(v, 260), 1300))
    return y * (1 + slow(r, n, ((5, .22), (13, .13))))           # the wind takes some of it


def level(x, target):
    g = 0.0
    for _ in range(8):
        y = limit(x / np.abs(x).max() * 10 ** (g / 20)); miss = target - lufs(y)
        if abs(miss) < .1: break
        g = min(g + miss, 12)
    return y


def lufs(x):
    from layers import _kweight
    e = _kweight(x) ** 2; w = int(.4 * SR); m = np.array([e[i:i + w].mean() for i in range(0, len(e) - w, w // 4)])
    l = -.691 + 10 * np.log10(m + 1e-12); m = m[l > -70]; g = -.691 + 10 * np.log10(m.mean()) - 10
    return -.691 + 10 * np.log10(m[-.691 + 10 * np.log10(m) > g].mean())


# --- the store -----------------------------------------------------------------------------------------------------
def bell(f, sec):
    """A door unit's electronic bell: one tone bending another."""
    t = t_(sec)
    return np.sin(2 * np.pi * f * t + 1.6 * np.exp(-t * 9) * np.sin(2 * np.pi * 3.01 * f * t)) * np.exp(-t * 3.4) * np.minimum(1, t / .003) + .25 * np.sin(2 * np.pi * 2 * f * t) * np.exp(-t * 6)


def small_speaker(x):
    return lp(hp(np.tanh(1.3 * x / np.abs(x).max()), 420, 2), 6500)


def door(notes):
    return small_speaker(mix(*[(bell(f, 1.3), g, at) for f, at, g in notes]))


F5, A5, B5, C6, D6, G5 = (698.46, 880.0, 932.33, 1046.5, 1174.66, 783.99)
OURS = [(A5, 0, 0), (F5, .20, -2), (D6, .40, 0), (C6, .74, -1), (F5 / 2, .74, -9)]


def dying(r):
    x = door(OURS)
    n = len(x); p = np.arange(n) / n
    pos = np.cumsum(.93 - .33 * p ** 1.3); pos = pos[pos < n - 1]
    y = np.interp(pos, np.arange(n), x)
    y = np.tanh(3.5 * y / np.abs(y).max() * (1 - .35 * np.linspace(0, 1, len(y)) + .3 * np.sign(np.sin(2 * np.pi * 21 * np.arange(len(y)) / SR)) * np.linspace(0, 1, len(y))))
    return lp(hp(y, 380), 4200)


if __name__ == "__main__":
    out = lambda n: os.path.join(ROOT, "assets/Audio/Ambience", n + ".ogg")
    m, e = maiden(), fur_elise()
    save(out("maidens_prayer"), level(horn(m), -9))
    for name, src, seed in (("maidens_prayer_worn", m, 17300), ("fur_elise_worn", e, 17301)):
        save(out(name), level(worn(np.random.default_rng(seed), src), -9.5))
    for name, src, seed in (("far_truck_maiden", m, 17302), ("far_truck_elise", e, 17303)):
        save(out(name), level(far(np.random.default_rng(seed), src), -22))
    save(out("store_chime"), finish(door(OURS), -16))
    save(out("store_chime_dingdong"), finish(door([(B5, 0, 0), (G5 * 2 ** (-1 / 12), .42, 0)]), -16))
    save(out("store_chime_dying"), finish(dying(np.random.default_rng(17304)), -17))
    print("8 files in assets/Audio/Ambience")
