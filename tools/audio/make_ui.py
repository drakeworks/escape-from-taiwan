#!/usr/bin/env python3
"""WP-092 stage 4 (D-178): synthesises the interface cues (project-owned) to assets/Audio/UI/: the inventory or
another panel opening and closing (a soft paper-and-click), a mission starting (two rising notes), an objective done
(a bright tick), a mission done (a three-note rise), a mission failed (a falling minor pair), and a refusal (a
dull double knock, as for a pickup that is too heavy). Mono 22.05 kHz, Ogg Vorbis. Seeded.
Usage (from the project root): python3 tools/audio/make_ui.py
"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_weapons import ROOT, SR, t_, bp, lp, dec, mix, at, noise, write


def note(f, sec, k=6.0, bright=0.3):
    t = t_(sec)
    return (np.sin(2 * np.pi * f * t) + bright * np.sin(2 * np.pi * 2 * f * t) + 0.1 * np.sin(2 * np.pi * 3 * f * t)) * dec(sec, k, 400)


def seq(notes, gap, sec, **kw):
    total = gap * (len(notes) - 1) + sec
    return mix(*[(at(note(f, sec, **kw), i * gap, total), 1.0) for i, f in enumerate(notes)])


def rustle(r, sec, lo, hi):
    return bp(noise(r, sec), lo, hi) * np.sin(np.pi * t_(sec) / sec) ** 2


SOUNDS = {
    "ui_open": lambda r: mix((rustle(r, 0.18, 1500, 6000), 0.5), (at(note(880, 0.12, 30), 0.1, 0.25), 0.4)),
    "ui_close": lambda r: mix((rustle(r, 0.15, 900, 4000), 0.5), (at(note(660, 0.1, 35), 0.06, 0.2), 0.35)),
    "mission_start": lambda r: seq([523.3, 784.0], 0.14, 0.6),
    "objective": lambda r: mix((note(1318.5, 0.25, 14, 0.15), 1.0), (note(1975.5, 0.2, 18, 0.0), 0.4)),
    "mission_done": lambda r: seq([523.3, 659.3, 784.0, 1046.5], 0.12, 0.8, k=4.0),
    "mission_failed": lambda r: seq([466.2, 392.0, 311.1], 0.2, 0.7, k=4.5, bright=0.1),
    "refuse": lambda r: mix((lp(note(140, 0.12, 30, 0.5), 900), 1.0), (at(lp(note(130, 0.12, 30, 0.5), 900), 0.11, 0.25), 0.9)),
}

if __name__ == "__main__":
    for i, (name, fn) in enumerate(SOUNDS.items()):
        out = os.path.join(ROOT, "assets/Audio/UI", name + ".ogg")
        os.makedirs(os.path.dirname(out), exist_ok=True)
        write(out, fn(np.random.default_rng(9900 + i)))
    print("%d sounds" % len(SOUNDS))
