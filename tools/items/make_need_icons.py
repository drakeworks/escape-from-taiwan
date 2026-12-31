#!/usr/bin/env python3
"""Draws the 100x100 HUD icons for hunger and thirst (WP-028) and rest (fatigue, WP-030); original, project-owned.
Usage: python3 tools/items/make_need_icons.py   (from the project root)"""
import os
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "game/systems/survival/icons")
W = (255, 255, 255, 255)


def save(name, draw):
    im = Image.new("RGBA", (100, 100), (0, 0, 0, 0))
    draw(ImageDraw.Draw(im))
    im.save(os.path.join(OUT, name + ".png"))


def hunger(d):   # rice bowl with chopsticks
    d.line([(30, 10), (62, 46)], fill=W, width=6)
    d.line([(44, 6), (70, 44)], fill=W, width=6)
    d.ellipse([14, 36, 86, 60], fill=W)
    d.chord([14, 22, 86, 88], 0, 180, fill=W)
    d.rectangle([38, 84, 62, 92], fill=W)


def thirst(d):   # water drop
    d.polygon([(50, 8), (78, 54), (22, 54)], fill=W)
    d.ellipse([22, 34, 78, 90], fill=W)
    d.ellipse([34, 58, 44, 74], fill=(0, 0, 0, 0))


def rest(d):   # crescent moon
    d.ellipse([18, 14, 82, 78], fill=W)
    d.ellipse([36, 6, 96, 66], fill=(0, 0, 0, 0))
    d.ellipse([60, 74, 70, 84], fill=W)


save("hunger", hunger)
save("thirst", thirst)
save("rest", rest)
