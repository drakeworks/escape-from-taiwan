#!/usr/bin/env python3
"""Icons for the WP-058 vehicle repair items (project-owned, drawn): car parts, a toolbox, a tyre repair kit.
Usage (from the project root): python3 tools/items/make_vehicle_icons.py"""
import os
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "game/items/icons")


def car_parts():
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.ellipse([6, 30, 30, 54], outline=(40, 40, 40), width=5)                      # a belt
    d.rectangle([34, 12, 40, 44], fill=(200, 200, 205)); d.rectangle([33, 8, 41, 14], fill=(240, 240, 240))   # a spark plug
    d.rectangle([35, 44, 39, 52], fill=(160, 120, 60))
    d.rectangle([44, 24, 58, 50], fill=(230, 180, 40), outline=(120, 90, 20))     # a filter
    d.line([(44, 30), (58, 30)], fill=(120, 90, 20), width=2); d.line([(44, 44), (58, 44)], fill=(120, 90, 20), width=2)
    return im


def toolbox():
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.rectangle([6, 26, 58, 54], fill=(190, 30, 30), outline=(110, 15, 15), width=2)
    d.rectangle([6, 26, 58, 34], fill=(160, 22, 22))
    d.rectangle([22, 16, 42, 20], fill=(60, 60, 60)); d.rectangle([22, 16, 25, 27], fill=(60, 60, 60)); d.rectangle([39, 16, 42, 27], fill=(60, 60, 60))
    d.rectangle([28, 36, 36, 40], fill=(210, 210, 210))
    return im


def tyre_repair_kit():
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.ellipse([4, 8, 44, 48], fill=(30, 30, 30)); d.ellipse([16, 20, 32, 36], fill=(150, 150, 155))
    d.rectangle([38, 38, 60, 58], fill=(240, 200, 40), outline=(120, 100, 20), width=2)   # the compressor
    d.ellipse([44, 42, 54, 52], fill=(60, 60, 60))
    return im


for name, fn in [("car_parts", car_parts), ("toolbox", toolbox), ("tyre_repair_kit", tyre_repair_kit)]:
    fn().save(os.path.join(OUT, name + ".png"))
print("ok")
