#!/usr/bin/env python3
"""Copies the textures the game uses from the uploaded ambientCG pack (eft_textures/, from
download_textures.py) and the generated 二丁掛 tiles (make_erdinggua.py) into assets/Textures/<Id>/,
re-encoded (JPG, Color / NormalGL / Roughness only) to keep the repository small (WP-132, D-094).
Usage (from anywhere): python3 import_textures.py <eft_textures dir> <generated dir> <project root>"""
import os, sys, shutil
from PIL import Image
src, gen, proj = sys.argv[1:4]
dst = os.path.join(proj, "assets/Textures")
KEEP = ("_Color.", "_NormalGL.", "_Roughness.")
# Used by SurfaceTextures / T101Materials (the other downloaded assets are spares, not copied).
USED = {"Plaster001", "Plaster007", "Concrete034", "Concrete035", "Terrazzo001", "Road013A", "PavingStones136",
        "PavingStones152", "CorrugatedSteel002", "CorrugatedSteel005", "CorrugatedSteel007A", "Metal009", "Tiles019",
        "Tiles139", "Leaking012C", "ErDingGua_Red", "ErDingGua_Cream"}
total = 0
for base in (src, gen):
    for d in sorted(os.listdir(base)):
        p = os.path.join(base, d)
        if not os.path.isdir(p) or d not in USED:
            continue
        o = os.path.join(dst, d); os.makedirs(o, exist_ok=True)
        for f in sorted(os.listdir(p)):
            if not any(k in f for k in KEEP):
                continue
            kind = [k for k in KEEP if k in f][0].strip("_.")
            out = os.path.join(o, "%s_%s.jpg" % (d, kind))
            im = Image.open(os.path.join(p, f))
            im = im.convert("L") if kind == "Roughness" or im.mode == "L" else im.convert("RGB")
            im.save(out, quality=88 if kind == "NormalGL" else 85, optimize=True)
            total += os.path.getsize(out)
            # 3D import settings (VRAM compressed, mipmaps; normal maps flagged). Godot fills in the rest.
            with open(out + ".import", "w") as f:
                f.write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\n'
                        'compress/mode=2\ncompress/high_quality=false\ncompress/normal_map=%d\n'
                        'mipmaps/generate=true\nmipmaps/limit=-1\nroughness/mode=0\n'
                        'process/normal_map_invert_y=false\ndetect_3d/compress_to=0\n' % (1 if kind == "NormalGL" else 2))
print("wrote %.1f MB to %s" % (total / 1e6, dst))
