#!/usr/bin/env python3
"""Writes the project-owned placeholder models (WP-004): first-person arms (the weapons are built by tools/assets/items since WP-200), as
Godot scenes built from primitive meshes. Weapons point along -Z from the grip (origin); sockets are
Marker3D nodes "Grip" and "Tip". Arms: camera space, sockets "HandR"/"HandL".
Usage (project root): python3 tools/assets/make_placeholder_models.py"""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "game/assets/models")
ALONG_Z = "1, 0, 0, 0, 0, 1, 0, -1, 0"   # cylinder axis +Y -> -Z


def scene(name, parts, markers):
    """parts: (mesh_type, props dict, colour, transform basis string, position, metallic, roughness)."""
    subs, nodes = [], []
    groups = []
    for i, part in enumerate(parts):
        group = part[7] if len(part) > 7 else "."
        if group != "." and group not in groups:
            groups.append(group)
            nodes.append('[node name="%s" type="Node3D" parent="."]\n' % group)
    for i, part in enumerate(parts):
        mtype, props, col, basis, pos, metal, rough = part[:7]
        parent = part[7] if len(part) > 7 else "."
        subs.append('[sub_resource type="StandardMaterial3D" id="m%d"]\nalbedo_color = Color(%s, 1)\nmetallic = %s\nroughness = %s\n' % (i, col, metal, rough))
        p = "".join("%s = %s\n" % kv for kv in props.items())
        subs.append('[sub_resource type="%s" id="s%d"]\nmaterial = SubResource("m%d")\n%s' % (mtype, i, i, p))
        nodes.append('[node name="Part%d" type="MeshInstance3D" parent="%s"]\ntransform = Transform3D(%s, %s, %s, %s)\nmesh = SubResource("s%d")\n' % (i, parent, basis, *pos, i))
    for mname, pos in markers:
        nodes.append('[node name="%s" type="Marker3D" parent="."]\ntransform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, %s, %s, %s)\n' % (mname, *pos))
    text = '[gd_scene load_steps=%d format=3]\n\n%s\n[node name="%s" type="Node3D"]\n\n%s' % (
        len(subs) + 1, "\n".join(subs), name, "\n".join(nodes))
    path = os.path.join(OUT, name + ".tscn")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, "w").write(text)
    print("wrote", os.path.relpath(path, ROOT))


I = "1, 0, 0, 0, 1, 0, 0, 0, 1"
def cyl(r0, r1, h): return {"top_radius": r0, "bottom_radius": r1, "height": h, "radial_segments": 12, "rings": 1}
def box(x, y, z): return {"size": "Vector3(%s, %s, %s)" % (x, y, z)}

# First-person arms placeholder (camera space): sleeves, forearms, hands; ArmR / ArmL groups so a
# one-handed item can hide the left arm (WP-007).
SK, SL = "0.86, 0.67, 0.55", "0.2, 0.25, 0.32"
scene("fp_arms_placeholder", [
    ("CylinderMesh", cyl(0.05, 0.055, 0.3), SL, ALONG_Z, (0.2, -0.24, -0.18), 0.0, 0.9, "ArmR"),
    ("CylinderMesh", cyl(0.038, 0.045, 0.22), SK, ALONG_Z, (0.2, -0.22, -0.42), 0.0, 0.7, "ArmR"),
    ("BoxMesh", box(0.08, 0.04, 0.1), SK, I, (0.2, -0.22, -0.56), 0.0, 0.7, "ArmR"),
    ("CylinderMesh", cyl(0.05, 0.055, 0.3), SL, ALONG_Z, (-0.2, -0.24, -0.18), 0.0, 0.9, "ArmL"),
    ("CylinderMesh", cyl(0.038, 0.045, 0.22), SK, ALONG_Z, (-0.2, -0.22, -0.42), 0.0, 0.7, "ArmL"),
    ("BoxMesh", box(0.08, 0.04, 0.1), SK, I, (-0.2, -0.22, -0.56), 0.0, 0.7, "ArmL"),
], [("HandR", (0.2, -0.22, -0.56)), ("HandL", (-0.2, -0.22, -0.56))])
