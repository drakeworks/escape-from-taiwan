#!/usr/bin/env python3
"""WP-092 stage 4 (D-178): synthesises weapon, impact and vehicle sounds (project-owned), to
assets/Audio/Weapons/ and assets/Audio/Vehicles/. Mono 22.05 kHz, Ogg Vorbis. Seeded.
- melee: swing (light, heavy), hit_blunt, hit_sharp (on flesh), hit_hard (on metal and stone), hit_wood, block;
- firearms and launchers: shot_pistol, shot_shotgun, shot_flare, shot_pneumatic (the PVC cannon), shot_slingshot,
  shot_speargun, shot_nailgun; dry (an empty click), reload (magazine out, in, slide), spray (the extinguisher);
- impacts of shots: ricochet (hard), impact_soft;
- the car: engine (a seamless loop at idle; the game pitches it with the revs), start, door, crash, horn (WP-061).
Since WP-172 the blows, swings and shots come from make_blows.py, three of each (LAYERED): this script leaves them alone unless one is asked
for by name, so that running it does not bring the old single files back. Every other sound here is as it was, seed and all.
Usage (from the project root): python3 tools/audio/make_weapons.py [names, e.g. Vehicles/horn]
"""
import os, subprocess, tempfile, wave
import numpy as np
from scipy import signal

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SR = 22050


def t_(sec):
    return np.arange(int(sec * SR)) / SR


def bp(x, lo, hi, order=2):
    return signal.sosfilt(signal.butter(order, [lo, hi], "bandpass", fs=SR, output="sos"), x)


def lp(x, f, order=2):
    return signal.sosfilt(signal.butter(order, f, "lowpass", fs=SR, output="sos"), x)


def hp(x, f, order=2):
    return signal.sosfilt(signal.butter(order, f, "highpass", fs=SR, output="sos"), x)


def dec(sec, k, attack=3000.0):
    t = t_(sec)
    return np.exp(-k * t) * np.minimum(1.0, t * attack)


def mix(*parts):
    n = max(len(a) for a, _ in parts)
    out = np.zeros(n)
    for a, g in parts:
        out[: len(a)] += a * g
    return out


def at(x, sec, total):
    out = np.zeros(int(total * SR))
    a = int(sec * SR)
    out[a:a + len(x)] += x[: len(out) - a]
    return out


def noise(r, sec):
    return r.standard_normal(int(sec * SR))


def ring(r, base, parts, sec, k):
    t = t_(sec)
    return sum(np.sin(2 * np.pi * base * p * t + r.uniform(0, 6)) * np.exp(-t * k * (1 + 0.35 * i)) / (1 + 0.6 * i) for i, p in enumerate(parts)) * np.minimum(1, t * 3000)


