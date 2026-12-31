#!/usr/bin/env python3
"""WP-172: building weightier sounds in layers, shared by the other make_*.py scripts. No sound of its own.
- rec(): a piece of an open-licence recording (assets/open/sounds, named in SOURCES_USED.md), cut at its onset;
- speed(), stretch(): pitch and size together; length alone;
- drop(), sat(), shelf(), shape(), room(): a body under a blow, its overtones (a phone's speaker plays nothing under
  about 200 Hz, the overtones carry the weight there), tone, envelope, the room after it;
- finish(): cuts the front, fades the end, and brings the sound to the loudness of the one it replaces (LEVEL), peak
  held at -1.5 dBFS by a limiter; save(): writes the Ogg (the same bytes at every run) and lowers it if the encoder overshoots.
Mono 22.05 kHz. Needs numpy, scipy, ffmpeg."""
import os, subprocess, tempfile, wave
from fractions import Fraction
from functools import lru_cache
import numpy as np
from scipy import signal

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OPEN = os.path.join(ROOT, "assets/open/sounds")
SR = 22050
USED = {}      # output -> recordings in it (SOURCES_USED.md is written from this)
_now = [None]  # the output being made


def db(v):
    return 10 ** (v / 20.0)


def decode(path):
    b = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(b, np.float32).astype(float)


@lru_cache(None)
def _load(name):
    return decode(os.path.join(OPEN, name + ".ogg"))


