#!/usr/bin/env python3
"""Captain Chen's song (WP-210): the placeholder voice, made to sing.

The words and the tune are this project's own. Each word is spoken by the character's voice (generate_voice.py's), taken apart
with the WORLD vocoder, and put together again on the notes of [SONG]: consonants keep their length, vowels are held, the pitch
follows the tune with a slide into each note and a slow shake on the long ones. He sings a little flat and a little late: he is
a fisherman. The lines are "recorded" in voice_lines.csv, so generate_voice.py leaves them as they are.

Usage (project root):
  python3 tools/voice/sing.py            # makes the lines, then run: python3 tools/voice/generate_voice.py --adopt
Setup: as generate_voice.py, and pip install pyworld scipy
"""
import os, sys, tempfile
import numpy as np, soundfile as sf, pyworld as pw
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import generate_voice as gv

BEAT = 0.50       # seconds
FRAME = 5.0       # ms
C3 = 48
N = {"G2": 43, "A2": 45, "C": 48, "D": 50, "E": 52, "G": 55, "A": 57, "c": 60}
# [word as spoken, [[note, beats] per syllable], where each later syllable begins (0-1 of the word's voiced part)]; a number is a rest.
SONG = {
    "1": [["harbor", [["C", 1], ["D", 1]], [.50]], ["lights", [["E", 3]]], .5, ["harbor", [["D", 1], ["E", 1]], [.50]], ["lights", [["G", 3]]], .5,
          ["one", [["A", 1]]], ["by", [["G", 1]]], ["one", [["E", 3]]], .8,
          ["call", [["G", 1]]], ["the", [["E", 1]]], ["boats", [["D", 2]]], ["in", [["C", 2]]], .3,
          ["for", [["C", .6]]], ["the", [["D", .6]]], ["fishing", [["E", 1], ["D", 1]], [.50]], ["is", [["C", 1]]], ["done", [["D", 4]]]],
    "2": [["leave", [["C", 1]]], ["me", [["D", 1]]], ["a", [["D", 1]]], ["lamp", [["E", 3]]], .2,
          ["where", [["G", .7]]], ["the", [["G", .6]]], ["white", [["A", 2]]], ["waves", [["G", 1.3]]], ["foam", [["E", 4]]]],
    "3": [["the", [["D", .8]]], ["golden", [["E", 1.5], ["D", .8]], [.52]], ["harvest", [["C", 1.5], ["A2", 1]], [.45]], ["brings", [["C", 1.2]]],
          ["every", [["D", 1], ["E", .8]], [.45]], ["one", [["D", 1.4]]], ["home", [["C", 6]]]],
}


def spoken(tts, word, voice, tmp):
    """A word by the voice, its silences cut: (samples, rate)."""
    p = os.path.join(tmp, "w.wav"); tts.say(word + ".", voice, 0.85, p); x, sr = sf.read(p, dtype="float64")
    e = np.convolve(np.abs(x), np.ones(240) / 240, "same"); k = np.flatnonzero(e > .006 * e.max()); return x[max(k[0] - 120, 0):k[-1] + 240].copy(), sr


def parts(x, sr, syllables):
    """WORLD's view of a word: its spectrum and breath per frame, and where the held (voiced, loud) part begins and ends."""
    f0, t = pw.harvest(x, sr, f0_floor=60, f0_ceil=320, frame_period=FRAME); f0 = pw.stonemask(x, f0, t, sr)
    sp = pw.cheaptrick(x, f0, t, sr); ap = pw.d4c(x, f0, t, sr); en = np.sqrt(sp.mean(1)); v = (f0 > 0) & (en > .10 * en.max())
    edge = np.flatnonzero(np.diff(np.r_[0, v.astype(int), 0])); runs = [list(q) for q in zip(edge[::2], edge[1::2]) if q[1] - q[0] >= 6]; k = max(range(len(runs)), key=lambda j: runs[j][1] - runs[j][0]); a, b = runs[k]; reach = 6 if syllables == 1 else 34
    while k > 0 and syllables > 1 and a - runs[k - 1][1] <= reach: k -= 1; a = runs[k][0]
    for q in runs:
        if 0 <= q[0] - b <= reach: b = q[1]
    voiced = f0 > 0; e = np.flatnonzero(np.diff(np.r_[1, voiced.astype(int), 1]))      # holes of a frame or two in a vowel are no consonants
    for i, j in zip(e[::2], e[1::2]):
        if j - i <= 4: voiced[i:j] = True
    return voiced, sp, ap, en, (int(a), int(b))


def fit(n_out, marks_in, marks_out):
    """For each frame of the note, the frame of the word it is made from."""
    return np.interp(np.arange(n_out), marks_out, marks_in)


