#!/usr/bin/env python3
"""WP-193 stage 2: labelled contact sheets of a shot-grid folder (run by shot_grid.gd at the end, or by hand).

    python3 tools/qa/visual/shot_grid_sheets.py <shot_grid_dir> [--cols 6] [--thumb 320]

Writes <dir>/sheets/<region>__<condition>[_<n>].jpg: the images of manifest.json in its order (grid points in
serpentine order, then raised views, then interiors), each labelled with its view name. At most 60 per sheet.
"""
import json
import os
import sys

import cv2
import numpy as np

PER_SHEET = 60


def label(img, text):
    cv2.rectangle(img, (0, 0), (img.shape[1], 16), (0, 0, 0), -1)
    cv2.putText(img, text, (3, 12), cv2.FONT_HERSHEY_SIMPLEX, 0.38, (255, 255, 255), 1, cv2.LINE_AA)
    return img


def sheet(paths_labels, cols, thumb_w):
    thumb_h = thumb_w * 9 // 16
    rows = (len(paths_labels) + cols - 1) // cols
    out = np.zeros((rows * thumb_h, cols * thumb_w, 3), np.uint8)
    for k, (p, text) in enumerate(paths_labels):
        img = cv2.imread(p)
        if img is None:
            continue
        img = cv2.resize(img, (thumb_w, thumb_h), interpolation=cv2.INTER_AREA)
        label(img, text)
        r, c = divmod(k, cols)
        out[r * thumb_h:(r + 1) * thumb_h, c * thumb_w:(c + 1) * thumb_w] = img
    return out


def main():
    args = sys.argv[1:]
    if not args:
        print(__doc__)
        return 2
    d = args[0]
    cols = int(args[args.index("--cols") + 1]) if "--cols" in args else 6
    thumb = int(args[args.index("--thumb") + 1]) if "--thumb" in args else 320
    with open(os.path.join(d, "manifest.json")) as f:
        man = json.load(f)
    groups = {}
    for rec in man["images"]:
        groups.setdefault((rec["region"], rec["condition"]), []).append(rec)
    os.makedirs(os.path.join(d, "sheets"), exist_ok=True)
    n = 0
    for (region, cond), recs in groups.items():
        for part in range(0, len(recs), PER_SHEET):
            chunk = recs[part:part + PER_SHEET]
            img = sheet([(os.path.join(d, r["file"]), r["view"]) for r in chunk], cols, thumb)
            suffix = "" if len(recs) <= PER_SHEET else "_%d" % (part // PER_SHEET + 1)
            cv2.imwrite(os.path.join(d, "sheets", "%s__%s%s.jpg" % (region, cond, suffix)), img,
                        [cv2.IMWRITE_JPEG_QUALITY, 85])
            n += 1
    print("%d sheets in %s" % (n, os.path.join(d, "sheets")))
    return 0


if __name__ == "__main__":
    sys.exit(main())