def rec(name, start=0.0, length=None, onset=0.08, fade=0.02):
    """The recording [name] ("hits/bfh1_hit_02"), from [start] s, cut at the onset (the first sample over [onset] of the
    peak, 1 ms earlier; None keeps the start), [length] s long, peak 1."""
    if _now[0]:
        USED.setdefault(_now[0], [])
        if name not in USED[_now[0]]:
            USED[_now[0]].append(name)
    x = _load(name)[int(start * SR):]
    if onset is not None:
        w = x[: int((length or 9) * SR) + SR // 5]
        x = x[max(0, int(np.argmax(np.abs(w) > onset * np.max(np.abs(w)))) - 22):]
    if length:
        x = x[: int(length * SR)]
    x = x - np.mean(x)
    n = min(len(x) // 2, int(fade * SR))
    x[-n:] *= np.linspace(1, 0, n) ** 2
    x[:16] *= np.linspace(0, 1, 16)
    return x / (np.max(np.abs(x)) + 1e-9)


def speed(x, k):
    """Played [k] times as fast: under 1 it is lower, longer, and from something bigger."""
    f = Fraction(1.0 / k).limit_denominator(60)
    return signal.resample_poly(x, f.numerator, f.denominator)


def stretch(x, k):
    """[k] times as long at the same pitch (WSOLA: overlapping windows, each slid to where it fits the last)."""
    n, h, tol = 1024, 512, 380
    w = np.hanning(n + 1)[:n]
    x = np.pad(x, (tol, n + tol))
    m = int((len(x) - n - 2 * tol) * k / h)
    out = np.zeros(m * h + n)
    prev = tol
    for i in range(m):
        a = tol + int(i * h / k)
        if i:
            want = x[prev + h: prev + h + n]
            if len(want) < n:
                break
            c = np.correlate(x[a - tol: a + tol + n], want, "valid")
            a = a - tol + int(np.argmax(c))
        out[i * h: i * h + n] += x[a: a + n] * w
        prev = a
    return out[: int((m - 1) * h)]


def filt(x, kind, f, order=2):
    return signal.sosfilt(signal.butter(order, f, kind, fs=SR, output="sos"), x)


def lp(x, f, order=2):
    return filt(x, "lowpass", f, order)


def hp(x, f, order=2):
    return filt(x, "highpass", f, order)


def bp(x, lo, hi, order=2):
    return filt(x, "bandpass", [lo, hi], order)


def t_(sec):
    return np.arange(int(sec * SR)) / SR


def noise(r, sec):
    return r.standard_normal(int(sec * SR))


def shape(x, k, attack=0.0005, hold=0.0):
    """Decay at rate [k] after [hold] s."""
    t = np.arange(len(x)) / SR
    return x * np.exp(-k * np.maximum(0, t - hold)) * np.minimum(1, t / attack)


def drop(f0, f1, sec, k, fall=28.0):
    """The body of a blow: a tone that falls from f0 to f1 as it dies."""
    t = t_(sec)
    return np.sin(2 * np.pi * np.cumsum(f1 + (f0 - f1) * np.exp(-t * fall)) / SR) * np.exp(-k * t) * np.minimum(1, t * 900) * np.minimum(1, (sec - t) / (0.4 * sec))


def sat(x, k):
    """Soft saturation, a little uneven, so that a low tone gets both kinds of overtone."""
    x = x / (np.max(np.abs(x)) + 1e-9)
    y = np.tanh(k * x + 0.25 * k * x * x)
    y = hp(y, 25)
    return y / (np.max(np.abs(y)) + 1e-9)


def room(r, x, sec=0.25, size=0.012, dark=2200, seed=None):
    """What the place gives back: a few early reflections and a short dark tail. Only the room, without x."""
    n = int(sec * SR)
    ir = noise(r, sec) * np.exp(-6.9 * t_(sec) / sec) * np.minimum(1, t_(sec) / (size * 2)) * 0.35
    for k in range(5):
        a = int(size * SR * (1 + k * 0.8 + r.uniform(0, 0.5)))
        if a < n:
            ir[a] += (1 if r.random() < 0.5 else -1) * 0.75 ** k * 2.0
    y = lp(hp(signal.fftconvolve(x, ir), 110), dark)
    return y / (np.max(np.abs(y)) + 1e-9)


def mix(*parts):
    """Sums (sound, gain in dB[, delay in s]) of different lengths."""
    parts = [(p[0], db(p[1]), int((p[2] if len(p) > 2 else 0.0) * SR)) for p in parts if p]
    out = np.zeros(max(len(x) + d for x, _, d in parts))
    for x, g, d in parts:
        out[d: d + len(x)] += x * g
    return out


# --- level ---------------------------------------------------------------------------------------------------------
def _kweight(x):
    """BS.1770's weighting (a high shelf, a high-pass), at any sample rate."""
    for f0, g, q in ((1681.97, 3.99984, 0.70718), (38.135, None, 0.50033)):
        k = np.tan(np.pi * f0 / SR)
        d = 1 + k / q + k * k
        if g is not None:
            vh = 10 ** (g / 20); vb = vh ** 0.49967
            b = [(vh + vb * k / q + k * k) / d, 2 * (k * k - vh) / d, (vh - vb * k / q + k * k) / d]
        else:
            b = [1.0, -2.0, 1.0]
        x = signal.lfilter(b, [1.0, 2 * (k * k - 1) / d, (1 - k / q + k * k) / d], x)
    return x


def loud(x, win=0.1):
    """The loudest [win] seconds as the ear weighs them (LUFS scale). Short sounds have no other honest measure."""
    n = int(win * SR)
    e = np.convolve(_kweight(np.pad(x, (n, n))) ** 2, np.ones(n) / n, "valid")
    return -0.691 + 10 * np.log10(np.max(e) + 1e-12)


def limit(x, ceil=0.84, ahead=0.0015, release=0.05):
    """A look-ahead limiter: turns the loudest moments down, without squaring them off."""
    n = int(ahead * SR)
    need = np.minimum(1.0, ceil / (np.abs(x) + 1e-9))
    need = np.array([need[i: i + n + 1].min() for i in range(len(x))])
    k = np.exp(-1.0 / (release * SR))
    g = np.empty(len(x)); c = 1.0
    for i, v in enumerate(need):
        c = min(v, 1 - (1 - c) * k)
        g[i] = c
    g = np.convolve(np.pad(g, (n - 1, 0), mode="edge"), np.ones(n) / n, "valid")
    return np.clip(x * g, -ceil, ceil)


def finish(x, level, win=0.1, end=0.04, floor=-52.0, most=9.0):
    """Ready to write: no silence in front, the end faded once the sound is under [floor] dB, as loud as [level]."""
    x = x / (np.max(np.abs(x)) + 1e-9)
    a = int(np.argmax(np.abs(x) > 0.02))
    x = x[max(0, a - 8):]
    n = int(0.01 * SR)
    e = np.sqrt(np.convolve(x * x, np.ones(n) / n, "same"))
    x = x[: min(len(x), int(np.where(e > db(floor) * e.max())[0][-1]) + int(end * SR))]
    m = min(len(x) // 3, int(end * SR))
    x[-m:] *= 0.5 + 0.5 * np.cos(np.linspace(0, np.pi, m))
    x[:6] *= np.linspace(0, 1, 6)
    g = level - loud(x, win)
    for _ in range(6):
        y = limit(x * db(min(g, most)))
        miss = level - loud(y, win)
        if abs(miss) < 0.1 or g + miss > most:
            break
        g += miss
    return y


def save(path, x):
    """Writes the Ogg; if the encoder overshoots -1 dBFS, a little quieter until it does not."""
    os.makedirs(os.path.dirname(path), exist_ok=True)
    g = 1.0
    for _ in range(6):
        with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tmp:
            with wave.open(tmp.name, "wb") as w:
                w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
                w.writeframes((np.clip(x * g, -1, 1) * 32767).astype("<i2").tobytes())
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp.name, "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact",
                        "-c:a", "libvorbis", "-q:a", "5", path], check=True)
        os.unlink(tmp.name)
        pk = np.max(np.abs(decode(path)))
        if pk <= db(-1.05):
            return
        g *= db(-1.15) / pk


def make(out, fn, level, win=0.1, **kw):
    """Makes one file: assets/Audio/<out>.ogg from fn(), as loud as [level]; notes the recordings it used."""
    _now[0] = out
    save(os.path.join(ROOT, "assets/Audio", out + ".ogg"), finish(fn(), level, win, **kw))
    _now[0] = None
