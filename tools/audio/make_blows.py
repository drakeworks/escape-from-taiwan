#!/usr/bin/env python3
"""WP-172: blows, swings and shots with weight, three of each, and the combat cues, to assets/Audio/Weapons/ and
assets/Audio/Combat/. Every one in layers: the crack at the front, a body under it, the room after it; open-licence recordings
(assets/open/sounds, named in SOURCES_USED.md) over synthesis. As loud as the sounds they replace (LEVEL, measured from those).
They replace the single files of the same names from make_weapons.py and the cues of make_hits.py.
Seeded. Mono 22.05 kHz, Ogg Vorbis. Usage (from the project root): python3 tools/audio/make_blows.py [names, e.g. hit_wood hurt]"""
import os, sys
import numpy as np
from scipy import signal
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from layers import *

LEVEL = {"hit_blunt": -15.7, "hit_sharp": -14.2, "hit_hard": -13.9, "hit_wood": -16.8, "swing_light": -10.3, "swing_heavy": -10.4,
         "shot_pistol": -12.1, "shot_shotgun": -13.0, "shot_nailgun": -14.5, "shot_flare": -15.8, "shot_slingshot": -15.5, "shot_speargun": -12.3, "shot_pneumatic": -14.9,
         "hurt": -12.5, "hit_body": -13.1, "hit_head": -15.3, "hit_kill": -13.0}


def unit(x):
    return x / (np.max(np.abs(x)) + 1e-9)


def modes(freqs, decays, gains, sec, r):
    """A struck thing: its own tones, each dying at its own rate."""
    t = t_(sec)
    return unit(sum(g * np.sin(2 * np.pi * f * t + r.uniform(0, 6)) * np.exp(-k * t) for f, k, g in zip(freqs, decays, gains) if f < SR * .47) * np.minimum(1, t / .0005) * np.minimum(1, (sec - t) / (.3 * sec)))


def squelch(r, sec, n=9, lo=180, hi=900):
    """Wet: small cavities closing, each a tone that rises."""
    out = np.zeros(int(sec * SR))
    for _ in range(n):
        l = r.uniform(.012, .035); t = t_(l); f = r.uniform(lo, hi)
        b = np.sin(2 * np.pi * (f * t + f * r.uniform(4, 12) * t * t)) * np.exp(-t * r.uniform(60, 130)) * np.minimum(1, t * 900)
        a = int(r.uniform(0, max(.001, sec - l - .005)) * SR); out[a:a + len(b)] += b * r.uniform(.3, 1)
    return unit(out)


def swoosh(r, sec, lo, hi, peak=.5, width=.55, flutter=0.0):
    """Air cut by something: noise through a band that climbs and falls with its speed. No steps in it."""
    n = int(sec * SR); f, t, S = signal.stft(np.pad(noise(r, sec), (512, 512)), SR, nperseg=512, noverlap=448)
    p = np.clip((t * SR - 512) / n, 0, 1); v = np.where(p < peak, p / peak, (1 - p) / (1 - peak)); v = np.sin(v * np.pi / 2) ** 1.6
    c = lo * (hi / lo) ** v; S = S * np.exp(-.5 * (np.log2(np.maximum(f, 20)[:, None] / c[None]) / width) ** 2) * v[None] ** 1.5
    x = signal.istft(S, SR, nperseg=512, noverlap=448)[1][512:512 + n]; x = np.pad(x, (0, n - len(x)))
    return unit(x * (1 + flutter * np.sin(2 * np.pi * r.uniform(24, 34) * np.arange(n) / SR + r.uniform(0, 6))))


