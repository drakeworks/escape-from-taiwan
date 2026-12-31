#!/usr/bin/env python3
"""WP-092 stage 1 (D-175): synthesises the ambience beds (project-owned): seamless loops, one per kind of place,
plus a night layer. Mono 22.05 kHz, written as Ogg Vorbis (ffmpeg, libvorbis q4) to assets/Audio/Ambience/beds/.
Each bed is built from filtered noise and a few synthetic events (birds, gulls, drips, beeps), all seeded, so a
rerun gives the same files. Usage (from the project root): python3 tools/audio/make_beds.py [--wav]
"""
import os, subprocess, sys, tempfile, wave
import numpy as np
from scipy import signal

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "assets/Audio/Ambience/beds")
SR = 22050
LEN = 24.0          # seconds in the loop
XF = 2.0            # seconds cross-faded from the tail into the head
N = int(SR * LEN)
M = int(SR * (LEN + XF))


def rng(seed):
    return np.random.default_rng(seed)


def bp(x, lo, hi, order=2):
    return signal.sosfilt(signal.butter(order, [lo, hi], "bandpass", fs=SR, output="sos"), x)


def lp(x, f, order=2):
    return signal.sosfilt(signal.butter(order, f, "lowpass", fs=SR, output="sos"), x)


def hp(x, f, order=2):
    return signal.sosfilt(signal.butter(order, f, "highpass", fs=SR, output="sos"), x)


def brown(r, n):
    x = np.cumsum(r.standard_normal(n))
    return hp(x - x.mean(), 15.0)


def env_slow(r, n, period, depth):
    """A slow random swell between 1 - depth and 1."""
    k = max(4, int(n / SR / period) + 3)
    pts = r.uniform(1.0 - depth, 1.0, k)
    return np.interp(np.linspace(0, k - 1, n), np.arange(k), pts)


def norm(x, rms_db):
    rms = np.sqrt(np.mean(x ** 2)) + 1e-9
    return x * (10 ** (rms_db / 20.0) / rms)


def place(out, ev, at):
    a = int(at * SR)
    b = min(len(out), a + len(ev))
    out[a:b] += ev[: b - a]


def t_(sec):
    return np.arange(int(sec * SR)) / SR


def chirp(f0, f1, sec, decay=8.0):
    t = t_(sec)
    f = np.linspace(f0, f1, len(t))
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-decay * t) * np.minimum(1, t * 400)


def bird(r):
    out = np.zeros(int(0.6 * SR))
    pos = 0.0
    for _ in range(r.integers(2, 6)):
        f0 = r.uniform(2800, 4200)
        ev = chirp(f0, f0 * r.uniform(1.1, 1.5), r.uniform(0.05, 0.11), 30.0)
        place(out, ev, pos)
        pos += r.uniform(0.07, 0.12)
    return out


def gull(r):
    t = t_(0.7)
    f = 1100 + 700 * np.sin(np.pi * np.minimum(1, t / 0.5)) * np.exp(-1.5 * t)
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) + 0.4 * np.sin(4 * np.pi * np.cumsum(f) / SR)
    return x * np.exp(-3 * t) * np.minimum(1, t * 60)


def drip(r):
    f0 = r.uniform(900, 1700)
    ev = chirp(f0, f0 * 1.8, 0.12, 40.0)
    out = np.zeros(int(1.2 * SR))
    for k, (dly, g) in enumerate([(0, 1.0), (0.13, 0.45), (0.29, 0.25), (0.47, 0.12)]):
        place(out, ev * g, dly)
    return out


def ping(r, base, sec=1.2):
    t = t_(sec)
    parts = [1.0, 2.76, 5.4, 8.93]
    return sum(np.sin(2 * np.pi * base * p * t) * np.exp(-t * (3 + 2 * i)) / (1 + i) for i, p in enumerate(parts))


def bark(r):
    t = t_(0.18)
    x = r.standard_normal(len(t))
    return bp(x, 500, 1100) * np.exp(-14 * t) * np.minimum(1, t * 200)


def flap(r):
    t = t_(r.uniform(0.25, 0.6))
    x = bp(r.standard_normal(len(t)), 200, 2500)
    am = 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * r.uniform(14, 22) * t))
    return x * am * np.exp(-4 * t)


def wind(r, n, lo=80, hi=600, gust=6.0):
    return bp(brown(r, n), lo, hi) * env_slow(r, n, gust, 0.7)


def scatter(r, out, maker, count, level):
    for _ in range(count):
        ev = maker(r)
        place(out, norm(ev, level), r.uniform(0.2, LEN + XF - len(ev) / SR - 0.1))


def city(r):
    x = norm(wind(r, M), -24)
    x += norm(lp(brown(r, M), 120), -30)                     # the city's low rumble, no traffic
    s = np.zeros(M)
    scatter(r, s, bird, 7, -30)
    scatter(r, s, bark, 3, -34)
    siren = np.zeros(M)
    t = t_(6.0)
    f = 750 + 300 * np.sin(2 * np.pi * 0.25 * t)
    place(siren, lp(np.sin(2 * np.pi * np.cumsum(f) / SR) * np.sin(np.pi * t / 6.0), 900), r.uniform(4, 14))
    return x + s + norm(siren, -36)


