#!/usr/bin/env python3
"""Uncle Bao's song (WP-215, side_song): his own two verses, an old ballad's tune, and the machine that plays behind him.

As sing.py (Captain Chen's): his voice, word by word, put on the notes with the WORLD vocoder; a little flat on "door". The words are the owner's (story pack),
the tune and the accompaniment this project's: a slow rumba in A minor, as every machine of this kind has it: accordion, guitar, bass, maracas, a wood block.

  python3 tools/voice/sing_rain.py    # then: python3 tools/voice/generate_voice.py --adopt
-> game/audio/voice/lines/uncle_bao/side_song.09.ogg, .10.ogg (sung, with the echo), and in assets/Audio/Story/: rain_song.ogg (the machine; from its
second verse on with his voice in it), rain_alone.ogg (without a machine), other_song.ogg (somebody else's song, loops), kara_fanfare.ogg."""
import os, sys, tempfile
import numpy as np, soundfile as sf
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.path.join(HERE, "..", "audio")]
import sing, generate_voice as gv
from layers import ROOT, SR, lp, hp, bp, save

BEAT = .62; sing.BEAT = BEAT; BAR = 4 * BEAT
sing.N["D-"] = 49.55       # he is always flat on that word
V1 = [["rain", [["A", 2]]], ["on", [["G", 1]]], ["the", [["E", 1]]], ["window", [["G", 1.5], ["E", 1.5]], [.44]], ["and", [["D", 1]]],
      ["rain", [["E", 2]]], ["on", [["D", 1]]], ["the", [["C", 1]]], ["door", [["D-", 3]]], 1,
      ["nobody", [["E", 1], ["G", 1], ["A", 1]], [.32, .62]], ["asks", [["c", 1]]], ["me", [["A", 3]]], ["to", [["G", 1]]],
      ["sing", [["E", 2]]], ["any", [["D", 1], ["C", 1]], [.45]], ["more", [["A2", 3.6]]]]
V2 = [["rain", [["c", 3]]], ["if", [["A", .5]]], ["you", [["G", .5]]], ["see", [["A", 1.5]]], ["her", [["E", 1.5]]], ["then", [["G", 1]]],
      ["tell", [["A", 2]]], ["her", [["G", 1]]], ["from", [["E", 1]]], ["me", [["G", 3]]], ["the", [["E", 1]]],
      ["lamp", [["D", 2]]], ["is", [["C", 1]]], ["still", [["D", 1]]], ["on", [["E", 3]]], ["and", [["D", .5]]], ["there's", [["C", .5]]],
      ["water", [["D", 1], ["E", 1]], [.45]], ["for", [["D", 2]]], ["tea", [["A2", 3.6]]]]
A = {"Am": (45, 48, 52), "C": (48, 52, 55), "Dm": (50, 53, 57), "F": (41, 45, 48), "G": (43, 47, 50), "E": (40, 44, 47)}
C1 = ["Am", "C", "Am", "Dm", "C", "Am", "E", "Am"]; C2 = ["F", "C", "Dm", "G", "Dm", "Am", "E", "Am"]


def hz(m): return 440 * 2 ** ((m - 69) / 12)


def pluck(r, m, sec, soft=.5):
    n = int(sec * SR); p = int(SR / hz(m)); y = np.zeros(n); buf = lp(np.r_[r.standard_normal(p), np.zeros(8)], 2600)[:p]; buf -= buf.mean(); d = .994 - .004 * soft
    out = np.empty(n); b = list(buf)
    for i in range(n): v = b[i % p]; out[i] = v; b[i % p] = d * (.5 * v + .5 * b[(i + 1) % p])
    return out / np.abs(out).max() * np.minimum(1, (n - np.arange(n)) / (.03 * SR))


