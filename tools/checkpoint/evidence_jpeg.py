#!/usr/bin/env python3
"""WP-183 (D-250): evidence images as JPEG, so checkpoints stay small.

    python3 tools/checkpoint/evidence_jpeg.py [folder ...]     # default: documentation/progress/evidence,
                                                                #          documentation/progress/screenshots, .../perf

Every PNG over 200 KB in the folders becomes a JPEG (quality 85, the same name with .jpg), and every reference to
it in the project's text files (.md, .json, .txt, .gd, .py) is updated. PNGs with transparency are kept. Prints the
size before and after.
"""
import os, sys
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
DEFAULT = ["documentation/progress/evidence", "documentation/progress/screenshots", "documentation/progress/perf"]
TEXT = (".md", ".json", ".txt", ".gd", ".py", ".csv")
LIMIT = 200 * 1024


def text_files():
    for d, dirs, files in os.walk(ROOT):
        dirs[:] = [x for x in dirs if x not in (".git", ".godot", "exports", "deliveries", ".qa_logs")]
        for f in files:
            if f.endswith(TEXT):
                yield os.path.join(d, f)


def main():
    folders = sys.argv[1:] or DEFAULT
    converted = []
    before = after = 0
    for folder in folders:
        for d, _, files in os.walk(os.path.join(ROOT, folder)):
            for f in files:
                p = os.path.join(d, f)
                if not f.endswith(".png") or os.path.getsize(p) <= LIMIT:
                    continue
                im = Image.open(p)
                if im.mode in ("RGBA", "LA") and im.getchannel("A").getextrema()[0] < 255:
                    continue   # transparency: keep the PNG
                q = p[:-4] + ".jpg"
                im.convert("RGB").save(q, quality=85, optimize=True)
                before += os.path.getsize(p)
                after += os.path.getsize(q)
                os.remove(p)
                converted.append(os.path.relpath(p, ROOT))
    # References: "<parent folder>/<name>.png" -> ".jpg" (and the bare name where the text names it alone).
    changed = 0
    keys = [(os.path.basename(os.path.dirname(c)) + "/" + os.path.basename(c), os.path.basename(c)) for c in converted]
    for t in text_files():
        try:
            s = open(t, encoding="utf-8").read()
        except UnicodeDecodeError:
            continue
        n = s
        for with_dir, bare in keys:
            if bare in n:
                n = n.replace(with_dir, with_dir[:-4] + ".jpg")
                n = n.replace("(" + bare + ")", "(" + bare[:-4] + ".jpg)").replace("`" + bare + "`", "`" + bare[:-4] + ".jpg`")
        if n != s:
            open(t, "w", encoding="utf-8").write(n)
            changed += 1
    print("converted %d PNGs: %.1f MB -> %.1f MB; %d text files updated" % (len(converted), before / 1e6, after / 1e6, changed))


if __name__ == "__main__":
    main()
