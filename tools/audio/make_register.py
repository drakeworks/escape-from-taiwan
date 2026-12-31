#!/usr/bin/env python3
"""WP-215 (side_class): Mr. Peng's tape. His register of class 3-2, thirty-one numbers, two seconds after each; number seven sits up straight; he coughs
before nineteen, the same cough every morning. Spoken by his voice (voice_cast.csv), then through a school's horn loudspeakers. And the same register as it
is read on the temple's steps afterwards, by the class monitor, one to thirty-one, without a loudspeaker.
Usage (project root): python3 tools/audio/make_register.py  ->  assets/Audio/Story/register.ogg, register_yard.ogg, game/story/side/register_times.json"""
import csv, json, os, sys, tempfile
import numpy as np, soundfile as sf
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.path.join(HERE, "..", "voice")]
from layers import ROOT, SR, hp, lp, bp, save, decode
import generate_voice as gv

CAST = {r["character"]: r for r in csv.DictReader(open(os.path.join(ROOT, "game/audio/voice/voice_cast.csv"), encoding="utf-8-sig"))}
WORDS = "one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen seventeen eighteen nineteen twenty".split()


def word(n): return WORDS[n - 1] if n <= 20 else ("twenty" if n < 30 else "thirty") + (" " + WORDS[n % 10 - 1] if n % 10 else "")


def speak(tts, text, who, tmp):
    p = os.path.join(tmp, "w.wav"); c = CAST[who]; tts.say(text, c["voice"], float(c["speed"]), p); x, sr = sf.read(p, dtype="float64")
    e = np.convolve(np.abs(x), np.ones(240) / 240, "same"); k = np.flatnonzero(e > .012 * e.max()); x = x[max(k[0] - 200, 0):k[-1] + 600]
    n = int(len(x) * SR / sr); return np.interp(np.arange(n) * sr / SR, np.arange(len(x)), x) / np.abs(x).max()


def cough(r):
    """Two short coughs behind a hand, close to the microphone."""
    out = np.zeros(int(1.3 * SR))
    for at, g, f0 in ((.05, 1.0, 150), (.48, .72, 135)):
        n = int(.30 * SR); t = np.arange(n) / SR; e = np.minimum(t / .008, 1) * np.exp(-t / .07) + .35 * np.exp(-((t - .13) / .05) ** 2)
        x = bp(r.standard_normal(n), 380, 2600) * 1.6 + .5 * np.sign(np.sin(2 * np.pi * f0 * (1 - .25 * t) * t)) * np.exp(-t / .05); x = lp(x, 3400) * e; i = int(at * SR); out[i:i + n] += g * x / np.abs(x).max()
    return out * .7


def gong():
    x = decode(os.path.join(ROOT, "assets/Audio/Taiwan/temple_gong.ogg")); x = x[:int(4.2 * SR)]; x = x * np.minimum(1, np.linspace(6, 0, len(x))); return .8 * x / np.abs(x).max()


def lay(parts):
    n = int((max(t + len(x) / SR for t, x in parts) + .5) * SR); y = np.zeros(n)
    for t, x in parts: i = int(t * SR); y[i:i + len(x)] += x
    return y


def horn(y, r):
    y = y + .004 * r.standard_normal(len(y)); y = np.tanh(2.2 * bp(y, 420, 3300)); y = y + .7 * bp(y, 1200, 1900); out = y.copy()
    for d, g in ((.115, .34), (.21, .22), (.36, .13), (.52, .07)): k = int(d * SR); out[k:] += g * lp(y[:-k], 1800)     # off the block and the wall
    return out


def level(y, rms): v = np.sqrt((y[np.abs(y) > .02 * np.abs(y).max()] ** 2).mean()); return np.clip(y * rms / v, -.96, .96)


if __name__ == "__main__":
    r = np.random.default_rng(3201); tts = gv.Tts(); times = {"calls": [], "from": 0.0, "to": 0.0, "length": 0.0, "yard": []}
    with tempfile.TemporaryDirectory() as tmp:
        parts = [(0.2, gong())]; t = 3.6; x = speak(tts, "Good morning, class three two. Phones away.", "teacher_peng", tmp); times["from"] = t; parts.append((t, x)); t += len(x) / SR + 1.6
        for n in range(1, 32):
            if n == 19: x = cough(r); parts.append((t, x)); t += len(x) / SR + .25
            x = speak(tts, "Number %s." % word(n), "teacher_peng", tmp); parts.append((t, x)); times["calls"].append(round(t + len(x) / SR, 2)); t += len(x) / SR + 2.0
            if n == 7: x = speak(tts, "Sit up straight, number seven.", "teacher_peng", tmp); parts.append((t, x)); t += len(x) / SR + 1.6
        times["to"] = round(t, 2); y = lay(parts); times["length"] = round(len(y) / SR, 2); save(os.path.join(ROOT, "assets/Audio/Story/register.ogg"), level(horn(y, r), .16))
        parts, t = [], .3
        for n in range(1, 32): x = speak(tts, word(n).capitalize() + ".", "pei_shan", tmp); parts.append((t, .8 * x)); times["yard"].append(round(t, 2)); t += len(x) / SR + 1.25
        save(os.path.join(ROOT, "assets/Audio/Story/register_yard.ogg"), level(lp(lay(parts), 7000), .10))
    json.dump(times, open(os.path.join(ROOT, "game/story/side/register_times.json"), "w")); print(times)
