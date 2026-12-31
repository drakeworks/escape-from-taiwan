#!/usr/bin/env python3
"""Generates placeholder ambience loops (WP-037; project-owned): wind_loop.wav (filtered noise with slow
gusts, seamless) and drip_loop.wav (water drips from a broken pipe). Mono 22.05 kHz 16-bit.
Usage (from the project root): python3 tools/audio/make_ambience.py"""
import os, wave
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "assets/Audio/Ambience")
SR = 22050
rng = np.random.default_rng(37)


def save(name, x):
    x = x / max(1e-6, np.max(np.abs(x))) * 0.6
    with wave.open(os.path.join(OUT, name), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())


def lowpass(x, a):
    y = np.empty_like(x); acc = 0.0
    for i in range(len(x)):
        acc += a * (x[i] - acc); y[i] = acc
    return y


# Wind: 12 s, low-passed noise, slow gust envelope; the ends cross-fade so it loops.
n = SR * 12
noise = rng.standard_normal(n + SR)
w = lowpass(noise, 0.035)
t = np.arange(n + SR) / SR
env = 0.55 + 0.3 * np.sin(2 * np.pi * t / 12.0) + 0.15 * np.sin(2 * np.pi * t / 4.0 + 1.3)
w = w * env
fade = np.linspace(0, 1, SR)
loop = w[:n].copy()
loop[:SR] = w[:SR] * fade + w[n:n + SR] * (1 - fade)
save("wind_loop.wav", loop)

# Drips: 6 s, irregular drops (short decaying sine chirps) over a faint trickle.
n = SR * 6
x = lowpass(rng.standard_normal(n), 0.2) * 0.04
for start in [0.3, 1.1, 1.7, 2.9, 3.4, 4.6, 5.3]:
    i = int(start * SR); L = int(0.12 * SR)
    tt = np.arange(L) / SR
    f = 900 + 600 * np.exp(-tt * 40)
    x[i:i + L] += np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-tt * 35) * 0.8
save("drip_loop.wav", x)
print("ok")