# --- blows ---------------------------------------------------------------------------------------------------------
def hit_blunt(r, i):
    """A bat on a body. Crack: the wood meeting cloth and skin. Body: a heavy dull recording, a falling tone with overtones. Bone, cloth, room."""
    crack = [("handling/footstep01", .95), ("hits/mw_wood_hit_08", .85), ("hits/bfh1_hit_08", .8)][i]
    body = [("hits/bfh1_hit_02", .95), ("hits/sfx100v2_wood_hit_02", .72), ("hits/bfh1_hit_07", .85)][i]
    bone = [("hits/mw_wood_cracking_04", .7), ("hits/bfh1_wood_breaking_04", .6), ("hits/mw_wood_cracking_02", .62)][i]
    c = shape(hp(speed(rec(crack[0], length=.14), crack[1]), 180), 30)
    slap = shape(bp(noise(r, .06), 650, 3200), 70)
    b = shape(sat(lp(speed(rec(body[0], length=.35), body[1]), 1600), 1.8), 12, hold=.03)
    d = sat(drop([165, 150, 180][i], [66, 58, 72][i], .3, [20, 17, 22][i]), 3.2)
    k = shape(bp(speed(rec(bone[0], length=.14), bone[1]), 500, 3800), 24)
    cl = shape(lp(speed(rec("handling/dropleather", start=.11, length=.2), [.9, .75, 1.0][i]), 2200), 14)
    dry = mix((c, 1), (slap, -6), (b, 0, .002), (d, -4, .001), (k, [-6, -3, -8][i], [.014, .02, .01][i]), (cl, -6, .03))
    return mix((dry, 0), (room(r, dry, .32, .009, 2600), -14))


def hit_sharp(r, i):
    """A blade in a body: the edge through cloth, the stop in something firm, and wet as it comes away."""
    edge = [("handling/chop", 0, .95), ("handling/knifeslice2", 0, .8), ("handling/drawknife3", .1, .8)][i]
    c = shape(unit(bp(speed(rec(edge[0], edge[1], .13), edge[2]), 500, 6000)), [30, 38, 34][i])
    slice_ = swoosh(r, [.09, .13, .07][i], 1800, [5200, 4300, 6000][i], .35, .5)
    b = shape(sat(lp(speed(rec(["hits/mw_wood_hit_09", "hits/bfh1_hit_08", "hits/bfh1_wood_hit_02"][i], length=.25), [.95, .75, .9][i]), 1500), 1.8), 17, hold=.015)
    d = sat(drop([190, 170, 205][i], [84, 74, 92][i], .2, 24), 2.6)
    wet = shape(bp(speed(rec("hits/sfx100v2_footstep_wet_0%d" % (i + 1), .05, .2, onset=None), [.75, .68, .85][i]), 350, 3600), 11)
    bone = shape(bp(speed(rec(["hits/mw_wood_cracking_02", "hits/mw_wood_cracking_04", "hits/bfh1_wood_breaking_02"][i], length=.1), .75), 700, 4200), 34)
    dry = mix((unit(hp(c, 700)), 0), (c, -3), (slice_, -3), (b, -3, .004), (d, -8, .003), (unit(wet), -2, .035), (squelch(r, .2, 10), -12, .05), (bone, [-6, -3, -8][i], .012))
    return mix((dry, 0), (room(r, dry, .3, .009, 2800), -15))


def hit_hard(r, i):
    """On a car or a wall: a dead knock, the panel giving, loose parts after."""
    a = [("hits/sfx100v2_metal_hit_01", .82), ("hits/bfh1_metal_hit_04", .78), ("hits/mw_metal_slam_01", .95)][i]
    p = [("hits/mw_metal_sheet_05", .7), ("hits/mw_metal_sheet_01", .62), ("hits/mw_metal_sheet_03", .75)][i]
    c = shape(rec(["hits/mw_metal_hit_01", "hits/mw_hammer_04", "hits/bfh1_metal_hit_06"][i], length=.08), 45)
    b = shape(sat(speed(rec(a[0], length=.5), a[1]), 1.7), 8, hold=.03); q = shape(lp(speed(rec(p[0], length=.4), p[1]), 5000), 9)
    f = [128, 146, 112][i]
    panel = modes(np.array((1, 1.83, 2.71, 4.3, 6.6)) * f * 1.6, (6, 7.5, 10, 15, 24), (.8, 1, .9, .6, .35), .7, r)
    loose = [(shape(speed(rec("hits/mw_metal_sheet_0%d" % r.choice([2, 4, 5]), length=.12), r.uniform(.9, 1.3)), 34), -17 - 3 * k, .07 + .06 * k + r.uniform(0, .02)) for k in range(3)]
    dry = mix((c, -1), (b, -1, .001), (q, -2, .002), (panel, -3, .001), (sat(drop([150, 135, 165][i], 58, .3, 15), 2.6), -8), *loose)
    return mix((dry, 0), (room(r, dry, .45, .014, 3000), -14))