def night(r):
    t = np.arange(M) / SR
    cic = bp(r.standard_normal(M), 3500, 6500) * (0.5 + 0.5 * np.sin(2 * np.pi * 42 * t)) * env_slow(r, M, 5.0, 0.6)
    crk = np.zeros(M)
    for _ in range(40):
        ev = np.sin(2 * np.pi * r.uniform(4300, 4800) * t_(0.18)) * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 30 * t_(0.18))))
        place(crk, ev * np.hanning(len(ev)), r.uniform(0.1, LEN + XF - 0.3))
    return norm(cic, -30) + norm(crk, -33)


def harbour(r):
    sw = env_slow(r, M, 4.0, 0.85)
    waves = lp(r.standard_normal(M), 900) * sw ** 2
    x = norm(waves, -23) + norm(wind(r, M, 100, 700), -29)
    s = np.zeros(M)
    scatter(r, s, gull, 4, -31)
    scatter(r, s, lambda q: lp(ping(q, q.uniform(140, 220), 0.6), 1500), 3, -36)   # a mooring line's creak
    return x + s


def airport(r):
    x = norm(wind(r, M, 150, 1800, 3.5), -21) + norm(hp(lp(r.standard_normal(M), 3000), 1200) * env_slow(r, M, 2.5, 0.8), -33)
    s = np.zeros(M)
    scatter(r, s, lambda q: ping(q, q.uniform(600, 900), 0.8), 6, -33)               # a halyard on a flagpole
    return x + s


def market(r):
    x = norm(wind(r, M, 90, 800), -25)
    s = np.zeros(M)
    scatter(r, s, flap, 9, -29)
    scatter(r, s, lambda q: ping(q, q.uniform(1300, 1900), 0.4), 2, -35)            # a can rolling
    scatter(r, s, bird, 3, -33)
    return x + s


def tunnel(r):
    x = norm(lp(brown(r, M), 70), -22) + norm(bp(r.standard_normal(M), 200, 400) * env_slow(r, M, 6, 0.8), -36)
    s = np.zeros(M)
    scatter(r, s, drip, 9, -28)
    groan = np.zeros(M)
    place(groan, lp(chirp(90, 60, 3.0, 0.6) * np.hanning(int(3.0 * SR)), 300), r.uniform(5, 15))
    return x + s + norm(groan, -32)


def interior(r):
    t = np.arange(M) / SR
    hum = sum(np.sin(2 * np.pi * 60 * k * t) / k for k in (1, 2, 3))
    x = norm(hum, -40) + norm(lp(r.standard_normal(M), 1200), -38) + norm(lp(wind(r, M, 60, 300), 250), -34)
    s = np.zeros(M)
    scatter(r, s, lambda q: lp(ping(q, q.uniform(180, 260), 0.5), 900), 2, -38)     # the building settling
    return x + s


def hospital(r):
    t = np.arange(M) / SR
    hum = sum(np.sin(2 * np.pi * 120 * k * t) / k for k in (1, 2, 3, 4)) * (0.8 + 0.2 * np.sin(2 * np.pi * 0.3 * t))
    x = norm(hum, -34) + norm(lp(r.standard_normal(M), 1500), -38)
    beep = np.zeros(M)
    b = np.sin(2 * np.pi * 980 * t_(0.12)) * np.hanning(int(0.12 * SR))
    for k in np.arange(0.5, LEN + XF - 0.2, 1.4):
        place(beep, b, k)
    buzz = bp(r.standard_normal(M), 2000, 5000) * (r.uniform(0, 1, M // 2205 + 1).repeat(2205)[:M] > 0.93)
    return x + norm(beep, -33) + norm(buzz, -40)


def lab(r):
    t = np.arange(M) / SR
    gen = sum(np.sin(2 * np.pi * 30 * k * t + k) / k for k in (1, 2, 3, 5)) * (0.85 + 0.15 * np.sin(2 * np.pi * 7 * t))
    x = norm(gen, -27) + norm(bp(r.standard_normal(M), 300, 1500), -33)
    s = np.zeros(M)
    scatter(r, s, lambda q: hp(q.standard_normal(int(0.01 * SR)), 2000) * np.hanning(int(0.01 * SR)), 5, -32)   # a relay
    return x + s


BEDS = {"city": city, "night": night, "harbour": harbour, "airport": airport, "market": market,
        "tunnel": tunnel, "interior": interior, "hospital": hospital, "lab": lab}


def seamless(x):
    f = int(SR * XF)
    y = x[:N].copy()
    fade = np.sin(np.linspace(0, np.pi / 2, f)) ** 2
    y[:f] = x[N:N + f] * (1 - fade) + x[:f] * fade
    return y


def write(name, x, wav_only):
    peak = np.max(np.abs(x))
    if peak > 0.95:
        x = x * (0.95 / peak)
    pcm = (x * 32767).astype("<i2").tobytes()
    os.makedirs(OUT, exist_ok=True)
    if wav_only:
        path = os.path.join(OUT, name + ".wav")
        with wave.open(path, "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm)
        return path
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tmp:
        with wave.open(tmp.name, "wb") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm)
        path = os.path.join(OUT, name + ".ogg")
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp.name, "-c:a", "libvorbis", "-q:a", "4", path], check=True)
    os.unlink(tmp.name)
    return path


if __name__ == "__main__":
    wav_only = "--wav" in sys.argv
    for i, (name, fn) in enumerate(BEDS.items()):
        x = seamless(fn(rng(9200 + i)))
        p = write(name, x, wav_only)
        print("%-9s %5.1f s  rms %5.1f dBFS  -> %s" % (name, len(x) / SR, 20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-9), os.path.relpath(p, ROOT)))