def reed(m, sec, r):
    n = int(sec * SR); t = np.arange(n) / SR; y = np.zeros(n); vib = .10 * np.clip((t - .25) / .4, 0, 1) * np.sin(2 * np.pi * 5.3 * t)
    for cents, g in ((-6, 1), (7, .9)):
        f = hz(m + cents / 100 + vib); ph = 2 * np.pi * np.cumsum(np.full(n, 1.0) * f) / SR; y += g * sum(np.sin(k * ph + k) * a for k, a in ((1, 1), (2, .55), (3, .62), (4, .30), (5, .34), (6, .12), (7, .16)) if hz(m) * k < SR * .45)
    return y / 4 * np.minimum(1, t / .05) * np.minimum(1, (sec - t) / .09)


def put(y, at, x, g=1.0): i = max(int(at * SR), 0); x = x[:max(len(y) - i, 0)]; y[i:i + len(x)] += g * x


def band(r, chords, lead, bars):
    """The machine's own band: [chords] a bar each, [lead] [(beat, note, beats)] for the accordion."""
    y = np.zeros(int((bars * BAR + 1.8) * SR)); cache = {}
    def pl(m, s): return cache.setdefault((m, s), pluck(r, m, s))
    for b in range(bars):
        c = A[chords[b % len(chords)]]; t0 = b * BAR; low = c[0] if c[0] < 46 else c[0] - 12
        for beat, m, s, g in ((0, low, 1.5, .55), (1.5, low + 7, .5, .34), (2, low, 1, .46), (3, low + 7, 1, .40)):
            n = int(s * BEAT * SR); t = np.arange(n) / SR; put(y, t0 + beat * BEAT, (np.sin(2 * np.pi * hz(m) * t) + .35 * np.sin(4 * np.pi * hz(m) * t)) * np.exp(-t / .55) * np.minimum(1, t / .006), g * .55)
        tones = [c[0] + 12, c[1] + 12, c[2] + 12, c[0] + 24]
        for k, i in enumerate((0, 1, 2, 3, 2, 1, 2, 1)): put(y, t0 + k * BEAT / 2 + r.normal(0, .004), pl(tones[i], 1.0), .20 if k else .27)
        for k in range(8): n = int(.07 * SR); put(y, t0 + k * BEAT / 2, hp(r.standard_normal(n), 4200) * np.exp(-np.arange(n) / (.014 * SR)), .055 if k % 2 else .032)      # maracas
        for beat in (1, 2.5, 3): n = int(.09 * SR); t = np.arange(n) / SR; put(y, t0 + beat * BEAT, np.sin(2 * np.pi * (820 if beat != 2.5 else 640) * t) * np.exp(-t / .016), .10)            # the block
        n = int(BAR * SR); t = np.arange(n) / SR; put(y, t0, sum(np.sin(2 * np.pi * hz(m + 12) * t + m) + .4 * np.sin(4 * np.pi * hz(m + 12) * t) for m in c) * np.minimum(1, t / .5) * np.minimum(1, (BAR - t) / .35), .020)
    for beat, m, s in lead: put(y, beat * BEAT, reed(m, s * BEAT * .97, r), .20)
    return y


def tune(song, up=12, at=0.0):
    """A verse as the accordion plays it."""
    out, t = [], at
    for w in song:
        if not isinstance(w, list): t += w; continue
        for n, b in w[1]: out.append((t, round(sing.N[n]) + up, b)); t += b
    return out


def echo(x, sr, wet=.42):
    """All the echo he has got."""
    y = np.r_[x, np.zeros(int(1.9 * sr))]; out = y.copy(); d = int(.31 * sr); g = wet
    for k in range(1, 6): e = lp_sr(y, 3200 - 380 * k, sr); out[d * k:] += g * e[:-d * k]; g *= .55
    return out


def lp_sr(x, f, sr): from scipy import signal; return signal.sosfiltfilt(signal.butter(2, f / (sr / 2), output="sos"), x)


def up(x, sr): n = int(len(x) * SR / sr); return np.interp(np.arange(n) * sr / SR, np.arange(len(x)), x)


def speaker(y): return np.tanh(1.5 * (hp(lp(y, 6800), 110)) / np.percentile(np.abs(y), 99.7)) * .8


