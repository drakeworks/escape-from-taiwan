#!/usr/bin/env python3
"""Draws the 64x64 serum syringe icons of the four signature powers and the additional ones (WP-106..WP-128, D-083; WP-108; original,
project-owned). Usage: python3 tools/items/make_power_icons.py   (from the project root)"""
import os
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "game/items/icons")
POWERS = {
    "syringe_beehive": (240, 120, 30),
    "syringe_slipper": (40, 110, 220),
    "syringe_vortex": (150, 95, 55),
    "syringe_uncle": (210, 30, 35),
    "syringe_lure": (120, 200, 60),   # WP-108 power 1
    "syringe_sense": (150, 20, 40),   # WP-108 power 2
    "syringe_shove": (220, 190, 90),   # WP-108 power 3
    "syringe_regen": (170, 230, 150),   # WP-108 power 4
    "syringe_puppet": (150, 80, 220),   # WP-108 power 5
}


def syringe(col):
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.line([(8, 56), (18, 46)], fill=(170, 170, 175), width=3)                 # needle
    d.polygon([(16, 44), (44, 16), (52, 24), (24, 52)], fill=(230, 235, 240))   # barrel
    d.polygon([(22, 44), (42, 24), (48, 30), (28, 50)], fill=col)               # serum
    d.line([(46, 14), (56, 24)], fill=(90, 90, 95), width=4)                    # flange
    d.line([(52, 12), (60, 4)], fill=(90, 90, 95), width=3)                     # plunger
    return im


for name, col in POWERS.items():
    syringe(col).save(os.path.join(OUT, name + ".png"))
print("ok")