def swoosh(r, sec, lo, hi):
    t = t_(sec)
    x = noise(r, sec)
    out = np.zeros(len(x))
    n = 8
    for i in range(n):           # a band sweeping up then down, as the blade passes
        seg = slice(i * len(x) // n, (i + 1) * len(x) // n)
        c = lo + (hi - lo) * np.sin(np.pi * (i + 0.5) / n)
        out[seg] = bp(x, c * 0.7, min(c * 1.3, SR / 2 - 100))[seg]
    return out * np.sin(np.pi * t / sec) ** 2


def thud(r, f=90, sec=0.25):
    t = t_(sec)
    return mix((lp(noise(r, sec), f * 3) * dec(sec, 18), 2.0), (np.sin(2 * np.pi * f * t * (1 - 0.3 * t)) * dec(sec, 14), 0.8))


def gunshot(r, sec, body_f, crack, tail_k):
    t = t_(sec)
    blast = lp(noise(r, sec), body_f) * dec(sec, tail_k, 20000)
    snap = hp(noise(r, 0.03), 2000) * dec(0.03, 90, 20000) * crack
    boom = np.sin(2 * np.pi * 55 * t) * dec(sec, tail_k * 0.8, 8000)
    echo = at(lp(noise(r, sec), body_f * 0.6) * dec(sec, tail_k * 1.3, 2000) * 0.25, 0.09, sec + 0.1)
    return mix((blast, 2.0), (snap, 1.0), (boom, 0.9), (echo, 1.0))


def clicks(r, times, total, f0=2500):
    out = np.zeros(int(total * SR))
    for tt in times:
        c = mix((bp(noise(r, 0.02), f0 * 0.7, f0 * 1.6) * dec(0.02, 220, 20000), 1.0), (ring(r, f0 * 0.5, [1, 2.3], 0.05, 70), 0.4))
        out = mix((out, 1.0), (at(c, tt, total), 1.0))
    return out


def pluck(r, f, sec):
    """Karplus-Strong string."""
    n = int(sec * SR)
    p = int(SR / f)
    buf = r.uniform(-1, 1, p)
    out = np.zeros(n)
    for i in range(n):
        out[i] = buf[i % p]
        buf[i % p] = 0.996 * 0.5 * (buf[i % p] + buf[(i + 1) % p])
    return out


SOUNDS = {}


def sound(path):
    def deco(fn):
        SOUNDS[path] = fn
        return fn
    return deco


@sound("Weapons/swing_light")
def _(r):
    return swoosh(r, 0.28, 500, 2400)


@sound("Weapons/swing_heavy")
def _(r):
    return mix((swoosh(r, 0.42, 250, 1600), 1.0), (lp(noise(r, 0.42), 300) * np.sin(np.pi * t_(0.42) / 0.42), 0.6))


@sound("Weapons/hit_blunt")
def _(r):
    return mix((thud(r, 85, 0.3), 1.0), (bp(noise(r, 0.08), 300, 1800) * dec(0.08, 40), 0.8))


@sound("Weapons/hit_sharp")
def _(r):
    return mix((hp(noise(r, 0.12), 1200) * dec(0.12, 30), 1.0), (thud(r, 110, 0.18), 0.6), (bp(noise(r, 0.25), 400, 1200) * dec(0.25, 12) * 0.3, 1.0))


@sound("Weapons/hit_hard")
def _(r):
    return mix((ring(r, r.uniform(380, 520), [1, 2.76, 5.4, 8.9], 0.6, 6), 0.9), (bp(noise(r, 0.04), 1500, 7000) * dec(0.04, 120), 0.9), (thud(r, 120, 0.15), 0.4))


@sound("Weapons/hit_wood")
def _(r):
    return mix((ring(r, r.uniform(180, 240), [1, 2.2, 3.6], 0.25, 18), 1.0), (bp(noise(r, 0.05), 600, 3000) * dec(0.05, 70), 0.6))


@sound("Weapons/block")
def _(r):
    return mix((ring(r, 300, [1, 2.4, 4.1], 0.35, 10), 0.8), (thud(r, 100, 0.15), 0.6))


@sound("Weapons/shot_pistol")
def _(r):
    return gunshot(r, 0.7, 2600, 1.0, 9)


@sound("Weapons/shot_shotgun")
def _(r):
    return mix((gunshot(r, 1.1, 1700, 0.8, 5.5), 1.0), (gunshot(r, 1.1, 1200, 0.3, 4), 0.6))


@sound("Weapons/shot_flare")
def _(r):
    pop = gunshot(r, 0.35, 1800, 0.4, 14) * 0.7
    hiss = hp(noise(r, 1.6), 2500) * np.minimum(1, t_(1.6) * 8) * np.exp(-1.2 * t_(1.6)) * 0.4
    return mix((pop, 1.0), (at(hiss, 0.05, 1.7), 1.0))


@sound("Weapons/shot_pneumatic")
def _(r):
    return mix((thud(r, 70, 0.4), 1.2), (bp(noise(r, 0.25), 300, 2500) * dec(0.25, 16), 0.8))


@sound("Weapons/shot_slingshot")
def _(r):
    return mix((bp(noise(r, 0.05), 800, 4000) * dec(0.05, 90), 1.0), (thud(r, 140, 0.1), 0.5), (swoosh(r, 0.18, 1200, 3500), 0.4))


@sound("Weapons/shot_speargun")
def _(r):
    return mix((pluck(r, 95, 0.6) * dec(0.6, 6), 0.9), (swoosh(r, 0.3, 800, 3000), 0.6), (thud(r, 90, 0.12), 0.5))


@sound("Weapons/shot_nailgun")
def _(r):
    return mix((clicks(r, [0.0], 0.2, 3200), 1.2), (bp(noise(r, 0.15), 1500, 6000) * dec(0.15, 30), 0.7), (thud(r, 160, 0.08), 0.5))


@sound("Weapons/dry")
def _(r):
    return clicks(r, [0.0], 0.12, 3500)


@sound("Weapons/reload")
def _(r):
    return mix((clicks(r, [0.05, 0.11], 1.0, 1800), 1.0), (clicks(r, [0.55, 0.6], 1.0, 2200), 1.0), (clicks(r, [0.82, 0.86], 1.0, 2600), 1.2))


@sound("Weapons/spray")
def _(r):
    sec = 0.9
    return hp(noise(r, sec), 1800) * np.minimum(1, t_(sec) * 30) * np.minimum(1, (sec - t_(sec)) * 8)


@sound("Weapons/ricochet")
def _(r):
    t = t_(0.5)
    f = 2400 * np.exp(-2.5 * t) + 600
    whine = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-6 * t)
    return mix((bp(noise(r, 0.03), 2000, 8000) * dec(0.03, 150), 1.0), (whine, 0.5))


