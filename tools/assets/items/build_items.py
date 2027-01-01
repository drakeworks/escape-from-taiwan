#!/usr/bin/env python3
"""Builds the items' models and their sheet of labels (WP-200) into assets/items/.
Usage (project root): python3 tools/assets/items/build_items.py [name ...]   (no names: all, and the sheet and scenes)"""
import json, os, sys, time
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
import numpy as np
import item_lib, items
import cairocffi as cairo


def fname(n): return n.replace("weapon.", "").replace("tool.", "") if n.startswith(("weapon.", "tool.")) else n


def main():
    out = os.environ.get("ITEMS_OUT") or os.path.join(ROOT, "assets", "items"); os.makedirs(out, exist_ok=True); L = item_lib.Labels(); want = sys.argv[1:]; report = {}
    for f in items.ITEMS.values(): f(item_lib.Item(L))      # first round: which labels there are
    where = os.path.join(HERE, "labels_layout.json"); L.lay(json.load(open(where)) if os.path.exists(where) else None)      # labels keep their places (see item_lib)
    json.dump({k: [*L.place[k], *L.asked[k]] for k in sorted(L.place)}, open(where, "w"), indent=0)
    [L.cell(k, w, h, L.how[k]) for k, (w, h) in list(L.asked.items())]      # every label, also when only some items are built: the sheet is written whole (WP-246: it had gone white)
    for n, f in items.ITEMS.items():
        if want and fname(n) not in want: continue
        t = time.time()
        if n == "weapon.golf_umbrella":
            for part, name in (("shaft", "golf_umbrella_shaft"), ("closed_only", "golf_umbrella_closed"), ("open_only", "golf_umbrella_open"), ("all", "golf_umbrella")): i = item_lib.Item(L); f(i, part); tr = i.save(os.path.join(out, name + ".gltf"))
        else: i = item_lib.Item(L); f(i); tr = i.save(os.path.join(out, fname(n) + ".gltf"))
        V = i.arrays()[0]; report[fname(n)] = (tr, (V.max(0) - V.min(0)).round(3).tolist()); print("%-24s %6d triangles  %s  %.1fs" % (fname(n), tr, report[fname(n)][1], time.time() - t), flush=True)
    a = np.frombuffer(L.s.get_data(), 'u1').reshape(item_lib.HIGH, item_lib.WIDE, 4)[..., :3]; import cv2
    cv2.imwrite(os.path.join(out, "labels.png"), a[:, :, :]); print("labels used: %d of %d rows" % (L.rows, item_lib.HIGH), " triangles in all:", sum(r[0] for r in report.values()))


main()