def hit_wood(r, i):
    """A door or a barricade: the board's knock, its fibres going, the frame behind it."""
    a = [("hits/sfx100v2_wood_hit_03", .85), ("hits/bfh1_wood_hit_03", .9), ("hits/mw_wood_slam_04", .92)][i]
    c = shape(hp(speed(rec(["hits/mw_wood_hammer_01", "hits/mw_wood_hit_05", "hits/mw_wood_hammer_02"][i], length=.12), .9), 200), 26)
    b = shape(sat(speed(rec(a[0], length=.4), a[1]), 1.6), 11, hold=.02); f = [172, 196, 158][i]
    board = modes(np.array((1, 1.92, 2.74, 4.4)) * f, (20, 26, 34, 50), (1, .7, .5, .3), .28, r)
    split = shape(bp(speed(rec(["hits/mw_wood_breaking_01", "hits/bfh1_wood_breaking_03", "hits/bfh1_wood_breaking_01"][i], length=.35), [.85, .9, .8][i]), 600, 5200), [10, 12, 16][i])
    dry = mix((c, 0), (b, 0, .001), (board, -5), (unit(split), [-9, -7, -12][i], .012), (sat(drop(140, 64, .22, 20), 2.4), -7))
    return mix((dry, 0), (room(r, dry, .4, .012, 2600), -15))


# --- swings --------------------------------------------------------------------------------------------------------
def swing_light(r, i):
    s = [.27, .24, .30][i]
    x = swoosh(r, s, 480, [2500, 2900, 2200][i], [.5, .44, .56][i], .5, .15)
    air = swoosh(r, s, 1500, 6000, [.5, .44, .56][i], .45)
    cloth = unit(bp(speed(rec("handling/cloth%d" % [2, 4, 3][i], .04, .22, onset=None), 1.1), 250, 3000))
    return mix((x, 0), (air, -14), (cloth, -15, .01))


def swing_heavy(r, i):
    s = [.43, .47, .39][i]; p = [.55, .6, .5][i]
    x = swoosh(r, s, 190, [1250, 1050, 1450][i], p, .6, .3)
    low = swoosh(r, s, 90, [420, 360, 480][i], p, .5, .2)
    cloth = unit(bp(speed(rec("handling/cloth%d" % [1, 3, 2][i], .04, .3, onset=None), .85), 160, 2400))
    return mix((x, 0), (low, -4), (swoosh(r, s, 900, 3800, p, .5), -13), (cloth, -11, .02))


# --- shots ---------------------------------------------------------------------------------------------------------
def shot_pistol(r, i):
    """Crack: a .22 close by. Blast and street: a CZ-52 outdoors. Body: a heavy shot recording and a falling tone. Then the far slap."""
    cz = rec("guns/sevedge_cz", [.2, 2.75, 5.45][i], 1.25, onset=.3, fade=.5)
    cz = shape(cz, 2.2, hold=.12)
    snap = shape(hp(speed(rec("guns/pistol_22", [.10, .56, 1.36][i], .09, onset=.2), [.8, .74, .86][i]), 900), 40)
    big = rec(["impacts/gunshot_2", "impacts/gunshot_1", "impacts/gunshot_19"][i], 0, .4, onset=.15)
    big = shape(sat(hp(big, 55), 2.5), 11, hold=.02)
    d = sat(drop([210, 190, 230][i], [58, 52, 64][i], .3, 14, 40), 2.6)
    slam = shape(rec("impacts/impact_%d" % [4, 1, 10][i], 0, .8, onset=.15), 4.5)
    dry = mix((snap, 0), (cz, -1), (big, -2), (d, -3, .001), (slam, -6, .004))
    return mix((dry, 0), (room(r, dry[:int(.2 * SR)], .7, .03, 2600), -17, .05))