def main():
    r = np.random.default_rng(31); cast = {c["character"]: c for c in gv.read_csv(gv.CAST_CSV)}; v = cast["uncle_bao"]["voice"]; tts = gv.Tts(); tmp = tempfile.mkdtemp()
    for w in {s[0] for l in (V1, V2) for s in l if isinstance(s, list)}: tts.prepare(w, True)
    raw = {}
    for name, song in (("09", V1), ("10", V2)):
        y, sr = sing.sing(tts, v, song, 40 + int(name)); raw[name] = (y, sr); p = os.path.join(tmp, "s.wav"); e = echo(y, sr); sf.write(p, e / np.abs(e).max() * .75, sr); gv.encode(p, os.path.join(gv.VOICE_DIR, "lines", "uncle_bao", "side_song.%s.ogg" % name), "none", 0); print("side_song.%s %.1f s" % (name, len(e) / sr))
    # The machine: four bars before he comes in, two verses, four bars of accordion, two verses (with him), two bars to the end.
    chords = C1[4:] + C1 + C2 + C2[4:] + C1 + C2 + ["Am", "Am"]; bars = len(chords); lead = tune(V1, 12)[8:]; first = lead[0][0]; lead = [(b - 16, m, s) for b, m, s in lead if b >= 16]
    mid = [(b - 16 + 80, m, s) for b, m, s in tune(V2, 12) if b >= 16]; end = [((bars - 2) * 4, 57 + 12, 3.0), ((bars - 2) * 4 + 3.2, 64, 4.0)]
    y = band(r, chords, lead + mid + end, bars); lead_in = 28 * sing.FRAME / 1000
    for name, bar in (("09", 24), ("10", 32)):
        x, sr = raw[name]; e = up(echo(x, sr), sr); put(y, bar * BAR - lead_in, e / np.abs(e).max(), .62)
    save(os.path.join(ROOT, "assets/Audio/Story/rain_song.ogg"), speaker(y)); print("rain_song %.1f s, verses at bars 4, 12, 24, 32; a bar is %.2f s; the voice leads by %.2f s" % (len(y) / SR, BAR, lead_in))
    a = np.concatenate([up(*raw["09"]), np.zeros(int(.8 * SR)), up(*raw["10"])]); w = a.copy()
    for d, g in ((.031, .35), (.047, .28), (.071, .20), (.113, .13)): k = int(d * SR); w[k:] += g * lp(a[:-k], 2400)
    save(os.path.join(ROOT, "assets/Audio/Story/rain_alone.ogg"), lp(w / np.abs(w).max() * .7, 5200))
    # Somebody else's: the same machine, another song.
    o = ["Dm", "Dm", "G", "C", "F", "Dm", "E", "Am"]; m = [(0, 69, 1.5), (1.5, 72, .5), (2, 74, 2), (4, 72, 1), (5, 69, 3), (8, 71, 1.5), (9.5, 74, .5), (10, 71, 2), (12, 67, 4), (16, 69, 1), (17, 72, 1), (18, 77, 2), (20, 74, 1), (21, 72, 1), (22, 69, 2), (24, 71, 2), (26, 68, 2), (28, 69, 4)]
    y = band(r, o * 2, m + [(b + 32, n + (12 if n < 70 else 0), s) for b, n, s in m], 16); n = int(16 * BAR * SR); z = y[:n].copy(); z[:len(y) - n] += y[n:]; save(os.path.join(ROOT, "assets/Audio/Story/other_song.ogg"), speaker(z))
    # A hundred points.
    y = np.zeros(int(3.4 * SR))
    for t, m, s in ((0, 67, .14), (.14, 72, .14), (.28, 76, .14), (.42, 79, .42), (.86, 76, .16), (1.02, 79, 1.1)):
        for k, g in ((0, 1), (-5, .6), (-12, .5)): put(y, t, reed(m + k, s + .06, r), .30 * g)
    for k in range(18): n = int(.5 * SR); tt = np.arange(n) / SR; put(y, 1.05 + k * .055, np.sin(2 * np.pi * hz(84 + (k * 7) % 24) * tt) * np.exp(-tt / .10), .10)
    save(os.path.join(ROOT, "assets/Audio/Story/kara_fanfare.ogg"), speaker(y))


if __name__ == "__main__":
    main()
