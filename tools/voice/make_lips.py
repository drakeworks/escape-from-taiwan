#!/usr/bin/env python3
"""WP-234: what the mouth does in every voiced line, from its sound and its text.

    python3 tools/voice/make_lips.py --rhubarb /path/to/rhubarb [--jobs 4] [line id...]   # only what is new or changed
    python3 tools/voice/make_lips.py --check                                             # is every line's track there and up to date

Rhubarb Lip Sync 1.14 (Daniel S. Wolf, MIT licence; github.com/DanielSWolf/rhubarb-lip-sync) listens; nothing of it is in the game. Needs ffmpeg.
Writes game/audio/voice/voice_lips.json: line id -> {"hash": the voice line's own (voice_manifest.json), "at": when each shape begins, in hundredths of
a second, "shape": a letter for each}. The letters are Rhubarb's: X at rest, A pressed shut (m b p), B teeth together (most consonants), C open (e), D wide
open (a), E a little round (o), F pursed (u w), G the lip under the teeth (f v), H the tongue up (l). The last one is an X where the sound ends.
"""
import argparse, concurrent.futures as cf, json, os, subprocess, sys, tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
MANIFEST = os.path.join(ROOT, "game/audio/voice/voice_manifest.json")
OUT = os.path.join(ROOT, "game/audio/voice/voice_lips.json")


def load(p):
    return json.load(open(p, encoding="utf-8")) if os.path.exists(p) else {}


def save(d):
    tmp = OUT + ".part"
    with open(tmp, "w", encoding="utf-8") as f:
        f.write("{\n" + ",\n".join("%s:%s" % (json.dumps(k), json.dumps(d[k], separators=(",", ":"))) for k in sorted(d)) + "\n}\n")
    os.replace(tmp, OUT)


def track(rhubarb, id_, e):
    src = os.path.join(ROOT, e["file"].replace("res://", ""))
    with tempfile.TemporaryDirectory() as t:
        wav, txt = os.path.join(t, "a.wav"), os.path.join(t, "a.txt")
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", src, "-ar", "16000", "-ac", "1", wav], check=True)
        open(txt, "w", encoding="utf-8").write(e.get("subtitle", ""))
        r = subprocess.run([rhubarb, "-q", "-f", "json", "--extendedShapes", "GHX", "--threads", "1", "-d", txt, wav], check=True, capture_output=True, text=True)
    d = json.loads(r.stdout)
    at, shape = [], ""
    for c in d["mouthCues"]:
        if not shape or c["value"] != shape[-1]:
            at.append(round(c["start"] * 100)); shape += c["value"]
    if shape[-1] != "X":
        at.append(round(d["metadata"]["duration"] * 100)); shape += "X"
    return id_, {"hash": e["hash"], "at": at, "shape": shape}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("ids", nargs="*"); ap.add_argument("--rhubarb", default=os.environ.get("RHUBARB", "rhubarb"))
    ap.add_argument("--jobs", type=int, default=4); ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    lines, have = load(MANIFEST), load(OUT)
    stale = [i for i, e in lines.items() if have.get(i, {}).get("hash") != e["hash"]]; gone = [i for i in have if i not in lines]
    if a.check:
        print("LIPS %d lines, %d without an up-to-date track, %d tracks of lines that are gone" % (len(lines), len(stale), len(gone))); return 1 if stale or gone else 0
    for i in gone:
        del have[i]
    todo = a.ids or stale; bad = 0
    with cf.ThreadPoolExecutor(a.jobs) as ex:
        for n, f in enumerate(cf.as_completed([ex.submit(track, a.rhubarb, i, lines[i]) for i in todo]), 1):
            try:
                i, t = f.result(); have[i] = t
            except Exception as err:
                bad += 1; print("FAILED", err, flush=True)
            if n % 50 == 0:
                save(have); print(n, "of", len(todo), flush=True)          # (what is done stays done)
    save(have); print("LIPS made", len(todo) - bad, "failed", bad); return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
