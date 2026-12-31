#!/usr/bin/env python3
"""WP-188 (D-256): the sound mix. Measures every Ogg/WAV sound the game ships (integrated loudness, LUFS, and
sample peak, dBFS, with ffmpeg's ebur128 and volumedetect), sorts it into a category, and checks it against that
category's target range (AUDIO_CHECKLIST.md, "Loudness targets").

    python3 tools/audio/loudness.py measure            # writes .qa_logs/loudness_report.csv, prints the spread
    python3 tools/audio/loudness.py check              # exit 1 if a file is outside its range (the QA runs this)
    python3 tools/audio/loudness.py fix                # gains the outliers to the target (re-encodes those files)

Short sounds (under 0.4 s) have no reliable integrated loudness, so they are judged by peak alone.
"""
import csv, json, os, re, subprocess, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
REPORT = os.path.join(ROOT, ".qa_logs", "loudness_report.csv")   # outside the game (.qa_logs is ignored)
CEILING = -1.0   # dBFS: no sample peak above this
# category: (match on the path, target LUFS, tolerance dB). None = judged by peak only.
# Speakers heard through a radio, phone, loudhailer or speakers (voice_cast.csv's filter): the filter thins the
# voice, so they sit 2 dB under the voices heard in the room.
def _filtered_speakers():
    out = []
    with open(os.path.join(ROOT, "game/audio/voice/voice_cast.csv"), encoding="utf-8-sig") as fh:
        for row in csv.DictReader(fh):
            if row.get("filter", "none") not in ("none", "", "0", "-1"):
                out.append(row["character"])
    return out


FILTERED = _filtered_speakers()
# category: (match on the path, target LUFS, tolerance dB). A target is levelled by `fix`. None = peak only.
# Sounds whose level the game sets in code (infected, vehicles, the truck's tune, music) keep their level: their
# range guards against drift, and only their peaks are fixed.
CATEGORIES = [
    ("voice_filtered", r"game/audio/voice/lines/(%s)/" % "|".join(FILTERED), -20.0, 2.0),
    ("voice", r"game/audio/voice/", -18.0, 2.0),
    ("music", r"assets/Audio/Music/", -21.0, 6.5),
    ("ambience_bed", r"assets/Audio/Ambience/beds/", -27.0, 4.0),
    ("truck_tune", r"assets/Audio/Ambience/(fur_elise|maidens_prayer)", -9.0, 3.0),
    ("ambience", r"assets/Audio/Ambience/", -22.0, 4.0),
    ("infected", r"assets/Audio/Infected/", -8.0, 4.5),
    ("weapons", r"assets/Audio/(Weapons|Generated)/", None, None),
    ("combat", r"assets/Audio/Combat/", None, None),
    ("footsteps", r"assets/Audio/Footsteps/", None, None),
    ("vehicles", r"assets/Audio/Vehicles/", -14.0, 9.0),
    ("ui", r"assets/Audio/(UI|Kenney/UiAudio)/", None, None),
    ("kenney", r"assets/Audio/Kenney/", None, None),
    ("other", r".", None, None),
]
# Levelled by `fix` (the rest: peaks only).
LEVELLED = {"voice", "voice_filtered", "ambience_bed"}
# Peak-only categories: the loudest sample must also not be faint (a click nobody hears).
PEAK_FLOOR = {"weapons": -12.0, "combat": -8.0, "footsteps": -24.0, "ui": -24.0, "kenney": -30.0, "other": -30.0}


def files():
    out = []
    for base in ["assets/Audio", "game/audio"]:
        for d, _, fs in os.walk(os.path.join(ROOT, base)):
            for f in fs:
                if f.endswith((".ogg", ".wav")):
                    out.append(os.path.relpath(os.path.join(d, f), ROOT))
    return sorted(out)


def category(path):
    for name, rx, lufs, tol in CATEGORIES:
        if re.search(rx, path):
            return name, lufs, tol
    return "other", None, None


def measure_one(path):
    p = os.path.join(ROOT, path)
    r = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", p, "-af", "ebur128=peak=sample,volumedetect", "-f", "null", "-"],
                       capture_output=True, text=True).stderr
    i = re.findall(r"^\s+I:\s+(-?[\d.]+|-inf) LUFS", r, re.M)
    pk = re.findall(r"max_volume: (-?[\d.]+) dB", r)
    dur = re.findall(r"time=(\d+):(\d+):([\d.]+)", r)
    d = re.search(r"Duration: (\d+):(\d+):([\d.]+)", r)
    sec = int(d.group(1)) * 3600 + int(d.group(2)) * 60 + float(d.group(3)) if d else 0.0
    lufs = float(i[-1]) if i and i[-1] != "-inf" else None
    return lufs, float(pk[-1]) if pk else None, sec