def sing(tts, voice, song, seed=7):
    g = np.random.default_rng(seed); SP, AP, F0, V = [], [], [], []; sr = 24000; tmp = tempfile.mkdtemp()
    def silence(n):
        SP.append(np.full((n, 513), 1e-12)); AP.append(np.ones((n, 513))); F0.append(np.zeros(n)); V.append(np.zeros(n))
    last = None; silence(28)      # room for the first word's consonant
    for step in song:
        if not isinstance(step, list): silence(int(step * BEAT * 1000 / FRAME)); last = None; continue
        word, notes = step[0], step[1]; cuts = step[2] if len(step) > 2 else []
        x, sr = spoken(tts, word, voice, tmp); f0, sp, ap, en, (a, b) = parts(x, sr, len(notes))
        beats = [n[1] for n in notes]; total = int(sum(beats) * BEAT * 1000 / FRAME); tail = min(len(f0) - b, 34); head = a
        # Its first consonant comes before the beat (taken from the sound before it), its last one after the held vowel.
        room = sum(len(q) for q in F0); early = min(head, 26, room); n_out = early + total; hold = max(total - tail - 4, 10)
        edges = [0.0]; [edges.append(c) for c in cuts]; edges.append(1.0); mi = [max(head - early, 0), a]; mo = [0, early]; at = early
        for k in range(len(notes)):   # each syllable: a quick way in, the vowel held, a quick way out
            s0 = a + (b - a) * edges[k]; s1 = a + (b - a) * edges[k + 1]; ln = hold * beats[k] / sum(beats); inn = min((s1 - s0) * .30, 14); out = min((s1 - s0) * .30, 14)
            if ln > inn + out + 6: mi += [s0 + inn, s1 - out]; mo += [at + inn, at + ln - out]
            mi.append(s1); mo.append(at + ln); at += ln
        mi.append(min(b + tail, len(f0) - 1)); mo.append(n_out)
        idx = np.clip(fit(n_out, mi, mo), 0, len(f0) - 1); i0 = np.floor(idx).astype(int); i1 = np.minimum(i0 + 1, len(f0) - 1); w = (idx - i0)[:, None]
        s = np.exp(np.log(sp[i0] + 1e-14) * (1 - w) + np.log(sp[i1] + 1e-14) * w); q = ap[i0] * (1 - w) + ap[i1] * w; voiced = f0[np.round(idx).astype(int)] > 0
        # The tune: a slide into each note, flat by a little, a slow shake once it is held.
        m = np.zeros(n_out); at = early; prev = last if last is not None else N[notes[0][0]] - 2.0
        for (note, bt) in notes:
            ln = hold * bt / sum(beats); k0, k1 = int(at), int(at + ln) + 4; t = np.arange(max(min(k1, n_out) - k0, 0)) * FRAME / 1000
            goal = N[note] + g.normal(-.12, .10); m[k0:k0 + len(t)] = goal + (prev - goal) * np.exp(-t / .055) + .22 * np.clip((t - .35) / .5, 0, 1) * np.sin(2 * np.pi * 4.8 * t) - .25 * np.clip((t - ln * FRAME / 1000 + .25) / .25, 0, 1); prev = goal; at += ln
        m[:early] = m[early] if early < n_out else N[notes[0][0]]; last = prev
        f = np.where(voiced, 440 * 2 ** ((m - 69) / 12), 0.0)
        # One loudness for every word, swelling a little in the middle of a long note.
        lvl = np.sqrt(s[early:early + int(hold)].mean()); s = s / max(lvl, 1e-9) ** 2 * 1e-3; u = np.linspace(0, 1, n_out); s *= (.75 if word in ('the', 'a', 'for', 'in', 'is', 'by') else 1.0) ** 2; s *= (.75 + .35 * np.sin(np.pi * np.clip(u * 1.1, 0, 1)))[:, None] ** 2
        if early:   # let the word before it give way
            for store in (SP, AP, F0):
                joined = np.concatenate(store) if len(store) > 1 else store[0]; store[:] = [joined[:-early]]
        SP.append(s); AP.append(q); F0.append(f)
    sp = np.concatenate(SP); ap = np.concatenate(AP); f0 = np.concatenate(F0)
    # Joins: smooth over 20 ms.
    k = np.array([1, 2, 3, 2, 1.]); k /= k.sum(); ls = np.log(sp + 1e-14); ls = np.apply_along_axis(lambda c: np.convolve(np.pad(c, 2, "edge"), k, "valid"), 0, ls)
    y = pw.synthesize(np.ascontiguousarray(f0), np.ascontiguousarray(np.exp(ls)), np.ascontiguousarray(np.clip(ap, 1e-3, 1)), sr, FRAME)
    return y / np.abs(y).max() * .7, sr


def main():
    cast = {c["character"]: c for c in gv.read_csv(gv.CAST_CSV)}; v = cast["captain_chen"]; tts = gv.Tts(); out = os.environ.get("SING_OUT") or os.path.join(gv.VOICE_DIR, "lines", "captain_chen"); tmp = tempfile.mkdtemp(); made = {}
    for w in {s[0] for l in SONG.values() for s in l if isinstance(s, list)}: tts.prepare(w, True)
    for name, song in SONG.items():
        y, sr = sing(tts, v["voice"], song, 7 + int(name)); made[name] = y; p = os.path.join(tmp, "s.wav"); sf.write(p, y, sr); gv.encode(p, os.path.join(out, "chen_song.%s.ogg" % name), "none", 0); print("chen_song.%s  %.1f s" % (name, len(y) / sr))
    gap = np.zeros(int(sr * .45)); p = os.path.join(tmp, "s.wav"); sf.write(p, np.concatenate([made["1"], gap, made["2"], gap, made["3"]]), sr); gv.encode(p, os.path.join(out, "chen_song.all.ogg"), "none", 0)


if __name__ == "__main__":
    main()