def shot_shotgun(r, i):
    """Wider, lower and longer than the pistol: a real shotgun over two heavy shots, and a rifle's echo down the street."""
    blast = shape(sat(rec("guns/sevedge_shotty", .13, .56, onset=.3, fade=.2), 1.5), 4.5, hold=.09); blast = unit(speed(blast, [1, .94, 1.05][i]))
    snap = shape(hp(speed(rec("guns/pistol_22", [.92, 1.7, .10][i], .09, onset=.2), .62), 700), 34)
    big = shape(sat(hp(speed(rec(["impacts/gunshot_1", "impacts/gunshot_2", "impacts/gunshot_19"][i], 0, .6, onset=.15), .82), 45), 3), 7, hold=.04)
    slam = shape(sat(rec("impacts/impact_%d" % [2, 9, 5][i], 0, 1.2, onset=.15), 1.5), 3.2)
    street = lp(rec("guns/sevedge_mosin", [.36, 3.48, 8.76][i], 1.6, onset=.3, fade=.9), 2400); street = shape(street, 1.7, hold=.3)
    dry = mix((snap, -3), (blast, 0), (big, -2, .001), (sat(drop([170, 155, 185][i], [44, 40, 48][i], .5, 8, 30), 3), -3), (slam, -4, .004), (street, -2, .02))
    return mix((dry, 0), (room(r, dry[:int(.25 * SR)], 1.3, .04, 2000), -13, .06))


def shot_nailgun(r, i):
    """The hammer inside, the nail's tick, a breath of air."""
    c = shape(rec("hits/mw_hammer_0%d" % (i + 2), length=.14), 26); m = shape(speed(rec(["hits/mw_metal_hit_01", "hits/bfh1_metal_hit_06", "hits/mw_metal_hit_04"][i], length=.12), .8), 28)
    puff = bp(noise(r, .2), 1300, 6500) * np.minimum(1, t_(.2) / .006) * np.exp(-t_(.2) * [24, 28, 21][i])
    dry = mix((c, 0), (m, -3), (unit(puff), -3, .012), (sat(drop([230, 250, 215][i], 105, .12, 34), 2.6), -10), (shape(sat(rec("hits/mw_wood_hammer_02", length=.15), 1.6), 24), -8, .003), (shape(rec("hits/mw_tools_0%d" % [2, 5, 7][i], length=.1), 40), -13, .055))
    return mix((dry, 0), (room(r, dry, .3, .01, 3200), -15))


def shot_flare(r, i):
    """A soft heavy pop, then the star burning away from you."""
    pop = shape(sat(speed(rec("guns/pistol_22", [.56, .10, 1.36][i], .2, onset=.2), .5), 2), 15); th = shape(sat(hp(speed(rec("impacts/gunshot_%d" % [19, 2, 1][i], 0, .3, onset=.15), .9), 60), 2), 14)
    sec = [1.7, 1.85, 1.6][i]; t = t_(sec); far = np.exp(-t * .75)
    fizz = hp(noise(r, sec), 1700); cr = np.zeros(len(t)); m = 260; cr[r.integers(0, len(t), m)] = r.exponential(1, m) * r.choice([-1, 1], m); cr = bp(cr, 1200, 7000)
    burn = unit(unit(fizz) * (1 + .5 * unit(lp(noise(r, sec), 30))) + .6 * unit(cr)); dull = lp(burn, 2600); burn = (burn * far + dull * (1 - far)) * np.minimum(1, t / .09) * np.exp(-t * .8) * np.minimum(1, (sec - t) / .35)
    dry = mix((pop, -1), (th, -4), (sat(drop([190, 175, 205][i], 62, .25, 17), 2.6), -4), (burn, 3, .02)); return mix((dry, 0), (room(r, dry[:int(.15 * SR)], .8, .03, 2400), -16, .04))


