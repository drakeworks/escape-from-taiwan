#!/usr/bin/env python3
"""Synthesises the Penglai Security rifle's shot (WP-144): a sharp crack, a low boom and a short echo tail,
mono 16-bit 44.1 kHz WAV, original and project-owned (no third-party audio).
Usage (from the project root): python3 tools/audio/make_gunshot.py"""
import os, wave
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "assets/Audio/Generated/rifle_shot.wav")
SR = 44100
rng = np.random.default_rng(144)
n = int(SR * 0.6)
t = np.arange(n) / SR
noise = rng.uniform(-1.0, 1.0, n)

def lowpass(x, a):
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc += a * (v - acc)
        y[i] = acc
    return y

crack = noise * np.exp(-t / 0.004)
boom = lowpass(noise, 0.06) * np.exp(-t / 0.06) * 3.0
thump = np.sin(2 * np.pi * 70 * t) * np.exp(-t / 0.05) * 0.6
tail = lowpass(rng.uniform(-1.0, 1.0, n), 0.03) * np.exp(-t / 0.22) * 0.9
echo = np.zeros(n)
d = int(SR * 0.085)
echo[d:] = (boom[:-d] + crack[:-d] * 0.3) * 0.35
x = crack * 0.9 + boom + thump + tail * (t > 0.02) + echo
x /= np.max(np.abs(x)) + 1e-9
x *= 0.95
pcm = (x * 32767).astype(np.int16)
os.makedirs(os.path.dirname(OUT), exist_ok=True)
with wave.open(OUT, "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes(pcm.tobytes())
print("wrote", OUT)
