#!/usr/bin/env python3
"""WP-232: the big pictures of the tower's upper floors (modules_tower.PICS) on one sheet: assets/street/tower_prints.webp and .json: part -> [[x, y, w, h] on the sheet (0..1),
the picture's size (m), where it is on the part (three axes and a place)]. python3 tools/assets/street/tower_prints.py [preview]"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); sys.path.insert(0, os.path.join(HERE, "..", "items"))
import cairocffi as cairo, numpy as np
import modules, modules_coast, modules_port, modules_air, modules_lab, modules_search, modules_home, modules_store, modules_mrt, modules_mall, modules_rooms, modules_story, modules_tale, modules_side, modules_tower as T, item_lib
WIDE, HIGH = 2048, 4096; L = item_lib.Labels(2048, 8192)
for n, f in modules.MODULES.items():
    if f.__module__ == "modules_tower" or n.startswith("tw_"): T.MODULE[0] = n; f(item_lib.Item(L))
s = cairo.ImageSurface(cairo.FORMAT_ARGB32, WIDE, HIGH); c = cairo.Context(s); c.set_source_rgb(.1, .1, .1); c.paint(); x = y = 4; row = 0; out = {}
P = sorted(((k, *v, int(v[2] * v[1] / v[0])) for k, v in T.PICS.items()), key=lambda q: -q[-1])
for k, w, h, px, draw, at, r, part, py in P:
    if x + px + 4 > WIDE: x, y, row = 4, y + row + 8, 0
    c.save(); c.translate(x, y); c.rectangle(-3, -3, px + 6, py + 6); c.clip(); draw(item_lib.Pen(c, px, py)); c.restore()
    R = np.array(item_lib.rot(*r).to_3x3()); out[part] = [[x / WIDE, y / HIGH, px / WIDE, py / HIGH], [w, h], [*R[:, 0].round(5).tolist(), *R[:, 1].round(5).tolist(), *R[:, 2].round(5).tolist(), *at]]; x += px + 8; row = max(row, py)
print("sheet used:", y + row, "of", HIGH); from PIL import Image
I = Image.fromarray(np.frombuffer(s.get_data(), "u1").reshape(HIGH, WIDE, 4)[..., [2, 1, 0]].copy()); O = os.path.join(HERE, "..", "..", "..", "assets", "street"); I.save(os.path.join(O, "tower_prints.webp"), quality=90, method=6); json.dump(out, open(os.path.join(O, "tower_prints.json"), "w"), separators=(",", ":")); I.save("/tmp/out/t/prints.png")
