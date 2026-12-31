#!/usr/bin/env python3
"""WP-210: the Golden Harvest's sounds, to assets/Audio/Boat/, put together from rubberduck's CC0 wood and metal hits and Kenney's creaks
(assets/open/sounds) with a wooden hull's own hollow ring under them.
- hammer_1..4: a hammer on the hull's planks; hold_knock: three knocks from inside the hold, through a shut hatch; hold_knock_open: the
  same with the hatch open; cover: the hatch's cover dragged off its coaming; ladder: weight on the hold's ladder; hold_end: one dull
  sound from below, and nothing after it.
Mono 22.05 kHz, Ogg Vorbis. Seeded. Usage (project root): python3 tools/audio/make_boat.py
"""
import os, subprocess, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_weapons import ROOT, SR, t_, bp, lp, hp, dec, mix, at, noise, ring, write


def take(name, folder="hits", k=1.0):
    raw = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", os.path.join(ROOT, "assets/open/sounds", folder, name + ".ogg"), "-ac", "1", "-ar", str(int(SR / k)), "-f", "f32le", "-"], capture_output=True, check=True).stdout
    x = np.frombuffer(raw, "<f4").astype(float); return x / max(np.abs(x).max(), 1e-6)


def hull(r, f=92.0, sec=.9, k=7.0):
    """The empty hull answering a blow."""
    return ring(r, f, [1.0, 1.58, 2.24, 2.92], sec, k)


def hammer(r, i):
    return mix((take("mw_wood_hammer_0%d" % (1 + i % 2), k=.92 + .05 * i), 1.0), (hp(take("mw_hammer_0%d" % (1 + i % 3), k=1.0 + .04 * i), 900), .40), (hull(r, 104 + 5 * i, .7, 9), .34))


def knock(r, shut):
    out = []
    for i, (s, g) in enumerate(((0.0, .9), (.52, 1.0), (1.03, .82))):      # a fist: not a hammer, not a machine
        x = mix((take("mw_wood_hit_07", k=.72 + .02 * i), 1.0), (take("bfh1_wood_hit_03", k=.66), .5), (hull(r, 78 + 2 * i, .9, 6), .55)); x = lp(lp(x, 420), 900) if shut else lp(x, 1900)
        out.append((at(x / np.abs(x).max(), s, 2.4), g))
    return mix(*out)


SOUNDS = {
    **{"hammer_%d" % (i + 1): (lambda i: lambda r: hammer(r, i))(i) for i in range(4)},
    "hold_knock": lambda r: knock(r, True),
    "hold_knock_open": lambda r: knock(r, False),
    "cover": lambda r: mix((at(take("mw_wood_squeak_01", k=.62), 0, 2.2), .7), (at(bp(noise(r, 1.1), 180, 1400) * np.sin(np.pi * t_(1.1) / 1.1) ** 2 * (1 + .5 * np.sin(2 * np.pi * 23 * t_(1.1))), .35, 2.2), .22), (at(take("creak2", "handling", .7), .5, 2.2), .6), (at(take("mw_wood_slam_02", k=.75), 1.45, 2.2), 1.0), (at(hull(r, 86, .7, 7), 1.46, 2.2), .5)),
    "ladder": lambda r: lp(mix((at(take("creak1", "handling", .72), 0, 3.4), .8), (at(take("creak3", "handling", .66), 1.15, 3.4), .7), (at(take("creak1", "handling", .62), 2.0, 3.4), .9)), 2600),
    "hold_end": lambda r: lp(mix((take("mw_wood_slam_04", k=.5), .8), (hull(r, 58, 1.2, 5), .8)), 380),
}

if __name__ == "__main__":
    for i, (name, fn) in enumerate(SOUNDS.items()):
        out = os.path.join(ROOT, "assets/Audio/Boat", name + ".ogg"); os.makedirs(os.path.dirname(out), exist_ok=True); x = fn(np.random.default_rng(21000 + i)); e = int(.02 * SR); x[-e:] *= np.linspace(1, 0, e); write(out, x)
    print("%d sounds" % len(SOUNDS))