def shot_slingshot(r, i):
    """Rubber let go: the slap of the band, its flutter, the pouch, the stone leaving."""
    t = t_(.16); f = [210, 235, 190][i] * (1 + .5 * np.exp(-t * 45)); band = np.sign(np.sin(2 * np.pi * np.cumsum(f) / SR)) * np.exp(-t * 30); band = bp(band, 180, 2600)
    c = shape(rec("handling/belthandle1", .1, .1), 45); slap = shape(speed(rec(["handling/bookplace2", "handling/bookplace3", "handling/bookclose"][i], length=.12), 1.15), 30)
    leather = shape(unit(speed(rec("handling/handlesmallleather", .05, .2), 1.1)), 16)
    dry = mix((slap, 0), (unit(band), -4), (shape(bp(noise(r, .04), 900, 5000), 95), -3), (c, -11), (leather, -11, .02), (swoosh(r, .2, 900, [3400, 3800, 3000][i], .3, .4), -9, .008), (sat(drop(240, 120, .1, 38), 2), -7))
    return mix((dry, 0), (room(r, dry, .25, .01, 3000), -17))


def shot_speargun(r, i):
    """Two bands and a steel shaft: a deep twang, the shaft along the rail, the line running after it."""
    t = t_(.5); f = [92, 84, 100][i]; tw = sum(np.sin(2 * np.pi * f * k * t * (1 + .0006 * k * k) + r.uniform(0, 6)) * np.exp(-t * (7 + 1.6 * k)) / k ** .35 for k in range(1, 15)) * np.minimum(1, t / .002) * np.minimum(1, (.5 - t) / .1)
    spring = shape(hp(speed(rec("hits/mw_metal_spring_0%d" % [1, 2, 1][i], length=.4), [.8, .75, .95][i]), 300), 9); rail = shape(bp(noise(r, .14), 2200, 7500) * (.6 + .4 * np.sin(2 * np.pi * 160 * t_(.14))), 18)
    line = swoosh(r, [.42, .46, .38][i], 1100, [3600, 3200, 4000][i], .3, .45, .5); thunk = shape(sat(rec(["hits/sfx100v2_wood_hit_02", "hits/mw_wood_hit_08", "hits/mw_wood_hammer_01"][i], length=.2), 1.7), 18)
    dry = mix((hp(thunk, 140), -2), (unit(hp(tw, 110)), 0), (spring, -4), (unit(rail), -4), (line, -3, .02), (sat(drop([170, 155, 180][i], 70, .25, 17), 2.4), -10)); return mix((dry, 0), (room(r, dry, .4, .014, 2800), -15))


def shot_pneumatic(r, i):
    """The PVC cannon: a hollow cough down a wide pipe, then the air that is left."""
    f = [118, 106, 128][i]; pipe = modes(np.array((1, 3, 5, 7, 9)) * f, (11, 15, 21, 28, 38), (1, .75, .55, .35, .2), .45, r)
    b = shape(sat(hp(speed(rec("impacts/impact_%d" % [3, 8, 6][i], 0, .5, onset=.15), .9), 60), 2), 9, hold=.02); air = bp(noise(r, .45), 350, 3000) * np.minimum(1, t_(.45) / .012) * np.exp(-t_(.45) * [10, 8, 12][i])
    valve = shape(rec("hits/mw_tools_0%d" % [4, 9, 8][i], length=.1), 40); cork = shape(lp(speed(rec("hits/bfh1_hit_06", length=.2), .8), 2600), 22)
    dry = mix((cork, 0), (pipe, -1), (b, -3), (sat(drop([150, 138, 162][i], 54, .35, 12), 2.8), -2), (unit(air), -8, .008), (valve, -13)); return mix((dry, 0), (room(r, dry, .6, .025, 2000), -14))


# --- the cues ------------------------------------------------------------------------------------------------------
def tone(f, sec, k):
    t = t_(sec); return (np.sin(2 * np.pi * f * t) + .25 * np.sin(2 * np.pi * 2.01 * f * t)) * np.exp(-k * t) * np.minimum(1, t / .002) * np.minimum(1, (sec - t) / (.3 * sec))


