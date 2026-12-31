#!/usr/bin/env python3
"""Draws the 64x64 status effect icons (WP-029; original, project-owned), the infection icon and the
medical item icons (first aid kit; suppressant and antiviral, WP-031).
Usage: python3 tools/items/make_status_icons.py   (from the project root)"""
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def save(path, draw):
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    draw(ImageDraw.Draw(im))
    im.save(os.path.join(ROOT, path))


def bleeding(d):
    d.polygon([(32, 6), (50, 36), (14, 36)], fill=(200, 20, 30))
    d.ellipse([14, 22, 50, 58], fill=(200, 20, 30))
    d.ellipse([22, 36, 29, 46], fill=(255, 140, 140))


def limp(d):   # leg with a jagged crack
    d.rectangle([24, 6, 38, 44], fill=(235, 225, 210))
    d.polygon([(24, 44), (38, 44), (52, 52), (52, 58), (24, 58)], fill=(235, 225, 210))
    d.line([(24, 22), (31, 26), (27, 30), (38, 34)], fill=(220, 40, 40), width=3)


def painkillers(d):   # capsule
    d.rounded_rectangle([8, 22, 56, 42], radius=10, fill=(240, 240, 240))
    d.rounded_rectangle([32, 22, 56, 42], radius=10, fill=(60, 140, 220))
    d.rectangle([32, 22, 42, 42], fill=(60, 140, 220))


def first_aid_kit(d):
    d.rounded_rectangle([6, 14, 58, 54], radius=6, fill=(200, 30, 35))
    d.rectangle([24, 8, 40, 14], outline=(60, 60, 60), width=3)
    d.rectangle([27, 22, 37, 46], fill=(255, 255, 255))
    d.rectangle([20, 29, 44, 39], fill=(255, 255, 255))


def infection(d):   # virus: ball with spikes
    import math
    for i in range(8):
        a = i * math.pi / 4
        x, y = 32 + 24 * math.cos(a), 32 + 24 * math.sin(a)
        d.line([(32, 32), (x, y)], fill=(120, 170, 40), width=4)
        d.ellipse([x - 4, y - 4, x + 4, y + 4], fill=(150, 200, 50))
    d.ellipse([16, 16, 48, 48], fill=(110, 160, 30))
    d.ellipse([24, 24, 31, 31], fill=(190, 230, 110))


def suppressant(d):   # blister of green pills
    d.rounded_rectangle([8, 12, 56, 52], radius=6, fill=(205, 210, 215))
    for x in (14, 34):
        for y in (18, 34):
            d.ellipse([x, y, x + 14, y + 12], fill=(90, 190, 110))


def antiviral(d):   # auto-injector
    d.rounded_rectangle([10, 26, 48, 38], radius=5, fill=(235, 235, 240))
    d.rectangle([24, 26, 36, 38], fill=(240, 170, 40))
    d.rectangle([48, 29, 54, 35], fill=(120, 120, 130))
    d.line([(54, 32), (60, 32)], fill=(170, 170, 180), width=2)
    d.rectangle([4, 28, 10, 36], fill=(200, 40, 40))


save("game/systems/status/icons/bleeding.png", bleeding)
save("game/systems/status/icons/limp.png", limp)
save("game/systems/status/icons/painkillers.png", painkillers)
save("game/items/icons/first_aid_kit.png", first_aid_kit)
save("game/systems/infection/icons/infection.png", infection)
save("game/systems/status/icons/suppressant.png", suppressant)
save("game/items/icons/suppressant.png", suppressant)
save("game/items/icons/antiviral_injector.png", antiviral)
