#!/usr/bin/env python3
"""Synthesizes the garbage-truck tune (WP-134, D-095): the opening of Beethoven's "Für Elise" (public
domain), played the way Taipei's garbage trucks play it: a bright electronic chime through a horn
loudspeaker (band-limited, slightly overdriven). Our own rendering from the score, not a recording.
Writes a mono 16-bit 22.05 kHz loop. Usage: python3 make_fur_elise.py <out.wav>  (needs numpy)"""
import sys, wave
import numpy as np

SR = 22050
S16 = 0.135                      # seconds per sixteenth note
NOTE = {"C": 0, "C#": 1, "D": 2, "D#": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "G#": 8, "A": 9, "A#": 10, "B": 11}


def freq(n):
    name, octave = n[:-1], int(n[-1])
    return 440.0 * 2 ** ((NOTE[name] + 12 * (octave + 1) - 69) / 12)


# Each bar of 3/8 = six sixteenths: (start sixteenth, note, length in sixteenths). Melody, then bass.
PICKUP = [(0, "E5", 1), (1, "D#5", 1)]
A1 = [(0, "E5", 1), (1, "D#5", 1), (2, "E5", 1), (3, "B4", 1), (4, "D5", 1), (5, "C5", 1)]
A2 = [(0, "A4", 2), (3, "C4", 1), (4, "E4", 1), (5, "A4", 1), (0, "A2", 1), (1, "E3", 1), (2, "A3", 1)]
A3 = [(0, "B4", 2), (3, "E4", 1), (4, "G#4", 1), (5, "B4", 1), (0, "E2", 1), (1, "E3", 1), (2, "G#3", 1)]
A4 = [(0, "C5", 2), (3, "E4", 1), (4, "E5", 1), (5, "D#5", 1), (0, "A2", 1), (1, "E3", 1), (2, "A3", 1)]
A7 = [(0, "B4", 2), (3, "E4", 1), (4, "C5", 1), (5, "B4", 1), (0, "E2", 1), (1, "E3", 1), (2, "G#3", 1)]
END1 = [(0, "A4", 4), (0, "A2", 1), (1, "E3", 1), (2, "A3", 1), (4, "E5", 1), (5, "D#5", 1)]
END2 = [(0, "A4", 2), (3, "B4", 1), (4, "C5", 1), (5, "D5", 1), (0, "A2", 1), (1, "E3", 1), (2, "A3", 1)]
B1 = [(0, "E5", 3), (3, "G4", 1), (4, "F5", 1), (5, "E5", 1), (0, "C3", 1), (1, "G3", 1), (2, "C4", 1)]
B2 = [(0, "D5", 3), (3, "F4", 1), (4, "E5", 1), (5, "D5", 1), (0, "G2", 1), (1, "G3", 1), (2, "B3", 1)]
B3 = [(0, "C5", 3), (3, "E4", 1), (4, "D5", 1), (5, "C5", 1), (0, "A2", 1), (1, "E3", 1), (2, "A3", 1)]
B4 = [(0, "B4", 2), (3, "E4", 1), (4, "E5", 1), (5, "D#5", 1), (0, "E2", 1), (1, "E3", 1), (2, "E4", 1)]
A_SECTION = [A1, A2, A3, A4, A1, A2, A7]
# The truck loops: A, A (second ending into B), B, A, then a breath before it starts again.
BARS = A_SECTION + [END1] + A_SECTION + [END2, B1, B2, B3, B4] + A_SECTION + [END1[:3]]
REST_AFTER = 4                    # sixteenths of silence before the loop restarts


def tone(f, dur, amp):
    n = int(dur * SR)
    t = np.arange(n) / SR
    # Bright chime: fundamental with a few square-ish partials, a quick attack and exponential decay.
    w = (np.sin(2 * np.pi * f * t) + 0.45 * np.sin(2 * np.pi * 3 * f * t) + 0.22 * np.sin(2 * np.pi * 5 * f * t)
         + 0.18 * np.sin(2 * np.pi * 2 * f * t))
    env = np.minimum(1.0, t / 0.006) * np.exp(-t * 3.2)
    return w * env * amp


def main(out):
    total = (2 + 6 * len(BARS) + REST_AFTER) * S16 + 1.5
    buf = np.zeros(int(total * SR) + SR)
    def place(start16, note, length16, amp):
        i = int(start16 * S16 * SR)
        x = tone(freq(note), length16 * S16 + 0.45, amp)
        buf[i:i + len(x)] += x
    for s, n, l in PICKUP:
        place(s, n, l, 0.5)
    pos = 2
    for bar in BARS:
        for s, n, l in bar:
            place(pos + s, n, l, 0.36 if int(n[-1]) <= 3 else 0.5)
        pos += 6
    end = int((pos + REST_AFTER) * S16 * SR)
    y = buf[:end]
    # Horn loudspeaker: cut the lows and highs (simple one-pole filters), then a soft overdrive.
    hp = np.zeros_like(y); lp = np.zeros_like(y)
    a_hp = 0.93; a_lp = 0.45
    prev_x = 0.0; prev = 0.0
    for i in range(len(y)):                      # ~60 s at 22 kHz: fast enough
        prev = a_hp * (prev + y[i] - prev_x); prev_x = y[i]; hp[i] = prev
    acc = 0.0
    for i in range(len(hp)):
        acc += a_lp * (hp[i] - acc); lp[i] = acc
    z = np.tanh(lp * 1.6)
    z = z / np.max(np.abs(z)) * 0.85
    pcm = (z * 32767).astype(np.int16)
    with wave.open(out, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
    print("wrote %s: %.1f s" % (out, len(pcm) / SR))


if __name__ == "__main__":
    main(sys.argv[1])
