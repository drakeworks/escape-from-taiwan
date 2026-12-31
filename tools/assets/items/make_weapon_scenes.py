#!/usr/bin/env python3
"""Writes game/assets/models/weapons/<id>.tscn (WP-200): each held item's model with its sockets as Marker3D nodes (Grip, Tip,
Muzzle), and their catalog entries. Usage (project root): python3 tools/assets/items/make_weapon_scenes.py"""
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE))); sys.path.insert(0, HERE); import items
CAT = os.path.join(ROOT, "game/assets/asset_catalog.tres"); cat = open(CAT).read()
for full, sockets in items.SOCKETS.items():
    n = full.split(".")[1]; parts = [("Closed", "golf_umbrella_closed"), ("Open", "golf_umbrella_open"), ("Shaft", "golf_umbrella_shaft")] if n == "golf_umbrella" else [("Model", n)]; load = {v: k for k, v in enumerate(p[1] for p in parts)}
    t = "[gd_scene load_steps=%d format=3]\n\n" % (len(parts) + 1) + "".join('[ext_resource type="PackedScene" path="res://assets/items/%s.gltf" id="%d"]\n' % (m, load[m] + 1) for _, m in parts) + '\n[node name="%s" type="Node3D"]\n' % n
    for name, m in parts: t += '\n[node name="%s" parent="." instance=ExtResource("%d")]\n' % (name, load[m] + 1) + ("visible = false\n" if name == "Open" else "")
    for s, p in sockets.items(): t += '\n[node name="%s" type="Marker3D" parent="."]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, %s, %s, %s)\n' % (s, *p)
    for k, (c, z, round_) in enumerate(items.HANDLES.get(n, [])): t += '\n[node name="Handle%s" type="Marker3D" parent="."]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, %s, %s, %s)\nmetadata/size = Vector3(%s, %s, %s)\nmetadata/round = %s\n' % (k + 1 if k else "", *c, *z, "true" if round_ else "false")
    open(os.path.join(ROOT, "game/assets/models/weapons", n + ".tscn"), "w").write(t)
    if '"weapon.%s"' % n not in cat:
        e = '\t"weapon.%s": {\n\t\t"kind": "weapon",\n\t\t"path": "res://game/assets/models/weapons/%s.tscn",\n\t\t"scale": 1.0,\n\t\t"sockets": {\n%s\n\t\t},\n\t\t"license": "project"\n\t},\n' % (n, n, ",\n".join('\t\t\t"%s": "%s"' % (s.lower(), s) for s in sockets)); k = cat.index('\t"weapon.wok"'); cat = cat[:k] + e + cat[k:]; print("catalog:", n)
open(CAT, "w").write(cat)
