#!/usr/bin/env python3
"""WP-094 (D-192): synthesises the music (project-owned, our own compositions): four seamless loops for the
music director's states, and a short song for the radio's Midnight Taipei. Mono 32 kHz, Ogg Vorbis (ffmpeg,
libvorbis q4) to assets/Audio/Music/. Everything is seeded, so a rerun gives the same files.

  calm    D minor, 72 bpm: a slow pad (Dm9 Bbmaj7 Fmaj7 Cadd9) with a sparse electric-piano line and echo
  tense   D, 90 bpm: a low drone, a muffled heartbeat bass, a quiet high tremolo cluster that swells
  combat  D minor, 128 bpm: synth drums, a driving bass ostinato, stabs
  safe    F major, 66 bpm: a warm pad (Fmaj7 Am7 Bbmaj7 C6) and a music-box arpeggio
  radio_song  A lo-fi night song (A minor, 84 bpm) for Midnight Taipei, heard through a radio (band-limited)
  ebs_tone    The emergency broadcast's attention signal (853 + 960 Hz), before its bulletins

Usage (from the project root): python3 tools/audio/make_music.py [--wav]
"""
import os, subprocess, sys, tempfile, wave
import numpy as np
from scipy import signal

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "assets/Audio/Music")
SR = 32000
NOTES = {"C": 0, "C#": 1, "D": 2, "D#": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "G#": 8, "A": 9, "A#": 10, "B": 11}


def hz(name):
    """'D3' -> frequency."""
    n, o = name[:-1], int(name[-1])
    return 440.0 * 2 ** ((NOTES[n] + 12 * (o + 1) - 69) / 12.0)


def lp(x, f, order=2):
    return signal.sosfilt(signal.butter(order, f, "lowpass", fs=SR, output="sos"), x)


def hp(x, f, order=2):
    return signal.sosfilt(signal.butter(order, f, "highpass", fs=SR, output="sos"), x)


def bp(x, lo, hi, order=2):
    return signal.sosfilt(signal.butter(order, [lo, hi], "bandpass", fs=SR, output="sos"), x)


def env(n, a, r, sus=1.0):
    """Attack / release envelope over n samples (a, r in seconds)."""
    e = np.full(n, sus)
    na, nr = min(n, int(a * SR)), min(n, int(r * SR))
    if na:
        e[:na] = np.linspace(0, sus, na)
    if nr:
        e[-nr:] *= np.linspace(1, 0, nr)
    return e


def place(buf, x, at):
    """Adds x into buf at sample `at`, wrapping round the loop."""
    n = len(buf)
    i = int(at) % n
    k = min(len(x), n - i)
    buf[i:i + k] += x[:k]
    if k < len(x):
        rest = x[k:]
        while len(rest):
            m = min(len(rest), n)
            buf[:m] += rest[:m]
            rest = rest[m:]


def pf(f, n):
    """f rounded to a whole number of cycles in n samples: a sustained tone that loops without a click."""
    return round(f * n / SR) / (n / SR)


def loop_noise(r, n, f):
    """Low-passed noise that wraps round seamlessly (filtered twice round, the second pass kept)."""
    x = r.standard_normal(n)
    return lp(np.concatenate([x, x]), f)[n:]


def pad(freqs, dur, r, bright=1400.0, detune=0.004):
    t = np.arange(int(dur * SR)) / SR
    x = np.zeros_like(t)
    for f in freqs:
        for d in (-detune, 0.0, detune):
            ph = r.uniform(0, 2 * np.pi)
            x += signal.sawtooth(2 * np.pi * f * (1 + d) * t + ph) * 0.5 + np.sin(2 * np.pi * f * (1 + d) * t + ph) * 0.5
    x = lp(x / (3 * len(freqs)), bright, 2)
    return x * env(len(x), dur * 0.22, dur * 0.38)


def epiano(f, dur):
    t = np.arange(int(dur * SR)) / SR
    x = np.sin(2 * np.pi * f * t) + 0.35 * np.sin(2 * np.pi * 2 * f * t) * np.exp(-t * 6) + 0.12 * np.sin(2 * np.pi * 3.01 * f * t) * np.exp(-t * 9)
    return x * np.exp(-t * 1.6) * env(len(t), 0.004, 0.05)


def bell(f, dur):
    t = np.arange(int(dur * SR)) / SR
    x = np.sin(2 * np.pi * f * t) + 0.4 * np.sin(2 * np.pi * 2.76 * f * t) * np.exp(-t * 5) + 0.2 * np.sin(2 * np.pi * 5.4 * f * t) * np.exp(-t * 9)
    return x * np.exp(-t * 2.4) * env(len(t), 0.002, 0.05)