def verdict(cat, lufs, peak, sec, target, tol):
    if peak is not None and peak > CEILING + 0.05:
        return "peak %.1f over %.1f" % (peak, CEILING)
    if target is not None and sec >= 0.4 and lufs is not None and abs(lufs - target) > tol:
        return "%.1f LUFS outside %.0f±%.0f" % (lufs, target, tol)
    if target is None and peak is not None and peak < PEAK_FLOOR.get(cat, -30.0):
        return "peak %.1f under %.0f" % (peak, PEAK_FLOOR.get(cat, -30.0))
    return ""


def measure():
    os.makedirs(os.path.dirname(REPORT), exist_ok=True)
    open(os.path.join(os.path.dirname(REPORT), ".gdignore"), "a").close()   # the engine never imports the report
    rows = []
    for f in files():
        cat, target, tol = category(f)
        lufs, peak, sec = measure_one(f)
        rows.append({"file": f, "category": cat, "seconds": "%.2f" % sec, "lufs": "" if lufs is None else "%.1f" % lufs,
                     "peak": "" if peak is None else "%.1f" % peak, "problem": verdict(cat, lufs, peak, sec, target, tol)})
    with open(REPORT, "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows(rows)
    return rows


def gain_db(row):
    cat, target, tol = category(row["file"])
    lufs = float(row["lufs"]) if row["lufs"] else None
    peak = float(row["peak"]) if row["peak"] else 0.0
    sec = float(row["seconds"])
    g = 0.0
    if target is not None and sec >= 0.4 and lufs is not None and abs(lufs - target) > tol and cat in LEVELLED:
        g = target - lufs
    elif target is not None and sec >= 0.4 and lufs is not None and abs(lufs - target) > tol:
        g = (target + (tol if lufs > target else -tol) * 0.8) - lufs   # just inside the range
    elif target is None and peak < PEAK_FLOOR.get(cat, -30.0):
        g = PEAK_FLOOR.get(cat, -30.0) + 3.0 - peak
    if cat in LEVELLED:
        return g   # voices and beds reach their target; the limiter holds the peaks
    return min(g, CEILING - 0.3 - peak)   # never above the ceiling (0.3 dB margin for the encoder)


def limit_for(row):
    """The limiter's ceiling: -2 dBFS, lower still for a file the encoder pushed over before (a saturated source
    overshoots by as much again when Vorbis re-encodes it)."""
    peak = float(row["peak"]) if row["peak"] else -2.0
    over = max(0.0, peak - (CEILING - 1.0))
    return 0.79 * 10 ** (-over / 20.0) if row["problem"].startswith("peak") else 0.79


def fix(rows):
    n = 0
    for row in rows:
        if not row["problem"]:
            continue
        g = gain_db(row)
        if abs(g) < 0.1 and not row["problem"].startswith("peak"):
            print("cannot fix by gain: %s (%s)" % (row["file"], row["problem"]))
            continue
        src = os.path.join(ROOT, row["file"])
        tmp = src + ".tmp" + os.path.splitext(src)[1]
        codec = ["-c:a", "libvorbis", "-q:a", "6"] if src.endswith(".ogg") else []
        # A limiter at -2 dBFS after the gain: a clipped, square source overshoots again when Vorbis re-encodes it.
        af = "volume=%.2fdB,alimiter=limit=%.3f:level=false:attack=1:release=20" % (g, limit_for(row))
        subprocess.run(["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", "-i", src, "-af", af] + codec + [tmp], check=True)
        os.replace(tmp, src)
        n += 1
    return n


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else "measure"
    rows = measure()
    bad = [r for r in rows if r["problem"]]
    if mode == "fix":
        print("gained %d files" % fix(rows))
        rows = measure()
        bad = [r for r in rows if r["problem"]]
    by = {}
    for r in rows:
        by.setdefault(r["category"], []).append(r)
    for cat, rs in sorted(by.items()):
        l = sorted(float(r["lufs"]) for r in rs if r["lufs"] and float(r["seconds"]) >= 0.4)
        p = sorted(float(r["peak"]) for r in rs if r["peak"])
        print("%-13s %4d files  LUFS %s  peak %s  outside: %d" % (cat, len(rs), ("%.1f..%.1f (median %.1f)" % (l[0], l[-1], l[len(l) // 2])) if l else "-",
              ("%.1f..%.1f" % (p[0], p[-1])) if p else "-", sum(1 for r in rs if r["problem"])))
    print("LOUDNESS %d files, %d outside their range" % (len(rows), len(bad)))
    for r in bad[:40]:
        print("  %s: %s" % (r["file"], r["problem"]))
    sys.exit(1 if (mode == "check" and bad) else 0)