@sound("Weapons/impact_soft")
def _(r):
    return mix((lp(noise(r, 0.1), 900) * dec(0.1, 45), 1.0), (bp(noise(r, 0.05), 1000, 4000) * dec(0.05, 90), 0.4))


@sound("Vehicles/engine")
def _(r):
    # A four-cylinder at idle (~800 rpm: 26.7 Hz firing), harmonics with a little roughness; a seamless 2 s loop
    # (whole periods). The game pitches it with the revs.
    sec = 2.0
    t = t_(sec)
    f = 30.0      # 60 periods in 2 s: loops without a seam
    x = sum(np.sin(2 * np.pi * f * k * t + k) / k ** 0.8 for k in range(1, 14))
    x *= 1 + 0.15 * np.sin(2 * np.pi * f * 0.5 * t)
    x += lp(noise(r, sec), 400) * 0.4 + bp(noise(r, sec), 1500, 4000) * 0.08
    return x


@sound("Vehicles/start")
def _(r):
    sec = 1.6
    t = t_(sec)
    crank = sum(np.sin(2 * np.pi * 11 * k * t) / k for k in range(1, 6)) * (t < 0.8) * (0.6 + 0.4 * np.sign(np.sin(2 * np.pi * 5.5 * t)))
    catch_t = t_(0.8)
    f = 30 + 25 * np.exp(-4 * catch_t)
    ph = np.cumsum(f) / SR
    catch = sum(np.sin(2 * np.pi * k * ph) / k for k in range(1, 10)) * np.minimum(1, catch_t * 10)
    return mix((lp(crank, 900), 0.8), (at(catch, 0.8, sec), 1.0))


@sound("Vehicles/door")
def _(r):
    return mix((thud(r, 70, 0.35), 1.5), (ring(r, 220, [1, 2.6], 0.3, 14), 0.4), (clicks(r, [0.02], 0.35, 1500), 0.5))


@sound("Vehicles/crash")
def _(r):
    sec = 1.2
    return mix((thud(r, 60, 0.6), 2.0), (ring(r, 310, [1, 2.7, 5.1, 7.3], sec, 4), 0.8), (bp(noise(r, sec), 2000, 8000) * dec(sec, 6), 0.9))


@sound("Vehicles/horn")
def _(r):
    # A two-tone car horn (about 420 and 520 Hz, reedy), 0.7 s (WP-061).
    sec = 0.7
    t = t_(sec)
    x = sum(np.sign(np.sin(2 * np.pi * f * t)) * 0.5 + np.sin(2 * np.pi * f * t) for f in (420.0, 523.0))
    x = lp(x, 3000) * np.minimum(1, t * 60) * np.minimum(1, (sec - t) * 25)
    return x


def write(path, x):
    x = x / (np.max(np.abs(x)) + 1e-9) * 0.9
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tmp:
        with wave.open(tmp.name, "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
            w.writeframes((x * 32767).astype("<i2").tobytes())
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp.name, "-c:a", "libvorbis", "-q:a", "4", path], check=True)
    os.unlink(tmp.name)


LAYERED = {"Weapons/" + n for n in ("swing_light", "swing_heavy", "hit_blunt", "hit_sharp", "hit_hard", "hit_wood", "shot_pistol", "shot_shotgun", "shot_flare",
                                    "shot_pneumatic", "shot_slingshot", "shot_speargun", "shot_nailgun")}

if __name__ == "__main__":
    import sys
    only = sys.argv[1:]   # names to (re)make; all when none (each file's seed is its place in SOUNDS)
    for i, (name, fn) in enumerate(SOUNDS.items()):
        if name not in only if only else name in LAYERED:
            continue
        out = os.path.join(ROOT, "assets/Audio", name + ".ogg")
        os.makedirs(os.path.dirname(out), exist_ok=True)
        write(out, fn(np.random.default_rng(8800 + i)))
    print("%d sounds" % (len(only) or len(SOUNDS) - len(LAYERED)))