def echo(x, delay, fb, mix):
    d = int(delay * SR)
    y = x.copy()
    for k in range(1, 6):
        y[d * k:] += x[:-d * k] * (fb ** k) * mix if d * k < len(x) else 0
    return y


def kick(dur=0.35):
    t = np.arange(int(dur * SR)) / SR
    f = 50 + 90 * np.exp(-t * 30)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 9)


def snare(r, dur=0.25):
    t = np.arange(int(dur * SR)) / SR
    return (bp(r.standard_normal(len(t)), 1200, 6000) * 0.8 + np.sin(2 * np.pi * 190 * t) * 0.5) * np.exp(-t * 18)


def hat(r, dur=0.06):
    t = np.arange(int(dur * SR)) / SR
    return hp(r.standard_normal(len(t)), 7000) * np.exp(-t * 60) * 0.5


def norm(x, rms_db):
    x = x - np.mean(x)
    rms = np.sqrt(np.mean(x ** 2)) + 1e-9
    x = x * (10 ** (rms_db / 20.0) / rms)
    peak = np.max(np.abs(x))
    return x / peak * 0.95 if peak > 0.95 else x


def calm(r):
    beat = 60 / 72.0
    bar = 4 * beat
    chords = [["D3", "F3", "A3", "C4", "E4"], ["A#2", "D3", "F3", "A3"], ["F2", "A2", "C3", "E3"], ["C3", "E3", "G3", "D4"]]
    n = int(8 * bar * SR)
    buf = np.zeros(n)
    for i in range(0, 8, 2):
        place(buf, pad([hz(x) for x in chords[i // 2]], bar * 2.8, r, 1200) * 0.9, (i - 0.3) * bar * SR)
    scale = ["D4", "F4", "G4", "A4", "C5", "D5", "E4"]
    line = np.zeros(n)
    for b in range(32):
        if r.random() < 0.42:
            place(line, epiano(hz(scale[r.integers(len(scale))]), 2.5) * 0.35, (b * beat + r.choice([0, beat / 2])) * SR)
    buf += echo(line, beat * 0.75, 0.45, 0.6)
    return norm(buf, -24)


def tense(r):
    beat = 60 / 90.0
    n = int(8 * 4 * beat * SR)
    t = np.arange(n) / SR
    drone = (np.sin(2 * np.pi * pf(hz("D1"), n) * t) * 0.8 + np.sin(2 * np.pi * pf(hz("A1"), n) * t) * 0.4) * (0.8 + 0.2 * np.sin(2 * np.pi * t / (n / SR)))
    drone += loop_noise(r, n, 220) * 0.25
    buf = drone * 0.6
    for b in range(int(n / SR / beat)):
        for off in (0.0, 0.28):
            tt = np.arange(int(0.35 * SR)) / SR
            thump = np.sin(2 * np.pi * hz("D2") * tt) * np.exp(-tt * 14)
            place(buf, lp(thump, 300) * (0.9 if off == 0 else 0.6), (b * beat + off) * SR)
    trem = (np.sin(2 * np.pi * pf(hz("E5"), n) * t) + np.sin(2 * np.pi * pf(hz("F5"), n) * t) + 0.6 * np.sin(2 * np.pi * pf(hz("A#4"), n) * t)) * (0.5 + 0.5 * np.sin(2 * np.pi * pf(7.0, n) * t))
    swell = 0.5 - 0.5 * np.cos(2 * np.pi * t / (n / SR))
    buf += lp(np.concatenate([trem, trem]), 3000)[n:] * swell * 0.06
    return norm(buf, -22)


def combat(r):
    beat = 60 / 128.0
    bars = 8
    n = int(bars * 4 * beat * SR)
    buf = np.zeros(n)
    for b in range(bars * 4):
        place(buf, kick() * 0.9, b * beat * SR)
        if b % 4 == 1:
            place(buf, kick() * 0.6, (b + 0.5) * beat * SR)
        if b % 2 == 1:
            place(buf, snare(r) * 0.55, b * beat * SR)
        for e in (0.0, 0.5):
            place(buf, hat(r) * (0.35 if e else 0.22), (b + e) * beat * SR)
    riff = ["D2", "D2", "F2", "D2", "C2", "D2", "A1", "C2"]
    for k in range(bars * 8):
        f = hz(riff[k % 8]) * (1.0 if (k // 16) % 2 == 0 else 2 ** (-2 / 12.0))   # second half a tone lower: tension
        tt = np.arange(int(beat / 2 * SR)) / SR
        note = lp(signal.sawtooth(2 * np.pi * f * tt), 900) * env(len(tt), 0.005, 0.04)
        place(buf, note * 0.45, k * beat / 2 * SR)
    for bb in range(bars):
        st = pad([hz("D4"), hz("F4"), hz("A4")], beat * 0.9, r, 2500, 0.006) * 0.35
        place(buf, st, bb * 4 * beat * SR)
    return norm(buf, -18)


def safe(r):
    beat = 60 / 66.0
    bar = 4 * beat
    chords = [["F3", "A3", "C4", "E4"], ["A2", "C3", "E3", "G3"], ["A#2", "D3", "F3", "A3"], ["C3", "E3", "G3", "A3"]]
    n = int(8 * bar * SR)
    buf = np.zeros(n)
    for i in range(0, 8, 2):
        place(buf, pad([hz(x) for x in chords[i // 2]], bar * 2.8, r, 900, 0.003) * 0.8, (i - 0.3) * bar * SR)
    arps = [["F4", "A4", "C5", "E5"], ["E4", "A4", "C5", "G5"], ["D4", "F4", "A4", "D5"], ["E4", "G4", "C5", "A4"]]
    for b in range(32):
        notes = arps[(b // 8) % 4]
        for s in range(2):
            if r.random() < 0.8:
                place(buf, bell(hz(notes[(b * 2 + s) % 4]), 2.0) * 0.16, (b * beat + s * beat / 2) * SR)
    return norm(buf, -25)


def radio_song(r):
    beat = 60 / 84.0
    bars = 8
    n = int(bars * 4 * beat * SR)
    buf = np.zeros(n)
    chords = [["A2", "C3", "E3", "G3"], ["F2", "A2", "C3", "E3"], ["C3", "E3", "G3", "B3"], ["G2", "B2", "D3", "F#3"]]
    for i in range(bars):
        c = chords[i % 4]
        for b in range(4):
            tt = np.arange(int(beat * 0.9 * SR)) / SR
            ch = sum(epiano(hz(x), beat * 0.9) for x in c) * 0.12
            place(buf, ch * (1.0 if b in (0, 2) else 0.6), (i * 4 + b + 0.5) * beat * SR)
        place(buf, kick(0.3) * 0.5, (i * 4) * beat * SR)
        place(buf, kick(0.3) * 0.4, (i * 4 + 2.5) * beat * SR)
        place(buf, snare(r) * 0.3, (i * 4 + 1) * beat * SR)
        place(buf, snare(r) * 0.3, (i * 4 + 3) * beat * SR)
    melody = ["E4", "G4", "A4", "C5", "B4", "A4", "G4", "E4", "D4", "E4", "G4", "A4", "G4", "E4", "D4", "C4"]
    for k, m in enumerate(melody):
        place(buf, bell(hz(m), 1.6) * 0.14, (k * 2 + 0.25) * beat * SR)
    vinyl = hp(r.standard_normal(n), 3000) * 0.004
    clicks = (r.random(n) > 0.9997) * r.uniform(-0.15, 0.15, n)
    x = norm(buf + vinyl + clicks, -21)
    x = np.tanh(bp(np.concatenate([x, x]), 280, 3600)[n:] * 2.2) / 2.2   # heard through a radio: band-limited, a little driven
    return norm(x + loop_noise(r, n, 6000) * 0.006, -21)


def ebs_tone(r):
    """The emergency broadcast's attention signal: 853 Hz and 960 Hz together, 2.5 s, then a short hiss."""
    n = int(3.2 * SR)
    t = np.arange(n) / SR
    tone = (np.sin(2 * np.pi * 853 * t) + np.sin(2 * np.pi * 960 * t)) * 0.5 * env(n, 0.01, 0.02)
    tone[int(2.5 * SR):] = 0
    hiss = bp(r.standard_normal(n), 300, 3400) * 0.03
    return norm(tone + hiss, -16)


TRACKS = {"calm": calm, "tense": tense, "combat": combat, "safe": safe, "radio_song": radio_song, "ebs_tone": ebs_tone}


def write(name, x, wav_only):
    os.makedirs(OUT, exist_ok=True)
    pcm = (np.clip(x, -1, 1) * 32767).astype(np.int16)
    tmp = tempfile.NamedTemporaryFile(suffix=".wav", delete=False)
    with wave.open(tmp.name, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    if wav_only:
        path = os.path.join(OUT, name + ".wav")
        os.replace(tmp.name, path)
        return path
    path = os.path.join(OUT, name + ".ogg")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp.name, "-c:a", "libvorbis", "-q:a", "4", path], check=True)
    os.unlink(tmp.name)
    return path


if __name__ == "__main__":
    wav_only = "--wav" in sys.argv
    for i, (name, fn) in enumerate(TRACKS.items()):
        x = fn(np.random.default_rng(9400 + i))
        p = write(name, x, wav_only)
        print("%-10s %5.1f s  rms %5.1f dBFS  -> %s" % (name, len(x) / SR, 20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-9), os.path.relpath(p, ROOT)))
