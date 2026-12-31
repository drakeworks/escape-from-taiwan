#!/usr/bin/env python3
"""Icons for the WP-045 crafting items (project-owned): the weapon mods are their base weapon's icon with
an overlay (nails, tape, a battery and a spark); rags and scrap wood are drawn.
Usage (from the project root): python3 tools/items/make_crafting_icons.py"""
import os
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "game/items/icons")


def base(name):
    return Image.open(os.path.join(OUT, name + ".png")).convert("RGBA").resize((64, 64))


def nailed_bat():
    im = base("baseball_bat"); d = ImageDraw.Draw(im)
    for x, y in ((44, 10), (50, 16), (40, 18), (47, 24), (53, 9)):
        d.line([(x, y), (x + 5, y - 4)], fill=(170, 170, 175), width=2)
    return im


def taped_cleaver():
    im = base("chef_cleaver"); d = ImageDraw.Draw(im)
    for i in range(4):
        d.line([(14 + i * 5, 44 - i * 2), (22 + i * 5, 52 - i * 2)], fill=(150, 150, 150), width=3)
    return im


def electrified_pipe():
    im = base("metal_pipe"); d = ImageDraw.Draw(im)
    d.rectangle([8, 40, 22, 54], fill=(40, 40, 40)); d.rectangle([10, 42, 20, 46], fill=(220, 180, 30))
    d.line([(30, 30), (36, 24), (33, 24), (40, 16)], fill=(90, 200, 255), width=3)
    return im


def cloth_rags():
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.polygon([(10, 40), (30, 18), (54, 30), (44, 54), (16, 54)], fill=(200, 190, 170))
    d.line([(14, 46), (48, 34)], fill=(150, 140, 120), width=2); d.line([(22, 52), (50, 42)], fill=(150, 140, 120), width=2)
    return im


def scrap_wood():
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.polygon([(8, 36), (50, 22), (54, 30), (12, 44)], fill=(160, 115, 70), outline=(100, 70, 40))
    d.polygon([(14, 48), (56, 40), (56, 48), (16, 56)], fill=(140, 100, 60), outline=(100, 70, 40))
    return im


for name, fn in [("nailed_bat", nailed_bat), ("taped_cleaver", taped_cleaver), ("electrified_pipe", electrified_pipe), ("cloth_rags", cloth_rags), ("scrap_wood", scrap_wood)]:
    fn().save(os.path.join(OUT, name + ".png"))
print("ok")
