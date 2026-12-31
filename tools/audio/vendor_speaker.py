#!/usr/bin/env python3
"""WP-172: turns a spoken line into a street vendor's recording: a cheap cassette through the loudhailer on a slow truck, said
again and again, seamless. Usage (project root): python3 tools/audio/vendor_speaker.py <voice.wav|ogg> <name> [times] [gap s]
-> assets/Audio/Taiwan/<name>.ogg"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from layers import ROOT, SR, decode, lp, hp, bp, save, limit
from make_truck import around, slow, ring_add, level


def vendor(x, times=2, gap=.7, seed=17600):
    r = np.random.default_rng(seed)
    a = np.where(np.abs(x) > .02 * np.abs(x).max())[0]; x = x[a[0]:a[-1]] / np.abs(x).max()
    one = np.concatenate([x, np.zeros(int(gap * SR))]); n = len(one) * times; y = np.tile(one, times)
    pos = np.cumsum(1 + slow(r, n, ((times * 2, .008), (times * 7, .005)))); pos = (pos - pos[0]) * n / pos[-1]    # the tape
    y = np.interp(pos, np.arange(n + 1), np.append(y, y[0])) + .012 * r.standard_normal(n)
    y = around(y, lambda v: lp(hp(v, 480, 3), 3000, 3))
    y = np.tanh(5 * y / np.abs(y).max())
    y = around(y, lambda v: bp(v, 420, 3600) + .9 * bp(v, 1100, 1700))
    ir = np.zeros(n); ir[0] = 1
    for k in range(5):                                       # off the house fronts
        ir[int((.07 + .11 * k + r.uniform(0, .05)) * SR)] = .42 * .62 ** k
    return np.fft.irfft(np.fft.rfft(y) * np.fft.rfft(ir), n)


if __name__ == "__main__":
    a = sys.argv
    save(os.path.join(ROOT, "assets/Audio/Taiwan", a[2] + ".ogg"), level(vendor(decode(a[1]), int(a[3]) if len(a) > 3 else 2, float(a[4]) if len(a) > 4 else .7), -16))