def cue_thud(r, w=1.0):
    return mix((sat(drop(165 * w, 68 * w, .24, 20), 2.8), -1), (shape(sat(lp(speed(rec("hits/bfh1_hit_02", length=.3), 1.05 * w), 1500), 1.8), 16), 0), (shape(hp(speed(rec("handling/footstep07", length=.12), w), 160), 34), -3), (shape(bp(noise(r, .05), 500, 2400), 85), -10))


def hit_body(r, i):
    """You hit it: short, meaty, out of the way of the weapon's own sound."""
    return mix((cue_thud(r), 0), (shape(lp(speed(rec("handling/dropleather", .11, .15), 1), 2000), 22), -7, .015))


def hit_head(r, i):
    """The same with bone in it, and a small bright tick to tell it by."""
    bone = shape(bp(speed(rec("hits/bfh1_wood_breaking_04", length=.14), .8), 700, 5500), 28); cr = shape(hp(speed(rec("hits/mw_wood_cracking_04", length=.12), .95), 500), 34)
    return mix((cue_thud(r, 1.1), -3), (unit(bone), -1, .002), (unit(cr), -3), (at_tick(1760), -15, .012))


def at_tick(f):
    return tone(f, .1, 42)


def hit_kill(r, i):
    """The last blow: heavier, something giving, then the two muted notes the player knows it by."""
    fall = shape(sat(lp(speed(rec("hits/bfh1_hit_07", length=.4), .75), 1300), 1.8), 8); bone = shape(bp(speed(rec("hits/mw_wood_cracking_02", length=.14), .6), 450, 3200), 22)
    dry = mix((cue_thud(r, .82), 0), (fall, -2, .015), (unit(bone), -7, .02), (squelch(r, .18, 7, 140, 600), -14, .05)); return mix((dry, 0), (room(r, dry, .35, .012, 1800), -16), (tone(659.3, .18, 20), -16, .12), (tone(493.9, .26, 14), -17, .24))


def hurt(r, i):
    """You are hit: the blow from inside your own head, the breath knocked out, ears ringing."""
    blow = sat(drop(118, 46, .42, 10, 20), 3); flesh = shape(sat(lp(speed(rec("hits/sfx100v2_wood_hit_01", length=.35), .7), 900), 2), 10, hold=.03)
    t = t_(.34); breath = bp(noise(r, .34), 350, 1500) * np.sin(np.pi * np.minimum(1, t / .34)) ** .8 * np.exp(-t * 7); t = t_(.62)
    return mix((blow, 0), (flesh, -1), (shape(bp(noise(r, .04), 400, 1800), 90), -7), (lp(unit(breath), 1400), -13, .05), (np.sin(2 * np.pi * 3100 * t) * np.exp(-6 * t) * np.minimum(1, t / .02) * np.minimum(1, (.62 - t) / .2), -30, .05))


SETS = [("Weapons", n, 3) for n in ("hit_blunt", "shot_pistol", "hit_sharp", "hit_hard", "hit_wood", "swing_light", "swing_heavy", "shot_shotgun", "shot_nailgun", "shot_flare", "shot_slingshot", "shot_speargun", "shot_pneumatic")] + [("Combat", n, 1) for n in ("hurt", "hit_body", "hit_head", "hit_kill")]

if __name__ == "__main__":
    only, count = sys.argv[1:], 0
    for s, (d, n, m) in enumerate(SETS):
        for i in range(m):
            if only and n not in only:
                continue
            r = np.random.default_rng(17200 + 20 * s + i)
            make("%s/%s" % (d, n if m == 1 else "%s_%d" % (n, i)), lambda: globals()[n](r, i), LEVEL[n], floor=-46.0 if n == "shot_pistol" else -60.0 if n in ("shot_shotgun", "shot_flare", "hurt") else -52.0, end=.2 if n in ("shot_shotgun", "shot_flare") else .04)
            count += 1
    print("%d files" % count)
